// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The SET verb binder: the
/// seventeen-format dispatch of ISO §2023:14.9.39.2. A format a reserved word identifies is chosen by its own
/// grammar alternative in <see cref="BindSet"/> (3 switch, 4 condition, 6 attribute, 11/12 locale, 13
/// last-exception, 15 content, and the ENTRY / ADDRESS OF / SIZE OF phrases); the formats that share a token
/// shape (1, 2, 5, 7, 8, 9, 10, 14, 16) are selected semantically, and that selection is
/// <see cref="SetFormatSelection"/>'s alone.
/// <para>The format is decided once, from the whole receiving list, not by trying each format in turn against the first
/// receiver: trying in turn would make the verdict depend on operand order and let a receiving list no printed format
/// admits fall through to Format 1/2 arithmetic. Each format's own binder is reached having already been chosen, so what
/// those binders screen is the rule (SR8/SR17/SR20/SR21/SR23), uniformly over every operand.</para>
/// <para>This type selects; each format family's binder binds:
/// <see cref="SetContentBinder"/> (Format 15), <see cref="SetLocaleBinder"/> (11, 12), <see cref="SetPointerBinder"/> (7, 8, 9, 17),
/// <see cref="SetAddressBinder"/> (the ENTRY, ADDRESS OF FUNCTION and ADDRESS OF PROGRAM senders), <see cref="SetIndexBinder"/>
/// (1, 2), <see cref="SetCapacityBinder"/> (14, 16) and <see cref="SetConditionBinder"/> (4). Switches go to
/// <see cref="SetAlterBinder"/> and object references to <see cref="SetObjectReferenceBinder"/>, both through the
/// statement bind context.</para></summary>
internal sealed class SetBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>The one format selector. Every shape-sharing SET format is chosen
    /// here, from the whole receiving list, before any format's own binder runs, see
    /// <see cref="SetFormatSelection"/> for why a per-format peek at <c>receivers[0]</c> could not work.</summary>
    private readonly SetFormatSelection _fmt = new(ctx, host);

    /// <summary>The one classifier of a `SET … TO` sender: a data reference, a
    /// function-identifier, an inline method invocation, or none of them, read once, so every format asks its own
    /// syntax rule of the same <see cref="SetSender"/>.</summary>
    private readonly SetSenders _senders = new(ctx, host);

    // One binder per SET format family, created on first use: this type selects the
    // format and each family's binder binds it.
    private SetContentBinder? _content;
    /// <summary>The binder of Format 15.</summary>
    private SetContentBinder Content => _content ??= new(ctx, host);
    private SetLocaleBinder? _locale;
    /// <summary>The binder of Formats 11 and 12.</summary>
    private SetLocaleBinder Locale => _locale ??= new(ctx, host);
    private SetPointerBinder? _pointer;
    /// <summary>The binder of Formats 7 (no ADDRESS phrase), 8, 9 and 17, and INITIALIZE's implicit SET.</summary>
    internal SetPointerBinder Pointer => _pointer ??= new(ctx, host);
    private SetAddressBinder? _address;
    /// <summary>The binder of the ENTRY, ADDRESS OF FUNCTION and ADDRESS OF PROGRAM senders.</summary>
    internal SetAddressBinder Address => _address ??= new(ctx, host);
    private SetIndexBinder? _index;
    /// <summary>The binder of Formats 1 and 2.</summary>
    internal SetIndexBinder Index => _index ??= new(ctx, host, _fmt);
    private SetCapacityBinder? _capacity;
    /// <summary>The binder of Formats 14 and 16.</summary>
    internal SetCapacityBinder Capacity => _capacity ??= new(ctx, host, _fmt);
    private SetConditionBinder? _condition;
    /// <summary>The binder of Format 4.</summary>
    private SetConditionBinder Condition => _condition ??= new(ctx, host);

    /// <summary>Refuse every SET receiving operand written in an identifier format that is never a receiving operand,
    /// each by its own rule (<see cref="ReceivingOperandBinder.ResolveReceiving(Core.SetReceivingIdentifierContext)"/>), and
    /// the statement with them; null when every receiver is a data reference. A <c>setStatement</c> alternative is one
    /// format rule, so its receivers are that rule's own children.</summary>
    private BoundStatement? RefuseNonReceivable(Core.SetStatementContext set)
    {
        if (set.ChildCount == 0 || set.GetChild(0) is not Antlr4.Runtime.ParserRuleContext format) return null;
        bool refused = false;
        foreach (var r in format.GetRuleContexts<Core.SetReceivingIdentifierContext>())
            if (r.dataReference() is null)
            {
                _ = host.Receiving.ResolveReceiving(r);
                refused = true;
            }
        foreach (var r in format.GetRuleContexts<Core.SetToReceiverContext>())
            if (r.nonReceivableIdentifier() is { } n)
            {
                _ = host.Receiving.RefuseNonReceivable(n);
                refused = true;
            }
        return refused ? BoundRejected.Reported(ctx.Edition) : null;
    }

    /// <summary><c>SET ENVIRONMENT name TO value</c>, a nonstandard extension: the value is given to the environment variable, as DISPLAY UPON ENVIRONMENT-VALUE gives it to the one
    /// ENVIRONMENT-NAME named.</summary>
    private BoundDisplay BindSetEnvironment(Core.SetEnvironmentStatementContext en)
    {
        ctx.Edition.Extension(ExtensionIds.SetEnvironment, "SET ENVIRONMENT");
        var name = host.SendingId.Bind(en.sendingOperand(0), "SET ENVIRONMENT");
        return new BoundDisplay([host.SendingId.Bind(en.sendingOperand(1), "SET ENVIRONMENT")], NoAdvancing: false) { Host = HostValue.EnvironmentValue, Variable = name };
    }

    /// <summary>Bind a SET statement, dispatching by format (ISO §2023:14.9.39): each grammar alternative to its
    /// format's binder, and the shared <c>setToStatement</c> shape to the format its receiving list selects.</summary>
    public BoundStatement BindSet(Core.SetStatementContext set)
    {
        // A receiving operand written in an identifier FORMAT that is never one: SELF, SUPER, NULL, an
        // object-view, a function- or program-address-identifier. Every SET receiving list parses them (the grammar's
        // `setReceivingIdentifier`, and setToStatement's `setToReceiver`) so each is refused by its own rule at the
        // receiving chokepoint: once, here, before a format is selected from a list that holds a non-reference.
        if (RefuseNonReceivable(set) is { } nonReceivable) return nonReceivable;
        // F11 set-locale / F12 save-locale (§2023:14.9.39; Annex A.4.9 item 9).
        if (set.setLocaleStatement() is { } sl)
        {
            bool save = sl.setLocaleSource() is null;   // F12 has no Format-11 TO operand (the grammar splits the two formats)
            return save ? Locale.BindSaveLocale(sl) : Locale.BindSetLocale(sl);
        }
        // F6 attribute (§2023:14.9.39; Annex A.4.2 item 24). At an edition without the format its gate is the one report
        // (set-screen-attribute-2002).
        if (set.setScreenAttributeStatement() is { } sat)
        {
            if (!ctx.Edition.GateRefuses(Constructs.SetScreenAttribute2002)) return host.Screen.BindSetAttribute(sat);
            ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, Constructs.SetScreenAttribute2002,
                $"the SET statement's screen attribute format applied to '{WrittenSource.Of(sat.dataReference())}'");
            return BoundRejected.Reported(ctx.Edition);
        }
        if (set.setLastExceptionStatement() is not null) return host.Ec.BindSetLastException();   // F13 (ISO §2023:14.9.39; 2002+)
        if (set.setContentStatement() is { } sc) return Content.BindSetContent(sc);   // F15 numeric-content (2014)
        if (set.setEntryStatement() is { } se) return Address.BindSetEntry(se);   // F9 + §2023:8.4.3.13 ENTRY sender
        if (set.setEnvironmentStatement() is { } en) return BindSetEnvironment(en);
        if (set.setSizeStatement() is { } ss)
            return Capacity.BindSetSize(ss.setReceivingIdentifier().dataReference(), ss.arithmeticExpression(), explicitSizeOf: true);   // F16 explicit SIZE OF (2023)
        if (set.setToStatement() is { } st)
        {
            var sender = st.setToSender();
            // Format 7 by its spelling. An `ADDRESS OF data-name-1` receiver or a data-address-
            // identifier sender is printed by Format 7 alone, so such a statement goes to Format 7's own binder before
            // any receiver is resolved, and no other format ever meets the phrase. Its arithmetic-arm sender is read by
            // the one classifier, as every other SET … TO sender is. Every other shape is selected from the receiving
            // list (SetFormatSelection).
            if (st.SpellsAddressPhrase())
            {
                SetSender? addressSender = sender.arithmeticExpression() is { } arith ? _senders.Classify(arith) : null;
                if (addressSender is not null && SetSenders.IsRefused(addressSender)) return BoundRejected.Reported(ctx.Edition);
                return host.Ptr.BindSetAddress(st, addressSender);   // F7 both directions + ADDRESS OF senders
            }
            var recvs = SetFormatSelection.Receivers(st.setToReceiver());
            return sender.predefinedNull() is { } toNull ? BindSetToNull(recvs, toNull) : BindSetTo(recvs, sender.arithmeticExpression());
        }
        if (set.setIndexStatement() is { } ud) return Index.BindSetUpDown(ud);
        if (set.setBooleanStatement() is { } b) return Condition.BindSetCondition(b);
        if (set.setSwitchStatement() is { } sw) return host.Alter.SwitchBindSet(sw);   // Format 3: external switches (ISO §2023:14.9.39)
        if (set.setFunctionAddressStatement() is { } sfa) return Address.BindSetFunctionAddress(sfa);   // F8 + §2023:8.4.3.12 sender
        if (set.setProgramAddressStatement() is { } spa) return Address.BindSetProgramAddress(spa);     // F9 + §2023:8.4.3.13 sender
        return BoundRejected.Report(ctx.Edition, DiagnosticArms.StatementFormatShape.StatementMatchesNoSetFormat, WrittenSource.Of(set));
    }

    /// <summary><c>SET receivers… TO NULL</c> - the predefinedNull arm of <c>setToSender</c>, which no other arm
    /// derives. NULL is the sender of Formats 5, 7, 8, 9 and 17 at once, so the format is selected from
    /// the whole receiving list (§2023:14.9.39.2) and the chosen format's own syntax rule then refuses any
    /// operand it does not admit: SR17 (Format 7), SR20 (Format 8), SR21 (Format 9), SR8 (Format 5). The format is not
    /// taken from the first receiver alone, which would give <c>SET P1 X TO NULL</c> and <c>SET X P1 TO NULL</c> two different
    /// verdicts. The function-pointer format is one of the pointer formats, so a function-pointer does not fall through to
    /// the object-reference Format 5 bind.</summary>
    private BoundStatement BindSetToNull(Core.DataReferenceContext[] recvs, Core.PredefinedNullContext toNull)
    {
        // SET is an SR1 context, so it asks the edition too. The predefined
        // NULL exists only where §2023:8.9 reserves the word (COBOL 2002 on); at COBOL-85 an undeclared NULL token names
        // nothing declared, the §2023:8.4.2.1 undefined reference every other NULL position draws there
        // (LiteralOperandBinder.NullAdmittingOperand, PredefinedNullRule.Report), never the object-reference SET's SR8
        // of a facility the edition does not have.
        using var atNull = ctx.Edition.At(toNull);
        if (UnreservedKeywordReference.IsFreeAt("NULL", ctx.Edition))
        {
            UnreservedKeywordReference.Report(ctx.Edition, "NULL");
            return BoundRejected.Reported(ctx.Edition);
        }
        return SetFormatSelection.Select(_fmt.KindsOf(recvs), SetDirections.To, out _) switch
        {
            // Formats 7, 9, 8 and 17. A message-tag `SET MT TO NULL` (F17) arrives here rather than through BindSetTo.
            SetFormat pointer when SetPointerBinder.Binds(pointer) => Pointer.BindTo(pointer, recvs, null, toNull, amount: null),
            // Format 5, and the residual: NULL is a sender of no other format, so a receiving list that selects
            // Format 1/14/16 here is refused by SR8 inside, the diagnostic that names what the statement was
            // trying to be.
            _ => host.SetObjectReference.OoBindSetObjectRef(recvs, null, senderNull: true, senderSelf: false, senderSuper: false),
        };
    }

    /// <summary><c>SET receivers… TO value</c>, the arithmeticExpression arm of <c>setToSender</c>. The format is
    /// selected once, from every receiving operand (§2023:14.9.39.2; <see cref="SetFormatSelection"/>).
    /// Formats 1, 5, 7, 8, 9, 14 and 16 all reach this grammar rule, and each of their receiving braces is
    /// written <c>{ … } …</c>, so the whole list decides, never <c>receivers[0]</c>, and never the sender.
    /// <para>The sender does not select the format. In <c>SET U TO 5</c> the object-reference receiver selects
    /// Format 5 whatever the sender looks like, and SR9 refuses the literal by name, so the statement cannot land in the
    /// Format-1 arithmetic store.</para></summary>
    private BoundStatement BindSetTo(Core.DataReferenceContext[] recvs, Core.ArithmeticExpressionContext amount)
    {
        var kinds = _fmt.KindsOf(recvs);
        // As written: GetText() prints a bare ZERO as its rewritten ZERO_ARITH token "0".
        string senderText = WrittenSource.Of(amount);
        // The formats that take the amount as an expression of their own are decided from the receiving list alone,
        // before the sender is classified: classifying binds a sole function-identifier (and registers its
        // activation), and F14/F16 bind the same expression themselves, binding it here as well would run a user
        // function twice. No sender can change which of these formats the statement is (their rows name no sending
        // kind), so nothing is lost by asking them first.
        switch (SetFormatSelection.Select(kinds, SetDirections.To, out _))
        {
            case SetFormat.F14:   // OCCURS DYNAMIC capacity change
                return Capacity.BindSetCapacity(recvs, kinds, amount, SetCapacityKind.To);
            case SetFormat.F16:   // the SIZE-OF-absent bare form; the explicit form enters at BindSetSize
                return Capacity.BindSetSize(recvs, kinds, amount);
            case null:
                _fmt.ReportNoFormat(recvs, kinds, SetDirections.To, senderText);
                return BoundRejected.Reported(ctx.Edition);
        }
        // The sender as an identifier of any of §2023:8.4.3.1.2's formats (§2023:14.9.39.2's identifier-2/-4/-6/-8/-13
        // positions): a data reference, a function-identifier or an inline method invocation; null of all three
        // for a literal or an expression, which each format's own syntax rule then refuses.
        var sender = _senders.Classify(amount);
        if (SetSenders.IsRefused(sender))
        {
            if (sender.Syntax is Core.FunctionCallContext or Core.InlineMethodInvocationContext) Index.ScreenReceiversOfRefusedIdentifier(recvs, kinds, sender, amount);
            return BoundRejected.Reported(ctx.Edition);
        }
        // SelectForTo, not Select: the receiving list decides, except against Format 1's `identifier-1`
        // catch-all brace, where a sender of class object or of category data-/program-/function-pointer is
        // admissible in no Format-1 sending position (§2023:8.8.1.1 / §2023:14.9.39.3 SR2) and names exactly one other
        // format. `SET N4 TO U` is that statement: Format 1's brace admits N4, so the sender would reach the
        // arithmetic screen (COBOL0844, "'U' is not a numeric operand") while the rule the program broke was
        // §2023:14.9.39.3 SR8. It selects Format 5 and SR8 refuses N4 by name.
        switch (_fmt.SelectForTo(kinds, sender, out _))
        {
            // Formats 7, 9, 8 and 17 (the receivers select F17, or a message-tag sender over Format 1's catch-all brace).
            // SELF / SUPER senders arrive here too (the expression tier carries them), by name.
            case SetFormat pointer when SetPointerBinder.Binds(pointer):
                return Pointer.BindTo(pointer, recvs, sender, toNull: null, amount);
            case SetFormat.F5:
                return host.SetObjectReference.OoBindSetObjectRef(recvs, sender, senderNull: false, senderSelf: sender.IsSelf,
                    senderSuper: sender.IsSuper, senderText);
            case SetFormat.F1:
                break;
            default:
                _fmt.ReportNoFormat(recvs, kinds, SetDirections.To, senderText);
                return BoundRejected.Reported(ctx.Edition);
        }
        return Index.BindIndexAssignment(recvs, sender, amount);
    }

}
