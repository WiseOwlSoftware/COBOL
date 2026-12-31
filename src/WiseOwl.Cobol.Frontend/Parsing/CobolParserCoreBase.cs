// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The superclass of the ANTLR-generated <see cref="CobolParserCore"/>: what the parse is given (the edition, the group's word
/// overrides, the area-A openings), what it counts and reports, and the predicate types the grammar's predicate and declaration
/// actions call, each by name (<c>{Lookahead.boolExprAhead()}?</c>).
/// </summary>
public closed class CobolParserCoreBase : Parser
{
    protected CobolParserCoreBase(ITokenStream input, TextWriter output, TextWriter errorOutput)
        : base(input, output, errorOutput)
    {
        Words = new(this);
        Declared = new(this);
        Lookahead = new(this);
        Locale = new(this);
        EditionWords = new(this);
        ContextWords = new(this);
        Readings = new(this);
        ProcedureNames = new(this);
        ScreenStatements = new(this);
    }

    /// <summary>Predict with <see cref="CobolPrediction"/> in place of the generated parser's simulator, through the same DFA.</summary>
    internal void PredictAsCobol() => Interpreter = Prediction = new CobolPrediction(this, Interpreter);

    /// <summary>The prediction of <see cref="PredictAsCobol"/>.</summary>
    internal CobolPrediction? Prediction { get; private set; }

    /// <summary>The words read by their text.</summary>
    internal WordPredicates Words { get; }

    /// <summary>The names the program declares.</summary>
    internal DeclaredNames Declared { get; }

    /// <summary>The words the program names something with, for the predicates of the vendors' words.</summary>
    internal ProgramWords OwnWords => _ownWords ??= new(TokenStream, Edition);

    private ProgramWords? _ownWords;

    /// <summary>The readings the tokens ahead tell apart.</summary>
    internal LookaheadPredicates Lookahead { get; }

    /// <summary>The locale facility's clauses and phrases.</summary>
    internal LocalePredicates Locale { get; }

    /// <summary>What the compile edition decides.</summary>
    internal EditionWordPredicates EditionWords { get; }

    /// <summary>The context-sensitive words the parse read as names.</summary>
    internal ContextSensitiveWordScreen ContextWords { get; }

    /// <summary>The speculative readings of a run of tokens.</summary>
    internal SpeculativeReadings Readings { get; }

    /// <summary>The reserved words that stand for procedure-names.</summary>
    internal ProcedureNameReadings ProcedureNames { get; }

    /// <summary>The vendors' ACCEPT and DISPLAY at a screen position.</summary>
    internal ScreenStatementPredicates ScreenStatements { get; }

    /// <summary>What the walks after a fault have cost.</summary>
    internal WalkWork WalkWork { get; } = new();

    /// <summary>
    /// The targeted edition: the single source of the dialect year the parser's edition reads consult.
    /// Defaults to COBOL-85 (strict): the level the NIST CCVS corpus targets; the front end sets it explicitly,
    /// both axes, for every real parse.
    /// <para>The getter is the front end's. The parse reads the edition in <see cref="EditionWords"/>, the one set of predicates that
    /// do, and a syntax diagnostic cites the rule of the edition in force through it; no other assembly can read it, so a
    /// pass of the compiler cannot take its edition from a parser.</para>
    /// </summary>
    public EditionInfo Edition { internal get; set; } = EditionInfo.Of(85);

    /// <summary>
    /// The compilation group's <c>&gt;&gt;COBOL-WORDS</c> overrides (ISO §2023:7.3.10), set by the frontend beside
    /// <see cref="Edition"/>. <b>The parser needs it because several of its predicates classify a word by
    /// TEXT</b>, LOCALE, ORDER, CLASSIFICATION, ATTRIBUTE and the LC_ categories are §2023:8.9/§2023:8.10 words that are
    /// deliberately NOT lexer tokens, so the lexer's <c>CobolWordsRewriter.Plan</c> retype cannot reach them and a raw text
    /// comparison here is inert to the directive in both directions: an EQUATEd synonym would not steer the
    /// prediction (legal source rejected) and an UNDEFINE'd word would still steer it (the user's data-name
    /// silently eaten). Every such comparison goes through <see cref="Words"/>.
    /// </summary>
    public CobolWordsMap CobolWords { get; set; } = CobolWordsMap.Empty;

    /// <summary>The one place a context-sensitive word read as a name is held to ISO §2023:8.10: "If a context-sensitive word is
    /// used where the context-sensitive word is permitted in the general format, the word is treated as a keyword; otherwise it is treated
    /// as a user-defined word". The grammar offers the word as a name in every name slot, so where the keyword reading of a
    /// construct does not parse the prediction takes the name: <c>COLUMN CENTER.</c> with a constant CENTER would be column 5. Every
    /// <c>cobolWord</c> the parse completes comes here; a word of the edition's list whose construct permits the keyword at that very
    /// position (<see cref="ResimulationWalk.TakesAsKeyword"/>) is refused, and in every other position it stays a name. No word and no
    /// position is listed: the grammar and the edition's table hold both.</summary>
    public override void ExitRule()
    {
        var rule = Context;
        try { ContextWords.HoldNameToItsFormat(); }
        finally { base.ExitRule(); }   // a refusal of the speculative pass is thrown, and each rule it leaves still ends
        _limits.Exit(rule);
        switch (rule)
        {
            case CobolParserCore.DataDescriptionEntryContext data: _screenNames.Declare(data); break;
            case CobolParserCore.ScreenDescriptionEntryContext screen: _screenNames.Declare(screen); break;
            case CobolParserCore.ConstantEntryContext constant: _screenNames.Declare(constant); break;
            case CobolParserCore.ImplementorSwitchEntryContext mnemonic: _screenNames.Declare(mnemonic); break;
            case CobolParserCore.SymbolicCharacterEntryContext symbolic:
                foreach (var name in symbolic.cobolWord()) Declared.declareName(name.Start);
                break;
            default: if (ScreenNameScopes.IsSourceElement(rule)) _screenNames.Exit(); break;
        }
    }

    /// <summary>The screen-names a statement of the source element being parsed can write: each entry of a data division is
    /// recorded as its rule ends, and a rule ends only in the parse itself, never during prediction. The conditional
    /// phrases read it (<see cref="EditionWordPredicates.conditionalPhraseAssociates"/>).</summary>
    internal ScreenNameScopes ScreenNames => _screenNames;

    private readonly ScreenNameScopes _screenNames = new();

    /// <summary>How deep the text being parsed is, held to what the compiler takes.</summary>
    private readonly SourceLimits _limits = new();

    /// <inheritdoc/>
    public override void EnterRule(ParserRuleContext localctx, int state, int ruleIndex)
    {
        base.EnterRule(localctx, state, ruleIndex);
        _limits.Enter(localctx, CurrentToken);
        if (ScreenNameScopes.IsSourceElement(localctx)) _screenNames.Enter(localctx);
        if (ruleIndex == CobolParserCore.RULE_procedureDivision) PositionedStatementReading.Mark(this);
    }

    /// <summary>The syntax errors the error strategy reported through <see cref="NotifyParseError"/> since the last
    /// <see cref="Reset"/>; ANTLR's own count holds the rest.</summary>
    private int _diagnosedErrors;

    /// <inheritdoc/>
    public override int NumberOfSyntaxErrors => base.NumberOfSyntaxErrors + _diagnosedErrors + MissingPeriods + MissingEndMarkers.Count + MissingDivisionHeaders.Count;

    /// <summary>The virtual separator periods the token stream holds (<see cref="MissingPeriodStream"/>): each is a
    /// separator period the source forgot before an area-A opening, a syntax error the parse never meets as such, so the count
    /// is part of <see cref="NumberOfSyntaxErrors"/> and survives <see cref="Reset"/>, which re-reads the same stream.</summary>
    public int MissingPeriods { get; set; }

    /// <summary>The end markers the source forgot, which the token stream holds as virtual ones: each entry is one syntax error, counted as
    /// <see cref="MissingPeriods"/> is.</summary>
    internal IReadOnlyList<MissingEndMarkers> MissingEndMarkers { get; set; } = [];

    /// <summary>The division headers the source forgot, which the token stream holds as virtual ones, counted the same way.</summary>
    internal IReadOnlyList<MissingDivisionHeaders> MissingDivisionHeaders { get; set; } = [];

    /// <summary>The one report of a diagnosed syntax error: counted as ANTLR's
    /// <c>NotifyErrorListeners</c> counts one, and handed to each listener: typed to a <see cref="IParseErrorSink"/>, so its
    /// code travels as a code, and as ANTLR's <c>SyntaxError</c> with the message to any other listener, at the token's own
    /// line and column as ANTLR places it.</summary>
    internal void NotifyParseError(IToken offending, ParseError error, RecognitionException? e)
    {
        _diagnosedErrors++;
        if (!MissingPeriodStream.IsVirtual(offending)) _reportedAt.Add(offending.TokenIndex);
        if (_held is not null) _held.Add((offending, error, e));
        else Tell(offending, error, e);
    }

    private List<(IToken Offending, ParseError Error, RecognitionException? Exception)>? _held;

    /// <summary>Keep the reports of a parse that may have to be made again (<see cref="GuessingPrediction.WasMisled"/>) until <see cref="TellHeldReports"/>.</summary>
    internal void HoldReports()
    {
        _held = [];
        _reportedAt.Clear();
    }

    /// <summary>The tokens that syntax errors were reported at.</summary>
    private readonly HashSet<int> _reportedAt = [];

    /// <summary>Do the errors of this parse go past those that are shown (<see cref="CobolErrorListener.MaxErrors"/>)? Nothing is said of a further one, so none is diagnosed.</summary>
    internal bool ErrorsAreNoLongerShown => _reportedAt.Count > CobolErrorListener.MaxErrors;

    /// <summary>Hand the reports of the parse to the listeners, the text read as written again.</summary>
    internal void TellHeldReports()
    {
        RestoreWordsReread();
        var held = _held;
        _held = null;
        foreach (var (offending, error, e) in held ?? []) Tell(offending, error, e);
    }

    /// <summary>One report to each listener.</summary>
    private void Tell(IToken offending, ParseError error, RecognitionException? e)
    {
        foreach (var listener in ErrorListeners)
        {
            if (listener is IParseErrorSink sink) sink.ParseError(this, offending, error);
            else listener.SyntaxError(ErrorOutput, this, offending, offending.Line, offending.Column, error.Message, e);
        }
    }

    /// <summary>A syntax error that is the consequence of a fault another stage reports (a word that ends in a hyphen, COBOL2773):
    /// counted, so the parse still fails and the stages that follow a failed parse run (the word screen above all),
    /// and handed to no listener, so the fault is reported once.</summary>
    internal void CountUnreportedParseError() => _diagnosedErrors++;

    /// <summary><see cref="CountUnreportedParseError()"/>, keeping the first such error as the parse would have worded it
    /// (<see cref="UnreportedParseError"/>).</summary>
    internal void CountUnreportedParseError(IToken offending, ParseError error)
    {
        CountUnreportedParseError();
        UnreportedParseError ??= (offending, error);
    }

    /// <summary>A refusal always says why: the first syntax error left to another stage since the last <see cref="Reset"/>.
    /// The pipeline reports it when that stage, once run, reported no error.</summary>
    internal (IToken At, ParseError Error)? UnreportedParseError { get; private set; }

    public override void Reset()
    {
        base.Reset();
        if (EditionWords is null) return;   // ANTLR's constructor resets the parser before its predicate types exist
        _diagnosedErrors = 0;
        UnreportedParseError = null;
        _limits.Reset();
        RestoreWordsReread();   // a new pass reads the source as written
        _screenNames.Clear();
        _ownWords = null;
        Declared.Reset();
        EditionWords.Reset();
        Readings.Reset();
        ProcedureNames.Reset();
    }

    /// <summary>A reserved word the report refused as a user-defined word is read as one from here on:
    /// the word is retyped <c>IDENTIFIER</c> in the token stream, exactly as the reservation gate retypes a word §2023:8.9 leaves
    /// free (<see cref="ReservationGateRewriter.Retype"/>), so the parse goes on with the name the user wrote there. One
    /// fault, one diagnostic: the report has named the word; what the source goes on to say (<c>RECEIVE = 1</c>, a condition
    /// whose whole left operand the word is) is parsed as written, and deleting the word could not repair it. The repair
    /// belongs to the pass that made it: the original type is kept and put back when the pass ends
    /// (<see cref="RestoreWordsReread"/>), so the decision of the pass that follows (the gate's retype of a word the
    /// program declares, which looks for a keyword token) sees the source as written. False where the token cannot be retyped.</summary>
    internal bool ReadAsUserWord(IToken word)
    {
        if (word is not IWritableToken writable) return false;
        (_reread ??= []).Add((writable, word.Type, word.Channel));
        writable.Type = CobolLexer.IDENTIFIER;
        return true;
    }

    /// <summary>Put back the type and channel of every word <see cref="ReadAsUserWord"/> or <see cref="SetAside"/> changed. Called when a pass ends
    /// (<see cref="ReservationGateRewriter.ParseToFixpoint"/>) and when the parser is reset.</summary>
    internal void RestoreWordsReread()
    {
        if (_reread is not { } repaired) return;
        foreach (var (token, type, channel) in repaired) (token.Type, token.Channel) = (type, channel);
        _reread = null;
    }

    /// <summary>The words the parse reads otherwise than the source wrote them, with their own types and channels.</summary>
    private List<(IWritableToken Token, int Type, int Channel)>? _reread;

    /// <summary>Read <paramref name="statement"/> as a CONTINUE statement until the pass ends: its verb becomes the word, and the rest of
    /// it no token of the parse.</summary>
    internal void SetAside(FaultedStatement statement)
    {
        var stream = (ITokenStream)InputStream;
        for (int i = statement.Verb.TokenIndex; i < statement.End; i++)
        {
            if (stream.Get(i) is not { Channel: TokenConstants.DefaultChannel } word || word is not IWritableToken writable) continue;
            (_reread ??= []).Add((writable, word.Type, word.Channel));
            if (i == statement.Verb.TokenIndex) writable.Type = CobolLexer.CONTINUE;
            else writable.Channel = TokenConstants.HiddenChannel;
        }
    }

    /// <summary>The indexes of the tokens that begin their fixed-form line in area A, at an edition whose reference format has
    /// areas (<see cref="Preprocessor.FixedFormAreas.LineOpeningsInAreaA"/>), set by the front end beside
    /// <see cref="Edition"/> for every parse; empty from COBOL-2002 on, in free form, and for a parser no front end set up.</summary>
    public IReadOnlySet<int> AreaAOpenings { get; set; } = System.Collections.Frozen.FrozenSet<int>.Empty;

    /// <summary>Does <paramref name="token"/> begin its fixed-form line in area A (<see cref="AreaAOpenings"/>)? The one
    /// question the parse and its error recovery (<c>CobolErrorStrategy</c>) ask of a token's reference-format area.</summary>
    internal bool OpensAreaA(IToken token) => AreaAOpenings.Count != 0 && AreaAOpenings.Contains(token.TokenIndex);

    /// <summary>Does <paramref name="token"/>, where the parse stands now, begin the next entry or the next procedure header?
    /// In the COBOL-85 reference format a sentence, entry, phrase or clause is continued "by starting subsequent
    /// line(s) in area B" (§1985:IV.7.2.2), and "successive sentences or entries either begin in area B" (§1985:IV.7.3.3), so a
    /// token that begins its line in area A is no more of what stands before it. Two arms, one per division whose text the areas
    /// govern:
    /// <list type="bullet">
    /// <item>the DATA division: an INTEGER there is the next entry's level-number. "Each Data Division entry begins with a
    /// level indicator or a level-number" and "the last clause is always terminated by a separator period" (§1985:IV.7.4);</item>
    /// <item>a SENTENCE of the procedure division: a word or integer that begins its line in area A and writes a header (the
    /// separator period or SECTION follows it) is the next paragraph's or section's name. "The paragraph header or
    /// paragraph-name starts in area A" (§1985:IV.7.3.3) and "the section header must start in area A" (§1985:IV.7.3.2).</item>
    /// </list>
    /// The parse does not ask: the token stream carries the separator period before such a token
    /// (<see cref="MissingPeriodStream"/>), which ended the entry or sentence before it. The error recovery asks, for a token
    /// that stands at a fault: the follower is the next token on the default channel. False at every edition without areas
    /// (<see cref="AreaAOpenings"/> is empty).</summary>
    internal bool OpensTheNextEntry(IToken token)
    {
        if (AreaAOpenings.Count == 0 || !AreaAOpenings.Contains(token.TokenIndex)) return false;
        for (RuleContext? context = Context; context is not null; context = context.Parent)
        {
            if (context.RuleIndex == CobolParserCore.RULE_sentence)
                return (TokenSpan.NextDefault(TokenStream, token.TokenIndex)?.Type ?? TokenConstants.EOF) is CobolLexer.DOT or CobolLexer.SECTION;
            if (context.RuleIndex == CobolParserCore.RULE_dataDivision) return token.Type == CobolLexer.INTEGERLIT;
        }
        return false;
    }
}
