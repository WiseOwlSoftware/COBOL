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
/// What a CONSTANT RECORD's SUBTREE may not contain — §2023:13.16.3 SR13, §2023:13.18.40.3 SR32, §2023:13.18.38.3 SR19/SR23/SR33. Rules about an item's POSITION, so they are asked of the COMPOSED forest: immediately after ExpandTypes, which supplies the TYPE / SAME AS clones, and before anything clears a flag the rule reads.
/// </para>
/// <para>
/// What a CONSTANT RECORD's SUBTREE may not contain: §2023:13.16.3 SR13 (the excluded clauses),
/// §2023:13.18.40.3 SR32 (no format 2 PICTURE) and §2023:13.18.38.3 SR19 / SR23 / SR33 (the OCCURS formats). Every one is a rule
/// about an item's POSITION — "any data item subordinate to" a CONSTANT RECORD — so it is a property of the COMPOSED
/// entry, and the pass walks <see cref="DataBinder.CompositionForest"/> after <c>ExpandTypes</c>. The screens do not run at
/// entry-attach time (<c>BindEntries</c>), which sees only the entries the programmer WROTE: an item a
/// <c>TYPE</c> or <c>SAME AS</c> reference brings into the record would never be asked, so
/// <c>01 T TYPEDEF. 05 X PIC 9 BLANK WHEN ZERO. 01 C CONSTANT RECORD. 05 Y TYPE T.</c> would compile clean
/// (the two-arm dispatch, feedback_two_arm_dispatch). The same-ENTRY half of SR13 stays in <c>BindEntry</c>, where the
/// written clause set exists.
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

    /// <summary>The subordinate screens of a CONSTANT RECORD, ONE walk. The record item itself is asked only SR33
    /// ("described with the CONSTANT RECORD clause or any data item subordinate to" one); every rule that says
    /// "subordinate" is asked of the descendants.</summary>
    public void Run(DataBinder binder)
    {
        foreach (var item in binder.CompositionForest())
        {
            if (!item.IsWithinConstantRecord) continue;
            bool subordinate = !item.IsConstantRecord;
            using var _ = binder.Edition.At(item);
            string name = item.DisplayName;

            // §2023:13.16.3 SR13 ¶1 (the subordinate half). The excluded clauses are the written-clause set
            // DataClauseKinds.ConstantRecordExcluded; the item carries a flag for each one it can hold. A select-when clause is
            // refused where it is written (§2023:13.18.51.3 SR1, level 1 only) and never reaches a subordinate item, and a level-88
            // entry's content-validation VALUE is §2023:13.18.63.3 SR25's own refusal.
            if (subordinate && ExcludedClausesOf(item) is var excluded && excluded != DataClauseKind.None)
                binder.Edition.Error(DiagnosticCatalog.ConstantRecordRule,
                    $"'{name}': the ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when, SYNCHRONIZED, and "
                    + "TYPEDEF clauses and validation-clauses shall not be specified in any data description entry "
                    + "subordinate to a data description entry with the CONSTANT RECORD clause (ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.16.2 SR13", "§2023:13.16.3 SR13") + "); "
                    + $"this entry specifies {DataClauseKinds.Name(excluded)}");

            // §2023:13.18.40.3 SR32: a format 2 PICTURE clause shall not be specified in any data item subordinate to a
            // data item described with the CONSTANT RECORD clause.
            if (subordinate && item.Pic is { LocaleEdit: not null })
                binder.Edition.Error(DiagnosticCatalog.PictureLocaleFormat2Violation,
                    $"'{name}': a format 2 PICTURE clause shall not be specified in any data item subordinate to a data "
                    + "item described with the CONSTANT RECORD clause (ISO " + binder.Edition.Edition.CiteFrom2014("§2014:13.18.40.2 SR29", "§2023:13.18.40.3 SR32") + ")");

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
