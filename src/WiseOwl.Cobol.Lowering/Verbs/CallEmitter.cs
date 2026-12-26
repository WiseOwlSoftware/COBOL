// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>⛔ THE CALL AND CANCEL STATEMENTS AS EMIT-TREE NODES (ISO §2023:14.9.4, §2023:14.9.5; DESIGN-emit-tree.md section 4, the InterProgramCommunication family): the
/// activation with its BY REFERENCE / CONTENT / VALUE arguments (<c>CallArgumentNodes.cs</c>), the EC-PROGRAM catch arms of §2023:14.9.4.4 GR3h, the activating statement's
/// tail (the RAISING propagation pickup of §2023:14.9.18.4 GR1b and §2023:14.9.40.4 GR17's question), and the facts both ends of an activation share: what a formal registers,
/// which formals the activating element lands or moves into, and the boundary widths. The INVOKE lane (<c>OoEmitter</c>) builds its arguments and its tail here too.
/// GOBACK and EXIT PROGRAM are <c>TerminationNodes</c>' statements, placed here.</summary>
internal sealed partial class CallEmitter(EmitContext ctx, PlaceTable places, NumericRenderer num, EcState ecState,
    EcEmitter ec, MoveEmitter move, MovedRecordBuilder records, DispatchState dispatch, PtrEmitter ptr, ReceiverBracketEmitter brackets, IStatementSink statements, DebugTriggerEmitter debug)
{
    // ── The CALL statement ─────────────────────────────────────────────────────────────────────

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
        return Lowered.Through([.. identification, .. Activation(c)]);
    }

    /// <summary>The activation's statements after its identification (<see cref="EmitCall"/>).</summary>
    private ImmutableArray<EmitStmt> Activation(BoundCallProgram c)
    {
        var b = B;
        var stmts = ImmutableArray.CreateBuilder<EmitStmt>();
        // §2023:14.9.4.4 GR12 + GR3a: RETURNING identifier-3 is an ordinary reference, not an argument, so when it is (part of) a formal parameter whose argument was omitted
        // the reference raises EC-PROGRAM-ARG-OMITTED right here, in this CALL's own checking scope.
        if (c.Returning is { } returned && PlaceFacts.RootGuard(returned) is { } omittedGuard)
            stmts.Add(Tree.Places.OmittedReferenceRaise(omittedGuard));
        // ⛔ The same identification for an object-property receiver — its object, and the GET of a BY REFERENCE argument — here; its SET runs at the return (Settle below),
        // before either EXCEPTION phrase reads it.
        var receivers = BoundCallProgram.Receivers(c.Args, c.Returning).ToList();
        stmts.AddRange(brackets.Identify(receivers));
        // §2023:14.9.4.3 SR5, SR9: receiving operands; the argument of a function is a sending one (docs/conformance D-DYNREF)
        stmts.AddRange(Tree.Places.ReferenceElements(receivers, c.IsFunction ? AccessDir.Sending : AccessDir.Receiving));
        // §2023:14.9.4.4 GR3d's ACTIVATING half: this statement's TURN state.
        var length = AskLength(c.Returning);
        var invocation = b.Do(Invocation(c, argMismatchChecking: EnabledProgramNames().Contains("EC-PROGRAM-ARG-MISMATCH"), length?.Asked));
        ImmutableArray<EmitStmt> activated = length is null ? [invocation] : [length.Declaration, invocation, length.Received];
        var ecProg = EnabledProgramNames();
        // ── §2023:14.9.4.4 GR3h/GR3i: the CALL statement's exception partition. ON EXCEPTION is the ONLY phrase that diverts a failed activation: GR3h item 1 names it,
        // and §2023:14.6.13.1.3 #1 admits only "a conditional phrase WITHOUT the NOT phrase", so a CALL with only NOT ON EXCEPTION behaves exactly like one with no phrase.
        bool hasOn = c.OnException is not null;
        bool hasPhrase = hasOn || c.NotOnException is not null;
        var ecOther = EnabledOtherCallNames();
        if (!hasOn && ecProg.Count == 0 && ecOther.Count == 0)
        {
            // Nothing catches: the condition leaves the statement and takes §2023:14.6.13.1. A NOT ON phrase is reached only by a normal return (GR3i).
            stmts.AddRange(activated);
            stmts.AddRange(ElementReturned());
            stmts.AddRange(brackets.Settle(receivers));
            stmts.AddRange(EmitActivationReturned(c, out var propagatedBare, reportRaised: c.NotOnException is not null));
            if (c.NotOnException is { } notBare)
                stmts.AddRange(ConditionalPhrase.Not(b, statements, notBare, NotOnException(null, propagatedBare)));
            return stmts.ToImmutable();
        }
        int id = ctx.Names.Ordinal(NameSequence.Call);
        Local? callErr = hasPhrase ? b.NewLocal(NameStems.CallError.At(id), Bool) : null;
        if (callErr is not null) stmts.Add(b.LocalDecl(callErr, b.Constant(Bool, false)));
        // ⛔ A RECEIVING PROPERTY'S SET RUNS OUTSIDE THE ACTIVATION'S EXCEPTION PARTITION: a condition the SET method raises arises after a SUCCESSFUL call, which GR3i hands to
        // §2023:14.6.13.1, never to ON EXCEPTION; so the SET is settled after the try, on a successful return only.
        Local? called = brackets.Settles(receivers) ? b.NewLocal(NameStems.CallSucceeded.At(id), Bool) : null;
        if (called is not null) stmts.Add(b.LocalDecl(called, b.Constant(Bool, false)));
        var body = b.Block(called is null ? activated : [.. activated, b.Do(b.Store(b.LocalAt(called), b.Constant(Bool, true)))]);
        // The arms, in the ONE order that keeps each reachable (a narrower filter precedes a broader one): 1. enabled EC-PROGRAM-* / EC-EXTERNAL-* (status set, then the phrase,
        // item 1, or the declaratives, item 2); 2. enabled non-EC-PROGRAM carriers (status set, then the declaratives ALWAYS, item 2's second disjunct); 3. UNenabled
        // EC-PROGRAM-* / EC-EXTERNAL-* (the phrase only, no status set: §2023:14.6.13.1.1 sets one only when checking is enabled). Anything else — any condition that escaped the
        // CALLED program's execution — falls through to §2023:14.6.13.1 (GR3i: once the program "was successfully called" ON EXCEPTION is ignored).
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
        stmts.AddRange(ElementReturned());
        if (called is not null)
            stmts.Add(b.If(b.Load(b.LocalAt(called)), b.Block(brackets.Settle(receivers))));
        else
            stmts.AddRange(brackets.Settle(receivers));   // nothing to close: marks an accessor-less bracket placed
        // §2023:14.9.4.4 GR3i's two outcomes of a SUCCESSFUL call are ALTERNATIVES: the propagation is picked up FIRST — before either phrase body, which also keeps an
        // activation inside a phrase body from consuming THIS CALL's staging — and NOT ON EXCEPTION runs only when the pickup raised nothing.
        stmts.AddRange(EmitActivationReturned(c, out var propagated, reportRaised: c.NotOnException is not null));
        if (callErr is not null)
            stmts.AddRange(ConditionalPhrase.Pair(b, statements, b.Load(b.LocalAt(callErr)), c.OnException, c.NotOnException, NotOnException(callErr, propagated)));
        return stmts.ToImmutable();
    }

    /// <summary>The test of the CALL statement's NOT ON EXCEPTION arm (<see cref="ConditionalPhrase"/> builds it) — ISO §2023:14.9.4.4 GR3i: imperative-statement-2 runs only
    /// when the program was successfully called (<paramref name="callErr"/> is false, or null when nothing can fail the activation catchably) AND no exception condition was
    /// propagated from it (<paramref name="propagated"/>, the pickup's raised flag, or null when the group emits no pickup). §2023:14.6.13.1.4 GR3 says the same from the other
    /// side: a nonfatal condition whose declarative completes normally leaves "the imperative-statement in that phrase … not executed".</summary>
    private NotPhraseNodes NotOnException(Local? callErr, Local? propagated)
    {
        var b = B;
        return new(callErr is null ? null : b.Unary(UnaryOp.Not, b.Load(b.LocalAt(callErr))), ComplementsPhrase: true,
            propagated is null ? null : b.Unary(UnaryOp.Not, b.Load(b.LocalAt(propagated))));
    }

    /// <summary>The <c>CobolArg[]</c> of one bound activation's arguments, one unit of evaluation: the statement states no order of its own for them, so the operands of every
    /// argument are evaluated before the operators of any (<see cref="OperandUnit"/>).</summary>
    private EmitExpr ArgsArray(BoundCallProgram c, bool describe)
    {
        var b = B;
        if (c.Args.Count == 0) return b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [ArgType]), null);
        bool landsAtRunTime = LandsAtRunTime(c);
        using var unit = num.OpenUnit();
        return unit.Evaluated(b.ArrayInit(ArgType, [.. c.Args.Select(a => Arg(a, describe, landsAtRunTime) is var arg && a.Value is BoundComputedOperand ? num.Operator(arg) : arg)]));
    }

    /// <summary>The <c>programSpecifiers:</c> argument of a site that held no signature of the activated program and describes its operands (<see cref="DescribesOperands"/>) or
    /// leaves its crossings to the activation boundary (<see cref="LandsAtRunTime"/>): the externalized names of the activating element's §2023:12.3.8.2 program-specifiers (its
    /// own and its containers', §2023:12.3.8.3). When the element writes none every program it can reach is on rule 1's lane, so a site with crossings to land states the EMPTY
    /// array and one with none states nothing (null).</summary>
    private EmitExpr ProgramSpecifiers(bool landsAtRunTime)
    {
        var b = B;
        var names = ctx.Data.Configuration.ProgramSpecifierNames;
        return names.Count > 0 ? b.ArrayInit(Text, [.. names.Select(n => (EmitExpr)b.Constant(Text, n))])
            : landsAtRunTime ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [Text]), null)
            : b.Constant(new ArrayType(Text), null);
    }

    /// <summary>⛔ THE ONE ACTIVATION INVOCATION — every activation, statement-position and operand, is built here, so the three activation targets cannot be taught to one site
    /// and not the other: a PROGRAM-POINTER CALL target (§2023:14.9.4.3 SR1) through <c>ProgramRegistry.CallPointer</c>; a FUNCTION-POINTER function-identifier
    /// (§2023:8.4.3.2.4 GR4/GR6c) through <c>ProgramRegistry.CallFunctionPointer</c>, whose NULL raise is EC-FUNCTION-PTR-NULL and whose locate miss is GR6b's
    /// EC-FUNCTION-NOT-FOUND; a name — a literal, an identifier's value at CALL time (GR3b, read once per GR3a), or a function-prototype's externalized name — through
    /// <c>ProgramRegistry.CallProgram</c>. ⛔ GR3d's activating half rides EVERY arm. A function-pointer activation states no program-specifiers and no EC-SIZE-TRUNCATION state:
    /// the function-pointer boundary takes neither (<c>ProgramRegistry.CallFunctionPointer</c>).</summary>
    private EmitExpr Invocation(BoundCallProgram c, bool argMismatchChecking, Local? asked)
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
        var callerPath = CallerPath(c.ScopePath);
        var args = ArgsArray(c, describe);
        var returning = c.Returning is { } rp
            ? (EmitExpr)b.New(RuntimeRefs.Nullable_1.New.On(ArgType), ReturningArg(rp, describe ? c.ReturningDescription : null, asked))
            : b.Constant(NullableArg, null);
        bool landsAtRunTime = LandsAtRunTime(c);
        var siteArgMismatch = b.Constant(Bool, argMismatchChecking);
        if (target is not null && c.IsFunction)
            return b.Call(RuntimeRefs.ProgramRegistry.CallFunctionPointer, null, target, callerPath, args, returning, siteArgMismatch);
        var specifiers = describe || landsAtRunTime ? ProgramSpecifiers(landsAtRunTime) : b.Constant(new ArrayType(Text), null);
        var siteSizeTruncation = b.Constant(Bool, landsAtRunTime && ecState.SizeTruncationChecking);
        var edition = Editions.EditionInfo.Of(ctx.Data.DialectLevel);
        var latest = Editions.EditionInfo.Latest;
        EmitExpr Rule(Func<Editions.EditionInfo, string> rule) => b.Constant(Text, c.IsFunction || rule(edition) == rule(latest) ? null : rule(edition));
        if (target is not null)
            return b.Call(RuntimeRefs.ProgramRegistry.CallPointer, null, target, callerPath, args, returning, siteArgMismatch, specifiers, siteSizeTruncation,
                Rule(NotFoundRule), Rule(ResourcesRule), Rule(RecursiveCallRule), Rule(PointerNullRule));
        // §2023:8.4.3.2.4 GR6b; §2002:8.4.2.2.3 GR5 names EC-PROGRAM-NOT-FOUND
        var notFoundEc = b.Constant(Text, c.IsFunction ? Editions.ExceptionNameRule.NameInEdition("EC-FUNCTION-NOT-FOUND", ctx.Data.DialectLevel) : "EC-PROGRAM-NOT-FOUND");
        return b.Call(RuntimeRefs.ProgramRegistry.CallProgram, null, name!, callerPath, args, returning, notFoundEc, siteArgMismatch, specifiers, siteSizeTruncation,
            b.Constant(Bool, c.IsFunction), Rule(NotFoundRule), Rule(ResourcesRule), Rule(RecursiveCallRule));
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

    /// <summary>The RETURNING item's <c>CobolArg</c>: the same BY REFERENCE carrier an argument gets (§2023:14.2.3 GR6 NOTE 1 — "the storage for the returning item is
    /// allocated in the activating source unit") plus the same description, so the activated element's delivery places the result by the RECEIVER's shape. ⛔ It also states the
    /// receiver's fixed CHARACTER LENGTH (<see cref="BoundaryLength(Place)"/>), §2023:14.8.3.3's same-PICTURE rule for the one boundary fact a string carrier does not carry
    /// itself, and, at a site that describes its operands, the receiver's §2023:14.8.3 <paramref name="description"/>; a receiver whose values ride managed slots states its
    /// AREA, the storage §2023:14.6.5's delivery places the result in.</summary>
    private EmitExpr ReturningArg(Place rp, ActivationDescription? description, Local? asked)
    {
        var b = B;
        // a function result's storage is its carrier (FormalCarrier.Result), and the activated element delivers into that
        var carrier = rp is MemberPlace { Item.ResidentCarrier: FormalCarrier.Result } result ? Tree.Places.ResultCarrier(result) : RefCarrier(rp);
        var (profile, atoms) = PlaceDescription(rp);
        var item = b.New(RuntimeRefs.CobolArg.New, Mode(CobolPassMode.Reference), AsPointer(carrier), NullableProfileOf(profile), atoms ?? b.Constant(AtomArray, null),
            b.Constant(Int, BoundaryLength(rp)),
            description is null ? b.Constant(RuntimeRefs.Types.ActivationDescription, null) : DescribedItem(rp, description),
            (rp.DescribedItem is { } g && ActivationCrossing.LeafCarried(g) ? ArgumentAreaNode(rp) : null) ?? b.Constant(RuntimeRefs.Types.CellPointer, null),
            b.Constant(NullableSending, null));
        return asked is null ? item : b.CloneWith(item, b.PropertyInit(RuntimeRefs.CobolArg.Asked, b.Load(b.LocalAt(asked))));
    }

    /// <summary>⛔ THE DESCRIPTION OF AN ARGUMENT OR A RETURNING ITEM COMPARED AT RUN TIME (a CALL located by name, a universal INVOKE): <paramref name="description"/> as the
    /// binder built it, and for a reference-modified one at its EVALUATED length (§2023:8.4.3.3.4 GR5c), which §2023:14.8.2.2 rule 1 and §2023:14.8.3.2 compare with the activated
    /// element's item. The binder's own measure of a slice whose length is a run-time value is its maximum extent (docs/conformance D-RM1 a)).</summary>
    /// <param name="operand">The item, or null for an argument that is a value.</param>
    internal EmitExpr DescribedItem(Place? operand, ActivationDescription description)
    {
        var built = ActivationDescriptionTree.Of(description);
        return operand is RefModPlace slice
            ? B.CloneWith(built, B.PropertyInit(RuntimeRefs.ActivationDescription.Positions, Tree.Places.SlicePositions(slice)),
                B.PropertyInit(RuntimeRefs.ActivationDescription.Slice, B.Constant(RuntimeRefs.Types.SliceMeasure, (int)SliceMeasure.Evaluated)))
            : built;
    }

    // ── The EC-PROGRAM arms ────────────────────────────────────────────────────────────────────

    /// <summary>ONE name-filtered <c>catch (CobolCallException)</c> arm of a CALL or CANCEL under enabled checking (the runtime latched the Table 13 level-3 name in
    /// <see cref="CobolCallException.EcName"/>): set the last exception status (§2023:14.6.13.1.1), flag the statement as failed (so GR3i's NOT ON phrase cannot run over a failed
    /// activation), then either leave it to the statement's own ON EXCEPTION phrase — <paramref name="byPhrase"/>, §2023:14.6.13.1.3 #1 / §2023:14.9.4.4 GR3h item 1 — or run
    /// the §2023:14.9.49 F3 selection with the fatal default (every name reachable here is Table 13 Fatal). <c>!ControlTransferred</c> is the GR3h/GR3i boundary: an exception
    /// raised INSIDE the called program's execution is none of this statement's business and falls through to §2023:14.6.13.1. The §2023:15.32.3 RV2 pair rides the CALL
    /// statement's ambient context (kb/Work R14), so the status attributes the CALL, not the callee's last statement.</summary>
    private CatchClause CallEcCatch(List<string> ecNames, bool byPhrase, Local? phraseFlag)
    {
        var b = B;
        var failed = b.NewLocal(ctx.Names.Next(NameStems.CallException), RuntimeRefs.Types.CobolCallException);
        EmitExpr Name() => EcNameOf(failed);
        var named = ecNames.Select(n => (EmitExpr)b.Call(RuntimeRefs.String.op_Equality, null, Name(), b.Constant(Text, n))).Aggregate((l, r) => b.Logical(LogicalOp.OrElse, l, r));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionState.Set, null, Name(), b.Constant(Bool, true), b.Constant(Text, null), b.Constant(Text, null))),
            "§2023:14.6.13.1.1 — every name reachable here is fatal (Table 13)"));
        if (phraseFlag is not null)
            body.Add(b.Commented(b.Do(b.Store(b.LocalAt(phraseFlag), b.Constant(Bool, true))), "the activation failed — GR3i's NOT ON phrase shall not run"));
        if (!byPhrase)
            body.AddRange(ec.Select(Name, () => ec.FatalTermination(Name, () => b.Call(RuntimeRefs.Exception.get_Message, b.Convert(b.Load(b.LocalAt(failed)), RuntimeRefs.Exception.get_Message.DeclaringType, ConversionKind.Reference))), out _));
        return b.Catch(RuntimeRefs.Types.CobolCallException, failed, b.Logical(LogicalOp.AndAlso, NotTransferred(failed), named), b.Block(body.ToImmutable()));
    }

    private EmitExpr EcNameOf(Local failed) => B.Call(RuntimeRefs.CobolCallException.get_EcName, B.Load(B.LocalAt(failed)));

    private EmitExpr NotTransferred(Local failed) => B.Unary(UnaryOp.Not, B.Call(RuntimeRefs.CobolCallException.get_ControlTransferred, B.Load(B.LocalAt(failed))));

    /// <inheritdoc cref="EcEmitter.ElementReturned"/>
    public ImmutableArray<EmitStmt> ElementReturned() => ec.ElementReturned();

    /// <summary>⛔ THE ACTIVATING HALF OF A RESULT'S LENGTH: the question an activation passes when data-name-1 of its result's temporary is not in the content
    /// (<see cref="OdoModel.ArrivingCount"/>; ISO §2023:14.6.5, §2023:13.18.38.4 GR8 a), or null for any other RETURNING operand. The question is a local of this activation,
    /// so its answer is this activation's.</summary>
    internal LengthQuestion? AskLength(Place? returning)
    {
        if (returning is null || OdoModel.ArrivingCount(returning.Item) is not { } count) return null;
        var asked = B.NewLocal(ctx.Names.Next(NameStems.ResultLength), RuntimeRefs.Types.ResultLength);
        return new(asked, B.LocalDecl(asked, B.New(RuntimeRefs.ResultLength.New)),
            Tree.Places.WriteCarrier(places.Of(count) ?? throw new InvalidOperationException($"the count item of the result '{returning.Item.DisplayName}' has no place"),
                NumValue.Widened(B, B.Call(RuntimeRefs.ResultLength.Occurrences, B.Load(B.LocalAt(asked)), TableBounds(OccursDepending(returning.Item))))!));
    }

    /// <summary>One activation's question how much of its result is in use (<see cref="AskLength"/>).</summary>
    /// <param name="Asked">The local that holds it, passed with the activation.</param>
    /// <param name="Declaration">Its declaration, before the activation.</param>
    /// <param name="Received">The store of the answer into data-name-1 of the result's temporary, after the activation.</param>
    internal sealed record LengthQuestion(Local Asked, EmitStmt Declaration, EmitStmt Received);

    /// <summary>⛔ THE ACTIVATED HALF: the element that ends with <paramref name="returning"/> as its RETURNING item answers the question <paramref name="asked"/> it was
    /// handed, when one was. Every occurs-depending RETURNING item answers, wherever its data-name-1 is, because the activating element may see another description of it
    /// (§2023:9.3.8.2.3). The count is read only for an answer, and stated as it is: whether it lies within the table's bounds is asked where the result is
    /// referenced (§2023:13.18.38.4 GR7). An item that ends in a dynamic-capacity table answers with its capacity, the count of an occurs-depending table it corresponds to
    /// (§2023:8.5.1.12.3). Any other item has one length and answers nothing.</summary>
    internal ImmutableArray<EmitStmt> AnswerLength(DataItem returning, Func<EmitExpr> asked)
    {
        var question = B.NewLocal("__asked", RuntimeRefs.Types.ResultLength);
        EmitExpr Question() => B.Load(B.LocalAt(question));
        Call? answer = null;
        if (RecordTree.OdoTableBeneath(returning) is not null)
        {
            var group = OccursDepending(returning);
            answer = B.Call(RuntimeRefs.ResultLength.Answer, Question(), [Tree.Places.CountOf(group), .. TableBounds(group)]);
        }
        else if (OdoModel.TrailingDynamicTable(returning) is { } dynamicTable)
            answer = B.Call(RuntimeRefs.ResultLength.AnswerCapacity, Question(), Tree.Places.Read(places.CapacityOf(dynamicTable)
                ?? throw new InvalidOperationException($"the dynamic-capacity table '{dynamicTable.DisplayName}' of a result has no place that reads its capacity")));
        return answer is null ? [] : [B.LocalDecl(question, asked()), B.If(B.IsNull(Question(), negated: true), B.Block(B.Do(answer)))];
    }

    private OdoGroupPlace OccursDepending(DataItem group) => places.Of(group) as OdoGroupPlace
        ?? throw new InvalidOperationException($"the result '{group.DisplayName}' has no place that reads its DEPENDING ON item");

    /// <summary>The table's bounds and the bits of one occurrence, as both halves state them.</summary>
    private ImmutableArray<EmitExpr> TableBounds(OdoGroupPlace group) =>
        [B.Constant(Int, group.MinOccurs), B.Constant(Int, group.MaxOccurs), B.Constant(Int, group.ElemUnits * (BitLayout.BitsPerCharacter / group.PositionsPerCharacter))];

    // ── The activating statement's tail ────────────────────────────────────────────────────────

    /// <summary>⛔ THE ACTIVATING STATEMENT'S TAIL, ONCE FOR EVERY ACTIVATION: what the activator does when the activation has returned and its RETURNING item is delivered, in
    /// the one order the standard gives it — the propagation pickup (<see cref="PropagationPickup"/>), THEN §2023:14.9.40.4 GR17's question. A <c>GOBACK … RAISING</c> condition
    /// is raised in the activating element "after the result, if any, of the activated element is returned" (§2023:14.9.18.4 GR1b); a USE procedure of the activated element that
    /// ended in EXIT PROGRAM / GOBACK while a format 1 SORT whose range activated it is active terminates that SORT (§2023:14.9.40.4 GR17), and the termination unwinds the rest
    /// of the range, so it comes last. The CALL lane and the INVOKE lane (every <c>OoEmitter</c> form) both end here. ⛔ The request is TAKEN before the pickup and ACTED ON after
    /// it: the pickup can run the activator's own USE procedure, which may activate again, and that nested activation's tail would otherwise consume THIS activation's request.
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

    /// <summary>⛔ THE ACTIVATOR-SIDE PICKUP of a callee-staged <c>GOBACK / EXIT PROGRAM / method-return … RAISING</c> exception condition — ISO §2023:14.9.18.4 GR1b, RAISED HERE,
    /// in the activating runtime element, "as if a RAISE statement" at the end of the activating statement (§2023:14.6.13.1.3 #6). An exception OBJECT (§2023:14.6.13.1.5) is
    /// set as the current exception object here and dispatched to USE AFTER EXCEPTION OBJECT (GR14); one no declarative took is re-propagated under <c>&gt;&gt;PROPAGATE ON</c>
    /// (item 3), else becomes the NAMED EC-OO-EXCEPTION (item 4), which the named arm raises only if its checking is enabled HERE. A NAMED condition is raised iff the ACTIVATOR's
    /// checking state (<paramref name="site"/>'s <see cref="WiseOwl.Cobol.Runtime.Exceptions.EcCheckingProfile"/>) enables it, then the Format-3 selection runs over the
    /// DYNAMIC name, honoring RESUME, with the propagated fatal flag gating the default. Emitted only in a group that uses the EC machinery (<c>EcState.Active</c>).</summary>
    /// <returns>The pickup's statements. <paramref name="raised"/>: with <paramref name="reportRaised"/>, the <c>bool</c> local that is true once a propagated condition was
    /// RAISED here — the §2023:14.9.4.4 GR3i "propagated" test the CALL's NOT ON EXCEPTION phrase keys on. Null when no pickup is emitted or no caller asked.</returns>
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
        var propagatedObject = b.NewLocal(NameStems.PropagatedObject.At(id), ((ByRefType)RuntimeRefs.ExceptionState.TakePropagatedObject.ParameterTypes[0]).Element);
        body.Add(b.LocalDecl(propagatedObject));
        ImmutableArray<EmitStmt> ObjectArm()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            EmitExpr Obj() => b.Load(b.LocalAt(propagatedObject));
            arm.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionState.SetObject, null, Obj())), "GR1b2 — the current exception object HERE (the activator)"));
            var result = b.NewLocal(NameStems.ObjectDispatchResult.At(id), Int);
            var taken = ec.ObjectOutcome(ec.ObjectDispatch(Obj()));   // the landing ends the statement where the outcome says so
            arm.Add(b.Commented(b.LocalDecl(result, taken), "rule 2 — USE AFTER EXCEPTION OBJECT (GR14)"));
            EmitExpr Result() => b.Load(b.LocalAt(result));
            arm.Add(b.Commented(dispatch.ResumeLandingNode(b, Result()), "RESUME AT procedure-name"));
            // The object was RAISED here iff a USE AFTER EXCEPTION OBJECT declarative took it; one no declarative took becomes the NAMED EC-OO-EXCEPTION below, raised (and
            // reported) only by the named arm's activator-checking gate.
            var noHandler = b.Constant(Int, WiseOwl.Cobol.Runtime.Exceptions.DispatchResult.NoHandler);
            if (raisedFlag is not null) arm.Add(b.If(b.Binary(BinaryOp.NotEqual, Result(), noHandler), b.Block(Raised())));
            var unhandled = ImmutableArray.CreateBuilder<EmitStmt>();
            // Item 3 — under >>PROPAGATE ON the activator re-propagates it; it returns, so what follows is item 4.
            if (ec.ObjectPropagation(Obj) is { } propagate) unhandled.Add(b.Commented(propagate, "§2023:14.6.13.1.5 item 3"));
            // Item 4 — "as if EXCEPTION EC-OO-EXCEPTION were specified in the RAISING phrase, instead of an exception object": re-staged as that NAMED propagation.
            unhandled.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ExceptionState.ConvertObjectPropagationToNamed, null)), "§2023:14.6.13.1.5 item 4"));
            arm.Add(b.Commented(b.If(b.Binary(BinaryOp.Equal, Result(), noHandler), b.Block(unhandled.ToImmutable())),
                "no declarative took it: item 3 (PROPAGATE ON), else item 4", CommentPlacement.OwnLine));
            return arm.ToImmutable();
        }
        var objectArm = ObjectArm();
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.ExceptionState.TakePropagatedObject, null, b.AddressOf(b.LocalAt(propagatedObject), EmitRefKind.Out)), b.Block(objectArm)),
            "§2023:14.6.13.1.5 — an exception OBJECT propagated", CommentPlacement.OwnLine));
        var takeParameters = RuntimeRefs.ExceptionState.TakeRaisedPropagation.ParameterTypes;
        var name = b.NewLocal(NameStems.PropagatedName.At(id), ((ByRefType)takeParameters[1]).Element);
        var fatal = b.NewLocal(NameStems.PropagatedFatal.At(id), ((ByRefType)takeParameters[2]).Element);
        body.Add(b.LocalDecl(name));
        body.Add(b.LocalDecl(fatal));
        var namedArm = ImmutableArray.CreateBuilder<EmitStmt>();
        if (raisedFlag is not null) namedArm.Add(Raised());
        EmitExpr Name() => b.Load(b.LocalAt(name));
        // The propagated name — and so its fatality — is chosen at run time: the staged flag gates the default.
        namedArm.AddRange(ec.Select(Name, () => ec.FatalTermination(Name, () => b.Constant(Text,
            "exception condition propagated by GOBACK/EXIT PROGRAM RAISING and not resumed (ISO §2023:14.9.18; §2023:14.6.13.1.3 GR6/GR7)")), out _, fatal: () => b.Load(b.LocalAt(fatal)),
            file: () => b.Call(RuntimeRefs.ExceptionState.AssociatedFile, null)));
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.ExceptionState.TakeRaisedPropagation, null, b.Constant(Text, site.CheckingProfile.Encoded),
                b.AddressOf(b.LocalAt(name), EmitRefKind.Out), b.AddressOf(b.LocalAt(fatal), EmitRefKind.Out)), b.Block(namedArm.ToImmutable())),
            "§2023:14.9.18.4 GR1b — raised HERE iff checking is enabled HERE", CommentPlacement.OwnLine));
        return body.ToImmutable();
    }

    // ── CANCEL ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>Emit CANCEL (ISO §2023:14.9.5): every target's name taken first, then one registry call per target, left to right (GR2). A name is an identifier of the
    /// statement, and "the identifiers within a statement are evaluated in left to right order as the first operation of the execution of that statement" (§2023:14.6.4 GR7), so a subscript
    /// out of range in the last target cancels no program. Under enabled EC-PROGRAM checking (&gt;&gt;TURN, §2023:7.3.25) each target's
    /// <see cref="CobolCallException"/> runs the §2023:14.6.13.1.3 sequence (status, F3 selection, fatal default) instead of crashing raw: §2023:14.9.5.2 gives CANCEL no
    /// conditional phrase, and every name it can raise (EC-PROGRAM-CANCEL-ACTIVE) is raised OUTSIDE any activation, so the arm's <c>!ControlTransferred</c> filter is vacuously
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
            var cancel = b.Do(b.Call(RuntimeRefs.ProgramRegistry.Cancel, null, name(), CallerPath(scopePath),
                b.Constant(Bool, c.RefusesEveryActiveProgram)));
            body.Add(ecProg.Count == 0 ? cancel : b.Try(b.Block(cancel), [CallEcCatch(ecProg, byPhrase: false, phraseFlag: null)]));
        }
        return body.ToImmutable();
    }

    // ── The site's facts ───────────────────────────────────────────────────────────────────────

    /// <summary>The citation for a program that cannot be located, at <paramref name="edition"/>: the activation boundary has no edition of its own, so the call site hands it
    /// the citation its edition chooses for each failure the boundary detects (the runtime's <c>CallSiteRules</c>; kb/Work PB4950's decision), and nothing where that is the
    /// text the run time already writes (COBOL-2023's). COBOL-85's rule for a program that cannot be located and for one whose resources are not available is one rule,
    /// §1985:X.5.2.4 GR3; for a program already active §1985:X.5.2.4 GR15. COBOL-2002 and COBOL-2014 state the names in CALL GR3 b, c and e, COBOL-2023 in GR3b, GR3c and GR3f.</summary>
    private static string NotFoundRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND",
            y2002: "§2002:14.8.4.3 GR3b — EC-PROGRAM-NOT-FOUND", y2014: "§2014:14.9.4.3 GR3b — EC-PROGRAM-NOT-FOUND");

    /// <summary>The citation for a CALL through a program-pointer holding NULL (<see cref="NotFoundRule"/>), at <paramref name="edition"/>; COBOL-85 has no program-pointer.</summary>
    private static string PointerNullRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3b — EC-PROGRAM-PTR-NULL",
            y2002: "§2002:14.8.4.3 GR3b — EC-PROGRAM-PTR-NULL", y2014: "§2014:14.9.4.3 GR3b — EC-PROGRAM-PTR-NULL");

    /// <summary>⛔ WHETHER THIS SITE DESCRIBES ITS OPERANDS FOR §2023:14.9.4.4 GR3d)'s RUN-TIME CONFORMANCE CHECK:
    /// it checks EC-PROGRAM-ARG-MISMATCH, and the element it activates is not a definition this compilation group
    /// compiles (<see cref="BoundCallProgram.CalleeCompiledHere"/> false — a dynamic Format-1 CALL, a program-prototype whose
    /// details §2023:12.3.8.4 GR10 b) or c) took from a prototype or the external repository, a GR11 b) / c) function, a
    /// pointer target), so the program actually activated may have been recompiled with another signature after the bind
    /// checked §2023:14.8.2 / §2023:14.8.3, or the bind had none to check (DESIGN-external-repository §4.2). Which ELEMENTARY rule applies — §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1 ("the same length") for "a program for which
    /// there is no program-specifier in the REPOSITORY paragraph of the activating element", rule 2 (the clause identity,
    /// or a COMPUTE / SET / MOVE) for a program there is one for — depends on which program the CALL reaches, which a CALL
    /// by data-name or through a program-pointer knows only at run time, so the site states the element's program-specifiers
    /// (<see cref="ProgramSpecifiersText"/>) and <c>ProgramTable.CallProgram</c> decides.</summary>
    private static bool DescribesOperands(BoundCallProgram c, bool argMismatchChecking) =>
        argMismatchChecking && !c.CalleeCompiledHere;

    /// <summary>⛔ WHETHER THIS SITE LEAVES §2023:14.2.3 GR9 / GR10's COMPUTE TO THE ACTIVATION BOUNDARY: it held no
    /// signature of the activated program (<see cref="BoundCallProgram.CalleeSignatureKnown"/> false, so no argument carries
    /// the <see cref="BoundCallArg.Formal"/> <see cref="LandedForFormal"/> lands into) and passes some argument BY CONTENT or
    /// BY VALUE. GR10 fills every BY VALUE record by "a COMPUTE statement without the ROUNDED phrase", and GR9 every BY
    /// CONTENT one whose program the activating element has a program-specifier for, or whose value is a COMPUTED numeric
    /// (<c>MoveSending.Computed</c>: a function's returned value has no representation for GR9's first regime
    /// to move "without conversion") — which program a CALL by data-name or
    /// through a program-pointer reaches is known only at run time — so the site states its program-specifiers and its
    /// EC-SIZE-TRUNCATION state, and <c>ProgramTable.CallProgram</c> lands each argument through the formal's registered
    /// carrier.</summary>
    private static bool LandsAtRunTime(BoundCallProgram c) =>
        !c.CalleeSignatureKnown && c.Args.Any(a => !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value);

    /// <summary>The citation for a located program whose resources are not available (<see cref="SiteRulesText"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string ResourcesRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR3", "§2023:14.9.4.4 GR3c — EC-PROGRAM-RESOURCES",
            y2002: "§2002:14.8.4.3 GR3c — EC-PROGRAM-RESOURCES", y2014: "§2014:14.9.4.3 GR3c — EC-PROGRAM-RESOURCES");

    /// <summary>The citation for a program already active without the RECURSIVE attribute (<see cref="SiteRulesText"/>), at
    /// <paramref name="edition"/>.</summary>
    private static string RecursiveCallRule(Editions.EditionInfo edition) =>
        edition.CiteRule("§1985:X.5.2.4 GR15", "§2023:14.9.4.4 GR3f — EC-PROGRAM-RECURSIVE-CALL",
            y2002: "§2002:14.8.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL", y2014: "§2014:14.9.4.3 GR3e — EC-PROGRAM-RECURSIVE-CALL");

    /// <summary>The current statement's enabled level-3 names that a <see cref="CobolCallException"/> can
    /// actually carry (empty when none / no wrapper). ONE filter, asked once and split two ways below: an
    /// enabled name outside <see cref="CobolCallException.CarriedNames"/> — EC-PROGRAM-ARG-OMITTED is the live
    /// example, as it never rides this carrier —
    /// has no raise site to match, so naming it in a catch filter emits a disjunct that can never be true, and
    /// a <c>&gt;&gt;TURN EC-ALL CHECKING ON</c> unit would emit a two-hundred-way one on every CALL.</summary>
    private List<string> EnabledCallNames() =>
        ecState.Info?.Enabled.Select(p => p.Ec).Where(CobolCallException.CanCarry).ToList() ?? [];

    /// <summary>The enabled EC-PROGRAM-* / EC-EXTERNAL-* names of the current statement — the two families a
    /// CALL raises through <see cref="CobolCallException"/> (ISO §2023:14.9.4.4 GR3b–f: locate/recursion/argument
    /// failures; GR3e: the §2023:14.8.4 external-conformance trio). All are Table 13 Fatal and GR3h item 1 gives the
    /// ON EXCEPTION phrase both families, so they share one catch arm. The partition itself is
    /// <see cref="CobolCallException.IsProgramOrExternal"/> — written down ONCE, next to the carrier, so this
    /// compile-time split and the emitted runtime filter cannot drift apart. Also the source of GR3d's
    /// ACTIVATING-half argument-checking flag.</summary>
    private List<string> EnabledProgramNames() =>
        EnabledCallNames().Where(CobolCallException.IsProgramOrExternal).ToList();

    /// <summary>The complement: enabled carriable names NOT in GR3h item 1's two families (today only
    /// EC-FUNCTION-NOT-FOUND — §2023:8.4.3.2.4 GR6b, a user-defined-function locate miss). These take ISO §2023:14.9.4.4
    /// GR3h item 2's SECOND disjunct — "or if the exception condition is not one of the EC-PROGRAM exception
    /// conditions, any applicable exception processing statements are executed" — with NO ON EXCEPTION escape,
    /// which is why they need an arm of their own rather than a share of the family arm.</summary>
    private List<string> EnabledOtherCallNames() =>
        EnabledCallNames().Where(n => !CobolCallException.IsProgramOrExternal(n)).ToList();

    /// <summary>A GROUP argument with no image to cross as (a pointer / object-class leaf, a variable-length shape outside
    /// the current-extent gate — <see cref="Place.BoundaryImageCapable"/>, asked of the OPERAND): the carrier
    /// arm stages it loud and the MOVE's sending half states nothing for it. A redefinition view is the group's storage
    /// and always has one.</summary>
    private static bool HasNoBoundaryImage(Place p) => p.Item.IsGroup && !p.BoundaryImageCapable && p is not RedefViewPlace;

    /// <summary>The node of <see cref="BoundaryProfile(DataItem, SignEncoding)"/>: the one rule of which storage states a profile.</summary>
    internal static EmitExpr? BoundaryProfileNode(DataItem? item, SignEncoding signEncoding) =>
        item is { Pic: { Category: PicCategory.Numeric } pp } && pp.Usage is not Usage.Index ? NumProfileTree.Of(pp, signEncoding) : null;

    /// <summary>⛔ THE REGISTERED DESCRIPTION of a unit's RETURNING item (<c>BoundaryItem</c>): the same
    /// facts the activating element's <c>CobolArg</c> states for its receiver — <see cref="BoundaryProfile(Place, SignEncoding)"/> and
    /// <see cref="BoundaryLength(Place)"/> always, and its §2023:14.8.3 <paramref name="description"/> when the unit checks
    /// EC-PROGRAM-ARG-MISMATCH itself (null otherwise; the binder built it, <see cref="BoundUnit.ReturningDescription"/>) — emitted at the unit's <c>ProgramRegistry.Register</c>, so §2023:14.9.4.4 GR3d can compare the pair at call
    /// initiation. A node: every fact is one. Null when it states nothing.</summary>
    internal EmitExpr? RegisteredReturning(EmitBuilder b, Place p, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, p.DescribedItem, BoundaryLength(p), description, landing: null);
    }

    /// <summary>⛔ THE REGISTERED DESCRIPTION of one FORMAL (<c>BoundaryItem</c>): what the activated unit
    /// states for a formal so that §2023:14.8.2 has something to compare an argument with at a CALL whose activated program is
    /// located by name at run time — its storage length, measured by the function that measures the activating element's
    /// argument (<see cref="ArgumentLength(Place)"/>), and its <paramref name="description"/>, which the binder built with the builder
    /// that describes that argument (<see cref="BoundUnit.FormalDescriptions"/>), so the two sides cannot
    /// disagree about what they compare — both stated only by a unit that checks EC-PROGRAM-ARG-MISMATCH
    /// (<paramref name="describe"/>; the description is null otherwise). A NUMERIC formal also states its
    /// CARRIER (<c>CarrierLanding</c>) whatever the unit checks, so that §2023:14.2.3 GR9's second regime and
    /// GR10 can land an argument into it at a CALL whose activating element did not know it (<c>BoundaryItem.Land</c>):
    /// the same profile and the same carrier type argument <see cref="LandedForFormal"/> lands with, from the one
    /// <see cref="NumericLandingPic"/>. A non-numeric ELEMENTARY formal (<see cref="IsMovedFormal"/>) states its RECORD
    /// BUILDER instead (<c>MoveLanding</c>) — GR9's "otherwise, a MOVE statement", the receiving half
    /// rendered by the MOVE emitter (<see cref="MovedRecordBuilder.MovedRecord"/>) over the sending half the activating element states.
    /// <para>A formal that states nothing has no registration (null), and the registrar states the unstated <see cref="UnstatedItem"/> in its place, so the
    /// array stays positional.</para></summary>
    internal EmitExpr? RegisterFormal(EmitBuilder b, Place p, bool describe, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, p.DescribedItem, describe ? ArgumentLength(p) : CobolArg.Unstated, description, p.DescribedItem is { } formal ? LandingOf(b, formal) : null);
    }

    /// <summary>The <c>BoundaryItem</c> that lands a sending operand in a record of <paramref name="item"/>'s description, and states nothing to compare: a method's parameter
    /// or an invocation's returning item, for a value the other element sends (<see cref="CobolInvokeArg"/>).</summary>
    internal EmitExpr LandingItem(EmitBuilder b, DataItem item)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, item, CobolArg.Unstated, null, LandingOf(b, item)) ?? UnstatedItem(b);
    }

    /// <summary>How a sending operand is landed in a record of <paramref name="formal"/>'s description (<see cref="RegisterFormal"/>), or null for a SET, which the adapter performs.</summary>
    private EmitExpr? LandingOf(EmitBuilder b, DataItem formal) =>
            // the numeric COMPUTE's carrier: CarrierLanding<T>.Instance, or .UnderflowChecked where the edition makes an underflow into the formal a size error
            // (FloatUnderflow), as the CarrierLanding the parameter takes (an upcast, which C# and the IL leave implicit)
            NumericLandingPic(formal) is { } pic
                ? b.Convert(b.Load(b.FieldAt(null, (FloatUnderflow.IsSizeError(ctx, pic, phrase: false) ? RuntimeRefs.CarrierLanding_1.UnderflowChecked : RuntimeRefs.CarrierLanding_1.Instance)
                    .On(CarrierTypes.Of(pic.Carrier)))), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference)
            : IsMovedFormal(formal) ? b.Convert(MoveLandingNode(b, formal), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference)
            : null;

    /// <summary>A moved formal's record builder, <c>new MoveLanding(static __s => record)</c>: the receiving half of GR9's MOVE (<see cref="MovedRecordBuilder.MovedRecord"/>)
    /// over the run-time <c>MoveSending</c> parameter <c>__s</c>.</summary>
    private EmitExpr MoveLandingNode(EmitBuilder b, DataItem formal)
    {
        var sendingType = RuntimeRefs.Types.MoveSending;
        var parameter = b.Stamp(new ParameterDecl("__s", sendingType, Nullability.Oblivious, null));
        var record = records.MovedRecord(formal, () => b.AddressOf(b.ParamAt(0, "__s", sendingType), EmitRefKind.In));
        var builder = b.Lambda(null, [parameter], b.Block(b.Return(record)), new GenericInstance(RuntimeRefs.Types.Func_2, [sendingType, new PrimitiveType(Primitive.String)]),
            isStatic: true);
        return b.New(RuntimeRefs.MoveLanding.New, builder);
    }

    /// <summary>The registered item that states nothing, <c>new BoundaryItem(null)</c>: neither compared nor landed, present so the registered formals stay
    /// positional and a header's RETURNING item is registered whatever it states (§2023:14.8.3.1).</summary>
    internal static EmitExpr UnstatedItem(EmitBuilder b)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return BoundaryItemNew(b, null, CobolArg.Unstated, null, null);
    }

    /// <summary>The <c>BoundaryItem</c> of <paramref name="item"/>'s storage: its profile (<see cref="BoundaryProfileNode"/>), <paramref name="length"/>, <paramref name="description"/> and
    /// <paramref name="landing"/>, or null when it states none of them.</summary>
    private EmitExpr? RegisteredBoundary(EmitBuilder b, DataItem? item, int length, ActivationDescription? description, EmitExpr? landing)
    {
        var profile = BoundaryProfileNode(item, ctx.SignEncoding);
        return profile is null && length == CobolArg.Unstated && description is null && landing is null ? null
            : BoundaryItemNew(b, profile, length, description is null ? null : ActivationDescriptionTree.Of(description), landing);
    }

    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);

    /// <summary><c>new BoundaryItem(profile, length, description, landing)</c>, every argument positional (the C# printer drops the trailing ones at their defaults).</summary>
    private static EmitExpr BoundaryItemNew(EmitBuilder b, EmitExpr? profile, int length, EmitExpr? description, EmitExpr? landing) =>
        b.New(RuntimeRefs.BoundaryItem.New,
            profile is null ? b.Constant(NullableProfile, null) : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), profile),
            b.Constant(new PrimitiveType(Primitive.Int32), length),
            description ?? b.Constant(RuntimeRefs.Types.ActivationDescription, null),
            landing ?? b.Constant(RuntimeRefs.Types.CarrierLanding, null));

    /// <summary>⛔ THE ONE TEST OF WHICH FORMALS §2023:14.2.3 GR9's second regime and GR10 fill by "a COMPUTE statement without
    /// the ROUNDED phrase" — "if the formal parameter is numeric" — and the <c>PicInfo</c> whose profile, scale and CLR
    /// carrier the landing takes: a CLASS-numeric formal (<c>PicInfo.IsClassNumeric</c>, so a USAGE INDEX item — "of class
    /// index", GR9's SET leg — is not one). Asked by the activating element's compile-time landing
    /// (<see cref="LandedForFormal"/>) and by the activated unit's registration (<see cref="RegisterFormal"/>), so the two
    /// lanes of one crossing cannot disagree about which formals they land.</summary>
    private static PicInfo? NumericLandingPic(DataItem formal) => formal.Pic is { IsClassNumeric: true } pic ? pic : null;

    /// <summary><paramref name="built"/> cloned with its storage <paramref name="length"/>
    /// (unless unstated) and its <paramref name="description"/> (the <c>ActivationDescription</c> node, or null) — the .NET host entry's argument (kb/Work PB6912).</summary>
    internal static EmitExpr Described(EmitBuilder b, EmitExpr built, EmitExpr? length, EmitExpr? description)
    {
        var facts = ImmutableArray.CreateBuilder<PropertyInit>(2);
        if (length is not null) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Length, length));
        if (description is not null) facts.Add(b.PropertyInit(RuntimeRefs.CobolArg.Description, description));
        return facts.Count == 0 ? built : b.CloneWith(built, facts.ToImmutable());
    }

    /// <summary>A length known at compile time as <see cref="Described(EmitBuilder, EmitExpr, EmitExpr?, EmitExpr?)"/> takes it: null when it is unstated.</summary>
    internal static EmitExpr? StatedLength(EmitBuilder b, int length) => length == CobolArg.Unstated ? null : b.Constant(new PrimitiveType(Primitive.Int32), length);

    /// <summary>⛔ THE STORAGE LENGTH an item states for §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's "same length":
    /// <see cref="BoundaryLength"/> for a text-carried item, and the item's BYTE-LENGTH (<c>DataItem.ImageWidth</c>, the one
    /// width authority) for a fixed-point or floating-point native cell — so a <c>PIC 9(4)</c> argument and a <c>PIC X(4)</c>
    /// formal are both four long. A USAGE INDEX item, a pointer or object reference and a variable-length group state none
    /// (their conformance is another rule's); ONLY a RETURNING item's FIT uses <see cref="BoundaryLength"/> alone, because a
    /// native cell is not fitted.</summary>
    internal static int ArgumentLength(Place p) => ArgumentLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="ArgumentLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> — also the .NET host entry's detached storage, which is no place
    /// (<c>HostEntryEmitter</c>; DESIGN-external-repository §4.3).</summary>
    internal static int ArgumentLength(DataItem? item, CallCrossing crossing) =>
        BoundaryLength(item, crossing) is var text && text != CobolArg.Unstated ? text
        : crossing is CallCrossing.Native
          && item is { IsGroup: false, IsAnyLength: false, Pic: { } pic } && pic.Usage is not Usage.Index
          && item.ImageWidth is > 0 and var width
            ? width
            : CobolArg.Unstated;

    /// <summary>⛔ THE FIXED CHARACTER LENGTH a place's text-carried storage has across the activation boundary
    /// (<see cref="CobolArg.Length"/>), <see cref="CobolArg.Unstated"/> when it has none. ONE
    /// answer for both ends of a RETURNING crossing — the activating element's receiver
    /// (<see cref="ReturningArgText"/>) and the activated unit's registration (<c>ProgramEmitter</c>) — measured in
    /// the unit <see cref="CallArgumentNodes.BoundaryImage"/> measures the image in (<see cref="BoundaryImageWidth"/>), so the two
    /// sides cannot disagree about what a "length" counts. Only the TEXT crossing has one: a native cell, a
    /// managed slot and a variable-length group carry their own description. A DYNAMIC LENGTH item's length is a
    /// run-time value and an ANY LENGTH item takes the other side's (§2023:14.8.3.3 rules 4 and 5).</summary>
    internal static int BoundaryLength(Place p) =>
        // DescribedItem is null for a reference-modified view, which is an alphanumeric slice with no item length of
        // its own (§2023:8.4.3.3.4 GR5/GR6); the identity question is the model's, never re-derived here.
        BoundaryLength(p.DescribedItem, ActivationCrossing.Of(p));

    /// <summary>The rule of <see cref="BoundaryLength(Place)"/> for storage of <paramref name="item"/>'s description that
    /// crosses as <paramref name="crossing"/> (see <see cref="ArgumentLength(DataItem, CallCrossing)"/>).</summary>
    internal static int BoundaryLength(DataItem? item, CallCrossing crossing) =>
        crossing is CallCrossing.Text
        && item is { IsDynamicLength: false, IsAnyLength: false }
        && BoundaryImageWidth(item) is > 0 and var width
            ? width
            : CobolArg.Unstated;

    /// <summary>⛔ THE FORMAL WHOSE RECORD §2023:14.2.3 GR9's MOVE LEG FILLS, or null. GR9's second regime — "a
    /// program for which there is a program-specifier in the REPOSITORY paragraph of the activating runtime element", "a
    /// program and the NESTED phrase is specified on the CALL statement", "a function" — allocates "a data item with the
    /// same description and the same number of bytes as the formal parameter" and fills it, when the formal is neither
    /// numeric (the COMPUTE, <see cref="LandedForFormal"/>) nor "of class index, object, or pointer" (the SET), by
    /// "otherwise, a MOVE statement". The activating element performs it when it knows the formal
    /// (<see cref="BoundCallArg.Formal"/>, set only on that regime): a BY CONTENT argument to an ELEMENTARY formal (a bit
    /// or national group is "treated as an elementary item", §2023:14.9.25.4 GR4) of a category that is not numeric and not
    /// slot-carried. Excluded: a GROUP formal, whose GR4 group move is the character copy the formal's own text adapter
    /// already performs, and an ANY LENGTH formal, whose record is "a data item of the same category, usage, and length
    /// as the argument" and so the argument itself. BY VALUE has no MOVE leg (GR10 names only the COMPUTE and the SET).</summary>
    private static DataItem? MovedFormal(BoundCallArg a) =>
        !a.Omitted && a.Mode is CobolPassMode.Content && a.Formal is { } f && IsMovedFormal(f) ? f : null;

    /// <summary>The KNOWN plain-group formal a BY CONTENT argument is moved into, or null. A group is not
    /// <see cref="IsMovedFormal"/>'s: its record is filled by §2023:14.9.25.4 GR4's move "as if it were an alphanumeric to
    /// alphanumeric elementary move, except that there is no conversion", which the formal's text adapter performs as a
    /// character copy of the cell - so the cell must hold the sender's storage image, not its operand text. A bit or
    /// national group is the as-if-elementary formal <see cref="IsMovedFormal"/> takes.</summary>
    private static DataItem? GroupFormal(BoundCallArg a) =>
        !a.Omitted && a.Mode is CobolPassMode.Content && a.Formal is { } f && f.IsPlainGroup ? f : null;

    /// <summary>⛔ THE ONE TEST OF WHICH FORMALS §2023:14.2.3 GR9's MOVE LEG FILLS (see <see cref="MovedFormal"/>) — asked by the
    /// activating element's compile-time MOVE and by the activated unit's registration (<see cref="RegisterFormal"/>), so
    /// the two lanes of one crossing cannot disagree about which formals they move into (the
    /// <see cref="NumericLandingPic"/> of the MOVE).</summary>
    internal static bool IsMovedFormal(DataItem f) =>
        f is { IsAnyLength: false, OperandPic: { Category: not PicCategory.Numeric } }
        && (f.IsElementary || f.IsAsIfElementary) && !SlotWindow.CarriedBySlot(f);

    /// <summary>The character positions of §2023:14.2.3 GR9's allocated record for a figurative-constant / ALL-literal
    /// argument — the width <see cref="CallArgumentNodes.FigurativeArgument"/> fills to — or null when the record has no fixed
    /// character width to fill (see there). It is the formal's TEXT-crossing window
    /// (<see cref="BoundaryImageWidth"/>, the width the callee's carrier and the INVOKE argument window use), so the
    /// fill and the window cannot disagree: an alphanumeric group's record image width, a bit / national group's
    /// as-if position count (§2023:14.8.2.1 NOTE: "A bit group or national group is treated as an elementary item"), a
    /// non-numeric elementary item's character positions.
    /// <para>An OCCURS DEPENDING group needs no run-time extent: GR9 allocates the record at the MAXIMUM length, which
    /// is the record image width. A VARIABLE-LENGTH group (§2023:8.5.1.12) has no fixed record at all — and needs none,
    /// because §2023:8.5.1.12.1 bars any move into it from an operand that is not a compatible group, which
    /// <c>ParameterConformance</c> reports at bind — so it answers null.</para></summary>
    private static int? FigurativeFillWidth(DataItem? formal) =>
        formal is null || formal.IsAnyLength || formal.IsDynamicLength ? null
        : formal.IsElementary
            ? formal.Pic is { Category: not PicCategory.Numeric } && BoundaryImageWidth(formal) is > 0 and var window ? window : null
        : VariableLengthCompatibility.IsVariableLength(formal) ? null
        : BoundaryImageWidth(formal);

    /// <summary>The PROCEDURE DIVISION USING formal this argument place denotes AS A WHOLE, or null
    /// (ISO §2023:8.8.4.8.4 GR1c / §2023:14.9.4.4 GR12).
    /// <para>⛔ THE TEST IS IDENTITY AGAINST THE UNIT'S FORMAL LIST, not a <c>__lnk</c> prefix match on the
    /// emitted field name. The name match could only ever see a CARRIER-RESIDENT formal — only those are reached
    /// through a <c>__lnk{Uid}</c> carrier — so a GROUP formal, whose carrier is a copy-in field with
    /// an ordinary name, would fall through and lose its omitted state on every forward. Identity sees both, and it
    /// keeps seeing both when a future residency rule changes.</para>
    /// <para>Identity against the formal's own <c>DataItem</c> is itself the whole-item test: a SUBITEM
    /// resolves to the subordinate item, never to the level-01 root, and a level-01 entry cannot carry OCCURS,
    /// so no subscripted place has a formal root as its item. A REFERENCE-MODIFIED view is excluded
    /// explicitly — §2023:8.8.4.8.4 GR1c speaks of an argument that "is itself a formal parameter", and a window
    /// into one is not; referencing INSIDE an omitted formal is exactly the error GR12 states.</para></summary>
    private LinkageFormal? WholeFormal(Place p) =>
        p is RefModPlace ? null : ctx.Element.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, p.Item));

    /// <summary>True when a place's storage crosses the CALL boundary as a character image (string carrier):
    /// groups, Tier-B windows, zoned-image leaves, alphanumeric / numeric-edited items. EVERY native
    /// fixed-point leaf crosses as its own CARRIER (<c>long</c> / <c>ulong</c> / <c>Int128</c> /
    /// <c>UInt128</c> — kb/Work R12): the former <c>Digits &gt; 18</c> leg routed the wide tiers onto a string
    /// crossing whose write half was NEVER implemented (the generated C# assigned a string to the native field
    /// and did not compile) and whose read half was the picture-digit image (lossy for a BinaryCapacity item's
    /// beyond-picture container values), while the CALLEE side built a <c>ManagedPointer&lt;long&gt;</c> cell
    /// its own carrier-typed reads could not use. One predicate, both sides, native and value-exact.
    /// <para>⛔ AND THE FLOAT LEAF JOINED THEM. R12's argument was about the four FIXED-POINT
    /// carriers and left <c>p.Item.Pic is { IsFloat: true }</c> on the character route, where a binary64 value
    /// decoded through the RECEIVER's zoned profile (<c>CobolArgAdapt.NumValue</c>'s string arm calls
    /// <c>CobolNum.ParseDisplay</c>) — a numeric item read as digit characters it was never written as. The
    /// float lane's own carrier is <c>double</c>/<c>float</c>, <c>CallCellCarrier</c> already answers with it
    /// (<c>DataItem.Carrier</c>), and <c>CobolArgAdapt.ReadRealCell</c> is the callee half — so the same
    /// R12 sentence now covers all six carriers rather than four. A float reaching a CHARACTER formal has no
    /// arm on either side and takes the OMITTED (loud) carrier: §2023:14.8.2.3.2 requires the same category and
    /// usage for a BY REFERENCE pairing and §2023:14.8.2.3.3's MOVE rules give a float sender no alphanumeric
    /// receiver, so that pairing is a conformance violation to report, never a crossing to invent.</para>
    /// </summary>
    internal static bool CallPlaceIsString(Place p) =>
        // A string-carried item (the ONE carrier decision): both ABI sides are C# strings, char-correct. A
        // view's storage is its backing's characters, and a reference-modified slice is characters whatever carries its item.
        p is RedefViewPlace or RefModPlace || ActivationCrossing.StringCarried(p.Item);

    /// <summary>True when an ELEMENTARY numeric place's storage is a character window holding its record image
    /// (an image-stored leaf, or a Tier-B REDEFINES view) — the numeric population of the <see cref="CallCrossing.Text"/>
    /// form, whose boundary image is its STORAGE. ONE predicate for the read and the write half.
    /// The item whose description the reference has — none for a reference-modified view, the renamed item for a level-66
    /// alias — is <see cref="Place.DescribedItem"/>'s.</summary>
    internal static bool IsImageCarriedNumeric(Place p) =>
        p.DescribedItem is { IsGroup: false, Pic.Category: PicCategory.Numeric } item
        && PlaceFacts.HoldsNumericImage(p);

    /// <summary>A place that crosses the boundary as a bit / national group's ELEMENTARY value (see
    /// <see cref="CallArgumentNodes.BoundaryImage"/>). A redefinition view over one crosses the same way: its
    /// window's coding IS the elementary alphabet (<see cref="BitWindow"/> boolean positions, <see cref="NationalWindow"/>
    /// national positions), so the view's value is exactly what <c>PlaceTree.Read</c> /
    /// <c>PlaceTree.Write</c> read and store — excluding it sent a national group's 2m storage bytes against a
    /// formal that counts m positions.</summary>
    private static bool IsAsIfGroupCrossing(Place p) => p.Item.IsAsIfElementary;

    /// <summary>The full-allocation place of a boundary operand (§2023:14.2.3 GR8): an occurs-depending wrapper unwrapped.</summary>
    private static Place FullAllocation(Place p) => p is OdoGroupPlace o ? o.Inner : p;

    /// <summary>The character width of a formal's TEXT crossing — the unit <see cref="CallArgumentNodes.BoundaryImage"/> measures it
    /// in: a bit / national group's as-if position count, else its record image width. ONE
    /// answer for the CALL callee's carrier window and the INVOKE argument / copy-out windows.
    /// <para>⛔ An ELEMENTARY <c>USAGE BIT</c> item crosses as its boolean POSITIONS too, exactly as a bit
    /// group does: <see cref="DataItemLayout.extension(DataItem).ImageWidth"/> is its OCCUPANCY (<c>ceil(n/8)</c> storage characters,
    /// <c>BitLayout.Characters</c>), so a <c>PIC 1(8) USAGE BIT</c> RETURNING item stated length 1 and the delivery fitted
    /// its eight-position result to one position: the caller read all zeros.</para></summary>
    internal static int BoundaryImageWidth(DataItem item) =>
        item.IsAsIfElementary ? item.AsIfPic!.Length
        : BitLayout.IsBitLeaf(item) ? item.Pic!.Length
        : item.ImageWidth;

    /// <summary>The character window of an ELEMENTARY string-carried formal — its carrier's width: the PICTURE's
    /// length for every character category, and for an image-stored NUMERIC formal its storage image
    /// (<see cref="DataItemLayout.extension(DataItem).ImageWidth"/>, the one width authority), which for a BINARY / PACKED formal is its BYTES,
    /// not its digit count (a promoted <c>USAGE BINARY-DOUBLE</c> formal is 8 positions, not 19). ONE
    /// answer for the CALL callee's resident carrier and the INVOKE argument / copy-out windows.</summary>
    internal static int ElementaryFormalWindow(DataItem formal) =>
        Math.Max(1, formal.StoreAsImage ? formal.ImageWidth : formal.Pic!.Length);

    /// <summary>GOBACK (ISO §2023:14.9.18): the statements before the RETURNING move into the header RETURNING item (GR2, the activation result), the move, then the RAISING
    /// staging, the main program's status and the return to THIS program's activation entry (<see cref="TerminationNodes.Goback"/>).</summary>
    public Lowered EmitGoback(BoundGoback g)
    {
        var (before, after) = TerminationNodes.Goback(ctx, dispatch, ec, num, g);
        ImmutableArray<EmitStmt> returning = g.ReturningMove is { } returningMove ? move.Emit(returningMove) : [];
        return Lowered.Transfer([.. before, .. returning, .. after]);
    }

    /// <summary>EXIT PROGRAM [RAISING …] (ISO §2023:14.9.14 Format 2; <see cref="TerminationNodes.ExitProgram"/>).</summary>
    public ImmutableArray<EmitStmt> EmitExitProgram(BoundExitProgram ep) => TerminationNodes.ExitProgram(ctx, dispatch, ec, debug, ep);

    /// <summary>EXIT METHOD [RAISING …], and a method's GOBACK (<see cref="TerminationNodes.MethodReturn"/>).</summary>
    public ImmutableArray<EmitStmt> EmitMethodReturn(BoundMethodReturn n) => TerminationNodes.MethodReturn(ctx, dispatch, ec, n);
}
