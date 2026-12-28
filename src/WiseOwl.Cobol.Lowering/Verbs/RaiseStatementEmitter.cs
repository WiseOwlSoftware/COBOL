// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.ProgramClassRefs;

/// <summary>The RAISE (ISO §2023:14.9.29) and RESUME (§2023:14.9.33) statements, as emit-tree nodes of the family <see cref="EmitFamily.ExceptionStatements"/>. The selection a RAISE makes is
/// every raise site's (<see cref="ConditionRaiseEmitter"/>).</summary>
internal sealed class RaiseStatementEmitter(EmitContext ctx, DispatchState dispatch, ConditionRaiseEmitter raises)
{
    private static readonly PrimitiveType ObjectT = new(Primitive.Object);

    private EmitBuilder B => ctx.NodeBuilder;

    /// <summary>RAISE exception-name (ISO §2023:14.9.29.4 GR1): the condition set to exist and EXCEPTION-OBJECT nulled, as one event, then the selection (a nonfatal condition continues after the
    /// RAISE whether handled or not, §2023:14.6.13.1.4 #3/#4). A condition whose checking is not enabled is not raised (§2023:14.6.13.1.1): nonfatal, the statement continues
    /// as if the exception did not occur (§2023:14.6.13.1.4); fatal, the §2023:14.6.13.1.3 GR8 implementor choice is this implementation's loud termination, the
    /// runtime's one unchecked abort, which names no condition an enclosing or activating statement guard could select.</summary>
    public Lowered EmitRaise(BoundRaise r)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        if (!r.Enabled)
        {
            if (!r.Fatal) return Lowered.Through([]);
            return Lowered.Transfer([b.Commented(b.Throw(b.Call(RuntimeRefs.ExceptionEngine.RaiseNotEnabled, null, b.Constant(Str, r.EcName))), "checking not enabled: no condition is raised (ISO §2023:14.6.13.1.1)")]);
        }
        var set = b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(b), b.Constant(Str, r.EcName), b.Constant(Bool, r.Fatal),
            b.Constant(Str, r.WithLocation ? "RAISE" : null), b.Constant(Str, r.WithLocation ? r.Location : null))), "§2023:14.9.29.4 GR1 — raise + EXCEPTION-OBJECT null");
        // Nonfatal: handled-or-not, execution continues after the RAISE (§2023:14.6.13.1.4 #3/#4).
        var selection = raises.Select(() => b.Constant(Str, r.EcName), r.Fatal
            ? () => raises.FatalTermination(() => b.Constant(Str, r.EcName), () => b.Constant(Str, "raised by RAISE and not resumed (ISO §2023:14.6.13.1.3 GR5/GR7)"))
            : null, out _);
        return Lowered.Through([set, .. selection]);
    }

    /// <summary>RESUME (ISO §2023:14.9.33.4). The result is a transfer when the statement unconditionally unwinds (the caller then treats it as a transfer out of the paragraph case), and falls
    /// through when GR1 can make it a CONTINUE.
    /// <para>GR1 is a run-time question, asked here and answered by the same array GOBACK uses: "If the RESUME statement is executed within the scope of execution of a global declarative, it is
    /// the equivalent of the execution of a CONTINUE statement." A declarative may PERFORM a local declarative or any other procedure (§2023:14.9.49.3 SR4), so a RESUME that SR2 let through statically can still be executed while a
    /// GLOBAL declarative is active, and it must then fall through. The "scope of execution of a global declarative" is exactly §2023:14.9.18.4 GR6's
    /// "within the range of a declarative procedure whose USE statement contains the GLOBAL phrase", so the one test is <see cref="TerminationNodes.InGlobalDeclarativeRange"/> (the
    /// <c>__useActive[global ids]</c> of the program instance, or of the method's activation); a unit declaring no GLOBAL declarative emits the unconditional unwind. The RESUME was executed even when it continues, so the declaratives of this program that
    /// are open have not completed normally (§2023:14.6.13.1.2 1: "a RESUME … that is specified in this … program is executed"): the no-op arm marks their activation records, and the declarative
    /// falls off its end as <see cref="DispatchResult.NotNormal"/>.</para></summary>
    public Lowered EmitResume(BoundResume r)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        string why = r.TargetPc == DispatchResult.ResumeNext
            ? "RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2)"
            : "RESUME AT procedure-name ≡ GO TO (§2023:14.9.33.4 GR3)";
        // The statements that enclose this RESUME in its declarative are abandoned by the unwind, and the after-statement debugging sections they owe run first, on the arm that unwinds
        // (X3.23-1985 USE FOR DEBUGGING general rules 5 d and 6 c).
        ImmutableArray<EmitStmt> Unwind() =>
            [.. dispatch.OwedBeforeTransferNodes(), b.Commented(b.Throw(b.New(RuntimeRefs.ResumeSignal.New, b.Constant(Int, r.TargetPc))), why)];
        if (ctx.Tree is not { } tree || TerminationNodes.InGlobalDeclarativeRange(b, tree, dispatch, ctx.Element) is not { } inGlobalRange)
            return Lowered.Transfer(Unwind());
        return Lowered.Through([b.If(b.Unary(UnaryOp.Not, inGlobalRange), b.Block(Unwind()),
            b.Block(b.Commented(b.Do(b.Call(RuntimeRefs.DeclarativeActivations.MarkDeclarativesNotNormal, RunUnitNodes.Declaratives(b), b.Convert(dispatch.UseGuards(b, tree.Self), ObjectT, ConversionKind.Reference, isImplicit: false))),
                "GR1: within a global declarative's scope of execution RESUME ≡ CONTINUE — executed, so not normal completion (§2023:14.6.13.1.2 GR1)")))]);
    }

    /// <summary>RAISE identifier-1 (ISO §2023:14.9.29.4 GR2; §2023:14.6.13.1.5): set EXCEPTION-OBJECT, run the WHEN OTHER phrase of an active exception-checking PERFORM or the F4 declarative
    /// that matches (<see cref="ConditionRaiseEmitter.SelectObject"/>; §2023:14.9.49.4 GR3: F4 replaces the F1/F3 tiers for object raises), and in every no-match/complete case continue with the next statement: a RAISE of an object is never fatal by itself.</summary>
    public Lowered EmitRaiseObject(BoundRaiseObject ro)
    {
        var b = B;
        using var family = b.Family(EmitFamily.ExceptionStatements);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.SetObject, RunUnitNodes.Exceptions(b), b.Convert(ctx.Tree!.Places.Read(ro.Source), RuntimeRefs.Types.CobolObject, ConversionKind.Reference))),
            "§2023:14.6.13.1.5 (1)/(2) — EXCEPTION-OBJECT + the status sentinel"));
        var r = b.NewLocal(NameStems.RaiseResult.At(id), Int);
        body.AddRange(raises.SelectObject(r, () => b.Call(RuntimeRefs.LastExceptionStatus.get_ExceptionObject, RunUnitNodes.LastException(b))));
        body.Add(dispatch.ResumeLandingNode(b, b.Load(b.LocalAt(r))));
        // Normal/ResumeNext/NoHandler: declarative completed / RESUME NEXT / no match: continue after RAISE (§2023:14.9.29.4 GR2); the continue-after-RAISE path is the normal exit
        // (GR2: never fatal by itself).
        return Lowered.Through(body.ToImmutable());
    }
}
