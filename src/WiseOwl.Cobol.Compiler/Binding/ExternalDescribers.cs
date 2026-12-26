// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One source element that can describe an external file connector or an external record.</summary>
/// <param name="Unit">The program or function it is when it is one (the containment relation is the programs'), null for a class's object or factory half, which has no
/// container.</param>
/// <param name="Data">Its bound data: its files and its records.</param>
/// <param name="Symbols">Its declared names.</param>
internal readonly record struct ExternalDescriber(BoundUnit? Unit, DataBindResult Data, SymbolTable Symbols);

/// <summary>⛔ THE ONE POPULATION THE RUN UNIT'S EXTERNAL RULES ARE ASKED OF: every source element of the compilation group, the programs and functions first and then each class's
/// object and factory halves, in source order. An external file connector "may be referenced from any runtime element that describes that file connector" (§2023:9.1.5 GR1), and
/// §2023:12.4.5.3 GR1 binds "all file control entries in the run unit that reference this file connector", whichever source element holds them; an external record's descriptions are
/// the source elements' alike (§2023:13.18.22.4 GR6). The driver builds it once, when every element's data has bound, and <see cref="ExternalFileConnectorRules"/>,
/// <see cref="ExternalRecordNameRules"/> and <see cref="ExternalRecordDescriptionRules"/> read it.</summary>
internal sealed class ExternalDescribers
{
    public ExternalDescribers(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, Func<BoundUnit, SymbolTable> namesOf, Func<OoClassUnit, bool, SymbolTable> halfNamesOf)
    {
        (Units, Classes) = (units, classes);
        Elements = [.. units.Select(u => new ExternalDescriber(u, u.Data, namesOf(u))),
            .. classes.SelectMany(c => new[] { new ExternalDescriber(null, c.Data, halfNamesOf(c, false)), new ExternalDescriber(null, c.FactoryData, halfNamesOf(c, true)) })];
    }

    /// <summary>The programs and functions of the group.</summary>
    public IReadOnlyList<BoundUnit> Units { get; }

    /// <summary>The classes of the group.</summary>
    public IReadOnlyList<OoClassUnit> Classes { get; }

    /// <summary>Every element.</summary>
    public IReadOnlyList<ExternalDescriber> Elements { get; }

    /// <summary>The group's external file connectors, each with the file control entries that describe it.</summary>
    public IEnumerable<IGrouping<string, FileModel>> FileConnectors =>
        Elements.SelectMany(e => e.Data.Files.Declared)
            .Where(f => f is { IsExternal: true, ExternalName: not null })
            .GroupBy(f => f.ExternalName!, CobolNames.Comparer);
}
