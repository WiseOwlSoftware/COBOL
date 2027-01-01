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
/// and PROCESS lines (<see cref="PhysicalLineKind.CompilerOptions"/>), Micro Focus' $SET lines (<see cref="PhysicalLineKind.SetOptions"/>), the listing-control lines (<see cref="ListingControlLine"/>), the header ID
/// DIVISION (<see cref="IdDivisionRewriter"/>), a British spelling (<see cref="VendorWordRewriter"/>) and the operator EQUALS (<see cref="EqualsRewriter"/>). It warns too, whatever the options, of a listing-control word that was read as a paragraph's header
/// (<see cref="ListingControlLine.ReadAsParagraph"/>), and of a usage of other compilers that was read as an index-name and that nothing refers to. It runs pre-bind beside <see cref="CommentLinePlacementPass"/>, which asks the same record of the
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
        foreach (var index in tree.UnusedIndexNamesLikeClauses)
        {
            using var _ = edition.At(index);
            edition.Warning(DiagnosticArms.IndexNameLikeAClause.NothingRefersToIt, index.Text.ToUpperInvariant());
        }
        if (!edition.FlagExtensions) return;
        if (edition is { LineMap: { } map, Areas: { } areas })
            for (int resultant = 1; resultant <= map.Count; resultant++)
            {
                if (map.Origin(resultant) is not { } origin) continue;
                var kind = areas.KindAt(origin.File, origin.Line);
                if (kind is not (PhysicalLineKind.CompilerOptions or PhysicalLineKind.SetOptions)) continue;
                using var _ = edition.At(resultant, 0);
                if (kind == PhysicalLineKind.SetOptions) edition.Extension(ExtensionIds.SetOptionLine, "a $SET line");
                else edition.Extension(ExtensionIds.CompilerOptionLine, "a compiler option line");
            }
        foreach (var node in ParseTreeWalk.Descendants(tree))
        {
            if (node is not ITerminalNode { Symbol: { } token }) continue;
            using var _ = edition.At(token);
            if (IdDivisionRewriter.IsAbbreviation(token)) edition.Extension(ExtensionIds.IdDivision, "ID DIVISION");
            else if (EqualsRewriter.IsOperator(token)) edition.Extension(ExtensionIds.RelationEquals, "EQUALS");
            else if (VendorWordRewriter.StandardSpellingOf(token) is { } standard)
                edition.Extension(ExtensionIds.BritishSpelling, $"{token.Text.ToUpperInvariant()} for {standard}");
        }
    }
}
