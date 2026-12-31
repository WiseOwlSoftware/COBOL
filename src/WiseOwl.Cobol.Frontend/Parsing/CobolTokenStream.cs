// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using Antlr4.Runtime.Misc;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// The one preparation of a token stream and its parser. Every reading of COBOL source text, the
/// whole group's parse (<c>GroupParse.LexAndParseOnce</c>), its reading of the debugging lines as source
/// (<c>DebuggingLineSyntax.ReportBreakingTheProgramAsSource</c>), the fragment re-parse
/// (<see cref="FragmentParse.Parse"/>), a recorded skeleton's re-parse (<see cref="FragmentParse.ParseUnit"/>) and the
/// keyword probe (<c>CobolKeywordTokens.LexProbe</c>), takes its tokens from <see cref="Prepare"/> and its parser from
/// <see cref="Parser"/>, so the steps run in one order, written here:
/// <list type="number">
/// <item><b>Lex</b> (<see cref="Lexer"/>): the lexer is primed with the compile's word decisions at the edition
/// (<see cref="TokenRetypes.PrimeLexer"/>: the <c>&gt;&gt;COBOL-WORDS</c> plan, the reserved words that are no subscript
/// trigger, the Annex C spelling) before any tokenization, then the reading's own lexer setup (a fragment's region prime),
/// and it reports only to the reading's error listener, never to ANTLR's console listener.</item>
/// <item><b>The debugging lines</b>, first of the rewriters (<see cref="DebuggingLineRewriter"/>: every later reader must
/// see only the lines that are source); the step may ask for the text to be lexed again.</item>
/// <item><b>The PERFORM of an EXIT PERFORM</b> (<see cref="ExitPerformRewriter"/>).</item>
/// <item><b>The ID of an ID DIVISION header</b> (<see cref="IdDivisionRewriter"/>).</item>
/// <item><b>The words of other compilers</b> that stand for a keyword (<see cref="EqualsRewriter"/>, <see cref="VendorWordRewriter"/>), in a stream of the whole source text.</item>
/// <item><b>ZERO beside an arithmetic operator</b> (<see cref="ZeroTokenRewriter"/>), when the reading asks.</item>
/// <item><b>The §2023:8.9 reservation gate's retype</b> (<see cref="TokenRetypes.Rewrite"/> for a stream of the whole source
/// text, <see cref="TokenRetypes.RewriteSlice"/> for a fragment of it).</item>
/// </list>
/// A reading chooses which debugging-line step, whether ZERO is rewritten and which retype applies, each an explicit
/// argument, never a default, so that a fragment copy cannot inherit an answer by omission
/// (<see cref="FragmentParse"/>), but it never chooses the order.
/// <para>Because every reading passes here, the token-stream and parse-tree differential observes them here
/// (<see cref="IReadingObserver"/>): each lexer's errors, each prepared stream and each parser's trees.</para>
/// </summary>
public static class CobolTokenStream
{
    /// <summary>The debugging-line step of a reading: it settles the debugging lines of <paramref name="tokens"/>, freshly
    /// lexed from <paramref name="text"/>, and answers null, or answers the text to lex again (a debugging line that is source
    /// inside a region the lexer skipped has its carrier blanked in <paramref name="text"/>).</summary>
    public delegate string? DebuggingLineStep(CommonTokenStream tokens, string text);

    /// <summary>The step of a slice of text the whole parse already read: a debugging line that is source had its carrier
    /// blanked before the main lex, so a carrier left in the slice is a comment line, hidden exactly as the
    /// main lexer's region skip hid it.</summary>
    public static readonly DebuggingLineStep HideDebuggingLines = (tokens, _) =>
    {
        DebuggingLineRewriter.HideAll(tokens);
        return null;
    };

    /// <summary>The step of a text that holds no debugging-line carrier to settle: a lone word the keyword probe asks about,
    /// and a recorded skeleton, which is free-form text after text manipulation (<see cref="FragmentParse.ParseUnit"/>).</summary>
    public static readonly DebuggingLineStep NoDebuggingLines = (_, _) => null;

    /// <summary>Which §2023:8.9 reservation-gate retype a stream takes (<see cref="TokenRetypes"/>).</summary>
    public enum Retype
    {
        /// <summary>A stream of the whole source text the decisions were taken on (<see cref="TokenRetypes.Rewrite"/>).</summary>
        WholeText,

        /// <summary>A stream of a slice of it, whose offsets are the slice's (<see cref="TokenRetypes.RewriteSlice"/>).</summary>
        Slice,
    }

    /// <summary>Step 1: the lexer of <paramref name="text"/>, primed with <paramref name="retypes"/> at
    /// <paramref name="edition"/>, then set up by <paramref name="setup"/> (a fragment's region prime, the listing's
    /// comment recorder), reporting to <paramref name="errors"/> alone.</summary>
    public static CobolLexer Lexer(string text, TokenRetypes retypes, EditionInfo edition, IAntlrErrorListener<int> errors,
        Action<CobolLexer>? setup = null)
    {
        var lexer = new CobolLexer(new AntlrInputStream(text));
        retypes.PrimeLexer(lexer, edition);
        setup?.Invoke(lexer);
        lexer.RemoveErrorListeners();
        lexer.AddErrorListener(errors);
        if (IReadingObserver.Current.Value is { } observer) lexer.AddErrorListener(observer.LexerErrors(lexer));
        return lexer;
    }

    /// <summary>The filled, normalized token stream of <paramref name="text"/> (the class summary's steps, in their order),
    /// and the text it was lexed from, <paramref name="text"/> itself, or the text the debugging-line step blanked.</summary>
    /// <param name="text">The source text or the fragment of it to lex, after the text-manipulation stages.</param>
    /// <param name="edition">The edition whose words and forms the lexer reads.</param>
    /// <param name="retypes">The token decisions earlier passes over the same text took; <see cref="TokenRetypes.None"/> for
    /// a text read alone.</param>
    /// <param name="errors">The lexer error listener of each lex: called once per lex, so a reading that lexes again keeps
    /// the last lexer's errors, which alone describe the text the parse reads.</param>
    /// <param name="debuggingLines">What settles the debugging lines of each lex, <see cref="NoDebuggingLines"/> for a text
    /// that can hold none.</param>
    /// <param name="rewriteZero">Whether <see cref="ZeroTokenRewriter"/> runs, as any text with an arithmetic expression in
    /// it needs.</param>
    /// <param name="retype">Whether <paramref name="text"/> is the whole text <paramref name="retypes"/> was taken on or a
    /// slice of it.</param>
    /// <param name="setup">Run on each lexer before it reads, to open a region or attach a recorder; null for
    /// neither.</param>
    public static (CommonTokenStream Tokens, string Text) Prepare(string text, EditionInfo edition, TokenRetypes retypes,
        Func<IAntlrErrorListener<int>> errors, DebuggingLineStep debuggingLines, bool rewriteZero, Retype retype,
        Action<CobolLexer>? setup = null)
    {
        CommonTokenStream tokens;
        while (true)
        {
            tokens = new CommonTokenStream(Lexer(text, retypes, edition, errors(), setup));
            if (debuggingLines(tokens, text) is not { } again) break;
            text = again;
        }
        ExitPerformRewriter.Rewrite(tokens);
        IdDivisionRewriter.Rewrite(tokens);
        // Only the whole text shows whether a vendors' word is the program's own; a slice holds operands, never one of those words.
        if (retype == Retype.WholeText)
        {
            var words = new Lazy<ProgramWords>(() => new(tokens, edition));
            EqualsRewriter.Rewrite(tokens, words);
            VendorWordRewriter.Rewrite(tokens, words);
        }
        if (rewriteZero) ZeroTokenRewriter.Rewrite(tokens);
        if (retype == Retype.WholeText) retypes.Rewrite(tokens);
        else retypes.RewriteSlice(tokens);
        IReadingObserver.Current.Value?.Prepared(tokens, (CobolLexer)tokens.TokenSource);
        return (tokens, text);
    }

    /// <summary>The parser of <paramref name="tokens"/>: handed the edition (both axes) and the words map its text
    /// predicates resolve §2023:8.9/§2023:8.10 words through, reporting to nobody until the reading attaches its own listener, never to ANTLR's console listener.</summary>
    public static CobolParserCore Parser(ITokenStream tokens, EditionInfo edition, CobolWordsMap words)
    {
        // The text predicates read ahead by stream index (TokenSpan), which finds only the tokens the stream has buffered: a stream still
        // reading its source on demand would show them an end where the text goes on.
        if (tokens is BufferedTokenStream onDemand) onDemand.Fill();
        var parser = new CobolParserCore(tokens) { Edition = edition, CobolWords = words };
        parser.PredictAsCobol();
        parser.RemoveErrorListeners();
        if (IReadingObserver.Current.Value is { } observer) parser.AddParseListener(observer.ParseListener(parser));
        return parser;
    }

    /// <summary>The one whole-group parse pass: one parse of the whole stream from token 0, the pass every
    /// round of the §2023:8.9 gate loop runs (<see cref="ReservationGateRewriter.ParseToFixpoint"/>, its only caller), so the
    /// group's own parse, its copies (an EXEC's classification, a debugging-line direction) and a recorded skeleton's re-parse
    /// (<see cref="FragmentParse.ParseUnit"/>) recover from an error the same way and feed the gate the same offenders: a
    /// copy of the pass with a different error strategy could free a different word than the defining group's parse.
    /// First as every text is read (<see cref="ReadSound"/>); where that stopped at a fault, from token 0 again
    /// under <see cref="CobolErrorStrategy"/>, the authoritative pass, which alone reports to <paramref name="listener"/> and
    /// <paramref name="witness"/>. Either is made again where a guess of the prediction misled it (<see cref="GuessingPrediction"/>).</summary>
    /// <param name="parser">The group's parser, reset here; its listeners are this pass's alone while the pass runs and
    /// after it.</param>
    /// <param name="tokens">The filled stream <paramref name="parser"/> reads, rewound here.</param>
    /// <param name="listener">The reading's diagnosing listener, or null for a reading that only asks whether the text parses.</param>
    /// <param name="witness">The gate's offender witness for this pass.</param>
    private static CobolParserCore.CompilationGroupContext ParsePass(CobolParserCore parser, ITokenStream tokens,
        IAntlrErrorListener<IToken>? listener, IAntlrErrorListener<IToken> witness)
    {
        if (ReadSound(parser, tokens, static p => p.compilationGroup(), out _) is { } sound) return sound;
        if (listener is not null) parser.AddErrorListener(listener);
        parser.AddErrorListener(witness);
        while (true)
        {
            Begin(parser, tokens, new CobolErrorStrategy());
            parser.HoldReports();
            try
            {
                var tree = parser.compilationGroup();
                parser.TellHeldReports();
                return tree;
            }
            catch (MisledParseException) { }
        }
    }

    /// <summary>What <paramref name="rule"/> reads from the start of <paramref name="tokens"/>, or null where the text has a fault, at <paramref name="fault"/>: the reading of every text, whole or
    /// a fragment, that reports nothing. It stops at the first token no reading takes. One that only the reading of a guess refuses is no fault (<see cref="GuessingPrediction"/>), and the text is
    /// read again. The parser has no error listener after it.</summary>
    internal static T? ReadSound<T>(CobolParserCore parser, ITokenStream tokens, Func<CobolParserCore, T> rule, out IToken? fault) where T : class
    {
        parser.RemoveErrorListeners();
        while (true)
        {
            Begin(parser, tokens, new BailErrorStrategy());
            try
            {
                fault = null;
                return rule(parser);
            }
            catch (Exception e) when (e is ParseCanceledException or RecognitionException)
            {
                // Any other exception (a predicate's or lexer action's bug) propagates: retried, it would surface as a misleading syntax error.
                fault = (e as RecognitionException ?? e.InnerException as RecognitionException)?.OffendingToken;
                if (fault is null || !parser.Prediction!.WasMisled(tokens, fault)) return null;
            }
        }
    }

    private static void Begin(CobolParserCore parser, ITokenStream tokens, IAntlrErrorStrategy strategy)
    {
        tokens.Seek(0);
        parser.Reset();
        parser.Prediction!.ForgetGuesses();
        parser.ErrorHandler = strategy;
    }

    /// <summary><see cref="ParsePass"/> of a text that passes no limit of the compiler (<see cref="SourceLimits"/>). One that does is refused with COBOL9743 and has no tree: what
    /// stands after the limit was not read, so nothing is reported of it; a syntax error before it is.</summary>
    internal static CobolParserCore.CompilationGroupContext ParseWithinLimits(CobolParserCore parser, ITokenStream tokens,
        IAntlrErrorListener<IToken>? listener, IAntlrErrorListener<IToken> witness)
    {
        try
        {
            if (SourceLimits.Unclosed(tokens) is not { } unclosed) return ParsePass(parser, tokens, listener, witness);
            parser.TokenStream = SentencesBefore(tokens, unclosed.At);
            ParsePass(parser, parser.TokenStream, listener is null ? null : new ErrorsWithin(listener), new ErrorsWithin(witness));
            throw unclosed;
        }
        catch (SourceLimitException limit)
        {
            parser.TokenStream = tokens;
            parser.RemoveErrorListeners();
            if (listener is not null) parser.AddErrorListener(listener);
            parser.AddErrorListener(witness);
            parser.NotifyParseError(limit.At, new ParseError(Diagnostics.DiagnosticDescriptors.COBOL9743.Code,
                Diagnostics.DiagnosticDescriptors.COBOL9743.Format(limit.Message)), null);
            return new CobolParserCore.CompilationGroupContext(null, -1) { Start = limit.At, Stop = limit.At };
        }
    }

    /// <summary>The text of <paramref name="tokens"/> up to the last period before <paramref name="at"/>.</summary>
    private static CommonTokenStream SentencesBefore(ITokenStream tokens, IToken at)
    {
        int length = at.TokenIndex;
        while (length > 0 && tokens.Get(length - 1).Type != CobolLexer.DOT) length--;
        var before = new CommonTokenStream(new ListTokenSource([.. Enumerable.Range(0, length).Select(tokens.Get)]));
        before.Fill();
        return before;
    }

    /// <summary>The errors of a text that is cut: what is found at its end is the cut's and is not reported.</summary>
    private sealed class ErrorsWithin(IAntlrErrorListener<IToken> listener) : IAntlrErrorListener<IToken>, IParseErrorSink
    {
        public void ParseError(IRecognizer recognizer, IToken offending, ParseError error)
        {
            if (offending.Type == TokenConstants.EOF) return;
            if (listener is IParseErrorSink sink) sink.ParseError(recognizer, offending, error);
            else listener.SyntaxError(TextWriter.Null, recognizer, offending, offending.Line, offending.Column, error.Message, null!);
        }

        public void SyntaxError(TextWriter output, IRecognizer recognizer, IToken offendingSymbol, int line, int charPositionInLine, string msg, RecognitionException e)
        {
            if (offendingSymbol is not { Type: TokenConstants.EOF }) listener.SyntaxError(output, recognizer, offendingSymbol!, line, charPositionInLine, msg, e);
        }
    }

    /// <summary>The re-lex loop: a '(' after a reserved word opens a subscript only if the program declares the
    /// word, a finding of the PARSE, so <paramref name="attempt"/> lexes and parses with <paramref name="retypes"/>, and an
    /// attempt whose declarations prime the lexer differently (<see cref="TokenRetypes.LexesDifferentlyFrom"/>) is run again
    /// with them. Each attempt declares at least one more word of a finite set, so the loop ends; nearly every text is
    /// parsed once. Answers the last attempt's result.</summary>
    /// <param name="retypes">The decisions the first attempt starts from.</param>
    /// <param name="edition">The edition the lexer reads at, which decides whether two sets of declarations lex
    /// differently.</param>
    /// <param name="attempt">One lex and parse under the retypes it is given; answers its result and the retypes its parse
    /// found (<c>CompilationGroupContext.TokenRetypes</c>).</param>
    public static T UntilLexStable<T>(TokenRetypes retypes, EditionInfo edition, Func<TokenRetypes, (T Result, TokenRetypes Found)> attempt)
    {
        while (true)
        {
            var (result, found) = attempt(retypes);
            if (!found.LexesDifferentlyFrom(retypes, edition)) return result;
            retypes = found;
        }
    }
}
