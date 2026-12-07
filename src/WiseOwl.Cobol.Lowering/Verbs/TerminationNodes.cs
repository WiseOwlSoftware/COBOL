// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TERMINATION STATEMENTS AS EMIT-TREE NODES (kb/Work PB6893; the plan's P1b; DESIGN-emit-tree.md section 4): STOP RUN, STOP literal, GOBACK and EXIT PROGRAM,
/// and the return to the activator they share, built from <c>RuntimeRefs</c> for every runtime member and from the program shell's own fields and parameter, with no
/// hole and no text of their own.
/// <para><b>What it converts.</b> STOP RUN with no status phrase or with <c>WITH {NORMAL|ERROR} STATUS</c> and no value (§2023:14.9.42.4 GR2, GR3, GR5: the status
/// 0 or 1 passed by <c>RunUnit.SetExitStatus</c> before <c>throw new StopRun()</c>); STOP literal (the X3.23-1985 operator message, a line on the standard error stream,
/// and execution continues); GOBACK (§2023:14.9.18.4: GR6's EC-FLOW-GLOBAL-GOBACK raise, the EC-FLOW-GLOBAL-EXIT raise of §2002:14.8.17.3 GR1 and GR3, a named
/// RAISING condition staged for the activator under <c>__asCalled</c> (GR1b, GR3), the main program's status (GR3, GR10) and the return); EXIT PROGRAM
/// (§2023:14.9.14.4 GR2 and GR3: under <c>__asCalled</c> the staging and the return, CONTINUE otherwise). The RETURNING move of a GOBACK is the MOVE family's and is
/// emitted by it between the two halves this class builds.</para>
/// <para><b>What it refuses, and keeps as text</b> (kb/Work PB6896 owns each): a unit with no program class (an OO class's method may execute STOP RUN, and
/// those units have no <see cref="EmitContext.Tree"/>); a status VALUE (its integer is <c>NumericRenderer.ExitStatus</c>'s text, the numeric-expression family's);
/// a RAISING LAST EXCEPTION or RAISING identifier phrase (its object test is <c>EcEmitter.ObjectApplicableTest</c>'s text and its sender <c>PlaceRenderer</c>'s);
/// and an EXIT PROGRAM whose enclosing statements owe after-statement debugging sections (<c>DebugTriggerEmitter.LandBeforeTransfer</c>'s text). A refusal
/// builds nothing and the statement keeps the text <see cref="CallEmitter"/> or <c>StatementEmitter</c> writes.</para>
/// </summary>
internal static class TerminationNodes
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The detail EC-FLOW-GLOBAL-GOBACK carries (§2023:14.9.18.4 GR6), the text's and the tree's.</summary>
    internal const string GlobalGobackDetail =
        "a GOBACK statement executed within the range of a USE ... GLOBAL declarative procedure of the same program (ISO 14.9.18.4 GR6)";

    /// <summary>The detail EC-FLOW-GLOBAL-EXIT carries for <paramref name="statement"/> (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2), the text's and the tree's.</summary>
    internal static string GlobalExitDetail(string statement) =>
        $"{statement} executed within the range of a USE ... GLOBAL declarative procedure of the same element (ISO §2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2)";

    /// <summary>What a GOBACK that operates as an EXIT PROGRAM or EXIT FUNCTION statement names itself in EC-FLOW-GLOBAL-EXIT's detail (§2002:14.8.17.3 GR1, GR3).</summary>
    internal const string GobackAsExit = "a GOBACK statement operating as an EXIT PROGRAM or EXIT FUNCTION statement";

    /// <summary>What an EXIT PROGRAM statement names itself in EC-FLOW-GLOBAL-EXIT's detail.</summary>
    internal const string ExitProgram = "an EXIT PROGRAM statement";

    // ── STOP ───────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>STOP RUN [WITH {NORMAL|ERROR} STATUS]</c> (§2023:14.9.42.4 GR5, GR6): the status passed to the operating system, then the run unit's end signal. False for
    /// a status VALUE and in a unit with no program class.</summary>
    public static bool TryStopRun(EmitContext ctx, BoundStop n, [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree || n.Status is { Value: not null }) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (n.Status is { } status) list.Add(SetExitStatus(b, status));
        list.Add(b.Throw(b.New(RuntimeRefs.StopRun.New)));
        statements = list.ToImmutable();
        return true;
    }

    /// <summary>X3.23-1985 <c>STOP literal</c>: the literal communicated to the operator, one line on the standard error stream; execution continues. False in a unit with no
    /// program class.</summary>
    public static bool TryStopLiteral(EmitContext ctx, BoundStopLiteral n, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        statement = b.Do(b.Call(RuntimeRefs.TextWriter.WriteLine, b.Call(RuntimeRefs.Console.get_Error, null), b.Constant(Text, n.Text)));
        return true;
    }

    // ── GOBACK and EXIT PROGRAM ────────────────────────────────────────────────────────────────

    /// <summary>GOBACK (§2023:14.9.18): <paramref name="before"/> are the statements before the RETURNING move (GR6's raise, the EXIT raise of §2002:14.8.17.3), and
    /// <paramref name="after"/> the ones after it (the RAISING staging, the status, the return). False when a phrase is refused (the class summary).</summary>
    public static bool TryGoback(EmitContext ctx, DispatchState dispatch, EcEmitter ec, BoundGoback g,
        [NotNullWhen(true)] out ImmutableArray<EmitStmt> before, [NotNullWhen(true)] out ImmutableArray<EmitStmt> after)
    {
        before = after = default;
        if (ctx.Tree is not { } tree || g.Status is { Value: not null } || g.Raising is { EcName: null }) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        var head = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.18.4 GR6: the condition exists when the statement executes, before the return (CallEmitter.EmitGoback states the rule in full).
        if (InGlobalDeclarativeRange(b, tree, dispatch) is { } inRange && ec.EnabledHere("EC-FLOW-GLOBAL-GOBACK"))
            head.Add(b.If(inRange, b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.FlowGlobalGobackError, null, b.Constant(Text, GlobalGobackDetail))))));
        if (FlowGlobalExit(b, tree, dispatch, ec, GobackAsExit) is { } exit) head.Add(exit);
        var tail = ImmutableArray.CreateBuilder<EmitStmt>();
        if (g.Raising is { } raising)
            tail.Add(b.Commented(b.If(AsCalled(b, tree), b.Block(Staging(b, raising))), "§2023:14.9.18.4 GR1b/GR3 — a main-program GOBACK ignores RAISING", CommentPlacement.OwnLine));
        if (g.Status is { } status)
            tail.Add(b.Commented(b.If(b.Unary(UnaryOp.Not, AsCalled(b, tree)), b.Block(SetExitStatus(b, status))),
                "§2023:14.9.18.4 GR3/GR10 — a main program passes the status", CommentPlacement.OwnLine));
        tail.AddRange(ReturnToActivator(b, dispatch, "return to the activator; in a main program ≡ STOP (ISO §2023:14.9.18.4 GR2/GR3)"));
        (before, after) = (head.ToImmutable(), tail.ToImmutable());
        return true;
    }

    /// <summary>EXIT PROGRAM [RAISING] (§2023:14.9.14 Format 2): the EXIT raise of §2002:14.8.13.3 GR2, then under <c>__asCalled</c> the staging and the return (GR3); CONTINUE
    /// in a program not under a calling runtime element (GR2). False when a phrase is refused or the enclosing statements owe debugging sections (the class summary).</summary>
    public static bool TryExitProgram(EmitContext ctx, DispatchState dispatch, EcEmitter ec, DebugTriggerEmitter debug, BoundExitProgram ep,
        [NotNullWhen(true)] out ImmutableArray<EmitStmt> statements)
    {
        statements = default;
        if (ctx.Tree is not { } tree || ep.Raising is { EcName: null } || debug.OwesBeforeTransfer) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (FlowGlobalExit(b, tree, dispatch, ec, ExitProgram) is { } exit) list.Add(exit);
        var called = ImmutableArray.CreateBuilder<EmitStmt>();
        if (ep.Raising is { } raising) called.Add(Staging(b, raising));
        called.AddRange(ReturnToActivator(b, dispatch, ep.Raising is null ? null : "return to the activator (ISO §2023:14.9.14.4 GR3)"));
        list.Add(b.Commented(b.If(AsCalled(b, tree), b.Block(called.ToImmutable())),
            ep.Raising is null ? "ISO §2023:14.9.14.4 GR2: CONTINUE in a non-called program; GR3: return in a called one" : "GR2 — a non-called program raises nothing, even with RAISING",
            CommentPlacement.OwnLine));
        statements = list.ToImmutable();
        return true;
    }

    /// <summary>The return of the program being emitted to its activator, from a statement of a dispatch frame: <c>return ElementReturn.Returned</c> when the frame's
    /// <see cref="DispatchState.DirectParam"/> says every frame above it tests for it, the thrown <c>ProgramReturn</c> otherwise, and always the throw inside an
    /// operand-evaluation step, where no <c>return</c> leaves the frame. The tree twin of <see cref="DispatchState.ReturnToActivator"/>'s program arm (kb/Work PB6140), which
    /// keeps its text for the dispatcher's implicit GOBACK and a method's return until those convert.</summary>
    private static ImmutableArray<EmitStmt> ReturnToActivator(EmitBuilder b, DispatchState dispatch, string? comment)
    {
        EmitStmt signal = b.Throw(b.New(RuntimeRefs.ProgramReturn.New));
        if (comment is not null) signal = b.Commented(signal, comment);
        if (dispatch.InOperandEvaluation) return [signal];
        var direct = b.Load(b.ParamAt(DispatchState.DirectParamIndex, DispatchState.DirectParam, Bool));
        var returned = b.Commented(b.Return(b.Constant(Int, ElementReturn.Returned)), $"{RuntimeApi.Access.ElementReturnReturned}: every frame above returns it in turn (kb/Work PB6140)");
        return [b.If(direct, b.Block(returned)), signal];
    }

    /// <summary>The EC-FLOW-GLOBAL-EXIT raise (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2) for <paramref name="statement"/>, under <c>__asCalled</c> (a GOBACK is an EXIT only when it
    /// returns to an activator, and an EXIT PROGRAM not under one is CONTINUE, GR5), or null when the unit has no GLOBAL declarative or the name is not enabled here
    /// (<c>CallEmitter.EmitFlowGlobalExit</c> states the rule in full).</summary>
    private static If? FlowGlobalExit(EmitBuilder b, TreeEmission tree, DispatchState dispatch, EcEmitter ec, string statement)
    {
        if (InGlobalDeclarativeRange(b, tree, dispatch) is not { } inRange || !ec.EnabledHere("EC-FLOW-GLOBAL-EXIT")) return null;
        return b.If(b.Logical(LogicalOp.AndAlso, AsCalled(b, tree), inRange),
            b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.FlowGlobalExitError, null, b.Constant(Text, GlobalExitDetail(statement))))));
    }

    /// <summary>"Is one of this program's GLOBAL declarative procedures activated and not yet returned" (§2023:14.9.18.4 GR6), the tree twin of
    /// <see cref="DispatchState.InGlobalDeclarativeRangeTest"/>: the OR of the procedures' <see cref="DispatchState.UseActiveField"/> flags, or null when there is none.</summary>
    private static EmitExpr? InGlobalDeclarativeRange(EmitBuilder b, TreeEmission tree, DispatchState dispatch)
    {
        var flags = new FieldRef(tree.Self, DispatchState.UseActiveField, new ArrayType(Bool), false);
        EmitExpr? test = null;
        foreach (int id in dispatch.GlobalDeclIds)
        {
            EmitExpr active = b.Load(b.ElementAt(b.Load(b.FieldAt(b.Load(b.ThisAt(tree.Self)), flags)), b.Constant(Int, id)));
            test = test is null ? active : b.Logical(LogicalOp.OrElse, test, active);
        }
        return test;
    }

    private static EmitExpr AsCalled(EmitBuilder b, TreeEmission tree) =>
        b.Load(b.FieldAt(b.Load(b.ThisAt(tree.Self)), new FieldRef(tree.Self, DispatchState.AsCalledField, Bool, false)));

    /// <summary>A named RAISING condition staged for the activator (§2023:14.9.18.4 GR1b; <c>CallEmitter.EmitRaisingStage</c>'s named arm), with the §2023:15.32.3 RV2 statement
    /// and location when its TURN said WITH LOCATION (kb/Work R07).</summary>
    private static EmitStmt Staging(EmitBuilder b, BoundRaising r)
    {
        EmitExpr Name(string? text) => b.Constant(Text, text);
        var call = r.WithLocation
            ? b.Call(RuntimeRefs.ExceptionState.SetPropagating, null, Name(r.EcName), b.Constant(Bool, r.Fatal), Name(r.StatementName), Name(r.Location))
            : b.Call(RuntimeRefs.ExceptionState.SetPropagating, null, Name(r.EcName), b.Constant(Bool, r.Fatal), Name(null), Name(null));
        return b.Commented(b.Do(call), "staged for the activator (§2023:14.9.18.4 GR1b)");
    }

    /// <summary>The status phrase with no value: the implementor's error or normal indication, 1 or 0 (§2023:14.9.42.4 GR2, GR3; <c>NumericRenderer.ExitStatus</c>'s
    /// constant arm).</summary>
    private static EmitStmt SetExitStatus(EmitBuilder b, TerminationStatus status) =>
        b.Do(b.Call(RuntimeRefs.RunUnit.SetExitStatus, null, b.Constant(Long, status.Error ? 1L : 0L)));
}
