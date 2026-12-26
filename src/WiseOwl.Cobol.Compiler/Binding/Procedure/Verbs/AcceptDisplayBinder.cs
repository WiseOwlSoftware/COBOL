// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The ACCEPT/DISPLAY verb binder (P7 Step 10h — DETACHED from the partial class the Step-5
/// rename left it as; absorbs <c>BindDisplay</c>, making the Step-5 filename honest on the binder side
/// too). The SPECIAL-NAMES mnemonic registry moved to <see cref="BinderContext.Mnemonics"/> — the WRITE
/// SR13 / zero-advance consumers in SequentialIoBinder share it. The <c>BoundAccept</c>/<c>AcceptKind</c>
/// nodes stayed in <c>Binding/Bound/BoundAccept.cs</c>; the 0815 four-digit-year gate moved VERBATIM
/// (Exec Step E folds it).</summary>
internal sealed class AcceptDisplayBinder(BinderContext ctx, StatementBindContext host)
{
        /// <summary>Bind ACCEPT (ISO §2023:14.9.1). Format 1: no FROM (the implementor default device, GR5) or FROM a
    /// SPECIAL-NAMES mnemonic-name (SR2). Format 2: FROM a temporal source; the <c>YYYYMMDD</c>/<c>YYYYDDD</c>
    /// four-digit-year phrases are COBOL-2002+ and rejected below that edition (the version-gating rule).
    /// <para>Format 3 (screen) is told by <see cref="ScreenFormatOf"/> and bound by <see cref="ScreenStatementBinder"/>.
    /// <c>ACCEPT screen-name-1</c> is the minimal format-3 statement and is token-identical to the format-1 device ACCEPT,
    /// so it parses as one; only the operand's declaration tells the two apart.</para>
    /// The receiver resolves like any other (qualified / subscripted / ref-modified).</summary>
    public BoundStatement BindAccept(Core.AcceptStatementContext ac)
    {
        // Format 3 (screen), told before anything else so no format-1 rule is applied to a statement that is not format 1.
        // At an edition without the format its gate is the one report (accept-screen-2002).
        if (ScreenFormatOf(ac.screenPositionPhrase(), ac.conditionalPhrases(),
                ac.receivingIdentifier().dataReference() is { } recv ? [recv] : []) is { } why)
        {
            if (!ctx.Edition.GateRefuses(Constructs.AcceptScreen2002)) return host.Screen.BindAccept(ac);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.AcceptScreen2002, $"the screen format of the ACCEPT statement ({why})");
            return BoundRejected.Reported(ctx.Edition);
        }
        if (DeviceFormatPhrase(ac.conditionalPhrases(), "ACCEPT", ac.receivingIdentifier(), ctx.Edition.Edition.CiteRule("§1985:VI.6.5.2", "§2023:14.9.1.2", y2002: "§2002:14.8.1.1", y2014: "§2014:14.9.1.1")
                + " Format 1 (device)",
                "Format 3 (screen), whose operand is screen-name-1") is { } shape)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, shape);

        // END-ACCEPT: the explicit scope terminator is a COBOL-2002 introduction (ISO §2023:14.9.1 general formats; the
        // 1985 ACCEPT has none). The edition gate (EndAccept2002) moved to the post-bind VersionConformancePass
        // (Step 14e), reading BoundAccept.HasEndTerminator — computed once here and stamped on each ACCEPT node.
        bool endTerm = AcceptHasTerminator(ac);
        using var atReceiver = ctx.Edition.At(ac.receivingIdentifier());

        // An index-NAME receiver: not an identifier at all (ISO §2023:8.4.3.1.2 — an index-name is none of the
        // identifier formats), and §2023:13.18.38.3 SR7 closes the contexts that may reference one. The context
        // diagnostic (COBOL1637), not the §2023:8.4.2.1 UNDEFINED report the demanding resolve would produce.
        if (ac.receivingIdentifier().dataReference() is { } dref && host.Operand.IndexFieldOf(dref) is not null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.IndexNameContext, $"ACCEPT receiver '{WrittenSource.Of(dref)}' is an index-name — an "
                + $"index-name is not an identifier ({EditionInfo.Designated(ctx.Edition.Edition.NotAnIdentifier())}) and ACCEPT is not among the contexts that "
                + $"may reference one ({ctx.Edition.Edition.Contexts()}); SET a data item to it first ({ctx.Edition.Edition.Cite("§1985:VI.6.23.1", "§2023:14.9.39", y2002: "§2002:14.8.35", y2014: "§2014:14.9.35")})");
        }

        // ⛔ THE RECEIVING CHOKEPOINT, NOT THE SENDING RESOLVER. ACCEPT's operand is the
        // statement's RECEIVER (§2023:14.9.1.4 GR6 — the transfer is "in accordance with the rules of the MOVE
        // statement"), so it asks ReceivingOperandBinder.ResolveReceiving, where the receiver-side rules are written
        // down once: §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER and SR3 refuses LINE-COUNTER, §2023:13.10.4 GR1 refuses a
        // constant-name, §2023:8.4.3.6.3 SR1 refuses EXCEPTION-OBJECT.
        if (host.Receiving.ResolveReceiving(ac.receivingIdentifier()) is not { } target)
            return new BoundUnsupported("ACCEPT receiving operand");   // the chokepoint reported it — not a deferral

        // Format 2 is FROM a temporal source; FROM omitted / FROM mnemonic is the Format 1 device transfer.
        bool temporal = ac.acceptSource() is { } tsrc && tsrc.cobolWord() is null;

        // §2023:14.9.1.3 SR1 (identifier-1) / SR3 (identifier-2): the excluded receiver CLASSES both formats share.
        // SR1 — "neither a strongly-typed group item nor a data item of class index, message-tag, object, or
        // pointer"; SR3 repeats the same class rows for the temporal receiver. SR3's class-alphabetic/boolean exclusions are NOT listed here — they fall
        // out of the MOVE-validity ask below (MoveTable16.Validity, asked with the GR7–GR12 conceptual item). A strongly-typed group temporal receiver fails GR6's MOVE-rules store
        // identically (§2023:14.9.25.3 SR2 — the sender must be a group of the SAME type, and the conceptual
        // temporal sender is an untyped integer), so both formats screen it.
        var rItem = target.Item;
        string? excluded =
            rItem.Pic is { Usage: Usage.Index } ? ctx.Edition.Edition.Choose("an index data item", "an index data item (class index)")
            : rItem.Pic?.Category is PicCategory.ObjectReference ? "a data item of class object"
            : rItem.Pic?.Category is PicCategory.MessageTag ? "a data item of class message-tag"
            : rItem.Pic?.Category is PicCategory.Pointer or PicCategory.ProgramPointer
                                     or PicCategory.FunctionPointer ? "a data item of class pointer"
            : StrongTypeModel.IsStrongGroup(rItem) ? "a strongly-typed group item"
            : null;
        if (excluded is not null)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.AcceptReceiverExcluded, $"ACCEPT receiver '{rItem.DisplayName}' is {excluded}, which "
                + (temporal ? "the temporal format excludes (" + ctx.Edition.Edition.CiteRule("§1985:VI.5.14.3 SR5",
                                  "§2023:14.9.1.3 SR3" + (StrongTypeModel.IsStrongGroup(rItem) ? "; §2023:14.9.25.3 SR2 via §2023:14.9.1.4 GR6" : ""),
                                  "§2002:14.8.1.2 SR3" + (StrongTypeModel.IsStrongGroup(rItem) ? "; §2002:14.8.24.2 SR2 via §2002:14.8.1.3 GR6" : ""),
                                  "§2014:14.9.1.2 SR3" + (StrongTypeModel.IsStrongGroup(rItem) ? "; §2014:14.9.24.2 SR2 via §2014:14.9.1.3 GR6" : "")) + ")"
                            : "the device format excludes (" + ctx.Edition.Edition.CiteRule("§1985:VI.5.14.3 SR5", "§2023:14.9.1.3 SR1",
                                  "§2002:14.8.1.2 SR1", "§2014:14.9.1.2 SR1") + ")"));
        }

        // SR6: "Neither identifier-1 nor identifier-2 shall reference a variable-length group" (§2023:8.5.1.12 —
        // a group with a DYNAMIC LENGTH elementary item or dynamic-capacity table subordinate at any depth).
        if (rItem.IsGroup && RecordTree.HasVariableLengthSubordinate(rItem))
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.AcceptVariableLengthGroup, $"ACCEPT receiver '{rItem.DisplayName}' references a "
                + "variable-length group (a DYNAMIC LENGTH item or dynamic-capacity table is subordinate to "
                + $"it) — {ctx.Edition.Edition.CiteRuleFrom2014("§2014:14.9.1.2 SR6", "§2023:14.9.1.3 SR6")}");
        }

        // §2023:14.6.4 GR7 (§1985:IV.4.3.8): the receiver is identified as the first operation of the statement. An exception condition of its subscript or reference
        // modification ends the statement before any data is requested from the device, so the next ACCEPT finds that data still there.
        var identification = new OperandIdentification(ctx.Data);
        target = identification.Identify(target);
        identification.Queue();

        if (ac.acceptSource() is not { } src)
            return new BoundAccept(target, AcceptKind.Device) { HasEndTerminator = endTerm };   // GR5 — FROM omitted: the implementor default (stdin)

        if (src.cobolWord() is { } mnemonic)
        {
            var accepted = BindAcceptFromMnemonic(target, mnemonic);
            return accepted is BoundAccept mba ? mba with { HasEndTerminator = endTerm } : accepted;
        }

        // Format 2 — temporal. accept-four-digit-year-2002: the pass owns the edition gate (Exec Step E).

        AcceptKind kind =
            src.DATE() is not null ? (src.YYYYMMDD() is not null ? AcceptKind.DateYYYYMMDD : AcceptKind.Date)
            : src.TIME() is not null ? AcceptKind.Time
            : src.DAY_OF_WEEK() is not null ? AcceptKind.DayOfWeek
            : src.DAY() is not null ? (src.YYYYDDD() is not null ? AcceptKind.DayYYYYDDD : AcceptKind.Day)
            : AcceptKind.Device;   // unreachable by grammar; Device keeps the bind total
        if (kind is AcceptKind.Device) return new BoundAccept(target, kind) { HasEndTerminator = endTerm };

        // ⛔ §2023:14.9.1.4 GR6 — "transferred to the data item specified by identifier-2 ACCORDING TO THE RULES FOR THE
        // MOVE STATEMENT" — IS A MOVE, SO IT IS BOUND AS ONE. GR7–GR12 name the sender: a conceptual
        // "unsigned elementary integer data item of usage display" of 6/8/5/7/8/1 digits. It is materialized as
        // exactly that item (a compiler temp the emitter fills from the clock, once) and the transfer is
        // MoveBinder.BindMoveOf's implicit MOVE, which the emitter renders with MoveEmitter like every other move.
        // The emitter writes no numeric / edited / alphanumeric / national / float / group arms of its own — a
        // second copy of ElementaryMoveConverter.Convert would drift from MOVE's; a receiver category added to the MOVE
        // rules reaches ACCEPT with no edit here.
        if (ConceptualItem(kind, ac.Start.Line) is not { } conceptual) return new BoundUnsupported("ACCEPT date/time temporary");
        var sender = new BoundFieldOperand(conceptual);

        // §2023:14.9.1.3 SR3 excludes class alphabetic and boolean receivers, and they are exactly the receivers
        // §2023:14.9.25.3 refuses an integer sender, so the question is asked of the ONE validity chain
        // (MoveTable16.Validity — SR2, SR6–SR9, Table 16) with the ACTUAL conceptual item as sender, and framed
        // here under ACCEPT's own rule. ImplicitMovePhrase.AcceptTemporal tells BindMoveOf not to ask it twice.
        if (MoveTable16.Validity(sender, target, ctx.Edition.Edition) is { } refusal)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.AcceptReceiverExcluded, $"ACCEPT receiver '{rItem.DisplayName}': the temporal transfer "
                + $"stores by the MOVE rules ({ctx.Edition.Edition.CiteRule("§1985:VI.6.5.4 GR6", "§2023:14.9.1.4 GR6 / §2023:14.9.1.3 SR3", "§2002:14.8.1.3 GR6 / §2002:14.8.1.2 SR3", "§2014:14.9.1.3 GR6 / §2014:14.9.1.2 SR3")}) and this move is invalid — {refusal.Reason}");
        }
        return new BoundAccept(target, kind)
        {
            HasEndTerminator = endTerm,
            Conceptual = conceptual,
            Store = host.Move.BindMoveOf(sender, [target], ImplicitMovePhrase.AcceptTemporal),
        };
    }

    /// <summary>The §2023:14.9.1.4 GR7–GR12 conceptual data item of a temporal source: "an unsigned elementary integer
    /// data item of usage display" whose length GR7–GR12 fix per source (<see cref="AcceptKinds.ConceptualDigits"/>).
    /// A compiler temp, because the MOVE the statement performs needs a real sending item to classify.</summary>
    private Place? ConceptualItem(AcceptKind kind, int line)
    {
        int digits = kind.ConceptualDigits();
        var model = new DataItem
        {
            Level = 1, CobolName = "__ACCEPT-" + kind, ClrName = "__accept" + kind,
            Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: 0, Signed: false),
        };
        var temp = ctx.Data.Temps.Create(model, "__ACCEPT-", "__accept", $"{kind}L{line}");
        return ctx.Refs.Places.ResolveItem(temp);
    }

    /// <summary><c>ACCEPT … FROM mnemonic-name-1</c> (ISO §2023:14.9.1 Format 1, SR2): the mnemonic shall be declared in
    /// SPECIAL-NAMES and associated with a device CAPABLE OF INPUT. An undeclared name or an output-only device is
    /// a bind-time rejection — the legacy silently treated every FROM word as the console; the spec says reject.
    /// The operand is the WORD the grammar admits (<c>acceptSource</c>'s <c>cobolWord</c> arm), so
    /// there is no subscript, reference modification or qualifier here to read or to lose.</summary>
    private BoundStatement BindAcceptFromMnemonic(Place target, Core.CobolWordContext mnemonic)
    {
        string name = mnemonic.GetText();
        if (MnemonicDevice(mnemonic, name, "ACCEPT FROM", new("14.9.1.3", "14.8.1.2", "14.9.1.2"), "§1985:VI.6.5.3 SR1", DeviceCapability.Input, "capable of input") is null)
            return BoundRejected.Reported(ctx.Edition);   // reported — not a deferral
        return new BoundAccept(target, AcceptKind.Device);
    }

    /// <summary>True when the statement carries an explicit <c>END-ACCEPT</c>. Detected by token scan so the
    /// binder works identically whether or not the superset grammar exposes a dedicated accessor for it.</summary>
    private static bool AcceptHasTerminator(Core.AcceptStatementContext ac)
    {
        for (int i = 0; i < ac.ChildCount; i++)
            if (ac.GetChild(i) is ITerminalNode t && t.Symbol.Type == CobolLexer.END_ACCEPT) return true;
        return false;
    }

    /// <summary>The classes a DISPLAY operand shall not present: §2023:14.9.11.3 SR1 excludes
    /// class message-tag, object and pointer — the old fall-through printed a pointer's
    /// ManagedPointer.ToString() and an object's CLR text; §2023:13.18.60.3 SR10's closed list keeps an index DATA
    /// item out of DISPLAY — the old numeric arm printed a zero-digit EMPTY image for it; and the
    /// grammar-carried NULL word (class pointer — NOT a §2023:8.3.3.6.2 figurative) rejects through the same
    /// gate, where it previously printed U+0000.</summary>
    private static readonly Table2Class[] DisplayExcludedClasses =
        [Table2Class.Pointer, Table2Class.MessageTag, Table2Class.Object, Table2Class.Index];

    private const string DisplayClassCite2023 =
        "ISO §2023:14.9.11.3 SR1 (class message-tag/object/pointer); §2023:13.18.60.3 SR10 (an index data item may be referenced "
        + "only in SEARCH/SET, a relation condition, an intrinsic/method argument, or a USING phrase)";

    private const string DisplayClassCite2014 =
        "ISO §2014:14.9.10.2 SR1 (class object/pointer); §2014:13.18.60.2 SR10 (an index data item may be referenced "
        + "only in SEARCH/SET, a relation condition, an intrinsic/method argument, or a USING phrase)";

    private const string DisplayClassCite2002 =
        "ISO §2002:14.8.10.2 SR1 (class object/pointer); §2002:13.16.58.2 SR9 (an index data item may be referenced "
        + "only in SEARCH/SET, a relation condition, an intrinsic/method argument, or a USING phrase)";

    /// <summary>The rule DISPLAY's operand-class screen cites: COBOL-85's index data item rule is the USAGE clause's, which has
    /// no class message-tag, object or pointer to name.</summary>
    private string DisplayClassCite() => ctx.Edition.Edition.Cite(
        "§1985:VI.5.14.3 SR5 (an index data item can be referenced explicitly only in a SEARCH or SET statement, a relation "
        + "condition, the USING phrase of a Procedure Division header, or the USING phrase of a CALL statement)",
        DisplayClassCite2023, DisplayClassCite2002, DisplayClassCite2014);

    /// <summary>Is this ACCEPT / DISPLAY the SCREEN format (ISO §2023:14.9.1.2 format 3 / §2023:14.9.11.2 format 2 —
    /// Annex A.4.2 items 1 and 9)? Returns the REASON it was recognized, or null for the device/temporal formats.
    /// <para>⛔ THE TWO RECOGNITIONS ARE NOT EQUALLY VISIBLE, and that asymmetry is the whole defect. A positioning or exception phrase can only be the screen format. But the MINIMAL screen
    /// statement — <c>ACCEPT screen-name-1</c> / <c>DISPLAY screen-name-1</c> — is token-identical to its device
    /// format, so it parsed and bound as one: the screen record's characters were written to standard output and
    /// device input was read into a screen record, with no diagnostic anywhere. Only the operand's DECLARATION
    /// tells them apart, which is why the symbol table's screen-names (<see cref="DataNames.DeclaresScreenName"/>) are consulted here.</para>
    /// <para>The [NOT] ON EXCEPTION phrases are printed by the screen format alone and independently of the
    /// positioning phrase (§2023:14.9.1.2 Format 3, §2023:14.9.11.2 Format 2), so a screen-name statement holding one is the
    /// screen format with or without AT / LINE / COLUMN. The parser gives an unpositioned statement such a phrase exactly
    /// when its operand is a screen-name of the screen sections it has read (<c>ScreenNameScopes</c>, the scope of this
    /// table's screen-names); a statement that has the phrase and an operand this table does not declare is no screen
    /// statement here, and <see cref="DeviceFormatPhrase"/> names it.</para></summary>
    private string? ScreenFormatOf(Core.ScreenPositionPhraseContext? position, Core.ConditionalPhrasesContext phrases,
        IReadOnlyList<Core.DataReferenceContext> operands)
    {
        if (position is not null)
            return ConditionalPhrases.HasFamily(phrases, ConditionalPhraseFamily.Exception)
                ? "the AT / LINE / COLUMN positioning phrase with an ON EXCEPTION handler appears only in the "
                  + "screen format"
                : "the AT / LINE / COLUMN positioning phrase appears only in the screen format";
        // The operand scan costs nothing in the overwhelmingly common case: no SCREEN SECTION, no names, and
        // DISPLAY is the binder's hottest statement — so the empty-set test comes before the per-operand work.
        if (!ctx.Data.Symbols.DataNames.HasScreenNames) return null;
        foreach (var dref in operands)
        {
            string name = dref.cobolWord()?.GetText() ?? dref.GetText();
            if (ctx.Data.Symbols.DataNames.DeclaresScreenName(name))
                return ConditionalPhrases.HasFamily(phrases, ConditionalPhraseFamily.Exception)
                    ? $"'{WrittenSource.Of(dref)}' is declared in the SCREEN SECTION, and the ON EXCEPTION / NOT "
                      + "ON EXCEPTION phrase appears only in the screen format"
                    : $"'{WrittenSource.Of(dref)}' is declared in the SCREEN SECTION, so this is the screen format "
                      + "even though it is spelled exactly like the device format";
        }
        return null;
    }

    /// <summary>An exception phrase on a statement that <see cref="ScreenFormatOf"/> found to be no screen statement —
    /// its operand is no screen-name — or null when it holds none. Only the screen format prints [NOT] ON EXCEPTION, so
    /// the statement is Format 1, which prints none: the phrase "may be syntactically associated" with no statement
    /// open here (ISO §2023:14.5.3.3). The parser gave it to this one for a screen-name this element's table does not
    /// declare: one of a containing program's GLOBAL screen record at an edition whose gate refuses the screen section,
    /// where no record is bound to inherit. The statement-format shape COBOL2269, the parse layer's code for an unowned
    /// phrase.</summary>
    private string? DeviceFormatPhrase(Core.ConditionalPhrasesContext phrases, string verb,
        Antlr4.Runtime.ParserRuleContext? operand, string format1, string screenFormat) =>
        phrases.ChildCount > 0 && ConditionalPhrases.FirstOf(phrases, ConditionalPhraseFamily.Exception) is { } phrase
            ? $"{verb} {ConditionalPhrases.KindOf(phrase).Words}: "
              + (operand is null ? "the operand" : $"'{WrittenSource.Of(operand)}'")
              + " is not declared in the SCREEN SECTION, "
              + $"so this is {format1}, which prints no exception phrase — only {screenFormat}, "
              + "prints [NOT] ON EXCEPTION — and the phrase may be syntactically associated with no statement open here "
              + $"({ctx.Edition.Edition.CiteRule("§1985:IV.6.4.3", "§2023:14.5.3.3", y2002: "§2002:14.4.2.2 p2", y2014: "§2014:14.5.2.2 p2")})"
            : null;

    public BoundStatement BindDisplay(Core.DisplayStatementContext display)
    {
        // Format 2 (screen). See ScreenFormatOf: `DISPLAY SG` is not printed as a device operand and `DISPLAY SG COLUMN 5` is
        // not bound as a three-operand device DISPLAY. At an edition without the format its gate is the one report
        // (display-screen-2002).
        if (ScreenFormatOf(display.screenPositionPhrase(), display.conditionalPhrases(), display.dataReference()) is { } why)
        {
            if (!ctx.Edition.GateRefuses(Constructs.DisplayScreen2002)) return host.Screen.BindDisplay(display);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.DisplayScreen2002, $"the screen format of the DISPLAY statement ({why})");
            return BoundRejected.Reported(ctx.Edition);
        }
        // A DISPLAY whose phrase was associated wrote exactly one data-reference operand (the selectors rule out the rest).
        if (DeviceFormatPhrase(display.conditionalPhrases(), "DISPLAY", display.dataReference(0),
                ctx.Edition.Edition.CiteRule("§1985:VI.6.10.2", "§2023:14.9.11.2", y2002: "§2002:14.8.10.1", y2014: "§2014:14.9.10.1")
                + " Format 1 (device)", "Format 2 (screen), whose one operand is screen-name-1") is { } shape)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, shape);

        var ops = new List<BoundOperand>();
        using var shown = ctx.Data.Procedure.ShowsValues.Push(true);
        var order = host.OperandOrder.Operands();   // "in the order listed" (§2023:14.9.11.4 GR1), each evaluated left to right (§2023:14.6.4 GR7)
        foreach (IParseTree child in StatementBinder.Children(display))
        {
            // Each operand is positioned at its own first token, so the operand screens below (COBOL1637's index-name,
            // the excluded-class refusal) and a FUNCTION or inline-invocation operand's diagnostics name the operand's
            // line and column and not the DISPLAY statement's, whatever line of a continued DISPLAY it stands on. A data reference positions itself again in ReferenceResolver.ResolveImpl; the other operand forms
            // have no resolver to do it. The UPON phrase and the NO ADVANCING word are no operand and keep the statement.
            using var operandAt = ctx.Edition.At(child as Antlr4.Runtime.ParserRuleContext);   // null (a terminal) leaves the position standing
            Func<BoundOperand>? bind = child switch
            {
                Core.LiteralContext lit => () => host.Literal.LiteralOperand(lit),
                // §2023:14.9.11.2's identifier-1, in every format (§2023:8.4.3.1.3 SR1); the operand-class gate below refuses one of
                // class object or pointer.
                Core.DataReferenceContext or Core.FunctionCallContext or Core.InlineMethodInvocationContext or Core.AddressIdentifierContext
                    or Core.ObjectViewContext or Core.SelfAndSuperContext => () => host.SendingId.BindFormat((Antlr4.Runtime.ParserRuleContext)child, "DISPLAY"),
                _ => null,
            };
            if (bind is null) continue;
            var op = order.Operand(bind);
            string text = child is Antlr4.Runtime.ParserRuleContext written ? WrittenSource.Of(written) : child.GetText();
            // DISPLAY is none of §2023:13.18.38.3 SR7's five index-name contexts (kb/Work R16 — this compiled
            // clean and aborted at run time before).
            if (child is Core.DataReferenceContext && host.Operand.ScreenIndexNameOperand(op, text, "DISPLAY"))
            {
                ops.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"DISPLAY of the index-name '{text}' (ISO §2023:13.18.38.3 r7)"));
                continue;
            }
            // The operand-class gate — every operand shape, literals and intrinsic results
            // included (FUNCTION MAX(IX1 IX2) is class index per §2023:15.2 GR6).
            if (host.Operand.ScreenOperandClass(op, DisplayExcludedClasses, text, "DISPLAY", DisplayClassCite()))
            {
                ops.Add(BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"DISPLAY operand '{text}' of an excluded class"));
                continue;
            }
            ops.Add(op);
        }
        bool toStdErr = display.displayUpon() is { } upon && BindDisplayUpon(upon);
        return new BoundDisplay([.. ops.Select(o => order.Of(o))], display.displayNoAdvancing() is not null, toStdErr);
    }

    /// <summary><c>DISPLAY … UPON mnemonic-name-1</c> (ISO §2023:14.9.11.3 SR2): the mnemonic shall be declared in
    /// SPECIAL-NAMES and associated with a device CAPABLE OF RECEIVING data from the program. An undeclared name or an
    /// input-only device is a bind-time rejection — the legacy silently dropped the UPON phrase and always displayed on
    /// the standard device. Returns true iff the resolved device is SYSERR (standard error routing); every other
    /// output device — and every rejected case — uses the standard display device (§2023:14.9.11.4 GR8).</summary>
    private bool BindDisplayUpon(Core.DisplayUponContext upon)
    {
        string name = upon.cobolWord().GetText();
        return MnemonicDevice(upon.cobolWord(), name, "DISPLAY UPON", new("14.9.11.3", "14.8.10.2", "14.9.10.2"), "§1985:VI.6.10.3 SR1", DeviceCapability.Output,
                   "capable of receiving data") is { } device
               && device.Device.HasFlag(DeviceCapability.StandardError);
    }

    /// <summary>The ONE screen for an ACCEPT FROM / DISPLAY UPON mnemonic-name (§2023:14.9.1.3 SR2 / §2023:14.9.11.3 SR2 —
    /// the mnemonic "shall be associated with" a device capable of the transfer): the mnemonic shall be declared in
    /// SPECIAL-NAMES, its name shall be a DEVICE-name (§2023:12.3.7.3 SR5 confines a switch's mnemonic-name to the SET
    /// statement and SR6 a feature's to WRITE; each edition's message cites the one that is broken), and the device shall have
    /// <paramref name="need"/> (SR7's "additional restrictions", read off the ONE table, <see cref="ImplementorNames"/>).
    /// Returns the device row, or null after reporting COBOL0817.</summary>
    /// <summary>The syntax-rule subclause of the statement's mnemonic-name-1 rule (its SR2) in each edition that numbers it apart from 1985.</summary>
    private readonly record struct DeviceRuleClause(string Y2023, string Y2002, string Y2014)
    {
        /// <summary>"§edition:clause SR2" in the edition in force; COBOL-85's own rule is the caller's 1985 arm.</summary>
        public string Sr2(EditionInfo edition) =>
            edition.Cite($"§2002:{Y2002} SR2", $"§2023:{Y2023} SR2", y2002: $"§2002:{Y2002} SR2", y2014: $"§2014:{Y2014} SR2");
    }

    private ImplementorName? MnemonicDevice(Antlr4.Runtime.ParserRuleContext at, string name, string verb, DeviceRuleClause clause, string rule1985,
        DeviceCapability need, string capable)
    {
        using var atName = ctx.Edition.At(at);
        EditionInfo edition = ctx.Edition.Edition;
        string sr2 = clause.Sr2(edition);
        // The SPECIAL-NAMES paragraph's general format and its SR7/SR8, numbered 12.2.6 at 2002 and 12.3.6 at 2014.
        string specialNames = edition.Choose("§2002:12.2.6", "§2023:12.3.7", y2002: "§2002:12.2.6", y2014: "§2014:12.3.6");
        string syntaxRules = specialNames + edition.Choose(".2", ".3", y2002: ".2", y2014: ".2");
        if (!ctx.Mnemonics.TryUse(at, out var row))
        {
            ctx.Edition.Error(DiagnosticCatalog.MnemonicNameNotDevice, $"{verb} '{name}': not a mnemonic-name declared in SPECIAL-NAMES "
                + "(" + ctx.Edition.Edition.CiteRule(
                    $"{rule1985} — mnemonic-name-1 shall be specified in SPECIAL-NAMES and associated with a hardware device",
                    $"{sr2} — mnemonic-name-1 shall be associated with an implementor device-name, §2023:12.3.7.2 'device-name-1 IS mnemonic-name-3'",
                    // §2002:14.8.1.2 SR2 and §2002:14.8.10.2 SR2 say "a hardware device", the words 2014 replaced.
                    $"{sr2} — mnemonic-name-1 shall be associated with a hardware device, §2002:12.2.6.1 'device-name-1 IS mnemonic-name-3'",
                    $"{sr2} — mnemonic-name-1 shall be associated with an implementor device-name, §2014:12.3.6.1 'device-name-1 IS mnemonic-name-3'")
                + ")");
            return null;
        }
        if (row.Kind != SystemNameKind.Device)
        {
            ctx.Edition.Error(DiagnosticCatalog.MnemonicNameNotDevice, $"{verb} '{name}': '{name}' is the mnemonic-name of the "
                + $"{ImplementorNames.KindWord(row.Kind)} '{row.Name}', not of a device-name"
                + (row.Kind is SystemNameKind.Switch
                    // The rule that confines a switch's mnemonic-name to SET.
                    ? $", and may be specified only in the SET statement ({edition.Choose("§1985:VI.4.5.3 SR1", $"{syntaxRules} SR5")}; {edition.Choose(rule1985, sr2)})"
                    // COBOL-85 names no feature-name: a mnemonic-name that is no switch's may stand in ACCEPT and DISPLAY
                    // (§1985:VI.4.5.3 SR2), and the statement's own rule refuses one of no hardware device.
                    : edition.Choose($" ({rule1985} — mnemonic-name-1 shall be associated with a hardware device)",
                        $", and may not be specified in the {verb.Split(' ')[0]} statement ({syntaxRules} SR6; {sr2})")));
            return null;
        }
        if (!row.Device.HasFlag(need))
        {
            ctx.Edition.Error(DiagnosticCatalog.MnemonicNameNotDevice, $"{verb} '{name}': device '{row.Name}' is not {capable} ("
                + ctx.Edition.Edition.CiteRule($"{rule1985}; the available device-names and their capabilities are this implementation's "
                    + "specification of the hardware devices",
                    $"{sr2}; the available device-names and their capabilities are this implementation's {specialNames}.3 SR7/SR8 specification",
                    $"{sr2}; the available device-names and their capabilities are this implementation's {specialNames}.2 SR7/SR8 specification",
                    $"{sr2}; the available device-names and their capabilities are this implementation's {specialNames}.2 SR7/SR8 specification")
                + $": {ImplementorNames.DescribeDevices()})");
            return null;
        }
        return row;
    }
}
