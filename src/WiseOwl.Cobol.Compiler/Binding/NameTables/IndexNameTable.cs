// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The index-name namespace of one scope (an element, or a method's §2023:11.7.4 GR5 tables), every declaration
/// visible there, each tagged with the nesting distance of the source element that declares it (0 = this one; n = the n-th
/// containing program, whose GLOBAL tables §2023:8.4.6.2.3 makes visible: "the scope of an index-name is identical to that of
/// the data-name that names the table"). Keyed by the declaration (the pair name and table, <see cref="IndexDeclaration"/>),
/// never by spelling alone: two tables that each declare <c>INDEXED BY IX</c> are two declarations.</summary>
internal sealed class IndexNameTable(Func<CobolName, IEnumerable<(IndexDeclaration Decl, int Depth)>?>? inherited = null)
{
    private readonly ElementNames<(IndexDeclaration Decl, int Depth)> _byName = new(inherited ?? (static _ => null), static (list, declaration) => list.Add(declaration));

    /// <summary>Records a declaration <paramref name="depth"/> containment levels out (0 for this scope's own).</summary>
    public void Add(CobolName name, IndexDeclaration decl, int depth) => _byName.Add(name, (decl, depth));

    /// <summary>True when some visible declaration carries the spelling: the reference is an index-name reference (qualified
    /// correctly or not), never a data-name one.</summary>
    public bool Declares(CobolName name) => _byName.Of(name) is not null;

    /// <summary>The §2023:8.4.2.2 candidate set of a written index-name reference: the visible declarations of
    /// <paramref name="name"/> that the <paramref name="written"/> qualifiers reach (<paramref name="chains"/>), then ISO §2023:8.4.6.2.1's rule for a name duplicated
    /// across nested source elements ("3) If more than one item is identified, no more than one of them may have a name local
    /// to source element B … a) If the name is declared in source element B, the item in source element B is the referenced
    /// item", else the nearest containing element that declares it, 3 b). So the survivors at the nearest depth are the set
    /// (two there are still ambiguous), and <paramref name="nearestDepth"/> is that depth (<see cref="int.MaxValue"/> when none
    /// survive), which <see cref="IndexNames.IndexCandidates"/> weighs against a same-spelled DATA-name's.</summary>
    public NameCandidates<IndexDeclaration> Candidates(CobolName name, QualifierChains chains, IReadOnlyList<string> written, out int nearestDepth)
    {
        nearestDepth = int.MaxValue;
        if (_byName.Of(name) is not { } list) return new([]);
        List<IndexDeclaration> hits = [];
        foreach (var (d, depth) in chains.Under(list, written, static x => x.Decl.Table))
        {
            if (depth > nearestDepth || !chains.IndexQualifierChainMatches(d, written)) continue;
            if (depth < nearestDepth) hits.Clear();
            nearestDepth = depth;
            hits.Add(d);
        }
        return new(hits);
    }
}
