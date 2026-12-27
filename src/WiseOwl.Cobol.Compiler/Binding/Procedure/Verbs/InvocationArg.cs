// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// <b>One invocation argument, DECOUPLED from the syntax that wrote it.</b> ISO §2023:14.9.23.2's USING phrase
/// and §2023:8.4.3.4.2's parenthesised list are two spellings of one operand: §2023:8.4.3.4.4 GR1 makes the inline
/// form's arguments "the operands specified within parentheses" of the equivalent
/// <c>INVOKE … USING arguments</c>, so both must reach the same §2023:14.8 conformance rule with the same
/// effective passing mode. This record is what lets <c>InvocationArgumentBinder</c> be one body with two thin
/// front-ends instead of two copies of §2023:14.8.2.3.2/§2023:14.8.2.3.3.
/// </summary>
/// <param name="ByValueWritten">The BY VALUE phrase was written (INVOKE only, §2023:14.9.23.2).</param>
/// <param name="ByReferenceWritten">The BY REFERENCE phrase was written (INVOKE only).</param>
/// <param name="ByContentWritten">The BY CONTENT phrase was written (INVOKE only).</param>
/// <param name="Omitted">The OMITTED operand (§2023:8.4.3.4.2's brace; §2023:14.9.23.2's BY REFERENCE branch).</param>
/// <param name="Expression">The operand is an expression rather than an identifier or a literal, it has no
/// storage, so §2023:14.9.23.3 SR9 cannot make it BY REFERENCE. True only for the inline form's bare arguments,
/// where no passing phrase exists to say so; an INVOKE spells the mode itself.</param>
/// <param name="Bool">The operand written as a boolean expression, else null.</param>
/// <param name="Arith">The operand written as an arithmetic expression, else null.</param>
/// <param name="Literal">The operand written as a literal, else null.</param>
/// <param name="Ref">The operand written as a data reference, else null.</param>
/// <param name="Address">The operand is an address-identifier (§2023:8.4.3.1.2 identifier Format 9), §2023:14.9.23.3 SR9
/// names it for identifier-3 and SR19 makes it a sending operand.</param>
/// <param name="Self">The operand is the predefined object reference SELF (§2023:8.4.3.8), identifier-5
/// of the INVOKE statement, identifier-2 of the inline form, never a receiving operand.</param>
internal readonly record struct InvocationArg(
    bool ByValueWritten,
    bool ByReferenceWritten,
    bool ByContentWritten,
    bool Omitted,
    bool Expression,
    Core.BooleanExpressionContext? Bool,
    Core.ArithmeticExpressionContext? Arith,
    Core.LiteralContext? Literal,
    Core.DataReferenceContext? Ref,
    Core.AddressIdentifierContext? Address = null,
    bool Self = false)
{
    /// <summary>The operand after §2023:14.9.23.4 GR4's reduction, which every reader of the argument asks (the typed and the universal
    /// binder, the storage-claim scan).</summary>
    public ActivationArguments.ArgumentOperand Reduced => ActivationArguments.Reduce(Literal, Ref, Bool, Arith);

    /// <summary>Where the operand is written: a rule about the argument stands there (<see cref="WrittenPositions"/>). Null for OMITTED.</summary>
    public Antlr4.Runtime.ParserRuleContext? Written => (Antlr4.Runtime.ParserRuleContext?)Ref ?? (Antlr4.Runtime.ParserRuleContext?)Literal
        ?? (Antlr4.Runtime.ParserRuleContext?)Address ?? (Antlr4.Runtime.ParserRuleContext?)Arith ?? Bool;

    /// <summary>The INVOKE statement's <c>invokeArgument</c> reading (§2023:14.9.23.2). A keyword-less expression
    /// has no BY phrase to say it is BY CONTENT, so (like the inline form's bare argument)
    /// it is marked <c>Expression</c>: §2023:14.9.23.3 SR9 cannot make it BY REFERENCE and §2023:14.9.23.4 GR6a 2 implies
    /// BY CONTENT. Written with a phrase, the phrase says so and <c>Expression</c> stays false.
    /// <para>Each argument is read alone: an INVOKE by phrase is not transitive.
    /// The printed §2023:14.9.23.2 figure puts the ellipsis outside the BY REFERENCE / BY CONTENT / BY VALUE brace with no
    /// inner one, so each repetition is <c>[BY phrase] operand</c>, and an argument written without a phrase takes its
    /// mode from its formal (§2023:14.9.23.3 SR14, §2023:14.9.23.4 GR6): in <c>USING BY CONTENT G N</c>, N goes BY
    /// REFERENCE to a BY REFERENCE formal. CALL's carry-over, §2023:14.9.4.4 GR5, is a Format 1 rule with no INVOKE twin
    /// (CallArgumentModes.CarriedAfter), so never thread a carried mode through this reader.</para></summary>
    public static InvocationArg OfInvokeArgument(Core.InvokeArgumentContext a)
    {
        var byValue = a.callByValue();
        var byReference = a.callByReference();
        var byContent = a.callByContent();
        bool keywordLess = byValue is null && byReference is null && byContent is null;
        // The alternatives are exclusive, so each shape is read from whichever phrase holds it.
        var operand = a.expressionArgument() ?? byContent?.expressionArgument();
        var arith = byValue?.arithmeticExpression() ?? operand?.arithmeticExpression();
        var literal = byValue?.literal() ?? operand?.literal();
        var address = byValue?.addressIdentifier() ?? byReference?.addressIdentifier() ?? operand?.addressIdentifier();
        bool omitted = a.OMITTED() is not null || byReference?.OMITTED() is not null;
        // A keyword-less identifier arrives inside an expression node: the grammar has no
        // bare `dataReference` arm, so that `USING N + 1` is one expression, the sole-identifier reduction (ISO
        // §2023:14.9.4.4 GR8's INVOKE twin) happens here, once, for every consumer of the argument (the typed path and the
        // universal path alike), and it is what `Ref` has always meant.
        // A BY REFERENCE receivingIdentifier that is no data reference never gets here: OoBindInvoke refuses it first.
        var reference = byReference?.receivingIdentifier()?.dataReference() ?? (keywordLess ? SoleOperand.DataRef(arith) : null);
        // SELF is identifier-5 under BY CONTENT, BY VALUE or no phrase, and it arrives as the sole
        // primary of the expression arm (the identifier tier): recovered here, once, like `Ref`.
        bool self = IsSoleSelf(arith);
        return new(
            byValue is not null, byReference is not null, byContent is not null, Omitted: omitted,
            Expression: keywordLess && reference is null && literal is null && !omitted
                && address is null && !self,
            operand?.booleanExpression(), arith, literal, reference, address, self);
    }

    /// <summary>The argument is SELF and nothing else (§2023:8.4.3.8). SUPER is not: §2023:8.4.3.8.3 SR3 refuses it as an
    /// argument, and that refusal is the OO identifier door's (<c>OoIdentifierBinder.OoBindOoIdentifier</c>).</summary>
    private static bool IsSoleSelf(Core.ArithmeticExpressionContext? arith) =>
        SoleOperand.PredefinedObject(arith)?.SELF() is not null;

    /// <summary>The inline form's <c>argument</c> reading (§2023:8.4.3.4.2). No passing phrase exists in that
    /// general format, so the mode is §2023:14.9.23.4 GR6's default, exactly what a bare INVOKE argument takes, and the
    /// argument is read exactly as <see cref="OfInvokeArgument"/> reads a keyword-less one: the sole-identifier reduction
    /// sets <c>Ref</c> here, so every consumer of the argument (the deferred expansion path's resolution of each identifier
    /// argument among them) sees identifier-2 in one place. <c>Expression</c> is set only for what has
    /// no storage: neither an identifier, a literal, an address-identifier, SELF nor OMITTED.</summary>
    public static InvocationArg OfInlineArgument(Core.ArgumentContext a)
    {
        var operand = a.expressionArgument();   // the one operand brace INVOKE's BY CONTENT shares
        var arith = operand?.arithmeticExpression();
        var reference = SoleOperand.DataRef(arith);
        bool self = IsSoleSelf(arith);
        return new(
            ByValueWritten: false, ByReferenceWritten: false, ByContentWritten: false,
            Omitted: a.OMITTED() is not null,
            Expression: reference is null && operand?.literal() is null && a.OMITTED() is null
                && operand?.addressIdentifier() is null && !self,
            operand?.booleanExpression(), arith, operand?.literal(), reference,
            operand?.addressIdentifier(), self);
    }
}
