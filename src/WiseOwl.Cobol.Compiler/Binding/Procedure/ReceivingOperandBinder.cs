// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Reports;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>The receiving operands. <c>ResolveReceiving</c> is the one place a receiving identifier resolves, so what may not receive a value
/// (a constant, a literal's name, a register the program does not store, an identifier that references no data item) is refused there for
/// every statement.</summary>
internal sealed class ReceivingOperandBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Resolve a RECEIVING data reference to its <see cref="Place"/> — the ONE receiving-side
    /// chokepoint (MOVE targets, arithmetic resultants, SET receivers). A report counter here is rejected at
    /// bind time: LINE-COUNTER shall not be a receiving operand (ISO §2023:8.4.3.15.3 SR3 — illegal); PAGE-COUNTER as a
    /// receiver is legal but not yet implemented (staged loud). Without this guard the
    /// <c>.OfType&lt;Place&gt;()</c> receiver pipelines would DROP the counter silently — a silent-miscompile
    /// hazard (§1.4).</summary>
    /// <para>⛔ ITS PROHIBITIONS ARE A TABLE, ASKED BY TWO QUESTIONS. "Is this identifier permitted as
    /// a receiving operand?" is also a question the standard asks WITHOUT the operand being stored into: §2023:8.4.3.2.4
    /// GR5 a)/b) choose BY REFERENCE or BY CONTENT for a function argument by exactly that test ("any identifier
    /// that is not permitted as a receiving operand" crosses BY CONTENT). The prohibitions therefore live in
    /// <see cref="ReceivingFormBar"/> (the reference's FORM, asked before resolution) and
    /// <see cref="ReceivingPlaceBar"/> (the resolved PLACE), which this chokepoint REPORTS and
    /// <see cref="PermitsReceiving"/> only ASKS — so the two can never disagree about which items are
    /// receivable.</para></summary>
    public Place? ResolveReceiving(Core.DataReferenceContext dref)
    {
        // ⛔ EVERY REFUSAL BELOW STANDS AT THE RECEIVER (the post-resolution half): the form
        // and place bars and the deferred-shape error are raised here, after ResolveImpl's own scope has closed, so a
        // receiver on a continuation line was reported at the statement's first token.
        using var _ = ctx.Edition.At(dref);
        if (ReceivingFormBar(dref) is { } formBar) return Refuse(formBar);
        // ⛔ PAGE-COUNTER IS A RECEIVING-CAPABLE PLACE, NOT A PER-VERB PERMISSION. §2023:8.4.3.15.3
        // SR1 — "In the procedure division, PAGE-COUNTER and LINE-COUNTER may be referenced in any context where
        // an integer data item may appear" — names no statement, and SR3 subtracts LINE-COUNTER and ONLY
        // LINE-COUNTER from the receiving side, so every integer-receiver context admits PAGE-COUNTER. Resolving
        // it HERE, at the one chokepoint, is what makes MOVE, every arithmetic resultant, INITIALIZE, INSPECT
        // TALLYING and every context added later work without an arm apiece — which is why the refusal this
        // replaced (COBOL0899 "not yet implemented", the compiler conceding the construct was legal) could
        // not be repaired verb by verb. The report is resolved by the SAME method the sending side uses.
        if (dref.PAGE_COUNTER() is not null) return host.Rw.CounterPlace(dref);
        var answer = ctx.Refs.Resolve(dref);
        var place = answer.Place;
        // ⛔ THE ONE RECEIVING CHOKEPOINT NEVER DROPS A RECEIVER SILENTLY: `MOVE "Z" TO OK1 TB(2:1) OK2`
        // must not move into OK1 and OK2 and skip TB without a word — the resolver's unsupported-shape null would fall
        // through .OfType<Place>() in the MOVE binder's receiver list / Receivers. An undefined name or a rejected shape was already
        // reported by the resolver (WasDiagnosed); a name that RESOLVED but whose reference shape this compiler does
        // not implement as a receiver is reported HERE, recognized-not-implemented, so the compilation fails instead
        // of the statement running one receiver short.
        if (place is null)
        {
            // An item whose description was refused is still the item the reference names, and the prohibitions below are about
            // WHICH item receives (a formal parameter of a function, an item of a constant record), so a receiver that breaks one is a
            // second mistake and keeps its report.
            if (answer.DescriptionRefused is { } undescribed && ReceivingPlaceBar(dref, undescribed) is { } itemBar) return Refuse(itemBar);
            // ⛔ THE RESOLVER'S ANSWER, NOT A GUESS: only a DEFERRED shape is reported here.
            if (answer.Outcome == RefOutcome.Deferred)
                ctx.Edition.Error(DiagnosticCatalog.ReceivingReferenceNotImplemented,
                    $"receiving operand '{WrittenSource.Of(dref)}' names a declared item in a reference shape WiseOwl COBOL does "
                    + "not yet implement as a receiver (DESIGN §1.4 — rejected rather than dropped)");
            // ⛔ A REPORTED REFUSAL IS A CLAIM THE REFUSAL LEDGER CHECKS. The sending arm builds a
            // refusal NODE through a factory that records itself, so a resolver that said "reported" and did not is
            // caught per statement (COBOL2362). This receiving arm builds no node — the caller simply drops the
            // receiver — so the claim was never checked, and `MOVE "A" TO X (:2)` compiled CLEAN with the whole MOVE
            // missing. Recording the refusal here puts the receiving arm under the same per-statement check.
            else ctx.Edition.NoteRefusal(DiagnosticCatalog.UnreportedRefusal, $"receiving operand '{WrittenSource.Of(dref)}'");
            return null;
        }
        if (ReceivingPlaceBar(dref, place) is { } placeBar) return Refuse(placeBar);
        return place;

        Place? Refuse(ReceivingBar bar)
        {
            ctx.Edition.Error(bar.Code, bar.Message);
            return null;
        }
    }

    /// <summary>Resolve a <c>receivingIdentifier</c> — the grammar's ONE receiving operand: a data
    /// reference resolves through <see cref="ResolveReceiving(Core.DataReferenceContext)"/>, and every identifier
    /// format the position parses only so that it can be refused (an object-view, SELF, SUPER, NULL, an
    /// address-identifier) is refused HERE by the row of <see cref="ReceivingOperandForms"/> that names its rule. Null
    /// means reported, exactly as for a data reference — and for a receiving identifier with no alternative at all,
    /// which only the parser's error recovery builds and the parser has already reported.</summary>
    public Place? ResolveReceiving(Core.ReceivingIdentifierContext r) =>
        r.dataReference() is { } d ? ResolveReceiving(d)
        : r.nonReceivableIdentifier() is { } n ? RefuseNonReceivable(n)
        : r.dataAddressIdentifier() is { } a ? RefuseNonReceivable(NonReceivableForm.DataAddress, a)
        : null;

    /// <summary>⛔ A RECEIVER ITS STATEMENT IDENTIFIES AS IT STORES IT: <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>,
    /// and what the receiver's identification registered on the pending pre-op queue while it resolved (a subscript or
    /// reference modifier lowered to a §2023:15.4 temporary, a function activation in one) is taken off that queue and kept as
    /// the receiver's identification bracket (<see cref="ProcedureBindState.ReceiverIdentifications"/>), keyed on the place
    /// returned. The emitter runs it at the receiver's store (<c>ReceiverBracketEmitter.Receive</c>), never in the hoist before
    /// the statement, so the subscript reads what the statement stored before it:
    /// <list type="bullet">
    ///   <item>MOVE: "Any length evaluation or subscripting associated with identifier-2 is evaluated immediately before the
    ///     data is moved to the respective data item" (§1985:VI.6.19.4 GR2; §2023:14.9.25.4 GR1);</item>
    ///   <item>the arithmetic statements: "Item identification for the receiving data items is done as each data item is
    ///     accessed" (§2023:14.7.7 GR4b; §1985:VI.6.4.6, the left-to-right sequence of statements);</item>
    ///   <item>SET: "item identification of the data item referenced by identifier-1 is done immediately before the value of that data item is
    ///     changed" (§2023:14.9.39.4 GR2, the pointer formats' GR12, GR14, GR16 and GR20 in the same words), and a list of condition-names is a
    ///     separate SET statement each (GR8);</item>
    ///   <item>READ and RETURN … INTO: "Any subscripting associated with identifier-1 is evaluated after the record has been read
    ///     and immediately before it is moved to the data item" (§1985:XI.4.3.4 GR6b; §2023:14.9.34.4 GR5b) "Item
    ///     identification of the data item referenced by identifier-1 is done after the record has been read").</item>
    /// </list>
    /// A subscript the resolver reads in place (an integer data item of a typed record, a literal) registers nothing and is read
    /// at the store already; this is what makes the other subscripts agree with it. Null when the receiver does not resolve, and
    /// whatever it registered then stays on the queue, as for any refused operand.</summary>
    public Place? ResolveReceivingAtStore(Core.ReceivingIdentifierContext r) => IdentifiedAtStore(() => ResolveReceiving(r));

    /// <summary><see cref="ResolveReceivingAtStore(Core.ReceivingIdentifierContext)"/> for a receiver the grammar writes as a bare
    /// data reference: SET's identifier-1 (§2023:14.9.39.4 GR2: "item identification of the data item referenced by identifier-1
    /// is done immediately before the value of that data item is changed") and PERFORM VARYING's identifier-2 (§2023:14.9.28.4
    /// GR12).</summary>
    public Place? ResolveReceivingAtStore(Core.DataReferenceContext dref) => IdentifiedAtStore(() => ResolveReceiving(dref));

    /// <summary>The place <paramref name="resolve"/> answers, its identification kept as the receiver's bracket
    /// (<see cref="ResolveReceivingAtStore(Core.ReceivingIdentifierContext)"/>): also for a conditional variable, which SET Format 4 names through its
    /// condition-name (§2023:14.9.39.4 GR8).</summary>
    internal Place? IdentifiedAtStore(Func<Place?> resolve)
    {
        var (place, identification) = host.Window.Capture(resolve);
        if (identification is not null)
            ctx.Data.Procedure.ReceiverIdentifications.Add(new ReceiverBracket(new WrittenReceiverKey(place!), identification, [], []));
        return place;
    }

    /// <summary>SET's twin of <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>, for the formats that print no
    /// ADDRESS receiver (Format 7 spells <c>ADDRESS OF data-name-1</c> as a receiver of its own).</summary>
    public Place? ResolveReceiving(Core.SetReceivingIdentifierContext r) =>
        r.dataReference() is { } d ? ResolveReceiving(d)
        : r.nonReceivableIdentifier() is { } n ? RefuseNonReceivable(n)
        : r.dataAddressIdentifier() is { } a ? RefuseNonReceivable(NonReceivableForm.DataAddress, a)
        : null;   // error recovery's empty alternative — the parser reported it

    /// <summary>The receiving data references of a list of <c>receivingIdentifier</c>s, each non-receivable one refused
    /// by its own rule on the way — the list form of <see cref="ResolveReceiving(Core.ReceivingIdentifierContext)"/>
    /// for the binders that read the references themselves before resolving them.</summary>
    internal List<Core.DataReferenceContext> ReceivingReferences(IEnumerable<Core.ReceivingIdentifierContext> receivers)
    {
        var refs = new List<Core.DataReferenceContext>();
        foreach (var r in receivers)
            if (r.dataReference() is { } d) refs.Add(d);
            else _ = ResolveReceiving(r);
        return refs;
    }

    /// <summary>Refuse a <c>nonReceivableIdentifier</c> by its form's rule. Null: reported.</summary>
    internal Place? RefuseNonReceivable(Core.NonReceivableIdentifierContext n) =>
        RefuseNonReceivable(ReceivingOperandForms.FormOf(n), n);

    /// <summary>⛔ A WORD §2023:8.9 LEAVES FREE IS AN UNDECLARED USER WORD, NOT THE PREDEFINED IDENTIFIER (the class-condition
    /// precedent in ConditionBinder): a SELF, SUPER, NULL or ADDRESS keyword token
    /// that reaches a receiving position at an edition where §2023:8.9 leaves the word free is the §2023:8.4.2.1 undefined
    /// reference, worded once by <see cref="UnreservedKeywordReference"/>.</summary>
    internal Place? RefuseNonReceivable(NonReceivableForm form, Antlr4.Runtime.ParserRuleContext written)
    {
        using var _ = ctx.Edition.At(written);   // the refusal names the form, so it stands at the form
        // The rule that bars a form the edition lacks is a later edition's: the edition gate is the one report.
        if (form is NonReceivableForm.FunctionAddress && host.AddressId.RefusedByEdition(written)) return null;
        if (written.Start.Type is CobolLexer.SELF or CobolLexer.SUPER or CobolLexer.NULL_ or CobolLexer.ADDRESS
            && UnreservedKeywordReference.IsFreeAt(written.Start.Text, ctx.Edition))
        {
            UnreservedKeywordReference.Report(ctx.Edition, written.Start.Text);
            return null;
        }
        var bar = Bar(form, written);
        ctx.Edition.Error(bar.Code, bar.Message);
        return null;
    }

    /// <summary>The <see cref="ReceivingBar"/> of a <see cref="NonReceivableForm"/> — its table row, naming the operand as
    /// written (rendered only here, once a prohibition applies: the screens run on every receiver).</summary>
    private ReceivingBar Bar(NonReceivableForm form, Antlr4.Runtime.ParserRuleContext written)
    {
        var rule = ReceivingOperandForms.Rules[form];
        return new(rule.Descriptor.Code, rule.Message(WrittenSource.Of(written), ctx.Edition.Edition));
    }

    /// <summary>Whether <paramref name="dref"/>, already resolved (as a SENDING operand) to <paramref name="place"/>,
    /// is "an identifier that is permitted as a receiving operand" — the test ISO §2023:8.4.3.2.4 GR5 a)/b) choose a
    /// function argument's passing manner by. Asks the SAME prohibitions <see cref="ResolveReceiving"/> reports,
    /// and reports nothing (the operand is legal either way; only its manner changes).</summary>
    internal bool PermitsReceiving(Core.DataReferenceContext dref, Place place) =>
        ReceivingFormBar(dref) is null && ReceivingPlaceBar(dref, place) is null;

    /// <summary>One receiving-operand prohibition: the diagnostic code it reports under and its message.</summary>
    private readonly record struct ReceivingBar(string Code, string Message);

    /// <summary>The prohibitions decided by the reference's FORM, before it is resolved — a report counter the
    /// input-output control system owns, the predefined EXCEPTION-OBJECT, and a constant-name (a literal).</summary>
    private ReceivingBar? ReceivingFormBar(Core.DataReferenceContext dref)
    {
        if (dref.LINE_COUNTER() is not null) return Bar(NonReceivableForm.LineCounter, dref);
        // ⛔ THE THIRD ARM OF THE SAME DISPATCH. LINE-COUNTER above is rejected by rule and
        // PAGE-COUNTER is a receiving-capable place (ResolveReceiving resolves it); LINAGE-COUNTER — the only one of the three
        // that is flatly ILLEGAL as a receiver — had no arm at all and fell through to the generic
        // recognized-not-implemented catch-all, so permanently illegal source was reported as a promise. The
        // rule that forbids it appeared nowhere in the compiler (feedback_two_arm_dispatch).
        if (dref.LINAGE_COUNTER() is not null) return Bar(NonReceivableForm.LinageCounter, dref);
        // ⛔ THE FOURTH ARM OF THE SAME DISPATCH. ISO §2023:8.4.3.6.3 SR1 — "EXCEPTION-OBJECT shall
        // not be specified as a receiving operand" — is a rule about EVERY receiving operand in the language,
        // not about SET, which is the one statement that had an arm for it. The name RESOLVES now (the resolver
        // knows §2023:8.4.3.6's predefined object reference), so without this screen a receiver would fall through to
        // a place whose PlaceTree.Write is an internal-error backstop; before it resolved, the reference drew
        // "'EXCEPTION-OBJECT' is not defined — Check the spelling, or declare the item" beside "'EXCEPTION-OBJECT'
        // is a reserved word … and cannot be used as a user-defined word": two diagnostics that contradict each
        // other, and neither of them the rule the program broke.
        // ⛔ THE RESOLVER'S OWN PREDICATE, NOT A SECOND SPELLING TEST: it carries the §2023:8.9/2002 edition gate, so
        // a '85 program that legally declares `01 EXCEPTION-OBJECT PIC X(4).` keeps its ordinary receiving path.
        if (ctx.Refs.IsExceptionObjectRegister(dref)) return Bar(NonReceivableForm.ExceptionObject, dref);
        // §2023:8.4.3.5.3 SR2 — "An object-view shall not be specified as a receiving operand" — for the view of a qualified data
        // item the grammar spells as one chain (`A OF G AS C`); the property of a view (`P OF U AS C`) is
        // a property and receivable (§2023:8.4.3.9.3 SR6), and a view of a plain name parses as a `nonReceivableIdentifier`.
        if (ctx.Refs.ObjectProperties.IsObjectViewOfQualifiedItem(dref)) return Bar(NonReceivableForm.ObjectView, dref);
        // §2023:8.4.3.2.3 SR1 — "A function-identifier shall not be specified as a receiving operand" — for one written without the
        // word FUNCTION (SR2), which parses as a data reference; with the word it is a syntax error at FUNCTION, reported by the
        // same rule (ParseErrorDiagnoses).
        if (host.Intrinsic.IsKeywordOmittedFunction(dref))
            return new(DiagnosticCatalog.FunctionIdentifierReceiving.Code, $"'{WrittenSource.Of(dref)}' is a function-identifier written without "
                + $"the word FUNCTION ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR2", "§2023:8.4.3.2.3 SR2", y2014: "§2014:8.4.2.2.2 SR2")}), and a function-identifier shall not be "
                + $"specified as a receiving operand ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR1", "§2023:8.4.3.2.3 SR1", y2014: "§2014:8.4.2.2.2 SR1")})");
        // A constant-name substitutes a LITERAL (ISO §2023:13.10.3 SR2 / §2023:13.10.4 GR1) and a symbolic-character IS one, a
        // figurative constant (§2023:12.3.7.4 GR11a) — a literal can never be a receiving operand; without this the name
        // would fall to Refs.Resolve and fail as merely "unresolved" (a symbolic-character would).
        // A constant-name whose entry yielded no value (reported at the entry) is a constant-name all the same, so the receiving
        // position is a second mistake of its own, reported here rather than lost in the refused declaration's quiet
        // reference (NameResolution; kb/Work PB7440).
        if (dref.dataReferenceSuffix().Length == 0 && dref.cobolWord()?.GetText() is { } refusedWord
            && ctx.Data.Symbols.Constants.IsRefusedConstantName(refusedWord))
            return new(DiagnosticCatalog.ConstantAsReceiver.Code, ConstantReceiverMessage(WrittenSource.Of(dref)));
        if (host.Literal.LiteralAliasOf(dref) is { } alias)
            return new(DiagnosticCatalog.ConstantAsReceiver.Code, alias.Constant is not null
                ? ConstantReceiverMessage(alias.Word)
                : $"symbolic-character '{alias.Word}' shall not be specified as a receiving operand — it is a figurative "
                    + $"constant ({ctx.Edition.Edition.CiteRule("§1985:IV.4.2.2.2.3", "§2023:12.3.7.4 GR11a", y2002: "§2002:12.2.6.3 GR11a", y2014: "§2014:12.3.6.3 GR11a")}), and a literal is never a receiving operand");
        return null;
    }

    /// <summary>The COBOL1548 wording for constant-name <paramref name="word"/> written as a receiving operand.</summary>
    private static string ConstantReceiverMessage(string word) =>
        $"constant-name '{word}' shall not be specified as a receiving operand — it substitutes a literal (ISO §2023:13.10.4 GR1)";

    /// <summary>The prohibitions decided by the RESOLVED place — the OCCURS DYNAMIC CAPACITY register and a
    /// CONSTANT RECORD's content.</summary>
    private ReceivingBar? ReceivingPlaceBar(Core.DataReferenceContext dref, Place place)
    {
        // The OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.3 SR30–32; D9) is set ONLY by a SET Format 14 statement
        // (which reroutes BEFORE this chokepoint). Any other receiving use — MOVE/arithmetic resultant/ordinary SET
        // receiver — is illegal; reject it here rather than reach CapacityRegisterPlace.Write (an internal throw).
        if (place is CapacityRegisterPlace cap)
            return new(DiagnosticCatalog.CapacityRegisterReceiving.Code, $"the CAPACITY register '{cap.RegisterItem.DisplayName}' shall not be a "
                + $"receiving operand except in a SET statement Format 14 ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.38.2 SR32", "§2023:13.18.38.3 SR32")})");
        // The rules of the ITEM: a receiver the statement writes asks them here, one it refers to implicitly in ScreenImplicitStores.
        return ReceivingItemBar(place, WrittenSource.Of(dref), role: null);
    }

    /// <summary>⛔ MAY THIS ITEM RECEIVE? The two prohibitions over the ITEM a statement stores into, however the statement refers to it:
    /// a formal parameter of a function (ISO §2023:13.7.3 SR5: "A formal parameter of a function shall not be used as a receiving
    /// operand") and a data item of a CONSTANT RECORD (§2023:13.18.15.3 SR2). <see cref="ReceivingPlaceBar"/> asks it of the receiver a
    /// statement writes (<paramref name="role"/> null; §2023:8.4.3.2.4 GR5's BY-CONTENT choice for an argument inherits the
    /// answer), <see cref="ScreenImplicitStores"/> of the one it does not, whose <paramref name="role"/> the message names.
    /// <para>A formal parameter is barred in any reference form (whole or reference-modified); an item subordinate to a group
    /// parameter is not "a formal parameter" (SR4 b) of the same clause says "subordinate to" when it means it), and the RETURNING item
    /// is no formal parameter.</para></summary>
    private ReceivingBar? ReceivingItemBar(Place place, string written, string? role)
    {
        if (ctx.Data.Linkage.IsFunctionFormal(place.Item))
            return new(DiagnosticCatalog.FunctionFormalReceiving.Code,
                $"'{written}' is a formal parameter of this function and shall not be used as a receiving operand ("
                + ctx.Edition.Edition.CiteRuleFrom2002("§2002:13.6.2 SR5", "§2023:13.7.3 SR5", "§2014:13.7.2 SR5") + "); "
                + (role is null ? "store into the RETURNING item or a WORKING-STORAGE copy"
                    : $"the statement stores into it as {role}; use the RETURNING item or a WORKING-STORAGE item there"));
        return ConstantStoreProhibition(place, role is null ? $"receiving operand '{written}'" : $"'{written}', into which the statement stores as {role},")
            is { } constant ? new(DiagnosticCatalog.ConstantAsReceiver.Code, constant) : null;
    }

    /// <summary>⛔ THE RECEIVERS A STATEMENT DOES NOT WRITE. "Operands may be referenced either explicitly or
    /// implicitly by a statement" (§2023:14.6.7), and an implicit reference is one to an item whose name "is not written in that
    /// procedure division statement and it contributes to, or is affected by, the execution of the statement" (§2023:8.4.5): the
    /// conditional variable of SET condition-name, the FILE STATUS, RELATIVE KEY and DEPENDING ON items of an input-output
    /// statement's file, the subject of a VALIDATE-STATUS clause, the control data items of a report. Asked by
    /// <c>StatementBinder.BindStatement</c> of every bound statement, over the one store classification
    /// (<see cref="BoundStores.SurveyOwnStores"/>), so no verb binder has to remember it. A receiver the statement wrote was refused by
    /// <see cref="ResolveReceiving(Core.DataReferenceContext)"/> and is not in the bound statement, so it is not reported again. The
    /// clause that names the item is legal by itself: a RELATIVE KEY item a random access only reads, or a DEPENDING ON item a WRITE
    /// only reads, is a sending operand.</summary>
    internal void ScreenImplicitStores(BoundStatement statement)
    {
        HashSet<DataItem>? reported = null;   // one report for a formal, and one for a constant record (a table SORT stores the table and its keys)
        string? clause = null;                // the clause of the file through whose connector the place now asked is stored
        BoundStores.SurveyOwnStores(statement, stored =>
        {
            using var _ = ctx.Edition.On(stored);
            if (!ctx.Data.Linkage.IsFunctionFormal(stored.Item) && !stored.Item.IsWithinConstantRecord) return;
            if (!(reported ??= new(ReferenceEqualityComparer.Instance)).Add(stored.Item.IsWithinConstantRecord ? stored.Item.Root : stored.Item)) return;
            if (ReceivingItemBar(stored, stored.Item.DisplayName, clause ?? RoleIn(statement, stored)) is { } bar)
                ctx.Edition.Error(bar.Code, bar.Message);
        }, Placed, ControlStores);

        IEnumerable<Place> Placed(FileModel file, FileConnectorStore store)
        {
            clause = store switch
            {
                FileConnectorStore.Status => $"the FILE STATUS item of file '{file.CobolName}'",
                FileConnectorStore.RelativeKey => $"the RELATIVE KEY item of file '{file.CobolName}'",
                FileConnectorStore.Depending => $"the DEPENDING ON item of the RECORD clause of file '{file.CobolName}'",
                _ => null,
            };
            foreach (var place in ctx.Refs.Places.ConnectorStores(file, store)) yield return place;
            clause = null;
        }

        static string RoleIn(BoundStatement statement, Place stored) => statement switch
        {
            BoundSetConditions set when set.Sets.Any(s => ReferenceEquals(s.Parent, stored)) =>
                $"the conditional variable of condition-name '{set.Sets.First(s => ReferenceEquals(s.Parent, stored)).Condition.DisplayName}'",
            BoundGenerate or BoundTerminate => "a control data item of a report with a control footing, which takes its prior control",
            BoundValidate => "the subject of a VALIDATE-STATUS clause",
            BoundTableSort => "the table it sorts",
            _ => "a receiving operand",
        };
    }

    /// <summary>The §2023:13.18.15.3 SR2 receiving-operand prohibition for CONSTANT RECORD content — "Neither the data
    /// item described by the subject of the entry nor any data item subordinate to the subject of the entry shall be
    /// specified as a receiving data item". The <c>COBOL1548</c> message when the place is (or is subordinate to)
    /// a structured constant (<see cref="DataItem.IsWithinConstantRecord"/>), else null. It REPORTS NOTHING: the receiving
    /// chokepoint reports it, and §2023:8.4.3.2.4 GR5's argument-manner test only asks it.
    /// <para>⛔ IT HAS EXACTLY ONE CALL SITE, AND THAT IS THE DESIGN: <see cref="ReceivingItemBar"/>, the item's own prohibitions, which the
    /// ONE receiving chokepoint and <see cref="ScreenImplicitStores"/> both ask. A verb reaches this rule by RESOLVING ITS RECEIVER through
    /// <c>ResolveReceiving</c>, never by calling here. INITIALIZE would silently destroy a structured constant at run time if
    /// it resolved identifier-1 with the plain resolver:
    /// a verb whose receiver bypasses <c>ResolveReceiving</c> bypasses this rule AND the others that live beside it, so
    /// the repair is always the routing.</para></summary>
    private string? ConstantStoreProhibition(Place place, string what)
    {
        if (!place.Item.IsWithinConstantRecord) return null;
        DataItem root = place.Item.Root;
        return $"{what} names a data item of the CONSTANT RECORD '{root.DisplayName}' — the content "
            + $"of a structured constant cannot be modified ({ctx.Edition.Edition.CiteRuleFrom2014("§2014:13.18.15.2 SR2", "§2023:13.18.15.3 SR2")})";
    }

    /// <summary>The control data items GENERATE and TERMINATE store into for <paramref name="report"/>, which the statement never names:
    /// "If any control footing is defined for the report, the current contents of control data items are saved and the corresponding
    /// prior controls are stored in the control data items before any control footing is printed" (§2023:13.18.16.4 GR4a; GR5 for
    /// TERMINATE). None for a report with no control footing (GR4b stores the prior controls alone).</summary>
    private IEnumerable<Place> ControlStores(ReportModel report)
    {
        if (!report.Groups.Any(g => g.Kind == ReportGroupKindModel.ControlFooting)) yield break;
        foreach (var control in report.Controls)
            if (control.Item is { } item && ctx.Refs.Places.ResolveOccurrence(item, control.Occurrence) is { } place) yield return place;
    }
}
