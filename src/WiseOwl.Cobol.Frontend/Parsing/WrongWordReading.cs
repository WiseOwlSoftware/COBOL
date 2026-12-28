// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Atn;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// One wrong, missing or surplus word that a pass reported more than once: the word is the one fault, and what the pass reported for its sake is none.
/// <para>What the pass made of the wrong word decides how it nests the statements after it, and a phrase or a scope terminator there may then meet no statement of its own. A scope terminator ends
/// "the most-recently preceding unterminated statement" of its kind (ISO §2023:14.5.3.2 GR1), and where the word stands for the verb of a CALL, that statement is not there. In
/// <c>"C1" ON EXCEPTION DISPLAY A END-CALL</c> the END-CALL is right; in <c>PERFORM 3 TIMES DISPLAY A =</c> the PERFORM lacks nothing but what the <c>=</c> stands for.</para>
/// <para>A wrong word of a header or an end marker has its effect past the period: <c>SECTION DECLARATIVES.</c> for END DECLARATIVES leaves the declarative portion without its end.</para>
/// <para>So where a text between two periods has more than one report, or a header or an end marker has one of several, the grammar is asked whether it takes the text with fewer words put right than
/// there are reports: each taken out, put in, or read as another word. If it does, each of these words keeps its report, the text is read with it put right, and the source is parsed again
/// (<see cref="ReservationGateRewriter.ParseToFixpoint"/>). A second fault is a second word the grammar refuses, or one that the next pass reports. A wrong word that the pass did not report stays as it is written, and the next pass reports it. A text whose next pass does not report less is
/// read as it was written.</para>
/// </summary>
internal sealed class WrongWordReading(CommonTokenStream tokenStream)
{
    /// <summary>How a word is put right: another word is put before it, it is read as another, or it is taken out.</summary>
    private enum Change { Insert, Replace, Remove }

    /// <summary>One word put right.</summary>
    private readonly record struct Repair(IToken At, Change Change, int Type);

    /// <summary>A text that was read with words put right: its first word, the number of its reports before, the reports it keeps, the wrong words the pass did not report, the tokens put in, and what undoes
    /// the other changes.</summary>
    private sealed record Reread(IToken First, int Reports, List<Diagnostic> Kept, List<IToken> Unreported, List<IToken> Put, List<Action> Undo);

    private readonly List<Reread> _reread = [];

    /// <summary>The number of reports of the pass before the last one.</summary>
    private int _reports;

    /// <summary>How many times a text was asked about, by the offset of its first word.</summary>
    private readonly Dictionary<int, int> _asked = [];

    /// <summary>How many times a text is asked about at most: again where it had wrong words that the pass did not report.</summary>
    private const int MostRounds = 4;

    /// <summary>The texts that the last pass read with a word put right.</summary>
    private readonly List<Reread> _onTrial = [];

    /// <summary>The offsets of the first words of the texts that are asked about again.</summary>
    private readonly HashSet<int> _again = [];

    /// <summary>How many words before the one the grammar refuses the wrong or missing word may stand: the statement before takes the first words of what follows it for its operands
    /// (<c>DISPLAY A 2 TIMES</c>).</summary>
    private const int WordsBefore = 3;

    /// <summary>Was any word put right?</summary>
    public bool Any => _reread.Count > 0;

    /// <summary>The report of each word put right.</summary>
    public IEnumerable<Diagnostic> Reports => _reread.SelectMany(static r => r.Kept);

    /// <summary>The words <paramref name="offenders"/> that a pass reported, by the offset of the first word of their text.</summary>
    private Dictionary<int, List<IToken>> TextsOf(IReadOnlyList<IToken> offenders)
        => offenders.Where(static o => o.Type != TokenConstants.EOF && o.Channel == Lexer.DefaultTokenChannel)
            .DistinctBy(static o => o.TokenIndex).GroupBy(o => FirstOf(o).StartIndex).ToDictionary(static g => g.Key, static g => g.ToList());

    /// <summary>Undoes what did not spare the pass that just ran a report. Returns whether the text is another one, in which case the caller parses again, before anything else is read out of the pass.</summary>
    public bool Settle(CobolParserCoreBase parser, IReadOnlyList<IToken> offenders)
    {
        if (_onTrial.Count == 0) return false;
        var undone = new List<Reread>();
        var texts = TextsOf(offenders);
        // A word that was known to be wrong and is reported now is no report the change has brought, nor are those after it in its text.
        int Brought(Reread tried) => !texts.TryGetValue(tried.First.StartIndex, out var left) ? 0
            : left.TakeWhile(l => !tried.Unreported.Exists(u => u.StartIndex == l.StartIndex)).Count();
        bool spares = texts.Where(t => !_onTrial.Exists(tried => tried.First.StartIndex == t.Key)).Sum(static t => t.Value.Count) + _onTrial.Sum(t => t.Kept.Count + Brought(t)) < _reports;
        foreach (var tried in _onTrial)
        {
            int first = tried.First.StartIndex;
            if (spares && Brought(tried) + tried.Kept.Count <= tried.Reports)
            {
                if (tried.Unreported.Count > 0 && _asked[first] < MostRounds) _again.Add(first);
                continue;
            }
            foreach (var undo in tried.Undo) undo();
            _reread.Remove(tried);
            undone.Add(tried);
        }
        _onTrial.Clear();
        if (undone.Count == 0) return false;
        ChangeTheStream(parser, () => VirtualTokens.Remove(tokenStream, undone.SelectMany(static u => u.Put).ToHashSet()));
        return true;
    }

    /// <summary>Puts right the words that the pass which just ran reported more than once. Returns whether the text is another one, in which case the caller parses again; a text is asked about
    /// <see cref="MostRounds"/> times at most, so the loop ends.</summary>
    public bool Revise(CobolParserCoreBase parser, IReadOnlyList<IToken> offenders, IReadOnlyList<Diagnostic> reports)
    {
        var texts = TextsOf(offenders);
        _reports = texts.Sum(static t => t.Value.Count);
        var inserted = new List<(int Before, IToken Token)>();
        DefinitionExtents? extents = null;
        foreach (var (first, stopped) in texts)
        {
            int asked = _asked.GetValueOrDefault(first);
            if (offenders.Count < 2 || asked > 0 && !_again.Remove(first)) continue;
            _asked[first] = asked + 1;
            if (WordsPutRight(parser, extents ??= new(tokenStream, parser.CobolWords), stopped, reports) is not { Length: > 0 } found) continue;
            var reread = new Reread(FirstOf(stopped[0]), stopped.Count, [.. found.Select(static f => f.Report).OfType<Diagnostic>()],
                [.. found.Where(static f => f.Report is null).Select(static f => f.Refused)], [], []);
            foreach (var wrong in found)
                if (wrong.Report is not null) Apply(wrong.Repair, reread, inserted);
            _reread.Add(reread);
            _onTrial.Add(reread);
        }
        if (_onTrial.Count == 0) return false;
        ChangeTheStream(parser, () => VirtualTokens.Insert(tokenStream, [.. inserted.OrderBy(static i => i.Before)]));
        return true;
    }

    /// <summary>Makes <paramref name="change"/>, which moves the tokens of the stream, and goes back to its start.</summary>
    private void ChangeTheStream(CobolParserCoreBase parser, Action change)
    {
        var openings = parser.AreaAOpenings.Select(i => tokenStream.Get(i)).ToList();
        change();
        parser.AreaAOpenings = openings.Select(static t => t.TokenIndex).ToHashSet();
        tokenStream.Seek(0);
    }

    /// <summary>The first word of the text between two periods that holds <paramref name="word"/>.</summary>
    private IToken FirstOf(IToken word)
    {
        var first = word;
        while (TokenSpan.PreviousDefault(tokenStream, first.TokenIndex) is { Type: not CobolLexer.DOT } before) first = before;
        return first;
    }

    private void Apply(Repair repair, Reread reread, List<(int Before, IToken Token)> inserted)
    {
        var last = TokenSpan.PreviousDefault(tokenStream, repair.At.TokenIndex);
        var (beforeLast, lastType) = (last is null ? null : TokenSpan.PreviousDefault(tokenStream, last.TokenIndex)?.Type, last?.Type);
        var next = repair.Change == Change.Insert ? repair.At : TokenSpan.NextDefault(tokenStream, repair.At.TokenIndex);
        if (repair.Change != Change.Remove)
        {
            var put = VirtualTokens.At(new VirtualTokens.Guessed(repair.At), repair.Type, TextOf(repair.Type, repair.At));
            inserted.Add((repair.At.TokenIndex, put));
            reread.Put.Add(put);
            (beforeLast, lastType) = (lastType, repair.Type);
        }
        if (repair.Change != Change.Insert)
        {
            var word = (IWritableToken)repair.At;
            reread.Undo.Add(() => word.Channel = Lexer.DefaultTokenChannel);
            word.Channel = Lexer.Hidden;
        }
        for (int i = 0; i < WordsReadByThoseBefore && next is not null; i++, next = TokenSpan.NextDefault(tokenStream, next.TokenIndex))
        {
            int type = TypeAfter(beforeLast, lastType, next.Type);
            if (type != next.Type)
            {
                var (word, before) = ((IWritableToken)next, next.Type);
                reread.Undo.Add(() => word.Type = before);
                word.Type = type;
            }
            (beforeLast, lastType) = (lastType, type);
        }
    }

    /// <summary>The text of a word of type <paramref name="type"/> that <paramref name="word"/> is read as, or that is put before it. A name is one that no other word of the source is, so the source
    /// neither declares nor names anything else with it.</summary>
    private static string TextOf(int type, IToken word) => CobolParserCore.DefaultVocabulary.GetLiteralName(type)?.Trim('\'') ?? (type == CobolLexer.IDENTIFIER ? $"NAME-AT-{word.StartIndex}" : word.Text);

    /// <summary>How many words after one can be read otherwise for its sake (<see cref="TypeAfter"/>).</summary>
    private const int WordsReadByThoseBefore = 2;

    /// <summary>The type of a word of type <paramref name="type"/> after the two before it (<see cref="ExitPerformRewriter"/>).</summary>
    private static int TypeAfter(int? beforeLast, int? last, int type)
        => last == CobolLexer.EXIT && beforeLast != CobolLexer.UNTIL && type is CobolLexer.PERFORM or CobolParserCore.PERFORM_INLINE ? CobolParserCore.EXIT_PERFORM : type;

    /// <summary>The words that a header or an end marker may lack: the first word of either, and a name.</summary>
    private static readonly Lazy<int[]> s_headerWords = new(static () => [CobolLexer.END, .. ParserGrammarFacts.HeaderWords.ToIntegerList().Where(static t => t != CobolLexer.IDENTIFIER), CobolLexer.IDENTIFIER]);

    /// <summary>The words by which a statement goes on after one it holds, its terminator apart.</summary>
    private static readonly Lazy<int[]> s_goingOn = new(static () => [.. ParserGrammarFacts.StatementsWithATerminator
        .SelectMany(static rule => ParserGrammarFacts.TokensAfterANestedStatement(rule).ToIntegerList()).Distinct()
        .Where(static t => t is not (CobolLexer.IDENTIFIER or CobolLexer.DOT) && !ParserGrammarFacts.ScopeTerminators.ContainsKey(t))]);

    /// <summary>The words that a sentence may lack: the terminator and the verb of a statement, the word that goes on with a statement after one it holds (WHEN, ELSE, NOT), the first word of a
    /// header, and a name.</summary>
    private static readonly Lazy<int[]> s_words = new(static () =>
        [.. ParserGrammarFacts.ScopeTerminators.Keys, .. ParserGrammarFacts.StatementOpeners.ToIntegerList().Where(static t => t != CobolLexer.IDENTIFIER), .. s_goingOn.Value, .. s_headerWords.Value]);

    /// <summary>The words that a sentence may lack where <paramref name="here"/> stands: those it may lack anywhere first, then every other keyword that the statement there goes on with
    /// (the CONTENT of BY CONTENT).</summary>
    private static int[] WordsDueAt(ReadingWalk here) => [.. s_words.Value, .. here.Keywords.ToIntegerList()
        .Where(static type => type > 0 && CobolParserCore.DefaultVocabulary.GetLiteralName(type) is { } name && char.IsAsciiLetter(name[1])).Except(s_words.Value)];

    /// <summary>A wrong word: how it is put right, the word that the grammar refused for its sake, and the report it keeps, or null where the pass did not report it.</summary>
    private readonly record struct Wrong(Repair Repair, IToken Refused, Diagnostic? Report);

    /// <summary>One way to read a text with words put right: where the grammar stands, and the words.</summary>
    private sealed record Way(ReadingWalk Walk, Wrong[] Words)
    {
        /// <summary>The words that may be wrong if the grammar refuses the next one, each with the walk that stands before it.</summary>
        public List<(int Word, ReadingWalk Walk)> Before { get; } = [];
    }

    /// <summary>How many ways to read a text are followed at once. What a wrong word stood for can show at the end of the text only: the END-ADD and the END-PERFORM that a word after an ADD may be both let
    /// the sentence go on.</summary>
    private const int MaxWays = 8;

    /// <summary>The words that, put right, make the text whole that holds the words <paramref name="stopped"/>, each with the report it keeps: none where the text has no more reports than wrong
    /// words that the pass reported.</summary>
    /// <param name="parser">The parser of the pass.</param>
    /// <param name="extents">The definitions of the source.</param>
    /// <param name="stopped">The words of the text that the pass reported, in report order.</param>
    /// <param name="reports">What the pass reported.</param>
    private Wrong[] WordsPutRight(CobolParserCoreBase parser, DefinitionExtents extents, List<IToken> stopped, IReadOnlyList<Diagnostic> reports)
    {
        var first = FirstOf(stopped[0]);
        if (stopped.Count > 1) return WordsPutRight(parser, extents, first, first, stopped, reports);
        // Which header a wrong word was to begin, the header before it says.
        return (TokenSpan.PreviousDefault(tokenStream, first.TokenIndex) is { } period
                && WordsPutRight(parser, extents, FirstOf(TokenSpan.PreviousDefault(tokenStream, period.TokenIndex) ?? period), first, stopped, reports) is { Length: > 0 } found)
            ? found : WordsPutRight(parser, extents, first, first, stopped, reports);
    }

    /// <summary>The words of the text from <paramref name="first"/> on that, put right, make it whole, read from <paramref name="from"/>, the first word of a text.</summary>
    private Wrong[] WordsPutRight(CobolParserCoreBase parser, DefinitionExtents extents, IToken from, IToken first, List<IToken> stopped, IReadOnlyList<Diagnostic> reports)
    {
        var words = new List<IToken>();
        for (var at = from; at is { Type: not TokenConstants.EOF }; at = TokenSpan.NextDefault(tokenStream, at.TokenIndex))
        {
            words.Add(at);
            if (at.Type == CobolLexer.DOT && at.TokenIndex >= first.TokenIndex) break;
        }
        // The words after the END of an end marker are the kind of the definition that ends there, and its name.
        int markerAt = words.FindIndex(word => extents.KindEndedAt(word) is not null);
        int[] marker = markerAt < 0 ? [] : [extents.KindEndedAt(words[markerAt])!.Value, CobolLexer.IDENTIFIER];
        var ways = new List<Way>
        {
            new(new ReadingWalk(parser, s_starts.Value.Where(start => stopped.Count > 1 || start.ruleIndex != CobolParserCore.RULE_sentence)
                .Select(static start => (start, Enumerable.Empty<ATNState>())), skipsErrorProductions: true), []),
        };
        int i = 0;
        while (i < words.Count)
        {
            foreach (var way in ways)
            {
                way.Before.Add((i, way.Walk.Fork()));
                if (way.Before.Count > WordsBefore + 1) way.Before.RemoveAt(0);
            }
            var goOn = ways.FindAll(way => way.Walk.Over(words[i].Type));
            if (goOn.Count > 0) (ways, i) = (goOn, i + 1);
            else if (words[i].TokenIndex < first.TokenIndex || PutRight(i) is not { Count: > 0 } next) return [];
            else ways = next;
        }
        // Every word put right keeps its report. The others of the text are what these explain.
        // A header or an end marker of one report has its one wrong word.
        return ways.Find(way => way.Words.Count(static wrong => wrong.Report is not null) is > 0 and var kept && (stopped.Count == 1 ? way.Words.Length == 1 : kept < stopped.Count))?.Words ?? [];

        // The ways that go furthest past the word at `refused`, which none of the present ones takes; `i` is the first word they refuse then.
        List<Way>? PutRight(int refused)
        {
            var furthest = new List<(Way From, Repair Repair, ReadingWalk Walk)>();
            int through = refused + 1;
            var before = new HashSet<(int, object)>();
            foreach (var way in ways)
                foreach (var (place, here) in Enumerable.Reverse(way.Before))
                    if (place != markerAt && words[place].TokenIndex >= first.TokenIndex && before.Add((place, here.Here)))
                        foreach (var repair in GoesOnWithItsStatement(place, here) ? RepairsAt(words[place], WordsDueAt(here), isDue: false).Where(static r => r.Change == Change.Insert) : RepairsAt(words[place], markerAt >= 0 && place > markerAt ? marker : stopped.Count == 1 ? s_headerWords.Value : WordsDueAt(here), isDue: words[place] == first || markerAt >= 0 && place > markerAt))
                        {
                            var walk = here.Fork();
                            int reached = Reach(walk, repair, place);
                            if (reached < through) continue;
                            if (reached > through) furthest.Clear();
                            through = reached;
                            if (furthest.Count < MaxWays && !furthest.Exists(known => known.Walk.Here == walk.Here)) furthest.Add((way, repair, walk));
                        }
            i = through;
            // The pass may have read the wrong word some other way and stopped at one after it, before the next that the grammar refuses.
            int refusedNext = through < words.Count ? words[through].TokenIndex : int.MaxValue;
            var found = new List<Way>();
            foreach (var (from, repair, walk) in furthest)
            {
                var own = stopped.Find(s => s.TokenIndex >= repair.At.TokenIndex && s.TokenIndex <= words[refused].TokenIndex)
                    ?? stopped.Find(s => s.TokenIndex > words[refused].TokenIndex && s.TokenIndex < refusedNext);
                var report = own is null ? null : reports.FirstOrDefault(r => r.Severity == DiagnosticSeverity.Error && r.Span.Start == own.StartIndex);
                if (own is null == report is null) found.Add(new(walk, [.. from.Words, new(repair, words[refused], report)]));
            }
            return found;
        }

        // Is the word at `place` the scope terminator or the next phrase of a statement that lacks the statement it is to hold (IF A = 1 END-IF)? It belongs to that one (§2023:14.5.3.2 GR1), and what
        // is missing stands before it, unless no text goes on so after it (PERFORM UNTIL A END-PERFORM > 4).
        bool GoesOnWithItsStatement(int place, ReadingWalk here)
        {
            if (!ParserGrammarFacts.ScopeTerminators.ContainsKey(words[place].Type) && !s_goingOn.Value.Contains(words[place].Type)) return false;
            var walk = here.Fork();
            return !walk.Takes(words[place].Type) && walk.OverAsKeyword(CobolLexer.CONTINUE) && walk.Over(words[place].Type)
                && (walk.Takes(words[place + 1].Type) || ParserGrammarFacts.ScopeTerminators.ContainsKey(words[place + 1].Type) || s_goingOn.Value.Contains(words[place + 1].Type));
        }

        // the first word that `walk` refuses, or the end of the text, with `repair` made at the word at `place`
        int Reach(ReadingWalk walk, Repair repair, int place)
        {
            // A keyword is put right as one: where a name may stand, it is a name that is missing.
            if (repair.Change != Change.Remove
                && !(repair.Type == CobolLexer.IDENTIFIER ? walk.Over(repair.Type) : walk.OverAsKeyword(repair.Type))) return 0;
            int at = repair.Change == Change.Insert ? place : place + 1;
            int?[] last = [place > 1 ? words[place - 2].Type : null, place > 0 ? words[place - 1].Type : null, repair.Type];
            var (two, one) = repair.Change == Change.Remove ? (last[0], last[1]) : (last[1], last[2]);
            for (; at < words.Count; at++)
            {
                int type = TypeAfter(two, one, words[at].Type);
                if (!walk.Over(type)) break;
                (two, one) = (one, type);
            }
            return at;
        }
    }

    /// <summary>Where a text between two periods begins: a sentence, an entry, a header or an end marker.</summary>
    private static readonly Lazy<ATNState[]> s_starts = new(static () =>
        [.. ParserGrammarFacts.RulesOfOnePeriod.Append(CobolParserCore.RULE_sentence).Select(static rule => (ATNState)CobolParserCore._ATN.ruleToStartState[rule]),
         .. Enumerable.Range(0, CobolParserCore.ruleNames.Length).Where(static rule => DefinitionExtents.IsADefinition(rule) || rule == CobolParserCore.RULE_declarativePart)
             .SelectMany(ParserGrammarFacts.StatesOf).Where(static state => ParserGrammarFacts.TokenEdges(state).Any(static edge => edge.Label is { Count: 1 } label && label.Contains(CobolLexer.END)))]);

    /// <summary>The ways to put <paramref name="word"/> right with one of the words <paramref name="types"/>, or without it, the likeliest first: a word too many is likelier than another statement
    /// inside the one that holds it, unless a word is due there: the first of a text, which says what the text is, and those of an end marker.</summary>
    private static IEnumerable<Repair> RepairsAt(IToken word, int[] types, bool isDue)
    {
        if (word.Type != CobolLexer.DOT)
        {
            if (!isDue) yield return new(word, Change.Remove, word.Type);
            foreach (int type in types) yield return new(word, Change.Replace, type);
            if (isDue) yield return new(word, Change.Remove, word.Type);
        }
        foreach (int type in types) yield return new(word, Change.Insert, type);
    }
}
