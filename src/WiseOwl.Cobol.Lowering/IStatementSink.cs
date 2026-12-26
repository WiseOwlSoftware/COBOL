// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE ONE SEAM OF NESTED STATEMENT LOWERING (DESIGN-architecture-review §8.3; DESIGN-emit-tree.md section 4, "How a lowering hands back its statements"). A statement's
/// phrases, a condition's per-evaluation pre-ops and an EC-checked region nest arbitrary statements, so the verb emitters and the renderers reach the statement dispatch
/// (<see cref="StatementEmitter"/>) through this narrow interface, handed to each at construction by <see cref="UnitEmitters"/>. Each member RETURNS the nodes it lowered,
/// which the caller places in the body it builds. It is the only cycle of the per-unit emitter graph: every other collaborator is a constructor parameter built before its
/// consumer, and none holds a settable back-reference.
/// </summary>
internal interface IStatementSink
{
    /// <summary>Lower one statement: its nodes, and whether it unconditionally transfers control out of the paragraph case.</summary>
    Lowered EmitStatement(BoundStatement s);

    /// <summary>Lower a statement list, a region boundary of its own: its nodes, and whether the list ends by transferring control.</summary>
    Lowered EmitStatementList(IReadOnlyList<BoundStatement> stmts);

    /// <summary>The bounded dispatch that runs one procedure range from inside a statement.</summary>
    ImmutableArray<EmitStmt> EmitProcedureRange(PcRange range, string comment = "", Local? lastUsed = null);

    /// <summary>The test that no nonfatal condition of the statement being lowered has been handled by a USE procedure or a WHEN phrase, which its NOT phrase also needs
    /// (<see cref="EcCheckingEmitter.NothingHandled"/>); null where nothing can handle one. Asked by <see cref="Verbs.ConditionalPhrase"/> alone.</summary>
    EmitExpr? NothingHandled();
}

/// <summary>⛔ WHAT A STATEMENT'S LOWERING RETURNS (DESIGN-emit-tree.md section 4): its statements, in order, and whether they unconditionally transfer control out of the
/// paragraph case (an unconditional GO TO, STOP RUN, EXIT PARAGRAPH, GOBACK, …), after which the dispatcher lowers no more statements of the list. The caller places the
/// statements; dropping them is a build error (WOCA0009).</summary>
/// <param name="Statements">The statements, in the order they execute.</param>
/// <param name="Transfers">Whether they unconditionally transfer control out of the paragraph case.</param>
internal readonly record struct Lowered(ImmutableArray<EmitStmt> Statements, bool Transfers)
{
    /// <summary>Statements that fall through to the next statement.</summary>
    public static Lowered Through(ImmutableArray<EmitStmt> statements) => new(statements, false);

    /// <summary>Statements that end by transferring control out of the paragraph case.</summary>
    public static Lowered Transfer(ImmutableArray<EmitStmt> statements) => new(statements, true);
}
