// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The declarations of one word in the GLOBAL records of one program, each class in the order its entries stand (<see cref="ContainerGlobals.Named"/>).</summary>
internal sealed class GlobalDeclarations
{
    /// <summary>The data items (levels 01 to 49, 66 and 77) of the word.</summary>
    internal List<DataItem> Items { get; } = [];

    /// <summary>The condition-names of the word.</summary>
    internal List<Condition88> Conditions { get; } = [];

    /// <summary>The index-names of the word.</summary>
    internal List<IndexDeclaration> Indexes { get; } = [];

    /// <summary>The dynamic-capacity tables whose CAPACITY phrase defines the word.</summary>
    internal List<DataItem> CapacityTables { get; } = [];
}

/// <summary>
/// What one program offers to the programs it contains, directly and indirectly: its GLOBAL data by name, the C# member names its global storage occupies, and the items a contained program's
/// statements can reach. One object for the program, made when the first contained program asks (<see cref="Offer"/>), once the program's data division is bound, and shared by all of them, so a contained program
/// costs what it names and not what its containers declare.
/// <para>§2023:8.4.6.2.1 GR1 puts all the global names of every container in the set of names a reference is resolved in. A contained program's name tables ask for the declarations of a word the first time the
/// word is looked up (<see cref="ElementNames{T}"/>), of each container, the nearest first (<see cref="InheritedGlobals.Containers"/>).</para>
/// </summary>
internal sealed class ContainerGlobals(DataBinder container)
{
    private Dictionary<CobolName, GlobalDeclarations>? _named;
    private HashSet<CobolName> _words = [];
    private HashSet<string>? _memberNames;
    private HashSet<DataItem>? _reachable;

    /// <summary>What the program that directly contains this one offers, or null for an outermost program.</summary>
    internal ContainerGlobals? Outer => container.State.Inherited.Container;

    /// <summary>This program's GLOBAL data division entries are bound: their names are offered from now on. The first contained program asks it; a later one adds nothing.</summary>
    internal void Offer()
    {
        if (_named is not null) return;
        _named = [];
        foreach (var root in container.Linkage.GlobalRoots)
            if (root.CobolName is not null) Index(root, _named);
        if (Outer is { } outer) _words = outer._words;
        _words.UnionWith(_named.Keys);
    }

    /// <summary>Whether a GLOBAL record of this program's run of nested programs may declare <paramref name="name"/>: most words a program looks up are its own, and are asked of no container.</summary>
    internal bool MayName(CobolName name) => _words.Contains(name);

    /// <summary>The declarations of <paramref name="name"/> in this program's GLOBAL records, or null when there is none.</summary>
    internal GlobalDeclarations? Named(CobolName name) =>
        (_named ?? throw new InvalidOperationException("the names of a containing program are read before it offers them")).GetValueOrDefault(name);

    /// <summary>Every name <paramref name="item"/> and its subordinates declare: every data-name (§2023:8.4.6.2.2: "All data-names and screen-names subordinate to a global name are global
    /// names"), every condition-name associated with one ("All condition-names associated with a global name are global names"), every level-66 RENAMES of the record, and, by §2023:8.4.6.2.3,
    /// "the scope of an index-name is identical to that of the data-name that names the table", every index-name, and the register of every named OCCURS DYNAMIC CAPACITY phrase, which
    /// §2023:13.18.38.3 SR30 treats "as though implicitly defined at the same level as the entry containing the OCCURS clause", subordinate to the global record, so a global name. These are every
    /// name class a data description entry declares, and the list is total: a name table the binder gains is asked here or excluded with its reason. A register the container refused (SR30's
    /// COBOL1523) failed that compile and is not offered.</summary>
    private static void Index(DataItem item, Dictionary<CobolName, GlobalDeclarations> named)
    {
        if (item.CobolName is { } name) Of(name).Items.Add(item);
        foreach (var condition in item.Own88s) Of(condition.Name).Conditions.Add(condition);
        foreach (var index in item.Indexes) Of(index.Name).Indexes.Add(index);
        if (item.OccursSpec is { CapacityName: { } capacity, CapacityRegister: not null }) Of(capacity).CapacityTables.Add(item);
        foreach (var child in item.Children) Index(child, named);
        foreach (var renames in item.Renames66) Index(renames, named);

        GlobalDeclarations Of(string word)
        {
            var key = NameKeys.Key(word);
            if (!named.TryGetValue(key, out var declarations)) named[key] = declarations = new();
            return declarations;
        }
    }

    /// <summary>Whether a member of this program's class that a contained program's class may declare as a bridge, or the stem one is spelled from, has the name <paramref name="member"/>
    /// (<see cref="LinkageBinder.InheritedMemberNamesOf"/>): a root of the contained program spelled like it takes another C# name.</summary>
    internal bool HoldsMember(string member) =>
        (_memberNames ??= BridgedRoots().SelectMany(container.Linkage.InheritedMemberNamesOf).ToHashSet(StringComparer.Ordinal)).Contains(member);

    /// <summary>The roots whose storage a contained program's class reaches: the named GLOBAL roots and, after them, the roots this program's GLOBAL files' own clauses and its GLOBAL entries' DEFAULT and
    /// DESTINATION clauses name (<see cref="DataForests.GlobalOperandRoots"/>). The second kind is reached by a contained program's I-O statements on the file and by the stage two of its VALIDATE
    /// statements on a GLOBAL record, never by a name it writes (ISO §2023:13.18.27.4 GR2), so it is bridged and placed and is not offered as a name. That list excludes every global record, so no root is listed twice.</summary>
    internal IEnumerable<DataItem> BridgedRoots() => container.Linkage.GlobalRoots.Where(static g => g.CobolName is not null).Concat(container.Forests.GlobalOperandRoots());

    /// <summary>Whether a contained program's statement can ask a place of <paramref name="item"/>: an item of <see cref="DataForests.GlobalPlaceableItems"/>, or the register of a CAPACITY phrase this program
    /// can name. Asked when every element of the group is bound.</summary>
    internal bool Reaches(DataItem item) =>
        (_reachable ??= container.Forests.GlobalPlaceableItems().Concat(container.Symbols.CapacityRegisters.ReferenceableRegisters).ToHashSet(ReferenceEqualityComparer.Instance as IEqualityComparer<DataItem>))
            .Contains(item);
}
