// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Unit tests for the REDEFINES / RENAMES classification pass (ISO/IEC 1989:2023 §2023:13.18.44/§2023:13.18.45;
/// DESIGN §4). They bind a WORKING-STORAGE fragment and assert the shared-storage class membership, the
/// canonical/view split, the tier verdict, the class width, and the SR9 subordinate-suppression propagation —
/// catching silent mis-classification a behavioral test could miss (the dispatch-site / mis-classification bug class).
/// </summary>
public sealed class RedefinesClassificationTests
{
    /// <summary>§2023:13.18.44.3 SR17 — "Neither data-name-2 nor the subject of the entry
    /// shall be a variable-length group or a dynamic-length elementary item." BOTH sides, one case each: the
    /// two-arm discipline, because a screen written for one side only is this repo's most reproducible defect.
    /// <para>⛔ THE TIER, NOT JUST THE DIAGNOSTIC. An under-rejection would be a SILENT
    /// MIS-MODEL: <c>StorageFormPass.Classify</c> tests <c>IsDynamicLength</c> BEFORE its Tier-B view arm, so a
    /// dynamic-length REDEFINES view got its own disjoint native <c>string</c> — two storages for the one area
    /// §2023:13.18.44.4 GR1 defines, with no diagnostic (measured: <c>MOVE "ZZ" TO D</c> left the redefined item
    /// unchanged). Asserting <c>Rejected</c> is what makes that path unreachable structurally rather than
    /// merely unreached because a diagnostic stopped the compile.</para></summary>
    [Theory]
    [InlineData("01 WS-A PIC X(8).\n01 WS-B REDEFINES WS-A.\n   05 WS-D PIC X DYNAMIC LENGTH.", "WS-B")]
    [InlineData("01 WS-D PIC X DYNAMIC LENGTH.\n01 WS-B REDEFINES WS-D PIC X(4).", "WS-B")]
    public void TierD_VariableLengthSide_RejectedSr17(string ws, string name)
    {
        var d = Bind(ws, dialect: 2014);   // DYNAMIC LENGTH is COBOL-2014+
        var item = Item(d, name);
        Assert.Equal(RedefinesTier.Rejected, item.Class!.Tier);
        Assert.Contains("SR17", item.Class.RejectReason);
    }

    /// <summary>The silent-mis-model regression itself, asserted at the pass that produced it: a REDEFINES
    /// view that is (or contains) a dynamic-length item must never come out of <c>StorageFormPass</c> with a
    /// <c>DynamicString</c> form.
    /// <para>⛔ THIS TEST RUNS THE WHOLE PIPELINE, AND THE REASON IS THE BATTERY-#38 LESSON. Its first cut used
    /// the resolve-only <see cref="Bind"/> helper, which never runs <c>StorageFormPass</c> — the ONLY writer of
    /// <see cref="DataItem.Storage"/> (StorageFormPass.cs, two sites, reached through
    /// <c>BindPipeline.GroupTail</c>). <c>Storage</c> was therefore always <see langword="null"/>,
    /// <c>null is StorageForm.DynamicString</c> always false, and the distinctive assertion passed
    /// UNCONDITIONALLY: an inert assertion in a regression test, in the one test written to police a silent
    /// mis-model. <see cref="BindFull"/> drives <c>CompilationGroupBinder.Bind</c>, whose group tail runs the pass even
    /// when bind diagnostics exist (the driver fails the COMPILE afterwards), so the field is populated and the
    /// assertion has something to be false about.</para>
    /// <para>⛔ AND WHAT THE REAL RUN MEASURED CORRECTED THE CLAIM THE TEST WAS WRITTEN TO HOLD. The shipping
    /// comments said "Rejecting the CLASS makes that path structurally unreachable rather than merely unreached
    /// because a diagnostic happened to stop the compile." That is FALSE, and the very first non-inert run
    /// proved it: <c>StorageFormPass.Classify</c> orders its arms (1) <c>IsDynamicTable</c>, (1b)
    /// <c>IsDynamicLength</c> → <c>DynamicString</c>, and only THEN (2) the REDEFINES-view arm — so arm 1b
    /// returns before the tier is ever consulted, and the view DOES come out with <c>DynamicString</c> even
    /// though its class is Rejected. (A class DISSOLVED by the nested-anchor loop bypasses the tier loop
    /// entirely, which is the same hole from the other side.) What actually keeps a user program from carrying
    /// the disjoint storage is the COBOL1698 DIAGNOSTIC, which is fatal — the compile never reaches emit. The
    /// tier verdict is belt-and-braces at the modelling layer, and worth having as such.</para>
    /// <para>So this test asserts the two things that are TRUE and load-bearing — the tier verdict and the fatal
    /// diagnostic — and PINS the measured storage form rather than a wish. If someone later teaches
    /// <c>StorageFormPass</c> to consult the tier, this fails and the claim is upgraded DELIBERATELY, with the
    /// comments, instead of a doc-comment quietly out-running the code again.</para></summary>
    [Fact]
    public void Sr17RejectedClass_TheDiagnosticIsTheBarrier_TheTierIsBeltAndBraces()
    {
        var (d, ed) = BindFull("01 WS-A PIC X(8).\n01 WS-B REDEFINES WS-A.\n   05 WS-D PIC X DYNAMIC LENGTH.", dialect: 2014);
        var view = Item(d, "WS-D");
        // (1) The tier verdict — load-bearing, and set by ClassifyRedefinesClasses' Sr17Shape loop.
        Assert.Equal(RedefinesTier.Rejected, Item(d, "WS-B").Class!.Tier);
        // (2) THE ACTUAL BARRIER: a fatal bind diagnostic, so nothing downstream of it ever runs for real.
        Assert.Contains(ed.Diagnostics, x => x.Contains("COBOL1698", StringComparison.Ordinal));
        // (3) The pass RAN — without this every storage assertion below is inert, which is precisely how this
        //     test shipped green while asserting nothing (the battery-#38 lesson).
        Assert.NotNull(Item(d, "WS-A").Storage);
        // (4) The MEASURED form, not the hoped-for one: arm 1b wins over the tier.
        Assert.IsType<StorageForm.DynamicString>(view.Storage);
    }

    /// <summary>The CONTROL that gives assertion (4) above its meaning: the SAME dynamic-length item OUTSIDE any
    /// REDEFINES class gets the identical <c>DynamicString</c> form — so the Rejected tier changes NOTHING about
    /// the storage classification, which is exactly the "belt-and-braces, not structural" finding stated as a
    /// measurement. Flip the axis the subject holds fixed
    /// (feedback_probe_the_shape_the_subject_hides).</summary>
    [Fact]
    public void DynamicLengthItem_OutsideARedefinesClass_GetsTheSameDynamicStringStorage()
    {
        var (d, _) = BindFull("01 WS-A PIC X(8).\n01 WS-D PIC X DYNAMIC LENGTH.", dialect: 2014);
        Assert.IsType<StorageForm.DynamicString>(Item(d, "WS-D").Storage);
    }

    /// <summary>⛔ AN OPTIONS INITIALIZE BACKGROUND REACHES A REDEFINES-CLASS NUMERIC LEAF AS IT REACHES ANY OTHER.
    /// ISO 14.6.2.3.2 GR1 sets "the storage allocated for the implied or associated
    /// sections" to the fill character with no exception for a redefined item, and <c>InitialStateBackground.Seed</c>
    /// seeds a class member's IMAGE, so the leaf must store its image: a promotion arm (5) that excludes class
    /// members while the emitter does not lets the seed string meet a native <c>long</c> field (CS0029). A Tier-A alias
    /// (same shape) and a Tier-B view (a different shape) are both measured, with the unredefined control.</summary>
    [Theory]
    [InlineData("01 WS-G.\n   05 WS-A PIC 9(3).\n   05 WS-B REDEFINES WS-A PIC 9V99.", "WS-A")]
    [InlineData("01 WS-G.\n   05 WS-A PIC 9(4) COMP-5.\n   05 WS-B REDEFINES WS-A PIC 9(4) COMP-5.", "WS-A")]
    [InlineData("01 WS-G.\n   05 WS-A PIC X(6).\n   05 WS-B REDEFINES WS-A PIC 9(6).", "WS-B")]
    [InlineData("01 WS-G.\n   05 WS-A PIC 9(3).", "WS-A")]
    public void OptionsInitializeBackground_PromotesTheNumericLeaf_WhetherOrNotItIsRedefined(string ws, string leaf)
    {
        var (d, _) = BindFull(ws, dialect: 2023, options: "OPTIONS. INITIALIZE WORKING-STORAGE TO X\"5A\".");
        Assert.True(Item(d, leaf).StoreAsImage, $"{leaf} kept a native carrier under the OPTIONS INITIALIZE background");
        Assert.IsType<StorageForm.CharImage>(Item(d, leaf).Storage);
    }

    /// <summary>Bind a WORKING-STORAGE fragment and return the populated <see cref="DataBinder"/>.</summary>
    private static DataBinder Bind(string ws, int dialect = 85)
    {
        string src = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. T.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            {ws}
            PROCEDURE DIVISION.
            MAIN-PARA.
                STOP RUN.
            """;
        string path = Path.Combine(Path.GetTempPath(), "cn_redef_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(dialect) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.NotNull(tree);
            var program = tree!.programUnit().First();
            var data = new DataBinder();
            data.Bind(program);
            return data;
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static DataItem Item(DataBinder d, string name) => d.State.Forest.ItemNamed(name);
    private static DataItem Item(DataBindResult d, string name) => d.Forest.ItemNamed(name);

    /// <summary>Bind a WORKING-STORAGE fragment through the WHOLE pipeline — <c>CompilationGroupBinder.Bind</c>, whose
    /// <c>BindPipeline.GroupTail</c> runs <c>StorageFormPass</c>, the only writer of
    /// <see cref="DataItem.Storage"/>. Use this (never <see cref="Bind"/>) for any assertion on a fact the group
    /// tail computes; the resolve-only helper leaves those fields null and makes such an assertion inert.
    /// Bind diagnostics do NOT stop the tail — the driver fails the compile afterwards — which is what lets a
    /// REJECTED class still be measured at the storage layer.</summary>
    private static (DataBindResult Data, EditionContext Edition) BindFull(string ws, int dialect = 85, string options = "", string statements = "")
    {
        string src = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. TFULL.
            {options}
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            {ws}
            PROCEDURE DIVISION.
            MAIN-PARA.
                {statements}
                STOP RUN.
            """;
        string path = Path.Combine(Path.GetTempPath(), "cn_redeffull_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(dialect) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.NotNull(tree);
            var ed = new EditionContext(EditionInfo.Of(dialect));
            var bound = new CompilationGroupBinder().Bind(tree!, ed);
            return (bound.Units[0].Data, ed);
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>§2023:13.18.44.3 SR12: a POINTER item as the
    /// SUBJECT of a REDEFINES entry is a conformance rejection — without the screen it would classify Tier B
    /// with a ZERO-WIDTH window (the pointer categories occupy no character positions).</summary>
    [Fact]
    public void TierD_PointerSubject_RejectedSr12()
    {
        var d = Bind("01 WS-A PIC X(8).\n01 WS-P REDEFINES WS-A USAGE POINTER.");
        var p = Item(d, "WS-P");
        Assert.Equal(RedefinesTier.Rejected, p.Class!.Tier);
        Assert.Contains("SR12", p.Class.RejectReason);
    }

    /// <summary>§2023:13.18.44.3 SR14: data-name-2 (the redefined item) of class pointer.</summary>
    [Fact]
    public void TierD_PointerTarget_RejectedSr14()
    {
        var d = Bind("01 WS-P USAGE POINTER.\n01 WS-A REDEFINES WS-P PIC X(8).");
        var a = Item(d, "WS-A");
        Assert.Equal(RedefinesTier.Rejected, a.Class!.Tier);
        Assert.Contains("SR14", a.Class.RejectReason);
    }

    /// <summary>A pointer leaf NESTED inside a redefining group is NOT SR12/SR14's letter (those bar the
    /// entry-level items) — it takes the staged-loud Tier-D arm: Rejected, never a silent zero-width Tier-B
    /// alias.
    /// <para>⛔ THE ASSERTION FOLLOWS THE REASON rather than the wording. It is not "no byte-window overlay": a pointer-class leaf DOES ride a
    /// shared storage area, on that area's MANAGED SLOTS (Place.SlotWindow / StorageCell.SlotAt), which is
    /// where §2023:14.9.3.4 GR9's null-seeding writes. What a REDEFINES class lacks is the CARRIER — the slots live
    /// on a StorageCell, which the three cell surfaces (EXTERNAL, ADDRESS OF, BASED) have and a stored string
    /// backing does not. That is a property of the carrier, not of the leaf, so it is a SECOND question asked
    /// in ComputeTier rather than a residue in the shared gate RedefinesClassLayout.ByteWindowResidueOf, which
    /// refuses nothing.</para></summary>
    [Fact]
    public void TierD_NestedPointerLeaf_StagedLoud()
    {
        var d = Bind("01 WS-A PIC X(8).\n01 WS-G REDEFINES WS-A.\n   05 WS-G-X PIC X(3).\n   05 WS-G-P USAGE POINTER.");
        var g = Item(d, "WS-G");
        Assert.Equal(RedefinesTier.Rejected, g.Class!.Tier);
        Assert.Contains("managed slots", g.Class.RejectReason);
        Assert.Contains("D-SLOT representation, DOC-A.1-210 and DOC-A.1-216", g.Class.RejectReason);
        Assert.DoesNotContain("14.9.3.4 GR9", g.Class.RejectReason);
    }

    [Fact]
    public void TierA_IdenticalPic_OneClassOneCanonical()
    {
        var d = Bind("01 WS-A PIC 9(4).\n01 WS-B REDEFINES WS-A PIC 9(4).");
        var a = Item(d, "WS-A");
        var b = Item(d, "WS-B");
        Assert.NotNull(a.Class);
        Assert.Same(a.Class, b.Class);
        Assert.True(a.IsCanonical);
        Assert.False(b.IsCanonical);
        Assert.Equal(RedefinesTier.Alias, a.Class!.Tier);
        Assert.Equal([a, b], a.Class.Members);
        Assert.Same(a, a.Class.Canonical);
    }

    [Fact]
    public void TierA_NumericOverNumeric_SameDigitsDifferentScale()
    {
        // S9(6)V9(6) and S9(12) are both a 12-digit DISPLAY long — one shared storage, different scale metadata.
        var d = Bind("01 WS-A PIC S9(6)V9(6).\n01 WS-B REDEFINES WS-A PIC S9(12).");
        Assert.Equal(RedefinesTier.Alias, Item(d, "WS-A").Class!.Tier);
        Assert.Equal(12, Item(d, "WS-A").Class!.Width);
    }

    [Fact]
    public void TierB_GroupView_StringCanonical()
    {
        // A group redefiner over an alphanumeric original is not a same-type alias → a string canonical with windows.
        var d = Bind("""
            01 WS-A PIC X(6).
            01 WS-B REDEFINES WS-A.
               05 WS-B1 PIC X(2).
               05 WS-B2 PIC 9(4).
            """);
        var a = Item(d, "WS-A");
        Assert.Equal(RedefinesTier.StringCanonical, a.Class!.Tier);
        Assert.Equal(6, a.Class.Width);
        // SR9: the view's subordinates are non-canonical too (their stored fields + VALUE are suppressed).
        Assert.False(Item(d, "WS-B").IsCanonical);
        Assert.False(Item(d, "WS-B1").IsCanonical);
        Assert.False(Item(d, "WS-B2").IsCanonical);
    }

    [Fact]
    public void TierB_DifferentWidthsViaPartialRedefine()
    {
        // 9(4) over 9(6) is a partial overlap (different widths) → not a whole-area alias → string canonical.
        var d = Bind("01 WS-A PIC 9(6).\n01 WS-B REDEFINES WS-A PIC 9(4).");
        Assert.Equal(RedefinesTier.StringCanonical, Item(d, "WS-A").Class!.Tier);
        Assert.Equal(6, Item(d, "WS-A").Class!.Width);   // class-max width
    }

    [Fact]
    public void TierB_BinaryLeafPun_StringCanonicalOverItsTrueBytes()
    {
        // Phase 1E (supersedes the interim Tier-C rejection): a DISPLAY + fixed-point BINARY pun is Tier B —
        // ONE string backing, the COMP leaf an image-stored window over it. V59 re-based that window on the
        // leaf's TRUE BYTES: a PIC S9(8) COMP occupies FOUR bytes (radix 2, §2023:13.18.60.4 GR4), not eight zoned
        // digit characters, so the pun sees the first four positions of the X(8) area and the class width comes
        // from the WIDER member. The former zoned window also had to rewrite the leaf's SignKind to a trailing
        // overpunch, because a variable-width BinaryMinus image could not sit in a fixed digit window; with the
        // sign in the bytes there is nothing to rewrite, and DISPLAY of the leaf still renders '-100'.
        var d = Bind("01 WS-A PIC X(8).\n01 WS-B REDEFINES WS-A PIC S9(8) COMP.");
        var cls = Item(d, "WS-A").Class!;
        Assert.Equal(RedefinesTier.StringCanonical, cls.Tier);
        Assert.Equal(8, cls.Width);   // class-max: the X(8) member, now strictly wider than the 4-byte COMP view
        var b = Item(d, "WS-B");
        Assert.Equal(4, b.ImageWidth);   // 8 digits → the pinned 4-byte binary tier
        Assert.Equal(b.ByteWidth, b.ImageWidth);   // the one-width invariant, at a REDEFINES window
        // P5.7: the classifier RECORDS the image fact (ImageForcedItems) instead of mutating a flag; the final
        // StoreAsImage/Storage is computed once by the group-tail StorageFormPass, which this bare resolve-only
        // harness never runs — so assert the resolve-time COLLECTED FACT, the exact thing the classifier owns.
        Assert.Contains(b, d.State.ImageForcedItems);
        Assert.Equal(WiseOwl.Cobol.Runtime.Values.Numeric.NumericSign.BinaryMinus, b.Pic!.SignKind);   // untouched: the sign lives in the two's-complement bytes
    }

    /// <summary>The FLIPPED lock (the Step D arm-1 dissolution — this fact previously pinned the Tier-C
    /// rejection): a float or COMP-5 pun is an ordinary Tier-B byte-window class now — the leaf's window is
    /// its pinned byte form at StorageWidth (IEEE 4 bytes for COMP-1; the full-container 2 bytes for a
    /// 9(4) COMP-5), image-forced onto the one string backing. The float fixture is re-expressed as the
    /// LEGAL picture-less <c>USAGE COMP-1</c> (the old <c>PIC 9(4) COMP-1</c> was COBOL1521 illegal
    /// source binding through error recovery — it proved nothing).</summary>
    [Fact]
    public void TierB_FloatAndComp5Puns_ByteWindows()
    {
        var d = Bind("01 WS-A PIC X(4).\n01 WS-B REDEFINES WS-A USAGE COMP-1.");
        var b = Item(d, "WS-B");
        Assert.Equal(RedefinesTier.StringCanonical, b.Class!.Tier);
        Assert.Equal(4, b.ImageWidth);            // the IEEE binary32 window
        Assert.Contains(b, d.State.ImageForcedItems);   // image-forced onto the one backing

        var d5 = Bind("01 WS-C PIC X(4).\n01 WS-D REDEFINES WS-C PIC 9(4) COMP-5.");
        var w5 = Item(d5, "WS-D");
        Assert.Equal(RedefinesTier.StringCanonical, w5.Class!.Tier);
        Assert.Equal(2, w5.ImageWidth);           // the full-container radix-2 window
        Assert.Contains(w5, d5.State.ImageForcedItems);
    }

    [Fact]
    public void NestedRedefinesChain_AllAnchorToOriginal_SR11()
    {
        var d = Bind("01 WS-A PIC X(4).\n01 WS-B REDEFINES WS-A PIC X(4).\n01 WS-C REDEFINES WS-B PIC X(4).");
        var cls = Item(d, "WS-A").Class!;
        Assert.Equal([Item(d, "WS-A"), Item(d, "WS-B"), Item(d, "WS-C")], cls.Members);
        Assert.Same(Item(d, "WS-A"), cls.Canonical);
    }

    [Fact]
    public void MultipleRedefinitionsOfOneArea_OneClass_SR7()
    {
        var d = Bind("01 WS-A PIC X(4).\n01 WS-B REDEFINES WS-A PIC X(4).\n01 WS-C REDEFINES WS-A PIC X(4).");
        var cls = Item(d, "WS-A").Class!;
        Assert.Equal(3, cls.Members.Count);
        Assert.Contains(Item(d, "WS-B"), cls.Members);
        Assert.Contains(Item(d, "WS-C"), cls.Members);
    }

    [Fact]
    public void Renames_NoThru_IsAlias()
    {
        var d = Bind("01 WS-R.\n   05 WS-X PIC X(3).\n   05 WS-Y PIC X(3).\n66 WS-Z RENAMES WS-X.");
        var z = Item(d, "WS-Z");
        Assert.NotNull(z.Renames);
        Assert.True(z.Renames!.IsAlias);
        Assert.Same(Item(d, "WS-X"), z.Renames.From);
        Assert.Null(z.Renames.Thru);
    }

    [Fact]
    public void Renames_Thru_SpansFromTo()
    {
        var d = Bind("01 WS-R.\n   05 WS-X PIC X(3).\n   05 WS-Y PIC X(3).\n66 WS-Z RENAMES WS-X THRU WS-Y.");
        var z = Item(d, "WS-Z");
        Assert.False(z.Renames!.IsAlias);
        Assert.Same(Item(d, "WS-X"), z.Renames.From);
        Assert.Same(Item(d, "WS-Y"), z.Renames.Thru);
    }

    /// <summary>An item of 100 positions or more that a statement stores into by reference modification is the one member of a class, so its slices are stored in a character
    /// area (§2023:8.4.3.3.4 GR5; PartwiseAreas): at level 1, in a record, in an element of a table, as a table and in a strongly-typed group. A shorter item, one whose slices are only read, one
    /// stored as a whole, keep their own field; an item of a REDEFINES class keeps its class.</summary>
    [Theory]
    [InlineData("01 A PIC X(100).", "MOVE 'q' TO A(1:1)", true)]
    [InlineData("01 A PIC X(99).", "MOVE 'q' TO A(1:1)", false)]
    [InlineData("01 G.\n   05 A PIC X(100).\n   05 B PIC X.", "MOVE 'q' TO A OF G(1:1)", true)]
    [InlineData("01 G.\n   05 T OCCURS 3.\n      10 A PIC X(100).", "MOVE 'q' TO A(2)(5:3)", true)]
    [InlineData("01 G.\n   05 A PIC X(100) OCCURS 3.", "MOVE 'q' TO A(2)(5:3)", true)]
    [InlineData("01 A PIC X(100).\n01 B PIC X(100).", "MOVE A(1:5) TO B", false)]
    [InlineData("01 A PIC X(100).", "INSPECT A(1:5) REPLACING ALL 'a' BY 'b'", true)]
    [InlineData("01 A PIC X(100).", "INSPECT A(1:5) CONVERTING 'a' TO 'b'", true)]
    [InlineData("01 N PIC 9.\n01 A PIC X(100).", "INSPECT A(1:5) TALLYING N FOR ALL 'a'", false)]
    [InlineData("01 A PIC X(100).", "ACCEPT A(3:9)", true)]
    [InlineData("01 T TYPEDEF STRONG.\n   05 A PIC X(100).\n01 G TYPE T.", "MOVE 'q' TO A OF G(1:1)", true)]
    public void ALongItemStoredIntoBySlices_IsTheOneMemberOfAClass(string ws, string statement, bool inAnArea)
    {
        var (d, ed) = BindFull(ws, dialect: 2002, statements: statement);
        Assert.Empty(ed.Diagnostics);
        var item = d.Forest.Roots.SelectMany(RecordTree.SelfAndDescendantsOf).Last(i => i.CobolName == "A");
        Assert.Equal(inAnArea, item.Class is { Tier: RedefinesTier.StringCanonical, Members.Count: 1, IsCellBacked: false } cls && ReferenceEquals(cls.Canonical, item));
    }

    /// <summary>What has an area for the sake of an item that statements treat part by part (PartwiseAreas): a national item by its bytes, a boolean one, a bit item by its bits,
    /// the receiver of a STRING, a group sliced or unstrung whatever it holds, the group a level-66 THROUGH alias is a window of, a table of long elements whatever stands beside it, an
    /// occurs-depending table, and a member of a strongly-typed group, which is in its record's cell when a pointer stands beside it. Not an elementary item that is only read.</summary>
    [Theory]
    [InlineData("01 A PIC N(50).", "MOVE N'q' TO A(1:1)", "A")]
    [InlineData("01 A PIC N(49).", "MOVE N'q' TO A(1:1)", null)]
    [InlineData("01 A PIC N(50).", "STRING N'q' DELIMITED BY SIZE INTO A", "A")]
    [InlineData("01 A PIC N(50).\n01 B PIC N.", "UNSTRING A DELIMITED BY N',' INTO B", null)]
    [InlineData("01 A PIC 1(100).", "MOVE B'1' TO A(1:1)", "A")]
    [InlineData("01 A PIC 1(800) USAGE BIT.", "MOVE B'1' TO A(1:1)", "A")]
    [InlineData("01 A PIC 1(792) USAGE BIT.", "MOVE B'1' TO A(1:1)", null)]
    [InlineData("01 G.\n   05 B PIC 1 USAGE BIT.\n   05 A PIC 1(800) USAGE BIT.", "MOVE B'1' TO A(1:1)", "A")]
    [InlineData("01 G.\n   05 A PIC X(100).\n   05 B PIC N(3).", "MOVE 'q' TO G(1:1)", "G")]
    [InlineData("01 G.\n   05 A PIC X(100).\n   05 B PIC X.\n01 C PIC X.", "UNSTRING G DELIMITED BY ',' INTO C", "G")]
    [InlineData("01 G.\n   05 A PIC X(100).\n   05 B PIC 9.", "MOVE 'q' TO G(1:1)", "G")]
    [InlineData("01 G.\n   05 A PIC X(100).\n   05 B PIC S9(5) COMP-3.\n   05 C COMP-2.\n   05 D USAGE INDEX.\n   05 E PIC 1 USAGE BIT.", "MOVE 'q' TO G(1:1)", "G")]
    [InlineData("01 G.\n   05 A PIC X(98).\n   05 B PIC 9.", "MOVE 'q' TO G(1:1)", null)]
    [InlineData("01 G.\n   05 B PIC 9.\n   05 A PIC X(100).\n   05 C PIC 9.\n66 R RENAMES B THRU A.", "MOVE 'q' TO R(1:1)", "G")]
    [InlineData("01 G.\n   05 B PIC 9.\n   05 A PIC X(100).\n66 R RENAMES A.", "MOVE 'q' TO R(1:1)", "A")]
    [InlineData("01 G.\n   05 A PIC X(100) OCCURS 3.", "MOVE 'q' TO A(2)(5:3)", "A")]
    [InlineData("01 G.\n   05 A PIC X(99) OCCURS 3.", "MOVE 'q' TO A(2)(5:3)", null)]
    [InlineData("01 G.\n   05 A PIC X(100) OCCURS 3.\n   05 B PIC 9.", "MOVE 'q' TO A(2)(5:3)", "A")]
    [InlineData("01 G.\n   05 B PIC 9.\n   05 A PIC X(100) OCCURS 1 TO 3 DEPENDING ON B.", "MOVE 'q' TO A(2)(5:3)", "A")]
    [InlineData("01 T TYPEDEF STRONG.\n   05 A PIC X(100).\n   05 C PIC 9.\n01 V TYPE T.", "MOVE 'q' TO A OF V(5:3)", "A")]
    [InlineData("01 T TYPEDEF STRONG.\n   05 A PIC X(100).\n   05 C USAGE POINTER.\n01 V TYPE T.", "MOVE 'q' TO A OF V(5:3)", "V")]
    [InlineData("01 G.\n   05 F OCCURS 2.\n      10 A PIC X(100) OCCURS 3.", "STRING 'q' DELIMITED BY SIZE INTO A(2 1)", "A")]
    [InlineData("01 G.\n   05 F OCCURS 2.\n      10 A PIC X(100).\n      10 B PIC X.", "MOVE 'q' TO F(2)(5:3)", "F")]
    public void AnItemTreatedPartByPart_HasAnArea_OrTheGroupItFills(string ws, string statement, string? holder)
    {
        var (d, ed) = BindFull(ws, dialect: 2002, statements: statement);
        Assert.Empty(ed.Diagnostics);
        Assert.Equal(holder, d.Forest.Roots.SelectMany(RecordTree.SelfAndDescendantsOf).Last(static i => i.CobolName == "A").Class?.Canonical.CobolName);
    }

    /// <summary>A dynamic-length item that a statement stores into by parts, or gives a new length, is in its record's cell, where its content grows (§2023:8.5.1.10.4;
    /// PartwiseAreas). One whose maximum size is below 100 bytes keeps its string, as does one whose slices are only read.</summary>
    [Theory]
    [InlineData("01 A PIC X DYNAMIC LENGTH.", "STRING 'q' DELIMITED BY SIZE INTO A", true)]
    [InlineData("01 A PIC X DYNAMIC LENGTH LIMIT 100.", "MOVE 'q' TO A(1:1)", true)]
    [InlineData("01 A PIC X DYNAMIC LENGTH LIMIT 99.", "MOVE 'q' TO A(1:1)", false)]
    [InlineData("01 A PIC N DYNAMIC LENGTH LIMIT 50.", "MOVE N'q' TO A(1:1)", true)]
    [InlineData("01 A PIC X DYNAMIC LENGTH.", "SET SIZE OF A TO 5", true)]
    [InlineData("01 A PIC X DYNAMIC LENGTH.\n01 B PIC X.", "MOVE A(1:1) TO B", false)]
    [InlineData("01 G.\n   05 B PIC 9.\n   05 T OCCURS 3.\n      10 A PIC X DYNAMIC LENGTH.", "STRING 'q' DELIMITED BY SIZE INTO A(2)", true)]
    public void ADynamicLengthItemStoredIntoByParts_IsInACell(string ws, string statement, bool inACell)
    {
        var (d, ed) = BindFull(ws, dialect: 2023, statements: statement);
        Assert.Empty(ed.Diagnostics);
        var item = d.Forest.Roots.SelectMany(RecordTree.SelfAndDescendantsOf).Last(static i => i.CobolName == "A");
        Assert.Equal(inACell, item.Class is { IsCellBacked: true });
    }

    [Fact]
    public void NonRedefiningItem_StandsAlone_NoClass()
    {
        var d = Bind("01 WS-A PIC X(4).\n01 WS-B PIC 9(4).");
        Assert.Null(Item(d, "WS-A").Class);
        Assert.Null(Item(d, "WS-B").Class);
        Assert.True(Item(d, "WS-A").IsCanonical);   // standalone items are trivially canonical (emit normally)
    }
}
