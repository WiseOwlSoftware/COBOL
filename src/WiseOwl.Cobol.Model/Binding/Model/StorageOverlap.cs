// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The one conservative "may these two references occupy the same storage?" question (ISO §2023:14.6.10, overlapping
/// operands). A verb whose rules call a result undefined when two operands "occupy the same storage
/// area" (INSPECT §2023:14.9.22.4 GR13/GR18/GR21, Annex A.2 item 21) still has to do something when they do, and what it
/// does is a documented implementor choice (docs/conformance "Implementor behavior in Annex A.2 undefined
/// cases"). The emitter that implements the choice must know whether the choice can matter, so that the statements
/// that cannot overlap keep their single-snapshot code unchanged.
/// <para>The answer is always a safe over-approximation: <see langword="true"/> means "cannot prove disjoint", never
/// "does overlap". A caller whose overlap behavior equals its disjoint behavior when the storage is in fact disjoint
/// (INSPECT's re-read of a counter-updated image is exactly that) therefore loses only speed on a false positive.
/// It is decided from the declarations alone (no offsets, no subscript values), by the three facts that make two
/// items share storage: one contains the other (self, ancestor, descendant, a table element and the table, two
/// subscripts of the same item included); both reach the same storage through REDEFINES (explicit, or the file
/// section's implicit redefinition of one record area) or through the externalized name of an external record or file, whose storage every description of it in the run unit
/// names (§2023:13.18.22.4), a containing program's and a contained program's of one compilation unit included; or a reference that no declaration pins to its own
/// storage, a LINKAGE item, which the caller's actual arguments may alias, or a BASED item, which a pointer
/// places anywhere. A synthesized temporary (<see cref="DataItem.IsCompilerTemp"/>) owns storage no other reference
/// names, so it shares with nothing.</para>
/// <para>The exact question a rule that refuses a statement asks is another: <see cref="StorageSharing.IsRecordAreaOf"/>.</para>
/// </summary>
public static class StorageOverlap
{
    /// <summary>True unless the two references are provably disjoint (see the type's contract). Decorations
    /// (reference modification, occurs-depending extent, image views) never change where the storage is, so each
    /// side is judged by the storage underneath; a level-66 RENAMES alias is judged by every leaf it spans.</summary>
    public static bool MayShareStorage(Place a, Place b)
    {
        foreach (var x in StorageItems(a))
            foreach (var y in StorageItems(b))
                if (MayShareStorage(x, y)) return true;
        return false;
    }

    /// <summary>The references one statement reads, asked as a whole whether another may share their storage. A statement's list of
    /// operands has no limit, so each item is held once and an item is compared only with those under its own root: two roots
    /// that name different storage, both pinned, share none.</summary>
    public sealed class Operands
    {
        private readonly Dictionary<Storage, HashSet<DataItem>> _byStorage = [];
        private readonly Dictionary<DataItem, bool> _answers = new(ReferenceEqualityComparer.Instance);
        private readonly bool _any;
        private readonly bool _unpinned;

        /// <summary>The storage of <paramref name="places"/>.</summary>
        public Operands(IEnumerable<Place> places)
        {
            foreach (var item in places.SelectMany(StorageItems))
            {
                var root = PathFromRoot(item)[0];
                _any |= !item.IsCompilerTemp;
                _unpinned |= !item.IsCompilerTemp && IsUnpinned(root);
                if (!_byStorage.TryGetValue(StorageOf(root), out var items)) _byStorage[StorageOf(root)] = items = new(ReferenceEqualityComparer.Instance);
                items.Add(item);
            }
        }

        /// <summary>Whether <paramref name="place"/> may share storage with one of the references (<see cref="StorageOverlap.MayShareStorage(Place, Place)"/>).</summary>
        public bool MayShareStorage(Place place) => StorageItems(place).Any(item =>
        {
            if (!_answers.TryGetValue(item, out bool answer)) _answers[item] = answer = Shares(item);
            return answer;
        });

        private bool Shares(DataItem item)
        {
            var root = PathFromRoot(item)[0];
            if (!item.IsCompilerTemp && (_unpinned || (_any && IsUnpinned(root)))) return true;
            return _byStorage.TryGetValue(StorageOf(root), out var near) && near.Any(other => StorageOverlap.MayShareStorage(item, other));
        }
    }

    private static IEnumerable<DataItem> StorageItems(Place place)
    {
        var core = place.Undecorated;
        if (core is not RenamesPlace renames)
        {
            yield return core.Item;
            yield break;
        }
        foreach (var leaf in renames.Leaves)
            foreach (var item in StorageItems(leaf))
                yield return item;
    }

    private static bool MayShareStorage(DataItem a, DataItem b)
    {
        if (a.IsCompilerTemp || b.IsCompilerTemp) return ReferenceEquals(a, b);
        var pathA = PathFromRoot(a);
        var pathB = PathFromRoot(b);
        if (IsUnpinned(pathA[0]) || IsUnpinned(pathB[0])) return true;

        // Walk the two root-to-item paths while they name the same storage (an item and whatever redefines it name
        // one storage area, and so do two descriptions of one external record). `crossed` records that the shared prefix was reached through another description: below it
        // two different children may sit anywhere over one another, which the declarations alone cannot rule out.
        int i = 0;
        bool crossed = false;
        while (i < pathA.Count && i < pathB.Count && StorageOf(pathA[i]) == StorageOf(pathB[i]))
        {
            crossed |= !ReferenceEquals(pathA[i], pathB[i]);
            i++;
        }
        // One path ends inside the other: the item contains (or is) the other, they overlap.
        if (i == pathA.Count || i == pathB.Count) return true;
        // They parted at siblings (distinct storage under one parent): disjoint unless the parent was described twice.
        return crossed;
    }

    /// <summary>The item's chain from its 01/77 root down to itself.</summary>
    private static List<DataItem> PathFromRoot(DataItem item)
    {
        var path = new List<DataItem>();
        for (var x = item; x is not null; x = x.Parent) path.Add(x);
        path.Reverse();
        return path;
    }

    /// <summary>The item whose storage this one occupies: itself, or the original at the end of its REDEFINES chain
    /// (SR11, the target may itself be a redefiner; the file section's implicit redefinitions are in the chain too).</summary>
    private static DataItem Base(DataItem item)
    {
        while (item.RedefinesTarget is { } target) item = target;
        return item;
    }

    /// <summary>The storage of an item, as an identity: the original at the end of the redefinitions, or the externalized name of the external record or file.</summary>
    private readonly record struct Storage(DataItem? Item, string? ExternalName)
    {
        public bool Equals(Storage other) => ReferenceEquals(Item, other.Item) && WiseOwl.Cobol.Runtime.Control.ExternalizedNames.Same(ExternalName ?? "", other.ExternalName ?? "");

        public override int GetHashCode() => Item is not null ? System.Runtime.CompilerServices.RuntimeHelpers.GetHashCode(Item)
            : WiseOwl.Cobol.Runtime.Control.ExternalizedNames.Comparer.GetHashCode(ExternalName ?? "");
    }

    /// <summary>The storage <paramref name="item"/> occupies. The records of an external file are one storage, whatever their number and the names a program gives them.</summary>
    private static Storage StorageOf(DataItem item)
    {
        var original = Base(item);
        if (original.Parent is not null || !original.HasExternalAttribute) return new(original, null);
        return new(null, original.RecordOfFile is { IsExternal: true, ExternalName: { } file } ? Runtime.IO.FileRegistryKey.ExternalRecordAreaPrefix + file : original.ExternalizedRecordName());
    }

    /// <summary>A root whose storage no declaration pins: a LINKAGE item (the caller's arguments may alias) or a
    /// BASED item (a pointer places it).</summary>
    private static bool IsUnpinned(DataItem root) => root.IsBased || root.Section == EntrySection.Linkage;
}
