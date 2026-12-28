// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The text-manipulation driver (ISO §2023:7.2.1): conditional compilation interleaved with COPY expansion, so directives inside
/// copybooks are processed, and REPLACE over the expanded text. On each emitting-branch region the driver expands its COPY
/// statements and feeds each incorporated copybook back through the same run (shared DEFINE / IF-EVALUATE / flag state across the
/// copybook boundary); an omitted-branch COPY is never expanded (so a false-path missing copybook raises no error). The walk
/// itself is <see cref="TextManipulationRun"/>.
/// <para>A source with no <c>&gt;&gt;</c> lines is reproduced byte-for-byte.</para>
/// </summary>
public static class TextManipulationDriver
{
    /// <summary>Conditional compilation, COPY and REPLACE over <paramref name="text"/>, the free-form text with its per-line origins. The
    /// resultant text carries its origins (main-source lines keep their physical line, copied lines carry the copybook's path and
    /// line) so every downstream position (the parser's, the binder's, EXCEPTION-LOCATION's) can name what the user edits. With
    /// it come the state encounters, in encounter order: one for every <c>&gt;&gt;</c> line the driver met and, with a listing,
    /// every library text's start and end, each with the resultant line it stands on and whether it changed the state this
    /// driver holds. <paramref name="implicitOps"/> is the §2023:14.9.28.4 GR14 implicit PUSH ALL /
    /// POP ALL program a PREVIOUS run's parse placed (<see cref="ConditionalCompilationResult.KeyImplicitOps"/>),
    /// each applied immediately before the state encounter it is keyed to (a directive, or a library text's start or end);
    /// empty on the first run.</summary>
    /// <param name="text">The source text after the logical conversion, with the origin of each line.</param>
    /// <param name="copyProcessor">What finds and reads library texts; it keeps the inclusions of this run.</param>
    /// <param name="leaveDirectives">The ISO §2023:7.3 directive keywords whose emitting-branch lines are LEFT IN the
    /// text for a downstream dedicated stage (the Wise Owl COBOL pipeline passes <c>TextStages.LeftDirectives</c>: TURN,
    /// PUSH, POP, PROPAGATE, REF-MOD-ZERO-LENGTH, the FLAG directives, COBOL-WORDS, LEAP-SECOND); an omitted-branch line still
    /// drops with its branch. Null/empty consumes every recognized directive here. One set,
    /// not one bool per directive (a flag per directive does not scale).</param>
    /// <param name="diagnostics">Receives what the directives, COPY and REPLACE statements break.</param>
    /// <param name="sourcePath">The main source file's path, null for a text that has none.</param>
    /// <param name="edition">The edition in force, which decides the directives there are and their rules.</param>
    /// <param name="inputs">The gateway the run reads the environment through, which records what it read; null to record
    /// nothing.</param>
    /// <param name="implicitOps">The keyed operations, in the order of the encounters they precede.</param>
    public static ConditionalCompilationResult Manipulate(MappedText text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag diagnostics, string? sourcePath, EditionInfo edition,
        CompilationInputs? inputs, IReadOnlyList<KeyedDirectiveOp> implicitOps)
    {
        var run = new TextManipulationRun(leaveDirectives, diagnostics, sourcePath, copyProcessor,
            edition, inputs, implicitOps);
        var expanded = run.Render(text, new DivisionCursor(startsInIdentificationDivision: true, edition.HasCompilerDirectives));   // a source text begins in an IDENTIFICATION DIVISION
        // Step 3: REPLACE over the expanded compilation group; a listing records the output-frame line and the physical line
        // of each match, which ToResultantFrame below carries to the resultant frame.
        var trace = copyProcessor.Trace;
        var replacements = new ReplacementsInForce(edition, copyProcessor.InclusionReplacements);
        var resultant = ReplaceStatementProcessor.ApplyReplaceStatements(expanded, edition, diagnostics, copyProcessor.ReferenceFormats,
            trace.Records ? at => trace.ReplacedByReplace(expanded.LineIndexAt(at), expanded.PointAt(at).Origin) : null,
            inForce: replacements, read: trace.Records ? words => trace.ReplaceStatementRead(expanded, words) : null);
        IReadOnlyList<(int Inclusion, int First, int Last)> LibraryTexts(int[] resultantLine) =>
            [.. run.LibraryTexts.Where(t => t.Count > 0).Select(t => (t.Inclusion, resultantLine[t.First] + 1, resultantLine[t.First + t.Count - 1] + 1))];
        if (run.Encounters.Count == 0 && !copyProcessor.Trace.Records)
            return new ConditionalCompilationResult(resultant, [], [])
            {
                OmittedCobolWords = run.OmittedCobolWords,
                LibraryTexts = new(() => LibraryTexts(ReplaceStatementProcessor.ReplaceLineMap(expanded, edition))),
                InclusionFormats = copyProcessor.InclusionFormats, Replacements = replacements,
            };
        // Each encounter's line in the driver's OUTPUT frame, carried through REPLACE (which may drop and join lines)
        // to the resultant frame the parser's tokens use, and each compilation-variable event's, which is an encounter's,
        // and each inclusion range the source listing reads.
        int[] resultantLine = ReplaceStatementProcessor.ReplaceLineMap(expanded, edition);
        if (copyProcessor.Trace.Records) copyProcessor.Trace.ToResultantFrame(resultantLine);
        var encounters = run.Encounters
            .Select(e => new StateEncounter(resultantLine[e.Line] + 1, e.ChangesState)).ToArray();
        var compilationVariables = run.CompilationVariables
            .Select(e => e with { Line = resultantLine[e.Line] + 1 }).ToArray();
        return new ConditionalCompilationResult(resultant, encounters, compilationVariables)
        {
            OmittedCobolWords = run.OmittedCobolWords,
            LibraryTexts = new(() => LibraryTexts(resultantLine)),
            InclusionFormats = copyProcessor.InclusionFormats, Replacements = replacements,
        };
    }
}
