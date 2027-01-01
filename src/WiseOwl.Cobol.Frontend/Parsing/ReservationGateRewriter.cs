// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The token-level §2023:8.9 reservation gate. ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used as
/// user-defined words or system-names": and §2023:8.9 reserves a word per EDITION, so one lexer token (GOBACK, NULL,
/// ALTER, CONSTANT, …) is a keyword at some editions and a legal user-defined word at the others.
/// <para><b>Why it is not a predicate.</b> A predicate on a <c>cobolWord</c> alternative would not work: ANTLR evaluates a
/// semantic predicate only at the left edge of the decision it is predicting, and <c>cobolWord</c> sits deep inside every
/// reference, so for every enclosing decision the gate would be invisible. At COBOL-2002, where NULL is reserved,
/// <c>SET P TO NULL</c> would choose the SET-to-identifier format on the strength of a NULL "name" the predicate then
/// refuses, and legal source would fail to parse.</para>
/// <para><b>What it is instead.</b> A gated word is never a <c>cobolWord</c> alternative; it stays its keyword
/// token, and its only grammar home is the generated <c>reservedGatedWord</c> rule that every definition slot
/// offers, and <c>procedureName</c> with it, the procedure-name REFERENCES included (a reference matches
/// it only where no keyword reading of the word parses). A parse that matches it there at an edition where §2023:8.9 leaves
/// the word FREE has found a user-defined word
/// (<see cref="EditionWordPredicates.FreeGatedDeclarations"/>); this rewriter then retypes every occurrence of that
/// word to <c>IDENTIFIER</c> and the source is parsed again, so the authoritative parse (every prediction in it)
/// sees a plain user-defined word. The second witness is a syntax error whose offending token is such a free word
/// (<see cref="EditionWordPredicates.NoteGatedOffender"/>): its keyword reading failed to parse, and the only other
/// reading §2023:8.9 leaves it is a user-defined word, which is how a name introduced in a slot that does not offer
/// <c>reservedGatedWord</c> (an index-name, a SPECIAL-NAMES class-name) is reached. A word §2023:8.9 reserves
/// is retyped only where a data description entry names an item with it: the entry is the fault, which the funnel names there, and
/// a reference to the item is no second one. Otherwise nothing is retyped: no other name slot can take the keyword token, a data or file reference fails with the
/// targeted COBOL0901 (<see cref="EditionWordPredicates.ReservedUserWordViolation"/>, reported by
/// <c>CobolErrorStrategy.ReservedWordUse</c> only where a user-defined word could stand, so a stray END-DISPLAY is the
/// misplaced terminator it is), and a declaration or a procedure-name draws it from the funnel.</para>
/// <para><b>Its keyword occurrences are retyped too.</b> The retype is by word, so where a format still spells the
/// declared free word as a keyword (MESSAGE in the 2023 RECEIVE's CONTINUE phrase, METHOD in END METHOD), that keyword
/// arrives as <c>IDENTIFIER</c> as well. Such a word's row carries the <c>keywordWhereFree</c> determination and the
/// grammar reads it only through its generated <c>&lt;word&gt;Keyword</c> rule, which accepts the token or the retyped
/// spelling (<c>CobolWordsDriftTests</c> re-derives the 2023 members from the standard).</para>
/// <para><b>But where the user-word reading fails, the keyword is put back.</b> The union grammar spells a later
/// edition's construct (and one an edition deleted) at the editions that lack it, so its named edition refusal can
/// answer, and the word that heads or begins it is free exactly there: retyped with the rest, <c>01 SCREEN LINE 1.</c> in
/// a COBOL-85 SCREEN SECTION would make the section header a COBOL0001, and <c>01 TYPEDEF PIC X.</c> would make
/// <c>01 T PIC X TYPEDEF.</c> an unknown clause, COBOL1941, instead of the clause's COBOL0900. So the gate
/// remembers each token of a freed word that the pass before its retype read in a keyword position, and a later pass
/// whose user-word reading of that very token fails, a syntax error at it, one after it in its sentence that the keyword
/// reading did not have (<c>ALTER P1 TO P2.</c> where the program declares ALTER), or a closed format's error production
/// (<see cref="ClosedFormats.IsErrorProduction"/>) that holds it, gets its keyword back
/// (<see cref="TokenRetypes.KeptKeywords"/>): the word's only readings are the user-defined word and its keyword
/// (§2023:8.3.2.1), and the first has failed there. Decided per occurrence by the parse, never per word by a list: the same
/// word is a name wherever a name reading parses (<c>ASCENDING KEY IS K TYPEDEF</c> at COBOL-85 keys the table on the item
/// TYPEDEF, where the clause reading also parses), and a statement verb at the start of a sentence is the paragraph
/// header it reads as (<c>GOBACK.</c> where the program declares GOBACK). Put back rather than read by a keyword rule: an
/// IDENTIFIER arm at a header would sit in every predicate-blind reading of the ATN the error strategy makes (the recovery
/// sets, the missing-period walk, the closed-format residue) and read every user-defined word there as that
/// header.</para>
/// <para><b>Why declared, not merely free.</b> The union grammar still spells the word's constructs at editions
/// that lack them, so the named edition gate can answer (<c>GOBACK.</c> at COBOL-85 → "requires COBOL-2002"), and
/// the migration mode (<c>--permissive</c>) admits a word the edition added while it is ALSO that edition's
/// keyword. A free word the program never declares can only be that keyword or an unresolvable reference; one it
/// declares is, per §2023:8.3.2.1, a user-defined word: the same determination recorded for operand lists
/// (<see cref="CobolParserCoreBase"/>'s <c>IsKeywordReadingHere</c>), now carried by the token itself. A free word in
/// a procedure-name reference whose keyword reading does not parse is that unresolvable reference: retyped, it draws
/// the binder's COBOL1639 ("names no procedure"), the true diagnosis at an edition where the word is a user word.</para>
/// <para>The same decision must reach every re-parse of this group's text (the subscript / reference-modifier and
/// keyword-omitted argument fragments), which is why it travels as <see cref="TokenRetypes"/>.</para>
/// </summary>
public static class ReservationGateRewriter
{
    /// <summary>The gate loop: the one entry every whole-group parse goes through. <c>GroupParse.LexAndParse</c>
    /// calls it. A gated word is not a <c>cobolWord</c> alternative, so a parse that
    /// skips this loop can never read it as a name, and every program naming a table
    /// <c>COL</c> (free at COBOL-85, reserved by §2023:8.9 from 2002) fails with "no viable alternative". The loop
    /// therefore lives here, beside the retype it drives.
    /// <para>A pass that declares a reservation-gated word §2023:8.9 leaves free at this edition retypes every
    /// occurrence of it to IDENTIFIER, and the source is parsed again so every prediction sees a user-defined word.
    /// Each round frees at least one more word and a retyped token can never be declared again, so the loop ends; a
    /// program that declares no such word (nearly every program) parses exactly once. Only the last pass's
    /// diagnostics describe the source; they are copied into <paramref name="diagnostics"/>, and the decisions reach
    /// the tree as <c>TokenRetypes</c> so every fragment re-parse reads each word exactly as the tree does.</para>
    /// <para>The same loop settles the other token decisions only the parse can make: a figurative
    /// ZERO followed by a sign touching its literal (<c>ZERO -1</c>) is read as an operand-list item before the parse
    /// (<see cref="ZeroTokenRewriter"/>); a pass that fails at that sign has found an arithmetic expression's slot, so
    /// <see cref="ZeroSignReading"/> makes the ZERO that expression's operand and the source is
    /// parsed again. A report entry's <c>SUM (</c> after a complete operand is lexed as the SUM clause's keyword and a
    /// parenthesized addend; a pass that fails inside that paren has found text only the SUM function's argument list reads
    /// (<c>SUM WA SUM (WB WC)</c>), so <see cref="ReportSumReading"/> makes the paren that list and the source is parsed
    /// again. A right parenthesis that closes nothing is taken out of the text and reported once
    /// (<see cref="UnbalancedParenthesisReading"/>), and the source is parsed again; so is a separator period inside an entry or a header
    /// (<see cref="EarlyPeriodReading"/>), and a word that names no division, written before DIVISION, which is read as the division meant
    /// (<see cref="DivisionHeaderReading"/>); so is a word whose one fault the pass reported more than once, which is put right
    /// (<see cref="WrongWordReading"/>). Before the first pass, a PERFORM whose reserved word
    /// names no procedure of the program is made an inline PERFORM where that format takes the word
    /// (<see cref="InlinePerformReading"/>). Every whole-group parse therefore gets all
    /// these decisions from the one entry.</para>
    /// <para>Every round runs the one whole-group pass (<see cref="CobolTokenStream.ParseWithinLimits"/>), so every
    /// caller's rounds recover from an error alike and see the same offenders. The pass attaches the gate's second witness
    /// (<see cref="EditionWordPredicates.NoteGatedOffender"/>) and the listener <paramref name="listener"/> builds over that
    /// round's own bag to its authoritative pass only (never the pass before it, which stops at a fault).
    /// The answer carries the last round's tree and the offending tokens of its syntax errors, in report order.</para>
    /// <para>Another kind of round puts a keyword back: before a word's retype, the pass's tree says
    /// which of its tokens it read in a keyword position (<see cref="KeywordsReadIn"/>); a later pass whose user-word reading
    /// of such a token fails (<see cref="NameReadingsRefused"/>) gives it its keyword type again
    /// (<see cref="TokenRetypes.KeptKeywords"/>), and the source is parsed again. Each such round keeps at least one more
    /// token of a finite set, so the loop still ends.</para></summary>
    /// <param name="parser">The parser over <paramref name="tokens"/>, reset by every pass.</param>
    /// <param name="tokens">The whole group's filled stream, retyped in place as the rounds decide.</param>
    /// <param name="retypes">The decisions an earlier attempt took, which this one's are added to.</param>
    /// <param name="diagnostics">Receives the last pass's diagnostics.</param>
    /// <param name="listener">The caller's diagnosing listener of one round, built over that round's bag; null for a reading
    /// that only asks whether the text parses.</param>
    public static GatedParse ParseToFixpoint(CobolParserCore parser,
        CommonTokenStream tokens, TokenRetypes retypes, DiagnosticBag diagnostics,
        Func<DiagnosticBag, IAntlrErrorListener<IToken>?> listener)
    {
        // Seeded with the words an earlier attempt already found declared (the caller's retypes), so a
        // later round's decisions ADD to them instead of replacing them.
        var freed = new HashSet<string>(retypes.FreedReservedWords, StringComparer.Ordinal);
        var zeroSigns = new ZeroSignReading(tokens);
        var reportSums = new ReportSumReading(tokens);
        var parentheses = new UnbalancedParenthesisReading(tokens);
        var periods = new EarlyPeriodReading(tokens);
        var levelNumbers = new MissingLevelNumberReading(tokens, periods);
        var wrongWords = new WrongWordReading(tokens);
        var inlinePerforms = new InlinePerformReading(tokens);
        var divisionHeaders = new DivisionHeaderReading(tokens);
        // The source offsets of the tokens of a freed word that a pass read in a keyword position before the word's retype:
        // the occurrences whose keyword reading the gate has seen parse, the only ones it may put back.
        var keywordReadings = new HashSet<int>(retypes.ReadBeforeTheRetype.Keywords);
        // The source offsets of the syntax errors of the passes that read those keywords: faults the retype did not make.
        var faultsOfTheKeywordReading = new HashSet<int>(retypes.ReadBeforeTheRetype.Faults);
        inlinePerforms.Mark(parser);
        while (true)
        {
            var passDiagnostics = new DiagnosticBag();
            var witness = new OffenderWitness();
            var tree = CobolTokenStream.ParseWithinLimits(parser, tokens, listener(passDiagnostics), witness);
            // The words the recovery of this pass read as names are the pass's own repair: put back before
            // the gate looks for the keyword tokens it retypes, and before another pass reads the stream.
            parser.RestoreWordsReread();
            // What a word put right has made of the text is judged before anything is read out of the pass.
            if (wrongWords.Settle(parser, witness.Offenders)) continue;
            // A misspelt division header is settled before all else: what the pass found after it is its consequence.
            if (divisionHeaders.Revise(witness.Offenders)) continue;
            // A refused user-word reading is settled first: what the pass found after it may be its consequence. `OPTIONS.`
            // read as an unknown paragraph leaves `DEFAULT ROUNDED MODE …` no paragraph to sit in, and the syntax error at
            // DEFAULT would free DEFAULT too, so the restored OPTIONS paragraph would lose its clause. A
            // declaration the pass found is found again by the next one.
            if (NameReadingsRefused(tree, tokens, witness.Offenders, keywordReadings, faultsOfTheKeywordReading, retypes.KeptKeywords) is { Count: > 0 } refused)
            {
                retypes = retypes with { KeptKeywords = new HashSet<int>(retypes.KeptKeywords.Concat(refused)) };
                Retype(tokens, retypes.FreedReservedWords, retypes.KeptKeywords);
                continue;
            }
            var declaredThoughReserved = parser.EditionWords.RefusedDeclarations.Where(freed.Add).ToList();
            if (parser.EditionWords.FreeGatedDeclarations.Where(freed.Add).Concat(declaredThoughReserved).ToList() is { Count: > 0 } newlyFreed)
            {
                // A reserved word is the keyword wherever that reading parses, whatever the program names with it.
                if (declaredThoughReserved.Count > 0)
                {
                    var faults = witness.Offenders.Select(static t => t.TokenIndex).ToHashSet();
                    var kept = KeywordsReadIn(tree, declaredThoughReserved, witness.Offenders,
                        (word, construct) => FaultAround(word, construct, tokens, faults));
                    retypes = retypes with { KeptKeywords = new HashSet<int>(retypes.KeptKeywords.Concat(kept)) };
                }
                keywordReadings.UnionWith(KeywordsReadIn(tree, newlyFreed, witness.Offenders));
                faultsOfTheKeywordReading.UnionWith(witness.Offenders.Select(t => t.StartIndex));
                var lexedWith = retypes;
                retypes = retypes with
                {
                    FreedReservedWords = new HashSet<string>(freed, StringComparer.Ordinal),
                    ReadBeforeTheRetype = (new HashSet<int>(keywordReadings), new HashSet<int>(faultsOfTheKeywordReading)),
                };
                // The '(' after such a word was lexed as no subscript's: every further pass over these tokens would refuse the name
                // there, so the caller lexes the text again (CobolTokenStream.UntilLexStable).
                if (retypes.LexesDifferentlyFrom(lexedWith, parser.Edition))
                {
                    tree.TokenRetypes = retypes;
                    return new GatedParse(tree, witness.Offenders);
                }
                Retype(tokens, retypes.FreedReservedWords, retypes.KeptKeywords);
                continue;
            }
            // Only a pass the gate accepts can say what a ZERO's sign is: a ZERO read as an operand-list item where the
            // grammar wanted an arithmetic expression.
            if (zeroSigns.Revise(witness.Offenders)) continue;
            // And only such a pass can say a report entry's `SUM (` is the function: the clause reading failed inside the paren.
            if (reportSums.Revise(witness.Offenders)) continue;
            // A right parenthesis that closes nothing is one fault, and the text without it is what the program says.
            if (parentheses.Revise(tree, witness.Offenders)) continue;
            // So is a separator period inside an entry or a header.
            if (periods.Revise(parser, tree, witness.Offenders)) continue;
            // And an entry of the data division without its level-number.
            if (levelNumbers.Revise(parser, witness.Offenders)) continue;
            // And a word whose one fault the pass reported more than once.
            if (wrongWords.Revise(parser, witness.Offenders, passDiagnostics.Diagnostics)) continue;
            inlinePerforms.Restore();
            PositionedStatementReading.Restore(tokens);
            int parseStart = diagnostics.Diagnostics.Count;
            foreach (var d in passDiagnostics.Diagnostics) diagnostics.Add(d);
            if (parentheses.Any || periods.Any || levelNumbers.Any || divisionHeaders.Any || wrongWords.Any)
            {
                parser.CountUnreportedParseError();   // the source did not parse as written
                var repaired = new DiagnosticBag();
                if (listener(repaired) is CobolErrorListener reports)
                    foreach (var violation in divisionHeaders.Violations(parser.Edition).Concat(parentheses.Violations(parser.Edition))
                        .Concat(periods.Violations(parser.Edition)).Concat(levelNumbers.Violations(parser.Edition)).OrderBy(static v => v.Token.TokenIndex))
                        reports.Report(violation);
                diagnostics.AddBeforeEffects(repaired.Diagnostics.Concat(wrongWords.Reports), parseStart);
            }
            tree.TokenRetypes = retypes;
            return new GatedParse(tree, witness.Offenders);
        }
    }

    /// <summary>The answer of <see cref="ParseToFixpoint"/>: the last round's tree, its <c>TokenRetypes</c> set, and the
    /// offending tokens of that round's syntax errors in report order (empty when it parsed clean).</summary>
    public readonly record struct GatedParse(CobolParserCore.CompilationGroupContext Tree, IReadOnlyList<IToken> Offenders);

    /// <summary>Feeds each syntax error's offending token to the gate's second witness
    /// (<see cref="EditionWordPredicates.NoteGatedOffender"/>, the parser holds that set) and keeps the tokens for the
    /// ZERO sign round (<see cref="ZeroSignReading"/>). One per pass.</summary>
    private sealed class OffenderWitness : BaseErrorListener
    {
        public List<IToken> Offenders { get; } = [];

        public override void SyntaxError(TextWriter output, IRecognizer recognizer, IToken offendingSymbol, int line,
            int charPositionInLine, string msg, RecognitionException e)
        {
            (recognizer as CobolParserCoreBase)?.EditionWords.NoteGatedOffender(offendingSymbol);
            if (offendingSymbol is not null) Offenders.Add(offendingSymbol);
        }
    }

    /// <summary>The tokens of a newly freed word this pass read in a keyword position: the source
    /// offset of every token of a word of <paramref name="newlyFreed"/> that the tree holds outside a user-defined-word slot,
    /// in a rule that spells the token (<see cref="RuleSpells"/>), and that was no syntax error's offending token
    /// (<paramref name="offenders"/>: its keyword reading is the one that failed, so <c>01 LOCAL-STORAGE SECTION.</c> at
    /// COBOL-85 stays an entry named LOCAL-STORAGE). These are the occurrences whose keyword reading the gate has seen parse;
    /// <see cref="NameReadingsRefused"/> gives one its keyword back only where its user-word reading then fails. The tree is
    /// walked only when a word was freed, which nearly no program does. <paramref name="failsAfter"/> says of a token that its keyword
    /// reading is the error recovery's.</summary>
    private static HashSet<int> KeywordsReadIn(IParseTree tree, List<string> newlyFreed, List<IToken> offenders, Func<IToken, ParserRuleContext, bool>? failsAfter = null)
    {
        var words = newlyFreed.ToHashSet(StringComparer.Ordinal);
        var refused = offenders.Select(t => t.StartIndex).ToHashSet();
        var result = new HashSet<int>();
        var spells = new Dictionary<(int Rule, int Token), bool>();
        var work = new Stack<IParseTree>();
        work.Push(tree);
        while (work.TryPop(out var node))
        {
            if (node is ITerminalNode { Symbol: { } symbol } terminal)
            {
                if (terminal is not IErrorNode && symbol.TokenIndex >= 0 && CobolLexerWordSet.IsReservationGated(symbol.Type)
                    && terminal.Parent is ParserRuleContext { RuleIndex: var rule } && rule != CobolParserCore.RULE_reservedGatedWord
                    && words.Contains(CobolNames.UpperFold(symbol.Text)) && !refused.Contains(symbol.StartIndex) && failsAfter?.Invoke(symbol, (ParserRuleContext)terminal.Parent) is not true
                    && (spells.TryGetValue((rule, symbol.Type), out bool known) ? known : spells[(rule, symbol.Type)] = RuleSpells(rule, symbol.Type)))
                    result.Add(symbol.StartIndex);
                continue;
            }
            for (int i = 0; i < node.ChildCount; i++) work.Push(node.GetChild(i));
        }
        return result;
    }

    /// <summary>Is the token before <paramref name="word"/>, or one after it as far as the one after its <paramref name="construct"/>, a syntax
    /// error's (<paramref name="faults"/>)? The keyword reading is then the error recovery's: it began where the operand list before
    /// it was given up (<c>DISPLAY RAISE RESUME EC</c>), or what follows the word does not read as the construct it begins.</summary>
    private static bool FaultAround(IToken word, ParserRuleContext construct, CommonTokenStream tokens, HashSet<int> faults)
    {
        if (TokenSpan.PreviousDefault(tokens, word.TokenIndex) is { } before && faults.Contains(before.TokenIndex)) return true;
        int last = Math.Max(word.TokenIndex, construct.Stop?.TokenIndex ?? word.TokenIndex);
        for (var token = TokenSpan.NextDefault(tokens, word.TokenIndex); token is not null; token = TokenSpan.NextDefault(tokens, token.TokenIndex))
        {
            if (faults.Contains(token.TokenIndex)) return true;
            if (token.TokenIndex > last) return false;
        }
        return false;
    }

    /// <summary>Does <paramref name="rule"/> itself match <paramref name="tokenType"/> (a token edge of one of its own ATN
    /// states, a NOT set's excluded tokens no spelling)? The terminal of a keyword the format spells sits in the rule that spells it; a word the error recovery read
    /// as a name and then gave back its keyword type (<see cref="CobolParserCoreBase.RestoreWordsReread"/>) sits in a name rule that spells no such token, and is no keyword read (<c>DISPLAY SCREEN.</c> at 2002 under
    /// <c>--permissive</c>).</summary>
    internal static bool RuleSpells(int rule, int tokenType)
    {
        foreach (var state in ParserGrammarFacts.StatesOf(rule))
            if (ParserGrammarFacts.TokenEdges(state).Any(t => !ParserGrammarFacts.IsNameSlot(t) && t.Label.Contains(tokenType))) return true;
        return false;
    }

    /// <summary>The tokens whose user-word reading this pass refused, and whose keyword reading an earlier pass read:
    /// each offset of <paramref name="keywordReadings"/> not yet in <paramref name="kept"/> whose token is now a
    /// user-defined word and is a syntax error's offending token (<paramref name="offenders"/>), or the last such token
    /// of the sentence before one (<see cref="LastWaitingBefore"/>), or the token right after one, or held by a closed format's error production (<see cref="ClosedFormats.IsErrorProduction"/>, the run <c>ClosedFormatPass</c> refuses as no
    /// clause or paragraph of the format). §2023:8.3.2.1 leaves a word §2023:8.9 frees two readings, the user-defined word and
    /// its keyword; the first failed there, so the token is the keyword the earlier pass read it as, and its construct
    /// draws its own diagnosis (<c>01 T PIC X TYPEDEF.</c> at COBOL-85 is the TYPEDEF clause's COBOL0900, not the unknown
    /// clause's COBOL1941). The tree is walked only while such an offset waits, which nearly no program has.</summary>
    private static List<int> NameReadingsRefused(IParseTree tree, CommonTokenStream tokens, List<IToken> offenders,
        HashSet<int> keywordReadings, HashSet<int> faultsOfTheKeywordReading, IReadOnlySet<int> kept)
    {
        var waiting = keywordReadings.Where(o => !kept.Contains(o)).ToHashSet();
        if (waiting.Count == 0) return [];
        var refused = new HashSet<int>();
        foreach (var offender in offenders)
            if (waiting.Contains(offender.StartIndex)) refused.Add(offender.StartIndex);
            else if (!faultsOfTheKeywordReading.Contains(offender.StartIndex))
            {
                if (LastWaitingBefore(tokens, offender, waiting) is { } word) refused.Add(word);
                // The construct dies at its first word where the next one is what tells it: APPLY COMMIT where the program declares COMMIT.
                else if (TokenSpan.NextDefault(tokens, offender.TokenIndex) is { } next && waiting.Contains(next.StartIndex)) refused.Add(next.StartIndex);
            }
        var work = new Stack<IParseTree>();
        work.Push(tree);
        while (work.TryPop(out var node))
        {
            if (node is not ParserRuleContext ctx) continue;
            if (ClosedFormats.IsErrorProduction(ctx.RuleIndex) && ctx.Start is { TokenIndex: >= 0 } start && ctx.Stop is { } stop)
            {
                for (int i = start.TokenIndex; i <= stop.TokenIndex; i++)
                    if (waiting.Contains(tokens.Get(i).StartIndex)) refused.Add(tokens.Get(i).StartIndex);
                continue;
            }
            // The first word of a switch, feature or device entry (§2023:12.3.7.3 SR8) is a system-name of the implementor's, never a name of the
            // program's: `CURSOR IS S` is the clause whatever the program names CURSOR.
            if (ctx is CobolParserCore.ImplementorSwitchEntryContext { Start: { } systemName } && waiting.Contains(systemName.StartIndex))
                refused.Add(systemName.StartIndex);
            for (int i = 0; i < ctx.ChildCount; i++) work.Push(ctx.GetChild(i));
        }
        return [.. refused];
    }

    /// <summary>The source offset of the last token of <paramref name="waiting"/> between the last separator period and
    /// <paramref name="offender"/>, or null. Read as a user-defined word, a construct's keyword can be taken as an operand or a
    /// label and the sentence die after it: <c>ALTER P1 TO PROCEED TO P2.</c> dies at P1 where ALTER is the name, and at the
    /// second TO where PROCEED is. Asked only of a fault the keyword reading did not have.</summary>
    private static int? LastWaitingBefore(CommonTokenStream tokens, IToken offender, HashSet<int> waiting)
    {
        for (var t = TokenSpan.PreviousDefault(tokens, offender.TokenIndex); t is { Type: not CobolLexer.DOT }; t = TokenSpan.PreviousDefault(tokens, t.TokenIndex))
            if (waiting.Contains(t.StartIndex)) return t.StartIndex;
        return null;
    }

    /// <summary>Retype every default-channel reservation-gated keyword token whose word is in <paramref name="freed"/>
    /// (upper-case) to <c>IDENTIFIER</c>, keeping its source spelling, but a token whose source offset is in
    /// <paramref name="kept"/> (<see cref="TokenRetypes.KeptKeywords"/>), which keeps its keyword type
    /// or, retyped by an earlier round of the same stream, gets it back (<see cref="RetypedToken"/>). The stream is
    /// rewound.</summary>
    public static void Retype(CommonTokenStream tokens, IReadOnlySet<string> freed, IReadOnlySet<int> kept)
    {
        if (freed.Count == 0) return;
        tokens.Fill();
        var list = tokens.GetTokens();
        for (int i = 0; i < list.Count; i++)
        {
            var tok = list[i];
            int keywordType = tok is RetypedToken retyped ? retyped.KeywordType : tok.Type;
            if (tok.Channel != Lexer.DefaultTokenChannel || !CobolLexerWordSet.IsReservationGated(keywordType)) continue;
            // By word, not by type alone: the decision is §2023:8.9's, and §2023:8.9 is keyed by spelling (the text rule).
            bool asName = freed.Contains(CobolNames.UpperFold(tok.Text)) && !kept.Contains(tok.StartIndex);
            if (asName == tok is RetypedToken) continue;
            list[i] = asName ? new RetypedToken(tok) : new CommonToken(tok) { Type = keywordType };
        }
        tokens.Seek(0);
    }

    /// <summary>A reservation-gated keyword token the gate retyped to <c>IDENTIFIER</c>, remembering its keyword type so a later
    /// round of the same stream can give it back (<see cref="NameReadingsRefused"/>).</summary>
    private sealed class RetypedToken : CommonToken
    {
        public RetypedToken(IToken keyword) : base(keyword)
        {
            KeywordType = keyword.Type;
            Type = CobolKeywordTokens.IdentifierType;
        }

        public int KeywordType { get; }
    }
}
