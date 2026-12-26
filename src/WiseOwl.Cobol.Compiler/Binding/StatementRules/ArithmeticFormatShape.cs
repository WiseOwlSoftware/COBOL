// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

using Core = CobolParserCore;

/// <summary>THE PHRASES AN ARITHMETIC STATEMENT MUST WRITE, read from its shape alone (COBOL1689). The grammar parses the union of the
/// verb's formats with each phrase optional, so a statement no format prints is refused by name: ADD without TO or GIVING, or with
/// one addend before GIVING (ISO §2023:14.9.2.2), SUBTRACT without FROM (§2023:14.9.44.2), DIVIDE with REMAINDER and no GIVING
/// or several quotients, and DIVIDE BY without GIVING (§2023:14.9.12.2).
/// <para>The rule asks nothing of the operands' descriptions, so it has two callers: the binder (<c>ArithmeticBinder</c>), and the screen
/// of a source with a syntax error elsewhere, which is never bound (<c>FaultedSourceScreens</c>).</para></summary>
internal static class ArithmeticFormatShape
{
    /// <summary>What a statement's shape breaks: the message, and the operand it stands at where that is not the statement.</summary>
    internal readonly record struct Violation(DiagnosticMessage Message, ParserRuleContext? At = null);

    /// <summary>What <paramref name="statement"/> breaks, or null for a shape some format prints and for any other statement.</summary>
    internal static Violation? Of(ParserRuleContext statement) => statement switch
    {
        Core.AddStatementContext add => OfAdd(add),
        Core.SubtractStatementContext subtract => OfSubtract(subtract),
        Core.DivideStatementContext divide => OfDivide(divide),
        _ => null,
    };

    internal static Violation? OfAdd(Core.AddStatementContext add)
    {
        if (add.sendingOperand() is not { Length: > 0 } operands || add.addToPhrase() is not null) return null;   // Format 3, or TO written
        if (add.arithmeticGivingPhrase() is null) return new(DiagnosticArms.ArithmeticFormatOperand.NoAddFormatPrintsOperandsAlone.With());
        // The braces after the optional word TO make `{identifier-2 | literal-2}` required (§2023:5.2.6.3), so
        // Format 2 prints two addends at least: `ADD A GIVING D` is no ADD format, never D = A.
        return operands.Length < 2
            ? new(DiagnosticArms.ArithmeticFormatOperand.Format2PrintsIdentifier1Literal.With(WrittenSource.Of(operands[0])), operands[0])
            : null;
    }

    internal static Violation? OfSubtract(Core.SubtractStatementContext subtract)
        => subtract.sendingOperand() is { Length: > 0 } && subtract.subtractFromPhrase() is null
            ? new(DiagnosticArms.ArithmeticFormatOperand.NoSubtractFormatPrintsOperandsAlone.With())
            : null;

    internal static Violation? OfDivide(Core.DivideStatementContext divide)
    {
        var giving = divide.arithmeticGivingPhrase();
        if (divide.divideRemainderPhrase() is not null)
        {
            // Formats 4 and 5 print GIVING before REMAINDER, and exactly ONE identifier-3 in it.
            if (giving is null) return new(DiagnosticArms.ArithmeticFormatOperand.Formats45PrintGivingIdentifier.With());
            int quotients = giving.receivingArithmeticOperand().Length;
            return quotients == 1 ? null : new(DiagnosticArms.ArithmeticFormatOperand.Formats45PrintExactlyOne.With(quotients));
        }
        // Every BY format (3 to 5) prints GIVING.
        return divide.divideByPhrase() is not null && giving is null
            ? new(DiagnosticArms.ArithmeticFormatOperand.EveryFormatDividePrintsGivingPhrase.With())
            : null;
    }
}
