// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckConstantRecordSubtrees pass: row 3 of the per-unit resolve pipeline (TypesExpanded to TypesExpanded).
/// </summary>
/// <remarks>
/// <para><b>Placement in the pipeline.</b>
/// What a CONSTANT RECORD's composed description may not contain — §2023:13.16.3 SR13, §2023:13.18.40.3 SR32, §2023:13.18.38.3 SR19/SR23/SR33. Rules about an item's POSITION, so they are asked of the COMPOSED forest: immediately after ExpandTypes, which supplies the TYPE / SAME AS clones, and before anything clears a flag the rule reads.
/// </para>
/// <para>
/// What a CONSTANT RECORD's composed description may not contain: §2023:13.16.3 SR13 (the excluded clauses),
/// §2023:13.18.40.3 SR32 (no format 2 PICTURE) and §2023:13.18.38.3 SR19 / SR23 / SR33 (the OCCURS formats). Every one is a rule
/// about an item's POSITION — the record item itself, or "any data item subordinate to" it — so it is a property of the COMPOSED
/// entry, and the pass walks <see cref="DataForests.CompositionForest"/> after <c>ExpandTypes</c>. The screens do not run at
/// entry-attach time (<c>BindEntries</c>), which sees only the entries the programmer WROTE: an item a
/// <c>TYPE</c> or <c>SAME AS</c> reference brings into the record would never be asked, so
/// <c>01 T TYPEDEF. 05 X PIC 9 BLANK WHEN ZERO. 01 C CONSTANT RECORD. 05 Y TYPE T.</c> would compile clean
/// (the two-arm dispatch, feedback_two_arm_dispatch). The record item itself is composed the same way: the effect of
/// <c>01 C CONSTANT RECORD TYPE T</c> and of <c>SAME AS S</c> is "as though the data description ... had been coded in place"
/// (§2023:13.18.57.4 GR1, §2023:13.18.49.4 GR1). The clauses WRITTEN in the record's own entry are asked in <c>BindEntry</c>, where
/// the written clause set exists and a violation clears <see cref="DataItem.IsConstantRecord"/>, so an excluded clause this pass
/// finds on the record item came from the referenced description. A BASED clause brought there is
/// <c>TypeExpansion.ScreenComposedBased</c>'s, which clears the flag.
/// </para>
/// </remarks>
internal sealed class CheckConstantRecordSubtreesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckConstantRecordSubtrees";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.ConstantRecord;

    /// <summary>The composed screens of a CONSTANT RECORD, ONE walk over the record item and its descendants. SR13, SR32 and
    /// SR33 name the record item and the items subordinate to it; §2023:13.18.38.3 SR19 and SR23 name the subordinate ones
    /// alone.</summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.Forests.CompositionForest())
        {
            if (!item.IsWithinConstantRecord) continue;
            bool subordinate = !item.IsConstantRecord;
            using var _ = binder.Edition.At(item);
            string name = item.DisplayName;

            // §2023:13.16.3 SR13 ¶1. The excluded clauses are the written-clause set
            // DataClauseKinds.ConstantRecordExcluded; the item carries a flag for each one it can hold. A select-when clause is
            // refused where it is written (§2023:13.18.51.3 SR1, level 1 only) and is no part of a copied description, and a level-88
            // entry's content-validation VALUE is §2023:13.18.63.3 SR25's own refusal.
            if (ExcludedClausesOf(item) is var excluded && excluded != DataClauseKind.None)
                binder.Edition.Error(DiagnosticCatalog.ConstantRecordRule,
                    $"'{name}': the ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and "
                    + "TYPEDEF clauses and validation-clauses shall not be specified in "
                    + (subordinate
                        ? "any data description entry subordinate to a data description entry with"
                        : "the same data description entry with")
                    + " the CONSTANT RECORD clause (ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.16.2 SR13", "§2023:13.16.3 SR13") + "); "
                    + (subordinate
                        ? $"this entry specifies {DataClauseKinds.Name(excluded)}"
                        : $"the TYPE or SAME AS clause brings {DataClauseKinds.Name(excluded)} into this entry"));

            // §2023:13.18.40.3 SR32: a format 2 PICTURE clause shall not be specified in a data item described with the
            // CONSTANT RECORD clause, or in any data item subordinate to one.
            if (item.Pic is { LocaleEdit: not null })
                binder.Edition.Error(DiagnosticCatalog.PictureLocaleFormat2Violation,
                    $"'{name}': a format 2 PICTURE clause shall not be specified in "
                    + (subordinate ? "any data item subordinate to a data item" : "a data item")
                    + " described with the CONSTANT RECORD clause (ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.18.40.2 SR29", "§2023:13.18.40.3 SR32") + ")");

            // §2023:13.18.38.3: SR33 bars the dynamic-capacity-table format (Format 4) on the record's items INCLUDING the
            // CONSTANT RECORD item; SR19 bars a Format 2 table, and SR23 the DEPENDING phrase of ANY format (the
            // report-writer Format 3 spelling the data division admits), in a SUBORDINATE item. A fixed Format 1
            // table stays legal.
            if (item.OccursSpec is not { } occurs) continue;
            if (occurs.IsDynamic)
                binder.Edition.Error(DiagnosticCatalog.ConstantRecordRule,
                    $"'{name}': the dynamic-capacity-table format of the OCCURS clause shall not be specified in any data "
                    + "item described with the CONSTANT RECORD clause or any data item subordinate to one "
                    + $"({binder.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR33", "§2023:13.18.38.3 SR33")})");
            else if (subordinate && occurs.DependingOperand is not null)
                binder.Edition.Error(DiagnosticCatalog.ConstantRecordRule,
                    $"'{name}': a format 2 OCCURS clause, and the DEPENDING phrase of any OCCURS format, shall not be "
                    + "specified in any data item subordinate to a data item described with the CONSTANT RECORD clause "
                    + "(ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.18.38.2 SR19", "§2023:13.18.38.3 SR19") + ", SR23)");
        }
    }

    /// <summary>The <see cref="DataClauseKinds.ConstantRecordExcluded"/> clauses this composed item carries.</summary>
    private static DataClauseKind ExcludedClausesOf(DataItem item)
    {
        var found = DataClauseKind.None;
        if (item.IsAnyLength) found |= DataClauseKind.AnyLength;
        if (item.IsBased) found |= DataClauseKind.Based;
        if (item.BlankWhenZero) found |= DataClauseKind.BlankWhenZero;
        if (item.IsDynamicLength) found |= DataClauseKind.DynamicLength;
        if (item.Synchronized is not null) found |= DataClauseKind.Synchronized;
        if (item.IsTypedef) found |= DataClauseKind.Typedef;
        if (item.HasValidationClauses) found |= DataClauseKind.Validation;
        return found & DataClauseKinds.ConstantRecordExcluded;
    }
}
