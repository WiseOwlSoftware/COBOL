// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// The lex-and-parse stage of the front end: the preprocessed free-form text of one pass to its ANTLR tree and every screen that reads the
/// token stream or the tree (the §2023:8.9 reservation gate's loop, the separator and word-character screens, the embedded-precompiler-block
/// reading, the COBOL-85 debugging-line rules of <see cref="DebuggingLineSyntax"/>). One mechanism per job: the text stages
/// (<see cref="TextStages"/>) own everything before the text, <see cref="FrontendDriver"/> owns the composition, and this type owns the
/// parse; the helpers a re-parse of a copy of the stream needs (<see cref="NewParser"/>, <see cref="ParseCopyOf"/>) are static, so the
/// debugging-line rules read them without a stage of their own.
/// </summary>
internal sealed class GroupParse(FrontendOptions options)
{
    /// <summary>
    /// Lex + parse. Each parse is the one whole-group pass (<see cref="CobolTokenStream.ParseWithinLimits"/>) inside the §2023:8.9 gate loop. The <c>ZERO</c>→<c>ZERO_ARITH</c> token rewrite runs between lexing and parsing to avoid an
    /// exponential-prediction ambiguity. Returns the tree the parser built and whether it is the program's (no syntax
    /// error was reported); the tree of a parse that reported errors is the parser's recovered one, for the
    /// source listing and never an answer to hand on. <c>Tokens</c> is the stream the parse read, and <c>Offenders</c> its tokens the parse's
    /// errors stand at, for <see cref="EndPerformLocator"/>.
    /// </summary>
    internal (CobolParserCore.CompilationGroupContext Tree, bool Parsed, IReadOnlyList<IToken> SourceDebuggingLines, IReadOnlySet<int> CommentLines,
        IReadOnlyList<SourceTextSpan>? TextClasses, IReadOnlyList<OtherDebuggingReading> OtherDebuggingReadings, IList<IToken> Tokens,
        IReadOnlyList<IToken> Offenders) LexAndParse(
        string text, string sourcePath, CobolWordsMap cobolWordsMap, DiagnosticBag diagnostics, FixedFormAreas areas,
        ReferenceFormatDiagnostics gates)
    {
        // The pass's earlier stages (line entry, COPY, directives) reported into <diagnostics> already; the attempt bags below
        // hold the lex and parse stages' own. An error of either keeps the binder from running.
        bool priorErrors = diagnostics.HasErrors;
        // >>COBOL-WORDS (ISO §2023:7.3.10.4 GR2/GR3/GR4): the lexer applies the group's synonyms and de-reserved words to each
        // token as it emits it (TokenRetypes.PrimeLexer), so PIC's mode switch, the FUNCTION argument
        // region, the subscript trigger and every reader of the filled stream (DebuggingLineRewriter's source-unit
        // boundaries) see the words the directive made. Primed before any tokenization. A no-op when the
        // group has no directive.
        var retypes = TokenRetypes.None with { CobolWords = cobolWordsMap };
        var edition = options.Edition;
        // A '(' after a reserved word is a subscript only if the program declares the word: the lexer
        // decides it at lex time, and under --permissive the only thing that tells the legacy table `B-OR (1)` from the
        // operator in `IF BZ B-OR (BW)` is whether the program declares B-OR, a finding of the PARSE. So the first
        // attempt lexes with no word declared; a parse that finds a declaration that changes which '(' open a subscript
        // (TokenRetypes.LexesDifferentlyFrom) is run again with those words declared. Each attempt declares at least one
        // more word of a finite set, so it ends; nearly every program parses once. Only the last attempt's diagnostics
        // describe the source.
        // The loop is CobolTokenStream's one re-lex loop.
        var (parse, attemptDiagnostics) = CobolTokenStream.UntilLexStable(retypes, edition, attemptRetypes =>
        {
            var bag = new DiagnosticBag();
            var once = LexAndParseOnce(text, sourcePath, cobolWordsMap, attemptRetypes, edition, priorErrors, bag, areas, gates);
            return ((once, bag), once.Tree.TokenRetypes);
        });
        foreach (var d in attemptDiagnostics.Diagnostics) diagnostics.Add(d);
        diagnostics.AddCompileOutput(attemptDiagnostics.CompileOutput);
        return parse;
    }

    /// <summary>One lex + parse of <paramref name="text"/> with <paramref name="retypes"/> priming the lexer (see
    /// <see cref="LexAndParse"/>), reporting into <paramref name="diagnostics"/>.</summary>
    private (CobolParserCore.CompilationGroupContext Tree, bool Parsed, IReadOnlyList<IToken> SourceDebuggingLines, IReadOnlySet<int> CommentLines,
        IReadOnlyList<SourceTextSpan>? TextClasses, IReadOnlyList<OtherDebuggingReading> OtherDebuggingReadings, IList<IToken> Tokens,
        IReadOnlyList<IToken> Offenders) LexAndParseOnce(
        string text, string sourcePath, CobolWordsMap cobolWordsMap, TokenRetypes retypes, EditionInfo edition,
        bool priorErrors, DiagnosticBag diagnostics, FixedFormAreas areas, ReferenceFormatDiagnostics gates)
    {
        // First: a fixed-form debugging line is source or comment per its unit's WITH DEBUGGING MODE clause;
        // every reader after this one sees only the lines that are source. A line inside an open PICTURE or subscript
        // region is the exception the rewriter cannot settle on tokens (the lexer skipped its text in that mode), so
        // each such line that is source has its carrier blanked and the text is lexed again; the loop
        // ends when none is left, at most once per debugging line. `text` then is the text every later reader
        // offsets into (the §2023:8.3.5 / §2023:13.18.40.3 rules below, the fragment re-parses of the tree's regions).
        // The debugging lines that stay source: the region lines blanked on the way (their marker is gone from the final
        // stream) and the final stream's own.
        var sourceDebuggingLines = new List<IToken>();
        // The final stream's reading: each lex attempt's replaces the last, so nothing of a discarded lex survives.
        var reading = DebuggingLineReading.None;
        LexerErrorListener lexErrors = null!;
        // Where the final lexer met each inline comment, for the source listing only.
        List<(int Line, int Column)>? commentStarts = null;
        bool debuggingSectionsAreComments = ConstructRegistry.IsAvailable(edition, Constructs.UseForDebuggingRemoved2002);
        // The paragraph a debugging line must follow at this edition; null where the edition has no debugging lines.
        var placement = DebuggingLinePlacements.At(edition);
        // The listing-control lines (an extension), taken out of the text as they are found, so no later reader sees them.
        List<ListingControlLine> listingControls = [];
        // The stream every later step reads: the debugging-line step settles each lex's lines (a source region line's carrier
        // blanked and the text lexed again), then ZERO beside an operator and the §2023:8.9 reservation gate's retype of the
        // words the program declares where the edition frees them (the >>COBOL-WORDS retype the lexer applied
        // itself), in CobolTokenStream's one order.
        (var tokens, text) = CobolTokenStream.Prepare(text, edition, retypes,
            errors: () => lexErrors = new LexerErrorListener(),
            debuggingLines: (lexed, lexedText) =>
            {
                reading = DebuggingLineRewriter.Rewrite(lexed, placement, debuggingSectionsAreComments);
                if (reading.FirstSourceRegionLine is not { } sourceRegionLine)
                {
                    var controls = ListingControlLines.Find(lexed);
                    if (controls.Any(static c => !c.ReadAsParagraph))
                    {
                        listingControls.AddRange(controls.Where(static c => !c.ReadAsParagraph));   // the others stay in the text, for the next lex to find
                        return ListingControlLines.Blanked(lexedText, controls);
                    }
                    listingControls.AddRange(controls);
                    sourceDebuggingLines.AddRange(reading.SourceLines);
                    return null;
                }
                sourceDebuggingLines.Add(sourceRegionLine);
                return DebuggingLineRewriter.WithCarriersBlanked(lexedText, [sourceRegionLine]);
            },
            rewriteZero: true, CobolTokenStream.Retype.WholeText,
            setup: lexer => lexer.CommentStarts = commentStarts = options.RecordsListing ? [] : null);
        // A USE FOR DEBUGGING section the mode makes comment is still a use of the obsolete Debug module (§1985:p.XVII-86 (obsolete list item 18)): no
        // parse or bind sees it, so the one place that knows of it says so.
        // The header's resultant position goes through the map's one conversion: a fixed-form resultant line has lost the sequence
        // and indicator areas, so its raw column is not the physical one.
        if (reading.HiddenSections is [var hiddenSection, ..] && areas.LineMap.Origin(hiddenSection.Line) is not null)
        {
            var hiddenAt = areas.LineMap.Locate(hiddenSection.Line, hiddenSection.Column, sourcePath);
            gates.OnHiddenDebuggingSection(hiddenAt.FileName, hiddenAt.Line + 1, hiddenAt.Column);
        }
        // The COBOL-85 `*>` gate reports after this stage (in <see cref="ImplicitOpFixedPoint.Run"/>), yet its error keeps the binder from running like any prior
        // error, so the word-character screen below must know of it now.
        priorErrors |= gates.HasProgramTextFloatingComment(reading.CommentLines);
        // Only the last lexer's errors describe the text the parse reads: an earlier one lexed a debugging
        // line's carrier this loop has since blanked.
        lexErrors.ReportInto(diagnostics, sourcePath, areas.LineMap);
        // ISO §2023:4.2.14: each embedded precompiler block (EXEC … END-EXEC) becomes the one token that stands for what its
        // precompiler writes, BEFORE every reader of the stream: the screens below skip its text, which is another
        // language, and every prediction of the parse sees the token. A no-op for a source with none.
        var embeddedBlocks = EmbeddedBlockReading.Read(tokens,
            () => ParseCopyOf(tokens.GetTokens(), retypes, edition, cobolWordsMap, sourcePath, areas).Clean);

        // ISO §2023:13.18.40.3 SR7: decided from the characters PICMODE delimited, once per PICTURE clause of every
        // entry kind. Reported through the listener's typed screen entry so it is located
        // exactly like a parse error; the parse itself still runs, so every other diagnostic of the unit is reported too.
        var screens = new CobolErrorListener(diagnostics, sourcePath, areas.LineMap, areas, edition);
        // The token forms a compatibility mode accepts become the standard's before anything reads the stream as COBOL.
        RelaxedTextReading.Rewrite(tokens, edition, screens.Report);
        // ISO §2023:6.3.5 SR1 / §2023:6.4.2, a literal its line ends inside, comes first: it is why whatever else its line
        // and the next draw is drawn, and a parse it breaks never reaches the bind-time literal walk.
        ReportTokenScreens(text, tokens.GetTokens(), edition, screens.Report);

        // The parser needs the map as well as the lexer and the rewriter: its text predicates (LOCALE, ORDER,
        // CLASSIFICATION, ATTRIBUTE, the LC_ categories) recognize §2023:8.9/§2023:8.10 words the lexer deliberately does
        // not tokenize, so only CobolWordsMap.Resolve can reach them.
        // Both axes, not just the year. The parser's <c>Edition</c> is the single source its
        // predicates read, and the reservation gate (<c>userWordHere</c>) asks the permissive axis: the migration
        // mode must keep a §2023:8.9-reserved word usable as a user-defined word so the funnel can warn instead of
        // the parse dying, which is what `--permissive` exists for. So the parser is handed `Permissive`, as every
        // other stage of this pipeline is.
        var parser = NewParser(tokens, edition, cobolWordsMap, areas);

        // The token-level §2023:8.9 gate: the one loop, which the fragment parses share,
        // ReservationGateRewriter.ParseToFixpoint re-parses until no newly declared free gated word remains.
        int parseStart = diagnostics.Diagnostics.Count;   // the parse's own reports start here (the cause below is placed among them)
        var (tree, offenders) = ReservationGateRewriter.ParseToFixpoint(parser, tokens, retypes, diagnostics,
            bag => new CobolErrorListener(bag, sourcePath, areas.LineMap, areas, edition));
        // The units whose mode the rewriter decided on this stream: the binder asks the tree, never the clause.
        tree.DebuggingModeUnits = reading.DebuggingModeUnits;
        tree.TallyWords = new TallyWords(tokens, parser.OwnWords);
        tree.UnusedIndexNamesLikeClauses = parser.OwnWords.UnusedIndexNamesLikeClauses;
        tree.ListingControls = [.. listingControls.OrderBy(static c => c.Line)];

        // ISO §1985:IV.7.3.3 / §1985:IV.7.4: each separator period the reference format shows forgotten before an area-A
        // opening, reported once at the opening, after the foreign run it ends refused by name, and placed among
        // the parse's reports by position.
        // Each end marker and each division header the source forgot is placed the same way.
        if (parser.MissingPeriods > 0 || parser.MissingEndMarkers.Count > 0 || parser.MissingDivisionHeaders.Count > 0)
        {
            var missing = new DiagnosticBag();
            var missingListener = new CobolErrorListener(missing, sourcePath, areas.LineMap, areas, edition);
            foreach (var marker in parser.MissingEndMarkers) missingListener.ParseError(parser, marker.At, marker.Report(edition));
            foreach (var header in parser.MissingDivisionHeaders) missingListener.ParseError(parser, header.At, header.Report(edition));
            foreach (var (at, error) in MissingPeriodStream.Violations(tokens, tree, edition))
                missingListener.ParseError(parser, at, error);
            diagnostics.AddBeforeEffects(missing.Diagnostics, parseStart);
        }

        // ISO §2023:4.2.14: each embedded precompiler block, reported once at its EXEC and placed among the parse's reports by
        // position; a source that holds one did not parse, whatever the parse's own errors.
        if (embeddedBlocks.Any)
        {
            var blockReports = new DiagnosticBag();
            var blockListener = new CobolErrorListener(blockReports, sourcePath, areas.LineMap, areas, edition);
            embeddedBlocks.Report(blockListener.Report, edition);
            diagnostics.AddBeforeEffects(blockReports.Diagnostics, parseStart);
        }

        // ISO §2023:8.7.1: the arithmetic operators' own separator context, decided from the characters beside each operator
        // the PARSE tree found (only the tree says binary, unary or no operator at all) and reported the same way.
        // The two operator clauses that need no tree (§2023:8.7.3, §2023:8.7.4) were asked with the rest above.
        ReportArithmeticOperatorScreen(text, tree, edition, screens.Report);

        // ISO §2023:8.3.2.1 / §2023:8.1.3.2 GR4 / Annex B.3: the characters of every COBOL word the lexer produced. The binder driver
        // screens the words of a tree it binds, but it does not run on a compilation whose frontend reported ANY error
        // (CompilerDriver.Compile): a parse that failed, and equally a parse that succeeded beside a separator, PICTURE or
        // preprocessor error. A word the grammar cannot use is exactly why a parse may have failed (it dies at the next
        // token), so for a compilation the binder will not see, the lexer's whole stream is screened here and the cause is
        // named beside the error. The tree, partial as it may be, only says which tokens are a comment-entry's
        // text rather than words. Placed after every other reader of the stream so the bag holds all of this attempt's errors.
        // A cause reads before its effect: the screen needs the parse that failed, so it reports last, yet the
        // word it names is why the parser died at the next token. It reports into a bag of its own and is placed among the parse's
        // reports by source position, a tie going to the cause (DiagnosticBag.AddBeforeEffects): the one place, for every
        // diagnosis the screen makes.
        if (parser.NumberOfSyntaxErrors != 0 || priorErrors || diagnostics.HasErrors)
        {
            var screened = new DiagnosticBag();
            WordCharacterScreen.RunOnTokens(tokens.GetTokens(), tree, edition,
                new BagSink(screened, (line, column) => areas.LineMap.Locate(line, column, sourcePath)));
            diagnostics.AddBeforeEffects(screened.Diagnostics, parseStart);
        }
        // A syntax error left to the screen above that the screen did not report: a refusal always says why.
        if (parser.UnreportedParseError is { } unreported && !priorErrors && !diagnostics.HasErrors)
            new CobolErrorListener(diagnostics, sourcePath, areas.LineMap, areas, edition)
                .ParseError(parser, unreported.At, unreported.Error);

        // ISO §2023:6.3.1: a token the margin cut in two is read short, and a program that still parses means something else.
        // Asked after the parse so a syntax error's own margin-R note (COBOL5788) has named its line already,
        // and placed among the parse's reports by position like the other causes (DiagnosticBag.AddBeforeEffects).
        diagnostics.AddBeforeEffects(MarginRCutScreen.Warnings(tokens.GetTokens(), tree, areas, diagnostics.Diagnostics, edition), parseStart);

        // Where a debugging line may stand: each edition that has debugging lines names its own paragraph (§1985:VI.7.3,
        // §2002:6.2.7 / §2002:6.3.4; DebuggingLinePlacement), and an edition that removed them gates the line itself.
        if (placement is { } rule)
            DebuggingLineSyntax.ReportMisplaced(rule, reading.MisplacedLines, diagnostics, sourcePath, areas.LineMap);
        // §1985:VI.7.3, the syntax rule of the debugging-line presentation. A COBOL-85 rule: the later editions
        // carry the facility as obsolete or not at all (docs/conformance D-DEBUG).
        // A reading that parses clean goes on to the binder's syntax rules (OtherDebuggingReading).
        List<OtherDebuggingReading> otherReadings = [];
        if (edition.ProgramIsCorrectWithoutDebuggingLines)
        {
            if (parser.NumberOfSyntaxErrors == 0 && !embeddedBlocks.Any
                && DebuggingLineSyntax.ReportBreakingTheProgram(tree, tokens.GetTokens(), sourceDebuggingLines, retypes, edition, cobolWordsMap,
                    sourcePath, areas, diagnostics) is { } asComment)
                otherReadings.Add(asComment);
            if (parser.NumberOfSyntaxErrors == 0 && !embeddedBlocks.Any && reading.HiddenLines.Count > 0
                && DebuggingLineSyntax.ReportBreakingTheProgramAsSource(tree, text, sourceDebuggingLines,
                    reading.HiddenLines.Where(h => reading.MisplacedLines.All(m => m.Line != h.Line)).ToList(), retypes, edition,
                    cobolWordsMap, sourcePath, areas, diagnostics) is { } asSource)
                otherReadings.Add(asSource);
        }

        // The source listing's classes of the text: the final stream, as the parse read it, at the
        // edition in force and with the group's reserved words. Nothing without a listing.
        var textClasses = commentStarts is null ? null
            : SourceTextClassifier.Classify(tokens.GetTokens(), tree, commentStarts, text, edition.Year,
                ReservedWordSet.Compose(cobolWordsMap));
        return (tree, parser.NumberOfSyntaxErrors == 0 && !embeddedBlocks.Any, sourceDebuggingLines, reading.CommentLines, textClasses,
            otherReadings, tokens.GetTokens(), offenders);
    }

    /// <summary>The syntax rules decided from the token stream and its text, before any parse: a literal its line ends inside
    /// (§2023:6.3.5 SR1 / §2023:6.4.2) first, then the PICTURE separator period and the §2023:8.3.5 separator contexts.
    /// One pipeline: the main parse and the as-source reading of a hidden debugging line both
    /// run it, so a refusal that applies to source applies to a debugging line taken as source.</summary>
    internal static void ReportTokenScreens(string text, IList<IToken> tokens, EditionInfo edition, Action<ScreenViolation> report)
    {
        LiteralScreen.ReportUnterminated(tokens, edition, report);
        foreach (var v in PictureSeparatorPeriodRule.Violations(text, tokens, edition)) report(v);
        // Hidden-channel tokens included: a ';' with no space after it reaches the token stream only there.
        foreach (var v in SeparatorRule.Violations(text, tokens, edition)) report(v);
    }

    /// <summary>The §2023:8.7.1 arithmetic operators' own separator context, decided from the characters beside each operator the
    /// PARSE tree found, and the §1985:VI.6.3 condition operators'. The tree-level twin of <see cref="ReportTokenScreens"/>, run by the main parse and by the
    /// as-source reading of a hidden debugging line.</summary>
    internal static void ReportArithmeticOperatorScreen(string text, CobolParserCore.CompilationGroupContext tree, EditionInfo edition,
        Action<ScreenViolation> report)
    {
        foreach (var v in SeparatorRule.ArithmeticOperatorViolations(text, tree, edition)) report(v);
        // §1985:VI.6.3.1.1 / §1985:VI.6.3.2: the relational operators' and the logical connectives' separator context, the same
        // way, at the editions that state it.
        foreach (var v in SeparatorRule.ConditionOperatorViolations(text, tree, edition)) report(v);
    }

    /// <summary>The whole-group parser of <paramref name="tokens"/>: the one place the driver hands it the edition (both axes),
    /// the words map (see the call in <see cref="LexAndParseOnce"/>) and the tokens that begin their fixed-form line in area A
    /// (<see cref="FixedFormAreas.LineOpeningsInAreaA"/>), read off this stream, which every caller has
    /// filled: a reading of another text (a debugging line taken as source) has tokens of its own. The areas are COBOL-85's
    /// (the <c>fixed-form-text-in-area-a-2002</c> row): from COBOL-2002 on no token has one (§2023:6.3.1).</summary>
    private static CobolParserCore NewParser(CommonTokenStream tokens, EditionInfo edition, CobolWordsMap cobolWordsMap,
        FixedFormAreas areas)
    {
        var parser = CobolTokenStream.Parser(tokens, edition, cobolWordsMap);
        // An end marker or a division header the source forgot is carried by the stream, before anything asks where a line or an entry begins.
        MissingProgramMarkers.InsertInto(tokens, cobolWordsMap);
        parser.MissingEndMarkers = MissingEndMarkers.InsertInto(tokens, edition, cobolWordsMap);
        parser.MissingDivisionHeaders = MissingDivisionHeaders.InsertInto(tokens, edition, cobolWordsMap);
        var openings = areas.LineOpeningsInAreaA(tokens.GetTokens(),
            hasAreas: !ConstructRegistry.IsAvailable(edition, Constructs.FixedFormTextInAreaA2002));
        // A separator period forgotten before an area-A opening is carried by the stream, one virtual period each.
        (parser.AreaAOpenings, parser.MissingPeriods) = MissingPeriodStream.InsertInto(tokens, openings, cobolWordsMap);
        return parser;
    }

    /// <summary>Does the token list parse with no syntax error as it stands, and where is its first one? Asked by <see cref="EmbeddedBlockReading.Read"/> of an
    /// EXEC only the grammar can classify, and by <see cref="DebuggingLineSyntax"/> of the other reading of the debugging lines: one whole parse,
    /// the gate's loop included, of a copy of the
    /// stream (the loop retypes the tokens it is handed) into a bag nothing reads.</summary>
    internal static (bool Clean, IToken? Offender, CobolParserCore.CompilationGroupContext Tree) ParseCopyOf(IList<IToken> tokens, TokenRetypes retypes, EditionInfo edition,
        CobolWordsMap cobolWordsMap, string sourcePath, FixedFormAreas areas)
    {
        var copy = new CommonTokenStream(new ListTokenSource(tokens.Select(t => (IToken)new CommonToken(t)).ToList()));
        // Filled up front, as the driver's own stream is: the parser's error recovery reads the tokens ahead of the offender by
        // index (ReadingParses), and a lazily fetched stream has not fetched them.
        copy.Fill();
        var parser = NewParser(copy, edition, cobolWordsMap, areas);
        var parse = ReservationGateRewriter.ParseToFixpoint(parser, copy, retypes, new DiagnosticBag(),
            bag => new CobolErrorListener(bag, sourcePath, areas.LineMap, areas, edition));
        // The last round's first offender: only the last round of the gate's loop describes the stream.
        return (parser.NumberOfSyntaxErrors == 0, parse.Offenders.FirstOrDefault(), parse.Tree);
    }
}
