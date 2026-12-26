// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE TEXT STAGES OF THE FRONT END: the source's raw characters to the preprocessed free-form text and every directive fact the
/// parse and the binder read of it — line entry and reference-format normalization, the merged conditional-compilation and COPY driver,
/// the NIST placeholder substitution, each directive's dedicated stage and the comment-entry decision — run to the fixed point of the
/// comment-entry decision (<see cref="Run"/>). One mechanism per job: the parse of the text is <see cref="GroupParse"/>, the
/// §2023:14.9.28.4 GR14 loop that re-runs these stages is <see cref="ImplicitOpFixedPoint"/>.
/// </summary>
public sealed class TextStages(FrontendOptions options)
{
    /// <summary>The text stages — the normalizer, then <see cref="Preprocess"/> — run to a FIXED POINT of the comment-entry
    /// decision (docs/CONFORMANCE.md D-CE2). A COBOL-85 comment-entry candidate the logical conversion
    /// cannot place is carried through conditional compilation, COPY and REPLACE as an inert slot and decided after them; one
    /// that proves to be PROGRAM TEXT was hidden from stages that must read it, so the stages run again with the candidate
    /// read as the program text it is (<see cref="CommentEntryPins"/>). A run pins ONE candidate, the earliest of the text that
    /// is program text: reading it changes only the text after it, so it and every candidate before it are settled, and the
    /// candidates after it are decided again by the run that reads it. A run that names none ends the iteration, which is every
    /// run of a program without a candidate; each other run settles one more candidate of a text that only grows past it, so
    /// it ends. The reference formats saved across COPY statements settle the same way and first, because a candidate is decided on
    /// text read in the right format: a run whose COPY statements saved or restored other formats than it was run with
    /// (<see cref="SavedFormatFlow"/>) is run again with what it found. Each run reports into a bag and a reference-format
    /// diagnostics of its own, as each §2023:14.9.28.4 GR14 pass does: only the last run's are the pass's.</summary>
    internal (DiagnosticBag Diagnostics, ReferenceFormatDiagnostics Gates, MappedText Text, DirectiveResults Directives,
        ConditionalCompilationResult Encounters, IReadOnlyDictionary<string, ReferenceFormatMap> Formats,
        IReadOnlyList<CopyNameUse> CopyNames, TextStageTrace Trace) Run(
        string raw, string sourcePath, IReadOnlyList<KeyedDirectiveOp> implicitOps, ImplicitFormatOps formatOps)
    {
        var pins = CommentEntryPins.None;
        var savedFormats = SavedFormatFlow.None;
        for (int run = 1; ; run++)
        {
            var passDiagnostics = new DiagnosticBag();
            // The run's trace for the source listing, beside its bag (DESIGN-listing.md section 4.4); none without a listing.
            var trace = options.RecordsListing ? new TextStageTrace() : TextStageTrace.None;
            // ONE reference-format diagnostics per run: the main source and every copybook report through it, so a
            // once-per-compilation gate (the obsolete column-7 hyphen) fires once however many files use it.
            var referenceFormatGates = new ReferenceFormatDiagnostics(options.DialectLevel, options.Permissive, passDiagnostics);
            var (normalized, referenceFormats) = Normalize(raw, sourcePath, referenceFormatGates, formatOps, pins, savedFormats);
            var (processed, directives, encounters, formats, programText, copyNames, foundFormats) =
                Preprocess(normalized, referenceFormats, sourcePath, passDiagnostics, referenceFormatGates, implicitOps, formatOps, pins, savedFormats, trace);
            if (!foundFormats.Equals(savedFormats))
            {
                // Each run settles the start or the end of one more inclusion.
                if (run > 2 * foundFormats.Inclusions + 2)
                    throw new InvalidOperationException("the reference formats saved across COPY statements did not settle");
                savedFormats = foundFormats;
                continue;
            }
            if (programText is not { } pin) return (passDiagnostics, referenceFormatGates, processed, directives, encounters, formats, copyNames, trace);
            pins = pins.With(pin);
            run = 0;   // the text after the pinned candidate is new
        }
    }

    /// <summary>
    /// Phase 0 — source preprocessing: line entry and free-form normalization (NIST archive-marker stripping under --nist) → conditional
    /// compilation (<c>&gt;&gt;DEFINE/IF/…</c>) → COPY expansion → NIST placeholder substitution. Each stage is a
    /// no-op on source that does not use it, so an ordinary program passes through essentially unchanged.
    /// </summary>
    /// <returns>The logical free-form text and the reference format each physical line was read in — which the COPY
    /// statements of the text need (§2023:7.3.24.3 GR3).</returns>
    private (MappedText Text, ReferenceFormatMap Formats) Normalize(string raw, string sourcePath,
        ReferenceFormatDiagnostics referenceFormatGates, ImplicitFormatOps implicitOps, CommentEntryPins pins, SavedFormatFlow savedFormats)
    {
        // The normalizer's line-entry stage (PhysicalLines) reads the raw text: terminators, tabs and —
        // under --nist only — the line-count-preserving archive-marker strip all happen there.
        // The edition-aware overload carries the fixed-form continuation gates (VCR rows 2/94, W3): only the
        // column-aware pass can see the col-7 indicator, so the per-edition obligations emit HERE. Mapped: a fixed-form continuation JOINS physical lines, and the map records which line each output came from.
        var text = LogicalLineConverter.NormalizeToFreeFormMapped(raw, referenceFormatGates, sourcePath,
            options.InitialFormat.InitialFixed(), out var formats, ccvsIndicators: options.NistTestName is not null,
            savedFormats: savedFormats,   // the reference formats its COPY statements saved and restored, as the previous run found them
            implicitOps: implicitOps.In(CommentEntryPins.SourceText),   // §2023:14.9.28.4 GR14's implicit PUSH/POP ALL written in the source
            pins: pins,   // the comment-entry candidates a previous run proved to be program text
            recordsDiscarded: options.RecordsListing,   // the comments and comment-entries it discards, for the listing
            inclusion: CommentEntryPins.SourceText);   // … in the source text, the run's first text
        return (text, formats);
    }

    /// <summary>The text manipulation and directive stages after normalization — repeatable, because the
    /// §2023:14.9.28.4 GR14 implicit-op program (<paramref name="implicitOps"/>) comes from a parse of their own output
    /// (<see cref="ImplicitOpFixedPoint.Run"/>). Returns the resultant text, the directive results (WITHOUT the implicit ops, which the
    /// caller replays once the program has converged), and the driver's state encounters.</summary>
    private (MappedText Text, DirectiveResults Directives, ConditionalCompilationResult Encounters,
        IReadOnlyDictionary<string, ReferenceFormatMap> Formats, CommentEntryPin? ProgramText,
        IReadOnlyList<CopyNameUse> CopyNames, SavedFormatFlow FoundFormats) Preprocess(
        MappedText normalized, ReferenceFormatMap referenceFormats, string sourcePath, DiagnosticBag diagnostics,
        ReferenceFormatDiagnostics referenceFormatGates, IReadOnlyList<KeyedDirectiveOp> implicitOps, ImplicitFormatOps formatOps,
        CommentEntryPins pins, SavedFormatFlow savedFormats, TextStageTrace trace)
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
            savedFormats: savedFormats,
            commentEntryPins: pins,   // library text reads the candidates a previous run proved to be program text as such
            trace: trace);   // the source listing's record of each COPY statement (DESIGN-listing.md section 4.4)
        copy.RegisterReferenceFormat(sourcePath, referenceFormats);
        var manipulated = TextManipulationDriver.Manipulate(normalized, copy, LeftDirectives,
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
        var (directiveSites, stackOps) = DirectiveSiteProcessor.Process(directiveLines, EditionInfo.Of(options.DialectLevel), diagnostics, sourcePath, lineMap);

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
        var flagEvents = FlagDirectiveProcessor.Process(directiveLines, EditionInfo.Of(options.DialectLevel), diagnostics, sourcePath, lineMap, stackOps);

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
        // compilation, COPY, REPLACE and the COBOL-WORDS stage, and before anything lexes the text.
        // Line-count preserving (the MappedText asserts it).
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
            new DirectiveResults
            {
                TurnEvents = turnEvents,
                RefModZeroLengthEvents = refModZeroLengthEvents,
                FlagEvents = flagEvents,
                PropagateEvents = propagateEvents,
                CobolWordsMap = cobolWordsMap,
                LeapSecondEvents = leapSecondEvents,
                CompilationVariables = compilationVariables,
                DirectiveSites = directiveSites,
            },
            manipulated, copy.ReferenceFormats, resolved.ProgramText, copy.CopyNames, copy.FoundSavedFormats);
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
