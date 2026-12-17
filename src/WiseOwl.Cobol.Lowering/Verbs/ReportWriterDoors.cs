// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE REPORT WRITER STATEMENTS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): what an object-oriented method's report statement
/// and the exception machinery's checking scope still write as text, taking the statement's nodes as holes. It belongs to no family and dies with them at the switchover.
/// </summary>
internal static class ReportWriterDoors
{
    /// <summary>The engine of the report at <paramref name="index"/> as an object-oriented class half reaches it (<c>RuntimeApi.ReportEngine</c>), where no program class has a tree.</summary>
    public static EmitExpr Engine(EmitBuilder b, int index, int depth) => b.Text(RuntimeApi.ReportEngine(index, depth), RuntimeRefs.Types.CobolReport);

    /// <summary>The cached selector delegate of an object-oriented method, the slot and the local function the method's text declares.</summary>
    public static EmitExpr CachedSelector(EmitBuilder b, string field, string selector, EmitType delegateType) =>
        b.Text($"{field} ??= __gi => {selector}(__gi, false)", delegateType);

    /// <summary>The statements <paramref name="calls"/> inside the checking scope of the size flags <paramref name="flags"/> (<see cref="EcEmitter.OpenGateFlags"/>), as a <c>try</c> the scope's
    /// <c>finally</c> closes.</summary>
    public static ImmutableArray<EmitStmt> UnderChecking(CodeWriter w, EmitBuilder b, EcEmitter ec, string[] flags, ImmutableArray<EmitStmt> calls) =>
        StatementDoor.Capture(w, b, () =>
        {
            using (ec.OpenGateFlags(flags))
            using (w.Block("try"))
                foreach (var call in calls) w.Node(call);
        });
}
