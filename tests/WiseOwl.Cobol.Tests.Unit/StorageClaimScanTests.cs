// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE STORAGE-CLAIM OPERANDS OF A COMPILATION ARE FOUND BY ONE WALK OF ITS PARSE TREE AND SLICED PER SOURCE ELEMENT.
/// A container asks which <c>ADDRESS OF</c> heads and which BY REFERENCE operands every program it
/// contains takes (ISO §2023:13.18.27.4 GR2: a contained program references a GLOBAL name "without describing it again", so the
/// storage it names is the container's), and the question is not a fresh recursive walk of each contained subtree from
/// every container above it, which costs N(N+1)/2 program walks for a chain of N, each charging a node its depth in MoveNext calls. The answers below are the operands the standard's rules name, in document
/// order; the walk count is the structural guard — a count, never a clock.
/// </summary>
public sealed class StorageClaimScanTests
{
    // TOPP contains MIDP, which contains INNP. Each element's own operands are in its own procedure division.
    private const string Source =
        "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. TOPP.\r\n"
        + "       DATA DIVISION.\r\n"
        + "       WORKING-STORAGE SECTION.\r\n"
        + "       01 GA PIC X GLOBAL.\r\n"
        + "       01 GB PIC X GLOBAL.\r\n"
        + "       01 GC PIC X GLOBAL.\r\n"
        + "       01 PTR USAGE POINTER.\r\n"
        + "       PROCEDURE DIVISION.\r\n"
        + "           SET PTR TO ADDRESS OF GA\r\n"
        + "           CALL \"EXT\" USING GB\r\n"
        + "           GOBACK.\r\n"
        + "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. MIDP.\r\n"
        + "       PROCEDURE DIVISION.\r\n"
        + "           CALL \"EXT\" USING BY CONTENT GC BY REFERENCE GA\r\n"
        + "           CALL \"EXT\" USING BY VALUE GC GB\r\n"
        + "           CALL \"EXT\" USING GA RETURNING GB\r\n"
        + "           MOVE FUNCTION UF (GA) TO GB\r\n"
        + "           GOBACK.\r\n"
        + "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. INNP.\r\n"
        + "       PROCEDURE DIVISION.\r\n"
        + "           SET PTR TO ADDRESS OF GC\r\n"
        + "           CALL \"EXT\" USING GA OF GB TBL (IDX) GA + GB\r\n"
        + "           GOBACK.\r\n"
        + "       END PROGRAM INNP.\r\n"
        + "       END PROGRAM MIDP.\r\n"
        + "       END PROGRAM TOPP.\r\n";

    // One program whose CALLs are Format 2 (AS NESTED; a bare target word the asking element may name a program prototype) and
    // Format 1 (a literal target with no AS phrase).
    private const string FormatsSource =
        "       IDENTIFICATION DIVISION.\r\n"
        + "       PROGRAM-ID. FMTP.\r\n"
        + "       DATA DIVISION.\r\n"
        + "       WORKING-STORAGE SECTION.\r\n"
        + "       01 GA PIC X.\r\n"
        + "       01 GB PIC X.\r\n"
        + "       01 GC PIC X.\r\n"
        + "       PROCEDURE DIVISION.\r\n"
        + "           CALL \"CHILD\" AS NESTED USING BY VALUE GC GA BY CONTENT GC GB\r\n"
        + "           CALL PROTO USING BY CONTENT GC GA\r\n"
        + "           CALL \"EXT\" USING BY CONTENT GC GA\r\n"
        + "           CALL \"CHILD\" AS NESTED USING GB BY CONTENT GB B-AND GC\r\n"
        + "           INVOKE OBJ \"M\" USING GC BY CONTENT GB B-AND GC\r\n"
        + "           GOBACK.\r\n"
        + "       END PROGRAM FMTP.\r\n";

    private static CobolParserCore.ProgramUnitContext Parse(string source = Source)
    {
        string path = Path.Combine(Path.GetTempPath(), "cn_claimscan_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(85) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.NotNull(tree);
            return tree!.programUnit().Single();
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static string Show(AddressTarget t) => string.Join(" OF ", t.Written.QualifierWords.Prepend(t.Written.Name));

    private static string Show(ByReferenceOperand o) =>
        string.Join(" OF ", o.Written.QualifierWords.Prepend(o.Written.Name)) + (o.SlotsOnly ? "[slots]" : "") + (o.Invoke ? "[invoke]" : "");

    [Fact]
    public void AnAddressOfHeadIsFoundUnderTheRegionThatWritesIt_AndUnderEveryRegionAboveIt()
    {
        var top = Parse();
        var mid = top.nestedProgram().Single();
        var inner = mid.nestedProgram().Single();
        var scan = new StorageClaimScan();

        // §2023:8.4.3.11 — a data-address-identifier is ADDRESS OF's own surface; SET PTR TO ADDRESS OF GA is TOPP's, and
        // SET PTR TO ADDRESS OF GC is INNP's, which MIDP contains.
        Assert.Equal(["GA"], scan.AddressTargets(top.procedureDivision()).Select(Show));
        Assert.Empty(scan.AddressTargets(mid.procedureDivision()));
        Assert.Equal(["GC"], scan.AddressTargets(mid).Select(Show));
        Assert.Equal(["GC"], scan.AddressTargets(inner).Select(Show));
        Assert.Equal(["GC"], scan.AddressTargets(inner.procedureDivision()).Select(Show));
    }

    [Fact]
    public void ByReferenceOperandsFollowTheTransitiveByPhraseRule_InDocumentOrder()
    {
        var top = Parse();
        var mid = top.nestedProgram().Single();
        var scan = new StorageClaimScan();

        Assert.Equal(["GB"], scan.ByReferenceOperands(top.procedureDivision(), _ => false, _ => false).Select(Show));

        // MIDP: §2023:14.9.4.4 GR5 — a BY CONTENT operand (claimed only when its values ride managed slots), then BY REFERENCE GA;
        // BY VALUE GC GB passes neither (a Format 1 CALL carries the phrase); GA, then the RETURNING receiver GB (§2023:14.6.5); and — with
        // UF a user-defined function — the function argument GA. INNP's CALL (inside MIDP's subtree): GA OF GB, then TBL (the
        // subscript IDX is a sending operand, never passed), and no operand for the arithmetic expression GA + GB.
        Assert.Equal(
            ["GC[slots]", "GA", "GA", "GB[slots]", "GA OF GB", "TBL"],
            scan.ByReferenceOperands(mid, _ => false, _ => false).Select(Show));
        Assert.Equal(
            ["GC[slots]", "GA", "GA", "GB[slots]", "GA", "GA OF GB", "TBL"],
            scan.ByReferenceOperands(mid, name => name.Text == "UF", _ => false).Select(Show));
    }

    [Fact]
    public void AFormat2KeywordLessIdentifierIsClaimedAsGr9PassesIt_WhateverPhraseCameBefore()
    {
        var program = Parse(FormatsSource);
        var scan = new StorageClaimScan();

        // §2023:14.9.4.4 GR5 is Format 1's rule; in Format 2, GR9 takes a keyword-less argument's mode from its formal, which is
        // bound after the claim, so GA and GB are claimed as a) 1. passes them to a BY REFERENCE formal. The
        // bare word PROTO makes the second CALL Format 2 only when the asking element names it a program prototype; the literal
        // target of the third keeps Format 1, where BY CONTENT carries to GA. In the last two statements the later argument's
        // B-AND steers the keyword-less GB and GC into the boolean node, and §2023:14.9.4.4 GR8 (§2023:14.9.23.4 GR4) still makes each
        // the identifier it consists of; the boolean expression itself is passed by content and claims nothing.
        Assert.Equal(
            ["GA", "GC[slots]", "GB", "GC[slots]", "GA[slots]", "GC[slots]", "GA[slots]", "GB", "GC[invoke]"],
            scan.ByReferenceOperands(program.procedureDivision(), _ => false, _ => false).Select(Show));
        Assert.Equal(
            ["GA", "GC[slots]", "GB", "GC[slots]", "GA", "GC[slots]", "GA[slots]", "GB", "GC[invoke]"],
            scan.ByReferenceOperands(program.procedureDivision(), _ => false, word => word == "PROTO").Select(Show));
    }

    [Fact]
    public void TheUserFunctionPredicateIsTheAskingElements_NotTheWalks()
    {
        var top = Parse();
        var mid = top.nestedProgram().Single();
        var scan = new StorageClaimScan();

        // One recorded walk answers two elements that disagree about which function names are user-defined.
        int withUf = scan.ByReferenceOperands(mid, n => n.Text == "UF", _ => false).Count();
        int withoutUf = scan.ByReferenceOperands(mid, _ => false, _ => false).Count();
        int otherName = scan.ByReferenceOperands(mid, n => n.Text == "OTHER", _ => false).Count();
        Assert.Equal(withoutUf + 1, withUf);
        Assert.Equal(withoutUf, otherName);
    }

    /// <summary>Every form of an activation whose arguments may be passed by reference (§2023:14.2.3 GR8): the word FUNCTION may be
    /// omitted (§2023:8.4.3.2.3 SR2), and an inline invocation has INVOKE's arguments (§2023:8.4.3.4.4 GR1). TBL (GA) is a data
    /// reference like UF (GA) until the asking element names UF a function.</summary>
    [Fact]
    public void AnActivationWithoutTheWordFunctionAndAnInlineOneAreClaimed()
    {
        var program = Parse(
            "       IDENTIFICATION DIVISION.\r\n"
            + "       PROGRAM-ID. FORMSP.\r\n"
            + "       DATA DIVISION.\r\n"
            + "       WORKING-STORAGE SECTION.\r\n"
            + "       01 GA PIC X.\r\n"
            + "       01 GB PIC X.\r\n"
            + "       PROCEDURE DIVISION.\r\n"
            + "           MOVE UF (GA, GB OF GC, \"A\") TO GB\r\n"
            + "           MOVE TBL (GA) TO GB\r\n"
            + "           MOVE OBJ :: \"M\" (GB, OMITTED, GA) TO GB\r\n"
            + "           GOBACK.\r\n"
            + "       END PROGRAM FORMSP.\r\n");
        var scan = new StorageClaimScan();

        Assert.Equal(["GA", "GB OF GC", "GB[invoke]", "GA[invoke]"],
            scan.ByReferenceOperands(program.procedureDivision(), name => name.Text == "UF", _ => false).Select(Show));
    }

    [Fact]
    public void TheTreeIsWalkedOnce_HoweverManyRegionsAskAndInWhateverOrder()
    {
        var top = Parse();
        var mid = top.nestedProgram().Single();
        var inner = mid.nestedProgram().Single();
        var scan = new StorageClaimScan();

        // The nested program is asked first, before the program that contains it: the root is the top of the parent chain,
        // not the element that asked, so no element's question starts a walk of its own.
        _ = scan.AddressTargets(inner).ToList();
        _ = scan.ByReferenceOperands(mid, _ => false, _ => false).ToList();
        _ = scan.AddressTargets(top.procedureDivision()).ToList();
        _ = scan.ByReferenceOperands(mid.procedureDivision(), _ => false, _ => false).ToList();
        _ = scan.AddressTargets(mid).ToList();

        Assert.Equal(1, scan.TreesWalked);
    }

    [Fact]
    public void EveryFormOfAnActivationIsRead_InTheDataDivisionToo()
    {
        var program = Parse(
            """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ACTP.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 GA PIC X.
                   01 GB PIC X INVALID WHEN UF (GA) = "x".
                   PROCEDURE DIVISION.
                       MOVE UF (GA) TO GB
                       MOVE FP (GB GA) TO GB
                       MOVE OBJ :: "M" (GA GB) TO GB
                       DISPLAY TBL (UF (GB))
                       IF UF (GA (1:2)) = "x" CONTINUE END-IF
                       GOBACK.
                   END PROGRAM ACTP.

            """.ReplaceLineEndings("\r\n"));
        var scan = new StorageClaimScan();
        bool Activates(Antlr4.Runtime.IToken name) => name.Text is "UF" or "FP";

        // §2023:14.2.3 GR8 asks one storage area of every argument passed by reference, and §2023:8.4.3.2.3 SR2 and §2023:8.4.3.4.4 GR1 make each of these
        // an activation. TBL is no function, so its list is a subscript list.
        Assert.Equal(["GA"], scan.ByReferenceOperands(program.dataDivision(), Activates, _ => false).Select(Show));
        Assert.Equal(["GA", "GB", "GA", "GA[invoke]", "GB[invoke]", "GB", "GA"],
            scan.ByReferenceOperands(program.procedureDivision(), Activates, _ => false).Select(Show));
        Assert.Equal(["GA[invoke]", "GB[invoke]"], scan.ByReferenceOperands(program.procedureDivision(), _ => false, _ => false).Select(Show));
    }

    /// <summary>A subscript of a FILE-CONTROL clause's operand is an arithmetic expression (§2023:8.4.2.3.2), so it may activate a function whose
    /// argument is passed by reference: the environment division is a region of the element, and its operands are not the data division's.</summary>
    [Fact]
    public void AnActivationInAFileControlSubscriptIsRead_UnderTheEnvironmentDivision()
    {
        var program = Parse(
            """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ENVP.
                   ENVIRONMENT DIVISION.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F ASSIGN USING NM (UF (GA)).
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 GA PIC 9.
                   PROCEDURE DIVISION.
                       GOBACK.
                   END PROGRAM ENVP.

            """.ReplaceLineEndings("\r\n"));
        var scan = new StorageClaimScan();
        bool Activates(Antlr4.Runtime.IToken name) => name.Text is "UF";

        Assert.Equal(["GA"], scan.ByReferenceOperands(program.environmentDivision(), Activates, _ => false).Select(Show));
        Assert.Empty(scan.ByReferenceOperands(program.dataDivision(), Activates, _ => false));
        Assert.Empty(scan.ByReferenceOperands(program.environmentDivision(), _ => false, _ => false));
        Assert.Equal<Antlr4.Runtime.ParserRuleContext>([program.environmentDivision(), program.dataDivision(), program.procedureDivision()],
            StorageClaimScan.DivisionsOf(program.environmentDivision(), program.dataDivision(), program.procedureDivision()));
    }

    [Fact]
    public void ARegionIsADivisionThatHoldsReferencesOrAContainedProgram_NothingElse()
    {
        var top = Parse();
        var scan = new StorageClaimScan();

        // A program unit's own subtree includes the programs it contains, which is not a question anything asks (a unit's own
        // operands are its procedure division's): it is refused loudly, not answered with a wrong slice.
        Assert.Throws<InvalidOperationException>(() => scan.AddressTargets(top).ToList());
    }
}
