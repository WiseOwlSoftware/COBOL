// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE TWO AXES EVERY OPERAND SLOT DECIDES, AS A TABLE. An operand position acquires ISO §2023:8.8.1.1 by
/// declaring that §2023:8.8.1.1 governs it, never BY DEFAULT by being handed to
/// <see cref="ArithmeticExpressionBinder.BindExpr"/>, and the two questions it has to answer are recorded in this one table
/// that every site (including <c>ReferenceResolver</c>'s subscript reader) reads, never at the site itself.
/// <list type="number">
///   <item><b>NumericClassScreen</b> — does §2023:8.8.1.1's class-numeric screen govern this position, or does the
///         position have its own syntax rule? <c>CALL … BY VALUE</c> (§2023:14.9.4.3 SR22) and an intrinsic argument
///         (§2023:15.3) are governed by NARROWER rules of their own, so quoting §2023:8.8.1.1 at their programmer names a
///         rule that was not broken.</item>
///   <item><b>IndexNameScreen</b> — is the §2023:13.18.38.3 SR7 index-name screen applied HERE? r7's closed context
///         list is "as a subscript · PERFORM VARYING · SEARCH VARYING · SET · an operand in a relation
///         condition", which is exactly <see cref="OperandContext.ArithmeticIndexWindow"/> plus
///         <see cref="OperandContext.ArithmeticIndexNameWindow"/>; CALL BY VALUE is exempt because SR22 screens
///         the operand itself.</item>
///   <item><b>IndexOperandAdmitted</b> — does the position's class screen admit a class-INDEX operand beside the numeric
///         ones? The sender of an index-assignment SET does (§2023:14.9.39), and nothing else that screens. This is a
///         CLASS question. The places a statement may NAME an index data item at all (§2023:13.18.60.3 SR10, a list of
///         contexts) are not an axis of this table: they are asked once, at the statement funnel, of every name the
///         statement writes (<c>ExplicitReferenceRules</c>).</item>
///   <item><b>BooleanOperandAdmitted</b> — does the position's written shape ALSO read as a boolean expression, so that a
///         class-boolean operand is as legal here as a numeric one? A parenthesized sole intrinsic argument is both "an
///         arithmetic expression" (§2023:8.8.1.1) and "a boolean expression enclosed in parentheses" (§2023:8.8.2), the two
///         alternatives §2023:8.4.3.2.3 SR8 lists; no other position does.</item>
/// </list>
/// ⛔ A NEW MEMBER CANNOT SILENTLY INHERIT §2023:8.8.1.1. The discard arm THROWS rather than defaulting — an enum
/// switch expression needs one at all (CS8509 covers the undeclared-value space, and this repository builds with
/// <c>TreatWarningsAsErrors</c>), and a defaulting arm is exactly the mechanism this table exists to remove: it
/// would hand a new context whichever answer the author of the default happened to prefer. `OperandContextRules`
/// is therefore guarded from OUTSIDE as well — <c>OperandContextRulesTests</c> enumerates
/// <c>Enum.GetValues&lt;OperandContext&gt;()</c> and calls this for each, and a second fact asserts no screen has
/// gone back to keying on a hand-written member list. That is what turns "which arm did I fix" — the
/// repository's most reproducible defect shape — into a question that cannot be asked.</summary>
internal static class OperandContextRules
{
    internal static (bool NumericClassScreen, bool IndexNameScreen, bool IndexOperandAdmitted, bool BooleanOperandAdmitted) Rules(
        this OperandContext c) => c switch
    {
        //                                       §2023:8.8.1.1   §2023:13.18.38.3 SR7   class index too          §2023:8.8.2
        OperandContext.Arithmetic            => (true,      true,            false,              false),
        OperandContext.FunctionArgument      => (false,     true,            false,              false),   // no class screen: each function's argument rules judge
        OperandContext.CallByValue           => (false,     false,           false,              false),   // no class screen: §2023:14.9.4.3 SR22 judges
        // A parenthesized sole argument: Arithmetic's row, plus the boolean expression the same written shape can be.
        OperandContext.GroupedFunctionArgument => (true,    true,            false,              true),
        // ⛔ TWO ROWS FOR THE INDEX WINDOWS. r7 (index-NAME) lists "as a subscript; in the VARYING phrase of a PERFORM
        // statement; in the VARYING phrase of a SEARCH statement; in the SET statement; as an operand in a relation
        // condition"; a class-index DATA ITEM is an operand of the SET statement and of a relation condition only.
        //   · the bare sender of an index-assignment SET: an index-name and an index data item. Every other SET amount is
        //     an arithmetic expression, which admits neither. (A relation condition's and SEARCH's OPERAND is a bare name,
        //     a FieldOperand, never an expression.)
        OperandContext.ArithmeticIndexWindow => (true,      false,           true,               false),
        //   · a subscript's compound segment, PERFORM VARYING FROM/BY: an index-name only. (The SIMPLE
        //     subscript never comes through here — ReferenceResolver screens it by the same two rules.)
        OperandContext.ArithmeticIndexNameWindow => (true,  false,           false,              false),
        //   · the Report Writer's VARYING FROM/BY (§2023:13.18.64.2: plain arithmetic-expression-1/-2) is on
        //     NEITHER list, so it binds under Arithmetic — both screens on. It needs no member of its own: the
        //     row it would declare IS Arithmetic's.
        _ => throw new ArgumentOutOfRangeException(nameof(c), c,
            "a new OperandContext must declare ALL FOUR axes in OperandContextRules.Rules() — whether ISO "
            + "§2023:8.8.1.1's class screen governs the position, whether §2023:13.18.38.3 r7's index-name screen applies, "
            + "whether the class screen admits a class-index operand, and whether §2023:8.8.2 makes a class-boolean "
            + "operand a legal alternative to the numeric ones. A context that declares none "
            + "acquires §2023:8.8.1.1 by default, which is the shape of kb/Work PB169–PB172."),
    };
}
