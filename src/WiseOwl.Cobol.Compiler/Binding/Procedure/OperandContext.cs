// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// WHY an expression is being bound, which decides whether an ALPHANUMERIC operand is admissible in it (DA6).
/// <para>
/// The COBOL grammar production is named <c>arithmeticExpression</c> but is REUSED as the generic argument
/// expression, so one spine serves two rule sets and the leaf cannot tell them apart on its own:
/// </para>
/// <list type="bullet">
///   <item><see cref="Arithmetic"/> — ISO §2023:8.8.1.1: "An arithmetic expression may be an identifier referencing a
///         NUMERIC data item, a numeric literal, the figurative constant ZERO …". A group (never numeric: its
///         §2023:8.5.2.1 class is alphanumeric, boolean, national or its type-name), an elementary alphanumeric/national
///         item, and a reference-modified slice (§2023:8.4.3.3.4 GR6) are all inadmissible. This is the default and by
///         far the common case: COMPUTE, the arithmetic verbs, subscripts, reference-modifier offsets, relation
///         conditions, SET, PERFORM VARYING.</item>
///   <item><see cref="FunctionArgument"/> — governed instead by the individual function's §15.x ARGUMENT RULE,
///         which for the string functions explicitly admits alphanumeric data: <c>FUNCTION TRIM(S)</c>,
///         <c>SUBSTITUTE</c>, <c>FIND-STRING</c> and <c>CONVERT</c> over a <c>PIC X</c> item are all legal.</item>
///   <item><see cref="CallByValue"/> — governed by ISO §2023:14.9.4.3 SR22 ("identifier-4 shall be of class numeric,
///         object, or pointer"), a NARROWER rule than §2023:8.8.1.1 rather than a wider one. Binding it as arithmetic
///         happened to reject the right programs while citing the wrong rule.</item>
/// </list>
/// <para>
/// ⛔ This is an ENUM and not a <c>bool</c> deliberately. A boolean would read as <c>BindExpr(node, true)</c> at the
/// call site, would not survive the arrival of a third context, and — as an optional parameter — silently breaks
/// the method-group conversions this spine is used through (<c>Select(host.Expr.BindExpr)</c>). The public surface
/// is therefore three intention-revealing entry points over one private core, so no caller ever passes a flag.
/// </para></summary>
internal enum OperandContext
{
    /// <summary>An ISO §2023:8.8.1.1 arithmetic expression: numeric operands only.</summary>
    Arithmetic,

    /// <summary>An intrinsic-function argument: the function's own §15.x argument rule governs, so an alphanumeric
    /// operand may be perfectly legal here.</summary>
    FunctionArgument,

    /// <summary>
    /// A <c>CALL … USING BY VALUE</c> operand: ISO §2023:14.9.4.3 SR22 governs, NOT §2023:8.8.1.1.
    /// </summary>
    /// <remarks>
    /// ⛔ The grammar production is named <c>arithmeticExpression</c>, and the binder took that at its word and
    /// bound the operand as arithmetic — so DA6's §2023:8.8.1.1 screen fired on it and
    /// <c>CALL "PROG2" USING BY VALUE X</c> (X alphanumeric) was refused with a message about *arithmetic
    /// expressions* and a "digit-decoding extension". The VERDICT was right by accident — SR22 requires class
    /// numeric, object or pointer, so an alphanumeric operand is indeed illegal — but the rule quoted was not the
    /// rule broken, which tells the programmer to look in the wrong place. Caught by the pre-merge GnuCOBOL
    /// differential as a two-case AGREE_ACCEPT→WE_REJECT flip, then traced rather than waved through.
    /// <para>
    /// A production's NAME is not its operand's rule. This is the same shape DA6 recorded for itself: a rule
    /// enforced at a site that could not know its own context.
    /// </para>
    /// </remarks>
    CallByValue,

    /// <summary>The sending operand of an index-assignment SET statement written as ONE data reference (§2023:14.9.39.2 Format 1,
    /// <c>{ arithmetic-expression-1 | index-name-2 | identifier-2 }</c>): an INDEX-NAME is index-name-2 and an INDEX DATA ITEM is
    /// identifier-2, each an alternative of its own beside the arithmetic expression, so <c>SET IX TO IDN</c> is legal. The
    /// §2023:8.8.1.1 class screening is otherwise identical to <see cref="Arithmetic"/>.
    /// ⚠ NO OTHER SET AMOUNT IS HERE. The formats print arithmetic-expression-2 to -5 alone, and an arithmetic expression is built from
    /// "an identifier referencing a numeric data item" and numeric literals, so <c>SET IX UP BY IY</c>, <c>SET IX TO IY + 1</c>
    /// and <c>SET CAP TO IX</c> break §2023:8.8.1.1 though §2023:13.18.38.3 SR7 lists the SET statement.
    /// ⚠ A RELATION OPERAND IS NOT HERE. r7's "as an operand in a relation condition" and
    /// §2023:8.8.4.2.13's "Relation tests may be made only between" an index-name and a numeric data item or numeric
    /// literal name the relation's OPERAND, which <c>RelationConditionBinder.ComparisonOperandOf</c> binds through
    /// <c>FieldOperand</c> when it is a bare name. An operand that is an arithmetic expression
    /// (<c>IF N &lt; (K + 2)</c>, <c>IF IX + 1 = 4</c>) holds the name as an operand of the EXPRESSION, which §2023:8.8.1.1
    /// does not admit, so it binds under <see cref="Arithmetic"/>. R29 had bound the whole relation operand here and
    /// its golden read "inside an expression" as legal, a wider reading than r7 and §2023:8.8.4.2.13 give.</summary>
    ArithmeticIndexWindow,

    /// <summary>An arithmetic-expression position that §2023:13.18.38.3 SR7 lists and §2023:13.18.60.3 SR10 does NOT — a
    /// SUBSCRIPT and the VARYING phrase of a PERFORM statement. An index-NAME is a legal operand
    /// here (<c>T(IX + 1)</c>, <c>PERFORM … VARYING V FROM IX</c>); an index DATA ITEM is not, because SR10's
    /// closed list has no subscript and no PERFORM entry — so <c>E(IDX / 1)</c> and
    /// <c>PERFORM VARYING V FROM IDX</c> take §2023:8.8.1.1's class screen like any arithmetic operand.</summary>
    ArithmeticIndexNameWindow,

    /// <summary>A PARENTHESIZED SOLE intrinsic-function argument, <c>(N)</c> / <c>(3)</c> / <c>(FUNCTION f(…))</c>.
    /// Enclosing parentheses make it an arithmetic expression (§2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a
    /// boolean expression, or an arithmetic expression"; §2023:8.8.1.1), so §2023:8.8.1.1's class screen governs its operand — except that the same written shape is
    /// also "a boolean expression enclosed in parentheses" (§2023:8.8.2), which §2023:8.4.3.2.3 SR8 and §2023:15.45.3 AR1 admit as an argument, so
    /// a class-BOOLEAN item or function is admitted here beside the numeric ones (<see cref="OperandContextRules.Rules"/>' fourth
    /// axis). A compound argument (an operator, a unary sign) is no boolean expression and binds under
    /// <see cref="Arithmetic"/>.</summary>
    GroupedFunctionArgument,
}
