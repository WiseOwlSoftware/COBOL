// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The CheckAnyLengthPlacement pass (TypesExpanded to TypesExpanded): the ANY LENGTH placement rules (§2023:13.18.2.3 SR2-SR4,
/// <see cref="ProcedureHeaderBinder.SweepAnyLength"/>) asked of the composed entries.
/// </summary>
/// <remarks>A SAME AS clause acts "as though the data description identified by data-name-1 had been coded in place" of it
/// (§2023:13.18.49.4 GR1), and that rule's list of excluded clauses does not name ANY LENGTH, so an entry that names an ANY LENGTH item
/// has the clause where it stands: working storage, a level 5 entry or a linkage item the header does not name is refused. The
/// written entries were asked when the header was bound; asked again, a legal one stays as it is and a refused one no longer has
/// the clause.</remarks>
internal sealed class CheckAnyLengthPlacementPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "CheckAnyLengthPlacement";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.TypesExpanded;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <inheritdoc/>
    public void Run(DataBinder binder)
    {
        var methodRoots = binder.Oo.MethodScopedRoots;
        binder.Linkage.SweepAnyLength(binder.State.Forest.Roots.Where(r => !methodRoots.Contains(r)).SelectMany(RecordTree.SelfAndDescendantsOf));
        foreach (var method in binder.Oo.BoundMethods)
            binder.Oo.SweepAnyLength(method, method.Binding!.LocalRoots.Concat(method.Binding.LinkageRoots).SelectMany(RecordTree.SelfAndDescendantsOf));
    }
}
