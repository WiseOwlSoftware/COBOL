// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using CobolNames = WiseOwl.Cobol.Runtime.CobolNames;   // the namespace holds a CobolClass too, which would hide the compiler's own CobolClass enum
using CobolPassMode = WiseOwl.Cobol.Runtime.CobolPassMode;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>
/// The OO binder (P7 Step 10s — the OO half converts LAST, behind the OO goldens + method-scope tests):
/// INVOKE §2023:14.9.23 in every form (class/NEW · instance/interface · SELF/SUPER §2023:8.4.3.8 · factory §2023:11.4 ·
/// the D10 UNIVERSAL dynamic path with conformance descriptors) with the D6 USING/RETURNING marshaling
/// (§2023:14.8.2/§2023:14.8.3 conformance), SET Format 5 object-reference assignment (§2023:14.9.39, D-U7), the
/// §2023:8.4.3.9.4 GR1–GR3 object-property desugar (<see cref="OoWrapPropertyOps"/> — invoked between the UDF
/// wrap and the EC wrap at the host BindStatement exit), and the D8 method-context returns
/// (GOBACK/EXIT METHOD → <c>BoundMethodReturn</c>). The ride-along bound records moved to
/// <c>Binding/Bound/BoundOo.cs</c> (records-only, the established rule). The OO HOST state
/// (OoClasses/OoCurrentClass/OoInFactory — set by the emitter's OO bind half) stays on
/// <see cref="StatementBinder"/> (set by <c>Oo/OoDriver</c> since P9 Step 4), read here via host edges that flip
/// at 10t; BindMethodRoster (the class-roster entry-point twin of Bind()) stays on the host with the
/// procedure table until the 10t ProcedureTableBuilder hoist.
/// </summary>
internal sealed partial class OoBinder(BinderContext ctx, StatementBinder host)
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
                pre.Add(new BoundMove(new BoundNumericLiteral(RecordLayout.Occurrences(DataItem.OdoTableBeneath(op.Temp)!).ToString(System.Globalization.CultureInfo.InvariantCulture)),
                    [countPlace]));
            if (needSet)
            {
                if (op.Set is null)
                    ctx.Edition.Error(DiagnosticCatalog.ObjectPropertyReferenceRule,
                        $"the object-property reference {where} is a RECEIVING operand but the class has no "
                        + $"SET property method ({ctx.Edition.Edition.CiteRule("§2023:8.4.3.9.3 SR4", "§2023:8.4.3.9.3 SR4", y2002: "§2002:8.4.2.9.2 SR4", y2014: "§2014:8.4.2.9.2 SR4")} — WITH NO SET, or no accessor defined)");
                else
                    close.AddRange(IdentifiedSteps(WithAccessorInvocation(op, new BoundInvoke(op.Form, op.ClassClrName, receiver, op.Set.ClrName, null,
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
        IdentifiedSteps(WithAccessorInvocation(op, new BoundInvoke(op.Form, op.ClassClrName, receiver, get.ClrName, ctx.Refs.Places.ResolveItem(op.Temp)!, null, get.Binding!.Returning, op.OwnerClrNameOf(get), get)));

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
    private BoundInvoke Identified(BoundInvoke inv)
    {
        var identification = new OperandIdentification(ctx.Data);
        var identified = Identify(identification, inv);
        identification.Queue();
        return identified;
    }

    /// <summary>The universal INVOKE identified, its step queued as a pre-op of the statement being bound.</summary>
    private BoundInvokeUniversal Identified(BoundInvokeUniversal u)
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


    // ── INVOKE (ISO §2023:14.9.23; deep-dive D5) ─────────────────────────────────────────────────────────────────

    /// <summary>Bind one INVOKE: resolve the receiver (identifier-1 first, class-name-1 second — a data-name
    /// shadows a class-name at reference resolution), the LITERAL method name, and the call form against the
    /// pass-1 symbol table. Part-2 spine scope: <c>Class "NEW" RETURNING obj</c> and the no-arg instance call
    /// are LIVE; SELF/SUPER (slice 3b), factory calls (§2023:11.4 slice), USING/RETURNING marshaling (slice 2),
    /// universal/dynamic dispatch (D10 wave) stage loud.</summary>
    public BoundStatement OoBindInvoke(Core.InvokeStatementContext inv)
    {
        // The INVOKE statement's own reading of the ONE invocation site (see OoBinder.InlineInvocation.cs):
        // its USING arguments and its written RETURNING identifier. §2023:8.4.3.4.4 GR1 defines the inline form
        // as the equivalent INVOKE, so both syntaxes reach this same resolution and the same §2023:14.8 checks.
        ctx.Refs.Subscripts.ReadList(inv.invokeUsing);   // a '(' no table owns begins the next argument
        var site = InvocationSite.OfInvokeStatement(inv);
        // §2023:14.9.23.3 SR9 — "Identifier-3 shall be an address-identifier or shall reference a data item defined in the
        // file, working-storage, local-storage, or linkage section": BY REFERENCE NULL is neither, refused by THAT rule
        // (it drew the §2023:8.9 reserved-word diagnostic through `dataReference`) — CallBinder's SR3 arm is the twin.
        // BY CONTENT / BY VALUE NULL are the §2023:8.4.3.10.3 SR1a method-invocation argument.
        // Every other identifier-3 BY REFERENCE is a RECEIVING operand (§2023:14.9.23.3 SR20: "If identifier-3 does not
        // reference an address-identifier, identifier-3 is a receiving operand"), so SELF, SUPER or an object-view written
        // there is refused by its own §2023:8.4.3 rule at the receiving chokepoint.
        foreach (var a in inv.invokeUsing()?.invokeArgument() ?? [])
        {
            if (a.predefinedNull() is not null)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeOperandSection,
                    $"INVOKE USING BY REFERENCE NULL: {EditionInfo.Designated(StorageSectionRule.InvokeUsing(ctx.Edition.Edition).Clause)} — identifier-3 \"shall be an address-identifier "
                    + $"or shall reference {StorageSectionRule.InvokeUsing(ctx.Edition.Edition).Sections}\", and the predefined NULL ({ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.7", "§2023:8.4.3.7", y2014: "§2014:8.4.2.7")} / {ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.10", "§2023:8.4.3.10", y2014: "§2014:8.4.2.10")}) is neither; pass it BY CONTENT or BY VALUE");
            if (a.receivingIdentifier() is { } byRef && byRef.dataReference() is null)
            {
                _ = host.Expr.ResolveReceiving(byRef);
                return BoundRejected.Reported(ctx.Edition);
            }
        }
        // identifier-4 receives the result: an identifier format that is never a receiving operand (an object-view,
        // SELF, SUPER, NULL) is refused by its own rule at the receiving chokepoint, and the
        // statement with it, before any receiver or method is resolved.
        if (inv.invokeReturning()?.receivingIdentifier() is { } returning && returning.dataReference() is null)
        {
            _ = host.Expr.ResolveReceiving(returning);
            return BoundRejected.Reported(ctx.Edition);
        }
        // INVOKE (§2023:14.9.23, OO) is a COBOL-2002 introduction; the edition gate fires on RECOGNITION in the
        // VersionConformancePass parse arm (VisitInvokeStatement), never on the BoundInvoke node this method
        // builds. Keying on the node would be wrong BOTH ways: an INVOKE whose target
        // resolves to neither a data item nor a class returns COBOL0823 before any node exists (so a
        // below-2002 INVOKE named no edition at all), and BoundInvoke is equally the bound form of a synthesized
        // property get/set and of NEW / SELF-NEW, none of which is "the INVOKE statement".
        var target = inv.invokeTarget().objectReference();
        using var atReceiver = ctx.Edition.At(target);
        // identifier-1 written as a function-identifier or an inline invocation: bound ONCE, here, to
        // the temporary item it references, which then IS the receiver — a typed one through the instance path, a
        // universal one through the dynamic path, exactly as a data-name receiver of the same description.
        Place? computedReceiver = null;
        if (OoBindComputedObjectReference(target) is { } computed
            && (computedReceiver = OoObjectReferenceTemporary(computed, target, DiagnosticCatalog.InvokeReceiverNotObjectReference.Code,
                "identifier-1 shall be an object reference (ISO §2023:14.9.23.3 SR1)")) is null)
            return BoundRejected.Reported(ctx.Edition);
        // The plain term — null for an inline invocation or an object-view, both of which are computed above.
        var atom = target.objectReferenceAtom()?.objectReferenceTerm();

        // The method selector: an alphanumeric/national literal binds statically (§2023:14.9.23.3 SR2);
        // identifier-2 (a method name held in a data item) is legal ONLY through a UNIVERSAL receiver
        // (§2023:14.9.23.3 SR7) — the D10 dynamic path. A constant-name is literal-1, never
        // identifier-2: it "may be used anywhere that a format specifies a literal" (§2023:13.10.3 SR2), so it is asked of
        // the ONE literal-alias resolution BEFORE the identifier-2 arm (`INVOKE C K` must not draw SR3's
        // COBOL0866 as though K were a data item).
        var identifier2 = inv.invokeMethodName().sendingIdentifier();
        var methodRef = identifier2?.dataReference();
        var methodAlias = methodRef is null ? null : host.Expr.LiteralAliasOf(methodRef);
        if (methodAlias is null && identifier2 is not null)
        {
            // §2023:14.9.23.3 SR3: "If object-class-name-1 is specified, literal-1 shall be specified" — asked BEFORE the
            // receiver resolves as identifier-1, because a class-name is not a data item and resolving it as one
            // drew the resolver's false "is not defined". A data-name shadows a class-name, so the
            // class-name reading is taken only for a name that is not a data item (the OoBindByReceiver partition).
            // A parameter-name declared CLASS is an object-class-name in every expansion (§2023:11.3.4 GR6), so SR3 holds for
            // it in the definition bound as itself too.
            if (computedReceiver is null && atom?.dataReference() is { } cref && ctx.Refs.NamedItem(cref) is null
                && host.OoClasses?.Names.Lookup(cref, cref, OoNameWant.Class) is { Class: not null } or { IsFormal: true })
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE {WrittenSource.Of(cref)} {WrittenSource.Of(identifier2)}: when {ClassOperand} is specified, literal-1 "
                    + $"shall be specified (ISO {InvokeSyntaxRule("SR3")}) — identifier-2 may be specified only when identifier-1 "
                    + "is a universal object reference (SR7)");
            // a reference that did not resolve is the resolver's diagnostic, never SR7's.
            Place? urecv = computedReceiver;
            if (urecv is null && atom?.dataReference() is { } uref
                && (urecv = host.Expr.ResolveSending(uref).PlaceOrReported(ctx.Edition)) is null)
                return BoundRejected.Reported(ctx.Edition);
            if (urecv?.Item.Pic is not { Category: PicCategory.ObjectReference, ObjectRef.IsUniversal: true })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE: identifier-2 (a method name held in a data item) is permitted only when "
                    + "identifier-1 is a UNIVERSAL object reference (ISO §2023:14.9.23.3 SR7)");
            }
            // The resolver reported (or, for a deferred shape, PlaceOrReported reported) why it did not resolve —
            // a second "not resolvable to storage" error on top named no rule.
            // identifier-2 may reference a temporary item: a function's or a method's result that holds the name.
            var temporary = host.SendingId.Temporary(identifier2, "INVOKE");
            if (temporary is BoundOperandError || temporary is null && methodRef is null) return BoundRejected.Reported(ctx.Edition);
            string? computedName = null;
            Place? msrc = null;
            if (temporary is not null) (computedName, msrc) = host.SendingId.NameOf(temporary, "invokename");
            else if ((msrc = host.Expr.ResolveSending(methodRef!).PlaceOrReported(ctx.Edition)) is null)
                return BoundRejected.Reported(ctx.Edition);
            // §2023:14.9.23.3 SR8: "Identifier-2 shall reference an alphanumeric or national data item" — a CATEGORY
            // rule (§2023:8.5.2.1), asked of the ONE category screen: an alphanumeric group is "class and
            // category alphanumeric" and a national group national, while alphabetic, the two edited categories,
            // a bit group, a strongly-typed group and a variable-length group (§2023:8.5.1.12.1 "not equivalent to an
            // alphanumeric data item") are none of them; a reference-modified view takes §2023:8.4.3.3.4 GR6's category.
            // The run-time selector (CobolObject.NormalizeMethodName) takes the item's character value whichever of
            // the two classes it is.
            if (computedName is null && (msrc is null || !ItemCategory.IsAlphanumericOrNational(msrc, ctx.Edition.Edition)))
            {
                using var atName = ctx.Edition.At(identifier2);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE: identifier-2 ('{WrittenSource.Of(identifier2)}') shall reference an alphanumeric or national data "
                    + "item (ISO §2023:14.9.23.3 SR8)");
            }
            return OoBindUniversalInvoke(site, urecv!, methodLiteral: computedName, methodSource: msrc);
        }
        string? methodName = methodAlias is { } alias ? OoMethodNameOf(alias) : OoMethodNameOf(inv.invokeMethodName().literal());
        if (methodName is null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
                "INVOKE: literal-1 (the method name) shall be of class alphanumeric or national "
                + $"(ISO {InvokeSyntaxRule("SR2")})");
        }
        if (methodName.Length == 0)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
                $"INVOKE: literal-1 shall not be a zero-length literal ("
                // COBOL-2002's SR2 does not say it: the literal's own rule forbids a zero-length literal there.
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.3.1.2.1.2 SR1", "§2023:14.9.23.3 SR2", y2014: "§2014:14.9.22.2 SR2") + ")");
        }

        // ⛔ THE RECEIVER DISPATCH IS SHARED WITH THE INLINE FORM: §2023:8.4.3.4.4 GR1 says an
        // inline method invocation IS one of the four INVOKE statements it lists, so `O :: "M"` and
        // `INVOKE O "M"` shall not be able to resolve a receiver, a roster or a method differently.
        return computedReceiver is { } temp
            ? OoBindInstanceInvoke(site, temp, methodName, WrittenSource.Of(target))
            : OoBindByReceiver(site, atom!, methodName);
    }

    /// <summary>⛔ AN OBJECT-REFERENCE OPERAND WRITTEN AS A COMPUTED IDENTIFIER — an inline
    /// method invocation (§2023:8.4.3.1.2 Format 4) or a function-identifier (Format 1, including the keyword-omitted
    /// spelling §2023:8.4.3.2.3 SR2 parses as a data reference) — bound ONCE to the expression that reads the temporary item
    /// it references (§2023:8.4.3.4.4 GR1; §2023:8.4.3.2.1). Null when the operand is a data-name, a class-name or a predefined
    /// object reference, which the position's own arms take. Every object-reference position asks it: the INVOKE
    /// receiver, RAISE's identifier-1 and SET Format 5's sender, so no position can admit a format another
    /// refuses.</summary>
    internal BoundExpr? OoBindComputedObjectReference(Core.ObjectReferenceContext operand) =>
        operand.inlineMethodInvocation() is { } imi ? OoBindInlineInvocation(imi)
        : OoBindComputedAtom(operand.objectReferenceAtom());

    /// <summary>The object-view and function-identifier half of <see cref="OoBindComputedObjectReference"/>, for the
    /// receiver an inline invocation applies its first <c>::</c> segment to (§2023:8.4.3.1.3 SR1 — identifier-1 is any
    /// identifier). An object-view (§2023:8.4.3.1.2 Format 5) is an atom because §2023:8.4.3.1.4 GR1c applies it before the
    /// invocation operator (e): it is computed like a function-identifier, to the temporary it references.</summary>
    private BoundExpr? OoBindComputedAtom(Core.ObjectReferenceAtomContext atom) =>
        atom.objectView() is { } ov ? OoBindObjectView(ov) : OoBindComputedTerm(atom.objectReferenceTerm());

    /// <summary>A function-identifier term (Format 1, including the keyword-omitted spelling §2023:8.4.3.2.3 SR2 parses as a
    /// data reference), bound to its result; null for a data-name, a class-name or a predefined object reference.</summary>
    private BoundExpr? OoBindComputedTerm(Core.ObjectReferenceTermContext term) =>
        term.functionCall() is { } fc ? host.Intrinsic.BindIntrinsic(fc)
        : term.dataReference() is { } dref ? host.Intrinsic.KeywordOmittedFunction(dref)
        : null;

    /// <summary>The temporary item a computed object-reference operand references, when that item is an object
    /// reference; otherwise null, with the position's own rule reported against the identifier AS WRITTEN — never
    /// against the compiler's temporary, whose name the program never wrote. An intrinsic function has no item and
    /// never an object result (§15), so it is refused by the same rule. A bound error was already reported by the
    /// identifier's own binder.</summary>
    internal Place? OoObjectReferenceTemporary(BoundExpr bound, Antlr4.Runtime.ParserRuleContext written,
                                               string code, string rule)
    {
        using var atReference = ctx.Edition.At(written);
        if (bound is BoundExprError) return null;
        if (IntrinsicBinder.TemporaryItemOf(bound) is { Item.Pic.Category: PicCategory.ObjectReference } temp)
            return temp;
        ctx.Edition.Error(code, $"'{WrittenSource.Of(written)}': {rule}");
        return null;
    }

    /// <summary>Resolve an invocation's RECEIVER and dispatch to the roster it selects — the shared tail of
    /// the INVOKE statement (§2023:14.9.23.2 <c>{identifier-1 | class-name-1}</c>) and of the §2023:8.4.3.4.2 inline
    /// form's <c>{object-class-name-1 | identifier-1}</c>, which are the SAME operand: §2023:8.4.3.4.4 GR1 defines
    /// the inline form as one of the INVOKE statements it writes out, and §2023:8.4.3.4.3 SR3 requires that INVOKE
    /// to be valid by §2023:14.9.23's own syntax rules. One activation mechanism, never a second.</summary>
    private BoundStatement OoBindByReceiver(InvocationSite site, Core.ObjectReferenceTermContext target,
                                            string methodName)
    {
        // The written method name is FORMED once, here, where both invocation spellings meet: leading and trailing
        // spaces are not part of an externalized name (DOC-A.1-68; the one rule, WiseOwl.Cobol.Runtime.ExternalizedNames),
        // so `INVOKE O " GET "` names the method `METHOD-ID. GET` names, by the typed and the universal path alike.
        methodName = WiseOwl.Cobol.Runtime.ExternalizedNames.Form(methodName);
        // `object-class-name-1 OF SUPER` is a word chain (`name OF SUPER`) that the resolver reads as the qualified SUPER
        // exactly when the name is a class-name (otherwise it is the property of SUPER, an ordinary
        // receiver resolved below); a bare SELF or SUPER is the `selfAndSuper` term.
        Core.CobolWordContext? superQualifier = target.dataReference() is { } qref ? ctx.Refs.ObjectProperties.QualifiedSuperClass(qref) : null;
        if (target.selfAndSuper() is not null || superQualifier is not null)
        {
            // Slice 3b — §2023:8.4.3.8: SELF/SUPER are the predefined object references of the CURRENT method's
            // object; legal only within a method body.
            bool isSuper = superQualifier is not null || target.selfAndSuper()!.SUPER() is not null;
            // The word's own token: the bare SELF / SUPER term, or the SUPER that ends `object-class-name-1 OF SUPER`.
            var word = target.selfAndSuper()?.Start ?? target.dataReference()!.dataReferenceSuffix()[0].propertyObject().SUPER().Symbol;
            if (OoPredefinedSearchRoot(isSuper, word, superQualifier, "INVOKE") is not { } root)
                return BoundRejected.Reported(ctx.Edition);
            var (cur, searchRoot) = root;
            string predefined = superQualifier is not null ? $"{WrittenSource.Of(superQualifier)} OF SUPER" : isSuper ? "SUPER" : "SELF";
            // SUPER over a formal superclass: the search starts in the actual (§2023:8.4.3.8.4 GR3).
            if (searchRoot is null) return OoBindDeferredInvoke(site, $"INVOKE {predefined} \"{methodName}\"");
            // Roster selection by CONTEXT (§2023:14.9.23.3 SR4f/g/h/i): a factory method's SELF/SUPER resolve
            // over the FACTORY interface; an instance method's over the instance interface.
            var search = new MethodSearch(searchRoot, null, host.OoInFactory, cur);
            var sm = MethodRoster.Of(searchRoot, host.OoInFactory).Find(new ExternalizedMethodName(methodName));
            // Not in the definition bound as itself, nor in a written superclass: the method may be the formal
            // superclass's, which each expansion's actual decides (§2023:9.3.9, §2023:9.3.8.2.4).
            if (sm is null && cur.FormalBaseName is not null)
                return OoBindDeferredInvoke(site, $"INVOKE {predefined} \"{methodName}\"");
            if (sm is null && ctx.Edition.NoteCauseReportedAtEntry(searchRoot)) return BoundRejected.Reported(ctx.Edition);
            // SR4 h) and i) name every inherited class, and object-class-name-1 only limits the search (§2023:8.4.3.8.4 GR4).
            if (sm is null && isSuper && MethodRoster.InSuperclassOf(cur, host.OoInFactory, new ExternalizedMethodName(methodName)) is { } other)
            {
                sm = other.Method;
                search = search with { Class = other.Class, NotLocated = WarnMethodOfAnotherSuperclass($"INVOKE {predefined} \"{methodName}\"", searchRoot, other.Class) };
            }
            if (sm is null && isSuper && ctx.Edition.NoteCauseReportedAtEntry(cur.Superclasses)) return BoundRejected.Reported(ctx.Edition);
            if (sm is null)
            {
                // §2023:14.9.23.3 SR4 f)–i): SELF or SUPER × a factory or an instance method — the same two facts the
                // roster selection above used, so the printed rule is derived, never chosen per arm.
                (string letter, string whose) = (isSuper, host.OoInFactory) switch
                {
                    (false, true) => ("SR4f", "factory interface of the class containing the INVOKE statement"),
                    (false, false) => ("SR4g", "instance interface of the class containing the INVOKE statement"),
                    (true, true) => ("SR4h", "factory interface of a class inherited by the class containing the INVOKE statement"),
                    (true, false) => ("SR4i", "instance interface of a class inherited by the class containing the INVOKE statement"),
                };
                string selfRule = $"{InvokeSyntaxRule(letter)} — literal-1 shall be the name of a method contained in the {whose}";
                if (host.OoInFactory && IsStandardNew(methodName))
                    return NewWithoutBase($"INVOKE {predefined} \"{methodName}\"", searchRoot,
                        selfRule);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                    $"INVOKE {predefined} \"{methodName}\": class '{searchRoot.DisplayName}' (and "
                    + $"its inheritance chain) does not define a{(host.OoInFactory ? " factory" : "n instance")} "
                    + "method named '" + methodName + $"' ({EditionInfo.Designated(selfRule)})");
            }
            // An unqualified SUPER is GR3's search on the runtime class, a qualified one GR4's on object-class-name-1 (§2023:8.4.3.8.4).
            var selfForm = !isSuper ? InvokeForm.Self : superQualifier is null ? InvokeForm.Super : InvokeForm.SuperOf;
            // §2023:14.8.3.3 rule 2 b) 2.: a method invoked with SELF or SUPER is invoked through ACTIVE-CLASS — the
            // description every invocation-dependent conformance rule reads (OoConformance.InvokedThroughActiveClass).
            var selfView = cur.ActiveClass(factory: false);
            // A method of the standard class BASE through SELF/SUPER runs on the current object, whose class is the containing class
            // or a subclass of it: exactly the §2023:13.18.60.2 ACTIVE-CLASS description, and exactly what §2023:16.2's `active-class`
            // returning items mean. So New in a factory method creates the ACTIVE class (§2023:16.2.1.2 GR1 through the polymorphic factory,
            // SR4 f); SUPER restricts the SEARCH (§2023:8.4.3.8.4 GR3), and the method found is still BASE's, running on the same object.
            return OoBindSearchedInvoke(site, sm, search, selfForm, null, selfView);
        }
        // The predefined NULL, the one term left (a function-identifier was bound as a computed receiver): the INVOKE
        // statement's alone, because the inline form refuses it before it gets here (§2023:8.4.3.4.3 SR2).
        if (target.dataReference() is not { } dref)
        {
            System.Diagnostics.Debug.Assert(target.predefinedNull() is not null && !site.ReturningImplicit,
                "a receiver term other than NULL, or an inline NULL receiver, reached the NULL arm");
            return OoBindNullInvoke(site);
        }

        // identifier-1 vs class-name-1 (§2023:14.9.23.2): resolve as a data item first (a data-name shadows);
        // an unresolved SIMPLE name is then a class-name candidate in the pass-1 table — a LEGAL alternative,
        // so this is a Probe; the else-tail below reports when NEITHER reading holds (R30).
        // ⛔ Probe to DISCRIMINATE, RESOLVE to commit: a probe is unscreened, so its Place must
        // never enter the bound tree — the receiver's subscripts would bypass every position screen.
        if (ctx.Refs.NamedItem(dref) is not null)
            // Discriminated as identifier-1: the committed answer decides, never the class-name reading.
            return host.Expr.ResolveSending(dref) is var ra && ra.Place is { } receiver
                ? OoBindInstanceInvoke(site, receiver, methodName) : ra.Refusal(ctx.Edition);
        // The class-name-1 alternative is scoped by §2023:8.4.6.4 to the names this SOURCE ELEMENT may reference,
        // so the partition asks the ONE funnel (not `OoClasses.Find`, which asks the whole group).
        var named = host.OoClasses?.Names.Lookup(dref, dref, OoNameWant.Class) ?? default;
        if (named.Class is { } cls)
            return OoBindClassInvoke(site, cls, methodName);
        // A parameter-name declared CLASS, as class-name-1 (§2023:11.3.4 GR6): the factory interface SR3 searches is the
        // actual's, so the method is selected in each expansion (§2023:9.3.8.2.4).
        if (named.IsFormal)
            return OoBindDeferredInvoke(site, $"INVOKE {WrittenSource.Of(dref)} \"{methodName}\"");
        // A parameterized class the REPOSITORY lists without EXPANDS is a class name this element may not reference outside
        // the REPOSITORY paragraph: say THAT ground, as the USAGE (COBOL0813) and USE (COBOL0859) arms do.
        if (dref.cobolWord() is { } classWord && host.OoClasses?.Names.ParameterizedGround(ctx.Edition.Edition, dref, classWord.GetText(),
                WrittenSource.Of(dref), ruleCitation: null) is { } ground)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid, $"INVOKE: {ground}");
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNameInvalid,
            $"INVOKE: '{WrittenSource.Of(dref)}' is neither a resolvable data item nor a class this source element "
            + "may reference (" + EditionInfo.Designated(ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.1", "§2023:14.9.23.2", y2014: "§2014:14.9.22.1")) + " — identifier-1 or class-name-1; "
            + ctx.Edition.Edition.CiteFrom2002("§2002:8.4.5.3", "§2023:8.4.6.4", y2014: "§2014:8.4.5.3") + ")");
    }

    /// <summary>⛔ INVOKE NULL — LEGAL source with one run-time meaning. §2023:14.9.23.3 SR1 asks only that
    /// identifier-1 be an object reference, and §2023:8.4.3.7.3 SR2 describes NULL as "class object and category object
    /// reference, and is not a universal object reference". So:
    /// <list type="bullet">
    /// <item>literal-1 is the method selector (identifier-2 was refused by SR7 before this, OoBindInvoke), and SR4's
    /// conditions a)–i) each name a description NULL does not have — an object-class-name, ACTIVE-CLASS, an
    /// interface-name, SELF, SUPER — so they constrain no method name;</item>
    /// <item>SR6 is the universal receiver's, so BY CONTENT and BY VALUE stay legal; SR5 and SR18 compare an argument
    /// with "the corresponding formal parameter", and no method — so no formal — exists;</item>
    /// <item>every syntax rule that reads only the operand still holds and is asked here: SR9 and SR10 of an explicit
    /// BY REFERENCE identifier-3 (a keyword-less identifier is BY REFERENCE only when it meets them, §2023:14.9.23.4 GR6a),
    /// SR11 of identifier-4, SR12 of either, SR13 of identifier-3, -4 and -5, SR15 and SR16 of a BY VALUE operand,
    /// SR17 of literal-2 (<see cref="OoScreenNullReceiverArgument"/>, <see cref="OoScreenReturning"/>).</item>
    /// </list>
    /// §2023:14.9.23.4 GR5 is the statement's meaning: "If identifier-1 is null, the EC-OO-NULL exception condition is set to
    /// exist and execution of the INVOKE statement is terminated". GR7 a) evaluates arithmetic-expression-1,
    /// boolean-expression-1 and identifier-1, -2, -3 and -5 together "at the beginning of the execution of the INVOKE
    /// statement", and only then "If an exception condition exists, no method is invoked". So the activations an
    /// argument carries (an inline invocation, a user-defined function, an object view) are hoisted by the argument
    /// binding ahead of the statement exactly as on the typed path, and they RUN before the raise; what the exception withholds
    /// (GR7 a)) is only the values that would be made available to a method. The node is therefore the raise alone
    /// (<see cref="BoundInvokeNull"/>): it passes nothing and delivers nothing, and the argument evaluations precede it
    /// (pinned by conformance case pb1136_invoke_null_receiver, line EVALUATED).</summary>
    private BoundStatement OoBindNullInvoke(InvocationSite site)
    {
        foreach (var a in site.Args)
            if (!OoScreenNullReceiverArgument(a))
                return BoundRejected.Reported(ctx.Edition);
        if (site.ReturningRef is { } retRef && OoResolveReturning(retRef, methodName: null) is null)
            return BoundRejected.Reported(ctx.Edition);
        return new BoundInvokeNull();
    }

    /// <summary>The §2023:14.9.23.3 syntax rules over ONE argument of an INVOKE that has no method to read (identifier-1 is
    /// NULL, <see cref="OoBindNullInvoke"/>): every rule the operand alone decides, in the order and by the reductions
    /// the typed lane uses (<see cref="OoBindInvocationArg"/>, which asks the same predicates), with the passing mode
    /// a keyword-less operand takes from §2023:14.9.23.4 GR6a and SR14 — BY REFERENCE when it meets SR9 and SR10, else BY
    /// CONTENT. False having reported.</summary>
    private bool OoScreenNullReceiverArgument(InvocationArg arg)
    {
        const string subject = "INVOKE NULL USING argument";
        if (arg.Omitted) return true;   // SR18 asks a formal parameter's OPTIONAL phrase; there is no formal
        if (arg.Address is { } addrCtx)   // SR9's address-identifier, a sending operand by SR19
            return host.AddressId.BindAddressIdentifier(addrCtx, "INVOKE USING") is not null;
        if (arg.Self)
        {
            if (RefuseUnreservedPredefinedObject(arg.Arith?.Start, isSuper: false)) return false;
            if (host.OoCurrentClass is not null) return true;
            using var atWord = ctx.Edition.At(arg.Arith?.Start);   // SR1 is about the SELF word
            _ = RefusePredefinedObjectOutsideMethod($"{subject} SELF");
            return false;
        }
        // SR16: "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase, literal-2
        // shall be a numeric literal" — the ONE predicate CALL's SR23 asks.
        if (arg.ByValueWritten && arg.Literal is { } byValueLit && !CallBinder.ByValueLiteralAdmitted(byValueLit))
        {
            ReportByValueLiteral(subject, ConcatFolder.Spelling(byValueLit));
            return false;
        }
        var (_, nonNumCtx, _, dref, boolCtx, arithCtx) = arg.Reduced;
        bool explicitReference = arg.ByReferenceWritten;
        // A function-identifier without the word FUNCTION (§2023:8.4.3.2.3 SR2) is the function its arithmetic node binds to.
        if (dref is not null && !explicitReference && host.Intrinsic.IsKeywordOmittedFunction(dref)) dref = null;
        // A constant-name or symbolic-character is literal-2 unless BY REFERENCE makes it identifier-3 (§2023:13.10.3 SR2;
        // the typed lane's reading).
        if (dref is not null && !explicitReference && host.Expr.LiteralAliasOf(dref) is { } alias)
        {
            if (arg.ByValueWritten && !alias.IsNumeric)
            {
                ReportByValueLiteral(subject, $"{alias.Word} (the {alias.Described})");
                return false;
            }
            return ZeroLengthLiteralAdmitted(host.Expr.AliasOperand(alias), alias.Word, subject);
        }
        if (dref is not null)
        {
            if (!explicitReference && host.Expr.SendingRegisterOperand(dref) is { } register)   // GR6 a)2: the counter's value
                return register is not BoundOperandError;
            bool byReference = explicitReference
                || (!arg.ByContentWritten && !arg.ByValueWritten && host.Params.MeetsByReferenceRules(dref));
            Place? place = byReference ? host.Expr.ResolveReceiving(dref) : host.Expr.ResolveSending(dref).PlaceOrReported(ctx.Edition);
            if (place is null) return false;   // reported by the resolver or the receiving chokepoint
            if (explicitReference && ctx.Data.Oo.IsObjectData(place.Item))
            {
                ReportObjectDataByReference(subject, WrittenSource.Of(dref), "pass it BY CONTENT");
                return false;
            }
            if (byReference)
            {
                if (!host.Params.ScreenSection(place, dref, DiagnosticCatalog.InvokeOperandSection, subject,
                        StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                    return false;
                if (BitLayout.IsBitItem(place.Item))
                    host.Params.ScreenBitAlignment(place, DiagnosticCatalog.InvokeBitAlignment, subject, BitAlignmentStatement.Invoke);
            }
            return ActiveClassSubordinateAdmitted(place, subject)
                && (!arg.ByValueWritten || ByValueClassAdmitted(new BoundFieldOperand(place), WrittenSource.Of(dref), subject));
        }
        // An inline invocation or an object-view is an identifier referencing a temporary (§2023:8.4.3.4.4 GR1c),
        // §2023:8.4.3.5.4 GR1) — identifier-5, never SR9's section item; bound by the OO identifier door, which reports.
        if (SoleOperand.OoIdentifier(arithCtx) is { } oo)
            return OoBindOoIdentifier(oo) is not BoundExprError;
        if (boolCtx is { } bx) return host.Cond.Boolean.BindBoolExpr(bx) is not BoundBoolError;
        if (nonNumCtx is not null)
            return ZeroLengthLiteralAdmitted(host.Expr.NullAdmittingOperand(nonNumCtx), nonNumCtx.GetText(), subject);
        if (arithCtx is { } ax)
        {
            // A sole function-identifier BY VALUE is identifier-5 of the function's class (SR15).
            var expr = host.Expr.BindExpr(ax);
            return expr is not BoundExprError
                && (!arg.ByValueWritten || ByValueClassAdmitted(IntrinsicBinder.OperandOf(expr, functionValue: false), ax.GetText(), subject));
        }
        return true;   // a numeric literal-2 (SR16 asked above)
    }

    /// <summary><see cref="InvokeSyntaxRule"/> with its standard's name.</summary>
    private string InvokeRule(string sr) => EditionInfo.Designated(InvokeSyntaxRule(sr));

    /// <summary>INVOKE's general rule <paramref name="gr"/> at the edition in force (no "ISO " prefix, for a list).</summary>
    private string InvokeGeneralRule(string gr) => ctx.Edition.Edition.CiteFrom2002(
        $"§2002:14.8.22.3 {gr}", $"§2023:14.9.23.4 {gr}", y2014: $"§2014:14.9.22.3 {gr}");

    /// <summary>BASE's factory interface (the standard classes' clause) at the edition in force.</summary>
    private string StandardClassesRule => ctx.Edition.Edition.CiteRuleFrom2002("§2002:16.1", "§2023:16.2", y2014: "§2014:16.2");

    /// <summary>§2023:14.9.23.3 SR16 — "If literal-2 or its corresponding formal parameter is specified with the BY VALUE
    /// phrase, literal-2 shall be a numeric literal" — reported for <paramref name="literal"/> as written (a constant-name
    /// or symbolic-character names what it stands for). One code on every receiver: the typed lane and the NULL
    /// receiver's screen (a universal receiver refuses BY VALUE outright, SR6).</summary>
    private void ReportByValueLiteral(string subject, string literal) =>
        ctx.Edition.Error(DiagnosticCatalog.InvokeByValueLiteralNotNumeric,
            $"{subject}: BY VALUE {literal}: literal-2 shall be a numeric literal when it or its corresponding formal "
            + $"parameter is specified with the BY VALUE phrase ({InvokeRule("SR16")})");

    /// <summary>§2023:14.9.23.3 SR10 — "Identifier-3 shall not reference a data item defined in the file or working-storage
    /// section of a factory or instance object" — reported for the argument <paramref name="written"/> on every receiver:
    /// an explicit BY REFERENCE through a typed receiver or NULL (where <paramref name="remedy"/> is BY CONTENT), and any
    /// argument through a universal one, which SR6 makes BY REFERENCE.</summary>
    private void ReportObjectDataByReference(string subject, string written, string remedy) =>
        ctx.Edition.Error(DiagnosticCatalog.InvokeObjectDataByReference,
            $"{subject}: the BY REFERENCE argument '{written}' is OBJECT (factory/instance) data, which may not cross "
            + $"an INVOKE by reference ({InvokeRule("SR10")}); {remedy}");

    /// <summary>§2023:14.9.23.3 SR17 — "Literal-2 shall not be a zero-length literal" — over a literal-2 already mapped by the
    /// one literal mapping; asked by the typed lane's literal arm and the NULL receiver's screen. False having
    /// reported.</summary>
    private bool ZeroLengthLiteralAdmitted(BoundOperand? literal2, string written, string subject)
    {
        if (literal2 is not BoundStringLiteral { IsZeroLength: true }) return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeArgumentZeroLengthLiteral,
            $"{subject} {written} is a zero-length literal; " + ctx.Edition.Edition.CiteFrom2002(
                // COBOL-2002's INVOKE has no rule of its own for it: the literal's own rule forbids a zero-length literal.
                "ISO §2002:8.3.1.2.1.2 SR1: an alphanumeric literal's length \"shall be greater than zero\"",
                "ISO §2023:14.9.23.3 SR17: \"Literal-2 shall not be a zero-length literal\"",
                y2014: "ISO §2014:14.9.22.2 SR17: \"Literal-2 shall not be a zero-length literal\""));
        return false;
    }

    /// <summary>§2023:14.9.23.3 SR15 — a BY VALUE identifier-5 "shall be of class message-tag, numeric, object or pointer"
    /// — asked of the operand's CLASS, the answer CALL's SR22 screen reads
    /// (<see cref="IntrinsicArgumentRules.ClassOf"/>), and named through <c>IntrinsicArgumentRules.ClassNameOf</c>, so
    /// a strongly-typed group is named by its type-name. Shared by the typed lane and the
    /// NULL receiver's screen. False having reported.</summary>
    private bool ByValueClassAdmitted(BoundOperand operand, string written, string subject)
    {
        if (IntrinsicArgumentRules.ClassOf(operand) is not { } valueClass
            || valueClass is CobolClass.MessageTag or CobolClass.Numeric or CobolClass.Object or CobolClass.Pointer)
            return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeByValueOperandClass,
            $"{subject}: BY VALUE operand '{written}' is of class "
            + $"{IntrinsicArgumentRules.ClassNameOf(operand, valueClass)}; "
            + ctx.Edition.Edition.CiteFrom2002(
                "ISO §2002:14.8.22.2 SR15 admits only class numeric, object or pointer by value",
                "ISO §2023:14.9.23.3 SR15 admits only class message-tag, numeric, object or pointer by value",
                y2014: "ISO §2014:14.9.22.2 SR15 admits only class numeric, object or pointer by value"));
        return false;
    }

    /// <summary>⛔ THE ONE §2023:8.4.3.8 METHOD-SEARCH ROOT OF SELF / [object-class-name-1 OF] SUPER, asked by
    /// both places that select a method through them: the invocation receiver (<see cref="OoBindByReceiver"/>) and the
    /// object of an object property (<see cref="OoBindPropertyObject"/>, whose accessor is a method found the same way,
    /// §2023:8.4.3.9.4 GR1 "as though the associated get property method were invoked"). SELF searches the containing class
    /// (GR2, dispatched on the run-time class); SUPER starts at the class the INHERITS clause names (GR3), and
    /// <c>object-class-name-1 OF SUPER</c> at object-class-name-1, which SR4 requires to be that class (GR4) — a class
    /// INHERITS one class here (a multiple-INHERITS class is declined, Annex A.4.10 item 1). Null after the refusal is
    /// reported: SR1 outside a method (COBOL6002), SR4 (COBOL2777), SUPER in a class that inherits nothing —
    /// reported unless <paramref name="report"/> is false (a resolver PROBE, which never diagnoses).
    /// <paramref name="position"/> names the construct for the message ("INVOKE", "the object-property reference …").
    /// <paramref name="word"/> is the SELF or SUPER token the program wrote, where every refusal here is positioned — the
    /// unreserved word, SR1, SR4 and a root class's SUPER (the qualifier of <c>object-class-name-1 OF SUPER</c> is a
    /// different word, and a bare SELF or SUPER has none).
    /// <para>A null <c>SearchRoot</c> is SUPER (or <c>parameter-name OF SUPER</c>) in a parameterized definition bound
    /// as itself whose INHERITS clause names a parameter-name (<see cref="OoClassSymbol.FormalBaseName"/>): the search
    /// starts in each expansion's actual, so the caller defers what it selects.</para></summary>
    internal (OoClassSymbol Current, OoClassSymbol? SearchRoot)? OoPredefinedSearchRoot(bool isSuper, Antlr4.Runtime.IToken word,
        Core.CobolWordContext? qualifier, string position, bool report = true)
    {
        string written = qualifier is not null ? $"{WrittenSource.Of(qualifier)} OF SUPER" : isSuper ? "SUPER" : "SELF";
        if (RefuseUnreservedPredefinedObject(word, isSuper, report)) return null;
        using var at = ctx.Edition.At(word);   // every refusal below is about the SELF / SUPER word too
        if (!host.InMethod || host.OoCurrentClass is not { } cur)
        {
            if (report) _ = RefusePredefinedObjectOutsideMethod($"{position} {written}");
            return null;
        }
        if (!isSuper) return (cur, cur);
        if (qualifier is not null)
        {
            // §2023:8.4.3.8.3 SR4: "Object-class-name-1 shall be the name of a class specified in the INHERITS clause of the
            // containing class definition"; GR4: "the search for the method shall include only those methods defined
            // for object-class-name-1".
            var lookup = host.OoClasses?.Names.Lookup(qualifier, qualifier, OoNameWant.Class) ?? default;
            // The formal superclass named as object-class-name-1: SR4 holds (it IS the class the INHERITS clause names).
            if (lookup.IsFormal && ObjectClassNames.NamesFormalBase(qualifier, cur)) return (cur, null);
            var named = lookup.Class;
            if (named is null || !cur.Superclasses.Contains(named))
            {
                // The name the INHERITS clause writes, refused there, is refused there alone.
                if (cur.LineageUndecided && cur.Bases.Any(b => CobolNames.Same(b, qualifier.GetText())))
                {
                    if (report) ctx.Edition.NoteCauseReportedAtEntry(cur);
                    return null;
                }
                if (report)
                    ctx.Edition.Error(DiagnosticCatalog.SuperQualifierNotInherited,
                    $"{position} {written}: '{WrittenSource.Of(qualifier)}' is "
                    + (named is null ? "not a class this source element may reference"
                        : cur.Base is null ? $"not inherited — class '{cur.DisplayName}' has no INHERITS clause"
                        : $"not a class the INHERITS clause of '{cur.DisplayName}' names ({string.Join(", ", cur.Superclasses.Select(s => $"'{s.DisplayName}'"))})")
                    + $" ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.8.2 SR4", "§2023:8.4.3.8.3 SR4", y2014: "§2014:8.4.2.8.2 SR4")} — {ClassOperand} shall be the name of a class specified in the "
                    + "INHERITS clause of the containing class definition)");
                return null;
            }
            return (cur, named);
        }
        if (cur.Superclasses.Count > 1)
        {
            // §2023:8.4.3.8.3 SR5 (§2002:8.4.2.8.2 SR5): with several superclasses the search has no one place to start, so
            // the qualifier names it.
            if (report)
                ctx.Edition.Error(DiagnosticCatalog.SuperQualifierRequired,
                    $"{position} SUPER in class '{cur.DisplayName}', which INHERITS FROM {string.Join(", ", cur.Superclasses.Select(s => s.DisplayName))}: "
                    + $"if the INHERITS clause of the containing class definition specifies more than one {ctx.Edition.Edition.ObjectClassName}, "
                    + $"{ClassOperand} shall be specified ("
                    + EditionInfo.Designated(ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.8.2 SR5", "§2023:8.4.3.8.3 SR5", y2014: "§2014:8.4.2.8.2 SR5"))
                    + ")");
            return null;
        }
        if (cur.Base is { } b) return (cur, b);   // GR3 — the restricted search STARTS at the base class
        if (cur.FormalBaseName is not null) return (cur, null);   // … at the actual of a formal superclass
        if (cur.LineageUndecided)   // the class has an INHERITS clause, and what it names was refused there
        {
            if (report) ctx.Edition.NoteCauseReportedAtEntry(cur);
            return null;
        }
        // Trap #7 — SUPER in a root class is a clean compile diagnostic, never an internal error (applies identically
        // to the FACTORY flavor).
        if (report)
            ctx.Edition.Error(DiagnosticCatalog.PredefinedObjectReferencePlacement, $"{position} SUPER in class '{cur.DisplayName}', which INHERITS from no class "
            + "(ISO §2023:8.4.3.8 — SUPER references the inherited class's methods)");
        return null;
    }

    /// <summary>§2023:8.4.3.8.3 SR1 — "This identifier format may be specified only in a method definition" — for SELF / SUPER
    /// written outside one, as an INVOKE receiver or an object-view's identifier-1: the one spelling of
    /// the refusal those positions share. <paramref name="written"/> names the construct as the program wrote it.</summary>
    internal BoundRejected RefusePredefinedObjectOutsideMethod(string written) =>
        BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PredefinedObjectReferencePlacement, $"{written} may be specified only within a method definition "
            + "(ISO §2023:8.4.3.8.3 SR1 — the predefined object references of the current object)");

    /// <summary>⛔ SELF AND SUPER ARE PREDEFINED OBJECT REFERENCES ONLY WHERE §2023:8.9 RESERVES THEM. Both words are reserved from
    /// COBOL 2002 on; at COBOL-85 a SELF or SUPER token that no entry declared names nothing, and the program must not
    /// draw the 2002 rules of a facility the edition does not have (SET's §2023:14.9.39.3 SR8 / SR9, §2023:8.4.3.8.3 SR1 / SR3) instead of the §2023:8.4.2.1 undefined
    /// reference. EVERY reader of the keyword asks this FIRST: the OO identifier door (<see cref="OoBindSelfOperand"/>),
    /// the readers that take SELF by name (SET's sender classifier, the INVOKE argument), the receiver of an INVOKE or an
    /// object property (<see cref="OoPredefinedSearchRoot"/>), an object-view's identifier-1 and RAISE.
    /// <para>True having reported, and the caller stops: the reference is as refused as any other undeclared name
    /// (<paramref name="report"/> false is a resolver probe, which never diagnoses).</para></summary>
    internal bool RefuseUnreservedPredefinedObject(Antlr4.Runtime.IToken? at, bool isSuper, bool report = true)
    {
        string word = isSuper ? "SUPER" : "SELF";
        if (!UnreservedKeywordReference.IsFreeAt(word, ctx.Edition)) return false;
        if (report)
        {
            using var _ = ctx.Edition.At(at);
            UnreservedKeywordReference.Report(ctx.Edition, word);
        }
        return true;
    }

    /// <summary><see cref="RefuseUnreservedPredefinedObject(Antlr4.Runtime.IToken?, bool, bool)"/> for a parsed
    /// <c>selfAndSuper</c> node, which names its own word, as the refused expression an operand channel carries on
    /// (null: the edition reserves the word, and the caller reads it as the predefined object reference).</summary>
    internal BoundExprError? UnreservedPredefinedObjectRefusal(Core.SelfAndSuperContext s) =>
        RefuseUnreservedPredefinedObject(s.Start, s.SUPER() is not null)
            ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"{WrittenSource.Of(s)}, a word "
                + ctx.Edition.Edition.Cite("the list of COBOL reserved words (§1985:IV.8) does not hold", "§2023:8.9 does not reserve",
                    y2002: "§2002:8.9 does not reserve", y2014: "§2014:8.9 does not reserve")
                + " at this edition")
            : null;

    /// <summary>A syntax rule of the INVOKE statement as the edition in force numbers its clause (the rules and their
    /// sub-items are numbered alike: §2002:14.8.22.2, §2014:14.9.22.2, §2023:14.9.23.3).</summary>
    private string InvokeSyntaxRule(string rule) =>
        ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.2 " + rule, "§2023:14.9.23.3 " + rule, y2014: "§2014:14.9.22.2 " + rule);

    /// <summary>The INVOKE general rule that locates the method, or raises EC-OO-METHOD.</summary>
    private string InvokeResolutionRule => InvokeGeneralRule("GR7b");

    /// <summary>What a rule calls the class-name operand: class-name-1 before COBOL-2023, object-class-name-1 from it.</summary>
    private string ClassOperand => ctx.Edition.Edition.ObjectClassName + "-1";

    /// <summary><c>INVOKE class-name-1 "m" …</c>: §2023:14.9.23.3 SR3 — "The value of literal-1 shall be the name of a
    /// method defined in the factory interface of object-class-name-1". Resolution walks the INHERITS chain over
    /// the factory rosters (§2023:9.3.6), which is also how the standard class BASE's New is found: it is in the factory
    /// interface of exactly the classes that inherit BASE (§2023:16.2; §2023:9.3.9), and in no other.</summary>
    private BoundStatement OoBindClassInvoke(InvocationSite site, OoClassSymbol cls, string method)
    {
        if (MethodRoster.Of(cls, factory: true).Find(new ExternalizedMethodName(method)) is { } fm)
        {
            // §2023:14.8.3.3 rule 2 b) 1.: a method invoked with an object-class-name is invoked through "that same
            // object-class-name and an ONLY phrase" — and §2023:16.2.1.2 GR1 agrees for New: invoked on the factory object
            // NAMED here it creates an instance object of EXACTLY cls, so the result is described ONLY.
            var classView = cls.Described(factory: false, only: true);
            var bound = OoBindSearchedInvoke(site, fm, new MethodSearch(cls, null, Factory: true, null), InvokeForm.Factory, null, classView);
            return bound is BoundInvoke { Form: InvokeForm.Factory } bi ? bi with { ClassClrName = cls.ClrName, ReceiverClass = cls } : bound;
        }
        if (ctx.Edition.NoteCauseReportedAtEntry(cls)) return BoundRejected.Reported(ctx.Edition);
        if (IsStandardNew(method))
            return NewWithoutBase($"INVOKE {cls.DisplayName} \"{method}\"", cls,
                $"{InvokeSyntaxRule("SR3")} — literal-1 shall be the name of a method defined in the factory interface of {ClassOperand}");
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
            $"INVOKE {cls.DisplayName} \"{method}\": class '{cls.DisplayName}' (and its inheritance chain) does not "
            + "define a FACTORY method named '" + method + $"' (ISO {InvokeSyntaxRule("SR3")} — literal-1 shall name "
            + $"a method of the factory interface; the runtime analog is EC-OO-METHOD, {InvokeResolutionRule})");
    }

    /// <summary>True when <paramref name="method"/> names BaseFactoryInterface's New (§2023:16.2; method-names compare
    /// case-insensitively, §2023:8.3.2.2) — the one name whose absence from a factory interface has its own diagnostic,
    /// because New is predefined only for the classes that declare or inherit it.</summary>
    private static bool IsStandardNew(string method) =>
        CobolNames.Same(method, OoStandardClasses.NewMethodName);

    /// <summary>COBOL2448: New named through a factory object whose class does not inherit the standard class
    /// BASE. <paramref name="rule"/> is the rule of INVOKE the receiver form is governed by (SR3, SR4 a/c/f/h), already cited
    /// at the edition in force.</summary>
    private BoundStatement NewWithoutBase(string where, OoClassSymbol cls, string rule) =>
        BoundRejected.Report(ctx.Edition, DiagnosticCatalog.NewWithoutBase,
            $"{where}: class '{cls.DisplayName}' does not inherit from the standard class BASE, so its factory interface "
            + $"has no method New — New belongs to BASE's factory interface, BaseFactoryInterface ({StandardClassesRule}), and a "
            + $"class has it only through INHERITS ({ctx.Edition.Edition.CiteFrom2002("§2002:9.3.9", "§2023:9.3.9", y2014: "§2014:9.3.9")}); write `INHERITS FROM BASE` in its CLASS-ID paragraph "
            + $"(or in a superclass's) with `CLASS BASE` in that class's REPOSITORY paragraph ({rule})");

    /// <summary>Bind an invocation of a method of the standard class BASE (ISO §2023:16.2) — New or FactoryObject. Their
    /// §2023:16.2 signatures take no parameters and return an item described with ACTIVE-CLASS (New: <c>object reference
    /// active-class</c>; FactoryObject: <c>object reference factory of active-class</c>), whose class is the class of
    /// the object the method runs on. So the RESULT's description is the receiver's own class view with the
    /// FACTORY phrase the method implies: <paramref name="classView"/> is that view (the named class, exactly for a
    /// class-name; the declared class or ACTIVE-CLASS of a typed reference, or of SELF/SUPER), and New's result is its
    /// instance description, FactoryObject's its factory description. That description is then delivered by the
    /// §2023:14.8.3.3 rule-1 SET conformance every other RETURNING takes.</summary>
    private BoundStatement OoBindStandardInvoke(InvocationSite site, OoMethodSymbol m, InvokeForm form,
        Place? receiver, OoClassSymbol? receiverClass, ObjectRefDescriptor classView)
    {
        string verb = $"{site.Verb} \"{m.DisplayName}\"";
        if (site.ArgsWritten)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                $"{verb}: the method {m.DisplayName} of the standard class BASE takes no arguments (ISO §2023:16.2 — its "
                + $"procedure division header has no USING phrase; {ctx.Edition.Edition.CiteFrom2002("§2002:14.7.1", "§2023:14.8.2.1", y2014: "§2014:14.8.1")})");
        // §2023:8.4.3.4.3 SR4: "The data item referenced in the RETURNING phrase of the invoked method's procedure division
        // header shall not be described with the ANY LENGTH clause or with the ACTIVE-CLASS phrase" — and §2023:16.2
        // describes BOTH of BASE's returning items with ACTIVE-CLASS, so neither is inline-invocable at 2014 and later.
        // §2002:8.4.2.4.2 SR4 bans ANY LENGTH alone, so below 2014 the inline form is legal and
        // delivers into a temporary described as the result (below).
        if (site.ReturningImplicit && !ctx.Edition.Edition.InlineInvocationMayReturnActiveClass)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                $"the inline method invocation of \"{m.DisplayName}\": the returning item of the standard class BASE's "
                + $"{m.DisplayName} ('{m.Binding!.Returning!.DisplayName}') is described with the ACTIVE-CLASS phrase (ISO §2023:16.2; "
                + $"{ctx.Edition.Edition.CiteFrom2014("§2014:8.4.2.4.2 SR4", "§2023:8.4.3.4.3 SR4")}) — use the INVOKE statement with a RETURNING identifier");
        var result = classView with { Factory = m.Standard is StandardMethod.FactoryObject };
        Place ret;
        if (site.ReturningImplicit)
        {
            if (ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForInvocationObject(result, site.Written)) is not { } tempPlace)
                return new BoundUnsupported($"the inline method invocation of \"{m.DisplayName}\" (result temporary)");
            site.ImplicitReturningPlace = tempPlace;
            ret = tempPlace;
        }
        else
        {
            if (site.ReturningRef is not { } retRef)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} without RETURNING — the method {m.DisplayName} of the standard class BASE returns an object "
                    + "reference, and the INVOKE shall specify RETURNING to receive it (ISO §2023:16.2; §2023:14.9.23.4 GR8)");
            using var atReturning = ctx.Edition.At(retRef);
            if (host.Expr.ResolveReceiving(retRef) is not { } rp)
                return BoundRejected.Reported(ctx.Edition);   // the receiving chokepoint reported it — not a deferral
            if (rp.Item.Pic is not { Category: PicCategory.ObjectReference })
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} RETURNING '{WrittenSource.Of(retRef)}': the receiving item shall be a USAGE OBJECT REFERENCE data "
                    + $"item ({InvokeReturningRule} / {ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary})");
            ret = rp;
            // The edition's returning-items elementary clause, named before the SET question is asked.
            string elementaryClause = EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary);
            if (OoConformance.ObjectRefAssignmentMismatch(host.OoClasses, PicInfo.ObjectReferenceItem(result), rp.Item.Pic,
                    OoConformance.SetRules(ctx.Edition.Edition))
                is { } err)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeBaseClassMethodRule,
                    $"{verb} RETURNING '{WrittenSource.Of(retRef)}': {err} ({elementaryClause} rule 1)");
        }
        return m.Standard switch
        {
            // Every New form renders through the ONE runtime body (OoEmitter.EmitNew): the class-name form names
            // the factory by class, a FACTORY OF reference is the receiver, SELF/SUPER is `this`.
            StandardMethod.New => Identified(new BoundInvoke(
                form switch
                {
                    InvokeForm.Self => InvokeForm.NewSelf,
                    InvokeForm.Super => InvokeForm.NewSuper,
                    InvokeForm.SuperOf => InvokeForm.NewSuperOf,
                    _ => InvokeForm.New,
                },
                receiverClass?.ClrName, receiver, null, ret, Method: m)),
            // FactoryObject is an ordinary instance call on the runtime BASE's virtual member (a COBOL override
            // adopts its ClrName), so the Instance/Self/Super rendering and its GR5 null guard apply unchanged.
            _ => Identified(new BoundInvoke(form, null, receiver, m.ClrName, ret, [], m.Binding!.Returning, m.Owner.ClrName, m)),
        };
    }
    /// <summary><c>INVOKE identifier-1 "method" …</c>: virtual dispatch through a TYPED object reference; the
    /// method resolves over the declared class's hierarchy at COMPILE time (§2023:14.9.23.3 SR4 a)/b) — for the typed
    /// path a lookup failure is a compile-time diagnostic, the static analog of EC-OO-METHOD, GR7b).
    /// <paramref name="written"/> is the receiver as the program wrote it, for a receiver that is a TEMPORARY (a
    /// function-identifier's or an inline invocation's item): a diagnostic names what the program
    /// wrote, never the compiler's temporary (never <c>INVOKE '__INV-TEMP-200003'</c>).</summary>
    private BoundStatement OoBindInstanceInvoke(InvocationSite site, Place receiver, string method,
                                                string? written = null)
    {
        string? recvName = written ?? receiver.Item.DisplayName;
        // The written name FORMED (DOC-A.1-68, as OoBindByReceiver does): this path is also entered directly — by a
        // receiver that is a function-identifier or an inline invocation, and by each chained `::` segment, whose
        // receiver is the previous segment's temporary — so `A :: "ME" :: " GET "` names the method GET too.
        method = WiseOwl.Cobol.Runtime.ExternalizedNames.Form(method);
        if (receiver.Item.Pic is not { Category: PicCategory.ObjectReference } pic)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeReceiverNotObjectReference,
                $"INVOKE '{recvName}': identifier-1 shall be an object reference — a USAGE OBJECT "
                + "REFERENCE data item (ISO §2023:14.9.23.3 SR1)");
        }
        // The receiver's §2023:13.18.60.2 DESCRIPTION picks the roster: universal → the dynamic
        // path; interface-name → the interface's prototype closure; object-class-name or ACTIVE-CLASS → the
        // named/containing class, and its FACTORY half when FACTORY OF was written.
        var rdesc = pic.ObjectRef ?? ObjectRefDescriptor.Universal;
        // A receiver described with a parameter-name: typed in every expansion, by the actual's roster —
        // SR4 a)/b)/e) select the method there (§2023:9.3.8.2.4).
        if (rdesc.Formal) return OoBindDeferredInvoke(site, $"INVOKE '{recvName}' \"{method}\"");
        if (rdesc.IsUniversal)
            // A UNIVERSAL receiver with a literal selector (SR4 permits literal-1; it still cannot bind
            // statically — no roster exists at compile time): the D10 dynamic path.
            return OoBindUniversalInvoke(site, receiver, methodLiteral: method, methodSource: null);
        if (rdesc.NameRefused && ctx.Edition.NoteCauseReportedAtEntry(receiver.Item)) return BoundRejected.Reported(ctx.Edition);
        string className = rdesc.Name!;
        // An INTERFACE-typed receiver: resolution over the interface's prototype closure (§2023:14.9.23.3 SR4e);
        // the emitted call is static C# interface dispatch behind the same GR5 null guard.
        if (rdesc.Kind is ObjectRefKind.Interface && host.OoClasses?.Names.InterfaceOf(rdesc) is { } recvIface)
        {
            var proto = MethodRoster.Of(recvIface, host.OoClasses.Names.AllPrototypes(recvIface)).Find(new ExternalizedMethodName(method));
            if (proto is null)
            {
                if (ctx.Edition.NoteCauseReportedAtEntry(recvIface)) return BoundRejected.Reported(ctx.Edition);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                    $"INVOKE '{recvName}' \"{method}\": interface '{recvIface.DisplayName}' (and "
                    + "its INHERITS closure) does not declare a method named '" + method + "' "
                    + $"(ISO {InvokeSyntaxRule("SR4e")})");
            }
            var ibound = OoBindSearchedInvoke(site, proto, new MethodSearch(null, recvIface, Factory: false, null), InvokeForm.Instance, receiver, rdesc);
            return ibound is BoundInvoke ibi ? ibi with { OwnerClrName = recvIface.ClrName, ReceiverInterface = recvIface } : ibound;
        }
        if (host.OoClasses?.Names.ClassOf(rdesc) is not { } cls)
        {
            // Unreachable when DataBinder validated the declared class (COBOL0813) — defensive, loud.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectClassNameNotResolvable,
                $"INVOKE '{recvName}': its declared class '{className}' is not a class of the "
                + "compilation group (ISO §2023:13.18.60.4)");
        }
        // §2023:9.3.6: a class has TWO separate method interfaces, and which one a receiver selects is the FACTORY
        // axis of its own description — a FACTORY-OF reference holds the factory object (§2023:13.18.60.4 GR22d.1.a)
        // and therefore resolves the FACTORY roster (§2023:14.9.23.3 SR4b/SR4c). Both arms of ONE dispatch.
        var m = MethodRoster.Of(cls, rdesc.Factory).Find(new ExternalizedMethodName(method));
        // §2023:14.9.23.3 SR4 a)–d): the rule a typed receiver's method name answers to is chosen by its description's
        // two axes — object-class-name or ACTIVE-CLASS, with or without FACTORY — so the citation is derived from
        // the same two facts the roster lookup above used, never written per arm.
        string classWord = ctx.Edition.Edition.ObjectClassName;
        (string typedLetter, string typedWhose) = (rdesc.Kind is ObjectRefKind.ActiveClass, rdesc.Factory) switch
        {
            (false, true) => ("SR4a", $"factory interface of that {classWord}"),
            (false, false) => ("SR4b", $"instance interface of that {classWord}"),
            (true, true) => ("SR4c", "factory interface of the class containing the INVOKE statement"),
            (true, false) => ("SR4d", "instance interface of the class containing the INVOKE statement"),
        };
        string typedRule = $"{InvokeSyntaxRule(typedLetter)} — literal-1 shall be the name of a method contained in the {typedWhose}";
        if (m is null && ctx.Edition.NoteCauseReportedAtEntry(cls)) return BoundRejected.Reported(ctx.Edition);
        if (m is null && rdesc.Factory && IsStandardNew(method))
            return NewWithoutBase($"INVOKE '{recvName}' \"{method}\"", cls, typedRule);
        if (m is null)
        {
            string other = rdesc.Factory ? "an INSTANCE" : "a FACTORY";
            string hint = MethodRoster.Of(cls, !rdesc.Factory).Find(new ExternalizedMethodName(method)) is not null
                ? $" ('{method}' IS {other} method of class '{cls.DisplayName}' — the two interfaces are separate, "
                  + "§2023:9.3.6, and this receiver's description selects the "
                  + (rdesc.Factory ? "factory" : "instance") + " one)"
                : "";
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeMethodNotDefined,
                $"INVOKE '{recvName}' \"{method}\": class '{cls.DisplayName}' (and its inheritance "
                + $"chain) does not define {(rdesc.Factory ? "a factory" : "an instance")} method named '"
                + method + $"' ({EditionInfo.Designated(typedRule)}; compile-time for a typed receiver — the runtime analog is "
                + $"EC-OO-METHOD, {InvokeResolutionRule}){hint}");
        }
        // A method of the standard class BASE through a typed reference: the object it runs on is described by the
        // receiver itself (its class, ONLY or not, or ACTIVE-CLASS), which is what §2023:16.2's `active-class` means for
        // it — New through a FACTORY OF reference creates an object of the class that factory belongs to.
        // A factory-object receiver's argument PROFILES live in the FACTORY singleton type, not the instance class:
        // OoMethodSymbol.ProfileOwnerClrName (the method's IsFactory) names it for every call form.
        var resolved = OoBindSearchedInvoke(site, m, new MethodSearch(cls, null, rdesc.Factory, null), InvokeForm.Instance, receiver, rdesc);
        return resolved is BoundInvoke { Method.Standard: StandardMethod.None } typed ? typed with { ReceiverClass = cls } : resolved;
    }

    /// <summary>⛔ AN INVOCATION WHOSE METHOD IS SELECTED IN EACH EXPANSION (OO deep-dive D12 determination
    /// 6): the receiver reaches a method through a parameter-name of the parameterized definition being bound as itself —
    /// a formal-typed reference, a formal class-name, SELF or SUPER over a formal superclass — so which method, and so
    /// every rule that reads its formals and returning item (§2023:14.9.23.3 SR4, §2023:14.8.2, §2023:14.8.3), is the actual's
    /// (§2023:9.3.8.2.4). The rules that do not read the method are asked here: each identifier argument and the RETURNING
    /// identifier resolve (an undefined name is §2023:8.4.2.1's refusal in every expansion), and an address-identifier takes
    /// its one screen. The statement is then the expansion's (<see cref="EditionContext.NoteExpansionDeferred"/>), and
    /// an inline invocation through it has no returning place to read.</summary>
    private BoundStatement OoBindDeferredInvoke(InvocationSite site, string construct)
    {
        foreach (var a in site.Args)
        {
            if (a.Address is { } addrCtx) _ = host.AddressId.BindAddressIdentifier(addrCtx, $"{site.Verb} USING");
            else if (a.Ref is { } dref && host.Expr.LiteralAliasOf(dref) is null && !host.SendingId.NamesTemporary(dref))
                _ = host.Expr.ResolveSending(dref).PlaceOrReported(ctx.Edition);
        }
        if (site.ReturningRef is { } retRef) _ = host.Expr.ResolveReceiving(retRef);
        ctx.Edition.NoteExpansionDeferred(construct);
        return new BoundDeferredToExpansion(construct);
    }

    /// <summary>The shared USING + RETURNING binding tail for a RESOLVED method — the Instance / SELF / SUPER
    /// forms differ only in receiver resolution and dispatch rendering (§2023:8.4.3.8), never in marshaling.
    /// <paramref name="invokedWith"/> is how the object the method runs on is described (§2023:14.8.3.3 rule 2 b)'s four
    /// cases), which an ACTIVE-CLASS formal or returning item conforms against.</summary>
    private BoundStatement OoBindResolvedInvoke(
        InvocationSite site, OoMethodSymbol m, InvokeForm form, Place? receiver, ObjectRefDescriptor invokedWith)
    {
        // ── USING marshaling (slice 2 — D6; §2023:14.9.23.4 GR3: positional correspondence) ──
        var argCtxs = site.Args;
        var formals = m.Binding!.Formals;
        // §2023:14.8.2.1: "The number of arguments in the activating element shall be equal to the number of formal
        // parameters in the activated element, with the exception of trailing formal parameters that are specified
        // with an OPTIONAL phrase in the procedure division header of the activated element and omitted from the
        // list of arguments" (§2023:9.3.6 match rule 1 states the same equality for method resolution). The trap-#3
        // rule still holds for everything else: an arity mismatch is LOUD — a silently dropped/extra argument
        // would shift every following slot (the legacy DEVLOG-449 blocker: the first USING bound to RETURNING).
        if (host.Params.CountViolated(formals, argCtxs.Count, f => f.Optional))
        {
            string why = argCtxs.Count > formals.Count ? ""
                : $" — only trailing OPTIONAL formal parameters may be omitted, and '{formals.Skip(argCtxs.Count).First(f => !f.Optional).Item.DisplayName}' is not OPTIONAL";
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                $"{site.Verb} \"{m.DisplayName}\": {argCtxs.Count} USING argument(s) for {formals.Count} formal "
                + $"parameter(s) of the method ({EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ArgumentCount)}; "
                + $"{ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.3 GR3", "§2023:14.9.23.4 GR3", "§2014:14.9.22.3 GR3")} — "
                + $"correspondence is positional){why}");
        }
        // ⛔ §2023:9.3.6 MATCH RULES 1, 6 AND 7 ARE ASKED WHATEVER THE SUBOPTION SAYS (kb/Work PB7520): the suboption suppresses the
        // conformance check above (§2023:4.2.2), never the run-time resolution (§2023:14.9.23.4 GR7b), so a shortfall or a missing
        // RETURNING item compiled with the checking off locates no method, as each argument's non-match does (OoBindInvocationArg).
        bool matches = ResolvesByMatch;
        string? invocationNoMatch = null;
        void Unmatched(string why, bool elsewhere)
        {
            if (!matches || invocationNoMatch is not null) return;
            invocationNoMatch = why;
            ctx.Edition.Warning(DiagnosticCatalog.InvokeArgumentNeverMatches,
                $"{site.Verb} \"{m.DisplayName}\": the invocation does not match the method"
                + (host.Params.ChecksConformance ? "" : " (its conformance is not checked: --conformance-checking off, ISO §2023:4.2.2)")
                + $", {NothingLocated(elsewhere)} ("
                + $"{ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR7b", "§2023:14.9.23.4 GR7b; §2023:9.3.6 6)", y2014: "§2014:14.9.22.3 GR7b; §2014:9.3.6 6)")}): {why}");
        }
        if (!ParameterConformance.ArgumentCountConforms(formals, argCtxs.Count, f => f.Optional))
            Unmatched($"the invocation has {argCtxs.Count} argument(s) and the method {formals.Count} formal parameter(s), of which "
                + "only trailing OPTIONAL ones may be omitted (ISO §2023:9.3.6 match rule 1)", elsewhere: _resolvedByObject && argCtxs.Count <= formals.Count);
        // §2023:14.9.23.4 GR7a: identifier-1 and the arguments "are evaluated … at the beginning of the execution of the INVOKE statement", left to
        // right (§2023:14.6.4 GR7): one that crosses by value is held against a later one's activation.
        var order = host.OperandOrder.Operands(identificationStep: true);
        if (receiver is not null) order.Item(() => receiver);
        var args = new List<BoundInvokeArg>(formals.Count);
        bool argumentRefused = false;
        for (int i = 0; i < argCtxs.Count; i++)
        {
            var before = host.Window.Mark;
            if (OoBindInvocationArg(argCtxs[i], formals[i], m.DisplayName, site.Verb, invokedWith) is not { } a)
            {
                argumentRefused = true;   // the arguments beside it and the RETURNING item report their own faults
                continue;
            }
            int at = args.Count;
            args.Add(a);
            if (a.WriteBack) order.Identified(before, a.Source);
            else order.Bound(before, a.Source ?? a.ContentExpr ?? (object?)a.ContentBool, h => args[at] = a with
            {
                Source = a.Source is { } source ? h.Item(source) : null,
                ContentExpr = a.ContentExpr is { } expr ? h.Expr(expr) : null,
                ContentBool = a.ContentBool is { } boolean ? h.Boolean(boolean) : null,
            });
        }
        if (argumentRefused)
        {
            if (site.ReturningRef is { } returningBeside) _ = host.Expr.ResolveReceiving(returningBeside);
            return BoundRejected.Reported(ctx.Edition);
        }
        order.Settle();
        // The trailing omitted arguments (§2023:14.9.23.4 GR9 — "or a trailing argument is omitted"): each takes its
        // positional slot explicitly, so the emitter renders one argument pair per formal and never infers arity.
        for (int i = argCtxs.Count; i < formals.Count; i++)
            args.Add(OmittedArg(formals[i].Item));

        // ── RETURNING pairing + conformance (GR8; §2023:14.8.3; the deep-dive signature-check edge case:
        // BOTH mismatch directions are compile-time diagnostics) ──
        var retRef = site.ReturningRef;
        Place? retPlace = null;
        Place? returningVia = null;
        // ⛔ THE INLINE FORM'S RETURNING ITEM IS THE §2023:8.4.3.4.4 GR1 b)/c) TEMPORARY, not a written
        // identifier: "temp-identifier has the same description, class, and category as the RETURNING
        // parameter in the specification of the method identified by literal-1", and it "is a temporary item
        // that exists for the purpose of effecting the inline invocation in this way and for no other
        // purpose". Cloning the method's own RETURNING item is what makes the delivery an IDENTITY crossing,
        // so §2023:14.8.3.3's conformance check below has nothing to reject and is correctly skipped.
        if (site.ReturningImplicit)
        {
            if (m.Binding!.Returning is not { } retModel)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationNoReturning,
                    $"the inline method invocation of \"{m.DisplayName}\": the method's procedure division header "
                    + "declares no RETURNING item, so there is no temporary data item for the invocation to "
                    + $"reference ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.4", "§2023:8.4.3.4.1", y2014: "§2014:8.4.2.4")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.4.3 GR1 b)", "§2023:8.4.3.4.4 GR1 b)", y2014: "§2014:8.4.2.4.3 GR1 b)")})");
            }
            if (retModel.IsAnyLength)
            {
                // §2002:8.4.2.4.2 SR4 bans ANY LENGTH alone; the ACTIVE-CLASS half is the 2014 addition.
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                    $"the inline method invocation of \"{m.DisplayName}\": the data item referenced in the "
                    + "RETURNING phrase of the invoked method's procedure division header shall not be "
                    + InlineReturningShapeRule(ctx.Edition.Edition));
            }
            if (!ctx.Edition.Edition.InlineInvocationMayReturnActiveClass && retModel.Pic is { Category: PicCategory.ObjectReference, ObjectRef: { Kind: ObjectRefKind.ActiveClass } })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InlineInvocationReturningShape,
                    $"the inline method invocation of \"{m.DisplayName}\": the invoked method's RETURNING item is "
                    + $"described with the ACTIVE-CLASS phrase ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:8.4.2.4.2 SR4", "§2023:8.4.3.4.3 SR4")})");
            }
            var temp = ctx.Data.Temps.ForInvocation(retModel, m.Name, site.Written);
            if (ctx.Refs.Places.ResolveItem(temp) is not { } tempPlace)
                return new BoundUnsupported($"the inline method invocation of \"{m.DisplayName}\" (result temporary)");
            site.ImplicitReturningPlace = tempPlace;
            return Identified(new BoundInvoke(form, null, order.Of(receiver), m.ClrName, tempPlace, args, m.Binding!.Returning,
                m.ProfileOwnerClrName, m) { InvocationNoMatch = invocationNoMatch });
        }
        if (retRef is not null && m.Binding!.Returning is null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                $"{site.Verb} \"{m.DisplayName}\" RETURNING: the method declares no RETURNING item ({InvokeReturningRule} / "
                + $"{ConformanceChapter.Of(ctx.Edition.Edition).Returning} — nothing to deliver)");
        }
        if (retRef is null && m.Binding!.Returning is not null)
        {
            if (host.Params.ChecksConformance)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                    $"INVOKE \"{m.DisplayName}\": the method declares a RETURNING item ('{m.Binding!.Returning.DisplayName}') — "
                    + $"the INVOKE must specify RETURNING to receive it ({InvokeReturningRule})");
            Unmatched($"the method declares a RETURNING item ('{m.Binding!.Returning.DisplayName}') and the invocation specifies none "
                + "(ISO §2023:9.3.6 match rule 1)", elsewhere: _resolvedByObject);
        }
        if (retRef is not null)
        {
            if (OoResolveReturning(retRef, m.DisplayName) is not { } rp) return BoundRejected.Reported(ctx.Edition);
            // §2023:14.8.3.3 — the ONE returning-item half of §2023:14.8.3, shared with the Format-2 CALL
            // (ParameterConformance.ReturningConformanceReason): an object reference conforms "as if
            // a SET statement were performed" (rule 1; rule 2's ACTIVE-CLASS sender is described by the INVOCATION),
            // everything else keeps the strict description check.
            using var atReturning = ctx.Edition.At(retRef);
            string? rerr = host.Params.ReturningConformanceViolation(m.Binding!.Returning!, rp, invokedWith);
            if (rerr is not null && host.Params.ChecksConformance)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeArgumentNotConforming,
                    $"INVOKE \"{m.DisplayName}\" RETURNING '{WrittenSource.Of(retRef)}': {rerr} "
                    + $"({EditionInfo.Designated(ConformanceChapter.Of(ctx.Edition.Edition).ReturningElementary)} returning-item conformance)");
            }
            string? returningNoMatch = ReturningMatchViolation(m.Binding!.Returning!, rp, invokedWith);
            if (matches && returningNoMatch is not null)
                Unmatched(returningNoMatch, elsewhere: _resolvedByObject);
            retPlace = rp;
            // ⛔ A RETURNING ITEM THAT MATCHES BUT DOES NOT CONFORM (kb/Work PB7521) — compiled only under --conformance-checking off — has no
            // §2023:14.8.3.3 delivery: that rule's delivery is the identity of two items of one description. The relation the standard does state
            // between the two is §2023:9.3.6 rule 7's: the method's returning item "may be a sending item in a MOVE statement" with identifier-4 as
            // the receiver, so the result is received into a temporary of the method's own description (§2023:8.4.3.4.4 GR1's inline temporary)
            // and MOVEd to identifier-4 (docs/conformance/D-NONCONFORMING-ACTIVATION). COBOL-2002 binds by name and asks no match (§2002:9.3.5),
            // so every nonconforming elementary pair is delivered that way. A reference-modified receiver is an elementary item whatever it windows.
            if (rerr is not null && (returningNoMatch is null || !matches) && !m.Binding!.Returning!.IsGroup && (rp is RefModPlace || !rp.Item.IsGroup)
                && m.Binding!.Returning!.Pic is not { Category: PicCategory.ObjectReference }
                && ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForInvocation(m.Binding!.Returning!, m.Name, m.Binding!.Returning!.DisplayName)) is { } via)
                returningVia = via;
        }
        return Identified(new BoundInvoke(form, null, order.Of(receiver), m.ClrName, retPlace, args, m.Binding!.Returning, m.ProfileOwnerClrName, m)
            { InvocationNoMatch = invocationNoMatch, ReturningVia = returningVia });
    }

    /// <summary>§2023:9.3.6 match rules 6 and 7 for a typed invocation: the method's returning item <paramref name="sending"/> "may be a
    /// sending item in a SET statement" (rule 6, an object reference, pointer or index receiver) or "in a MOVE statement" (rule 7) with
    /// the invocation's <paramref name="receiving"/> as the receiver. Two object references take the SET relation the conformance asks
    /// (<see cref="OoConformance.ObjectRefAssignmentMismatch"/>) with an ACTIVE-CLASS sender described by the invocation
    /// (<see cref="OoConformance.ReturningSender"/>, §2023:14.8.3.3 rule 2), which a static description cannot carry; every other pair
    /// takes the descriptions the universal switch compares at run time (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.ReturningMatches"/>).
    /// Null when the returning items match, else the reason.</summary>
    private string? ReturningMatchViolation(DataItem sending, Place receiving, ObjectRefDescriptor invokedWith)
    {
        const string Rule = "(ISO §2023:9.3.6 match rules 6 and 7)";
        if (ActivationDescriptions.EitherRefused(sending, receiving.Item)) return null;
        if (sending.Pic is { Category: PicCategory.ObjectReference } sendPic
            && receiving.Item.Pic is { Category: PicCategory.ObjectReference } recvPic)
            return host.OoClasses is { } classes
                   && OoConformance.ObjectRefAssignmentMismatch(classes,
                       OoConformance.ReturningSender(sendPic.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith),
                       recvPic.ObjectRef ?? ObjectRefDescriptor.Universal, OoConformance.SetRules(ctx.Edition.Edition)) is { } why
                ? $"the method's returning item may not be the sending item of a SET statement with the invocation's returning item as "
                  + $"the receiving item: {why} {Rule}"
                : null;
        return ActivationDescriptions.OfPlace(receiving, host.OoClasses) is { } r
               && ActivationDescriptions.Of(sending, host.OoClasses) is { } d
               && !WiseOwl.Cobol.Runtime.ActivationMatch.ReturningMatches(r, d)
            ? $"the method's returning item ({d}) may not be the sending item of the SET or MOVE statement with the invocation's "
              + $"returning item ({r}) as the receiving item {Rule}"
            : null;
    }

    /// <summary>The INVOKE general rule that places the method's result into identifier-4 (§2023:14.9.23.4 GR8), as the edition in
    /// force numbers it; COBOL-85 has no INVOKE statement, so COBOL-2002's number stands there.</summary>
    private string InvokeReturningRule =>
        ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR8", "§2023:14.9.23.4 GR8", "§2014:14.9.22.3 GR8");

    /// <summary>⛔ THE ONE RESOLUTION OF AN INVOKE'S RETURNING OPERAND (identifier-4), which the typed, the universal and the NULL receiver share: the
    /// receiving chokepoint (<see cref="ExpressionBinder.ResolveReceiving"/>) and then <see cref="OoScreenReturning"/>'s SR11 and SR12. Null having
    /// reported: the chokepoint returns null only once it has reported (kb/Work PB1030), so a refused operand draws its one diagnostic and never a
    /// second one that names no rule (kb/Work PB6340).</summary>
    private Place? OoResolveReturning(Core.DataReferenceContext retRef, string? methodName) =>
        host.Expr.ResolveReceiving(retRef) is { } rp && OoScreenReturning(rp, retRef, methodName) ? rp : null;

    /// <summary>ISO §2023:14.9.23.3 SR11 and SR12 over a RESOLVED RETURNING item (identifier-4) — through the typed and the
    /// universal receiver alike, which is why it is one helper: identifier-4 "shall reference a data
    /// item defined in the file, working-storage, local-storage, or linkage section" (a report's PAGE-COUNTER was
    /// accepted), and a bit data item shall be byte-aligned (a misaligned one crossed). Both screens are the ones
    /// CALL's SR7/SR8 ask, from <see cref="ParameterConformance"/>. False having reported.</summary>
    private bool OoScreenReturning(Place rp, Core.DataReferenceContext retRef, string? methodName)
    {
        using var atItem = ctx.Edition.At(retRef);
        string subject = methodName is null ? "INVOKE RETURNING item" : $"INVOKE \"{methodName}\" RETURNING item";
        if (!host.Params.ScreenSection(rp, retRef, DiagnosticCatalog.InvokeOperandSection, subject,
                StorageSectionRule.InvokeReturning(ctx.Edition.Edition), addressAdmitted: false))
            return false;
        if (BitLayout.IsBitItem(rp.Item))
            host.Params.ScreenBitAlignment(rp, DiagnosticCatalog.InvokeBitAlignment, subject, BitAlignmentStatement.Invoke);
        return ActiveClassSubordinateAdmitted(rp, subject);
    }

    /// <summary>⛔ ISO §2023:14.9.23.3 SR13, ITS OWN SCREEN: "If Identifier-3, identifier-4, or identifier-5
    /// references a group item, there shall not be an item subordinate to that group item that is an object reference
    /// described with the ACTIVE-CLASS phrase." Asked of every INVOKE operand the rule names — a BY REFERENCE
    /// (identifier-3) or BY CONTENT (identifier-5) argument, typed or universal, and the RETURNING item (identifier-4,
    /// through <see cref="OoScreenReturning"/>) — before any conformance question. Nothing asked it before: such a group
    /// was refused only because the crossing has no character image for a group with an object leaf (the Tier-C
    /// reason), which named the wrong rule and would have turned into a silent acceptance the moment the carrier learned
    /// to cross a strongly-typed group (§2023:13.18.60.3 confines a subordinate object reference to one). False having
    /// reported.</summary>
    private bool ActiveClassSubordinateAdmitted(Place p, string subject)
    {
        // The group and its subordinates through the ONE readers a level-66 alias answers too
        // (a no-THROUGH alias of such a group has its attributes, §2023:13.18.45.4 GR1, so asking IsGroup over the
        // alias's own entry, which has no Children, would admit it).
        if (p.DescribedItem is not { } g || !ItemCategory.IsGroupItem(g)) return true;
        if (DataItem.SubordinatesOf(g).FirstOrDefault(d => d.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass })
            is not { } leaf)
            return true;
        ctx.Edition.Error(DiagnosticCatalog.InvokeActiveClassSubordinate,
            $"{subject} '{(p.DenotedItem ?? g).DisplayName}' is a group item with the subordinate object reference '{leaf.DisplayName}' "
            + "described with the ACTIVE-CLASS phrase (ISO §2023:14.9.23.3 SR13: \"there shall not be an item subordinate "
            + "to that group item that is an object reference described with the ACTIVE-CLASS phrase\")");
        return false;
    }

    /// <summary>A literal-2, boolean or arithmetic-expression argument as the shared §2023:14.8.2.3.3 verdict reads one — a BY
    /// CONTENT value with no storage (<see cref="ParameterConformance.ContentConformanceReason"/>). A boolean value rides <see cref="BoundCallArg.ContentBool"/> beside a null <paramref name="value"/>.</summary>
    private static BoundCallArg LiteralArg(BoundOperand? value) => new(WiseOwl.Cobol.Runtime.CobolPassMode.Content, null, value);

    /// <summary>An omitted argument's slot — spelled OMITTED or trailing-omitted; no source, no
    /// write-back (§2023:14.9.23.4 GR9: the omitted-argument condition is true in the invoked method).</summary>
    private static BoundInvokeArg OmittedArg(DataItem formal) =>
        new(formal, null, null, null, WriteBack: false) { Omitted = true, MatchesExactly = true };   // §2023:9.3.6 rules 3 b), 4 b), 5 b)

    /// <summary>Bind ONE INVOKE argument against its positional formal — the conformance RULE is selected
    /// by the EFFECTIVE passing mode (§2023:14.9.23.4 GR6): BY REFERENCE takes §2023:14.8.2.3.2 strict identity (with
    /// the §2023:14.8.2.2 rule-1 group-prefix allowance); BY CONTENT — explicit, the §2023:14.9.23.3 SR 10 object-data
    /// auto-CONTENT, and every literal — takes §2023:14.8.2.3.3: COMPUTE rules for a numeric formal (any numeric
    /// argument), SET rules for an object-reference formal (widening), MOVE rules otherwise. A
    /// reference-modified argument conforms by the description of the unique data item it is (docs/conformance D-RM1). Null on a diagnostic.</summary>
    private BoundInvokeArg? OoBindInvocationArg(InvocationArg arg, OoFormal oof, string methodName,
                                                string verb, ObjectRefDescriptor invokedWith)
    {
        using var atArgument = ctx.Edition.At(arg.Written);
        var formal = oof.Item;
        void Err(string msg) => ctx.Edition.Error(DiagnosticCatalog.InvokeArgumentNotConforming, $"{verb} \"{methodName}\": {msg}");
        string ContentRefusal(string argument, string why) => $"BY CONTENT argument '{argument}' does not conform to formal '{formal.DisplayName}': {why} "
            + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1 via §2002:14.8.22.2 SR5c", "§2023:14.8.2 via §2023:14.9.23.3 SR5c", y2014: "§2014:14.8.1 via §2014:14.9.22.2 SR5c")})";
        // ⛔ AN ARGUMENT THAT DOES NOT MATCH IS NEVER BOUND TO THE METHOD (kb/Work PB7491, PB7520): the statement compiles, the method is
        // never located (§2023:14.9.23.4 GR7b, §2023:9.3.6 6)), and the INVOKE raises EC-OO-METHOD when it runs, with the checking on or off.
        BoundInvokeArg Located(BoundInvokeArg bound, ArgumentVerdict verdict, string shown)
        {
            bound = bound with { OfOtherKind = verdict.OfOtherKind, MatchingLength = verdict.MatchingLength, ByName = verdict.ByName };
            bound = bound with { ConvertedForOtherKind = OtherKindOf(bound, oof) };
            if (verdict.NoMatch is not { } noMatch) return bound with { MatchesExactly = bound.WriteBack || verdict.Exact, Truncated = verdict.Truncated };
            ctx.Edition.Warning(DiagnosticCatalog.InvokeArgumentNeverMatches,
                $"{verb} \"{methodName}\": USING argument '{shown}' "
                + (host.Params.ChecksConformance
                    ? $"conforms to formal parameter '{formal.DisplayName}' but does not match it"
                    : $"does not match formal parameter '{formal.DisplayName}' (its conformance is not checked: "
                      + "--conformance-checking off, ISO §2023:4.2.2)")
                + $", {NothingLocated(_resolvedByObject)} "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.22.3 GR7b", "§2023:14.9.23.4 GR7b; §2023:9.3.6 6)", y2014: "§2014:14.9.22.3 GR7b; §2014:9.3.6 6)")}): {noMatch}"
                + (!bound.WriteBack ? ""
                    : formal.IsPlainGroup ? $" — '{formal.DisplayName}' is a group: describe it as the elementary item the argument is or with the ANY LENGTH "
                        + "clause, or pass the argument BY CONTENT"
                    : " — describe the argument and the formal parameter alike, or pass the argument BY CONTENT"));
            return bound with { NoMatch = noMatch };
        }

        if (arg.Omitted)
        {
            // §2023:14.9.23.2's `[BY REFERENCE] { identifier-3 | OMITTED }` and §2023:8.4.3.4.2's argument brace.
            // §2023:14.9.23.3 SR18: "If an OMITTED phrase is specified, an OPTIONAL phrase shall be specified for
            // the corresponding formal parameter in the procedure division header." Past that there is nothing to
            // conform — §2023:9.3.6 match rule 3 b): "No further checking is performed on this parameter".
            if (!oof.Optional)
            {
                ctx.Edition.Error(DiagnosticCatalog.InvokeOmittedNeedsOptional,
                    $"{verb} \"{methodName}\": the OMITTED argument corresponds to formal parameter "
                    + $"'{formal.DisplayName}', which the method's procedure division header does not describe with "
                    + "the OPTIONAL phrase (ISO §2023:14.9.23.3 SR18)");
                return null;
            }
            return OmittedArg(formal);
        }
        // ⛔ THE PASSING MODE OF THE ARGUMENT IS THE FORMAL'S WHEN THE FORMAL IS BY VALUE.
        // §2023:14.9.23.3 SR5a: "If a BY CONTENT or BY REFERENCE phrase is specified for an argument, a BY REFERENCE phrase
        // shall be specified or implied for the corresponding formal parameter"; b): "If a BY VALUE phrase is specified for
        // an argument, a BY VALUE phrase shall be specified or implied for the corresponding formal parameter"; and
        // §2023:14.9.23.4 GR6b: "When the BY VALUE phrase is specified or implied for the corresponding formal parameter, BY
        // VALUE is assumed" for a keyword-less argument. A BY VALUE argument is a detached sending value — §2023:14.8.2.3.3's
        // regime ("passed by content or by value": COMPUTE / SET / MOVE rules) — so below it takes the BY CONTENT arms
        // with its own two screens: SR16 (a literal) and SR15 (an identifier's class).
        bool byValue = oof.ByValue;
        if (arg.ByValueWritten || byValue)
        {
            // SR16: "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase,
            // literal-2 shall be a numeric literal" — CALL's SR23 word for word, so it is asked of THE ONE
            // predicate: a numeric literal, ZERO without ALL (§2023:8.3.3.6.3 SR1a), or NULL,
            // which is identifier-5 rather than literal-2 (§2023:8.4.3.1.3 SR7) and whose class §2023:14.9.23.3 SR15 admits.
            if (arg.Literal is { } byValueLit && !CallBinder.ByValueLiteralAdmitted(byValueLit))
            {
                ReportByValueLiteral($"{verb} \"{methodName}\"", ConcatFolder.Spelling(byValueLit));
                return null;
            }
            if (arg.ByValueWritten && !byValue)
            {
                Err($"BY VALUE argument for formal '{formal.DisplayName}': the corresponding formal parameter is "
                    + $"BY REFERENCE (ISO {InvokeSyntaxRule("SR5b")})");
                return null;
            }
            if (byValue && (arg.ByReferenceWritten || arg.ByContentWritten))
            {
                Err($"{(arg.ByReferenceWritten ? "BY REFERENCE" : "BY CONTENT")} argument for formal '{formal.DisplayName}': "
                    + $"the corresponding formal parameter is BY VALUE (ISO {InvokeSyntaxRule("SR5a")})");
                return null;
            }
            byValue = true;
        }

        // ⛔ AN ADDRESS-IDENTIFIER ARGUMENT (the INVOKE twin of the CALL arm). §2023:14.9.23.3 SR9:
        // "Identifier-3 shall be an address-identifier or shall reference a data item defined in the file,
        // working-storage, local-storage, or linkage section"; SR19: "If identifier-3 references an
        // address-identifier, identifier-3 is a sending operand" — so whatever phrase was written it crosses as a
        // detached pointer VALUE and never writes back (§2023:8.4.3.11.3 SR5 / §2023:8.4.3.13.3 SR4 withhold the receiving
        // role). SR5 c) applies "14.8.2, Parameters", whose class-pointer law is the ONE verdict the CALL argument
        // reads (PtrBinder.AddressConformanceReason).
        if (arg.Address is { } addrCtx)
        {
            if (host.AddressId.BindAddressIdentifier(addrCtx, verb + " USING") is not { } ao) return null;
            // The conformance regime is the passing mode's (§2023:14.8.2.3.2 BY REFERENCE, §2023:14.8.2.3.3 BY CONTENT / BY VALUE): the
            // formal's BY VALUE or a written BY CONTENT is a sending value; a written or implied BY REFERENCE is §2023:14.8.2.3.2's.
            var addressMode = byValue ? CobolPassMode.Value : arg.ByContentWritten ? CobolPassMode.Content : CobolPassMode.Reference;
            if (host.Params.ChecksConformance && host.Ptr.AddressConformanceReason(formal, ao, addressMode) is { } awhy)
            {
                Err($"USING argument '{ao.Written}' does not conform to "
                    + $"formal parameter '{formal.DisplayName}': {awhy}");
                return null;
            }
            return new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
            {
                Address = ao,
                ByName = OfAnotherSignature(new BoundCallArg(addressMode, null, null) { Address = ao }, byValue),
                MatchesExactly = addressMode is CobolPassMode.Reference || SameDescription(oof,
                    new BoundCallArg(addressMode, null, null) { Address = ao }),
            };
        }

        // ⛔ SELF IS AN IDENTIFIER-5. §2023:8.4.3.8 makes it an identifier format whose only role bar is
        // that it is not a receiving operand, so `USING [BY CONTENT] SELF` passes the containing method's object BY
        // CONTENT (it is in no DATA DIVISION section — GR6 a) 2.). An object-reference formal takes it "as if a SET
        // statement were performed" (§2023:14.8.2.3.3), i.e. by the SAME SELF-sender rules SET Format 5 applies
        // (SelfSenderRefusals).
        if (arg.Self)
        {
            if (RefuseUnreservedPredefinedObject(arg.Arith?.Start, isSuper: false)) return null;
            if (host.OoCurrentClass is not { } selfClass)
            {
                using var atWord = ctx.Edition.At(arg.Arith?.Start);   // SR1 is about the SELF word
                Err("SELF is defined only within a method definition (ISO §2023:8.4.3.8.3 SR1)");
                return null;
            }
            if (formal.Pic is not { Category: PicCategory.ObjectReference })
            {
                Err($"SELF is an object reference and formal '{formal.DisplayName}' is not one — an object-reference "
                    + $"argument conforms by the SET rules ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")})");
                return null;
            }
            bool selfConforms = true;
            // An ACTIVE-CLASS formal takes SELF only by §2023:14.8.2.3.3 alternative 1) — invoked through ACTIVE-CLASS
            // (SELF, SUPER or an ACTIVE-CLASS reference); alternative 2)'s receiver is described ONLY, and §2023:14.9.39.3
            // SR12 c)1. admits no SELF sender into one.
            if (formal.Pic.ObjectRef is { Kind: ObjectRefKind.ActiveClass }
                && !OoConformance.InvokedThroughActiveClass(invokedWith))
            {
                Err($"SELF for ACTIVE-CLASS formal '{formal.DisplayName}': the method is invoked with "
                    + $"{invokedWith.Spelled}, not with SELF, SUPER or an ACTIVE-CLASS reference, and the other "
                    + $"alternative's receiver is described ONLY, which admits no SELF sender ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")}; "
                    + $"{OoConformance.SetRules(ctx.Edition.Edition)} SR12c.1)");
                selfConforms = false;
            }
            foreach (string why in SelfSenderRefusals(formal.Pic.ObjectRef ?? ObjectRefDescriptor.Universal, selfClass))
            {
                Err($"SELF for formal '{formal.DisplayName}': {why} (the SET rules, {ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")})");
                selfConforms = false;
            }
            return selfConforms
                ? new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                    {
                        SelfObject = true, MatchesExactly = formal.Pic.ObjectRef is { Kind: ObjectRefKind.ActiveClass, Factory: false },
                        ByName = _resolvedByObject && ActivationDescriptions.OfObjectReference(selfClass.ActiveClass(host.OoInFactory), host.OoClasses) is var self
                            ? new(self, self, null, null, byValue ? CobolPassMode.Value : CobolPassMode.Content) : null,
                    }
                : null;
        }

        bool explicitReference = arg.ByReferenceWritten;
        // ⛔ A BARE ARGUMENT OF THE INLINE FORM IS BY CONTENT, AND THAT IS THE GENERAL FORMAT SPEAKING.
        // §2023:8.4.3.4.2 prints NO passing phrase at all, and §2023:8.4.3.4.4 GR1 makes the arguments those of
        // `INVOKE … USING arguments`, so §2023:14.9.23.4 GR6 decides — the same default an INVOKE's bare
        // argument takes. `Expression` marks the shapes that have no storage to write back to
        // (§2023:14.9.23.3 SR9 confines BY REFERENCE to an identifier).
        bool explicitContent = arg.ByContentWritten || byValue;   // a BY VALUE argument is a detached value (GR6 b))
        // An operand that survives the reductions below as an EXPRESSION has no storage, so §2023:14.9.23.3 SR9
        // cannot be met and GR6 a)2 assumes BY CONTENT. Both readers set `arg.Expression` alike: a keyword-less INVOKE
        // argument and an inline argument that is neither an identifier, a literal, an address-identifier, SELF nor
        // OMITTED (InvocationArg; a phrase-written INVOKE argument says its own mode, so it is false there).
        bool impliedContent = arg.Expression && !arg.ByValueWritten;

        // ── ONE OPERAND, FOUR CHANNELS — resolved ONCE, here (ISO §2023:14.9.23.2 BY CONTENT: `arithmetic-
        // expression-1 | boolean-expression-1 | identifier-5 | literal-2`) ──────────────────────────────────
        // ⛔ THE PARSE NODE AN OPERAND LANDS IN IS NOT ITS MEANING.
        // `arithmeticExpression` SUBSUMES `dataReference` and every numeric literal, so a sole one is recovered from
        // it. A grouping parenthesis is not crossed: `(3)` stays arithmetic-expression-1.
        // §2023:14.9.23.4 GR4 is §2023:14.9.4.4 GR8's sentence, and both are asked of the ONE reduction.
        var (_, nonNumCtx, soleNum, soleRef, boolCtx, arithCtx) = arg.Reduced;
        BoundNumericLiteral? writtenLit = arg.Literal?.numericLiteral() is { } numericLit ? host.Expr.NumericLiteralOperand(numericLit.GetText()) : null;
        // A SOLE numeric literal is a literal wherever it parsed. The grammar's own `literal` alternative wins
        // it when the boolean/arithmetic arms are not taken, and the two paths must agree: the literal arm
        // admits an unsigned integer into an ALPHANUMERIC formal by the MOVE rules, which the expression arm
        // (§2023:14.8.2.3.3 rule 2a, category-numeric formals only) correctly does not.
        if (writtenLit is null && soleNum is not null)
        {
            writtenLit = host.Expr.NumericLiteralOperand(soleNum);
            arithCtx = null;
        }

        // ⛔ THE IDENTIFIER CASE IS RECOVERED HERE, NOT IN THE GRAMMAR. BY CONTENT's operand
        // list admits an arithmetic expression, and `arithmeticExpression` SUBSUMES `dataReference` — so a bare
        // `BY CONTENT A` now arrives as an expression, and routing it to the expression arm would silently drop
        // the §2023:14.9.23.3 SR9/SR10 object-data rules, the §2023:14.8.2.3.2 conformance check and the ref-mod handling
        // that only the identifier arm performs. The grammar cannot express "a reference, unless it is part of
        // an expression"; the binder can, through the SAME sole-reference reduction ConditionBinder and
        // IntrinsicBinder already use (feedback_one_rule_one_place — that helper is now shared, not re-copied).
        var dref = soleRef;
        // A function-identifier written without the word FUNCTION (§2023:8.4.3.2.3 SR2) parses as a data reference and is the function: a
        // sending operand (SR1) that takes the function arm below, BY CONTENT when no phrase is written (§2023:14.9.23.4 GR6a.2). Under a
        // written BY REFERENCE it stays identifier-3, which the receiving chokepoint refuses.
        bool soleFunction = SoleOperand.FunctionCall(arithCtx) is not null;
        if (dref is not null && !explicitReference && host.Intrinsic.IsKeywordOmittedFunction(dref))
            (dref, soleFunction, impliedContent) = (null, true, !arg.ByValueWritten);
        // ⛔ A CONSTANT-NAME IS LITERAL-2, NEVER AN IDENTIFIER. ISO §2023:13.10.3 SR2: "constant-name-1
        // may be used anywhere that a format specifies a literal of the class and category of constant-name-1", and
        // §2023:14.9.23.2's BY CONTENT branch specifies literal-2 — so a bare or BY CONTENT constant-name is literal-2,
        // passed BY CONTENT (GR6 a) 2.: a literal never meets SR9). It is not read as an identifier: bare, the
        // receiving chokepoint would refuse it as a receiving operand; under BY CONTENT the sending resolver, which knows
        // no constant-names, would answer "not defined". Only an EXPLICIT BY REFERENCE keeps it identifier-3 — the one
        // branch whose operand is identifier-3 or OMITTED — and the receiving chokepoint's §2023:13.10.4 GR1 refusal is
        // then the right verdict. A symbolic-character is literal-2 the same way — a figurative constant (§2023:12.3.7.4
        // GR11 a)), which "may be used whenever 'literal' appears in a format" (§2023:8.3.3.6.3 SR1) — and both are asked of
        // the ONE alias resolution (the symbolic-character does not fall to the sending resolver, which would answer "not defined").
        // A COUNTER REGISTER is identifier-5: §2023:8.4.3.15.3 SR1 lets PAGE-COUNTER and LINE-COUNTER stand "in any context where an integer
        // data item may appear", no section defines one, so SR9 is not met and GR6 a)2 assumes BY CONTENT, and no program storage holds
        // it, so its VALUE crosses (the expression arm below). An explicit BY REFERENCE is SR9's to refuse.
        BoundComputedOperand? registerValue = null;
        if (dref is not null && !explicitReference && host.Expr.SendingRegisterOperand(dref) is { } register)
        {
            if (register is not BoundComputedOperand counter) return null;   // reported there
            registerValue = counter;
            dref = null;
            arithCtx = null;
        }
        BoundOperand? literal2 = null;
        string? constantName = null;
        if (dref is not null && !explicitReference && host.Expr.LiteralAliasOf(dref) is { } alias)
        {
            // §2023:14.9.23.3 SR16 — "If literal-2 or its corresponding formal parameter is specified with the BY VALUE
            // phrase, literal-2 shall be a numeric literal" — asked of the literal the alias stands for, as the
            // written literal is asked above (only a numeric constant-name satisfies it).
            if (byValue && !alias.IsNumeric)
            {
                ReportByValueLiteral($"{verb} \"{methodName}\"", $"{alias.Word} (the {alias.Described})");
                return null;
            }
            literal2 = host.Expr.AliasOperand(alias);
            constantName = dref.GetText();
            dref = null;
            arithCtx = null;
        }
        // ⛔ AN INLINE METHOD INVOCATION IS AN IDENTIFIER, NOT AN EXPRESSION — the SAME lesson as the
        // sole-dataReference recovery on the line above, one identifier format later.
        // §2023:8.4.3.4.1: "Inline method invocation references a temporary data item returned from invocation of
        // a method", and §2023:8.4.3.1.2 Format 4 makes it an identifier-2 of §2023:14.9.23.2's argument list, never
        // arithmetic-expression-1. Left to parse alone it reaches the expression arm below, whose rule is
        // §2023:14.8.2.3.3 rule 2a ("the same as for a COMPUTE statement") — category-numeric formals only — so
        // `O :: "ECHO" (O :: "GETNAME")` into a PIC X formal was REFUSED as legal source. Recovered here it
        // takes rule 2d's MOVE lane like any other identifier.
        // ⚠ IT IS STILL BY CONTENT, and that is GR6 a)2 rather than a convenience: §2023:8.4.3.4.4 GR1c makes
        // the referenced item "a temporary item that exists for the purpose of effecting the inline
        // invocation in this way and for no other purpose", which is NOT "a data item defined in the file,
        // working-storage, local-storage, or linkage section" — so §2023:14.9.23.3 SR9 is not met and GR6 a)2
        // assumes BY CONTENT.
        // An object-view (Format 5) is the same shape — an identifier referencing a temporary item (§2023:8.4.3.5.4 GR1) —
        // and crosses the same way; SUPER is refused there by §2023:8.4.3.8.3 SR3 (SELF was taken above).
        Place? inlinePlace = null;
        if (dref is null && SoleOperand.OoIdentifier(arithCtx) is { } soleInline)
        {
            if (OoBindOoIdentifier(soleInline) is not BoundNumRef inlineRef) return null;   // reported there
            inlinePlace = inlineRef.Place;
        }
        // ⛔ A FUNCTION-IDENTIFIER IS AN IDENTIFIER TOO — the third shape of the same recovery.
        // §2023:8.4.3.1.2 Format 1 makes `FUNCTION f(…)` an identifier, and §2023:15.2 lets a function "be used anywhere a
        // sending data item of that class and category may be specified", so a sole function-identifier argument
        // is §2023:14.9.23.2's identifier-5, not arithmetic-expression-1. Left to parse alone it took the expression
        // arm below, whose rule is §2023:14.8.2.3.3 rule 2 a) — so `BY CONTENT FUNCTION TRIM(X)` into a PIC X formal
        // was REFUSED (COBOL0828, "requires a category-numeric formal") as legal source.
        // The lane is chosen the way §2023:14.8.2.3.3 rule 2 chooses it, by the FORMAL: a numeric formal is rule 2 a)'s
        // COMPUTE lane, which the expression arm already IS for a sole function (a COMPUTE with the function as
        // its only operand), so only a non-numeric formal is re-routed — to rule 2 d)'s MOVE lane, over the §2023:15.4
        // "temporary elementary data item" the ONE sending-value materializer provides (SendingValueTemp, the same
        // intermediate MOVE and EVALUATE use), whose store runs as a statement pre-op ahead of the activation.
        // BY CONTENT, like the inline temporary above: the §2023:15.4 item is not "a data item defined in the file,
        // working-storage, local-storage, or linkage section", so §2023:14.9.23.3 SR9 is not met and GR6 a)2 assumes it.
        string? foldedAlnum = null;
        BoundOperand? sentFunction = null;   // the function whose value an item of this formal's description holds
        if (dref is null && inlinePlace is null && formal.Pic?.Category is not PicCategory.Numeric
            && soleFunction && arithCtx is { } soleFn && host.SendingId.Temporary(soleFn) is { } fnOperand)
        {
            if (fnOperand is BoundOperandError) return null;                                        // reported there
            // A function the binder FOLDED to its value (FUNCTION LENGTH of a fixed-length item, …) has no
            // temporary to materialize — its value is a compile-time constant, so it crosses through the literal
            // arms below, whose conformance screen is rule 2 d)'s MOVE question, never the expression arm.
            if (fnOperand is BoundNumericLiteral foldedNum) { writtenLit = foldedNum; arithCtx = null; }
            else if (fnOperand is BoundStringLiteral { Category: PicCategory.Alphanumeric } foldedText)
            { foldedAlnum = foldedText.Value; arithCtx = null; }
            // ⛔ A NUMERIC-typed function takes the SAME lane. It does not stay on the expression arm,
            // which would refuse `BY CONTENT FUNCTION INTEGER(N)` into a PIC X formal as legal source. It is moved into an item of the
            // formal's description (SendingValueTemp.MaterializeFor), and rule 2 d)'s MOVE question is asked of the function by the ONE chain
            // (ParameterConformance.ContentConformanceReason → the relation's Table 16): an INTEGER function (§2023:15.2 GR5) conforms to an
            // alphanumeric formal and a NUMERIC one (item 4, the Noninteger row) does not — the answer
            // `MOVE FUNCTION f TO x` gets for the same pair.
            // A USER function's result IS a temporary data item (§2023:8.4.3.2.4 GR1) -- an object reference, a pointer, an
            // alphanumeric item -- so it crosses as that place, like the inline invocation above (not the
            // expression arm, where an object-reference formal would draw COBOL0828).
            else if (fnOperand is BoundFieldOperand { Place: { } resultTemp }) inlinePlace = resultTemp;
            else if (fnOperand is not BoundComputedOperand { Expr: BoundIntrinsicCall }) { }
            // ⛔ …EXCEPT A NUMERIC FUNCTION INTO A PLAIN-GROUP FORMAL: GR4's group move stores the digits of the
            // value (docs/CONFORMANCE.md D-B4), which the §2023:15.4 temporary's own text image ("-15", "-1.500") is not. The call stays on
            // the expression arm, whose value the emitter sends through the one group-move sender (StorageImage.GroupMoveSender).
            else if (fnOperand is BoundComputedOperand { IsNumericFunctionValue: true } && formal.IsPlainGroup) { }
            // ⛔ A NUMERIC FUNCTION'S VALUE IS MOVED INTO AN ITEM OF THE FORMAL'S DESCRIPTION (§2023:14.2.3 GR9), never into one the compiler chose: its value has no
            // description, and any chosen item would cut the digits a longer one has. Rule 2 d)'s question is asked of the function, not of that item. ⛔ An ANY LENGTH formal
            // describes no such item: its record is "a data item of the same category, usage, and length as the argument", so the call stays on the expression arm and the
            // emitter sends its value at its own length (ParameterRecord.OwnLength).
            else if (IntrinsicResultType.OperandCategory(fnOperand) is PicCategory.Numeric)
            {
                if (ContentArgumentVerdict(oof, LiteralArg(fnOperand)).Refusal is { } unfit) { Err(ContentRefusal(WrittenSource.Of(soleFn), unfit)); return null; }
                if (!formal.IsAnyLength)
                {
                    inlinePlace = host.SendingValue.MaterializeFor(fnOperand, formal, "invokearg");
                    sentFunction = fnOperand;
                }
            }
            else if (host.SendingValue.Materialize(fnOperand, "invokearg") is { } fnTemp) inlinePlace = fnTemp;
            else
            {
                Err($"BY CONTENT function-identifier argument '{WrittenSource.Of(soleFn)}' for formal "
                    + $"'{formal.DisplayName}': its returned value has no intermediate item to cross by");
                return null;
            }
        }
        if (dref is not null || inlinePlace is not null)
        {
            string argText = WrittenSource.Of(dref ?? (Antlr4.Runtime.ParserRuleContext)arithCtx!);   // as written — `FUNCTION NUMVAL("3.7")`, never run together
            // ⛔ THE MODE IS DECIDED BEFORE THE OPERAND IS RESOLVED, BECAUSE THE MODE DECIDES ITS ROLE.
            // An explicit BY REFERENCE argument is identifier-3, "a receiving operand" (§2023:14.9.23.3 SR20); an
            // explicit BY CONTENT one is identifier-5, "a sending operand" (SR21). A KEYWORD-LESS identifier is either,
            // and §2023:14.9.23.4 GR6a chooses: BY REFERENCE "if the argument meets the requirements of Syntax rules 9
            // and 10", BY CONTENT otherwise. That test is the ONE storage-section question CALL's GR9 a) asks too
            // (ParameterConformance.MeetsByReferenceRules): a data item of the file, working-storage, local-storage
            // or linkage section that is not factory/instance object data. It is answered BEFORE a receiving
            // resolution and for every data reference, so an OBJECT PROPERTY — §2023:8.4.3.9.4's conceptual temporary, in no
            // section — does not cross BY REFERENCE (the method's write would reach the property through its SET accessor),
            // and neither does a report's PAGE-COUNTER. An inline invocation's or a function's
            // temporary (above) fails SR9 the same way and is BY CONTENT already.
            bool bareMeetsSr9 = dref is not null && inlinePlace is null && !explicitReference && !explicitContent
                && host.Params.MeetsByReferenceRules(dref);
            bool byReference = explicitReference || bareMeetsSr9;
            if ((inlinePlace ?? (dref is null ? null
                    : byReference ? host.Expr.ResolveReceiving(dref)
                    : host.Expr.ResolveSending(dref).PlaceOrReported(ctx.Edition))) is not { } place)
            {
                // A data reference's null is already reported, by the resolver or the receiving chokepoint;
                // only an argument that is neither a reference nor an inline invocation reaches Err.
                if (dref is null)
                    Err($"USING argument '{argText}' is not resolvable to storage (or uses a reference "
                        + "form not yet carried across INVOKE)");
                return null;
            }
            // §2023:14.9.23.3 SR 10: object data (factory/instance WS) cannot cross BY REFERENCE — explicit
            // BY REFERENCE violates the rule; a BARE object-data identifier is assumed BY CONTENT (GR6a2, above).
            if (explicitReference && ctx.Data.Oo.IsObjectData(place.Item))
            {
                ReportObjectDataByReference($"{verb} \"{methodName}\"", argText, "pass it BY CONTENT");
                return null;
            }
            // SR9 over the resolved identifier-3 and SR12's byte-alignment proof — the screens CALL's SR3/SR6 run,
            // from the ONE ParameterConformance the CALL and function activations ask.
            if (byReference)
            {
                if (!host.Params.ScreenSection(place, dref!, DiagnosticCatalog.InvokeOperandSection,
                        $"{verb} \"{methodName}\" USING argument", StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                    return null;
                if (BitLayout.IsBitItem(place.Item))
                    host.Params.ScreenBitAlignment(place, DiagnosticCatalog.InvokeBitAlignment,
                        $"{verb} \"{methodName}\" USING argument", BitAlignmentStatement.Invoke);
            }

            // §2023:14.9.23.3 SR13 over identifier-3 / identifier-5, before any conformance question.
            if (!ActiveClassSubordinateAdmitted(place, $"{verb} \"{methodName}\" USING argument")) return null;
            // §2023:14.9.23.3 SR15 — a BY VALUE identifier-5's class, before any conformance question.
            if (byValue && !ByValueClassAdmitted(new BoundFieldOperand(place), argText, $"{verb} \"{methodName}\""))
                return null;
            // ⛔ BY REFERENCE: THE UNIVERSAL SWITCH'S TWO RELATIONS, ASKED AT COMPILE TIME (OO_DESIGN D6
            // item 6). A reference-modified operand is the unique data item §2023:8.4.3.3.4 GR5 / GR6
            // create, so it is described as itself (ActivationDescriptions.OfPlace), never as the
            // item it windows, and there is no second comparator for it here.
            if (byReference)
            {
                // ⛔ THE SUBOPTION SUPPRESSES THE REFUSAL, NEVER THE MATCH (kb/Work PB7520): §2023:4.2.2's suboption selects
                // "checking for violations of the set of conformance rules specified in 14.8.2" at compile time, while the
                // match locates the method at run time (§2023:14.9.23.4 GR7b, §2023:9.3.6), as the universal lane's does.
                var verdict = ByReferenceArgumentVerdict(place, oof, host.OoClasses, invokedWith,
                    OoConformance.SetRules(ctx.Edition.Edition), ctx.Edition.Edition,
                    ConformanceChapter.Of(ctx.Edition.Edition));
                if (host.Params.ChecksConformance && verdict.Refusal is { } why)
                {
                    Err($"USING argument '{argText}' does not conform to formal parameter "
                        + $"'{formal.DisplayName}' BY REFERENCE: {why}"
                        + (place is RefModPlace && !formal.IsGroup ? " — pass it BY CONTENT" : ""));
                    return null;
                }
                return Located(new BoundInvokeArg(formal, place, null, null, WriteBack: true),
                    WithMatchOfOtherKind(verdict, place, oof) with { ByName = PassedByReference(place) }, argText);
            }

            // Effective BY CONTENT (§2023:14.8.2.3.3 / §2023:14.8.2.2 SR2): the ONE activation entry CALL and a function ask too,
            // over the run-time relation — a reference-modified operand included, described as the unique
            // data item §2023:8.4.3.3.4 GR5 creates.
            var contentVerdict = ContentArgumentVerdict(oof,
                new BoundCallArg(WiseOwl.Cobol.Runtime.CobolPassMode.Content, place, null), invokedWith);
            if (contentVerdict.Refusal is { } cerr)
            {
                Err(ContentRefusal(argText, cerr));
                return null;
            }
            // §2023:14.8.2.3.3 rule 2a is "the same as for a COMPUTE statement", and a COMPUTE takes any numeric sender
            // in either direction: the INVOKE marshalling carries the fixed-point⇄float and float⇄float CONTENT
            // conversions (OoEmitter's float landing through FloatResultant).
            if (sentFunction is not null) contentVerdict = contentVerdict with { ByName = OfAnotherSignature(LiteralArg(sentFunction), byValue) };
            return Located(new BoundInvokeArg(formal, place, null, null, WriteBack: false, ByContent: true), contentVerdict,
                argText);
        }

        // ── BY CONTENT arithmetic-expression-1 (ISO §2023:14.9.23.2) ─────────────────────────────
        // The general format's BY CONTENT branch admits an arithmetic expression, and this arm is what makes
        // that true end to end. It is BY CONTENT by construction: §2023:14.9.23.3 SR9 confines BY REFERENCE to an
        // identifier, and an expression has no storage to write back to.
        // ── BY CONTENT boolean-expression-1 (ISO §2023:14.9.23.2) ────────────────────────────────
        // The third operand shape the BY CONTENT branch admits, and the ONE the BY VALUE branch does not — the
        // two phrases genuinely differ in the printed general format. It is its own VALUE channel (D-B1: a
        // '0'/'1' bit string, §2023:8.8.2), never the numeric one, which is why it needs a slot of its own rather
        // than a second spelling of ContentExpr.
        // ⛔ BOTH ASK THE ONE ACTIVATION ENTRY: each is described as the sending operand it is — a
        // boolean value, a numeric COMPUTE sender with no character image — and asked §2023:14.8.2.3.3 rule 2's question
        // through ParameterConformance.ContentConformanceReason, the verdict the CALL and function lanes get for the same
        // argument. The boolean arm does not refuse a NATIONAL formal, as Table 16's boolean row says Yes.
        if (boolCtx is { } bx && (explicitContent || impliedContent))
        {
            var bound = host.Cond.Boolean.BindBoolExpr(bx);
            var boolVerdict = ContentArgumentVerdict(oof, LiteralArg(null) with { ContentBool = bound });
            if (boolVerdict.Refusal is { } bErr)
            {
                Err($"BY CONTENT boolean-expression argument '{WrittenSource.Of(bx)}' for formal "
                    + $"'{formal.DisplayName}': {bErr}");
                return null;
            }
            return Located(new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                { ContentBool = bound }, boolVerdict, WrittenSource.Of(bx));
        }

        // A SOLE reference / numeric literal / inline invocation was taken above. A parenthesized expression has no sole
        // shape: `(3)` and `(FUNCTION F(X))` are arithmetic-expression-1 (§2023:14.9.23.4 GR4, §2023:8.8.1.1).
        if (registerValue is not null || (arithCtx is not null && (explicitContent || impliedContent)))
        {
            var written = arithCtx ?? (Antlr4.Runtime.ParserRuleContext)soleRef!;
            var expr = registerValue?.Expr ?? host.Expr.BindExpr(arithCtx!);
            // A SOLE function-identifier is a MOVE sender, not an arithmetic expression: whatever tree the
            // binder lowered it to, the description and the emitter's group arm must read it as the function value it is.
            // A counter register is a data item's value, sent the same way.
            bool functionValue = registerValue is not null || (arithCtx is not null && soleFunction);
            var exprVerdict = ContentArgumentVerdict(oof, LiteralArg(registerValue ?? new BoundComputedOperand(expr) { FunctionValue = functionValue }));
            if (exprVerdict.Refusal is { } aErr)
            {
                Err($"BY CONTENT arithmetic-expression argument '{(arg.Bool is { } argBool ? WrittenSource.Of(argBool) : WrittenSource.Of(written))}' for formal "
                    + $"'{formal.DisplayName}': {aErr}");
                return null;
            }
            return Located(new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                { ContentExpr = expr, ContentFunctionValue = functionValue }, exprVerdict, WrittenSource.Of(written));
        }

        // ── literal-2 (ISO §2023:14.9.23.2) — BY CONTENT, because a literal never meets SR9 (§2023:14.9.23.4 GR6a.2) ──
        // ⛔ THE ONE LITERAL MAPPING, NOT A PRIVATE DECODE. This arm does not decode STRINGLIT, an
        // alphanumeric concatenation, BOOLLIT and a numeric literal by hand — a fourth copy of the §2023:8.3.3 mapping
        // ExpressionBinder.NonNumericLiteralOperand exists to be the only copy of — a copy with
        // no hexadecimal arm, no national arm and no length screen would refuse X"4142434445" and N"ABCDE" (legal literal-2)
        // as "not yet carried" while accepting "" (SR17). The shared mapping hands back
        // the literal's VALUE and CATEGORY, so each lane below asks its conformance rule of the category the literal
        // actually has. Per §2023:9.3.6 resolution rule 5 a literal that would TRUNCATE still matches where no method takes it whole
        // (LiteralTruncation), so an overflow converts per the MOVE rules rather than erroring. A constant-name arrived above already substituted (§2023:13.10.4 GR1).
        literal2 ??= foldedAlnum is not null ? new BoundStringLiteral(foldedAlnum)
            : nonNumCtx is not null ? host.Expr.NullAdmittingOperand(nonNumCtx)   // §2023:8.4.3.10.3 SR1a: a method-invocation argument
            : writtenLit is not null ? writtenLit
            : null;
        // Into a numeric formal §2023:14.8.2.3.3 rule 2a's COMPUTE reads the figurative constant ZERO as the numeric value
        // zero — §2023:8.3.3.6.3 SR1a makes ZERO the one figurative a numeric literal's position admits, and §2023:8.8.1.1 names
        // it among a COMPUTE's operands — so it takes the numeric-literal lane (its verdict and its carrier split), and
        // only a character-carried formal takes the fill below.
        var writtenLiteral = literal2;
        literal2 = ParameterConformance.ArgumentForFormal(literal2, formal);
        string literalText = constantName ?? (nonNumCtx is null ? null : WrittenSource.Of(nonNumCtx)) ?? writtenLit?.Image ?? foldedAlnum ?? "";
        switch (literal2)
        {
            case BoundStringLiteral { IsZeroLength: true } empty:
                // §2023:14.9.23.3 SR17 — and, through §2023:8.4.3.4.3 SR3, the inline form's arguments too (this body is both).
                _ = ZeroLengthLiteralAdmitted(empty, $"{literalText} for formal '{formal.DisplayName}'",
                    $"{verb} \"{methodName}\": the argument");
                return null;
            case BoundStringLiteral { Category: PicCategory.Boolean } boolLit:
                // A BOOLEAN literal (or a boolean concatenation expression, §2023:8.8.3.3 GR3) is a boolean VALUE with no
                // storage, so it rides the boolean channel — Table 16's BOOLEAN row (§2023:14.8.2.3.3 rule 2d), the same
                // receivers the boolean-expression arm takes, from the SAME rule.
                var boolLitVerdict = ContentArgumentVerdict(oof, LiteralArg(null) with { ContentBool = new BoundBoolLiteral(boolLit.Value) }, literal: true);
                if (boolLitVerdict.Refusal is { } blErr)
                {
                    Err($"boolean literal argument {literalText} for formal '{formal.DisplayName}': {blErr}");
                    return null;
                }
                return Located(new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                    { ContentBool = new BoundBoolLiteral(boolLit.Value) }, boolLitVerdict, literalText);
            case BoundStringLiteral textLit:
                // An ALPHANUMERIC literal — plain or hexadecimal (§2023:8.3.3.2 makes X"…" a FORMAT of the alphanumeric
                // literal) — or a NATIONAL one (§2023:8.3.3.5): the §2023:14.8.2.3.3 verdict the CALL and function activations
                // get for the same literal (rule 2a's COMPUTE into a numeric formal, else rule 2d's MOVE asked of the
                // literal's own category — a national literal does not move to an alphanumeric formal, Table 16).
                var textVerdict = ContentArgumentVerdict(oof, LiteralArg(textLit), literal: foldedAlnum is null);
                if (textVerdict.Refusal is { } tErr)
                {
                    Err($"nonnumeric literal argument {literalText} for formal '{formal.DisplayName}': {tErr}");
                    return null;
                }
                // The BOUND literal crosses, category and all: a national literal is usage NATIONAL, which the
                // emitter's group arm reads through the one sending codec.
                return Located(new BoundInvokeArg(formal, null, null, textLit, WriteBack: false, ByContent: true),
                    textVerdict, literalText);
            case BoundNumericLiteral numLit:
                var numVerdict = ContentArgumentVerdict(oof, LiteralArg(numLit), literal: !numLit.FunctionValue);
                if (numVerdict.Refusal is { } nErr)
                {
                    Err($"numeric literal argument {numLit.Text} for formal '{formal.DisplayName}' — {nErr}");
                    return null;
                }
                // The numeric literal crosses as ITSELF into an elementary formal: rule 2a's COMPUTE for a numeric
                // formal, rule 2d's MOVE for any other — the emitter stores it through the receiving category's ONE
                // MOVE store (it does not cross as its digit TEXT, which is right only for an
                // unsigned integer into PIC X — `-5` keeps no sign there, §2023:14.9.25.4 GR6, and `12.5` edits into a
                // numeric-edited mask). A GROUP formal is §2023:14.9.25.4 GR4's group move, which the emitter sends through the one
                // sending codec as the digits of the literal (docs/CONFORMANCE.md D-B4).
                if (!ReferenceEquals(writtenLiteral, literal2)) numVerdict = numVerdict with { ByName = OfAnotherSignature(LiteralArg(writtenLiteral), byValue) };
                return Located(new BoundInvokeArg(formal, null, numLit.Text, null, WriteBack: false, ByContent: true), numVerdict,
                    numLit.Text);
            case BoundPredefinedNull:
                // ⛔ NULL IS AN IDENTIFIER, identifier-5: §2023:8.4.3.1.3 SR7 lists the
                // predefined-object references among the identifier formats, §2023:8.4.3.7.3 SR2 describes the NULL object
                // reference as "class object and category object reference", and §2023:8.4.3.10.3 SR1a admits the NULL
                // address of class pointer "as an argument in … a method invocation" — so `USING [BY CONTENT] NULL`
                // passes the formal's null BY CONTENT (it is in no DATA DIVISION section, so GR6 a) 2. assumes
                // CONTENT). Its conformance is the ONE §2023:14.8.2.3.3 verdict the CALL and function lanes ask: a formal of
                // class pointer or object reference takes it by the SET rules, and every other formal refuses it.
                var nullVerdict = ContentArgumentVerdict(oof, LiteralArg(literal2));
                if (nullVerdict.Refusal is { } nullErr)
                {
                    Err($"argument NULL for formal '{formal.DisplayName}': {nullErr}");
                    return null;
                }
                // An ACTIVE-CLASS formal: a SET of NULL is valid into either alternative's receiver (§2023:14.9.39.3 SR14
                // c) and SR12 d)), so what remains of §2023:14.8.2.3.3 is the invocation condition.
                if (formal.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass }
                    && !OoConformance.InvokedThroughActiveClass(invokedWith)
                    && !OoConformance.InvokedThroughOnlyClass(invokedWith))
                {
                    Err($"argument NULL for ACTIVE-CLASS formal '{formal.DisplayName}': the method is invoked with "
                        + $"{invokedWith.Spelled} — {ctx.Edition.Edition.CiteFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3", y2014: "§2014:14.8.1.2.2")} requires it to be invoked with SELF, SUPER or an "
                        + $"ACTIVE-CLASS reference, or with {ctx.Edition.Edition.AnObjectClassName} or a reference described with one and ONLY");
                    return null;
                }
                return Located(new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                    { PredefinedNull = true }, nullVerdict, "NULL");
            case BoundFigurative or BoundAllLiteral:
                // ⛔ A FIGURATIVE CONSTANT IS literal-2 TOO: §2023:8.3.3.6.3 SR1 — "A figurative constant
                // may be used whenever 'literal' appears in a format" — and this switch refused every one but NULL as
                // "not yet carried". It takes the shared §2023:14.8.2.3.3 verdict (rule 2a refuses any but ZERO into a
                // numeric formal — ZERO arrived above as the numeric literal 0; rule 2d / §2023:14.8.2.2 SR2 ask the
                // MOVE) and crosses on its own fill channel, which §2023:14.2.3 GR9 sizes at the method's formal
                // (ParameterRecord.Fill).
                var fillVerdict = ContentArgumentVerdict(oof, LiteralArg(literal2));
                if (fillVerdict.Refusal is { } fErr)
                {
                    Err($"figurative-constant argument {literalText} for formal '{formal.DisplayName}': {fErr}");
                    return null;
                }
                // §2023:14.8.2.3.3 rule 2 d)'s MOVE also carries §2023:14.9.25.3 SR5's edition rows — the CALL and function
                // lanes ask them through the same method.
                host.Params.GateFigurativeEdition(formal, literal2, $"{verb} \"{methodName}\" argument");
                return Located(new BoundInvokeArg(formal, null, null, null, WriteBack: false, ByContent: true)
                    { ContentFill = literal2 }, fillVerdict, literalText);
            case BoundOperandError { IsUnbuilt: false }:
                return null;   // refused, and the rule it breaks reported where the operand was bound
        }
        Err($"argument form for formal '{formal.DisplayName}' is not yet carried across a method activation");
        return null;
    }

    /// <summary>Bind an INVOKE through a UNIVERSAL receiver (D10/D-U5; §2023:14.9.23.4 GR7c): no compile-time
    /// conformance — each argument and the RETURNING item carry their CONFORMANCE DESCRIPTOR for the
    /// callee's runtime check (§2023:9.3.8.2.1 NOTE). Argument rules, all COBOL0866 with citations: explicit
    /// BY CONTENT/BY VALUE are forbidden (SR6 — BY REFERENCE is assumed implicitly); a literal or
    /// arithmetic-expression argument cannot cross by reference (SR6 + GR6's non-universal-only scope);
    /// OBJECT data may not cross at all (SR10 bans by-reference and SR6 removes the typed path's GR6a2
    /// auto-CONTENT fallback); a Tier-C group (no character image) has no crossing form. An ADDRESS-IDENTIFIER
    /// is identifier-3 by SR9 and a SENDING operand by SR19, so it crosses as its pointer value with a class-pointer
    /// descriptor and is never copied out. Every identifier-3 and the RETURNING item take the storage-section
    /// (SR9/SR11) and bit-alignment (SR12) screens CALL's SR3/SR6/SR7/SR8 take, from
    /// <see cref="ParameterConformance"/>.</summary>
    private BoundStatement OoBindUniversalInvoke(
        InvocationSite site, Place receiver, string? methodLiteral, Place? methodSource)
    {
        // §2023:8.4.3.4.3 SR2 bars a universal receiver from the INLINE form outright, and OoBindInlineInvocation
        // reports it there for EVERY segment's receiver — so this path is reached only by the
        // INVOKE statement, and an inline site here would end in the internal-error refusal.
        System.Diagnostics.Debug.Assert(!site.ReturningImplicit,
            "a universal receiver reached the inline-invocation path past the §2023:8.4.3.4.3 SR2 screen");
        var argCtxs = site.Args;
        var order = host.OperandOrder.Operands(identificationStep: true);   // identifier-1 and identifier-2 before the arguments (§2023:14.9.23.4 GR7a; §2023:14.6.4 GR7)
        order.Item(() => receiver);
        order.Item(() => methodSource);
        var args = new List<BoundUniversalArg>(argCtxs.Count);
        bool argumentRefused = false;
        foreach (var a in argCtxs)
        {
            // §2023:14.9.23.2's OMITTED operand is the BY REFERENCE branch's, so SR6 admits it; with no
            // formal known until runtime, §2023:14.9.23.3 SR18's OPTIONAL requirement is the callee switch's GR7c check.
            if (a.Omitted)
            {
                args.Add(new BoundUniversalArg(null, WiseOwl.Cobol.Runtime.ActivationDescription.Omitted));
                continue;
            }
            if (a.ByValueWritten || a.ByContentWritten)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE through a universal object reference: neither BY CONTENT nor BY VALUE may be "
                    + "specified — BY REFERENCE is assumed implicitly (ISO §2023:14.9.23.3 SR6)");
            }
            // ⛔ THIS PATH CARRIES THE TYPED PATH'S ADDRESS-IDENTIFIER ARM TOO
            // (the two-arm dispatch). §2023:14.9.23.3 SR9: "Identifier-3 shall be an address-identifier or …", and
            // SR6 makes every universal argument identifier-3 (BY REFERENCE "is assumed implicitly"), so
            // `INVOKE U "M" USING ADDRESS OF X` is legal; it must not fall to the literal arm below and be refused with a
            // message about a literal. SR19 makes it a SENDING operand: its pointer VALUE crosses in the box under
            // its class-pointer descriptor (the §2023:14.9.23.4 GR7c check at the callee decides conformance) and the
            // box is never copied back.
            if (a.Address is { } addrCtx)
            {
                if (host.AddressId.BindAddressIdentifier(addrCtx, "INVOKE USING") is not { } ao)
                    return BoundRejected.Reported(ctx.Edition);
                args.Add(new BoundUniversalArg(null,
                    ActivationDescriptions.OfAddress(ao, ctx.Symbols.Prototypes.RestrictionOf(ao)))
                { Address = ao });
                continue;
            }
            // SR6 makes a keyword-less SELF, SUPER or object-view identifier-3 too, and SR20 a receiving operand: it is
            // refused by its own §2023:8.4.3 rule, exactly as when BY REFERENCE is written —
            // never as the literal or expression the arm below names.
            if (SoleOperand.OoIdentifier(a.Arith) is { } oo && ReceivingOperandForms.FormOfOoIdentifier(oo) is { } ooForm)
            {
                _ = host.Expr.RefuseNonReceivable(ooForm, oo);
                return BoundRejected.Reported(ctx.Edition);
            }
            if (a.Ref is not { } dref || host.SendingId.NamesTemporary(dref))
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    "INVOKE through a universal object reference: a literal or arithmetic-expression "
                    + "argument cannot cross BY REFERENCE (ISO §2023:14.9.23.3 SR6 — every universal argument "
                    + "is implicitly BY REFERENCE)");
            }
            // The receiving chokepoint reports every null it returns (a second diagnostic here only repeated it).
            if (order.Receiving(() => host.Expr.ResolveReceiving(dref)) is not { } p)
            {
                argumentRefused = true;   // the arguments beside it and the RETURNING item report their own faults
                continue;
            }
            // SR9 and SR12 over identifier-3 — with no GR6 a) 2. fallback here (SR6), a special register or a
            // compiler temporary is refused rather than passed BY CONTENT.
            if (!host.Params.ScreenSection(p, dref, DiagnosticCatalog.InvokeOperandSection,
                    "INVOKE USING argument (through a universal object reference, BY REFERENCE by SR6)",
                    StorageSectionRule.InvokeUsing(ctx.Edition.Edition), addressAdmitted: true))
                return BoundRejected.Reported(ctx.Edition);
            if (BitLayout.IsBitItem(p.Item))
                host.Params.ScreenBitAlignment(p, DiagnosticCatalog.InvokeBitAlignment, "INVOKE USING argument",
                    BitAlignmentStatement.Invoke);
            if (!ActiveClassSubordinateAdmitted(p, "INVOKE USING argument")) return BoundRejected.Reported(ctx.Edition);
            if (ctx.Data.Oo.IsObjectData(p.Item))
            {
                ReportObjectDataByReference("INVOKE through a universal object reference", WrittenSource.Of(dref),
                    "the universal path has no BY CONTENT fallback (SR6)");
                return BoundRejected.Reported(ctx.Edition);
            }
            // A REFERENCE-MODIFIED argument is the unique data item §2023:8.4.3.3.4 GR5/GR6 create, never the description of
            // the item it windows (it never crosses under identifier-1's whole description).
            if (ActivationDescriptions.OfPlace(p, host.OoClasses) is not { } d)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE: the argument '{p.Item.DisplayName}' has no crossing form — "
                    + (p.Item.IsGroup ? ImagelessGroup.Reason(p.Item, "argument group") : "it has no PICTURE description"));
            }
            args.Add(new BoundUniversalArg(p, d));
        }

        Place? retPlace = null;
        WiseOwl.Cobol.Runtime.ActivationDescription? retDesc = null;
        if (argumentRefused)
        {
            if (site.ReturningRef is { } returningBeside) _ = host.Expr.ResolveReceiving(returningBeside);
            return BoundRejected.Reported(ctx.Edition);
        }
        if (site.ReturningRef is { } retRef)
        {
            if (OoResolveReturning(retRef, methodName: null) is not { } rp) return BoundRejected.Reported(ctx.Edition);
            retDesc = ActivationDescriptions.OfPlace(rp, host.OoClasses);   // a slice as itself, like an argument
            if (retDesc is null)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.InvokeUniversalReferenceRule,
                    $"INVOKE RETURNING '{rp.Item.DisplayName}': no crossing form — "
                    + (rp.Item.IsGroup ? ImagelessGroup.Reason(rp.Item, "returning group") : "it has no PICTURE description"));
            }
            retPlace = rp;
        }
        // GR2a/§2023:8.3.2.2: the selector is a user-defined word — the lowering normalizes the LITERAL through the SAME
        // mapping the identifier-2 value takes at run time and every case label is built from (OoMethodSymbol.DispatchKey).
        return Identified(new BoundInvokeUniversal(order.Of(receiver), methodLiteral, order.Of(methodSource),
            args, retPlace, retDesc));
    }

    /// <summary>What refuses SELF as the SENDING operand of an object-reference assignment into a receiver of
    /// description <paramref name="rd"/> — ISO §2023:14.9.39.3 SR8/SR10 d)/SR12 c)/SR14 b), read by the SET statement
    /// (Format 5) and by an INVOKE argument, whose BY CONTENT object-reference crossing conforms "as if a SET
    /// statement were performed" (§2023:14.8.2.3.3). Empty when SELF conforms.</summary>
    private IEnumerable<string> SelfSenderRefusals(ObjectRefDescriptor rd, OoClassSymbol cur)
    {
        // Whether the class containing the statement is, or implements, what the receiver names turns on an actual when
        // the receiver names a parameter-name or the class inherits from one: those relations are each
        // expansion's (§2023:9.3.8.2.4), and only the ONLY and FACTORY axes below are asked here.
        // A refused INHERITS clause leaves them undecided too.
        bool relationTurnsOnFormal = rd.Formal || cur.FormalBaseName is not null || cur.LineageUndecided;
        switch (rd.Kind)
        {
            case ObjectRefKind.Universal:
                yield break;   // SR8 — a universal receiver accepts any object

            case ObjectRefKind.Interface:
                // `Find` is class-only, so before the SR10d landing an interface-typed receiver fell
                // through unchecked and the emitter rendered a raw `(I)(this)` cast — a runtime
                // InvalidCastException, or a Roslyn CS error on generated user source for a sealed
                // class, which the G4 no-CS-on-user-source rule forbids.
                if (!relationTurnsOnFormal && host.OoClasses?.Names.InterfaceOf(rd) is { } tiface
                    && !ObjectReferenceFacts.ImplementsClosure(cur, host.OoInFactory).Contains(tiface))
                    yield return
                        $"the {(host.OoInFactory ? "factory" : "instance")} "
                        + $"definition of class '{cur.DisplayName}' does not IMPLEMENT interface '{tiface.DisplayName}' "
                        + $"({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR10d{(host.OoInFactory ? 1 : 2)})";
                yield break;

            case ObjectRefKind.ObjectClass:
                // c)1. — an ONLY receiver admits no SELF sender at all: SELF's run-time class is the
                // ACTIVE class, which may be a subclass, and ONLY forbids exactly that.
                if (rd.Only)
                    yield return
                        $"the receiving item is described with the ONLY phrase, so SELF is not "
                        + $"a permitted sending operand ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.1)";
                // c)2. — the class containing the SET statement shall be the receiver's class or a
                // subclass of it.
                else if (!relationTurnsOnFormal && host.OoClasses?.Names.ClassOf(rd) is { } tcls && !cur.ConformsTo(tcls))
                    yield return
                        $"class '{cur.DisplayName}' is not '{tcls.DisplayName}' or a "
                        + $"subclass of it ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c.2)";
                // c)3./c)4. — the FACTORY axis of the receiver picks WHICH definition the method shall
                // be defined in, and SELF is the object of that definition.
                if (rd.Factory != host.OoInFactory)
                    yield return
                        $"the receiving item is described {(rd.Factory ? "with" : "without")} "
                        + "the FACTORY phrase, so the method containing the SET statement shall be "
                        + $"defined in the {(rd.Factory ? "factory" : "instance")} definition of its "
                        + $"containing class ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR12c{(rd.Factory ? 4 : 3)})";
                yield break;

            default:   // ObjectRefKind.ActiveClass — SR14 b)
                if (rd.Factory != host.OoInFactory)
                    yield return
                        $"the receiving item is described ACTIVE-CLASS "
                        + $"{(rd.Factory ? "with" : "without")} the FACTORY phrase, so the method "
                        + $"containing the SET statement shall be defined in the "
                        + $"{(rd.Factory ? "factory" : "instance")} definition of its containing class "
                        + $"({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR14b{(rd.Factory ? 2 : 1)})";
                yield break;
        }
    }

    /// <summary>⛔ THE ONE REPORT OF §2023:14.9.39.3 SR10/SR12's OBJECT-REFERENCE STORE — a sender object reference into a
    /// receiver one, as a written SET Format 5 (<see cref="OoBindSetObjectRef"/>) and as the implicit SET of
    /// INITIALIZE … REPLACING OBJECT-REFERENCE (<c>PointerStoreScreen.ScreenImplicitSet</c>, §2023:14.9.20.4 GR4) both
    /// ask it, so the two statements cannot answer differently. <paramref name="statement"/> is the text the message
    /// opens with. True when the pair conforms; otherwise COBOL0867 is reported and false returned.</summary>
    internal bool ScreenObjectRefAssignment(PicInfo sender, PicInfo receiver, Core.DataReferenceContext? writtenReceiver, string statement)
    {
        using var atReceiver = ctx.Edition.At(writtenReceiver);
        if (OoConformance.ObjectRefAssignmentMismatch(host.OoClasses, sender, receiver, OoConformance.SetRules(ctx.Edition.Edition)) is not { } werr) return true;
        ctx.Edition.Error(DiagnosticCatalog.ObjectReferenceAssignmentNotConforming, $"{statement}: {werr}");
        return false;
    }

    /// <summary>SET Format 5 core (§2023:14.9.39; D-U7) — shared by SetBinder's two arms of the one setToStatement
    /// rule: the NULL sender (BindSetToNull) and every other sender (BindSetTo, which classifies it; SELF and SUPER
    /// arrive there through the expression tier). Rules, all
    /// COBOL0867: every target an object-reference item (SR8 :31298); SUPER sender rejected (SR9
    /// :31300); SELF only inside a method, and a TYPED target requires the current class to conform
    /// (SR12c :31353); a dataReference sender must be an object-reference item, and a TYPED target
    /// requires a TYPED, conforming sender (SR12a2 :31341 — universal-into-typed is OUTSIDE SR12's closed
    /// list: the narrowing tool is an object view, the EC-OO wave); a UNIVERSAL target is unconstrained
    /// (SET universal TO typed is unconditionally legal). An unresolvable sender that names a CLASS of the
    /// group is the SR13 factory-object form — the factory singleton reference (D11 makes it directly
    /// emittable).</summary>
    public BoundStatement OoBindSetObjectRef(
        IReadOnlyList<Core.DataReferenceContext> targetRefs,
        SetSender? sender, bool senderNull, bool senderSelf, bool senderSuper,
        string? senderText = null)
    {
        // SET … TO object-reference (§2023:14.9.39 Format 5) is a COBOL-2002 introduction; the edition gate moved to the
        // post-bind VersionConformancePass (PHASE-03 Step 14b) — it fires on the self-identifying BoundSetObjectRef
        // node this convergence point (NULL/SELF/SUPER route + the data-sender re-route) produces.
        if (senderSuper)
        {
            using var atWord = ctx.Edition.At(sender?.Written);   // SR9 is about the SUPER word
            // ⛔ NAME THE RECEIVERS: `targetRefs` is in hand, and a message
            // opening `SET … TO SUPER` would be transliterated by the diagnostic renderer to `SET . TO SUPER`.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: SUPER shall not be the sending operand "
                + $"of an object-reference SET ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR9)");
        }
        var targets = new List<Place>(targetRefs.Count);
        var written = new List<Core.DataReferenceContext>(targetRefs.Count);   // the reference of each target
        bool unresolved = false;
        foreach (var t in targetRefs)
        {
            using var atReceiver = ctx.Edition.At(t);
            // ⛔ NO EXCEPTION-OBJECT ARM HERE. §2023:8.4.3.6.3 SR1 is one row of the receiving
            // chokepoint's form table (ReceivingOperandForms); this loop does not write it a second time, with its own
            // text. EXCEPTION-OBJECT is class object (§2023:8.4.3.6.3 SR2), so it passes §2023:14.9.39.3 SR8's screen below and is
            // refused by the chokepoint's ResolveReceiving like every other receiving operand.
            // ⛔ THREE ARMS, AND THE ORDER IS THE POINT — SR8 and "the name identifies nothing" are DIFFERENT
            // rules and each is reported once, by itself. The former single `Resolve(t) is not { } tp || …`
            // arm reported BOTH for one operand: Resolve names the unidentified reference (COBOL1639) and
            // SR8 was then stacked on top of it, so an undefined name drew a rule about a category nobody could
            // read. Worse for an INDEX-NAME: §2023:13.18.38.3 SR7 lists "the SET statement" among the five contexts
            // where index-name-1 may be written, and an index-name is not a data reference, so the resolver
            // cannot resolve one — `SET IX TO U` would produce a FALSE "'IX' is not defined" about a name the
            // program's INDEXED BY phrase declares.
            // A counter register is a numeric data item with no place to probe (§2023:8.4.3.15.4 GR1): SR8 is the rule it breaks too.
            bool noPlace = t.Register() != SpecialRegister.None || host.Expr.IndexFieldOf(t) is not null;
            var probe = noPlace ? null : ctx.Refs.Probe(t);            // R30: the probe never diagnoses
            if (!noPlace && probe is null)
            {
                host.Expr.ResolveReceiving(t);                                      // ISO §2023:8.4.2.1 — the resolver's own rule
                unresolved = true;   // the other receivers and the sender report their own faults
                continue;
            }
            if (noPlace || probe!.Value.Item.Pic is not { Category: PicCategory.ObjectReference })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    $"SET '{WrittenSource.Of(t)}': the receiving operand of an object-reference SET shall be a "
                    + $"USAGE OBJECT REFERENCE data item ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR8)");
            }
            if (host.Expr.ResolveReceiving(t) is not { } tp) return new BoundUnsupported("SET object-reference receiving operand");   // reported by the resolver
            targets.Add(tp);
            written.Add(t);
        }

        Place? src = null;
        ClrTypeName? srcFactoryClassCs = null;
        if (senderSelf)
        {
            if (host.OoCurrentClass is not { } cur)
            {
                using var atWord = ctx.Edition.At(sender?.Written);   // SR1 is about the SELF word
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    // ⛔ INHERITED CITATION, RE-DERIVED. This cited §2023:14.9.39.3 SR12 c), which
                    // answers a DIFFERENT question: SR12 governs a receiver described with an OBJECT-CLASS-NAME,
                    // and its c)3./c)4. are about factory-vs-instance PLACEMENT of a method that exists. The
                    // rule that SELF needs a method at all is the identifier's own — §2023:8.4.3.8.3 SR1, "This
                    // identifier format may be specified only in a method definition" — and it is the rule this
                    // arm enforces, for EVERY receiver description including the universal one SR12 never reaches.
                    $"SET {SetFormatSelection.Written(targetRefs)} TO SELF: SELF is defined only within a method "
                    + "definition (ISO §2023:8.4.3.8.3 SR1)");
            }
            // ⛔ THE RECEIVER'S §2023:13.18.60.2 DESCRIPTION DECIDES WHICH RULE GOVERNS A SELF SENDER — one arm per
            // general-format alternative, and all four are present (the descriptor
            // spells all of them, with the ONLY / FACTORY axes):
            //   universal      — SR8: unconstrained.
            //   interface-name — SR10 d)1./d)2.: the factory (in a factory method) or instance (in an instance
            //                    method) definition of the containing class shall IMPLEMENT int-1.
            //   object-class   — SR12 c)1.–c)4.
            //   ACTIVE-CLASS   — SR14 b)1./b)2.
            // SR12 c)3./c)4. and SR14 b)1./b)2. are the SAME sentence about the SAME axis: SELF is the factory
            // object inside a factory method and an instance object inside an instance one, so the receiver's
            // FACTORY presence shall equal host.OoInFactory.
            foreach (var (tp, at) in targets.Zip(written))
                foreach (string why in SelfSenderRefusals(tp.Item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal, cur))
                {
                    using var atReceiver = ctx.Edition.At(at);
                    ctx.Edition.Error(DiagnosticCatalog.ObjectReferenceAssignmentNotConforming, $"SET '{tp.Item.DisplayName}' TO SELF: {why}");
                }
        }
        else if (!senderNull)
        {
            // ⛔ SR9 IS THE ANSWER FOR A SENDER THAT IS NOT A REFERENCE. Format 5 is selected
            // from the RECEIVING list (§2023:14.9.39.2; SetFormatSelection), so `SET U TO 5` and `SET U TO N + 1`
            // reach this bind with no sender identifier instead of silently declining a re-route and landing an
            // object reference in the Format-1 arithmetic store — which is what made both COMPILE CLEAN and
            // abort at run time. Identifier-4 "shall be an object reference"; a literal is not one.
            using var atSender = ctx.Edition.At(sender?.Written);
            if (sender is not { IsIdentifierOperand: true })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: "
                    + "identifier-4 shall be an object reference — the sending operand of an object-reference "
                    + "SET is an object-reference data item, a function-identifier or inline method invocation of "
                    + $"class object, {ClassOperand}, NULL or SELF, never a literal "
                    + "or an arithmetic expression (" + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.1 Format 5", "§2023:14.9.39.2 Format 5",
                        y2014: "§2014:14.9.35.1 Format 5") + $", {OoConformance.SetRules(ctx.Edition.Edition)} SR9)");
            }
            // ⛔ A FUNCTION-IDENTIFIER OR INLINE INVOCATION IS identifier-4 TOO: §2023:8.4.3.2.1 and
            // §2023:8.4.3.4.4 GR1 make each a reference to a data item whose class and category are the result's, so a
            // user function RETURNING USAGE OBJECT REFERENCE sends exactly as an object-reference data item does —
            // through ITS returned temporary, bound once by the sender classifier. Only a Ref is subject to the
            // register / class-name readings below, which are properties of a WRITTEN name.
            var senderRef = sender.Ref;
            // The predefined register has no data description entry to resolve, so it is asked before the general lookup (as SetFormatSelection.KindOf
            // does on the receiving side). It is a data item "implicitly described … as a universal object reference" (§2023:8.4.3.6.3 SR2), so the
            // receiver's rule screens it as it screens every universal sender: SR10, SR12 and SR14 name the senders of a receiver described with an
            // interface-name, a class-name or ACTIVE-CLASS, and a universal object reference is none of them. "Conformance checking is done at compile
            // time only", object views and invocations through a universal object reference excepted (§2023:9.3.8.1, NOTE), so no run-time check of the
            // SET replaces the rule; `EXCEPTION-OBJECT AS class-name` is the conforming spelling.
            if (senderRef is not null && ctx.Refs.IsExceptionObjectRegister(senderRef))
            {
                var universal = PicInfo.ObjectReferenceItem(ObjectRefDescriptor.Universal);
                bool conforms = true;
                for (int i = 0; i < targets.Count; i++)
                    conforms &= ScreenObjectRefAssignment(universal, targets[i].Item.Pic!, written[i], $"SET '{WrittenSource.Of(written[i])}' TO '{senderText}'");
                return conforms && !unresolved ? new BoundSetObjectRef(targets, null, false, false) { FromExceptionObject = true } : BoundRejected.Reported(ctx.Edition);
            }
            // Probe, then RESOLVE to commit, because a probe's Place is unscreened and must never enter the
            // bound tree. A function-identifier / invocation sender has no probe to take: its
            // temporary was committed when the classifier bound it, and that Place is what enters the tree.
            Place? identifierPlace = senderRef is null ? sender.TemporaryItem : null;
            var sniff = senderRef is not null ? ctx.Refs.Probe(senderRef) : null;
            DataItem? senderItem = sniff?.Item ?? identifierPlace?.Item;
            // A data item whose description was refused is identifier-4 all the same, and its entry's report is the one (never SR9's, which
            // would say what the item is not).
            if (senderRef is not null && sniff is null && ctx.Refs.NamedItem(senderRef) is not null)
                return host.Expr.ResolveSending(senderRef).Refusal(ctx.Edition);
            if (senderItem is { Pic: { Category: PicCategory.ObjectReference } spic })
            {
                Place? sp;
                if (senderRef is null) sp = identifierPlace;
                else if (host.Expr.ResolveSending(senderRef).PlaceOrReported(ctx.Edition) is { } resolved) sp = resolved;
                else return BoundRejected.Reported(ctx.Edition);   // the committed answer
                // The receiver's description selects SR10 / SR12 / SR14 and the sender's answers it — ONE
                // table, OoConformance.ObjectRefAssignmentMismatch. The former `ObjectClassName is not null`
                // pre-guard is gone: the table returns null for a universal receiver itself (SR8), so the
                // guard was a second, weaker copy of that rule.
                string senderName = senderRef is null ? sender.Text : senderItem.CobolName ?? sender.Text;
                // The receiver is named as WRITTEN: an object property receiver (§2002:8.4.2.9.2 SR6,
                // §2023:8.4.3.9.3 SR6) is screened through its compiler temporary, whose name no source spells.
                for (int i = 0; i < targets.Count; i++)
                    ScreenObjectRefAssignment(spic, targets[i].Item.Pic!, written[i], $"SET '{WrittenSource.Of(written[i])}' TO '{senderName}'");
                src = sp;
            }
            // SR13's class-name-1 sender is a source reference and takes the §2023:8.4.6.4 scope. It is a name alone: a
            // qualified or subscripted one is a reference to something else, which the arm below reads.
            else if (senderRef is { } nameRef && nameRef.dataReferenceSuffix().Length == 0
                     && nameRef.cobolWord() is { } sword && sword.GetText() is { } sname
                     && (host.OoClasses?.Names.Lookup(senderRef, sword, OoNameWant.Class) ?? default) is var named
                     && (named.Class is not null || named.IsFormal))
            {
                // SR11 + SR13: the sender names a CLASS → the FACTORY OBJECT of that class (D11's singleton
                // makes it a direct reference). ⛔ BOTH RULES FALL OUT OF THE ONE TABLE once the sender is
                // written as the description that factory object actually has — the factory object OF EXACTLY
                // object-class-name-1, i.e. FACTORY OF <sname> ONLY:
                //   • SR13's "the data item shall be described with the FACTORY phrase" is the table's SR12 a)3.
                //     FACTORY-presence equality against a sender whose Factory is true;
                //   • SR13 a) (ONLY receiver ⇒ the same object-class-name) is SR12 a)1., which the ONLY sender
                //     satisfies exactly when the names match;
                //   • SR13 b) (otherwise, the same class or a subclass) is SR12 a)2.;
                //   • SR11 (an interface-name receiver ⇒ the FACTORY object of object-class-name-1 IMPLEMENTS
                //     int-1) is the table's SR10 b)1., which asks the factory closure for exactly that.
                // ⛔ The SENDER's identity is §2023:14.9.39.4 GR10 — "If object-class-name-1 is specified, a
                // reference to the factory object of the class identified by object-class-name-1 is placed
                // into each data item referenced by identifier-3 in the order specified" — NOT SR13, whose
                // own precondition ("the data item referenced by identifier-3 is described with an
                // object-class-name") is FALSE for an interface-name or ACTIVE-CLASS receiver.  Which syntax
                // rule governs is therefore READ OFF THE RECEIVER, never hard-coded.
                // A parameter-name declared CLASS as object-class-name-1 (§2023:11.3.4 GR6): the factory object
                // of each expansion's actual, described the same way — the FACTORY and ONLY axes are asked here, which
                // class it is in the expansion.
                var scls = named.Class;
                var senderDesc = scls is not null ? scls.Described(factory: true, only: true)
                    : ObjectRefDescriptor.FormalParameter(sname, isInterface: false, factory: true, only: true);
                foreach (var (tp, at) in targets.Zip(written))
                {
                    using var atReceiver = ctx.Edition.At(at);
                    var rdesc = tp.Item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal;
                    if (OoConformance.ClassNameSenderMismatch(host.OoClasses!, senderDesc, scls?.DisplayName ?? sname, rdesc, ctx.Edition.Edition) is { } reason)
                    {
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                            $"SET '{tp.Item.DisplayName}' TO {sname}: {ClassOperand} sends the FACTORY "
                            + $"OBJECT of class '{scls?.DisplayName ?? sname}' ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.3 GR9", "§2023:14.9.39.4 GR10", y2014: "§2014:14.9.35.3 GR10")}), and "
                            + reason);
                    }
                }
                if (scls is null)
                {
                    // The receivers as written: the construct text reaches a message, and `SET … TO` named a
                    // statement nobody wrote.
                    string construct = $"SET {SetFormatSelection.Written(targetRefs)} TO {sname}";
                    ctx.Edition.NoteExpansionDeferred(construct);
                    return new BoundDeferredToExpansion(construct);
                }
                srcFactoryClassCs = scls.FactoryClrName;
            }
            else
            {
                // A property, a view or a qualified name that references nothing breaks the rule of its own identifier format,
                // which its resolver reports.
                if (senderRef is not null && sniff is null && senderRef.dataReferenceSuffix().Length > 0
                    && host.Expr.ResolveSending(senderRef).PlaceOrReported(ctx.Edition) is null)
                    return BoundRejected.Reported(ctx.Edition);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    // NAME THE RECEIVERS: the renderer transliterates U+2026, so this read
                    // `SET . TO 'WX'` — a statement nobody wrote — and the receivers are in hand.
                    $"SET {SetFormatSelection.Written(targetRefs)} TO "
                    + $"'{sender.Text}': the sending operand shall be an object-reference "
                    + "data item, a function-identifier or inline method invocation of class object, NULL, SELF, "
                    + $"or a class-name ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR9/SR12/SR13)");
            }
        }
        if (unresolved) return BoundRejected.Reported(ctx.Edition);
        return new BoundSetObjectRef(targets, src, senderNull, senderSelf) { SourceFactoryCs = srcFactoryClassCs };
    }

    /// <summary>⛔ THE ONE SPELLING TEST for the predefined object reference <c>EXCEPTION-OBJECT</c>
    /// (ISO §2023:8.4.3.6).
    /// <para>It is a WORD, not a token: the grammar reserves NULL, SELF and SUPER (<c>objectReference</c>) but
    /// spells EXCEPTION-OBJECT as an ordinary <c>cobolWord</c>, so every reader of a written reference has to
    /// ask this question of the TEXT. §2023:8.4.3.6.3 SR2 gives the answer's content — "EXCEPTION-OBJECT is
    /// implicitly described as class object and category object reference, as an external data item, and as a
    /// universal object reference" — and because no data description entry declares it, a reader that does NOT
    /// ask gets "not defined" from the ordinary resolver, which is false about a name the standard declares.
    /// That was the shape of the false COBOL1639 on <c>SET EXCEPTION-OBJECT TO E</c>.</para>
    /// <para>⛔ A WRITTEN REFERENCE IS NOT ASKED HERE — it is asked of
    /// <c>ReferenceResolver.IsExceptionObjectRegister</c>, which adds the FORM and the EDITION to the spelling and
    /// is what every binder calls. This overload exists for the one reader that has neither a parse context nor a
    /// resolver: the §2023:8.9 reserved-word funnel in <c>VersionConformancePass</c>, which sees an IDENTIFIER token.
    /// Comparing the spelling in one place is the point — a hand-written <c>== "EXCEPTION-OBJECT"</c> is exactly
    /// how the compiler came to hold three different opinions about what this name is (feedback_one_rule_one_place).</para>
    /// <para>⛔ THE WORD IS ASKED THROUGH THE GROUP'S <c>&gt;&gt;COBOL-WORDS</c> MAP. EXCEPTION-OBJECT is
    /// no lexer token (it is an ordinary <c>cobolWord</c>), so the retype never reaches a synonym of it, and §2023:7.3.10.4 GR2
    /// says of that synonym (EQUATE literal-2) that it "may be used in any syntax requiring the use of the reserved word,
    /// context-sensitive word, or intrinsic
    /// function name that is the content of literal-1": after
    /// <c>EQUATE "EXCEPTION-OBJECT" WITH "EXO"</c>, <c>EXO</c> IS the predefined register and a spelling test that
    /// ignores the map read it as an undefined name (COBOL1639) and a reserved word used as a user-defined word
    /// (COBOL0901) at once. A word the directive de-reserved (UNDEFINE, SUBSTITUTE) is not the register (GR3, GR4).</para></summary>
    public static bool OoIsExceptionObject(string? word, Editions.CobolWordsMap words) =>
        words.Is(word, "EXCEPTION-OBJECT");

    /// <summary>True when an arithmetic expression is EXACTLY one bare data reference (the Format-5
    /// re-route's sender shape) — its single dataReference descendant spans the whole expression text.</summary>
    public static Core.DataReferenceContext? OoExtractBareReference(Core.ArithmeticExpressionContext e)
    {
        Core.DataReferenceContext? only = null;
        var stack = new Stack<Antlr4.Runtime.Tree.IParseTree>();
        stack.Push(e);
        while (stack.Count > 0)
        {
            var cur = stack.Pop();
            if (cur is Core.DataReferenceContext d)
            {
                if (only is not null) return null;
                only = d;
                continue;
            }
            for (int i = 0; i < cur.ChildCount; i++) stack.Push(cur.GetChild(i));
        }
        return only is not null && only.GetText() == e.GetText() ? only : null;
    }

    /// <summary>The VALUE of literal-1, the method name — for the INVOKE statement (§2023:14.9.23.3 SR2: "Literal-1 shall
    /// be of class alphanumeric or national and shall not be a zero-length literal") and for every segment of the
    /// inline form, whose literal-1 §2023:8.4.3.4.3 SR3 holds to the same rule. Null when the literal is of neither class
    /// (a boolean literal or concatenation, <c>ALL</c> of a boolean literal), so the caller reports it under its own code. A
    /// figurative constant is a literal of class alphanumeric or national here (§2023:8.3.3.6.3 SR1, §2023:8.3.3.6.4 GR1) and names
    /// the method its characters spell (<see cref="LiteralCharacters"/>).
    /// <para>ONE decoder, the literal codec's: an alphanumeric, national, hexadecimal-alphanumeric or
    /// hexadecimal-national token decodes through <see cref="CobolLiteral.Decode"/>, so <c>NX"0047…"</c> has one
    /// national character per four-digit group (§2023:8.3.3.5.4 GR4) exactly as it does in a MOVE or a DISPLAY — a private
    /// copy here stripped the N and ran the ALPHANUMERIC hex codec, making every digit pair a character. An
    /// alphanumeric or national concatenation expression stands wherever a literal of that class may (§2023:8.8.3.3 GR3),
    /// in BOTH spellings.</para>
    /// <para>The value is written in the EDITION's spelling (<see cref="CobolNames.EditionSpelling"/>): the
    /// literal names a method as the word in its METHOD-ID does, and the lexer wrote that word in the edition's Annex C
    /// spelling, so below 2023 INVOKE O "X&lt;final sigma&gt;" finds METHOD-ID X&lt;sigma&gt; (Annex E.2 item 14 deleted
    /// the pair's mapping at 2023 only). The ONE producer of a method-name literal's value, so the statement form and
    /// every inline segment agree. A <paramref name="probe"/> (the statement funnel's diagnostic-free reading)
    /// folds a concatenation without reporting its §2023:8.8.3.2 length rule, which the binding reports once.</para></summary>
    private string? OoMethodNameOf(Core.LiteralContext? lit, bool probe = false) =>
        OoMethodNameValueOf(lit, probe) is { } value ? CobolNames.EditionSpelling(value, ctx.Edition.Edition.Year) : null;

    /// <summary>The method-name a literal-alias word spells where literal-1 stands (ISO §2023:13.10.3 SR2; §2023:13.10.4 GR1 —
    /// "as if literal-1 … were written"): an alphanumeric or national constant-name's value, or the character of a symbolic-character
    /// (a figurative constant, §2023:12.3.7.4 GR11a), written in
    /// the edition's spelling exactly as <see cref="OoMethodNameOf(Core.LiteralContext?, bool)"/> writes a written literal.
    /// Null for a numeric or boolean constant, no literal "of class alphanumeric or national" (§2023:14.9.23.3 SR2).</summary>
    private string? OoMethodNameOf(ExpressionBinder.LiteralAlias alias) =>
        LiteralCharacters.OfCharacterClass(host.Expr.AliasOperand(alias)) is { } name
            ? CobolNames.EditionSpelling(name, ctx.Edition.Edition.Year) : null;

    /// <summary>The literal's decoded value, before <see cref="OoMethodNameOf"/> writes it in the edition's spelling.</summary>
    private string? OoMethodNameValueOf(Core.LiteralContext? lit, bool probe)
    {
        if (lit?.nonNumericLiteral() is not { } nn) return null;
        if (nn.concatenationExpression() is { } concat)
            return ConcatFolder.ClassOf(concat, ctx.Data.LiteralEnv) is PicCategory.Boolean ? null
                : probe ? ConcatFolder.Peek(concat, ctx.Data.LiteralEnv).Value
                : ConcatFolder.Fold(concat, ctx.Edition, ctx.Data.LiteralEnv).Value;
        if (nn.figurativeConstant() is { } figurative)
            return LiteralCharacters.OfCharacterClass(
                probe ? host.Expr.PeekNonNumericLiteralOperand(nn) : host.Expr.FigurativeOperand(figurative));
        return QuotedLiteral.In(nn) is { Class: not LiteralClass.Boolean } literal ? literal.Value : null;
    }

    /// <summary>⛔ THE TYPED LANE'S VERDICT ON ONE BY REFERENCE ARGUMENT — the universal switch's relations over the
    /// SAME descriptions (OO_DESIGN D6 item 6), read at compile time because a typed receiver's descriptions are
    /// all static. Two answers, under two different rules:
    /// <list type="bullet">
    /// <item><b>Legality</b> (<see cref="ArgumentVerdict.Refusal"/>): §2023:14.9.23.3 SR5c with §2023:14.8.1 asks §2023:14.8.2's
    /// CONFORMANCE of a typed receiver's argument at compile time, and that syntax rule alone decides whether the source is legal.
    /// When the pair MATCHES, the residue §2023:9.3.6 rule 3 did not already prove (<see cref="ArgumentConformance.ParameterViolation"/>,
    /// without GR7 c)'s universal-only ANY LENGTH ban); when it does not, <see cref="ArgumentConformance.NonMatchingParameterViolation"/>:
    /// an elementary pair's rules are the match's identities, a pair with a group on either side takes §2023:14.8.2.2.</item>
    /// <item><b>Resolution</b> (<see cref="ArgumentVerdict.NoMatch"/>): §2023:14.9.23.4 GR7b locates the method for every INVOKE
    /// by §2023:9.3.6 at run time (<see cref="ActivationMatch.MatchViolation"/>). A CONFORMING argument that does not match — an
    /// alphanumeric group opposite an elementary alphanumeric formal, which §2023:14.8.2.2 rule 1 admits and match rule 3 e)'s
    /// clause identity does not (kb/Work PB7491) — is legal source whose execution raises EC-OO-METHOD (§2023:9.3.6 6)) when
    /// no other method of the name that the search inspects matches (<see cref="OoBindSearchedInvoke"/>), as the universal
    /// switch answers the same pair at run time.</item>
    /// </list>
    /// An ACTIVE-CLASS formal's 3 d) 4./5. is a condition on the invocation, answered statically by §2023:14.8.2.3.2 rule 4 with
    /// <paramref name="invokedWith"/> (<see cref="OoConformance.ActiveClassFormalMismatch"/>), where the universal switch asks it of
    /// the run-time object. An operand with no crossing form (a group with no character image, carrier or leaf vector) is refused
    /// with the Tier-C reason, as the universal lane refuses it.</summary>
    internal static ArgumentVerdict ByReferenceArgumentVerdict(Place argument, OoFormal formal, OoClassTable? classes,
        ObjectRefDescriptor invokedWith, string setRules, EditionInfo edition, WiseOwl.Cobol.Runtime.ConformanceClauses clauses)
    {
        if (ActivationDescriptions.EitherRefused(argument.Item, formal.Item)) return default;
        if (ActivationDescriptions.OfPlace(argument, classes) is not { } a)
            return ArgumentVerdict.Refused(ActivationDescriptions.NoDescriptionReason(argument.Item, "argument"));
        if (ActivationDescriptions.OfFormal(formal, classes) is not { } f)
            return ArgumentVerdict.Refused(ActivationDescriptions.NoDescriptionReason(formal.Item, "formal parameter"));
        // ⛔ COBOL-2002 binds the method by its name alone (§2002:9.3.5), so there is no MATCH to ask: the typed lane's whole
        // question is §2002:14.7 conformance (§2002:14.8.22.2 SR5c), the one relation the universal switch asks at run time
        // (DialectBehavior.MethodResolutionBySignatureMatch).
        if (!WiseOwl.Cobol.Runtime.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.DialectBehavior.MethodResolutionBySignatureMatch, edition.Year))
            return ArgumentVerdict.Refused(formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass2002
                ? OoConformance.ActiveClassFormalMismatch(null, activeClass2002,
                    argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true, setRules, clauses)
                : WiseOwl.Cobol.Runtime.ArgumentConformance.NameBoundParameterViolation(a, f));
        if (WiseOwl.Cobol.Runtime.ActivationMatch.MatchViolation(a, f, clauses) is { } noMatch)
        {
            // SR5c's conformance decides legality: an elementary pair's rules are the identities the match compared, so its
            // non-match is the refusal; a pair with a group on either side takes §2023:14.8.2.2, which may admit it.
            // The match is asked whatever the legality: a refused pair compiles under --conformance-checking off, and the method
            // it names is still not located (§2023:14.9.23.4 GR7b).
            // A slice whose length is a run-time value matches or not when the statement runs.
            int? length = ActivationDescriptions.MatchingLength(a, f, clauses);
            return new ArgumentVerdict(WiseOwl.Cobol.Runtime.ArgumentConformance.NonMatchingParameterViolation(a, f, noMatch, clauses),
                length is null ? noMatch : null) { MatchingLength = length };
        }
        if (formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass)
            return ArgumentVerdict.Refused(OoConformance.ActiveClassFormalMismatch(null, activeClass,
                argument.Item.Pic?.ObjectRef ?? ObjectRefDescriptor.Universal, invokedWith, byReference: true,
                setRules, clauses));
        return ArgumentVerdict.Refused(WiseOwl.Cobol.Runtime.ArgumentConformance.ParameterViolation(a, f, clauses));
    }

    /// <summary>⛔ THE TYPED LANE'S VERDICT ON ONE ARGUMENT PASSED BY CONTENT OR BY VALUE — the two rules
    /// <see cref="ByReferenceArgumentVerdict"/> separates, for §2023:9.3.6 match rules 4 and 5. <b>Legality</b>: §2023:14.8.2.3.3 through
    /// the one activation entry the CALL and function lanes ask (<see cref="ParameterConformance.ContentConformanceReason"/>, which
    /// §2023:4.2.2's suboption governs). <b>Resolution</b>: rules 4 / 5 c) and d), the SET or MOVE validity
    /// (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation"/>), asked whatever the suboption says. The two differ:
    /// §2023:14.8.2.3.3 rule 2 a) reads a numeric formal as a COMPUTE receiver, rule 4 d) as a MOVE receiver, so a pair can conform and
    /// not match. COBOL-2002 binds by name (§2002:9.3.5) and asks no match.
    /// <para>⛔ AN ACTIVE-CLASS FORMAL'S SET IS THE ONE THE CONFORMANCE RULE STATES (docs/conformance/3/D-ACTIVE-CLASS-MATCH.md, kb/Work PB7819). The class such a
    /// formal means is the invocation's, which the SET rules, read against the formal alone, do not know: they admit no ONLY sender (§2023:14.9.39.3 SR14).
    /// §2023:14.8.2.3.3 names the receiving operand of the activating unit, "an object reference described with that object-class-name and the ONLY phrase" for a method
    /// invoked with one, so the match asks <see cref="OoConformance.ActiveClassFormalMismatch"/>, the relation the conformance asked. A pair it admits is an exact match (2 d) and e):
    /// the argument evaluates to an object of the class the method is invoked with, or to its factory object).</para>
    /// <para>An argument the source writes as a <paramref name="literal"/>, no figurative constant and no function's value the binder folded, is described for the exact match as the
    /// data item it is equivalent to (<see cref="ActivationDescriptions.OfLiteral"/>), and one the formal truncates matches in resolution step 5 alone (<see cref="LiteralTruncation"/>).</para></summary>
    private ArgumentVerdict ContentArgumentVerdict(OoFormal formal, BoundCallArg argument, ObjectRefDescriptor? invokedWith = null, bool literal = false)
    {
        if (ActivationDescriptions.EitherRefused(formal.Item, argument.Place?.Item)) return default;
        if (host.Params.ContentConformanceReason(formal.Item, argument, invokedWith) is { } refusal)
            return ArgumentVerdict.Refused(refusal);
        if (!WiseOwl.Cobol.Runtime.DialectBehaviors.IsActive(WiseOwl.Cobol.Runtime.DialectBehavior.MethodResolutionBySignatureMatch,
                ctx.Edition.DialectLevel))
            return default;
        if (ActivationDescriptions.OfCallArgument(argument, prototypeRestriction: null, host.OoClasses) is not { } a
            || ActivationDescriptions.OfFormal(formal, host.OoClasses) is not { } f) return default;
        var clauses = ConformanceChapter.Of(ctx.Edition.Edition);
        if (formal.Item.Pic?.ObjectRef is { Kind: ObjectRefKind.ActiveClass } activeClass && invokedWith is { } invocation
            && argument.Place?.DescribedItem?.Pic is { Category: PicCategory.ObjectReference } reference)
        {
            string? mismatch = OoConformance.ActiveClassFormalMismatch(host.OoClasses, activeClass, reference.ObjectRef ?? ObjectRefDescriptor.Universal,
                invocation, byReference: false, OoConformance.SetRules(ctx.Edition.Edition), clauses);
            return new ArgumentVerdict(null, mismatch is null ? null : $"{mismatch} (ISO {clauses.MethodMatch} GRL3.{(formal.ByValue ? '5' : '4')}c)", Exact: mismatch is null)
                { ByName = OfAnotherSignature(argument, formal.ByValue) };
        }
        var described = literal ? ActivationDescriptions.OfLiteral(argument, ctx.Edition) : a;
        var ofOtherKind = !_resolvedByObject || ActivationDescriptions.OfOtherKind(formal) is not { } other
                || WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation(a, other, clauses) is not null ? MethodMatch.None
            : DescribedAs(other) ? MethodMatch.Exact : MethodMatch.Match;
        return new ArgumentVerdict(null, WiseOwl.Cobol.Runtime.ActivationMatch.ContentMatchViolation(a, f, clauses), DescribedAs(f), ofOtherKind)
            { Truncated = literal && LiteralTruncation.Truncates(argument, formal.Item), ByName = OfAnotherSignature(argument, formal.ByValue, literal) };

        bool DescribedAs(WiseOwl.Cobol.Runtime.ActivationDescription parameter) => described is { } d && WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike(d, parameter, clauses);
    }

    /// <summary><paramref name="argument"/>, passed by content or by value, for a method whose parameter this statement does not see (<see cref="BoundInvokeArg.ByName"/>), or null when the
    /// class of the object cannot have one. A <paramref name="literal"/> is described for the exact match as the data item it is equivalent to, and with the positions a parameter may truncate.</summary>
    private ArgumentByName? OfAnotherSignature(BoundCallArg argument, bool byValue, bool literal = false) =>
        !_resolvedByObject || ActivationDescriptions.OfCallArgument(argument, ctx.Symbols.Prototypes.RestrictionOf(argument.Address), host.OoClasses) is not { } description ? null
            : new(description, literal ? ActivationDescriptions.OfLiteral(argument, ctx.Edition) : description, literal ? LiteralTruncation.ShapeOf(argument) : null, argument,
                byValue ? CobolPassMode.Value : CobolPassMode.Content);

    /// <summary>Whether an argument passed by content or by value is an EXACT match of its formal (§2023:9.3.6, the three criteria after match
    /// rule 7): the same class and category, the same object reference description, or the same clauses (<see cref="WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike"/>).</summary>
    private bool SameDescription(OoFormal formal, BoundCallArg argument) =>
        ActivationDescriptions.OfCallArgument(argument, prototypeRestriction: null, host.OoClasses) is { } a
        && ActivationDescriptions.OfFormal(formal, host.OoClasses) is { } f
        && WiseOwl.Cobol.Runtime.ActivationMatch.DescribedAlike(a, f, ConformanceChapter.Of(ctx.Edition.Edition));

    /// <summary>The typed lane's two answers for one argument (<see cref="ByReferenceArgumentVerdict"/>,
    /// <see cref="ContentArgumentVerdict"/>), one per rule and each asked at its own time: <paramref name="Refusal"/>, the reason
    /// the source violates §2023:14.9.23.3 SR5c's conformance (null when it conforms), a compile-time rule that §2023:4.2.2's
    /// suboption may suppress; and <paramref name="NoMatch"/>, the reason the argument does not match its formal under §2023:9.3.6
    /// match rule 3, 4 or 5, so no method is located and the statement raises EC-OO-METHOD when it runs (null when it matches;
    /// null at COBOL-2002, which binds by name). Method resolution is a general rule of the run time, which no compile option
    /// turns off (kb/Work PB7520); an elementary BY REFERENCE pair that does not match also fails its conformance, so both are
    /// set. <paramref name="Exact"/> is whether an argument passed by content or by value that matches is an exact match
    /// (<see cref="SameDescription"/>); one passed by reference always is (§2023:9.3.6). <paramref name="OfOtherKind"/> is how the argument meets
    /// the parameter of a method of the name whose parameter is of the other kind (<see cref="ActivationDescriptions.OfOtherKind"/>), asked when the class of the object makes the search.</summary>
    internal readonly record struct ArgumentVerdict(string? Refusal, string? NoMatch, bool Exact = false, MethodMatch OfOtherKind = MethodMatch.None)
    {
        /// <summary>The verdict of a pair that matches, or whose refusal is <paramref name="refusal"/>.</summary>
        public static ArgumentVerdict Refused(string? refusal) => new(refusal, null);

        /// <summary>The length that decides the match when the statement runs (<see cref="BoundInvokeArg.MatchingLength"/>), or null.</summary>
        public int? MatchingLength { get; init; }

        /// <summary>Whether the argument is a literal the parameter truncates (<see cref="LiteralTruncation"/>), so that it matches in resolution step 5 only.</summary>
        public bool Truncated { get; init; }

        /// <summary>The argument for a method of another signature (<see cref="BoundInvokeArg.ByName"/>).</summary>
        public ArgumentByName? ByName { get; init; }
    }

    // ── Method-context control flow (deep-dive D8) ──────────────────────────────────────────────────────────

    /// <summary>GOBACK inside a METHOD (§2023:14.9.18.4 GR4): terminate the METHOD, control back to the INVOKE site.
    /// The RETURNING-item delivery is the method entry's job (slice 2 — no formals yet).
    /// <para>⛔ IT TAKES THE DECODED PHRASES, NEVER THE PARSE NODE. While it took the
    /// <c>GobackStatementContext</c> it re-decided which phrases existed and read only two of the three, so the
    /// 2023 status phrase was dropped in silence here — §2023:14.9.18.3 SR6/SR7/SR8 and the COBOL-2023 introduction
    /// gate never ran on a method's GOBACK. <c>CallBinder.DecodeGobackPhrases</c> now reads the rule ONCE, before
    /// the §2023:14.9.18.4 GR2/GR4 fork, so this arm cannot be reached without every phrase having been decoded and
    /// screened.</para>
    /// <para>THE STATUS PHRASE IS SCREENED AND THEN INERT, and that is the standard's own division: §2023:14.9.18.3's
    /// syntax rules carry no context qualifier, while EVERY general rule that gives the phrase an effect —
    /// GR7, GR8, GR9 and GR10 — opens "If the GOBACK … is executing in a main program". A method is never a main
    /// program, so there is no operating-system indication for this return to carry and nothing to put on
    /// <see cref="BoundMethodReturn"/>; the phrase's whole force in a method is its syntax rules, which
    /// <c>CallBinder.GobackPhrases.Status</c> has already applied.</para></summary>
    public BoundStatement OoBindMethodGoback(in CallBinder.GobackPhrases p)
    {
        if (p.Returning is not null)
            return new BoundUnsupported("GOBACK with a RETURNING/GIVING phrase inside a method "
                + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.17.3 GR4", "§2023:14.9.18.4 GR4", y2014: "§2014:14.9.17.3 GR4")} returns the METHOD's RETURNING item — an activation-result form)");
        return new BoundMethodReturn(OoBindMethodRaising(p.Raising, EcRaiseSite.Goback));
    }

    /// <summary>Bind a method-context RAISING phrase (§2023:14.9.18.4 GR1b — staged before the MethodReturn
    /// throw; the INVOKE site picks up). The <see cref="EcRaiseSite"/> carries which of the two statements this
    /// is (GOBACK §2023:14.9.18.3 / EXIT METHOD §2023:14.9.14.3).
    /// <para>⛔ THIS ARM DOES NOT DECIDE THE LAST PHRASE'S PLACEMENT. Refusing
    /// <c>RAISING LAST</c> UNCONDITIONALLY inside a method would quote §2023:14.9.18.3 SR5's two
    /// admitted positions and then reject source sitting in one of them — a WHEN phrase of an exception-
    /// checking PERFORM, which a method body may contain. SR5 has no method qualifier, so the method arm
    /// asks the SAME <c>PlacementRules.RefusedRaisingLastHere</c> screen the program arm asks, inside the shared
    /// <c>RaisingBinder.EcBindRaising</c>; a method's own declaratives are the other position it admits.</para></summary>
    private BoundRaising? OoBindMethodRaising(Core.RaisingPhraseContext? raising, EcRaiseSite site) =>
        raising is null ? null : host.Raising.EcBindRaising(raising, raising.Start.Line, site);

    /// <summary>EXIT METHOD (pre-2023 editions — REMOVED by 2023, Annex E.2; the <c>exit-method-window</c>
    /// registry row already flags 0900/0902 at the window edges): inside a method it is the method-return
    /// synonym (≡ the §2023:14.9.18.4 GR4 GOBACK); outside one it violates its placement rule.</summary>
    public BoundStatement OoBindExitMethod(Core.ExitStatementContext e)
    {
        // The pre-2023 METHOD format's placement rule, through the ONE bind-position probe the other EXIT
        // formats ask — §2023:14.2.2 SR10's source-element kind.
        if (ctx.Enclosing.SourceElement is not SourceElementKind.MethodDefinition)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ExitStatementPlacement,
                "EXIT METHOD may be specified only in a method definition (ISO §2023:14.9.14 — the method form "
                + "of the EXIT statement; this is not a method procedure division)");
        }
        // §2002:14.8.13.2 SR2 — a flat prohibition over every EXIT format.
        if (PlacementRules.RefusedInGlobalDeclarative(ctx, EcRaiseSite.Exit("EXIT METHOD")))
            return BoundRejected.Reported(ctx.Edition);
        return new BoundMethodReturn(OoBindMethodRaising(e.raisingPhrase(), EcRaiseSite.Exit("EXIT METHOD")));
    }

    /// <summary>What an inline invocation's RETURNING item shall not be described with, by edition: ANY LENGTH at 2002 (and at 85,
    /// which has no methods: its edition gate reads 2002), ANY LENGTH or ACTIVE-CLASS from 2014.</summary>
    private static string InlineReturningShapeRule(EditionInfo edition)
    {
        const string y2002 = "described with the ANY LENGTH clause (ISO §2002:8.4.2.4.2 SR4)";
        const string from2014 = "described with the ANY LENGTH clause or with the ACTIVE-CLASS phrase (ISO §2023:8.4.3.4.3 SR4)";
        return edition.Cite(y2002, from2014, y2002, from2014);
    }
}
