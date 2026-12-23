// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using Core = WiseOwl.Cobol.Frontend.Parsing.CobolParserCore;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// ⛔ AN ADDRESS-IDENTIFIER WHERE THE GRAMMAR TAKES NO OPERAND OF CLASS POINTER (COBOL9590, kb/Work PB8154). <c>ADDRESS OF X</c>,
/// <c>ADDRESS OF PROGRAM …</c> and <c>ADDRESS OF FUNCTION …</c> are identifiers (§2023:8.4.3.11, §2023:8.4.3.13, §2023:8.4.3.12) in
/// which ADDRESS is the keyword the format prints, so the program that writes one breaks no rule of reserved words. Where the
/// position's grammar takes an address-identifier the binder refuses it by the statement's own rule; where it does not (an operand of an
/// arithmetic expression, GO TO … DEPENDING ON, SEND … FROM, PERFORM VARYING … FROM, RAISE), the parse dies at ADDRESS and
/// <see cref="CobolErrorStrategy"/> asks this class what to say of it.
/// </summary>
internal static class MisplacedAddressIdentifier
{
    /// <summary>The words §2023:13.18.60.3 SR8 and SR9 share, the statements of <see cref="VerbsWithNoPointer"/> being on neither list.</summary>
    private const string ReferencedOnlyIn = "\"may be referenced explicitly only in a CALL statement, an INITIALIZE statement, an INVOKE "
        + "statement, a SET statement, a relation condition, a procedure division header, the argument list of an inline invocation of a "
        + "method\" and the other places listed there (";

    /// <summary>The verbs whose own operand positions reach this class (an operand of an expression inside one is asked first).</summary>
    private static readonly int[] VerbsWithNoPointer = [Core.COMPUTE, Core.GO, Core.PERFORM, Core.RAISE, Core.SEND];

    /// <summary>The refusal of the address-identifier that begins at <paramref name="address"/>, met while the grammar rules
    /// <paramref name="openRules"/> were open, or null when none begins there (<c>MOVE ADDRESS TO X</c> writes the reserved word as a name).</summary>
    internal static string? Message(ITokenStream stream, IToken address, IReadOnlyCollection<string>? openRules, EditionInfo edition)
    {
        if (address.Type != Core.ADDRESS) return null;
        int at = address.TokenIndex + 1;
        var next = Following(stream, ref at);
        string written = WrittenSource.Of(address);
        if (next.Type == Core.OF)
        {
            written += " " + WrittenSource.Of(next);
            next = Following(stream, ref at);
        }
        if (Form(next.Type, edition) is not { } form) return null;
        string why = openRules?.Contains("arithmeticExpression") == true
            ? "an operand of an arithmetic expression is a numeric data item or a numeric literal ("
                + edition.CiteRuleFrom2002("§2002:8.8.1", "§2023:8.8.1.1", y2014: "§2014:8.8.1") + ")"
            : form.UsageRule is { } usage && VerbsWithNoPointer.Contains(VerbBefore(stream, address.TokenIndex))
                ? usage
                : "no operand of class pointer is allowed here";
        return $"'{written} {WrittenSource.Of(next)}' is a {form.Name}, a data item of class pointer ({form.ClassRule}): {why}";
    }

    /// <summary>The address-identifier whose format prints a token of <paramref name="type"/> after ADDRESS OF: its name, the rule that makes
    /// it an item of class pointer, and the rule of the places its category may be referenced in (no edition states one for a
    /// function-pointer). COBOL-2002 has no function-address-identifier, so its message there names COBOL-2023's rule.</summary>
    private static (string Name, string ClassRule, string? UsageRule)? Form(int type, EditionInfo edition) => type switch
    {
        Core.PROGRAM => ("program-address-identifier",
            edition.CiteRuleFrom2002("§2002:8.4.2.12.3 GR1", "§2023:8.4.3.13.4 GR1", y2014: "§2014:8.4.2.13.3 GR1"),
            "a program-pointer data item " + ReferencedOnlyIn
                + edition.CiteRuleFrom2002("§2002:13.16.58.2 SR7", "§2023:13.18.60.3 SR8", y2014: "§2014:13.18.60.2 SR8") + ")"),
        Core.FUNCTION => ("function-address-identifier",
            edition.CiteRuleFrom2002("§2023:8.4.3.12.4 GR1", "§2023:8.4.3.12.4 GR1", y2014: "§2014:8.4.2.12.3 GR1"), null),
        Core.IDENTIFIER => ("data-address-identifier",
            edition.CiteRuleFrom2002("§2002:8.4.2.11.3 GR1", "§2023:8.4.3.11.4 GR1", y2014: "§2014:8.4.2.11.3 GR1"),
            "a data-pointer data item " + ReferencedOnlyIn
                + edition.CiteRuleFrom2002("§2002:13.16.58.2 SR8", "§2023:13.18.60.3 SR9", y2014: "§2014:13.18.60.2 SR9") + ")"),
        _ => null,
    };

    /// <summary>The verb of the statement the token at <paramref name="index"/> is written in: the nearest one before it. A failed prediction
    /// leaves the parser at the statement's first token, so the open grammar rules do not name the statement.</summary>
    private static int VerbBefore(ITokenStream stream, int index)
    {
        while (--index >= 0)
            if (stream.Get(index) is { Channel: TokenConstants.DefaultChannel } token && ParserGrammarFacts.StatementOpeners.Contains(token.Type)) return token.Type;
        return TokenConstants.InvalidType;
    }

    private static IToken Following(ITokenStream stream, ref int at)
    {
        while (stream.Get(at) is { Channel: not TokenConstants.DefaultChannel, Type: not TokenConstants.EOF }) at++;
        return stream.Get(at++);
    }
}
