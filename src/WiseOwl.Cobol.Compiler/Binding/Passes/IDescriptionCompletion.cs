// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>Where a description-completion pass completes an entry's description (kb/Work PB6447): by COMPOSING it (an implied
/// PICTURE, a TYPE or SAME AS expansion: the entries it has and the clauses they carry) or by INHERITING into it what its
/// ancestors hand down (group USAGE, group SIGN). Every composition precedes every inheritance: a clause copy reads an entry as
/// it stood before its ancestors' USAGE and SIGN reached it, so the profile as written is recorded between the two
/// (<c>DescriptionDemand.CompleteDescriptionAhead</c>), and <see cref="BindPipeline.ValidateDescriptionCompletion"/> holds the
/// pipeline to that order.</summary>
internal enum DescriptionStage
{
    Composition,
    Inheritance,
}

/// <summary>⛔ A PASS THAT COMPLETES AN ENTRY'S DESCRIPTION — AND SO DECIDES ITS SIZE — DECLARES IT, AND THE PIPELINE'S ORDER IS THE
/// ONE ORDER (kb/Work PB6447). §2023:13.10.4 GR5/GR6 measure a constant's LENGTH OF / BYTE-LENGTH OF operand as described, and a
/// constant entry is bound before the pipeline runs, so the operand's subtree is completed AHEAD
/// (<c>DescriptionDemand.CompleteDescriptionAhead</c>) by every pass of <see cref="BindPipeline.Build"/> that implements this interface,
/// in the pipeline's order (<see cref="BindPipeline.DescriptionCompletion"/>). It used to be a hand-written copy of that order,
/// so a size-affecting pass added to the pipeline was silently absent from it and the operand was measured half-described
/// (the kb/Work PB2465 wrong answer).</summary>
internal interface IDescriptionCompletion : IBindPass
{
    /// <summary>Whether the pass composes the description or inherits into it.</summary>
    DescriptionStage Stage { get; }

    /// <summary>Complete <paramref name="subtree"/>'s description as this pass will complete it in the pipeline, now. Idempotent
    /// with the pass itself: the pipeline passes over what this did.</summary>
    void CompleteAhead(DataBinder binder, DataItem subtree);
}
