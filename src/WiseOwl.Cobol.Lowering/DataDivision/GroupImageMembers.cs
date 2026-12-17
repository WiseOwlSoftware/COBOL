// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE WHOLE-GROUP IMAGE MEMBERS OF A RECORD STRUCT AS NODES (kb/Work PB7251; DESIGN §14.4): <c>AsImage()</c>, <c>FromImage(string)</c> and a national group's <c>AsNat()</c> and
/// <c>FromNat(string)</c>, built by <see cref="StructScope"/> as <see cref="MethodDecl"/>s a record struct's <see cref="TypeDecl"/> holds, member by member of the group's physical fields
/// (<see cref="PhysicalModel"/>). A bit group's faces are <see cref="BitImageCodec"/>'s. The variable-length group's members stay <see cref="GroupImageCodec"/>'s text.
/// </summary>
internal sealed partial class GroupImageCodec
{
    private static readonly PrimitiveType Str = SeedNodes.StringType;

    /// <summary>The image facility of a record struct: <c>AsImage()</c> for every <see cref="DataItem.ElementTransferImageCapable"/> group; <c>FromImage</c> (and the bit and national faces) only
    /// for the two-way <see cref="DataItem.ElementRecordImageCapable"/> ones - a group with a class-object leaf has a one-way image and no inverse (see
    /// <see cref="DataItem.TransferImageCapable"/>), while a pointer or message-tag leaf decodes its token.</summary>
    public IEnumerable<EmitMember> ImageMembers(StructScope s, DataItem group)
    {
        var members = phys.PhysicalChildrenOf(group);
        // ⛔ A BIT GROUP'S BYTE FACE IS ITS BIT FACE PACKED (§2023:13.18.29.4 GR1b): the bit codec emits both faces from the one §2023:8.5.1.6.3 area; the member-by-member run
        // packing below is for every other group.
        if (group.GroupUsage is GroupUsage.Bit && group.ElementImageCapable)
        {
            foreach (var member in BitImageCodec.BitGroupFaces(s, group)) yield return member;
            yield break;
        }
        yield return s.Returning(RecordStructMembers.AsImageName, Str, s.Concat([.. members.Select(f => AsImageNode(s, f))]));
        // ⛔ A RECEIVED MESSAGE IS STORED BY THIS SAME FromImage (§2023:14.9.31.4 GR1b: "The content of identifier-1 is the content of the message"): a tag's positions decode as a file
        // record's do, and a token of the SENDING run unit, which this one cannot decode, is resolved against the slots the message carries beside its image afterwards
        // (AsyncMessaging.Resolved), so there is no second receiving half to skip it.
        if (!group.ElementRecordImageCapable) yield break;   // one-way: no FromImage over an object leaf, which has no token
        var image = s.Param("__s", Str);
        var statements = new List<EmitStmt>
        {
            // pad/truncate to the image width
            s.Assign(s.Parameter(0, "__s", Str), SeedNodes.StrStore(s.B, s.B.Load(s.Parameter(0, "__s", Str)), members.Sum(f => f.Width))),
        };
        int off = 0;
        foreach (var f in members)
        {
            statements.AddRange(MemberFromImage(s, f, off));
            off = RecordLayout.Advance(off, f.Width);
        }
        yield return s.Mutating(RecordStructMembers.FromImageName, [image], statements);
        if (group.GroupUsage is GroupUsage.Bit) foreach (var member in BitImageCodec.BitMembers(s, group)) yield return member;
        if (group.GroupUsage is GroupUsage.National) foreach (var member in NatMembers(s, group)) yield return member;
    }

    /// <summary>A NATIONAL GROUP's elementary face (ISO §2023:13.18.29.4 GR2b — "a national group is treated as though it were an elementary data item of usage national and class and
    /// category national described with PICTURE N(m), where m is the length of the group"; D20): <c>AsNat()</c> is the group's m national CHARACTER positions and <c>FromNat</c> stores m of
    /// them back. The BYTE form stays <c>AsImage()</c>/<c>FromImage()</c> (the record / REDEFINES / file image), exactly as it does for a bit group — two faces of ONE composition, so they
    /// cannot disagree.
    /// <para>⛔ DERIVED FROM THE IMAGE, never a second walk over the children: §2023:13.18.29.3 SR3 requires that "all elementary items subordinate to the subject of the entry shall be
    /// explicitly or implicitly described as usage national", so every byte pair of a national group's image IS a national character position and the two faces are exactly
    /// <c>NationalImage.Bytes</c> and its inverse. That is why this needs no <c>BitImageCodec.BitAreaOf</c> analogue: the bit face exists because §2023:8.5.1.6.3 lets same-level bit items
    /// SHARE a byte, and national positions never share one.</para>
    /// <para>The receiving side fits in POSITIONS before serializing (<c>CobolString.Store</c> then <c>NatBytes</c>): padding the BYTES with 0x20 would manufacture U+2020 characters
    /// instead of the national spaces §2023:14.9.25.4's national move requires — the identical trap <c>NationalImage.WriteWindow</c> documents.</para></summary>
    private static IEnumerable<EmitMember> NatMembers(StructScope s, DataItem group)
    {
        // m — the as-if PICTURE N(m) length, THE ONE reader of it (DataItem.AsIfPic reads the same ImageWidth, which stays the CARRIER width: national leaves contribute character
        // positions to it, never bytes).
        int m = group.ImageWidth;
        var b = s.B;
        var self = s.Self;
        using var family = b.Family(EmitFamily.NationalAndBooleanData);
        yield return s.Returning(RecordStructMembers.AsNatName, Str,
            b.Call(RuntimeRefs.NationalImage.ReadWindow, null, b.Call(RecordStructMembers.AsImage(self), s.This), s.I(0), s.I(m)));
        var n = s.Param("__n", Str);
        yield return s.Mutating(RecordStructMembers.FromNatName, [n],
        [
            b.Do(b.Call(RecordStructMembers.FromImage(self), s.This,
                SeedNodes.NatBytes(b, SeedNodes.StrStore(b, b.Load(s.Parameter(0, "__n", Str)), m)))),
        ]);
    }

    // ── one member's slice of the image ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>One member's AsImage sub-expression: a scalar string field directly, a nested group's <c>AsImage()</c>, a NATIVE fixed-point leaf the BYTES it occupies
    /// (<c>CobolNum.FormatImage</c> with the leaf's own profile — its zoned digits for USAGE DISPLAY, its radix-2 / BCD bytes for BINARY / PACKED, §2023:13.18.60.4 GR4/GR11), or — for a
    /// fixed-OCCURS table — the concatenation of every occurrence's image (ISO §2023:14.9: a group move treats the whole group, INCLUDING every OCCURS position, as one alphanumeric item).</summary>
    private static EmitExpr AsImageNode(StructScope s, PhysicalModel.Physical f)
    {
        // D19 — a USAGE BIT run images as its PACKED bits (§2023:13.18.60.4 GR5), high-order first, and a run may span several FIELDS because §2023:8.5.1.6.3 puts same-level bit items at
        // successive bit positions. The run's leader packs every member's carrier concatenated; a continuation contributed Width 0 and images as "".
        // ⛔ THE RUN'S TRAILING FILLER IS PART OF THE PACK (§2023:8.5.1.6.3): the positions after the last member, up to the byte the next item starts on, are "a filler elementary bit data
        // item" of the group and have a field of their own (BitLayout.FillersOf), so the image carries what the last group move wrote there.
        if (f.BitRun is { } run) return BitImageCodec.PackedRun(s, run);
        if (f.Width == 0) return s.S("");
        // A class pointer/object leaf contributes its slice of the one-way transfer image, every occurrence at once: the pointer's storage image or the object's reserved placeholder
        // positions. Reached through the AsImage of a TransferImageCapable group; FromImage inverts it for a token leaf and is never emitted over an object leaf.
        if (f.SlotLeaf is { } slot) return SlotImage(s, f, slot);
        // ⛔ A NATIONAL LEAF IMAGES AS ITS BYTES: two per character position, high-order first (ISO §2023:13.18.60.4 GR8 leaves the size to the implementor — D-N1 pins two, UTF-16BE),
        // through the ONE serializer NationalImage.Bytes. ⛔ IT IS A TRANSFORM OVER THE CARRIER'S OWN CHARACTER IMAGE, NOT AN ALTERNATIVE TO IT (design D-N7): the USAGE decides only how a
        // character is SERIALIZED, so §2023:13.18.60.3 SR12's national-form numeric is its zoned digit run in national characters.
        return f.NatLeaf is not null ? SeedNodes.NatBytes(s.B, CarrierImage(s, f)) : CarrierImage(s, f);
    }

    /// <summary>A slot-carried leaf field's slice of a record struct's one-way transfer image, every occurrence of a fixed table at once: the field's current pointer image, or the placeholder.</summary>
    private static EmitExpr SlotImage(StructScope s, PhysicalModel.Physical f, DataItem slot)
    {
        var b = s.B;
        if (!SlotWindow.CarriesTokenImage(slot)) return SeedNodes.SlotPlaceholder(b, f.Width);
        if (f.Occurs == 0) return SlotImageOf(b, slot, s.Read(s.Place(f)));
        return b.Call(RuntimeRefs.String.Concat_StringArray, null,
            s.ConvertAll(s.Read(s.Place(f)), StructScope.Declared(f.Type) is ArrayType a ? a.Element : throw new InvalidOperationException($"the slot table '{f.Name}' is no array"), Str,
                element => SlotImageOf(b, slot, element)));
    }

    /// <summary>The storage image of the slot-carried item <paramref name="slot"/>'s value: <c>MessageTagImage.Of</c> for a message tag, else <c>PointerImage.Of</c> (data-, program- or function-pointer by
    /// the expression's static type; DOC-A.1-216, DOC-A.1-212).</summary>
    internal static EmitExpr SlotImageOf(EmitBuilder b, DataItem slot, EmitExpr value) => b.Call(slot.Pic!.Category switch
    {
        PicCategory.MessageTag => RuntimeRefs.MessageTagImage.Of,
        PicCategory.Pointer => RuntimeRefs.PointerImage.Of_ManagedPointer,
        PicCategory.ProgramPointer => RuntimeRefs.PointerImage.Of_ProgramPointer,
        PicCategory.FunctionPointer => RuntimeRefs.PointerImage.Of_FunctionPointer,
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
    }, null, value);

    /// <summary>The slot value the eight positions <paramref name="image"/> stand for — the inverse of <see cref="SlotImageOf"/>: the decoder of the slot-carried item's own category.</summary>
    internal static EmitExpr SlotFromImage(EmitBuilder b, DataItem slot, EmitExpr image) => b.Call(slot.Pic!.Category switch
    {
        PicCategory.MessageTag => RuntimeRefs.MessageTagImage.TagOf,
        PicCategory.Pointer => RuntimeRefs.PointerImage.DataPointerOf,
        PicCategory.ProgramPointer => RuntimeRefs.PointerImage.ProgramPointerOf,
        PicCategory.FunctionPointer => RuntimeRefs.PointerImage.FunctionPointerOf,
        _ => throw new InvalidOperationException($"'{slot.CobolName}' is slot-carried with no token image (kb/Work PB4838)"),
    }, null, image);

    /// <summary>The field's contribution to its group's image in its own CHARACTER alphabet — a nested group's <c>AsImage()</c>, a native fixed-point leaf's zoned/radix-2/BCD/IEEE image
    /// through its own profile, else the carrier string verbatim. <see cref="AsImageNode"/> serializes the result (a national leaf's characters become UTF-16BE byte pairs; every other
    /// leaf's are its bytes already).</summary>
    private static EmitExpr CarrierImage(StructScope s, PhysicalModel.Physical f)
    {
        var b = s.B;
        if (f.Occurs == 0)
        {
            if (f.IsGroupStruct) return b.Call(RecordStructMembers.AsImage(StructScope.StructOf(f.Source!)), b.AddressOf(s.Place(f), EmitRefKind.In));
            // A FLOAT leaf encodes through the IEEE lane (distinctly named so integer call sites stay unambiguous).
            return f.NumLeaf is { } leaf ? ImageOfCarrier(s.Ctx, b, s.Read(s.Place(f)), leaf) : s.Read(s.Place(f));
        }
        var element = StructScope.Declared(f.Type) is ArrayType a ? a.Element : throw new InvalidOperationException($"the table '{f.Name}' is no array");
        if (f.IsGroupStruct)
            return b.Call(RuntimeRefs.String.Concat_StringArray, null,
                s.ConvertAll(s.Read(s.Place(f)), element, Str, e => b.Call(RecordStructMembers.AsImage(StructScope.StructOf(f.Source!)), b.AddressOf(ElementOf(e), EmitRefKind.In))));
        if (f.NumLeaf is { } numeric)
            return b.Call(RuntimeRefs.String.Concat_StringArray, null, s.ConvertAll(s.Read(s.Place(f)), element, Str, e => ImageOfCarrier(s.Ctx, b, e, numeric)));
        return b.Call(RuntimeRefs.String.Concat_StringArray, null, s.Read(s.Place(f)));
    }

    /// <summary>The place a lambda's element read stands for: the element is a parameter, whose address a struct member is called on.</summary>
    internal static EmitPlace ElementOf(EmitExpr read) => read is Load { Place: { } place } ? place : throw new InvalidOperationException("a lambda element is no place");

    /// <summary>⛔ THE ONE ENCODE of a native numeric leaf's carrier: <c>CobolNum.FormatImage(value, profile)</c> of the overload C# binds for the carrier's type (a <c>long</c> enters the
    /// <c>Int128</c> overload through its implicit widening, which the tree states), or the float lane keyed on the ITEM's width (<c>FormatImageSingle</c> after an explicit <c>(float)</c>, a
    /// no-op on a <c>float</c> value, never a widening that would quiet a signaling NaN: §2023:14.9.25.4 GR6 c).</summary>
    internal static EmitExpr ImageOfCarrier(EmitContext ctx, EmitBuilder b, EmitExpr value, DataItem item)
    {
        var pic = item.Pic!;
        if (pic.IsFloat)
            return SeedNodes.FormatImageFloat(ctx, b, pic.IsSingle ? b.Convert(value, SeedNodes.SingleType, ConversionKind.Identity) : value, item, pic.IsSingle);
        var narrowed = value.Type is PrimitiveType { Kind: Primitive.Int64 } ? SeedNodes.ToInt128(b, value) : value;
        return SeedNodes.FormatImage(ctx, b, narrowed, item);
    }

    /// <summary>⛔ THE ONE carrier decoder — the inverse of <see cref="CarrierImage"/>: the member's CHARACTER image (<paramref name="chars"/>) as its stored carrier. A native fixed-point leaf
    /// decodes through its own profile and is cast to its CLR storage type; a FLOAT leaf takes the IEEE bit-reinterpretation lane, because the Int128 lane's cast would numerically CONVERT the
    /// parsed integer; every string-shaped field is its characters already. An incompatible position — e.g. the spaces a short record's pad legitimately deposits — decodes deterministically per
    /// ISO §2023:14.6.13.2 (see CobolNum).</summary>
    internal static EmitExpr CarrierFromChars(EmitContext ctx, EmitBuilder b, DataItem leaf, EmitExpr chars)
    {
        var pic = leaf.Pic!;
        var type = CarrierTypes.Of(leaf.Carrier);
        if (pic.IsFloat) return b.Convert(SeedNodes.ParseImageFloat(ctx, b, chars, leaf, pic.IsSingle), type, ConversionKind.Identity);
        return SeedNodes.FromInt128(b, b.Call(RuntimeRefs.CobolNum.ParseImage, null, chars, SeedNodes.Profile(ctx, b, leaf)), type);
    }

    private static EmitExpr CarrierFromChars(StructScope s, PhysicalModel.Physical f, EmitExpr chars) =>
        f.NumLeaf is { } leaf ? CarrierFromChars(s.Ctx, s.B, leaf, chars) : chars;

    /// <summary>Distribute the slice of the image at <paramref name="off"/> into one member: a scalar string field gets its substring; a nested group gets <c>FromImage</c>; a NATIVE fixed-point leaf
    /// decodes its byte slice (<c>CobolNum.ParseImage</c> with the leaf's own profile, cast to its CLR storage type); a fixed-OCCURS table loops its occurrences, each taking its per-occurrence
    /// width in source order (the array elements are value-type structs/strings, mutated in place).
    /// <para>ONE profile, never an image-specific override: since the image IS the item's bytes, a BINARY/PACKED leaf's sign lives in those bytes (two's complement / the sign nibble) and its
    /// <c>SignKind</c> — a DISPLAY concern — is not consulted at all.</para></summary>
    private static IEnumerable<EmitStmt> MemberFromImage(StructScope s, PhysicalModel.Physical f, int off, Func<EmitExpr>? imageRead = null)
    {
        var b = s.B;
        // the image is the method's parameter __s, or the local a variable-length group's FromVarImage keeps it in
        Func<EmitExpr> image = imageRead ?? (() => b.Load(s.Parameter(0, "__s", Str)));
        // D19 — a USAGE BIT run's slice is unpacked once at its leader (BitImageCodec.RunFromImage); the continuations have Width 0 and consume no slice.
        if (f.BitRun is { } run) return BitImageCodec.RunFromImage(s, run, off, f.Width, image);
        if (f.Width == 0) return [];   // a run continuation — its value came from the leader's unpack
        // ⛔ A POINTER OR MESSAGE-TAG LEAF DECODES ITS TOKEN: the inverse of SlotImage, through the decoder of the leaf's own category, every occurrence of a fixed table in turn. Reached
        // only through a group whose every slot leaf CarriesTokenImage (DataItem.ElementRecordImageCapable) - an object leaf never gets a FromImage.
        if (f.SlotLeaf is { } slot)
        {
            if (f.Occurs == 0) return [s.Assign(s.Place(f), SlotFromImage(b, slot, s.Substring(image(), s.I(off), s.I(f.Width))))];
            int unit = f.Width / f.Occurs;
            return [s.ForEach(f.Occurs, i => [s.Assign(Element(s, f, i), SlotFromImage(b, slot, s.Substring(image(), s.At(off, i, unit), s.I(unit))))])];
        }
        // ⛔ THE INVERSE OF AsImageNode's national arm: decode the UTF-16BE byte pairs back to the leaf's character positions through NationalImage.ReadWindow — the inverse
        // NationalImage.Bytes names, never a second decoder. A pair the image is too short to hold decodes as the NATIONAL space, which is exactly §2023:14.9.30.4 GR15's fill for a national
        // record area. The carrier decoder then turns those characters into the carrier (design D-N7): a string for the category-national/national-edited/boolean forms, the native
        // fixed-point value for §2023:13.18.60.3 SR12's national-form NUMERIC.
        if (f.NatLeaf is { } nat)
        {
            int pos = NationalWindow.PositionsOf(nat)!.Value;
            if (f.Occurs == 0)
                return [s.Assign(s.Place(f), CarrierFromChars(s, f, b.Call(RuntimeRefs.NationalImage.ReadWindow, null, image(), s.I(off), s.I(pos))))];
            int stride = RecordLayout.ItemSize(RecordLayout.Product(WiseOwl.Cobol.Runtime.NationalImage.BytesPerNational, pos));
            return [s.ForEach(f.Occurs, i => [s.Assign(Element(s, f, i),
                CarrierFromChars(s, f, b.Call(RuntimeRefs.NationalImage.ReadWindow, null, image(), s.At(off, i, stride), s.I(pos))))])];
        }
        if (f.Occurs == 0)
            return [f.IsGroupStruct
                ? b.Do(s.CallOn(RecordStructMembers.FromImage(StructScope.StructOf(f.Source!)), s.Place(f), s.Substring(image(), s.I(off), s.I(f.Width))))
                : s.Assign(s.Place(f), CarrierFromChars(s, f, s.Substring(image(), s.I(off), s.I(f.Width))))];
        int elem = f.Width / f.Occurs;   // per-occurrence width (Width = elem × Occurs, exact by construction)
        return [s.ForEach(f.Occurs, i => [f.IsGroupStruct
            ? b.Do(s.CallOn(RecordStructMembers.FromImage(StructScope.StructOf(f.Source!)), Element(s, f, i), s.Substring(image(), s.At(off, i, elem), s.I(elem))))
            : s.Assign(Element(s, f, i), CarrierFromChars(s, f, s.Substring(image(), s.At(off, i, elem), s.I(elem))))])];
    }

    /// <summary>The element <paramref name="i"/> of the table field <paramref name="f"/>.</summary>
    internal static ElementPlace Element(StructScope s, PhysicalModel.Physical f, Local i) => s.B.ElementAt(s.Read(s.Place(f)), s.Load(i));
}
