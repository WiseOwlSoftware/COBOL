// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// Which program of a compilation group is the run unit's main program (<see cref="BoundCompilation.MainUnit"/>). The standard leaves
/// it to the implementor how a run unit is started. The rule is the program <c>--main</c> names; none for <c>--library</c>; else the first program
/// definition, in the order the sources were given and then of the text.
/// </summary>
/// <param name="Named">The program <c>--main</c> names, by its PROGRAM-ID name or its externalized name, or null.</param>
/// <param name="Library">Whether the module has no main program (<c>--library</c>).</param>
internal sealed record MainProgramRule(string? Named, bool Library)
{
    /// <summary>The first program of the text.</summary>
    internal static MainProgramRule FirstProgram { get; } = new(null, false);

    /// <summary>The main program among <paramref name="units"/>, or null for none.</summary>
    internal BoundUnit? Select(IReadOnlyList<BoundUnit> units)
    {
        if (Library) return null;
        return Candidates(units).FirstOrDefault(p => Named is not { } name || Same(p.WrittenName, name) || Same(p.ExternalizedName, name));
    }

    /// <summary>The outermost program definitions. A prototype has no body (§2023:10.6.2 SR4f) and a function is activated by its reference.</summary>
    internal static IEnumerable<BoundUnit> Candidates(IReadOnlyList<BoundUnit> units) =>
        units.Where(static u => u is { Parent: null, IsFunction: false, IsPrototype: false });

    private static bool Same(string a, string b) => CobolNames.UpperFold(a) == CobolNames.UpperFold(b);
}
