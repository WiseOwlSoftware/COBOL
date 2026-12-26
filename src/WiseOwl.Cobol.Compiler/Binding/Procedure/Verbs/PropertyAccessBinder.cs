// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;


/// <summary>The object-property references of a statement (ISO §2023:8.4.3.9.4 GR1-GR3), as the GET that runs before it and the SET that runs after it, and the identification
/// of the item an accessor or an invocation runs on.</summary>
internal sealed class PropertyAccessBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Drain THIS statement's pending object-property ops (registered by the ReferenceResolver
    /// fallback while the statement bound) into the §2023:8.4.3.9.4 GR1–GR3 desugar: classify each temp's store
    /// polarity over the BOUND statement (BoundStores — the emitter-verified taxonomy), then
    /// GR1 (pure sending) = prepend the get-invoke; GR2 (write-only receiving) = append the set-invoke, get
    /// NOT invoked; GR3 (read-modify-write) = both around ONE temp. SR3/SR4 (:7380/:7382 — the needed
    /// accessor must exist, on the instance or factory roster per the reference form) check HERE, against
    /// the classified need, both COBOL0843. The taxonomy is TOTAL — a non-nullable answer from an exhaustive
    /// visitor, so a new bound statement cannot compile without deciding each Place's polarity, and nothing here
    /// guesses whether a side-effecting accessor runs.
    /// <para>⛔ ONE OBJECT PER RECEIVING REFERENCE. A receiving property's identifier-3 is evaluated ONCE,
    /// into an identified-object temporary, with its Prelude, and both accessors invoke on that temporary — so the GET and
    /// the SET always reach the object identified (§2023:14.6.4; §2023:8.4.3.9.4 GR3), wherever the steps go.</para>
    /// <para>⛔ WHERE THE STEPS GO. A reference the statement's binder CLAIMED as one of its receivers
    /// (<see cref="ProcedureBindState.ClaimInterleavedReceiver"/>) gets a <see cref="ReceiverBracket"/> under a
    /// <see cref="BoundReceiverBrackets"/>, and the statement's emitter places it where the statement's rules identify and
    /// store that receiver (<c>ReceiverBracketEmitter</c>): identified as it is stored — the arithmetic statements
    /// (§2023:14.7.7 GR4b), the boolean COMPUTE among them, every MOVE built by <c>MoveBinder.BindMoveOf</c> (the written MOVE and the implicit moves of READ /
    /// RETURN … INTO, ACCEPT, UNSTRING and INITIALIZE; §2023:14.9.25.4 GR1), SET Format 1 (§2023:14.9.39.4 GR2) and the
    /// pointer formats 7 to 10 (GR12, GR14, GR16, GR20), a PERFORM VARYING
    /// induction variable (§2023:14.9.28.4 GR12) and the SEARCH VARYING item; or identified at the statement's start and SET
    /// with its store, before the statement's phrase bodies — STRING, UNSTRING and CALL (§2023:14.6.4 GR7, §2023:14.9.4.4 GR3a).
    /// Every other reference keeps the statement-level shape, the Prelude and GET before the statement and the SET after
    /// it, which is §2023:14.6.4 GR7's identification at the start for a statement with no phrase body that reads its own
    /// receiver: INSPECT (§2023:14.9.22.4 GR6), ACCEPT, INVOKE RETURNING (§2023:14.9.23.4 GR7a)), and SET Formats 5 and 15 (which state no
    /// per-receiver identification). <paramref name="core"/> is one implicit statement when the written one is several
    /// (<c>StatementBinder.ImplicitStatement</c>: INITIALIZE, FREE, VALIDATE).</para></summary>
    public BoundStatement OoWrapPropertyOps(BoundStatement core, int mark)
    {
        if (host.Window.TakePropertyOps(mark) is not { } taken) return core;
        // A refused statement stores and reads nothing, so it says of no property whether it was to be got or set.
        if (core is BoundRejected) return core;

        List<BoundStatement> pre = [], post = [];
        List<ReceiverBracket> brackets = [];
        foreach (var op in taken)
        {
            // TOTAL over every bound statement: §2023:8.4.3.9.3 SR5/SR6 admit a property wherever a
            // data item of its description may send or receive, so every statement that can carry one classifies it.
            var kind = BoundStores.StoreKindOf(core, op.Temp);
            // WriteInPart (§2023:14.9.43.4 GR7; §2023:8.4.3.3.4 GR5): the statement stores a PART of the item and keeps the rest, so
            // the get method supplies the kept portion where the class has one; a class WITH NO GET is not refused,
            // for the position is a receiving one (§2023:14.9.43.3 SR10) and SR3 speaks of a sending use only.
            using var atReference = ctx.Edition.At(op.Written);
            bool needGet = op.GetsBefore(kind);
            bool needSet = kind != StoreKind.None;
            string where = $"'{op.PropName}' OF '{op.ReceiverName}'";
            var tempPlace = ctx.Refs.Places.ResolveItem(op.Temp)!;

            // identifier-3's own evaluation first (§2023:8.4.3.1.4 GR1 a)–c) before d)), then the GET — once, whichever
            // accessors the polarity needs.
            List<BoundStatement> open = [.. op.Prelude], fetch = [], close = [];
            // ⛔ ONE OBJECT PER RECEIVING REFERENCE. Item identification evaluates "all of that
            // identifier's references" once (ISO §2023:14.6.4), and a property used as a receiving item has ONE temporary
            // (§2023:8.4.3.9.4 GR2/GR3), so its GET and its SET reach the object identifier-3 named when the statement identified
            // the receiver. Rendering identifier-3 again at the SET reached another object whenever the statement changed a
            // subscript in between (`UNSTRING Y DELIMITED BY "," INTO I NM OF AR(I)` stored into AR(2); the SET of
            // `ADD 1 TO I, BAL OF AR(I)` went to AR(2) with AR(1)'s value; a BY REFERENCE argument can replace an
            // unsubscripted identifier-3), so identifier-3 is evaluated into a temporary here, with the Prelude, and both
            // accessors invoke on that temporary. Where the steps go is the statement's: around ITS receiver for a statement
            // that claimed it, else before and after the whole statement.
            var receiver = op.Receiver;
            if (needSet && op.IdentifiedReceiver is { Item.Pic.ObjectRef: { } described } written)
            {
                var identified = ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForIdentifiedObject(described, op.ReceiverName))!;
                open.Add(new BoundSetObjectRef([identified], written, SourceIsNull: false, SourceIsSelf: false));
                receiver = identified;
            }
            if (needGet && PropertyGet(op, receiver) is { } get) fetch.AddRange(get);
            // D-PROP1 (docs/CONFORMANCE.md): with no get method the positions a part-store does not reach
            // are the temporary's INITIAL value at EVERY execution, never what the previous execution left in it (the
            // temporary is program storage, so a second pass of `STRING ... INTO NM OF D` stored "QBCDEF" for "Q     ").
            // It runs before the statement, never inside a bracket: a store to the temporary inside its own bracket
            // would be bracketed again (ReceiverBracketEmitter.Receive), and nothing reads the temporary in between.
            if (kind == StoreKind.WriteInPart && op.Get is null)
                pre.Add(new BoundMove(new BoundFigurative(tempPlace.Item is { Pic.Category: PicCategory.Numeric } ? 'Z' : 'S'),
                    [tempPlace]));
            // A temporary no GET fills has no count of its own (§2023:8.4.3.9.4 GR2): the statement stores into the whole table area.
            if (!needGet && OdoModel.ArrivingCount(op.Temp) is { } count && ctx.Refs.Places.ResolveItem(count) is { } countPlace)
                pre.Add(new BoundMove(new BoundNumericLiteral(RecordLayout.Occurrences(RecordTree.OdoTableBeneath(op.Temp)!).ToString(System.Globalization.CultureInfo.InvariantCulture)),
                    [countPlace]));
            if (needSet)
            {
                if (op.Set is null)
                    ctx.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                        $"the object-property reference {where} is a RECEIVING operand but the class has no "
                        + $"SET property method ({ctx.Edition.Edition.CiteRule("§2023:8.4.3.9.3 SR4", "§2023:8.4.3.9.3 SR4", y2002: "§2002:8.4.2.9.2 SR4", y2014: "§2014:8.4.2.9.2 SR4")} — WITH NO SET, or no accessor defined)");
                else
                    close.AddRange(IdentifiedSteps(host.MethodSearch.WithAccessorInvocation(op, new BoundInvoke(op.Form, op.ClassClrName, receiver, op.Set.ClrName, null,
                        [new BoundInvokeArg(op.Set.Binding!.Formals[0].Item, tempPlace, null, null, WriteBack: false)],
                        null, op.OwnerClrNameOf(op.Set), op.Set))));
            }
            if (op.Interleaved) brackets.Add(new ReceiverBracket(new PropertyReceiverKey(op.Temp), [.. open.Select(Operand)], [.. fetch.Select(Operand)], [.. close.Select(Operand)]));
            else
            {
                pre.AddRange(open);
                pre.AddRange(fetch);
                post.AddRange(close);
            }
        }
        if (pre.Count + post.Count + brackets.Count == 0) return core;
        // §2023:8.4.3.9.4 GR1/GR2: each accessor is invoked "as though" by an INVOKE, but it is written as an OPERAND of
        // the statement, so a condition it propagates resumes after THAT statement — the operand-activation mark
        // OperandEvaluationWindow.DrainPending gives a function reference (§2023:14.9.33.4 GR2a.2). Its checking
        // profile is EcNameSetBinder.EcWrap's sequence stamp, which reaches these steps (and the brackets' through
        // BoundReceiverBrackets).
        var evaluations = ctx.Data.Procedure.OperandEvaluations;
        evaluations.Advance(evaluations.Current.Plus(Evaluations(pre) + Evaluations(post) + brackets.Sum(b => Evaluations(b.Open) + Evaluations(b.Fetch) + Evaluations(b.Close))));
        BoundStatement inner = brackets.Count == 0 ? core : new BoundReceiverBrackets(core, brackets);
        return pre.Count + post.Count == 0
            ? inner
            : new BoundSequence([.. pre.Select(Operand), inner, .. post.Select(Operand)]);
        // An identification point is no operand EVALUATION (it activates nothing and raises nothing outside the statement's own checking scope:
        // OperandEvaluationWindow.OperandSteps), so it is neither stamped nor counted.
        static BoundStatement Operand(BoundStatement s) => s is BoundIdentify ? s : s with { OperandEvaluation = true };
        static int Evaluations(IEnumerable<BoundStatement> steps) => steps.Count(s => s is not BoundIdentify);
    }

    /// <summary>The §2023:8.4.3.9.4 GR1 GET of one SENDING property reference — "as though" an INVOKE of the GET
    /// property method RETURNING the reference's temp — or null after SR3's diagnostic when the class has no GET.
    /// ONE builder for both places a GET is placed: the statement-level wrap (<see cref="OoWrapPropertyOps"/>) and
    /// a per-evaluation window (<see cref="OoDrainPropertyGets"/>).</summary>
    private IReadOnlyList<BoundStatement>? PropertyGet(OoPendingPropertyOp op, Place? receiver)
    {
        if (op.Get is null)
        {
            ctx.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                $"the object-property reference '{op.PropName}' OF '{op.ReceiverName}' is a SENDING operand but the "
                + $"class has no GET property method ({ctx.Edition.Edition.CiteRule("§2023:8.4.3.9.3 SR3", "§2023:8.4.3.9.3 SR3", y2002: "§2002:8.4.2.9.2 SR3", y2014: "§2014:8.4.2.9.2 SR3")} — WITH NO GET, or no accessor defined)");
            return null;
        }
        return GetInvoke(op, op.Get, receiver);
    }

    private IReadOnlyList<BoundStatement> GetInvoke(OoPendingPropertyOp op, OoMethodSymbol get, Place? receiver) =>
        IdentifiedSteps(host.MethodSearch.WithAccessorInvocation(op, new BoundInvoke(op.Form, op.ClassClrName, receiver, get.ClrName, ctx.Refs.Places.ResolveItem(op.Temp)!, null, get.Binding!.Returning, op.OwnerClrNameOf(get), get)));

    /// <summary>⛔ AN INVOKE'S ITEM IDENTIFICATION, ONCE, AT THE BEGINNING (ISO §2023:14.9.23.4 GR7 a: "Arithmetic-expression-1,
    /// boolean-expression-1, identifier-1, identifier-2, identifier-3, and identifier-5 are evaluated and item
    /// identification is done for identifier-4 at the beginning of the execution of the INVOKE statement"; §2023:14.6.4 GR7): the receiver, every
    /// identifier argument and the RETURNING identifier are identified through <paramref name="identification"/> in SOURCE order — the one
    /// identification point of the statement (<see cref="BoundIdentify"/>, shared with CALL, INSPECT, STRING and UNSTRING), so a method that changes the
    /// subscript of identifier-4 through a BY REFERENCE argument (<c>INVOKE O "M" USING I RETURNING T(I)</c>) still delivers into the occurrence the
    /// statement identified.</summary>
    private static BoundInvoke Identify(OperandIdentification identification, BoundInvoke inv)
    {
        var receiver = identification.IdentifyOptional(inv.Receiver);
        var args = inv.Args?.Select(a => a.Source is { } src
            ? a with { Source = a.WriteBack ? identification.IdentifyShared(src) : identification.Identify(src) } : a).ToList();
        var returning = identification.IdentifyResult(inv.Returning);
        return inv with { Receiver = receiver, Args = args, Returning = returning };
    }

    /// <summary>The universal-receiver INVOKE's item identification: the same GR7 a) rule through the same point.</summary>
    private static BoundInvokeUniversal Identify(OperandIdentification identification, BoundInvokeUniversal u)
    {
        var receiver = identification.Identify(u.Receiver);
        var methodSource = identification.IdentifyOptional(u.MethodSource);
        var args = u.Args.Select(a => a.Source is { } src ? a with { Source = identification.Identify(src) } : a).ToList();
        var returning = identification.IdentifyOptional(u.Returning);
        return u with { Receiver = receiver, MethodSource = methodSource, Args = args, Returning = returning };
    }

    /// <summary>The INVOKE identified, its step queued as a pre-op of the statement being bound (<c>OperandIdentification.Queue</c>).</summary>
    internal BoundInvoke Identified(BoundInvoke inv)
    {
        var identification = new OperandIdentification(ctx.Data);
        var identified = Identify(identification, inv);
        identification.Queue();
        return identified;
    }

    /// <summary>The universal INVOKE identified, its step queued as a pre-op of the statement being bound.</summary>
    internal BoundInvokeUniversal Identified(BoundInvokeUniversal u)
    {
        var identification = new OperandIdentification(ctx.Data);
        var identified = Identify(identification, u);
        identification.Queue();
        return identified;
    }

    /// <summary>An accessor's invocation with its identification step ahead of it, for the places that put an invocation where its own evaluation runs
    /// (the GET before or within a per-evaluation window, the SET after the statement, §2023:8.4.3.9.4 GR1/GR2) rather than at the head of the statement.</summary>
    private IReadOnlyList<BoundStatement> IdentifiedSteps(BoundInvoke inv)
    {
        var identification = new OperandIdentification(ctx.Data);
        var identified = Identify(identification, inv);
        return identification.Step() is { } step ? [step, identified] : [identified];
    }

    /// <summary>Drain the property references registered since <paramref name="mark"/> for a PER-EVALUATION
    /// window (<c>OperandEvaluationWindow.AttachPerEvaluation</c> — a PERFORM UNTIL / VARYING condition, a SEARCH WHEN, an
    /// EVALUATE object, a non-first AND, OR or XOR operand, a VARYING BY / AFTER FROM operand) and return their GETs.
    /// ISO §2023:8.8.4.13 GR2: "Values are established for arithmetic expressions and functions if and when the
    /// conditions containing them are evaluated" — an object-property reference is an inline activation of its
    /// GET method, so it is fetched at EACH evaluation, and not at all when a short-circuit (§2023:8.8.4.13 GR1) never
    /// reaches it (it is not hoisted once for the whole statement). Every reference a window
    /// drains is SENDING — neither a condition nor an arithmetic expression has a receiving operand — so no
    /// store-polarity classification is needed and GR2's SET never arises here.</summary>
    internal List<BoundStatement> OoDrainPropertyGets(int mark)
    {
        if (host.Window.TakePropertyOps(mark) is not { } taken) return [];
        var gets = new List<BoundStatement>(taken.Count);
        foreach (var op in taken)
        {
            gets.AddRange(op.Prelude);   // identifier-3's evaluation precedes its accessor (see OoPendingPropertyOp)
            if (PropertyGet(op, op.Receiver) is { } get) gets.AddRange(get);
        }
        return gets;
    }

    /// <summary>The GETs <see cref="OoDrainPropertyGets"/> built for references a window has ALREADY drained — nothing
    /// removed and nothing reported (the drain reported SR3 for them). A SEARCH whose WHEN phrase names the occurrence
    /// of an enclosing dynamic-capacity table through an object property needs the property fetched ahead of the scan
    /// bound that reads it, while the WHEN condition keeps its own per-evaluation fetch (§2023:14.9.37.4 GR1; §2023:8.4.3.9.4 GR1).</summary>
    internal List<BoundStatement> OoReplayPropertyGets(IEnumerable<OoPendingPropertyOp> ops)
    {
        List<BoundStatement> gets = [];
        foreach (var op in ops)
        {
            gets.AddRange(op.Prelude);
            if (op.Get is { } get) gets.AddRange(GetInvoke(op, get, op.Receiver));
        }
        return gets;
    }
}
