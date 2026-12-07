// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ WHAT A UNIT NEEDS TO WRITE EMIT-TREE NODES (kb/Work PB6871, PB6838; DESIGN-emit-tree.md section 4): the unit's one <see cref="EmitBuilder"/> and the
/// <see cref="PlaceTree"/> over it, made once per emitted program class by <c>ProgramEmitter.BeginUnit</c> and read by every converted family through
/// <see cref="EmitContext.Tree"/>. A unit that stands in no program class (an OO class, an interface, a skeleton) has none, and a family that converts
/// a store writes the text it always wrote there: <see cref="PlaceTree"/> names the program class its fields belong to, and those units have no such class.
/// </summary>
internal sealed class TreeEmission
{
    /// <summary>The unit's builder: it allocates the unit's locals, labels and environments and stamps each node's family.</summary>
    public EmitBuilder Builder { get; }

    /// <summary>The typed twin of <c>PlaceRenderer</c>'s elementary access, built over <see cref="Builder"/> for the unit's program class.</summary>
    public PlaceTree Places { get; }

    /// <param name="selfType">The qualified name of the program class the unit's code stands in.</param>
    /// <param name="staticRootFields">The unit's static root fields (<c>StorageTierSlice.StaticRootFields</c>): a name in neither set is an instance member.</param>
    /// <param name="staticIndexCells">The unit's static index cells (<c>StorageTierSlice.StaticIndexCells</c>).</param>
    /// <param name="profileOwner">The qualified name of the class that declares the numeric profile (<c>_P_n</c>) of an item: the program class that declares the item, which a contained program's
    /// GLOBAL item of a containing program is not (the contained class reaches it through its container, lexically in C#, by name in the tree).</param>
    public TreeEmission(string selfType, IReadOnlySet<string> staticRootFields, IReadOnlySet<string> staticIndexCells, Func<DataItem, string> profileOwner)
    {
        Builder = new EmitBuilder();
        Places = new PlaceTree(Builder, selfType, staticRootFields, staticIndexCells, profileOwner);
    }
}
