// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The ACCEPT and DISPLAY verb binder. The SPECIAL-NAMES mnemonic registry is
/// <see cref="BinderContext.Mnemonics"/>, shared with the WRITE ADVANCING consumers in SequentialIoBinder.</summary>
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
        // ACCEPT OMITTED (GnuCOBOL): waits for the Enter key and stores nothing. It is no format of the standard's statement.
        if (ac.OMITTED() is not null)
        {
            ctx.Edition.Extension(ExtensionIds.AcceptOmitted, "ACCEPT OMITTED");
            return new BoundAcceptOmitted();
        }
        // The vendors' ACCEPT at a screen position. With CONVERSION and no more it is the ACCEPT from the device.
        if (ac.positionedAccept() is { } positioned)
        {
            if (!PositionedStatementBinder.IsConversionAlone(positioned)) return host.Positioned.BindAccept(ac);
            ctx.Edition.Extension(ExtensionIds.PositionedAccept, "ACCEPT WITH CONVERSION");
        }
        var receiver = ac.receivingIdentifier() ?? ac.positionedAccept().receivingIdentifier();
        // Format 3 (screen), told before anything else so no format-1 rule is applied to a statement that is not format 1.
        // At an edition without the format its gate is the one report (accept-screen-2002).
        if (ScreenFormatOf(ac.screenPositionPhrase(), ac.conditionalPhrases(),
                receiver.dataReference() is { } recv ? [recv] : []) is { } why)
        {
            if (!ctx.Edition.GateRefuses(Constructs.AcceptScreen2002)) return host.Screen.BindAccept(ac);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.AcceptScreen2002, $"the screen format of the ACCEPT statement ({why})");
            return BoundRejected.Reported(ctx.Edition);
        }
        bool fromHost = ac.acceptSource() is { } written && (written.ENVIRONMENT() is not null || NamesHostDevice(written.cobolWord()));
        if (!fromHost && DeviceFormatPhrase(ac.conditionalPhrases(), "ACCEPT", receiver, ctx.Edition.Edition.CiteRule("§1985:VI.6.5.2", "§2023:14.9.1.2", y2002: "§2002:14.8.1.1", y2014: "§2014:14.9.1.1")
                + " Format 1 (device)",
                "Format 3 (screen), whose operand is screen-name-1") is { } shape)
            return BoundRejected.Report(ctx.Edition, shape);

        // END-ACCEPT: the explicit scope terminator is a COBOL-2002 introduction (ISO §2023:14.9.1 general formats; the
        // 1985 ACCEPT has none). The version-conformance pass owns the edition gate; its presence is recorded once here
        // and stamped on each ACCEPT node (BoundAccept.HasEndTerminator).
        bool endTerm = AcceptHasTerminator(ac);
        using var atReceiver = ctx.Edition.At(receiver);

        // An index-NAME receiver: not an identifier at all (ISO §2023:8.4.3.1.2, an index-name is none of the
        // identifier formats), and §2023:13.18.38.3 SR7 closes the contexts that may reference one. The context
        // diagnostic (COBOL1637), not the §2023:8.4.2.1 undefined report the demanding resolve would produce.
        if (receiver.dataReference() is { } dref && host.Operand.IsIndexName(dref))
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.IndexNameContext.AcceptReceiverIndexNameIndexName,
                WrittenSource.Of(dref));
        }

        // The receiving chokepoint, not the sending resolver. ACCEPT's operand is the
        // statement's receiver (§2023:14.9.1.4 GR6, the transfer is "in accordance with the rules of the MOVE
        // statement"), so it asks ReceivingOperandBinder.ResolveReceiving, where the receiver-side rules are written
        // down once: §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER and SR3 refuses LINE-COUNTER, §2023:13.10.4 GR1 refuses a
        // constant-name, §2023:8.4.3.6.3 SR1 refuses EXCEPTION-OBJECT.
        if (host.Receiving.ResolveReceiving(receiver) is not { } target)
            return BoundRejected.Reported(ctx.Edition);   // the chokepoint reported it

        // Format 2 is FROM a temporal source; FROM omitted / FROM mnemonic is the Format 1 device transfer.
        bool temporal = !fromHost && ac.acceptSource() is { } tsrc && tsrc.cobolWord() is null;

        // §2023:14.9.1.3 SR1 (identifier-1) / SR3 (identifier-2): the excluded receiver classes both formats share.
        // SR1: "neither a strongly-typed group item nor a data item of class index, message-tag, object, or
        // pointer"; SR3 repeats the same class rows for the temporal receiver. SR3's class-alphabetic/boolean exclusions are not listed here: they fall
        // out of the MOVE-validity ask below (MoveTable16.Validity, asked with the GR7-GR12 conceptual item). A strongly-typed group temporal receiver fails GR6's MOVE-rules store
        // identically (§2023:14.9.25.3 SR2, the sender must be a group of the same type, and the conceptual
        // temporal sender is an untyped integer), so both formats screen it.
        var rItem = target.Item;
        if (ExcludedReceiver(target, temporal) is { } excluded) return BoundRejected.Report(ctx.Edition, excluded);

        // SR6: "Neither identifier-1 nor identifier-2 shall reference a variable-length group" (§2023:8.5.1.12,
        // a group with a DYNAMIC LENGTH elementary item or dynamic-capacity table subordinate at any depth).
        if (VariableLengthCompatibility.IsVariableLength(rItem))
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.AcceptVariableLengthGroup.AcceptReceiverReferencesVariableLengthGroup,
                rItem.DisplayName);
        }

        // §2023:14.6.4 GR7 (§1985:IV.4.3.8): the receiver is identified as the first operation of the statement. An exception condition of its subscript or reference
        // modification ends the statement before any data is requested from the device, so the next ACCEPT finds that data still there.
        var identification = new OperandIdentification(ctx.Data);
        target = identification.Identify(target);
        identification.Queue();

        if (ac.acceptSource() is not { } src)
            return new BoundAccept(target, AcceptKind.Device) { HasEndTerminator = endTerm };   // GR5: FROM omitted: the implementor default (stdin)

        if (src.ENVIRONMENT() is not null)
        {
            ctx.Edition.Extension(ExtensionIds.AcceptFromEnvironment, "ACCEPT FROM ENVIRONMENT");
            var variable = host.SendingId.Bind(src.sendingOperand(), "ACCEPT FROM ENVIRONMENT");
            return BindAcceptHostValue(ac, target, AcceptKind.EnvironmentVariable, variable);
        }
        if (src.cobolWord() is { } mnemonic)
        {
            if (AcceptDevice(mnemonic) is not { } device) return BoundRejected.Reported(ctx.Edition);   // reported: not a deferral
            return device.Host is HostValue.None
                ? new BoundAccept(target, AcceptKind.Device) { HasEndTerminator = endTerm }
                : BindAcceptHostValue(ac, target, KindOf(device.Host), variable: null);
        }

        // Format 2: temporal. accept-four-digit-year-2002: the pass owns the edition gate.

        AcceptKind kind =
            src.DATE() is not null ? (src.YYYYMMDD() is not null ? AcceptKind.DateYYYYMMDD : AcceptKind.Date)
            : src.TIME() is not null ? AcceptKind.Time
            : src.DAY_OF_WEEK() is not null ? AcceptKind.DayOfWeek
            : src.DAY() is not null ? (src.YYYYDDD() is not null ? AcceptKind.DayYYYYDDD : AcceptKind.Day)
            : AcceptKind.Device;   // unreachable by grammar; Device keeps the bind total
        if (kind is AcceptKind.Device) return new BoundAccept(target, kind) { HasEndTerminator = endTerm };

        // §2023:14.9.1.4 GR6 ("transferred to the data item specified by identifier-2 ACCORDING TO THE RULES FOR THE
        // MOVE STATEMENT") is a MOVE, so it is bound as one. GR7-GR12 name the sender: a conceptual
        // "unsigned elementary integer data item of usage display" of 6/8/5/7/8/1 digits. It is materialized as
        // exactly that item (a compiler temp the emitter fills from the clock, once) and the transfer is
        // MoveBinder.BindMoveOf's implicit MOVE, which the emitter renders with MoveEmitter like every other move.
        // The emitter writes no numeric / edited / alphanumeric / national / float / group arms of its own: a
        // second copy of ElementaryMoveConverter.Convert would drift from MOVE's; a receiver category added to the MOVE
        // rules reaches ACCEPT with no edit here.
        if (ConceptualItem(kind, ac.Start.Line) is not { } conceptual) return BoundRejected.Reported(ctx.Edition);
        var sender = new BoundFieldOperand(conceptual);

        // §2023:14.9.1.3 SR3 excludes class alphabetic and boolean receivers, and they are exactly the receivers
        // §2023:14.9.25.3 refuses an integer sender, so the question is asked of the one validity chain
        // (MoveTable16.Validity, SR2, SR6-SR9, Table 16) with the actual conceptual item as sender, and framed
        // here under ACCEPT's own rule. ImplicitMovePhrase.AcceptTemporal tells BindMoveOf not to ask it twice.
        if (MoveTable16.Validity(sender, target, ctx.Edition.Edition) is { } refusal)
        {
            return BoundRejected.Report(ctx.Edition, DiagnosticArms.AcceptReceiverExcluded.TemporalTransferStoresMoveRulesMove,
                rItem.DisplayName, refusal.Reason);
        }
        return new BoundAccept(target, kind)
        {
            HasEndTerminator = endTerm,
            Conceptual = conceptual,
            Store = host.Move.BindMoveOf(sender, [target], ImplicitMovePhrase.AcceptTemporal),
        };
    }

    /// <summary>The report of a receiver of ACCEPT whose class the statement's syntax rules exclude, or null.</summary>
    internal DiagnosticMessage? ExcludedReceiver(Place target, bool temporal)
    {
        var rItem = target.Item;
        string? excluded =
            rItem.Pic is { Usage: Usage.Index } ? ctx.Edition.Edition.Choose("an index data item", "an index data item (class index)")
            : rItem.Pic?.Category is PicCategory.ObjectReference ? "a data item of class object"
            : rItem.Pic?.Category is PicCategory.MessageTag ? "a data item of class message-tag"
            : rItem.Pic?.Category is PicCategory.Pointer or PicCategory.ProgramPointer
                                     or PicCategory.FunctionPointer ? "a data item of class pointer"
            : StrongTypeModel.IsStrongGroup(rItem) ? "a strongly-typed group item"
            : null;
        if (excluded is null) return null;
        return (!temporal
                ? DiagnosticArms.AcceptReceiverExcluded.AcceptReceiverDeviceFormatExcludes
                : StrongTypeModel.IsStrongGroup(rItem)
                    ? DiagnosticArms.AcceptReceiverExcluded.AcceptReceiverTemporalFormatExcludes
                    : DiagnosticArms.AcceptReceiverExcluded.AcceptReceiverTemporalFormatExcludes2).With(rItem.DisplayName, excluded);
    }

    /// <summary>The §2023:14.9.1.4 GR7-GR12 conceptual data item of a temporal source: "an unsigned elementary integer
    /// data item of usage display" whose length GR7-GR12 fix per source (<see cref="AcceptKinds.ConceptualDigits"/>).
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
    /// SPECIAL-NAMES and associated with a device that can do input. An undeclared name or an output-only device is
    /// a bind-time rejection.
    /// The operand is the word the grammar admits (<c>acceptSource</c>'s <c>cobolWord</c> arm), so
    /// there is no subscript, reference modification or qualifier here to read or to lose.</summary>
    private ImplementorName? AcceptDevice(Core.CobolWordContext mnemonic) =>
        MnemonicDevice(mnemonic, mnemonic.GetText(), "ACCEPT FROM", new("14.9.1.3", "14.8.1.2", "14.9.1.2"), "§1985:VI.6.5.3 SR1", DeviceCapability.Input, "capable of input");

    private static AcceptKind KindOf(HostValue source) => source switch
    {
        HostValue.CommandLine => AcceptKind.CommandLine,
        HostValue.ArgumentNumber => AcceptKind.ArgumentNumber,
        HostValue.ArgumentValue => AcceptKind.ArgumentValue,
        HostValue.EnvironmentValue => AcceptKind.EnvironmentValue,
        _ => throw new ArgumentOutOfRangeException(nameof(source), source, "no source of an ACCEPT"),
    };

    /// <summary>Whether <paramref name="word"/> is an environment or command-line device (<see cref="ImplementorName.Host"/>), under a mnemonic-name or its own name. The
    /// binder's twin of the parser's question (<c>ScreenNameScopes.NamesHostDevice</c>).</summary>
    private bool NamesHostDevice(Core.CobolWordContext? word) =>
        word is not null && (ctx.Mnemonics.TryPeek(word, out var row) ? row : DeviceNamed(word)) is { Host: not HostValue.None };

    /// <summary>An ACCEPT of a value of the environment or the command line: the value fills a conceptual item, the argument count an unsigned integer and every other
    /// value an alphanumeric item of its own length, and the receiver takes it by the rules for the MOVE statement. The [NOT] ON EXCEPTION phrases ask whether
    /// there was a value.</summary>
    private BoundStatement BindAcceptHostValue(Core.AcceptStatementContext ac, Place target, AcceptKind kind, BoundOperand? variable)
    {
        var (on, notOn) = HostPhrases(ac.conditionalPhrases(), "ACCEPT");
        var conceptual = kind is AcceptKind.ArgumentNumber ? ConceptualItem(kind, ac.Start.Line)
            : ctx.Refs.Places.ResolveItem(ctx.Data.Temps.ForExaminedCharacters(PicCategory.Alphanumeric, $"{kind}L{ac.Start.Line}"));
        if (conceptual is null) return BoundRejected.Reported(ctx.Edition);
        return new BoundAccept(target, kind)
        {
            HasEndTerminator = AcceptHasTerminator(ac),
            Variable = variable,
            Conceptual = conceptual,
            Store = host.Move.BindMoveOf(new BoundFieldOperand(conceptual), [target], ImplicitMovePhrase.AcceptHostValue),
            OnException = on,
            NotOnException = notOn,
        };
    }

    /// <summary>The exception phrases of an ACCEPT or DISPLAY of an environment or command-line device, a nonstandard extension.</summary>
    private (IReadOnlyList<BoundStatement>? On, IReadOnlyList<BoundStatement>? NotOn) HostPhrases(Core.ConditionalPhrasesContext phrases, string verb)
    {
        if (ConditionalPhrases.FirstOf(phrases, ConditionalPhraseFamily.Exception) is { } phrase)
            using (ctx.Edition.At(phrase))
                ctx.Edition.Extension(ExtensionIds.AcceptFromEnvironment, $"{ConditionalPhrases.KindOf(phrase).Words} of the {verb} statement");
        return PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));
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
    /// class message-tag, object and pointer (there is no printable image of a pointer or object);
    /// §2023:13.18.60.3 SR10's closed list of places an index data item may be referenced keeps class index out of
    /// DISPLAY; and the grammar-carried NULL word (class pointer, not a §2023:8.3.3.6.2 figurative) is rejected
    /// through the same gate.</summary>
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

    /// <summary>Is this ACCEPT / DISPLAY the SCREEN format (ISO §2023:14.9.1.2 format 3 / §2023:14.9.11.2 format 2,
    /// Annex A.4.2 items 1 and 9)? Returns the reason it was recognized, or null for the device/temporal formats.
    /// <para>The two formats are not equally visible. A positioning or exception phrase can only be the screen format.
    /// But the minimal screen statement (<c>ACCEPT screen-name-1</c> / <c>DISPLAY screen-name-1</c>) is token-identical
    /// to its device format and parses as one, so without this check the screen record's characters would be written to
    /// standard output, or device input read into a screen record, with no diagnostic. Only the operand's declaration
    /// tells them apart, which is why the symbol table's screen-names (<see cref="NameTables.SymbolTable.WritesScreenName"/>) are consulted here.</para>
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
        // DISPLAY is the binder's hottest statement, so the empty-set test comes before the per-operand work.
        if (!ctx.Data.Symbols.DataNames.HasScreenNames) return null;
        foreach (var dref in operands)
        {
            var written = DataNameOperands.KeyReference(dref);
            if (ctx.Data.Symbols.WritesScreenName(written.Name, written.Qualifiers))
                return ConditionalPhrases.HasFamily(phrases, ConditionalPhraseFamily.Exception)
                    ? $"'{WrittenSource.Of(dref)}' is declared in the SCREEN SECTION, and the ON EXCEPTION / NOT "
                      + "ON EXCEPTION phrase appears only in the screen format"
                    : $"'{WrittenSource.Of(dref)}' is declared in the SCREEN SECTION, so this is the screen format "
                      + "even though it is spelled exactly like the device format";
        }
        return null;
    }

    /// <summary>An exception phrase on a statement that <see cref="ScreenFormatOf"/> found to be no screen statement
    /// (its operand is no screen-name) or null when it holds none. Only the screen format prints [NOT] ON EXCEPTION, so
    /// the statement is Format 1, which prints none: the phrase "may be syntactically associated" with no statement
    /// open here (ISO §2023:14.5.3.3). The parser gave it to this one for a screen-name this element's table does not
    /// declare: one of a containing program's GLOBAL screen record at an edition whose gate refuses the screen section,
    /// where no record is bound to inherit. The statement-format shape COBOL2269, the parse layer's code for an unowned
    /// phrase.</summary>
    private DiagnosticMessage? DeviceFormatPhrase(Core.ConditionalPhrasesContext phrases, string verb,
        Antlr4.Runtime.ParserRuleContext? operand, string format1, string screenFormat) =>
        phrases.ChildCount > 0 && ConditionalPhrases.FirstOf(phrases, ConditionalPhraseFamily.Exception) is { } phrase
            ? DiagnosticArms.StatementFormatShape.NotDeclaredScreenSectionPrintsNo.With(verb, ConditionalPhrases.KindOf(phrase).Words,
        operand is null ? "the operand" : $"'{WrittenSource.Of(operand)}'", format1, screenFormat)
            : null;

    public BoundStatement BindDisplay(Core.DisplayStatementContext display)
    {
        if (display.positionedDisplay() is not null) return host.Positioned.BindDisplay(display);
        // Format 2 (screen). See ScreenFormatOf: `DISPLAY SG` and `DISPLAY SG COLUMN 5`, with SG a screen-name, are screen
        // statements, not device DISPLAYs. At an edition without the format its gate is the one report
        // (display-screen-2002).
        if (ScreenFormatOf(display.screenPositionPhrase(), display.conditionalPhrases(), display.dataReference()) is { } why)
        {
            if (!ctx.Edition.GateRefuses(Constructs.DisplayScreen2002)) return host.Screen.BindDisplay(display);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.DisplayScreen2002, $"the screen format of the DISPLAY statement ({why})");
            return BoundRejected.Reported(ctx.Edition);
        }
        // A DISPLAY whose phrase was associated wrote exactly one data-reference operand (the selectors rule out the rest).
        bool uponHost = NamesHostDevice(display.displayUpon()?.cobolWord());
        if (!uponHost && DeviceFormatPhrase(display.conditionalPhrases(), "DISPLAY", display.dataReference(0),
                ctx.Edition.Edition.CiteRule("§1985:VI.6.10.2", "§2023:14.9.11.2", y2002: "§2002:14.8.10.1", y2014: "§2014:14.9.10.1")
                + " Format 1 (device)", "Format 2 (screen), whose one operand is screen-name-1") is { } shape)
            return BoundRejected.Report(ctx.Edition, shape);

        var ops = new List<BoundOperand>();
        using var shown = ctx.Data.Procedure.ShowsValues.Push(true);
        var order = host.OperandOrder.Operands();   // "in the order listed" (§2023:14.9.11.4 GR1), each evaluated left to right (§2023:14.6.4 GR7)
        foreach (IParseTree child in StatementBinder.Children(display))
        {
            if (child is Antlr4.Runtime.ParserRuleContext format && IsOperandFormat(format)) ops.Add(ShownOperand(format, order));
        }
        var device = display.displayUpon() is { } upon ? DisplayDevice(upon) : null;
        var (on, notOn) = uponHost ? HostPhrases(display.conditionalPhrases(), "DISPLAY") : default;
        return new BoundDisplay([.. ops.Select(o => order.Of(o))], display.displayNoAdvancing() is not null,
            ToStdErr: device?.Device.HasFlag(DeviceCapability.StandardError) == true)
        {
            Host = device?.Host ?? HostValue.None,
            OnException = on,
            NotOnException = notOn,
        };
    }

    private static bool IsOperandFormat(Antlr4.Runtime.ParserRuleContext child) =>
        child is Core.LiteralContext or Core.DataReferenceContext or Core.FunctionCallContext or Core.InlineMethodInvocationContext or Core.AddressIdentifierContext
            or Core.ObjectViewContext or Core.SelfAndSuperContext;

    /// <summary>One operand of a DISPLAY, from the node of the format it is written in: identifier-1 in every format (§2023:8.4.3.1.3 SR1) or literal-1.</summary>
    internal BoundOperand ShownOperand(Antlr4.Runtime.ParserRuleContext child, OperandOrder.Sequence order)
    {
        // Each operand is positioned at its own first token, so the operand screens below (COBOL1637's index-name,
        // the excluded-class refusal) and a FUNCTION or inline-invocation operand's diagnostics name the operand's
        // line and column and not the DISPLAY statement's, whatever line of a continued DISPLAY it stands on. A data reference positions itself again in ReferenceResolver.ResolveImpl; the other operand forms
        // have no resolver to do it.
        using var operandAt = ctx.Edition.At(child);
        var op = order.Operand(() => child is Core.LiteralContext literal ? host.Literal.LiteralOperand(literal) : host.SendingId.BindFormat(child, "DISPLAY"));
        string text = WrittenSource.Of(child);
        // DISPLAY is none of §2023:13.18.38.3 SR7's five index-name contexts.
        if (child is Core.DataReferenceContext && host.Operand.IndexNameOperand(op, text, "DISPLAY") is { } index) return index;
        // The operand-class gate: every operand shape, literals and intrinsic results
        // included (FUNCTION MAX(IX1 IX2) is class index per §2023:15.2 GR6), and an operand of class object or pointer.
        return host.Operand.ScreenOperandClass(op, DisplayExcludedClasses, text, "DISPLAY", DisplayClassCite())
            ? BoundFailure.Refused<BoundOperandError>(ctx.Edition, $"DISPLAY operand '{text}' of an excluded class") : op;
    }

    /// <summary><c>DISPLAY … UPON mnemonic-name-1</c> (ISO §2023:14.9.11.3 SR2): the mnemonic shall be declared in
    /// SPECIAL-NAMES and associated with a device that can receive data from the program. An undeclared name or an
    /// input-only device is a bind-time rejection. Returns the device: SYSERR is the standard error stream, a rejected case (null) and every other stream the
    /// standard display device (§2023:14.9.11.4 GR8), and an environment or command-line device (<see cref="ImplementorName.Host"/>) takes a value.</summary>
    private ImplementorName? DisplayDevice(Core.DisplayUponContext upon) =>
        MnemonicDevice(upon.cobolWord(), upon.cobolWord().GetText(), "DISPLAY UPON", new("14.9.11.3", "14.8.10.2", "14.9.10.2"), "§1985:VI.6.10.3 SR1",
            DeviceCapability.Output, "capable of receiving data");

    /// <summary>The syntax-rule subclause of the statement's mnemonic-name-1 rule (its SR2) in each edition that numbers it apart from 1985.</summary>
    private readonly record struct DeviceRuleClause(string Y2023, string Y2002, string Y2014)
    {
        /// <summary>"§edition:clause SR2" in the edition in force; COBOL-85's own rule is the caller's 1985 arm.</summary>
        public string Sr2(EditionInfo edition) =>
            edition.Cite($"§2002:{Y2002} SR2", $"§2023:{Y2023} SR2", y2002: $"§2002:{Y2002} SR2", y2014: $"§2014:{Y2014} SR2");
    }

    /// <summary>The device a word of ACCEPT FROM or DISPLAY UPON names of itself, when it is a device-name of this implementation and the program gives the word no meaning
    /// of its own (<see cref="NameTables.Declarations.GivesMeaning"/>); null for every other word.</summary>
    private ImplementorName? DeviceNamed(Antlr4.Runtime.ParserRuleContext word) =>
        ImplementorNames.Lookup(word.GetText()) is { Kind: SystemNameKind.Device } device
            && !ctx.Data.Symbols.Declared.GivesMeaning(word.GetText(), ctx.ActiveScope, word) ? device : null;

    /// <summary>The one screen for an ACCEPT FROM / DISPLAY UPON mnemonic-name (§2023:14.9.1.3 SR2 / §2023:14.9.11.3 SR2,
    /// the mnemonic "shall be associated with" a device capable of the transfer): the mnemonic shall be declared in
    /// SPECIAL-NAMES, its name shall be a device-name (§2023:12.3.7.3 SR5 confines a switch's mnemonic-name to the SET
    /// statement and SR6 a feature's to WRITE; each edition's message cites the one that is broken), and the device shall have
    /// <paramref name="need"/> (SR7's "additional restrictions", read off the one table, <see cref="ImplementorNames"/>).
    /// Returns the device row, or null after reporting COBOL0817.</summary>
    private ImplementorName? MnemonicDevice(Antlr4.Runtime.ParserRuleContext at, string name, string verb, DeviceRuleClause clause, string rule1985,
        DeviceCapability need, string capable)
    {
        using var atName = ctx.Edition.At(at);
        EditionInfo edition = ctx.Edition.Edition;
        string sr2 = clause.Sr2(edition);
        // The SPECIAL-NAMES paragraph's general format and its SR7/SR8, numbered 12.2.6 at 2002 and 12.3.6 at 2014.
        string specialNames = edition.Choose("§2002:12.2.6", "§2023:12.3.7", y2002: "§2002:12.2.6", y2014: "§2014:12.3.6");
        string syntaxRules = specialNames + edition.Choose(".2", ".3", y2002: ".2", y2014: ".2");
        if (!ctx.Mnemonics.TryUse(at, out var row) && DeviceNamed(at) is { } device)
        {
            // The vendors' form, which writes the device-name itself. Any declaration of the word by the program wins.
            ctx.Edition.Extension(ExtensionIds.DeviceNameWithoutSpecialNames, $"{verb} {device.Name}");
            row = device;
        }
        if (row is null)
        {
            // §2002:14.8.1.2 SR2 and §2002:14.8.10.2 SR2 say "a hardware device", the words 2014 replaced.
            ctx.Edition.Error(DiagnosticArms.MnemonicNameNotDevice.NotMnemonicNameDeclaredSpecialNames, verb, name, rule1985, sr2);
            return null;
        }
        if (row.Kind != SystemNameKind.Device)
        {
            // The rule that confines a switch's mnemonic-name to SET.
            // COBOL-85 names no feature-name: a mnemonic-name that is no switch's may stand in ACCEPT and DISPLAY
            // (§1985:VI.4.5.3 SR2), and the statement's own rule refuses one of no hardware device.
            if (row.Kind is SystemNameKind.Switch)
                ctx.Edition.Error(DiagnosticArms.MnemonicNameNotDevice.MnemonicNameNotDeviceNameMay, verb, name,
                    ImplementorNames.KindWord(row.Kind), row.Name, syntaxRules, edition.Choose(rule1985, sr2));
            else
                ctx.Edition.Error(DiagnosticArms.MnemonicNameNotDevice.MnemonicNameNotDeviceNameMayNot, verb, name,
                    ImplementorNames.KindWord(row.Kind), row.Name, rule1985, verb.Split(' ')[0], syntaxRules, sr2);
            return null;
        }
        if (!row.Device.HasFlag(need))
        {
            ctx.Edition.Error(DiagnosticArms.MnemonicNameNotDevice.DeviceNotAvailableDeviceNamesTheir, verb, name, row.Name, capable,
                rule1985, sr2, specialNames, ImplementorNames.DescribeDevices());
            return null;
        }
        return row;
    }
}
