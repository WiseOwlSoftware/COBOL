// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A word that names no division, written before DIVISION (<c>DTA DIVISION.</c>), is one fault, and the
/// division under the header is none. The word would begin a paragraph the division before it does not have, or a statement, so a
/// recovery there judges every entry of the division as a paragraph or a statement and refuses each. No general format but a
/// division header prints DIVISION, so the word is read as the division meant, the source is parsed again
/// (<see cref="ReservationGateRewriter.ParseToFixpoint"/>, the loop of every decision only the parse can make), and the word is
/// reported once (<see cref="Violations"/>).
/// <para>The division meant is the one that what follows the header belongs to (a section, a level-number, a paragraph, a
/// statement), and where that says nothing, the one whose name is nearest to the word written.</para>
/// </summary>
internal sealed class DivisionHeaderReading(CommonTokenStream tokenStream)
{
    private static readonly int[] Divisions = [CobolLexer.IDENTIFICATION, CobolLexer.ENVIRONMENT, CobolLexer.DATA, CobolLexer.PROCEDURE];

    private readonly List<(IToken Word, int Division)> _read = [];

    /// <summary>The offsets of the headers that name another division than the one whose text follows them.</summary>
    private readonly HashSet<int> _misnamed = [];

    /// <summary>Was any word read as the name of a division?</summary>
    public bool Any => _read.Count > 0;

    /// <summary>Reads each such word as the division meant, where a syntax error of the pass that just ran stands at the word or at
    /// its DIVISION. Returns whether there was one, in which case the caller parses again; each round reads at least one more word,
    /// so the loop ends. A header that names a division whose format does not begin with the word the pass stopped at, just after it, is read as that of the division whose format does.</summary>
    public bool Revise(IReadOnlyList<IToken> offenders)
    {
        bool changed = false;
        foreach (var offender in offenders)
        {
            if (HeaderBefore(offender) is { } header && TokenSpan.PreviousDefault(tokenStream, header.TokenIndex) is { } name && Divisions.Contains(name.Type)
                && DivisionOf(header) is { } meant && meant != name.Type && _misnamed.Add(name.StartIndex))
            {
                _read.Add((new CommonToken(name), meant));
                ((IWritableToken)name).Type = meant;
                changed = true;
                continue;
            }
            var word = offender.Type == CobolLexer.DIVISION ? TokenSpan.PreviousDefault(tokenStream, offender.TokenIndex) : offender;
            if (word is not IWritableToken writable || Divisions.Contains(word.Type) || word.Text is not [var first, ..] || !char.IsLetter(first)
                || TokenSpan.NextDefault(tokenStream, word.TokenIndex) is not { Type: CobolLexer.DIVISION } keyword)
                continue;
            // An END that no text of a division follows begins an end marker with a wrong word in it (END DIVISION METHOD M1.).
            if (word.Type == CobolLexer.END && DivisionOf(keyword) is null) continue;
            string written = CobolNames.UpperFold(word.Text);
            int nearest = Divisions.MinBy(d => Distance(written, NameOf(d)));
            // Where the period before the header is missing too, only a word that is nearly a division's name begins a header.
            if (TokenSpan.PreviousDefault(tokenStream, word.TokenIndex) is not (null or { Type: CobolLexer.DOT }) && Distance(written, NameOf(nearest)) > 2)
                continue;
            int division = DivisionOf(keyword) ?? nearest;
            _read.Add((new CommonToken(word), division));
            writable.Type = division;
            changed = true;
        }
        if (changed) tokenStream.Seek(0);
        return changed;
    }

    /// <summary>The DIVISION of the header that ends just before <paramref name="word"/>, the first of the header of a section that one division has, or null. Any other word may be a wrong one
    /// written there, so it says nothing of the header.</summary>
    private IToken? HeaderBefore(IToken word)
        => DivisionOfSection(word.Type) is not null && TokenSpan.NextDefault(tokenStream, word.TokenIndex) is { Type: CobolLexer.SECTION }
           && TokenSpan.PreviousDefault(tokenStream, word.TokenIndex) is { Type: CobolLexer.DOT } period
           && TokenSpan.PreviousDefault(tokenStream, period.TokenIndex) is { Type: CobolLexer.DIVISION } keyword ? keyword : null;

    /// <summary>The division whose format begins with what the source writes after the header (<paramref name="keyword"/> is its
    /// DIVISION), or null.</summary>
    private int? DivisionOf(IToken keyword)
    {
        var after = TokenSpan.NextDefault(tokenStream, keyword.TokenIndex);
        if (after is not { Type: CobolLexer.DOT } period)
            return after?.Type is CobolLexer.USING or CobolLexer.RETURNING or CobolLexer.RAISING ? CobolLexer.PROCEDURE : null;
        var first = TokenSpan.NextDefault(tokenStream, period.TokenIndex);
        return first?.Type switch
        {
            CobolLexer.PROGRAM_ID or CobolLexer.FUNCTION_ID or CobolLexer.CLASS_ID or CobolLexer.INTERFACE_ID or CobolLexer.METHOD_ID
                => CobolLexer.IDENTIFICATION,
            { } type when DivisionOfSection(type) is { } division => division,
            CobolLexer.INTEGERLIT => CobolLexer.DATA,
            CobolLexer.IDENTIFIER when TokenSpan.NextDefault(tokenStream, first.TokenIndex)?.Type is CobolLexer.DOT or CobolLexer.SECTION => CobolLexer.PROCEDURE,
            CobolLexer.DECLARATIVES => CobolLexer.PROCEDURE,
            { } type when ParserGrammarFacts.StatementOpeners.Contains(type) => CobolLexer.PROCEDURE,
            _ => null,
        };
    }

    /// <summary>The division whose format prints a section named by the word <paramref name="type"/>, or null.</summary>
    internal static int? DivisionOfSection(int type) => type switch
    {
        CobolLexer.CONFIGURATION or CobolLexer.INPUT_OUTPUT => CobolLexer.ENVIRONMENT,
        CobolLexer.FILE or CobolLexer.WORKING_STORAGE or CobolLexer.LOCAL_STORAGE or CobolLexer.LINKAGE or CobolLexer.COMMUNICATION
            or CobolLexer.REPORT or CobolLexer.SCREEN => CobolLexer.DATA,
        _ => null,
    };

    /// <summary>The word that names <paramref name="division"/>.</summary>
    internal static string NameOf(int division) => CobolLexer.DefaultVocabulary.GetSymbolicName(division);

    /// <summary>The number of letters to put in, take out or change to make <paramref name="b"/> of <paramref name="a"/>.</summary>
    private static int Distance(string a, string b)
    {
        int[] row = [.. Enumerable.Range(0, b.Length + 1)];
        for (int i = 1; i <= a.Length; i++)
        {
            int diagonal = row[0];
            row[0] = i;
            for (int j = 1; j <= b.Length; j++)
                (diagonal, row[j]) = (row[j], Math.Min(Math.Min(row[j], row[j - 1]) + 1, diagonal + (a[i - 1] == b[j - 1] ? 0 : 1)));
        }
        return row[b.Length];
    }

    /// <summary>The report of each word read as a division's name.</summary>
    public IEnumerable<ScreenViolation> Violations(EditionInfo edition)
        => _read.Select(r => new ScreenViolation(r.Word, DiagnosticCatalog.WrittenKindNotAdmitted,
            $"unexpected '{WrittenSource.Of(r.Word)}'. " + (Divisions.Contains(r.Word.Type) ? $"What follows this header stands in the {NameOf(r.Division)} DIVISION" : $"The word '{WrittenSource.Of(r.Word)}' names no division") + $": expected {NameOf(r.Division)} "
            + $"before DIVISION ({EditionInfo.Designated(edition.FormatSequenceRule)})."));
}
