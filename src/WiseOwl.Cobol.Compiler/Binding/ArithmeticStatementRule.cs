// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE RULE A SENDING OPERAND OF ADD, SUBTRACT, MULTIPLY OR DIVIDE IS REFUSED BY (kb/Work PB8105): the statement's own syntax
/// rule for its identifiers and its own rule for its literals, in each edition. Those formats print <c>identifier-1</c> or
/// <c>literal-1</c>, never an arithmetic expression, so §2023:8.8.1.1 (<see cref="ArithmeticOperandRule"/>) is the rule of COMPUTE and
/// of every other position that prints an arithmetic expression, and is not cited for these.
/// </summary>
/// <param name="Identifier">The rule that identifier-1 and identifier-2 are numeric.</param>
/// <param name="Reference">What that rule requires the identifiers to reference, as the texts from 2002 on word it.</param>
/// <param name="Literal">The rule that the literals are numeric.</param>
internal sealed record ArithmeticStatementRule(EditionRule Identifier, string Reference, EditionRule Literal)
{
    public static readonly ArithmeticStatementRule Add = new(
        new("§1985:VI.6.6.3 SR1", "§2023:14.9.2.3 SR2", "§2002:14.8.2.2 SR2", "§2014:14.9.2.2 SR2"), "a numeric data item",
        new("§1985:VI.6.6.3 SR2", "§2023:14.9.2.3 SR3", "§2002:14.8.2.2 SR3", "§2014:14.9.2.2 SR3"));

    public static readonly ArithmeticStatementRule Subtract = new(
        new("§1985:VI.6.26.3 SR1", "§2023:14.9.44.3 SR2", "§2002:14.8.40.2 SR2", "§2014:14.9.40.2 SR2"), "a numeric data item",
        new("§1985:VI.6.26.3 SR2", "§2023:14.9.44.3 SR3", "§2002:14.8.40.2 SR3", "§2014:14.9.40.2 SR3"));

    public static readonly ArithmeticStatementRule Multiply = new(
        new("§1985:VI.6.20.3 SR1", "§2023:14.9.26.3 SR1", "§2002:14.8.25.2 SR1", "§2014:14.9.25.2 SR1"), "a data item of category numeric",
        new("§1985:VI.6.20.3 SR2", "§2023:14.9.26.3 SR3", "§2002:14.8.25.2 SR3", "§2014:14.9.25.2 SR3"));

    public static readonly ArithmeticStatementRule Divide = new(
        new("§1985:VI.6.11.3 SR1", "§2023:14.9.12.3 SR1", "§2002:14.8.11.2 SR1", "§2014:14.9.11.2 SR1"), "an elementary data item of category numeric",
        new("§1985:VI.6.11.3 SR2", "§2023:14.9.12.3 SR3", "§2002:14.8.11.2 SR3", "§2014:14.9.11.2 SR3"));

    /// <summary>What the identifier rule requires, closed by its citation in the edition in force.</summary>
    public string IdentifierRequirement(EditionInfo edition)
    {
        string later = $"identifier-1 and identifier-2 shall each reference {Reference}";
        return edition.Cite("each identifier must refer to a numeric elementary item", later, y2002: later, y2014: later)
            + $" ({EditionInfo.Designated(Identifier.In(edition))})";
    }

    /// <summary>What the literal rule requires, closed by its citation in the edition in force.</summary>
    public string LiteralRequirement(EditionInfo edition)
    {
        const string later = "literal-1 and literal-2 shall be numeric literals";
        return edition.Cite("each literal must be a numeric literal", later, y2002: later, y2014: later)
            + $" ({EditionInfo.Designated(Literal.In(edition))})";
    }
}
