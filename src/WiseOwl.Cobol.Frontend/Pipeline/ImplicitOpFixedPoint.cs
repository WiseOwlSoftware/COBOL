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
                textStages.Run(raw, sourcePath, implicitOps, formatOps);
            preprocessSpan.Dispose();
            var passLineMap = new SourceLineMap(processed.Lines);
            var passAreas = new FixedFormAreas(passLineMap, formats);
            int diagnosticsBeforeLexing = passDiagnostics.Diagnostics.Count;
            var lexParseSpan = PhaseTimings.Begin(CompilePhase.LexParse);
            var (tree, parsed, sourceDebuggingLines, commentLines, textClasses, otherDebuggingReadings) = groupParse.LexAndParse(processed.Text, sourcePath, directives.CobolWordsMap, passDiagnostics, passAreas, referenceFormatGates);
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
                { OmittedCobolWords = encounters.OmittedCobolWords };
            bool mayMatter = directives.HasLineScopedEvents() || encounters.Encounters.Any(e => e.ChangesState)
                || encounters.InclusionFormats.Values.Any(f => f.DirectiveLines.Count > 0);
            // The ops are read off the parse tree even when the parse reported errors: the state an op restores is what
            // MISREADS the text after it (a handler's >>SOURCE FORMAT left in force turns the lines that follow END-PERFORM
            // into syntax errors), so the very error that stops the parse is often the symptom of the missing op. The text read
            // in the wrong format may also parse, as other statements than the ones written, so the first phrase misread is
            // asked for whether or not it did.
            var ops = !mayMatter ? []
                : new EndPerformLocator(tree.TokenRetypes, processed, encounters.InclusionFormats, encounters.InclusionAt, directives.CobolWordsMap,
                        EditionInfo.Of(options.DialectLevel, options.Permissive), sourcePath, passAreas).FirstMisread() is { } misread
                    ? ExceptionPerformDirectiveScope.ImplicitOps(misread.Tree, misread)
                    : ExceptionPerformDirectiveScope.ImplicitOps(tree);
            var keyed = encounters.KeyImplicitOps(ops);
            var placed = ImplicitFormatOps.Place(ops, processed.Lines, encounters.InclusionFormats, encounters.InclusionAt);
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
                if (!settled && pass <= SpeculationBound(encounters))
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
                return passResult with
                {
                    Tree = tree, Directives = directives.WithStackOps(ops), OtherDebuggingReadings = otherDebuggingReadings,
                };
            }
            if (pass > SpeculationBound(encounters))
                throw new InvalidOperationException(
                    "the §2023:14.9.28.4 GR14 implicit-op fixed point did not converge (kb/Work PB1066) — each pass must "
                    + "settle at least one more directive");
            implicitOps = keyed;
            formatOps = placed;
        }
    
    }

    /// <summary>How many passes the §2023:14.9.28.4 GR14 fixed point may take: each settles at least one more directive — an
    /// encounter of the conditional-compilation driver or a written format directive of the normalizer — plus the final
    /// confirming pass and one for the unrestored first run.</summary>
    private static int SpeculationBound(ConditionalCompilationResult encounters) =>
        encounters.Encounters.Count + encounters.InclusionFormats.Values.Sum(f => f.DirectiveLines.Count) + 2;
}
