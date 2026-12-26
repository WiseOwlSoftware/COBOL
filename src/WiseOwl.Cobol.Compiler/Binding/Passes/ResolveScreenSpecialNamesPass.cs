// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// Names the data items of the SPECIAL-NAMES clauses CURSOR and CRT STATUS (ISO §2023:12.3.7.3 SR4, SR29, SR30) once the unit's
/// data division is bound. The rules are <see cref="ScreenSpecialNameClauses.Resolve"/>'s; this pass schedules them beside the other
/// clause operands that name a data item (<see cref="ResolveFilesPass"/>).
/// </summary>
internal sealed class ResolveScreenSpecialNamesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "ResolveScreenSpecialNames";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.FilesResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <inheritdoc/>
    public void Run(DataBinder binder) => ScreenSpecialNameClauses.Resolve(binder);
}
