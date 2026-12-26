// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Validation;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The arithmetic-verb binder (P7 Step 10p): ADD (ISO §2023:14.9.2) / SUBTRACT (§2023:14.9.44) / MULTIPLY (§2023:14.9.26) /
/// DIVIDE (§2023:14.9.12, all five formats incl. REMAINDER's single GIVING receiver, §2023:14.9.12.2 Formats 4–5) / COMPUTE (§2023:14.9.8 Format 1 + the Format-2 boolean
/// compute with the F1→F2 sole-boolean re-route — the "ANTLR alternative-order reality" precedent). The CORR
/// formats (ADD/SUBTRACT Format 3) retarget <see cref="CorrespondingBinder"/> via the host accessor. The shared
/// receiving machinery — BindSizeError/BuildSizeError, Receivers, RoundingOf, ResolveReceiving — and the
/// expression spine (BindExpr) RIDE THE HOST until 10q (ArithmeticExpressionBinder), when those edges flip; the remaining
/// host edges flip at 10t. Boolean-channel edges (BindBoolExpr / IsSoleBooleanOperand /
/// BindSoleBooleanOperand) go to <see cref="ConditionBinder"/> through the host's <c>Cond</c> accessor.
/// The COBOL1511 Format-2 SR bodies stay in-binder pending the 10t pure-lift sweep (10o deviation (b)).
/// </summary>
internal sealed class ArithmeticBinder(BinderContext ctx, StatementBindContext host)
{
    public BoundStatement BindAdd(Core.AddStatementContext add)
    {
        if (add.sendingOperand() is not { Length: > 0 } operands) return host.Corr.BindAddCorresponding(add);   // Format 3 (§2023:14.9.2.2)
        // §2023:14.6.4 GR7: the operands are evaluated left to right. The composite is asked of them as written.
        var order = host.OperandOrder.Operands();
        var addends = operands.Select(o => order.Expr(() => host.Expr.BindArithmeticStatementOperand(o, ArithmeticStatementRule.Add))).ToList();
        var sizeErr = host.Statements.BindSizeError(add.conditionalPhrases());
        var to = add.addToPhrase()?.arithmeticPhraseOperand();
        if (add.arithmeticGivingPhrase() is { } giving)
        {
            // ADD a… [TO b] GIVING c…  →  c = (b +) Σa  (ISO §2023:14.9.2.2 Format 2: the TO operand is an addend,
            // NOT a receiver — ONE `{identifier-2 | literal-2}` with no ROUNDED).
            if (to is not null) addends.Add(GivingSendingOperand(order, "ADD", ArithmeticStatementRule.Add, "TO", ctx.Edition.Edition.Cite("§1985:VI.6.6.2 Format 2", "§2023:14.9.2.2 Format 2", y2002: "§2002:14.8.2.1 Format 2", y2014: "§2014:14.9.2.1 Format 2"), to));
            // The braces after the optional word TO make `{identifier-2 | literal-2}` required (§2023:5.2.6.3), so
            // Format 2 prints two addends at least: `ADD A GIVING D` is no ADD format, never D = A.
            using var atOnly = ctx.Edition.At(addends.Count < 2 ? operands[0] : null);
            if (addends.Count < 2)
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
                    $"ADD with GIVING writes one operand, '{WrittenSource.Of(operands[0])}', before GIVING: Format 2 "
                    + "prints identifier-1 or literal-1 and then identifier-2 or literal-2, the second after the "
                    + ctx.Edition.Edition.Cite("word", "optional word", y2002: "optional word", y2014: "optional word") + " TO ("
                    + ctx.Edition.Edition.CiteRule("§1985:VI.6.6.2 Format 2", "§2023:14.9.2.2 Format 2", y2002: "§2002:14.8.2.1 Format 2", y2014: "§2014:14.9.2.1 Format 2") + ")");
            var givingRecv = host.Resultant.Receivers(giving.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.6.3 SR1", "§2023:14.9.2.3 SR4", "§2002:14.8.2.2 SR4", "§2014:14.9.2.2 SR4"));
            // §2023:14.9.2.3 SR1b: the ADD Format-2 composite is "all of the operands ... excluding the data items that
            // follow the word GIVING" — the resultant identifiers are NOT superimposed into the composite (§2023:14.7.7
            // rule 2). Pass no receivers so a wide GIVING target does not spuriously push the composite past 31
            // (COBOL0805). MULTIPLY (§2023:14.9.26.3 SR4 counts the GIVING receiver) is correctly unchanged.
            ctx.Validation.CheckComposite("ADD", addends, []);
            return new BoundAddGiving([.. addends.Select(o => order.Of(o))], givingRecv, sizeErr);
        }
        if (to is not null)
        {
            if (!Format1Receivers("ADD", ctx.Edition.Edition.Cite("§1985:VI.6.6.2 Format 1", "§2023:14.9.2.2 Format 1", y2002: "§2002:14.8.2.1 Format 1", y2014: "§2014:14.9.2.1 Format 1"), to))
                return BoundRejected.Reported(ctx.Edition);
            var recv = host.Resultant.Receivers(to, editedOk: false, new("§1985:VI.6.6.3 SR1", "§2023:14.9.2.3 SR2", "§2002:14.8.2.2 SR2", "§2014:14.9.2.2 SR2"));
            ctx.Validation.CheckComposite("ADD", addends, recv);
            return new BoundAddTo([.. addends.Select(o => order.Of(o))], recv, sizeErr);
        }
        // §2023:14.9.2.2: no ADD format prints operands with BOTH phrases absent — `ADD A B.` is
        // illegal source, and the old BoundUnsupported staged it to a RUNTIME loud.
        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
            "ADD without a TO or GIVING phrase: no ADD format prints operands alone ("
            + ctx.Edition.Edition.CiteRule("§1985:VI.6.6.2", "§2023:14.9.2.2", y2002: "§2002:14.8.2.1", y2014: "§2014:14.9.2.1") + ")");
    }

    public BoundStatement BindSubtract(Core.SubtractStatementContext sub)
    {
        if (sub.sendingOperand() is not { Length: > 0 } operands) return host.Corr.BindSubtractCorresponding(sub);   // Format 3 (§2023:14.9.44.2)
        var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7
        var minuends = operands.Select(o => order.Expr(() => host.Expr.BindArithmeticStatementOperand(o, ArithmeticStatementRule.Subtract))).ToList();
        var sizeErr = host.Statements.BindSizeError(sub.conditionalPhrases());
        if (sub.subtractFromPhrase()?.arithmeticPhraseOperand() is not { } from)
            // §2023:14.9.44.2: every SUBTRACT format prints FROM.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
                "SUBTRACT without a FROM phrase: no SUBTRACT format prints operands alone ("
                + ctx.Edition.Edition.CiteRule("§1985:VI.6.26.2", "§2023:14.9.44.2", y2002: "§2002:14.8.40.1", y2014: "§2014:14.9.40.1") + ")");
        if (sub.arithmeticGivingPhrase() is { } giving)
        {
            var fromX = GivingSendingOperand(order, "SUBTRACT", ArithmeticStatementRule.Subtract, "FROM", ctx.Edition.Edition.Cite("§1985:VI.6.26.2 Format 2", "§2023:14.9.44.2 Format 2", y2002: "§2002:14.8.40.1 Format 2", y2014: "§2014:14.9.40.1 Format 2"), from);
            var recv = host.Resultant.Receivers(giving.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.26.3 SR1", "§2023:14.9.44.3 SR4", "§2002:14.8.40.2 SR4", "§2014:14.9.40.2 SR4"));
            // §2023:14.9.44.3 SR1b: the SUBTRACT Format-2 composite excludes the data items following GIVING (§2023:14.7.7
            // rule 2) — the resultants are not superimposed. Pass no receivers (see the ADD GIVING note above).
            ctx.Validation.CheckComposite("SUBTRACT", [.. minuends, fromX], []);
            return new BoundSubtractGiving([.. minuends.Select(o => order.Of(o))], order.Of(fromX), recv, sizeErr);
        }
        if (!Format1Receivers("SUBTRACT", ctx.Edition.Edition.Cite("§1985:VI.6.26.2 Format 1", "§2023:14.9.44.2 Format 1", y2002: "§2002:14.8.40.1 Format 1", y2014: "§2014:14.9.40.1 Format 1"), from))
            return BoundRejected.Reported(ctx.Edition);
        var targets = host.Resultant.Receivers(from, editedOk: false, new("§1985:VI.6.26.3 SR1", "§2023:14.9.44.3 SR2", "§2002:14.8.40.2 SR2", "§2014:14.9.40.2 SR2"));
        ctx.Validation.CheckComposite("SUBTRACT", minuends, targets);
        return new BoundSubtractFrom([.. minuends.Select(o => order.Of(o))], targets, sizeErr);
    }

    public BoundStatement BindMultiply(Core.MultiplyStatementContext mul)
    {
        if (mul.sendingOperand() is not { } aCtx)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "MULTIPLY with no multiplicand: every MULTIPLY format prints identifier-1 or "
                + "literal-1 after the verb (" + ctx.Edition.Edition.CiteRule("§1985:VI.6.20.2", "§2023:14.9.26.2", y2002: "§2002:14.8.25.1", y2014: "§2014:14.9.25.1") + ")");
        var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7
        var a = order.Expr(() => host.Expr.BindArithmeticStatementOperand(aCtx, ArithmeticStatementRule.Multiply));
        var byOps = mul.arithmeticPhraseOperand();
        var sizeErr = host.Statements.BindSizeError(mul.conditionalPhrases());
        if (mul.arithmeticGivingPhrase() is { } giving)
        {
            var b = GivingSendingOperand(order, "MULTIPLY", ArithmeticStatementRule.Multiply, "BY", ctx.Edition.Edition.Cite("§1985:VI.6.20.2 Format 2", "§2023:14.9.26.2 Format 2", y2002: "§2002:14.8.25.1 Format 2", y2014: "§2014:14.9.25.1 Format 2"), byOps);
            var recv = host.Resultant.Receivers(giving.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.20.3 SR1", "§2023:14.9.26.3 SR2", "§2002:14.8.25.2 SR2", "§2014:14.9.25.2 SR2"));
            ctx.Validation.CheckComposite("MULTIPLY", [a, b], recv, CompositeMembers.ReceivingItems85);
            return new BoundMultiplyGiving(order.Of(a), order.Of(b), recv, sizeErr);
        }
        // In-place: each BY operand is itself the receiver (target ← target × a).
        if (!Format1Receivers("MULTIPLY", ctx.Edition.Edition.Cite("§1985:VI.6.20.2 Format 1", "§2023:14.9.26.2 Format 1", y2002: "§2002:14.8.25.1 Format 1", y2014: "§2014:14.9.25.1 Format 1"), byOps))
            return BoundRejected.Reported(ctx.Edition);
        var byRecv = host.Resultant.Receivers(byOps, editedOk: false, new("§1985:VI.6.20.3 SR1", "§2023:14.9.26.3 SR1", "§2002:14.8.25.2 SR1", "§2014:14.9.25.2 SR1"));
        ctx.Validation.CheckComposite("MULTIPLY", [a], byRecv, CompositeMembers.ReceivingItems85);
        return new BoundMultiplyBy(a, byRecv, sizeErr);
    }

    public BoundStatement BindDivide(Core.DivideStatementContext div)
    {
        if (div.sendingOperand() is not { } aCtx) return DivideShape();
        var order = host.OperandOrder.Operands();   // §2023:14.6.4 GR7
        var a = order.Expr(() => host.Expr.BindArithmeticStatementOperand(aCtx, ArithmeticStatementRule.Divide));   // INTO: the divisor; BY: the dividend
        var sizeErr = host.Statements.BindSizeError(div.conditionalPhrases());
        var into = div.divideIntoPhrase()?.arithmeticPhraseOperand();
        var by = div.divideByPhrase()?.arithmeticPhraseOperand();

        // DIVIDE … GIVING q REMAINDER r (ISO §2023:14.9.12 Formats 4–5): exactly one GIVING receiver (§2023:14.9.12.2 — identifier-3 carries no ellipsis in either format).
        if (div.divideRemainderPhrase() is { } rem)
        {
            if (div.arithmeticGivingPhrase() is not { } g)
            {
                // §2023:14.9.12.2 Formats 4–5 print GIVING before REMAINDER — no format has REMAINDER without it.
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
                    "DIVIDE REMAINDER without GIVING: Formats 4–5 print GIVING identifier-3 before "
                    + "REMAINDER (" + ctx.Edition.Edition.CiteRule("§1985:VI.6.11.2", "§2023:14.9.12.2", y2002: "§2002:14.8.11.1", y2014: "§2014:14.9.11.1") + ")");
            }
            // Format 4 prints ONE sending `INTO {identifier-2 | literal-2}` and Format 5 ONE `BY {identifier-1 |
            // literal-1}`, neither with ROUNDED: the same discipline as every GIVING form (a
            // phrase bound whole would let `INTO B C` or `INTO B ROUNDED` compile clean).
            BoundExpr dividend, divisor;
            if (into is not null) (dividend, divisor) = (GivingSendingOperand(order, "DIVIDE", ArithmeticStatementRule.Divide, "INTO", ctx.Edition.Edition.Cite("§1985:VI.6.11.2 Format 4", "§2023:14.9.12.2 Format 4", y2002: "§2002:14.8.11.1 Format 4", y2014: "§2014:14.9.11.1 Format 4"), into), a);
            else if (by is not null) (dividend, divisor) = (a, GivingSendingOperand(order, "DIVIDE", ArithmeticStatementRule.Divide, "BY", ctx.Edition.Edition.Cite("§1985:VI.6.11.2 Format 5", "§2023:14.9.12.2 Format 5", y2002: "§2002:14.8.11.1 Format 5", y2014: "§2014:14.9.11.1 Format 5"), by));
            else return DivideShape();
            var quotients = host.Resultant.Receivers(g.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR2", "§2002:14.8.11.2 SR2", "§2014:14.9.11.2 SR2"));
            if (g.receivingArithmeticOperand().Length != 1)
            {
                // §2023:14.9.12.2 Formats 4–5 print exactly ONE identifier-3. It is a GENERAL FORMAT fact and
                // there is no syntax rule to pair with it — §2023:14.9.12.3 has four.
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
                    $"DIVIDE REMAINDER with {g.receivingArithmeticOperand().Length} GIVING receivers: Formats 4–5 print exactly one quotient receiver "
                    + "(" + ctx.Edition.Edition.CiteRule("§1985:VI.6.11.2", "§2023:14.9.12.2", y2002: "§2002:14.8.11.1", y2014: "§2014:14.9.11.1") + ")");
            }
            // identifier-4 rides the ONE receiving chokepoint like every other resultant —
            // a direct Refs.Resolve bypass would skip the CONSTANT RECORD / CAPACITY-register / constant-name
            // screens, and §2023:14.9.12.3 SR2 fixes its category (numeric or numeric-edited). It is identified when the remainder
            // is stored (§1985:VI.6.11.4 GR4), like every arithmetic receiver.
            if (host.Receiving.ResolveReceivingAtStore(rem.receivingIdentifier()) is not { } r0
                || host.Resultant.ScreenResultant(r0, rem.receivingIdentifier(), editedOk: true, new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR2", "§2002:14.8.11.2 SR2", "§2014:14.9.11.2 SR2")) is not { } r)
                return new BoundUnsupported($"DIVIDE REMAINDER receiver '{WrittenSource.Of(rem.receivingIdentifier())}'");
            if (quotients.Count != 1) return BoundRejected.Reported(ctx.Edition);   // the one receiver was refused at its own operand
            ctx.Validation.CheckComposite("DIVIDE", [dividend, divisor], quotients, CompositeMembers.ReceivingItems85);
            ctx.Data.Procedure.ClaimInterleavedReceiver(r);   // the quotient was claimed with the other Receivers (ArithmeticReceiverBinder.ReceiverOf)
            return new BoundDivideRemainder(order.Of(dividend), order.Of(divisor), DivisorFirst: into is not null, quotients[0], r, sizeErr);
        }

        if (into is not null)
        {
            if (div.arithmeticGivingPhrase() is { } giving)
            {
                var dividendX = GivingSendingOperand(order, "DIVIDE", ArithmeticStatementRule.Divide, "INTO", ctx.Edition.Edition.Cite("§1985:VI.6.11.2 Format 2", "§2023:14.9.12.2 Format 2", y2002: "§2002:14.8.11.1 Format 2", y2014: "§2014:14.9.11.1 Format 2"), into);
                var recv = host.Resultant.Receivers(giving.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR2", "§2002:14.8.11.2 SR2", "§2014:14.9.11.2 SR2"));
                ctx.Validation.CheckComposite("DIVIDE", [dividendX, a], recv, CompositeMembers.ReceivingItems85);
                return new BoundDivideGiving(order.Of(dividendX), order.Of(a), DivisorFirst: true, recv, sizeErr);
            }
            if (!Format1Receivers("DIVIDE", ctx.Edition.Edition.Cite("§1985:VI.6.11.2 Format 1", "§2023:14.9.12.2 Format 1", y2002: "§2002:14.8.11.1 Format 1", y2014: "§2014:14.9.11.1 Format 1"), into))
                return BoundRejected.Reported(ctx.Edition);   // a receiver-less BoundDivideInto crashed the emitter (targets.Max on empty)
            var intoRecv = host.Resultant.Receivers(into, editedOk: false, new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR1", "§2002:14.8.11.2 SR1", "§2014:14.9.11.2 SR1"));
            ctx.Validation.CheckComposite("DIVIDE", [a], intoRecv, CompositeMembers.ReceivingItems85);
            return new BoundDivideInto(a, intoRecv, sizeErr);   // target ← target ÷ a
        }
        if (by is not null && div.arithmeticGivingPhrase() is { } gv)
        {
            var divisorX = GivingSendingOperand(order, "DIVIDE", ArithmeticStatementRule.Divide, "BY", ctx.Edition.Edition.Cite("§1985:VI.6.11.2 Format 3", "§2023:14.9.12.2 Format 3", y2002: "§2002:14.8.11.1 Format 3", y2014: "§2014:14.9.11.1 Format 3"), by);
            var recv = host.Resultant.Receivers(gv.receivingArithmeticOperand(), editedOk: true, new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR2", "§2002:14.8.11.2 SR2", "§2014:14.9.11.2 SR2"));
            ctx.Validation.CheckComposite("DIVIDE", [a, divisorX], recv, CompositeMembers.ReceivingItems85);
            return new BoundDivideGiving(order.Of(a), order.Of(divisorX), DivisorFirst: false, recv, sizeErr);
        }
        if (by is not null)
        {
            // §2023:14.9.12.2: every BY format (3–5) prints GIVING — `DIVIDE A BY B.` exists in no format.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ArithmeticFormatOperand,
                "DIVIDE BY without GIVING: every BY format of DIVIDE prints the GIVING phrase "
                + "(" + ctx.Edition.Edition.CiteRule("§1985:VI.6.11.2 Formats 3–5", "§2023:14.9.12.2 Formats 3–5", y2002: "§2002:14.8.11.1 Formats 3–5", y2014: "§2014:14.9.11.1 Formats 3–5") + ")");
        }
        return DivideShape();
    }

    /// <summary>The ONE refusal for a DIVIDE the grammar parsed but no DIVIDE format prints —
    /// every one of the union parse's defensive arms, so they cannot drift apart.</summary>
    private BoundRejected DivideShape() => BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "DIVIDE: every DIVIDE format prints "
        + "identifier-1 or literal-1 followed by an INTO or a BY phrase (" + ctx.Edition.Edition.CiteRule("§1985:VI.6.11.2", "§2023:14.9.12.2", y2002: "§2002:14.8.11.1", y2014: "§2014:14.9.11.1") + ")");

    /// <summary>The GIVING half of §2023:14.9.2.2 / §2023:14.9.44.2 / §2023:14.9.26.2 / §2023:14.9.12.2's ONE operand discipline:
    /// in every GIVING format — ADD, SUBTRACT and MULTIPLY Format 2, DIVIDE Formats 2–5 — the
    /// TO / FROM / BY / INTO phrase prints ONE sending `{identifier | literal}` with no ROUNDED; the repetition and the
    /// rounding belong to Format 1's receiver role and to the GIVING receivers. The grammar parses every shape at
    /// every one of these positions (<c>arithmeticPhraseOperand+</c>), so each violation is named here, for all four
    /// verbs, and never a parse error at one verb and a refusal at another. Returns the bound sending operand (the
    /// first; a statement with a violation is already refused).</summary>
    private BoundExpr GivingSendingOperand(OperandOrder.Sequence order, string verb, ArithmeticStatementRule rule, string phrase, string format,
                                          Core.ArithmeticPhraseOperandContext[] operands)
    {
        using var atSecond = ctx.Edition.At(operands.Length > 1 ? operands[1] : operands[0]);
        if (operands.Length > 1)
            ctx.Edition.Error(DiagnosticCatalog.ArithmeticFormatOperand,
                $"{verb} with GIVING writes {operands.Length} {phrase} operands "
                + $"({string.Join(", ", operands.Select(o => $"'{WrittenSource.Of(Written(o))}'"))}): the GIVING form "
                + $"prints ONE sending operand, an identifier or a literal, after {phrase} ({EditionInfo.Designated(format)})");
        foreach (var operand in operands)
            if (operand.roundedPhrase() is not null)
                ctx.Edition.Error(DiagnosticCatalog.ArithmeticFormatOperand,
                    $"{verb} with GIVING writes ROUNDED after the {phrase} operand '{WrittenSource.Of(Written(operand))}': "
                    + $"that operand is sending, and only the GIVING receivers take a rounded-phrase ({EditionInfo.Designated(format)})");
        // The WRAPPER is bound, so the operand walk's function-call arm fires: passing a raw FunctionCallContext
        // drops the function (the walk descends into the ARGUMENT; `ADD 1 TO
        // FUNCTION SQRT(9) GIVING X` would compute 1 + 9).
        return order.Expr(() => host.Expr.BindArithmeticStatementOperand(operands[0], rule));
    }

    /// <summary>The operand an <c>arithmeticPhraseOperand</c> writes, without its ROUNDED phrase.</summary>
    private static Antlr4.Runtime.ParserRuleContext Written(Core.ArithmeticPhraseOperandContext operand) =>
        (Antlr4.Runtime.ParserRuleContext)operand.GetChild(0);

    /// <summary>The Format-1 half of the same discipline: without GIVING, the TO/FROM/BY/INTO operands are
    /// RECEIVERS — Format 1 prints <c>{identifier-2 [rounded-phrase]}</c> only — so a literal, a
    /// function-identifier (§2023:8.4.3.2.3 SR1) or an inline method invocation (§2023:8.4.3.4.3 SR1) there is illegal.
    /// ALL FOUR VERBS ask the ONE <see cref="ArithmeticOperandRole"/> classification: the
    /// hand-enumerated per-verb lists this replaced missed the inline-invocation arm, which dropped the operand
    /// silently (ADD / SUBTRACT / MULTIPLY) or crashed the emitter on an empty receiver list (DIVIDE). Reports
    /// every offending operand, so a MULTIPLY with two bad BY operands names both. False = rejected.</summary>
    private bool Format1Receivers(string verb, string cite, Core.ArithmeticPhraseOperandContext[] operands)
    {
        bool ok = true;
        foreach (var operand in operands)
            if (ArithmeticOperandRole.FirstNonReceiver(operand) is { } bad)
            {
                ctx.Edition.Error(DiagnosticCatalog.ArithmeticFormatOperand,
                    $"{verb} without GIVING: Format 1 prints receiving identifiers only ({EditionInfo.Designated(cite)}), and "
                    + $"'{WrittenSource.Of(bad)}' is {ArithmeticOperandRole.Describe(ctx.Edition.Edition, bad)} — a sending operand belongs to "
                    + "the GIVING form");
                ok = false;
            }
        return ok;
    }

    public BoundStatement BindCompute(Core.ComputeStatementContext compute)
    {
        // COMPUTE Format 2 — boolean-compute (ISO §2023:14.9.8). The .g4 alternative is predicate-free; the
        // 2002 introduction gate lives in VersionConformancePass.VisitComputeStatement (GateBooleanOperators).
        if (compute.booleanExpression() is { } boolExpr) return BindComputeBoolean(compute, boolExpr);
        if (compute.arithmeticExpression() is not { } expr)
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape, "COMPUTE with no expression after '=': both COMPUTE formats print an "
                + "arithmetic or a boolean expression (ISO §2023:14.9.8.2)");
        // F1 → F2 re-route: `COMPUTE bool-item = bool-item` parses as Format 1 (a sole-identifier RHS predicts
        // the arithmetic alt), so a boolean receiver or a sole boolean-category RHS re-routes to the boolean
        // bind (the "ANTLR alternative-order reality" precedent). A boolean RHS/receiver never reaches the
        // numeric channel.
        // OperandPic, BOTH probes, over EVERY receiver: a GROUP-USAGE BIT receiver has Pic
        // null but IS an elementary boolean for these rules (§2023:13.18.29.4 GR1b — OperandPic carries the as-if
        // PICTURE 1(m)), and probing only computeStore(0) let `COMPUTE N B = 1` miss the boolean receiver
        // (the reroute then judged it a pure Format 1).
        bool receiverBoolean = compute.computeStore()
            .Any(s => s.receivingIdentifier().dataReference() is { } r
                && ctx.Refs.Probe(r) is { Item.OperandPic.Category: PicCategory.Boolean });
        // The sole right-hand operand is classified and bound by the ONE reader the boolean expression's own leaf
        // uses (BooleanExpressionBinder.IsSoleBooleanOperand / BindSoleBooleanOperand: a category-boolean data reference, a
        // boolean constant-name or a boolean function-identifier, each through enclosing parentheses, §2023:8.8.2).
        // So `COMPUTE B8 = FUNCTION
        // BOOLEAN-OF-INTEGER(5, 8)`, `COMPUTE B8 = (C8)` and `COMPUTE B8 = BOOLEAN-CONSTANT` are all re-routed.
        bool rhsBoolean = host.Cond.Boolean.IsSoleBooleanOperand(expr);
        // ⛔ ONLY WHERE FORMAT 2 IS PRINTED: below COBOL-2002 there is no boolean COMPUTE to re-route to,
        // and a boolean receiver or operand (boolean data, a boolean function, each refused where written as a 2002
        // construct) stays in the one format the edition prints, whose own rules refuse it (§1985:VI.6.2.1 p2's numeric
        // operand, §1985:VI.6.8.3 SR1's numeric receiver), never a §2023:14.9.8 Format 2 rule.
        if ((receiverBoolean || rhsBoolean) && ComputeFormats.PrintsBooleanFormat(ctx.Edition.Edition))
        {
            // Not a sole identifier (`COMPUTE B = N + 1`): the refusal carries the DIAGNOSTIC as well as the error NODE,
            // so the statement cannot compile clean and throw at run time.
            var rerouted = host.Cond.Boolean.BindSoleBooleanOperand(expr) ?? RefuseNonBooleanComputeOperand(expr);
            return BuildComputeBoolean(compute, rerouted);
        }
        var rhs = host.Expr.BindExpr(expr);
        return new BoundCompute(rhs, host.Resultant.Receivers(compute.computeStore()), host.Statements.BindSizeError(compute.conditionalPhrases()));
    }

    /// <summary>The COMPUTE statement's clause, whose format 2 is the boolean one, as the edition in force numbers it.</summary>
    private string BooleanComputeClause =>
        ctx.Edition.Edition.CiteFrom2002("§2002:14.8.7", "§2023:14.9.8", y2014: "§2014:14.9.7");

    /// <summary>The refusal of a boolean COMPUTE whose right-hand operand is no boolean expression (ISO §2023:14.9.8
    /// Format 2 / §2023:8.8.2): the diagnostic AND the error node, so the statement never compiles clean.</summary>
    private BoundBoolExpr RefuseNonBooleanComputeOperand(Core.ArithmeticExpressionContext expr)
    {
        using var atExpression = ctx.Edition.At(expr);
        ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"a boolean COMPUTE receiver takes a boolean expression, "
            + $"not '{WrittenSource.Of(expr)}' (ISO {BooleanComputeClause} Format 2 / "
            + ctx.Edition.Edition.CiteFrom2002("§2002:8.8.2", "§2023:8.8.2", y2014: "§2014:8.8.2") + ")");
        return BoundFailure.Refused<BoundBoolError>(ctx.Edition, $"COMPUTE boolean receiver takes a boolean expression, not '{WrittenSource.Of(expr)}' "
            + $"({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.7 Format 2", "§2023:14.9.8 Format 2", y2014: "§2014:14.9.7 Format 2")})");
    }

    private BoundStatement BindComputeBoolean(Core.ComputeStatementContext compute, Core.BooleanExpressionContext boolExpr)
    {
        // ⛔ F2 → F1 RE-ROUTE, THE MIRROR OF THE ONE ABOVE.
        // `COMPUTE <numeric> = ZERO` parses as Format 2 and must not be rejected as "a boolean COMPUTE expression shall not consist solely of an ALL
        // literal" — it is a statement §2023:8.8.1.1 makes legal arithmetic ("An arithmetic expression may be … the
        // figurative constant ZERO"), with a diagnostic naming a construct the source does not contain.
        // WHY IT LANDS HERE: a bare `ZERO` is not adjacent to an operator or paren, so ZeroTokenRewriter leaves
        // it figurative and F1's `arithmeticExpression` cannot match it — the parser takes F2, whose
        // `valueOperand` leaf admits the figurative. `BindBoolExpr` then normalises it to `BoundBoolAll("0")`
        // (§2023:8.3.3.6.4 GR4's boolean reading), indistinguishable from `ALL B"0"` by the time SR3 runs.
        // ⚠ THE TEST IS ON THE PARSE TREE, NOT THE BOUND NODE, precisely because that normalisation is lossy:
        // `ComputeFormats.SoleFormat1Literal` asks whether the SOURCE wrote a sole figurative ZERO, so `ALL B"0"`
        // keeps its Format-2 verdict. It is the ONE reading: §2023:14.5.3.3's phrase association asks it too, so the SIZE
        // ERROR pair a Format-1 reading admits is associated with this COMPUTE at parse. The operand is then read by the ONE
        // arithmetic-operand reading (ComputeZeroOperand), so `ALL ZERO`
        // meets §2023:8.3.3.6.3 SR1a)'s edition gate exactly as `ADD ALL ZERO TO X` does ("the only figurative constant
        // permitted is ZERO (ZEROS, ZEROES) without the ALL phrase": COBOL0902 from 2002);
        // a re-route to a bare zero would compile `COMPUTE X = ALL ZERO` clean at 2023.
        // ⚠ AND IT IS GATED ON A NON-BOOLEAN RECEIVER: with a boolean receiver GR4's boolean reading is the right
        // one and Format 2 genuinely applies, so that path is untouched.
        // ⚙ MEASURED SCOPE: every OTHER arithmetic position already accepts a bare ZERO — ADD/SUBTRACT/MULTIPLY,
        // the GIVING forms, IF and MOVE all have their own operand rules that admit the figurative. COMPUTE is
        // the one verb whose RHS is a bare `arithmeticExpression`, which is why this is a targeted re-route and
        // not the grammar re-architecture the queue entry proposed.
        if (ComputeFormats.SoleFormat1Literal(boolExpr, ctx.Edition.Edition) is { } sole
            // OperandPic: a GROUP-USAGE BIT receiver is boolean (§2023:13.18.29.4 GR1b) — raw Pic
            // reads it as non-boolean and would misroute `COMPUTE <bit-group> = ZERO` to the arithmetic channel.
            // ⛔ ONLY WHERE FORMAT 2 IS PRINTED: below COBOL-2002 a boolean receiver selects no
            // boolean format (there is none), so the sole literal is a Format 1 operand whatever the receiver, and the
            // receiver draws its own 1985 refusal (§1985:VI.6.8.3 SR1). Asking the receiver there would leave `COMPUTE <PIC 1> = "5"`
            // with no format at all.
            && (!ComputeFormats.PrintsBooleanFormat(ctx.Edition.Edition)
                || (compute.computeStore().Length > 0
                && (compute.computeStore(0).receivingIdentifier().dataReference() is not { } r0
                    || ctx.Refs.Probe(r0) is not { Item.OperandPic.Category: PicCategory.Boolean }))))
        {
            // §2023:8.3.3.6.4 GR4 — "the numeric value '0' … depending on context"; a numeric receiver IS that context.
            // ⛔ BELOW COBOL-2002 THERE IS NO FORMAT 2: SoleFormat1Literal then also returns a sole
            // nonnumeric literal (`COMPUTE A = "5"`, `= SPACE`, `= ALL "1"`), whose program breaks §1985:VI.6.2.1's operand
            // rule, not a boolean one; the operand takes the numeric reading every arithmetic operand takes and is refused
            // as a non-numeric arithmetic operand citing 1985.
            return new BoundCompute(host.Expr.ComputeSoleLiteralOperand(sole), host.Resultant.Receivers(compute.computeStore()),
                host.Statements.BindSizeError(compute.conditionalPhrases()));
        }

        // The COBOL-2002 boolean-operator introduction gate on COMPUTE Format 2 (BooleanOperators2002) fires on
        // RECOGNITION in the VersionConformancePass parse-arm (VisitComputeStatement, BooleanOperatorGate.Check on the F2
        // booleanExpression); Step 14h.4b.
        // ⛔ BELOW COBOL-2002 THERE IS NO FORMAT 2 TO BIND. SoleFormat1Literal takes every sole nonnumeric
        // literal whatever the receiver; what is left is either a sole arithmetic expression in parentheses (a Format 1
        // right side the parse put in the boolean alternative: bound as Format 1, its operands and receivers asked the
        // 1985 rules) or a right side that writes a boolean operator, a construct the edition lacks. For that one the
        // version pass's COBOL0900 is the whole answer, read here through the gate's quiet twin and never reported twice:
        // no §2023:14.9.8 rule (a non-boolean operand, the size-error phrase, ROUNDED, the receiver) is asked of a format
        // 1985 does not print. ComputeFormats.SoleValueOperand makes the three cases exhaustive by the grammar.
        if (!ComputeFormats.PrintsBooleanFormat(ctx.Edition.Edition))
        {
            if (ComputeFormats.SoleValueOperand(boolExpr)?.arithmeticExpression() is { } arithmetic)
                return new BoundCompute(host.Expr.BindExpr(arithmetic), host.Resultant.Receivers(compute.computeStore()),
                    host.Statements.BindSizeError(compute.conditionalPhrases()));
            return BooleanOperatorGate.Refuses(ctx.Edition.Edition, boolExpr)
                ? new BoundNop()
                : throw new InvalidOperationException($"COMPUTE right side '{WrittenSource.Of(boolExpr)}' below COBOL-2002 is "
                    + "neither a sole value operand nor a boolean operator the edition refuses: the grammar's booleanFactor "
                    + "has an alternative ComputeFormats.SoleValueOperand does not know (kb/Work PB6868)");
        }
        var rhs = host.Cond.Boolean.BindBoolExpr(boolExpr);
        // SR3 (§2023:14.9.8 :26575): the expression shall not consist solely of THE FIGURATIVE CONSTANT ALL
        // LITERAL — Format 6, the only construction that sets BoundBoolAll.IsAllLiteral. Figurative ZERO —
        // bare or `ALL ZERO`, whose ALL is Format 1's OPTIONAL word (§2023:8.3.3.6.2) — is a DISJOINT §2023:8.8.2
        // operand alternative and legal here, as is a B-NOT fold (the expression is then not "solely" the
        // literal). A bound-node test would conflate all three with the ALL literal and reject them
        // (§2023:8.3.3.6.3 SR2 excludes figuratives from Format 6's literal-1).
        if (rhs is BoundBoolAll { IsAllLiteral: true })
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "a boolean COMPUTE expression shall not consist solely of an ALL "
                + "literal (ISO "
                + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.7.2 SR3", "§2023:14.9.8.3 SR3", y2014: "§2014:14.9.7.2 SR3")
                + ", Format 2)");
        return BuildComputeBoolean(compute, rhs);
    }

    /// <summary>Shared tail for both the direct Format-2 bind and the F1→F2 re-route: receiver conformance
    /// (SR2 — elementary boolean), the ROUNDED / SIZE-ERROR prohibition (F2 has neither), the GR3 store width. The
    /// SIZE ERROR arm is reached only by a right side BOTH formats print — a sole identifier, or a sole figurative
    /// ZERO (<see cref="ComputeFormats"/>) — that a boolean receiver makes Format 2: §2023:14.5.3.3 associates the phrase
    /// with such a COMPUTE, since it may be Format 1. A right side only Format 2 prints never owns the phrase
    /// (ConditionalPhraseAssociation's BooleanCompute selector; COBOL2269 at the phrase, kb/Work PB3830).</summary>
    private BoundStatement BuildComputeBoolean(Core.ComputeStatementContext compute, BoundBoolExpr rhs)
    {
        if (ConditionalPhrases.HasFamily(compute.conditionalPhrases(), ConditionalPhraseFamily.SizeError))
            ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "ON SIZE ERROR may not be specified on a boolean COMPUTE "
                + $"(ISO {BooleanComputeClause} Format 2 — no size-error phrase)");
        var targets = new List<Place>();
        foreach (var store in compute.computeStore())
        {
            if (store.roundedPhrase() is not null)
                ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, "ROUNDED may not be specified on a boolean COMPUTE "
                    + $"(ISO {BooleanComputeClause} Format 2)");
            // The Format-2 boolean receivers ride the ONE receiving chokepoint (a direct
            // Refs.Resolve bypass would skip the CONSTANT RECORD / CAPACITY / constant-name screens); the
            // ARITHMETIC category screen deliberately does not apply — §2023:14.9.8.3 SR2's boolean-receiver rule
            // is BuildComputeBoolean's own.
            // Null is REPORTED by the chokepoint (an undefined name, a non-receivable identifier form, a constant): a
            // second "is unresolvable" here contradicted the rule it had just named.
            // Each is identified as it is stored (§2023:14.7.7 GR4b, a rule of every arithmetic statement, the boolean COMPUTE among them).
            using var atReceiver = ctx.Edition.At(store);
            if (host.Receiving.ResolveReceivingAtStore(store.receivingIdentifier()) is not { } p) continue;
            // OperandPic — THE ONE category reader (D20): a GROUP-USAGE BIT receiver IS
            // an elementary boolean for SR2 (§2023:13.18.29.4 GR1b's as-if PICTURE 1(m)); raw Pic would reject it
            // while the SENDING side of the same statement accepts it.
            // A reference-modified BIT-GROUP receiver is a BitImagePlace over the unpacked boolean string
            // (§2023:8.4.3.3.4 GR5a); its units agree with the boolean channel, so it is an ordinary
            // boolean receiver and needs no exclusion.
            var cat = p is RefModPlace rm ? rm.Category : p.Item.OperandPic?.Category;
            if (cat is not PicCategory.Boolean)
                ctx.Edition.Error(DiagnosticCatalog.BooleanExpressionRule, $"the receiver '{WrittenSource.Of(store.receivingIdentifier())}' of a boolean "
                    + "COMPUTE shall be an elementary boolean item (ISO "
                    + ctx.Edition.Edition.CiteFrom2002("§2002:14.8.7.2 SR2", "§2023:14.9.8.3 SR2", y2014: "§2014:14.9.7.2 SR2")
                    + ", Format 2)");
            targets.Add(p);
        }
        ctx.Data.Procedure.ClaimInterleavedReceiver(targets);
        return new BoundComputeBoolean(rhs, targets);
    }
}
