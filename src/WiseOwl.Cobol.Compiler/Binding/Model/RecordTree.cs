// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The walks of the record tree (<see cref="DataItem.Children"/>): the items under a group in storage order, and the questions a walk
/// answers about a group — whether it holds a variable-length item, an OCCURS DEPENDING table, or an entry whose description was refused.</summary>
public static class RecordTree
{
    /// <summary>Every item under <paramref name="group"/>, depth first in declaration (storage) order.</summary>
    public static IEnumerable<DataItem> DescendantsOf(DataItem group)
    {
        // An explicit stack, never a recursive iterator: that hands every item up through one MoveNext per level above it
        // and allocates an iterator per group (the parse-tree twin is ParseTreeWalk).
        var pending = new Stack<DataItem>();
        PushChildren(pending, group);
        while (pending.Count > 0)
        {
            var next = pending.Pop();
            yield return next;
            PushChildren(pending, next);
        }
    }

    /// <summary>⛔ THE ITEMS A GROUP ITEM IS COMPOSED OF, as a rule worded over a group's subordinate or elementary items reads
    /// them — a level-66 alias included, which <see cref="DescendantsOf"/> cannot answer because the alias rides
    /// <see cref="DataItem.Renames66"/> and has no <see cref="DataItem.Children"/>. A no-THROUGH alias has all of data-name-2's attributes
    /// (§1985:VI.5.11.4 GR2, §2023:13.18.45.4 GR1), so its items are data-name-2's; a THROUGH alias "is a group item which
    /// includes all elementary items starting with data-name-2 … and concluding with data-name-3" (§1985:VI.5.11.4 GR1,
    /// §2023:13.18.45.4 GR2), so its items are <see cref="RenamesInfo.IncludedElementaryItems"/>; any other item's are its
    /// descendants. Asked of the identity half (<c>Place.DenotedItem</c>) or the attributes half (<c>Place.Item</c>) alike,
    /// it gives one answer, so a rule over group members cannot let an alias through (a no-THROUGH
    /// alias of a signed group cannot escape the 1985 NUMERIC bar).</summary>
    public static IEnumerable<DataItem> SubordinatesOf(DataItem group) => group.Renames switch
    {
        { IsAlias: true, From: { } renamed } => DescendantsOf(renamed),
        { IsAlias: false } span => span.IncludedElementaryItems,
        _ => DescendantsOf(group),
    };

    /// <summary>The elementary leaves of <paramref name="item"/> (itself when elementary), in source order: an elementary
    /// item ends the walk down its branch. A static of the item, not of a binder, so a pass reads it
    /// without a DataBinder.</summary>
    public static IEnumerable<DataItem> LeavesOf(DataItem item)
    {
        // An explicit stack, never a recursive iterator, as in DescendantsOf.
        var pending = new Stack<DataItem>();
        pending.Push(item);
        while (pending.Count > 0)
        {
            var next = pending.Pop();
            if (next.IsElementary) yield return next;
            else PushChildren(pending, next);
        }
    }

    /// <summary><paramref name="item"/> itself, then every item under it (<see cref="DescendantsOf"/>) — the pre-order of its tree.</summary>
    public static IEnumerable<DataItem> SelfAndDescendantsOf(DataItem item)
    {
        yield return item;
        foreach (var d in DescendantsOf(item)) yield return d;
    }

    /// <summary>⛔ EVERY DATA ITEM OF <paramref name="item"/>'S TREE A DATA-NAME CAN REFERENCE: <see cref="SelfAndDescendantsOf"/>
    /// with each item's level-66 entries after it. A level-66 entry is a data item of its own — "all of the
    /// data attributes of data-name-2 become the data attributes for data-name-1" (§1985:VI.5.11.4 GR2; §2002:13.16.43.3 GR1 and
    /// §2023:13.18.45.4 GR1 add its storage) — so a clause that may name a data item may name it, but it rides <see cref="DataItem.Renames66"/>, not
    /// <see cref="DataItem.Children"/>, and a walk of the storage tree never meets it. A set of items a reference can resolve to is
    /// this walk, never the storage walk.</summary>
    public static IEnumerable<DataItem> SelfDescendantsAndAliasesOf(DataItem item)
    {
        foreach (var d in SelfAndDescendantsOf(item))
        {
            yield return d;
            foreach (var alias in d.Renames66) yield return alias;
        }
    }

    private static void PushChildren(Stack<DataItem> pending, DataItem item)
    {
        for (int i = item.Children.Count - 1; i >= 0; i--) pending.Push(item.Children[i]);
    }

    /// <summary>An OCCURS DEPENDING table whose elements are variable-length groups, at any depth beneath
    /// <paramref name="g"/> (the one walk, <see cref="OdoTableBeneath"/>): a record of this shape needs a count source to be read back
    /// when it does not state its own (<c>PlaceTree.WriteVarGroupContiguous</c>).</summary>
    internal static bool HasOdoTableOfVariableLengthElements(DataItem g) =>
        OdoTableBeneath(g) is { IsGroup: true } table && HasVariableLengthSubordinate(table);

    /// <summary>The OCCURS DEPENDING table that is <paramref name="c"/> itself or lies beneath it (<see cref="OdoTableBeneath"/>),
    /// or null.</summary>
    internal static DataItem? OdoTableOnOrBeneath(DataItem c) =>
        c.OccursSpec?.DependingOperand is not null ? c : OdoTableBeneath(c);

    /// <summary>⛔ THE ONE WALK TO THE OCCURS DEPENDING TABLE BENEATH A GROUP: the first occurs-depending table
    /// among <paramref name="g"/>'s STRICT subordinates in the order written, REDEFINES subtrees aside, or null; every other
    /// question about it (<see cref="OdoTableOnOrBeneath"/>, <see cref="HasOdoBeneath"/>, <see cref="HasOdoOnOrBeneath"/>) is
    /// this walk. A first match is exact: §2023:13.18.38.3 SR22 lets an occurs-depending subject be followed within its record only
    /// by entries subordinate to it, so at most one such table lies on any group's chain and it is the TRAILING storage of every
    /// group that contains it — the fact the current-extent composer's character-prefix law and <c>OdoModel.GeometryOf</c> rest on.
    /// A redefinition is skipped because §2023:13.18.44.3 SR5 refuses an occurs-depending table in either the original definition
    /// or the redefinition (COBOL0855), so on a program that compiles no table lies there. Three more walks once answered this —
    /// two of them stepped into a redefinition and this one did not, so one record had two answers.</summary>
    internal static DataItem? OdoTableBeneath(DataItem g)
    {
        if (!g.IsGroup) return null;
        foreach (var m in g.StorageChildren)
            if (OdoTableOnOrBeneath(m) is { } table) return table;
        return null;
    }

    /// <summary>§2023:8.5.1.12 — a variable-length group has a dynamic-length elementary item or a dynamic-capacity table
    /// as a subordinate (at any depth). THE one walk (it lives here, not in the reference resolver, so the
    /// model-layer readers — this class, <see cref="FileModel"/>, <see cref="RecordLayout"/> — never ask a binder type).</summary>
    internal static bool HasVariableLengthSubordinate(DataItem group)
    {
        foreach (var c in group.Children)
            if (c.IsDynamicLength || c.IsDynamicTable || (c.IsGroup && HasVariableLengthSubordinate(c))) return true;
        return false;
    }

    /// <summary>⛔ THE ONE "was a description in this item refused?" walk: <paramref name="item"/> or an entry subordinate to it
    /// (at any depth) is bound as the recovery profile a refused PICTURE or USAGE leaves (<see cref="PicInfo.IsRecovery"/>).
    /// Such an item has no size the program declared — the profile's length is a storage placeholder, one position when the
    /// PICTURE gave nothing usable (<c>PIC X(0)</c>, a PICTURE past the implementor's limit) — and a group that contains one
    /// has none either, so every rule that measures a size (a reference modification's range, a VALUE literal against its
    /// group, a REDEFINES storage area, a STRING pointer's capacity, the sizes of an external record) stands down for it: the
    /// refusal at the entry is the one diagnostic (kb/Work PB7383).</summary>
    internal static bool HasRefusedDescription(DataItem item)
    {
        if (item.DescriptionRefused || item.Pic is { IsRecovery: true }) return true;
        if (item.Renames is not null) return SubordinatesOf(item).Any(static i => i.Pic is { IsRecovery: true });   // a RENAMES entry's items are the renamed ones
        foreach (var c in item.Children)
            if (HasRefusedDescription(c)) return true;
        return false;
    }

    /// <summary>Does the storage area <paramref name="members"/> share hold an entry whose description was refused? Such an area
    /// has no layout to judge, so each report that an area cannot be laid out — a file's record area, a file record, an EXTERNAL
    /// record's or a BASED item's cell — asks this first and leaves the refusal at the entry as the one diagnostic
    /// (<see cref="HasRefusedDescription"/>; kb/Work PB8596). The area stays without storage, and a reference to it finds the
    /// refused entry (<c>EditionContext.IsEntryRefusalReported</c>).</summary>
    internal static bool AreaHasRefusedDescription(IEnumerable<DataItem> members) => members.Any(HasRefusedDescription);

    /// <summary>An OCCURS DEPENDING clause on <paramref name="c"/> itself or any subordinate — the shape the
    /// current-extent composer must classify (see <see cref="ImageCapability.extension(DataItem).CurrentExtentImageCapable"/>). The composer screens
    /// MEMBERS, where the clause may sit on the member itself; <see cref="HasOdoBeneath"/> is the question about a
    /// group's own subordinates.</summary>
    internal static bool HasOdoOnOrBeneath(DataItem c) => OdoTableOnOrBeneath(c) is not null;

    /// <summary>An OCCURS DEPENDING clause on a SUBORDINATE of <paramref name="g"/> at any depth, REDEFINES subtrees
    /// aside - NOT on <paramref name="g"/> itself. Its extent varies at run time (§2023:8.5.1.8), so a group struct whose
    /// subordinates hold one takes the table's current count (<c>__odo</c>) in its current-extent methods; a group
    /// that is itself the table (a struct of one OCCURRENCE) does not. THE one definition (the intrinsic binder's
    /// LENGTH builder asks it too), over the one walk <see cref="OdoTableBeneath"/>.</summary>
    internal static bool HasOdoBeneath(DataItem g) => OdoTableBeneath(g) is not null;
}
