// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The OPTIONS paragraph's ENTRY-CONVENTION clause is a COBOL-2002 clause (§2002:11.8.5,
/// <c>ENTRY-CONVENTION IS entry-convention-name-1</c>, whose meaning is implementor-defined, §2002:11.8.5.3 GR2). At 2002
/// COBOL is the one entry-convention-name this implementation defines (docs/CONFORMANCE.md 2002-DOC-B.1-44 shares
/// DOC-A.1-64), the convention 2014 made the format's COBOL alternative (§2023:11.9.7.4 GR2), so
/// <c>ENTRY-CONVENTION IS COBOL</c> is accepted from 2002 with no edition diagnostic (kb/Work PB7267), and any other
/// name draws the COBOL2385 refusal of §2023:11.9.7.4 GR3 alone. The conformance tests pin each code's presence; this
/// pins the ABSENCE of a false one, which a refusal test cannot.</summary>
public sealed class EntryConventionGateTests
{
    private static string Source(string convention) =>
        "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB4611W.\n       OPTIONS.\n"
        + $"           ENTRY-CONVENTION IS {convention}.\n       PROCEDURE DIVISION.\n           STOP RUN.\n";

    private static List<Diagnostic> ErrorsOf(string convention, int dialect)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB4611W_");
        try
        {
            string src = Path.Combine(dir, "pb4611w.cob");
            File.WriteAllText(src, Source(convention));
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(dialect), Path.Combine(dir, "pb4611w.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return [.. r.Diagnostics.Errors()];
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ANamedConvention_DrawsTheNoConventionRefusalAlone_FromTheEditionTheClauseIsIn(int dialect)
    {
        var errors = ErrorsOf("STDCALL", dialect);
        Assert.Single(errors, e => e.Code == "COBOL2385");
        Assert.DoesNotContain(errors, e => e.Code == "COBOL0900");
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void EntryConventionIsCobol_IsAccepted_FromTheEditionTheClauseIsIn(int dialect)
    {
        var errors = ErrorsOf("COBOL", dialect);
        Assert.Empty(errors);
    }
}
