// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The Roslyn backend's sole renderer of a <see cref="Place"/> lvalue to C# read/write text
/// (DESIGN-codegen-backend §2.3). Keeping ALL C# text on the backend side of the bind→emit seam is what makes the
/// bound tree backend-neutral (the G4 invariant): a <see cref="Place"/> carries STRUCTURE (an access path, subscript
/// <c>BoundExpr</c>s, a ref-mod span, resolved <see cref="DataItem"/>s), never call text, so a future CIL backend can
/// consume the same tree. Every runtime call this renderer emits routes through <see cref="RuntimeApi"/>.
/// <para>Rendering is context-free (it reads only the <see cref="Place"/>'s own structure + <see cref="RuntimeApi"/>),
/// so this is a <c>static</c> class like <see cref="RuntimeApi"/> — no <c>EmitContext</c> is threaded. It lives in
/// <c>CodeGen</c>, never <c>Binding</c>: the binder produces the structural <see cref="Place"/>, the backend renders
/// it (the binder never references this type — that would invert the layering the seam exists to enforce).</para>
/// <para><b>Migration (P7 Step 11, subtype-at-a-time).</b> Consumers are routed through <see cref="Read"/>/
/// <see cref="Write"/> FIRST (each routing is byte-identical — the shim below forwards to the legacy
/// <see cref="Place.Read"/>/<see cref="Place.Write"/>); THEN each <see cref="Place"/> subtype is converted to
/// structure one at a time, its rendering moving into an explicit arm here while the still-string subtypes keep
/// delegating. When every subtype and consumer is migrated, <see cref="Place.Read"/>/<see cref="Place.Write"/> are
/// deleted and the neutrality reflection test (DESIGN-codegen-backend §6 R5) locks the invariant.</para>
/// </summary>
internal static class PlaceRenderer
{
    /// <summary>⛔ THE ONE CODEGEN-TIME INTEGER COUNT READ — data-name-1 of an OCCURS DEPENDING table (§2023:13.18.38.4
    /// GR7's "current number of occurrences"), a RECORD VARYING DEPENDING length, a report DEPENDING count — as the
    /// <c>long</c> the runtime positions by. A numeric item reads through its OWN profile
    /// (<c>CobolPosition&lt;PositionUse.Subscript&gt;.Read(x, _P_n)</c>): the count is a numeric SENDING item referenced during item identification,
    /// so §2023:14.6.13.2 GR2's EC-DATA-INCOMPATIBLE check applies to a count stored as its character image exactly
    /// as it does to a subscript (the profile-less read decoded that image through a tolerant
    /// digit scan, so the condition was unreachable and a signed image's sign was dropped). Every emitter that
    /// needs a count calls THIS, never <c>RuntimeApi.PositionRead(Read(p), …)</c> by hand.</summary>
    public static string CountRead(Place p) => p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false }
        ? RuntimeApi.PositionRead(Read(p), p.Item.ProfileName, refMod: false)
        : RuntimeApi.PositionDigits(Read(p));

    /// <summary>A C# expression that reads <paramref name="p"/>'s current value: the node <see cref="PlaceTree.Read"/> builds, as a hole, where the unit has a tree and the place builds
    /// (the text's caller composes text around it until its family converts); the text below for a form no tree is stated for yet and for a unit that has no tree.</summary>
    public static string Read(Place p)
    {
        if (TreeEmission.Current is { } tree)
        {
            using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
            if (tree.Places.TryRead(p, out var node)) return EmitHole.Text(node);
        }
        return ReadText(p);
    }

    private static string ReadText(Place p) => p switch
    {
        // A reference-modified slice inner(start:length) (ISO §2023:8.4.3.3): a substring of the inner field's image.
        RefModPlace r => RuntimeApi.StrRefMod(Read(r.Inner), RmStart(r), RmLen(r), r.AllowZeroLength),
        // A NUMERIC item viewed as its character image (ISO §2023:8.4.3.3.4 GR6 ref-mod; §2023:13.18.45 a RENAMES span leaf):
        // the BYTES it occupies — its zoned digits for USAGE DISPLAY, its radix-2 / BCD bytes for BINARY / PACKED
        // (V59), which is what a span over it renames.
        // ⛔ A NATIVE FLOAT carrier takes the IEEE lane: FormatImage has no float overload (the
        // runtime names the float lanes distinctly — an integer argument would be ambiguous between Int128 and
        // float), so this arm was a CS1503 on the first NATIVE float read through its image, e.g. a COMP-1
        // argument crossing to a windowed COMP-1 formal. An image-stored float is already its image.
        NumericImagePlace n => n.Inner.Item is { Pic.IsFloat: true, StoreAsImage: false }
            ? NumericRenderer.ImageOfCarrier(Read(n.Inner), n.Inner.Item)
            : RuntimeApi.NumFormatImage(Read(n.Inner), n.Inner.Item.ProfileName),
        // A NATIONAL cell viewed as its STORAGE BYTES (a RENAMES THROUGH alias's leaf, §2023:13.18.45.4 GR2): its characters serialized as UTF-16BE pairs (D-N1), the same NationalImage.Bytes every other storage
        // image uses.
        NationalBytesPlace b => RuntimeApi.NatBytes(Read(b.Inner)),
        // A GROUP viewed as its character image for reference modification (ISO §2023:8.4.3.3.3 SR1 / §2023:8.4.3.3.4 GR6),
        // READ: §2023:8.4.3.3.4 GR5 makes the unique data item "a subset of the data item referenced by
        // identifier-1", so a ref-mod READ references the group as a SENDING operand and an occurs-depending group
        // sends only its CURRENT-count part under BOTH §2023:13.18.38.4 GR8 arms — GR8a (data-name-1 outside) and GR8b
        // ("included in the same group and the group data item is referenced as a sending operand"). A position
        // past the count is therefore EC-BOUND-REF-MOD, never a read of the unused table area (the slice is not gated on data-name-1 lying OUTSIDE, and a depending-inside
        // group does not read the MAXIMUM image). The receiving direction is GroupImageAs(…, Receiving) — the splice base in the Write arm below.
        GroupImagePlace g => GroupImageAs(g.Inner, AccessDir.Sending, "reference modification of group"),
        // A BIT GROUP reference-modified in BIT POSITIONS (ISO §2023:8.4.3.3.4 GR5a; §2023:8.4.3.3.3 SR1's last sentence;
        // §2023:13.18.29.4 GR1b's as-if PICTURE 1(m)). AsBits() is the generated unpacked boolean
        // string (BitImageCodec.EmitBitMethods, already emitted for every bit group); the RefModPlace above
        // then slices IT, so GR5a's units are structural rather than a per-site adjustment. ⛔ THROUGH THE ONE
        // BIT READER, which carries §2023:13.18.38.4 GR8a's current-extent arm exactly as the GroupImagePlace arm
        // above does — the capability guard the image twin also carries is UNREACHABLE here and deliberately
        // absent: §2023:13.18.29.3 SR1 bars a variable-length group from GROUP-USAGE and SR2 forces every subordinate
        // elementary item to be usage bit / category boolean, so a bit group is always image-capable.
        BitImagePlace b => ElementaryAs(b.Inner, GroupValueChannel.Bits, AccessDir.Sending),
        // A NATIONAL GROUP reference-modified in NATIONAL POSITIONS (§2023:8.4.3.3.4 GR5a's "otherwise … character
        // positions" — the item's OWN characters; §2023:13.18.29.4 GR2b's as-if PICTURE N(m)). The
        // national twin of the bit arm above, through THE ONE national reader.
        NatImagePlace n => ElementaryAs(n.Inner, GroupValueChannel.National, AccessDir.Sending),
        // A level-66 RENAMES alias (ISO §2023:13.18.45): concatenate the spanned leaves' STORAGE images — each leaf is its
        // cell's bytes or a byte slice of them (PlaceBuilder.SpanLeafPlace), the alias being "an alphanumeric
        // group item" over the record's storage (§2023:13.18.45.4 GR2).
        RenamesPlace n => n.Leaves.Count == 1
            ? Read(n.Leaves[0])
            : "(" + string.Join(" + ", n.Leaves.Select(Read)) + ")",
        // An ODO group operand read plainly (not as a GR8 slice) is the struct lvalue — the inner member place.
        OdoGroupPlace o => Read(o.Inner),
        // ⛔ A DYNAMIC-LENGTH LINKAGE item is read through a description that does not own its storage: §2023:14.2.3 GR8 makes a formal occupy "the same storage area as the argument", which the caller wrote
        // through ITS DYNAMIC LENGTH clause, so §2023:14.6.13.2 GR5's agreement with THIS one is asked at every sending
        // read. Every other dynamic-length item was stored only through its own description, whose store truncates
        // to the maximum, so it always agrees and renders the plain field (no scaffolding).
        MemberPlace m when PlaceFacts.ReadsForeignDynamicLength(m.Item) =>
            RuntimeApi.DynAgree(RenderPath(m.Path, AccessDir.Sending), m.Item.DynMaxSize),
        // A direct member/fixed-table access — the structural path rendered as a C# lvalue.
        MemberPlace m => RenderPath(m.Path, AccessDir.Sending),
        // A subscripted OCCURS DYNAMIC element read — the trailing DynTableSegment renders RefSending (§2023:8.5.1.9.2).
        DynTablePlace d => RenderPath(d.Path, AccessDir.Sending),
        // A Tier-B REDEFINES view (§2023:13.18.44): the (offset, width) character window over the class's ONE backing —
        // or, for a USAGE BIT member, its BIT window over the same backing: §2023:13.18.44.4 GR1 states
        // the storage association in BITS and §2023:13.18.29.4 GR1c sends a bit group's members through §2023:8.5.1.6.3, so
        // the member's positions are bit positions and its VALUE is the boolean carrier they hold — never the
        // characters of the byte that happens to contain them.
        RedefViewPlace { Coding: BitWindow b } v => RuntimeApi.BitsReadWindow(
            RenderPath(v.Backing, AccessDir.Sending), $"(int)({PositionRenderer.Render(b.Offset)})", b.Bits.ToString()),
        // A NATIONAL member of the class: its window is still the byte window
        // above, but a national character position occupies TWO of those bytes (ISO §2023:13.18.60.4 GR8 leaves the
        // size to the implementor; D-N1 pins two), so the read TRANSCODES the UTF-16BE pair back to the
        // member's value carrier — exactly as the bit arm reads a boolean carrier rather than the characters of
        // the byte that holds it. The offset is 0-based here (the runtime window helpers count from zero,
        // unlike the 1-based CobolString ref-mod the identity arm below uses).
        RedefViewPlace { Coding: NationalWindow n } v => RuntimeApi.NatReadWindow(
            RenderPath(v.Backing, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})", n.Positions.ToString()),
        // A POINTER-CLASS member of the class: its value is a MANAGED
        // REFERENCE, not bytes, so it rides the same storage area's SLOT at the same byte offset its reserved
        // bytes occupy. The null state is the item's own DefaultInitializer, which is how §2023:14.9.3.4 GR9's
        // "data items of class object or class pointer in the allocated storage are initialized to null"
        // becomes a property of an unwritten slot rather than of a seeding loop. Reading the CELL (not the
        // backing string) is what makes the two halves provably one area — and it goes through the SAME cell
        // property whose GR3/GR4 deref guard the byte half already fires.
        RedefViewPlace { Coding: SlotWindow s } v => RuntimeApi.PtrSlotRead(
            RenderPath(s.Cell, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})",
            v.ViewItem.EmitElementType(), v.ViewItem.Pic!.DefaultInitializer),
        // A DYNAMIC-LENGTH member of a cell-backed class: its content rides the cell's dynamic
        // slot (§2023:8.5.1.10.3 — "located elsewhere"), so every description sharing the cell reads the same content —
        // and any of them may have written it, so the read asks §2023:14.6.13.2 GR5's agreement with THIS member's
        // DYNAMIC LENGTH clause (an EXTERNAL record described LIMIT 20 in one program and LIMIT 5 in
        // another).
        RedefViewPlace { Coding: DynSlotWindow d } v => RuntimeApi.DynAgree(
            RuntimeApi.CellDynRead(RenderPath(d.Cell, AccessDir.Sending), PositionRenderer.Render(d.Ordinal),
                national: v.ViewItem.ImageUnit > 1), v.ViewItem.DynMaxSize),
        // A VARIABLE-LENGTH GROUP of a cell-backed class: read as its contiguous image at its
        // current extent — §2023:8.5.1.11.2, the same composition a declared group's CurrentImage() performs.
        // (A plain read is the group's MAXIMUM image: the OCCURS DEPENDING count is an operand decision, made by
        // VarGroupCurrentImage through OdoGroupPlace — §2023:13.18.38.4 GR8.)
        RedefViewPlace { Coding: VarGroupWindow g } v => CellVarContiguous(v, g, g.Odo.Max.ToString()),
        RedefViewPlace v => ByteWindowRead(v),
        // The OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.4 GR15): a read-only view over the table's current capacity.
        CapacityRegisterPlace c => $"{RenderPath(c.Table, AccessDir.Sending)}.Capacity",
        // A REPORT SECTION sum counter (§2023:13.18.54.4 GR1/GR4/GR12): RWCS engine state, read at the counter's own
        // scale and landed in the counter's own CLR carrier. The identity is the ENTRY's
        // ordinal, never GR5's data-name.
        ReportSumCounterPlace s => RuntimeApi.ReportSumImage(s.ReportIndex, s.Depth, SumAddress(s), s.RegisterItem.ProfileName),
        // A report's PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1 — a temporary unsigned integer maintained per report):
        // RWCS engine state, scale 0. Reachable on the SENDING side only through a receiving place that is then
        // read back (a rounded/size-error resultant); the plain sending reference is BoundReportCounterRef, and
        // BOTH render through the one RuntimeApi spelling.
        ReportPageCounterPlace pc => RuntimeApi.ReportCounterRead(pc.ReportIndex, pc.Depth, isPage: true),
        // The X3.23-1985 DEBUG-ITEM register / member (VCR 7.17): a read-only view over the program's __dbgItem.
        DebugRegisterPlace d => DebugRead(d.Member),
        // The predefined object reference EXCEPTION-OBJECT (ISO §2023:8.4.3.6.4 GR1 — "references the current exception
        // object. If an exception object is not associated with the current exception, EXCEPTION-OBJECT is set to
        // null"; GR2 — "There is one instance of EXCEPTION-OBJECT in a run unit"), which IS the run unit's one
        // ExceptionState. The SAME expression SET … TO EXCEPTION-OBJECT already renders (OoEmitter), now reachable
        // from every sending position because the resolver knows the name.
        ExceptionObjectPlace => RuntimeApi.ExceptionObjectRead,
        // A table(ALL) intrinsic argument (ISO §2023:15.3) is an ENUMERATION, never a single value — the
        // intrinsic argument-list renderers expand it (IntrinsicRenderer.ArgArray); reaching a read here is a
        // renderer that forgot to, and it must fail at compile time rather than emit an unbound index variable.
        TableAllPlace a => throw new System.InvalidOperationException(
            $"a table(ALL) argument over '{a.Element.Item.CobolName ?? a.Element.Item.ClrName}' reached a single-value read — the argument-list renderer must enumerate it"),
    };

    /// <summary>The C# read expression for a DEBUG-ITEM register member (X3.23-1985, VCR 7.17) — the C# text the
    /// structural <see cref="DebugRegisterMember"/> selector maps to (kept on the RENDERER, never in the Place).</summary>
    private static string DebugRead(DebugRegisterMember m) => m switch
    {
        DebugRegisterMember.Item => "__dbgItem.Image",
        DebugRegisterMember.Line => "__dbgItem.DebugLine",
        DebugRegisterMember.Name => "__dbgItem.DebugName",
        DebugRegisterMember.Sub1 => "__dbgItem.DebugSub1",
        DebugRegisterMember.Sub2 => "__dbgItem.DebugSub2",
        DebugRegisterMember.Sub3 => "__dbgItem.DebugSub3",
        DebugRegisterMember.Contents => "__dbgItem.DebugContents",
        _ => throw new System.InvalidOperationException($"unknown DEBUG-ITEM member '{m}'"),
    };

    /// <summary>The C# store statement for a DEBUG-ITEM register member, the write twin of <see cref="DebugRead"/>.</summary>
    private static string DebugWrite(DebugRegisterMember m, string rhs) => m switch
    {
        DebugRegisterMember.Item => $"__dbgItem.StoreImage({rhs});",
        DebugRegisterMember.Line => $"__dbgItem.StoreLine({rhs});",
        DebugRegisterMember.Name => $"__dbgItem.StoreName({rhs});",
        DebugRegisterMember.Sub1 => $"__dbgItem.StoreSub(1, {rhs});",
        DebugRegisterMember.Sub2 => $"__dbgItem.StoreSub(2, {rhs});",
        DebugRegisterMember.Sub3 => $"__dbgItem.StoreSub(3, {rhs});",
        DebugRegisterMember.Contents => $"__dbgItem.StoreContents({rhs});",
        _ => throw new System.InvalidOperationException($"unknown DEBUG-ITEM member '{m}'"),
    };

    /// <summary>A C# statement (with trailing <c>;</c>) that stores <paramref name="rhs"/> into <paramref name="p"/>: the node <see cref="PlaceTree.Write"/> builds, as a hole (<see cref="UnconvertedCallerStoreHole"/>),
    /// where the unit has a tree and the place builds; the text below for a form no tree is stated for yet and for a unit that has no tree.</summary>
    public static string Write(Place p, string rhs) =>
        TreeEmission.Current is { } tree && UnconvertedCallerStoreHole.TryWrite(tree, p, rhs, out string statement) ? statement : WriteText(p, rhs);

    private static string WriteText(Place p, string rhs) => p switch
    {
        // Splice the new slice back into the inner field, preserving its width. A BOOLEAN receiver pads with
        // boolean-zero (§2023:14.6.8.6; §2023:8.4.3.3.4 GR5a); every other category keeps the space fill.
        // ⛔ THE PAD READS OperandPic, NOT RAW Pic (the other arm that must agree
        // is MoveEmitter.SliceStore's figurative fill, which must make the same OperandPic read).
        // `Pic` is NULL for any GROUP, so a BIT-GROUP slice padded with SPACE where §2023:14.6.8.6 requires the value
        // be "transferred … into the corresponding boolean positions of the receiving data item, with zero fill
        // or truncation to the right". `OperandPic` is the ONE category reader — it answers the bit group's as-if
        // PICTURE 1(m) (Boolean), which is what RefModPlace.Category on the very next line of Place.cs already
        // used; D20's consumer-switch sweep named that site and omitted these two, and that omission IS the bug.
        // The characters a boolean slice RECEIVES are converted to boolean positions first (D-B5 '1' to
        // one, every other character to zero): the splice fits them, it does not judge them.
        RefModPlace r => Write(r.Inner, RuntimeApi.StrSpliceInto(SpliceBase(r.Inner), RmStart(r), RmLen(r),
            r.Inner.Item.OperandPic is { Category: PicCategory.Boolean } ? RuntimeApi.BoolFromCharacters(rhs) : rhs,
            r.Inner.Item.OperandPic is { Category: PicCategory.Boolean } ? "'0'" : null, allowZeroLength: r.AllowZeroLength)),
        // Decode the spliced image back into the typed field (via the FormatImage/StoreImage pair — the same
        // bytes the read produced, so a splice round-trips whatever the item's byte form is).
        // The float twin of the read arm above — the IEEE decode, narrowed to the carrier type.
        NumericImagePlace n => n.Inner.Item is { Pic.IsFloat: true, StoreAsImage: false }
            ? Write(n.Inner, NumericRenderer.CarrierOfImage(rhs, n.Inner.Item))
            : Write(n.Inner, RuntimeApi.NumStoreImage(rhs, n.Inner.Item.ProfileName, Read(n.Inner))),
        // The receiving twin of the national-bytes read above: the cell's positions decoded out of its byte image
        // (NationalImage.ReadWindow, the one inverse of NatBytes). A byte slice that split a character was spliced
        // into the cell's WHOLE image first (the RefModPlace arm), so the decode always sees whole pairs.
        NationalBytesPlace b => Write(b.Inner, RuntimeApi.NatReadWindow(rhs, "0", b.Inner.Item.ImageWidth.ToString())),
        // The spliced group image goes back through the ONE group-image store.
        GroupImagePlace g => WriteGroupImage(g.Inner, rhs, "reference modification into group"),
        // The spliced BOOLEAN string goes back through the generated FromBits, which distributes the boolean
        // positions to the subordinates (the receiving twin of the BitImagePlace read arm; the
        // same distribution the `MemberPlace { Item.IsAsIfElementary: true }` bit arm below performs for a whole
        // bit-group receiver, now reached through the ref-mod slice as well). ⛔ THROUGH THE ONE BIT WRITER,
        // which carries §2023:13.18.38.4 GR8's DependingInside direction split exactly as WriteGroupImage does.
        BitImagePlace b => ElementaryWrite(b.Inner, rhs, GroupValueChannel.Bits, AccessDir.Receiving),
        // The spliced NATIONAL string goes back through the generated FromNat (the receiving twin
        // of the NatImagePlace read arm, and the national twin of the bit arm above).
        NatImagePlace n => ElementaryWrite(n.Inner, rhs, GroupValueChannel.National, AccessDir.Receiving),
        RenamesPlace n => WriteRenames(n, rhs),
        // A WHOLE bit or national group receiver that also carries an occurs-depending table takes GR8's direction
        // split through the ONE writer of its channel — this arm must precede the plain ODO unwrap below, which would
        // otherwise hand the MemberPlace arm the MAXIMUM length for a GR8a (depending-outside) receiver (the split belongs to the bit or
        // national writer, not to the byte-image one).
        OdoGroupPlace { Item.IsAsIfElementary: true } o => ElementaryWrite(o, rhs, ChannelOf(o.Item), AccessDir.Receiving),
        OdoGroupPlace o => Write(o.Inner, rhs),
        // A bit / national GROUP receiving as an ELEMENTARY item (§2023:13.18.29.4 GR1b/GR2b; D20): the value is
        // its as-if picture's string — the bit string for a bit group (the ONE bit writer's FromBits distributes
        // the boolean positions to the subordinates), the national character image for a national group (the ONE
        // group-image store). ⛔ BOTH structural shapes: an element of a dynamic-capacity
        // table that is a bit / national group is a DynTablePlace, and must not fall to the plain dynamic-table
        // assignment below — `RefReceiving(i) = "<bits>"`, CS0029 on legal source. The writers reach it through
        // GroupTarget's RefReceiving, so the element is created (§2023:8.5.1.9.3) and then distributed.
        // ⛔ THE NATIONAL WRITER, not the byte-image one: a national group's as-if PICTURE N(m) value is
        // m NATIONAL POSITIONS, and its image is the 2m BYTES they occupy.
        Place { Item.IsAsIfElementary: true } m when m is MemberPlace or DynTablePlace =>
            ElementaryWrite(m, rhs, ChannelOf(m.Item), AccessDir.Receiving),
        // A member/fixed-table store — the structural path as an assignment target.
        MemberPlace m => $"{RenderPath(m.Path, AccessDir.Sending)} = {rhs};",
        // A dynamic-table store uses RefReceiving, which grows-and-seeds past the current capacity (§2023:8.5.1.9.3).
        DynTablePlace d => $"{RenderPath(d.Path, AccessDir.Receiving)} = {rhs};",
        RedefViewPlace v => Received(v, WriteView(v, rhs)),
        // Unreachable: SET Format 14 routes to BoundSetCapacity, and any other store into the CAPACITY register is
        // rejected COBOL1523 at bind time (§2023:13.18.38.3 SR30–32). The backstop for a receiver path that forgot the gate.
        CapacityRegisterPlace => throw new System.InvalidOperationException(
            "the CAPACITY register is set only by SET Format 14 (ISO §2023:13.18.38.3 SR30-32); a direct store must be "
            + "rejected COBOL1523 at bind time and never reach PlaceRenderer.Write"),
        // A REPORT SECTION sum counter as a RECEIVER — ISO §2023:13.18.54.4 GR12: "It is permissible for procedure
        // division statements to alter the content of sum counters." The store goes to the RWCS engine, at the
        // counter's own scale (GR1); there is no storage to write.
        ReportSumCounterPlace s => RuntimeApi.ReportSumStoreImage(s.ReportIndex, s.Depth, SumAddress(s), rhs, s.RegisterItem.ProfileName),
        // A report's PAGE-COUNTER as a RECEIVER — ISO §2023:8.4.3.15.3 SR1 admits it wherever an integer data item
        // may appear, and SR3 bars only LINE-COUNTER from the receiving side. The store goes to the RWCS engine;
        // there is no storage to write.
        ReportPageCounterPlace pc => RuntimeApi.ReportPageCounterWrite(pc.ReportIndex, pc.Depth, rhs),
        // A program store into the X3.23-1985 DEBUG-ITEM register or a member (reference-modified too, through the RefModPlace splice above):
        // the standard states how the facility updates the register (general rule 11) and no rule against a program's store, so it lands
        // in the program-instance __dbgItem, as GnuCOBOL 3.2 does.
        DebugRegisterPlace d => DebugWrite(d.Member, rhs),
        // Unreachable by RULE: ISO §2023:8.4.3.6.3 SR1 — "EXCEPTION-OBJECT shall not be specified as a receiving
        // operand" — is screened at the ONE receiving chokepoint (ExpressionBinder.ResolveReceiving) and at SET's
        // own receiver list (OoBinder). The backstop for a receiver path that forgot the gate.
        ExceptionObjectPlace => throw new System.InvalidOperationException(
            "EXCEPTION-OBJECT shall not be specified as a receiving operand (ISO §2023:8.4.3.6.3 SR1); a store must be "
            + "rejected at bind time and never reach PlaceRenderer.Write"),
        _ => throw Unhandled(p),
    };

    /// <summary>⛔ A STORE THROUGH A VIEW OF A POINTER-LOCATED CLASS IS RECORDED ON ITS CELL AS A RECEIVING REFERENCE:
    /// <paramref name="store"/>, then <c>StorageCell.Received</c> over the view's window. ISO §2023:8.5.1.9.3
    /// acts on a data item "referenced as a receiving item", and a BY REFERENCE formal (or a BASED item laid over one)
    /// whose fixed table faces the argument's dynamic-capacity table may occupy a fresh area that is stored back at return
    /// (§2023:14.2.3 GR8 realized by a copy), where the image alone cannot show a store of exactly what the formal was shown.
    /// So every store through such a view states its window, and the cell records it while a boundary watches it
    /// (<c>ManagedPointer.Watch</c>) — a null test otherwise. Only a class located by a data-address pointer (a LINKAGE
    /// item, a BASED item: <c>RedefinesClass.BasedPointerField</c>) can lie over a boundary's fresh area, and only its own
    /// cell is that area. A store into an occurrence of the formal's OWN dynamic-capacity table lands in that occurrence's
    /// element cell, a scope of its own, and a fixed table nested there may face a dynamic-capacity table nested in the
    /// argument's element, so it is recorded on the AREA's cell too, keyed by the subscript path the store took (each
    /// level's component ordinal and occurrence number, <see cref="ReceivedScope"/>): the element cell itself may be one
    /// the store just created, which no boundary watched. And only a description holding a table of a fixed (or DEPENDING) occurrence count can face a
    /// dynamic-capacity table (§2023:8.5.1.12.1: such a table corresponds to a table), so a store through a description with
    /// none records nothing and costs nothing.
    /// ⛔ The store and its record are ONE block statement: <see cref="Write"/> returns ONE C# statement, and its callers
    /// embed it where only one statement stands (a table SORT's place-back loop, <c>for (…) &lt;store&gt;</c>), so two
    /// bare statements would leave the record outside the loop, naming the loop's variable out of its scope (CS0103 on
    /// legal source: the 2002 table-SORT goldens over a BASED table).</summary>
    private static string Received(RedefViewPlace v, string store) =>
        PlaceFacts.RecordsReceipt(v) && v is { Cell.Segments: [RootSegment area, ..] cell }
            ? $"{{ {store} {RenderPath(new AccessPath([area]), AccessDir.Sending)}.{nameof(StorageCell.Received)}({ReceivedScope(cell)}{PositionRenderer.Render(v.Offset)}, {v.Width}); }}"
            : store;

    /// <summary>The scope argument of <see cref="Received"/>: empty for a store into the area's own cell, else the
    /// collection of (component ordinal, one-based occurrence number) pairs, outermost first, that the window's cell path
    /// takes into the element cell it lies in — every cell path is the area's root then one <see cref="CellTableSegment"/>
    /// and <see cref="DynTableSegment"/> per dynamic-capacity level (<c>PlaceBuilder.WindowScopeOf</c>,
    /// <c>PlaceCursor.ElementCell</c>), so any other shape is an internal fault, raised loudly.</summary>
    private static string ReceivedScope(IReadOnlyList<AccessSegment> cell)
    {
        if (cell.Count == 1) return "";
        var terms = new List<string>(cell.Count / 2);
        for (int i = 1; i < cell.Count; i += 2)
            terms.Add(cell[i] is CellTableSegment table && i + 1 < cell.Count && cell[i + 1] is DynTableSegment occurrence
                ? $"{PositionRenderer.Render(table.Ordinal)}, {PositionRenderer.Render(occurrence.OneBasedIndex)}"
                : throw new System.InvalidOperationException(
                    "a cell window's path must be its area, then one table and occurrence pair per dynamic-capacity "
                    + $"level, never [{string.Join(", ", cell.Select(static s => s.GetType().Name))}] (an internal error)"));
        return $"[{string.Join(", ", terms)}], ";
    }

    /// <summary>⛔ A BOUNDARY COPY OF A GROUP'S WHOLE IMAGE (<c>CallEmitter.BoundaryCopyWrite</c>: the write half of a BY
    /// REFERENCE argument's view or universal box, and a formal's copy-in; <paramref name="v"/> is the group's full
    /// allocation, an occurs-depending wrapper unwrapped): the activated element's image of the whole group, stored WITHOUT
    /// recording a receiving reference (<see cref="Received"/>). The image covers every position of the group whichever ones
    /// the activated element stored into, so recording it would make a store into one occurrence a reference to all of
    /// them; the activated element's own references were recorded on its own area, and a store that
    /// reaches this storage only so is still recognised by its effect (<c>VarGroupConversion.OverlaidTable</c>).</summary>
    public static string WriteGroupCopy(RedefViewPlace v, string image) => WriteView(v, image);

    /// <summary>The store of <paramref name="rhs"/> through the Tier-B view <paramref name="v"/>, by its window's CODING: the
    /// storage form is already known (a <see cref="RedefViewPlace"/>, no decorator), so the switch asks only how the window
    /// is coded, and an uncoded window is the byte-window splice.</summary>
    private static string WriteView(RedefViewPlace v, string rhs) => v.Coding switch
    {
        // Splice the member's BOOLEAN positions back into the class's ONE backing, leaving every other bit of it
        // untouched. ⛔ Bit-granular splicing is REQUIRED, not an optimization: §2023:8.5.1.6.3 puts two
        // same-level bit members at successive bit positions of the SAME byte, so a byte-granular store through
        // either would silently clobber the other. The value is first stored to exactly the member's boolean
        // position count with §2023:14.6.8.6's boolean-ZERO fill.
        BitWindow b => $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
            $"{RuntimeApi.BitsWriteWindow(RenderPath(v.Backing, AccessDir.Receiving),$"(int)({PositionRenderer.Render(b.Offset)})", RuntimeApi.StrStoreBoolean(rhs, b.Bits.ToString(), justifiedRight: false))};",
        // Splice the member's NATIONAL positions back into the class's ONE backing as UTF-16BE byte pairs,
        // leaving every other byte untouched (§2023:13.18.44.4 GR1 — one storage area, so a write
        // through one view must not disturb another's bytes). The receiving twin of the national read arm; the
        // fit to exactly the member's position count happens in POSITIONS inside the runtime helper, because
        // padding the BYTES would manufacture U+2020 characters instead of national spaces.
        NationalWindow n => $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
            $"{RuntimeApi.NatWriteWindow(RenderPath(v.Backing, AccessDir.Receiving),$"(int)({PositionRenderer.Render(v.Offset)})", n.Positions.ToString(), rhs)};",
        // Store a POINTER-CLASS member into the area's MANAGED SLOT — the receiving twin of the
        // slot read. The member's own 8 positions get the pointer IMAGE of the stored value (the
        // DOC-A.1-216 image, written by the runtime's one store beside the slot) and no other member's positions are
        // touched (§2023:13.18.44.4 GR1 — one storage area, and every other member's positions are its own).
        SlotWindow s =>
            $"{RuntimeApi.PtrSlotWrite(RenderPath(s.Cell, AccessDir.Receiving), $"(int)({PositionRenderer.Render(v.Offset)})", v.ViewItem.EmitElementType(), rhs)};",
        // Store a DYNAMIC-LENGTH member's new content into the cell's dynamic slot — the receiving
        // twin of the slot read. rhs already carries §2023:8.5.1.10.4's receiving rule (CobolDynString.Store).
        // The cell is reached RECEIVING: inside a dynamic-capacity table's element cell the store
        // is a receiving reference to that occurrence, which grows the table to it (§2023:8.5.1.9.3).
        DynSlotWindow d => $"{RuntimeApi.CellDynWrite(RenderPath(d.Cell, AccessDir.Receiving), PositionRenderer.Render(d.Ordinal), rhs,
            national: v.ViewItem.ImageUnit > 1)};",
        // A VARIABLE-LENGTH GROUP of a cell-backed class receiving a character value: the value is
        // a contiguous image (§2023:8.5.1.11.2), decomposed by the ONE take step determination D-FRA states.
        VarGroupWindow g => $"{RuntimeApi.CellVarStoreContiguous(RenderPath(g.Cell, AccessDir.Receiving),
            $"(int)({PositionRenderer.Render(v.Offset)})", v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynMax, g.DynUnitCodes, g.DynTable, g.Odo, rhs)};",
        // Splice the new image back into the class's ONE backing, preserving its full width (§2023:13.18.44).
        _ => ByteWindowWrite(v, rhs),
    };

    // Unreachable: every concrete Place subtype has an explicit arm above (there is no Place.Read()/Write() to fall
    // back to since the structural-Place migration completed). A new subtype without an arm trips this at run time.
    private static System.InvalidOperationException Unhandled(Place p) =>
        new($"Lowering.Roslyn.PlaceRenderer has no arm for Place subtype '{p.GetType().Name}'");

    /// <summary>The counter a sum counter place addresses, for the read and the write alike: its id,
    /// or — for an occurrence of a REPEATING entry's counter — the family's first id, the extent of each OCCURS level
    /// of its register (§2023:8.4.2.3.3 SR3's order, outermost first) and the written subscripts.</summary>
    private static string SumAddress(ReportSumCounterPlace s) => s.Subscripts is { Count: > 0 } subscripts
        ? RuntimeApi.ReportSumAddress(s.CounterId, [.. s.RegisterItem.SubscriptLevels().Select(l => l.Occurs!.Value)],
            [.. subscripts.Select(PositionRenderer.Render)])
        : RuntimeApi.ReportSumAddress(s.CounterId, [], []);

    /// <summary>Render an <see cref="AccessPath"/> to a C# lvalue expression — a static/instance root field, then
    /// <c>.Member</c> access, <c>CobolTable.At(path, index)</c> for a fixed OCCURS, and <c>RefSending</c>/
    /// <c>RefReceiving</c> for an OCCURS DYNAMIC level (the accessor chosen from <paramref name="dir"/>: a read
    /// sends, a write receives). A subscript INDEX is the typed <see cref="Position"/> on the table segment.</summary>
    public static string RenderPath(AccessPath ap, AccessDir dir)
    {
        string path = "";
        foreach (var seg in ap.Segments)
            path = seg switch
            {
                // A formal parameter's root renders through its *-ARG-OMITTED guard, whichever kind of
                // root it is: a member, or a method local spelled from its identity.
                RootSegment r => r.Guard is { } g ? GuardedRoot(g, RootStorage(r)) : RootStorage(r),
                MemberSegment m => path + "." + m.MemberClrName,
                // A carrier-resident formal's storage is the carrier's value (ISO §2023:14.2.3 GR8).
                CarrierValueSegment => path + "." + nameof(ManagedPointer<int>.Value),
                // A cell-backed area's members live in its cell's character-string backing.
                CellBackingSegment => path + "." + nameof(StorageCell.Ref),
                // An OCCURS DEPENDING level carries §2023:13.18.38.4 GR7's reference-time bound check when the
                // compilation group can enable EC-BOUND-ODO.
                FixedTableSegment { Odo: { } o } f => RuntimeApi.TableAtOdo(path, PositionRenderer.Render(f.OneBasedIndex),
                    CountRead(o.Depending), o.MinOccurs, o.MaxOccurs),
                FixedTableSegment f => RuntimeApi.TableAt(path, PositionRenderer.Render(f.OneBasedIndex)),
                DynTableSegment d => $"{path}.{(dir == AccessDir.Sending ? "RefSending" : "RefReceiving")}({PositionRenderer.Render(d.OneBasedIndex)})",
                CellTableSegment c => RuntimeApi.CellDynTable(path, PositionRenderer.Render(c.Ordinal), c.Min, c.ElementWidth),
                // Every segment kind has its arm, and the closed AccessSegment makes a missing one CS8509.
            };
        return path;
    }

    /// <summary>⛔ THE ONE RENDERING of a guarded root: <paramref name="rootText"/> — the root's
    /// storage, <see cref="RootStorage(RootSegment)"/> — wrapped in the runtime guard, which raises the kind's condition when the
    /// argument was omitted and yields the SAME storage (by <c>ref</c>, or the carrier passed through), so the wrapped
    /// text is still an lvalue for a store, a member access or a table accessor. A carrier-resident formal's root IS its
    /// carrier, so the step to the carrier's value (<see cref="CarrierValueSegment"/>) applies to what the guard hands
    /// back.
    /// <para>It lived on the model while the reference resolver also spelled root text (the subscript strings of the
    /// D10 string carrier); with every position typed <see cref="RenderPath"/> is the only
    /// renderer of a root, so the guard's rendering is here with it.</para></summary>
    private static string GuardedRoot(OmittedFormalGuard g, string rootText)
    {
        string tail = $"{g.PresenceName}, {nameof(ActivatedElementKind)}.{g.Kind}, \"{g.FormalName}\")";
        return g.PassesCarrier
            ? $"{nameof(OmittedFormal)}.{nameof(OmittedFormal.Carrier)}({rootText}, {tail}"
            : $"{nameof(OmittedFormal)}.{nameof(OmittedFormal.Ref)}(ref {rootText}, {tail}";
    }

    /// <summary>⛔ A REFERENCE THAT HAPPENS WITHOUT AN ACCESS: the statement that raises <paramref name="guard"/>'s
    /// condition when its formal's argument was omitted, spelled with the same runtime raise as <see cref="GuardedRoot"/>. A
    /// CALL's RETURNING item is identified "at the beginning of the execution of the CALL statement" (§2023:14.9.4.4 GR3a),
    /// which is a reference to it, while the value is stored only when the activated program delivers it, inside an
    /// activation whose own checking scope the raise would not be in.</summary>
    internal static string OmittedReferenceRaise(OmittedFormalGuard guard) =>
        $"if ({guard.PresenceName}) {nameof(OmittedFormal)}.{nameof(OmittedFormal.Raise)}({nameof(ActivatedElementKind)}.{guard.Kind}, \"{guard.FormalName}\");";

    /// <summary>The storage of any root, unguarded: a member's (<see cref="PlaceFacts.RootStorage(RootFieldSegment)"/>), or a method
    /// local's, spelled from its identity (<see cref="LocalNames.Of"/>).</summary>
    private static string RootStorage(RootSegment root) => root switch
    {
        RootFieldSegment member => PlaceFacts.RootStorage(member),
        LocalRootSegment local => LocalNames.Of(local.Local),
    };

    // A Tier-B view's 1-based window start = the 0-based typed offset + 1.
    private static string RvOffset(RedefViewPlace v) => $"(int)({PositionRenderer.Render(v.Offset)} + 1)";

    /// <summary>The BYTE window of a Tier-B view — its storage as one character per byte of the class's one backing,
    /// whatever the coding of its VALUE (§2023:13.18.44.4 GR1: the same storage area, seen as bytes). The identity-coded
    /// member's value IS this string; a national GROUP's value is not (its m positions ride 2m of these bytes,
    /// <see cref="NationalWindow"/>), but its STORAGE image — what a file record, a CALL boundary copy or a group
    /// MOVE deposits positionally — still is.</summary>
    private static string ByteWindowRead(RedefViewPlace v) =>
        RuntimeApi.StrWindow(RenderPath(v.Backing, AccessDir.Sending), RvOffset(v), v.Width.ToString());

    /// <summary>The receiving twin of <see cref="ByteWindowRead"/>: splice <paramref name="image"/> into the class's
    /// ONE backing at the view's window, preserving its full width (§2023:13.18.44).
    /// <para>⛔ THE BACKING RENDERS RECEIVING ON BOTH SIDES of every window store — this one and the bit and national
    /// arms of <see cref="Write"/>. A backing inside an OCCURS DYNAMIC element is reached through
    /// the element's accessor, and only <c>RefReceiving</c> creates an occurrence past the current capacity
    /// (§2023:8.5.1.9.3); a <c>RefSending</c> target would splice into the benign scratch a read of a missing occurrence
    /// returns, and the store would vanish. Every other path renders identically in both directions.</para></summary>
    private static string ByteWindowWrite(RedefViewPlace v, string image) =>
        $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
        $"{RuntimeApi.StrWindowInto(RenderPath(v.Backing, AccessDir.Receiving),RvOffset(v), v.Width.ToString(), image)};";

    /// <summary>The contiguous image of a cell-backed variable-length group view — behind the SAME
    /// capability a declared group's composer is gated on (<see cref="DataItem.CurrentExtentImageCapable"/>): a table
    /// whose element holds a component of its own has a run-time multiplicity of components that
    /// the element cell's fixed run does not carry, so it is the named loud, never a shortened image. A ONE-WAY
    /// <paramref name="transfer"/> consumer asks <see cref="DataItem.CurrentExtentTransferImageCapable"/>
    /// instead: a class pointer/object leaf of the cell's fixed run is read as the positions it reserves there.</summary>
    private static string CellVarContiguous(RedefViewPlace v, VarGroupWindow g, string count, bool transfer = false) =>
        (transfer ? v.Item.CurrentExtentTransferImageCapable : v.Item.CurrentExtentImageCapable)
            ? RuntimeApi.CellVarContiguous(RenderPath(g.Cell, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})", v.Width,
                PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynTable, g.Odo, count, g.DynElem)
            : EmitText.LoudValue("string", TierCIsland.Reason(v.Item, "variable-length group image of"));

    // The reference-modification start/length are `long`-valued expressions but the runtime takes `int` positions —
    // narrowed at the call site. Start/Length are typed Positions, rendered by PositionRenderer.
    // The cast and the OMITTED-length sentinel are RuntimeApi's (the ONE definition, shared with the ref-modified
    // FUNCTION RESULT channel in IntrinsicRenderer — the two must render identical positions).
    private static string RmStart(RefModPlace r) => RuntimeApi.RefModStart(r.Start);
    private static string RmLen(RefModPlace r) => RuntimeApi.RefModLength(r.Length);

    /// <summary>Store into a multi-leaf RENAMES alias (ISO §2023:13.18.45): store the value at the span width, then
    /// distribute the slices back into the leaves left to right (a write through the alias shows through every
    /// renamed item and vice versa — no second storage).</summary>
    private static string WriteRenames(RenamesPlace n, string rhs)
    {
        // Every leaf is already its cell's STORAGE image, or a byte slice of it (PlaceBuilder.SpanLeafPlace:
        // NumericImagePlace / NationalBytesPlace), so each slice of the alias's image is stored as it stands.
        if (n.Leaves.Count == 1) return Write(n.Leaves[0], rhs);
        int width = n.Widths.Sum();   // each part's width — a partial part's is its slice, not the item's
        var sb = new System.Text.StringBuilder();
        sb.Append($"{{ string __ren = {RuntimeApi.StrStore(rhs, width.ToString())};");
        int off = 0;
        for (int i = 0; i < n.Leaves.Count; i++)
        {
            int w = n.Widths[i];
            sb.Append(' ').Append(Write(n.Leaves[i], $"__ren.Substring({off}, {w})"));
            off = RecordLayout.Advance(off, w);
        }
        return sb.Append(" }").ToString();
    }

    /// <summary>A figurative-constant store into a reference-modified slice: <paramref name="seed"/> — a C# string
    /// expression holding one fill character, or the literal of <c>ALL literal-1</c> — is repeated character by
    /// character over EVERY position of the slice (ISO §2023:8.3.3.6.4 GR2, sized against the §2023:8.4.3.3.4 GR5 data item the
    /// reference modification denotes; an ALL literal is repeated, never spliced once and space-padded).
    /// The slice's length is a run-time value, so the repetition is the runtime's (<c>SpliceInto(repeat: true)</c>).
    /// Threads <c>AllowZeroLength</c> exactly like the <see cref="Write"/> RefModPlace arm (review V31: omitting it
    /// made a figurative MOVE into a zero-length slice spuriously raise fatal EC-BOUND-REF-MOD under
    /// <c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c> — §2023:8.4.3.3.4 GR5c allows the zero-length result, and §2023:14.9.25.4 GR1
    /// makes the zero-length MOVE receiver a no-op, never a raise).</summary>
    public static string WriteFill(RefModPlace p, string seed) =>
        Write(p.Inner, RuntimeApi.StrSpliceInto(SpliceBase(p.Inner), RmStart(p), RmLen(p), seed,
            allowZeroLength: p.AllowZeroLength, repeat: true));

    /// <summary>The BASE a reference-modified RECEIVER splices into — the inner place read in the RECEIVING
    /// direction. A ref-mod receiver's group is a §2023:13.18.38.4 GR8 RECEIVING operand, so a
    /// depending-INSIDE occurs-depending group presents its MAXIMUM length (GR8b's second sentence — "If the
    /// group is a receiving operand, the maximum length of the group will be used"), while a depending-OUTSIDE
    /// one presents its current extent (GR8a) and its store is the ReceiveInto splice. Reading the base with the
    /// SENDING reader instead truncates a depending-inside group to its current extent, and the maximum-length
    /// store then writes that short image back over the whole group — the receiving twin of the read defect,
    /// on all three channels (image, bit, national).</summary>
    private static string SpliceBase(Place inner) => inner switch
    {
        GroupImagePlace g => GroupImageAs(g.Inner, AccessDir.Receiving, "reference modification into group"),
        BitImagePlace b => ElementaryAs(b.Inner, GroupValueChannel.Bits, AccessDir.Receiving),
        NatImagePlace n => ElementaryAs(n.Inner, GroupValueChannel.National, AccessDir.Receiving),
        _ => Read(inner),
    };

    /// <summary>The FULL-image store into a group place — a STORAGE-BOUNDARY write (a file record area receiving a
    /// READ, a FILE STATUS group, the CALL formal's copy-in / copy-out), never the §2023:13.18.38.4 GR8 sending/receiving
    /// slice: an occurs-depending wrapper is unwrapped and its inner takes the whole image (an FD
    /// record holding an ODO table is now an <see cref="OdoGroupPlace"/> over a class-tier window, and a
    /// <c>Read(record).FromImage(…)</c> spelled at the call site was CS1061 on the string).</summary>
    public static string WriteFullGroupImage(Place group, string image, string context) =>
        group is OdoGroupPlace o ? WriteFullGroupImage(o.Inner, image, context) : WriteGroupImage(group, image, context);

    /// <summary>⛔ THE FULL-IMAGE STORE OF A FILE RECORD AREA - <see cref="WriteFullGroupImage"/> where the record
    /// holds a pointer or message-tag leaf: such a group has no two-way CHARACTER image (<see cref="Place.ImageCapable"/>), but the
    /// file carried the leaf's 8-position TOKEN and the struct's generated <c>FromImage</c> decodes it back to the reference
    /// (<see cref="Place.RecordImageCapable"/>; <c>GroupImageCodec.EmitMemberFromImage</c>). Every other record is
    /// <see cref="WriteFullGroupImage"/>'s: the arms before its guard (a Tier-B view, a level-66 alias) cannot be strongly typed, so
    /// none of them holds a token leaf.</summary>
    public static string WriteRecordAreaImage(Place record, string image, string context) => record switch
    {
        OdoGroupPlace o => WriteRecordAreaImage(o.Inner, image, context),
        not (RedefViewPlace or RenamesPlace) when !record.ImageCapable && record.RecordImageCapable =>
            $"{GroupTarget(record)}.FromImage({image});",
        _ => WriteGroupImage(record, image, context),
    };

    /// <summary>The leaf vector of the strongly-typed group <paramref name="group"/> (§2023:14.8.2.2), a hole adapter over <see cref="PlaceTree.GroupLeaves"/> for the
    /// callers that still compose C# text (the activation crossing of OoEmitter and the SORT area of SortEmitter).</summary>
    public static string GroupLeaves(Place group) => Hole(places => places.GroupLeaves(group));

    /// <summary>The leaf vector of a group whose storage image was just written, tags decoded: a hole adapter over <see cref="PlaceTree.ImagedGroupLeaves"/>.</summary>
    public static string ImagedGroupLeaves(Place group) => Hole(places => places.ImagedGroupLeaves(group));

    /// <summary>The store of the leaf vector <paramref name="leaves"/>, C# text of an <c>object?[]</c>, into <paramref name="group"/>: a hole adapter over
    /// <see cref="PlaceTree.WriteGroupLeaves"/>.</summary>
    public static string WriteGroupLeaves(Place group, string leaves) =>
        Hole(places => places.WriteGroupLeaves(group, UnconvertedCallerStoreHole.Value(TreeOf(), leaves, LeafVectorType)));

    private static readonly EmitType LeafVectorType = new ArrayType(new NullableType(new PrimitiveType(Primitive.Object)));

    /// <summary>⛔ TEMPORARY INTEROP, DELETED AT THE SWITCHOVER (kb/Work PB7251): the node <paramref name="build"/> makes over the unit's place tree, as a hole of the text a caller
    /// that still composes C# splices it into.</summary>
    internal static string Hole(Func<PlaceTree, EmitNode> build)
    {
        var tree = TreeOf();
        using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
        using var textLocals = tree.Places.AdoptTextLocals();
        return EmitHole.Text(build(tree.Places));
    }

    private static TreeEmission TreeOf() =>
        TreeEmission.Current ?? throw new InvalidOperationException("a place rendered outside the emission of a unit, which always holds its tree (ProgramEmitter.Current)");

    /// <summary>⛔ THE ONE STORE OF A NUMERIC CARRIER VALUE INTO A RECEIVER: <paramref name="carrier"/> is the value
    /// on the receiver's NATIVE carrier (a fixed-point integer at its scale, a float or double), and the receiver's storage form
    /// decides what is written: a place that holds its storage image (<see cref="HoldsNumericImage"/>) takes the image the ONE
    /// encoder makes of that value (<see cref="NumericRenderer.ImageOfCarrier"/>, the float lane or the fixed-point lane by the
    /// item's description), every other place the carrier itself, or <paramref name="native"/> when the native carrier spells the
    /// value differently (a narrowing cast, <c>ArithmeticEmitter.Narrow</c>). No verb asks the storage question itself.</summary>
    public static string WriteCarrier(Place target, string carrier, string? native = null) =>
        Write(target, PlaceFacts.HoldsNumericImage(target) ? NumericRenderer.ImageOfCarrier(carrier, target.Item) : native ?? carrier);

    /// <summary>
    /// ⛔ THE ONE STORE OF A CHARACTER IMAGE INTO A GROUP RECEIVER (ISO §2023:14.9.25.4 GR4 — a group receiver is
    /// "filled without consideration for the individual elementary or group items", no conversion): the generated
    /// <c>FromImage</c> distributes the image into the leaves; an occurs-depending group with data-name-1 OUTSIDE
    /// takes only its CURRENT-count part (§2023:13.18.38.4 GR8a — the GR8a splice, positions past the count unmodified;
    /// data-name-1 INSIDE uses the maximum length, GR8b — the plain FromImage); a Tier-B REDEFINES view's image IS
    /// its character window; a group nested under an OCCURS DYNAMIC level distributes through the RECEIVING accessor
    /// (RefReceiving grows-and-seeds past the current capacity, §2023:8.5.1.9.3 — never RefSending, which drops an
    /// out-of-capacity write into scratch). A variable-length group or a group with a pointer/object-class leaf has no image
    /// (<see cref="DataItem.IsImageCapable"/> + R40) and stays the loud Tier-C island (DESIGN §4.2) —
    /// <paramref name="context"/> names the verb in that message.
    /// <para>V59 residue (DA5), written ONCE: this is a POSITIONAL character transfer INTO the group's storage — the
    /// same job a group MOVE does — so a COMP / PACKED group is admitted (its leaves decode their image slices) and
    /// "BYTES ARE NOT TEXT" does not apply (that rule governs RENDERING a COMP leaf's value as text, not writing
    /// characters positionally over its bytes). §2023:14.9.43.4 GR3a makes STRING's transfer the alphanumeric MOVE
    /// rules, §2023:14.9.22.3 SR1 names "an alphanumeric or national group item" a valid INSPECT identifier-1, ACCEPT
    /// and UNSTRING store by the same MOVE rules — so every verb that deposits an image into a group calls THIS
    /// (the rule is written once, here).</para>
    /// </summary>
    public static string WriteGroupImage(Place group, string image, string context) => group switch
    {
        // A NATIONAL GROUP view's STORAGE image is its 2m-byte window; its Write is the m-position VALUE store
        // .
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => Received(v, ByteWindowWrite(v, image)),
        // A BIT GROUP view's STORAGE image is its m bits PACKED into ceil(m/8) characters (§2023:13.18.60.4 GR5 /
        // §2023:8.5.1.6.3 — the CobolBits.Pack law a record-struct bit group's FromImage reads); its Write is the
        // boolean-POSITION store, so the image is unpacked to its m positions first.
        RedefViewPlace { Coding: BitWindow b, ViewItem.IsGroup: true } v => Write(v, RuntimeApi.BitsUnpack(image, b.Bits.ToString())),
        RedefViewPlace => Write(group, image),
        // A level-66 THROUGH alias is an alphanumeric GROUP item (ISO §2023:13.18.45.4 GR2), so a §2023:14.9.25.4 GR4
        // group-image store can land on one; distributing it into the spanned leaves IS the WriteRenames store
        // the Write switch already owns, never a second FromImage.
        RenamesPlace => Write(group, image),
        // The DEBUG-ITEM group has no record struct: its image IS the register's, and the Write arm distributes it.
        DebugRegisterPlace => Write(group, image),
        _ when !group.ImageCapable => EmitText.LoudStmt(TierCIsland.Reason(group.Item, context)),   // the OPERAND's capability
        OdoGroupPlace odo when PlaceFacts.UsesCurrentExtent(odo, AccessDir.Receiving) => ReceiveInto(odo, image),   // GR8a
        OdoGroupPlace odo => WriteGroupImage(odo.Inner, image, context),   // GR8b — the maximum length, whatever the inner's storage shape
        _ => $"{GroupTarget(group)}.FromImage({image});",
    };

    /// <summary>⛔ THE ONE RECEIVER OF A GROUP-LEVEL STORE — the struct a generated
    /// <c>FromImage</c> / <c>FromVarImage</c> / <c>FromContiguousImage</c> / <c>FromBits</c> / <c>FromNat</c> is
    /// called on. A group that is (or lies beneath) an element of a dynamic-capacity table is reached through the
    /// RECEIVING accessor: §2023:8.5.1.9.3 — "When a data item in a dynamic-capacity table is referenced as a receiving
    /// item and the value of the subscript exceeds the current capacity of the table, a new element is
    /// automatically created and the capacity of the table is increased to the value given by the subscript" — so
    /// <c>RefReceiving</c> grows-and-seeds, where <see cref="Read"/>'s <c>RefSending</c> hands back benign scratch
    /// and the store is silently discarded. No group writer spells its target as <c>Read(group)</c>: a
    /// variable-length group element (<see cref="WriteVarGroupImage"/>) and a bit / national group element
    /// (<see cref="ElementaryWrite"/>) would never grow the table. Every group writer
    /// uses this one target.</summary>
    private static string GroupTarget(Place group) =>
        group is DynTablePlace dyn ? RenderPath(dyn.Path, AccessDir.Receiving) : Read(group);

    /// <summary>The character IMAGE of a group place, whatever its storage shape: a record-struct
    /// group's generated <c>AsImage()</c>; a Tier-B / BASED class-tier window's <c>Read</c> (already the string
    /// window); an occurs-depending wrapper's inner image (the wrapper's own <see cref="SendingImage"/> is the GR8
    /// slice of this). THE ONE reader — a consumer that spells <c>.AsImage()</c> itself is wrong for the window shape.
    /// <para>⛔ Capability-guarded like its write twin <see cref="WriteGroupImage"/>, same arm order (a read side that emitted
    /// <c>.AsImage()</c> unconditionally would fail BACKEND compilation with CS1061 for a group with BOTH an OCCURS
    /// DEPENDING table and a dynamic member — legal source whose struct never receives AsImage — instead of the
    /// documented runtime loud).</para>
    /// <para><paramref name="context"/> names the operation in the Tier-C message, mirroring
    /// <see cref="WriteGroupImage"/>'s parameter of the same name — so a consumer can route through THE ONE
    /// reader and still keep its own site-specific reason (the alternative, a consumer
    /// spelling <c>.AsImage()</c> itself to preserve its message, is exactly the copy this law forbids).</para></summary>
    /// <param name="transfer">True for a ONE-WAY TRANSFER consumer (DISPLAY, a MOVE's sending group): the guard then asks <see cref="Place.TransferImageCapable"/>, which also admits a group with a class
    /// pointer/object leaf (its pointer image or reserved placeholder). Comparison and every read-back leave it false.</param>
    public static string GroupImage(Place group, string context = "whole-group image of", bool transfer = false) => group switch
    {
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => ByteWindowRead(v),   // the storage image — see ByteWindowRead
        // A BIT GROUP view's Read is its boolean-POSITION string (the VALUE channel, §2023:13.18.29.4 GR1b); its storage
        // image is those m positions PACKED into ceil(m/8) characters, exactly a record-struct bit group's AsImage
        // (§2023:13.18.60.4 GR5 / §2023:8.5.1.6.3, CobolBits.Pack).
        RedefViewPlace { Coding: BitWindow b, ViewItem.IsGroup: true } v => RuntimeApi.BitsPack(Read(v), b.Bits.ToString()),
        RedefViewPlace => Read(group),
        // The READ twin of WriteGroupImage's RenamesPlace arm: a level-66 THROUGH alias is an
        // alphanumeric GROUP item (ISO §2023:13.18.45.4 GR2) whose image IS the composed span string Read renders —
        // it has no record struct, so `.AsImage()` on it would not compile.
        RenamesPlace => Read(group),
        // The DEBUG-ITEM group has no record struct either: its read IS the concatenated register image.
        DebugRegisterPlace => Read(group),
        // ⛔ UNWRAP BEFORE THE GUARD (a wrapper-first guard would throw for a legal source): an OdoGroupPlace may wrap a Tier-B
        // RedefViewPlace whose valid image IS the string window — a wrapper-first guard turned that
        // working read into a loud throw (CallStringRead hands the WRAPPER in, unlike the other callers).
        // The MemberPlace inner still meets the guard below with the exact predicate, so the CS1061 fix
        // holds: guard fires ⟺ the struct has no AsImage.
        OdoGroupPlace o => GroupImage(o.Inner, context, transfer),
        _ when !(transfer ? group.TransferImageCapable : group.ImageCapable) =>   // the OPERAND's capability
            EmitText.LoudValue("string", TierCIsland.Reason(group.Item, context)),
        _ => $"{Read(group)}.AsImage()",
    };

    // ── a variable-length group's images and carriers (§2023:8.5.1.11.2, §2023:8.5.1.12; docs/CONFORMANCE.md D-FRA) ─────────────────────────────────────────────────
    // ⛔ TEMPORARY INTEROP, DELETED AT THE SWITCHOVER (kb/Work PB7251): each is a hole adapter over the one composition in PlaceTreeVarGroups.cs (PlaceFacts.ComposeVarGroup's
    // three arms), for the callers that still compose C# text: CallEmitter's arguments and formals, OoEmitter's INVOKE and copy-out, SortEmitter's records and the
    // input-output emitters' record areas. A value a caller hands in as text enters as unconverted text of the type the composition takes.

    private static readonly EmitType StringType = new PrimitiveType(Primitive.String);

    /// <summary>The carrier of a variable-length group OPERAND of a statement (<see cref="PlaceTree.VarGroupImage"/>): an OCCURS DEPENDING table it holds contributes its CURRENT
    /// count (§2023:13.18.38.4 GR8).</summary>
    public static string VarGroupImage(Place group, string context = "variable-length group image of") => Hole(places => places.VarGroupImage(group, context));

    /// <summary>The carrier of a variable-length group at an ACTIVATION BOUNDARY (<see cref="PlaceTree.VarGroupBoundaryImage"/>): an OCCURS DEPENDING table crosses at its
    /// MAXIMUM (§2023:14.8.2.2, "the maximum length is used").</summary>
    public static string VarGroupBoundaryImage(Place group, string context = "activation-boundary image of", bool byReference = false) =>
        Hole(places => places.VarGroupBoundaryImage(group, context, byReference));

    /// <summary>The store of the carrier <paramref name="value"/>, C# text of a <c>CobolVarGroup</c>, back into the group's members (<see cref="PlaceTree.WriteVarGroupImage"/>).</summary>
    public static string WriteVarGroupImage(Place group, string value, string context, bool formalStorage = false, bool receivingOperand = false) =>
        Hole(places => places.WriteVarGroupImage(group, UnconvertedCallerStoreHole.Value(TreeOf(), value, RuntimeRefs.Types.CobolVarGroup), context, formalStorage, receivingOperand));

    /// <summary>A variable-length group's contiguous image at its current extent (§2023:8.5.1.11.2, <see cref="PlaceTree.CurrentImage"/>).</summary>
    public static string VarGroupCurrentImage(Place group, string context, bool transfer = false) => Hole(places => places.CurrentImage(group, transfer, context));

    /// <summary>⛔ THE ONE-WAY CHARACTER IMAGE OF A VARIABLE-LENGTH GROUP OPERAND, or null when <paramref name="p"/> is not one (<see cref="PlaceFacts.IsVarGroupOperand"/>): the
    /// current-extent image DISPLAY shows (CONFORMANCE.md A.1 item 57).</summary>
    public static string? VarGroupOperandImage(Place p, string context) =>
        PlaceFacts.IsVarGroupOperand(p) ? VarGroupCurrentImage(p, context, transfer: true) : null;

    /// <summary>⛔ THE ONE §2023:8.5.1.12 CARRIER OF A GROUP OPERAND THAT MEETS A VARIABLE-LENGTH GROUP, IN ITS OWN SHAPE (<see cref="PlaceTree.VarGroupOperand"/>), or null when
    /// the operand cannot be composed (the caller emits its named loud).</summary>
    public static (string Carrier, GroupAtom[] Shape)? VarGroupOperand(Place g, string variableContext, string fixedContext)
    {
        var tree = TreeOf();
        using var scope = tree.Builder.Family(EmitFamily.PlaceAccess);
        using var textLocals = tree.Places.AdoptTextLocals();
        return tree.Places.VarGroupOperand(g, variableContext, fixedContext) is var (carrier, shape) ? (EmitHole.Text(carrier), shape) : null;
    }

    /// <summary>A §2023:8.5.1.12 carrier of shape <paramref name="from"/> seen in shape <paramref name="to"/> (<see cref="PlaceTree.VarGroupInShape"/>).</summary>
    public static string VarGroupInShape(string carrier, GroupAtom[] from, GroupAtom[] to, GroupAtomTable atoms) =>
        Hole(places => places.VarGroupInShape(UnconvertedCallerStoreHole.Value(TreeOf(), carrier, RuntimeRefs.Types.CobolVarGroup), from, to, atoms));

    /// <summary>The EXTENT TABLE that travels beside <see cref="VarGroupCurrentImage"/> (determination D-FRA (v), <see cref="PlaceTree.CurrentExtents"/>).</summary>
    public static string VarGroupCurrentExtents(Place group, bool transfer = false) => Hole(places => places.CurrentExtents(group, transfer));

    /// <summary>The inverse of <see cref="VarGroupCurrentImage"/>: a record read into a variable-length record (<see cref="PlaceTree.WriteVarGroupContiguous"/>), the record and
    /// its extent table C# text.</summary>
    public static string WriteVarGroupContiguous(Place group, string record, string extents, string context, bool fixedForm = false) =>
        Hole(places => places.WriteVarGroupContiguous(group, UnconvertedCallerStoreHole.Value(TreeOf(), record, StringType), UnconvertedCallerStoreHole.Value(TreeOf(), extents, RuntimeRefs.Types.RecordExtents), context, fixedForm));

    /// <summary>⛔ THE ONE READER OF A GROUP OPERAND'S IMAGE IN A <b>SENDING</b> CONTEXT — <see cref="GroupImage"/>,
    /// except that an occurs-depending group sends only its ISO §2023:13.18.38.4 GR8 CURRENT-count part. Both GR8 arms
    /// agree on the sending direction: GR8a (data-name-1 outside the group) and GR8b (data-name-1 inside, "and the
    /// group data item is referenced as a sending operand") each say "only that part of the table area that is
    /// specified by the value of the data item referenced by data-name-1 at the start of the operation will be
    /// used"; only a RECEIVING operand takes the maximum length, which is <see cref="WriteGroupImage"/>'s
    /// <c>DependingInside</c> split.
    /// <para>Consumers (<c>OperandText.FieldAsString</c>, <c>StorageImage.Of</c>, <c>NumericRenderer.FieldNumCore</c>)
    /// do not spell this dispatch themselves: a copy lacking the ODO arm, <c>Read(OdoGroupPlace o) =&gt; Read(o.Inner)</c>,
    /// would hand a Tier-B / BASED string window straight into <c>.AsImage()</c> (CS1061) and return the MAXIMUM image
    /// where GR8 wants the current extent.
    /// One rule, one place.</para></summary>
    public static string SendingGroupImage(Place group, string context = "whole-group image of", bool transfer = false) =>
        GroupImageAs(group, AccessDir.Sending, context, transfer);

    /// <summary>A group operand's character image as seen in direction <paramref name="dir"/> — the GR8
    /// current-extent slice when <see cref="UsesCurrentExtent"/>, otherwise the full (maximum) image.</summary>
    private static string GroupImageAs(Place group, AccessDir dir, string context, bool transfer = false) =>
        group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir) ? SendingImage(o, context, transfer) : GroupImage(group, context, transfer);

    /// <summary>⛔ <b>THE ONE READER OF A GROUP OPERAND'S SENDING VALUE</b> — the dispatch over ISO §2023:13.18.29.4's
    /// three kinds of group, written once. A BIT group is "treated as though it were an elementary data item of
    /// usage bit … described with PICTURE 1(m)" (GR1b), so its value is its boolean positions
    /// (<see cref="ElementaryAs"/>); a NATIONAL group is the same with PICTURE N(m) (GR2b), so its value is its
    /// national positions (the same reader); an ALPHANUMERIC group (GR3) sends its storage image
    /// (<see cref="SendingGroupImage"/>). Each arm carries §2023:13.18.38.4 GR8's current-extent slice itself.
    /// <para>Every reader takes this one dispatch: a reader that decodes EVERY group through the alphanumeric image
    /// (as <c>NumericRenderer.FieldNumCore</c> would without the bit and national arms) turns <c>MOVE NG TO PIC 9(3)</c> over a
    /// GROUP-USAGE NATIONAL group holding N"12" into a decode of the UTF-16BE BYTES 00 31 00 32 as digits, where §2023:14.9.25.4 GR6d 3
    /// treats a national sender "as if it were an unsigned integer" of its character positions — and the
    /// GR1 zero-length-item test in <c>MoveEmitter</c> must not read a national group's STRUCT <c>.Length</c> (CS1061).</para></summary>
    /// <param name="transfer">True for a ONE-WAY consumer of the alphanumeric arm (the digit decode of a group in a numeric
    /// position) - see <see cref="GroupImage"/>; the bit and national arms have no pointer-leaf shape.</param>
    public static string SendingGroupValue(Place group, string context = "whole-group image of", bool transfer = false) =>
        ChannelOf(group.Item) is var channel && channel == GroupValueChannel.Image ? SendingGroupImage(group, context, transfer)
        : ElementaryAs(group, channel, AccessDir.Sending);

    /// <summary>⛔ THE READ TWIN OF <see cref="WriteGroupValue"/>: the value of a group operand that a verb reads, rewrites and
    /// stores back through <see cref="WriteGroupValue"/> in the RECEIVING direction (STRING's identifier-3, ISO §2023:14.9.43.4
    /// GR7 — every position the transfer does not touch keeps its content). The image is the one the store replaces, so it
    /// follows the same <see cref="UsesCurrentExtent"/> law: an occurs-depending group whose data-name-1 lies INSIDE it is
    /// read at its MAXIMUM length, as GR8b's second sentence sizes a receiving operand (§1985:VI.5.8.4 GR3b), and every other
    /// group is read as <see cref="SendingGroupValue"/> reads it. Reading the current extent and storing at the maximum
    /// left the stored image short.</summary>
    public static string ReceivingGroupValue(Place group, string context = "whole-group image of") =>
        ChannelOf(group.Item) is var channel && channel == GroupValueChannel.Image ? GroupImageAs(group, AccessDir.Receiving, context)
        : ElementaryAs(group, channel, AccessDir.Receiving);

    /// <summary>The SENDING character image of an occurs-depending GROUP operand (ISO §2023:13.18.38.4 GR8 — only the
    /// current-count part: the maximum image truncated to the current extent, a prefix by SR22).</summary>
    public static string SendingImage(OdoGroupPlace p, string context = "whole-group image of", bool transfer = false) =>
        $"{GroupImage(p.Inner, context, transfer)}.Substring(0, {CharLengthExpr(p)})";

    /// <summary>The three channels of a group's value (ISO §2023:13.18.29.4): an ALPHANUMERIC group (GR3) is its storage
    /// image; a BIT group "is treated as though it were an elementary data item of usage bit and class and category boolean
    /// described with PICTURE 1(m), where m is the bit length of the group" (GR1b), so its value is its boolean positions;
    /// a NATIONAL group is the same with PICTURE N(m) (GR2b), so its value is its national positions. The channels speak
    /// DIFFERENT ALPHABETS: <c>AsImage()</c> is the storage characters (ceil(m/8) packed characters for a bit group, two
    /// bytes per national position), <c>AsBits()</c> is m boolean positions and <c>AsNat()</c> m
    /// national positions, so a consumer that reaches for the image reader on a bit or national group compares packed
    /// bytes or UTF-16BE bytes against boolean or national literals.</summary>
    private enum GroupValueChannel { Image, Bits, National }

    /// <summary>⛔ THE ONE CHOICE OF A GROUP'S VALUE CHANNEL: every reader, writer and extent of a group's
    /// value asks it, so a fourth channel or a change to the choice is made here once.</summary>
    private static GroupValueChannel ChannelOf(DataItem group) =>
        !group.IsAsIfElementary ? GroupValueChannel.Image
        : group.GroupUsage is GroupUsage.Bit ? GroupValueChannel.Bits
        : GroupValueChannel.National;

    /// <summary>An occurs-depending group's CURRENT extent (§2023:13.18.38.4 GR8) in the positions of
    /// <paramref name="channel"/>: character positions of the storage image (<see cref="CharLengthExpr"/>), bit positions
    /// (<see cref="LengthExpr"/>), or national positions — the byte extent the image slices at over the pinned
    /// bytes-per-national-position (§2023:13.18.60.4 GR8 leaves it to the implementor; D-N1 pins two), never a literal 2
    /// written here.</summary>
    private static string Positions(OdoGroupPlace p, GroupValueChannel channel) =>
        channel == GroupValueChannel.Image ? CharLengthExpr(p)
        : channel == GroupValueChannel.Bits ? LengthExpr(p)
        : $"({CharLengthExpr(p)}) / {RuntimeApi.BytesPerNational}";

    /// <summary>⛔ THE ONE READER OF A BIT OR NATIONAL GROUP'S VALUE: the generated <c>AsBits()</c> or
    /// <c>AsNat()</c> position string, cut to §2023:13.18.38.4 GR8's CURRENT extent in direction <paramref name="dir"/>
    /// (<see cref="UsesCurrentExtent"/>) when an occurs-depending table lies beneath it. A Tier-B <c>RedefViewPlace</c> has no
    /// struct to ask: its <see cref="BitWindow"/> or <see cref="NationalWindow"/> read already IS the position string.
    /// §2023:13.18.44.3 SR5 bars an occurs-depending table on either side of a REDEFINES, so an
    /// <c>OdoGroupPlace</c> over a view cannot carry one beyond a BASED record's.</summary>
    private static string ElementaryAs(Place group, GroupValueChannel channel, AccessDir dir) =>
        group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir)
            ? $"{ElementaryValue(o.Inner, channel, Read(o.Inner))}.Substring(0, {Positions(o, channel)})"
            : ElementaryValue(group, channel, Read(group));

    /// <summary>The position string of a bit or national group, read through <paramref name="struct"/> (the place's
    /// <see cref="Read"/>, or its <see cref="GroupTarget"/> when the value is spliced and stored back): the generated
    /// <c>AsBits()</c> / <c>AsNat()</c>, or a Tier-B view's own window read.</summary>
    private static string ElementaryValue(Place group, GroupValueChannel channel, string @struct) =>
        group is RedefViewPlace ? Read(group)
        : $"{@struct}.{(channel == GroupValueChannel.Bits ? "AsBits" : "AsNat")}()";

    /// <summary>⛔ THE ONE WRITER OF A BIT OR NATIONAL GROUP'S VALUE: the generated <c>FromBits</c> /
    /// <c>FromNat</c> distributes the positions to the subordinates (re-serializing national positions to the group's
    /// byte image), or a Tier-B view's window write splices them into the class's backing. GR8a (data-name-1 OUTSIDE an
    /// occurs-depending table beneath the group) modifies only the current extent: the stored prefix is spliced over the
    /// live position string, the positions past the count untouched (a bit splice pads boolean zero). GR8b (data-name-1
    /// inside) keeps the maximum length, the plain arm. <paramref name="dir"/> is the extent law
    /// (<see cref="UsesCurrentExtent"/>).</summary>
    private static string ElementaryWrite(Place group, string value, GroupValueChannel channel, AccessDir dir) =>
        group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir)
            ? ElementaryStore(o.Inner, RuntimeApi.StrWindowInto(ElementaryValue(o.Inner, channel, GroupTarget(o.Inner)), "1",
                Positions(o, channel), value, channel == GroupValueChannel.Bits ? "'0'" : null), channel)
            : ElementaryStore(group, value, channel);

    private static string ElementaryStore(Place group, string value, GroupValueChannel channel) =>
        group is RedefViewPlace ? Write(group, value)
        : channel == GroupValueChannel.Bits ? $"{GroupTarget(group)}.FromBits({value});"
        : $"{GroupTarget(group)}.FromNat({value});";

    /// <summary>⛔ <b>THE ONE WRITER OF A GROUP OPERAND'S VALUE</b> — the receiving twin of
    /// <see cref="SendingGroupValue"/>, over the same three kinds of group (ISO §2023:13.18.29.4): a BIT group takes its
    /// boolean-position string (<see cref="ElementaryWrite"/>, GR1b), a NATIONAL group its national-position string
    /// (the same writer, GR2b), an ALPHANUMERIC group its character image (<see cref="WriteGroupImage"/>, GR3).
    /// A verb that READS a group operand's value through <see cref="SendingGroupValue"/>, rewrites it and stores it
    /// back (INSPECT REPLACING/CONVERTING, STRING's receiver) must store through THIS, in the SAME alphabet it read:
    /// both verbs stored a national group's national-position string through the BYTE-image writer,
    /// so `INSPECT NG CONVERTING N"A" TO N"Z"` over five N"A" positions wrote ten UTF-16 characters into ten bytes
    /// and the group read back as mojibake. <paramref name="dir"/> is the §2023:13.18.38.4 GR8 extent law of the store:
    /// <see cref="AccessDir.Receiving"/> keeps GR8b's maximum length for a depending-INSIDE table;
    /// <see cref="AccessDir.Sending"/> splices over the CURRENT extent whatever the depending position — the store
    /// of a statement whose rules size the operand "as a sending data item" (INSPECT §2023:14.9.22.4 GR1), so the value
    /// it writes back is exactly as long as the value it read.
    /// <para>A Tier-B REDEFINES view (<see cref="RedefViewPlace"/>) is written through its window's own
    /// <see cref="Write"/>, whatever its group kind, because that is the pair of what the operand readers read
    /// (<c>OperandText</c>'s view arm precedes the group dispatch, and this struct-less window has no
    /// <c>FromNat</c> / <c>FromBits</c>): the window's coding IS the value alphabet — characters for an alphanumeric
    /// group, boolean positions for a bit group, national positions for a national group (§2023:13.18.29.4 GR1b/GR2b;
    /// a national group's view was written as its BYTE window, so ten characters stood for five
    /// positions). The STORAGE image of a view is the other channel, <see cref="WriteGroupImage"/>.</para></summary>
    public static string WriteGroupValue(Place group, string value, string context, AccessDir dir = AccessDir.Receiving) =>
        group is RedefViewPlace ? Write(group, value)
        : !group.Item.IsAsIfElementary
            ? (group is OdoGroupPlace o && PlaceFacts.UsesCurrentExtent(o, dir) ? ReceiveInto(o, value) : WriteGroupImage(group, value, context))
        : ElementaryWrite(group, value, ChannelOf(group.Item), dir);

    /// <summary>⛔ THE CURRENT SIZE, IN REFERENCE-MODIFICATION POSITIONS, OF AN OCCURS-DEPENDING GROUP OPERAND — the
    /// quantity a read of <c>G (n:m)</c> measures its leftmost position against, because the read slices the SENDING
    /// string (<see cref="SendingGroupValue"/>), whose length is exactly this: bit positions for a bit group
    /// (<see cref="LengthExpr"/>), national positions for a national group, character
    /// positions of the storage image otherwise (<see cref="CharLengthExpr"/>). §2023:8.4.3.3.4 GR5 tests a position against
    /// "the area of identifier-1", and §2023:13.18.38.4 GR8 makes that area the group's current extent.
    /// The three arms are the three channels <see cref="SendingGroupValue"/> chooses between, so an operand that needs
    /// the SIZE and not the string — ADDRESS OF — cannot disagree with the read.</summary>
    public static string CurrentPositionsExpr(OdoGroupPlace p) => Positions(p, ChannelOf(p.Item));

    /// <summary>⛔ THE C# <c>int</c> EXPRESSION OF A SLICE'S EVALUATED LENGTH — §2023:8.4.3.3.4 GR5c: the specified length,
    /// through the ONE saturating narrowing of a reference modifier's length, or for the omitted form
    /// "up to and including the rightmost position of the data item referenced by identifier-1" from the leftmost one,
    /// computed in <c>long</c> so a saturated start cannot overflow it and floored at zero (the slice's own read or write
    /// raises EC-BOUND-REF-MOD for a leftmost position out of range, naming its exact value). identifier-1's positions are
    /// its static count (<see cref="RefModPlace.StaticInnerPositions"/>: a SIGN SEPARATE position and a bit group's
    /// as-if positions included) or, for an item whose length is a run-time value, its current one: a
    /// DYNAMIC LENGTH item's (§2023:8.5.1.10.4 "is treated as a fixed-length data item whose length is the dynamic-length
    /// elementary item's current length") and an ANY LENGTH item's, its argument's (§2023:13.18.2.4 GR1b), both the length
    /// of the read (the ANY LENGTH width idiom, <c>ReceivingStore.AnyLengthWidth</c>). The ACCEPT transfer and a CALL /
    /// INVOKE argument's area extent both take it, so the two cannot measure one slice two ways (ACCEPT
    /// re-spelled identifier-1's positions as its PICTURE length, one position for both run-time-length shapes and one
    /// short of a SIGN SEPARATE item).</summary>
    public static string SliceLength(RefModPlace r) =>
        r.Length is { } length ? RuntimeApi.HostInt32(RuntimeApi.RefModLength(length))
        : $"(int)global::System.Math.Max(0L, {InnerPositionsExpr(r)} - (long)({RmStart(r)}) + 1)";

    /// <summary>identifier-1's positions as a C# expression, at execution when its length is a run-time value (see
    /// <see cref="SliceLength"/>).</summary>
    private static string InnerPositionsExpr(RefModPlace r) =>
        r.StaticInnerPositions is { } size ? size.ToString()
        : $"{Read(r.Inner)}.Length";

    /// <summary>A receiving store over an occurs-depending GROUP operand's CURRENT extent (GR8a — depending-outside):
    /// splice the stored prefix over the live image, leaving positions past the count unmodified. A zero current
    /// extent (OCCURS 0 TO n DEPENDING at count 0, §2023:13.18.38.4 GR8a) is a no-op store, NOT a reference-modification
    /// violation — this is an image WINDOW the compiler chose (<see cref="RuntimeApi.StrWindowInto"/>), not a user
    /// ref-mod, so it never raises EC-BOUND-REF-MOD (review V48).</summary>
    public static string ReceiveInto(OdoGroupPlace p, string imageExpr) =>
        WriteGroupImage(p.Inner, RuntimeApi.StrWindowInto(GroupImage(p.Inner), "1", CharLengthExpr(p), imageExpr),
            "occurs-depending group receive");

    /// <summary>The C# <c>int</c> expression for an occurs-depending group operand's current POSITION extent (GR8):
    /// the fixed prefix plus data-name-1's clamped value × the element width, read at the operation site. The unit
    /// is the group's own — BIT positions for a subtree holding USAGE BIT leaves (§2023:8.5.1.6.3),
    /// character positions otherwise — so this is the extent the <c>AsBits</c>/<c>FromBits</c> channel slices at.</summary>
    public static string LengthExpr(OdoGroupPlace p) =>
        RuntimeApi.TableOdoExtentTrimmed(CountRead(p.Depending), p.MinOccurs, p.MaxOccurs, p.FixedUnits, p.ElemUnits, p.TrailingUnits);

    /// <summary>The same extent in CHARACTER positions — <see cref="LengthExpr"/> rounded up (the identity when the
    /// positions already ARE characters). This is what the <c>AsImage</c>/<c>FromImage</c> channel slices at.</summary>
    public static string CharLengthExpr(OdoGroupPlace p) =>
        RuntimeApi.TableOdoExtentChars(CountRead(p.Depending), p.MinOccurs, p.MaxOccurs,
            p.FixedUnits, p.ElemUnits, p.TrailingUnits, p.PositionsPerCharacter);

    /// <summary>⛔ THE ONE RENDERER OF A TABLE'S OCCURRENCE COUNT (the <see cref="AllCount"/> model): the fixed
    /// OCCURS count (ISO §2023:13.18.38.4 GR4); an occurs-depending table's data-name-1 value CLAMPED to
    /// [integer-1, integer-2] with EC-BOUND-ODO outside (GR7 — <c>CobolTable.OdoExtent</c> over a unit element,
    /// the same clamp the sending image applies); a dynamic-capacity table's current capacity (§2023:8.5.1.9.1).
    /// <para>Promoted here from <c>IntrinsicRenderer</c> when INITIALIZE's per-occurrence loop became the second
    /// consumer: a <c>table(ALL)</c> argument's range and an INITIALIZE loop bound are the SAME
    /// question about the SAME model, and the second spelling is what this repo's one-rule-one-place rule
    /// forbids. The §2023:14.6.9.2 element moves of a variable-length group MOVE are the third.</para></summary>
    public static string OccurrenceCount(AllCount c) => c switch
    {
        AllCount.Fixed f => f.Occurs.ToString(),
        AllCount.Odo o => RuntimeApi.TableOdoExtent(CountRead(o.Depending), o.MinOccurs, o.MaxOccurs, 0, 1),
        AllCount.Capacity cap => Read(cap.Register),
        // A report writer OCCURS … DEPENDING level (§2023:13.18.38.4 GR13 — data-name-1 inside [integer-1, integer-2 − 1],
        // else integer-2; never clamped, never EC-BOUND-ODO).
        AllCount.ReportDepending d => RuntimeApi.ReportDependingCount(
            RuntimeApi.HostInt32(CountRead(d.Depending)), d.MinOccurs, d.MaxOccurs),
    };

    /// <summary>The ranges of a <see cref="TableAllPlace"/>'s enumerated levels, outermost first, each a C# lambda over the index vector
    /// (<c>v =&gt; (long)(count)</c>), so a nested dynamic-capacity table's capacity reads the OUTER occurrence's: the one spelling the
    /// two enumerations of the place share — a table(ALL) argument list (<c>IntrinsicArguments.AllArgs</c>) and a whole table's storage image
    /// (<c>CobolTable.AllImage</c>).</summary>
    public static IEnumerable<string> AllCountLambdas(TableAllPlace all)
    {
        string v = LocalNames.Of(all.Indices.Local);
        return all.Counts.Select(c => $"{v} => (long)({OccurrenceCount(c)})");
    }
}
