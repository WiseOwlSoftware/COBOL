// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// How many containment levels out a declaration that a source element can name stands: the nesting distance ISO §2023:8.4.6.2.1 GR3 selects on. A program notes the level of each GLOBAL declaration it
/// offers to the programs it contains (a data record, a type declaration, a file, a report, a screen record), once, in the one table of its run of nested programs, and the distance is what the asking
/// element's level is below it. No program holds a list of what its containers declare.
/// </summary>
public sealed class Containment
{
    private Dictionary<object, int> _levels = new(ReferenceEqualityComparer.Instance);

    /// <summary>The containment level of this element: 0 for an outermost program, one more for each program round it.</summary>
    internal int Level { get; private set; }

    /// <summary>True when a container of this element offers any GLOBAL declaration.</summary>
    public bool InheritsAny { get; private set; }

    /// <summary>How many containment levels out <paramref name="declaration"/> stands: 0 for one of this element, n for a GLOBAL one of its n-th container.</summary>
    public int DepthOf(object declaration) => InheritsAny && _levels.TryGetValue(declaration, out int level) ? Level - level : 0;

    /// <summary>Notes the declarations this element offers to the programs it contains.</summary>
    internal void Offer(IEnumerable<object> declarations)
    {
        foreach (var declaration in declarations) _levels.TryAdd(declaration, Level);
    }

    /// <summary>This element is directly contained in the program of <paramref name="container"/>, whose GLOBAL declarations, and those of its containers, it can name (ISO §2023:13.18.27.4
    /// GR2: "may reference that name without describing it again").</summary>
    internal void ContainedIn(Containment container)
    {
        _levels = container._levels;
        Level = container.Level + 1;
        InheritsAny = _levels.Count != 0;
    }
}
