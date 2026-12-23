// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>THE BIT IMAGE CODEC (D19, D20; DESIGN-architecture-review §8.3): the run-time faces of
/// USAGE BIT storage in a record struct — a bit group's elementary <c>AsBits()</c>/<c>FromBits</c> face and the byte face
/// derived from it, and the PACKED image of a §2023:8.5.1.6.3 run inside any other group's <c>AsImage()</c>/<c>FromImage</c>
/// (<see cref="GroupImageCodec"/> asks it for a run's slice). Every member is placed by <see cref="BitLayout"/>'s one walk,
/// and the stored implicit filler between and after them (<see cref="BitLayout.FillersOf"/>) is read and
/// written here alone. <c>BitArea</c> and the compile-time seed's <see cref="BitAreaNode"/> (<see cref="ImageInitializer"/>)
/// are one placement walk, so the seed and the face cannot place a member at two positions.</summary>
internal static class BitImageCodec
{
    /// <summary>A BIT GROUP's byte face IS its bit face packed (§2023:13.18.29.4 GR1b — "treated as though it were an elementary
    /// data item … PICTURE 1(m)"): <c>AsImage()</c> is the m positions of <c>AsBits()</c> through
    /// CobolBits.Pack and <c>FromImage</c> unpacks m positions into <c>FromBits</c>, so ONE composition — the §2023:8.5.1.6.3
    /// area, with its stored implicit filler — stands behind both faces (<see cref="BitMembers"/>). Emitted for an
    /// image-capable bit group in place of <see cref="GroupImageCodec"/>'s member-by-member run packing, which a bit group
    /// that begins mid-byte cannot use: it measures its runs from that position, and the run packing's
    /// byte-rounded slices cannot state it.</summary>
    internal static IEnumerable<EmitMember> BitGroupFaces(StructScope s, DataItem group)
    {
        var b = s.B;
        using (b.Family(EmitFamily.NationalAndBooleanData))
        {
            int extent = BitLayout.ExtentBits(group);
            yield return s.Returning(RecordStructMembers.AsImageName, SeedNodes.StringType,
                SeedNodes.BitsPack(b, b.Call(RecordStructMembers.AsBits(s.Self), s.This), extent));
            var image = s.Param("__s", SeedNodes.StringType);
            yield return s.Mutating(RecordStructMembers.FromImageName, [image],
                [b.Do(b.Call(RecordStructMembers.FromBits(s.Self), s.This, b.Call(RuntimeRefs.CobolBits.Unpack, null, b.Load(s.Parameter(0, "__s", SeedNodes.StringType)), s.I(extent))))]);
        }
        foreach (var member in BitMembers(s, group)) yield return member;
    }

    /// <summary>A BIT GROUP's elementary face (§2023:13.18.29.4 GR1b — "treated as though it were an elementary data item
    /// … PICTURE 1(m), where m is the bit length of the group"; D20): <c>AsBits()</c> is the group's m
    /// boolean positions and <c>FromBits</c> distributes m boolean positions back to the members. The packed byte
    /// form stays <c>AsImage()</c>/<c>FromImage()</c> (the record / REDEFINES / file image); the two agree because
    /// both compose the same area.
    ///
    /// <para>⛔ BOTH DIRECTIONS PLACE THE MEMBERS BY <see cref="BitLayout.StartBitWithin"/>, and the width is
    /// <see cref="BitLayout.ExtentBits"/> — not a sum of the members' <see cref="BitLayout.RunBits"/>, which would
    /// misplace the members. A sum is only right while every member is "immediately following … an item of
    /// the SAME LEVEL" (§2023:8.5.1.6.3's one byte-sharing case); a member at a different level number starts at "the
    /// first bit position of the first available byte" and the skipped bits are implicit filler. MEASURED at
    /// b7004e6b on `01 BG GROUP-USAGE BIT. 05 B1 PIC 1(2) VALUE B"11". 03 B2 PIC 1(2) VALUE B"11".`:
    /// <c>DISPLAY BG</c> printed FOUR boolean positions while <c>FUNCTION LENGTH(BG)</c> — which reads the same
    /// walk through <c>AsIfPic</c> — answered TEN. The elementary face and the length disagreed about the same
    /// group.</para></summary>
    internal static IEnumerable<EmitMember> BitMembers(StructScope s, DataItem group)
    {
        var b = s.B;
        using var family = b.Family(EmitFamily.NationalAndBooleanData);
        yield return s.Returning(RecordStructMembers.AsBitsName, SeedNodes.StringType, BitArea(s, group));
        var carrier = s.Param("__b", SeedNodes.StringType);
        EmitExpr bits() => b.Load(s.Parameter(0, "__b", SeedNodes.StringType));
        // pad with boolean zeros / truncate to m (§2023:14.6.8.6)
        var statements = new List<EmitStmt> { s.Assign(s.Parameter(0, "__b", SeedNodes.StringType), SeedNodes.BoolStore(b, bits(), BitLayout.ExtentBits(group))) };
        foreach (var m in BitMembersOf(group))
        {
            int at = BitLayout.StartBitWithin(group, m);
            statements.AddRange(RunMemberFromBits(s, m, bits, at < 0 ? 0 : at));
        }
        // ⛔ THE IMPLICIT FILLER BETWEEN THE RUNS TAKES WHAT THE AREA HOLDS THERE (§2023:8.5.1.6.3 "implicitly described as a
        // filler elementary bit data item") — the positions are part of the m the group is described
        // with (§2023:13.18.29.4 GR1b), so a MOVE of m boolean positions to the group stores them all.
        foreach (var filler in BitLayout.FillersOf(group))
            if (filler.Kind is BitFillerKind.RunTail)
                statements.Add(s.Assign(s.StringPlace(filler.ClrName), b.Call(RuntimeRefs.CobolBits.Slice, null, bits(), s.I(filler.StartBit), s.I(filler.Bits))));
        yield return s.Mutating(RecordStructMembers.FromBitsName, [carrier], statements);
    }

    /// <summary>The members of <paramref name="group"/> that OCCUPY storage — a redefining child overlays its
    /// target and adds none (§2023:13.18.44), and a non-data child (a condition-name entry) is not a member at all.
    /// The one member list for every bit composition below, so they cannot walk different populations.</summary>
    private static IEnumerable<DataItem> BitMembersOf(DataItem group) =>
        group.StorageChildren.Where(c => c.IsGroup || c.IsElementary);

    /// <summary>⛔ THE ONE §2023:8.5.1.6.3 AREA COMPOSITION for a bit group: each member's boolean carrier placed at
    /// the bit position the walk gives it, with the implicit-filler zeros between and after them, for the
    /// group's whole <see cref="BitLayout.ExtentBits"/> — §2023:13.18.29.4 GR1b's "PICTURE 1(m), where m is the bit
    /// length of the group", on the emitted <c>AsBits()</c> face. The compile-time image seed is <see cref="BitAreaNode"/>, the same walk
    /// (<c>BitAreaParts</c>) over each member's INITIAL value, so the face and the seed cannot place the same member at two different positions.
    ///
    /// <para>The filler positions are §2023:8.5.1.6.3's — "implicit filler bit positions are generated … as needed to
    /// advance alignment to a required natural boundary for the next item within that group" and, at the end,
    /// "as needed to increase the number of bits to fill an integral number of characters". On the emitted face
    /// they are the owner's STORED filler fields (<see cref="BitLayout.FillersOf"/>), because "the filler bit positions
    /// are implicitly described as a filler elementary bit data item" and so hold what the last move put there; on the
    /// seed's face (<see cref="BitAreaNode"/>) they are ZEROS, the boolean initial state §2023:13.18.63 gives a
    /// position no VALUE reaches (the string backing the seed starts stores them itself).</para></summary>
    private static EmitExpr BitArea(StructScope s, DataItem group)
    {
        var stored = BitLayout.FillersOf(group).Where(f => f.Kind is BitFillerKind.RunTail).ToDictionary(f => f.StartBit);
        var parts = BitAreaParts(group, m => BitCarrierOf(s, m), n => SeedNodes.Text(s.B, new string('0', n)),
            (at, gap) => stored.TryGetValue(at, out var filler)
                ? (filler.Bits == gap ? s.Read(s.StringPlace(filler.ClrName))
                    : throw new InvalidOperationException($"the implicit filler after bit {at} of '{group.CobolName}' is {filler.Bits} bits, the walk's gap {gap} (kb/Work PB3564)"))
                : null);
        return s.Concat(parts);
    }

    /// <summary>The seed face of <see cref="BitAreaOf"/> as a node: the members' initial carriers placed by the same walk, the gaps zeros (the boolean initial state §2023:13.18.63 gives a position no VALUE reaches).</summary>
    internal static EmitExpr BitAreaNode(EmitBuilder b, DataItem group, Func<DataItem, EmitExpr> carrierOf)
    {
        var parts = BitAreaParts(group, carrierOf, n => SeedNodes.Text(b, new string('0', n)), (_, _) => null);
        return parts.Count > 0 ? SeedNodes.Concat(b, parts) : SeedNodes.Text(b, "");
    }

    /// <summary>THE one placement walk of §2023:8.5.1.6.3 over a bit group's run members, in either face: <paramref name="gapAt"/> may supply an explicit part for the gap that starts at a bit, else <paramref name="zeros"/> of its width.</summary>
    private static List<T> BitAreaParts<T>(DataItem group, Func<DataItem, T> carrierOf, Func<int, T> zeros, Func<int, int, T?> gapAt) where T : class
    {
        var parts = new List<T>();
        int at = 0;
        foreach (var m in BitMembersOf(group))
        {
            int start = BitLayout.StartBitWithin(group, m);
            if (start < 0) start = at;      // an unmodelled overlay chain — keep the composition total
            if (start > at) parts.Add(gapAt(at, start - at) ?? zeros(start - at));
            parts.Add(carrierOf(m));
            at = start + BitLayout.RunBits(m);
        }
        int total = BitLayout.ExtentBits(group);
        if (total > at) parts.Add(gapAt(at, total - at) ?? zeros(total - at));   // after a SYNCHRONIZED last member (§2023:13.18.55.4 GR2a)
        return parts;
    }

    /// <summary>Distribute one run member's slice of an unpacked bit carrier — THE one distributor, ridden by
    /// both the bit-group <c>FromBits</c> face and the record <c>FromImage</c> run loop (the
    /// FromImage copy lacked the OCCURS loop its sibling here had, so a <c>PIC 1(8) USAGE BIT OCCURS 3</c>
    /// member made the generated record fail backend compilation with CS0029 — the sixth instance of the
    /// two-arm-dispatch defect shape).</summary>
    private static IEnumerable<EmitStmt> RunMemberFromBits(StructScope s, DataItem m, Func<EmitExpr> carrier, int at)
    {
        var b = s.B;
        int per = m.IsGroup ? m.AsIfPic!.Length : m.Pic!.Length;
        // The receiving twin of BitCarrierOf's backing arm: the member's bits go into the first `per`
        // bit positions of the class backing, every other bit of it left as it was.
        if (BackingOf(m) is { } backing)
        {
            var place = s.StringPlace(backing);
            yield return s.Assign(place, b.Call(RuntimeRefs.CobolBits.WriteWindow, null, s.Read(place), s.I(0), b.Call(RuntimeRefs.CobolBits.Slice, null, carrier(), s.I(at), s.I(per))));
            yield break;
        }
        if (m.Occurs is { } o)
        {
            // The occurrences are one STRIDE apart (§2023:13.18.1.4 GR2 — an ALIGNED table's or member's),
            // each `per` wide.
            int stride = BitLayout.StrideBits(m);
            yield return s.ForEach(o, i =>
            {
                var slice = b.Call(RuntimeRefs.CobolBits.Slice, null, carrier(), s.Add(s.I(at), s.Times(s.Load(i), s.I(stride))), s.I(per));
                var element = b.ElementAt(s.Read(s.Place(m.ClrName, m.FieldTreeType())), s.Load(i));
                return [m.IsGroup ? b.Do(b.Call(RecordStructMembers.FromBits(StructScope.StructOf(m)), b.AddressOf(element), slice)) : s.Assign(element, slice)];
            });
            // The stored filler BETWEEN the occurrences (§2023:8.5.1.6.3) takes what the carrier holds there.
            if (BitLayout.TablePadOf(m) is { } pad)
                yield return s.Assign(s.StringPlace(pad.ClrName), b.Call(RuntimeRefs.CobolBits.StridePads, null, carrier(), s.I(at), s.I(per), s.I(stride), s.I(o)));
        }
        else
        {
            var slice = b.Call(RuntimeRefs.CobolBits.Slice, null, carrier(), s.I(at), s.I(per));
            var place = s.Place(m.ClrName, m.FieldTreeType());
            yield return m.IsGroup ? b.Do(b.Call(RecordStructMembers.FromBits(StructScope.StructOf(m)), b.AddressOf(place), slice)) : s.Assign(place, slice);
        }
    }

    /// <summary>A §2023:8.5.1.6.3 run member's BIT CARRIER expression — THE one carrier law: a bit
    /// leaf's '0'/'1' string field; a bit GROUP's <c>AsBits()</c>; a fixed-OCCURS member the concatenation of
    /// every occurrence's carrier (the AsImage run packer read the raw <c>string[]</c> field before, CS1503).</summary>
    private static EmitExpr BitCarrierOf(StructScope s, DataItem m)
    {
        var b = s.B;
        // ⛔ A TIER-B CANONICAL HAS NO FIELD OF ITS OWN NAME, only its class's one string backing (§2023:13.18.44.4 GR1 — the
        // shared area is addressed through the backing; PhysicalModel.BuildPhysicals), so its carrier is its first
        // WidthBits bits unpacked from that backing. `m.ClrName` named a field that does not exist.
        if (BackingOf(m) is { } backing)
            return b.Call(RuntimeRefs.CobolBits.ReadWindow, null, s.Read(s.StringPlace(backing)), s.I(0), s.I(BitLayout.WidthBits(m)));
        var field = s.Place(m.ClrName, m.FieldTreeType());
        if (m.Occurs is null) return m.IsGroup ? b.Call(RecordStructMembers.AsBits(StructScope.StructOf(m)), b.AddressOf(field, EmitRefKind.In)) : s.Read(field);
        EmitExpr occurrences = m.IsGroup
            ? s.ConvertAll(s.Read(field), StructScope.StructOf(m), SeedNodes.StringType, e => b.Call(RecordStructMembers.AsBits(StructScope.StructOf(m)), b.AddressOf(GroupImageCodec.ElementOf(e), EmitRefKind.In)))
            : s.Read(field);
        // ⛔ THE OCCURRENCES SIT ONE STRIDE APART, NOT ONE WIDTH (§2023:13.18.1.4 GR2): an ALIGNED table puts
        // every occurrence at the first bit of a byte, so the carrier carries the filler between them — the extent
        // BitLayout.TableBits states, which BitArea and the run packer both advance by. A table whose layout does not
        // depend on where in a byte it begins has stride = width, and keeps the plain concatenation.
        // ⛔ THAT FILLER IS STORED (§2023:8.5.1.6.3 "implicitly described as a filler elementary bit data item"): the
        // table's TablePad field holds the positions between the occurrences, so a group move that wrote them is read back.
        return !BitLayout.HasTablePad(m)
            ? b.Call(RuntimeRefs.String.Concat_StringArray, null, occurrences)
            : b.Call(RuntimeRefs.CobolBits.Strided, null, occurrences, s.I(BitLayout.StrideBits(m)),
                s.Read(s.StringPlace((BitLayout.TablePadOf(m) ?? throw new InvalidOperationException(
                    $"the strided bit table '{m.CobolName}' has no stored filler field (kb/Work PB3564)")).ClrName)));
    }

    /// <summary>The C# name of the string backing that STORES bit member <paramref name="m"/> when it is the canonical of a
    /// Tier-B REDEFINES class (<see cref="RedefinesTier.StringCanonical"/>), else null: such an item is no field of its
    /// own name, and every composer that reaches it as a §2023:8.5.1.6.3 run member or a bit-group member (the carrier
    /// face, the distributor, and <c>PhysicalModel.BuildPhysicals</c>' field) reads and writes the backing instead.
    /// A bit item is never an OCCURS data-name-2 (§2023:13.18.44.3 SR5), so the backing holds exactly one occurrence.</summary>
    private static string? BackingOf(DataItem m) =>
        m.IsCanonical && m.Class is { Tier: RedefinesTier.StringCanonical } cls && ReferenceEquals(cls.Canonical, m)
            ? cls.BackingClrName
            : null;

    /// <summary>The stored trailing filler of <paramref name="run"/> as the run's PACKED IMAGE carries it: the filler
    /// <see cref="BitLayout.RunTailOf"/> names when it fills exactly the characters the run occupies
    /// (<see cref="BitLayout.RunCharacters"/>), else null. The two are the same positions for every run of a group that
    /// begins on a byte of the record; a bit group that begins MID-BYTE measures the gap to its next run from that
    /// position (§2023:8.5.1.6.3), which no character image of it states — its elementary bit face
    /// (<c>AsBits</c>) is where those positions live, and its byte face is derived from that (<see cref="BitGroupFaces"/>).</summary>
    private static BitFiller? ImageTailOf(IReadOnlyList<DataItem> run)
    {
        var tail = BitLayout.RunTailOf(run);
        return tail is not null && BitLayout.RunBitsOf(run) + tail.Bits == BitLayout.RunCharacters(run) * BitLayout.BitsPerCharacter
            ? tail : null;
    }

    /// <summary>A §2023:8.5.1.6.3 run's PACKED image: its members' carriers back to back, then its stored trailing filler
    /// (<see cref="ImageTailOf"/>), packed over every position — so the slice is the whole of the characters the
    /// run occupies.</summary>
    internal static EmitExpr PackedRun(StructScope s, IReadOnlyList<DataItem> run)
    {
        var tail = ImageTailOf(run);
        var carriers = run.Select(m => BitCarrierOf(s, m)).ToList();
        if (tail is not null) carriers.Add(s.Read(s.StringPlace(tail.ClrName)));
        return SeedNodes.BitsPack(s.B, s.Concat(carriers), BitLayout.RunBitsOf(run) + (tail?.Bits ?? 0));
    }

    /// <summary>Distribute a §2023:8.5.1.6.3 run's slice of a group image — the <c>FromImage</c> half of
    /// <see cref="PackedRun"/> (D19): the run's LEADER field, <paramref name="width"/> characters at character
    /// <paramref name="off"/> of the image <c>__s</c>, unpacks the shared byte(s) ONCE and distributes the boolean positions
    /// back to each member in declaration order; the continuations have Width 0 and consume no slice.</summary>
    internal static IEnumerable<EmitStmt> RunFromImage(StructScope s, IReadOnlyList<DataItem> run, int off, int width, Func<EmitExpr>? imageRead = null)
    {
        var b = s.B;
        int runBits = BitLayout.RunBitsOf(run);
        // The run's stored trailing filler (§2023:8.5.1.6.3) is unpacked with it and stored back below.
        var tail = ImageTailOf(run);
        // ⚠ The carrier local is named for the run's OFFSET, not a bare `__bits`: a group may hold SEVERAL
        // runs (two bit items separated by a character item are two runs, §2023:8.5.1.6.3 — the character item
        // breaks the same-level adjacency), and they all land in this one method scope.
        var carrier = b.NewLocal($"__bits{off}", SeedNodes.StringType);
        yield return b.LocalDecl(carrier, b.Call(RuntimeRefs.CobolBits.Unpack, null,
            s.Substring(imageRead is null ? b.Load(s.Parameter(0, "__s", SeedNodes.StringType)) : imageRead(), s.I(off), s.I(width)), s.I(runBits + (tail?.Bits ?? 0))));
        EmitExpr bits() => b.Load(b.LocalAt(carrier));
        int at = 0;
        foreach (var m in run)
        {
            // THE one distributor — a bit GROUP member spreads to its subordinates
            // (FromBits, D20), a fixed-OCCURS member loops its occurrences.
            foreach (var statement in RunMemberFromBits(s, m, bits, at)) yield return statement;
            at = RecordLayout.ItemSize(RecordLayout.Plus(at, BitLayout.RunBits(m)));
        }
        // ⛔ WHAT THE IMAGE HELD AFTER THE LAST MEMBER IS THE FILLER'S VALUE NOW — MOVE "AB" TO G stores 'A''s low
        // seven bits here, and the next DISPLAY of G reads them back (§2023:14.9.25.4 GR4: the group move is an
        // alphanumeric move and so round-trips the bytes).
        if (tail is not null) yield return s.Assign(s.StringPlace(tail.ClrName), b.Call(RuntimeRefs.CobolBits.Slice, null, bits(), s.I(at), s.I(tail.Bits)));
    }
}
