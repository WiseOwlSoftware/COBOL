// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The report writer's HELD-BACK PRINT LINES are a property of the FILE CONNECTOR, not of one report.
/// ISO §2023:13.18.35.4 GR3 lets a relative line with an integer-2 of zero overwrite the preceding line's characters, and
/// GR7 a) lets an absolute line stand above the one before it. A print stream cannot go back to a line it has emitted, so
/// <c>CobolReport</c> keeps the lines that a later one can still change unwritten.
/// A producer that is about to write claims the device first (<see cref="FileConnector.ClaimPrintDevice"/>): every OTHER holder
/// writes the lines it no longer needs to hold, produced earlier, so they must reach the medium first; and every CLOSE writes
/// each holder's lines before the file closes. The end to end twin is several reports on one file
/// (conformance:wiseowl/cases/13.18.46-REPORT/pb9879_overwritten_line_of_one_of_two_reports).
/// </summary>
public sealed class ReportHeldLineTests
{
    private sealed class Holder(string name, List<string> order) : IPrintLineHolder
    {
        public void Yield() => order.Add(name + " yields");
        public void Drain() => order.Add(name + " drains");
    }

    [Fact]
    public void ClaimPrintDevice_MakesTheOtherHoldersYield_AndCloseDrainsThemAll()
    {
        var reg = new FileRegistry();
        string host = FileHarness.Tmp("held");
        reg.Registration.Register("P", host, 20, lineSequential: true, optional: false, -1, -1);
        try
        {
            reg.OpenStatic("P", FileOpenMode.Output);
            var order = new List<string>();
            var a = new Holder("A", order);
            var b = new Holder("B", order);

            reg.ClaimPrintDevice("P", a);
            reg.ClaimPrintDevice("P", a);    // a holder never yields to itself
            Assert.Empty(order);

            reg.ClaimPrintDevice("P", b);    // another holder: A's lines reach the medium first
            Assert.Equal(["A yields"], order);
            reg.ClaimPrintDevice("P", a);
            Assert.Equal(["A yields", "B yields"], order);

            order.Clear();
            reg.Close("P");                  // every CLOSE path writes what each holder still holds
            Assert.Equal(["A drains", "B drains"], order);

            order.Clear();
            reg.OpenStatic("P", FileOpenMode.Output);
            reg.Close("P");                  // one-shot: the next OPEN starts with nothing held
            Assert.Empty(order);
        }
        finally { FileHarness.TryDelete(host); }
    }
}
