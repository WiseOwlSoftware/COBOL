// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The replacing actions in force at each place of one run's text: the REPLACING phrase of the COPY statement that brought in a
/// library text (§2023:7.2.3.4 GR9), and the REPLACE statements met before the place (§2023:7.2.4.4 GR4). It answers what they make
/// of text the run did not read as it is asked about (<see cref="After"/>): the search for an END-PERFORM phrase reads a line in
/// another reference format than the run did, and the phrase may be a word that a replacing action writes.
/// </summary>
/// <param name="edition">The edition the replacing actions follow.</param>
/// <param name="copies">The operands of each inclusion's REPLACING phrase (<see cref="CopyProcessor.InclusionReplacements"/>).</param>
internal sealed class ReplacementsInForce(EditionInfo edition, IReadOnlyDictionary<int, IReadOnlyList<Replacement>> copies)
{
    // What each REPLACE statement left in force: the 1-based resultant line the text after it goes on in, and the line its last
    // character was written on.
    private readonly List<(int Line, SourceOrigin Written, ReplaceStates States)> _statements = [];

    /// <summary>A REPLACE statement, or the scope of one, ended on resultant line <paramref name="line"/>, at
    /// <paramref name="written"/>, and left <paramref name="states"/> in force.</summary>
    internal void Record(int line, SourceOrigin written, ReplaceStates states) => _statements.Add((line, written, states.Copy()));

    /// <summary>The most text-words that an operand in force at a place compares, which is how much of the text a word written there
    /// can depend on; 0 when no replacing action is in force. The parameters are those of <see cref="After"/>.</summary>
    public int LongestOperand(int inclusion, int line, SourceOrigin at) =>
        (copies.GetValueOrDefault(inclusion) ?? []).Concat(StatesAt(line, at)?.Active ?? []).Select(r => r.From.Count).DefaultIfEmpty().Max();

    /// <summary><paramref name="text"/> as the replacing actions in force leave it when it stands in inclusion
    /// <paramref name="inclusion"/>, on physical line <paramref name="at"/>, which resultant line <paramref name="line"/> stands for.</summary>
    public MappedText After(MappedText text, int inclusion, int line, SourceOrigin at)
    {
        if (copies.GetValueOrDefault(inclusion) is { } operands)
            text = ReplacingMatcher.ApplyReplacements(text, operands, ReplacingMatcher.CopyResultRule, edition, firstLineIsDebugging: false,
                diagnostics: null, formats: null);
        return StatesAt(line, at) is { } states ? ReplaceStatementProcessor.ApplyReplaceStatements(text, edition, diagnostics: null, states: states.Copy()) : text;
    }

    /// <summary>What was in force where physical line <paramref name="at"/> begins: a REPLACE statement that ends on the same resultant
    /// line precedes it only when it was written on a line before it.</summary>
    private ReplaceStates? StatesAt(int line, SourceOrigin at)
    {
        for (int i = _statements.Count - 1; i >= 0; i--)
        {
            var (from, written, states) = _statements[i];
            if (from < line || from == line && written.File == at.File && written.Line < at.Line) return states;
        }
        return null;
    }
}
