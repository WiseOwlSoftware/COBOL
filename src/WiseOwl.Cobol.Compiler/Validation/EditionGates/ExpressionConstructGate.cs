// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolExpressions.g4</c>: identifiers, function references, expressions and conditions.</summary>
internal sealed class ExpressionConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.SubscriptPartContext>(CheckSubscriptPart);
        map.On<CobolParserCore.FunctionCallContext>(CheckFunctionCall);
        map.On<CobolParserCore.AddressIdentifierContext>(CheckAddressIdentifier);
        map.On<CobolParserCore.XorOperatorContext>(CheckXorOperator);
        map.On<CobolParserCore.NegatedAbbreviatedRelationContext>(CheckNegatedAbbreviatedRelation);
        map.On<CobolParserCore.ObjectViewContext>(CheckObjectView);
        map.On<CobolParserCore.NonReceivableIdentifierContext>(CheckNonReceivableIdentifier);
        map.On<CobolParserCore.ExpressionArgumentContext>(CheckExpressionArgument);
        map.On<CobolParserCore.ComparisonExpressionContext>(CheckComparisonExpression);
        map.On<CobolParserCore.PrimaryConditionContext>(CheckPrimaryCondition);
        map.On<CobolParserCore.FunctionArgumentContext>(CheckFunctionArgument);
        map.On<CobolParserCore.ConcatenationExpressionContext>(CheckConcatenationExpression);
        map.On<CobolParserCore.ComparisonOperatorContext>(CheckComparisonOperator);
    }

    /// <summary>F.2 item 133: "An arithmetic expression may now be used as a subscript, not just the forms
    /// data-name + integer and data-name - integer." A COBOL-85 subscript is an integer, or a data-name or
    /// index-name optionally followed by + or - and an integer; any other expression is the 2002 form. Only a
    /// data reference's own subscripts are asked: a function's argument list is the same rule's node.
    /// <para>⛔ THE 1985 FORMS ARE ASKED WHOLE, not by shape alone: integer-1 is an integer that
    /// "may be signed and, if signed, it must be positive" (§1985:IV.4.3.8.2.3 SR6), and integer-2 and integer-3
    /// take §1985:III.2's default, "neither signed nor zero". So <c>ELEM (1.5)</c>, <c>ELEM (-1)</c> and
    /// <c>ELEM (I + 0)</c> are no 1985 subscript: each is an arithmetic expression, the 2002 form. SR5's other
    /// half, a data-name-2 that is "a numeric elementary item representing an integer", needs the item's
    /// description and is asked by the binder (<c>SubscriptBinder.ScreenCobol85SubscriptDataNames</c>); both ask <see cref="Cobol85OperandForms"/>.</para>
    /// <para>The binder has read each list by the declarations (<c>WrittenListReader.ReadByDeclarations</c>): in
    /// <c>FUNCTION MIN (A (- B))</c> with A no table the paren begins the second argument, legal at COBOL-85 (§1985:VI.6.2.3 SR4),
    /// and is no subscript list.</para></summary>
    private void CheckSubscriptPart(CobolParserCore.SubscriptPartContext ctx)
    {
        if (ctx.Parent is CobolParserCore.DataReferenceSuffixContext or CobolParserCore.QualificationContext
            && ctx.subscriptList() is { } list)
            foreach (var item in list.subscriptItem())
                if (!Cobol85OperandForms.IsSubscript(item))
                {
                    using var _ = Sink.At(item);
                    Check(Constructs.SubscriptArithmeticExpression2002, $"the arithmetic-expression subscript {WrittenSource.Of(item)}");
                }
    }

    /// <summary>An empty argument list after a function name: §1985:IV.4.3.8.3.2 writes the parentheses
    /// only around a braced <c>{ argument-1 } ...</c>, and §1985:IV.2.1.4 says "one of the options contained within the
    /// braces must be either explicitly specified or implicitly selected"; ISO/IEC 1989:2002 8.4.2.2.1 brackets the
    /// argument inside them (its 8.4.2.2.2 SR4 NOTE writes <c>FUNCTION RANDOM ()</c>). Recognition-based, so a function
    /// the bind refuses is gated too; the keyword-omitted forms need a REPOSITORY entry, itself a 2002 introduction.</summary>
    private void CheckFunctionCall(CobolParserCore.FunctionCallContext ctx)
    {
        if (ctx.FNARG_LPAREN() is { } open && ctx.functionArgList() is null)
        {
            using var _ = Sink.At(open.Symbol);
            Check(Constructs.FunctionEmptyArgumentList2002, "an empty function argument list '( )'");
        }
    }

    /// <summary>An ADDRESS-IDENTIFIER operand (ISO §2023:8.4.3.1.2 identifier Format 9 — the §2023:8.4.3.11 data arm or
    /// the §2023:8.4.3.13 program arm) — a COBOL-2002 introduction with the pointer classes. The
    /// <c>addressIdentifier</c> rule is the operand's GENERAL spelling; the SET Formats 7 and 9 name their
    /// senders' arms directly and carry their own statement gates, so this check fires exactly for the
    /// surfaces that take the identifier as an ordinary operand — today the CALL argument (§2023:14.9.4.3 SR3/SR4)
    /// — and for every future surface that spells it through the same rule.</summary>
    private void CheckAddressIdentifier(CobolParserCore.AddressIdentifierContext ctx)
    {
        if (ctx.functionAddressIdentifier() is null)   // that alternative's introduction is AddressIdentifierBinder.RefusedByEdition's
            Check(Constructs.AddressIdentifier2002, $"an address-identifier operand ({Edition.CiteRuleFrom2002("§2002:8.4.2.1.1 Format 9", "§2023:8.4.3.1.2 Format 9", y2014: "§2014:8.4.2.1.1 Format 9")})");
    }

    /// <summary>The logical XOR / EXCLUSIVE-OR operator (ISO §2023:8.8.4.9) — a COBOL-2023 introduction, recognized as
    /// the ONE <c>xorOperator</c> node every tier spells it through (the condition's leading and succeeding tiers
    /// and the EVALUATE partial-expression spine alike). The gate does not hang off <c>logicalXorExpression</c>
    /// alone: an XOR inside a partial expression (<c>WHEN &gt; 5 XOR &lt; 3</c>) would compile clean below 2023.
    /// The body is <see cref="LogicalOperatorGate"/>, shared with the directive stage.</summary>
    private void CheckXorOperator(CobolParserCore.XorOperatorContext ctx)
    {
        LogicalOperatorGate.Check(Edition, Sink, ctx);
    }

    /// <summary>The LOGICAL NOT of an abbreviated relation (<c>A &gt; B AND NOT &gt;= C</c>; §1985:VI.6.3.3 GRL2.2) — the
    /// grammar's one <c>negatedAbbreviatedRelation</c> node, which the superset grammar parses at every edition. Its two shapes have two
    /// edition histories, so the gate asks <see cref="NegatedAbbreviationForms.Of"/> which one it is.
    /// NOT before an IS-led simple relational operator (<c>NOT IS &gt; C</c>) stays legal in 2002, where
    /// §2002:8.8.4.2.4.3 GR2b makes it part of the operator, and leaves the format in 2014 (§2014:8.8.4.2.4.1). Every
    /// other shape is prohibited from 2002: NOT before 'greater than or equal to' and 'less than or equal to'
    /// (§2002:F.1 item 22) and NOT before IS NOT (§2002:8.8.4.2.4.2 SR3).</summary>
    private void CheckNegatedAbbreviatedRelation(CobolParserCore.NegatedAbbreviatedRelationContext ctx)
    {
        if (NegatedAbbreviationForms.Of(ctx) == NegatedAbbreviationForm.IsLedSimpleOperator)
            Check(Constructs.AbbreviatedNotIsSimpleOperatorRemoved2014, "NOT before an IS-led simple relational operator of an abbreviated relation");
        else
            Check(Constructs.AbbreviatedNotLogicalRemoved2002, "NOT before the relational operator of an abbreviated relation");
    }

    /// <summary>The object-view (ISO §2023:8.4.3.5, identifier Format 5 — <c>identifier-1 AS …</c>), gated
    /// on RECOGNITION like its Format-4 sibling above, and on the same quoted edge: §2002:8.4.2.5
    /// defines it on an operand "of class object" (§2002:8.4.2.5.2 SR1), COBOL-85's identifier and its three classes of
    /// data have no such form (§1985:IV.4.3.8.5, §1985:IV.4.3.3 p1), and §2002:F.2 item 82 states the change. The receiving superset parse (§2023:8.4.3.5.3 SR2, a <c>nonReceivableIdentifier</c> carrying
    /// the AS phrase) is the same construct written where it is refused, so it is gated alike and a COBOL-85 program
    /// is told the edition.</summary>
    private void CheckObjectView(CobolParserCore.ObjectViewContext ctx)
    {
        Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
    }

    /// <inheritdoc cref="CheckObjectView"/>
    private void CheckNonReceivableIdentifier(CobolParserCore.NonReceivableIdentifierContext ctx)
    {
        if (ctx.objectViewPhrase().Length != 0)
            Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
    }

    /// <summary>Site — the ONE activation-argument operand brace, <c>expressionArgument</c>: CALL's
    /// keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.4.2 Format 2), the INVOKE
    /// statement's keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.23.2), and the inline method
    /// invocation's (§2023:8.4.3.4.2, whose §2023:8.4.3.4.4 GR1 makes them INVOKE's arguments). The BooleanOperators2002 half is
    /// unreachable for the INVOKE forms (the constructs are themselves 2002) but live for CALL; the SHIFT half is live
    /// everywhere: <c>BY CONTENT B1 B-SHIFT-L 2</c> is a 2023 operator inside a 2002 statement.</summary>
    private void CheckExpressionArgument(CobolParserCore.ExpressionArgumentContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    private void CheckComparisonExpression(CobolParserCore.ComparisonExpressionContext ctx)
    {
        if (ctx.OMITTED() is not null)
            Check(Constructs.OmittedArguments2002, "the omitted-argument condition");
    }

    /// <summary>Site 1 — a boolean expression in a CONDITION (§2023:8.8.4.2.2 relation / §2023:8.8.4.3 simple
    /// condition). A B-op-free comparison uses the untouched shared comparison rule and never enters here.</summary>
    private void CheckPrimaryCondition(CobolParserCore.PrimaryConditionContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>An intrinsic-function ARGUMENT that is a boolean expression (§2023:8.4.3.2.3 SR8 —
    /// `INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B)`): the same boolean-operator introduction gates as every other
    /// boolean-expression site (the 2002 data / the 2023 shift operators).</summary>
    private void CheckFunctionArgument(CobolParserCore.FunctionArgumentContext ctx)
    {
        BooleanOperatorGate.Check(Edition, Sink, ctx.booleanExpression());
    }

    /// <summary>A concatenation expression — the <c>&amp;</c> operator joining literals (ISO §2023:8.8.3) — is a
    /// COBOL-2002 introduction (concat-operator-2002; roadmap D6). POSITION-BLIND:
    /// §2023:8.8.3.3 GR3 lets a concat stand anywhere a literal may (VALUE clauses,
    /// SPECIAL-NAMES operands, statement operands, FUNCTION arguments), and no data-side gate covers the
    /// construct — recognition of the parse node IS the one funnel. One Check per concatenation
    /// expression; the &amp; token appears in no other rule, so recognition is exact. The §2023:8.8.3.2 SR
    /// checks are the binder's ConcatFolder, not gates: same class and no ALL figurative are edition-invariant,
    /// and the length cap is the edition's (<c>ConcatFolder.ResultLengthViolation</c>: 160 character positions below
    /// COBOL-2014, 8,191 from it).</summary>
    private void CheckConcatenationExpression(CobolParserCore.ConcatenationExpressionContext ctx)
    {
        Check(Constructs.ConcatOperator2002, "a concatenation expression (the & operator)");
    }

    /// <summary>The relational operator <c>&lt;&gt;</c> — "an abbreviation for NOT EQUAL" (ISO §2023:8.7.5.2 SR11), a special
    /// character word of §2023:8.3.2.4.2 SR2) — is a COBOL-2014 introduction (not-equal-operator-2014):
    /// the COBOL-85 operators are the GREATER / LESS / EQUAL forms, their symbols and NOT, the 2002 text's
    /// clause 8.7.5.2 ends its abbreviation rules at <c>&lt;=</c> (§2002:8.7.5.2 SR8), and §2014:E.3 item 23 adds
    /// "The symbol &lt;&gt; … as an extended relational operator". The one arm that answers for
    /// every relation condition, because <c>comparisonOperator</c> is the only rule that spells the NOTEQUAL token.
    /// One Check per operator written; the word forms (<c>NOT EQUAL TO</c>, <c>NOT =</c>) are COBOL-85 and never reach it.
    /// The body is <see cref="RelationalOperatorGate"/>, shared with the directive stage: a <c>&gt;&gt;IF</c> relation is
    /// a fragment this walk never reaches.</summary>
    private void CheckComparisonOperator(CobolParserCore.ComparisonOperatorContext ctx)
    {
        RelationalOperatorGate.Check(Edition, Sink, ctx);
    }
}
