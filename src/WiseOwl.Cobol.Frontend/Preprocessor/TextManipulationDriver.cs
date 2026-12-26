// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// The text-manipulation driver (ISO §2023:7.2.1): conditional compilation INTERLEAVED with COPY expansion, so directives INSIDE
/// copybooks are processed, and REPLACE over the expanded text. On each emitting-branch region the driver expands its COPY
/// statements and feeds each incorporated copybook back through the SAME run (shared DEFINE / IF-EVALUATE / FLAG state across the
/// copybook boundary); an omitted-branch COPY is never expanded (so a false-path missing copybook raises no error). The walk
/// itself is <see cref="TextManipulationRun"/>. Design SSOT: <c>docs/rearchitecture/DESIGN-cc-in-copy.md</c>.
/// <para>A source with no <c>&gt;&gt;</c> lines is reproduced byte-for-byte.</para>
/// </summary>
public static class TextManipulationDriver
{
    /// <param name="text">The free-form-normalized source text.</param>
    /// <param name="leaveDirectives">The ISO §2023:7.3 directive keywords whose emitting-branch lines are LEFT IN the
    /// text for a downstream dedicated stage (the WiseOwl COBOL pipeline: TURN, PROPAGATE, REF-MOD-ZERO-LENGTH,
    /// FLAG-02/FLAG-14, COBOL-WORDS, LEAP-SECOND — <c>TextStages.LeftDirectives</c>); an omitted-branch line still
    /// drops with its branch. Null/empty consumes every recognized directive here. ONE set,
    /// not one bool per directive (a flag per directive does not scale).</param>
    public static string Process(string text, IReadOnlySet<string>? leaveDirectives = null,
        DiagnosticBag? diagnostics = null, string? sourcePath = null, int dialectLevel = 2023,
        bool permissive = false)
        => new TextManipulationRun(leaveDirectives, diagnostics, sourcePath, copy: null,
                dialectLevel, permissive, inputs: null, implicitOps: [])
            .Render(text);

    /// <summary>
    /// The driver over text that carries no line origins: every line of the result is <paramref name="text"/>'s own or a
    /// copybook's. <see cref="Process"/> is the same driver with no COPY processor (conditional compilation alone).
    /// </summary>
    public static string ProcessWithCopy(string text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive = false)
        => ProcessWithCopyMapped(MappedText.Identity(text, sourcePath ?? "<source>"), copyProcessor,
            leaveDirectives, diagnostics, sourcePath, dialectLevel, permissive).Text;

    /// <summary>The MAPPED driver: the same interleaved CC + COPY + REPLACE manipulation over a text
    /// that carries its per-line origins, returning the resultant text with ITS origins — main-source lines keep
    /// their physical line, copied lines carry the copybook's path and line, so every downstream position (the
    /// parser's, the binder's, EXCEPTION-LOCATION's) can name what the user edits.</summary>
    public static MappedText ProcessWithCopyMapped(MappedText text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive = false, CompilationInputs? inputs = null)
        => Manipulate(text, copyProcessor, leaveDirectives, diagnostics, sourcePath, dialectLevel,
            permissive, inputs, implicitOps: []).Text;

    /// <summary>The mapped driver with its STATE ENCOUNTERS: the resultant text, plus — for every
    /// <c>&gt;&gt;</c> line the driver met and, with a listing, every library text's start and end, in encounter order — the
    /// resultant line it stands on and whether it changed the state this driver holds. <paramref name="implicitOps"/> is the §2023:14.9.28.4 GR14 implicit PUSH ALL /
    /// POP ALL program a PREVIOUS run's parse placed (<see cref="ConditionalCompilationResult.KeyImplicitOps"/>),
    /// each applied immediately before the state encounter it is keyed to (a directive, or a library text's start or end);
    /// empty on the first run.</summary>
    public static ConditionalCompilationResult Manipulate(MappedText text, CopyProcessor copyProcessor,
        IReadOnlySet<string>? leaveDirectives, DiagnosticBag? diagnostics, string? sourcePath, int dialectLevel,
        bool permissive, CompilationInputs? inputs, IReadOnlyList<KeyedDirectiveOp> implicitOps)
    {
        var run = new TextManipulationRun(leaveDirectives, diagnostics, sourcePath, copyProcessor,
            dialectLevel, permissive, inputs, implicitOps);
        var expanded = run.Render(text, new DivisionCursor(startsInIdentificationDivision: true, EditionInfo.Of(dialectLevel, permissive).HasCompilerDirectives));   // a source text begins in an IDENTIFICATION DIVISION
        var edition = EditionInfo.Of(dialectLevel, permissive);
        // Step 3 — REPLACE over the expanded compilation group; a listing records the output-frame line and the physical line
        // of each match, which ToResultantFrame below carries to the resultant frame (DESIGN-listing.md section 4.4).
        var trace = copyProcessor.Trace;
        var replacements = new ReplacementsInForce(edition, copyProcessor.InclusionReplacements);
        var resultant = ReplaceStatementProcessor.ApplyReplaceStatements(expanded, edition, diagnostics, copyProcessor.ReferenceFormats,
            trace.Records ? at => trace.ReplacedByReplace(expanded.LineIndexAt(at), expanded.PointAt(at).Origin) : null,
            inForce: replacements);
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
        // to the RESULTANT frame the parser's tokens use — and each compilation-variable event's, which is an encounter's,
        // and each inclusion range the source listing reads (DESIGN-listing.md section 4.4).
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
