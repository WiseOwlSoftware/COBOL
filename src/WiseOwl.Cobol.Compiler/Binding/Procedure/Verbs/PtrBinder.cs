// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The data-pointer statement slice (Phase-4b increment 2 — ISO §2023:14.9.39 Formats 7/10, §2023:14.9.3 ALLOCATE,
/// §2023:14.9.15 FREE; INTERPROGRAM_DESIGN.md D1). All semantic
/// resolution happens here once: receiver/sender category checks (the 0869 pointer band), the BASED-receiver
/// rule (SR18), edition gates via the registry (binder-side — a grammar predicate would fall through to the
/// OTHER SET alternatives and mis-diagnose), and the staged-loud residue (qualified/subscripted ADDRESS OF
/// operands).
/// P7 Step 10g: a real collaborator over <see cref="BinderContext"/> — the tri-state
/// <see cref="TryBindSetUpDown"/> contract (null = fall through to the index path · BoundNop = error
/// consumed · node = bound) and the non-consuming first-target peek move VERBATIM.
/// <para>⛔ NO NAME LOOKUP LIVES HERE. Every operand resolves through <see cref="ReferenceResolver"/> — a place
/// via <c>OperandBinder.ResolveSending</c>/<c>ResolveReceiving</c> by its role, a declaration
/// via <c>DeclarationOf</c> — so the scoping rules are the resolver's in ONE
/// place. A raw <c>ctx.Data.ByName</c> lookup in <c>PtrResolveBased</c> (a SymbolTable bypass) would answer a
/// scoped question from the unit-wide map, so inside a method definition the §2023:14.9.39.3 SR18 / §2023:14.9.3.3 SR1
/// based-item verdict would be wrong in both directions.</para></summary>
internal sealed class PtrBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>⛔ THE ONE BINDER FOR THE WHOLE PRINTED SET FORMAT 7 (ISO §2023:14.9.39.2).
    /// <para>The rendered figure (PDF p760 / folio 730) is
    /// <c>SET { ADDRESS OF data-name-1 | identifier-5 } … TO identifier-6</c>: the brace is a plain required
    /// choice, the <c>…</c> is OUTSIDE it, so the statement carries a LIST of receiving operands, each
    /// independently either spelling and mixable in one statement, over ONE sender. §2023:14.9.39.4 GR12 ("the
    /// address identified by identifier-6 is stored in each data item referenced by identifier-5 IN THE ORDER
    /// SPECIFIED") and GR13 (the same sentence for data-name-1) are then ONE loop over that list, each operand
    /// taking its own rule — which is exactly how the standard writes them.</para>
    /// <para>Before this the grammar held two fixed productions split on the SENDER's spelling, each with arity
    /// one, and this method branched on <c>GetChild(1)</c>. Four cells of the printed cross-product could not be
    /// written at all, so SR17 and SR18 were unreachable on every one of them.</para>
    /// <para>The sender is bound ONCE, before any receiver is resolved, which is GR12/GR13's "the address
    /// identified by identifier-6" read once — a receiver may name the sender's own item.</para>
    /// <para>The grammar has ONE <c>setToStatement</c> rule for every <c>SET … TO</c> shape, and
    /// SetBinder sends a statement here when it SPELLS the ADDRESS phrase (<c>SetToStatementCst.SpellsAddressPhrase</c>).
    /// Its sender is then the rule's NULL arm, its data-address-identifier arm, or its arithmeticExpression arm, which
    /// SetSenders has classified into <paramref name="arithmeticSender"/> (null for the other two arms).</para></summary>
    public BoundStatement BindSetAddress(Core.SetToStatementContext sa, SetSender? arithmeticSender)
    {
        // SET ADDRESS OF (§2023:14.9.39 Format 7) is a COBOL-2002 introduction; the edition gate lives in the
        // post-bind VersionConformancePass (PHASE-03 Step 14b) as a parse-tree override on this spelling.
        var send = sa.setToSender();
        Place? source = null;
        BoundAddressOf? address = null;
        bool toNull = send.predefinedNull() is not null;
        Core.DataReferenceContext? senderRef = null;
        if (send.dataAddressIdentifier() is { } dai)
        {
            // identifier-6 as a §2023:8.4.3.11 data-address-identifier — §2023:8.4.3.11.4 GR1: "Data-address-identifier
            // creates a unique data item of class pointer and category data-pointer", which is precisely what
            // SR17's second sentence ("Identifier-6 shall be of category data-pointer") demands of it.
            if (host.AddressId.BindDataAddress(dai) is not { } addr) return BoundRejected.Reported(ctx.Edition);
            address = addr;
        }
        else if (!toNull && arithmeticSender is { Ref: { } sref })
        {
            // SR19 first sentence's "shall reference a data-pointer" — identifier-6 as a plain pointer item.
            if (PtrResolvePointer(sref, "identifier-6, the sending operand of SET Format 7 "
                                        + $"({Set7Citations(withFormat: false)})", PointerOperandRole.Sending) is not { } src)
                return BoundRejected.Reported(ctx.Edition);
            source = src;
            senderRef = sref;
        }
        else if (!toNull)
        {
            // identifier-6 written as another identifier format (§2023:8.4.3.1.3 SR1): a function-identifier or an inline
            // method invocation references a temporary data item (§2023:8.4.3.2.1, §2023:8.4.3.4.4 GR1), which SR17 asks to be of
            // category data-pointer, exactly as SetPointerBinder.BindSetPointer asks it of the identifier-5 route. SELF / SUPER,
            // a literal and an arithmetic expression are no data-pointer at all.
            if (arithmeticSender is not { Predefined: null, TemporaryItem: { Item.Pic.Category: PicCategory.Pointer } temp })
            {
                string written = arithmeticSender?.Text ?? WrittenSource.Of(send);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    $"'{written}': identifier-6, the sending operand of SET Format 7, shall be of category "
                    + "data-pointer — the predefined address NULL, a USAGE POINTER data item, a function-identifier or "
                    + "inline method invocation of category data-pointer, or ADDRESS OF an identifier "
                    + $"({Set7Citations(withFormat: true)})");
            }
            source = temp;
        }
        // ⛔ IDENTIFIER-6'S RESTRICTION, DERIVED ONCE. §2023:14.9.39.3 SR19's three sentences all compare a RECEIVER's
        // restriction against identifier-6's, and identifier-6 has one whichever spelling it takes: a pointer
        // item's own declared `TO type-name-1` (§2023:13.18.60.4 GR23), or, for a data-address-identifier, the one
        // §2023:8.4.3.11.4 GR2 gives it ("If identifier-1 is a strongly-typed group item or a restricted
        // data-pointer, the data-address-identifier is a restricted data-pointer that is restricted to the type
        // of identifier-1"). It is a property of the SENDER, which is ONE operand outside the printed
        // repetition, so deriving it per receiver would be the same rule written twice. `default`, no restriction, for TO
        // NULL: SR19 admits NULL opposite identifier-5 alone (its first sentence, "shall be the predefined address NULL or …").
        var senderRestriction = address is { } addrSend ? StrongTypeModel.AddressOfRestriction(addrSend.Item)
                              : source is { } ptrSend ? StrongTypeModel.PointerRestriction(ptrSend.Item)
                              : default;
        Antlr4.Runtime.ParserRuleContext writtenSender = send.dataAddressIdentifier()?.dataReference() ?? senderRef ?? (Antlr4.Runtime.ParserRuleContext)send;
        string senderText = toNull ? "NULL"
            : send.dataAddressIdentifier()?.dataReference() is { } daiRef ? WrittenSource.Of(daiRef)
            : senderRef is not null ? WrittenSource.Of(senderRef)
            : arithmeticSender!.Text;

        var receivers = new List<BoundPointerReceiver>(sa.setToReceiver().Length);
        foreach (var r in sa.setToReceiver())
        {
            var dref = r.dataReference();
            if (r.ADDRESS() is not null)
            {
                // data-name-1 — §2023:14.9.39.3 SR18 "Data-name-1 shall be a based data item" (the IBM
                // non-BASED-LINKAGE idiom is a rejected non-ISO extension); GR13 assigns the address to it.
                if (PtrResolveBased(dref) is not { } based) return BoundRejected.Reported(ctx.Edition);   // 0869 reported
                // §2023:14.9.39.3 SR19, second sentence: "If data-name-1 is a strongly-typed group item or a
                // restricted pointer, identifier-6 shall reference a data-pointer restricted to the type of
                // data-name-1." Asked PER RECEIVER, because the restriction is data-name-1's, not the
                // statement's — a mixed list may hold a restricted receiver beside an unrestricted one.
                // ⛔ AND AGAINST IDENTIFIER-6 IN EITHER SPELLING. The predecessor arm compared only against a
                // PLAIN pointer sender, because `SET ADDRESS OF based TO ADDRESS OF x` was a parse error and
                // the case could not arise; it can now, and §2023:8.4.3.11.4 GR2 gives that sender a restriction of
                // its own, so leaving it out would under-reject exactly the shape this landing opened.
                // ⛔ TO NULL IS SCREENED TOO (kb/Work PB7702): the second sentence has no "the predefined address NULL or", which the
                // first one writes for identifier-5, so NULL, a data-pointer restricted to no type, is no sender for a
                // strongly-typed group or a restricted pointer. FREE and ALLOCATE, which set that address to NULL themselves
                // (§2023:14.9.15.4, §2023:14.9.3.4), are no SET.
                if (!ScreenBasedReceiverRestriction(based, senderRestriction, senderText,
                                                               addressSender: address is not null, toNull, writtenSender))
                    return BoundRejected.Reported(ctx.Edition);
                receivers.Add(new BoundPointerReceiver(null, based) { BasedWritten = BasedPlace(based) });
                continue;
            }
            // identifier-5 — SR17 "Identifier-5 shall reference a data item of category data-pointer";
            // GR12 stores the address into it.
            // ⛔ THE RULE'S OWN WORDS, AND NO U+2026 (the diagnostic renderer transliterates
            // an ellipsis to ASCII, so a message spelling the statement with one reads as `SET . TO …`). The
            // text names the RECEIVER's role, not the SENDER's spelling ("the receiver of SET … TO ADDRESS OF" is false
            // for every Format-7 sender that is a plain pointer or NULL, and those reach this screen,
            // because the receiving LIST may mix the two spellings).
            if (PtrResolvePointer(dref, "identifier-5, a receiving operand of SET Format 7 "
                                      + $"({Set7Citations(withFormat: false)})", PointerOperandRole.ReceivingAtStore) is not { } tp) return BoundRejected.Reported(ctx.Edition);
            // §2023:14.9.39.3 SR19's first sentence over identifier-5 ("If identifier-5 references a restricted
            // data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer
            // restricted to the same type") and SR20's converse, which the ADDRESS OF sender supplies through
            // §2023:8.4.3.11.4 GR2. ⛔ TO NULL is admitted by SR19's own words and is screened by neither.
            if (!toNull && !host.PointerStore.ScreenPointerReceiverRestriction(tp, WrittenSource.Of(dref), senderRestriction, senderText,
                                                            addressSender: address is not null, writtenSender))
                return BoundRejected.Reported(ctx.Edition);
            receivers.Add(new BoundPointerReceiver(tp, null));
        }
        ctx.Data.Procedure.ClaimInterleavedReceiver(receivers.Select(r => r.Pointer));   // GR12: each identified immediately before its store
        return new BoundSetPointer(receivers, source, toNull, address);
    }

    /// <summary>§2023:14.9.39.3 SR19 over ONE <c>ADDRESS OF data-name-1</c> receiver of a Format-7 statement — BOTH of the
    /// rule's sentences that name data-name-1, written once (the identifier-5 receivers' pair is
    /// <see cref="PointerStoreScreen.ScreenPointerReceiverRestriction"/>). Asked PER RECEIVER, because the restriction is data-name-1's,
    /// not the statement's — a mixed list may hold a restricted receiver beside an unrestricted one — and against
    /// identifier-6 in EITHER spelling (<paramref name="senderRestriction"/> is §2023:13.18.60.4 GR23's for a pointer
    /// item, §2023:8.4.3.11.4 GR2's for an <c>ADDRESS OF</c>, no restriction for NULL, which the first sentence below therefore refuses: only
    /// identifier-5's sentence says "shall be the predefined address NULL or").
    /// <list type="number">
    ///   <item>"If data-name-1 is a strongly-typed group item or a restricted pointer, identifier-6 shall reference a
    ///         data-pointer restricted to the type of data-name-1."</item>
    ///   <item>"If identifier-6 references a restricted data-pointer, either identifier-5 shall reference a
    ///         data-pointer restricted to the same type or data-name-1 shall be a typed item of the type to which
    ///         identifier-6 is restricted." With data-name-1 as the receiver there IS no identifier-5, so the second
    ///         leg is the only one: an UNTYPED based item over a restricted pointer would otherwise read the typed
    ///         storage through a window with no type, which is exactly the Annex D.9.2.2 guarantee a restricted
    ///         data-pointer exists to give. "A typed item of the type" is data-name-1's TYPE clause — for a
    ///         restricted pointer too, whose own type is the TYPEDEF it was declared with.</item>
    /// </list></summary>
    private bool ScreenBasedReceiverRestriction(DataItem based, StrongTypeModel.TypeRestriction senderRestriction,
        string senderText, bool addressSender, bool toNull,
        Antlr4.Runtime.ParserRuleContext writtenSender)
    {
        using var atSender = ctx.Edition.At(writtenSender);
        // "The type of data-name-1" — the SAME derivation §2023:8.4.3.11.4 GR2 spends on "the type of identifier-1", because
        // the address SET ADDRESS OF stores is exactly what ADDRESS OF data-name-1 would yield: a strongly-typed
        // group's type, or, for a restricted pointer, the pointer item's OWN type (the TYPEDEF it was declared with),
        // never the type its value addresses.
        var needed = StrongTypeModel.AddressOfRestriction(based);
        if (needed.IsRestricted && !StrongTypeModel.SameRestriction(needed, senderRestriction, ctx.Edition.Edition))
        {
            host.PointerStore.RejectRestriction($"'{senderText}'",
                $"the receiver of SET ADDRESS OF is restricted to type '{needed}', so the sender shall "
                + "reference a data-pointer restricted to the same type (ISO §2023:14.9.39.3 SR19, second sentence"
                + (toNull ? ", which unlike the first does not admit the predefined address NULL)" : ")"));
            return false;
        }
        if (senderRestriction.IsRestricted
            && !StrongTypeModel.SameRestriction(StrongTypeModel.TypedItemType(based), senderRestriction, ctx.Edition.Edition))
        {
            host.PointerStore.RejectRestriction($"'{senderText}'",
                $"the sender{(addressSender ? $" (ADDRESS OF a strongly-typed group — {ctx.Edition.Edition.CiteByChain("§2023:8.4.3.11.4 GR2", y2002: "§2002:8.4.2.11.3 GR2", y2014: "§2014:8.4.2.11.3 GR2")})" : "")} is a "
                + $"data-pointer restricted to type '{senderRestriction}', and the receiving based "
                + $"item '{based.DisplayName}' is "
                + (StrongTypeModel.TypedItemType(based).IsRestricted
                    ? $"a typed item of type '{StrongTypeModel.TypedItemType(based)}'" : "untyped")
                + " — SET ADDRESS OF has no identifier-5, so data-name-1 shall be a typed item of the type to which "
                + "the sender is restricted (ISO §2023:14.9.39.3 SR19, third sentence)");
            return false;
        }
        return true;
    }

    /// <summary>§2023:14.8.2's verdict for ONE address-identifier ARGUMENT against its formal parameter — the CALL
    /// argument and the INVOKE argument alike, because §2023:14.9.23.3 SR5c sends
    /// INVOKE to the same "14.8.2, Parameters" CALL reads. Both passing regimes reach the same law: BY REFERENCE is
    /// §2023:14.8.2.3.2's class-pointer paragraph — "If either the argument or the formal parameter is of class
    /// pointer, the corresponding formal parameter or argument shall be of class pointer and the corresponding
    /// items shall be of the same category. If either is a restricted pointer, both shall be restricted and of the
    /// same type" — and BY CONTENT / BY VALUE is §2023:14.8.2.3.3 GR2's "as if a SET statement were performed … with the
    /// argument as the sending operand", whose Format 7 / Format 9 rules (§2023:14.9.39.3 SR17/SR19, SR21/SR22) demand
    /// the category and the restriction each constrains. The category is §2023:8.4.3.11.4 GR1 (data-pointer) or §2023:8.4.3.13.4
    /// GR1 (program-pointer); the restriction is §2023:8.4.3.11.4 GR2 (the type of a strongly-typed identifier-1) or
    /// §2023:8.4.3.13.4 GR3 (program-prototype-name-1). ⛔ THE TWO REGIMES DIFFER FOR A PROGRAM-POINTER: BY REFERENCE
    /// refuses either side restricted alone, but SR22 constrains only a restricted RECEIVER (the formal), so BY CONTENT / BY VALUE
    /// admit a restricted argument to an unrestricted formal. Both are asked of
    /// <see cref="PrototypeSignatures.ProgramPointerStore"/>, in the regime <paramref name="mode"/> selects. (The data-pointer arm
    /// is one relation in both: SR19's third sentence makes the SET symmetric too.) Null when conformant.</summary>
    /// <param name="mode">How the argument is passed: <see cref="CobolPassMode.Reference"/> or a sending mode.</param>
    internal string? AddressConformanceReason(DataItem formal, BoundAddressOperand address, CobolPassMode mode)
    {
        var fcat = formal.Pic?.Category;
        // Every citation is the edition in force's own; pointers and address-identifiers
        // came with COBOL-2002, so CiteRuleFrom2002.
        var edition = ctx.Edition.Edition;
        if (address.Data is { } da)
        {
            if (fcat is not PicCategory.Pointer)
                return "a data-address-identifier is a data item of category data-pointer ("
                    + edition.CiteRuleFrom2002("§2002:8.4.2.11.3 GR1", "§2023:8.4.3.11.4 GR1", "§2014:8.4.2.11.3 GR1")
                    + $"), so the formal parameter shall be of category data-pointer ({ByReferenceRule(edition)} / {SendingRule(edition)})";
            var argR = StrongTypeModel.AddressOfRestriction(da.Item);
            var formalR = StrongTypeModel.PointerRestriction(formal);
            return StrongTypeModel.DataPointerStore(formalR, argR, ctx.Edition.Edition) is not StrongTypeModel.DataPointerStoreFault.None
                ? $"one is a RESTRICTED data-pointer and the other is not restricted to the same type (argument: "
                  + $"{argR}; formal: {formalR}) — if either is a restricted pointer, both shall be restricted and "
                  + $"of the same type ({ByReferenceRule(edition)}; "
                  + edition.CiteRuleFrom2002("§2002:8.4.2.11.3 GR2", "§2023:8.4.3.11.4 GR2", "§2014:8.4.2.11.3 GR2") + ")"
                : null;
        }
        if (address.Program is { } pa)
        {
            if (fcat is not PicCategory.ProgramPointer)
                return "a program-address-identifier is a data item of category program-pointer ("
                    + edition.CiteRuleFrom2002("§2002:8.4.2.12.3 GR1", "§2023:8.4.3.13.4 GR1", "§2014:8.4.2.13.3 GR1")
                    + $"), so the formal parameter shall be of category program-pointer ({ByReferenceRule(edition)} / {SendingRule(edition)})";
            // The restriction relation is the ONE program-pointer store predicate, in the regime the passing mode selects:
            // BY REFERENCE is symmetric — "If either is a restricted pointer, both shall be restricted"
            // (§2023:14.8.2.3.2 GR4b) — while BY CONTENT and BY VALUE are the SET the standard names (§2023:14.8.2.3.3 GR2),
            // whose SR22 constrains only a RESTRICTED receiver: an unrestricted formal takes a restricted argument.
            string? formalProto = formal.Pic?.RestrictedPrototypeName;
            bool byReference = mode is CobolPassMode.Reference;
            var fault = PrototypeSignatures.ProgramPointerStore(
                byReference ? PrototypeSignatures.ProgramPointerRegime.ByReference : PrototypeSignatures.ProgramPointerRegime.Set,
                formalProto, ctx.Symbols.Prototypes.ProgramSignatureOf(formal), pa.Prototype, ctx.Symbols.Prototypes.ProgramSignatureOf(pa));
            if (fault is PrototypeSignatures.ProgramPointerStoreFault.None) return null;
            string addressRule = edition.CiteRuleFrom2002("§2002:8.4.2.12.3 GR3", "§2023:8.4.3.13.4 GR3", "§2014:8.4.2.13.3 GR3");
            return $"{(byReference ? "one is a RESTRICTED program-pointer and the other is not restricted to a program-prototype of "
                                   + "the same signature" : "the formal parameter is a RESTRICTED program-pointer and the argument is not restricted to a "
                                   + "program-prototype of the same signature")} (argument: {pa.Prototype ?? "unrestricted"}; formal: "
                 + $"{formalProto ?? "unrestricted"}) — "
                 + (byReference
                     ? $"{ByReferenceRule(edition)}; {addressRule}"
                     : $"{SendingRule(edition)}, which applies the SET rules; "
                       + edition.CiteRuleFrom2002("§2002:14.8.35.2 SR21", "§2023:14.9.39.3 SR22", "§2014:14.9.35.2 SR22")
                       + $"; {addressRule}");
        }
        if (address.Function is { } fa)
        {
            if (fcat is not PicCategory.FunctionPointer)
                return "a function-address-identifier is a data item of category function-pointer ("
                    + edition.CiteRuleFrom2014("§2014:8.4.2.12.3 GR1", "§2023:8.4.3.12.4 GR1")
                    + $"), so the formal parameter shall be of category function-pointer ({ByReferenceRule(edition)} / {SendingRule(edition)})";
            // identifier-1 names its function when the statement runs, so its signature is asked then where the argument is SET into the formal
            // (§2023:14.9.39.4 GR14, BoundCallArg.IsSetFunctionPointer). BY REFERENCE has no such statement: "If either is a restricted pointer, both shall
            // be restricted" (§2023:14.8.2.3.2), a FUNCTION-POINTER formal always is, and only function-prototype-name-1 restricts the address (GR3).
            string? formalProto = formal.Pic?.RestrictedPrototypeName;
            bool byReference = mode is CobolPassMode.Reference;
            if (fa.Prototype is null ? !byReference
                : !PrototypeSignatures.Differ(ctx.Symbols.Prototypes.FunctionSignatureOf(formal), fa.Restriction?.Signature)) return null;
            return $"the formal parameter is a function-pointer restricted to function-prototype '{formalProto}' and the argument is not restricted to a "
                 + $"function-prototype of the same signature (argument: {fa.Prototype ?? "unrestricted"}) — "
                 + (byReference ? ByReferenceRule(edition)
                     : $"{SendingRule(edition)}, which applies the SET rules; {edition.CiteRuleFrom2014("§2014:14.9.35.2 SR20", "§2023:14.9.39.3 SR20")}")
                 + $"; {edition.CiteRuleFrom2014("§2014:8.4.2.12.3 GR3", "§2023:8.4.3.12.4 GR3")}";
        }
        return null;
    }

    /// <summary>The class-pointer paragraph of an argument passed BY REFERENCE as the edition in force numbers it: COBOL-2002 and
    /// COBOL-2014 state it as unnumbered prose of their clause, so the clause is cited there.</summary>
    private static string ByReferenceRule(EditionInfo edition) =>
        edition.CiteRuleFrom2002("§2002:14.7.1.2.1", "§2023:14.8.2.3.2 GR4b", "§2014:14.8.1.2.1");

    /// <summary>The class-pointer paragraph of an argument passed BY CONTENT or BY VALUE ("as if a SET statement were performed") as the
    /// edition in force numbers it; unnumbered prose of its clause at COBOL-2002 and COBOL-2014.</summary>
    private static string SendingRule(EditionInfo edition) =>
        edition.CiteRuleFrom2002("§2002:14.7.1.2.2", "§2023:14.8.2.3.3 GR2", "§2014:14.8.1.2.2");

    /// <summary>Bind ALLOCATE (ISO §2023:14.9.3, both formats). The INITIALIZED based form lowers per GR7 to the
    /// allocation followed by EXACTLY the spec's <c>INITIALIZE data-name-1 WITH FILLER ALL TO VALUE THEN TO
    /// DEFAULT</c> expansion (the ONE INITIALIZE mechanism, <see cref="InitializeBinder.BindAllocateInitialized"/>),
    /// carried as a <see cref="BoundSequence"/>.</summary>
    public BoundStatement BindAllocate(Core.AllocateStatementContext al)
    {
        // ALLOCATE (§2023:14.9.3) is a COBOL-2002 INTRODUCTION gate, now gated on RECOGNITION by the
        // VersionConformancePass parse-arm (VisitAllocateStatement, Step 14h.2) — so a below-2002 ALLOCATE is an
        // edition violation even when its RETURNING fails to resolve (SR3/0869), which a bound-arm gate lost when
        // binding errored to a BoundNop before a BoundAllocate was produced (the DEVLOG-724 CI-red finding).
        // The size is written before data-name-2 and is evaluated before it (§2023:14.6.4 GR7).
        var order = host.OperandOrder.Operands();
        var size = al.arithmeticExpression() is { } written ? order.Expr(() => host.Expr.BindExpr(written)) : null;
        Place? returning = null;
        Core.DataReferenceContext? returningRef = null;
        if (al.receivingIdentifier() is { } returningId)
        {
            // data-name-2 is a RECEIVING operand: an identifier format that is never one is refused by its own rule at
            // the chokepoint.
            if ((returningRef = returningId.dataReference()) is null)
            {
                _ = host.Receiving.ResolveReceiving(returningId);
                return BoundRejected.Reported(ctx.Edition);
            }
            using var atReturning = ctx.Edition.At(returningRef);
            if (order.Receiving(() => PtrResolvePointer(returningRef, "ALLOCATE RETURNING (ISO §2023:14.9.3.3 SR3 — category data-pointer)", PointerOperandRole.Receiving)) is not { } rp)
                return BoundRejected.Reported(ctx.Edition);
            returning = rp;
        }

        if (al.CHARACTERS() is not null)
        {
            // Form 1: ALLOCATE arithmetic-expression CHARACTERS [INITIALIZED] RETURNING pointer.
            if (returning is null)
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.PointerOperandShape,
                    "ALLOCATE CHARACTERS requires the RETURNING phrase (ISO §2023:14.9.3.3 SR2 — without a based "
                    + "item there is no other way to address the storage)");
            }
            // §2023:14.9.3.3 SR4, the CHARACTERS arm: "If data-name-2 references a restricted data-pointer,
            // data-name-1 shall be specified …" — and in Format 1 there IS no data-name-1, so a restricted
            // RETURNING can never be satisfied here. Screening it in this branch too is what keeps the rule from
            // being half-enforced: Form 1 and Form 2 are separate code paths.
            using var atReturning = ctx.Edition.At(returningRef);
            if (StrongTypeModel.PointerRestriction(returning.Item) is { IsRestricted: true } charsRestriction)
            {
                host.PointerStore.RejectRestriction($"'{WrittenSource.Of(returningRef!)}'",
                    $"the RETURNING data item is a data-pointer restricted to type '{charsRestriction}', which "
                    + "ALLOCATE CHARACTERS cannot satisfy — it specifies no data-name-1 to supply that type "
                    + "(ISO §2023:14.9.3.3 SR4)");
                return BoundRejected.Reported(ctx.Edition);
            }
            return new BoundAllocate(null, order.Of(size), al.INITIALIZED() is not null, returning);
        }

        // Form 2: ALLOCATE based-item [INITIALIZED] [RETURNING pointer].
        var basedRef = al.dataReference();
        if (PtrResolveBased(basedRef) is not { } based) return BoundRejected.Reported(ctx.Edition);
        // ⛔ §2023:14.9.3.3 SR4 AND SR5 — the restricted-data-pointer type-safety pair, BOTH directions. Without them
        // `01 T TYPEDEF STRONG. 02 F PIC 9(4). 01 V TYPE T BASED. 01 P USAGE POINTER. ALLOCATE V RETURNING P.` would bind
        // clean, silently defeating the Annex D.9.2.2 type-safety guarantee this whole model exists to provide.
        //   SR5: "If both data-name-1 and data-name-2 are specified and data-name-1 references a strongly-typed
        //         group item, the data item referenced by data-name-2 shall be restricted to the type of
        //         data-name-1."
        //   SR4: "If data-name-2 references a restricted data-pointer, data-name-1 shall be specified and shall
        //         reference a typed data item, and the data item referenced by data-name-2 shall be restricted to
        //         the type of data-name-1."  — the converse, which catches a restricted RETURNING over an
        //         untyped or absent based item.
        if (returning is { } ret)
        {
            using var atReturning = ctx.Edition.At(returningRef);
            var returningRestriction = StrongTypeModel.PointerRestriction(ret.Item);
            // ⛔ SR4 AND SR5 ASK ABOUT DIFFERENT THINGS, and conflating them rejects legal source. SR5's
            // antecedent is "data-name-1 references a STRONGLY-TYPED GROUP ITEM"; SR4's is "data-name-2
            // references a restricted data-pointer", and its requirement on data-name-1 is only that it
            // "reference a TYPED DATA ITEM" — which a WEAK typedef satisfies. So the two tests take different
            // type accessors: StrongGroupType for SR5, TypedItemType (the plain TYPE anchor) for SR4.
            var strongType = StrongTypeModel.StrongGroupType(based);
            var basedType = StrongTypeModel.TypedItemType(based);
            if (strongType.IsRestricted && !StrongTypeModel.SameRestriction(strongType, returningRestriction, ctx.Edition.Edition))
            {
                host.PointerStore.RejectRestriction($"'{WrittenSource.Of(returningRef!)}'",
                    $"'{WrittenSource.Of(basedRef)}' is a strongly-typed group item of type '{strongType}', so the "
                    + "RETURNING data item shall be a data-pointer restricted to that type (ISO §2023:14.9.3.3 SR5)");
                return BoundRejected.Reported(ctx.Edition);
            }
            if (returningRestriction.IsRestricted
                && !StrongTypeModel.SameRestriction(returningRestriction, basedType, ctx.Edition.Edition))
            {
                host.PointerStore.RejectRestriction($"'{WrittenSource.Of(returningRef!)}'",
                    $"the RETURNING data item is a data-pointer restricted to type '{returningRestriction}', so "
                    + $"'{WrittenSource.Of(basedRef)}' shall reference a typed data item of that type — it is "
                    + $"{(basedType.IsRestricted ? $"of type '{basedType}'" : "untyped")} (ISO §2023:14.9.3.3 SR4)");
                return BoundRejected.Reported(ctx.Edition);
            }
        }
        var alloc = new BoundAllocate(based, null, al.INITIALIZED() is not null, returning) { Written = BasedPlace(based) };
        if (al.INITIALIZED() is null) return alloc;
        // GR7: "the allocated storage is initialized as if an INITIALIZE data-name-1 WITH FILLER ALL TO VALUE
        // THEN TO DEFAULT statement were executed" — the lowering IS that statement's bind-time expansion,
        // sequenced AFTER the allocation so each store windows the cell the implicit pointer now addresses
        // (GR4a). The GR5 not-available leg (no storage to initialize) is unreachable in this managed model —
        // a form-2 request is the template width (> 0), and CobolPtr.Allocate always satisfies a positive size.
        return new BoundSequence([alloc, host.Init.BindAllocateInitialized(basedRef)]);
    }

    /// <summary>Bind FREE (ISO §2023:14.9.15.3 SR1 — every operand shall be category data-pointer; the vendor
    /// <c>FREE based-item</c> form is rejected, never silently mis-freed).</summary>
    public BoundStatement BindFree(Core.FreeStatementContext fr)
    {
        // FREE (§2023:14.9.15) is a COBOL-2002 introduction; edition gate moved to VersionConformancePass (Step 14b),
        // firing on the self-identifying BoundFree node.
        // ISO §2023:14.9.15.4 GR2 — one implicit FREE statement per data-name-1, in source order, and the resumption
        // point after an exception is "the next implicit FREE statement, if any" for BOTH the nonfatal and the
        // fatal arm ("If the exception condition is fatal and the applicable exception processing statements do
        // not result in abnormal run unit termination, processing resumes at the next implicit FREE statement").
        // The nonfatal EC-STORAGE-NOT-ALLOC arm already dispatches per operand at the operand's own site; the
        // FATAL arm unwinds to the statement's EC guard, which is a per-operand site only because of the series.
        var members = new List<BoundStatement>();
        foreach (var dref in fr.dataReference())
        {
            if (host.Statements.ImplicitStatement(() => PtrResolvePointer(dref, "a FREE operand (ISO §2023:14.9.15.3 SR1 — data-pointers only)",
                    PointerOperandRole.Receiving) is { } p ? new BoundFree([p]) : null) is not { } free)
                return BoundRejected.Reported(ctx.Edition);
            members.Add(free);
        }
        return BoundImplicitSeries.Of(members);
    }

    /// <summary>The SET UP/DOWN BY pointer arm (ISO §2023:14.9.39.2 Format 10): every receiving operand shall be of
    /// category data-pointer (§2023:14.9.39.3 SR23). GR19's non-integer-amount rule is a VALUE rule, realized EXACTLY
    /// at runtime (<c>CobolPtr.UpByScaled</c> → EC-SIZE-ADDRESS fatal; 2.0 moves by 2).
    /// <para>⛔ IT DOES NOT SNIFF A FORMAT, AND THE SR23 SCREEN COVERS EVERY OPERAND INCLUDING THE FIRST.
    /// Peeking <c>drefs[0]</c> and returning null for a non-pointer would give the SAME two
    /// operands a correct SR23 diagnostic when the pointer was written first and a run-time crash when it
    /// was written second — the format decided by source order, which is a variable in no rule of §2023:14.9.39. The
    /// selection is <see cref="SetFormatSelection"/>'s, over the whole receiving list, and this method is
    /// entered only once Format 10 has been chosen; the screen it keeps is the RULE, run uniformly.</para>
    /// <para>The screen resolves through <see cref="PtrResolvePointer"/> (the committing form), because
    /// a probe's Place is unscreened and must never enter the bound tree, and
    /// committing the FIRST operand's probe would make <c>SET P(XE) Q(XE) UP BY 4</c> diagnose COBOL0844 for Q and
    /// not for P — one statement, one rule, two verdicts.</para></summary>
    public BoundStatement BindSetUpDown(Core.SetIndexStatementContext ud)
    {
        // Every receiver is a data reference: SetBinder.BindSet refuses any other identifier format first.
        var drefs = Array.ConvertAll(ud.setReceivingIdentifier(), r => r.dataReference());
        if (drefs.Length == 0)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "SET UP BY / DOWN BY with no receiving operand (ISO §2023:14.9.39.2)");
        // SET pointer UP/DOWN BY (§2023:14.9.39 Format 10) is a COBOL-2002 introduction; edition gate moved to
        // VersionConformancePass (Step 14b), firing on the self-identifying BoundSetPointerUpDown node.
        var targets = new List<Place>(drefs.Length);
        foreach (var dref in drefs)
        {
            if (SetIndexNameOperand(dref)) return BoundRejected.Reported(ctx.Edition);
            if (PtrResolvePointer(dref, "a SET UP/DOWN BY receiver mixed with data-pointers (ISO §2023:14.9.39.3 SR23)", PointerOperandRole.ReceivingAtStore) is not { } p)
                return BoundRejected.Reported(ctx.Edition);
            // §2023:14.9.39.3 SR24 — "Identifier-9 shall not be a data-pointer restricted to a type described with the
            // STRONG phrase". Pointer arithmetic leaves the type's storage, which is exactly what
            // such a restriction exists to prevent (Annex D.9.2.2); asked of EVERY receiver, like SR23 above.
            using var atPointer = ctx.Edition.At(dref);
            if (StrongTypeModel.IsRestrictedToStrongType(p.Item))
            {
                host.PointerStore.RejectRestriction($"'{WrittenSource.Of(dref)}'",
                    $"identifier-9 is a data-pointer restricted to type '{StrongTypeModel.PointerRestriction(p.Item)}', "
                    + "which is described with the STRONG phrase, so SET UP BY / DOWN BY shall not change it "
                    + "(ISO §2023:14.9.39.3 SR24)");
                return BoundRejected.Reported(ctx.Edition);
            }
            targets.Add(p);
        }
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);   // GR20: each is identified "immediately before the value of that data item is changed"
        var amount = host.Expr.BindExpr(ud.arithmeticExpression());   // arithmetic-expression-3: no index (§2023:8.8.1.1)
        return new BoundSetPointerUpDown(targets, amount, ud.DOWN() is not null);
    }

    /// <summary>An INDEX-NAME among Format 10's receiving operands is a CATEGORY error, not an undefined name:
    /// <c>ctx.Refs.Resolve</c> answers for a DATA ITEM only and would report COBOL1639 on a
    /// name an INDEXED BY phrase legally declares. §2023:13.18.38.3 SR7 closes the list of contexts that may reference
    /// an index-name and SET Format 1/2 is one of them — so the statement is still refused, for the real
    /// reason.</summary>
    private bool SetIndexNameOperand(Core.DataReferenceContext dref)
    {
        if (host.Operand.IndexFieldOf(dref) is null) return false;
        ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
            $"SET '{WrittenSource.Of(dref)}': an index-name cannot be a receiving operand of a data-pointer SET — "
            + "identifier-9 shall be of category data-pointer ("
            + ctx.Edition.Edition.Choose("ISO §2023:14.9.39.2 Format 10, §2023:14.9.39.3 SR23", "ISO §2023:14.9.39.2 Format 10, §2023:14.9.39.3 SR23",
                y2002: "ISO §2002:14.8.35.1 Format 9, §2002:14.8.35.2 SR22", y2014: "ISO §2014:14.9.35.1 Format 10, §2014:14.9.35.2 SR23")
            + "). An index-name operand belongs to Format 2, whose receiving operand is index-name-3");
        return true;
    }

    /// <summary>SET Format 7's general format and its SR17 as the edition in force numbers them, for the operand
    /// messages above: §2023:14.9.39.2 / §2023:14.9.39.3 SR17 are §2002:14.8.35.1 / §2002:14.8.35.2 SR17 and §2014:14.9.35.1 /
    /// §2014:14.9.35.2 SR17 (<paramref name="withFormat"/> names the format as the general format prints it).</summary>
    private string Set7Citations(bool withFormat)
    {
        string f = withFormat ? " Format 7" : "";
        return ctx.Edition.Edition.Choose($"ISO §2023:14.9.39.2{f}; §2023:14.9.39.3 SR17", $"ISO §2023:14.9.39.2{f}; §2023:14.9.39.3 SR17",
            y2002: $"ISO §2002:14.8.35.1{f}; §2002:14.8.35.2 SR17", y2014: $"ISO §2014:14.9.35.1{f}; §2014:14.9.35.2 SR17");
    }

    /// <summary>What a statement does with a data-pointer operand: reads it, stores into it, or stores into it having identified it immediately before
    /// that store (SET's identifier-5 and identifier-9, §2023:14.9.39.4 GR12 and GR20).</summary>
    private enum PointerOperandRole { Sending, Receiving, ReceivingAtStore }

    /// <summary>Resolve a reference that must be a USAGE POINTER item (the 0869 pointer band). A RECEIVING operand
    /// (SET's identifier-5, ALLOCATE RETURNING, FREE's operand, SET UP/DOWN's receiver) resolves through the one
    /// receiving chokepoint and a sending one through the sending entry — the caller states which.</summary>
    /// <para>Null means REPORTED: a reference that did not resolve carries the resolver's or the
    /// receiving chokepoint's diagnostic, never a second "shall be a USAGE POINTER" one naming the wrong rule.</para>
    private Place? PtrResolvePointer(Core.DataReferenceContext dref, string what, PointerOperandRole role)
    {
        using var atPointer = ctx.Edition.At(dref);
        if (role switch
            {
                PointerOperandRole.Sending => host.Operand.ResolveSending(dref).PlaceOrReported(ctx.Edition),
                PointerOperandRole.Receiving => host.Receiving.ResolveReceiving(dref),
                _ => host.Receiving.ResolveReceivingAtStore(dref),
            } is not { } p) return null;
        if (p.Item.Pic?.Category is PicCategory.Pointer) return p;
        if (p.Item.Pic is { ObjectRef.NameRefused: true } && ctx.Edition.NoteCauseReportedAtEntry(p.Item)) return null;   // no class or interface, so no known usage
        ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
            $"'{WrittenSource.Of(dref)}': {what} shall be a USAGE POINTER data item");
        return null;
    }

    /// <summary>Resolve a reference that must be a BASED 01/77 item (SR18 / §2023:14.9.3.3 SR1).
    /// <para>⛔ THE LOOKUP IS THE RESOLVER'S, AND IT IS SCOPE-AWARE. Reading
    /// <c>ctx.Data.ByName</c> — the UNIT-WIDE multimap, which has no notion of the reference's scope — would send the
    /// SR18 verdict wrong in BOTH directions inside a method definition: a legal method-local
    /// <c>01 MB BASED</c> would be refused, and a method-local NON-based item that legally shadows an object-level
    /// BASED one would be accepted for rebasing (§2023:11.7.4 GR5 — "the use of that word in this method refers to the
    /// declaration in this method. The declaration in the containing object definition is inaccessible to this
    /// method"). It is <see cref="NameResolution.DeclarationOf"/>, so every scope the resolver learns
    /// reaches this screen for free; a special-case "also look in <c>scope.Method.ByName</c>" written here would
    /// have been the symbol table's precedence (<see cref="SymbolTable.IdentifyDataName"/>) copied into a second place.</para>
    /// <para>The BARE-NAME guard stays, and it is SR18's rule rather than the resolver's: a based entry is
    /// level 01 or 77 (§2023:13.16.3 SR16), so no qualified, subscripted or reference-modified spelling of
    /// data-name-1 is legal here and none is turned away by refusing them.</para></summary>
    private DataItem? PtrResolveBased(Core.DataReferenceContext dref)
    {
        using var atItem = ctx.Edition.At(dref);
        // A counter register writes no data-name, so it names no declaration to look up.
        DataItem? item = dref.ChildCount == 1 && dref.Register() == SpecialRegister.None ? ctx.Refs.Names.DeclarationOf(dref) : null;
        if (item is { IsBased: true })
        {
            ctx.Data.State.ResolvedOperands.RecordItem(dref, item);   // as ReferenceResolver.Identify records it
            return item;
        }
        // A name no declaration in scope carries — or one several carry — is an §2023:8.4.2.1/§2023:8.4.2.2.1 failure the
        // resolver has already stated precisely. Adding "shall be a BASED level-01/77 item" on top of it would
        // send the reader hunting a BASED clause for a name that is not declared at all (the undeclared-name shape).
        if (item is null && ctx.Refs.WasDiagnosed(dref)) return null;
        ctx.Edition.Error(DiagnosticCatalog.PointerOperandShape,
            $"'{WrittenSource.Of(dref)}': the operand shall be a BASED level-01/77 item (ISO §2023:14.9.39.3 SR18 / "
            + "§2023:14.9.3.3 SR1 — rebasing or allocating a non-BASED item is not ISO COBOL)");
        return null;
    }

    /// <summary>The place of a BASED item as the statement wrote it (§2023:14.9.39.3 SR18 / §2023:14.9.3.3 SR1: a bare level-01/77 name, so no subscript
    /// exists): the operand the statement explicitly references (X3.23-1985 USE FOR DEBUGGING general rule 5). The
    /// statement's emitter works from the item; this place is read only by the debug reference walk.</summary>
    private Place? BasedPlace(DataItem based) => ctx.Refs.Places.PlaceForItem(based, []);
}
