// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE §2023:14.9.28.4 GR14 IMPLICIT-OP FIXED POINT: the text stages (<see cref="TextStages"/>) and the parse
/// (<see cref="GroupParse"/>) re-run, each pass with the implicit PUSH ALL / POP ALL the previous pass placed, until a pass places the
/// program it was run with. <see cref="FrontendDriver"/> composes it.
/// <para><b>The ops.</b> "An implicit PUSH ALL … is assumed at the end of imperative-statement-1. Immediately preceding the END PERFORM
/// phrase, there is an implicit POP ALL" (§2023:14.9.28.4 GR14). ALL is every pushable directive (§2023:7.3.22.4 GR2), and each stage of
/// the front end holds its own share of that state before the parse that can place the two ops: the reference-format normalizer holds
/// the SOURCE FORMAT in force, the conditional-compilation driver the compilation-variable table and the frontend-inline FLAG
/// options. A &gt;&gt;DEFINE or &gt;&gt;SOURCE FORMAT written in a WHEN phrase would therefore outlive END-PERFORM. Each op is keyed in
/// the frame of the stage that applies it: the driver's state encounters (<see cref="ConditionalCompilationResult.KeyImplicitOps"/>)
/// and the physical lines the normalizer reads (<see cref="ImplicitFormatOps.Place"/>). Both keyings keep only brackets that enclose a
/// state change, so an ordinary source is read once.</para>
/// <para><b>Which line is an END-PERFORM phrase</b> is circular where a handler changes the reference format: the phrase restores the format
/// its own line is read in. One rule decides it for every line, and no line is judged by its look: a line is what the format in force
/// makes of it as long as the text goes on rightly; where the text goes wrong, the last line before that place which closes a PERFORM
/// when it is read in the format that PERFORM saved is taken as its phrase, and the text is read again from there; where that goes
/// wrong too, the line before it is tried, and so on back to the start of the sentence
/// (<see cref="EndPerformLocator"/> reads each pass so). When none of them helps, the failure is the source's own: it stays, and the
/// text after it is read by the same rule.</para>
/// </summary>
internal sealed class ImplicitOpFixedPoint(FrontendOptions options, TextStages textStages, GroupParse groupParse)
{
    /// <summary>How many phrases may be tried since the last sentence that is whole before a failure is taken as the source's own: what
    /// bounds the cost of a source with an error. A legal text of dense random handlers takes a few.</summary>
    private const int MaxTrials = 200;

    private readonly EditionInfo _edition = EditionInfo.Of(options.DialectLevel, options.Permissive);

    /// <summary>How often the last <see cref="Run"/> ran the stages and the parse, and how many lines the locator read again: what a
    /// source with an exception-checking PERFORM costs beyond one reading.</summary>
    internal int Passes { get; private set; }

    /// <inheritdoc cref="Passes"/>
    internal int LinesReadAgain { get; private set; }

    /// <summary>The implicit ops a pass runs with, in the frames of the two stages that apply them.</summary>
    private sealed record PlacedOps(IReadOnlyList<KeyedDirectiveOp> Keyed, ImplicitFormatOps Format)
    {
        public static readonly PlacedOps None = new([], ImplicitFormatOps.None);

        public bool Equals(PlacedOps? other) => other is not null && Format.Equals(other.Format) && Keyed.SequenceEqual(other.Keyed);

        public override int GetHashCode() => HashCode.Combine(Keyed.Count, Format);
    }

    /// <summary>One run of the stages and the parse.</summary>
    /// <param name="Result">What the pass says of the source, whichever exit takes it (the tree joins it only at the converged exit).</param>
    private sealed record Pass(PlacedOps RanWith, DiagnosticBag Diagnostics, FrontendResult Result, MappedText Text,
        ConditionalCompilationResult Texts, Parsing.CobolParserCore.CompilationUnitContext Tree, bool Parsed,
        IList<Antlr4.Runtime.IToken> Tokens, IReadOnlyList<OtherDebuggingReading> OtherDebuggingReadings)
    {
        public PlacedOps Place(IReadOnlyList<DirectiveStackOp> ops) =>
            new(Texts.KeyImplicitOps(ops), ImplicitFormatOps.Place(ops, Text.Lines, Texts.InclusionFormats, Texts.InclusionAt));
    }

    /// <summary>The text read with some lines taken as phrases, to the first place it goes wrong.</summary>
    /// <param name="Pass">The pass that runs with the ops it places in the text before that place; when none does, the first
    /// pass that did not parse.</param>
    /// <param name="Settled">Whether there is such a pass, and it reads a phrase at each of <paramref name="Phrases"/>.</param>
    /// <param name="Phrases">The lines taken as phrases.</param>
    /// <param name="LastPhraseAt">The resultant line of the last of them, or 0. Phrases are added in the order of the text: two
    /// readings are the same up to the first line that only one of them takes as a phrase, so every set of phrases is reached so, once.</param>
    private sealed record TextReading(Pass Pass, EndPerformLocator.Reading Found, IReadOnlyList<DirectiveStackOp> Ops, bool Settled,
        IReadOnlyList<EndPerformLocator.PhrasePlace> Phrases, int LastPhraseAt)
    {
        private readonly HashSet<(EndPerformLocator.PhrasePlace, int)> _tried = [];

        public int? FailedAt => Found.FailedAt;

        /// <summary>The last line between the last phrase and the failure that may be a phrase and was not tried yet; null when there is none.</summary>
        public EndPerformLocator.Phrase? NextToTry()
        {
            for (int i = Found.MayBePhrases.Count - 1; i >= 0 && Found.MayBePhrases[i].At > LastPhraseAt; i--)
                if (_tried.Add((Found.MayBePhrases[i].Place, Found.MayBePhrases[i].SavedAt))) return Found.MayBePhrases[i];
            return null;
        }

        /// <summary>This reading, gone on with after its failure.</summary>
        public TextReading GoneOnAs(TextReading further)
        {
            if (ReferenceEquals(Pass, further.Pass)) further._tried.UnionWith(_tried);
            return further;
        }
    }

    /// <summary>Run the stages over <paramref name="raw"/> to the fixed point; the diagnostics of the pass that is the compilation's answer
    /// go to <paramref name="diagnostics"/>, and the facts of that pass are the result.</summary>
    public FrontendResult Run(string raw, string sourcePath, DiagnosticBag diagnostics)
    {
        Passes = LinesReadAgain = 0;
        var first = RunPass(raw, sourcePath, PlacedOps.None);
        // A handler can change no state a stage before the parse holds: the pass is the answer.
        if (!(first.Result.Directives.HasLineScopedEvents() || first.Texts.Encounters.Any(e => e.ChangesState)
              || first.Texts.InclusionFormats.Values.Any(f => f.DirectiveLines.Count > 0)))
            return Answer(first, [], first.Parsed, diagnostics);

        TextReading Read(Pass pass, IReadOnlyList<EndPerformLocator.PhrasePlace> phrases, int lastPhraseAt, int conceded, bool trial) =>
            Settle(raw, sourcePath, pass, phrases, lastPhraseAt, conceded, trial);

        // The readings of the sentence that goes wrong, each with one phrase more than the one before it.
        var open = new Stack<TextReading>();
        var start = Read(first, [], lastPhraseAt: 0, conceded: 0, trial: false);
        var best = start;   // the one that goes on furthest
        open.Push(start);
        Pass? refused = first.Diagnostics.HasErrors ? first : null;
        int conceded = 0, trials = 0;
        while (true)
        {
            var last = open.Peek();
            if (last.FailedAt is null || !last.Settled)
            {
                bool isWhole = last.Settled && !last.Found.PassedAMisreadPhrase;
                if (!isWhole && !last.Pass.Diagnostics.HasErrors)
                    return Answer(refused ?? throw new InvalidOperationException(
                        "the §2023:14.9.28.4 GR14 implicit-op fixed point did not converge (kb/Work PB1066): no pass runs with the ops it "
                        + "places, and none reports an error"), [], parsed: false, diagnostics);
                return Answer(last.Pass, last.Ops, isWhole && last.Pass.Parsed, diagnostics);
            }
            if (trials < MaxTrials && last.NextToTry() is { } phrase)
            {
                trials++;
                var ranWith = last.Pass.Place(phrase.Ops);
                if (ranWith.Equals(last.Pass.RanWith)) continue;
                var tried = Read(RunPass(raw, sourcePath, ranWith), [.. last.Phrases, phrase.Place], phrase.At, Math.Max(conceded, phrase.At - 1), trial: true);
                if (tried.Pass.Diagnostics.HasErrors) refused ??= tried.Pass;
                if (!tried.Settled) continue;
                if (tried.FailedAt is null || tried.Found.WholeThrough >= phrase.At)
                {
                    // The sentence is whole, and its phrases with it.
                    open.Clear();
                    (start, best, trials) = (tried, tried, 0);
                }
                else if (tried.FailedAt > best.FailedAt || tried.FailedAt == best.FailedAt && ReferenceEquals(best, start)) best = tried;
                open.Push(tried);
                continue;
            }
            if (open.Count > 1 && trials < MaxTrials)
            {
                open.Pop();
                continue;
            }
            // No phrase explains the failure: it is the source's own. Each failure is tried once, whatever the ones before it cost.
            conceded = best.FailedAt!.Value;
            trials = Math.Min(trials, MaxTrials - 1);
            open.Clear();
            start = best = best.GoneOnAs(Read(best.Pass, best.Phrases, best.LastPhraseAt, conceded, trial: false));
            open.Push(start);
        }
    }

    /// <summary>The text from <paramref name="pass"/> on, with the ops of the PERFORMs closed before the place it goes wrong: a pass that ran
    /// with others is run again, for those restore state the text before that place may depend on. Each run settles at least one more
    /// directive (the text before a bracket's first state-changing directive reads the same under every program), so the runs are
    /// bounded by the directives the text holds; a pass depends on its ops alone, so one that would run with those of an earlier
    /// one begins a cycle, and the text settles no more.</summary>
    private TextReading Settle(string raw, string sourcePath, Pass pass, IReadOnlyList<EndPerformLocator.PhrasePlace> phrases,
        int lastPhraseAt, int conceded, bool trial)
    {
        var ran = new HashSet<PlacedOps>();
        Pass? firstFailure = null;
        while (true)
        {
            var locator = new EndPerformLocator(pass.Tokens, pass.Tree.TokenRetypes, pass.Text, pass.Texts, _edition, pass.Diagnostics,
                pass.RanWith.Format, conceded, trial);
            var found = locator.Read();
            LinesReadAgain += locator.LinesReadAgain;
            if (!phrases.All(found.PhrasesRead.Contains)) return new(pass, found, found.Ops, Settled: false, phrases, lastPhraseAt);
            // The tokens place the ops of a text that goes wrong or did not parse, and the tree those of one that is whole.
            var ops = found.FailedAt is null && pass.Parsed ? ExceptionPerformDirectiveScope.ImplicitOps(pass.Tree) : found.Ops;
            var placed = pass.Place(ops);
            if (placed.Equals(pass.RanWith)) return new(pass, found, ops, Settled: true, phrases, lastPhraseAt);
            if (!pass.Parsed) firstFailure ??= pass;
            if (!ran.Add(pass.RanWith) || ran.Contains(placed) || ran.Count > SpeculationBound(pass.Texts))
                return new(firstFailure ?? pass, found, ops, Settled: false, phrases, lastPhraseAt);
            pass = RunPass(raw, sourcePath, placed);
        }
    }

    private Pass RunPass(string raw, string sourcePath, PlacedOps ranWith)
    {
        Passes++;
        // Every stage from the normalizer on reports into THIS pass's bag; only the answer's diagnostics are the compilation's (a
        // DEFINE's SR2 redefinition, a FLAG warning or a line's reference-format gate depends on the state in effect).
        var preprocessSpan = PhaseTimings.Begin(CompilePhase.Preprocess);
        var (passDiagnostics, referenceFormatGates, processed, directives, encounters, formats, copyNames, trace) =
            textStages.Run(raw, sourcePath, ranWith.Keyed, ranWith.Format);
        preprocessSpan.Dispose();
        var passLineMap = new SourceLineMap(processed.Lines);
        var passAreas = new FixedFormAreas(passLineMap, formats);
        int diagnosticsBeforeLexing = passDiagnostics.Diagnostics.Count;
        var lexParseSpan = PhaseTimings.Begin(CompilePhase.LexParse);
        var (tree, parsed, sourceDebuggingLines, commentLines, textClasses, otherDebuggingReadings, tokens) = groupParse.LexAndParse(processed.Text, sourcePath, directives.CobolWordsMap, passDiagnostics, passAreas, referenceFormatGates);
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
        var passResult = new FrontendResult(null, passLineMap, directives, passAreas, copyNames, listed)
            { OmittedCobolWords = encounters.OmittedCobolWords };
        return new(ranWith, passDiagnostics, passResult, processed, encounters, tree, parsed, tokens, otherDebuggingReadings);
    }

    /// <summary>What <paramref name="pass"/> says of the source is the compilation's answer, and its tree with <paramref name="ops"/> when the
    /// text <paramref name="parsed"/>.</summary>
    private static FrontendResult Answer(Pass pass, IReadOnlyList<DirectiveStackOp> ops, bool parsed, DiagnosticBag diagnostics)
    {
        foreach (var d in pass.Diagnostics.Diagnostics) diagnostics.Add(d);
        diagnostics.AddCompileOutput(pass.Diagnostics.CompileOutput);   // a DISPLAY directive's lines belong to the pass whose result this is
        return parsed
            ? pass.Result with { Tree = pass.Tree, Directives = pass.Result.Directives.WithStackOps(ops), OtherDebuggingReadings = pass.OtherDebuggingReadings }
            : pass.Result with { Directives = pass.Result.Directives.WithStackOps([]) };
    }

    /// <summary>How many passes a reading may take to settle: each settles at least one more directive (an
    /// encounter of the conditional-compilation driver or a written format directive of the normalizer), plus the final
    /// confirming pass and one for the unrestored first run.</summary>
    private static int SpeculationBound(ConditionalCompilationResult encounters) =>
        encounters.Encounters.Count + encounters.InclusionFormats.Values.Sum(f => f.DirectiveLines.Count) + 2;
}
