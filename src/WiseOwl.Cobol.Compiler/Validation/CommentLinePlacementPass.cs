// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;                 // EditionContext, the At(IToken) cursor
using WiseOwl.Cobol.Editions;                // ExtensionIds, NonstandardExtensionRegister, DiagnosticCursorExtensions
using WiseOwl.Cobol.Frontend.Common;         // SourceOrigin
using WiseOwl.Cobol.Frontend.Parsing;      // CobolParserCore
using WiseOwl.Cobol.Frontend.Preprocessor;   // FixedFormAreas, PhysicalLineKind

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE ONE PLACE COBOL-85'S PLACEMENT OF COMMENT LINES IS ASKED. "A comment line can appear as any line in a source program
/// after the Identification Division header and as any line in library text of a COBOL library" (§1985:IV.7.2.4 p1), so a
/// comment line written in the source before a program's header is outside the 1985 reference format, while a blank line "can
/// appear anywhere in the source program" (§1985:IV.7.2.3 p1). COBOL-2002 lifted the restriction: "A comment line may be written
/// as any line of a compilation group" (§2002:6.2.6.1 p1), as 2014 and 2023 do.
/// <para>WiseOwl COBOL ACCEPTS such a line at 85, as every other COBOL-85 compiler does, and that acceptance is a nonstandard
/// extension (§1985:I.1.5.2.5.2: "An implementation that includes language elements in addition to [those] for which support is
/// claimed meets the requirements of Standard COBOL"), the register row <see cref="ExtensionIds.CommentLineBeforeIdentificationHeader"/>
/// (docs/CONFORMANCE.md §3.2). The same paragraph requires "a warning mechanism, which optionally may be invoked by the user at
/// compile time", and that is <c>--flag-extensions</c>: this pass names each run of such lines through
/// <see cref="EditionContext.Extension(string, string)"/>, once per program, at the run's first line. From COBOL-2002 the row is no
/// extension (<see cref="NonstandardExtension.StandardFrom"/>) and the pass asks nothing.</para>
/// <para>WHERE THE HEADER IS. A program's header is the first token of its IDENTIFICATION DIVISION (a 1985 program has the header:
/// its absence is the 2002 relaxation <c>identification-header-optional-2002</c>, refused at 85). The lines judged are those of the
/// main source file after the previous program of the compilation group ends (or from the file's first line) and before the
/// header. A header that a COPY statement brings in from library text stands, in the source, at the COPY statement: the comment
/// lines before that statement are the ones before the header, and those of the library text are library text's, which the
/// rule permits. A contained program's header follows its container's, so only the units of the compilation group are asked.
/// A comment line is no token, so the §2023:6.5 logical conversion's record of each physical line
/// (<see cref="FixedFormAreas.KindAt"/>) is what places it; it runs pre-bind beside <see cref="EndMarkerPass"/>, a syntax rule
/// over the raw tree that needs nothing the binder produces.</para>
/// </summary>
internal static class CommentLinePlacementPass
{
    /// <summary>Name, under <c>--flag-extensions</c>, the comment lines written before each program's IDENTIFICATION DIVISION
    /// header of <paramref name="tree"/>, where the edition's text does not allow them there.</summary>
    internal static void Run(Core.CompilationUnitContext tree, EditionContext edition)
    {
        if (!edition.FlagExtensions || edition.Areas is not { } areas
            || !NonstandardExtensionRegister.Get(ExtensionIds.CommentLineBeforeIdentificationHeader).IsExtensionAt(edition.DialectLevel))
            return;
        int after = 0;   // the last source line of the previous unit of the compilation group
        foreach (var unit in tree.compilationGroup().SelectMany(g => g.children?.OfType<ParserRuleContext>() ?? []))
        {
            if (unit.Start is { } header && SourceLineAtOrBefore(edition, header.Line) is { } before)
                Screen(edition, areas, from: after + 1, to: before.Line - 1, header);
            if (unit.Stop is { } stop && SourceLineAtOrBefore(edition, stop.Line) is { } last) after = last.Line;
        }
    }

    /// <summary>The main source file's line at or before RESULTANT line <paramref name="resultantLine"/>: the header's own line when
    /// it is written in the source, else the line of the COPY statement whose library text brought it in.</summary>
    private static SourceOrigin? SourceLineAtOrBefore(EditionContext edition, int resultantLine)
    {
        for (int line = resultantLine; line >= 1; line--)
            if (edition.OriginOf(line) is var origin && origin.File == edition.SourceFile) return origin;
        return null;
    }

    /// <summary>Report the comment lines among source lines <paramref name="from"/> to <paramref name="to"/> (1-based, inclusive):
    /// one warning for the run, at its first line, naming how many there are.</summary>
    private static void Screen(EditionContext edition, FixedFormAreas areas, int from, int to, IToken header)
    {
        int first = 0, last = 0, count = 0;
        for (int line = from; line <= to; line++)
            if (areas.KindAt(edition.SourceFile, line) is PhysicalLineKind.Comment or PhysicalLineKind.PageEjectComment)
            {
                if (count++ == 0) first = line;
                last = line;
            }
        if (count == 0) return;
        int resultant = edition.LineMap?.ResultantLineOf(new SourceOrigin(edition.SourceFile, first)) ?? first;
        using var _ = resultant > 0 ? edition.At(resultant, 0) : edition.At(header);
        edition.Extension(ExtensionIds.CommentLineBeforeIdentificationHeader, count == 1
            ? $"writing a comment line (line {first})"
            : $"writing {count} comment lines (lines {first} to {last})");
    }
}
