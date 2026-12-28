// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// An entry of the data division written without its level-number (<c>01 A PIC 9.</c> then <c>B PIC 9.</c>). ISO §2023:13.18.33.3 SR1: "A level-number is required as the first element in each
/// data description or screen description entry", and the format of a report group description entry begins with one (§2023:13.15.2). No entry can begin at the word, so a recovery there leaves the
/// data division and judges the entries after it as another division's text.
/// <para>Where a pass stops at the first word after a period in a section of the data division, and that word begins what an entry of the section would hold after its level-number, the stream is given
/// a level-number there (<see cref="VirtualTokens"/>) and the source is parsed again (<see cref="ReservationGateRewriter.ParseToFixpoint"/>). The fault is reported once, at the word, and the entry and
/// the text after it are judged as written.</para>
/// <para>Asked after <see cref="EarlyPeriodReading"/>: the words of an entry that go on with the entry before are that entry's, and the period between them is the fault.</para>
/// </summary>
internal sealed class MissingLevelNumberReading(CommonTokenStream tokenStream)
{
    /// <summary>What a section holds: the rules of its entries, and what the report calls one.</summary>
    private sealed record Section(int[] Rules, string Entry, string Rule1985, string Rule2002, string Rule2014, string Rule2023);

    private static readonly Section s_data = new([CobolParserCore.RULE_dataDescriptionEntry], "data description entry", "§1985:VI.5.7.3 SR1", "§2002:13.16.31.2 SR1", "§2014:13.18.33.2 SR1", "§2023:13.18.33.3 SR1");
    private static readonly Section s_report = new([CobolParserCore.RULE_reportGroupEntry, CobolParserCore.RULE_constantEntry], "report group description entry", "§1985:XIII.3.14.3 SR1", "§2002:13.13.1", "§2014:13.15.1", "§2023:13.15.2");
    private static readonly Section s_screen = new([CobolParserCore.RULE_screenDescriptionEntry, CobolParserCore.RULE_constantEntry], "screen description entry", "§1985:VI.5.7.3 SR1", "§2002:13.16.31.2 SR1", "§2014:13.18.33.2 SR1", "§2023:13.18.33.3 SR1");

    /// <summary>The first word of each entry that was given a level-number, and its section.</summary>
    private readonly List<(IToken Word, Section Section)> _given = [];

    /// <summary>Was any entry given a level-number?</summary>
    public bool Any => _given.Count > 0;

    /// <summary>Gives a level-number to each entry without one that the pass that just ran stopped at. Returns whether there was one, in which case the caller parses again; an entry that has one is
    /// not asked about again, so the loop ends.</summary>
    public bool Revise(CobolParserCoreBase parser, IReadOnlyList<IToken> offenders)
    {
        var levels = new List<(int Before, IToken Token)>();
        List<(int From, Section? Section)>? sections = null;
        foreach (var word in offenders.Where(IsTheFirstWordOfAnEntry).DistinctBy(static t => t.TokenIndex).OrderBy(static t => t.TokenIndex))
        {
            sections ??= Sections();
            int at = sections.FindLastIndex(s => s.From < word.TokenIndex);
            if (at < 0 || sections[at].Section is not { } section || !BeginsAnEntryOf(parser, section, word)) continue;
            levels.Add((word.TokenIndex, VirtualTokens.At(new CommonToken(word), CobolLexer.INTEGERLIT, LevelOf(word, sections[at].From))));
            _given.Add((word, section));
        }
        if (levels.Count == 0) return false;
        var openings = parser.AreaAOpenings.Select(i => tokenStream.Get(i)).ToList();
        VirtualTokens.Insert(tokenStream, levels);
        parser.AreaAOpenings = openings.Select(static t => t.TokenIndex).ToHashSet();
        return true;
    }

    private bool IsTheFirstWordOfAnEntry(IToken word)
        => word.Channel == Lexer.DefaultTokenChannel && word.Type is not (TokenConstants.EOF or CobolLexer.INTEGERLIT or CobolLexer.DOT) && !VirtualTokens.IsVirtual(word)
           && TokenSpan.PreviousDefault(tokenStream, word.TokenIndex) is { Type: CobolLexer.DOT } period && !EndsAHeaderBeforeALevelIndicator(period);

    /// <summary>The file, communication and report sections hold their data entries under an FD, SD, CD or RD entry, so what is missing after the header of one is that entry's level indicator.</summary>
    private bool EndsAHeaderBeforeALevelIndicator(IToken period)
        => TokenSpan.PreviousDefault(tokenStream, period.TokenIndex) is { Type: CobolLexer.SECTION } section
           && TokenSpan.PreviousDefault(tokenStream, section.TokenIndex) is { Type: CobolLexer.FILE or CobolLexer.COMMUNICATION or CobolLexer.REPORT };

    /// <summary>Where each section of a data division begins, by the index of its header's first word, and where a division does, which ends the section before it.</summary>
    private List<(int From, Section? Section)> Sections()
    {
        var found = new List<(int, Section?)>();
        IToken? previous = null;
        for (var token = TokenSpan.NextDefault(tokenStream, -1); token is { Type: not TokenConstants.EOF }; token = TokenSpan.NextDefault(tokenStream, token.TokenIndex))
        {
            if (previous is not null && token.Type == CobolLexer.DIVISION) found.Add((previous.TokenIndex, null));
            else if (previous is not null && token.Type == CobolLexer.SECTION && SectionOf(previous.Type) is { } section) found.Add((previous.TokenIndex, section));
            previous = token;
        }
        return found;
    }

    private static Section? SectionOf(int word) => word switch
    {
        CobolLexer.FILE or CobolLexer.WORKING_STORAGE or CobolLexer.LOCAL_STORAGE or CobolLexer.LINKAGE or CobolLexer.COMMUNICATION => s_data,
        CobolLexer.REPORT => s_report,
        CobolLexer.SCREEN => s_screen,
        _ => null,
    };

    /// <summary>Do the words from <paramref name="word"/> on stand in an entry of the section after its level-number: the word begins a clause, or a clause begins after it, or it is the name of a group
    /// whose first item follows? A name alone before anything else may be a paragraph's.</summary>
    private bool BeginsAnEntryOf(Parser parser, Section section, IToken word)
    {
        if (TokenSpan.NextDefault(tokenStream, word.TokenIndex) is not { Type: not TokenConstants.EOF } second) return false;
        foreach (int rule in section.Rules)
        {
            var clauses = ParserGrammarFacts.ClauseWords(rule);
            int[] head = [CobolLexer.INTEGERLIT, word.Type, second.Type];
            bool isAGroup = second.Type == CobolLexer.DOT && LevelAfter(word) is not (null or 1 or 77);
            if (!clauses.Contains(word.Type) && !clauses.Contains(second.Type) && !isAGroup)
            {
                // Its clause may begin with an optional word or one that several clauses share, so the whole entry says what it is.
                if (second.Type == CobolLexer.DOT) continue;
                head = [CobolLexer.INTEGERLIT, .. EntryFrom(word)];
            }
            if (ResimulationWalk.AtTheStartOf(parser, rule, skipsErrorProductions: true).TakesAll(head)) return true;
        }
        return false;
    }

    /// <summary>The types of the tokens from <paramref name="word"/> to the period that ends its entry.</summary>
    private IEnumerable<int> EntryFrom(IToken word)
    {
        for (var at = word; at is { Type: not TokenConstants.EOF }; at = TokenSpan.NextDefault(tokenStream, at.TokenIndex))
        {
            yield return at.Type;
            if (at.Type == CobolLexer.DOT) yield break;
        }
    }

    /// <summary>The level-number the entry at <paramref name="word"/> is read with, so that it draws no report of its own: that of its format (66, 88, 1 for a constant), or that of the entry before it in
    /// the section at <paramref name="section"/>, or, where that one is a group, that of its first item.</summary>
    private string LevelOf(IToken word, int section)
    {
        var entry = EntryFrom(word).ToHashSet();
        if (entry.Contains(CobolLexer.RENAMES)) return "66";
        bool isElementary = IsElementary(entry);
        for (var at = TokenSpan.PreviousDefault(tokenStream, word.TokenIndex); at is not null && at.TokenIndex > section; at = TokenSpan.PreviousDefault(tokenStream, at.TokenIndex))
        {
            if (at.Type != CobolLexer.INTEGERLIT || TokenSpan.PreviousDefault(tokenStream, at.TokenIndex) is not { Type: CobolLexer.DOT } || !int.TryParse(at.Text, out int level))
            {
                if (at.Type is CobolLexer.FD or CobolLexer.SD or CobolLexer.RD or CobolLexer.CD) break;
                continue;
            }
            if (level == 88 && !isElementary && entry.Contains(CobolLexer.VALUE)) return "88";
            if (level is 66 or 88) continue;
            if (level >= 49 || IsElementary(EntryFrom(at).ToHashSet())) return at.Text;
            return LevelAfter(word) is { } next && next > level && next < 50 ? $"{next:00}" : $"{level + 1:00}";
        }
        return "01";
    }

    private static bool IsElementary(HashSet<int> entry)
        => entry.Contains(CobolLexer.PIC) || entry.Contains(CobolLexer.USAGE) || entry.Contains(CobolLexer.CONSTANT) || entry.Contains(CobolLexer.TYPE);

    /// <summary>The level-number of the entry after that of <paramref name="word"/>, or null.</summary>
    private int? LevelAfter(IToken word)
    {
        var at = word;
        while (at is { Type: not (TokenConstants.EOF or CobolLexer.DOT) }) at = TokenSpan.NextDefault(tokenStream, at.TokenIndex);
        return at is { Type: CobolLexer.DOT } && TokenSpan.NextDefault(tokenStream, at.TokenIndex) is { Type: CobolLexer.INTEGERLIT } next && int.TryParse(next.Text, out int level) ? level : null;
    }

    /// <summary>The report of each entry without a level-number, at its first word.</summary>
    public IEnumerable<ScreenViolation> Violations(EditionInfo edition)
        => _given.Select(g => new ScreenViolation(g.Word, DiagnosticCatalog.MissingLevelNumber,
            $"missing level-number before '{WrittenSource.Of(g.Word)}': a level-number is the first element of each {g.Section.Entry} "
            + $"({EditionInfo.Designated(edition.Cite(g.Section.Rule1985, g.Section.Rule2023, g.Section.Rule2002, g.Section.Rule2014))})."));
}
