// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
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
/// <para>A source's last program may have no end marker, which §2023:10.7.3 SR1 asks only of a program that another unit follows.
/// The marker the join makes necessary is written into the joined text, at the last line of the source.</para>
/// </summary>
internal sealed class SourceJoin(FrontendOptions options)
{
    /// <summary>One source as its own parse read it.</summary>
    /// <param name="Path">The file.</param>
    /// <param name="Parsed">The result of its parse.</param>
    internal sealed record Part(string Path, FrontendResult Parsed);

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

        var text = new StringBuilder();
        var origins = new List<LineOrigin>();
        var starts = new List<(Part Part, int Start, int Before, int Lines)>();
        foreach (var part in parts)
        {
            if (origins.Count > 0) text.Append('\n');
            int before = origins.Count, start = text.Length;
            text.Append(part.Parsed.Listed.ResultantText);
            origins.AddRange(part.Parsed.LineMap.Origins);
            foreach (string marker in MissingEndMarkers(part.Parsed.Tree ?? part.Parsed.RecoveredTree))
            {
                text.Append('\n').Append(marker);
                // Column 8, where area A of a fixed-form line begins, as a marker the programmer writes stands.
                origins.Add(new LineOrigin(new SourceOrigin(part.Path, LastWrittenLine(part.Parsed.LineMap)), sourceColumn: 7));
            }
            starts.Add((part, start, before, origins.Count - before));
        }
        var joined = new MappedText(text.ToString(), [.. origins]);
        var lineMap = new SourceLineMap(joined.Lines);
        var formats = new Dictionary<string, ReferenceFormatMap>();
        foreach (var part in parts)
            foreach (var (file, map) in part.Parsed.Listed.ReferenceFormats) formats[file] = map;
        var areas = new FixedFormAreas(lineMap, formats);
        var directives = DirectiveResults.Join([.. starts.Select(s => (s.Part.Parsed.Directives, s.Before, s.Before + s.Lines + 1))]);

        // What a source is refused or warned for has been said by its own parse. An error the joined text alone has is said here: a word one
        // source declares can be another's reserved word.
        bool refused = incomplete || parts.Any(p => p.Parsed.Tree is null) || diagnostics.HasErrors;
        var joinedDiagnostics = new DiagnosticBag();
        using var span = PhaseTimings.Begin(CompilePhase.LexParse);
        var (tree, parsed, _, _, textClasses, otherReadings, _, _) = new GroupParse(options).LexAndParse(joined.Text, parts[0].Path,
            directives.CobolWordsMap, joinedDiagnostics, areas,
            new ReferenceFormatDiagnostics(options.Edition.Year, options.Edition.Permissive, joinedDiagnostics, options.Edition.Compatibility));
        if (!refused && joinedDiagnostics.HasErrors)
        {
            foreach (var d in joinedDiagnostics.Diagnostics.Where(d => d.IsError)) diagnostics.Add(d);
            refused = true;
        }
        bool whole = !refused && parsed;
        return new FrontendResult(whole ? tree : null, lineMap, directives, areas, [.. parts.SelectMany(p => p.Parsed.CopyNames)],
            new ListedPass(TextStageTrace.Join([.. starts.Select(s => (s.Part.Parsed.Listed.Trace, s.Part.Path, s.Before, s.Lines))]), formats,
                options.RecordsListing ? SourceUnitFacts.Read(tree, recovered: !parsed) : null, joined.Text, textClasses))
        {
            OtherDebuggingReadings = whole ? otherReadings : [],
            OmittedCobolWords = [.. parts.SelectMany(p => p.Parsed.OmittedCobolWords)],
            RecoveredTree = whole ? null : tree,
            Sources = [.. starts.Select(s => new SourcePart(s.Part.Path, s.Start, s.Before + 1))],
        };
    }

    private static int LastWrittenLine(SourceLineMap map) => map.Origins is [.., var last] ? last.Origin.Line : 1;

    /// <summary>The end marker the source's last unit lacks, where the unit is a program definition: the other formats of §2023:10.6.1 (a function, a
    /// prototype) print theirs without brackets, so a source without it is in error and stays so. A contained program always has its own.</summary>
    private static IEnumerable<string> MissingEndMarkers(Core.CompilationGroupContext? tree)
    {
        if (tree?.children?.OfType<ParserRuleContext>().LastOrDefault() is not Core.ProgramUnitContext unit || unit.endProgramHeader() is not null) yield break;
        if (unit.identificationDivision()?.identificationBody()?.programIdParagraph() is { } id && id.prototypePhrase() is null && id.programName() is { } program)
            yield return $"END PROGRAM {Written(program)}.";
    }

    private static string Written(ParserRuleContext name) => CobolWordRule.WrittenSpelling(name, name.GetText());
}
