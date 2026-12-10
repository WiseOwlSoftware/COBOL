// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB6176 — at --std 2002 the lexer writes a character 2002's Annex D does not fold but 2023's table does (U+10A0,
/// §2002:8.1.2.1 GR4c) as a private-use stand-in (<c>CobolNames.EditionSpelling</c>). A diagnostic that prints a word's
/// spelling (COBOL1639's "gives the name" clause) prints the word the user wrote, never the stand-in.
/// </summary>
public sealed class UndefinedNameWrittenTextTests
{
    private const string Program = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. UNDEF.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 AႠB PIC X.
               PROCEDURE DIVISION.
                   DISPLAY ZႠB
                   STOP RUN.
        """;

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void UndefinedNameDiagnostic_PrintsTheWordAsWritten(int edition)
    {
        string dir = ScratchDirectory.Create("pb6176undef");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, Program);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            string all = string.Join("\n", r.Errors);
            Assert.Contains("gives the name 'ZႠB'", all);
            Assert.False(CobolNames.HasReservedSpelling(all), "a stand-in character reached a diagnostic: " + all);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
