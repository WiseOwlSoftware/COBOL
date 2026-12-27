// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// Where the arguments of a function or a method are evaluated, told to the run time. "If an exception condition exists, no function is activated" (ISO §2023:8.4.3.2.4 GR6a;
/// §2014:8.4.2.2.3 GR6a; §2002:8.4.2.2.3 GR5a). A condition that an activation propagates into an argument is raised by code the emitter writes, which knows the argument
/// (<c>ConditionRaiseEmitter.Select</c>). EC-DATA-CONVERSION (docs/conformance DOC-A.1-31) is raised by the run time wherever a content is read, and an argument is read inside the
/// expression that activates an intrinsic function, or inside the activation of a function or a method of the program's: <c>ExceptionEngine.BeginArguments</c> and
/// <c>EndArguments</c> stand round each. Every other condition an operand's evaluation raises is fatal and never reaches the activation.
/// <para>Nothing is written where the condition cannot be raised: the statement does not check it, or, in a clause, which is evaluated by a statement that is not known here, nothing in
/// the compilation group enables it, or the function has no arguments (EXCEPTION-STATUS).</para>
/// </summary>
internal readonly struct ArgumentConditions(EmitContext ctx, EcState ecState)
{
    private const string Condition = "EC-DATA-CONVERSION";

    /// <summary>Whether a content read here can raise the condition.</summary>
    private bool CanBeRaised => ecState.Active && (ecState.Info is null ? ctx.Data.UnitChecking.Reach.DataConversion : ecState.Checks(Condition));

    /// <summary>The value of <paramref name="function"/>, whose arguments <paramref name="call"/> reads.</summary>
    public EmitExpr Evaluated(BoundIntrinsicCall function, EmitExpr call)
    {
        if (function.Args.Count == 0 || !CanBeRaised || call is Constant) return call;
        ecState.ArgumentEvaluations++;
        var b = NumNodes.Shared.B;
        return b.Call(new MethodInstance(RuntimeRefs.ExceptionEngine.ArgumentsEvaluated, [call.Type]), RunUnitNodes.Exceptions(b), b.Call(RuntimeRefs.ExceptionEngine.BeginArguments, RunUnitNodes.Exceptions(b)), call);
    }

    /// <summary><inheritdoc cref="Evaluated(BoundIntrinsicCall, EmitExpr)"/></summary>
    public NumX Evaluated(BoundIntrinsicCall function, NumX call) =>
        call with { Node = Evaluated(function, call.Node), WithPrecision = call.WithPrecision is { } pair ? Evaluated(function, pair) : null };

    /// <summary>The statement that opens the evaluation of arguments which statements evaluate, and the local that closes it (<see cref="End"/>); null where nothing is to be told.</summary>
    public (EmitStmt Begin, Local Outer)? Begin()
    {
        if (!CanBeRaised) return null;
        ecState.ArgumentEvaluations++;
        var b = ctx.NodeBuilder;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        var outer = b.NewLocal(ctx.Names.Next(NameStems.ArgumentsBegun), new PrimitiveType(Primitive.Int32));
        return (b.Commented(b.LocalDecl(outer, b.Call(RuntimeRefs.ExceptionEngine.BeginArguments, RunUnitNodes.Exceptions(b))), "a condition in an argument activates nothing (§2023:8.4.3.2.4 GR6a)"), outer);
    }

    /// <summary>The close of <see cref="Begin"/>.</summary>
    public EmitStmt End(Local outer)
    {
        var b = ctx.NodeBuilder;
        using var family = b.Family(EmitFamily.ExceptionMachinery);
        return b.Do(b.Call(RuntimeRefs.ExceptionEngine.EndArguments, RunUnitNodes.Exceptions(b), b.Load(b.LocalAt(outer))));
    }
}
