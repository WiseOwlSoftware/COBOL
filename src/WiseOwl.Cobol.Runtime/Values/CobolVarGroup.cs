// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ACTIVATION-BOUNDARY CARRIER OF A VARIABLE-LENGTH GROUP (ISO §2023:8.5.1.12; kb/Work PB204).
/// <para>A fixed-length group crosses a CALL / INVOKE boundary as ONE string — its record image — because
/// §2023:14.2.3 GR8: the formal "occupies the same storage area as the argument" and that storage has a fixed
/// window. A VARIABLE-LENGTH group has no such window, so a flat string cannot be inverted: the receiver
/// cannot tell where a dynamic member's content ends and the next fixed member begins. This carrier is the
/// §2023:8.5.1.12 model made into a wire form, and nothing more:</para>
/// <list type="bullet">
/// <item><see cref="Fixed"/> — the group's image with every variable-length component contributing NOTHING.
/// §2023:8.5.1.12.3 says "all dynamic-length elementary items are considered to be of zero length" and makes a
/// matched dynamic-capacity table "the length of a single element", which is exactly the byte accounting under
/// which compatible groups have the SAME relative positions. So both sides lay this string out identically as
/// far as their fixed material agrees, and any tail difference is the §2023:14.8.2.2 rule-1 size latitude, absorbed
/// by the ordinary width window.</item>
/// <item><see cref="Dynamic"/> — each variable-length component's CURRENT content, in declaration order:
/// a dynamic-length elementary item's characters, a dynamic-capacity table's occurrences concatenated at its
/// current capacity. §2023:8.5.1.12.2's positional correspondence puts the two sides' components in the same order,
/// one for one, which is why an ordinal array is a faithful carrier and not an encoding trick. The receiving
/// table recovers its capacity by dividing by its own element width — legitimate because §2023:8.5.1.12.3 makes
/// corresponding tables match only when "the byte length of their elements is equal".</item>
/// </list>
/// <para>NESTING is flattened by the emitted composer, because §2023:8.5.1.12 is stated over relative byte positions
/// and is blind to the declaration tree: a nested variable-length group contributes its own fixed run and its
/// own dynamic components inline, and <see cref="Slice"/> hands it back exactly that window on the way in.</para>
/// <para>⛔ ONE SHAPE IS NOT FLATTENED — A DYNAMIC-CAPACITY TABLE WHOSE ELEMENTS ARE THEMSELVES VARIABLE-LENGTH GROUPS
/// (kb/Work PB2496). Its occurrence count is a run-time quantity and each occurrence holds components of its own, so
/// splicing the occurrences' components into this list would make the ordinal of every LATER component depend on the
/// table's current capacity, and the positional correspondence the ordinal list rests on would be lost. The table is
/// ONE component, and its occurrences' own carriers ride beside it in <see cref="Elements"/>: §2023:14.6.9.2 moves it
/// "Correspondingly numbered elements … according to the rules of the MOVE statement" (each occurrence a group MOVE
/// of its own) and §2023:14.6.9.3 compares it element by element, so the element carriers are exactly what both
/// operations take.</para>
/// <para>⛔ NOT a general-purpose serializer, and never persisted: it exists only between the argument
/// evaluation and the formal's copy-in (and back at the copy-out), the same lifetime the string image has.</para>
/// </summary>
/// <param name="Fixed">The group's image with the variable-length components collapsed to zero width.</param>
/// <param name="Dynamic">Each variable-length component's current content, in declaration order. A NESTED component
/// (one with <see cref="Elements"/>) has no character content of its own and holds the empty string.</param>
/// <param name="Elements">Null when no component is nested; otherwise one entry per component of
/// <paramref name="Dynamic"/>: for a dynamic-capacity table of variable-length group elements, its occurrences' own
/// carriers in occurrence order up to its current capacity, and null for every other component.</param>
/// <param name="Created">Null unless the carrier describes STORAGE; otherwise one entry per component of
/// <paramref name="Dynamic"/>: for a dynamic-capacity table with the INITIALIZED phrase, the element a statement creates in
/// it at a 1-based occurrence number (its <c>CobolDynTable</c>'s creation seed, §2023:8.5.1.9.5's INITIALIZED default) as a
/// carrier in the table's ELEMENT shape, and null for every other component (kb/Work PB2690) — a table without the phrase
/// included, whose created content §2023:8.5.1.9.5 leaves undefined (<c>CobolDynTable.CreatedAs</c>). The storage builders state
/// it (the emitted <c>AsVarImage</c>, <c>StorageCell.VarGroupAt</c>) and the structural rebuilds of the same storage keep
/// it (<see cref="Slice"/>, <see cref="Concat"/>, <see cref="SplitTail"/>, <see cref="JoinTail"/>); a conversion's result
/// (<see cref="VarGroupConversion.Reshape"/>, <see cref="VarGroupConversion.Overlay"/>) is a value and states none. The builders state it only for a BY
/// REFERENCE crossing (their <c>byReference</c> argument), never for a MOVE's sender or a BY CONTENT copy, so the carrier
/// itself says which it is: <see cref="VarGroupConversion.Reshape"/> shows a storage table's occurrences past its capacity as they would be
/// created, and <see cref="VarGroupConversion.Overlay"/> creates the ones the callee stored into from it.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record CobolVarGroup([property: GeneratedCodeCallable] string Fixed, [property: GeneratedCodeCallable] string[] Dynamic, [property: GeneratedCodeCallable] CobolVarGroup[]?[]? Elements = null,
    Func<int, CobolVarGroup>?[]? Created = null)
{
    /// <summary>The empty carrier — an absent / OMITTED argument's value (ISO §2023:14.9.4.4 GR11 hands out a
    /// carrier whose accessors raise; this is the shape those accessors return when checking is off).</summary>
    [GeneratedCodeCallable]
    public static readonly CobolVarGroup Empty = new("", []);

    /// <summary>Component <paramref name="i"/>, or the zero-length string when the sending side carried fewer
    /// components than this side declares. A SHORTER sender is the §2023:14.8.2.2 rule-1 direction the standard
    /// permits (the formal may be described with fewer bytes than the argument, and the reverse is diagnosed at
    /// bind), so a missing component is a zero-length value, never an index fault.</summary>
    [GeneratedCodeCallable]
    public string Dyn(int i) => (uint)i < (uint)Dynamic.Length ? Dynamic[i] : "";

    /// <summary>Whether component <paramref name="i"/> was CARRIED at all — distinct from its being carried
    /// EMPTY, and the distinction is normative (kb/Work PB393). ISO §2023:14.9.25.4 GR9b space-fills the receiving
    /// group's excess part, and its step 2 sends a dynamic-capacity table there to §2023:14.6.9.4, where "the current
    /// capacity of the dynamic table is unaffected, and each element of the dynamic table is space-filled" —
    /// whereas a table whose SENDER carried a zero-capacity table is recreated at capacity zero by §2023:14.6.9.2's
    /// "recreates or overwrites the receiving table with a copy of the sending table". Both arrive as a
    /// zero-length component string; only this tells them apart.</summary>
    public bool HasDyn(int i) => (uint)i < (uint)Dynamic.Length;

    /// <summary>Component <paramref name="i"/>'s occurrence carriers when it is a NESTED component — a carried
    /// dynamic-capacity table of variable-length group elements (kb/Work PB2496) — else null.</summary>
    public CobolVarGroup[]? ElementsAt(int i) => Elements is { } e && (uint)i < (uint)e.Length ? e[i] : null;

    /// <summary><see cref="Elements"/> as one entry per component, null for every plain one — what an enclosing group
    /// splices in place when it flattens this carrier into its own (the emitted <c>AsVarImage</c>).</summary>
    [GeneratedCodeCallable]
    public CobolVarGroup[]?[] ElementList => Elements ?? new CobolVarGroup[]?[Dynamic.Length];

    /// <summary>Component <paramref name="i"/>'s element creation (<see cref="Created"/>) when it is a dynamic-capacity
    /// table of storage, else null.</summary>
    public Func<int, CobolVarGroup>? CreatedAt(int i) => Created is { } c && (uint)i < (uint)c.Length ? c[i] : null;

    /// <summary><see cref="Created"/> as one entry per component, null for every other one — what an enclosing group
    /// splices in place beside <see cref="ElementList"/> when it flattens this carrier into its own (the emitted
    /// <c>AsVarImage</c>).</summary>
    [GeneratedCodeCallable]
    public Func<int, CobolVarGroup>?[] CreatedList => Created ?? new Func<int, CobolVarGroup>?[Dynamic.Length];

    /// <summary>⛔ THE OCCURRENCE CARRIERS A NESTED RECEIVER STORES (kb/Work PB2496): component <paramref name="i"/>'s
    /// <see cref="ElementsAt"/>, or the empty list when the component was carried EMPTY (a sender whose table had no
    /// occurrence, §2023:14.6.9.2's recreation at capacity zero). The caller asks <see cref="HasDyn"/> first: an absent
    /// component is §2023:14.6.9.4's space fill. Every carrier of a nested table is built with its occurrence carriers
    /// (the emitted composer, <see cref="VarGroupConversion.Reshape"/>, <see cref="VarGroupConversion.Overlay"/>): a fixed-length group meets one through the
    /// pair's two shapes (<see cref="VarGroupConversion.Reshape"/> over its image, kb/Work PB2690), so a nested component that holds
    /// characters but no occurrence is a carrier built wrongly, never a legal pair.</summary>
    /// <exception cref="InvalidOperationException">The component holds characters and no occurrence carriers.</exception>
    [GeneratedCodeCallable]
    public CobolVarGroup[] ElementCarriersAt(int i) =>
        ElementsAt(i) ?? (Dyn(i).Length == 0 ? [] : throw new InvalidOperationException(
            $"internal error: component {i} of a variable-length group carrier is a table of variable-length elements "
            + "carried as characters, with no occurrence carriers (ISO §2023:14.6.9.2 over §2023:8.5.1.12.3)"));

    // ── THE RECEIVING STORE OF ONE CARRIED COMPONENT (kb/Work PB2746) ─────────────────────────────────────────────
    //
    // A variable-length group receives a carrier in two lanes: a declared group's emitted FromVarImage, and a group of a
    // cell-backed area (StorageCell.StoreVarGroupAt). Both store each component through the operations below, so the
    // receiving rule of a dynamic-length item and the recreate-or-space-fill rule of a dynamic-capacity table are written
    // once, here, and the lanes differ only in where the component lives (a field, or a slot of the cell).

    /// <summary>The content a dynamic-length component receives from component <paramref name="i"/>: replaced and
    /// truncated on the right at <paramref name="maxSize"/>, never padded (ISO §2023:8.5.1.10.4) — or, for a formal's
    /// copy-in (<paramref name="storage"/>, kb/Work PB1937), the whole content, because the formal occupies the
    /// argument's storage (§2023:14.2.3 GR8) and no member LIMIT applies to that store. <paramref name="national"/> decodes
    /// a NATIONAL component's UTF-16BE image to its characters first (<see cref="NationalImage.FromStorage"/>), so
    /// <paramref name="maxSize"/> counts POSITIONS and a store never cuts a position's pair (kb/Work PB3441); a receiver
    /// that holds the image itself (a cell's slot) passes false and its maximum in image characters.</summary>
    [GeneratedCodeCallable]
    public string ReceivedDyn(int i, int maxSize, bool storage, bool national = false)
    {
        string carried = national ? NationalImage.FromStorage(Dyn(i)) : Dyn(i);
        return storage ? carried : CobolDynString.Store(carried, maxSize);
    }

    /// <summary>Store component <paramref name="i"/> into the dynamic-capacity table <paramref name="table"/> of elements
    /// <paramref name="elementWidth"/> image characters wide. A CARRIED component RECREATES the table from its occurrences
    /// (ISO §2023:14.6.9.2; the capacity is the carried length over OUR element width, legitimate because
    /// §2023:8.5.1.12.3 matches corresponding tables only "when the byte length of their elements is equal"). A component
    /// the sender did not carry is in the receiving group's EXCESS part (kb/Work PB393): §2023:14.9.25.4 GR9b sends it to
    /// §2023:14.6.9.4, where "the current capacity of the dynamic table is unaffected, and each element of the dynamic
    /// table is space-filled" — in the element's own <paramref name="unit"/>, so a NATIONAL element holds the national
    /// space (the pair 00, 20), never the byte 0x20 twice, which is U+2020 (kb/Work PB3441). <paramref name="store"/>
    /// distributes one occurrence's image into a freshly seeded element.</summary>
    [GeneratedCodeCallable]
    public void StoreTableComponent<T>(int i, CobolDynTable<T> table, int elementWidth, int unit, Func<T, string, T> store)
    {
        if (HasDyn(i)) table.FromCurrentImage(Dyn(i), elementWidth, store);
        else table.SpaceFillElements(NationalImage.SpacesFor(elementWidth, unit), store);
    }

    /// <summary>Store component <paramref name="i"/> — a NESTED component, a table whose elements are variable-length
    /// groups (kb/Work PB2496) — into <paramref name="table"/>: carried, the table is RECREATED from the sender's
    /// occurrence carriers, each stored into its element by <paramref name="store"/> (§2023:14.6.9.2: "Correspondingly
    /// numbered elements are moved according to the rules of the MOVE statement"), the FROM minimum filled from the empty
    /// carrier; not carried, it is in the GR9b excess part and §2023:14.6.9.4 space-fills each element at an unaffected
    /// capacity — the empty carrier, which GR9b's own steps space-fill.</summary>
    [GeneratedCodeCallable]
    public void StoreGroupTableComponent<T>(int i, CobolDynTable<T> table, Func<T, CobolVarGroup, T> store)
    {
        if (HasDyn(i)) table.Recreate(ElementCarriersAt(i), Empty, store);
        else table.SpaceFillElements(Empty, store);
    }

    /// <summary>The window a NESTED variable-length group occupies inside this carrier:
    /// <paramref name="fixedWidth"/> character positions of <see cref="Fixed"/> starting at
    /// <paramref name="fixedAt"/> (space-padded when the sender's fixed run was shorter — the same store rule
    /// every image distribution uses), and <paramref name="dynCount"/> components starting at
    /// <paramref name="dynAt"/>.</summary>
    [GeneratedCodeCallable]
    public CobolVarGroup Slice(int fixedAt, int fixedWidth, int dynAt, int dynCount)
    {
        string f = CobolString.Store(
            fixedAt >= Fixed.Length ? "" : Fixed[fixedAt..Math.Min(Fixed.Length, fixedAt + fixedWidth)],
            fixedWidth);
        // ⛔ The window carries only what was ACTUALLY carried, never dynCount padded with empties: a nested
        // group must be able to answer <see cref="HasDyn"/> the same way its parent can, or GR9b step 2's
        // §2023:14.6.9.4 space fill degrades into §2023:14.6.9.2's recreate-at-zero one level down (kb/Work PB393).
        var d = new string[Math.Clamp(Dynamic.Length - dynAt, 0, dynCount)];
        for (int k = 0; k < d.Length; k++) d[k] = Dyn(dynAt + k);
        CobolVarGroup[]?[]? e = null;
        if (Elements is not null)
        {
            e = new CobolVarGroup[]?[d.Length];
            for (int k = 0; k < e.Length; k++) e[k] = ElementsAt(dynAt + k);
        }
        Func<int, CobolVarGroup>?[]? c = null;
        if (Created is not null)
        {
            c = new Func<int, CobolVarGroup>?[d.Length];
            for (int k = 0; k < c.Length; k++) c[k] = CreatedAt(dynAt + k);
        }
        return new CobolVarGroup(f, d, e, c);
    }

    /// <summary>The carrier of a fixed-OCCURS table of variable-length group elements (kb/Work PB244): each
    /// occurrence's fixed run and components, in occurrence order — the same flattening a nested scalar group
    /// gets, repeated. §2023:8.5.1.12.2 puts each occurrence's dynamic-length items at their own relative byte
    /// positions, so the multiplicity is the table's compile-time <c>OCCURS</c> count.</summary>
    [GeneratedCodeCallable]
    public static CobolVarGroup Concat(CobolVarGroup[] occurrences)
    {
        var fixedRun = new System.Text.StringBuilder();
        var dyn = new List<string>();
        var elements = new List<CobolVarGroup[]?>();
        var created = new List<Func<int, CobolVarGroup>?>();
        bool nested = false, creates = false;
        foreach (var o in occurrences)
        {
            fixedRun.Append(o.Fixed);
            dyn.AddRange(o.Dynamic);
            for (int k = 0; k < o.Dynamic.Length; k++)
            {
                elements.Add(o.ElementsAt(k));
                created.Add(o.CreatedAt(k));
            }
            nested |= o.Elements is not null;
            creates |= o.Created is not null;
        }
        return new CobolVarGroup(fixedRun.ToString(), [.. dyn], nested ? [.. elements] : null, creates ? [.. created] : null);
    }

    /// <summary>This carrier with the group's TRAILING fixed material cut off the fixed run and appended as one
    /// more variable-length component (kb/Work PB244). The group's OCCURS DEPENDING table is the trailing storage
    /// of its record (§2023:13.18.38.3 SR22) and rides the fixed run of the activation-boundary carrier, where
    /// §2023:14.8.2.2 gives it the maximum length; in a RECORD's contiguous layout it is the last variable-length
    /// component instead, because the record's own length — not a constant — says how many occurrences it holds.
    /// <paramref name="tailAt"/> is where the table starts in the fixed run.</summary>
    public CobolVarGroup SplitTail(int tailAt) =>
        new(CobolString.Store(Fixed, tailAt), [.. Dynamic, Fixed.Length > tailAt ? Fixed[tailAt..] : ""],
            Elements is null ? null : [.. Elements, null], Created is null ? null : [.. Created, null]);

    /// <summary>The inverse of <see cref="SplitTail"/>: the LAST component rejoins the fixed run at
    /// <paramref name="tailAt"/>.</summary>
    public CobolVarGroup JoinTail(int tailAt) =>
        Dynamic.Length == 0 ? this
        : new(CobolString.Store(Fixed, tailAt) + Dynamic[^1], Dynamic[..^1], Elements?[..^1], Created?[..^1]);

    /// <summary>A FIXED-length group's record image as a carrier in its own shape: no components, the whole image its
    /// fixed run.</summary>
    public static CobolVarGroup OfImage(string image) => new(image, []);

    /// <summary>Split a dynamic-capacity table's carried content into its occurrences at
    /// <paramref name="elementWidth"/> character positions each — the read half of the concatenation the
    /// composer emits. A trailing partial occurrence is padded, so a sender whose capacity ended mid-element
    /// (only reachable through the rule-1 size latitude) still yields well-formed elements.</summary>
    [GeneratedCodeCallable]
    public static string[] Occurrences(string content, int elementWidth)
    {
        if (elementWidth <= 0 || content.Length == 0) return [];
        int n = (content.Length + elementWidth - 1) / elementWidth;
        var parts = new string[n];
        for (int k = 0; k < n; k++)
        {
            int at = k * elementWidth;
            parts[k] = CobolString.Store(content[at..Math.Min(content.Length, at + elementWidth)], elementWidth);
        }
        return parts;
    }
}
