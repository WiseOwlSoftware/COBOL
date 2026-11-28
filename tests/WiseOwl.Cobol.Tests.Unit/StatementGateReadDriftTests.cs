// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE STATEMENT BINDER READS A CONSTRUCT'S EDITION GATE, IT NEVER ASKS ONE (kb/Work PB6231; D7: VersionConformancePass is THE ONE
/// edition gate). ENTER's gate used to be asked by the binder itself (<c>ConstructRegistry.Check</c> in <c>BindEnter</c>) while every
/// other statement gate fired in the pass, and the binder re-derived the pass verdict through <c>IsAvailable</c> to stay quiet. Now the
/// binder's one read is <c>StatementBinder.GateRefuses</c>, and every construct it reads is one the pass reports, so a new removed or
/// introduced statement has one shape: its Check in the pass, its quiet branch through the read.
/// </summary>
public sealed class StatementGateReadDriftTests
{
    private static readonly string BinderDirectory = TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding", "Bound");

    private static readonly string PassPath =
        TestRepo.Src("WiseOwl.Cobol.Compiler", "Validation", "VersionConformancePass.cs");

    private static string BinderCode() => string.Concat(
        Directory.GetFiles(BinderDirectory, "StatementBinder*.cs").OrderBy(p => p, System.StringComparer.Ordinal).Select(CodeOf));

    /// <summary>The binder's only registry call is the one read, <c>GateErrorCodeAt</c> inside <c>GateRefuses</c>: no Check, no
    /// IsAvailable, no VerdictAt of its own.</summary>
    [Fact]
    public void TheStatementBinder_ReadsTheGate_OnlyThroughGateRefuses()
    {
        var calls = Regex.Matches(BinderCode(), @"ConstructRegistry\.(\w+)\s*\(").Select(m => m.Groups[1].Value).ToList();
        Assert.Equal(["GateErrorCodeAt"], calls);
        Assert.Matches(@"private bool GateRefuses\(string construct\)\s*=>\s*ConstructRegistry\.GateErrorCodeAt\(", BinderCode());
    }

    /// <summary>Every construct the binder reads (through <c>GateRefuses</c> or <c>BindIntroducedAt</c>) is one the version-conformance
    /// pass reports, so the binder's quiet branch always has the report it stays quiet for.</summary>
    [Fact]
    public void EveryConstructTheBinderReads_IsReportedByThePass()
    {
        var read = Regex.Matches(BinderCode(), @"(?:GateRefuses|BindIntroducedAt)\(\s*Constructs\.(\w+)")
            .Select(m => m.Groups[1].Value).Distinct().OrderBy(x => x, System.StringComparer.Ordinal).ToList();
        Assert.Contains("EnterRemoved2002", read);
        string pass = CodeOf(PassPath);
        foreach (string construct in read)
            Assert.True(Regex.IsMatch(pass, @"\bConstructs\." + construct + @"\b"),
                $"the statement binder reads the gate of Constructs.{construct}, which VersionConformancePass never reports: "
                + "write its Check in the pass (the parse arm for a statement, on recognition).");
    }

    private static string CodeOf(string path)
    {
        string text = File.ReadAllText(path);
        text = Regex.Replace(text, @"/\*.*?\*/", "", RegexOptions.Singleline);
        return Regex.Replace(text, @"//[^\r\n]*", "");
    }
}
