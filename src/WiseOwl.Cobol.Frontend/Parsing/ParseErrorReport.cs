// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>The report of a syntax error, composed once from the hints that name its cause (<see cref="DiagnosticHint"/>): the one
/// message builder of <see cref="CobolErrorStrategy"/> and <see cref="MissingPeriodStream"/>.</summary>
internal static class ParseErrorReport
{
    /// <summary>Has a structural hint named the cause (<see cref="DiagnosticHint.IsStructural"/>)?</summary>
    internal static bool HasStructuralHint(List<DiagnosticHint> hints) => hints.Exists(h => h.IsStructural);

    /// <summary>The report of a fault at <paramref name="token"/>: the generic sentence of its <paramref name="kind"/>, and
    /// the first two hints of distinct codes in rank order after it, filed under the first one's code; with no hint,
    /// the generic COBOL0001 sentence alone.</summary>
    internal static ParseError BuildMessage(IToken token, ErrorKind kind, List<DiagnosticHint> hints)
    {
        // The word the SOURCE wrote: a >>COBOL-WORDS synonym of a word the lexer has a token for carries its original's
        // Text (CobolWordsRewriter.Plan.Apply, ISO §2023:7.3.10.4 GR2, GR4), and a sentence naming SECTION where the source
        // wrote SECT names a word the programmer never wrote there.
        string written = FaultTokenFacts.Truncate(WrittenSource.Of(token), 40);
        string baseMsg = kind switch
        {
            ErrorKind.NoViableAlternative => $"cannot parse construct near '{written}'",
            ErrorKind.InputMismatch => $"unexpected '{written}'",
            ErrorKind.MissingToken => $"missing token before '{written}'",
            ErrorKind.UnwantedToken => $"unexpected '{written}'",
            _ => "syntax error"
        };

        if (hints.Count == 0)
            return new ParseError(Diagnostics.DiagnosticDescriptors.COBOL0001.Code, baseMsg);

        // Sort by rank, keep the first hint of each code prefix (first 8 chars), cap at 2.
        var seen = new HashSet<string>();
        var filtered = new List<DiagnosticHint>();
        foreach (var h in hints.OrderBy(h => h.Rank))
        {
            string prefix = h.Code.Length >= 8 ? h.Code[..8] : h.Code;
            if (seen.Add(prefix) && filtered.Count < 2)
                filtered.Add(h);
        }

        string code = filtered[0].Code;
        string hintText = string.Join(" ", filtered.Select(h => h.Message));
        return new ParseError(code, filtered[0].StandsAlone ? hintText : $"{baseMsg}. {hintText}");
    }
}
