// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// Names, under <c>--flag-extensions</c>, the accepted extensions no node of the tree stands for, each settled by the front end before the parse: the CBL
/// and PROCESS lines (<see cref="PhysicalLineKind.CompilerOptions"/>), the listing-control lines (<see cref="ListingControlLine"/>), the header ID
/// DIVISION (<see cref="IdDivisionRewriter"/>) and a British spelling (<see cref="VendorWordRewriter"/>). It warns too, whatever the options, of a listing-control word that was read as a paragraph's header
/// (<see cref="ListingControlLine.ReadAsParagraph"/>). It runs pre-bind beside <see cref="CommentLinePlacementPass"/>, which asks the same record of the
/// physical lines.
/// </summary>
internal static class VendorSourceLinePass
{
    /// <summary>Report the lines and headers of <paramref name="tree"/>'s text.</summary>
    internal static void Run(CobolParserCore.CompilationGroupContext tree, EditionContext edition)
    {
        foreach (var line in tree.ListingControls)
        {
            using var _ = edition.At(line.Line, line.Column);
            if (line.ReadAsParagraph) edition.Warning(DiagnosticArms.ListingControlReadAsParagraph.HeaderBeforeAStatement, line.Written);
            else edition.Extension(ExtensionIds.ListingControlLine, line.Written);
        }
        if (!edition.FlagExtensions) return;
        if (edition is { LineMap: { } map, Areas: { } areas })
            for (int resultant = 1; resultant <= map.Count; resultant++)
            {
                if (map.Origin(resultant) is not { } origin || areas.KindAt(origin.File, origin.Line) != PhysicalLineKind.CompilerOptions) continue;
                using var _ = edition.At(resultant, 0);
                edition.Extension(ExtensionIds.CompilerOptionLine, "a compiler option line");
            }
        foreach (var node in ParseTreeWalk.Descendants(tree))
            if (node is ITerminalNode { Symbol: { } token })
            {
                using var _ = edition.At(token);
                if (IdDivisionRewriter.IsAbbreviation(token)) edition.Extension(ExtensionIds.IdDivision, "ID DIVISION");
                else if (VendorWordRewriter.StandardSpellingOf(token) is { } standard)
                    edition.Extension(ExtensionIds.BritishSpelling, $"{token.Text.ToUpperInvariant()} for {standard}");
            }
    }
}
