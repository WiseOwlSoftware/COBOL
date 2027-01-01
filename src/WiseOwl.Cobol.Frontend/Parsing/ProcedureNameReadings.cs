// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Whether a reserved word written in the procedure division stands for a procedure-name or is its verb or terminator: the
/// predicate of the two header slots, the reading of a sentence with the word as a name, and the evidence of the rest of the program
/// (<see cref="CobolParserCoreBase.ProcedureNames"/>).</summary>
internal sealed class ProcedureNameReadings(CobolParserCoreBase parser)
{
    private ITokenStream TokenStream => parser.TokenStream;

    /// <summary>The stream's shape is checked again before the next pass trusts the memo.</summary>
    internal void Reset() => _referencesMemoCurrent = false;

    /// <summary>A reserved word is read as a procedure header's name only where the header it would begin is written:
    /// the predicate on the two definition slots, <c>paragraphName</c> (<paramref name="follower"/>
    /// the separator period) and <c>sectionName</c> (the word SECTION). ISO §2023:14.4.3: "A paragraph consists of a
    /// paragraph-name followed by a separator period"; the general formats of §2023:14.2.1 write a section header as
    /// <c>section-name-1 SECTION.</c> A procedure-name is a user-defined word, so a word §2023:8.9 reserves at this edition stands there only as
    /// the §2023:8.3.2.1 SR1 violation ("Reserved words shall not be used as user-defined words or system-names") the funnel
    /// names with COBOL0901, and the source writes that use only where the header follows: <c>END-DISPLAY.</c> and
    /// <c>RECEIVE SECTION.</c> are headers naming a reserved word. Where the header does not follow, the word is its
    /// keyword: <c>END-DISPLAY MOVE 2 TO W-K.</c> at the start of a sentence is a scope terminator no statement owns
    /// (§2023:14.5.3.2, COBOL0306), exactly as <c>END-ADD</c> there is, and <c>CONSTANT MOVE 1 TO W-N.</c> at --std 2002 a
    /// reserved word where the header's user word stands (COBOL0901 at the word). Without this predicate the gated word would be
    /// the only reading the prediction has left: the header would be taken, the parse would die at the next token with
    /// "a period may be missing", and the period it advises would turn the terminator into a paragraph-name.
    /// <para>Only a reservation-gated word §2023:8.9 reserves here (<see cref="EditionWordPredicates.ReservedGatedWord"/>): a free gated word is the
    /// user-defined word the reservation gate retypes, and every other word's header reading is untouched. A statement VERB
    /// alone before the period (<c>FREE.</c>, <see cref="IsBareVerbSentence"/>) is a header only where the program names the
    /// word as a procedure elsewhere (<see cref="NamedAsAProcedureElsewhere"/>): with none the sentence is
    /// the verb's statement lacking its operand. Read-only, so safe in prediction.</para></summary>
    internal bool procedureHeaderHere(int follower)
        => TokenStream.LT(1) is not { } word || parser.EditionWords.ReservedGatedWord(word) is null
           || (TokenStream.LA(2) == follower
               // A bare VERB is a header only where the program names it as one: `FREE.` is the paragraph
               // header of a reserved name only when a procedure reference elsewhere uses the word; with none it is the verb's
               // statement lacking its operand, whose own report the sentence gets (the always-reserved verbs' rule,
               // ReservedProcedureName). A word no statement begins with (END-DISPLAY) has no statement reading to yield to.
               && (follower != CobolLexer.DOT || !SentenceIsTheVerbsStatement(word)));

    /// <summary>Is the word ahead the name of the next paragraph or section, the statement before it lacking the period that ends its sentence, and no operand of that
    /// statement? The question of an optional last operand (the value of STOP RUN, that of a STATUS phrase): <c>STOP RUN</c>, a line end and <c>P2.</c> has the tokens of
    /// <c>STOP RUN P2.</c> A paragraph header is a paragraph-name and a separator period (§2023:14.4.3), and a section header has the word SECTION after its name
    /// (§2023:14.2.1), which no operand has. Before a period the word is an operand where the program declares it as data or an index: a user-defined word is of one type only
    /// (§2023:8.3.2.2). Otherwise it is a header where a PERFORM or a GO TO names it, the one evidence a paragraph-name of digits has, or where it begins its line; an undeclared
    /// word on the statement's own line is the operand, which the binder reports by its name. A register no entry declares (RETURN-CODE, SORT-RETURN) is data.</summary>
    internal bool HeaderWithoutItsPeriodHere()
    {
        if (TokenStream.LT(1) is not { } word || TokenStream.LA(2) is not (CobolLexer.DOT or CobolLexer.SECTION)) return false;
        bool digits = word.Type == CobolLexer.INTEGERLIT;
        if (!digits && (!BooleanExpressionLookahead.IsWord(word.Type) || parser.EditionWords.ReservedWordHere(word) is not null)) return false;
        if (TokenStream.LA(2) == CobolLexer.SECTION) return true;
        if (!digits && (parser.Declared.Contains(CobolNames.UpperFold(word.Text))
            || CobolNames.Comparer.Equals(word.Text, NonstandardExtensionRegister.ReturnCodeRegister)
            || CobolNames.Comparer.Equals(word.Text, NonstandardExtensionRegister.SortReturnRegister))) return false;
        return parser.Declared.ReferredToAsAProcedure(word.Text) || !digits && TokenStream.LT(-1) is { } last && last.Line < word.Line;
    }

    /// <summary>A word §2023:8.9 reserves, written where a procedure-name stands: the word and its §2023:8.9
    /// message when the sentence the syntax error at <paramref name="offending"/> falls in reads completely with one
    /// reserved word of it taken as a user-defined word, and that word then stands in a procedure-name slot
    /// (<c>procedureName</c>, a definition or a reference); else null. ISO §2023:8.3.2.1 SR1: "Reserved words shall not be used
    /// as user-defined words or system-names", and a procedure-name is a user-defined word (§2023:8.3.2.2).
    /// <para>A word reserved at every edition (READ, DISPLAY, EXIT) is a keyword token, which no name slot can take, so
    /// the parse reads it as the keyword and dies after it: <c>PERFORM READ.</c> is an inline PERFORM whose READ statement
    /// refuses the period, <c>GO TO READ.</c> a target-less GO TO and a READ statement, <c>DISPLAY SECTION.</c> a DISPLAY
    /// of the word SECTION where a section header stands, and the parse error alone (COBOL0001) never names the word. A
    /// reservation-gated word has a name-slot alternative of its own (<c>reservedGatedWord</c>); a word
    /// reserved everywhere cannot have one, because a keyword alternative in <c>procedureName</c> would compete with every
    /// statement and header reading it is one of. So the question is asked after the fact, and only of an error: the
    /// candidates are the offending token and the first token of every open rule and of the rule each matched last (the
    /// misread statement begins at the word), each re-read with the word retyped to <c>IDENTIFIER</c>, from the sentence's first token through its
    /// separator period, as a <c>sentence</c> and, when the word begins the sentence and the sentence is not a bare verb
    /// (<see cref="IsBareVerbSentence"/>) that no other sentence names as a procedure (<see cref="NamedAsAProcedureElsewhere"/>),
    /// as a <c>sectionDefinition</c> and a <c>paragraphDefinition</c>, whose
    /// header it then names. A reading that parses the whole span with the word under <c>procedureName</c> is the one the
    /// source means; a genuine fault elsewhere fails every re-read, and its own report stands. <c>Through</c> is the stream
    /// index of the span's last token (its separator period): the one fault covers the sentence the re-read judged.
    /// <paramref name="mayName"/> is the caller's veto on a candidate: the error strategy keeps an explicit scope terminator
    /// out (§2023:14.5.3.2: written where a statement may end it is the terminator, so <c>PERFORM END-PERFORM</c> stays the
    /// empty inline PERFORM, COBOL2072).</para></summary>
    internal (IToken Word, string Message, int Through)? ReservedProcedureName(IToken offending, Func<IToken, bool> mayName)
    {
        IToken? first = null;
        bool inProcedureDivision = false;
        var candidates = new List<IToken> { offending };
        var known = new HashSet<IToken>(ReferenceEqualityComparer.Instance) { offending };
        (ParserRuleContext? Inner, bool Ends) last = default;
        for (var ctx = parser.Context; ctx is not null; ctx = ctx.Parent as ParserRuleContext)
        {
            if (ctx.Start is { } start && known.Add(start)) candidates.Add(start);
            // ... and of the rule it matched last, which ended before the fault (`GO TO READ P-END DEPENDING ON W-N.`: the
            // READ statement the misreading began is complete when DEPENDING is refused).
            var matched = ctx.ChildCount > 0 ? ctx.GetChild(ctx.ChildCount - 1) as ParserRuleContext : null;
            if (matched is { Start: { } began } && known.Add(began)) candidates.Add(began);
            if (ctx.RuleIndex == CobolParserCore.RULE_sentence) { first = ctx.Start; break; }
            // In the PROCEDURE division, or just past its end. A word no statement begins with and no
            // header takes (`ZERO.`, `FILLER.` after `STOP RUN.`) ends the division's paragraph list, so the parser has
            // returned from procedureDivision when the error is read; the division it completed last is the fact that
            // survives, and the word stands where its next paragraph header would.
            last = (ctx, matched is not null && (matched.RuleIndex == CobolParserCore.RULE_procedureDivision
                || (matched == last.Inner ? last.Ends : EndsWithAProcedureDivision(matched))));
            inProcedureDivision |= ctx.RuleIndex == CobolParserCore.RULE_procedureDivision || last.Ends;
        }
        // A prediction that failed between sentences (`ALTER READ TO P1.`: neither a sentence nor a procedure header
        // survived READ) stands at the first token of the sentence the source writes, which no sentence context holds yet.
        if (first is null && inProcedureDivision && TokenStream.LT(1) is { } next)
        {
            first = next;
            if (known.Add(next)) candidates.Add(next);
        }
        if (first is null || offending.TokenIndex < first.TokenIndex) return null;
        candidates.RemoveAll(t => t.TokenIndex < first.TokenIndex || t.TokenIndex > offending.TokenIndex
                                  || parser.EditionWords.ReservedWordHere(t) is null || !mayName(t));
        if (candidates.Count == 0) return null;

        var span = TokenSpan.Sentence(TokenStream, first.TokenIndex, offending.TokenIndex);
        var places = new Dictionary<IToken, int>(ReferenceEqualityComparer.Instance);
        for (int i = 0; i < span.Count; i++) places[span[i]] = i;
        foreach (var word in candidates)
        {
            if (!places.TryGetValue(word, out int at)) continue;   // not a default-channel token of the span
            int[] readings = word == first && !SentenceIsTheVerbsStatement(word)
                ? [CobolParserCore.RULE_sentence, CobolParserCore.RULE_sectionDefinition, CobolParserCore.RULE_paragraphDefinition]   // a header names it too
                : [CobolParserCore.RULE_sentence];
            foreach (int rule in readings)
                if ((rule != CobolParserCore.RULE_sentence || MayNameAProcedure(span, at)) && ReadsWithTheWordAsAProcedureName(span, at, rule))
                    return (word, parser.EditionWords.UserWordViolationOf(word),
                        span[^1].TokenIndex);
        }
        return null;
    }

    /// <summary>May a procedure-name stand at the place <paramref name="at"/> of <paramref name="sentence"/>, by the words before it? No other place needs a reading: every statement and phrase open around
    /// a fault offers its first word, so a fault in a nest would have the whole sentence read once for each of its levels. A statement that names a procedure names it before any statement it holds, so the
    /// words from its verb on answer, up to a verb that is no name.</summary>
    private bool MayNameAProcedure(IReadOnlyList<IToken> sentence, int at)
    {
        for (int verb = at - 1; verb >= 0; verb--)
        {
            int type = sentence[verb].Type;
            if (ParserGrammarFacts.ProcedureNamingVerbs.Contains(type))
            {
                var walk = ResimulationWalk.AtTheStartOf(parser, CobolParserCore.RULE_statement);
                int next = verb;
                while (next < at && walk.Consume(sentence[next].Type)) next++;
                if (next == at && walk.TakesAProcedureName()) return true;
            }
            if (ParserGrammarFacts.StatementOpeners.Contains(type) && !ParserGrammarFacts.IsProcedureNameToken(type)) return false;
        }
        return false;
    }

    /// <summary>Whether <paramref name="span"/>, the tokens of one sentence, reads completely as <paramref name="rule"/> with its
    /// token <paramref name="at"/> taken as a user-defined word (the token is retyped <c>IDENTIFIER</c> in a copy) and that
    /// word then stands in a <c>procedureName</c> (<see cref="NamesAProcedure"/>): the one question "is this reserved word
    /// used as a procedure name here" that <see cref="ReservedProcedureName"/> and <see cref="NamedAsAProcedureElsewhere"/>
    /// both ask. Read-only.</summary>
    private bool ReadsWithTheWordAsAProcedureName(IReadOnlyList<IToken> span, int at, int rule)
    {
        ProcedureNameReadsMade++;
        var copies = span.Select(t => (IToken)new CommonToken(t)).ToList();
        var asName = (CommonToken)copies[at];
        asName.Type = CobolLexer.IDENTIFIER;
        return parser.Readings.Reading(copies, rule, out _) is { Next: TokenConstants.EOF } reading && NamesAProcedure(reading.Tree, asName);
    }

    /// <summary>Is the reserved word named as a procedure by another sentence of the program? The one piece
    /// of evidence that decides a bare <c>VERB.</c> sentence (<see cref="IsBareVerbSentence"/>): ISO §2023:8.3.2.1 SR1 ("Reserved
    /// words shall not be used as user-defined words or system-names") is broken by a USE of the word as a name, and a
    /// procedure reference (<c>PERFORM VERB.</c>, <c>GO TO VERB.</c>) elsewhere is what shows the sentence is that name's
    /// paragraph header. With none, nothing written shows a use, and the sentence is the verb's statement lacking its operand.
    /// Every other token of the word's type is asked, by the grammar, never by a list of procedure-name positions: the sentence
    /// it stands in, read with the word as a user-defined word, names a procedure with it
    /// (<see cref="ReadsWithTheWordAsAProcedureName"/>), so <c>FREE ptr.</c>, a statement of the same verb, is no reference.
    /// The token stream is complete when the parser runs (the rewriters fill it), so the whole program is read; the references
    /// are gathered once per word type (<see cref="ProcedureReferencesToTheWord"/>) and kept across passes over the same token
    /// stream: <see cref="CobolParserCoreBase.Reset"/> only marks the memo for a re-check, and the next pass reuses it while the stream's token types and
    /// channels are unchanged (<see cref="ReferencesMemoForThisPass"/>). Read-only.</summary>
    internal bool NamedAsAProcedureElsewhere(IToken word)
    {
        var memo = _referencesMemoCurrent ? _procedureReferences! : ReferencesMemoForThisPass();
        if (!memo.Found.TryGetValue(word.Type, out var references))
            memo.Found[word.Type] = references = ProcedureReferencesToTheWord(word.Type);
        return references.Exists(i => i != word.TokenIndex);
    }

    /// <summary>The stream index of every token of <paramref name="type"/> whose sentence, read with that token as a user-defined
    /// word, names a procedure with it: the evidence <see cref="NamedAsAProcedureElsewhere"/> asks, gathered once per word
    /// (a legal <c>GOBACK.</c> reaches the question at every <c>GOBACK.</c> sentence, so a
    /// scan of the whole stream per token would be quadratic in them). A token that is itself a bare verb sentence
    /// (<see cref="IsBareVerbSentence"/>) is no reference without a read: <c>VERB.</c> is no <c>sentence</c> when the word is
    /// a user-defined one, so the commonest legal case costs two neighbour lookups per sentence, never a parse.</summary>
    private List<int> ProcedureReferencesToTheWord(int type)
    {
        var references = new List<int>();
        for (int i = 0; i < TokenStream.Size; i++)
        {
            if (TokenStream.Get(i) is not { } other || other.Type != type || IsBareVerbSentence(other)) continue;
            var sentence = TokenSpan.Sentence(TokenStream, TokenSpan.SentenceStart(TokenStream, i), i);
            int at = sentence.IndexOf(other);
            if (at >= 0 && MayNameAProcedure(sentence, at) && ReadsWithTheWordAsAProcedureName(sentence, at, CobolParserCore.RULE_sentence))
                references.Add(i);
        }
        return references;
    }

    /// <summary>What a reading of a sentence depends on is the types and channels of its tokens (every predicate reads as true,
    /// <see cref="SpeculativeReadings.Reading"/>), so the references <see cref="ProcedureReferencesToTheWord"/> found in a token stream stay true until
    /// a token's type or channel changes. Each parse pass resets the parser (<see cref="CobolParserCoreBase.Reset"/>), and both
    /// stages of a parse, and every round of the reservation gate that leaves the stream as it was, would each rescan the whole
    /// program; the memo is therefore kept across <see cref="CobolParserCoreBase.Reset"/> and checked once per pass against the stream's shape.</summary>
    private sealed class ReferencesMemo(ITokenStream stream, long[] shape)
    {
        public readonly ITokenStream Stream = stream;
        public readonly long[] Shape = shape;
        public readonly Dictionary<int, List<int>> Found = [];
    }

    private ReferencesMemo? _procedureReferences;
    private bool _referencesMemoCurrent;

    /// <summary>The memo for the stream as it stands now: the one kept from an earlier pass when the stream is the same object with
    /// every token's type and channel unchanged, else a new one. Checked once per pass (<see cref="_referencesMemoCurrent"/>, cleared by
    /// <see cref="CobolParserCoreBase.Reset"/>), so a token the parse itself retypes during a pass does not rebuild the memo.</summary>
    private ReferencesMemo ReferencesMemoForThisPass()
    {
        var shape = new long[TokenStream.Size];
        for (int i = 0; i < shape.Length; i++)
            shape[i] = TokenStream.Get(i) is { } t ? ((long)t.Type << 32) | (uint)t.Channel : -1;
        if (_procedureReferences is not { } kept || !ReferenceEquals(kept.Stream, TokenStream) || !kept.Shape.AsSpan().SequenceEqual(shape))
            _procedureReferences = new ReferencesMemo(TokenStream, shape);
        _referencesMemoCurrent = true;
        return _procedureReferences;
    }

    /// <summary>How many speculative sentence reads <see cref="ReadsWithTheWordAsAProcedureName"/> has made: the witness the
    /// unit tests read, so that conforming source (a program of <c>GOBACK.</c> paragraphs) is shown to cost no read.</summary>
    internal int ProcedureNameReadsMade { get; private set; }

    /// <summary>Whether <paramref name="word"/> is a statement verb that is its sentence's only word: the separator period
    /// stands before it and after it (<c>STOP.</c>, <c>DISPLAY.</c>, <c>MOVE.</c>, <c>PERFORM.</c>, <c>READ.</c>, <c>FREE.</c>),
    /// which the parse took as that statement and refused at the period or at the word (a reservation-gated
    /// verb), the error strategy reporting both at the period. That text is also a paragraph header (§2023:14.4.3: "A paragraph consists of a paragraph-name followed
    /// by a separator period"), and no token of it says which the source meant. The evidence is elsewhere in the program
    /// (<see cref="NamedAsAProcedureElsewhere"/>): a reference makes it the header of a reserved paragraph-name (COBOL0901), and
    /// none leaves the operand the statement lacks, a fault the source certainly holds, with its own report, as every other
    /// incomplete statement has. A section header (<c>DISPLAY SECTION.</c>) has no such twin: the misreading died at SECTION, a
    /// word, not at the period. A word no statement begins with has no statement reading: the header is its only reading.</summary>
    internal bool IsBareVerbSentence(IToken word)
        => ParserGrammarFacts.StatementOpeners.Contains(word.Type)
           && TokenSpan.PreviousDefault(TokenStream, word.TokenIndex) is { } before && TokenSpan.EndsSentence(before)
           && TokenSpan.NextDefault(TokenStream, word.TokenIndex) is { } after && TokenSpan.EndsSentence(after);

    /// <summary>One decision for a bare verb: is <paramref name="word"/> a verb that is its sentence's
    /// only word (<see cref="IsBareVerbSentence"/>) with no procedure reference elsewhere to make it a header
    /// (<see cref="NamedAsAProcedureElsewhere"/>)? Then the sentence is the verb's statement, whole or lacking its operand, and
    /// the header reading, the reserved-procedure-name reading and the reserved-word report each yield to it.</summary>
    internal bool SentenceIsTheVerbsStatement(IToken word)
        => IsBareVerbSentence(word) && !NamedAsAProcedureElsewhere(word);

    /// <summary>Is the sentence the verb's statement lacking its operand, not a complete one?
    /// <see cref="SentenceIsTheVerbsStatement"/> holds and the verb alone is no statement. <c>FREE.</c> lacks the data-name §2023:14.9.15.2
    /// prints and <c>DISPLAY.</c> the operand of §2023:14.9.11.2 Format 1, but <c>GOBACK.</c> (§2023:14.9.18), <c>COMMIT.</c> (§2023:14.9.7) and
    /// <c>ROLLBACK.</c> (§2023:14.9.36) are complete with none, and a legal sentence is never faulted. Asked of the grammar
    /// (<see cref="VerbAloneIsAStatement"/>), never of a list of verbs.</summary>
    internal bool IsIncompleteVerbSentence(IToken word)
        => SentenceIsTheVerbsStatement(word) && !VerbAloneIsAStatement(word);

    /// <summary>Does the <c>statement</c> rule accept <paramref name="word"/> by itself? A function of the verb's token type
    /// alone (the tokens are the verb, and the interpreter reads every predicate as true, <see cref="SpeculativeReadings.Reading"/>), so it is
    /// answered once per type for the process: a program of <c>GOBACK.</c> sentences costs one parse, never one each.</summary>
    private bool VerbAloneIsAStatement(IToken word)
    {
        if (s_verbAloneIsAStatement.TryGetValue(word.Type, out bool alone)) return alone;
        alone = parser.Readings.Reading([new CommonToken(word)], CobolParserCore.RULE_statement, out _) is { Next: TokenConstants.EOF };
        return s_verbAloneIsAStatement[word.Type] = alone;
    }

    private static readonly System.Collections.Concurrent.ConcurrentDictionary<int, bool> s_verbAloneIsAStatement = new();

    /// <summary>Is <paramref name="word"/> an incomplete bare-verb sentence (<see cref="IsIncompleteVerbSentence"/>) whose verb
    /// is reservation-gated, so that <see cref="procedureHeaderHere"/> refuses the paragraph-header reading the prediction
    /// would otherwise keep alive beside the statement's? A verb reserved at every edition has no such
    /// second reading, and its sentence is predicted as the statement it is.</summary>
    internal bool HeaderReadingRefused(IToken word)
        => parser.EditionWords.ReservedGatedWord(word) is not null && IsIncompleteVerbSentence(word);

    /// <summary>The separator period that ends the incomplete bare-verb sentence <paramref name="word"/> begins
    /// (<see cref="IsIncompleteVerbSentence"/>), else null: the token where the statement's missing operand is due, and where
    /// its fault is reported. A verb written where a computer-name stands (<c>SOURCE-COMPUTER. ENTER.</c>) begins no sentence: it is a reserved
    /// word used as a system-name, whose report names the word.</summary>
    internal IToken? PeriodOfAnIncompleteVerbSentence(IToken word)
        => IsIncompleteVerbSentence(word) && ClosedFormats.ComputerNameSlotAt(parser.Context, word) is null
            ? TokenSpan.NextDefault(TokenStream, word.TokenIndex) : null;

    /// <summary>Whether the last construct <paramref name="ctx"/> matched (its last rule child, and that child's, down the
    /// chain) is a procedure division: the parse completed the division just before the fault.</summary>
    private static bool EndsWithAProcedureDivision(ParserRuleContext ctx)
    {
        for (var c = ctx; c is { ChildCount: > 0 } && c.GetChild(c.ChildCount - 1) is ParserRuleContext last; c = last)
            if (last.RuleIndex == CobolParserCore.RULE_procedureDivision) return true;
        return false;
    }

    /// <summary>Whether <paramref name="word"/>'s terminal in <paramref name="tree"/> stands in <c>procedureName</c>
    /// (through the <c>cobolWord</c> rule that holds an IDENTIFIER).</summary>
    private static bool NamesAProcedure(IParseTree tree, IToken word)
    {
        var pending = new Stack<IParseTree>();
        pending.Push(tree);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is ITerminalNode leaf)
            {
                if (!ReferenceEquals(leaf.Symbol, word)) continue;
                var owner = leaf.Parent as ParserRuleContext;
                while (owner is { RuleIndex: CobolParserCore.RULE_cobolWord }) owner = owner.Parent as ParserRuleContext;
                return owner is { RuleIndex: CobolParserCore.RULE_procedureName };
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        return false;
    }
}
