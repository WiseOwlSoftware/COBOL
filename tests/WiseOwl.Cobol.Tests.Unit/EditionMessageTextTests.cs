// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A message states the source and the rule as they are at the edition in force: it cites that edition's own rule, in
/// that edition's terms, and names what the source wrote (kb/Work PB7377, PB7388, PB7772). Each row compiles one program at one
/// edition and asks that the code's message carries the edition's citation or wording and not the other edition's. A COMP
/// item is named USAGE COMPUTATIONAL at every edition: COMPUTATIONAL is its own usage, which COMP abbreviates
/// (§2023:13.18.60.3 SR6, §1985:VI.5.14.3 SR4), whatever representation the implementor gives it (kb/Work PB7421).
/// </summary>
public sealed class EditionMessageTextTests
{
    private const string PicturePrecedence = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COUNT-OUT       PIC 9ZZ.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY COUNT-OUT
           STOP RUN.
""";

    private const string ConcatOfBinary = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N               PIC 9(4) USAGE BINARY.
       01  R               PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE FUNCTION CONCAT ("A" N) TO R
           STOP RUN.
""";

    private const string ConstantNameOperand = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KS              CONSTANT AS "AB".
       01  N               PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COMPUTE N = KS + 1
           STOP RUN.
""";

    private const string HexGrouping = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXODD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CODE-VALUE      PIC XX VALUE X"414".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY CODE-VALUE
           STOP RUN.
""";

    private const string GoToTwoNames = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2172.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           GO TO PART-ONE PART-TWO.
       PART-ONE.
           DISPLAY "PART ONE"
           STOP RUN.
       PART-TWO.
           DISPLAY "PART TWO"
           STOP RUN.
""";

    private const string UsageTwice = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M2158.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REPLY-TAG       USAGE MESSAGE-TAG USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string ConfigurationParagraphMisspelled = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGBAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTERX. ANY-MACHINE.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
""";

    private const string InspectComp = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ACCOUNT-CODE    PIC 9(4) COMP.
       01  N               PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           INSPECT ACCOUNT-CODE TALLYING N FOR ALL "1"
           STOP RUN.
""";

    private const string InspectBinary = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ACCOUNT-CODE    PIC 9(4) BINARY.
       01  N               PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           INSPECT ACCOUNT-CODE TALLYING N FOR ALL "1"
           STOP RUN.
""";

    private const string StringIntoComp = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ACCOUNT-CODE    PIC 9(4) COMPUTATIONAL.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STRING "12" DELIMITED BY SIZE INTO ACCOUNT-CODE
           STOP RUN.
""";

    private const string CompAlphanumericPicture = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CODE-TEXT       PIC XX COMP.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
""";

    private const string PackedUnderCompGroup = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TOTALS          USAGE COMP.
           05  AMOUNT      PIC S9(4) USAGE PACKED-DECIMAL.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
""";

    private const string RefModZeroLength = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T               PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY T(2:0)
           STOP RUN.
""";

    private const string StandardBinaryArithmetic = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDBIN.
       OPTIONS. ARITHMETIC IS STANDARD-BINARY.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string FunctionWordOmitted = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T               PIC X(4) VALUE "ABCD".
       01  N               PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COMPUTE N = ORD (T(1:1))
           STOP RUN.
""";

    private const string SumWithoutFunction = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOFSUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N               PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           COMPUTE N = SUM (1 2)
           STOP RUN.
""";

    private const string PointerInGroup = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  P           USAGE POINTER.
           05  X           PIC X.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY X
           STOP RUN.
""";

    private const string IndexInConstantRecord = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXCONST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G CONSTANT RECORD.
           05  X           PIC X VALUE "A".
           05  IX          USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY X
           STOP RUN.
""";

    private const string ProgramPointerPicture = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP              PIC X(8) USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string FloatValueOutOfRange = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F               USAGE FLOAT-SHORT VALUE 1.0E+39.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string NoSignOnBinary = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B               PIC 9(4) USAGE BINARY WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string UnsignedOnComp = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B               PIC 9(4) USAGE COMP UNSIGNED.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string PageCounterInString = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PGCTR.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  T               PIC X(9).
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STRING PAGE-COUNTER DELIMITED BY SIZE INTO T
           STOP RUN.
""";

    public static TheoryData<string, int, string, string, string> Rows => new()
    {
        // COBOL1935: the precedence of the picture symbols is §1985:VI.5.9.6's chart at 85, §2002:13.16.38.5 Table 11 at
        // 2002, §2014:13.18.40.5 Table 11 at 2014, §2023:13.18.40.6 at 2023.
        { nameof(PicturePrecedence), 85, "COBOL1935", "§1985:VI.5.9.6", "§2023" },
        { nameof(PicturePrecedence), 2002, "COBOL1935", "§2002:13.16.38.2 SR2", "§2023" },
        { nameof(PicturePrecedence), 2014, "COBOL1935", "§2014:13.18.40.2 SR2", "§2023" },
        { nameof(PicturePrecedence), 2023, "COBOL1935", "§2023:13.18.40", "§2014" },
        // COBOL1635: a hexadecimal alphanumeric literal is written in pairs of digits, §2002:8.3.1.2.1.2 SR6 and
        // §2014:8.3.1.2.1.2 SR6 (§2023:8.3.3.2.3 SR6).
        { nameof(ConcatOfBinary), 2023, "COBOL1627", "is a numeric item of usage BINARY", "Binary" },
        { nameof(ConstantNameOperand), 85, "COBOL0844", "(§1985:VI.6.2.1", "ISO §1985" },
        { nameof(ConstantNameOperand), 2023, "COBOL0844", "(ISO §2023:8.8.1.1", "§1985" },
        { nameof(HexGrouping), 2002, "COBOL1635", "§2002:8.3.1.2.1.2 SR6", "§2023" },
        { nameof(HexGrouping), 2014, "COBOL1635", "§2014:8.3.1.2.1.2 SR6", "§2023" },
        { nameof(HexGrouping), 2023, "COBOL1635", "§2023:8.3.3.2.3 SR6", "§2014" },
        // COBOL2172: §1985:VI.6.15.2 Format 1 is GO TO [ procedure-name-1 ], a bracketed name; from 2002 the name is
        // unbracketed (§2002:14.8.16.1).
        { nameof(GoToTwoNames), 85, "COBOL2172", "at most one procedure-name", "unbracketed" },
        { nameof(GoToTwoNames), 2002, "COBOL2172", "§2002:14.8.16.1", "§2023" },
        { nameof(GoToTwoNames), 2023, "COBOL2172", "one unbracketed procedure-name", "at most one procedure-name" },
        // COBOL2423: the entry writes the USAGE clause twice, once as each spelling; the message names both.
        { nameof(UsageTwice), 2023, "COBOL2423", "('USAGE MESSAGE-TAG', 'USAGE INDEX')", "'USAGE MESSAGE-TAG' is written" },
        // COBOL1971: the configuration section's paragraphs are §2002:12.2.1's and §2014:12.3.1's general format.
        { nameof(ConfigurationParagraphMisspelled), 2002, "COBOL1971", "§2002:12.2.1", "§2023" },
        { nameof(ConfigurationParagraphMisspelled), 2014, "COBOL1971", "§2014:12.3.1", "§2023" },
        // COBOL1626 (§1985:VI.6.18.3 SR1, §2023:14.9.22.3 SR1): the operand's usage is named as declared.
        { nameof(InspectComp), 85, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(InspectComp), 2002, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(InspectComp), 2014, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(InspectComp), 2023, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(InspectBinary), 2023, "COBOL1626", "USAGE BINARY", "COMPUTATIONAL" },
        { nameof(StringIntoComp), 85, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(StringIntoComp), 2023, "COBOL1626", "USAGE COMPUTATIONAL", "USAGE BINARY" },
        // COBOL0881 (§1985:VI.5.14.3 SR3, §2023:13.18.60.3 SR3).
        { nameof(CompAlphanumericPicture), 85, "COBOL0881", "USAGE COMPUTATIONAL requires", "USAGE BINARY" },
        { nameof(CompAlphanumericPicture), 2023, "COBOL0881", "USAGE COMPUTATIONAL requires", "USAGE BINARY" },
        // COBOL1927 (§1985:VI.5.14.3 SR2, §2023:13.18.60.3 SR2): the group's usage is named as the group declares it.
        { nameof(PackedUnderCompGroup), 85, "COBOL1927", "contradicts the USAGE COMPUTATIONAL", "USAGE BINARY" },
        { nameof(PackedUnderCompGroup), 2023, "COBOL1927", "contradicts the USAGE COMPUTATIONAL", "USAGE BINARY" },
        // ⛔ A MESSAGE NEVER SENDS A PROGRAM TO A FACILITY ITS EDITION LACKS (kb/Work PB7772). COBOL2670: the REF-MOD-ZERO-LENGTH
        // directive begins in 2023 (§2023:7.3.23); before it GR5c has no exception.
        { nameof(RefModZeroLength), 85, "COBOL2670", "§1985:IV.4.3.8.4.4 GR4b)", "REF-MOD-ZERO-LENGTH" },
        { nameof(RefModZeroLength), 2002, "COBOL2670", "§2002:8.4.2.3.3 GR5c)", "REF-MOD-ZERO-LENGTH" },
        { nameof(RefModZeroLength), 2014, "COBOL2670", "§2014:8.4.2.3.3 GR5c)", "REF-MOD-ZERO-LENGTH" },
        { nameof(RefModZeroLength), 2023, "COBOL2670", "REF-MOD-ZERO-LENGTH is not on", "§2014" },
        // COBOL0806: §2002:11.8.4.1 prints NATIVE | STANDARD; STANDARD-DECIMAL is COBOL-2014's.
        { nameof(StandardBinaryArithmetic), 2002, "COBOL0806", "Use NATIVE or STANDARD", "STANDARD-DECIMAL" },
        { nameof(StandardBinaryArithmetic), 2014, "COBOL0806", "Use NATIVE or STANDARD-DECIMAL", "§2023" },
        // COBOL1543: the REPOSITORY FUNCTION entry begins in 2002 (§2002:12.2.7.1).
        { nameof(SumWithoutFunction), 85, "COBOL1543", "so write 'FUNCTION SUM'", "INTRINSIC.'" },
        { nameof(FunctionWordOmitted), 2002, "COBOL1543", "REPOSITORY. FUNCTION ORD INTRINSIC.", "introduction" },
        // COBOL1724: §2002:13.16.58.2 SR13 names three usages, §2014:13.18.60.2 SR14 four and §2023:13.18.60.3 SR14 five.
        { nameof(PointerInGroup), 2002, "COBOL1724", "with the OBJECT REFERENCE, POINTER, or PROGRAM-POINTER phrase", "FUNCTION-POINTER" },
        { nameof(PointerInGroup), 2014, "COBOL1724", "with the OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or PROGRAM-POINTER phrase", "MESSAGE-TAG" },
        { nameof(PointerInGroup), 2023, "COBOL1724", "with the MESSAGE-TAG, OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or", "§2014" },
        // COBOL1726: §2014:13.18.60.2 SR4 names INDEX, OBJECT REFERENCE, POINTER, FUNCTION-POINTER and PROGRAM-POINTER.
        { nameof(IndexInConstantRecord), 2014, "COBOL1726", "the INDEX, OBJECT REFERENCE, POINTER,", "MESSAGE-TAG" },
        { nameof(IndexInConstantRecord), 2023, "COBOL1726", "the INDEX, MESSAGE-TAG, OBJECT REFERENCE,", "§2014" },
        // COBOL0881 and COBOL1661 name the usage the entry declares, which its edition has.
        { nameof(ProgramPointerPicture), 2002, "COBOL0881", "USAGE PROGRAM-POINTER", "FUNCTION-POINTER" },
        { nameof(FloatValueOutOfRange), 2002, "COBOL1661", "FLOAT-SHORT", "FLOAT-BINARY-32" },
        { nameof(FloatValueOutOfRange), 2014, "COBOL1661", "FLOAT-SHORT", "FLOAT-BINARY-32" },
        // COBOL1565 and COBOL4733: WITH NO SIGN begins in 2023 (§2023:13.18.60.2), SIGNED and UNSIGNED in 2002 (§2002:13.16.58.1).
        { nameof(NoSignOnBinary), 2002, "COBOL1565", "the USAGE clause of COBOL-2002 has no WITH NO SIGN phrase", "PACKED-DECIMAL" },
        { nameof(NoSignOnBinary), 2014, "COBOL1565", "the USAGE clause of COBOL-2014 has no WITH NO SIGN phrase", "PACKED-DECIMAL" },
        { nameof(NoSignOnBinary), 2023, "COBOL1565", "is written only with USAGE PACKED-DECIMAL", "introduction" },
        { nameof(UnsignedOnComp), 85, "COBOL4733", "the USAGE clause of COBOL-85 has no SIGNED / UNSIGNED phrase", "BINARY-CHAR" },
        { nameof(UnsignedOnComp), 2002, "COBOL4733", "is written only with USAGE BINARY-CHAR", "introduction" },
        // COBOL1626: the register's usage is a COBOL word.
        { nameof(PageCounterInString), 2023, "COBOL1626", "USAGE BINARY-LONG", "BinaryLong" },
    };

    private static readonly Dictionary<string, string> Sources = new()
    {
        [nameof(PicturePrecedence)] = PicturePrecedence,
        [nameof(HexGrouping)] = HexGrouping,
        [nameof(ConcatOfBinary)] = ConcatOfBinary,
        [nameof(ConstantNameOperand)] = ConstantNameOperand,
        [nameof(GoToTwoNames)] = GoToTwoNames,
        [nameof(UsageTwice)] = UsageTwice,
        [nameof(ConfigurationParagraphMisspelled)] = ConfigurationParagraphMisspelled,
        [nameof(InspectComp)] = InspectComp,
        [nameof(InspectBinary)] = InspectBinary,
        [nameof(StringIntoComp)] = StringIntoComp,
        [nameof(CompAlphanumericPicture)] = CompAlphanumericPicture,
        [nameof(PackedUnderCompGroup)] = PackedUnderCompGroup,
        [nameof(RefModZeroLength)] = RefModZeroLength,
        [nameof(StandardBinaryArithmetic)] = StandardBinaryArithmetic,
        [nameof(FunctionWordOmitted)] = FunctionWordOmitted,
        [nameof(SumWithoutFunction)] = SumWithoutFunction,
        [nameof(PointerInGroup)] = PointerInGroup,
        [nameof(IndexInConstantRecord)] = IndexInConstantRecord,
        [nameof(ProgramPointerPicture)] = ProgramPointerPicture,
        [nameof(FloatValueOutOfRange)] = FloatValueOutOfRange,
        [nameof(NoSignOnBinary)] = NoSignOnBinary,
        [nameof(UnsignedOnComp)] = UnsignedOnComp,
        [nameof(PageCounterInString)] = PageCounterInString,
    };

    [Theory]
    [MemberData(nameof(Rows))]
    public void TheMessage_SpeaksTheEditionInForce(string program, int edition, string code, string carries, string lacks)
    {
        var drawn = Compile(Sources[program], edition).Where(d => d.Code == code).ToList();
        Assert.True(drawn.Count > 0, $"{program} at --std {edition} did not draw {code}");
        foreach (var message in drawn)
        {
            Assert.Contains(carries, message.ToString(), StringComparison.Ordinal);
            Assert.DoesNotContain(lacks, message.ToString(), StringComparison.Ordinal);
        }
    }

    private const string Head = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB9231U.\n";
    private const string Stop = "       PROCEDURE DIVISION.\n       MAIN-P.\n           STOP RUN.\n";

    /// <summary>⛔ A MESSAGE SPEAKS OF THE EDITION IN FORCE (kb/Work PB9231): it names what is wrong by the edition's own rule and words. A word
    /// of a later edition is reported as that and draws no second message about the phrase it stands in for (READ PREVIOUS, §2002:14.8.29.2
    /// SR6); an index-name is no function-identifier (§1985:VI.6.15.3 SR1); a redefinition across a lower level-number cites the rule that
    /// forbids it (§1985:VI.5.10.3 SR10); the first sentence of a declarative section cites the edition's own USE rule.</summary>
    [Theory]
    [InlineData("read-previous", 85, "COBOL0900", "READ PREVIOUS requires COBOL-2002")]
    [InlineData("index-name-depending", 85, "COBOL2324", "'IX' is an index-name, which is not a data item")]
    [InlineData("index-name-depending", 2002, "COBOL2324", "(ISO §2002:14.8.16.2 SR1); 'IX' is an index-name, which is not a data item")]
    [InlineData("redefines-across-a-lower-level", 85, "COBOL1654", "(§1985:VI.5.10.3 SR10)")]
    [InlineData("redefines-across-a-lower-level", 2002, "COBOL1654", "(ISO §2002:13.16.42.2 SR5)")]
    [InlineData("declarative-without-use", 85, "COBOL0897", "(§1985:VII.4.6.3 SR1)")]
    [InlineData("declarative-without-use", 2002, "COBOL0897", "(ISO §2002:14.8.45.2 SR1)")]
    [InlineData("currency-numeric", 85, "COBOL0892", "literal-6 shall be a nonnumeric literal")]
    [InlineData("justified-numeric", 85, "COBOL2405", "(§1985:VI.5.6.3 SR3)")]
    public void AMessage_SpeaksOfTheEditionInForce(string name, int edition, string code, string expected)
    {
        string source = Head + name switch
        {
            "read-previous" => "       ENVIRONMENT DIVISION.\n       INPUT-OUTPUT SECTION.\n       FILE-CONTROL.\n"
                + "           SELECT F ASSIGN TO \"pb9231.dat\" ORGANIZATION IS RELATIVE\n               ACCESS MODE IS DYNAMIC RELATIVE KEY IS N.\n"
                + "       DATA DIVISION.\n       FILE SECTION.\n       FD F.\n       01 R PIC X(4).\n       WORKING-STORAGE SECTION.\n       01 N PIC 9(4).\n"
                + "       PROCEDURE DIVISION.\n       P1.\n           READ F PREVIOUS AT END DISPLAY \"E\".\n           STOP RUN.\n",
            "index-name-depending" => "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 TB.\n          05 TE PIC X OCCURS 4 INDEXED BY IX.\n"
                + "       PROCEDURE DIVISION.\n       P1.\n           GO TO P1 P2 DEPENDING ON IX.\n       P2.\n           STOP RUN.\n",
            "redefines-across-a-lower-level" => "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 A.\n          05 G.\n"
                + "             10 B PIC XX.\n          05 C.\n             10 D REDEFINES B PIC XX.\n" + Stop,
            "declarative-without-use" => "       PROCEDURE DIVISION.\n       DECLARATIVES.\n       D1 SECTION.\n       P1.\n           CONTINUE.\n"
                + "       END DECLARATIVES.\n       M SECTION.\n       P2.\n           STOP RUN.\n",
            "currency-numeric" => "       ENVIRONMENT DIVISION.\n       CONFIGURATION SECTION.\n       SPECIAL-NAMES.\n           CURRENCY SIGN IS 5.\n" + Stop,
            "justified-numeric" => "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 J PIC 9(4) JUSTIFIED.\n" + Stop,
            _ => throw new ArgumentOutOfRangeException(nameof(name)),
        };
        var errors = Compile(source, edition);
        Assert.True(errors.Count == 1, $"[{name}] expected exactly one diagnostic, got:\n{string.Join("\n", errors)}");
        Assert.Equal(code, errors[0].Code);
        Assert.Contains(expected, errors[0].ToString(), StringComparison.Ordinal);
    }

    private static IReadOnlyList<Diagnostic> Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_EditionText_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true), new RoslynBackend());
            return r.Diagnostics;
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
