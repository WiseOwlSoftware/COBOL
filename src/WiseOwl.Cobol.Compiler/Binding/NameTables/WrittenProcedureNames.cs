// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>The paragraph-names and section-names one source element's procedure division writes in its headers, each with its section
/// and its line: the names' half of the name set (<see cref="NameSet"/>), read before the data division binds, because a clause there
/// already refers to names (§2023:8.4.6.2.1 GR1 takes "all names that are defined in source element B", wherever B defines them). It says
/// only that the element declares the word; which procedure a reference names is <see cref="ProcedureNames"/>', whose table the procedure
/// phase fills.</summary>
internal sealed class WrittenProcedureNames
{
    private readonly Dictionary<CobolName, List<(CobolName? Section, int Line)>> _headers = [];

    /// <summary>Reads the headers of <paramref name="division"/> (null: the element has no procedure division).</summary>
    internal void Read(Core.ProcedureDivisionContext? division)
    {
        if (division is null) return;
        foreach (var paragraph in division.paragraphDefinition()) Add(paragraph.paragraphName().procedureName(), null);
        foreach (var section in division.sectionDefinition())
        {
            var name = Add(section.sectionName().procedureName(), null);
            foreach (var paragraph in section.paragraphDefinition()) Add(paragraph.paragraphName().procedureName(), name);
        }
        foreach (var section in division.declarativePart().SelectMany(static part => part.declarativeSection()))
        {
            var name = Add(section.sectionName().procedureName(), null);
            foreach (var paragraph in section.declarativeParagraph()) Add(paragraph.paragraphName().procedureName(), name);
        }
    }

    private CobolName Add(Core.ProcedureNameContext header, CobolName? section)
    {
        var key = NameKeys.Key(ProcedureNameShape.Head(header));
        if (!_headers.TryGetValue(key, out var written)) _headers[key] = written = [];
        written.Add((section, header.Start.Line));
        return key;
    }

    /// <summary>Whether a header writes <paramref name="word"/>.</summary>
    internal bool Declares(CobolName word) => _headers.ContainsKey(word);

    /// <summary>The line of the first header of <paramref name="word"/> the written <paramref name="qualifiers"/> reach, or null: none
    /// written reaches every one, one written reaches a paragraph of that section, and two or more reach none (§2023:8.4.2.2.2 Format 4
    /// has the one qualifier, a section-name).</summary>
    internal int? LineOf(CobolName word, IReadOnlyList<string> qualifiers)
    {
        if (qualifiers.Count > 1 || !_headers.TryGetValue(word, out var written)) return null;
        if (qualifiers.Count == 0) return written[0].Line;
        var section = NameKeys.Key(qualifiers[0]);
        foreach (var header in written)
            if (header.Section == section) return header.Line;
        return null;
    }
}
