// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

/// <summary>
/// ⛔ THE §2023:14.9.28.4 GR14 IMPLICIT-OP FIXED POINT: the text stages (<see cref="TextStages"/>) and the parse
/// (<see cref="GroupParse"/>) re-run, each pass with the implicit PUSH ALL / POP ALL the previous parse placed, until the parse places the
/// program they were run with. The one home of the loop, its speculation bound and the physical-text search for an END-PERFORM the
/// parse could not read; <see cref="FrontendDriver"/> composes it.
/// </summary>
internal sealed partial class ImplicitOpFixedPoint(FrontendOptions options, TextStages textStages, GroupParse groupParse)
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
                || formats.Values.Any(f => f.DirectiveLines.Count > 0);
            // The ops are read off the parse tree even when the parse reported errors: the state an op restores is what
            // MISREADS the text after it (a handler's >>SOURCE FORMAT left in force turns the lines that follow END-PERFORM
            // into syntax errors), so the very error that stops the parse is often the symptom of the missing op.
            var ops = !mayMatter ? []
                : ExceptionPerformDirectiveScope.ImplicitOps(tree, parsed ? null : p => LocateEndPerform(p, processed, formats));
            var keyed = encounters.KeyImplicitOps(ops);
            var placed = ImplicitFormatOps.Place(ops, processed.Lines, formats, encounters.InclusionAt);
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
                return passResult with
                {
                    Tree = tree, Directives = directives.WithStackOps(ops), OtherDebuggingReadings = otherDebuggingReadings,
                };
            }
            if (pass > SpeculationBound(encounters, formats))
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
    /// say where it is: the first line after the one that ends imperative-statement-1, in the order the texts were brought in, that holds the word outside a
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
        // The physical lines closed by a nested PERFORM that parsed.
        var nested = new HashSet<SourceOrigin>();
        foreach (var inner in Antlr4.Runtime.Tree.Trees.FindAllRuleNodes(p, CobolParserCore.RULE_performStatement))
            if (inner != p && ((CobolParserCore.PerformStatementContext)inner).END_PERFORM() is { } innerEnd)
                nested.Add(OriginOf(innerEnd.Symbol.Line));
        // The last physical line read of each text. A resultant line stands for the physical lines after the one before it in its
        // text; a library text that begins again is another inclusion of it.
        var read = new Dictionary<string, int>(StringComparer.Ordinal) { [at.File] = at.Line };
        for (int r = p.statementBlock().Stop.Line; r < origins.Length; r++)
        {
            var o = origins[r].Origin;
            int last = !read.TryGetValue(o.File, out int before) ? 0 : before <= o.Line ? before : o.File == at.File ? o.Line : 0;
            read[o.File] = o.Line;
            // The physical text is the line-entry stage's product, kept by the file's reference-format map — this stage never
            // splits a file itself (PhysicalLinesDriftTests).
            if (!formats.TryGetValue(o.File, out var map)) continue;
            for (int n = last + 1; n <= o.Line && n <= map.PhysicalText.Count; n++)
            {
                string line = map.PhysicalText[n - 1];
                if (!nested.Contains(new SourceOrigin(o.File, n)) && !line.TrimSpacesStart().StartsWith("*>", StringComparison.Ordinal)
                    && new FixedFormLine(line).Indicator.Value is not ('*' or '/') && EndPerformWord().IsMatch(line))
                    return r + 1;
            }
        }
        return 0;
    }
}
