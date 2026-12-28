// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The LinkRedefinitions pass of the per-unit resolve pipeline (SignResolved to SignResolved): every REDEFINES clause's subject is
/// linked to its data-name-2 (<see cref="DataItem.SetRedefinition"/>) before any pass measures an item.
/// </summary>
/// <remarks>
/// <para><b>Why a pass of its own, and why here</b>. The
/// layout reads a redefiner's overlay off the resolved <see cref="DataItem.RedefinesTarget"/> (<c>BitLayout</c>'s walk: a redefining
/// child begins where its target does, §2023:13.18.44.4 GR1), never by matching the written data-name-2 again (the model reads the
/// symbol the table resolved). The link is not made by <see cref="ResolveRedefinesPass"/>, which
/// runs after <see cref="CheckStorageLimitsPass"/>, and that pass measures every item (<c>RecordLayout.ExceedsSizeLimit</c> through
/// <c>BitLayout.ExactExtentBits</c>, whose phase of a redefining bit group is its target's): measured before the link, a redefining
/// bit group would be placed at bit 0 of a byte instead of its target's bit. The SR8 size screen and the other entry rules still run in
/// <see cref="ResolveRedefinesPass"/>, after the size limit, because measuring an over-limit item narrows a size that no admitted item
/// has; the link measures nothing, so it runs first and every measure reads a linked overlay.</para>
/// <para><b>Link, then clear, one item at a time</b>. A clause whose data-name-2 names
/// no preceding entry is reported here (COBOL1577 for a method's level-01 entry, otherwise the unresolved-target error, COBOL1654)
/// and its written name cleared before the next item is linked: "no half-state, an unresolved redefiner is an ordinary entry".
/// <see cref="DataItem.RedefinedEntry"/> picks the nearest candidate that is no redefinition by reading each candidate's
/// <see cref="DataItem.RedefinesTargetName"/>, so a later redefiner linked while an earlier unresolved one still carried its name
/// would be linked as if that entry were a redefinition (<c>05 A. 05 A REDEFINES ZZ. 05 C REDEFINES A.</c> would link C to the first A)
/// and then screened as if it were ordinary (SR10's spurious "the entry 'A' between them defines new storage"). The link is the
/// resolution, so the resolution's verdict is reported with it; the entry rules over a linked pair stay in
/// <see cref="ResolveRedefinesPass"/>.</para>
/// </remarks>
internal sealed class LinkRedefinitionsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "LinkRedefinitions";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.SignResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <summary>Link each redefiner of the composed forest (roots, TYPE / SAME AS clones and the TYPEDEF templates:
    /// every clone's target feeds the layout) to the entry its REDEFINES clause names: §2023:13.18.44.3 SR4/SR7 and NOTE 1, the
    /// original definition among the same-named entries that precede it in its scope (<see cref="RedefinitionScopes"/>; the placement, never a
    /// qualifier: "Data-name-2 shall not be qualified", SR6). A template's own level-01 entry has no siblings to redefine.
    /// <para>Every clone is linked in its own scope (its target feeds the layout); only a written entry (no clone) is reported, so a
    /// type is diagnosed once, at its declaration.</para></summary>
    public void Run(DataBinder binder)
    {
        var scopes = new RedefinitionScopes(binder);
        foreach (var item in binder.Forests.CompositionForest())
            if (item.RedefinesTargetName is { } tname && !(item.Parent is null && item.IsTypedef))
            {
                item.SetRedefinition(binder.Symbols.RedefinedEntryOf(item, scopes.Of(item)), RedefinitionKind.Clause);
                if (item.RedefinesTarget is not null)
                {
                    // The written data-name-2 is a reference to the entry it is linked to.
                    if (item.ClonedFrom is null) binder.Symbols.RecordRedefinition(item);
                    continue;
                }
                if (item.ClonedFrom is null) ReportUnresolved(binder, item, item.RedefinesTargetDisplayName ?? tname);
                item.RedefinesTargetName = null;   // no half-state: an unresolved redefiner is an ordinary entry
            }
    }

    /// <summary>The one diagnostic of a REDEFINES clause whose data-name-2 names no preceding entry of its scope.</summary>
    private static void ReportUnresolved(DataBinder binder, DataItem item, string tname)
    {
        // The clause finds no entry because an entry's place was refused: the redefined entry is one whose level-number is, or this entry was written
        // below an elementary one. That report is the one diagnostic.
        if (item.Parent is { Pic: not null } or { DescriptionRefused: true }
            || binder.Forests.UnplacedEntryNamed(item.RedefinesTargetName) is not null)
        {
            binder.Edition.NoteEntryRefusalReported(item);
            return;
        }
        using var _ = binder.Edition.At(item);
        // A method 01 REDEFINES whose target isn't in the method's own roots is a scope error (never a silent cross-scope bind
        // to an object/program item), §2023:11.7.4 GR5 (COBOL1577).
        if (item.Parent is null && binder.Oo.RootOwner.ContainsKey(item.Root))
            binder.Edition.Error(DiagnosticArms.MethodRedefinesScope.RedefinesTargetMethodDataItemNot, tname, item.DisplayName);
        else if (SeparatedTargetOf(binder, item) is { } separated)
            binder.Edition.Error(DiagnosticArms.RedefinesTargetUnresolved.EntryLevelNumberNumericallyLowerThan, item.DisplayName, tname,
                $"{separated.Level:00}");
        else if (OtherLevelTargetOf(binder, item) is { } other)
            binder.Edition.Error(DiagnosticArms.RedefinesTargetUnresolved.LevelNumbersDataName2Subject, item.DisplayName, tname,
                $"{other.Level:00}", $"{item.Level:00}");
        else
            // A PROGRAM-scope miss is never silent: an item that kept RedefinesTargetName (so BitLayout /
            // ImageWidth / ByteWidth skip it as an overlay) against a null RedefinesTarget (so the emitter gives it its own
            // field) would have a storage shape no edition defines. One diagnostic; the item then binds as an ordinary entry.
            binder.Edition.Error(DiagnosticArms.RedefinesTargetUnresolved.DataName2DoesNotName, item.DisplayName, tname,
                binder.Edition.Edition.CiteRule($"§1985:VI.5.10.3 SR11; {binder.Edition.Edition.Citation()}",
                    "§2023:13.18.44.3 SR4/SR7/SR10; §2023:8.4.2.1", "§2002:13.16.42.2 SR5/SR8/SR11; §2002:8.4.1",
                    "§2014:13.18.44.2 SR4/SR7/SR10; §2014:8.4.1"));
    }

    /// <summary>The entry data-name-2 names in the same record at a level-number other than the subject's: an entry the subject is subordinate
    /// to, or one that precedes one of these. Null when no such entry is written.</summary>
    private static DataItem? OtherLevelTargetOf(DataBinder binder, DataItem item)
    {
        for (var at = item; at.Parent is { } above; at = above)
        {
            if (binder.Symbols.IsNamedByRedefinition(item, above)) return above;
            foreach (var sibling in above.Children)
            {
                if (ReferenceEquals(sibling, at)) break;
                foreach (var d in RecordTree.SelfAndDescendantsOf(sibling).Where(d => d.Level != item.Level))
                    if (binder.Symbols.IsNamedByRedefinition(item, d)) return d;
            }
        }
        return null;
    }

    /// <summary>The entry data-name-2 names that a lower level-number separates from the subject: one of the subject's level-number that precedes
    /// it in the same record under another superordinate entry. Null when no such entry is written.</summary>
    private static DataItem? SeparatedTargetOf(DataBinder binder, DataItem item)
    {
        for (var above = item.Parent; above?.Parent is { } record; above = record)
            foreach (var sibling in record.Children)
            {
                if (ReferenceEquals(sibling, above)) break;
                foreach (var d in RecordTree.DescendantsOf(sibling).Where(d => d.Level == item.Level))
                    if (binder.Symbols.IsNamedByRedefinition(item, d)) return d;
            }
        return null;
    }
}

/// <summary>
/// The entries a REDEFINES clause is resolved and screened among, one scope for all the clauses in it: the one statement of that scope,
/// read by <see cref="LinkRedefinitionsPass"/> (the link) and by <see cref="ResolveRedefinesPass"/> (§2023:13.18.44.3 SR10's
/// intervening-storage screen).
/// </summary>
internal sealed class RedefinitionScopes(DataBinder binder)
{
    private readonly Dictionary<object, RedefinitionScope> _scopes = new(ReferenceEqualityComparer.Instance);

    /// <summary>The scope of <paramref name="item"/>'s clause. A subordinate (02+) redefiner's siblings (correct in every scope). A top-level
    /// 01/77 METHOD redefiner's own section of the owning method (§2023:13.18.44.3, the target is a preceding item in the same data
    /// description; a method may not redefine
    /// object or program data, §2023:11.7.4 GR5, and cross-section local / LINKAGE aliasing is illegal, their storage classes differ),
    /// never the cross-scope global roots. Any other top-level redefiner, the unit's roots, narrowed to the subject's own section by
    /// <see cref="RedefinitionScope.Shares"/>.</summary>
    public RedefinitionScope Of(DataItem item)
    {
        if (item.Parent is { } parent) return Of(parent.Children);
        if (!binder.Oo.RootOwner.TryGetValue(item.Root, out var method)) return Of(binder.State.Forest.Roots);
        return Of(method.Binding!.LocalRoots) is var local && local.Holds(item) ? local : Of(method.Binding!.LinkageRoots);
    }

    private RedefinitionScope Of(IReadOnlyList<DataItem> entries) =>
        _scopes.TryGetValue(entries, out var scope) ? scope : _scopes[entries] = new(entries);
}
