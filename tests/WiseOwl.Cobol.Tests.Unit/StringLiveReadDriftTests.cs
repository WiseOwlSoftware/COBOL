// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A STRING READS AN OPERAND IN PLACE WHEN A TRANSFER OF THE STATEMENT CAN REACH IT, AND ONLY THEN, AND THE QUESTION
/// "CAN A TRANSFER REACH IT?" IS ANSWERED IN ONE PLACE (kb/Work PB1908). ISO §2023:14.9.43.4 GR10 (Annex A.2 item 60)
/// leaves a STRING whose sending or delimiter operand shares storage with the receiving item undefined;
/// WiseOwl COBOL runs it in place, as GnuCOBOL's <c>cob_string_append</c> does (docs/CONFORMANCE.md D-STR1 to D-STR3),
/// so the emitter stores the receiver image back and reads the operand again when its transfer begins.
/// <para>Three properties keep that true. (1) The decision is <c>StorageOverlap.MayShareStorage</c> (the finer of the two
/// predicates) and nothing in the STRING emitter walks a record. (2) The cost is paid only
/// where the predicate says so: a STRING over disjoint operands, or whose only reachable operand is its first, renders
/// ONE store of the image, the code it always had, which is also why the Characterization emit snapshots did not move.
/// This class reads the EMITTED C# over each arm of the predicate (the same record, REDEFINES, LINKAGE, a level-66
/// alias) and over the operands that are never in reach (a literal, a sibling field, a function and its arguments, the first
/// sending), so a new arm that forgets the re-read fails here even if no golden crosses it. (3) Every function
/// operand is identified up front in statement order (§2023:14.6.4 GR7), so its range tests precede
/// identifier-3's, and is evaluated ONCE there (D-STR4): a function-identifier references a temporary
/// item (§2023:8.4.3.2.4 GR1) that no transfer stores into, so only a data-item operand is ever read again.</para>
/// </summary>
public sealed class StringLiveReadDriftTests
{
    private static string EmitCSharp(string source)
    {
        string dir = ScratchDirectory.Create("pb1908drift");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2023), Path.Combine(dir, "p.dll"), CheckOnly: false, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, "the drift program must compile: " + string.Join("; ", r.Diagnostics.Errors()));
            Assert.NotNull(r.GeneratedSourcePath);
            return File.ReadAllText(r.GeneratedSourcePath!);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Program(string data, string procedure) => $$"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB1908DRIFT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {{data}}
        PROCEDURE DIVISION.
        MAIN.
            {{procedure}}
            STOP RUN.
        """;

    /// <summary>The receiver image stored back: an assignment whose right side is the working image local. A STRING
    /// stores once at its end; the in-place read adds one store before each transfer whose operand is reachable.
    /// Every receiver shape stores the local its own way (<c>R = img;</c>, <c>R.FromImage(img);</c>,
    /// <c>R = WindowInto(R, ..., img);</c>), so a store is any statement that ends in the image local and does not itself
    /// assign it (the working image's declaration and its transfers start with the local or with <c>string</c>).</summary>
    private static readonly Regex ImageStore = new(@"^\s*(?!string |__strInto)\S[^\r\n]*[ (,]__strInto\d+\)*;[ \t]*\r?$", RegexOptions.Multiline);

    /// <summary>A sender or delimiter local read again: an assignment to the local (the declaration has a type in front).</summary>
    private static readonly Regex Reread = new(@"^\s*__str(Src|Dlm)\d+_\d+ = ", RegexOptions.Multiline);

    private const string Disjoint = """
        01 R1   PIC X(12) VALUE "ABCDEFGHIJKL".
        01 S1   PIC X(4)  VALUE "abcd".
        01 D1   PIC X     VALUE "c".
        """;

    private static int Stores(string cs) => ImageStore.Matches(cs).Count;

    [Fact]
    public void DisjointOperands_StoreTheImageOnceAndReadNothingAgain()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING S1(1:2) DELIMITED BY D1 "x" DELIMITED BY SIZE S1 DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.DoesNotMatch(Reread, cs);
    }

    [Fact]
    public void SiblingFieldsOfOneRecord_AreProvedDisjoint()
    {
        const string data = """
            01 REC.
               05 F1 PIC X(4) VALUE "abcd".
               05 F2 PIC X(4) VALUE "efgh".
               05 F3 PIC X(4) VALUE "ijkl".
            """;
        string cs = EmitCSharp(Program(data, "STRING F1(1:2) DELIMITED BY SIZE F3(1:2) DELIMITED BY SIZE INTO F2 END-STRING"));
        Assert.Equal(1, Stores(cs));
        Assert.DoesNotMatch(Reread, cs);
    }

    [Fact]
    public void OnlyTheFirstSendingReachesTheReceiver_NeedsNoStore()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING R1(1:2) DELIMITED BY SIZE "x" DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.DoesNotMatch(Reread, cs);
    }

    [Fact]
    public void ALaterSenderInTheReceiver_StoresTheImageAndReadsTheSenderAgain()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING "XY" DELIMITED BY SIZE R1(1:2) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(2, Stores(cs));
        Assert.Matches(new Regex(@"^\s*__strSrc\d+_1 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void ALaterIdentifierDelimiterInTheReceiver_ReadsTheDelimiterAgain()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING "x" DELIMITED BY SIZE "12x34" DELIMITED BY R1(1:1) INTO R1 END-STRING"""));
        Assert.Equal(2, Stores(cs));
        Assert.Matches(new Regex(@"^\s*__strDlm\d+_1 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void ASenderThatStaysInlineIsNotAssignedAgain_ButTheImageIsStoredFirst()
    {
        // A plain field renders inline into the transfer call, so it is read when the call runs: the store must precede it.
        string cs = EmitCSharp(Program(Disjoint, """STRING "XY" DELIMITED BY SIZE R1 DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(2, Stores(cs));
        Assert.DoesNotMatch(Reread, cs);
    }

    /// <summary>A receiver in an area is stored where it stands (kb/Work PB9245), so no working image is stored back: the sender that an earlier transfer can reach is read again from
    /// the area after that transfer and before its own.</summary>
    [Fact]
    public void RedefinesViewOfTheReceiver_IsReadAgainBetweenTheTransfersInTheArea()
    {
        const string data = """
            01 R1   PIC X(12) VALUE "ABCDEFGHIJKL".
            01 VW REDEFINES R1.
               05 V1 PIC X(3).
               05 V2 PIC X(9).
            """;
        string cs = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE V2(1:2) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(0, Stores(cs));
        Assert.Matches(new Regex(@"\.StringTransfer\([^;]*;\s*__strSrc\d+_1 = [^;]*\.Slice\([^;]*;\s*\S+\.StringTransfer\([^;]*__strSrc\d+_1,"), cs);
        Assert.Equal(2, Regex.Count(cs, @"\.StringTransfer\("));
    }

    [Fact]
    public void Level66AliasOfTheReceivedField_Reads()
    {
        const string data = """
            01 REC.
               05 FA PIC X(4) VALUE "AAA,".
               05 FB PIC X(5) VALUE "BBB,C".
               66 AL RENAMES FA THRU FB.
            """;
        string cs = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE AL(1:2) DELIMITED BY SIZE INTO FB END-STRING"""));
        Assert.Equal(2, Stores(cs));
    }

    [Fact]
    public void LinkageSender_ReadsBecauseItsStorageIsDecidedAtRunTime()
    {
        const string program = """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB1908DRIFTL.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WS-R PIC X(9).
            LINKAGE SECTION.
            01 LK-S PIC X(9).
            PROCEDURE DIVISION USING LK-S.
            MAIN.
                STRING "XY" DELIMITED BY SIZE LK-S DELIMITED BY SIZE INTO WS-R END-STRING
                GOBACK.
            """;
        Assert.Equal(2, Stores(EmitCSharp(program)));
    }

    [Fact]
    public void FunctionOverTheReceiver_IsEvaluatedOnceUpFront_AndNeverStoresBetween()
    {
        // §2023:14.6.4 GR7 identifies the function first (its range tests run before identifier-3's), and a function-identifier
        // references a temporary data item (§2023:8.4.3.2.4 GR1) that no transfer can store into, so D-STR4 (kb/Work PB4973)
        // evaluates it ONCE, there: STRING "xy" FUNCTION UPPER-CASE(F) INTO F gives xyABCDEF. A LATER sending's
        // failure still interrupts the statement before "XY" is transferred.
        string cs = EmitCSharp(Program(Disjoint, """STRING "XY" DELIMITED BY SIZE FUNCTION UPPER-CASE(R1) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strSrc\d+_1 = ", RegexOptions.Multiline), cs);
        Assert.DoesNotMatch(Reread, cs);
        Assert.Single(Regex.Matches(cs, @"CobolIntrinsics\.UpperCase\("));
    }

    [Fact]
    public void RandomOverTheReceiver_IsEvaluatedOnce()
    {
        // FUNCTION RANDOM returns the next number of its sequence each time it runs (§2023:15.75.3 AR5): never twice.
        const string data = """
            01 REC.
               05 CNT PIC 9 VALUE 2.
               05 BUF PIC X(8) VALUE "ABCDEFGH".
            """;
        string cs = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE FUNCTION CHAR(FUNCTION INTEGER(FUNCTION RANDOM(CNT) * 9) + 66) DELIMITED BY SIZE INTO REC END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.DoesNotMatch(Reread, cs);
        Assert.Single(Regex.Matches(cs, @"NumericFunctions\.Random\("));
    }

    [Fact]
    public void FunctionOverADisjointField_IsEvaluatedUpFrontAndNeverStoresBetween()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING "XY" DELIMITED BY SIZE FUNCTION UPPER-CASE(S1) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strSrc\d+_1 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void AFunctionInTheFirstSending_IsEvaluatedUpFront_EvenOverTheReceiver()
    {
        // No store precedes the first transfer, so §2023:14.9.43.4 GR10 cannot reach it and its function is
        // identified in statement order (§2023:14.6.4 GR7), before identifier-3 is read - not inline in the transfer after that read.
        string cs = EmitCSharp(Program(Disjoint, """STRING FUNCTION UPPER-CASE(R1) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strSrc\d+_0 = ", RegexOptions.Multiline), cs);
        Assert.Single(Regex.Matches(cs, @"CobolIntrinsics\.UpperCase\("));
    }

    [Fact]
    public void AFunctionDelimiterInTheFirstSending_IsEvaluatedUpFront_EvenOverTheReceiver()
    {
        string cs = EmitCSharp(Program(Disjoint, """STRING S1 DELIMITED BY FUNCTION UPPER-CASE(R1(1:1)) INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strDlm\d+_0 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void ARefModifiedFunctionResultOverADisjointItem_IsEvaluatedUpFront()
    {
        // The arm that cannot be walked would answer "may share" for a shape it CAN walk; every storage the
        // function reads (its argument, the positions of its result's reference modification) is disjoint here.
        const string data = Disjoint + """

            01 N1   PIC 9 VALUE 2.
            """;
        string cs = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE FUNCTION UPPER-CASE(S1)(1:N1) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strSrc\d+_1 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void AnArithmeticFunctionArgumentOverADisjointItem_IsEvaluatedUpFront()
    {
        const string data = Disjoint + """

            01 N1   PIC 99 VALUE 2.
            """;
        string cs = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE FUNCTION CHAR(N1 + 64) DELIMITED BY SIZE INTO R1 END-STRING"""));
        Assert.Equal(1, Stores(cs));
        Assert.Matches(new Regex(@"string __strSrc\d+_1 = ", RegexOptions.Multiline), cs);
    }

    [Fact]
    public void AReferenceModifierPositionOrArithmeticArgumentInTheReceiver_IsStillEvaluatedOnce()
    {
        // A function reads the receiver through a position or an arithmetic argument: still one temporary item, evaluated once (D-STR4).
        const string data = """
            01 REC.
               05 CNT PIC 9 VALUE 2.
               05 BUF PIC X(8) VALUE "ABCDEFGH".
            01 S1   PIC X(4)  VALUE "abcd".
            """;
        string position = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE FUNCTION UPPER-CASE(S1)(1:CNT) DELIMITED BY SIZE INTO REC END-STRING"""));
        Assert.Equal(1, Stores(position));
        Assert.DoesNotMatch(Reread, position);
        string arithmetic = EmitCSharp(Program(data, """STRING "XY" DELIMITED BY SIZE FUNCTION CHAR(CNT + 64) DELIMITED BY SIZE INTO REC END-STRING"""));
        Assert.Equal(1, Stores(arithmetic));
        Assert.DoesNotMatch(Reread, arithmetic);
    }
}
