// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckPictureRequired pass: row 8 of the per-unit resolve pipeline (UsageResolved to UsageResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.16.3 SR8 closing guard — every elementary item has a PICTURE or a synthesized profile. Placed immediately after UsageInheritancePass because that is the LAST pass which can legitimately fill a null Pic (a group header shedding its usage to leaves, §2023:13.18.60.4 GR1; a PICTURE-less INDEX / OBJECT REFERENCE leaf taking the inherited profile), and BEFORE everything that reads a Pic. Without it `01 M.` — plain COBOL, no exotic clause — reached MoveEmitter with a null Pic and crashed the compiler with an unhandled NullReferenceException and no diagnostic at all.
/// </para>
/// <para><b>The rule this pass enforces.</b></para>
/// ⛔ <b>THE PICTURE-PLACEMENT INVARIANT — both directions of it, in ONE pass over the finished forest.</b>
///
/// <para><b>ISO §2023:13.16.3 SR8</b>, its last sentence: "For any other entry describing an elementary item, a
/// PICTURE clause shall be specified except as indicated in Syntax rule 9." — <i>elementary ⇒ has a
/// PICTURE</i>, the CLOSING GUARD that guarantees no elementary item ever reaches code generation without a
/// <see cref="DataItem.Pic"/>.</para>
///
/// <para><b>ISO §2023:13.18.40.3 SR1</b>, its whole text: "The PICTURE clause may be specified only at the
/// elementary level." — <i>has a PICTURE ⇒ elementary</i>, the converse. The two are
/// one rule about one thing (WHERE a PICTURE clause may stand) and they need the same fact to be decidable —
/// whether the entry has subordinates — which is why they live in one pass and share
/// <see cref="DataItem.HasSubordinates"/>. Neither can be asked at entry bind: the subordinate entries are not parsed
/// when <c>BindEntry</c> runs, and <c>PictureAnalyzer.Analyze</c> has no view of the tree at all.</para>
///
/// <para><b>Why this exists.</b> The rule was enforced only for the two usages that had a
/// dedicated <see cref="PicPending"/> mark, NATIONAL and BIT. Every other picture-less elementary entry escaped
/// with <c>Pic == null</c> and CRASHED the compiler — an unhandled <c>System.NullReferenceException</c> in
/// <c>ElementaryMoveConverter.Convert</c>, or a raw Roslyn <c>CS0103</c> the user cannot act on. Measured on plain
/// COBOL with no exotic clause in it at all:
/// <code>
///   01 M.
///   01 N PIC X(4).
///   …  MOVE "ABCD" TO M
/// </code>
/// M is elementary (nothing is subordinate to it) and has no PICTURE, so it is SR8-nonconforming; without this guard the compiler
/// would answer with a stack trace and no diagnostic. The same hole opens through <c>01 M MESSAGE-TAG.</c>, but it is
/// reachable WITHOUT any catch-all usage, which is why closing the §2023:13.16.2 clause list does not close it.
///
/// <para><b>Where the picture-less usages are handled instead.</b> §2023:13.16.3 SR8's own first sentence exempts
/// binary-char/short/long/double, float-short/long/extended, index, message-tag, object reference, pointer,
/// function-pointer and program-pointer — for those <c>BindEntry</c> SYNTHESIZES a <see cref="PicInfo"/>, and
/// SR9's VALUE-implied PICTURE arrives with one too, synthesized by <c>SynthesizeImpliedPictures</c> two passes
/// earlier (<c>DataBinder.ImpliedPicture.cs</c>). So the test here is simply "elementary and
/// still no Pic after every synthesis and inheritance pass has run", which is exactly the population SR8 governs
/// and needs no second copy of the exemption list — and no carve-out of any kind — to maintain.</para>
///
/// <para><b>Two forests, deliberately.</b> The DIAGNOSTIC is reported over <see cref="DataForests.ConformanceForest"/> so a
/// TYPEDEF template is named once rather than once per <c>TYPE</c> reference site — the entry the programmer
/// must change. The RECOVERY shape is then applied over <see cref="DataForests.CompositionForest"/>, because
/// <c>ExpandTypes</c> has already cloned the broken template and a clone would otherwise carry the null into
/// codegen with its own diagnostic suppressed. Same rule, one message, no escape.</para>
/// </remarks>
internal sealed class CheckPictureRequiredPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckPictureRequired";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>The <see cref="ClausePlacementKind.ElementaryOnly"/> rows over the finished forest — the
    /// "has this clause ⇒ is elementary" direction for PICTURE (§2023:13.18.40.3 SR1), JUSTIFIED and BLANK WHEN ZERO
    /// (§2023:13.16.3 SR11). §2023:8.5.1.3.1: "The most basic subdivisions of a record, that is, those not further
    /// subdivided, are called elementary items", so the test is <see cref="DataItem.HasSubordinates"/>, never
    /// <see cref="DataItem.IsElementary"/> (which is DEFINED as <c>Pic is not null</c> and would make the PICTURE
    /// row circular).
    /// <para>Reported over every entry the programmer wrote: <see cref="DataForests.ConformanceForest"/>'s (a defective TYPEDEF
    /// template is named once, at the entry the programmer must change) and the subject of a TYPE clause, which a group type makes
    /// a group (§2023:13.18.57.4 GR2 a), for the clauses the subject's own entry writes (<c>01 G TYPE T PROPERTY.</c>); a clause its type
    /// declaration also carries was reported there, and so was one the group a SAME AS clause copies carries
    /// (<see cref="DataItem.CopySource"/>). RECOVERED over <see cref="DataForests.CompositionForest"/> (every clone
    /// <c>ExpandTypes</c> made is repaired too). The recovery clears the clause, never the subordinates: for
    /// PICTURE that makes the entry the group its hierarchy declares (the model cannot hold an
    /// entry that is both), and for JUSTIFIED / BLANK WHEN ZERO it drops a flag no group consumer may read.</para></summary>
    private static void CheckElementaryOnlyClauses(DataBinder binder)
    {
        foreach (var item in binder.Forests.CompositionForest())
        {
            if (!item.HasSubordinates) continue;
            var written = ElementaryOnlyClausesOn(item);
            if ((item.CopySource ?? item.TypeDeclaration) is { HasSubordinates: true } source) written &= ~ElementaryOnlyClausesOn(source);
            foreach (var rule in ClausePlacementRules.Rules)
            {
                if (rule.Kind is not ClausePlacementKind.ElementaryOnly) continue;
                var present = written & rule.Clauses;
                if (present == DataClauseKind.None) continue;
                int n = item.Children.Count;
                using var _ = binder.Edition.At(item);
                binder.Edition.Error(rule.Code, $"data item '{item.DisplayName}': the {DataClauseKinds.Name(present)} "
                    + $"clause may be specified only at the elementary level ({EditionInfo.Designated(rule.RuleIn(binder.Edition.Edition))}) — this entry has {n} "
                    + $"subordinate {(n == 1 ? "entry" : "entries")}, so it is not an elementary item ("
                    + binder.Edition.Edition.Cite("§1985:III.2: an elementary item is a data item \"described as not being further logically subdivided\"",
                        "§2023:8.5.1.3.1: the elementary items are the subdivisions \"not further subdivided\"",
                        y2002: "§2002:8.5.1.2: the elementary items are the subdivisions \"not further subdivided\"",
                        y2014: "§2014:8.5.1.2: the elementary items are the subdivisions \"not further subdivided\"")
                    + "). Remove "
                    + (present == DataClauseKind.Picture && item.PictureText is { } pt
                        ? $"PICTURE {pt}" : $"the {DataClauseKinds.Name(present)} clause")
                    + " from this entry, or remove the subordinate entries");
            }
        }

        foreach (var item in binder.Forests.CompositionForest())
        {
            if (!item.HasSubordinates) continue;
            item.DescriptionRefused |= item.Pic is not null;   // an elementary item by its PICTURE, a group by its subordinates
            item.Pic = null;              // the entry becomes the group its hierarchy declares
            item.Justified = false;
            item.BlankWhenZero = false;
            item.Property = null;         // a refused PROPERTY defines no accessor (§2023:13.18.42.3 SR3)
        }
    }

    /// <summary>The <see cref="ClausePlacementKind.ElementaryOnly"/> subject clauses <paramref name="item"/>
    /// carries, read from the bound facts each clause leaves. ⛔ A clause joining an ElementaryOnly row adds its
    /// arm HERE and its recovery in <see cref="CheckElementaryOnlyClauses"/>; <c>DataClausePlacementDriftTests</c>
    /// is red for an ElementaryOnly subject this method does not report.</summary>
    private static DataClauseKind ElementaryOnlyClausesOn(DataItem item) =>
        (item.Pic is not null ? DataClauseKind.Picture : DataClauseKind.None)
        | (item.Justified ? DataClauseKind.Justified : DataClauseKind.None)
        | (item.BlankWhenZero ? DataClauseKind.BlankWhenZero : DataClauseKind.None)
        | (item.Property is not null ? DataClauseKind.Property : DataClauseKind.None);

    /// <summary>§2023:13.16.3 SR8 — every elementary item has a PICTURE or a synthesized profile by now.
    /// <para>Runs immediately after <c>UsageInheritancePass</c>, which is the last pass that can legitimately
    /// FILL a null <c>Pic</c> (a group header shedding its usage to leaves, §2023:13.18.60.4 GR1; a PICTURE-less
    /// INDEX or OBJECT REFERENCE leaf taking the inherited profile). Anything still null at this point is a
    /// declaration defect, not a pending adjudication.</para></summary>
    public void Run(DataBinder binder)
    {
        CheckElementaryOnlyClauses(binder);   // §2023:13.18.40.3 SR1 + §2023:13.16.3 SR11 — the table's ElementaryOnly rows
        foreach (var item in binder.Forests.ConformanceForest())
        {
            // The refused level-number is that entry's one diagnostic. A copied entry with no PICTURE was refused by this rule too, or by
            // the usage it inherits, which requires one and leaves the recovery profile (DescriptionInheritance.UsageInheritanceElementary).
            if (!item.IsPictureLessLeaf || item.LevelRefused || item.FaultIsOfCopySource(static d => d.IsPictureLessLeaf || d.Pic is { IsRecovery: true })) continue;
            // ⛔ NO CARVE-OUT, AND THE ABSENCE IS THE POINT. SR8 defers to SR9 in its own
            // words — "except as indicated in Syntax rule 9" — and SR9 is APPLIED, not excused: the
            // SynthesizeImpliedPictures pass gives every entry inside SR9's grant the PICTURE the rule implies
            // (DataBinder.ImpliedPicture.cs), so such an entry is not a picture-less leaf and this guard
            // never sees it. The FIGURATIVE case rides the same synthesis (§2023:8.3.3.1 makes a figurative constant a
            // literal; §2023:8.3.3.6.4 GR3 b/c supply the length SR9 takes "as specified in 8.3.3"), so no
            // exemption exists: one would let `01 G VALUE ALL "AB".` fall to the ONE-CHARACTER recovery item and
            // store "A", a silent wrong answer. What remains here is exactly SR8's own
            // population: a numeric literal VALUE (`01 F VALUE 42.`), the class-pointer figurative NULL, a
            // zero-length literal (SR9 excludes it by name), a Format-2 table VALUE (SR9 grants only the
            // data-item format), and an entry with no VALUE clause at all.
            using var _ = binder.Edition.At(item);
            binder.Edition.Error(DiagnosticCatalog.UsageClauseCompatibility,
                $"data item '{item.DisplayName}': a PICTURE clause shall be specified for an elementary "
                + "item (" + binder.Edition.Edition.CiteRule("§1985:VI.5.3.3 SR3", "§2023:13.16.3 SR8",
                    y2002: "§2002:13.14.2 SR8",
                    y2014: "§2014:13.16.2 SR8")
                + ") — it may be omitted only for "
                + binder.Edition.Edition.Cite("an index data item or the subject of the RENAMES clause",
                    "an item whose usage is "
                    + "binary-char, binary-short, binary-long, binary-double, float-short, float-long, "
                    + "float-extended, index, message-tag, object reference, pointer, function-pointer or "
                    + "program-pointer, or when a VALUE clause supplies an alphanumeric, boolean or national "
                    + "literal (SR9)",
                    // §2002:13.14.2 SR8 has no message-tag or function-pointer usage; §2014:13.16.2 SR8 adds function-pointer.
                    y2002: "an item whose usage is binary-char, binary-short, binary-long, binary-double, float-short, float-long, "
                    + "float-extended, index, object reference, pointer or program-pointer, or when a VALUE clause supplies an "
                    + "alphanumeric, boolean or national literal (SR9)",
                    y2014: "an item whose usage is binary-char, binary-short, binary-long, binary-double, float-short, float-long, "
                    + "float-extended, index, object reference, pointer, function-pointer or program-pointer, or when a VALUE "
                    + "clause supplies an alphanumeric, boolean or national literal (SR9)"));
        }

        // The recovery shape, over the COMPOSED forest so a TYPE/SAME AS clone of a defective template cannot
        // carry a null Pic into the emitter behind an already-reported diagnostic. Errors have been raised, so
        // the compile HALTS before codegen either way — this is the belt to that braces, and it is what makes
        // "no elementary item reaches the emitter without a Pic" an INVARIANT rather than a hope.
        foreach (var item in binder.Forests.CompositionForest())
            if (item.IsPictureLessLeaf)
                item.Pic = PicInfo.Recovery();
    }
}
