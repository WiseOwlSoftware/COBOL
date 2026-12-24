// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>The group-VALUE positional distributor (P7 Step 9l; ISO §2023:13.18.63): a GROUP-level VALUE
/// initializes the whole area as ONE value of the group's own category, sliced positionally over EVERY physical
/// field of the subtree at compile time — typed members and Tier-B backings alike; a group with no
/// VALUE takes the member-wise composed initializer. Wired by <see cref="DataEmitter"/>.</summary>
internal sealed class GroupValueSlicer(EmitContext ctx, ImageInitializer images)
{
    /// <summary>The initializer a group's §2023:13.18.63.4 GR5 AREA gives it, distributed POSITIONALLY over its subordinate items
    /// at compile time (NC104A `01 MOVE29A VALUE "$123.45". 02 MOVE30 PIC $999.99.`), or null when no area governs it (no
    /// group VALUE, or a recipe other than the initial state) and the members compose one by one
    /// (<see cref="FieldInitializer.ComposedInit"/>). The ONE area rule lives in <see cref="GroupArea.Of(DataItem, AlphabetDef?, AlphabetDef?, Subscripts)"/>, which also says which
    /// UNIT the area is measured in.
    /// <para>⛔ WHEN AN AREA EXISTS THE DISTRIBUTION IS TOTAL. It is taken for every subtree, shared-storage members
    /// included: the member-wise default — each member initialized from its OWN description as though the group carried
    /// no VALUE — would lose the VALUE for EVERY member when a REDEFINES lies anywhere under the group
    /// (`01 G VALUE "ABCD". 05 A PIC X(4). 05 B REDEFINES A PIC X(4).`, or one pair a level down), at every
    /// edition. So every physical field takes its slice: a typed member decodes it, a Tier-B backing
    /// rooted at a member is seeded from it (<see cref="ImageInitializer.BackingSeedOver"/>), and a member it cannot place
    /// is an internal error naming the item — never the member-wise default.</para></summary>
    public EmitExpr? AreaInit(DataItem group, Subscripts subs, SeedRecipe recipe) =>
        recipe is SeedRecipe.InitialState && GroupArea.Of(group, ctx.Data.Configuration.CollatingSequence, ctx.Data.Configuration.NationalCollating, subs) is { } area
            ? area.Bits ? SliceBitInit(group, area, subs.Count) : SliceInit(group, area, subs.Count)
            : null;

    /// <summary>⛔ THE ONE PLACEMENT OF A GROUP'S AREA OVER ITS PHYSICAL FIELDS: what a member that is
    /// NOT a nested record struct makes of the positions under it, or the internal error that names it. It is
    /// asked of every member both slice walks reach, so no member under a group VALUE is ever initialized
    /// without its slice.
    /// <list type="bullet">
    ///   <item>A member that is the canonical of a Tier-B REDEFINES class is stored as the class's ONE string
    ///     backing (<see cref="PhysicalModel"/>): the backing is seeded from the slice by the image lane
    ///     (<see cref="ImageInitializer.BackingSeedOver"/>), padded to the class width. Its redefiners are views
    ///     over that backing and take no slice of their own (the walks skip them).</item>
    ///   <item>A native CHARACTER-FORM numeric leaf decodes its zoned slice to the unscaled value through the one
    ///     <c>ParseDisplay</c> every image read uses — both usages §2023:13.18.60.4 GR7/GR8 name, through
    ///     <see cref="PicInfo.IsCharacterFormNumeric"/>: a national-form numeric's digit characters ARE its
    ///     DISPLAY twin's (design D-N7). §2023:13.18.63.3 SR14 does not screen a NATIONAL group,
    ///     and §2023:13.18.29.3 SR3 admits numeric national leaves under one by name, so that arm is live
    ///     source.</item>
    ///   <item>A string-carried leaf (<see cref="DataItem.IsStringCarrier"/>, the ONE carrier decision) keeps the
    ///     characters (D-N4 identity) — a boolean leaf of a bit group keeps its boolean positions, its own
    ///     carrier.</item>
    ///   <item>Anything else is not a shape conforming source reaches: §2023:13.18.63.3 SR14 makes every item
    ///     under an alphanumeric group carrying a VALUE usage DISPLAY (<c>CheckGroupValueDeclarationsPass</c>,
    ///     COBOL1702), SR3 makes every leaf under a national one usage NATIONAL and SR2 every member of a bit
    ///     group a bit item. So it throws, naming the item — it does not take the member's own default.</item>
    /// </list></summary>
    /// <param name="c">The member.</param>
    /// <param name="slice">The positions of the area over <paramref name="c"/> (one occurrence of it).</param>
    /// <param name="sliceGroup">Composes a NESTED record-struct member from its slice (the caller's own walk:
    /// characters or bits).</param>
    private (string Field, EmitExpr Init) MemberFromSlice(EmitBuilder b, DataItem c, GroupArea slice, Func<DataItem, GroupArea, EmitExpr> sliceGroup)
    {
        if (c.Class is { Tier: RedefinesTier.StringCanonical } cls)
            return (cls.BackingClrName, SeedNodes.Area(b, SeedNodes.StrStore(b, images.BackingSeedOver(c, slice), cls.Width)));
        if (c.IsGroup) return (c.ClrName, sliceGroup(c, slice));
        if (!c.StoreAsImage && c.Pic is { IsCharacterFormNumeric: true })
            return (c.ClrName, SeedNodes.FromInt128(b, b.Call(RuntimeRefs.CobolNum.ParseDisplay, null, SeedNodes.Text(b, slice.Text), ctx.RequiredTree("a seed\'s profile").Places.Profile(c, b.Current)), c.ElementTreeType()));
        if (c.IsStringCarrier)
            return (c.ClrName, SeedNodes.Text(b, slice.Text));
        throw new InvalidOperationException(
            $"the group VALUE area over '{c.CobolName ?? "FILLER"}' cannot be placed in its storage form "
            + "(§2023:13.18.63.4 GR5; §2023:13.18.63.3 SR14 should have refused the entry, COBOL1702) — kb/Work PB5851");
    }

    /// <summary>Whether <paramref name="c"/> is a member a slice walk passes over: a REDEFINING entry overlays its
    /// target's positions (§2023:13.18.44.4 GR1) and occupies none of its own, so it neither takes a slice nor
    /// advances the walk — its storage is its target's field or its class's backing, which the walk seeds from the
    /// same positions. A level-66/88 entry is no storage at all.</summary>
    private static bool TakesNoSlice(DataItem c) => c.RedefinesTargetName is not null || !(c.IsGroup || c.IsElementary);

    /// <summary>Build the composed initializer of the group <paramref name="item"/> from its positional
    /// <paramref name="slice"/> of the group VALUE text — each physical member (and each OCCURS occurrence) takes its
    /// own window, through <see cref="MemberFromSlice"/>.</summary>
    private EmitExpr SliceInit(DataItem item, GroupArea slice, int depth)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var parts = new List<(string Name, EmitExpr Init)>();
        int off = 0;
        foreach (var c in item.Children)
        {
            if (TakesNoSlice(c)) continue;
            int w = c.ImageWidth;
            if (c.Occurs is { } n)
            {
                // One element composed per run of windows that repeat: a figurative fill makes the
                // whole table one run and an ALL literal a periodic one, so the text does not grow with the
                // element count.
                int at = off;
                var runs = TableValueRuns.OfRepeats(n, slice.PeriodFor(w),
                    (a, b) => slice.SameWindow(RecordLayout.OccurrenceAt(at, a - 1, w), RecordLayout.OccurrenceAt(at, b - 1, w), w));
                parts.Add((c.ClrName, OccurrenceRunEmit.Array(b, c.ElementTreeType(), n, runs,
                    o => MemberFromSlice(b, c, slice.Window(RecordLayout.OccurrenceAt(at, o - 1, w), w, ' '), (g, s) => SliceInit(g, s, depth + 1)).Init, depth)));
                off = RecordLayout.OccurrenceAt(off, n, w);
            }
            else
            {
                parts.Add(MemberFromSlice(b, c, slice.Window(off, w, ' '), (g, s) => SliceInit(g, s, depth)));
                off = RecordLayout.Advance(off, w);
            }
        }
        return SeedNodes.RecordOf(b, item.StructName, parts);
    }

    /// <summary>Build the composed initializer of a BIT group from its §2023:13.18.63.4 GR5 area — the group's m
    /// boolean positions — by giving each member the positions §2023:8.5.1.6.3 places it at. The bit twin of
    /// <see cref="SliceInit"/>, and it is a separate walk for exactly one reason: the offsets are BIT offsets
    /// and they are not a running sum of the members' widths.
    ///
    /// <para>⛔ The placement comes from <see cref="BitLayout.StartBitWithin"/>, THE one §2023:8.5.1.6.3 walk. A
    /// private cursor here would be another copy of the placement law and would silently disagree with it
    /// wherever two members are NOT adjacent — a member whose LEVEL NUMBER differs from its predecessor's is
    /// not "immediately following … an item of the same level", so it starts at "the first bit position of the
    /// first available byte" and the bits between are implicit filler, which a sum cannot express (this is the
    /// same reason <see cref="BitLayout.ExtentBits"/> is a cursor walk and not a sum).</para>
    ///
    /// <para>A redefining member overlays its target and occupies no positions of its own (§2023:13.18.44.4 GR1), so
    /// it takes no slice (<see cref="TakesNoSlice"/>); a member that is the canonical of a Tier-B class takes its
    /// slice into the class's backing (<see cref="MemberFromSlice"/>), as it does in <see cref="SliceInit"/>.</para></summary>
    private EmitExpr SliceBitInit(DataItem item, GroupArea area, int depth)
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.GroupRecords);
        var parts = new List<(string Name, EmitExpr Init)>();
        foreach (var c in item.Children)
        {
            if (TakesNoSlice(c)) continue;
            int at = BitLayout.StartBitWithin(item, c);
            // StartBitWithin's documented -1 is an overlay chain it does not model; a non-redefining member is
            // never one, so a -1 here is a member the area cannot be placed over — loud, never the member's default.
            if (at < 0)
                throw new InvalidOperationException(
                    $"the bit group VALUE area of '{item.CobolName ?? "FILLER"}' cannot be placed over '{c.CobolName ?? "FILLER"}' "
                    + "(§2023:13.18.63.4 GR5) — kb/Work PB5851");
            int per = BitLayout.WidthBits(c);
            if (c.Occurs is { } n)
            {
                // ISO §2023:13.18.63.4 GR9 gives EVERY occurrence the value at its own position; the stride is the
                // per-occurrence BIT extent, which is what makes a `PIC 1(4) OCCURS 6` table six sub-byte
                // windows rather than six bytes. ⛔ The stride and the WINDOW WIDTH are two values:
                // §2023:13.18.1.4 GR2 splits them, because an ALIGNED occurrence still occupies only
                // its declared bits but the NEXT one starts at the following byte.
                int stride = BitLayout.StrideBits(c);
                var runs = TableValueRuns.OfRepeats(n, area.PeriodFor(stride),
                    (a, b) => area.SameWindow(RecordLayout.OccurrenceAt(at, a - 1, stride), RecordLayout.OccurrenceAt(at, b - 1, stride), per));
                parts.Add((c.ClrName, OccurrenceRunEmit.Array(b, c.ElementTreeType(), n, runs,
                    o => MemberFromSlice(b, c, BitWindow(area, RecordLayout.OccurrenceAt(at, o - 1, stride), per), (g, s) => SliceBitInit(g, s, depth + 1)).Init, depth)));
            }
            else
            {
                parts.Add(MemberFromSlice(b, c, BitWindow(area, at, per), (g, s) => SliceBitInit(g, s, depth)));
            }
        }
        // ⛔ THE IMPLICIT FILLER IS PART OF THE AREA THE VALUE INITIALIZES (§2023:13.18.63.4 GR5 — "the group area is initialized
        // without consideration for the individual elementary or group items contained within this group"): each stored
        // filler takes the positions the area holds where it lies, the compile-time twin of what FromBits stores into
        // it.
        foreach (var filler in BitLayout.FillersOf(item))
        {
            if (filler.Kind is BitFillerKind.RunTail)
            {
                parts.Add((filler.ClrName, SeedNodes.Text(b, BitWindow(area, filler.StartBit, filler.Bits).Text)));
                continue;
            }
            // The pads between the occurrences of a strided table: one gap after another, composed once per run of gaps
            // that repeat so the text does not grow with the occurrence count.
            var table = filler.Subject;
            int n = table.Occurs!.Value, per = BitLayout.WidthBits(table), stride = BitLayout.StrideBits(table), pad = stride - per;
            int first = filler.StartBit;
            var gaps = TableValueRuns.OfRepeats(n - 1, area.PeriodFor(stride),
                (a, b) => area.SameWindow(RecordLayout.OccurrenceAt(first, a - 1, stride), RecordLayout.OccurrenceAt(first, b - 1, stride), pad));
            parts.Add((filler.ClrName, OccurrenceRunEmit.Image(b, gaps,
                o => SeedNodes.Text(b, BitWindow(area, RecordLayout.OccurrenceAt(first, o - 1, stride), pad).Text))));
        }
        return SeedNodes.RecordOf(b, item.StructName, parts);
    }

    /// <summary>One member's window of the area's boolean positions, ZERO-filled past the area's end — the
    /// compile-time twin of <c>CobolBits.Slice</c>, and the same §2023:14.6.8.6 boolean-zero pad
    /// <see cref="GroupArea.Of(DataItem, AlphabetDef?, AlphabetDef?, Subscripts)"/> uses. A window can run past the area only when the group's own extent exceeds the
    /// positions the walk assigns (implicit filler, §2023:8.5.1.6.3), so the fill is filler bits, which
    /// §2023:13.18.63's all-zero boolean initial state makes zeros.</summary>
    private static GroupArea BitWindow(GroupArea area, int at, int count) => area.Window(at, count, '0');
}

/// <summary>A group-VALUE area as an emit-tree expression.</summary>
internal static class GroupAreaEmit
{
    /// <summary>The area as a C# string expression: the head, then the unit repeated at run time
    /// (<c>CobolString.Repeat</c>), then the unit's partial tail.</summary>
    public static EmitExpr Expression(this GroupArea area, EmitBuilder b)
    {
        int rest = area.Width - area.Head.Length, reps = rest / area.Unit.Length, part = rest % area.Unit.Length;
        var parts = new List<EmitExpr>();
        if (area.Head.Length > 0) parts.Add(SeedNodes.Text(b, area.Head));
        if (reps > 0) parts.Add(reps == 1 ? SeedNodes.Text(b, area.Unit) : SeedNodes.Repeat(b, SeedNodes.Text(b, area.Unit), reps));
        if (part > 0) parts.Add(SeedNodes.Text(b, area.Unit[..part]));
        return SeedNodes.Concat(b, parts);
    }
}
