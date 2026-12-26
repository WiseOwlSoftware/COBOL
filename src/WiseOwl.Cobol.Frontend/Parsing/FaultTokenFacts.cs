// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The facts of the token a syntax error stands at that the diagnosis arms (<see cref="ParseErrorDiagnoses"/>), the report
/// (<see cref="ParseErrorReport"/>) and the closed-format residue (<see cref="ClosedFormatResidues"/>) all read.</summary>
internal static class FaultTokenFacts
{
    /// <summary>⛔ THE ONE EDITION READ OF THE ERROR STRATEGY (kb/Work PB4950): the edition the parse is diagnosed for,
    /// through <see cref="CobolParserCoreBase.Edition"/>. This strategy is installed only on a COBOL parser, so a recognizer
    /// that is not one is an internal error, never a silent later-edition default.</summary>
    internal static EditionInfo EditionOf(Parser recognizer) => recognizer is CobolParserCoreBase parser
        ? parser.Edition
        : throw new InvalidOperationException(
            $"CobolErrorStrategy diagnosed a {recognizer.GetType().Name}, which is no COBOL parser and has no edition to cite");

    /// <summary>A token that is a whole literal by itself: a <c>residueLiteral</c> token or the unsigned integer, which
    /// together are every single-token alternative of <c>nonNumericLiteral</c> and <c>numericLiteralCore</c>
    /// (ClosedFormatDriftTests holds the equality). Read from the ATN once. It is not STRINGLIT, INTEGERLIT and
    /// DECIMALLIT alone, which would make a national, boolean, hexadecimal or floating-point literal "no literal" to every hint
    /// below.</summary>
    internal static bool IsLiteral(IToken token) => ParserGrammarFacts.WholeLiterals.Contains(token.Type);

    /// <summary>The text of a token as a sentence quotes it: at most <paramref name="max"/> characters, an ellipsis after a longer one's.</summary>
    internal static string Truncate(string? text, int max)
    {
        if (text == null) return "<EOF>";
        return text.Length <= max ? text : text[..max] + "...";
    }
}
