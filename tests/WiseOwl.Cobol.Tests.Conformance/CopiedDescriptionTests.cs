// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A DESCRIPTION THAT A SAME AS OR TYPE CLAUSE COPIES IS JUDGED WHERE IT STANDS. "The effect of the SAME AS clause is as though the data
/// description identified by data-name-1 had been coded in place of the SAME AS clause" (§2002:13.16.47.3 GR1, §2014:13.18.49.3 GR1,
/// §2023:13.18.49.4 GR1): a rule the source breaks too is reported at the source alone, and one that only the copy breaks at the copy. A
/// circle of the two clauses has no description to copy, in whatever unit it stands.
/// </summary>
public sealed class CopiedDescriptionTests
{
    /// <summary>The reference format's margins: an entry in area A, a line written with a leading space in area B.</summary>
    private static string Program(string text) =>
        string.Join('\n', text.ReplaceLineEndings("\n").Split('\n').Select(static l => (l.StartsWith(' ') ? "          " : "       ") + l)) + "\n";

    private static string InWorkingStorage(string data, string statements = " STOP RUN.") => Program(
        "IDENTIFICATION DIVISION.\nPROGRAM-ID. MAINP.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n" + data + "\nPROCEDURE DIVISION.\n" + statements);

    private static string[] Errors(string source, int edition) => [.. EditionHarness.CompileFull(source, edition).Errors];

    private static string SingleError(string source, int edition, string code)
    {
        string error = Assert.Single(Errors(source, edition));
        Assert.Contains(code, error, StringComparison.Ordinal);
        return error;
    }

    /// <summary>§2023:13.18.49.3 SR4 and SR3 (§2002:13.16.47.2, §2014:13.18.49.2): the description of data-name-1 and the entries subordinate
    /// to it do not name the subject again, through any number of SAME AS and TYPE clauses.</summary>
    private static readonly string[] Circles =
    [
        "01 T TYPEDEF.\n 05 A SAME AS N.\n 05 B PIC 9(3).\n01 N TYPE T.",
        "01 T TYPEDEF STRONG.\n 05 A SAME AS N.\n 05 B PIC 9(3).\n01 N TYPE T.",
        "01 T TYPEDEF.\n 05 B PIC 9(3).\n 05 A SAME AS C.\n01 C SAME AS N.\n01 N TYPE T.",
        "01 T TYPEDEF.\n 05 A SAME AS N.\n 05 B PIC 9.\n01 N.\n 05 Z PIC X.\n 05 X TYPE T.",
        "01 T TYPEDEF.\n 05 A SAME AS M.\n 05 B PIC 9.\n01 U TYPEDEF.\n 05 C SAME AS N.\n 05 D PIC X.\n01 N TYPE T.\n01 M TYPE U.",
        "01 N SAME AS D.\n01 D SAME AS N.",
    ];

    /// <summary>Every circle, in every kind of unit that has a data division, whether or not the procedure division header names an item of
    /// it: one report, the circle's.</summary>
    [Theory]
    [InlineData("interface")]
    [InlineData("subprogram")]
    [InlineData("prototype")]
    [InlineData("class")]
    [InlineData("working-storage")]
    [InlineData("local-storage")]
    public void ACircleOfSameAsAndType_IsCobol1557InEveryUnit(string unit)
    {
        const string id = "IDENTIFICATION DIVISION.\n", main = id + "PROGRAM-ID. MAINP.\nPROCEDURE DIVISION.\n STOP RUN.\nEND PROGRAM MAINP.\n";
        foreach (string circle in Circles)
            foreach (string parameter in unit.EndsWith("storage", StringComparison.Ordinal) ? new[] { "" } : ["N", "P"])
            {
                string linkage = $"DATA DIVISION.\nLINKAGE SECTION.\n{circle}\n01 P PIC X.\nPROCEDURE DIVISION USING {parameter}.\n";
                string method = $"{id}METHOD-ID. GETX.\n{linkage}", end = "END METHOD GETX.\n";
                string source = unit switch
                {
                    "interface" => $"{id}INTERFACE-ID. IFACE.\nPROCEDURE DIVISION.\n{method}{end}END INTERFACE IFACE.\n{main}",
                    "subprogram" => $"{main}{id}PROGRAM-ID. SUBP.\n{linkage} GOBACK.\nEND PROGRAM SUBP.",
                    "prototype" => $"{id}PROGRAM-ID. SUBP IS PROTOTYPE.\n{linkage}END PROGRAM SUBP.\n{main}",
                    "class" => $"{id}CLASS-ID. K INHERITS FROM BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n CLASS BASE.\n"
                        + $"{id}OBJECT.\nPROCEDURE DIVISION.\n{method} GOBACK.\n{end}END OBJECT.\nEND CLASS K.\n{main}",
                    _ => $"{id}PROGRAM-ID. MAINP.\nDATA DIVISION.\n{unit.ToUpperInvariant()} SECTION.\n{circle}\nPROCEDURE DIVISION.\n STOP RUN.",
                };
                foreach (int edition in new[] { 2002, 2014, 2023 })
                    SingleError(Program(source), edition, "COBOL1557");
            }
    }

    /// <summary>The source conforms and the copy does not, because the place counts: of the clauses above data-name-1 only USAGE and SIGN travel
    /// (§2023:13.18.49.4 GR3, GR5), and the subject has its own level and groups. The error names the copy S.</summary>
    [Theory]
    // §2023:13.18.1.3 SR1: a bit item by the GROUP-USAGE clause alone, which GR4 gives to a group subject only
    [InlineData("COBOL1942", "01 G GROUP-USAGE BIT.\n 05 E PIC 1(4) ALIGNED.\n01 S SAME AS E.")]
    [InlineData("COBOL1942", "01 G GROUP-USAGE BIT.\n 05 E PIC 1(4) ALIGNED.\n01 S SAME AS E.\n01 S2 SAME AS S.")]
    [InlineData("COBOL1942", "01 G GROUP-USAGE BIT.\n 05 E PIC 1(4) ALIGNED.\n01 H.\n 05 S SAME AS E OCCURS 3.")]
    public void AFaultOnlyTheCopyHas_IsReportedAtTheCopy(string code, string data)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Contains("'S'", SingleError(InWorkingStorage(data), edition, code), StringComparison.Ordinal);
    }

    /// <summary>§2023:13.18.29.3 SR2 and SR3: the elementary items of a GROUP-USAGE group "shall be explicitly or implicitly described as usage"
    /// bit or national, and the USAGE clause of a group above "applies only to each elementary item in the group" (§2023:13.18.60.4 GR1), these
    /// included. The GROUP-USAGE group is refused, and neither its items nor a copy of one repeats it.</summary>
    [Theory]
    [InlineData("01 G USAGE INDEX.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC ZZ9.")]
    [InlineData("01 G USAGE INDEX.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC ZZ9.\n01 S SAME AS E.")]
    [InlineData("01 G USAGE BINARY-LONG.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC 9(3).\n01 S SAME AS E.")]
    [InlineData("01 G USAGE COMP.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC S9(3) SIGN LEADING SEPARATE.\n01 S SAME AS E.")]
    [InlineData("01 G USAGE COMP.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC N(3) VALUE N\"ABC\".\n01 S SAME AS E.")]
    [InlineData("01 G USAGE DISPLAY.\n 03 M GROUP-USAGE BIT.\n  05 E PIC 1(4).")]
    [InlineData("01 G USAGE BIT.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC N(4).")]
    [InlineData("01 G USAGE DISPLAY.\n 02 H.\n  03 M GROUP-USAGE NATIONAL.\n   04 K.\n    05 E PIC N(4).")]
    [InlineData("01 T TYPEDEF USAGE DISPLAY.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC N(4).\n01 S TYPE T.\n01 S2 SAME AS S.")]
    public void AGroupUsageClauseBelowAnotherUsage_IsReportedAtItsGroup(string data)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Contains("'M'", SingleError(InWorkingStorage(data), edition, "COBOL1653"), StringComparison.Ordinal);
    }

    /// <summary>The usage the GROUP-USAGE clause implies "may be implicitly specified" (§2023:13.18.29.3 SR2, SR3), so a group above may write the same one.</summary>
    [Theory]
    [InlineData("01 G USAGE NATIONAL.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC N(3).\n 03 F PIC 9.\n01 S SAME AS E.")]
    [InlineData("01 G USAGE BIT.\n 03 M GROUP-USAGE BIT.\n  04 K.\n   05 E PIC 1(4).\n 03 F PIC 1.\n01 S SAME AS E.")]
    [InlineData("01 G.\n 03 B USAGE COMP.\n  05 B1 PIC 9.\n 03 M GROUP-USAGE NATIONAL.\n  05 E PIC N(3).")]
    public void AGroupUsageClauseBelowTheSameUsage_IsAccepted(string data)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Empty(Errors(InWorkingStorage(data), edition));
    }

    /// <summary>The same clauses with the fault at the source, which the copy does not repeat.</summary>
    [Theory]
    [InlineData("COBOL1942", "01 G.\n 05 E PIC 1(4) ALIGNED.\n01 S SAME AS E.")]
    [InlineData("COBOL0881", "01 G USAGE INDEX.\n 05 E PIC ZZ9.\n01 S SAME AS E.")]
    [InlineData("COBOL0870", "01 G USAGE BINARY-LONG.\n 05 E PIC 9(3).\n01 S SAME AS E.")]
    [InlineData("COBOL1521", "01 G USAGE FLOAT-LONG.\n 05 E PIC 9(3).\n01 S SAME AS E.")]
    [InlineData("COBOL0881", "01 G USAGE COMP.\n 05 E PIC N(3).\n01 S SAME AS E.")]
    [InlineData("COBOL2422", "01 G USAGE COMP.\n 05 E PIC S9(3) SIGN LEADING SEPARATE.\n01 S SAME AS E.")]
    [InlineData("COBOL2422", "01 G.\n 05 E PIC 9(3) SIGN LEADING SEPARATE.\n01 S SAME AS E.")]
    [InlineData("COBOL0881", "01 G GROUP-USAGE NATIONAL.\n 05 E.\n01 S SAME AS E.")]
    [InlineData("COBOL1653", "01 G.\n 05 E PIC 1(4) USAGE BIT GROUP-USAGE BIT.\n01 S SAME AS E.")]
    public void AFaultOfTheSource_IsNotRepeatedAtTheCopy(string code, string data)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Contains("'E'", SingleError(InWorkingStorage(data), edition, code), StringComparison.Ordinal);
    }

    /// <summary>The conforming half: a USAGE BIT clause travels to the subject (§2023:13.18.49.4 GR3), so its ALIGNED clause has a bit item; a
    /// chain of SAME AS and TYPE with no circle has a description; a national member keeps its separate sign beside the usage DISPLAY it has
    /// outside the group. Byte lengths: 4 bits in 1 byte, 5 + 3 digits, 3 digits and a sign.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AConformingCopy_IsAcceptedAndRuns(int edition)
    {
        string source = InWorkingStorage(
            "01 G USAGE BIT.\n 05 E PIC 1(4) ALIGNED.\n01 S SAME AS E.\n"
            + "01 N SAME AS K.\n01 K TYPE T.\n01 T TYPEDEF.\n 05 A SAME AS M.\n 05 B PIC 9(3).\n01 M.\n 05 M1 TYPE U.\n01 U TYPEDEF PIC 9(5).\n"
            + "01 GN GROUP-USAGE NATIONAL.\n 05 EN PIC S9(3) SIGN LEADING SEPARATE.\n01 SN SAME AS EN.",
            " DISPLAY FUNCTION BYTE-LENGTH(S) \" \" FUNCTION BYTE-LENGTH(N)\n     \" \" FUNCTION BYTE-LENGTH(SN)\n MOVE -5 TO SN\n DISPLAY SN\n STOP RUN.");
        var (ok, output, detail) = EditionHarness.CompileAndRun(source, edition);
        Assert.True(ok, detail);
        Assert.Equal("1 8 4\n-005", output.ReplaceLineEndings("\n").TrimEnd());
    }

    /// <summary>The SIGN clause of a group above data-name-1 reaches the subject (§2023:13.18.49.4 GR5) and "applies only to numeric items whose picture
    /// character-string contains the symbol 'S'" (§2023:13.18.52.4 GR1): the copy of a legal item is legal, whatever its usage and PICTURE
    /// (docs/conformance, D-SAME-AS-GROUP-SIGN).</summary>
    [Theory]
    [InlineData("01 G SIGN LEADING SEPARATE.\n 05 E PIC S9(3) USAGE COMP.\n01 S SAME AS E.")]
    [InlineData("01 G SIGN LEADING SEPARATE.\n 05 E PIC S9(3) USAGE COMP.\n01 S SAME AS E.\n01 S2 SAME AS S.")]
    [InlineData("01 G SIGN TRAILING.\n 05 E PIC 9(3).\n01 S SAME AS E.")]
    [InlineData("01 G SIGN LEADING SEPARATE.\n 05 E PIC X(3).\n01 S SAME AS E.")]
    [InlineData("01 G SIGN LEADING SEPARATE.\n 05 E USAGE BINARY-LONG.\n01 S SAME AS E.")]
    [InlineData("01 G GROUP-USAGE NATIONAL SIGN LEADING SEPARATE.\n 05 E PIC N(3).\n01 S SAME AS E.")]
    public void TheSignClauseOfAGroup_BreaksNoRuleOfTheCopy(string data)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 })
            Assert.Empty(Errors(InWorkingStorage(data), edition));
    }

    /// <summary>A refused receiver of SET is named as the program wrote it, also after a receiver that names nothing.</summary>
    [Fact]
    public void ARefusedReceiverOfSet_IsNamedAsWritten()
    {
        const string repository = "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n";
        string source = Program(
            "IDENTIFICATION DIVISION.\nCLASS-ID. K INHERITS FROM BASE.\n" + repository + " CLASS BASE.\nEND CLASS K.\n"
            + "IDENTIFICATION DIVISION.\nPROGRAM-ID. MAINP.\n" + repository + " CLASS K.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            + "01 U USAGE OBJECT REFERENCE.\n01 C USAGE OBJECT REFERENCE K.\nPROCEDURE DIVISION.\n"
            + " SET NOSUCH U C TO EXCEPTION-OBJECT\n STOP RUN.\nEND PROGRAM MAINP.");
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            string[] errors = Errors(source, edition);
            Assert.Equal(2, errors.Length);
            Assert.Contains("'NOSUCH'", Assert.Single(errors, static e => e.Contains("COBOL1639", StringComparison.Ordinal)), StringComparison.Ordinal);
            Assert.Contains("SET 'C'", Assert.Single(errors, static e => e.Contains("COBOL0867", StringComparison.Ordinal)), StringComparison.Ordinal);
        }
    }

    /// <summary>§2023:14.9.39.3 SR19: a receiving pointer restricted to a type takes a sender restricted to the same type. The receiver named is
    /// PY, the third one, and not the unrestricted PZ before it.</summary>
    [Fact]
    public void ARefusedRestrictedPointerReceiver_IsNamedAsWritten()
    {
        string source = InWorkingStorage(
            "01 G BASED.\n 05 G1 PIC X.\n01 PZ USAGE POINTER.\n01 PY USAGE POINTER TO TT.\n01 TT TYPEDEF STRONG.\n 05 T1 PIC X.",
            " SET NOSUCH PZ PY TO PZ\n STOP RUN.");
        foreach (int edition in new[] { 2002, 2014, 2023 })
        {
            string[] errors = Errors(source, edition);
            Assert.Equal(2, errors.Length);
            Assert.Contains("'NOSUCH'", Assert.Single(errors, static e => e.Contains("COBOL1639", StringComparison.Ordinal)), StringComparison.Ordinal);
            Assert.Contains("'PY'", Assert.Single(errors, static e => !e.Contains("COBOL1639", StringComparison.Ordinal)), StringComparison.Ordinal);
        }
    }
}
