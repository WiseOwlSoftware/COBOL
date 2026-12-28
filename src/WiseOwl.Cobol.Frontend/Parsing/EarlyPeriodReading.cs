// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// A separator period inside a sentence, an entry or a header is one fault, and nothing around it is. ISO §2023:8.3.5 SR3: "The separator period shall be used
/// only to indicate the end of a sentence, or as shown in formats", so the period after the PICTURE clause of <c>01 A PIC 99. VALUE 7.</c> stands
/// where no format shows one. The parse ends the entry there and meets a word that begins none, so every rule up to the compilation group ends:
/// the recovery would skip the rest of the text and blame its correct END PROGRAM. So the period is taken out of the text the parse reads and the
/// source is parsed again (<see cref="ReservationGateRewriter.ParseToFixpoint"/>, as <see cref="UnbalancedParenthesisReading"/> does): the entry is
/// judged as if it were whole, and the period is reported once (<see cref="Violations"/>).
/// <para>The grammar says which period that is: one where a pass stopped, and where the words from the start of the entry or header to it go on with
/// the word after it. When a pass has found one, the periods whose next word follows no period in any format are taken in the same round, so a text with many costs no
/// round for each.</para>
/// <para>Where the words after the period write a clause again that the entry already has, they are an entry of their own that lacks its level-number, and the period is right.</para>
/// <para>In a list of clauses that no format closes one by one, the words after a period may be the rest of the clause before it (<c>SAME RECORD AREA FOR F. G.</c>): that clause takes them, and no other
/// does.</para>
/// <para>In a sentence each statement has its end at the period, and what follows is a sentence of its own. There a period is early only where the text on both sides of it is one
/// whole sentence, and the word after it begins neither a statement nor a phrase, each of which has its own report (COBOL9642).</para>
/// </summary>
internal sealed class EarlyPeriodReading(CommonTokenStream tokenStream)
{
    private readonly List<IToken> _taken = [];

    /// <summary>Was any period taken out of the text?</summary>
    public bool Any => _taken.Count > 0;

    /// <summary>Takes the early periods the pass that just ran stopped at out of the stream. Returns whether there was one, in which case the caller
    /// parses again; each round takes at least one more token, so the loop ends.</summary>
    public bool Revise(Parser parser, IParseTree tree, IReadOnlyList<IToken> offenders)
    {
        HashSet<int>? commentEntries = null;
        int before = _taken.Count;
        bool first = true;
        foreach (var offender in offenders)
        {
            if (offender.Channel != Lexer.DefaultTokenChannel || offender.Type == TokenConstants.EOF) continue;
            var (period, next) = offender.Type == CobolLexer.DOT
                ? (offender, TokenSpan.NextDefault(tokenStream, offender.TokenIndex))
                : (TokenSpan.PreviousDefault(tokenStream, offender.TokenIndex), offender);
            // A name follows many periods, so after another fault it may be what that fault left behind. The first word a pass refuses is not.
            if (period is { Type: CobolLexer.DOT } && next is { Type: not TokenConstants.EOF } && IsNoPartOfTheTextAsWritten(period)
                && (ReadsAsAPicture(period, next) || (first || FollowsNoPeriod(next)) && (period == offender || !BeginsWhatItsHeadIsMissingFrom(next)) && GoesOnAfter(parser, period, next) || MakesOneSentence(parser, period, next)))
                Take(period);
            first = false;
        }
        foreach (var period in PeriodsInsideAClause(parser, tree))
            if (IsNoPartOfTheTextAsWritten(period)) Take(period);
        if (_taken.Count == before) return false;
        for (int i = 0; i < tokenStream.Size; i++)
            if (tokenStream.Get(i) is { Type: CobolLexer.DOT, Channel: Lexer.DefaultTokenChannel } period
                && TokenSpan.NextDefault(tokenStream, i) is { Type: not TokenConstants.EOF } next && FollowsNoPeriod(next)
                && IsNoPartOfTheTextAsWritten(period) && GoesOnAfter(parser, period, next))
                Take(period);
        tokenStream.Seek(0);
        return true;

        bool IsNoPartOfTheTextAsWritten(IToken period) =>
            !MissingPeriodStream.IsVirtual(period) && TokenSpan.NextDefault(tokenStream, period.TokenIndex) is not VirtualTokens.Guessed && !(commentEntries ??= CommentEntryTokens.Of(tree)).Contains(period.TokenIndex);

        void Take(IToken period)
        {
            ((IWritableToken)period).Channel = Lexer.Hidden;
            _taken.Add(period);
        }
    }

    /// <summary>The words that the clause lists of the divisions before the PROCEDURE DIVISION hold and none of their formats prints, in source order.</summary>
    private static IEnumerable<CobolParserCore.UnrecognizedClauseContext> RunsNoFormatPrints(IParseTree tree)
    {
        var open = new Stack<IParseTree>([tree]);
        while (open.TryPop(out var node))
        {
            if (node is CobolParserCore.UnrecognizedClauseContext run) yield return run;
            else if (node is not CobolParserCore.ProcedureDivisionContext)
                for (int i = node.ChildCount - 1; i >= 0; i--) open.Push(node.GetChild(i));
        }
    }

    /// <summary>The periods that part a clause from words that it takes (<c>SAME RECORD AREA FOR F. G.</c>). A name that nothing before the words writes is no operand of the clause but the first word of
    /// one the format does not have.</summary>
    private List<IToken> PeriodsInsideAClause(Parser parser, IParseTree tree)
    {
        var periods = new List<IToken>();
        Dictionary<string, int>? firstWritten = null;
        ParserRuleContext? taken = null;     // the last run found to be the rest of the clause, which the walk has read with it
        ResimulationWalk? walk = null;
        foreach (var run in RunsNoFormatPrints(tree))
        {
            if (TokenSpan.PreviousDefault(tokenStream, run.Start.TokenIndex) is not { Type: CobolLexer.DOT } period || ClauseBefore(run) is not { } clause) continue;
            firstWritten ??= FirstWritten();
            var words = Words(run);
            if (words.Exists(word => word.Type == CobolLexer.IDENTIFIER && firstWritten[word.Text] >= run.Start.TokenIndex)) continue;
            if (walk is null || clause != taken)
            {
                walk = ResimulationWalk.AtTheStartOf(parser, clause.RuleIndex, skipsErrorProductions: true);
                if (!Words(clause).TrueForAll(word => walk.Consume(word.Type))) continue;
            }
            if (!words.TrueForAll(word => walk.Consume(word.Type))) continue;
            taken = run;
            periods.Add(period);
        }
        return periods;

        Dictionary<string, int> FirstWritten()
        {
            var found = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            for (int i = 0; i < tokenStream.Size; i++) found.TryAdd(tokenStream.Get(i).Text, i);
            return found;
        }

        List<IToken> Words(ParserRuleContext node)
        {
            var found = new List<IToken>();
            for (var word = node.Start; word is not null && word.TokenIndex <= node.Stop.TokenIndex; word = TokenSpan.NextDefault(tokenStream, word.TokenIndex))
                if (word.Type != CobolLexer.DOT) found.Add(word);
            return found;
        }
    }

    /// <summary>The clause, or the run of words, before <paramref name="run"/> in its list, or null where the run is the first.</summary>
    private static ParserRuleContext? ClauseBefore(ParserRuleContext run)
    {
        ParserRuleContext item = run;
        while (item.Parent is ParserRuleContext { Start: var start } outer && start == run.Start) item = outer;
        if (item.Parent is not ParserRuleContext list) return null;
        int at = list.children.IndexOf(item) - 1;
        while (at >= 0 && list.GetChild(at) is ITerminalNode) at--;
        if (at < 0 || list.GetChild(at) is not ParserRuleContext { Start: not null, Stop: not null } before) return null;
        while (before is not CobolParserCore.UnrecognizedClauseContext && before.ChildCount == 1 && before.GetChild(0) is ParserRuleContext only) before = only;
        return before;
    }

    /// <summary>The symbols a character-string of the PICTURE clause is written with (ISO §2023:13.18.40.3), the digits and parentheses of a repetition among them.</summary>
    private const string PictureSymbols = "ABCDENPRSUVXZ0123456789()+-*/,.$";

    /// <summary>Does the PICTURE clause's character-string follow <paramref name="period"/>, which stands after the word PICTURE or its IS? The lexer has read it as ordinary words, so where it
    /// does they become the one token it is.</summary>
    private bool ReadsAsAPicture(IToken period, IToken next)
    {
        var before = TokenSpan.PreviousDefault(tokenStream, period.TokenIndex);
        if (before is { Type: CobolLexer.IS }) before = TokenSpan.PreviousDefault(tokenStream, before.TokenIndex);
        if (before is not { Type: CobolLexer.PIC }) return false;
        var parts = new List<IToken> { next };
        var after = TokenSpan.NextDefault(tokenStream, next.TokenIndex);
        for (; after is { Type: not (TokenConstants.EOF or CobolLexer.DOT) } && after.StartIndex == parts[^1].StopIndex + 1; after = TokenSpan.NextDefault(tokenStream, after.TokenIndex))
            parts.Add(after);
        string text = string.Concat(parts.Select(t => t.Text));
        // An integer or a level indicator before a name begins the next entry, and a level-number is no character-string.
        if (after is { Type: CobolLexer.IDENTIFIER } || text.All(char.IsAsciiDigit) && text.Any(c => c != '9')
            || !text.All(c => PictureSymbols.Contains(char.ToUpperInvariant(c), StringComparison.Ordinal))) return false;
        foreach (var part in parts.Skip(1)) ((IWritableToken)part).Channel = Lexer.Hidden;
        var whole = (CommonToken)next;
        (whole.Type, whole.Text, whole.StopIndex) = (CobolLexer.PIC_STRING, text, parts[^1].StopIndex);
        return true;
    }

    /// <summary>May <paramref name="next"/>, refused after a period that ends a whole entry, begin a text whose first words are missing: a name the entry that lacks its level-number, or the
    /// paragraph of a program that lacks its PROCEDURE DIVISION header, and a verb the statement of one? That is the fault then, and not the period.</summary>
    private static bool BeginsWhatItsHeadIsMissingFrom(IToken next) => next.Type == CobolLexer.IDENTIFIER || ParserGrammarFacts.StatementOpeners.Contains(next.Type);

    private static bool FollowsNoPeriod(IToken next) => !ParserGrammarFacts.TokensAfterAPeriod.Contains(next.Type);

    /// <summary>How many periods a header may show before its last (<c>PROGRAM-ID. P.</c>).</summary>
    private const int PeriodsWithinAHeader = 2;

    /// <summary>Is there an entry or a header whose format takes the words up to <paramref name="period"/> and then, without the period, <paramref name="next"/>?</summary>
    public bool GoesOnAfter(Parser parser, IToken period, IToken next)
    {
        var after = TokenSpan.NextDefault(tokenStream, next.TokenIndex);
        // No entry prints SECTION or DIVISION: the word before it is the header's (FILE SECTION, though FILE STATUS is a clause).
        if (after is { Type: CobolLexer.SECTION or CobolLexer.DIVISION }) return false;
        // An integer may be the level-number of the next entry, which the word after it then belongs to.
        bool isALevelNumber = next.Type == CobolLexer.INTEGERLIT && (after is null or { Type: CobolLexer.DOT or CobolLexer.IDENTIFIER }
            || ResimulationWalk.AtTheStartOf(parser, CobolParserCore.RULE_dataDescriptionEntry, skipsErrorProductions: true).TakesAll([next.Type, after.Type]));
        if (isALevelNumber) return false;
        var words = next.Type == CobolLexer.INTEGERLIT ? new List<int> { after!.Type, next.Type } : [next.Type];
        int written = words.Count;
        int periods = 0;
        for (var at = TokenSpan.PreviousDefault(tokenStream, period.TokenIndex); ; at = TokenSpan.PreviousDefault(tokenStream, at.TokenIndex))
        {
            if (at is null or { Type: CobolLexer.DOT })
            {
                // Words that begin with a verb are a sentence, whatever division they stand in.
                if (words.Count == written || periods == 0 && ParserGrammarFacts.StatementOpeners.Contains(words[^1])) return false;
                foreach (int rule in ParserGrammarFacts.RulesOfOnePeriod)
                    if (parser.Atn.NextTokens(parser.Atn.ruleToStartState[rule]).Contains(words[^1])
                        && ResimulationWalk.AtTheStartOf(parser, rule, skipsErrorProductions: true).TakesAll([.. Enumerable.Reverse(words)]))
                        return !RepeatsAClause(rule, words.Skip(written), next);
                if (at is null || periods++ == PeriodsWithinAHeader) return false;
            }
            words.Add(at.Type);
        }
    }

    /// <summary>Does the text from <paramref name="next"/> to its period write a clause that the words <paramref name="before"/> of the entry <paramref name="rule"/> already hold? A clause stands once
    /// in an entry, so the two are two entries and the second lacks its level-number: the period is right.</summary>
    private bool RepeatsAClause(int rule, IEnumerable<int> before, IToken next)
    {
        var clauses = ParserGrammarFacts.ClauseWords(rule);
        var written = before.Where(clauses.Contains).ToHashSet();
        for (var at = next; written.Count > 0 && at is { Type: not (TokenConstants.EOF or CobolLexer.DOT) }; at = TokenSpan.NextDefault(tokenStream, at.TokenIndex))
            if (written.Contains(at.Type)) return true;
        return false;
    }

    /// <summary>Is the text from the period before <paramref name="period"/> to the one after it a whole sentence without it?</summary>
    private bool MakesOneSentence(Parser parser, IToken period, IToken next)
    {
        if (ParserGrammarFacts.StatementOpeners.Contains(next.Type) || ConditionalPhraseAssociation.PhraseAt(tokenStream, next.TokenIndex) is not null
            || ParserGrammarFacts.HeaderWords.Contains(next.Type) || TokenSpan.NextDefault(tokenStream, next.TokenIndex) is null or { Type: CobolLexer.DOT or CobolLexer.SECTION })
            return false;
        var walk = ResimulationWalk.AtTheStartOf(parser, CobolParserCore.RULE_sentence, skipsErrorProductions: true);
        bool takes = false;
        foreach (var token in TokenSpan.Sentence(tokenStream, TokenSpan.SentenceStart(tokenStream, period.TokenIndex), period.TokenIndex))
            if (token != period && !(takes = walk.Consume(token.Type))) return false;
        for (var at = next; takes && at is not null; at = TokenSpan.NextDefault(tokenStream, at.TokenIndex))
        {
            if (!walk.Consume(at.Type)) return false;
            if (at.Type == CobolLexer.DOT) return true;
        }
        return false;
    }

    /// <summary>The report of each period taken, in source order.</summary>
    public IEnumerable<ScreenViolation> Violations(EditionInfo edition)
        => _taken.OrderBy(t => t.TokenIndex).Select(t => new ScreenViolation(t, DiagnosticCatalog.EarlySeparatorPeriod,
            $"this separator period stands before the end of its sentence, entry or header, which goes on with '{TokenSpan.NextDefault(tokenStream, t.TokenIndex)?.Text}': "
            + "a separator period is written only at the end of a sentence or where a format shows it "
            + $"({EditionInfo.Designated(edition.Cite("§1985:IV.4.2.1 SR3", "§2023:8.3.5 SR3", y2002: "§2002:8.3.2 SR3", y2014: "§2014:8.3.2 SR3"))})"));
}
