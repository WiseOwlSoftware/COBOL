// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>The names the procedure division header and the LINKAGE SECTION's entry rules ask of an element's linkage records,
/// before the bind's name tables are complete: each answer reads the records it is handed, by the namespace's one name equality.
/// The header's own operand is identified by the element's table (<see cref="SymbolTable.IdentifyHeaderOperand"/>).</summary>
internal static class LinkageNames
{
    /// <summary>The names of the operands whose storage another description may be laid over, their data-names, qualifiers aside: the ones
    /// <paramref name="scans"/> finds under <paramref name="own"/>, an element's own divisions, and under <paramref name="contained"/>, the programs it contains, as an
    /// ADDRESS OF operand or as an operand an activation may pass BY REFERENCE. A formal so named is an area formal (<c>LinkageBinder.FormalIsCarrierResident</c>).
    /// <para>The header is bound before the element's names are, so a word that may be a function-pointer data item is taken for one
    /// (<see cref="StorageClaimScan.DescribesFunctionPointer"/>): an area formal nothing is laid over holds the same values.</para></summary>
    internal static SharedNames SharedBy(StorageClaimScan scans, PrototypeNames prototypes, IReadOnlyCollection<ParserRuleContext> own,
        IReadOnlyCollection<ParserRuleContext> contained)
    {
        return new(NamesIn(own), NamesIn(contained));

        SharedNames.Written NamesIn(IReadOnlyCollection<ParserRuleContext> regions) => new(
            [.. regions.SelectMany(scans.AddressTargets).Select(t => NameKeys.Key(t.Written.Name))],
            [.. regions.SelectMany(region =>
            {
                bool mayBePointer = scans.DescribesFunctionPointer(region);
                return scans.ByReferenceOperands(region, name => mayBePointer || prototypes.DeclaresFunctionPrototype(name.Text),
                    word => prototypes.DeclaresPrototypeName(word, function: false));
            }).Where(o => !o.SlotsOnly).Select(o => NameKeys.Key(o.Written.Name))]);
    }

    /// <summary>The record among <paramref name="roots"/>, other than <paramref name="redefiner"/>, that its REDEFINES clause's
    /// data-name-2 names: an element's LINKAGE records, read while the header binds, before <c>LinkRedefinitionsPass</c> links
    /// the redefinition. The search is among the level-01 and level-77 roots alone because "the level-numbers of data-name-2 and the
    /// subject of the entry shall be identical" (§2023:13.18.44.3 SR2), and it compares the written word alone because
    /// "Data-name-2 shall not be qualified" (SR6). Null when the item redefines nothing among them.</summary>
    internal static DataItem? RedefinedAmong(DataItem redefiner, IEnumerable<DataItem> roots)
    {
        if (redefiner.RedefinesTargetName is not { } target) return null;
        var key = NameKeys.Key(target);
        return roots.FirstOrDefault(o => !ReferenceEquals(o, redefiner) && o.CobolName is { } n && NameKeys.Key(n) == key);
    }

    /// <summary>Does a record among <paramref name="roots"/>, other than <paramref name="item"/>, redefine it (its REDEFINES clause's
    /// data-name-2 names <paramref name="item"/>)? Read while the header binds, as <see cref="RedefinedAmong"/> is.</summary>
    internal static bool IsRedefinedAmong(DataItem item, IEnumerable<DataItem> roots) =>
        item.CobolName is { } name && roots.Any(r => !ReferenceEquals(r, item) && r.RedefinesTargetName is { } t && NameKeys.Key(t) == NameKeys.Key(name));

    /// <summary>Does the data-name of <paramref name="subject"/> require qualification for uniqueness among the object (or factory)
    /// data <paramref name="objectItems"/>? A PROPERTY clause may be specified only for an item whose name does not (§2023:13.18.42.3
    /// SR3): a declaration question of the class's own data.</summary>
    internal static bool NeedsQualificationAmong(DataItem subject, IEnumerable<DataItem> objectItems) =>
        subject.CobolName is { } name && objectItems.Count(i => i.CobolName is { } n && NameKeys.Key(n) == NameKeys.Key(name)) > 1;
}

/// <summary>The data-names an element's ADDRESS OF operands write, and those of the operands its activations may pass BY REFERENCE (<see cref="LinkageNames.SharedBy"/>):
/// <paramref name="own"/>, the element's, and <paramref name="contained"/>, those of the programs it contains, which reach an item of this element only by a global name
/// (§2023:8.4.6.2.1, §2023:13.18.27.4 GR2).</summary>
internal sealed class SharedNames(SharedNames.Written own, SharedNames.Written contained)
{
    /// <summary>The data-names some divisions write as an ADDRESS OF operand, and as an operand an activation may pass BY REFERENCE.</summary>
    internal sealed record Written(HashSet<CobolName> Addressed, HashSet<CobolName> Passed);

    /// <summary>None: a header with no formal to classify asks nothing.</summary>
    public static readonly SharedNames None = new(new([], []), new([], []));

    /// <summary>Does an ADDRESS OF operand write the data-name of <paramref name="item"/>?</summary>
    public bool Addresses(DataItem item) => Names(item, static names => names.Addressed);

    /// <summary>May an activation the element writes pass <paramref name="item"/>, or a part of it, BY REFERENCE?</summary>
    public bool Passes(DataItem item) => Names(item, static names => names.Passed);

    private bool Names(DataItem item, Func<Written, HashSet<CobolName>> among) =>
        item.CobolName is { } n && NameKeys.Key(n) is var key && (among(own).Contains(key) || item.IsGlobalName && among(contained).Contains(key));
}
