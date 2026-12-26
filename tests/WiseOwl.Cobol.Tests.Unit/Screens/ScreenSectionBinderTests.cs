// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The syntax rules of the screen description entry and its clauses (docs/rearchitecture/DESIGN-screen-facility.md sections 2.2, 2.3
/// and 2.6): each rule refuses its violation with its own diagnostic and the rule of the edition in force (2002 numbers the entry
/// 13.15 and the clauses 13.16.n; 2014 and 2023 13.17 and 13.18.n). At COBOL-85 the same source draws the gate of the SCREEN SECTION
/// and none of these.
/// </summary>
public sealed class ScreenSectionBinderTests
{
    private static CompilerDriver.Result Check(int edition, string data, string screen, string statement = "CONTINUE") =>
        CheckSource(edition, string.Join("\n",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. SCRBIND.", "DATA DIVISION.", "WORKING-STORAGE SECTION.", data,
            "SCREEN SECTION.", screen, "PROCEDURE DIVISION.", $"    {statement}", "    STOP RUN.") + "\n");

    private static CompilerDriver.Result CheckSource(int edition, string source)
    {
        string dir = ScratchDirectory.Create("screenbind");
        try
        {
            string path = Path.Combine(dir, "SCRBIND.cob");
            File.WriteAllText(path, source);
            return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), CheckOnly: true,
                SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string Data = "01 WS-A PIC X(5).\n01 WS-N PIC 9(3).\n01 WS-S PIC S9(3).\n01 WS-T.\n  02 WS-E PIC X(4) OCCURS 3 TIMES.\n01 WS-P PIC X(2).";

    /// <summary>Each row: the code, the screen entries, and the rule the message cites at 2002, 2014 and 2023.</summary>
    public static TheoryData<string, string, string, string, string> Refusals => new()
    {
        // §2023:8.5.1.3.2: "level-numbers for records start at 1", and the items immediately subordinate to a group have
        // "numerically equal level-numbers" (COBOL2771, the rule of every level-number hierarchy).
        { "COBOL2771", "05 F1 PIC X(5) FROM WS-A.", "§2002:8.5.1.2.1", "§2014:8.5.1.2.1", "§2023:8.5.1.3.2" },
        { "COBOL2771", "01 S1.\n  05 F1 LINE 1 PIC X(5) FROM WS-A.\n  03 F2 LINE 2 PIC X(5) FROM WS-A.", "§2002:8.5.1.2.1", "§2014:8.5.1.2.1", "§2023:8.5.1.3.2" },
        // §2023:13.17.3 SR2: GLOBAL on a level 1 entry with a screen-name.
        { "COBOL9772", "01 S1.\n  02 F1 GLOBAL PIC X(5) FROM WS-A.", "§2002:13.15.2 SR2", "§2014:13.17.2 SR2", "§2023:13.17.3 SR2" },
        // §2023:13.17.2 format 1: a group has no PICTURE and no BLANK LINE.
        { "COBOL9773", "01 S1 PIC X(5).\n  02 F1 PIC X(5) FROM WS-A.", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        { "COBOL9773", "01 S1 BLANK LINE.\n  02 F1 PIC X(5) FROM WS-A.", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        // §2023:13.17.2 format 2: FROM and TO, USING, VALUE are alternatives.
        { "COBOL9774", "01 S1.\n  02 F1 PIC X(5) FROM WS-A USING WS-A.", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        { "COBOL9774", "01 S1.\n  02 F1 PIC X(5) TO WS-A VALUE \"ABCDE\".", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        // §2023:13.17.3 SR7: a PICTURE alone, or attributes alone, is none of the combinations.
        { "COBOL9775", "01 S1.\n  02 F1 PIC X(5).", "§2002:13.15.2 SR7", "§2014:13.17.2 SR7", "§2023:13.17.3 SR7" },
        { "COBOL9775", "01 S1.\n  02 F1 LINE 2 COLUMN 3 HIGHLIGHT.", "§2002:13.15.2 SR7", "§2014:13.17.2 SR7", "§2023:13.17.3 SR7" },
        { "COBOL9775", "01 S1.\n  02 F1 VALUE 123.", "§2002:13.15.2 SR7", "§2014:13.17.2 SR7", "§2023:13.17.3 SR7" },
        // §2023:13.17.3 SR10 (2002: GR3): a clause that is enough for SR7 does not replace the PICTURE clause of an item with content.
        { "COBOL9820", "01 S1.\n  02 F1 BELL VALUE 123.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        { "COBOL9820", "01 S1.\n  02 F1 ERASE EOL VALUE 123.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        { "COBOL9820", "01 S1.\n  02 F1 BLANK LINE VALUE 123.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        { "COBOL9820", "01 S1.\n  02 F1 BELL FROM WS-A.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        { "COBOL9820", "01 S1.\n  02 F1 BELL TO WS-A.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        { "COBOL9820", "01 S1.\n  02 F1 ERASE EOS USING WS-A.", "§2002:13.15.3 GR3", "§2014:13.17.2 SR10", "§2023:13.17.3 SR10" },
        // §2023:13.17.3 SR8.
        { "COBOL9776", "01 S1.\n  02 F1 PIC X(5) USING WS-A FULL JUSTIFIED.", "§2002:13.15.2 SR8", "§2014:13.17.2 SR8", "§2023:13.17.3 SR8" },
        // §2023:13.17.3 SR9: "If the LOCALE phrase of the PICTURE clause is specified, the SIGN clause shall not be specified."
        { "COBOL9777", "01 S1.\n  02 F1 PIC +9(3) LOCALE SIZE IS 5 SIGN IS LEADING SEPARATE FROM WS-N.", "§2002:13.15.2 SR9", "§2014:13.17.2 SR9", "§2023:13.17.3 SR9" },
        // The general format has each clause once, and HIGHLIGHT or LOWLIGHT.
        { "COBOL9778", "01 S1.\n  02 F1 PIC X(5) FROM WS-A BELL BELL.", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        { "COBOL9778", "01 S1.\n  02 F1 PIC X(5) FROM WS-A HIGHLIGHT LOWLIGHT.", "§2002:13.15.1", "§2014:13.17.1", "§2023:13.17.2" },
        // §2023:13.18.60.3 SR17 (2002: SR16).
        { "COBOL9779", "01 S1.\n  02 F1 PIC 9(3) USAGE BINARY FROM WS-N.", "§2002:13.16.58.2 SR16", "§2014:13.18.60.2 SR17", "§2023:13.18.60.3 SR17" },
        // §2023:13.18.63.3 SR15 (2002: SR13; 2014: SR14).
        { "COBOL9780", "01 S1.\n  02 F1 PIC X(5) VALUE SPACES.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        // The rule speaks of a usage that is specified, by the entry or a group above it, and names the one class of literal it
        // takes: neither a numeric nor a boolean literal is of that class.
        { "COBOL9780", "01 S1.\n  02 F1 PIC X(5) USAGE DISPLAY VALUE N\"ABCDE\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 PIC N(5) USAGE NATIONAL VALUE \"ABCDE\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 PIC 9(2) USAGE DISPLAY VALUE 12.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 PIC 9(2) USAGE NATIONAL VALUE 12.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 G1 USAGE DISPLAY.\n    03 F1 PIC 9(2) VALUE 12.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 PIC X(2) USAGE DISPLAY VALUE 12.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 USAGE DISPLAY VALUE 12.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 PIC 1(2) USAGE DISPLAY VALUE B\"10\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 USAGE NATIONAL VALUE B\"10\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        // The format of the clause is format 1, one literal.
        { "COBOL9780", "01 S1.\n  02 F1 VALUE \"A\" \"B\".", "§2002:13.16.61.1", "§2014:13.18.63.1", "§2023:13.18.63.2" },
        { "COBOL9780", "01 S1.\n  02 F1 VALUE \"A\" THRU \"B\".", "§2002:13.16.61.1", "§2014:13.18.63.1", "§2023:13.18.63.2" },
        { "COBOL9780", "01 S1.\n  02 F1 VALUE \"A\" WHEN SET TO FALSE IS \"B\".", "§2002:13.16.61.1", "§2014:13.18.63.1", "§2023:13.18.63.2" },
        // An entry with no usage specified takes the literal of its category, by the rules of every VALUE clause.
        { "COBOL5982", "01 S1.\n  02 F1 PIC X(5) VALUE B\"101\".", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4" },
        { "COBOL0898", "01 S1.\n  02 F1 PIC N(5) VALUE \"ABCDE\".", "§2002:13.16.61.2 SR5", "§2014:13.18.63.2 SR5", "§2023:13.18.63.3 SR5" },
        { "COBOL1657", "01 S1.\n  02 F1 PIC 9(2) VALUE \"12\".", "§2002:13.16.61.2 SR2", "§2014:13.18.63.2 SR2", "§2023:13.18.63.3 SR2" },
        { "COBOL1657", "01 S1.\n  02 F1 PIC X(3) VALUE 123.", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4" },
        { "COBOL1740", "01 S1.\n  02 F1 PIC X(2) VALUE \"ABC\".", "§2002:13.16.61.2 SR4", "§2014:13.18.63.2 SR4", "§2023:13.18.63.3 SR4" },
        { "COBOL1625", "01 S1.\n  02 F1 PIC 9(2) VALUE 123.", "§2002:13.16.61.2 SR2", "§2014:13.18.63.2 SR2", "§2023:13.18.63.3 SR2" },
        { "COBOL1625", "01 S1.\n  02 F1 PIC 9(2) VALUE -1.", "§2002:13.16.61.2 SR3", "§2014:13.18.63.2 SR3", "§2023:13.18.63.3 SR3" },
        { "COBOL9780", "01 S1 USAGE NATIONAL.\n  02 F1 VALUE \"ABCDE\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 USAGE DISPLAY VALUE N\"ABCDE\".", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        { "COBOL9780", "01 S1.\n  02 F1 VALUE SPACES.", "§2002:13.16.61.2 SR13", "§2014:13.18.63.2 SR14", "§2023:13.18.63.3 SR15" },
        // §2023:13.18.35.3 SR12 and §2023:13.18.14.3 SR12: an elementary unsigned integer data item.
        { "COBOL9781", "01 S1.\n  02 F1 LINE WS-A PIC X(5) FROM WS-A.", "§2002:13.16.33.2 SR12", "§2014:13.18.35.2 SR12", "§2023:13.18.35.3 SR12" },
        { "COBOL9781", "01 S1.\n  02 F1 COLUMN WS-S PIC X(5) FROM WS-A.", "§2002:13.16.14.2 SR12", "§2014:13.18.14.2 SR12", "§2023:13.18.14.3 SR12" },
        // §2023:13.18.35.3 SR13 and §2023:13.18.14.3 SR13.
        { "COBOL9782", "01 S1.\n  02 F1 LINE PLUS 1 PIC X(5) FROM WS-A.", "§2002:13.16.33.2 SR13", "§2014:13.18.35.2 SR13", "§2023:13.18.35.3 SR13" },
        { "COBOL9782", "01 S1.\n  02 F1 COLUMN + 2 PIC X(5) FROM WS-A.", "§2002:13.16.14.2 SR13", "§2014:13.18.14.2 SR13", "§2023:13.18.14.3 SR13" },
        // §2023:13.18.23.3 SR1 and §2023:13.18.4.3 SR1.
        { "COBOL9783", "01 S1.\n  02 F1 FOREGROUND-COLOR WS-A PIC X(5) FROM WS-A.", "§2002:13.16.21.2 SR1", "§2014:13.18.23.2 SR1", "§2023:13.18.23.3 SR1" },
        { "COBOL9783", "01 S1.\n  02 F1 BACKGROUND-COLOR WS-S PIC X(5) FROM WS-A.", "§2002:13.16.4.2 SR1", "§2014:13.18.4.2 SR1", "§2023:13.18.4.3 SR1" },
        // §2023:13.18.23.3 SR2 and §2023:13.18.4.3 SR2.
        { "COBOL9784", "01 S1.\n  02 F1 FOREGROUND-COLOR 8 PIC X(5) FROM WS-A.", "§2002:13.16.21.2 SR2", "§2014:13.18.23.2 SR2", "§2023:13.18.23.3 SR2" },
        { "COBOL9784", "01 S1.\n  02 F1 BACKGROUND-COLOR 9 PIC X(5) FROM WS-A.", "§2002:13.16.4.2 SR2", "§2014:13.18.4.2 SR2", "§2023:13.18.4.3 SR2" },
        // §2023:13.18.25.3 SR2: an alphabetic item takes no numeric sender.
        { "COBOL9785", "01 S1.\n  02 F1 PIC A(3) FROM WS-N.", "§2002:13.16.23.2 SR2", "§2014:13.18.25.2 SR2", "§2023:13.18.25.3 SR2" },
        // §2023:13.18.56.3 SR1: an alphabetic item is no sender for a numeric receiver.
        { "COBOL9786", "01 S1.\n  02 F1 PIC A(3) TO WS-N.", "§2002:13.16.54.2 SR1", "§2014:13.18.56.2 SR1", "§2023:13.18.56.3 SR1" },
        // §2023:13.18.38.3 SR11 (2002: SR10).
        { "COBOL9789", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(4) OCCURS 1 TO 3 TIMES VALUE \"ABCD\".", "§2002:13.16.36.2 SR10", "§2014:13.18.38.2 SR11", "§2023:13.18.38.3 SR11" },
        // The refused clause leaves the number of occurrences unknown, so SR13 is not asked of the operand's (kb/Work PB9846), of the
        // entry's own clause and of a group's.
        { "COBOL9789", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(4) OCCURS 3 TIMES INDEXED BY SX FROM WS-E.", "§2002:13.16.36.2 SR10", "§2014:13.18.38.2 SR11", "§2023:13.18.38.3 SR11" },
        { "COBOL9789", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 G1 LINE PLUS 1 OCCURS 3 TIMES INDEXED BY SX.\n    03 F1 PIC X(4) USING WS-E.", "§2002:13.16.36.2 SR10", "§2014:13.18.38.2 SR11", "§2023:13.18.38.3 SR11" },
        // §2023:13.18.38.3 SR13 (2002: SR12): the operand's table has the screen item's dimensions.
        { "COBOL9791", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(4) OCCURS 2 TIMES FROM WS-E.", "§2002:13.16.36.2 SR12", "§2014:13.18.38.2 SR13", "§2023:13.18.38.3 SR13" },
        { "COBOL9791", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(5) OCCURS 3 TIMES FROM WS-A.", "§2002:13.16.36.2 SR12", "§2014:13.18.38.2 SR13", "§2023:13.18.38.3 SR13" },
        // §2023:13.18.38.3 SR14 and SR15 (2002: SR13 and SR14).
        { "COBOL9792", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 COLUMN 5 PIC X(4) OCCURS 3 TIMES FROM WS-E.", "§2002:13.16.36.2 SR13", "§2014:13.18.38.2 SR14", "§2023:13.18.38.3 SR14" },
        { "COBOL9792", "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE 5 PIC X(4) OCCURS 3 TIMES FROM WS-E.", "§2002:13.16.36.2 SR14", "§2014:13.18.38.2 SR15", "§2023:13.18.38.3 SR15" },
    };

    [Theory]
    [MemberData(nameof(Refusals))]
    public void ARuleRefusesItsViolation_WithTheRuleOfTheEditionInForce(string code, string screen, string y2002, string y2014, string y2023)
    {
        foreach (var (edition, rule) in new[] { (2002, y2002), (2014, y2014), (2023, y2023) })
        {
            var result = Check(edition, Data, screen);
            Assert.False(result.Success, $"{edition}: accepted\n{screen}");
            Assert.True(result.Diagnostics.Errors().Any(e => e.Code == code && e.ToString().Contains(rule, StringComparison.Ordinal)),
                $"{edition}: no {code} citing {rule}\n{string.Join("\n", result.Diagnostics.Errors())}");
            // One violation, one diagnostic.
            Assert.True(result.Diagnostics.Errors().Count == 1, $"{edition}: {result.Diagnostics.Errors().Count} diagnostics\n{string.Join("\n", result.Diagnostics.Errors())}");
        }
    }

    /// <summary>The number of dimensions of a screen table with a refused OCCURS clause is known, so an operand of another number of
    /// dimensions is still refused by §2023:13.18.38.3 SR13, and the message states no number of occurrences.</summary>
    [Fact]
    public void ARefusedOccursClauseStillHasItsDimension()
    {
        var result = Check(2023, Data, "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(5) OCCURS 3 TIMES INDEXED BY SX FROM WS-A.");
        Assert.Equal(2, result.Diagnostics.Errors().Count);
        Assert.Single(result.Diagnostics.Errors(), e => e.Code == "COBOL9789");
        Assert.Contains("in a table of one dimension, and 'WS-A'", Assert.Single(result.Diagnostics.Errors(), e => e.Code == "COBOL9791").Message, StringComparison.Ordinal);
    }

    /// <summary>A record with a refused entry has no positions the program wrote, so a DISPLAY of it draws no overlap warning
    /// (COBOL9795; kb/Work PB9846): an OCCURS clause whose occurrences stay on one position (§2023:13.18.38.3 SR15), an integer of zero
    /// (§2023:5.5 SR1) in the COLUMN clause and in the OCCURS clause, which stays format 1 (SR11), and an entry that has no place in the record (§2023:13.18.33.3 SR6).</summary>
    [Theory]
    [InlineData("COBOL9792", "02 F1 LINE 2 PIC X(4) OCCURS 3 TIMES FROM WS-E.")]
    [InlineData("COBOL2386", "02 F1 LINE 2 COLUMN 1 PIC X(4) FROM WS-P.\n  02 F2 COLUMN PLUS 0 PIC X(4) FROM WS-P.")]
    [InlineData("COBOL2386", "02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE PLUS 1 PIC X(4) OCCURS 0 TIMES FROM WS-E.")]
    [InlineData("COBOL1746", "02 F1 LINE 2 COLUMN 1 PIC X(5) FROM WS-A.\n  77 F2 LINE 3.\n  02 F3 LINE 2 COLUMN 1 PIC X(5) FROM WS-A.")]
    public void ARecordWithARefusedEntryDrawsNoOverlapWarning(string code, string entries)
    {
        var result = Check(2023, Data, "01 S1.\n  " + entries, "DISPLAY S1");
        Assert.Equal(code, Assert.Single(result.Diagnostics.Errors()).Code);
        Assert.DoesNotContain(result.Diagnostics.Warnings(), w => w.Code == "COBOL9795");
    }

    /// <summary>COBOL-85 has no screen section: the section's gate is the one report, and no rule of a later edition is asked of
    /// its entries.</summary>
    [Theory]
    [MemberData(nameof(Refusals))]
    public void At85_TheSameSourceDrawsOnlyTheGateOfTheSection(string code, string screen, string y2002, string y2014, string y2023)
    {
        _ = (y2002, y2014);
        var result = Check(85, Data, screen);
        Assert.Contains(result.Diagnostics.Errors(), e => e.Code == "COBOL0900" && e.Message.Contains("the SCREEN SECTION", StringComparison.Ordinal));
        Assert.DoesNotContain(result.Diagnostics.Errors(), e => e.Code == code || e.ToString().Contains(y2023, StringComparison.Ordinal));
    }

    /// <summary>§2023:13.18.33.3 SR6: "Screen description entries shall have level-numbers 1 through 49." The rule of the
    /// level-number clause is the one report (COBOL1746); §2023:13.17.3 SR5 states the same range for the entry and adds none.</summary>
    [Theory]
    [InlineData(2002, "§2002:13.16.31.2 SR6")]
    [InlineData(2014, "§2014:13.18.33.2 SR6")]
    [InlineData(2023, "§2023:13.18.33.3 SR6")]
    public void ALevelNumberAbove49IsRefusedOnce(int edition, string rule)
    {
        var result = Check(edition, Data, "01 S1.\n  50 F1 PIC X(5) FROM WS-A.");
        var only = Assert.Single(result.Diagnostics.Errors());
        Assert.Equal("COBOL1746", only.Code);
        Assert.Contains(rule, only.ToString(), StringComparison.Ordinal);
    }

    /// <summary>The same rule refuses level 66, 77 and 88 in the screen section, and it is the one report: the entry has no
    /// place in the record, and the entry written before it stays the elementary item or the group it was written as.</summary>
    [Theory]
    [InlineData("01 S1.\n  05 F1 LINE 1 COLUMN 1 PIC X(2) USING WS-P.\n  88 SC-A VALUE \"AB\".")]
    [InlineData("01 S1.\n  05 F1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.\n77 F2 PIC X(5) FROM WS-A.")]
    [InlineData("01 S1.\n  05 G1 LINE 1.\n    88 F2 VALUE \"AB\".\n    10 F3 COLUMN 1 PIC X(5) FROM WS-A.")]
    [InlineData("77 F0 PIC X(5) FROM WS-A.\n01 S1.\n  05 F1 LINE 1 COLUMN 1 PIC X(5) FROM WS-A.")]
    [InlineData("77 F0 PIC X(5) FROM WS-A.")]
    public void AnEntryAtALevelNumberOfAnotherSectionIsRefusedOnce(string screen)
    {
        foreach (var (edition, rule) in new[] { (2002, "§2002:13.16.31.2 SR6"), (2014, "§2014:13.18.33.2 SR6"), (2023, "§2023:13.18.33.3 SR6") })
        {
            var result = Check(edition, Data, screen);
            Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL1746"
                && result.Diagnostics.Errors()[0].ToString().Contains(rule, StringComparison.Ordinal), $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    /// <summary>A statement and a condition that name the refused entry are that report's consequence: the level-number rule
    /// (§2023:13.18.33.3 SR6) is still the one diagnostic.</summary>
    [Theory]
    [InlineData("  88 SC-A VALUE \"AB\".", "IF SC-A DISPLAY \"COND\" END-IF")]
    [InlineData("77 SC-A LINE 2 COLUMN 1 VALUE \"AB\".", "DISPLAY SC-A AT LINE 3\n    ACCEPT SC-A\n    SET SC-A ATTRIBUTE BELL ON")]
    public void AReferenceToAnEntryRefusedByItsLevelNumberReportsNothingMore(string refused, string statements)
    {
        foreach (var edition in new[] { 2002, 2014, 2023 })
        {
            string source = string.Join("\n",
                "IDENTIFICATION DIVISION.", "PROGRAM-ID. SCRL.", "DATA DIVISION.", "WORKING-STORAGE SECTION.", "01 WS-P PIC X(2).",
                "SCREEN SECTION.", "01 S1.", "  05 F1 LINE 1 COLUMN 1 PIC X(2) USING WS-P.", refused,
                "PROCEDURE DIVISION.", "    DISPLAY F1", "    " + statements, "    STOP RUN.") + "\n";
            var result = CheckSource(edition, source);
            Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL1746",
                $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    /// <summary>§2023:13.9.3 SR1: "Within a class definition, the screen section may be specified only in a factory definition or an
    /// instance definition, but not in a method definition." The section is the one report (COBOL1519); the statements of the
    /// method that name its entries are that report's consequence.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AScreenSectionInAMethodIsRefusedOnce(int edition)
    {
        string source = string.Join("\n",
            "IDENTIFICATION DIVISION.", "CLASS-ID. SCRC.", "IDENTIFICATION DIVISION.", "OBJECT.", "PROCEDURE DIVISION.",
            "IDENTIFICATION DIVISION.", "METHOD-ID. SHOW.", "DATA DIVISION.", "SCREEN SECTION.", "01 MS.",
            "  05 MF LINE 1 COLUMN 1 VALUE \"IN METHOD\".", "PROCEDURE DIVISION.", "    DISPLAY MS", "    DISPLAY MF AT LINE 2",
            "    SET MF ATTRIBUTE BELL ON", "    GOBACK.", "END METHOD SHOW.", "END OBJECT.", "END CLASS SCRC.") + "\n";
        var result = CheckSource(edition, source);
        Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL1519",
            string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>§2023:13.18.63.3 SR15: "In the screen section, literal-1 shall be an alphanumeric literal if usage display is
    /// specified or a national literal if usage national is specified." With no USAGE clause in the hierarchy the literal is the one
    /// of the item's category: "a PICTURE clause and a VALUE clause with a numeric literal", "a VALUE clause specifying an
    /// alphanumeric, boolean, or national literal" (§2023:13.17.3 SR7), and a literal without a PICTURE clause implies its picture
    /// (§2023:13.17.3 SR10; a general rule in 2002, §2002:13.15.3 GR3). So each of these entries is legal.</summary>
    [Theory]
    [InlineData("02 F1 LINE 1 COLUMN 1 VALUE N\"ABC\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC N(3) VALUE N\"ABC\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 USAGE NATIONAL VALUE N\"ABC\".")]
    [InlineData("02 G1 USAGE NATIONAL.\n    03 F1 LINE 1 COLUMN 1 VALUE N\"ABC\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 VALUE \"ABC\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC X(3) USAGE DISPLAY VALUE \"ABC\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC 9(2) VALUE 12.")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC S9(2) SIGN LEADING SEPARATE VALUE -12.")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC 1(2) VALUE B\"10\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 BELL VALUE B\"10\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 BELL.")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC ZZ9 USAGE DISPLAY VALUE \" 12\".")]
    [InlineData("02 F1 LINE 1 COLUMN 1 PIC ZZ9 USAGE NATIONAL VALUE N\" 12\".")]
    [InlineData("02 G1 USAGE NATIONAL.\n    03 F1 LINE 1 COLUMN 1 PIC X(3) USAGE DISPLAY VALUE \"ABC\".")]
    public void AValueLiteralOfTheUsageThatIsSpecifiedOrImpliedIsAccepted(string entry)
    {
        foreach (var edition in new[] { 2002, 2014, 2023 })
        {
            var result = Check(edition, Data, "01 S1.\n  " + entry);
            Assert.True(result.Diagnostics.Errors().Count == 0, $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    /// <summary>§2023:13.18.63.3 SR15 NOTE 4: "Where a numeric literal is used for a numeric-edited data item, after conversion it is
    /// treated as though it were an alphanumeric or national literal according to the specified usage." The numeric literal of such
    /// an item is COBOL-2023's (SR6): in 2002 and 2014 its VALUE literal is of the class of its usage (§2002:13.16.61.2 SR4,
    /// §2014:13.18.63.2 SR4).</summary>
    [Theory]
    [InlineData("PIC ZZ9 VALUE 12")]
    [InlineData("PIC ZZ9 USAGE DISPLAY VALUE 12")]
    [InlineData("PIC ZZ9 USAGE NATIONAL VALUE 12")]
    public void ANumericLiteralOfANumericEditedItemIsAcceptedFrom2023(string clauses)
    {
        string screen = $"01 S1.\n  02 F1 LINE 1 COLUMN 1 {clauses}.";
        Assert.Empty(Check(2023, Data, screen).Diagnostics.Errors());
        foreach (var edition in new[] { 2002, 2014 })
            Assert.Equal("COBOL0900", Assert.Single(Check(edition, Data, screen).Diagnostics.Errors()).Code);
    }

    /// <summary>§2023:13.17.3 SR10 and §2014:13.17.2 SR10: a zero-length literal implies no PICTURE clause. COBOL-2002 has no zero-length
    /// literal, and the gate of the literal is the one report.</summary>
    [Theory]
    [InlineData(2002, "COBOL0900")]
    [InlineData(2014, "COBOL9820")]
    [InlineData(2023, "COBOL9820")]
    public void AZeroLengthLiteralImpliesNoPicture(int edition, string code)
    {
        foreach (string clauses in new[] { "VALUE \"\"", "BELL VALUE \"\"" })
            Assert.Equal(code, Assert.Single(Check(edition, Data, $"01 S1.\n  02 F1 {clauses}.").Diagnostics.Errors()).Code);
    }

    /// <summary>§2023:13.18.52.3 SR1: "The SIGN clause may be specified only for: a numeric data or screen description entry whose
    /// picture character-string contains the symbol 'S'" (2002: §2002:13.16.50.2 SR1; 2014: §2014:13.18.52.2 SR1). The rule is the
    /// data description entry's, with its diagnostic.</summary>
    [Theory]
    [InlineData("PIC X(5) SIGN IS LEADING SEPARATE FROM WS-A")]
    [InlineData("PIC 9(3) SIGN IS TRAILING FROM WS-N")]
    [InlineData("PIC ZZ9 SIGN IS LEADING FROM WS-N")]
    public void ASignClauseOnAnItemWithoutAnSIsRefused(string clauses)
    {
        foreach (var (edition, rule) in new[] { (2002, "§2002:13.16.50.2 SR1"), (2014, "§2014:13.18.52.2 SR1"), (2023, "§2023:13.18.52.3 SR1") })
        {
            var result = Check(edition, Data, $"01 S1.\n  02 F1 {clauses}.");
            var only = Assert.Single(result.Diagnostics.Errors());
            Assert.Equal("COBOL2422", only.Code);
            Assert.Contains(rule, only.ToString(), StringComparison.Ordinal);
        }
    }

    /// <summary>§2023:13.18.38.3 SR12 (2002: SR11): two dimensions at most.</summary>
    [Theory]
    [InlineData(2002, "§2002:13.16.36.2 SR11")]
    [InlineData(2014, "§2014:13.18.38.2 SR12")]
    [InlineData(2023, "§2023:13.18.38.3 SR12")]
    public void AThirdDimensionIsRefused(int edition, string rule)
    {
        var result = Check(edition, Data,
            "01 S1.\n  02 FILLER LINE 1 VALUE \"T\".\n  02 G1 LINE PLUS 1 OCCURS 2 TIMES.\n    03 G2 LINE PLUS 1 OCCURS 2 TIMES.\n      04 F1 COLUMN PLUS 1 PIC X OCCURS 2 TIMES VALUE \"A\".");
        Assert.True(result.Diagnostics.Errors().Any(e => e.Code == "COBOL9790" && e.ToString().Contains(rule, StringComparison.Ordinal)),
            string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>"Literal-1 shall not be a zero-length literal" (§2014:13.18.25.2 SR5) begins with COBOL-2014; §2002:13.16.23.2 has
    /// no such rule.</summary>
    [Theory]
    [InlineData(2014, "§2014:13.18.25.2 SR5")]
    [InlineData(2023, "§2023:13.18.25.3 SR5")]
    public void AZeroLengthLiteralInFromIsRefusedFrom2014(int edition, string rule)
    {
        var result = Check(edition, Data, "01 S1.\n  02 F1 PIC X(5) FROM \"\".");
        Assert.True(result.Diagnostics.Errors().Any(e => e.Code == "COBOL9788" && e.ToString().Contains(rule, StringComparison.Ordinal)),
            string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>"Identifier-1 shall not be a variable-length group" (§2014:13.18.25.2 SR4, §2014:13.18.56.2 SR2, §2014:13.18.61.2
    /// SR3): a group with a dynamic-length elementary item subordinate to it (§2023:8.5.1.12). COBOL-2002 has no such item and no
    /// such rule.</summary>
    [Theory]
    [InlineData("FROM", 2014, "§2014:13.18.25.2 SR4")]
    [InlineData("FROM", 2023, "§2023:13.18.25.3 SR4")]
    [InlineData("TO", 2014, "§2014:13.18.56.2 SR2")]
    [InlineData("TO", 2023, "§2023:13.18.56.3 SR2")]
    [InlineData("USING", 2014, "§2014:13.18.61.2 SR3")]
    [InlineData("USING", 2023, "§2023:13.18.61.3 SR3")]
    public void AVariableLengthGroupOperandIsRefusedFrom2014(string clause, int edition, string rule)
    {
        var result = Check(edition, Data + "\n01 WS-V.\n  02 WS-C PIC 9.\n  02 WS-D PIC X DYNAMIC LENGTH LIMIT 10.",
            $"01 S1.\n  02 F1 PIC X(6) {clause} WS-V.");
        Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL9787"
            && result.Diagnostics.Errors()[0].ToString().Contains(rule, StringComparison.Ordinal), string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>"Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage section" (§2023:13.18.25.3
    /// SR1 of FROM, §2023:13.18.56.3 SR2 of TO, §2023:13.18.61.3 SR3 of USING), and for LINE, COLUMN and the colors "described in
    /// the file, working-storage, local-storage, or linkage section as an (elementary) unsigned integer data item"
    /// (§2023:13.18.35.3 SR12, §2023:13.18.14.3 SR12, §2023:13.18.23.3 SR1, §2023:13.18.4.3 SR1). A screen item is defined in the
    /// screen section, so the clause's own rule refuses it, once.</summary>
    [Theory]
    [InlineData("PIC X(5) FROM F0", "COBOL9787", "§2002:13.16.23.2 SR1", "§2014:13.18.25.2 SR1", "§2023:13.18.25.3 SR1")]
    [InlineData("PIC X(5) TO F0", "COBOL9787", "§2002:13.16.54.2 SR2", "§2014:13.18.56.2 SR2", "§2023:13.18.56.3 SR2")]
    [InlineData("PIC X(5) USING F0", "COBOL9787", "§2002:13.16.59.2 SR3", "§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3")]
    [InlineData("PIC X(5) USING F0 OF S1", "COBOL9787", "§2002:13.16.59.2 SR3", "§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3")]
    [InlineData("LINE F0 PIC X(5) FROM WS-A", "COBOL9781", "§2002:13.16.33.2 SR12", "§2014:13.18.35.2 SR12", "§2023:13.18.35.3 SR12")]
    [InlineData("LINE 2 COLUMN F0 PIC X(5) FROM WS-A", "COBOL9781", "§2002:13.16.14.2 SR12", "§2014:13.18.14.2 SR12", "§2023:13.18.14.3 SR12")]
    [InlineData("LINE 2 FOREGROUND-COLOR F0 PIC X(5) FROM WS-A", "COBOL9783", "§2002:13.16.21.2 SR1", "§2014:13.18.23.2 SR1", "§2023:13.18.23.3 SR1")]
    [InlineData("LINE 2 BACKGROUND-COLOR F0 PIC X(5) FROM WS-A", "COBOL9783", "§2002:13.16.4.2 SR1", "§2014:13.18.4.2 SR1", "§2023:13.18.4.3 SR1")]
    public void AScreenItemAsTheIdentifierOfAClauseIsRefusedByTheClausesRule(string clauses, string code, string y2002, string y2014, string y2023)
    {
        foreach (var (edition, rule) in new[] { (2002, y2002), (2014, y2014), (2023, y2023) })
        {
            var result = Check(edition, Data, $"01 S1.\n  02 F0 LINE 1 PIC 9(2) FROM WS-N.\n  02 F1 {clauses}.");
            Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == code
                && result.Diagnostics.Errors()[0].ToString().Contains(rule, StringComparison.Ordinal), $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    /// <summary>The same rule refuses an item described in another section: a sum counter of the report section, the PAGE-COUNTER
    /// of a report, and at COBOL-2002 an item of the communication section (the rule's list of sections is the same in
    /// §2002:13.16.54.2 SR2, §2014:13.18.56.2 SR2 and §2023:13.18.56.3 SR2, and so are the lists of FROM and USING).</summary>
    [Theory]
    [InlineData("FROM", "RS-T", "§2002:13.16.23.2 SR1", "§2014:13.18.25.2 SR1", "§2023:13.18.25.3 SR1")]
    [InlineData("TO", "RS-T", "§2002:13.16.54.2 SR2", "§2014:13.18.56.2 SR2", "§2023:13.18.56.3 SR2")]
    [InlineData("USING", "RS-T", "§2002:13.16.59.2 SR3", "§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3")]
    [InlineData("TO", "PAGE-COUNTER", "§2002:13.16.54.2 SR2", "§2014:13.18.56.2 SR2", "§2023:13.18.56.3 SR2")]
    [InlineData("FROM", "PAGE-COUNTER", "§2002:13.16.23.2 SR1", "§2014:13.18.25.2 SR1", "§2023:13.18.25.3 SR1")]
    [InlineData("USING", "PAGE-COUNTER", "§2002:13.16.59.2 SR3", "§2014:13.18.61.2 SR3", "§2023:13.18.61.3 SR3")]
    public void AnItemOfTheReportSectionIsNoOperand(string clause, string operand, string y2002, string y2014, string y2023)
    {
        foreach (var (edition, rule) in new[] { (2002, y2002), (2014, y2014), (2023, y2023) })
        {
            string source = string.Join("\n",
                "IDENTIFICATION DIVISION.", "PROGRAM-ID. SCRBIND.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.",
                "    SELECT PRT ASSIGN TO \"PF\".", "DATA DIVISION.", "FILE SECTION.", "FD PRT REPORT IS RR.",
                "WORKING-STORAGE SECTION.", "01 WS-A PIC 9(3).", "REPORT SECTION.", "RD RR CONTROL IS FINAL PAGE LIMIT 60 LINES.",
                "01 R-FOOT TYPE CONTROL FOOTING FINAL.", "  05 LINE PLUS 1.", "    10 RS-T COLUMN 1 PIC 9(3) SUM WS-A.",
                "SCREEN SECTION.", "01 S1.", $"  05 LINE 2 COLUMN 1 PIC 9(3) {clause} {operand}.",
                "PROCEDURE DIVISION.", "    STOP RUN.") + "\n";
            var result = CheckSource(edition, source);
            Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL9787"
                && result.Diagnostics.Errors()[0].ToString().Contains(rule, StringComparison.Ordinal), $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    [Theory]
    [InlineData("FROM", "§2002:13.16.23.2 SR1")]
    [InlineData("TO", "§2002:13.16.54.2 SR2")]
    [InlineData("USING", "§2002:13.16.59.2 SR3")]
    public void AnItemOfTheCommunicationSectionIsNoOperand(string clause, string rule)
    {
        string source = string.Join("\n",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. SCRBIND.", "DATA DIVISION.", "COMMUNICATION SECTION.", "CD CD-O FOR OUTPUT.",
            "01 CD-R.", "  05 CD-X PIC X(3).", "  05 FILLER PIC X(20).", "SCREEN SECTION.", "01 S1.",
            $"  05 LINE 2 COLUMN 1 PIC X(3) {clause} CD-X.", "PROCEDURE DIVISION.", "    STOP RUN.") + "\n";
        var result = CheckSource(2002, source);
        Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == "COBOL9787"
            && result.Diagnostics.Errors()[0].ToString().Contains(rule, StringComparison.Ordinal), string.Join("\n", result.Diagnostics.Errors()));
    }

    private const string Constants = "\n01 ROWN CONSTANT AS 5.\n01 CLR CONSTANT AS 3.\n01 TITLE-K CONSTANT AS \"HELLO\".\n01 NUM-K CONSTANT AS 42."
        + "\n01 ZERO-K CONSTANT AS 0.\n01 EIGHT-K CONSTANT AS 8.";

    /// <summary>"constant-name-1 may be used anywhere that a format specifies a literal of the class and category of
    /// constant-name-1" (§2023:13.10.3 SR2; §2002:13.9.2 SR2, §2014:13.10.2 SR2), and integer-n "refers to a fixed-point integer
    /// literal" (§2023:5.5 rule 1): the integers of LINE, COLUMN and the colors, the literal of VALUE and of FROM.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AConstantNameStandsWhereAClauseHasAnIntegerOrALiteral(int edition)
    {
        var result = Check(edition, Data + Constants,
            "01 S1.\n"
            + "  02 LINE ROWN COLUMN ROWN FOREGROUND-COLOR CLR BACKGROUND-COLOR ZERO-K VALUE TITLE-K.\n"
            + "  02 LINE PLUS ROWN COL MINUS CLR PIC 99 VALUE NUM-K.\n"
            + "  02 LINE NUMBER IS 9 COLUMN NUMBER IS ROWN PIC X(5) FROM TITLE-K.");
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>The constant stands for the literal, so it meets the literal's rules (§2023:13.10.4 GR1, "as if literal-1 … were
    /// written where constant-name-1 is written"): a line or column integer is not zero (§2023:5.5 rule 1, COBOL2386), a color is
    /// 0 to 7 (§2023:13.18.23.3 SR2, COBOL9784), the integer is an integer (COBOL1547), and TO and USING have no literal
    /// (COBOL9787). Each is one diagnostic.</summary>
    [Theory]
    [InlineData("LINE 0 PIC X(5) FROM WS-A", "COBOL2386")]
    [InlineData("LINE ZERO-K PIC X(5) FROM WS-A", "COBOL2386")]
    [InlineData("LINE 1 COLUMN ZERO-K PIC X(5) FROM WS-A", "COBOL2386")]
    [InlineData("LINE 1 FOREGROUND-COLOR EIGHT-K PIC X(5) FROM WS-A", "COBOL9784")]
    [InlineData("LINE 1 BACKGROUND-COLOR EIGHT-K PIC X(5) FROM WS-A", "COBOL9784")]
    [InlineData("LINE TITLE-K PIC X(5) FROM WS-A", "COBOL1547")]
    [InlineData("LINE 1 PIC X(5) TO TITLE-K", "COBOL9787")]
    [InlineData("LINE 1 PIC X(5) USING TITLE-K", "COBOL9787")]
    public void AConstantNameMeetsTheRulesOfTheLiteralItStandsFor(string clauses, string code)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var result = Check(edition, Data + Constants, $"01 S1.\n  02 F1 {clauses}.");
            Assert.True(result.Diagnostics.Errors().Count == 1 && result.Diagnostics.Errors()[0].Code == code,
                $"{edition}:\n" + string.Join("\n", result.Diagnostics.Errors()));
        }
    }

    /// <summary>The same rules admit an item of each of the four sections: the file, working-storage, local-storage and linkage
    /// sections.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnItemOfEachOfTheFourSectionsIsAnOperand(int edition)
    {
        string source = string.Join("\n",
            "IDENTIFICATION DIVISION.", "PROGRAM-ID. SCRBIND.", "ENVIRONMENT DIVISION.", "INPUT-OUTPUT SECTION.", "FILE-CONTROL.",
            "    SELECT F ASSIGN TO \"F.DAT\".", "DATA DIVISION.", "FILE SECTION.", "FD F.", "01 F-REC.", "  02 F-A PIC X(5).",
            "  02 F-N PIC 99.", "WORKING-STORAGE SECTION.", "01 WS-A PIC X(5).", "01 WS-N PIC 99.", "LOCAL-STORAGE SECTION.",
            "01 LS-A PIC X(5).", "01 LS-N PIC 99.", "LINKAGE SECTION.", "01 LK-A PIC X(5).", "01 LK-N PIC 99.", "SCREEN SECTION.",
            "01 S1.", "  02 LINE F-N COLUMN WS-N PIC X(5) FROM F-A.", "  02 LINE LS-N COLUMN LK-N PIC X(5) TO WS-A.",
            "  02 LINE 3 FOREGROUND-COLOR LS-N BACKGROUND-COLOR LK-N PIC X(5) USING LS-A.", "  02 LINE 4 PIC X(5) USING LK-A.",
            "PROCEDURE DIVISION USING LK-A LK-N.", "    STOP RUN.") + "\n";
        var result = CheckSource(edition, source);
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
    }

    /// <summary>A record that follows every rule binds with no diagnostic at the three editions: groups, FILLER, the four sources,
    /// PICTURE implied by VALUE, a numeric-edited item, a table whose operand has its dimensions, an identifier in LINE.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AConformingRecordBindsClean(int edition)
    {
        var result = Check(edition, Data + "\n01 WS-AMT PIC 9(4)V99.\n01 WS-LINE PIC 99.",
            "01 S1 GLOBAL BLANK SCREEN FOREGROUND-COLOR 7.\n"
            + "  02 FILLER LINE 1 COLUMN 1 VALUE \"TITLE\" HIGHLIGHT.\n"
            + "  02 G1 AUTO LINE WS-LINE.\n"
            + "    03 F1 COLUMN 3 PIC X(5) USING WS-A REQUIRED.\n"
            + "    03 F2 COLUMN PLUS 2 PIC 9(3) TO WS-N FULL.\n"
            + "    03 F3 COLUMN PLUS 2 PIC Z,ZZ9.99 FROM WS-AMT.\n"
            + "  02 F4 LINE PLUS 1 COLUMN 3 PIC X(4) OCCURS 3 TIMES USING WS-E.\n"
            + "  02 F5 LINE PLUS 1 PIC X(2) FROM WS-P ERASE EOL BELL.");
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        Assert.Empty(result.Diagnostics.Warnings());
    }

    /// <summary>"The remaining clauses may be specified in any order" (§2023:13.17.3 SR1; §2002:13.15.2 SR1, §2014:13.17.2 SR1), so
    /// a clause that is one word follows the identifier of a LINE or COLUMN clause, and the identifier is the operand: the only
    /// words the format has before the operand are PLUS and MINUS (§2023:13.18.35.2, §2023:13.18.14.2, format 2).</summary>
    [Theory]
    [InlineData("02 FILLER LINE WS-LINE COL WS-N LOWLIGHT VALUE \"A\".")]
    [InlineData("02 LINE 1 COL WS-N BELL VALUE \"A\".")]
    [InlineData("02 FILLER LINE WS-LINE HIGHLIGHT COL 1 VALUE \"A\".")]
    [InlineData("02 LINE 1 COL WS-N SECURE PIC X(2) USING WS-P.")]
    [InlineData("02 F1 LINE WS-LINE AUTO COLUMN WS-N FULL PIC X(5) USING WS-A.")]
    [InlineData("02 F1 LINE WS-LINE REQUIRED COLUMN WS-N UNDERLINE PIC X(5) USING WS-A.")]
    [InlineData("02 F1 LINE WS-LINE BLINK COLUMN WS-N REVERSE-VIDEO PIC X(5) FROM WS-A.")]
    [InlineData("02 FILLER LINE 1 VALUE \"T\".\n  02 F1 LINE MINUS WS-N COLUMN PLUS WS-N BELL PIC X(5) FROM WS-A.")]
    public void AOneWordClauseFollowsTheIdentifierOfLineOrColumn(string entries)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            var result = Check(edition, Data + "\n01 WS-LINE PIC 99.", "01 S1.\n  " + entries);
            Assert.True(result.Success, $"{edition}:\n{string.Join("\n", result.Diagnostics.Errors())}");
        }
    }

    /// <summary>docs/rearchitecture/DESIGN-screen-facility.md section 2.13: a numeric item with decimal places after an assumed
    /// decimal point, or with a sign and no SIGN SEPARATE, has values its field shows as asterisks; the program is legal.
    /// The message gives the character positions of the field: a separate sign has one that "is not a digit
    /// position" (§2023:13.18.52.4 GR6 a).</summary>
    [Theory]
    [InlineData("PIC 9(3)V99 USING WS-N", 5)]
    [InlineData("PIC S9(3) USING WS-S", 3)]
    [InlineData("PIC S9(3)V99 SIGN IS TRAILING SEPARATE USING WS-S", 6)]
    public void ANumericItemWhoseFieldCannotShowEveryValueDrawsAWarning(string clauses, int positions)
    {
        var result = Check(2023, Data, $"01 S1.\n  02 F1 {clauses}.");
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        Assert.Contains(result.Diagnostics.Warnings(), w => w.Code == "COBOL9796"
            && w.Message.Contains($"the field of {positions} character positions", StringComparison.Ordinal));
    }
}
