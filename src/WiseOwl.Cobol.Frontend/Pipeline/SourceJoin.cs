// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Antlr4.Runtime;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Frontend.Pipeline;

using Core = CobolParserCore;

/// <summary>
/// Makes one compilation group of several sources (docs/rearchitecture/DESIGN-USER-DOCUMENTATION.md §6.2). Each source has been read
/// and parsed alone, so no directive, reference format or REPLACE of one reaches another. The resultant texts are then written one after
/// the other and parsed once more: the group's tree has one token stream, as the binder and the listing read it, and one line map.
/// <para>A source's last program or function may have no end marker, which §2023:10.7.3 SR1 asks only of a unit that another follows.
/// The marker the join makes necessary is written into the joined text, at the last line of the source.</para>
/// </summary>
internal sealed class SourceJoin(FrontendOptions options)
{
    /// <summary>One source as its own parse read it.</summary>
    /// <param name="Path">The file.</param>
    /// <param name="Given">Its 0-based place in the list the compilation was given.</param>
    /// <param name="Parsed">The result of its parse.</param>
    internal sealed record Part(string Path, int Given, FrontendResult Parsed);

    /// <summary>The joined result of <paramref name="parts"/>, whose own diagnostics are in <paramref name="diagnostics"/> already.</summary>
    /// <param name="parts">The sources whose text was read, in the order given.</param>
    /// <param name="incomplete">Whether a source of the compilation could not be read, so that the group is refused.</param>
    /// <param name="diagnostics">The compilation's bag.</param>
    internal FrontendResult Join(IReadOnlyList<Part> parts, bool incomplete, DiagnosticBag diagnostics)
    {
        // §2023:7.3.10: the directive changes the words of the whole compilation group, so two sources that change them differently are no
        // one group.
        if (parts.FirstOrDefault(p => p.Parsed.Directives.CobolWordsMap.DirectiveText != parts[0].Parsed.Directives.CobolWordsMap.DirectiveText)
            is { } other)
        {
            diagnostics.Add(Diagnostic.OfTheHost($"'{other.Path}' and '{parts[0].Path}' have different >>COBOL-WORDS directives. The directive governs "
                + "the whole compilation group, so the sources of one compilation have the same ones: write them in one copybook that each "
                + "source copies, or compile the sources apart"));
            return FrontendResult.None;
        }

        var ordered = InOrderOfDefinition(parts);
        var text = new StringBuilder();
        var origins = new List<LineOrigin>();
        var starts = new List<(Part Part, int Before, int Lines)>();
        foreach (var part in ordered)
        {
            if (origins.Count > 0) text.Append('\n');
            int before = origins.Count;
            text.Append(part.Parsed.Listed.ResultantText);
            origins.AddRange(part.Parsed.LineMap.Origins);
            foreach (string marker in MissingEndMarkers(part.Parsed.Tree ?? part.Parsed.RecoveredTree))
            {
                text.Append('\n').Append(marker);
                // Column 8, where area A of a fixed-form line begins, as a marker the programmer writes stands.
                origins.Add(new LineOrigin(new SourceOrigin(part.Path, LastWrittenLine(part.Parsed.LineMap)), sourceColumn: 7));
            }
            starts.Add((part, before, origins.Count - before));
        }
        var joined = new MappedText(text.ToString(), [.. origins]);
        var lineMap = new SourceLineMap(joined.Lines);
        var formats = new Dictionary<string, ReferenceFormatMap>();
        foreach (var part in ordered)
            foreach (var (file, map) in part.Parsed.Listed.ReferenceFormats) formats[file] = map;
        var areas = new FixedFormAreas(lineMap, formats);
        var directives = DirectiveResults.Join([.. starts.Select(s => (s.Part.Parsed.Directives, s.Before, s.Before + s.Lines + 1))]);

        // What a source is refused or warned for has been said by its own parse. An error the joined text alone has is said here: a word one
        // source declares can be another's reserved word.
        bool refused = incomplete || ordered.Any(p => p.Parsed.Tree is null) || diagnostics.HasErrors;
        var joinedDiagnostics = new DiagnosticBag();
        using var span = PhaseTimings.Begin(CompilePhase.LexParse);
        var (tree, parsed, _, _, textClasses, otherReadings, _, _) = new GroupParse(options).LexAndParse(joined.Text, ordered[0].Path,
            directives.CobolWordsMap, joinedDiagnostics, areas,
            new ReferenceFormatDiagnostics(options.Edition.Year, options.Edition.Permissive, joinedDiagnostics));
        if (!refused && joinedDiagnostics.HasErrors)
        {
            foreach (var d in joinedDiagnostics.Diagnostics.Where(d => d.IsError)) diagnostics.Add(d);
            refused = true;
        }
        bool whole = !refused && parsed;
        return new FrontendResult(whole ? tree : null, lineMap, directives, areas, [.. ordered.SelectMany(p => p.Parsed.CopyNames)],
            new ListedPass(TextStageTrace.Join([.. starts.Select(s => (s.Part.Parsed.Listed.Trace, s.Part.Path, s.Before, s.Lines))]), formats,
                options.RecordsListing ? SourceUnitFacts.Read(tree, recovered: !parsed) : null, joined.Text, textClasses))
        {
            OtherDebuggingReadings = whole ? otherReadings : [],
            OmittedCobolWords = [.. ordered.SelectMany(p => p.Parsed.OmittedCobolWords)],
            RecoveredTree = whole ? null : tree,
            Sources = [.. starts.Select(s => new SourcePart(s.Part.Path, s.Part.Given, s.Before + 1))],
        };
    }

    private static int LastWrittenLine(SourceLineMap map) => map.Origins is [.., var last] ? last.Origin.Line : 1;

    /// <summary>The end markers the source's last program or function lacks, innermost first. A contained program always has its own.</summary>
    private static IEnumerable<string> MissingEndMarkers(Core.CompilationGroupContext? tree)
    {
        if (tree?.children?.OfType<ParserRuleContext>().LastOrDefault() is not Core.ProgramUnitContext unit || unit.endProgramHeader() is not null) yield break;
        var body = unit.identificationDivision()?.identificationBody();
        if (body?.programIdParagraph()?.programName() is { } program) yield return $"END PROGRAM {Written(program)}.";
        else if (body?.functionIdParagraph()?.programName() is { } function) yield return $"END FUNCTION {Written(function)}.";
    }

    /// <summary>The sources with each one after the sources that define what its REPOSITORY paragraphs name: a specifier takes its details from
    /// a definition "specified previously in the same compilation group" (§2023:12.3.8.4 GR10, GR11). Sources that name each other, and
    /// sources that name nothing of another, keep the order given.</summary>
    private static List<Part> InOrderOfDefinition(IReadOnlyList<Part> parts)
    {
        var names = parts.Select(p => UnitNames.Of(p.Parsed.Tree ?? p.Parsed.RecoveredTree)).ToList();
        var definer = new Dictionary<string, int>(StringComparer.Ordinal);
        for (int i = 0; i < parts.Count; i++)
            foreach (string name in names[i].Defined) definer.TryAdd(name, i);
        var ordered = new List<Part>();
        var entered = new bool[parts.Count];
        for (int i = 0; i < parts.Count; i++) Place(i);
        return ordered;

        void Place(int i)
        {
            if (entered[i]) return;
            entered[i] = true;
            foreach (int first in names[i].Named.Select(n => definer.GetValueOrDefault(n, i)).Where(d => d != i).Order()) Place(first);
            ordered.Add(parts[i]);
        }
    }

    private static string Written(ParserRuleContext name) => CobolWordRule.WrittenSpelling(name, name.GetText());

    /// <summary>The names of a source's outermost units and those its REPOSITORY paragraphs give for units elsewhere, folded as COBOL compares
    /// words. A unit is known by its externalized name when it states one. The names decide the order of the sources alone: the
    /// binder judges every specifier.</summary>
    private sealed record UnitNames(IReadOnlyList<string> Defined, IReadOnlyList<string> Named)
    {
        internal static UnitNames Of(Core.CompilationGroupContext? tree)
        {
            var defined = new List<string>();
            var named = new List<string>();
            foreach (var child in tree?.children?.OfType<ParserRuleContext>() ?? [])
                switch (child)
                {
                    case Core.ProgramUnitContext { } unit when unit.identificationDivision()?.identificationBody() is { } body:
                        // A prototype defines nothing: the definition it describes is what a specifier's source must follow.
                        if (body.programIdParagraph() is { } program && program.prototypePhrase() is null)
                            Add(defined, program.programName(), program.externalizedNamePhrase());
                        if (body.functionIdParagraph() is { } function && function.prototypePhrase() is null)
                            Add(defined, function.programName(), function.externalizedNamePhrase());
                        break;
                    case Core.ClassDefinitionContext c:
                        Add(defined, c.classIdParagraph()?.className(0), c.classIdParagraph()?.externalizedNamePhrase());
                        break;
                    case Core.InterfaceDefinitionContext i:
                        Add(defined, i.interfaceName(0), i.externalizedNamePhrase());
                        break;
                }
            foreach (var entry in Descendants<Core.RepositoryEntryContext>(tree))
            {
                ParserRuleContext? word = entry.programPrototypeName();
                word ??= entry.className();
                word ??= entry.interfaceName();
                word ??= entry.INTRINSIC() is null ? entry.functionName(0) : null;
                if (word is not null) Add(named, word, entry.externalizedNamePhrase());
            }
            return new UnitNames(defined, named);
        }

        private static void Add(List<string> to, ParserRuleContext? word, Core.ExternalizedNamePhraseContext? asPhrase)
        {
            string? name = asPhrase?.literal()?.GetText() is { Length: > 2 } literal ? literal[1..^1] : word is null ? null : Written(word);
            if (name is not null) to.Add(WiseOwl.Cobol.Runtime.CobolNames.UpperFold(name));
        }

        /// <summary>The nodes of a kind below <paramref name="node"/>, without those inside a PROCEDURE or DATA DIVISION, which hold none.</summary>
        private static IEnumerable<T> Descendants<T>(ParserRuleContext? node) where T : ParserRuleContext
        {
            foreach (var child in node?.children?.OfType<ParserRuleContext>() ?? [])
                if (child is T found) yield return found;
                else if (child is not (Core.ProcedureDivisionContext or Core.DataDivisionContext))
                    foreach (var below in Descendants<T>(child)) yield return below;
        }
    }
}
