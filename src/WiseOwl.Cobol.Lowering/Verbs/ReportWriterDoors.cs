// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOOR OF THE REPORT WRITER STATEMENTS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the exception machinery's checking scope a presenting
/// statement still writes as text, taking the statement's nodes as holes. It belongs to no family and dies with that text at the switchover.
/// </summary>
internal static class ReportWriterDoors
{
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
