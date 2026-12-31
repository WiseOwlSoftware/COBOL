// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The termination statements as emit-tree nodes: STOP RUN, STOP literal, GOBACK, EXIT PROGRAM, EXIT METHOD and a method's GOBACK,
/// with the return to the activator they share (<see cref="DispatchState.ReturnToActivatorNodes"/>), built from <c>RuntimeRefs</c> for every runtime member and from the program shell's
/// own fields and parameter.
/// <para>STOP RUN with its status phrase (§2023:14.9.42.4 GR2, GR3, GR5: the status is assigned to <c>RunUnit.ExitStatus</c> before <c>throw new StopRun()</c>, and
/// <see cref="NumericRenderer.ExitStatusNode"/> builds a status value's integer); STOP literal (the X3.23-1985 operator message, a line on the standard error stream, and execution continues); GOBACK
/// (§2023:14.9.18.4: GR6's EC-FLOW-GLOBAL-GOBACK raise, the EC-FLOW-GLOBAL-EXIT raise of §2002:14.8.17.3 GR1 and GR3, the RAISING phrase staged for the activator under
/// <c>__asCalled</c> (GR1b, GR3; <see cref="RaisingStage"/>), the main program's status (GR3, GR10) and the return); EXIT PROGRAM (§2023:14.9.14.4 GR2 and GR3: under
/// <c>__asCalled</c> the owed after-statement debugging sections, the staging and the return, CONTINUE otherwise). The RETURNING move of a GOBACK is the MOVE family's and is
/// emitted by it between the two halves this class builds.</para>
/// </summary>
internal static class TerminationNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Text = new(Primitive.String);

    /// <summary>The detail EC-FLOW-GLOBAL-GOBACK carries (§2023:14.9.18.4 GR6), the text's and the tree's.</summary>
    internal const string GlobalGobackDetail =
        "a GOBACK statement executed within the range of a USE ... GLOBAL declarative procedure of the same program (ISO §2023:14.9.18.4 GR6)";

    /// <summary>The detail EC-FLOW-GLOBAL-EXIT carries for <paramref name="statement"/> (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2), the text's and the tree's.</summary>
    internal static string GlobalExitDetail(string statement) =>
        $"{statement} executed within the range of a USE ... GLOBAL declarative procedure of the same element (ISO §2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2)";

    /// <summary>What a GOBACK that operates as an EXIT PROGRAM or EXIT FUNCTION statement names itself in EC-FLOW-GLOBAL-EXIT's detail (§2002:14.8.17.3 GR1, GR3).</summary>
    internal const string GobackAsExit = "a GOBACK statement operating as an EXIT PROGRAM or EXIT FUNCTION statement";

    /// <summary>What an EXIT PROGRAM statement names itself in EC-FLOW-GLOBAL-EXIT's detail.</summary>
    internal const string ExitProgramStatement = "an EXIT PROGRAM statement";

    /// <summary>What a method's return names itself in EC-FLOW-GLOBAL-EXIT's detail: an EXIT METHOD statement, or the GOBACK that operates as one (§2002:14.8.17.3 GR4).</summary>
    internal const string MethodReturnStatement = "an EXIT METHOD statement, or a GOBACK statement operating as one,";

    // ── STOP ───────────────────────────────────────────────────────────────────────────────────

    /// <summary><c>STOP RUN [WITH {NORMAL|ERROR} STATUS [value]]</c> (§2023:14.9.42.4 GR5, GR6): the status passed to the operating system, then the run unit's end signal.</summary>
    public static ImmutableArray<EmitStmt> StopRun(EmitContext ctx, NumericRenderer num, BoundStop n)
    {
        var b = TreeOf(ctx).Builder;
        using var family = b.Family(EmitFamily.Termination);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (n.Status is { } status) list.Add(SetExitStatus(b, num, status));
        list.Add(b.Throw(b.New(RuntimeRefs.StopRun.New)));
        return list.ToImmutable();
    }

    /// <summary>X3.23-1985 <c>STOP literal</c>: the literal communicated to the operator, one line on the standard error stream; execution continues.</summary>
    public static EmitStmt StopLiteral(EmitContext ctx, BoundStopLiteral n)
    {
        var b = TreeOf(ctx).Builder;
        using var family = b.Family(EmitFamily.Termination);
        return b.Do(b.Call(RuntimeRefs.TextWriter.WriteLine, b.Call(RuntimeRefs.Console.get_Error, null), b.Constant(Text, n.Text)));
    }

    // ── GOBACK and EXIT PROGRAM ────────────────────────────────────────────────────────────────

    /// <summary>GOBACK (§2023:14.9.18): <c>Before</c> are the statements before the RETURNING move (GR6's raise, the EXIT raise of §2002:14.8.17.3), and <c>After</c> the ones
    /// after it (the RAISING staging, the status, the return).</summary>
    public static (ImmutableArray<EmitStmt> Before, ImmutableArray<EmitStmt> After) Goback(EmitContext ctx, DispatchState dispatch, EcState ecState, ConditionRaiseEmitter raises, NumericRenderer num, BoundGoback g)
    {
        var tree = TreeOf(ctx);
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        var head = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.18.4 GR6: "If a GOBACK statement is executed within the range of a declarative procedure whose USE statement contains the GLOBAL phrase and that USE
        // statement is specified in the same program as the GOBACK statement, the EC-FLOW-GLOBAL-GOBACK exception condition is set to exist." The run-time half of the rule pair
        // whose syntax half (§2023:14.9.18.3 SR1) the binder refuses: the condition exists when the statement executes, before the return, and it is raised only where the name
        // is enabled at this statement (§2023:14.6.13.1.1).
        if (InGlobalDeclarativeRange(b, tree, dispatch, ctx.Element) is { } inRange && ecState.Checks("EC-FLOW-GLOBAL-GOBACK"))
            head.Add(b.If(inRange, b.Block(b.Do(CheckingScopeEmitter.RaiseIfEnabled(b, CheckedCondition.FlowGlobalGoback, b.Constant(Text, GlobalGobackDetail))))));
        // §2002:14.8.17.3 GR1/GR3: a GOBACK in a function, or in a program under a calling element, operates as the EXIT FUNCTION / EXIT PROGRAM statement
        if (FlowGlobalExit(b, tree, dispatch, ctx.Element, ecState, GobackAsExit) is { } exit) head.Add(exit);
        var tail = ImmutableArray.CreateBuilder<EmitStmt>();
        // GR3: in a program not under the control of a calling runtime element GOBACK operates as STOP and "a RAISING phrase, if specified, is ignored"
        if (g.Raising is { } raising)
            tail.Add(b.Commented(b.If(AsCalled(b, tree), b.Block(RaisingStage(ctx, raises, raising))), "§2023:14.9.18.4 GR1b/GR3 — a main-program GOBACK ignores RAISING", CommentPlacement.OwnLine));
        // GR10: the status reaches the operating system only from a main program (GR3); a called program's GOBACK returns to its activator (GR2)
        // The value of the RETURNING extension is RETURN-CODE's, which the activating program reads as well.
        if (g.Status is { IsReturnCode: true } returnCode) tail.Add(SetExitStatus(b, num, returnCode));
        else if (g.Status is { } status)
            tail.Add(b.Commented(b.If(b.Unary(UnaryOp.Not, AsCalled(b, tree)), b.Block(SetExitStatus(b, num, status))),
                "§2023:14.9.18.4 GR3/GR10 — a main program passes the status", CommentPlacement.OwnLine));
        tail.AddRange(dispatch.ReturnToActivatorNodes(b, "return to the activator; in a main program ≡ STOP (ISO §2023:14.9.18.4 GR2/GR3)"));
        return (head.ToImmutable(), tail.ToImmutable());
    }

    /// <summary>EXIT PROGRAM [RAISING] (§2023:14.9.14 Format 2): the EXIT raise of §2002:14.8.13.3 GR2, then under <c>__asCalled</c> the after-statement debugging sections the
    /// enclosing statements owe (the return is the transfer, <see cref="DebugTriggerEmitter.OwedStatements"/>), the staging and the return (GR3); CONTINUE in a program not
    /// under a calling runtime element, where "no exception condition is raised even if the RAISING phrase is specified" (GR2). <c>Before</c> and <c>After</c> stand around the
    /// move of the RETURNING extension into the header's RETURNING item, as <see cref="Goback"/>'s do; its RETURN-CODE is stored first of <c>After</c>, called or not.</summary>
    public static (ImmutableArray<EmitStmt> Before, ImmutableArray<EmitStmt> After) ExitProgram(EmitContext ctx, DispatchState dispatch, EcState ecState, ConditionRaiseEmitter raises, NumericRenderer num,
        DebugTriggerEmitter debug, BoundExitProgram ep)
    {
        var tree = TreeOf(ctx);
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        ImmutableArray<EmitStmt> before = FlowGlobalExit(b, tree, dispatch, ctx.Element, ecState, ExitProgramStatement) is { } exit ? [exit] : [];
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (ep.ReturnCode is { } returnCode) list.Add(SetExitStatus(b, num, returnCode));
        var called = ImmutableArray.CreateBuilder<EmitStmt>();
        called.AddRange(debug.OwedStatements());
        if (ep.Raising is { } raising) called.Add(RaisingStage(ctx, raises, raising));
        called.AddRange(dispatch.ReturnToActivatorNodes(b, ep.Raising is null ? null : "return to the activator (ISO §2023:14.9.14.4 GR3)"));
        list.Add(b.Commented(b.If(AsCalled(b, tree), b.Block(called.ToImmutable())),
            ep.Raising is null ? "ISO §2023:14.9.14.4 GR2: CONTINUE in a non-called program; GR3: return in a called one" : "GR2 — a non-called program raises nothing, even with RAISING",
            CommentPlacement.OwnLine));
        return (before, list.ToImmutable());
    }

    /// <summary>EXIT METHOD [RAISING], and a method's GOBACK [RAISING], which operates as one (§2002:14.8.17.3 GR4, §2014:14.9.17.3 GR4): the EXIT raise of §2002:14.8.13.3 GR2, then the
    /// RAISING phrase staged before the return, so that the activating statement's pickup sees the exception only after the result the method's entry delivers
    /// (§2023:14.9.18.4 GR1b), then the return to the method's entry.</summary>
    public static ImmutableArray<EmitStmt> MethodReturn(EmitContext ctx, DispatchState dispatch, EcState ecState, ConditionRaiseEmitter raises, BoundMethodReturn n)
    {
        var tree = TreeOf(ctx);
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (FlowGlobalExit(b, tree, dispatch, ctx.Element, ecState, MethodReturnStatement) is { } exit) list.Add(exit);
        if (n.Raising is { } raising) list.Add(RaisingStage(ctx, raises, raising));
        list.AddRange(dispatch.ReturnToActivatorNodes(b, "terminate the METHOD only — at the method entry (ISO §2023:14.9.18.4 GR4)", inMethod: true));
        return list.ToImmutable();
    }

    /// <summary>The RAISING phrase of a GOBACK, an EXIT PROGRAM, an EXIT METHOD or a method's GOBACK, staged for the activator (§2023:14.9.18.4 GR1b; §2023:14.9.14.4 GR3): consumed by the
    /// activating statement's pickup, so staging raises nothing here. It does not branch on this element's own checking state: GR1 b) raises the condition "in the activating
    /// runtime element if checking for that exception condition is enabled in the activating runtime element", which only the activator knows.
    /// <para>An exception OBJECT (GR1b.2) is staged as the <c>CobolObject</c> it is (objects are not TURN-gated, §2023:7.3.25). RAISING LAST EXCEPTION (GR1b.3) stages the
    /// run-unit last exception status with the procedure division header's RAISING names, which GR1b3a substitutes EC-RAISING-NOT-SPECIFIED against at run time, and admits an
    /// object status only when the header names its class or an interface it implements (§2023:14.6.13.1.5 item 1, <see cref="ConditionRaiseEmitter.ObjectApplicable"/>). A named condition
    /// carries the §2023:15.32.3 RV2 statement and location when its TURN said WITH LOCATION (§2023:7.3.25.4 GR7).</para></summary>
    public static EmitStmt RaisingStage(EmitContext ctx, ConditionRaiseEmitter raises, BoundRaising r)
    {
        var tree = TreeOf(ctx);
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Termination);
        EmitExpr Name(string? text) => b.Constant(Text, text);
        if (r.ObjectSource is { } source)
            return b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionPropagation.SetPropagatingObject, RunUnitNodes.Propagation(b), b.Convert(tree.Places.Read(source), RuntimeRefs.Types.CobolObject, ConversionKind.Reference))),
                "RAISING identifier-1 — staged for the activator (§2023:14.9.18.4 GR1b.2)");
        if (r.IsLast)
        {
            EmitExpr names = r.PdRaising is { Count: > 0 } pdr ? b.ArrayInit(Text, [.. pdr.Select(name => Name(name))]) : b.Constant(new ArrayType(Text), null);
            var applicable = raises.ObjectApplicable(b.Call(RuntimeRefs.LastExceptionStatus.get_ExceptionObject, RunUnitNodes.LastException(b)));
            var last = r.WithLocation
                ? b.Call(RuntimeRefs.ExceptionPropagation.SetPropagatingLast, RunUnitNodes.Propagation(b), applicable, names, Name(r.StatementName), Name(r.Location))
                : b.Call(RuntimeRefs.ExceptionPropagation.SetPropagatingLast, RunUnitNodes.Propagation(b), applicable, names, Name(null), Name(null));
            return b.Commented(b.Do(last), "RAISING LAST EXCEPTION (§2023:14.9.18.4 GR1b.3.a; §2023:14.6.13.1.5 item 1 for an object)");
        }
        var call = r.WithLocation
            ? b.Call(RuntimeRefs.ExceptionPropagation.SetPropagating, RunUnitNodes.Propagation(b), Name(r.EcName), b.Constant(Bool, r.Fatal), Name(r.StatementName), Name(r.Location))
            : b.Call(RuntimeRefs.ExceptionPropagation.SetPropagating, RunUnitNodes.Propagation(b), Name(r.EcName), b.Constant(Bool, r.Fatal), Name(null), Name(null));
        return b.Commented(b.Do(call), "staged for the activator (§2023:14.9.18.4 GR1b)");
    }

    /// <summary>The tree of the unit being emitted, which every unit has (a program class and an OO class half alike).</summary>
    private static TreeEmission TreeOf(EmitContext ctx) =>
        ctx.Tree ?? throw new InvalidOperationException("a termination statement is emitted where no unit's tree is open");

    /// <summary>The EC-FLOW-GLOBAL-EXIT raise (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2) for <paramref name="statement"/>, or null when the unit has no GLOBAL declarative or the name
    /// is not enabled here. In a program or function it is asked under <c>__asCalled</c>: a GOBACK is an EXIT only when it returns to an activator, and an EXIT PROGRAM not under one is
    /// CONTINUE (GR5). A method always returns to the activator that invoked it.</summary>
    private static If? FlowGlobalExit(EmitBuilder b, TreeEmission tree, DispatchState dispatch, ElementEmissionScope element, EcState ecState, string statement)
    {
        if (InGlobalDeclarativeRange(b, tree, dispatch, element) is not { } inRange || !ecState.Checks("EC-FLOW-GLOBAL-EXIT")) return null;
        return b.If(element.Kind is EmittedElementKind.Method ? inRange : b.Logical(LogicalOp.AndAlso, AsCalled(b, tree), inRange),
            b.Block(b.Do(CheckingScopeEmitter.RaiseIfEnabled(b, CheckedCondition.FlowGlobalExit, b.Constant(Text, GlobalExitDetail(statement))))));
    }

    /// <summary>"Is one of this element's GLOBAL declarative procedures activated and not yet returned" (§2023:14.9.18.4 GR6): the OR of the procedures' USE re-entrancy guards
    /// (<see cref="DispatchState.UseGuards"/>), or null when the element declares none and the answer is never true.
    /// <para>It is the array §2023:14.9.49.4 GR10's re-entrancy guard uses, for a reason: "within the range of a declarative procedure" is a run-time relation (a declarative may
    /// PERFORM other procedures), so no bind-time question of where the statement stands answers it, and <c>__RunUse</c> already keeps the activated-and-not-yet-returned flag the rule asks
    /// for. "Specified in the same program", or "in the same function, method, or program" (§2002:14.8.13.3 GR2), comes free: the array is the program instance's or the method
    /// activation's, and a container's GLOBAL declarative selected on behalf of a contained program (§2023:14.9.49.4 GR4 b)) runs in the container's instance.</para>
    /// <para>The one test for every rule that asks it: EC-FLOW-GLOBAL-GOBACK (§2023:14.9.18.4 GR6), EC-FLOW-GLOBAL-EXIT, and the RESUME that is a CONTINUE
    /// (§2023:14.9.33.4 GR1; <c>RaiseStatementEmitter.EmitResume</c>).</para></summary>
    internal static EmitExpr? InGlobalDeclarativeRange(EmitBuilder b, TreeEmission tree, DispatchState dispatch, ElementEmissionScope element)
    {
        EmitExpr? test = null;
        foreach (int id in element.GlobalDeclIds)
        {
            EmitExpr active = b.Load(b.ElementAt(dispatch.UseGuards(b, tree.Self), b.Constant(Int, id)));
            test = test is null ? active : b.Logical(LogicalOp.OrElse, test, active);
        }
        return test;
    }

    /// <summary>The program class's <c>__asCalled</c> flag: true during a CALL activation (the one read of it the termination statements and their text forms share).</summary>
    internal static EmitExpr AsCalled(EmitBuilder b, TreeEmission tree) =>
        b.Load(b.FieldAt(b.Load(b.ThisAt(tree.Self)), new FieldRef(tree.Self, DispatchState.AsCalledField, Bool, false)));

    /// <summary>The status passed to the operating system (§2023:14.9.42.4 GR2, GR3, GR5): the implementor's error or normal indication, 1 or 0, or a value's integer.</summary>
    private static EmitStmt SetExitStatus(EmitBuilder b, NumericRenderer num, TerminationStatus status) =>
        b.Do(b.Call(RuntimeRefs.RunUnit.ExitStatus.Setter!, RunUnitNodes.Current(b), num.ExitStatusNode(status)));
}
