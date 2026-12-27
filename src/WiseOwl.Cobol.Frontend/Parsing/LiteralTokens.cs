// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The token types that are a literal of class alphanumeric, boolean or national: the four delimited literal tokens.
/// One set, read by both rules that are asked of every literal token: the literal's
/// own §2023:8.3.3 syntax rules (<c>LiteralScreen</c>) and its §2023:8.3.5 SR5 delimiter separation
/// (<see cref="SeparatorRule"/>), so a new literal token added here joins both rules.
/// </summary>
public static class LiteralTokens
{
    /// <summary>Every literal token type the lexer emits for a delimited (quoted) literal.</summary>
    public static IReadOnlySet<int> Types { get; } = new HashSet<int>
    {
        CobolLexer.STRINGLIT, CobolLexer.HEXLIT, CobolLexer.NATLIT, CobolLexer.BOOLLIT,
    };

    /// <summary>Every token type that is a floating-point numeric literal (ISO §2023:8.3.3.3.3): the dot-decimal
    /// <c>FLOATLIT</c> and its DECIMAL-POINT IS COMMA twin <c>COMMA_FLOATLIT</c>. The sign-adjacent lexer twins
    /// (<c>LIST_SIGNED_FLOATLIT</c>, <c>LIST_SIGNED_COMMA_FLOATLIT</c>) are retyped to these two by the lexer action
    /// <c>OnSignedLiteral</c>, so the parser, and the screen, only ever see these. Read by <c>LiteralScreen</c> for the
    /// literal FORMAT's edition gate (the floating-point-literal-2002 construct); a separate set from
    /// <see cref="Types"/> because those are the delimited literals, whose length, grouping, repertoire and separation
    /// rules do not apply to a numeric literal.</summary>
    public static IReadOnlySet<int> FloatingPointTypes { get; } = new HashSet<int>
    {
        CobolLexer.FLOATLIT, CobolLexer.COMMA_FLOATLIT,
    };

    /// <summary>The category of the literal token <paramref name="type"/> as ISO §2023:8.3.3.1 names it ("Each literal
    /// possesses a class and category: alphanumeric, boolean, national, or numeric"), a numeric one by its §2023:8.3.3.3
    /// form (the integer literal of §2023:8.3.3.3.2, a fixed-point literal with a decimal point, a floating-point literal),
    /// as a noun phrase without its article; null for a token that is no literal. Every token of
    /// <see cref="ParserGrammarFacts.WholeLiterals"/> has one (<c>WrittenKindRefusalTests.EveryWholeLiteralToken_HasACategory</c>), so a literal
    /// token the lexer gains tomorrow is red until it is named here.</summary>
    public static string? CategoryOf(int type) => type switch
    {
        CobolLexer.INTEGERLIT or CobolLexer.SIGNED_INTEGERLIT => "integer literal",
        CobolLexer.DECIMALLIT or CobolLexer.SIGNED_DECIMALLIT => "fixed-point numeric literal",
        CobolLexer.FLOATLIT or CobolLexer.COMMA_FLOATLIT => "floating-point numeric literal",
        CobolLexer.STRINGLIT or CobolLexer.HEXLIT => "alphanumeric literal",
        CobolLexer.NATLIT => "national literal",
        CobolLexer.BOOLLIT => "boolean literal",
        _ => null,
    };
}
