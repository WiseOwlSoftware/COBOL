// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// One variable-length group's carrier in the shape of another (ISO §2023:8.5.1.12): the
/// conversion between two compatible layouts, <see cref="Reshape"/> (a MOVE's sender, an argument's view) and its BY
/// REFERENCE write-back <see cref="Overlay"/>, and the four fixed-length-group crossings over them (<see cref="FromImage"/>,
/// <see cref="ToImage"/>, <see cref="OverlayImage"/>, <see cref="OverlaidImage"/>). The carrier itself is
/// <see cref="CobolVarGroup"/>; where an atom lies in it, and which atoms of two layouts correspond, is
/// <see cref="VarGroupGeometry"/>'s.
/// </summary>
[GeneratedCodeCallable]
public static class VarGroupConversion
{
    // ── A fixed-length group meeting a variable-length group's carrier ───────────────────────────
    //
    // ISO §2023:8.5.1.12.1 admits the pair ("either both operands may be variable-length groups or only one of the operands
    // may be a variable-length group"), and §2023:8.5.1.12.3 sentence 3 says how: a table corresponding to the other group's
    // dynamic-capacity table "is treated as though it were a dynamic-capacity table whose capacity is either its fixed
    // number of occurrences or the value of the DEPENDING operand, as applicable" (§2023:14.6.9.1 states the same conversion for
    // the operation). So a fixed-length group is its record image with no components, in its own shape (its §2023:8.5.1.12
    // atoms; a group with no table states none and is one fixed run of its width, GroupCompatibility.FixedRun), and it is
    // paired with the variable-length group by the same two-shape conversions a MOVE and a comparison use: Reshape and
    // Overlay. The activation boundaries (CALL, INVOKE, RETURNING) call the four members below, so there is one
    // correspondence for a fixed-length group and it carries the element layout of every table (a fixed table opposite a
    // dynamic-capacity table of variable-length elements is paired element by element, §2023:14.6.9.2).


    /// <summary>The carrier of a fixed-length group's record image <paramref name="image"/> (of shape
    /// <paramref name="imageShape"/>) in the variable-length group shape <paramref name="to"/>: the fixed group's table
    /// crossing at its fixed (or DEPENDING) occurrence count (§2023:8.5.1.12.3 sentence 3), a table of fixed-length elements
    /// cut at its element width, each occurrence a carrier of its own.</summary>
    /// <param name="image">The characters of the fixed-length group.</param>
    /// <param name="imageShape">The description of the fixed-length group's elements.</param>
    /// <param name="to">The description of the elements of the group the content goes to.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup FromImage(string image, GroupAtom[] imageShape, GroupAtom[] to) =>
        Reshape(CobolVarGroup.OfImage(image), imageShape, to);

    /// <summary>A variable-length carrier <paramref name="v"/> (of shape <paramref name="from"/>) as the record image of
    /// <paramref name="width"/> characters of the fixed-length group of shape <paramref name="imageShape"/>: each
    /// dynamic-capacity table fitted to the fixed table it corresponds to, as §2023:14.6.9.2 fits a dynamic sender into a
    /// non-dynamic receiver (superfluous elements are not moved, missing ones are space filled), and the fixed material
    /// space-filled or truncated at the right (§2023:14.9.25.4 GR9b).</summary>
    /// <param name="v">The content of the group.</param>
    /// <param name="from">The description of the elements of the group the content comes from.</param>
    /// <param name="imageShape">The description of the fixed-length group's elements.</param>
    /// <param name="width">The size of the fixed-length group in characters.</param>
    [GeneratedCodeCallable]
    public static string ToImage(CobolVarGroup v, GroupAtom[] from, GroupAtom[] imageShape, int width) =>
        CobolString.Store(Reshape(v, from, imageShape).Fixed, width);

    /// <summary>A fixed-length view's store back into a variable-length group's storage, the BY REFERENCE write-back
    /// of a fixed-length group formal whose argument is the variable-length group <paramref name="current"/> (of shape
    /// <paramref name="currentShape"/>). §2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter
    /// occupies the same storage area as the argument", so the store reaches only the storage the formal overlays
    /// (<see cref="Overlay"/>): each of its tables is written over the argument's current occurrences, and the argument's
    /// material past the formal's last character survives. A formal whose table has a fixed occurrence count states no
    /// capacity of its own, so a store reaching the argument's dynamic-capacity table past its capacity creates the
    /// occurrence (§2023:8.5.1.9.3, <see cref="OverlaidTable"/>) and one that does not leaves the capacity as it was. The image
    /// stored back is the one <see cref="ToImage"/> showed of the argument's storage, with the callee's stores in it;
    /// <paramref name="received"/> is what the callee referenced as a receiving item in it (<see cref="Overlay"/>).</summary>
    /// <param name="current">The content of the argument.</param>
    /// <param name="currentShape">The description of the argument's elements.</param>
    /// <param name="image">The characters of the fixed-length group.</param>
    /// <param name="imageShape">The description of the fixed-length group's elements.</param>
    /// <param name="received">What the program stored in the formal parameter, or null when that is not known.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup OverlayImage(CobolVarGroup current, GroupAtom[] currentShape, string image,
        GroupAtom[] imageShape, ReceivingReferences? received) =>
        Overlay(current, CobolVarGroup.OfImage(image), currentShape, imageShape, received);

    /// <summary>The inverse crossing: a variable-length formal's carrier <paramref name="view"/> (of shape
    /// <paramref name="viewShape"/>) stored back over the storage of a fixed-length group argument whose record image is
    /// <paramref name="current"/> (of shape <paramref name="imageShape"/>), §2023:14.2.3 GR8 through <see cref="Overlay"/>.
    /// The image keeps its width, so the fixed group cannot grow a table past its fixed extent (the callee's missing
    /// occurrences are space filled, §2023:14.6.9.2), and the argument's material the formal does not describe survives.</summary>
    /// <param name="current">The characters of the fixed-length argument.</param>
    /// <param name="imageShape">The description of the fixed-length group's elements.</param>
    /// <param name="view">The content of the formal parameter.</param>
    /// <param name="viewShape">The description of the formal parameter's elements.</param>
    [GeneratedCodeCallable]
    public static string OverlaidImage(string current, GroupAtom[] imageShape, CobolVarGroup view, GroupAtom[] viewShape) =>
        CobolString.Store(Overlay(CobolVarGroup.OfImage(current), view, imageShape, viewShape, received: null).Fixed, current.Length);

    /// <summary>One variable-length group's carrier in the shape of another, compatible one. Two
    /// variable-length groups are compatible when their variable-length items correspond and match (ISO §2023:8.5.1.12.1),
    /// which leaves them free to differ in everything else: the shape and, after the last variable-length item, the
    /// length of their fixed material, and (§2023:8.5.1.12.3 sentence 3) a dynamic-capacity table in one where the other
    /// has a table of a fixed number of occurrences ("treated as though it were a dynamic-capacity table whose capacity is
    /// either its fixed number of occurrences or the value of the DEPENDING operand"). So the carrier of
    /// <paramref name="from"/>'s layout is not, in general, the carrier of <paramref name="to"/>'s: this rebuilds it,
    /// segment by segment of the pair's correspondence (<see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally)"/>); a fixed-length group is a
    /// carrier of its record image in its own shape (<see cref="CobolVarGroup.OfImage"/>), so it is either side of the pair:
    /// <list type="bullet">
    ///   <item>the fixed material between two corresponding items lands at the same relative position, fitted to the
    ///     receiving shape's material there (the last run is §2023:14.8.2.2 SR1's prefix: truncated or space-filled);</item>
    ///   <item>a corresponding pair of components (dynamic-length items, dynamic-capacity tables) carries the content
    ///     whole;</item>
    ///   <item>a dynamic-capacity table opposite a fixed table: the fixed table's occurrences become the component, and a
    ///     component becomes the fixed table fitted to its width, §2023:14.6.9.2's rule for a non-dynamic receiving table
    ///     (superfluous elements not moved, missing ones space filled), as <see cref="ToImage"/> applies it;</item>
    ///   <item>a dynamic-capacity table beyond the shorter group's last character corresponds to "a space-filled
    ///     fixed-length table" (§2023:8.5.1.12.2): it gets no component (<see cref="CobolVarGroup.HasDyn"/> false).</item>
    /// <item>a corresponding pair of tables at least one of which holds variable-length elements:
    ///   each occurrence is reshaped from the one element's shape into the other's, §2023:14.6.9.2's "Correspondingly
    ///   numbered elements are moved according to the rules of the MOVE statement"; a fixed table's occurrences are
    ///   its characters cut at its element width, each a fixed-length element's carrier.</item>
    /// <item>a carrier of storage (one stating <see cref="VarComponent.Created"/>: a BY REFERENCE argument, which only the activation
    ///   boundary builds so) is not a MOVE's sender but the storage a formal views (§2023:14.2.3 GR8: the formal
    ///   "occupies the same storage area as the argument"), so a fixed table opposite its INITIALIZED dynamic-capacity table
    ///   shows each occurrence past the capacity as the table would hold it once a store there created it (§2023:8.5.1.9.3),
    /// §2023:8.5.1.9.5's "INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT", where a MOVE's remaining elements are "space
    ///   filled" (§2023:14.6.9.2 GR2)). The §2023:8.5.1.9.5 NOTE licenses the view ("functionally identical to one where the intermediate
    ///   occurrences are physically allocated and, if specified, initialized"), and <see cref="Overlay"/> recognises a store
    ///   by a difference from that same image (determination D-VGB). A table without the phrase states no creation (its
    ///   created content is "undefined") and shows the space fill, which no store of a numeric value matches.</item>
    /// </list>
    /// A pair the walk does not find compatible never reaches here, the bind-time screen or the run-time relation
    /// (<see cref="ArgumentConformance.ParameterViolation"/>) refused it first, so one is an internal fault, raised
    /// loudly.</summary>
    /// <param name="v">The content of the group.</param>
    /// <param name="from">The description of the elements of the group the content comes from.</param>
    /// <param name="to">The description of the elements of the group the content goes to.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup Reshape(CobolVarGroup v, GroupAtom[] from, GroupAtom[] to) => Rebuilt(v, from, to, wholeTail: false);

    /// <summary>An INVOKE argument in the shape of the formal the compiler sees: <see cref="Reshape"/> with the whole of the
    /// argument's fixed material after the last corresponding item, never cut at that formal's length. The method the invocation runs
    /// may be an override or an implementation whose group is longer there (§2023:9.3.8.2.3: "Variable-length groups conform if they
    /// are compatible groups"), and its formal "occupies the same storage area as the argument" (§2023:14.2.3 GR8), so what it may
    /// read of the argument is the argument's to give. The method fits the run to its own description when it copies the carrier in,
    /// and <see cref="StoreBack"/> keeps what it does not describe.</summary>
    /// <param name="v">The content of the group.</param>
    /// <param name="from">The description of the elements of the group the content comes from.</param>
    /// <param name="to">The description of the elements of the group the content goes to.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup ArgumentView(CobolVarGroup v, GroupAtom[] from, GroupAtom[] to) => Rebuilt(v, from, to, wholeTail: true);

    /// <summary><see cref="ArgumentView"/> of a FIXED-length group argument, by its record image (<see cref="FromImage"/>).</summary>
    /// <param name="image">The characters of the fixed-length group.</param>
    /// <param name="imageShape">The description of the fixed-length group's elements.</param>
    /// <param name="to">The description of the elements of the group the content goes to.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup ArgumentImageView(string image, GroupAtom[] imageShape, GroupAtom[] to) =>
        Rebuilt(CobolVarGroup.OfImage(image), imageShape, to, wholeTail: true);

    /// <summary>A method's variable-length group formal stored back through its carrier (§2023:14.2.3 GR8). The carrier is of the shape
    /// the invoking element saw, whose fixed material after the last variable-length item may be longer or shorter than this method's
    /// (<see cref="ArgumentView"/>): the method's <paramref name="view"/> replaces the positions it describes, the carrier's others
    /// survive, and what the carrier has no position for is not stored. The components correspond one for one (§2023:9.3.8.2.3).</summary>
    /// <param name="carrier">The carrier of the argument, as the invoking element passes it.</param>
    /// <param name="view">The content of the formal parameter.</param>
    [GeneratedCodeCallable]
    public static void StoreBack(ManagedPointer<CobolVarGroup> carrier, CobolVarGroup view)
    {
        string was = carrier.Value.Fixed;
        carrier.Value = view.Fixed.Length == was.Length ? view : view with { Fixed = Overlaid(was, view.Fixed) };
    }

    private static CobolVarGroup Rebuilt(CobolVarGroup v, GroupAtom[] from, GroupAtom[] to, bool wholeTail)
    {
        if (GroupCompatibility.SameShape(from, to)) return VarGroupGeometry.Of(to).WithBlanks(v);
        (from, to, var pairs) = VarGroupGeometry.Correspondence(from, to);
        var src = VarGroupGeometry.Of(from);
        var dst = VarGroupGeometry.Of(to);
        var fixedRun = new System.Text.StringBuilder(v.Fixed.Length);
        var components = new List<VarComponent>();
        int prevA = 0, prevB = 0;
        for (int k = 0; k <= pairs.Count; k++)
        {
            (int pa, int pb) = k < pairs.Count ? pairs[k] : (from.Length, to.Length);
            string run = k < pairs.Count ? src.FixedSlice(v, prevA, pa) : src.FixedTail(v, prevA);
            int width = dst.FixedChars(prevB, pb);
            fixedRun.Append(k == pairs.Count && wholeTail || run.Length < width ? dst.Extended(run, prevB, pb) : run[..width]);
            if (k == pairs.Count) break;
            GroupAtom a = from[pa], b = to[pb];
            // A view of storage shows a fixed table's occurrences past the dynamic table's capacity as it would create them.
            var create = a.IsComponent && !b.IsComponent ? v.CreatedAt(src.Ordinal[pa]) : null;
            if (VarGroupGeometry.ByElement(a, b))
            {
                // The element-by-element move (§2023:14.6.9.2): every occurrence the sender has, in the receiver's element shape.
                var moved = src.Occurrences(v, pa) is { } occ ? Reshaped(occ, VarGroupGeometry.ElementShape(a), VarGroupGeometry.ElementShape(b)) : null;
                if (b.HoldsVariableElements)
                {
                    int have = moved?.Length ?? 0;
                    for (int n = 0; n < b.Occurs; n++)
                        AppendOccurrence(fixedRun, components, VarGroupGeometry.ElementShape(b), n < have ? moved![n]
                            : create is null ? null
                            : Reshape(create(n + 1), VarGroupGeometry.ElementShape(a), VarGroupGeometry.ElementShape(b)));
                }
                else if (!b.IsComponent)
                {
                    var table = new System.Text.StringBuilder(moved is null ? "" : FixedImages(moved), b.Chars);
                    if (create is not null && moved is not null && b.ElementChars > 0)
                        for (int n = moved.Length + 1; table.Length + b.ElementChars <= b.Chars; n++)
                            table.Append(Reshape(create(n), VarGroupGeometry.ElementShape(a), VarGroupGeometry.ElementShape(b)).Fixed);
                    fixedRun.Append(VarGroupGeometry.Fitted(b, table.ToString()));
                }
                else if (moved is not null)
                {
                    components.Add(VarGroupGeometry.IsNested(b) ? new VarComponent("", moved) : FixedImages(moved));
                }
            }
            else if (b.IsComponent)
            {
                // An absent component (the sender carried fewer) stays absent: absent ones are a suffix.
                if (src.Content(v, pa) is { } content)
                {
                    components.Add(content);
                }
            }
            else
            {
                string? carried = src.Content(v, pa);
                string content = carried ?? "";
                if (create is not null && carried is not null && a.ElementChars > 0)
                    content += CreatedImages(create, content.Length / a.ElementChars, VarGroupGeometry.ContentChars(b) - content.Length, a);
                fixedRun.Append(VarGroupGeometry.Fitted(b, content));
            }
            (prevA, prevB) = (pa + 1, pb + 1);
        }
        return dst.WithBlanks(new CobolVarGroup(fixedRun.ToString(), [.. components]));
    }

    /// <summary>One occurrence of a fixed table of variable-length elements appended to the carrier being built, its fixed
    /// characters and its components in the element shape <paramref name="shape"/>. A null <paramref name="occurrence"/> is
    /// one the sending table lacks, "space filled" (§2023:14.6.9.2 item 2): spaces, and components not carried, which the
    /// receiving store gives §2023:14.9.25.4 GR9b's fill (a dynamic-length item the length zero, a dynamic-capacity table
    /// §2023:14.6.9.4's).</summary>
    private static void AppendOccurrence(System.Text.StringBuilder fixedRun, List<VarComponent> components, GroupAtom[] shape,
        CobolVarGroup? occurrence)
    {
        var geometry = VarGroupGeometry.Of(shape);
        fixedRun.Append(occurrence is null ? geometry.SpaceImage : CobolString.Store(occurrence.Fixed, geometry.FixedLength));
        for (int k = 0; k < geometry.ComponentCount; k++)
            components.Add(occurrence is not null && occurrence.HasDyn(k) ? occurrence.Components[k] : VarComponent.NotCarried);
    }

    /// <summary>Each of <paramref name="occurrences"/> rebuilt from the element shape <paramref name="from"/> in
    /// <paramref name="to"/>: §2023:14.6.9.2's element-by-element move (or, for occurrences of storage, the view of each).</summary>
    private static CobolVarGroup[] Reshaped(CobolVarGroup[] occurrences, GroupAtom[] from, GroupAtom[] to)
    {
        var outp = new CobolVarGroup[occurrences.Length];
        for (int i = 0; i < outp.Length; i++) outp[i] = Reshape(occurrences[i], from, to);
        return outp;
    }

    /// <summary>The image of the occurrences a dynamic-capacity table of fixed-length elements would create after its
    /// <paramref name="have"/> current ones, as many whole elements of <paramref name="table"/> as fit in
    /// <paramref name="room"/> positions (<see cref="Reshape"/>'s view of storage).</summary>
    private static string CreatedImages(Func<int, CobolVarGroup> create, int have, int room, GroupAtom table)
    {
        int elementChars = table.ElementChars;
        if (elementChars <= 0 || room < elementChars) return "";
        var sb = new System.Text.StringBuilder(room);
        for (int n = have + 1; sb.Length + elementChars <= room; n++) sb.Append(CreatedImage(create, n, table));
        return sb.ToString();
    }

    /// <summary>Occurrence <paramref name="n"/> as the table creates it, at its element's width: the space fill when
    /// the carrier states no creation (a fixed-length element's carrier has only its fixed run).</summary>
    private static string CreatedImage(Func<int, CobolVarGroup>? create, int n, GroupAtom table) =>
        create is null ? VarGroupGeometry.SpaceFill(table, 0, table.ElementChars) : CobolString.Store(create(n).Fixed, table.ElementChars);

    /// <summary>A view's store back into the storage it views, the by reference write-back of
    /// <see cref="Reshape"/> (ISO §2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter occupies
    /// the same storage area as the argument"). <paramref name="current"/> is the argument's carrier, of
    /// <paramref name="currentShape"/>; <paramref name="view"/> the formal's, of <paramref name="viewShape"/>. A store
    /// through the formal reaches only the argument storage it overlays:
    /// <list type="bullet">
    ///   <item>each run of fixed material the formal covers replaces the argument's leading characters there, and the
    ///     argument's material past it survives (the §2023:14.8.2.2 SR1 prefix);</item>
    ///   <item>a corresponding pair of components replaces the argument's component whole, both are variable, so the
    ///     formal's length or capacity is the argument's;</item>
    ///   <item>a fixed table of the formal opposite the argument's dynamic-capacity table is written over the argument's
    ///     current occurrences and creates the ones past its capacity that the callee stored into
    ///     (<see cref="OverlaidTable"/>, §2023:8.5.1.9.3), each the element the table creates (<see cref="VarComponent.Created"/>,
    ///     §2023:8.5.1.9.5) with the callee's stores in it, and a component of the formal opposite the argument's fixed table is
    ///     fitted to it, it cannot grow;</item>
    ///   <item>a pair of tables at least one of which holds variable-length elements takes the same rules
    ///     one level down: each occurrence of the view overlays the argument's occurrence of the same number, because the
    ///     formal's element occupies that element's storage; an occurrence the argument lacked (one a fixed table of the
    ///     formal creates, or one a variable table of the formal brings) is the created element with the view's element
    ///     stored over it (<see cref="OverlaidOccurrences"/>);</item>
    ///   <item>every component of the argument the formal does not reach (beyond its last character) survives.</item>
    /// </list>
    /// <paramref name="received"/> records the positions of <paramref name="view"/>'s storage (its fixed run with each
    /// dynamic-capacity table's one-element reservation in place, <see cref="VarGroupGeometry.StorageAt"/>) the activated element
    /// referenced as a receiving item, and, per occurrence of each of the view's dynamic-capacity tables, that occurrence's
    /// own (<see cref="ReceivingReferences"/>, kept by the fresh area the view was copied into), or is null when nothing
    /// recorded them: a store into an occurrence past the capacity creates it whatever image it stored (§2023:8.5.1.9.3;
    /// <see cref="OverlaidTable"/>), at every level.</summary>
    /// <param name="current">The content of the argument.</param>
    /// <param name="view">The content of the formal parameter.</param>
    /// <param name="currentShape">The description of the argument's elements.</param>
    /// <param name="viewShape">The description of the formal parameter's elements.</param>
    /// <param name="received">What the program stored in the formal parameter, or null when that is not known.</param>
    [GeneratedCodeCallable]
    public static CobolVarGroup Overlay(CobolVarGroup current, CobolVarGroup view, GroupAtom[] currentShape,
        GroupAtom[] viewShape, ReceivingReferences? received)
    {
        if (GroupCompatibility.SameShape(currentShape, viewShape)) return view;
        (currentShape, viewShape, var pairs) = VarGroupGeometry.Correspondence(currentShape, viewShape);
        var arg = VarGroupGeometry.Of(currentShape);
        var formal = VarGroupGeometry.Of(viewShape);
        var fixedRun = new System.Text.StringBuilder(current.Fixed.Length);
        var components = new VarComponent[current.Components.Length];
        for (int k = 0; k < components.Length; k++) components[k] = current.Components[k] with { Created = null };
        int prevA = 0, prevB = 0;
        for (int k = 0; k <= pairs.Count; k++)
        {
            (int pa, int pb) = k < pairs.Count ? pairs[k] : (currentShape.Length, viewShape.Length);
            fixedRun.Append(Overlaid(arg.FixedSlice(current, prevA, pa),
                k < pairs.Count ? formal.FixedSlice(view, prevB, pb) : formal.FixedTail(view, prevB)));
            if (k == pairs.Count) break;
            GroupAtom a = currentShape[pa], b = viewShape[pb];
            int ord = arg.Ordinal[pa];
            if (VarGroupGeometry.ByElement(a, b))
            {
                var seen = formal.Occurrences(view, pb);
                if (a.HoldsVariableElements)
                {
                    // The argument's table keeps its occurrence count; one the formal's table lacks is space filled.
                    var element = VarGroupGeometry.ElementShape(a);
                    var was = arg.Occurrences(current, pa)!;
                    var run = new List<VarComponent>();
                    for (int n = 0; n < a.Occurs; n++)
                        AppendOccurrence(fixedRun, run, element, seen is null ? n < was.Length ? was[n] : null
                            : n >= seen.Length ? null
                            : Overlay(n < was.Length ? was[n] : SpaceFilled(element), seen[n], element,
                                VarGroupGeometry.ElementShape(b), received?.Element(formal.Ordinal[pb], n + 1)));
                    for (int n = 0; n < run.Count && ord + n < components.Length; n++) components[ord + n] = run[n] with { Created = null };
                }
                else if (!a.IsComponent)
                    fixedRun.Append(VarGroupGeometry.Fitted(a,
                        seen is null ? arg.Content(current, pa) ?? "" : FixedImages(Reshaped(seen, VarGroupGeometry.ElementShape(b), VarGroupGeometry.ElementShape(a)))));
                else if (ord < components.Length && seen is not null)
                {
                    var now = OverlaidOccurrences(arg.Occurrences(current, pa) ?? [], seen, resize: b.IsComponent,
                        VarGroupGeometry.ElementShape(a), VarGroupGeometry.ElementShape(b), current.CreatedAt(ord),
                        b.IsComponent ? TableReferences.OfDynamic(received, formal.Ordinal[pb])
                                      : TableReferences.OfFixed(received?.From(formal.StorageAt(pb), formal.Ordinal[pb]), b));
                    components[ord] = VarGroupGeometry.IsNested(a) ? new VarComponent("", now) : FixedImages(now);
                }
            }
            else
            {
                string? now = formal.Content(view, pb);
                if (!a.IsComponent)
                    fixedRun.Append(now is null ? arg.FixedSlice(current, pa, pa + 1) : VarGroupGeometry.Fitted(a, now, arg.FixedSlice(current, pa, pa + 1)));
                else if (ord < components.Length && now is not null)
                    components[ord] = components[ord] with
                    {
                        Content = b.IsComponent ? now
                            : OverlaidTable(components[ord].Content, now, a, b, current.CreatedAt(ord),
                                received?.From(formal.StorageAt(pb))),
                    };
            }
            (prevA, prevB) = (pa + 1, pb + 1);
        }
        return new CobolVarGroup(fixedRun.ToString(), components);
    }

    /// <summary>The occurrences of a table the view <paramref name="seen"/> stores over (<paramref name="was"/>, in the
    /// argument's element shape <paramref name="wasShape"/>): each of the view's occurrences overlays the argument's of
    /// the same number. <paramref name="resize"/> - the view's table is variable too: makes its capacity the argument's;
    /// otherwise the view is a fixed table written over the argument's current occurrences, creating those past its
    /// capacity that it stored into (<see cref="GrownCount"/>, <see cref="OverlaidTable"/>'s determination). Either way an
    /// occurrence the argument lacked is created in the argument's table (§2023:8.5.1.9.3: "a new element is automatically
    /// created") and the view's element is stored over it, exactly as an occurrence the argument had is overlaid: the
    /// element the table creates (<paramref name="create"/>, §2023:8.5.1.9.5's INITIALIZED default), or, without the phrase,
    /// <see cref="SpaceFilled"/>. So a table nested in the created element grows only as far as the callee referenced it,
    /// never to the formal's fixed count. <paramref name="table"/> is the view's table's receiving-reference record, per occurrence.</summary>
    private static CobolVarGroup[] OverlaidOccurrences(CobolVarGroup[] was, CobolVarGroup[] seen, bool resize,
        GroupAtom[] wasShape, GroupAtom[] seenShape, Func<int, CobolVarGroup>? create, TableReferences table)
    {
        var now = new CobolVarGroup[resize ? seen.Length
            : GrownCount(was.Length, seen, wasShape, seenShape, create, table)];
        for (int i = 0; i < now.Length; i++)
            now[i] = i >= seen.Length ? was[i]
                : Overlay(i < was.Length ? was[i] : create?.Invoke(i + 1) ?? SpaceFilled(wasShape), seen[i], wasShape,
                    seenShape, table.Occurrence(i));
        return now;
    }

    /// <summary>The element a dynamic-capacity table without the INITIALIZED phrase creates, in its element shape
    /// <paramref name="shape"/>, as the base a view's element is stored over (<see cref="OverlaidOccurrences"/>):
    /// §2023:8.5.1.9.5 leaves its content "undefined", and the determination D-VGB shows it as the space fill
    /// (<see cref="Reshape"/>), so its fixed material is spaces and each component is carried empty. A table nested in it
    /// then holds exactly the occurrences the view's store creates, and the store into storage raises it to its FROM
    /// minimum (<c>CobolDynTable.FromCurrentImage</c>), the capacity the created element's table starts at (§2023:8.5.1.9.1).</summary>
    private static CobolVarGroup SpaceFilled(GroupAtom[] shape)
    {
        var geometry = VarGroupGeometry.Of(shape);
        var empty = new VarComponent[geometry.ComponentCount];
        Array.Fill(empty, VarComponent.EmptyContent);
        return new CobolVarGroup(geometry.SpaceImage, empty);
    }

    /// <summary>One table of the formal's receiving references, occurrence by occurrence
    /// (<see cref="ReceivingReferences"/>). A fixed table's occurrences are positions of the formal's storage, each
    /// <c>ElementChars</c> wide from the table's own record (<see cref="OfFixed"/>), each holding
    /// <c>ElementComponents</c> of the formal's components; a dynamic-capacity table's are scopes of
    /// their own (an element cell, whose positions start again at zero), read by the table's component ordinal
    /// <c>Component</c> in the formal and the occurrence number (<see cref="OfDynamic"/>; <see cref="ReceivingReferences.Element"/>).
    /// Null <c>Record</c>: nothing recorded the references, and the store is recognised by its effect.</summary>
    private readonly record struct TableReferences(ReceivingReferences? Record, int Component, int ElementChars, int ElementComponents)
    {
        public static TableReferences OfFixed(ReceivingReferences? record, GroupAtom table) => new(record, -1, table.ElementChars,
            table.HoldsVariableElements ? VarGroupGeometry.Of(VarGroupGeometry.ElementShape(table)).ComponentCount : 0);

        public static TableReferences OfDynamic(ReceivingReferences? record, int component) => new(record, component, 0, 0);

        /// <summary>The record of occurrence <paramref name="index"/> (zero-based).</summary>
        public ReceivingReferences? Occurrence(int index) =>
            Record is null ? null
            : Component >= 0 ? Record.Element(Component, index + 1)
            : Record.From(index * ElementChars, index * ElementComponents);

        /// <summary>True when the activated element referenced occurrence <paramref name="index"/> (zero-based) of a fixed
        /// table as a receiving item.</summary>
        public bool Referenced(int index) => Occurrence(index) is { } occurrence
            && (occurrence.Within(0, ElementChars) || occurrence.AnyElement(ElementComponents));
    }

    /// <summary><paramref name="was"/> with its leading characters replaced by <paramref name="now"/>'s, its length
    /// kept: a store through a view of the leading positions.</summary>
    private static string Overlaid(string was, string now) =>
        now.Length >= was.Length ? now[..was.Length] : now + was[now.Length..];

    /// <summary>A fixed table of the formal stored over the argument's dynamic-capacity table:
    /// <paramref name="now"/> is the content of the formal's table <paramref name="view"/> (a whole number of occurrences as wide as the argument's <paramref name="table"/> has),
    /// <paramref name="was"/> the argument's current occurrences. Its leading occurrences overlay the argument's
    /// (<see cref="Overlaid"/>); an occurrence past the argument's capacity that the callee stored into is created:
    /// §2023:14.2.3 GR8 makes the formal occupy the argument's storage, so the store is a receiving reference to the dynamic
    /// table with a subscript that "exceeds the current capacity of the table", and §2023:8.5.1.9.3 then creates "a new
    /// element" and raises the capacity "to the value given by the subscript" (intermediate occurrences too).
    /// <para>The store is the callee's receiving reference: the formal's fresh area records every position a
    /// store through it reached (<paramref name="received"/>, positions of the formal's table; <see cref="ReceivingReferences"/>),
    /// so the capacity becomes the highest occurrence the callee referenced as a receiving item, whatever image it stored
    /// there, the INITIALIZED default or spaces included.</para>
    /// <para>determination D-VGB (docs/conformance/3; the rest is §2023:8.5.1.12.3 sentence 3, which makes the pair the same
    /// length only "for purposes of determining compatibility"): the view showed each occurrence the argument lacks as the
    /// table creates it (<see cref="Reshape"/>: its <paramref name="create"/> image, §2023:8.5.1.9.5's INITIALIZED default, when
    /// the table writes the phrase; otherwise the space fill, since §2023:8.5.1.9.5 leaves that content "undefined"), so the
    /// created occurrences of an INITIALIZED table keep the default in every item the callee did not store, and the
    /// intermediate ones are the default whole, as §2023:8.5.1.9.5 requires. A callee that only reads the occurrences past the
    /// capacity leaves it alone. A store that reached the area by a path that records no reference, a further activation's
    /// boundary copy of the whole group back into it (<c>BoundaryImages.BoundaryCopy</c>), which would otherwise make a
    /// store into one occurrence a reference to all of them, is still recognised by its effect: an occurrence whose image
    /// differs from the one the view showed was stored into.</para></summary>
    private static string OverlaidTable(string was, string now, GroupAtom table, GroupAtom view, Func<int, CobolVarGroup>? create,
        ReceivingReferences? received)
    {
        int elementChars = table.ElementChars;
        if (elementChars <= 0 || now.Length <= was.Length) return Overlaid(was, now);
        int kept = was.Length;
        for (int end = now.Length / elementChars * elementChars; end > kept; end -= elementChars)
            if (received is not null && Referenced(received, view, end / elementChars - 1)
                || !now.AsSpan(end - elementChars, elementChars).SequenceEqual(CreatedImage(create, end / elementChars, table)))
            {
                kept = end;
                break;
            }
        return kept == was.Length ? Overlaid(was, now) : now[..kept];
    }

    /// <summary>The activated element referenced occurrence <paramref name="index"/> (zero-based) of its fixed table <paramref name="table"/> as a
    /// receiving item: a packed one by its bits, for its neighbors share its byte.</summary>
    private static bool Referenced(ReceivingReferences received, GroupAtom table, int index) =>
        table.Packed ? received.WithinBits(index * table.ElementBits, (index + 1) * table.ElementBits)
            : received.Within(index * table.ElementChars, (index + 1) * table.ElementChars);

    /// <summary>The occurrence count a fixed table of the formal leaves the argument's dynamic-capacity table of
    /// variable-length elements with (<see cref="OverlaidTable"/>'s rule one level up): the argument's
    /// <paramref name="current"/> count, or the highest occurrence of <paramref name="seen"/> past it that the callee
    /// referenced as a receiving item (<paramref name="table"/>, the formal's fixed table's record) or that differs from what the view showed there, the created element (<paramref name="create"/>) seen in
    /// the formal's element shape <paramref name="seenShape"/> (<see cref="Reshape"/>), or, when the carrier states no
    /// creation (a table without INITIALIZED), the space fill (<see cref="IsSpaceFill"/>).</summary>
    private static int GrownCount(int current, CobolVarGroup[] seen, GroupAtom[] wasShape, GroupAtom[] seenShape,
        Func<int, CobolVarGroup>? create, TableReferences table)
    {
        for (int end = seen.Length; end > current; end--)
        {
            if (table.Referenced(end - 1)) return end;
            var s = seen[end - 1];
            bool shown = create is null
                ? IsSpaceFill(s, seenShape)
                : SameContent(s, Reshape(create(end), wasShape, seenShape));
            if (!shown) return end;
        }
        return current;
    }

    /// <summary>Whether <paramref name="v"/>, of shape <paramref name="shape"/>, is what a formal is shown of an occurrence the
    /// argument's table lacks: §2023:14.9.25.4 GR9b's fill, spaces with every dynamic-length item at the length zero and
    /// every occurrence of a dynamic-capacity table the same fill.</summary>
    private static bool IsSpaceFill(CobolVarGroup v, GroupAtom[] shape)
    {
        var geometry = VarGroupGeometry.Of(shape);
        for (int i = 0; i < shape.Length; i++)
        {
            bool filled = shape[i].Kind is GroupAtomKind.DynamicLength ? geometry.Content(v, i) is null or ""
                : VarGroupGeometry.ByElement(shape[i], shape[i])
                    ? geometry.Occurrences(v, i) is not { } occurrences
                      || Array.TrueForAll(occurrences, o => IsSpaceFill(o, VarGroupGeometry.ElementShape(shape[i])))
                : geometry.Content(v, i) is not { } content || geometry.IsSpaces(i, content);
            if (!filled) return false;
        }
        return true;
    }

    /// <summary>Whether two carriers of one shape hold the same content: the same fixed run, the same components and
    /// the same occurrences of every nested one.</summary>
    private static bool SameContent(CobolVarGroup x, CobolVarGroup y)
    {
        if (x.Fixed != y.Fixed || x.Components.Length != y.Components.Length) return false;
        for (int k = 0; k < x.Components.Length; k++)
        {
            if (x.Components[k].Content != y.Components[k].Content) return false;
            CobolVarGroup[]? ex = x.ElementsAt(k), ey = y.ElementsAt(k);
            if (ex is null != ey is null) return false;
            if (ex is null) continue;
            if (ex.Length != ey!.Length) return false;
            for (int i = 0; i < ex.Length; i++)
                if (!SameContent(ex[i], ey[i])) return false;
        }
        return true;
    }

    /// <summary>The fixed runs of occurrence carriers concatenated: a table of fixed-length elements' characters
    /// (a carrier in a fixed element shape has no components).</summary>
    private static string FixedImages(CobolVarGroup[] occurrences) =>
        string.Concat(Array.ConvertAll(occurrences, static e => e.Fixed));
}
