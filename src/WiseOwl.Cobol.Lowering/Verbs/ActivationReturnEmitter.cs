// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The tail of an activating statement: the pickup of an exception condition the activated element propagated (ISO §2023:14.9.18.4 GR1b) and the question whether it stopped the run unit
/// (§2023:14.9.40.4 GR17). A CALL, a function activation and every form of INVOKE end here.
/// </summary>
internal sealed class ActivationReturnEmitter(EmitContext ctx, EcState ecState, ConditionRaiseEmitter raises, DispatchState dispatch)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>The activating statement's tail, once for every activation: what the activator does when the activation has returned and its RETURNING item is delivered, in
    /// the one order the standard gives it, the propagation pickup (<see cref="PropagationPickup"/>), then §2023:14.9.40.4 GR17's question. A <c>GOBACK … RAISING</c> condition
    /// is raised in the activating element "after the result, if any, of the activated element is returned" (§2023:14.9.18.4 GR1b); a USE procedure of the activated element that
    /// ended in EXIT PROGRAM / GOBACK while a format 1 SORT whose range activated it is active terminates that SORT (§2023:14.9.40.4 GR17), and the termination unwinds the rest
    /// of the range, so it comes last. CALL and INVOKE (every <c>InvokeEmitter</c> form) both end here. The request is taken before the pickup and acted on after
    /// it: the pickup can run the activator's own USE procedure, which may activate again, and that nested activation's tail would otherwise consume this activation's request.
    /// The GR17 question is unconditional: the activated element can be another compilation group's.</summary>
    /// <returns>The tail's statements; <paramref name="raised"/> is <see cref="PropagationPickup"/>'s raised flag.</returns>
    public ImmutableArray<EmitStmt> EmitActivationReturned(IProfiledStatement site, out Local? raised, bool reportRaised = false)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InterProgramCommunication);
        if (!ecState.Active)
        {
            // No pickup is emitted, so nothing runs between the return and the question: ask it at once.
            raised = null;
            return [b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.AfterActivationReturn, null)),
                "§2023:14.9.40.4 GR17 - a declarative's EXIT PROGRAM / GOBACK ended the SORT this activation ran in")];
        }
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var taken = b.NewLocal(ctx.Names.Next(NameStems.ActivationTermination), RuntimeRefs.CobolSort.TakeActivationReturnTermination.ReturnType);
        body.Add(b.Commented(b.LocalDecl(taken, b.Call(RuntimeRefs.CobolSort.TakeActivationReturnTermination, null)), "§2023:14.9.40.4 GR17 request of THIS activation's return"));
        body.AddRange(PropagationPickup(site, reportRaised, out raised));
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.CobolSort.TerminateAfterActivation, null, b.Load(b.LocalAt(taken)))), "§2023:14.9.40.4 GR17 - after the pickup"));
        return body.ToImmutable();
    }

    /// <summary>The ACTIVATOR-SIDE pickup of a callee-staged <c>GOBACK / EXIT PROGRAM / method-return … RAISING</c> exception condition: ISO §2023:14.9.18.4 GR1b, raised here,
    /// in the activating runtime element, "as if a RAISE statement" at the end of the activating statement (§2023:14.6.13.1.3 #6). An exception OBJECT (§2023:14.6.13.1.5) is
    /// set as the current exception object here and dispatched to USE AFTER EXCEPTION OBJECT (GR14); one no declarative took is re-propagated under <c>&gt;&gt;PROPAGATE ON</c>
    /// (item 3), else becomes the named EC-OO-EXCEPTION (item 4), which the named arm raises only if its checking is enabled here. A named condition is raised iff the activator's
    /// checking state (<paramref name="site"/>'s <see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile"/>) enables it, then the Format-3 selection runs over the
    /// run-time name, honoring RESUME, with the propagated fatal flag gating the default. Emitted only in a group that uses the EC machinery (<c>EcState.Active</c>).</summary>
    /// <returns>The pickup's statements. <paramref name="raised"/>: with <paramref name="reportRaised"/>, the <c>bool</c> local that is true once a propagated condition was
    /// raised here, the §2023:14.9.4.4 GR3i "propagated" test the CALL's NOT ON EXCEPTION phrase keys on. Null when no pickup is emitted or no caller asked.</returns>
    private ImmutableArray<EmitStmt> PropagationPickup(IProfiledStatement site, bool reportRaised, out Local? raised)
    {
        raised = null;
        if (!ecState.Active) return [];
        var b = B;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = ctx.Names.Ordinal(NameSequence.Exception);
        Local? raisedFlag = raised = reportRaised ? b.NewLocal(NameStems.PropagatedRaised.At(id), Bool) : null;
        if (raisedFlag is not null) body.Add(b.LocalDecl(raisedFlag, b.Constant(Bool, false)));
        EmitStmt Raised() => b.Do(b.Store(b.LocalAt(raisedFlag!), b.Constant(Bool, true)));
        var propagatedObject = b.NewLocal(NameStems.PropagatedObject.At(id), ((ByRefType)RuntimeRefs.ExceptionPropagation.TakePropagatedObject.ParameterTypes[0]).Element);
        body.Add(b.LocalDecl(propagatedObject));
        ImmutableArray<EmitStmt> ObjectArm()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            EmitExpr Obj() => b.Load(b.LocalAt(propagatedObject));
            arm.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.SetObject, RunUnitNodes.Exceptions(b), Obj())), "GR1b2 — the current exception object HERE (the activator)"));
            var result = b.NewLocal(NameStems.ObjectDispatchResult.At(id), Int);
            var taken = raises.ObjectOutcome(raises.ObjectDispatch(Obj()));   // the landing ends the statement where the outcome says so
            arm.Add(b.Commented(b.LocalDecl(result, taken), "rule 2 — USE AFTER EXCEPTION OBJECT (GR14)"));
            EmitExpr Result() => b.Load(b.LocalAt(result));
            arm.Add(b.Commented(dispatch.ResumeLandingNode(b, Result()), "RESUME AT procedure-name"));
            // The object was raised here iff a USE AFTER EXCEPTION OBJECT declarative took it; one no declarative took becomes the named EC-OO-EXCEPTION below, raised (and
            // reported) only by the named arm's activator-checking gate.
            var noHandler = b.Constant(Int, WiseOwl.Cobol.Runtime.Exceptions.DispatchResult.NoHandler);
            if (raisedFlag is not null) arm.Add(b.If(b.Binary(BinaryOp.NotEqual, Result(), noHandler), b.Block(Raised())));
            var unhandled = ImmutableArray.CreateBuilder<EmitStmt>();
            // Item 3: under >>PROPAGATE ON the activator re-propagates it; it returns, so what follows is item 4.
            if (raises.ObjectPropagation(Obj) is { } propagate) unhandled.Add(b.Commented(propagate, "§2023:14.6.13.1.5 item 3"));
            // Item 4: "as if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase, instead of an exception object": re-staged as that named propagation.
            unhandled.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionPropagation.ConvertObjectPropagationToNamed, RunUnitNodes.Propagation(b))), "§2023:14.6.13.1.5 item 4"));
            arm.Add(b.Commented(b.If(b.Binary(BinaryOp.Equal, Result(), noHandler), b.Block(unhandled.ToImmutable())),
                "no declarative took it: item 3 (PROPAGATE ON), else item 4", CommentPlacement.OwnLine));
            return arm.ToImmutable();
        }
        var objectArm = ObjectArm();
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.ExceptionPropagation.TakePropagatedObject, RunUnitNodes.Propagation(b), b.AddressOf(b.LocalAt(propagatedObject), EmitRefKind.Out)), b.Block(objectArm)),
            "§2023:14.6.13.1.5 — an exception OBJECT propagated", CommentPlacement.OwnLine));
        var takeParameters = RuntimeRefs.ExceptionPropagation.TakeRaisedPropagation.ParameterTypes;
        var name = b.NewLocal(NameStems.PropagatedName.At(id), ((ByRefType)takeParameters[1]).Element);
        var fatal = b.NewLocal(NameStems.PropagatedFatal.At(id), ((ByRefType)takeParameters[2]).Element);
        body.Add(b.LocalDecl(name));
        body.Add(b.LocalDecl(fatal));
        var namedArm = ImmutableArray.CreateBuilder<EmitStmt>();
        if (raisedFlag is not null) namedArm.Add(Raised());
        EmitExpr Name() => b.Load(b.LocalAt(name));
        // The propagated name (and so its fatality) is chosen at run time: the staged flag gates the default.
        namedArm.AddRange(raises.Select(Name, () => raises.FatalTermination(Name, () => b.Constant(Text,
            "exception condition propagated by GOBACK/EXIT PROGRAM RAISING and not resumed (ISO §2023:14.9.18; §2023:14.6.13.1.3 GR6/GR7)")), out _, fatal: () => b.Load(b.LocalAt(fatal)),
            file: () => b.Call(RuntimeRefs.LastExceptionStatus.AssociatedFile, RunUnitNodes.LastException(b))));
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.ExceptionPropagation.TakeRaisedPropagation, RunUnitNodes.Propagation(b), b.Constant(Text, site.CheckingProfile.Encoded),
                b.AddressOf(b.LocalAt(name), EmitRefKind.Out), b.AddressOf(b.LocalAt(fatal), EmitRefKind.Out)), b.Block(namedArm.ToImmutable())),
            "§2023:14.9.18.4 GR1b — raised HERE iff checking is enabled HERE", CommentPlacement.OwnLine));
        return body.ToImmutable();
    }
}
