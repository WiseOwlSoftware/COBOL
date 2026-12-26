// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE §2023:14.9.28.4 GR14 IMPLICIT-OP FIXED POINT: the text stages (<see cref="TextStages"/>) and the parse
/// (<see cref="GroupParse"/>) re-run, each pass with the implicit PUSH ALL / POP ALL the previous parse placed, until the parse places the
/// program they were run with. The one home of the loop and its speculation bound (<see cref="EndPerformLocator"/> finds an END-PERFORM the
/// pass read in the wrong format); <see cref="FrontendDriver"/> composes it.
/// </summary>
internal sealed class ImplicitOpFixedPoint(FrontendOptions options, TextStages textStages, GroupParse groupParse)
{
    /// <summary>How often the last <see cref="Run"/> ran the stages and the parse, and how many lines the locator read again: what a
    /// source with an exception-checking PERFORM costs beyond one reading.</summary>
    internal int Passes { get; private set; }

    /// <inheritdoc cref="Passes"/>
    internal int LinesReadAgain { get; private set; }

    /// <summary>How many readings of the source the last <see cref="Run"/> tried.</summary>
    internal int Readings { get; private set; }

    /// <summary>The most readings tried: what a source in error costs that no reading makes legal. The densest legal programs of a
    /// random generator, with a line of two readings among every few, took 30 at most.</summary>
    private const int MaxReadings = 64;

    /// <summary>Run the stages over <paramref name="raw"/> to the fixed point; the diagnostics of the pass that is the compilation's answer
    /// go to <paramref name="diagnostics"/>, and the facts of that pass are the result.</summary>
    public FrontendResult Run(string raw, string sourcePath, DiagnosticBag diagnostics)
    {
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
        IReadOnlyList<KeyedDirectiveOp> implicitOps = [];
        var formatOps = ImplicitFormatOps.None;
        // The FIRST pass that did not parse, whose errors are the answer when no run settles.
        (DiagnosticBag Diagnostics, FrontendResult Result)? firstFailure = null;
        // A line that the format in force and the other one both read, the second as an END-PERFORM (EndPerformLocator), is read as the
        // first; a reading that is no legal text is taken back to the last such line before its failure, which is then the phrase, and so
        // on to the first. A source that no reading makes legal is refused for what the first one says of it.
        var others = new Stack<(IReadOnlyList<KeyedDirectiveOp> Implicit, ImplicitFormatOps Format)>();
        (DiagnosticBag Diagnostics, FrontendResult Result)? firstReading = null;
        // The ops of every pass: a pass depends on them alone, so one that would run with those of an earlier pass begins a cycle, and
        // the text settles no more, or goes on as an earlier reading did.
        var ran = new List<(IReadOnlyList<KeyedDirectiveOp> Implicit, ImplicitFormatOps Format)> { (implicitOps, formatOps) };
        Passes = LinesReadAgain = 0;
        Readings = 1;
        for (int pass = 1; ; pass++)
        {
            Passes++;
            // Every stage from the normalizer on reports into THIS pass's bag; only the converged pass's diagnostics
            // are the compilation's (a DEFINE's SR2 redefinition, a FLAG warning or a line's reference-format gate
            // depends on the state in effect).
            var preprocessSpan = PhaseTimings.Begin(CompilePhase.Preprocess);
            var (passDiagnostics, referenceFormatGates, processed, directives, encounters, formats, copyNames, trace) =
                textStages.Run(raw, sourcePath, implicitOps, formatOps);
            preprocessSpan.Dispose();
            var passLineMap = new SourceLineMap(processed.Lines);
            var passAreas = new FixedFormAreas(passLineMap, formats);
            int diagnosticsBeforeLexing = passDiagnostics.Diagnostics.Count;
            var lexParseSpan = PhaseTimings.Begin(CompilePhase.LexParse);
            var (tree, parsed, sourceDebuggingLines, commentLines, textClasses, otherDebuggingReadings, tokens, offenders) = groupParse.LexAndParse(processed.Text, sourcePath, directives.CobolWordsMap, passDiagnostics, passAreas, referenceFormatGates);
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
            var passResult = new FrontendResult(null, passLineMap, directives, passAreas, copyNames, listed)
                { OmittedCobolWords = encounters.OmittedCobolWords, RecoveredTree = tree };
            bool mayMatter = directives.HasLineScopedEvents() || encounters.Encounters.Any(e => e.ChangesState)
                || encounters.InclusionFormats.Values.Any(f => f.DirectiveLines.Count > 0);
            // The ops are wanted even when the parse reported errors: the state an op restores is what MISREADS the text after it
            // (a handler's >>SOURCE FORMAT left in force turns the lines that follow END-PERFORM into syntax errors), so the very
            // error that stops the parse is often the symptom of the missing op. The text read in the wrong format may also
            // parse, as other statements than the ones written. So the tokens say whether a phrase was misread, and place the ops
            // of a pass that misread one or did not parse; the tree places those of a pass that did neither.
            IReadOnlyList<DirectiveStackOp> ops = [];
            IReadOnlyList<IReadOnlyList<DirectiveStackOp>> otherOps = [];
            bool misread = false, failed = false;
            if (mayMatter)
            {
                var locator = new EndPerformLocator(tokens, tree.TokenRetypes, processed, encounters,
                    EditionInfo.Of(options.DialectLevel, options.Permissive), passDiagnostics, offenders);
                (var read, misread, otherOps, failed) = locator.Read();
                LinesReadAgain += locator.LinesReadAgain;
                ops = misread || !parsed ? read : ExceptionPerformDirectiveScope.ImplicitOps(tree);
            }
            (IReadOnlyList<KeyedDirectiveOp> Implicit, ImplicitFormatOps Format) Placed(IReadOnlyList<DirectiveStackOp> of) =>
                (encounters.KeyImplicitOps(of), ImplicitFormatOps.Place(of, processed.Lines, encounters.InclusionFormats, encounters.InclusionAt));
            bool HasRun((IReadOnlyList<KeyedDirectiveOp> Implicit, ImplicitFormatOps Format) of) =>
                ran.Any(r => of.Format.Equals(r.Format) && of.Implicit.SequenceEqual(r.Implicit));
            var (keyed, placed) = Placed(ops);
            bool settled = keyed.SequenceEqual(implicitOps) && placed.Equals(formatOps);
            if (settled && parsed && !(passDiagnostics.HasErrors && (firstReading is not null || otherOps.Count > 0)))
            {
                foreach (var d in passDiagnostics.Diagnostics) diagnostics.Add(d);
                diagnostics.AddCompileOutput(passDiagnostics.CompileOutput);
                return passResult with
                {
                    Tree = tree, RecoveredTree = null, Directives = directives.WithStackOps(ops), OtherDebuggingReadings = otherDebuggingReadings,
                };
            }
            // A pass that did not parse is no answer while its tokens place GR14 brackets it did not run with: those restore state
            // the unparsable text depends on. Each re-run settles at least one more bracket (the text before a bracket's first
            // state-changing directive reads the same under every program), so the re-runs are bounded by the directives the
            // text holds.
            if (!settled && !(failed && firstReading is not null) && pass <= SpeculationBound(encounters) && !HasRun((keyed, placed)))
            {
                if (!parsed) firstFailure ??= (passDiagnostics, passResult);
                implicitOps = keyed;
                formatOps = placed;
                ran.Add((implicitOps, formatOps));
                continue;
            }
            if (!settled && parsed && firstFailure is null && firstReading is null && otherOps.Count == 0)
                throw new InvalidOperationException(
                    "the §2023:14.9.28.4 GR14 implicit-op fixed point did not converge (kb/Work PB1066) — each pass must "
                    + "settle at least one more directive");
            // The run that settles read every line in the format in force there, so its errors are the source's own. A text no
            // run of which settles has no reading at all (the line of a COPY statement whose library text holds the phrase that would
            // restore the format the line needs): what the FIRST run that did not parse says of it is said.
            var failure = settled ? (passDiagnostics, passResult) : firstFailure ?? (passDiagnostics, passResult);
            firstReading ??= failure;
            foreach (var other in otherOps) others.Push(Placed(other));
            bool found = false;
            while (Readings < MaxReadings && !found && others.TryPop(out var other))
                if (found = !HasRun(other)) (implicitOps, formatOps) = other;
            if (found)
            {
                Readings++;
                pass = 0;
                ran.Add((implicitOps, formatOps));
                continue;
            }
            var (finalDiagnostics, final) = firstReading.Value;
            foreach (var d in finalDiagnostics.Diagnostics) diagnostics.Add(d);
            diagnostics.AddCompileOutput(finalDiagnostics.CompileOutput);   // a DISPLAY directive's lines belong to the pass whose result this is
            return final with { Directives = final.Directives.WithStackOps([]) };
        }
    }

    /// <summary>How many passes the §2023:14.9.28.4 GR14 fixed point may take: each settles at least one more directive — an
    /// encounter of the conditional-compilation driver or a written format directive of the normalizer — plus the final
    /// confirming pass and one for the unrestored first run.</summary>
    private static int SpeculationBound(ConditionalCompilationResult encounters) =>
        encounters.Encounters.Count + encounters.InclusionFormats.Values.Sum(f => f.DirectiveLines.Count) + 2;
}
