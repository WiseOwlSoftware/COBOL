// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE ROLE CLASSIFICATION OF THE ARITHMETIC VERBS' MIXED OPERAND RULES.
/// <para>
/// ISO §2023:14.9.2.2 / §2023:14.9.44.2 / §2023:14.9.26.2 / §2023:14.9.12.2 print the TO / FROM / BY / INTO operand TWICE: Format 1
/// writes <c>{identifier-2 [rounded-phrase]}</c> — the RECEIVER, "stored as the new value of the data item
/// referenced by identifier-2" (§2023:14.9.26.4 GR1) — and Format 2 writes ONE <c>{identifier-2 | literal-2}</c> in
/// a SENDING role. The grammar parses the union in ONE rule: <c>arithmeticPhraseOperand</c>,
/// the TO / FROM / BY / INTO operand of all four verbs. It carries the receiver alternative beside the sending-only
/// ones: a literal, the function-identifier (§2023:8.4.3.1.2 Format 1)
/// and the inline method invocation (§2023:8.4.3.1.2 Format 4). The binder narrows it back per format.
/// </para>
/// <para>
/// ⛔ WHY THE RECEIVER IS DEFINED POSITIVELY. Per-verb screens that enumerate the NON-receivers by hand —
/// <c>literal() || functionCall()</c> — miss <c>inlineMethodInvocation</c> when it joins the rules: an inline
/// invocation written as a Format-1 receiver would be silently DROPPED
/// by ADD / SUBTRACT / MULTIPLY (the statement bound with no receiver for it) and would crash DIVIDE's emitter on an
/// empty receiver list. That is the two-arm shape exactly: the function-identifier arm is screened, its Format-4
/// twin would not be. Here a receiver is what the grammar's RECEIVING rules produce and nothing else, so every sending
/// alternative a mixed rule ever gains is a non-receiver without an edit — §2023:8.4.3.2.3 SR1 ("A function-identifier
/// shall not be specified as a receiving operand") and §2023:8.4.3.4.3 SR1 ("Inline method invocation shall not be
/// specified as a receiving operand") hold by construction. <c>ArithmeticOperandRoleDriftTests</c> pins
/// <see cref="MixedRules"/> and <see cref="ReceiverRules"/> against the <c>.g4</c>, so a new mixed rule or a new
/// receiving rule fails at build time rather than as a dropped receiver.
/// </para>
/// </summary>
internal static class ArithmeticOperandRole
{
    /// <summary>The grammar rules that carry BOTH roles — every rule offering a receiving rule beside a sending
    /// identifier format. Each verb binder hands its nodes to <see cref="FirstNonReceiver"/> in Format 1.</summary>
    internal static readonly IReadOnlyList<Type> MixedRules =
    [
        typeof(Core.ArithmeticPhraseOperandContext),
    ];

    /// <summary>The rules whose node denotes the receiver role inside a mixed rule (<see cref="IsReceiver"/>'s
    /// arm).</summary>
    internal static readonly IReadOnlyList<Type> ReceiverRules =
    [
        typeof(Core.ReceivingIdentifierContext),
    ];

    /// <summary>Is <paramref name="operand"/> — one rule child of a mixed-rule node — a RECEIVER: a data
    /// reference the parser placed through a receiving rule? Everything else (a literal, a function-identifier,
    /// an inline method invocation, any sending alternative added later) is not.</summary>
    internal static bool IsReceiver(ParserRuleContext operand) => operand switch
    {
        Core.ReceivingIdentifierContext => true,
        _ => false,
    };

    /// <summary>The first operand under <paramref name="mixed"/> that is NOT a receiver, or null when every
    /// operand is one. The ROUNDED phrase qualifies the operand before it and is not an operand.</summary>
    internal static ParserRuleContext? FirstNonReceiver(ParserRuleContext mixed)
    {
        if (mixed.children is null) return null;
        foreach (var child in mixed.children)
            if (child is ParserRuleContext operand and not Core.RoundedPhraseContext && !IsReceiver(operand))
                return operand;
        return null;
    }

    /// <summary>What a non-receiving operand IS, naming the rule that bars it from the receiving role — the
    /// DESCRIPTION half only; <see cref="IsReceiver"/> has already decided.</summary>
    internal static string Describe(EditionInfo edition, ParserRuleContext operand) => operand switch
    {
        Core.FunctionCallContext => $"a function-identifier ({edition.CiteRuleFrom2002("§2002:8.4.2.2.2 SR1", "§2023:8.4.3.2.3 SR1", y2014: "§2014:8.4.2.2.2 SR1")}: \"A function-identifier shall "
            + "not be specified as a receiving operand.\")",
        Core.InlineMethodInvocationContext => $"an inline method invocation ({edition.CiteRuleFrom2002("§2002:8.4.2.4.2 SR1", "§2023:8.4.3.4.3 SR1", y2014: "§2014:8.4.2.4.2 SR1")}: \"Inline method "
            + "invocation shall not be specified as a receiving operand.\")",
        Core.LiteralContext => "a literal",
        _ => "not a receiving identifier",
    };
}
