// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The ResolveFiles pass: row 23 of the per-unit resolve pipeline (OccursResolved to FilesResolved), the FILE-CONTROL and
/// I-O-CONTROL resolution (FILE STATUS items, ASSIGN, collating sequences, keys, LINAGE, APPLY COMMIT).
/// <para>The rule code lives with the concern it belongs to, not with the pass (docs/rearchitecture/DESIGN-architecture-review.md
/// §8.3 (1)): the file-control rules are <see cref="FileControlBinder.ResolveFiles"/>, the VALUE OF
/// clause's data-names are <see cref="ObsoleteFdClauseBinder"/>'s, a RERUN clause's condition-name is <see cref="IoControlBinder"/>'s and the APPLY COMMIT clause's identifiers are <see cref="ApplyCommitBinder"/>'s, so this row
/// only schedules them.</para>
/// </summary>
internal sealed class ResolveFilesPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "ResolveFiles";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.OccursResolved;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.FilesResolved;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.Always;

    /// <inheritdoc/>
    public void Run(DataBinder binder)
    {
        binder.FileControl.ResolveFiles();
        binder.ObsoleteFdClauses.ResolveValueOfDataNames();   // §1985:VII.3.9.3 SR1, SR2
        binder.IoControl.ResolveRerunConditions();   // §1985:IV.4.3.8.1 SRL2.1 — a RERUN condition-name-1 a data item also spells
        binder.ApplyCommit.ResolveApplyCommit();   // §2023:12.4.6.3.3 — its identifiers, and SR9's FILE STATUS / LINAGE / RECORD items resolved above
    }
}
