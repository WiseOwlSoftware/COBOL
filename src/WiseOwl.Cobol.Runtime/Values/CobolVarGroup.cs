// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// The activation-boundary carrier of a variable-length group (ISO §2023:8.5.1.12).
/// <para>A fixed-length group crosses a CALL / INVOKE boundary as one string (its record image) because
/// §2023:14.2.3 GR8: the formal "occupies the same storage area as the argument" and that storage has a fixed
/// window. A variable-length group has no such window, so a flat string cannot be inverted: the receiver
/// cannot tell where a dynamic member's content ends and the next fixed member begins. This carrier is the
/// §2023:8.5.1.12 model made into a wire form, and nothing more:</para>
/// <list type="bullet">
/// <item><see cref="Fixed"/>, the group's image with every variable-length component contributing nothing.
/// §2023:8.5.1.12.3 says "all dynamic-length elementary items are considered to be of zero length" and makes a
/// matched dynamic-capacity table "the length of a single element", which is exactly the byte accounting under
/// which compatible groups have the same relative positions. So both sides lay this string out identically as
/// far as their fixed material agrees, and any tail difference is the §2023:14.8.2.2 rule-1 size latitude, absorbed
/// by the ordinary width window.</item>
/// <item><see cref="Components"/>, each variable-length component's current content, in declaration order:
/// a dynamic-length elementary item's characters, a dynamic-capacity table's occurrences concatenated at its
/// current capacity. §2023:8.5.1.12.2's positional correspondence puts the two sides' components in the same order,
/// one for one, which is why an ordinal array is a faithful carrier and not an encoding trick. The receiving
/// table recovers its capacity by dividing by its own element width, legitimate because §2023:8.5.1.12.3 makes
/// corresponding tables match only when "the byte length of their elements is equal".</item>
/// </list>
/// <para>Nesting is flattened by the emitted composer, because §2023:8.5.1.12 is stated over relative byte positions
/// and is blind to the declaration tree: a nested variable-length group contributes its own fixed run and its
/// own dynamic components inline, and <see cref="Slice"/> hands it back exactly that window on the way in.</para>
/// <para>One shape is not flattened: a dynamic-capacity table whose elements are themselves variable-length groups.
/// Its occurrence count is a run-time quantity and each occurrence holds components of its own, so
/// splicing the occurrences' components into this list would make the ordinal of every later component depend on the
/// table's current capacity, and the positional correspondence the ordinal list rests on would be lost. The table is
/// one component, and its occurrences' own carriers ride beside it in its <see cref="VarComponent.Elements"/>: §2023:14.6.9.2 moves it
/// "Correspondingly numbered elements … according to the rules of the MOVE statement" (each occurrence a group MOVE
/// of its own) and §2023:14.6.9.3 compares it element by element, so the element carriers are exactly what both
/// operations take.</para>
/// <para>It is not a general-purpose serializer, and is never persisted: it exists only between the argument
/// evaluation and the formal's copy-in (and back at the copy-out), the same lifetime the string image has.</para>
/// </summary>
/// <param name="Fixed">The group's image with the variable-length components collapsed to zero width.</param>
/// <param name="Components">Each variable-length component, in declaration order (<see cref="VarComponent"/>): its current
/// content, and for a dynamic-capacity table of variable-length group elements its occurrences' own carriers, and for a
/// table of storage the element a statement creates in it. One list, so a structural operation (<see cref="Slice"/>,
/// <see cref="Concat"/>, <see cref="SplitTail"/>, <see cref="JoinTail"/>) moves every fact of a component together and a
/// fact added to <see cref="VarComponent"/> rides each of them without a change.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed record CobolVarGroup([property: GeneratedCodeCallable] string Fixed, [property: GeneratedCodeCallable] VarComponent[] Components)
{
    /// <summary>The empty carrier: an absent / OMITTED argument's value (ISO §2023:14.9.4.4 GR11 hands out a
    /// carrier whose accessors raise; this is the shape those accessors return when checking is off).</summary>
    [GeneratedCodeCallable]
    public static readonly CobolVarGroup Empty = new("", []);

    /// <summary>Component <paramref name="i"/>, or the zero-length string when the sending side carried fewer
    /// components than this side declares. A shorter sender is the §2023:14.8.2.2 rule-1 direction the standard
    /// permits (the formal may be described with fewer bytes than the argument, and the reverse is diagnosed at
    /// bind), so a missing component is a zero-length value, never an index fault.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    [GeneratedCodeCallable]
    public string Dyn(int i) => (uint)i < (uint)Components.Length ? Components[i].Content : "";

    /// <summary>Whether component <paramref name="i"/> was carried at all: distinct from its being carried
    /// empty, and the distinction is normative. ISO §2023:14.9.25.4 GR9b space-fills the receiving
    /// group's excess part, and its step 2 sends a dynamic-capacity table there to §2023:14.6.9.4, where "the current
    /// capacity of the dynamic table is unaffected, and each element of the dynamic table is space-filled",
    /// whereas a table whose sender carried a zero-capacity table is recreated at capacity zero by §2023:14.6.9.2's
    /// "recreates or overwrites the receiving table with a copy of the sending table". Both arrive as a
    /// zero-length component string; only this tells them apart.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    public bool HasDyn(int i) => (uint)i < (uint)Components.Length && !Components[i].Absent;

    /// <summary>The occurrences in use of the group's OCCURS DEPENDING table, stated when its occurrences share bytes
    /// (<see cref="GroupAtom.Packed"/>), for the length of the image then does not tell them (one occurrence and two of 4 bits are one byte each); null
    /// otherwise.</summary>
    internal int? TableOccurrences { get; private init; }

    /// <summary>This carrier, the DEPENDING operand's value stated (§2023:14.6.9.1).</summary>
    /// <param name="occurrences">The number of occurrences the DEPENDING operand gives.</param>
    [GeneratedCodeCallable]
    public CobolVarGroup WithOccurrences(int occurrences) => this with { TableOccurrences = occurrences };

    /// <summary>The space-filled element of the receiving table at component <paramref name="i"/> (<see cref="VarComponent.Blank"/>), or null.</summary>
    private CobolVarGroup? BlankAt(int i) => (uint)i < (uint)Components.Length ? Components[i].Blank : null;

    /// <summary>Component <paramref name="i"/>'s occurrence carriers when it is a nested component (a carried
    /// dynamic-capacity table of variable-length group elements) else null.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    public CobolVarGroup[]? ElementsAt(int i) => HasDyn(i) ? Components[i].Elements : null;

    /// <summary>Component <paramref name="i"/>'s element creation (<see cref="VarComponent.Created"/>) when it is a
    /// dynamic-capacity table of storage, else null.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    public Func<int, CobolVarGroup>? CreatedAt(int i) => HasDyn(i) ? Components[i].Created : null;

    /// <summary>The components of a host record's carrier: <paramref name="count"/> fresh components for
    /// the emitted <c>__Var</c> of a published record to land its members into, the write-back's own
    /// (<paramref name="written"/>, the carrier the record last read) when it carried exactly that many, so a component no
    /// member presents (FILLER) keeps what was read, else each carried empty. A value: no component states a creation.</summary>
    /// <param name="written">The carrier the record last read, or null when it read none.</param>
    /// <param name="count">The number of components the record has.</param>
    [GeneratedCodeCallable]
    public static VarComponent[] ValueComponents(CobolVarGroup? written, int count)
    {
        var components = new VarComponent[count];
        if (written?.Components is { } carried && carried.Length == count)
            for (int k = 0; k < count; k++) components[k] = carried[k] with { Created = null };
        else Array.Fill(components, VarComponent.EmptyContent);
        return components;
    }

    /// <summary>The occurrence carriers a nested receiver stores: component <paramref name="i"/>'s
    /// <see cref="ElementsAt"/>, or the empty list when the component was carried empty (a sender whose table had no
    /// occurrence, §2023:14.6.9.2's recreation at capacity zero). The caller asks <see cref="HasDyn"/> first: an absent
    /// component is §2023:14.6.9.4's space fill. Every carrier of a nested table is built with its occurrence carriers
    /// (the emitted composer, <see cref="VarGroupConversion.Reshape"/>, <see cref="VarGroupConversion.Overlay"/>): a fixed-length group meets one through the
    /// pair's two shapes (<see cref="VarGroupConversion.Reshape"/> over its image), so a nested component that holds
    /// characters but no occurrence is a carrier built wrongly, never a legal pair.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    /// <exception cref="InvalidOperationException">The component holds characters and no occurrence carriers.</exception>
    [GeneratedCodeCallable]
    public CobolVarGroup[] ElementCarriersAt(int i) =>
        ElementsAt(i) ?? (Dyn(i).Length == 0 ? [] : throw new InvalidOperationException(
            $"internal error: component {i} of a variable-length group carrier is a table of variable-length elements "
            + "carried as characters, with no occurrence carriers (ISO §2023:14.6.9.2 over §2023:8.5.1.12.3)"));

    // ── The receiving store of one carried component ─────────────────────────────────────────────
    //
    // A variable-length group receives a carrier in two lanes: a declared group's emitted FromVarImage, and a group of a
    // cell-backed area (StorageCell.StoreVarGroupAt). Both store each component through the operations below, so the
    // receiving rule of a dynamic-length item and the recreate-or-space-fill rule of a dynamic-capacity table are written
    // once, here, and the lanes differ only in where the component lives (a field, or a slot of the cell).

    /// <summary>The content a dynamic-length component receives from component <paramref name="i"/>: replaced and
    /// truncated on the right at <paramref name="maxSize"/>, never padded (ISO §2023:8.5.1.10.4), or, for a formal's
    /// copy-in (<paramref name="storage"/>), the whole content, because the formal occupies the
    /// argument's storage (§2023:14.2.3 GR8) and no member LIMIT applies to that store. <paramref name="national"/> decodes
    /// a national component's UTF-16BE image to its characters first (<see cref="NationalImage.FromStorage"/>), so
    /// <paramref name="maxSize"/> counts positions and a store never cuts a position's pair; a receiver
    /// that holds the image itself (a cell's slot) passes false and its maximum in image characters.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    /// <param name="maxSize">The maximum size of the receiving item in character positions.</param>
    /// <param name="storage">Whether the receiver is a formal parameter that occupies the argument's storage, so nothing is
    /// cut.</param>
    /// <param name="national">Whether the receiving item is of usage national.</param>
    [GeneratedCodeCallable]
    public string ReceivedDyn(int i, int maxSize, bool storage, bool national = false)
    {
        string carried = national ? NationalImage.FromStorage(Dyn(i)) : Dyn(i);
        return storage ? carried : CobolDynString.Store(carried, maxSize);
    }

    /// <summary>Store component <paramref name="i"/> into the dynamic-capacity table <paramref name="table"/> of elements
    /// <paramref name="elementWidth"/> image characters wide. A carried component recreates the table from its occurrences
    /// (ISO §2023:14.6.9.2; the capacity is the carried length over OUR element width, legitimate because
    /// §2023:8.5.1.12.3 matches corresponding tables only "when the byte length of their elements is equal"). A component
    /// the sender did not carry is in the receiving group's excess part: §2023:14.9.25.4 GR9b sends it to
    /// §2023:14.6.9.4, where "the current capacity of the dynamic table is unaffected, and each element of the dynamic
    /// table is space-filled". Those elements and the ones a recreation adds up to the minimum capacity are filled
    /// in the element's own <paramref name="unit"/>, so a national element holds the national
    /// space (the pair 00, 20), never the byte 0x20 twice, which is U+2020. <paramref name="store"/>
    /// distributes one occurrence's image into a freshly seeded element.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    /// <param name="table">The receiving table, whose capacity changes with the content.</param>
    /// <param name="elementWidth">The size of one element in image characters.</param>
    /// <param name="unit">The number of image characters one character position of an element takes: 1, or 2 for a national
    /// one.</param>
    /// <param name="store">Stores one occurrence into an element and gives the element back.</param>
    [GeneratedCodeCallable]
    public void StoreTableComponent<T>(int i, CobolDynTable<T> table, int elementWidth, int unit, Func<T, string, T> store)
    {
        string blank = BlankAt(i)?.Fixed ?? NationalImage.SpacesFor(elementWidth, unit);
        if (HasDyn(i)) table.FromCurrentImage(Dyn(i), elementWidth, blank, store);
        else table.SpaceFillElements(blank, store);
    }

    /// <summary>Store component <paramref name="i"/> (a nested component, a table whose elements are variable-length
    /// groups) into <paramref name="table"/>: carried, the table is recreated from the sender's
    /// occurrence carriers, each stored into its element by <paramref name="store"/> (§2023:14.6.9.2: "Correspondingly
    /// numbered elements are moved according to the rules of the MOVE statement"), the FROM minimum filled from the space-filled
    /// element; not carried, it is in the GR9b excess part and §2023:14.6.9.4 space-fills each element at an unaffected
    /// capacity. The space-filled element is <see cref="VarComponent.Blank"/>, or the empty carrier, every position of which is
    /// stored as a space.</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    /// <param name="table">The receiving table, whose capacity changes with the content.</param>
    /// <param name="store">Stores one occurrence into an element and gives the element back.</param>
    [GeneratedCodeCallable]
    public void StoreGroupTableComponent<T>(int i, CobolDynTable<T> table, Func<T, CobolVarGroup, T> store)
    {
        var blank = BlankAt(i) ?? Empty;
        if (HasDyn(i)) table.Recreate(ElementCarriersAt(i), blank, store);
        else table.SpaceFillElements(blank, store);
    }

    /// <summary><see cref="StoreGroupTableComponent{T}"/> with the state the store needs handed to it, so the emitted store is a static lambda that captures nothing (a record
    /// struct's <c>FromVarImage</c> passes its <c>__storage</c>).</summary>
    /// <param name="i">The 0-based number of the component, in the order of the group's layout.</param>
    /// <param name="table">The receiving table, whose capacity changes with the content.</param>
    /// <param name="state">The value given to every call of <paramref name="store"/>.</param>
    /// <param name="store">Stores one occurrence into an element and gives the element back.</param>
    [GeneratedCodeCallable]
    public void StoreGroupTableComponent<T, TState>(int i, CobolDynTable<T> table, TState state, Func<T, CobolVarGroup, TState, T> store)
    {
        var blank = BlankAt(i) ?? Empty;
        if (HasDyn(i)) table.Recreate(ElementCarriersAt(i), blank, (element, carrier) => store(element, carrier, state));
        else table.SpaceFillElements(blank, (element, carrier) => store(element, carrier, state));
    }

    /// <summary>The window a nested variable-length group occupies inside this carrier:
    /// <paramref name="fixedWidth"/> character positions of <see cref="Fixed"/> starting at
    /// <paramref name="fixedAt"/> (space-padded when the sender's fixed run was shorter, the same store rule
    /// every image distribution uses), and <paramref name="dynCount"/> components starting at
    /// <paramref name="dynAt"/>.</summary>
    /// <param name="fixedAt">The 0-based position in the fixed run where the nested group starts.</param>
    /// <param name="fixedWidth">The width of the nested group's fixed run in characters.</param>
    /// <param name="dynAt">The 0-based number of the nested group's first component.</param>
    /// <param name="dynCount">The number of components the nested group has.</param>
    [GeneratedCodeCallable]
    public CobolVarGroup Slice(int fixedAt, int fixedWidth, int dynAt, int dynCount)
    {
        string f = CobolString.Store(
            fixedAt >= Fixed.Length ? "" : Fixed[fixedAt..Math.Min(Fixed.Length, fixedAt + fixedWidth)],
            fixedWidth);
        // The window carries only what was actually carried, never dynCount padded with empties: a nested
        // group must be able to answer <see cref="HasDyn"/> the same way its parent can, or GR9b step 2's
        // §2023:14.6.9.4 space fill degrades into §2023:14.6.9.2's recreate-at-zero one level down.
        int count = Math.Clamp(Components.Length - dynAt, 0, dynCount);
        return new CobolVarGroup(f, count == 0 ? [] : Components[dynAt..(dynAt + count)]);
    }

    /// <summary>The components of a carrier that splices a nested group's own components between its siblings': <paramref name="runs"/> end to end, in order.</summary>
    /// <param name="runs">The groups of components, in the order of the layout.</param>
    [GeneratedCodeCallable]
    public static VarComponent[] Join(VarComponent[][] runs) => [.. runs.SelectMany(run => run)];

    /// <summary>The carrier of a fixed-OCCURS table of variable-length group elements: each
    /// occurrence's fixed run and components, in occurrence order, the same flattening a nested scalar group
    /// gets, repeated. §2023:8.5.1.12.2 puts each occurrence's dynamic-length items at their own relative byte
    /// positions, so the multiplicity is the table's compile-time <c>OCCURS</c> count.</summary>
    /// <param name="occurrences">The content of each occurrence, the first one first.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup Concat(CobolVarGroup[] occurrences)
    {
        var fixedRun = new System.Text.StringBuilder();
        var components = new List<VarComponent>();
        foreach (var o in occurrences)
        {
            fixedRun.Append(o.Fixed);
            components.AddRange(o.Components);
        }
        return new CobolVarGroup(fixedRun.ToString(), [.. components]);
    }

    /// <summary>This carrier with the group's trailing fixed material cut off the fixed run and appended as one
    /// more variable-length component. The group's OCCURS DEPENDING table is the trailing storage
    /// of its record (§2023:13.18.38.3 SR22) and rides the fixed run of the activation-boundary carrier, where
    /// §2023:14.8.2.2 gives it the maximum length; in a record's contiguous layout it is the last variable-length
    /// component instead, because the record's own length (not a constant) says how many occurrences it holds.
    /// <paramref name="tailAt"/> is where the table starts in the fixed run.</summary>
    /// <param name="tailAt">The 0-based position in the fixed run where the table starts.</param>
    public CobolVarGroup SplitTail(int tailAt) =>
        new(CobolString.Store(Fixed, tailAt), [.. Components, new VarComponent(Fixed.Length > tailAt ? Fixed[tailAt..] : "")]);

    /// <summary>The inverse of <see cref="SplitTail"/>: the last component rejoins the fixed run at
    /// <paramref name="tailAt"/>.</summary>
    /// <param name="tailAt">The 0-based position in the fixed run where the table starts.</param>
    public CobolVarGroup JoinTail(int tailAt) =>
        Components.Length == 0 ? this
        : new(CobolString.Store(Fixed, tailAt) + Components[^1].Content, Components[..^1]);

    /// <summary>A fixed-length group's record image as a carrier in its own shape: no components, the whole image its
    /// fixed run.</summary>
    /// <param name="image">The characters of the group.</param>
    public static CobolVarGroup OfImage(string image) => new(image, []);

    /// <summary>Split a dynamic-capacity table's carried content into its occurrences at
    /// <paramref name="elementWidth"/> character positions each: the read half of the concatenation the
    /// composer emits. A trailing partial occurrence is padded, so a sender whose capacity ended mid-element
    /// (only reachable through the rule-1 size latitude) still yields well-formed elements.</summary>
    /// <param name="content">The characters of all occurrences, one after another.</param>
    /// <param name="elementWidth">The size of one element in image characters.</param>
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
