// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The CALL and CANCEL statements as emit-tree nodes (ISO §2023:14.9.4, §2023:14.9.5; the InterProgramCommunication family), a function activation being built
/// by CALL's machinery: the invocation through the run unit's program table, the EC-PROGRAM catch arms of §2023:14.9.4.4 GR3h and the exception phrases. Its arguments are
/// <see cref="CallArgumentRenderer"/>'s and its tail <see cref="ActivationReturnEmitter"/>'s.
/// </summary>
internal sealed class CallSiteEmitter(EmitContext ctx, NumericRenderer num, EcState ecState, ConditionRaiseEmitter raises, OperandEvaluationEmitter operands, MoveEmitter move, PtrEmitter ptr, CallArgumentRenderer arguments, ResultLengthNodes lengths, ActivationReturnEmitter returns,
    ReceiverBracketEmitter brackets, IStatementSink statements)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly EmitType ArgType = RuntimeRefs.Types.CobolArg;
    private static readonly EmitType NullableArg = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolArg]);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>Emit one CALL (ISO §2023:14.9.4.4) or function activation. §2023:14.9.4.4 GR3a: "item identification is done for identifier-3 at the beginning of the execution
    /// of the CALL statement", and §2023:14.2.3 GR8 fixes each BY REFERENCE argument's storage area at the same point: the activation's identification
    /// (<see cref="BoundCallProgram.Identify"/>) is evaluated first, into locals the accessor carriers' lambdas read for the whole activation. With no exception phrase a failed activation propagates (§2023:14.6.13.1); with ON EXCEPTION the failure runs
    /// its imperative and control falls to the end of the CALL (GR3h); NOT ON EXCEPTION runs only on a successful return that propagated nothing (GR3i).</summary>
    public Lowered EmitCall(BoundCallProgram c)
    {
        var tree = Tree;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.InterProgramCommunication);
        ImmutableArray<EmitStmt> identification = c.Identify is { } identify ? PlaceIdentification.Declare(ctx, EmitFamily.InterProgramCommunication, identify, ecState) : [];
        return Lowered.Through([.. identification, .. Activation(c, [.. identification.OfType<LocalDecl>().Select(d => d.Local.Id)])]);
    }

    /// <summary>The activation's statements after its identification (<see cref="EmitCall"/>), whose locals are <paramref name="identified"/>.</summary>
    private ImmutableArray<EmitStmt> Activation(BoundCallProgram c, HashSet<int> identified)
    {
        var b = B;
        var stmts = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.4.4 GR12 + GR3a: RETURNING identifier-3 is an ordinary reference, not an argument, so when it is (part of) a formal parameter whose argument was omitted
        // the reference raises EC-PROGRAM-ARG-OMITTED right here, in this CALL's own checking scope.
        if (c.Returning is { } returned && PlaceFacts.RootGuard(returned) is { } omittedGuard)
            stmts.Add(Tree.Places.OmittedReferenceRaise(omittedGuard));
        // The same identification for an object-property receiver (its object, and the GET of a BY REFERENCE argument) here; its SET runs at the return (Settle below),
        // before either EXCEPTION phrase reads it.
        var receivers = BoundCallProgram.Receivers(c.Args, c.Returning).ToList();
        stmts.AddRange(brackets.Identify(receivers));
        // §2023:14.9.4.3 SR5, SR9: receiving operands; the argument of a function is a sending one (docs/conformance D-DYNREF)
        stmts.AddRange(Tree.Places.ReferenceElements(receivers, c.IsFunction ? AccessDir.Sending : AccessDir.Receiving));
        // §2023:14.9.4.4 GR3d's activating half: this statement's TURN state.
        var length = lengths.AskLength(c.Returning);
        var ahead = ImmutableArray.CreateBuilder<EmitStmt>();
        var invocation = b.Do(Invocation(c, argMismatchChecking: EnabledProgramNames().Contains("EC-PROGRAM-ARG-MISMATCH"), length?.Asked, ahead, identified));
        ImmutableArray<EmitStmt> activated = length is null ? [.. ahead, invocation] : [length.Declaration, .. ahead, invocation, length.Received];
        if (c.NoResult)
        {
            var kept = b.NewLocal(ctx.Names.Next(NameStems.HeldOperand), new PrimitiveType(Primitive.Int64));
            activated = [b.LocalDecl(kept, b.Call(RuntimeRefs.RunUnit.ReturnCode.Getter!, RunUnitNodes.Current(b))), .. activated,
                b.Commented(b.Do(b.Call(RuntimeRefs.RunUnit.ReturnCode.Setter!, RunUnitNodes.Current(b), b.Load(b.LocalAt(kept)))), "RETURNING OMITTED: the program called gives no RETURN-CODE")];
        }
        if (c is { ReturnCodeAsResult: { } register, Returning: { } edited })
            activated = [.. activated, b.Commented(b.If(b.Call(RuntimeRefs.RunUnit.ResultIsReturnCode.Getter!, RunUnitNodes.Current(b)), b.Block(
                [.. move.Emit(new BoundMove(new BoundFieldOperand(register), [edited])), b.Do(b.Call(RuntimeRefs.RunUnit.TakeReturnCode, RunUnitNodes.Current(b)))])),
                "the program called has no RETURNING item: its RETURN-CODE is the result")];
        var ecProg = EnabledProgramNames();
        // ── §2023:14.9.4.4 GR3h/GR3i: the CALL statement's exception partition. ON EXCEPTION is the only phrase that diverts a failed activation: GR3h item 1 names it,
        // and §2023:14.6.13.1.3 #1 admits only "a conditional phrase WITHOUT the NOT phrase", so a CALL with only NOT ON EXCEPTION behaves exactly like one with no phrase.
        bool hasOn = c.OnException is not null;
        bool hasPhrase = hasOn || c.NotOnException is not null;
        var ecOther = EnabledOtherCallNames();
        if (!hasOn && ecProg.Count == 0 && ecOther.Count == 0)
        {
            // Nothing catches: the condition leaves the statement and takes §2023:14.6.13.1. A NOT ON phrase is reached only by a normal return (GR3i).
            stmts.AddRange(activated);
            stmts.AddRange(operands.ElementReturned());
            stmts.AddRange(brackets.Settle(receivers));
            stmts.AddRange(returns.EmitActivationReturned(c, out var propagatedBare, reportRaised: c.NotOnException is not null));
            if (c.NotOnException is { } notBare)
                stmts.AddRange(ConditionalPhrase.Not(b, statements, notBare, NotOnException(null, propagatedBare)));
            return stmts.ToImmutable();
        }
        int id = ctx.Names.Ordinal(NameSequence.Call);
        Local? callErr = hasPhrase ? b.NewLocal(NameStems.CallError.At(id), Bool) : null;
        if (callErr is not null) stmts.Add(b.LocalDecl(callErr, b.Constant(Bool, false)));
        // A receiving property's SET runs outside the activation's EXCEPTION partition: a condition the SET method raises arises after a successful call, which GR3i hands to
        // §2023:14.6.13.1, never to ON EXCEPTION; so the SET is settled after the try, on a successful return only.
        Local? called = brackets.Settles(receivers) ? b.NewLocal(NameStems.CallSucceeded.At(id), Bool) : null;
        if (called is not null) stmts.Add(b.LocalDecl(called, b.Constant(Bool, false)));
        var body = b.Block(called is null ? activated : [.. activated, b.Do(b.Store(b.LocalAt(called), b.Constant(Bool, true)))]);
        // The arms, in the one order that keeps each reachable (a narrower filter precedes a broader one): 1. enabled EC-PROGRAM-* / EC-EXTERNAL-* (status set, then the phrase,
        // item 1, or the declaratives, item 2); 2. enabled non-EC-PROGRAM carriers (status set, then the declaratives always, item 2's second disjunct); 3. not-enabled
        // EC-PROGRAM-* / EC-EXTERNAL-* (the phrase only, no status set: §2023:14.6.13.1.1 sets one only when checking is enabled). Anything else (any condition that escaped the
        // called program's execution) falls through to §2023:14.6.13.1 (GR3i: once the program "was successfully called" ON EXCEPTION is ignored).
        var catches = ImmutableArray.CreateBuilder<CatchClause>();
        if (ecProg.Count > 0) catches.Add(CallEcCatch(ecProg, byPhrase: hasOn, callErr));
        if (ecOther.Count > 0) catches.Add(CallEcCatch(ecOther, byPhrase: false, callErr));
        if (hasOn)
        {
            var failed = b.NewLocal(ctx.Names.Next(NameStems.CallProgramException), RuntimeRefs.Types.CobolCallException);
            var filter = b.Logical(LogicalOp.AndAlso, NotTransferred(failed), b.Call(RuntimeRefs.CobolCallException.IsProgramOrExternal, null, EcNameOf(failed)));
            catches.Add(b.Catch(RuntimeRefs.Types.CobolCallException, failed, filter, b.Block(b.Commented(b.Do(b.Store(b.LocalAt(callErr!), b.Constant(Bool, true))),
                "§2023:14.9.4.4 GR3h item 1 (checking not enabled → no status is set) / GR3i"))));
        }
        stmts.Add(b.Try(body, catches.ToImmutable()));
        stmts.AddRange(operands.ElementReturned());
        if (called is not null)
            stmts.Add(b.If(b.Load(b.LocalAt(called)), b.Block(brackets.Settle(receivers))));
        else
            stmts.AddRange(brackets.Settle(receivers));   // nothing to close: marks an accessor-less bracket placed
        // §2023:14.9.4.4 GR3i's two outcomes of a successful call are alternatives: the propagation is picked up first (before either phrase body, which also keeps an
        // activation inside a phrase body from consuming this CALL's staging) and NOT ON EXCEPTION runs only when the pickup raised nothing.
        stmts.AddRange(returns.EmitActivationReturned(c, out var propagated, reportRaised: c.NotOnException is not null));
        if (callErr is not null)
            stmts.AddRange(ConditionalPhrase.Pair(b, statements, b.Load(b.LocalAt(callErr)), c.OnException, c.NotOnException, NotOnException(callErr, propagated)));
        return stmts.ToImmutable();
    }

    /// <summary>The test of the CALL statement's NOT ON EXCEPTION arm (<see cref="ConditionalPhrase"/> builds it), ISO §2023:14.9.4.4 GR3i: imperative-statement-2 runs only
    /// when the program was successfully called (<paramref name="callErr"/> is false, or null when nothing can fail the activation catchably) and no exception condition was
    /// propagated from it (<paramref name="propagated"/>, the pickup's raised flag, or null when the group emits no pickup). §2023:14.6.13.1.4 GR3 says the same from the other
    /// side: a nonfatal condition whose declarative completes normally leaves "the imperative-statement in that phrase … not executed".</summary>
    private NotPhraseNodes NotOnException(Local? callErr, Local? propagated)
    {
        var b = B;
        return new(callErr is null ? null : b.Unary(UnaryOp.Not, b.Load(b.LocalAt(callErr))), ComplementsPhrase: true,
            propagated is null ? null : b.Unary(UnaryOp.Not, b.Load(b.LocalAt(propagated))));
    }

    /// <summary>The <c>CobolArg[]</c> of one bound activation's arguments, one unit of evaluation: the statement states no order of its own for them, so the operands of every
    /// argument are evaluated before the operators of any (<see cref="OperandUnit"/>). A long list is built by statements <paramref name="ahead"/> of the activation (<see cref="Filled"/>).</summary>
    private EmitExpr ArgsArray(BoundCallProgram c, bool describe, bool argMismatchChecking, ImmutableArray<EmitStmt>.Builder ahead, HashSet<int> identified)
    {
        var b = B;
        if (c.Args.Count == 0) return b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [ArgType]), null);
        bool landsAtRunTime = LandsAtRunTime(c);
        using var unit = num.OpenUnit();
        EmitExpr[] values = [.. c.Args.Select(a => arguments.Arg(a, describe || argMismatchChecking && a.Description is not null, landsAtRunTime) is var arg && a.Value is BoundComputedOperand ? num.Operator(arg) : arg)];
        return values.Length > LongArray.Block ? Filled(unit, values, ahead, identified) : unit.Evaluated(b.ArrayInit(ArgType, [.. values]));
    }

    /// <summary>The array of a long argument list, filled ahead of the activation block by block. An argument passed by reference has a lambda to read it and one to store it, and the C# compiler takes
    /// time that grows with the square of the lambdas of one method, so the blocks are statements <see cref="BodyDivision"/> can move to further methods. For that a block's lambdas read
    /// copies of the locals the arguments share (<paramref name="identified"/>, and the operands evaluated first), which are assigned once: a local a lambda captures stays in its method.</summary>
    private Load Filled(NumericRenderer.UnitScope unit, EmitExpr[] values, ImmutableArray<EmitStmt>.Builder ahead, HashSet<int> identified)
    {
        var b = B;
        var held = unit.Steps(values);
        ahead.AddRange(held);
        var assignedOnce = new HashSet<int>(identified);
        assignedOnce.UnionWith(held.OfType<LocalDecl>().Select(d => d.Local.Id));
        var array = b.NewLocal(ctx.Names.Next(NameStems.HeldOperand), new ArrayType(ArgType));
        ahead.Add(b.LocalDecl(array, b.NewArray(ArgType, b.Constant(new PrimitiveType(Primitive.Int32), values.Length))));
        for (int first = 0; first < values.Length; first += LongArray.Block)
        {
            var copies = new Dictionary<int, Local>();
            var block = ImmutableArray.CreateBuilder<EmitStmt>();
            object? InLambda(object node)
            {
                if (node is not LocalPlace place || !assignedOnce.Contains(place.Local.Id)) return null;
                if (!copies.TryGetValue(place.Local.Id, out var copy))
                {
                    copies[place.Local.Id] = copy = b.NewLocal(ctx.Names.Next(NameStems.HeldOperand), place.Local.Type);
                    block.Add(b.LocalDecl(copy, b.Load(b.LocalAt(place.Local))));
                }
                return b.LocalAt(copy);
            }
            var stores = new List<EmitStmt>();
            for (int i = first; i < Math.Min(first + LongArray.Block, values.Length); i++)
                stores.Add(b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(array)), b.Constant(new PrimitiveType(Primitive.Int32), i)),
                    EmitRewrite.Rewrite(values[i], node => node is Lambda lambda ? lambda with { Body = EmitRewrite.Rewrite(lambda.Body, InLambda) } : null))));
            block.AddRange(stores);
            ahead.Add(b.Block(block.ToImmutable()));
        }
        return b.Load(b.LocalAt(array));
    }

    /// <summary>The <c>programSpecifiers:</c> argument of a site that held no signature of the activated program and describes its operands (<see cref="DescribesOperands"/>) or
    /// leaves its crossings to the activation boundary (<see cref="LandsAtRunTime"/>): the externalized names of the activating element's §2023:12.3.8.2 program-specifiers (its
    /// own and its containers', §2023:12.3.8.3). When the element writes none every program it can reach is on rule 1's lane, and the array is empty. Any other site states
    /// null: it held the signature, or has nothing to compare or to land.</summary>
    private EmitExpr ProgramSpecifiers()
    {
        var b = B;
        var names = ctx.Data.Configuration.ProgramSpecifierNames;
        return names.Count > 0 ? b.ArrayInit(Text, [.. names.Select(n => (EmitExpr)b.Constant(Text, n))])
            : b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Text]), null);
    }

    /// <summary>The one activation invocation, every activation, statement-position and operand, is built here, so the three activation targets cannot be taught to one site
    /// and not the other: a PROGRAM-POINTER CALL target (§2023:14.9.4.3 SR1) through <c>ProgramTable.CallPointer</c>; a FUNCTION-POINTER function-identifier
    /// (§2023:8.4.3.2.4 GR4/GR6c) through <c>ProgramTable.CallFunctionPointer</c>, whose NULL raise is EC-FUNCTION-PTR-NULL and whose locate miss is GR6b's
    /// EC-FUNCTION-NOT-FOUND; a name, a literal, an identifier's value at CALL time (GR3b, read once per GR3a), or a function-prototype's externalized name, through
    /// <c>ProgramTable.CallProgram</c>. GR3d's activating half rides every arm. A function-pointer activation states no program-specifiers and no EC-SIZE-TRUNCATION state:
    /// the function-pointer boundary takes neither (<c>ProgramTable.CallFunctionPointer</c>).</summary>
    private EmitExpr Invocation(BoundCallProgram c, bool argMismatchChecking, Local? asked, ImmutableArray<EmitStmt>.Builder ahead, HashSet<int> identified)
    {
        var tree = Tree;
        var b = tree.Builder;
        bool describe = DescribesOperands(c, argMismatchChecking);
        EmitExpr? target = !c.IsPointerTarget ? null : c.DynamicName switch
        {
            BoundFieldOperand pf => tree.Places.Read(pf.Place),
            // §2023:8.4.3.13.4 GR4's miss is the CALL's own failure (§2023:14.9.4.4 GR3a, GR3h), as an address argument's is.
            BoundAddressOperand { Program: { } program } => ptr.ProgramAddress(program, callArgument: true),
            _ => null,
        };
        EmitExpr? name = target is null ? Name(c.LiteralName, c.DynamicName) : null;
        if (c.Args.Count > LongArray.Block)
        {
            // the program is identified before the arguments are evaluated
            if (target is not null) target = Held(target, ahead);
            else if (name is not Constant) name = Held(name!, ahead);
        }
        var args = ArgsArray(c, describe, argMismatchChecking, ahead, identified);
        var returning = c.Returning is { } rp
            ? (EmitExpr)b.New(RuntimeRefs.Nullable_1.New.On(ArgType), arguments.ReturningArg(rp, describe ? c.ReturningDescription : null, asked))
            : b.Constant(NullableArg, null);
        bool landsAtRunTime = LandsAtRunTime(c);
        var siteArgMismatch = b.Constant(Bool, argMismatchChecking);
        if (target is not null && c.IsFunction)
            return b.Call(RuntimeRefs.ProgramTable.CallFunctionPointer, RunUnitNodes.Programs(b), target, args, returning, siteArgMismatch);
        var specifiers = describe || landsAtRunTime ? ProgramSpecifiers() : b.Constant(new ArrayType(Text), null);
        var siteSizeTruncation = b.Constant(Bool, landsAtRunTime && ecState.SizeTruncationChecking);
        var edition = Editions.EditionInfo.Of(ctx.Data.DialectLevel);
        var latest = Editions.EditionInfo.Latest;
        EmitExpr Rule(Func<Editions.EditionInfo, string> rule) => b.Constant(Text, c.IsFunction || rule(edition) == rule(latest) ? null : rule(edition));
        if (target is not null)
            return b.Call(RuntimeRefs.ProgramTable.CallPointer, RunUnitNodes.Programs(b), target, args, returning, siteArgMismatch, specifiers, siteSizeTruncation,
                Rule(NotFoundRule), Rule(ResourcesRule), Rule(RecursiveCallRule), Rule(PointerNullRule));
        // §2023:8.4.3.2.4 GR6b; §2002:8.4.2.2.3 GR5 names EC-PROGRAM-NOT-FOUND
        var notFoundEc = b.Constant(Text, c.IsFunction ? Editions.ExceptionNameRule.NameInEdition("EC-FUNCTION-NOT-FOUND", ctx.Data.DialectLevel) : "EC-PROGRAM-NOT-FOUND");
        return b.Call(RuntimeRefs.ProgramTable.CallProgram, RunUnitNodes.Programs(b), name!, CallerPath(c.ScopePath), args, returning, notFoundEc, siteArgMismatch, specifiers, siteSizeTruncation,
            b.Constant(Bool, c.IsFunction), Rule(NotFoundRule), Rule(ResourcesRule), Rule(RecursiveCallRule));
    }

    /// <summary>The value of <paramref name="node"/>, evaluated by a statement of <paramref name="ahead"/>.</summary>
    private Load Held(EmitExpr node, ImmutableArray<EmitStmt>.Builder ahead)
    {
        var local = B.NewLocal(ctx.Names.Next(NameStems.HeldOperand), node.Type);
        ahead.Add(B.LocalDecl(local, node));
        return B.Load(B.LocalAt(local));
    }

    /// <summary>The path whose scope of program-names (§2023:8.4.6.3) locates the program a site names: this element's own, unless a
    /// program-prototype-name states where its program is (<see cref="BoundCallProgram.ScopePath"/>).</summary>
    private EmitExpr CallerPath(string? scopePath) => B.Constant(Text, scopePath ?? ctx.Element.SelfPath);

    /// <summary>The name an activation or a CANCEL locates its program by: the literal, or the identifier's value (§2023:14.9.4.4 GR3b; §2023:14.9.5.4 GR1), formed in the
    /// edition's spelling (<c>ExternalizedNames.FormInEdition</c>) as a literal naming the same program is.</summary>
    private EmitExpr Name(string? literal, BoundOperand? dynamic)
    {
        var b = B;
        if (literal is not null) return b.Constant(Text, literal);
        var value = new OperandCharacters(num).AsString(dynamic ?? throw new InvalidOperationException("internal: an activation names its program by neither a literal nor an identifier"));
        int level = ctx.Data.DialectLevel;
        return CobolNames.HasEditionSpelling(level) ? b.Call(RuntimeRefs.ExternalizedNames.FormInEdition, null, value, b.Constant(Int, level)) : value;
    }

    /// <summary>One name-filtered <c>catch (CobolCallException)</c> arm of a CALL or CANCEL under enabled checking (the runtime latched the Table 13 level-3 name in
    /// <see cref="CobolCallException.EcName"/>): set the last exception status (§2023:14.6.13.1.1), flag the statement as failed (so GR3i's NOT ON phrase cannot run over a failed
    /// activation), then either leave it to the statement's own ON EXCEPTION phrase (<paramref name="byPhrase"/>, §2023:14.6.13.1.3 #1 / §2023:14.9.4.4 GR3h item 1) or run
    /// the §2023:14.9.49 F3 selection with the fatal default (every name reachable here is Table 13 Fatal). <c>!ControlTransferred</c> is the GR3h/GR3i boundary: an exception
    /// raised inside the called program's execution is none of this statement's business and falls through to §2023:14.6.13.1. The §2023:15.32.3 RV2 pair rides the CALL
    /// statement's ambient context, so the status attributes the CALL, not the callee's last statement.</summary>
    private CatchClause CallEcCatch(List<string> ecNames, bool byPhrase, Local? phraseFlag)
    {
        var b = B;
        var failed = b.NewLocal(ctx.Names.Next(NameStems.CallException), RuntimeRefs.Types.CobolCallException);
        EmitExpr Name() => EcNameOf(failed);
        var named = ecNames.Select(n => (EmitExpr)b.Call(RuntimeRefs.String.op_Equality, null, Name(), b.Constant(Text, n))).Aggregate((l, r) => b.Logical(LogicalOp.OrElse, l, r));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionEngine.Set, RunUnitNodes.Exceptions(b), Name(), b.Constant(Bool, true), b.Constant(Text, null), b.Constant(Text, null))),
            "§2023:14.6.13.1.1 — every name reachable here is fatal (Table 13)"));
        if (phraseFlag is not null)
            body.Add(b.Commented(b.Do(b.Store(b.LocalAt(phraseFlag), b.Constant(Bool, true))), "the activation failed — GR3i's NOT ON phrase shall not run"));
        if (!byPhrase)
            body.AddRange(raises.Select(Name, () => raises.FatalTermination(Name, () => b.Call(RuntimeRefs.Exception.get_Message, b.Convert(b.Load(b.LocalAt(failed)), RuntimeRefs.Exception.get_Message.DeclaringType, ConversionKind.Reference))), out _));
        return b.Catch(RuntimeRefs.Types.CobolCallException, failed, b.Logical(LogicalOp.AndAlso, NotTransferred(failed), named), b.Block(body.ToImmutable()));
    }

    private EmitExpr EcNameOf(Local failed) => B.Call(RuntimeRefs.CobolCallException.get_EcName, B.Load(B.LocalAt(failed)));

    private EmitExpr NotTransferred(Local failed) => B.Unary(UnaryOp.Not, B.Call(RuntimeRefs.CobolCallException.get_ControlTransferred, B.Load(B.LocalAt(failed))));

    /// <summary>Emit CANCEL (ISO §2023:14.9.5): every target's name taken first, then one registry call per target, left to right (GR2). A name is an identifier of the
    /// statement, and "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" (§2023:14.6.4 GR7), so a subscript
    /// out of range in the last target cancels no program. Under enabled EC-PROGRAM checking (&gt;&gt;TURN, §2023:7.3.25) each target's
    /// <see cref="CobolCallException"/> runs the §2023:14.6.13.1.3 sequence (status, F3 selection, fatal default) instead of crashing raw: §2023:14.9.5.2 gives CANCEL no
    /// conditional phrase, and every name it can raise (EC-PROGRAM-CANCEL-ACTIVE) is raised outside any activation, so the arm's <c>!ControlTransferred</c> filter is vacuously
    /// true here.</summary>
    public ImmutableArray<EmitStmt> EmitCancel(BoundCancel c)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InterProgramCommunication);
        var ecProg = EnabledProgramNames();
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var names = new List<Func<EmitExpr>>(c.Targets.Count);
        foreach (var (literal, dynamic, _) in c.Targets)
        {
            if (literal is not null) { names.Add(() => Name(literal, null)); continue; }
            var taken = b.NewLocal(ctx.Names.Next(NameStems.CancelledName), Text);
            body.Add(b.LocalDecl(taken, Name(null, dynamic)));
            names.Add(() => b.Load(b.LocalAt(taken)));
        }
        foreach (var ((_, _, scopePath), name) in c.Targets.Zip(names))
        {
            var cancel = b.Do(b.Call(RuntimeRefs.ProgramTable.Cancel, RunUnitNodes.Programs(b), name(), CallerPath(scopePath),
                b.Constant(Bool, c.RefusesEveryActiveProgram)));
            body.Add(ecProg.Count == 0 ? cancel : b.Try(b.Block(cancel), [CallEcCatch(ecProg, byPhrase: false, phraseFlag: null)]));
        }
        return body.ToImmutable();
    }

    /// <summary>The citation for a program that cannot be located, at <paramref name="edition"/>: the activation boundary has no edition of its own, so the call site hands it
    /// the citation its edition chooses for each failure the boundary detects (the runtime's <c>CallSiteRules</c>), and nothing where that is the
    /// text the run time already writes (COBOL-2023's). COBOL-85's rule for a program that cannot be located and for one whose resources are not available is one rule,
    /// §1985:X.5.2.4 GR3; for a program already active §1985:X.5.2.4 GR15. COBOL-2002 and COBOL-2014 state the names in CALL GR3 b, c and e, COBOL-2023 in GR3b, GR3c and GR3f.</summary>
    private static string NotFoundRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND",
            y2002: "§2002:14.8.4.3 GR3b — EC-PROGRAM-NOT-FOUND", y2014: "§2014:14.9.4.3 GR3b — EC-PROGRAM-NOT-FOUND");

    /// <summary>The citation for a CALL through a program-pointer holding NULL (<see cref="NotFoundRule"/>), at <paramref name="edition"/>; COBOL-85 has no program-pointer.</summary>
    private static string PointerNullRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-PTR-NULL",
            y2002: "§2002:14.8.4.3 GR3b — EC-PROGRAM-PTR-NULL", y2014: "§2014:14.9.4.3 GR3b — EC-PROGRAM-PTR-NULL");

    /// <summary>Whether this site describes its operands for §2023:14.9.4.4 GR3d)'s run-time conformance check:
    /// it checks EC-PROGRAM-ARG-MISMATCH, and the element it activates is not a definition this compilation group
    /// compiles (<see cref="BoundCallProgram.CalleeCompiledHere"/> false, a dynamic Format-1 CALL, a program-prototype whose
    /// details §2023:12.3.8.4 GR10 b) or c) took from a prototype or the external repository, a GR11 b) / c) function, a
    /// pointer target), so the program actually activated may have been recompiled with another signature after the bind
    /// checked §2023:14.8.2 / §2023:14.8.3, or the bind had none to check. Which elementary rule applies, §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1 ("the same length") for "a program for which
    /// there is no program-specifier in the REPOSITORY paragraph of the activating element", rule 2 (the clause identity,
    /// or a COMPUTE / SET / MOVE) for a program there is one for, depends on which program the CALL reaches, which a CALL
    /// by data-name or through a program-pointer knows only at run time, so the site states the element's program-specifiers
    /// (<see cref="ProgramSpecifiers"/>) and <c>ProgramTable.CallProgram</c> decides. An argument the binder described although the group compiles the element
    /// (<c>CallBinder.DescribeForActivation</c>) is stated in the same way.</summary>
    private static bool DescribesOperands(BoundCallProgram c, bool argMismatchChecking) =>
        argMismatchChecking && !c.CalleeCompiledHere;

    /// <summary>Whether this site leaves §2023:14.2.3 GR9 / GR10's COMPUTE to the activation boundary: it held no
    /// signature of the activated program (<see cref="BoundCallProgram.CalleeSignatureKnown"/> false, so no argument carries
    /// the <see cref="BoundCallArg.Formal"/> <see cref="CallArgumentRenderer.LandedForFormal"/> lands into) and passes some argument BY CONTENT or
    /// BY VALUE. GR10 fills every BY VALUE record by "a COMPUTE statement without the ROUNDED phrase", and GR9 every BY
    /// CONTENT one whose program the activating element has a program-specifier for, or whose value is a computed numeric
    /// (<c>MoveSending.Computed</c>: a function's returned value has no representation for GR9's first regime
    /// to move "without conversion") (which program a CALL by data-name or
    /// through a program-pointer reaches is known only at run time) so the site states its program-specifiers and its
    /// EC-SIZE-TRUNCATION state, and <c>ProgramTable.CallProgram</c> lands each argument through the formal's registered
    /// carrier.</summary>
    private static bool LandsAtRunTime(BoundCallProgram c) =>
        !c.CalleeSignatureKnown && c.Args.Any(a => !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value);

    /// <summary>The citation for a located program whose resources are not available (<see cref="ProgramSpecifiers"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string ResourcesRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3c — EC-PROGRAM-RESOURCES",
            y2002: "§2002:14.8.4.3 GR3c — EC-PROGRAM-RESOURCES", y2014: "§2014:14.9.4.3 GR3c — EC-PROGRAM-RESOURCES");

    /// <summary>The citation for a program already active without the RECURSIVE attribute (<see cref="ProgramSpecifiers"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string RecursiveCallRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR15", "§2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL",
            y2002: "§2002:14.8.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL", y2014: "§2014:14.9.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL");

    /// <summary>The current statement's enabled level-3 names that a <see cref="CobolCallException"/> can
    /// actually carry (empty when none / no wrapper). One filter, asked once and split two ways below: an
    /// enabled name outside <see cref="CobolCallException.CarriedNames"/> (EC-PROGRAM-ARG-OMITTED is the live
    /// example, as it never rides this carrier)
    /// has no raise site to match, so naming it in a catch filter emits a disjunct that can never be true, and
    /// a <c>&gt;&gt;TURN EC-ALL CHECKING ON</c> unit would emit a two-hundred-way one on every CALL.</summary>
    private List<string> EnabledCallNames() =>
        ecState.Info?.Enabled.Select(p => p.Ec).Where(CobolCallException.CanCarry).ToList() ?? [];

    /// <summary>The enabled EC-PROGRAM-* / EC-EXTERNAL-* names of the current statement, the two families a
    /// CALL raises through <see cref="CobolCallException"/> (ISO §2023:14.9.4.4 GR3b-f: locate/recursion/argument
    /// failures; GR3e: the §2023:14.8.4 external-conformance trio). All are Table 13 Fatal and GR3h item 1 gives the
    /// ON EXCEPTION phrase both families, so they share one catch arm. The partition itself is
    /// <see cref="CobolCallException.IsProgramOrExternal"/>: written down once, next to the carrier, so this
    /// compile-time split and the emitted runtime filter cannot drift apart. Also the source of GR3d's
    /// activating-half argument-checking flag.</summary>
    private List<string> EnabledProgramNames() =>
        EnabledCallNames().Where(CobolCallException.IsProgramOrExternal).ToList();

    /// <summary>The complement: enabled carriable names not in GR3h item 1's two families (today only
    /// EC-FUNCTION-NOT-FOUND, §2023:8.4.3.2.4 GR6b, a user-defined-function locate miss). These take ISO §2023:14.9.4.4
    /// GR3h item 2's second disjunct ("or if the exception condition is not one of the EC-PROGRAM exception
    /// conditions, any applicable exception processing statements are executed") with no ON EXCEPTION escape,
    /// which is why they need an arm of their own rather than a share of the family arm.</summary>
    private List<string> EnabledOtherCallNames() =>
        EnabledCallNames().Where(n => !CobolCallException.IsProgramOrExternal(n)).ToList();
}
