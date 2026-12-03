// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.CodeGen;

/// <summary>
/// ⛔ THE ONE SEAM OF NESTED STATEMENT EMISSION (kb/Work PB6264; DESIGN-architecture-review §8.3). A statement's phrases, a condition's
/// per-evaluation pre-ops and an EC-checked region nest arbitrary statements, so the verb emitters and the renderers reach the statement
/// dispatch (<see cref="StatementEmitter"/>) through this narrow interface, handed to each at construction by <see cref="UnitEmitters"/>.
/// It is the only cycle of the per-unit emitter graph: every other collaborator is a constructor parameter built before its consumer, and
/// <c>EmitterWiringDriftTests</c> refuses a settable back-reference.
/// </summary>
internal interface IStatementSink
{
    /// <summary>Emit one statement; true when it unconditionally transfers control out of the paragraph case.</summary>
    bool EmitStatement(BoundStatement s);

    /// <summary>Emit a statement list, a region boundary of its own; true when the list ends by transferring control.</summary>
    bool EmitStatementList(IReadOnlyList<BoundStatement> stmts);

    /// <summary>Emit the bounded dispatch that runs one procedure range from inside a statement.</summary>
    void EmitProcedureRange(PcRange range, string comment = "", string? lastUsedFlag = null);
}
