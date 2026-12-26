// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a message about a data division clause names: the position of the clause it is about, the entry by a word of
/// COBOL, and the operand and the symbol as the source writes them (kb/Work PB7939).</summary>
public sealed class ClauseMessageTests
{
    /// <summary>An operand that is no condition is reported at the operand, in a PRESENT WHEN clause as in an IF.</summary>
    [Fact]
    public void AnOperandThatIsNoCondition_InPresentWhen_IsReportedAtTheOperand()
    {
        var error = Assert.Single(Errors("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. PRESK.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT R ASSIGN TO "r.dat".
                   DATA DIVISION.
                   FILE SECTION.
                   FD R REPORT IS RP.
                   WORKING-STORAGE SECTION.
                   01 K PIC X.
                   REPORT SECTION.
                   RD RP.
                   01 D1 TYPE DE.
                      02 LINE PLUS 1.
                         03 COLUMN 1 PIC X SOURCE K
                            PRESENT WHEN K.
                   PROCEDURE DIVISION.
                       STOP RUN.
            """));
        Assert.Equal("COBOL2318", error.Code);
        Assert.Contains("(17,", error.ToString());
    }

    /// <summary>An entry without a data-name is named by the word FILLER.</summary>
    [Fact]
    public void AnEntryWithoutADataName_IsNamedFiller()
    {
        var error = Assert.Single(Errors(Program(
            "01 P PIC X.", "01 FILLER REDEFINES P.", "   05 V PIC X OCCURS DYNAMIC TO 5.")));
        Assert.Equal("COBOL1698", error.Code);
        Assert.Contains("'FILLER'", error.Message);
        Assert.DoesNotContain("_filler", error.Message);
    }

    /// <summary>A sign that is the only one of a significand and stands at its right end is not called a second one: the message
    /// names the symbol and its position.</summary>
    [Fact]
    public void ASignAtTheRightOfASignificand_IsNamedByItsPosition()
    {
        var error = Assert.Single(Errors(Program("01 A PIC 9.9-E+99.")));
        Assert.Equal("COBOL1658", error.Code);
        Assert.Contains("'-' at symbol position 4", error.Message);
    }

    /// <summary>A capacity beyond the limit of every integer operand is one fault with one message.</summary>
    [Fact]
    public void ACapacityBeyondEveryIntegerOperand_IsReportedOnce()
    {
        var error = Assert.Single(Errors(Program("01 T.", "   02 E PIC X OCCURS DYNAMIC TO 99999999999.")));
        Assert.Equal("COBOL2427", error.Code);
        Assert.Contains("99999999999", error.Message);
    }

    private static string Program(params string[] entries) => string.Join("\n",
        [.. new[] { "IDENTIFICATION DIVISION.", "PROGRAM-ID. CLMSG.", "DATA DIVISION.", "WORKING-STORAGE SECTION." }
            .Concat(entries).Concat(["PROCEDURE DIVISION.", "    STOP RUN."]).Select(line => "       " + line)]);

    private static IReadOnlyList<Diagnostic> Errors(string program)
    {
        string dir = ScratchDirectory.Create("clausemsg");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, program);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.False(r.Success);
            return [.. r.Diagnostics.Errors()];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
