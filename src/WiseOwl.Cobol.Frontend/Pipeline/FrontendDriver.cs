// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// The WiseOwl COBOL front-end: source text → preprocessed free-form text → ANTLR parse tree.
/// </summary>
/// <remarks>
/// This is the WiseOwl COBOL front-end (assembly <c>WiseOwl.Cobol.Frontend</c>): the source preprocessor
/// (reference-format normalization, conditional compilation, COPY expansion, NIST placeholder substitution) and
/// the ANTLR lexer/parser. The parse tree it returns (<see cref="CobolParserCore.CompilationUnitContext"/>) is a
/// pure syntactic artifact — no semantic analysis, storage layout, or emission is involved. It is consumed,
/// unchanged, by the WiseOwl COBOL pipeline.
/// <para>
/// The pipeline carries the proven preprocessing (incl. the SLL→LL two-stage parse and the <c>ZERO</c>→<c>ZERO_ARITH</c>
/// rewrite) bit-for-bit.
/// </para>
/// </remarks>
public sealed partial class FrontendDriver(FrontendOptions options)
{
    /// <summary>What this compilation asks of every stage.</summary>
    public FrontendOptions Options => options;

    /// <summary>
    /// Preprocess and parse a COBOL source file. Returns the ONE immutable <see cref="FrontendResult"/> of the parse — its tree
    /// (<see langword="null"/> if a fatal syntax error was reported, collected into <paramref name="diagnostics"/>) and every
    /// fact of the pass beside it — from every exit: an arm cannot set half of it.
    /// </summary>
    public FrontendResult Parse(string sourcePath, DiagnosticBag diagnostics)
    {
        // The bytes become characters in SourceTextDecoder (A.1 items 25 and 26): a marked file that is not well-formed in its
        // encoding is COBOL5434 and ends the compilation here, an unmarked non-UTF-8 file is read as ISO/IEC 8859-1 with COBOL5435.
        if (SourceTextFindings.Read(options.Inputs, sourcePath, diagnostics) is not { } raw) return FrontendResult.None;

        // ISO §2023:14.9.28.4 GR14: "An implicit PUSH ALL … is assumed at the end of
        // imperative-statement-1. Immediately preceding the END PERFORM phrase, there is an implicit POP ALL". ALL is
        // EVERY pushable directive (§2023:7.3.22.4 GR2), and each stage of the front end holds its own share of that state
        // BEFORE the parse that can place the two ops: the reference-format normalizer holds the SOURCE FORMAT in force,
        // the conditional-compilation driver the compilation-variable table and the frontend-inline FLAG options. A
        // >>DEFINE or >>SOURCE FORMAT written in a WHEN phrase would therefore outlive END-PERFORM. The stages re-run with
        // the ops the previous parse placed — each keyed in ITS frame: to the driver's state encounters
        // (ConditionalCompilationResult.KeyImplicitOps) and to the physical lines of the file the normalizer reads
        // (ImplicitFormatOps.Place) — until the parse places the same program they were run with. Both keyings keep only
        // brackets that enclose a state change, so an ordinary source converges on the FIRST pass. Convergence: the ops of
        // a pass change only the text AFTER the first directive whose state they change, so each pass settles at least
        // one more directive (an encounter of the driver, a written format directive of the normalizer).
        var groupParse = new GroupParse(options);
        IReadOnlyList<KeyedDirectiveOp> implicitOps = [];
        var formatOps = ImplicitFormatOps.None;
        // The FIRST pass that did not parse, kept so a speculative re-run that does no better reports the user's own
        // syntax errors, not ours (see below).
        (DiagnosticBag Diagnostics, FrontendResult Result)? firstFailure = null;
        for (int pass = 1; ; pass++)
        {
            // Every stage from the normalizer on reports into THIS pass's bag; only the converged pass's diagnostics
            // are the compilation's (a DEFINE's SR2 redefinition, a FLAG warning or a line's reference-format gate
            // depends on the state in effect).
            var preprocessSpan = PhaseTimings.Begin(CompilePhase.Preprocess);
            var (passDiagnostics, referenceFormatGates, processed, directives, encounters, formats, copyNames, trace) =
                RunTextStages(raw, sourcePath, implicitOps, formatOps);
            preprocessSpan.Dispose();
            var passLineMap = new SourceLineMap(processed.Lines);
            var passAreas = new FixedFormAreas(passLineMap, formats);
            int diagnosticsBeforeLexing = passDiagnostics.Diagnostics.Count;
            var lexParseSpan = PhaseTimings.Begin(CompilePhase.LexParse);
            var (tree, parsed, sourceDebuggingLines, commentLines, textClasses) = groupParse.LexAndParse(processed.Text, sourcePath, directives.CobolWordsMap, passDiagnostics, passAreas, referenceFormatGates);
            lexParseSpan.Dispose();
            // What the source listing reads of this pass (DESIGN-listing.md section 4.4): taken from the SAME pass as the line map.
            var listed = new ListedPass(trace, formats, options.RecordsListing ? SourceUnitFacts.Read(tree, recovered: !parsed) : null, processed.Text,
                textClasses);
            // A debugging line the §2023:6.5 walk passed over as a comment between the parts of a literal, and that the unit's
            // WITH DEBUGGING MODE makes source, is a source line there.
            referenceFormatGates.OnSourceDebuggingLines(
                sourceDebuggingLines.Select(t => passLineMap.Origin(t.Line)).OfType<SourceOrigin>());
            // The COBOL-85 `*>` the text stages left in the text, judged now that the debugging comment treatment has said which
            // of it is comment.
            referenceFormatGates.ReportSurvivingFloatingComments(commentLines, diagnosticsBeforeLexing);
            // What this pass says of the source, whichever exit takes it (the tree joins it only at the converged exit).
            var passResult = new FrontendResult(null, passLineMap, directives, passAreas, copyNames, listed);
            bool mayMatter = directives.HasLineScopedEvents() || encounters.Encounters.Any(e => e.ChangesState)
                || formats.Values.Any(f => f.DirectiveLines.Count > 0);
            // The ops are read off the parse tree even when the parse reported errors: the state an op restores is what
            // MISREADS the text after it (a handler's >>SOURCE FORMAT left in force turns the lines that follow END-PERFORM
            // into syntax errors), so the very error that stops the parse is often the symptom of the missing op.
            var ops = !mayMatter ? []
                : ExceptionPerformDirectiveScope.ImplicitOps(tree, parsed ? null : p => LocateEndPerform(p, processed, formats));
            var keyed = encounters.KeyImplicitOps(ops);
            var placed = ImplicitFormatOps.Place(ops, processed.Lines, formats);
            bool settled = keyed.SequenceEqual(implicitOps) && placed.Equals(formatOps);
            if (!parsed)
            {
                // A pass that did not parse is final — its syntax errors are the compilation's answer — UNLESS the tree it
                // recovered places GR14 brackets the pass did not run with: those restore state the unparsable text
                // depends on, so the pass is re-run speculatively with them. Each re-run settles at least one more
                // bracket (the text before a bracket's first state-changing directive reads the same under every
                // program), so the speculation is bounded by the directives the text holds; if it ever parses and
                // settles, that run is the answer, and if it never does, the FIRST failure's diagnostics are reported
                // (the source's own errors, not the guess's).
                if (!settled && pass <= SpeculationBound(encounters, formats))
                {
                    firstFailure ??= (passDiagnostics, passResult);
                    implicitOps = keyed;
                    formatOps = placed;
                    continue;
                }
                var (finalDiagnostics, final) = firstFailure ?? (passDiagnostics, passResult);
                foreach (var d in finalDiagnostics.Diagnostics) diagnostics.Add(d);
                diagnostics.AddCompileOutput(finalDiagnostics.CompileOutput);   // a DISPLAY directive's lines belong to the pass whose result this is
                return final with { Directives = final.Directives.WithStackOps([]) };
            }
            if (settled)
            {
                foreach (var d in passDiagnostics.Diagnostics) diagnostics.Add(d);
                diagnostics.AddCompileOutput(passDiagnostics.CompileOutput);
                return passResult with { Tree = tree, Directives = directives.WithStackOps(ops) };
            }
            if (pass > SpeculationBound(encounters, formats))
                throw new InvalidOperationException(
                    "the §2023:14.9.28.4 GR14 implicit-op fixed point did not converge (kb/Work PB1066) — each pass must "
                    + "settle at least one more directive");
            implicitOps = keyed;
            formatOps = placed;
        }
    }

    /// <summary>The text stages — the normalizer, then <see cref="Preprocess"/> — run to a FIXED POINT of the comment-entry
    /// decision (docs/CONFORMANCE.md D-CE2). A COBOL-85 comment-entry candidate the logical conversion
    /// cannot place is carried through conditional compilation, COPY and REPLACE as an inert slot and decided after them; one
    /// that proves to be PROGRAM TEXT was hidden from stages that must read it, so the stages run again with the candidate
    /// read as the program text it is (<see cref="CommentEntryPins"/>). A run pins ONE candidate, the earliest of the text that
    /// is program text: reading it changes only the text after it, so it and every candidate before it are settled, and the
    /// candidates after it are decided again by the run that reads it. A run that names none ends the iteration, which is every
    /// run of a program without a candidate; each other run settles one more candidate of a text that only grows past it, so
    /// it ends. Each run reports into a bag and a reference-format diagnostics of its own, as each §2023:14.9.28.4 GR14 pass does:
    /// only the last run's are the pass's.</summary>
    private (DiagnosticBag Diagnostics, ReferenceFormatDiagnostics Gates, MappedText Text, DirectiveResults Directives,
        ConditionalCompilationResult Encounters, IReadOnlyDictionary<string, ReferenceFormatMap> Formats,
        IReadOnlyList<CopyNameUse> CopyNames, TextStageTrace Trace) RunTextStages(
        string raw, string sourcePath, IReadOnlyList<KeyedDirectiveOp> implicitOps, ImplicitFormatOps formatOps)
    {
        var pins = CommentEntryPins.None;
        while (true)
        {
            var passDiagnostics = new DiagnosticBag();
            // The run's trace for the source listing, beside its bag (DESIGN-listing.md section 4.4); none without a listing.
            var trace = options.RecordsListing ? new TextStageTrace() : TextStageTrace.None;
            // ONE reference-format diagnostics per run: the main source and every copybook report through it, so a
            // once-per-compilation gate (the obsolete column-7 hyphen) fires once however many files use it.
            var referenceFormatGates = new ReferenceFormatDiagnostics(options.DialectLevel, options.Permissive, passDiagnostics);
            var (normalized, referenceFormats) = Normalize(raw, sourcePath, referenceFormatGates, formatOps, pins);
            var (processed, directives, encounters, formats, programText, copyNames) =
                Preprocess(normalized, referenceFormats, sourcePath, passDiagnostics, referenceFormatGates, implicitOps, formatOps, pins, trace);
            if (programText is not { } pin) return (passDiagnostics, referenceFormatGates, processed, directives, encounters, formats, copyNames, trace);
            pins = pins.With(pin);
        }
    }

    /// <summary>How many passes the §2023:14.9.28.4 GR14 fixed point may take: each settles at least one more directive — an
    /// encounter of the conditional-compilation driver or a written format directive of the normalizer — plus the final
    /// confirming pass and one for the unrestored first run.</summary>
    private static int SpeculationBound(ConditionalCompilationResult encounters,
        IReadOnlyDictionary<string, ReferenceFormatMap> formats) =>
        encounters.Encounters.Count + formats.Values.Sum(f => f.DirectiveLines.Count) + 2;

    /// <summary>The word that closes an inline PERFORM, as a whole word of a physical line (a hyphen is a word
    /// character — <c>END-PERFORM-X</c> is another word).</summary>
    [System.Text.RegularExpressions.GeneratedRegex(@"(?<![\w-])END-PERFORM(?![\w-])",
        System.Text.RegularExpressions.RegexOptions.IgnoreCase | System.Text.RegularExpressions.RegexOptions.CultureInvariant)]
    private static partial System.Text.RegularExpressions.Regex EndPerformWord();

    /// <summary>The RESULTANT line of the END-PERFORM phrase that closes an exception-checking PERFORM the parse could not
    /// read it of — 0 when it cannot be found. The phrase is unreadable exactly when the reference format
    /// §2023:14.9.28.4 GR14's implicit POP ALL would restore is still the wrong one for it (the handler's &gt;&gt;SOURCE
    /// FORMAT left in force reads a free-form <c>END-PERFORM</c> as a sequence area), so only the PHYSICAL text can still
    /// say where it is: the first line after the one that ends imperative-statement-1 that holds the word outside a
    /// comment line (a fixed-form <c>*</c> or <c>/</c> indicator, or a floating <c>*&gt;</c>), and is not the END-PERFORM
    /// line of a PERFORM nested in this one that DID parse (those close the inner constructs). The statement that ends
    /// the handler cannot be the anchor: the misread phrase's remains are often consumed into it as operands. It is a
    /// GUESS, and the caller's fixed point verifies it: a program the guess does not make parse keeps the diagnostics of
    /// the run without it.</summary>
    private static int LocateEndPerform(CobolParserCore.PerformStatementContext p, MappedText processed,
        IReadOnlyDictionary<string, ReferenceFormatMap> formats)
    {
        var origins = processed.Lines;
        SourceOrigin OriginOf(int resultantLine) => origins[Math.Clamp(resultantLine, 1, origins.Length) - 1].Origin;
        var at = OriginOf(p.statementBlock().Stop.Line);
        // The physical text is the line-entry stage's product, kept by the file's reference-format map — this stage never
        // splits a file itself (PhysicalLinesDriftTests).
        if (!formats.TryGetValue(at.File, out var map)) return 0;
        var physical = map.PhysicalText;
        var nested = new HashSet<int>();   // physical lines of this file closed by a nested PERFORM that parsed
        foreach (var inner in Antlr4.Runtime.Tree.Trees.FindAllRuleNodes(p, CobolParserCore.RULE_performStatement))
            if (inner != p && ((CobolParserCore.PerformStatementContext)inner).END_PERFORM() is { } innerEnd
                && OriginOf(innerEnd.Symbol.Line) is var o && o.File == at.File)
                nested.Add(o.Line);
        for (int n = at.Line + 1; n <= physical.Count; n++)
        {
            string line = physical[n - 1];
            if (nested.Contains(n) || line.TrimSpacesStart().StartsWith("*>", StringComparison.Ordinal)
                || new FixedFormLine(line).Indicator.Value is '*' or '/' || !EndPerformWord().IsMatch(line))
                continue;
            for (int r = 0; r < origins.Length; r++)
                if (origins[r].Origin is var o && o.File == at.File && o.Line >= n) return r + 1;
            return 0;
        }
        return 0;
    }

    /// <summary>
    /// Phase 0 — source preprocessing: line entry and free-form normalization (NIST archive-marker stripping under --nist) → conditional
    /// compilation (<c>&gt;&gt;DEFINE/IF/…</c>) → COPY expansion → NIST placeholder substitution. Each stage is a
    /// no-op on source that does not use it, so an ordinary program passes through essentially unchanged.
    /// </summary>
    /// <returns>The logical free-form text and the reference format each physical line was read in — which the COPY
    /// statements of the text need (§2023:7.3.24.3 GR3).</returns>
    private (MappedText Text, ReferenceFormatMap Formats) Normalize(string raw, string sourcePath,
        ReferenceFormatDiagnostics referenceFormatGates, ImplicitFormatOps implicitOps, CommentEntryPins pins)
    {
        // The normalizer's line-entry stage (PhysicalLines) reads the raw text: terminators, tabs and —
        // under --nist only — the line-count-preserving archive-marker strip all happen there.
        // The edition-aware overload carries the fixed-form continuation gates (VCR rows 2/94, W3): only the
        // column-aware pass can see the col-7 indicator, so the per-edition obligations emit HERE. Mapped: a fixed-form continuation JOINS physical lines, and the map records which line each output came from.
        var text = LogicalLineConverter.NormalizeToFreeFormMapped(raw, referenceFormatGates, sourcePath,
            options.InitialFormat.InitialFixed(), out var formats, ccvsIndicators: options.NistTestName is not null,
            implicitOps: implicitOps.For(sourcePath),   // §2023:14.9.28.4 GR14's implicit PUSH/POP ALL written in the source
            pins: pins,   // the comment-entry candidates a previous run proved to be program text
            recordsDiscarded: options.RecordsListing,   // the comments and comment-entries it discards, for the listing
            inclusion: CommentEntryPins.SourceText);   // … in the source text, the run's first text
        return (text, formats);
    }

    /// <summary>The text manipulation and directive stages after normalization — repeatable, because the
    /// §2023:14.9.28.4 GR14 implicit-op program (<paramref name="implicitOps"/>) comes from a parse of their own output
    /// (<see cref="Parse"/>). Returns the resultant text, the directive results (WITHOUT the implicit ops, which the
    /// caller replays once the program has converged), and the driver's state encounters.</summary>
    private (MappedText Text, DirectiveResults Directives, ConditionalCompilationResult Encounters,
        IReadOnlyDictionary<string, ReferenceFormatMap> Formats, CommentEntryPin? ProgramText,
        IReadOnlyList<CopyNameUse> CopyNames) Preprocess(
        MappedText normalized, ReferenceFormatMap referenceFormats, string sourcePath, DiagnosticBag diagnostics,
        ReferenceFormatDiagnostics referenceFormatGates, IReadOnlyList<KeyedDirectiveOp> implicitOps, ImplicitFormatOps formatOps,
        CommentEntryPins pins, TextStageTrace trace)
    {
        // The MERGED text-manipulation driver (ISO §2023:7.2.1) — conditional compilation INTERLEAVED with COPY, so a
        // >>DEFINE/>>IF/>>EVALUATE INSIDE a copybook is processed (the CC-before-COPY split could not see them), while
        // a main-source >>IF still gates a COPY (omitted-branch COPY is never expanded) and REPLACE (Step 3) runs over
        // the expanded group. leave* keep the post-85 directive families flowing to their dedicated stages below.
        // COPY runs BEFORE NIST substitution so placeholders inside copied library text are substituted.
        var copy = new CopyProcessor(options.CopySearchPaths, diagnostics,
            dialectLevel: options.DialectLevel, permissive: options.Permissive, inputs: options.Inputs, ccvsIndicators: options.NistTestName is not null,
            implicitFormatOps: formatOps,   // library text's share of GR14's implicit PUSH/POP ALL
            referenceFormatGates: referenceFormatGates,   // library text reports through the compilation's reference-format gates
            commentEntryPins: pins,   // library text reads the candidates a previous run proved to be program text as such
            trace: trace);   // the source listing's record of each COPY statement (DESIGN-listing.md section 4.4)
        copy.RegisterReferenceFormat(sourcePath, referenceFormats);
        var manipulated = ConditionalCompilationProcessor.Manipulate(normalized, copy, LeftDirectives,
            diagnostics, sourcePath, options.DialectLevel, options.Permissive, options.Inputs, implicitOps);
        // The --nist CCVS placeholder substitution is the first text stage after COPY (so placeholders in library text are
        // substituted). A placeholder and its substitute differ in length, so it is a MAPPED stage like every other that
        // changes columns: the line map below is built from ITS output.
        var mapped = options.NistTestName is { } nist ? NistPreprocessor.Process(manipulated.Text, nist) : manipulated.Text;

        // From here on the text is in its FINAL line frame: the directive stages below read it through ONE directive-line
        // pass (DirectiveLines), which parses each line once and only BLANKS a line a stage consumes, so
        // `mapped.Lines` stays the origin of each resultant line and the directive stages' event lines are the parser's
        // token lines (hazard H3) by construction; the MappedText built at the end re-asserts the count.
        var directiveLines = DirectiveLines.Read(mapped.Text);
        var lineMap = new SourceLineMap(mapped.Lines);   // the directive stages' diagnostics name SOURCE lines through it

        // The POSITION-RULED directive sites (ISO §2023:7.3.20.3 SR4 / §2023:7.3.22.3 SR4 / §2023:7.3.25.3 SR5) — recorded
        // BEFORE the TURN stage blanks its lines, so all three words are still in the text and ONE scan answers
        // "where was a TURN / PUSH / POP written" for the binder's single lexical-containment predicate (owner
        // decision D20). It also consumes the >>PUSH / >>POP lines, which the conditional-
        // compilation driver now leaves for it (LeftDirectives) because that driver runs before COPY has settled
        // the line frame and cannot name the resultant line a directive ended on — recording each as a
        // DirectiveStackOp every stage below replays over the state it holds, and warning (COBOL2297) for an
        // unsuccessful named POP (§2023:7.3.20 / §2023:7.3.22). Line-count preserving.
        var (directiveSites, stackOps) = DirectiveSiteProcessor.Process(directiveLines, diagnostics, sourcePath, lineMap);

        // The compilation-variable TIMELINE (ISO §2023:7.3.11.4 GR1): the DEFINE events the driver recorded,
        // already in this resultant frame, with the PUSH/POP program of the same text replayed over them (§2023:7.3.20.4
        // GR1/GR3, §2023:7.3.22.4 GR3 — a POP restores the whole table). The uses GR1 permits OUTSIDE conditional
        // compilation read it at their own line: a later directive's literal slot (>>COBOL-WORDS, below) and a
        // constant entry's FROM phrase (the binder, through DirectiveResults).
        var compilationVariableLog = new DirectiveEventLog<CompilationVariableEvent>();
        foreach (var ev in manipulated.CompilationVariables) compilationVariableLog.Add(Constructs.DefineDirective2002, ev.Line, ev);
        var compilationVariables = compilationVariableLog.ToTimeline(stackOps);

        // >>TURN directive collection runs LAST — after COPY (so copybook TURNs are seen) and after the
        // line-count-neutral NIST substitution — on the FINAL text, so each TurnEvent.Line is directly
        // comparable to the parser tokens' Start.Line (the TurnState anchor, deep-dive D10 / hazard H3).
        var turnEvents = TurnDirectiveProcessor.Process(directiveLines, options.DialectLevel, diagnostics, sourcePath, lineMap, stackOps);

        // >>PROPAGATE (ISO §2023:7.3.21): collect the ON/OFF toggles the binder folds per source element (§2023:7.3.21.4
        // GR1/GR3 — automatic propagation for the functions, methods and programs that follow).
        var propagateEvents = PropagateDirectiveProcessor.Process(directiveLines, stackOps);

        // >>REF-MOD-ZERO-LENGTH (ISO §2023:7.3.23): recognize + edition-gate + collect the per-line zero-length toggle
        // events on the FINAL text (each event line is directly comparable to a ref-mod token's Start.Line — the
        // >>TURN anchoring discipline).
        var refModZeroLengthEvents = RefModZeroLengthDirectiveProcessor.Process(directiveLines, stackOps);

        // >>FLAG-02 / >>FLAG-14 / >>FLAG-85 / >>FLAG-NATIVE-ARITHMETIC (ISO §2023:7.3.14 / §2023:7.3.15; §2002:7.2.11 / §2002:7.2.12): collect the per-option ON/OFF toggle events on the FINAL
        // text (each event line is directly comparable to a flagged construct's token Start.Line — the >>TURN
        // anchoring discipline).
        var flagEvents = FlagDirectiveProcessor.Process(directiveLines, diagnostics, sourcePath, lineMap, stackOps);

        // >>COBOL-WORDS (ISO §2023:7.3.10): parse the per-group reserved/context/intrinsic word-table modification into
        // the CobolWordsMap (the lexer retype + composed ReservedWordSet consume it), edition-gate the
        // directive word, and enforce SR1/SR2/SR5.
        var (cobolWordsMap, firstUnitLine) = CobolWordsDirectiveProcessor.Process(directiveLines, diagnostics, sourcePath, lineMap,
            stackOps, compilationVariables);
        // §2023:7.3.10.3 SR1's placement rule, judged against the boundary that stage reads with the group's own synonyms
        // — for the COBOL-WORDS directive itself and for a PUSH / POP naming it.
        DirectiveSiteProcessor.JudgeFirstUnitPlacement(directiveSites, firstUnitLine, diagnostics, sourcePath, lineMap);

        // ⛔ THE COMMENT-ENTRY DECISION (docs/CONFORMANCE.md D-CE2): a COBOL-85 comment-entry paragraph the
        // logical conversion could not place — the division depends on a conditional group whose branches disagree or on a
        // >>COBOL-WORDS respelling — was carried through every stage above as an inert slot, and is decided HERE, on the text
        // those stages have finished with, reading its division words through the group's word map. After conditional
        // compilation, COPY, REPLACE and the COBOL-WORDS stage, and before anything lexes the text:
        // CommentEntryResolutionOrderDriftTests keeps the order. Line-count preserving (the MappedText asserts it).
        var resolved = CommentEntryResolver.Resolve(new MappedText(directiveLines.Text, mapped.Lines), cobolWordsMap, EditionInfo.Of(options.DialectLevel, options.Permissive), referenceFormatGates);
        var lineOrigins = resolved.Text.Lines;
        // ⛔ COBOL-85 HAS NO FLOATING COMMENT INDICATOR: its fixed-form conversion left `*>` in the text as an
        // ordinary text-word for COPY and REPLACE to read, so what survives to here is the 2002 introduction. It is NOTED here and
        // refused once, in Parse, after the debugging comment treatment: a debugging section's and a debugging line's text is
        // compiled as comment lines without WITH DEBUGGING MODE, and a comment line holds any character.
        SurvivingFloatingComments.Note(resolved.Text, referenceFormatGates);

        // >>LEAP-SECOND (ISO §2023:7.3.17): the ON/OFF toggles the binder folds at each compilation unit's first line — the
        // §2023:15.3 date/time consumers' fact (it is per UNIT, §2023:7.3.4 GR5: a directive between two sibling units governs the units that follow). The comment-entry
        // decision rewrote the carried lines, so its text is read anew (DirectiveLines).
        var finalLines = DirectiveLines.Read(resolved.Text.Text);
        var leapSecondEvents = LeapSecondDirectiveProcessor.Process(finalLines, stackOps);

        return (new MappedText(finalLines.Text, lineOrigins),   // the constructor re-asserts the line-count invariant
            new DirectiveResults(turnEvents, refModZeroLengthEvents, flagEvents, propagateEvents, cobolWordsMap, leapSecondEvents,
                compilationVariables, directiveSites),
            manipulated, copy.ReferenceFormats, resolved.ProgramText, copy.CopyNames);
    }

    /// <summary>The ISO §2023:7.3 directive keywords the merged text-manipulation driver LEAVES in the text for the
    /// dedicated stages above — ONE list, in the order those stages run (PUSH / POP / TURN for the site scan,
    /// then TURN, PROPAGATE, REF-MOD-ZERO-LENGTH, FLAG-02 / FLAG-14 / FLAG-85 / FLAG-NATIVE-ARITHMETIC, COBOL-WORDS, LEAP-SECOND). A new directive
    /// with behavior is one entry here plus its stage.
    /// <para>PUSH and POP are here for their POSITION and their OPS: §2023:7.3.22.3 SR4 and §2023:7.3.20.3 SR4 are rules
    /// about WHERE they are written, and only the final line frame can say, and
    /// <see cref="Preprocessor.DirectiveSiteProcessor"/> records each as a <see cref="DirectiveStackOp"/> that the
    /// later state-holding stages replay through the ONE <see cref="DirectiveStateStack"/> (§2023:7.3.20 / §2023:7.3.22). The driver applies them too, in encounter order, to the state IT holds (DEFINE and the
    /// running FLAG options) before leaving the line.</para>
    /// This set answers WHICH STAGE OWNS THE LINE and nothing else: every word in it is also a
    /// <c>CompilerDirectiveCatalog</c> row, and the EDITION question was already answered by the driver before the
    /// line reached these stages, which is why none of them takes a dialect any more.
    /// <c>CompilerDirectiveCatalogDriftTests</c> asserts the subset relation.</summary>
    public static readonly IReadOnlySet<string> LeftDirectives = new HashSet<string>(CobolKeywords.Comparer)
    {
        "TURN", "PUSH", "POP", "PROPAGATE", "REF-MOD-ZERO-LENGTH", "FLAG-02", "FLAG-14", "FLAG-85", "FLAG-NATIVE-ARITHMETIC",
        "COBOL-WORDS", "LEAP-SECOND",
    };
}
