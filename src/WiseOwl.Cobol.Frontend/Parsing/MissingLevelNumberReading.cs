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
/// <para>When a pass has stopped at one, every other such entry of the text is given its level-number in the same round, so a text with many costs no round for each.</para>
/// <para>Asked after <see cref="EarlyPeriodReading"/>: the words of an entry that go on with the entry before are that entry's, and the period between them is the fault.</para>
/// </summary>
internal sealed class MissingLevelNumberReading(CommonTokenStream tokenStream, EarlyPeriodReading periods)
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

    /// <summary>Gives each entry without a level-number one, where the pass that just ran stopped at such an entry. Returns whether it did, in which case the caller parses again; an entry that has one is
    /// not asked about again, so the loop ends.</summary>
    public bool Revise(CobolParserCoreBase parser, IReadOnlyList<IToken> offenders)
    {
        var stopped = offenders.Where(IsTheFirstWordOfAnEntry).ToHashSet();
        if (stopped.Count == 0) return false;
        var found = EntriesWithoutALevelNumber(parser, stopped);
        if (!found.Exists(entry => stopped.Contains(entry.Word))) return false;
        _given.AddRange(found.Select(static entry => (entry.Word, entry.Section)));
        var openings = parser.AreaAOpenings.Select(i => tokenStream.Get(i)).ToList();
        VirtualTokens.Insert(tokenStream, [.. found.Select(static entry => (entry.Word.TokenIndex, VirtualTokens.At(new CommonToken(entry.Word), CobolLexer.INTEGERLIT, entry.Level)))]);
        parser.AreaAOpenings = openings.Select(static t => t.TokenIndex).ToHashSet();
        return true;
    }

    /// <summary>The entries of the data divisions without a level-number, in source order, each by its first word, with the level-number it is read with. A word other than a name may also go on with the
    /// entry before it, and is then none of them unless the pass <paramref name="stopped"/> there.</summary>
    private List<(IToken Word, Section Section, string Level)> EntriesWithoutALevelNumber(Parser parser, HashSet<IToken> stopped)
    {
        var found = new List<(IToken, Section, string)>();
        Section? section = null;
        Entry? before = null;
        IToken? previous = null;
        for (var token = TokenSpan.NextDefault(tokenStream, -1); token is { Type: not TokenConstants.EOF }; previous = token, token = TokenSpan.NextDefault(tokenStream, token.TokenIndex))
        {
            if (previous is null) continue;
            if (token.Type == CobolLexer.DIVISION) section = null;
            else if (token.Type == CobolLexer.SECTION && SectionOf(previous.Type) is { } opened) (section, before) = (opened, null);
            if (section is null || previous.Type != CobolLexer.DOT) continue;
            if (token.Type is CobolLexer.FD or CobolLexer.SD or CobolLexer.RD or CobolLexer.CD) before = null;
            else if (token.Type == CobolLexer.INTEGERLIT && int.TryParse(token.Text, out int level))
                before = new(level, token.Text, EntryFrom(token).ToHashSet(), ItemAt(before));
            else if (IsTheFirstWordOfAnEntry(token) && (token.Type == CobolLexer.IDENTIFIER || stopped.Contains(token) || !periods.GoesOnAfter(parser, previous, token)) && BeginsAnEntryOf(parser, section, token))
            {
                before = EntryAt(token, before);
                found.Add((token, section, before.Written));
            }
        }
        return found;
    }

    /// <summary>An entry: its level-number, as a number and as written, the types of its words, and the item before it.</summary>
    private sealed record Entry(int Level, string Written, HashSet<int> Words, Entry? Before)
    {
        public bool IsElementary { get; } =
            Words.Contains(CobolLexer.PIC) || Words.Contains(CobolLexer.USAGE) || Words.Contains(CobolLexer.CONSTANT) || Words.Contains(CobolLexer.TYPE);
    }

    /// <summary>The item that <paramref name="entry"/> describes, or, for a condition-name or a renaming entry, the one before it.</summary>
    private static Entry? ItemAt(Entry? entry) => entry switch
    {
        null => null,
        { Level: 66 or 88 } => entry.Before,
        _ => entry with { Before = null },
    };

    private bool IsTheFirstWordOfAnEntry(IToken word)
        => word.Channel == Lexer.DefaultTokenChannel && word.Type is not (TokenConstants.EOF or CobolLexer.INTEGERLIT or CobolLexer.DOT) && !VirtualTokens.IsVirtual(word)
           && TokenSpan.PreviousDefault(tokenStream, word.TokenIndex) is { Type: CobolLexer.DOT } period && !EndsAHeaderBeforeALevelIndicator(period);

    /// <summary>The file, communication and report sections hold their data entries under an FD, SD, CD or RD entry, so what is missing after the header of one is that entry's level indicator.</summary>
    private bool EndsAHeaderBeforeALevelIndicator(IToken period)
        => TokenSpan.PreviousDefault(tokenStream, period.TokenIndex) is { Type: CobolLexer.SECTION } section
           && TokenSpan.PreviousDefault(tokenStream, section.TokenIndex) is { Type: CobolLexer.FILE or CobolLexer.COMMUNICATION or CobolLexer.REPORT };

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

    /// <summary>The entry at <paramref name="word"/> with the level-number that draws no report of its own: that of its format (66, 88), or that of the item before it in its record, or, where that one is
    /// a group, that of its first item.</summary>
    private Entry EntryAt(IToken word, Entry? before)
    {
        var item = ItemAt(before);
        var entry = new Entry(1, "01", EntryFrom(word).ToHashSet(), item);
        if (entry.Words.Contains(CobolLexer.RENAMES)) return entry with { Level = 66, Written = "66" };
        if (before?.Level == 88 && !entry.IsElementary && entry.Words.Contains(CobolLexer.VALUE)) return entry with { Level = 88, Written = "88" };
        if (item is null) return entry;
        if (item.Level >= 49 || item.IsElementary) return entry with { Level = item.Level, Written = item.Written };
        int level = LevelAfter(word) is { } next && next > item.Level && next < 50 ? next : item.Level + 1;
        return entry with { Level = level, Written = $"{level:00}" };
    }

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
