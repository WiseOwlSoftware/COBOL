// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckSignClauses pass: row 10 of the per-unit resolve pipeline (UsageResolved to UsageResolved).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// The §2023:13.18.52.3 SR1/SR2 SIGN clause subject screen. Placed HERE for the ALIGNED screen's reason — SR1's group bullet asks the group KIND (a bit group can be one by §2023:13.16.4 GR1 inheritance) and SR2 asks the elementary item's usage (§2023:13.18.60.4 GR1 can supply it) — and BEFORE InheritSignClauses, because a refused clause is cleared and must not go on to shed onto subordinates.
/// </para>
/// </remarks>
internal sealed class CheckSignClausesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckSignClauses";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.UsageResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>The group kinds §2023:13.18.52.3 SR1's third bullet admits.</summary>
    private const GroupKinds SignClauseGroupKinds =
        GroupKinds.Alphanumeric | GroupKinds.National | GroupKinds.StronglyTyped;

    /// <summary>§2023:13.18.52.3 SR1/SR2 over every data description entry that wrote a SIGN clause, and over the subject of a SAME AS
    /// clause whose data-name-1 wrote one: the clause is as though coded there (§2023:13.18.49.4 GR1), beside a usage that may be another
    /// (GR3), so a fault the source does not have is the subject's (<see cref="DataItem.FaultIsOfCopySource"/>). A violation
    /// CLEARS the clause, so the item binds under an already-failed compile exactly as if it had not been written
    /// (the <c>CheckAlignedClauses</c> discipline).</summary>
    public void Run(DataBinder binder)
    {
        var defective = new List<DataItem>();
        foreach (var item in binder.ConformanceForest())
        {
            if (Defect(item) is { } defect)
            {
                defective.Add(item);
                if (item.FaultIsOfCopySource(d => Defect(d) is not null)) continue;
                using var _ = binder.Edition.At(item);
                binder.Edition.Error(DiagnosticCatalog.SignClauseSubject,
                    $"data item '{item.DisplayName}': {defect}");
            }
            else if (item.IsGroup && item.Writes(DataClauseKind.Sign))
                GateGroupSignSubordinates(binder, item);
        }
        foreach (var item in defective)
        {
            item.OwnSign = null;
            item.DescriptionRefused |= !item.IsGroup;   // the clause and the PICTURE or usage contradict each other
        }

        string? Defect(DataItem item) => !HoldsWrittenSign(item) || item is { IsGroup: false, IsUndescribed: true } ? null
            : item.IsGroup ? SignClauseGroupDefect(ItemCategory.GroupKindsOf(item), binder.Edition.Edition)
            : ClauseSubjectRules.SignClauseElementaryDefect(item.Pic, item.PictureText, "data description entry", binder.Edition.Edition,
                reportGroup: false);
    }

    /// <summary>Does the entry of <paramref name="item"/> write the SIGN clause, or the entry its SAME AS clause names, through any number of them? A
    /// clause that only a group writes "applies only to numeric items whose picture character-string contains the symbol 'S'"
    /// (§2023:13.18.52.4 GR1), at the subject that has it by §2023:13.18.49.4 GR5 as at data-name-1, and breaks no rule of either
    /// (determination D-SAME-AS-GROUP-SIGN).</summary>
    private static bool HoldsWrittenSign(DataItem item) =>
        item.Writes(DataClauseKind.Sign) || item.ClonedFrom is null && item.SameAsSource is { } source && HoldsWrittenSign(source);

    /// <summary>⛔ THE COBOL-85 GROUP SUBJECT IS NARROWER. §1985:VI.5.12.3 SR1 admits the clause on "a
    /// group item containing at least one such numeric data description entry", and §1985:VI.5.12.3 SR2 requires that
    /// the entries it applies to "must be described, implicitly or explicitly, as USAGE IS DISPLAY". §2002:13.16.50.2
    /// and §2023:13.18.52.3 keep neither: SR1 admits "an alphanumeric group item, national group item, or strongly-typed
    /// group item" and SR2 restricts only "an elementary item for which the SIGN clause is specified" (§2002:F.2 states
    /// the first change, its item 124). Each relaxation is a construct row introduced at 2002 (the edge QUOTED from both
    /// editions' texts, VCR row 7.40), so the 85
    /// compiler refuses what the 85 text refuses through the canonical funnel, and later editions take the 2023 rules.
    /// A subordinate that writes its own SIGN clause is the subject of that clause (§2023:13.18.52.4 GR2/GR3), so the group's
    /// clause applies neither to it nor below it.</summary>
    private static void GateGroupSignSubordinates(DataBinder binder, DataItem group)
    {
        string where = $"data item '{group.DisplayName}'";
        using var _ = binder.Edition.At(group);
        if (!DataItem.DescendantsOf(group).Any(IsSignedNumericEntry))
            ConstructRegistry.Check(binder.Edition.Edition, binder.Edition.Sink, Constructs.SignGroupUnsignedSubordinates2002, where);
        if (SignedSubordinatesTheClauseReaches(group).FirstOrDefault(d => d.Pic!.Usage is not Usage.Display) is { } other)
            ConstructRegistry.Check(binder.Edition.Edition, binder.Edition.Sink, Constructs.SignGroupNondisplaySubordinate2002,
                $"{where} over '{other.DisplayName}' (USAGE {UsageFamilies.UsageWord(other.Pic!.Usage)})");
    }

    /// <summary>A numeric data description entry whose WRITTEN picture character-string contains the symbol 'S' — the
    /// entry both editions' SIGN rules name; at --std 85 a BLANK WHEN ZERO promotion of one is such an entry too
    /// (<see cref="PicInfo.PictureIsSignedNumeric"/>).</summary>
    internal static bool IsSignedNumericEntry(DataItem d) =>
        d.IsElementary && d.Pic is { PictureIsSignedNumeric: true } && d.PictureText is not null;

    /// <summary>The signed numeric items below <paramref name="group"/> that its own clause applies to: every one not
    /// at or under a subordinate entry that writes its own SIGN clause (§2023:13.18.52.4 GR2/GR3).</summary>
    private static IEnumerable<DataItem> SignedSubordinatesTheClauseReaches(DataItem group)
    {
        // An explicit stack; a subordinate with its own SIGN clause ends its branch.
        var pending = new Stack<DataItem>();
        for (int i = group.Children.Count - 1; i >= 0; i--) pending.Push(group.Children[i]);
        while (pending.Count > 0)
        {
            var c = pending.Pop();
            if (c.OwnSign is not null) continue;
            if (IsSignedNumericEntry(c)) yield return c;
            for (int i = c.Children.Count - 1; i >= 0; i--) pending.Push(c.Children[i]);
        }
    }

    /// <summary>SR1's group bullet — null when <paramref name="kinds"/> is one it admits.</summary>
    private static string? SignClauseGroupDefect(GroupKinds kinds, EditionInfo edition) =>
        (kinds & SignClauseGroupKinds) != 0 ? null
            : "the SIGN clause may be specified for a group item only when it is an alphanumeric group item, "
              + $"national group item, or strongly-typed group item ({edition.CiteRule("§1985:VI.5.12.3 SR1", "§2023:13.18.52.3 SR1",
                  y2002: "§2002:13.16.50.2 SR1",
                  y2014: "§2014:13.18.52.2 SR1")}) — this entry is one of the "
              + $"{ItemCategory.Spell(kinds)}";
}
