// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ HOW A CONTROL-FLOW STATEMENT TAKES THE STATEMENTS IT NESTS (kb/Work PB6838 package 2-7; DESIGN-emit-tree.md section 5): an IF, an EVALUATE, a PERFORM and the rest build
/// their node and put it where the text stood (<c>CodeWriter.Node</c>); what they nest, another source statement or a producer that is not converted yet (a SET store, a debugging
/// section, an exception selection), is written by its own emitter and closed as nodes by <see cref="StatementDoor.Capture"/>, so the nested statements are nodes where their
/// families are converted and the one hatch where they are not.
/// </summary>
internal static class StatementNodes
{
    /// <summary>The statements <paramref name="write"/> writes, as nodes of <paramref name="b"/> (or their one hatch), recorded under the caller's site.</summary>
    public static ImmutableArray<EmitStmt> Written(EmitContext ctx, EmitBuilder b, Action write, [CallerFilePath] string file = "", [CallerMemberName] string member = "") =>
        StatementDoor.Capture(ctx.Writer, b, write, file, member);

    /// <summary>The statement list <paramref name="list"/> (a paragraph case, an IF branch, an inline PERFORM's body) as a <see cref="Block"/>; <paramref name="terminated"/>
    /// is whether it ends by transferring control out of the case (<see cref="IStatementSink.EmitStatementList"/>).</summary>
    public static Block List(EmitContext ctx, EmitBuilder b, IStatementSink statements, IReadOnlyList<BoundStatement> list, out bool terminated,
        [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        bool ends = false;
        var nodes = StatementDoor.Capture(ctx.Writer, b, () => ends = statements.EmitStatementList(list), file, member);
        terminated = ends;
        return b.Block(nodes);
    }

    /// <summary>The statement list <paramref name="list"/> as <see cref="Block"/> statements, for a caller that does not ask whether it terminates.</summary>
    public static ImmutableArray<EmitStmt> Statements(EmitContext ctx, EmitBuilder b, IStatementSink statements, IReadOnlyList<BoundStatement> list,
        [CallerFilePath] string file = "", [CallerMemberName] string member = "") =>
        StatementDoor.Capture(ctx.Writer, b, () => statements.EmitStatementList(list), file, member);

    /// <summary>Write <paramref name="nodes"/> where the emitter stands.</summary>
    public static void Put(EmitContext ctx, IEnumerable<EmitStmt> nodes)
    {
        foreach (var node in nodes) ctx.Writer.Node(node);
    }
}
