// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE STATEMENTS THE BINDER REFUSED OR DEFERRED, AS EMIT-TREE NODES (kb/Work PB7251; DESIGN-emit-tree.md section 4). A construct the binder recognizes and no lowering exists for
/// (<see cref="BoundUnsupported"/>) is the loud statement <c>NotImplemented.Run(feature)</c> (DESIGN section 1.4: it fails at run time, never silently); a statement of an unexpanded
/// parameterized definition (<see cref="BoundDeferredToExpansion"/>, kb/Work PB2937) and a statement a refusal left (<see cref="BoundRejected"/>, kb/Work PB909) can never reach code
/// generation, and arriving here is a pipeline defect that throws.
/// </summary>
internal static class BinderResidueNodes
{
    /// <summary>The loud statement of the unsupported construct <paramref name="n"/>, which stands where the statement stands.</summary>
    public static ImmutableArray<EmitStmt> Unsupported(EmitContext ctx, DispatchState dispatch, BoundUnsupported n)
    {
        var b = dispatch.Builder;
        using var family = b.Family(EmitFamily.BinderResidue);
        return [EmitText.LoudStmt(b, n.Feature)];
    }

    /// <summary>A skeleton's bound tree is never emitted (<c>OoDriver.SkeletonClasses</c>): reaching one here is a pipeline defect.</summary>
    public static Exception Deferred(BoundDeferredToExpansion n) => new InvalidOperationException(
        $"a statement of an unexpanded parameterized definition ({n.Construct}) reached code generation (kb/Work PB2937)");

    /// <summary>A refusal can never be compiled into a program: <see cref="BoundRejected.Report"/> recorded an error, and an error fails the compile before code generation. Arriving
    /// here means that invariant broke, and emitting anything — a no-op, a loud stage — would ship a statement the source got wrong.</summary>
    public static Exception Rejected(BoundRejected n) => new InvalidOperationException(
        $"a statement refused under {n.Code ?? "a callee's diagnostic"} reached code generation (kb/Work PB909)");
}
