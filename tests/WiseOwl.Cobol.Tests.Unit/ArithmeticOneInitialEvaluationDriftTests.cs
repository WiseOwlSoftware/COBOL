// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN ARITHMETIC STATEMENT EVALUATES ITS RIGHT-HAND SIDE ONCE, AND §2023:14.7.4.3 GR7 IS ASKED BY THE LANDING OF THAT ONE
/// INTERMEDIATE (kb/Work PB654, PB3990). <c>ArithmeticEmitter.StoreArith</c> wrote <c>value.Expr</c> into the
/// PROHIBITED representability test and AGAIN into the store that follows. ISO §2023:14.7.7 GR4a — "The
/// initial evaluation of the statement is done and the result of this operation is placed in an intermediate
/// data item" — and rule 4 b) — "the intermediate data item is stored in or combined with and then stored in
/// each single resulting data item" — admit exactly one evaluation, and rule 7's test is a test on THAT
/// intermediate.
/// <para>The cost was a wrong answer, not merely a wasted multiply: for a function whose successive references
/// are not the same value (§2023:15.75.3 AR5 — "In each case, subsequent references without specifying
/// argument-1 return the next number in the current sequence") the test examined one returned value and the
/// store landed the NEXT one, and the statement consumed two elements of the pseudo-random sequence.</para>
/// <para>This class reads the EMITTED C# because that is where the defect lives: the corpus golden
/// <c>conformance-suite/cases/_unassigned/pb654_prohibited_gate_one_evaluation</c> pins the BEHAVIOUR through RANDOM's
/// sequence position, and these pin the SHAPE over every receiver category and phrase combination, so a new
/// arm that re-spells the value fails here even if no golden happens to cross it.</para>
/// </summary>
public sealed class ArithmeticOneInitialEvaluationDriftTests
{
    /// <summary>Six arithmetic stores, one <c>FUNCTION RANDOM</c> reference each, across every receiver
    /// category and phrase combination that reaches <c>StoreArith</c> with a float value: plain numeric and
    /// numeric-EDITED under ON SIZE ERROR + PROHIBITED, a non-PROHIBITED mode under ON SIZE ERROR, PROHIBITED with no
    /// phrase at all (rule 7 keeps the receiver there too, kb/Work PB3990: the one rule-7 catch), a bare no-phrase
    /// store, and a FLOAT receiver (no scaled store at all).</summary>
    private const string Program = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB654DRIFT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 R   PIC 9V9(9).
        01 ED  PIC ZZ9.999.
        01 C2  USAGE COMP-2.
        PROCEDURE DIVISION.
        MAIN.
            COMPUTE C2 = 1.
            COMPUTE R ROUNDED MODE IS PROHIBITED = C2 * FUNCTION RANDOM
                ON SIZE ERROR CONTINUE
            END-COMPUTE.
            COMPUTE ED ROUNDED MODE IS PROHIBITED = C2 * FUNCTION RANDOM
                ON SIZE ERROR CONTINUE
            END-COMPUTE.
            COMPUTE R ROUNDED MODE IS NEAREST-EVEN = C2 * FUNCTION RANDOM
                ON SIZE ERROR CONTINUE
            END-COMPUTE.
            COMPUTE R ROUNDED MODE IS PROHIBITED = C2 * FUNCTION RANDOM.
            COMPUTE R = C2 * FUNCTION RANDOM.
            COMPUTE C2 = C2 * FUNCTION RANDOM.
            STOP RUN.
        """;

    /// <summary>The number of <c>FUNCTION RANDOM</c> references written in <see cref="Program"/>.</summary>
    private const int SourceReferences = 6;

    private static string EmitCSharp(string source, int edition)
    {
        string dir = ScratchDirectory.Create("pb654drift");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: false, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.True(r.Success, "the drift program must compile: " + string.Join("; ", r.Errors));
            Assert.NotNull(r.GeneratedCsPath);
            return File.ReadAllText(r.GeneratedCsPath!);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>
    /// INVARIANT 1 — THE EMITTED C# SPELLS EACH RIGHT-HAND SIDE EXACTLY AS OFTEN AS THE SOURCE WROTE IT.
    /// A second spelling IS a second evaluation (§2023:14.7.7 GR4a), and for <c>FUNCTION RANDOM</c> a second
    /// evaluation is a different value. Counting the CALL TEXT rather than reasoning about the branch shape is
    /// deliberate: it catches the defect wherever a future arm reintroduces it.
    /// </summary>
    [Fact]
    public void EachRightHandSide_IsSpelledOncePerSourceReference()
    {
        string cs = EmitCSharp(Program, 2014);
        int emitted = Regex.Matches(cs, @"CobolIntrinsics\.Random\(\)").Count;
        Assert.Equal(SourceReferences, emitted);
    }

    /// <summary>
    /// INVARIANT 2 — NO SEPARATE EXACTNESS TEST IS WRITTEN BESIDE THE LANDING (kb/Work PB3990, replacing PB654's gate).
    /// §2023:14.7.4.3 GR7 is answered by the landing's own rounding decision on every receiver category, checked or not
    /// (<c>CobolSizeError.ProhibitedInexact</c>), so the value is read once by construction. A test written beside the
    /// store is a second read of the intermediate (invariant 1's defect) and a second rule that can disagree with the
    /// landing: PB654's gate covered the checked statement only, and the unchecked one stored the value cut.
    /// </summary>
    [Fact]
    public void NoProhibitedGate_IsWrittenBesideTheLanding()
    {
        string cs = EmitCSharp(Program, 2014);
        Assert.DoesNotMatch(@"InexactAtScale\(", cs);
    }

    /// <summary>
    /// INVARIANT 3 — THE STATEMENT WITH NO SIZE ERROR PHRASE AND CHECKING OFF KEEPS A PROHIBITED RECEIVER ON RULE 7'S
    /// CONDITION ALONE. <see cref="Program"/> writes ONE such statement (the fourth store), so the emitted C# catches
    /// <c>CobolSizeError</c> filtered on <c>IsProhibitedInexact</c> exactly once: the other PROHIBITED stores have their
    /// statement's own ON SIZE ERROR catch, and no other mode pays for a try.
    /// </summary>
    [Fact]
    public void TheUncheckedProhibitedStore_CatchesRule7Alone_Once()
    {
        string cs = EmitCSharp(Program, 2014);
        Assert.Single(Regex.Matches(cs, @"catch \(CobolSizeError (__cse\d+)\) when \(\1\.IsProhibitedInexact\) \{ \}"));
    }

    /// <summary>A report whose printable items take the §2023:13.18.53.4 GR2 implicit COMPUTE: two PROHIBITED SOURCE
    /// entries — one single placement, one multiple COLUMN entry of two placements (§2023:13.18.53.4 GR4) — beside a
    /// NEAREST-EVEN one and a no-phrase MOVE.</summary>
    private const string ReportProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB3990RDRIFT.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT PRT ASSIGN TO "pb3990rdrift.txt".
        DATA DIVISION.
        FILE SECTION.
        FD  PRT REPORT IS R-D.
        WORKING-STORAGE SECTION.
        01  WS-F PIC 9V99 VALUE 1.55.
        REPORT SECTION.
        RD  R-D.
        01  DET TYPE DE LINE PLUS 1.
            03  COLUMN 1 PIC 9(3) SOURCE IS WS-F ROUNDED MODE IS PROHIBITED.
            03  COLUMNS ARE 5 9 PIC 9(3) SOURCES ARE (WS-F) (WS-F + 1) ROUNDED MODE IS PROHIBITED.
            03  COLUMN 13 PIC 9(3) SOURCE IS WS-F ROUNDED MODE IS NEAREST-EVEN.
            03  COLUMN 17 PIC 9(3) SOURCE IS WS-F.
        PROCEDURE DIVISION.
        MAIN.
            OPEN OUTPUT PRT. INITIATE R-D. GENERATE DET. TERMINATE R-D. CLOSE PRT.
            STOP RUN.
        """;

    /// <summary>
    /// INVARIANT 4 — A REPORT PRINTABLE ITEM'S PROHIBITED IMPLICIT COMPUTE IS KEPT BY THE SAME ONE RULE-7 CATCH (kb/Work
    /// PB3990 review finding R1-1). The compose is emitted outside every statement's EC-SIZE checking, and every landing
    /// raises <c>CobolSizeError.ProhibitedInexact</c>, so each PROHIBITED PLACEMENT — three in <see cref="ReportProgram"/>
    /// — forms its image inside <c>ArithmeticEmitter.EmitProhibitedInexactKeep</c>, over a local that starts as the
    /// printable item's unchanged content (spaces, §2023:13.8.6.2.3). Uncaught, the raise ended the run unit; the other modes
    /// pay for no try.
    /// </summary>
    [Fact]
    public void TheReportImplicitCompute_KeepsAProhibitedPrintableItem_OnRule7Alone()
    {
        string cs = EmitCSharp(ReportProgram, 2014);
        Assert.Equal(3, Regex.Matches(cs, @"catch \(CobolSizeError (__cse\d+)\) when \(\1\.IsProhibitedInexact\) \{ \}").Count);
        Assert.Equal(3, Regex.Matches(cs, @"string (__rimg\d+) = ""   "";").Count);
    }
}
