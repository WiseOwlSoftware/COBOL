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
/// The connector has at most ONE holder of such lines (<see cref="FileConnector.HeldLineDrain"/>): a producer that is about to
/// write claims the device first (<see cref="FileRegistry.HoldLine"/>), which writes out a DIFFERENT holder's lines —
/// produced earlier, so they must reach the medium first — and every CLOSE writes the holder's lines before the file
/// closes. These facts reach the arms a golden barely can: a second producer on one file (several reports on one
/// file, §2023:13.18.46 REPORTS ARE — conformance:cases/13.18.12-CODE/pb1050_reports_share_file drives it end to end) and
/// the re-claim by the same holder.
/// </summary>
public sealed class ReportHeldLineTests
{
    [Fact]
    public void HoldLine_DrainsADifferentHolderFirst_AndCloseDrainsTheLast()
    {
        var reg = new FileRegistry();
        string host = FileHarness.Tmp("held");
        reg.Registration.Register("P", host, 20, lineSequential: true, optional: false, -1, -1);
        try
        {
            reg.OpenStatic("P", FileOpenMode.Output);
            var order = new List<string>();
            Action a = () => order.Add("A");
            Action b = () => order.Add("B");

            reg.HoldLine("P", a);
            reg.HoldLine("P", a);            // the same holder re-claiming is not drained
            Assert.Empty(order);

            reg.HoldLine("P", b);            // a different holder: A's line reaches the medium first
            Assert.Equal(["A"], order);

            reg.Close("P");                  // every CLOSE path writes the holder's line before closing
            Assert.Equal(["A", "B"], order);

            reg.OpenStatic("P", FileOpenMode.Output);
            reg.Close("P");                  // one-shot: the next OPEN starts with nothing held
            Assert.Equal(["A", "B"], order);
        }
        finally { FileHarness.TryDelete(host); }
    }
}
