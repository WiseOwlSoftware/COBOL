// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckStrongTypeDeclarations pass of the per-unit resolve pipeline (RedefinesClassified to StrongTypeChecked).
/// </summary>
internal sealed class CheckStrongTypeDeclarationsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckStrongTypeDeclarations";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.RedefinesClassified;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.StrongTypeChecked;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    public void Run(DataBinder binder)
    {
        // §2023:13.18.57.3 SR4, the implicit case: "the subject of the entry shall not be implicitly or explicitly
        // redefined in whole or in part". An FD/SD's level-1 records are implicit redefinitions of one area
        // (§2023:13.18.33.4 GR3), and so are the records of a record-area SAME clause (§2023:12.4.6.4.4 GR2), so a
        // strongly-typed item anywhere in such a record is implicitly redefined by every other record sharing the
        // area. The sharing is symmetric (it does not matter which record the binder anchors the area on) so
        // both sides of each implicit pair are tested, and each strong item is reported once.
        var implicitlyRedefined = new HashSet<DataItem>(ReferenceEqualityComparer.Instance);
        foreach (var item in binder.Forests.AllItems())
            if (item.RedefinesImplicitly && item.RedefinesTarget is { } area)
                foreach (var (record, other) in new[] { (area, item), (item, area) })
                    if (FirstStrongItemIn(record) is { } strong && implicitlyRedefined.Add(strong))
                    {
                        using var _ = binder.Edition.At(strong);
                        string by = item.RedefinesKind is RedefinitionKind.SameRecordArea
                            ? $"a record-area SAME clause ({binder.Edition.Edition.CiteRuleFrom2002("§2002:12.3.6.3 GR2", "§2023:12.4.6.4.4 GR2", y2014: "§2014:12.4.6.3 GR2")})"
                            : $"the FD/SD's multiple level 1 entries ({binder.Edition.Edition.CiteRuleFrom2002("§2002:13.16.31.3 GR3", "§2023:13.18.33.4 GR3", y2014: "§2014:13.18.33.3 GR3")})";
                        binder.Edition.Error(DiagnosticArms.StrongTypeRedefined.StronglyTypedItemNotImplicitlyExplicitly,
                            strong.DisplayName, other.DisplayName, by);
                        binder.Edition.NoteEntryRefusalReported(strong);   // a statement naming the shared area adds nothing
                    }

        // A REDEFINES written in a TYPEDEF template is asked too: `05 G TYPE T2. 05 H REDEFINES G.`
        // in an unused template redefines the strongly-typed G from outside its strong subtree exactly as it would in
        // a record.
        foreach (var item in binder.Forests.ClauseResolutionForest())
            if (item.RedefinesKind is RedefinitionKind.Clause && item.RedefinesTarget is { } tgt
                && StrongTypeModel.IsStronglyTyped(tgt)
                && !ReferenceEquals(StrongTypeModel.StrongRoot(item), StrongTypeModel.StrongRoot(tgt)))
            {
                using var _ = binder.Edition.At(item);
                binder.Edition.Error(DiagnosticArms.StrongTypeRedefined.StronglyTypedItemNotRedefinedWhole, item.DisplayName,
                    tgt.DisplayName);
            }

        foreach (var owner in binder.Forests.RenamesOwners())
            foreach (var ren66 in owner.Renames66)
                if (ren66.Renames is { } ri
                    && ((ri.From is { } f && StrongTypeModel.IsStronglyTyped(f))
                        || (ri.Thru is { } t && StrongTypeModel.IsStronglyTyped(t))
                        || ri.SpanLeaves.Any(StrongTypeModel.IsStronglyTyped)))
                {
                    using var _ = binder.Edition.At(ren66);
                    binder.Edition.Error(DiagnosticArms.StrongTypeRenamed.RenamesRenamesStronglyTypedItemWhole, ren66.DisplayName);
                }
    }

    /// <summary>The outermost strongly-typed item in <paramref name="record"/>'s subtree (the record itself when it
    /// is a TYPE subject naming a STRONG type), or null: the "in whole or in part" population of §2023:13.18.57.3 SR4
    /// for a record that is implicitly redefined as a whole.</summary>
    internal static DataItem? FirstStrongItemIn(DataItem record)
    {
        if (record.StrongType) return record;
        foreach (var c in record.Children)
            if (FirstStrongItemIn(c) is { } s) return s;
        return null;
    }
}
