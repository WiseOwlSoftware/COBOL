// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Compiler.CodeGen.DataDivision;
using WiseOwl.Cobol.Compiler.CodeGen.Emit;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.CodeGen.Roslyn;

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
    /// as it does to a subscript (kb/Work PB1117 — the profile-less read decoded that image through a tolerant
    /// digit scan, so the condition was unreachable and a signed image's sign was dropped). Every emitter that
    /// needs a count calls THIS, never <c>RuntimeApi.PositionRead(Read(p), …)</c> by hand.</summary>
    public static string CountRead(Place p) => p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false }
        ? RuntimeApi.PositionRead(Read(p), p.Item.ProfileName, refMod: false)
        : RuntimeApi.PositionDigits(Read(p));

    /// <summary>A C# expression that reads <paramref name="p"/>'s current value.</summary>
    public static string Read(Place p) => p switch
    {
        // A reference-modified slice inner(start:length) (ISO §2023:8.4.3.3): a substring of the inner field's image.
        RefModPlace r => RuntimeApi.StrRefMod(Read(r.Inner), RmStart(r), RmLen(r), r.AllowZeroLength),
        // A NUMERIC item viewed as its character image (ISO §2023:8.4.3.3.4 GR6 ref-mod; §2023:13.18.45 a RENAMES span leaf):
        // the BYTES it occupies — its zoned digits for USAGE DISPLAY, its radix-2 / BCD bytes for BINARY / PACKED
        // (V59), which is what a span over it renames.
        // ⛔ A NATIVE FLOAT carrier takes the IEEE lane (kb/Work PB187): FormatImage has no float overload (the
        // runtime names the float lanes distinctly — an integer argument would be ambiguous between Int128 and
        // float), so this arm was a CS1503 on the first NATIVE float read through its image, e.g. a COMP-1
        // argument crossing to a windowed COMP-1 formal. An image-stored float is already its image.
        NumericImagePlace n => n.Inner.Item is { Pic.IsFloat: true, StoreAsImage: false }
            ? NumericRenderer.ImageOfCarrier(Read(n.Inner), n.Inner.Item)
            : RuntimeApi.NumFormatImage(Read(n.Inner), n.Inner.Item.ProfileName),
        // A NATIONAL cell viewed as its STORAGE BYTES (a RENAMES THROUGH alias's leaf, §2023:13.18.45.4 GR2; kb/Work PB1665,
        // PB2466): its characters serialized as UTF-16BE pairs (D-N1), the same NationalImage.Bytes every other storage
        // image uses.
        NationalBytesPlace b => RuntimeApi.NatBytes(Read(b.Inner)),
        // A GROUP viewed as its character image for reference modification (ISO §2023:8.4.3.3.3 SR1 / §2023:8.4.3.3.4 GR6 —
        // kb/Work PB70), READ: §2023:8.4.3.3.4 GR5 makes the unique data item "a subset of the data item referenced by
        // identifier-1", so a ref-mod READ references the group as a SENDING operand and an occurs-depending group
        // sends only its CURRENT-count part under BOTH §2023:13.18.38.4 GR8 arms — GR8a (data-name-1 outside) and GR8b
        // ("included in the same group and the group data item is referenced as a sending operand"). A position
        // past the count is therefore EC-BOUND-REF-MOD, never a read of the unused table area (kb/Work PB202: this
        // arm used to gate the slice on data-name-1 lying OUTSIDE and read the MAXIMUM image for a depending-inside
        // group). The receiving direction is GroupImageAs(…, Receiving) — the splice base in the Write arm below.
        GroupImagePlace g => GroupImageAs(g.Inner, AccessDir.Sending, "reference modification of group"),
        // A BIT GROUP reference-modified in BIT POSITIONS (ISO §2023:8.4.3.3.4 GR5a; §2023:8.4.3.3.3 SR1's last sentence;
        // §2023:13.18.29.4 GR1b's as-if PICTURE 1(m)) — kb/Work PB173. AsBits() is the generated unpacked boolean
        // string (BitImageCodec.EmitBitMethods, already emitted for every bit group); the RefModPlace above
        // then slices IT, so GR5a's units are structural rather than a per-site adjustment. ⛔ THROUGH THE ONE
        // BIT READER, which carries §2023:13.18.38.4 GR8a's current-extent arm exactly as the GroupImagePlace arm
        // above does — the capability guard the image twin also carries is UNREACHABLE here and deliberately
        // absent: §2023:13.18.29.3 SR1 bars a variable-length group from GROUP-USAGE and SR2 forces every subordinate
        // elementary item to be usage bit / category boolean, so a bit group is always image-capable.
        BitImagePlace b => ElementaryAs(b.Inner, GroupValueChannel.Bits, AccessDir.Sending),
        // A NATIONAL GROUP reference-modified in NATIONAL POSITIONS (§2023:8.4.3.3.4 GR5a's "otherwise … character
        // positions" — the item's OWN characters; §2023:13.18.29.4 GR2b's as-if PICTURE N(m)) — kb/Work PB327. The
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
        // ⛔ A DYNAMIC-LENGTH LINKAGE item is read through a description that does not own its storage (kb/Work
        // PB1118): §2023:14.2.3 GR8 makes a formal occupy "the same storage area as the argument", which the caller wrote
        // through ITS DYNAMIC LENGTH clause, so §2023:14.6.13.2 GR5's agreement with THIS one is asked at every sending
        // read. Every other dynamic-length item was stored only through its own description, whose store truncates
        // to the maximum, so it always agrees and renders the plain field (no scaffolding).
        MemberPlace m when ReadsForeignDynamicLength(m.Item) =>
            RuntimeApi.DynAgree(RenderPath(m.Path, AccessDir.Sending), m.Item.DynMaxSize),
        // A direct member/fixed-table access — the structural path rendered as a C# lvalue.
        MemberPlace m => RenderPath(m.Path, AccessDir.Sending),
        // A subscripted OCCURS DYNAMIC element read — the trailing DynTableSegment renders RefSending (§2023:8.5.1.9.2).
        DynTablePlace d => RenderPath(d.Path, AccessDir.Sending),
        // A Tier-B REDEFINES view (§2023:13.18.44): the (offset, width) character window over the class's ONE backing —
        // or, for a USAGE BIT member, its BIT window over the same backing (kb/Work PB203): §2023:13.18.44.4 GR1 states
        // the storage association in BITS and §2023:13.18.29.4 GR1c sends a bit group's members through §2023:8.5.1.6.3, so
        // the member's positions are bit positions and its VALUE is the boolean carrier they hold — never the
        // characters of the byte that happens to contain them.
        RedefViewPlace { Coding: BitWindow b } v => RuntimeApi.BitsReadWindow(
            RenderPath(v.Backing, AccessDir.Sending), $"(int)({PositionRenderer.Render(b.Offset)})", b.Bits.ToString()),
        // A NATIONAL member of the class (kb/Work PB231 — RESIDUE-11): its window is still the byte window
        // above, but a national character position occupies TWO of those bytes (ISO §2023:13.18.60.4 GR8 leaves the
        // size to the implementor; D-N1 pins two), so the read TRANSCODES the UTF-16BE pair back to the
        // member's value carrier — exactly as the bit arm reads a boolean carrier rather than the characters of
        // the byte that holds it. The offset is 0-based here (the runtime window helpers count from zero,
        // unlike the 1-based CobolString ref-mod the identity arm below uses).
        RedefViewPlace { Coding: NationalWindow n } v => RuntimeApi.NatReadWindow(
            RenderPath(v.Backing, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})", n.Positions.ToString()),
        // A POINTER-CLASS member of the class (kb/Work PB231 — the pointer third): its value is a MANAGED
        // REFERENCE, not bytes, so it rides the same storage area's SLOT at the same byte offset its reserved
        // bytes occupy. The null state is the item's own DefaultInitializer, which is how §2023:14.9.3.4 GR9's
        // "data items of class object or class pointer in the allocated storage are initialized to null"
        // becomes a property of an unwritten slot rather than of a seeding loop. Reading the CELL (not the
        // backing string) is what makes the two halves provably one area — and it goes through the SAME cell
        // property whose GR3/GR4 deref guard the byte half already fires.
        RedefViewPlace { Coding: SlotWindow s } v => RuntimeApi.PtrSlotRead(
            RenderPath(s.Cell, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})",
            v.ViewItem.ElementType, v.ViewItem.Pic!.DefaultInitializer),
        // A DYNAMIC-LENGTH member of a cell-backed class (kb/Work PB1026): its content rides the cell's dynamic
        // slot (§2023:8.5.1.10.3 — "located elsewhere"), so every description sharing the cell reads the same content —
        // and any of them may have written it, so the read asks §2023:14.6.13.2 GR5's agreement with THIS member's
        // DYNAMIC LENGTH clause (kb/Work PB1118: an EXTERNAL record described LIMIT 20 in one program and LIMIT 5 in
        // another).
        RedefViewPlace { Coding: DynSlotWindow d } v => RuntimeApi.DynAgree(
            RuntimeApi.CellDynRead(RenderPath(d.Cell, AccessDir.Sending), PositionRenderer.Render(d.Ordinal),
                national: v.ViewItem.ImageUnit > 1), v.ViewItem.DynMaxSize),
        // A VARIABLE-LENGTH GROUP of a cell-backed class (kb/Work PB1026): read as its contiguous image at its
        // current extent — §2023:8.5.1.11.2, the same composition a declared group's CurrentImage() performs.
        // (A plain read is the group's MAXIMUM image: the OCCURS DEPENDING count is an operand decision, made by
        // VarGroupCurrentImage through OdoGroupPlace — §2023:13.18.38.4 GR8.)
        RedefViewPlace { Coding: VarGroupWindow g } v => CellVarContiguous(v, g, g.Odo.Max.ToString()),
        RedefViewPlace v => ByteWindowRead(v),
        // The OCCURS DYNAMIC CAPACITY register (§2023:13.18.38.4 GR15): a read-only view over the table's current capacity.
        CapacityRegisterPlace c => $"{RenderPath(c.Table, AccessDir.Sending)}.Capacity",
        // A REPORT SECTION sum counter (§2023:13.18.54.4 GR1/GR4/GR12): RWCS engine state, read at the counter's own
        // scale and landed in the counter's own CLR carrier (kb/Work PB1666). The identity is the ENTRY's
        // ordinal, never GR5's data-name (kb/Work PB882).
        ReportSumCounterPlace s => RuntimeApi.ReportSumImage(s.ReportIndex, s.Depth, SumAddress(s), s.RegisterItem.ProfileName),
        // A report's PAGE-COUNTER (ISO §2023:8.4.3.15.4 GR1 — a temporary unsigned integer maintained per report):
        // RWCS engine state, scale 0. Reachable on the SENDING side only through a receiving place that is then
        // read back (a rounded/size-error resultant); the plain sending reference is BoundReportCounterRef, and
        // BOTH render through the one RuntimeApi spelling (kb/Work PB429).
        ReportPageCounterPlace pc => RuntimeApi.ReportCounterRead(pc.ReportIndex, pc.Depth, isPage: true),
        // The X3.23-1985 DEBUG-ITEM register / member (VCR 7.17): a read-only view over the program's __dbgItem.
        DebugRegisterPlace d => DebugRead(d.Member),
        // The predefined object reference EXCEPTION-OBJECT (ISO §2023:8.4.3.6.4 GR1 — "references the current exception
        // object. If an exception object is not associated with the current exception, EXCEPTION-OBJECT is set to
        // null"; GR2 — "There is one instance of EXCEPTION-OBJECT in a run unit"), which IS the run unit's one
        // ExceptionState. The SAME expression SET … TO EXCEPTION-OBJECT already renders (OoEmitter), now reachable
        // from every sending position because the resolver knows the name (kb/Work PB922).
        ExceptionObjectPlace => RuntimeApi.ExceptionObjectRead,
        // A table(ALL) intrinsic argument (ISO §2023:15.3; kb/Work PB62) is an ENUMERATION, never a single value — the
        // intrinsic argument-list renderers expand it (IntrinsicRenderer.ArgArray); reaching a read here is a
        // renderer that forgot to, and it must fail at compile time rather than emit an unbound index variable.
        TableAllPlace a => throw new System.InvalidOperationException(
            $"a table(ALL) argument over '{a.Element.Item.CobolName ?? a.Element.Item.ClrName}' reached a single-value read — the argument-list renderer must enumerate it"),
        _ => throw Unhandled(p),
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

    /// <summary>A C# statement (with trailing <c>;</c>) that stores <paramref name="rhs"/> into <paramref name="p"/>.</summary>
    public static string Write(Place p, string rhs) => p switch
    {
        // Splice the new slice back into the inner field, preserving its width. A BOOLEAN receiver pads with
        // boolean-zero (§2023:14.6.8.6; §2023:8.4.3.3.4 GR5a); every other category keeps the space fill.
        // ⛔ THE PAD READS OperandPic, NOT RAW Pic (kb/Work PB173 — one of the TWO arms of this defect; the other
        // is MoveEmitter.SliceStore's figurative fill, nine files away, which made the identical raw-`Pic` read).
        // `Pic` is NULL for any GROUP, so a BIT-GROUP slice padded with SPACE where §2023:14.6.8.6 requires the value
        // be "transferred … into the corresponding boolean positions of the receiving data item, with zero fill
        // or truncation to the right". `OperandPic` is the ONE category reader — it answers the bit group's as-if
        // PICTURE 1(m) (Boolean), which is what RefModPlace.Category on the very next line of Place.cs already
        // used; D20's consumer-switch sweep named that site and omitted these two, and that omission IS the bug.
        // The characters a boolean slice RECEIVES are converted to boolean positions first (D-B5, kb/Work PB3666: '1' to
        // one, every other character to zero): the splice fits them, it does not judge them.
        RefModPlace r => Write(r.Inner, RuntimeApi.StrSpliceInto(SpliceBase(r.Inner), RmStart(r), RmLen(r),
            r.Inner.Item.OperandPic is { Category: PicCategory.Boolean } ? RuntimeApi.BoolFromCharacters(rhs) : rhs,
            r.Inner.Item.OperandPic is { Category: PicCategory.Boolean } ? "'0'" : null, allowZeroLength: r.AllowZeroLength)),
        // Decode the spliced image back into the typed field (via the FormatImage/StoreImage pair — the same
        // bytes the read produced, so a splice round-trips whatever the item's byte form is).
        // The float twin of the read arm above (kb/Work PB187) — the IEEE decode, narrowed to the carrier type.
        NumericImagePlace n => n.Inner.Item is { Pic.IsFloat: true, StoreAsImage: false }
            ? Write(n.Inner, NumericRenderer.CarrierOfImage(rhs, n.Inner.Item))
            : Write(n.Inner, RuntimeApi.NumStoreImage(rhs, n.Inner.Item.ProfileName, Read(n.Inner))),
        // The receiving twin of the national-bytes read above: the cell's positions decoded out of its byte image
        // (NationalImage.ReadWindow, the one inverse of NatBytes). A byte slice that split a character was spliced
        // into the cell's WHOLE image first (the RefModPlace arm), so the decode always sees whole pairs.
        NationalBytesPlace b => Write(b.Inner, RuntimeApi.NatReadWindow(rhs, "0", b.Inner.Item.ImageWidth.ToString())),
        // The spliced group image goes back through the ONE group-image store (kb/Work PB70).
        GroupImagePlace g => WriteGroupImage(g.Inner, rhs, "reference modification into group"),
        // The spliced BOOLEAN string goes back through the generated FromBits, which distributes the boolean
        // positions to the subordinates (kb/Work PB173 — the receiving twin of the BitImagePlace read arm; the
        // same distribution the `MemberPlace { Item.IsAsIfElementary: true }` bit arm below performs for a whole
        // bit-group receiver, now reached through the ref-mod slice as well). ⛔ THROUGH THE ONE BIT WRITER,
        // which carries §2023:13.18.38.4 GR8's DependingInside direction split exactly as WriteGroupImage does.
        BitImagePlace b => ElementaryWrite(b.Inner, rhs, GroupValueChannel.Bits, AccessDir.Receiving),
        // The spliced NATIONAL string goes back through the generated FromNat (kb/Work PB327 — the receiving twin
        // of the NatImagePlace read arm, and the national twin of the bit arm above).
        NatImagePlace n => ElementaryWrite(n.Inner, rhs, GroupValueChannel.National, AccessDir.Receiving),
        RenamesPlace n => WriteRenames(n, rhs),
        // A WHOLE bit or national group receiver that also carries an occurs-depending table takes GR8's direction
        // split through the ONE writer of its channel — this arm must precede the plain ODO unwrap below, which would
        // otherwise hand the MemberPlace arm the MAXIMUM length for a GR8a (depending-outside) receiver (kb/Work PB173,
        // PB327: the split belongs to the bit or national writer, not to the byte-image one).
        OdoGroupPlace { Item.IsAsIfElementary: true } o => ElementaryWrite(o, rhs, ChannelOf(o.Item), AccessDir.Receiving),
        OdoGroupPlace o => Write(o.Inner, rhs),
        // A bit / national GROUP receiving as an ELEMENTARY item (§2023:13.18.29.4 GR1b/GR2b; D20/PB79): the value is
        // its as-if picture's string — the bit string for a bit group (the ONE bit writer's FromBits distributes
        // the boolean positions to the subordinates), the national character image for a national group (the ONE
        // group-image store). ⛔ BOTH structural shapes (kb/Work PB1411's sweep): an element of a dynamic-capacity
        // table that is a bit / national group is a DynTablePlace, and it used to fall to the plain dynamic-table
        // assignment below — `RefReceiving(i) = "<bits>"`, CS0029 on legal source. The writers reach it through
        // GroupTarget's RefReceiving, so the element is created (§2023:8.5.1.9.3) and then distributed.
        // ⛔ THE NATIONAL WRITER, not the byte-image one (kb/Work PB327): a national group's as-if PICTURE N(m) value is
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
        // counter's own scale (GR1); there is no storage to write (kb/Work PB840).
        ReportSumCounterPlace s => RuntimeApi.ReportSumStoreImage(s.ReportIndex, s.Depth, SumAddress(s), rhs, s.RegisterItem.ProfileName),
        // A report's PAGE-COUNTER as a RECEIVER — ISO §2023:8.4.3.15.3 SR1 admits it wherever an integer data item
        // may appear, and SR3 bars only LINE-COUNTER from the receiving side. The store goes to the RWCS engine;
        // there is no storage to write (kb/Work PB429).
        ReportPageCounterPlace pc => RuntimeApi.ReportPageCounterWrite(pc.ReportIndex, pc.Depth, rhs),
        // A program store into the X3.23-1985 DEBUG-ITEM register or a member (reference-modified too, through the RefModPlace splice above):
        // the standard states how the facility updates the register (general rule 11) and no rule against a program's store, so it lands
        // in the program-instance __dbgItem, as GnuCOBOL 3.2 does (kb/Work PB4858 review round 2, R2-3).
        DebugRegisterPlace d => DebugWrite(d.Member, rhs),
        // Unreachable by RULE: ISO §2023:8.4.3.6.3 SR1 — "EXCEPTION-OBJECT shall not be specified as a receiving
        // operand" — is screened at the ONE receiving chokepoint (ExpressionBinder.ResolveReceiving) and at SET's
        // own receiver list (OoBinder). The backstop for a receiver path that forgot the gate (kb/Work PB922).
        ExceptionObjectPlace => throw new System.InvalidOperationException(
            "EXCEPTION-OBJECT shall not be specified as a receiving operand (ISO §2023:8.4.3.6.3 SR1); a store must be "
            + "rejected at bind time and never reach PlaceRenderer.Write"),
        _ => throw Unhandled(p),
    };

    /// <summary>⛔ A STORE THROUGH A VIEW OF A POINTER-LOCATED CLASS IS RECORDED ON ITS CELL AS A RECEIVING REFERENCE
    /// (kb/Work PB2690): <paramref name="store"/>, then <c>StorageCell.Received</c> over the view's window. ISO §2023:8.5.1.9.3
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
    /// the store just created, which no boundary watched (kb/Work PB2690 branch review round 1 of wave 1078 A, finding
    /// R1-1). And only a description holding a table of a fixed (or DEPENDING) occurrence count can face a
    /// dynamic-capacity table (§2023:8.5.1.12.1: such a table corresponds to a table), so a store through a description with
    /// none records nothing and costs nothing.
    /// ⛔ The store and its record are ONE block statement: <see cref="Write"/> returns ONE C# statement, and its callers
    /// embed it where only one statement stands (a table SORT's place-back loop, <c>for (…) &lt;store&gt;</c>), so two
    /// bare statements would leave the record outside the loop, naming the loop's variable out of its scope (CS0103 on
    /// legal source: the 2002 table-SORT goldens over a BASED table, kb/Work PB2690's landing).</summary>
    private static string Received(RedefViewPlace v, string store) =>
        v is { Cell.Segments: [RootSegment area, ..] cell, ViewItem.Root: { Class.BasedPointerField: not null } root }
        && DataItem.DescendantsOf(root).Any(static d => d.Occurs is not null && !d.IsDynamicTable)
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
    /// them (kb/Work PB2690); the activated element's own references were recorded on its own area, and a store that
    /// reaches this storage only so is still recognised by its effect (<c>CobolVarGroup.OverlaidTable</c>).</summary>
    public static string WriteGroupCopy(RedefViewPlace v, string image) => WriteView(v, image);

    /// <summary>The store of <paramref name="rhs"/> through the Tier-B view <paramref name="v"/>, by its window's CODING: the
    /// storage form is already known (a <see cref="RedefViewPlace"/>, no decorator), so the switch asks only how the window
    /// is coded, and an uncoded window is the byte-window splice.</summary>
    private static string WriteView(RedefViewPlace v, string rhs) => v.Coding switch
    {
        // Splice the member's BOOLEAN positions back into the class's ONE backing, leaving every other bit of it
        // untouched (kb/Work PB203). ⛔ Bit-granular splicing is REQUIRED, not an optimization: §2023:8.5.1.6.3 puts two
        // same-level bit members at successive bit positions of the SAME byte, so a byte-granular store through
        // either would silently clobber the other. The value is first stored to exactly the member's boolean
        // position count with §2023:14.6.8.6's boolean-ZERO fill.
        BitWindow b => $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
            $"{RuntimeApi.BitsWriteWindow(RenderPath(v.Backing, AccessDir.Receiving),$"(int)({PositionRenderer.Render(b.Offset)})", RuntimeApi.StrStoreBoolean(rhs, b.Bits.ToString(), justifiedRight: false))};",
        // Splice the member's NATIONAL positions back into the class's ONE backing as UTF-16BE byte pairs,
        // leaving every other byte untouched (kb/Work PB231; §2023:13.18.44.4 GR1 — one storage area, so a write
        // through one view must not disturb another's bytes). The receiving twin of the national read arm; the
        // fit to exactly the member's position count happens in POSITIONS inside the runtime helper, because
        // padding the BYTES would manufacture U+2020 characters instead of national spaces.
        NationalWindow n => $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
            $"{RuntimeApi.NatWriteWindow(RenderPath(v.Backing, AccessDir.Receiving),$"(int)({PositionRenderer.Render(v.Offset)})", n.Positions.ToString(), rhs)};",
        // Store a POINTER-CLASS member into the area's MANAGED SLOT (kb/Work PB231) — the receiving twin of the
        // slot read. The member's own 8 positions get the pointer IMAGE of the stored value (kb/Work PB1071, the
        // DOC-A.1-216 image, written by the runtime's one store beside the slot) and no other member's positions are
        // touched (§2023:13.18.44.4 GR1 — one storage area, and every other member's positions are its own).
        SlotWindow s =>
            $"{RuntimeApi.PtrSlotWrite(RenderPath(s.Cell, AccessDir.Receiving), $"(int)({PositionRenderer.Render(v.Offset)})", v.ViewItem.ElementType, rhs)};",
        // Store a DYNAMIC-LENGTH member's new content into the cell's dynamic slot (kb/Work PB1026) — the receiving
        // twin of the slot read. rhs already carries §2023:8.5.1.10.4's receiving rule (CobolDynString.Store).
        // The cell is reached RECEIVING: inside a dynamic-capacity table's element cell (kb/Work PB1042) the store
        // is a receiving reference to that occurrence, which grows the table to it (§2023:8.5.1.9.3).
        DynSlotWindow d => $"{RuntimeApi.CellDynWrite(RenderPath(d.Cell, AccessDir.Receiving), PositionRenderer.Render(d.Ordinal), rhs,
            national: v.ViewItem.ImageUnit > 1)};",
        // A VARIABLE-LENGTH GROUP of a cell-backed class receiving a character value (kb/Work PB1026): the value is
        // a contiguous image (§2023:8.5.1.11.2), decomposed by the ONE take step determination D-FRA states.
        VarGroupWindow g => $"{RuntimeApi.CellVarStoreContiguous(RenderPath(g.Cell, AccessDir.Receiving),
            $"(int)({PositionRenderer.Render(v.Offset)})", v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynMax, g.DynUnitCodes, g.DynTable, g.Odo, rhs)};",
        // Splice the new image back into the class's ONE backing, preserving its full width (§2023:13.18.44).
        _ => ByteWindowWrite(v, rhs),
    };

    // Unreachable: every concrete Place subtype has an explicit arm above (there is no Place.Read()/Write() to fall
    // back to since the structural-Place migration completed). A new subtype without an arm trips this at run time.
    private static System.InvalidOperationException Unhandled(Place p) =>
        new($"CodeGen.Roslyn.PlaceRenderer has no arm for Place subtype '{p.GetType().Name}'");

    /// <summary>The counter a sum counter place addresses, for the read and the write alike (kb/Work PB1271): its id,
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
                // A formal parameter's root renders through its *-ARG-OMITTED guard (kb/Work PB971), whichever kind of
                // root it is: a member, or a method local spelled from its identity (kb/Work PB4321, PB4380).
                RootSegment r => r.Guard is { } g ? GuardedRoot(g, RootStorage(r)) : RootStorage(r),
                MemberSegment m => path + "." + m.MemberClrName,
                // A carrier-resident formal's storage is the carrier's value (ISO §2023:14.2.3 GR8; kb/Work PB4320).
                CarrierValueSegment => path + "." + nameof(ManagedPointer<int>.Value),
                // A cell-backed area's members live in its cell's character-string backing (kb/Work PB1042, PB4320).
                CellBackingSegment => path + "." + nameof(StorageCell.Ref),
                // An OCCURS DEPENDING level carries §2023:13.18.38.4 GR7's reference-time bound check when the
                // compilation group can enable EC-BOUND-ODO (kb/Work PB1268).
                FixedTableSegment { Odo: { } o } f => RuntimeApi.TableAtOdo(path, PositionRenderer.Render(f.OneBasedIndex),
                    CountRead(o.Depending), o.MinOccurs, o.MaxOccurs),
                FixedTableSegment f => RuntimeApi.TableAt(path, PositionRenderer.Render(f.OneBasedIndex)),
                DynTableSegment d => $"{path}.{(dir == AccessDir.Sending ? "RefSending" : "RefReceiving")}({PositionRenderer.Render(d.OneBasedIndex)})",
                CellTableSegment c => RuntimeApi.CellDynTable(path, PositionRenderer.Render(c.Ordinal), c.Min, c.ElementWidth),   // kb/Work PB1042
                // Every segment kind has its arm: one without would drop its step from the access silently.
                _ => throw new System.InvalidOperationException($"PlaceRenderer.RenderPath has no arm for {seg.GetType().Name}"),
            };
        return path;
    }

    /// <summary>⛔ THE ONE RENDERING of a guarded root (kb/Work PB971): <paramref name="rootText"/> — the root's
    /// storage, <see cref="RootStorage"/> — wrapped in the runtime guard, which raises the kind's condition when the
    /// argument was omitted and yields the SAME storage (by <c>ref</c>, or the carrier passed through), so the wrapped
    /// text is still an lvalue for a store, a member access or a table accessor. A carrier-resident formal's root IS its
    /// carrier, so the step to the carrier's value (<see cref="CarrierValueSegment"/>) applies to what the guard hands
    /// back (kb/Work PB4320 — the guard used to find the carrier inside joined root text).
    /// <para>It lived on the model while the reference resolver also spelled root text (the subscript strings of the
    /// D10 string carrier); with every position typed (kb/Work PB2151) <see cref="RenderPath"/> is the only
    /// renderer of a root, so the guard's rendering is here with it.</para></summary>
    private static string GuardedRoot(OmittedFormalGuard g, string rootText)
    {
        string tail = $"{g.Presence}, {nameof(ActivatedElementKind)}.{g.Kind}, \"{g.FormalName}\")";
        return g.PassesCarrier
            ? $"{nameof(OmittedFormal)}.{nameof(OmittedFormal.Carrier)}({rootText}, {tail}"
            : $"{nameof(OmittedFormal)}.{nameof(OmittedFormal.Ref)}(ref {rootText}, {tail}";
    }

    /// <summary>The *-ARG-OMITTED guard on the root <paramref name="place"/>'s storage is reached through (kb/Work PB971), or
    /// null when the place is no part of a formal parameter that the compilation group can check. Asked of the finished
    /// place's own access paths, so a subitem, a subscripted element and a redefinition view of a formal answer as the
    /// formal does (§2023:14.9.4.4 GR12 raises at any reference "to" the parameter).</summary>
    /// <para>⛔ ONE ARM PER Place KIND, NO DISCARD (kb/Work PB6269; DESIGN-architecture-review §8.5 wave 2): a new kind is a
    /// compile error here, never a dropped guard.</para>
    internal static OmittedFormalGuard? RootGuard(Place place) => place switch
    {
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            or RefModPlace or OdoGroupPlace => RootGuard(((PlaceDecorator)place).Inner),
        MemberPlace m => RootGuardOf(m.Path),
        DynTablePlace t => RootGuardOf(t.Path),
        RedefViewPlace v => RootGuardOf(v.Backing),
        // A level-66 alias reaches the formal through its leaves, all items of one record (kb/Work PB5623), so the first guarded leaf answers.
        RenamesPlace n => n.Leaves.Select(RootGuard).FirstOrDefault(g => g is not null),
        // The special registers and the report counters are no part of a formal parameter.
        CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or DebugRegisterPlace or ExceptionObjectPlace => null,
    };

    private static OmittedFormalGuard? RootGuardOf(AccessPath path) => path.Segments is [RootSegment root, ..] ? root.Guard : null;

    /// <summary>⛔ A REFERENCE THAT HAPPENS WITHOUT AN ACCESS (kb/Work PB5623): the statement that raises <paramref name="guard"/>'s
    /// condition when its formal's argument was omitted, spelled with the same runtime raise as <see cref="GuardedRoot"/>. A
    /// CALL's RETURNING item is identified "at the beginning of the execution of the CALL statement" (§2023:14.9.4.4 GR3a),
    /// which is a reference to it, while the value is stored only when the activated program delivers it, inside an
    /// activation whose own checking scope the raise would no longer be in.</summary>
    internal static string OmittedReferenceRaise(OmittedFormalGuard guard) =>
        $"if ({guard.Presence}) {nameof(OmittedFormal)}.{nameof(OmittedFormal.Raise)}({nameof(ActivatedElementKind)}.{guard.Kind}, \"{guard.FormalName}\");";

    /// <summary>⛔ THE ONE SPELLING OF A ROOT MEMBER'S STORAGE, unguarded: the member's name (a containing program's member
    /// is the contained class's own by its bridge, ISO §2023:13.18.27.4 GR2; kb/Work PB4320). The path renderer's root and the
    /// statement-local hoist of a cell root (<c>PlaceIdentification.FreezeView</c>) both read it, so the two cannot reach
    /// different storage.</summary>
    internal static string RootStorage(RootFieldSegment root) => root.MemberClrName;

    /// <summary>The storage of any root, unguarded: a member's (<see cref="RootStorage(RootFieldSegment)"/>), or a method
    /// local's, spelled from its identity (<see cref="LocalNames.Of"/>; kb/Work PB4321, PB4380).</summary>
    private static string RootStorage(RootSegment root) => root switch
    {
        RootFieldSegment member => RootStorage(member),
        LocalRootSegment local => LocalNames.Of(local.Local),
        _ => throw new System.InvalidOperationException($"PlaceRenderer.RootStorage has no arm for {root.GetType().Name}"),
    };

    /// <summary>⛔ THE ONE SPELLING OF A <see cref="ContainerAnchor"/> (kb/Work PB1133, PB4320): <paramref name="member"/>
    /// reached through the chain of containing instances (<see cref="RuntimeApi.OuterChain"/>) or through a containing
    /// program's class. Every GLOBAL bridge (<c>ProgramEmitter</c>) is spelled here.</summary>
    internal static string Anchored(ContainerAnchor anchor, string member) => anchor switch
    {
        ContainerAnchor.Instance i => RuntimeApi.OuterChain(i.Depth) + member,
        ContainerAnchor.Static s => $"{s.ClassClrName}.{member}",
        _ => throw new System.InvalidOperationException($"unknown container anchor {anchor}"),
    };

    // A Tier-B view's 1-based window start = the 0-based typed offset + 1.
    private static string RvOffset(RedefViewPlace v) => $"(int)({PositionRenderer.Render(v.Offset)} + 1)";

    /// <summary>The BYTE window of a Tier-B view — its storage as one character per byte of the class's one backing,
    /// whatever the coding of its VALUE (§2023:13.18.44.4 GR1: the same storage area, seen as bytes). The identity-coded
    /// member's value IS this string; a national GROUP's value is not (its m positions ride 2m of these bytes,
    /// <see cref="NationalWindow"/>), but its STORAGE image — what a file record, a CALL boundary copy or a group
    /// MOVE deposits positionally — still is (kb/Work PB1653).</summary>
    private static string ByteWindowRead(RedefViewPlace v) =>
        RuntimeApi.StrWindow(RenderPath(v.Backing, AccessDir.Sending), RvOffset(v), v.Width.ToString());

    /// <summary>The receiving twin of <see cref="ByteWindowRead"/>: splice <paramref name="image"/> into the class's
    /// ONE backing at the view's window, preserving its full width (§2023:13.18.44).
    /// <para>⛔ THE BACKING RENDERS RECEIVING ON BOTH SIDES of every window store — this one and the bit and national
    /// arms of <see cref="Write"/> (kb/Work PB1933). A backing inside an OCCURS DYNAMIC element is reached through
    /// the element's accessor, and only <c>RefReceiving</c> creates an occurrence past the current capacity
    /// (§2023:8.5.1.9.3); a <c>RefSending</c> target would splice into the benign scratch a read of a missing occurrence
    /// returns, and the store would vanish. Every other path renders identically in both directions.</para></summary>
    private static string ByteWindowWrite(RedefViewPlace v, string image) =>
        $"{RenderPath(v.Backing, AccessDir.Receiving)} = " +
        $"{RuntimeApi.StrWindowInto(RenderPath(v.Backing, AccessDir.Receiving),RvOffset(v), v.Width.ToString(), image)};";

    /// <summary>The contiguous image of a cell-backed variable-length group view (kb/Work PB1026) — behind the SAME
    /// capability a declared group's composer is gated on (<see cref="DataItem.CurrentExtentImageCapable"/>): a table
    /// whose element holds a component of its own (kb/Work PB1042) has a run-time multiplicity of components that
    /// the element cell's fixed run does not carry, so it is the named loud, never a shortened image. A ONE-WAY
    /// <paramref name="transfer"/> consumer (kb/Work PB3358) asks <see cref="DataItem.CurrentExtentTransferImageCapable"/>
    /// instead: a class pointer/object leaf of the cell's fixed run is read as the positions it reserves there.</summary>
    private static string CellVarContiguous(RedefViewPlace v, VarGroupWindow g, string count, bool transfer = false) =>
        (transfer ? v.Item.CurrentExtentTransferImageCapable : v.Item.CurrentExtentImageCapable)
            ? RuntimeApi.CellVarContiguous(RenderPath(g.Cell, AccessDir.Sending), $"(int)({PositionRenderer.Render(v.Offset)})", v.Width,
                PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynTable, g.Odo, count, g.DynElem)
            : EmitText.LoudValue("string", TierCIsland.Reason(v.Item, "variable-length group image of"));

    // The reference-modification start/length are `long`-valued expressions but the runtime takes `int` positions —
    // narrowed at the call site. Start/Length are typed Positions (kb/Work PB2151), rendered by PositionRenderer.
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
        int width = n.Widths.Sum();   // each part's width — a partial part's is its slice, not the item's (kb/Work PB96)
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
    /// reference modification denotes; kb/Work PB1655 — an ALL literal used to be spliced ONCE and space-padded).
    /// The slice's length is a run-time value, so the repetition is the runtime's (<c>SpliceInto(repeat: true)</c>).
    /// Threads <c>AllowZeroLength</c> exactly like the <see cref="Write"/> RefModPlace arm (review V31: omitting it
    /// made a figurative MOVE into a zero-length slice spuriously raise fatal EC-BOUND-REF-MOD under
    /// <c>&gt;&gt;REF-MOD-ZERO-LENGTH ON</c> — §2023:8.4.3.3.4 GR5c allows the zero-length result, and §2023:14.9.25.4 GR1
    /// makes the zero-length MOVE receiver a no-op, never a raise).</summary>
    public static string WriteFill(RefModPlace p, string seed) =>
        Write(p.Inner, RuntimeApi.StrSpliceInto(SpliceBase(p.Inner), RmStart(p), RmLen(p), seed,
            allowZeroLength: p.AllowZeroLength, repeat: true));

    /// <summary>The BASE a reference-modified RECEIVER splices into — the inner place read in the RECEIVING
    /// direction (kb/Work PB202). A ref-mod receiver's group is a §2023:13.18.38.4 GR8 RECEIVING operand, so a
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
    /// slice: an occurs-depending wrapper is unwrapped and its inner takes the whole image (kb/Work PB80 — an FD
    /// record holding an ODO table is now an <see cref="OdoGroupPlace"/> over a class-tier window, and a
    /// <c>Read(record).FromImage(…)</c> spelled at the call site was CS1061 on the string).</summary>
    public static string WriteFullGroupImage(Place group, string image, string context) =>
        group is OdoGroupPlace o ? WriteFullGroupImage(o.Inner, image, context) : WriteGroupImage(group, image, context);

    /// <summary>⛔ THE FULL-IMAGE STORE OF A FILE RECORD AREA (kb/Work PB4838) - <see cref="WriteFullGroupImage"/> where the record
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

    /// <summary>The LEAF VECTOR of a strongly-typed group that has no character image — the activation-boundary carrier
    /// <c>ActivationCrossing.LeafCarried</c> selects (kb/Work PB1116): its record struct's generated <c>AsLeaves()</c>.
    /// <para>⛔ A GROUP THAT LIVES IN A STORAGE CELL HAS NO RECORD STRUCT (kb/Work PB2087): an area formal, or a group the
    /// activating element claimed onto a cell because it passes it BY REFERENCE (ISO §2023:14.2.3 GR8: "the activated runtime
    /// element operates as if the formal parameter occupies the same storage area as the argument"), is a Tier-B class
    /// whose members are windows over the cell's image and its managed slots. Its vector is composed member by member
    /// through <see cref="PlaceCursor"/> — the ONE walk from a resolved group place down to its subordinates, so a
    /// subscripted group keeps its subscripts — in the order and the carrier forms <c>RecordStructEmitter.EmitLeafMethods</c>
    /// boxes a record struct's physical fields, because §2023:14.8.2.2 makes the two sides of the crossing "of the same type"
    /// and the vector is the neutral carrier between their storage forms.</para></summary>
    public static string GroupLeaves(Place group) =>
        PlaceCursor.Over(group) is ViewCursor view ? CellLeaves(view, 0, slotsFromPositions: false) : $"{Read(group)}.AsLeaves()";

    /// <summary>The <see cref="GroupLeaves"/> vector of a group whose storage IMAGE was just written, with each pointer or message-tag leaf the value its
    /// positions now hold (kb/Work PB4957; the token decode of DOC-A.1-212 and DOC-A.1-216): a RECEIVE's area, whose tags it then resolves against the message's
    /// slots (<c>AsyncMessaging.Resolved</c>). A record struct's <c>FromImage</c> already decoded them, so its <c>AsLeaves()</c> is the vector; a storage cell keeps
    /// a slot leaf's value in its managed slot beside the bytes, which an image written through the group's byte window does not reach, so the leaf is decoded
    /// from its positions instead.</summary>
    public static string ImagedGroupLeaves(Place group) =>
        PlaceCursor.Over(group) is ViewCursor view ? CellLeaves(view, 0, slotsFromPositions: true) : $"{Read(group)}.AsLeaves()";

    /// <summary>The inverse of <see cref="GroupLeaves"/>: the place's record struct with every field made from
    /// <paramref name="leaves"/> by its generated <c>WithLeaves</c> (which recreates a dynamic-capacity table in the
    /// receiver's own description, kb/Work PB3139), stored through the ONE place writer — or, for a group in a storage
    /// cell, each member stored through its own window (the inverse walk of <see cref="CellLeaves"/>).</summary>
    public static string WriteGroupLeaves(Place group, string leaves) =>
        PlaceCursor.Over(group) is ViewCursor view
            ? $"{{ {CellLeavesStore(view, leaves, 0)} }}"
            : Write(group, $"{Read(group)}.WithLeaves({leaves})");

    /// <summary>The members of a leaf-carried group in the order its record struct declares them — every subordinate
    /// group and elementary item (a condition-name or a RENAMES entry occupies no storage), exactly the
    /// <c>PhysicalModel</c> field walk: no REDEFINES can collapse two of them into one field, because ISO §2023:13.18.44.3 SR14
    /// bars data-name-2 from being "an item subordinate to a strongly-typed group item" and only a strongly-typed group is
    /// leaf-carried (<c>ActivationCrossing.LeafCarried</c>).</summary>
    private static IEnumerable<DataItem> LeafFieldsOf(DataItem group) => group.Children.Where(c => c.IsGroup || c.IsElementary);

    /// <summary>The leaf vector of the cell-backed group at <paramref name="cur"/> (see <see cref="GroupLeaves"/>): a
    /// member is boxed in the carrier form its record-struct field has — a nested group as its own vector, a fixed table as
    /// an array of its occurrences (a table of groups as an array of their vectors), an elementary item as its field value
    /// (<see cref="LeafCarrierRead"/>). <paramref name="depth"/> keeps the occurrence variables of nested tables apart; <paramref name="slotsFromPositions"/>
    /// reads a token-carrying slot leaf from its positions (<see cref="ImagedGroupLeaves"/>).</summary>
    private static string CellLeaves(PlaceCursor cur, int depth, bool slotsFromPositions)
    {
        string Leaf(Place p) => slotsFromPositions && p is RedefViewPlace { Coding: SlotWindow } v && SlotWindow.CarriesTokenImage(v.ViewItem)
            ? RuntimeApi.SlotFromImage(v.ViewItem, ByteWindowRead(v))
            : LeafCarrierRead(p);
        var parts = new List<string>();
        foreach (var c in LeafFieldsOf(cur.Item))
        {
            var at = cur.Child(c) ?? throw new InvalidOperationException($"no cursor reaches '{c.CobolName}' (kb/Work PB2087)");
            if (c.IsDynamicTable)
            {
                // A dynamic-capacity table: its CURRENT occurrences (kb/Work PB3139), each in its element's form.
                string k = $"__lk{depth}";
                var element = at.DynamicElement(CSharpLocal.Position(k))
                    ?? throw new InvalidOperationException($"no element cursor reaches '{c.CobolName}' (kb/Work PB3139)");
                string elem = c.IsGroup ? $"(object?){CellLeaves(element, depth + 1, slotsFromPositions)}"
                    : $"(object?)({c.ElementType})({Leaf(element.ToPlace())})";
                parts.Add($"global::System.Linq.Enumerable.ToArray(global::System.Linq.Enumerable.Select(global::System.Linq.Enumerable.Range(1, (int){CellTable(at)}.Capacity), {k} => {elem}))");
            }
            else if (c.Occurs is int n)
            {
                string k = $"__lk{depth}";
                string elem = c.IsGroup ? $"(object?){CellLeaves(at.Indexed(CSharpLocal.Position(k)), depth + 1, slotsFromPositions)}"
                    : $"({c.ElementType})({Leaf(at.Indexed(CSharpLocal.Position(k)).ToPlace())})";
                parts.Add($"global::System.Linq.Enumerable.ToArray(global::System.Linq.Enumerable.Select(global::System.Linq.Enumerable.Range(1, {n}), {k} => {elem}))");
            }
            else parts.Add(c.IsGroup ? CellLeaves(at, depth + 1, slotsFromPositions) : $"(object?)({Leaf(at.ToPlace())})");
        }
        // The implicit filler after the members (§2023:8.5.1.6.3, kb/Work PB3598): one string of boolean positions per entry, the
        // record struct's `__bf` field in `RecordStructEmitter.EmitLeafMethods` — a table's pad as every gap back to back.
        foreach (var filler in BitLayout.WindowFillersOf(cur.Item))
        {
            if (filler.Gaps == 0) { parts.Add($"(object?)({Read(FillerGap(cur, filler, null).ToPlace())})"); continue; }
            string k = $"__lk{depth}";
            parts.Add($"(object?)string.Concat(global::System.Linq.Enumerable.Select(global::System.Linq.Enumerable.Range(1, {filler.Gaps}), {k} => {Read(FillerGap(cur, filler, CSharpLocal.Position(k)).ToPlace())}))");
        }
        return $"new object?[] {{ {string.Join(", ", parts)} }}";
    }

    /// <summary>The statements that store the leaf vector <paramref name="leaves"/> into the cell-backed group at
    /// <paramref name="cur"/> — the exact inverse of <see cref="CellLeaves"/>, member by member.</summary>
    private static string CellLeavesStore(PlaceCursor cur, string leaves, int depth)
    {
        string v = $"__lv{depth}", k = $"__lk{depth}";
        var stmts = new List<string> { $"var {v} = (object?[]){leaves}!;" };
        int i = 0;
        foreach (var c in LeafFieldsOf(cur.Item))
        {
            var at = cur.Child(c) ?? throw new InvalidOperationException($"no cursor reaches '{c.CobolName}' (kb/Work PB2087)");
            string slot = $"{v}[{i++}]";
            if (c.IsDynamicTable)
            {
                // §2023:14.6.9.2: the receiving table is recreated with the sender's occurrences (kb/Work PB3139), each element
                // cell the recreation seeds taking one occurrence's vector through the same walk.
                string e = $"__le{depth}", part = $"__lp{depth}";
                var element = ViewCursor.AtElementCell(c, new CSharpLocal(e));
                string store = c.IsGroup ? CellLeavesStore(element, part, depth + 1)
                    : LeafCarrierWrite(element.ToPlace(), $"({c.ElementType}){part}");
                stmts.Add($"{CellTable(at)}.Recreate((object?[]){slot}!, (object?)null, ({e}, {part}) => {{ if ({part} is not null) {{ {store} }} return {e}; }});");
            }
            else if (c.Occurs is int n)
                stmts.Add(c.IsGroup
                    ? $"for (int {k} = 1; {k} <= {n}; {k}++) {{ {CellLeavesStore(at.Indexed(CSharpLocal.Position(k)), $"((object?[]){slot}!)[{k} - 1]", depth + 1)} }}"
                    : $"for (int {k} = 1; {k} <= {n}; {k}++) {{ {LeafCarrierWrite(at.Indexed(CSharpLocal.Position(k)).ToPlace(), $"(({c.ElementType}[]){slot}!)[{k} - 1]")} }}");
            else
                stmts.Add(c.IsGroup
                    ? $"{{ {CellLeavesStore(at, slot, depth + 1)} }}"
                    : LeafCarrierWrite(at.ToPlace(), $"({c.ElementType}){slot}!"));
        }
        // The inverse of the filler entries CellLeaves appends: a table's pad takes its gaps from the entry in turn.
        foreach (var filler in BitLayout.WindowFillersOf(cur.Item))
        {
            string slot = $"{v}[{i++}]";
            if (filler.Gaps == 0) { stmts.Add(Write(FillerGap(cur, filler, null).ToPlace(), $"(string){slot}!")); continue; }
            int bits = filler.Item.Pic!.Length;
            stmts.Add($"for (int {k} = 1; {k} <= {filler.Gaps}; {k}++) {{ "
                + Write(FillerGap(cur, filler, CSharpLocal.Position(k)).ToPlace(), $"((string){slot}!).Substring(({k} - 1) * {bits}, {bits})") + " }");
        }
        return string.Join(" ", stmts);
    }

    /// <summary>The cursor at the implicit filler <paramref name="filler"/> of the cell-backed group at <paramref name="cur"/> — at
    /// gap <paramref name="gap"/> (1-based) of a table's pad, null for a run's tail (<see cref="WindowFiller"/>).</summary>
    private static PlaceCursor FillerGap(PlaceCursor cur, WindowFiller filler, Position? gap)
    {
        var at = gap is null ? cur : cur.Child(filler.Subject)?.Indexed(gap);
        return at?.Child(filler.Item) ?? throw new InvalidOperationException(
            $"no cursor reaches the implicit filler of '{cur.Item.CobolName}' (kb/Work PB3598)");
    }

    /// <summary>The <c>CobolDynTable</c> of the cell-backed dynamic-capacity table member at <paramref name="at"/> (its
    /// <see cref="PlaceCursor.StoragePath"/>; kb/Work PB3139).</summary>
    private static string CellTable(PlaceCursor at) =>
        RenderPath(at.StoragePath ?? throw new InvalidOperationException($"no table path reaches '{at.Item.CobolName}' (kb/Work PB3139)"),
            AccessDir.Sending);

    /// <summary>An elementary member's value in its RECORD-STRUCT carrier form. A window over the cell's bytes reads a
    /// native fixed-point or floating-point member as its storage image, so it is decoded to the native carrier through the
    /// ONE crossing decode (<see cref="NumericRenderer.CarrierOfImage"/>); every other member's window already reads its
    /// field's form (characters, a boolean string, a managed slot).</summary>
    private static string LeafCarrierRead(Place p) =>
        IsNativeImageWindow(p) ? NumericRenderer.CarrierOfImage(Read(p), p.Item) : Read(p);

    /// <summary>The inverse of <see cref="LeafCarrierRead"/>: store a record-struct carrier value into the member.</summary>
    private static string LeafCarrierWrite(Place p, string value) =>
        Write(p, IsNativeImageWindow(p) ? NumericRenderer.ImageOfCarrier(value, p.Item) : value);

    /// <summary>True for an identity-coded cell window over a member whose record-struct field is a native numeric
    /// carrier (the <c>PhysicalModel</c> numeric-leaf test: not string-stored, with an image byte form).</summary>
    private static bool IsNativeImageWindow(Place p) =>
        p is RedefViewPlace { Coding: null } && p.Item is { StoreAsImage: false, Pic.HasImageByteForm: true };

    /// <summary>⛔ THE ONE STORE OF A NUMERIC CARRIER VALUE INTO A RECEIVER (kb/Work PB3236): <paramref name="carrier"/> is the value
    /// on the receiver's NATIVE carrier (a fixed-point integer at its scale, a float or double), and the receiver's storage form
    /// decides what is written: a place that holds its storage image (<see cref="HoldsNumericImage"/>) takes the image the ONE
    /// encoder makes of that value (<see cref="NumericRenderer.ImageOfCarrier"/>, the float lane or the fixed-point lane by the
    /// item's description), every other place the carrier itself, or <paramref name="native"/> when the native carrier spells the
    /// value differently (a narrowing cast, <c>ArithmeticEmitter.Narrow</c>). No verb asks the storage question itself.</summary>
    public static string WriteCarrier(Place target, string carrier, string? native = null) =>
        Write(target, HoldsNumericImage(target) ? NumericRenderer.ImageOfCarrier(carrier, target.Item) : native ?? carrier);

    /// <summary>True when a numeric place's storage is its character or byte IMAGE rather than a native carrier: an image-stored
    /// leaf (<see cref="DataItem.StoreAsImage"/>), an identity-coded window over a class's backing (a Tier-B REDEFINES view, a
    /// cell window), or a numeric item viewed as its storage bytes (<see cref="NumericImagePlace"/>). The one answer the carrier
    /// store above, the in-place MOVE stores and the activation boundary's image channel (<c>CallEmitter.IsImageCarriedNumeric</c>)
    /// read (kb/Work PB3236).</summary>
    public static bool HoldsNumericImage(Place p) =>
        p is RedefViewPlace { Coding: null } or NumericImagePlace || p.Item.StoreAsImage;

    /// <summary>
    /// ⛔ THE ONE STORE OF A CHARACTER IMAGE INTO A GROUP RECEIVER (ISO §2023:14.9.25.4 GR4 — a group receiver is
    /// "filled without consideration for the individual elementary or group items", no conversion): the generated
    /// <c>FromImage</c> distributes the image into the leaves; an occurs-depending group with data-name-1 OUTSIDE
    /// takes only its CURRENT-count part (§2023:13.18.38.4 GR8a — the GR8a splice, positions past the count unmodified;
    /// data-name-1 INSIDE uses the maximum length, GR8b — the plain FromImage); a Tier-B REDEFINES view's image IS
    /// its character window; a group nested under an OCCURS DYNAMIC level distributes through the RECEIVING accessor
    /// (RefReceiving grows-and-seeds past the current capacity, §2023:8.5.1.9.3 — never RefSending, which drops an
    /// out-of-capacity write into scratch). A variable-length group or a group with a pointer/object-class leaf has no image
    /// (<see cref="DataItem.IsImageCapable"/>; kb/Work PB164 + R40) and stays the loud Tier-C island (DESIGN §4.2) —
    /// <paramref name="context"/> names the verb in that message.
    /// <para>V59 residue (DA5), written ONCE: this is a POSITIONAL character transfer INTO the group's storage — the
    /// same job a group MOVE does — so a COMP / PACKED group is admitted (its leaves decode their image slices) and
    /// "BYTES ARE NOT TEXT" does not apply (that rule governs RENDERING a COMP leaf's value as text, not writing
    /// characters positionally over its bytes). §2023:14.9.43.4 GR3a makes STRING's transfer the alphanumeric MOVE
    /// rules, §2023:14.9.22.3 SR1 names "an alphanumeric or national group item" a valid INSPECT identifier-1, ACCEPT
    /// and UNSTRING store by the same MOVE rules — so every verb that deposits an image into a group calls THIS
    /// (kb/Work PB70 removed five copies of the rule, each carrying this paragraph).</para>
    /// </summary>
    public static string WriteGroupImage(Place group, string image, string context) => group switch
    {
        // A NATIONAL GROUP view's STORAGE image is its 2m-byte window; its Write is the m-position VALUE store
        // (kb/Work PB1653 — WriteGroupValue is the value channel).
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => Received(v, ByteWindowWrite(v, image)),
        // A BIT GROUP view's STORAGE image is its m bits PACKED into ceil(m/8) characters (§2023:13.18.60.4 GR5 /
        // §2023:8.5.1.6.3 — the CobolBits.Pack law a record-struct bit group's FromImage reads); its Write is the
        // boolean-POSITION store, so the image is unpacked to its m positions first (kb/Work PB1904).
        RedefViewPlace { Coding: BitWindow b, ViewItem.IsGroup: true } v => Write(v, RuntimeApi.BitsUnpack(image, b.Bits.ToString())),
        RedefViewPlace => Write(group, image),
        // A level-66 THROUGH alias is an alphanumeric GROUP item (ISO §2023:13.18.45.4 GR2), so a §2023:14.9.25.4 GR4
        // group-image store can land on one; distributing it into the spanned leaves IS the WriteRenames store
        // the Write switch already owns, never a second FromImage (kb/Work PB430).
        RenamesPlace => Write(group, image),
        // The DEBUG-ITEM group (kb/Work PB4903) has no record struct: its image IS the register's, and the Write arm distributes it.
        DebugRegisterPlace => Write(group, image),
        _ when !group.ImageCapable => EmitText.LoudStmt(TierCIsland.Reason(group.Item, context)),   // the OPERAND's capability (kb/Work PB189)
        OdoGroupPlace odo when UsesCurrentExtent(odo, AccessDir.Receiving) => ReceiveInto(odo, image),   // GR8a
        OdoGroupPlace odo => WriteGroupImage(odo.Inner, image, context),   // GR8b — the maximum length, whatever the inner's storage shape
        _ => $"{GroupTarget(group)}.FromImage({image});",
    };

    /// <summary>⛔ THE ONE RECEIVER OF A GROUP-LEVEL STORE (kb/Work PB1411) — the struct a generated
    /// <c>FromImage</c> / <c>FromVarImage</c> / <c>FromContiguousImage</c> / <c>FromBits</c> / <c>FromNat</c> is
    /// called on. A group that is (or lies beneath) an element of a dynamic-capacity table is reached through the
    /// RECEIVING accessor: §2023:8.5.1.9.3 — "When a data item in a dynamic-capacity table is referenced as a receiving
    /// item and the value of the subscript exceeds the current capacity of the table, a new element is
    /// automatically created and the capacity of the table is increased to the value given by the subscript" — so
    /// <c>RefReceiving</c> grows-and-seeds, where <see cref="Read"/>'s <c>RefSending</c> hands back benign scratch
    /// and the store is silently discarded. Every group writer used to spell its target as <c>Read(group)</c> and
    /// only <see cref="WriteGroupImage"/> carried a dynamic-table arm (the two-arm dispatch shape): a
    /// variable-length group element (<see cref="WriteVarGroupImage"/>) and a bit / national group element
    /// (<see cref="ElementaryWrite"/>) never grew the table. <c>GroupStoreTargetDriftTests</c>
    /// holds every group writer to this one target.</summary>
    private static string GroupTarget(Place group) =>
        group is DynTablePlace dyn ? RenderPath(dyn.Path, AccessDir.Receiving) : Read(group);

    /// <summary>The character IMAGE of a group place, whatever its storage shape (kb/Work PB80): a record-struct
    /// group's generated <c>AsImage()</c>; a Tier-B / BASED class-tier window's <c>Read</c> (already the string
    /// window); an occurs-depending wrapper's inner image (the wrapper's own <see cref="SendingImage"/> is the GR8
    /// slice of this). THE ONE reader — a consumer that spells <c>.AsImage()</c> itself is wrong for the window shape.
    /// <para>⛔ Capability-guarded like its write twin <see cref="WriteGroupImage"/>, same arm order (kb/Work
    /// PB176 — the SEVENTH two-arm-dispatch instance: the write side staged the Tier-C loud while this read
    /// side emitted <c>.AsImage()</c> unconditionally, so a group with BOTH an OCCURS DEPENDING table and a
    /// dynamic member — legal source whose struct never receives AsImage — failed BACKEND compilation with
    /// CS1061 instead of the documented runtime loud).</para>
    /// <para><paramref name="context"/> names the operation in the Tier-C message, mirroring
    /// <see cref="WriteGroupImage"/>'s parameter of the same name — so a consumer can route through THE ONE
    /// reader and still keep its own site-specific reason (kb/Work PB178: the alternative, a consumer
    /// spelling <c>.AsImage()</c> itself to preserve its message, is exactly the copy this law forbids).</para></summary>
    /// <param name="transfer">True for a ONE-WAY TRANSFER consumer (DISPLAY, a MOVE's sending group - kb/Work
    /// PB244): the guard then asks <see cref="Place.TransferImageCapable"/>, which also admits a group with a class
    /// pointer/object leaf (its pointer image or reserved placeholder). Comparison and every read-back leave it false.</param>
    public static string GroupImage(Place group, string context = "whole-group image of", bool transfer = false) => group switch
    {
        RedefViewPlace { Coding: NationalWindow, ViewItem.IsGroup: true } v => ByteWindowRead(v),   // the storage image — see ByteWindowRead (kb/Work PB1653)
        // A BIT GROUP view's Read is its boolean-POSITION string (the VALUE channel, §2023:13.18.29.4 GR1b); its storage
        // image is those m positions PACKED into ceil(m/8) characters, exactly a record-struct bit group's AsImage
        // (§2023:13.18.60.4 GR5 / §2023:8.5.1.6.3, CobolBits.Pack — kb/Work PB1904).
        RedefViewPlace { Coding: BitWindow b, ViewItem.IsGroup: true } v => RuntimeApi.BitsPack(Read(v), b.Bits.ToString()),
        RedefViewPlace => Read(group),
        // The READ twin of WriteGroupImage's RenamesPlace arm (kb/Work PB907): a level-66 THROUGH alias is an
        // alphanumeric GROUP item (ISO §2023:13.18.45.4 GR2) whose image IS the composed span string Read renders —
        // it has no record struct, so `.AsImage()` on it would not compile.
        RenamesPlace => Read(group),
        // The DEBUG-ITEM group (kb/Work PB4903) has no record struct either: its read IS the concatenated register image.
        DebugRegisterPlace => Read(group),
        // ⛔ UNWRAP BEFORE THE GUARD (the PB176 skeptic round): an OdoGroupPlace may wrap a Tier-B
        // RedefViewPlace whose valid image IS the string window — a wrapper-first guard turned that
        // working read into a loud throw (CallStringRead hands the WRAPPER in, unlike the other callers).
        // The MemberPlace inner still meets the guard below with the exact predicate, so the CS1061 fix
        // holds: guard fires ⟺ the struct has no AsImage.
        OdoGroupPlace o => GroupImage(o.Inner, context, transfer),
        _ when !(transfer ? group.TransferImageCapable : group.ImageCapable) =>   // the OPERAND's capability (kb/Work PB189; PB244)
            EmitText.LoudValue("string", TierCIsland.Reason(group.Item, context)),
        _ => $"{Read(group)}.AsImage()",
    };

    /// <summary>⛔ THE ONE READER OF A VARIABLE-LENGTH GROUP'S ACTIVATION-BOUNDARY CARRIER (ISO §2023:8.5.1.12;
    /// kb/Work PB204) — the <see cref="GroupImage"/> twin for a group that has no fixed record window. Same arm
    /// order and the same capability law: unwrap first, then the guard, so the guard fires exactly when the
    /// struct has no <c>AsVarImage</c> (<see cref="DataItem.CurrentExtentImageCapable"/> is what
    /// <c>RecordStructEmitter</c> emits it for), and the Tier-C loud is the ONE reason source.
    /// <para>This is the carrier of a variable-length group OPERAND of a statement (MOVE sender, comparison): an
    /// OCCURS DEPENDING table it holds contributes its CURRENT count (§2023:13.18.38.4 GR8). An ACTIVATION BOUNDARY
    /// uses <see cref="VarGroupBoundaryImage"/>. See <see cref="OdoCountArgument"/>.</para></summary>
    public static string VarGroupImage(Place group, string context = "variable-length group image of") =>
        VarGroupImageAt(group, context, maximum: false);

    /// <summary>The carrier of a variable-length group at an ACTIVATION BOUNDARY (CALL / INVOKE argument, LINKAGE
    /// formal copy-out, RETURNING item): an OCCURS DEPENDING table it holds crosses at its MAXIMUM — §2023:14.8.2.2,
    /// "the maximum length is used" — as the fixed-length group does through <c>AsImage</c>.
    /// <para>⛔ <paramref name="byReference"/> asks for the carrier a BY REFERENCE crossing reads and stores back over — the
    /// argument's STORAGE, which a formal "occupies" (§2023:14.2.3 GR8) — so it states the element each of its dynamic-capacity
    /// tables creates (<c>CobolVarGroup.Created</c>, kb/Work PB2690): a formal's fixed table past the capacity sees and
    /// creates those occurrences. Every other crossing (a BY CONTENT copy, a copy-out, a RETURNING item) takes a value.</para></summary>
    public static string VarGroupBoundaryImage(Place group, string context = "activation-boundary image of", bool byReference = false) =>
        VarGroupImageAt(group, context, maximum: true, byReference);

    private static string VarGroupImageAt(Place group, string context, bool maximum, bool byReference = false) =>
        ComposeVarGroup(group, maximum ? VarGroupUse.Boundary : VarGroupUse.Operand) switch
        {
            // The cell's window holds the OCCURS DEPENDING table at its MAXIMUM, as the trailing storage of the run
            // (SR22); the operand's count cuts the carrier's fixed run to the current extent (kb/Work PB244).
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } =>
                RuntimeApi.CellVarCarrier(RenderPath(g.Cell, AccessDir.Sending),
                    $"(int)({PositionRenderer.Render(v.Offset)})", v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynTable, g.Odo, count, g.DynElem, byReference),   // kb/Work PB1026, PB1042, PB2496, PB2690
            VarGroupComposition.Loud { Item: var item } => EmitText.LoudValue(RuntimeApi.VarGroupType, TierCIsland.Reason(item, context)),
            // A STATEMENT's read asks a LINKAGE dynamic-length member to agree with its clause (§2023:14.6.13.2 GR5,
            // kb/Work PB1937); the boundary's own copy-out references nothing, so it passes no flag.
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } =>
                $"{Read(inner)}.AsVarImage({string.Join(", ", new[] { odo, maximum ? "" : "true", byReference ? "__byReference: true" : "" }.Where(a => a.Length > 0))})",
        };

    /// <summary>⛔ THE ONE SOURCE OF A VARIABLE-LENGTH GROUP'S OCCURS DEPENDING COUNT ARGUMENT (kb/Work PB244): the
    /// generated <c>CurrentImage</c> / <c>AsVarImage</c> / <c>CurrentExtents</c> of a group that holds the table take
    /// the occurrence count as <c>__odo</c>, because the composing method is a struct instance method while
    /// data-name-1 lives on the OPERAND's access path (<see cref="OdoGroupPlace.Depending"/>). The CURRENT count is
    /// the clamped value (<c>TableOdoExtent</c> over a unit element — EC-BOUND-ODO outside integer-1..integer-2,
    /// §2023:13.18.38.4 GR7); the MAXIMUM is what an activation boundary carries.</summary>
    private static string OdoCountArgument(OdoGroupPlace o, bool maximum) =>
        maximum ? o.MaxOccurs.ToString() : RuntimeApi.TableOdoExtent(CountRead(o.Depending), o.MinOccurs, o.MaxOccurs, 0, 1);

    /// <summary>The operand's storage place with the occurs-depending wrapper peeled, and the argument its
    /// current-extent methods take: empty when the group holds no such table, the count when the wrapper names
    /// data-name-1, and null when the group holds the table but nothing names its count (a shape the resolver did
    /// not wrap — loud, never a guessed extent).</summary>
    private static (Place Inner, string? Arg) PeelOdo(Place group, bool maximum) =>
        group is OdoGroupPlace o ? (o.Inner, OdoCountArgument(o, maximum))
        : OdoModel.TableUnder(group.Item) is { } table
            // A place the resolver did not wrap (a LINKAGE formal's own root, a method's root group): the MAXIMUM
            // is a fact of the declaration, so a boundary needs no data-name-1; a current count has no source.
            ? (group, maximum ? RecordLayout.Occurrences(table).ToString() : null)
            : (group, "");

    /// <summary>What a variable-length group operand is composed for: the statement operand's carrier at its current
    /// extent, the activation boundary's carrier at its maximum, the record image (and its extent table) that is read back,
    /// the one-way transfer image, and the record store that decomposes a record read back.</summary>
    private enum VarGroupUse { Operand, Boundary, Image, TransferImage, Store }

    /// <summary>How a variable-length group operand is composed: from its CELL's window (with the OCCURS DEPENDING count
    /// argument of the cell's helpers), by its record struct's generated method (with the count argument that method
    /// takes, <see cref="PeelOdo"/>), or not at all (the Tier-C loud naming the item).</summary>
    private closed record VarGroupComposition
    {
        public sealed record Cell(RedefViewPlace View, VarGroupWindow Window, string Count) : VarGroupComposition;
        public sealed record Struct(Place Inner, string Odo) : VarGroupComposition;
        public sealed record Loud(DataItem Item) : VarGroupComposition;
    }

    /// <summary>⛔ THE ONE DECISION OF WHICH STORAGE SHAPE COMPOSES A VARIABLE-LENGTH GROUP OPERAND (kb/Work PB6272):
    /// peel the occurs-depending wrapper, then a cell-backed window composes when its count is known (empty when the
    /// group holds no OCCURS DEPENDING table) and the current-extent composer admits it (kb/Work PB244: the window cuts
    /// its fixed run, so the table has to be its trailing storage), else the loud when the count has no source, the
    /// window did not compose or the struct lacks the method, else the struct's method. The image, its extent table, the
    /// carriers and the record store read it, so a record is never sent with a table computed from another shape than
    /// its image. A store takes its count from the record it decomposes (kb/Work PB2497), so it needs none from the
    /// operand.</summary>
    private static VarGroupComposition ComposeVarGroup(Place group, VarGroupUse use)
    {
        var (inner, odo) = PeelOdo(group, maximum: use == VarGroupUse.Boundary);
        bool countKnown = use == VarGroupUse.Store || odo is not null;
        bool holdsNoTable = use != VarGroupUse.Store && odo is "";
        return inner.Undecorated switch
        {
            RedefViewPlace { Coding: VarGroupWindow g } v when holdsNoTable || (countKnown && Composes(v.Item, use, window: true)) =>
                new VarGroupComposition.Cell(v, g, CellOdoCount(odo)),
            _ when !countKnown || inner.Undecorated is RedefViewPlace { Coding: VarGroupWindow } || !Composes(inner.Item, use, window: false) =>
                new VarGroupComposition.Loud(inner.Item),
            _ => new VarGroupComposition.Struct(inner, odo ?? ""),
        };
    }

    /// <summary>The capability a use asks of the group: the one-way transfer admits a class pointer/object leaf
    /// (<see cref="DataItem.CurrentExtentTransferImageCapable"/>, kb/Work PB3358); a record read back through the struct may
    /// also hold a message-tag leaf its <c>FromContiguousImage</c> decodes, which a cell's slots never hold; every other use
    /// asks <see cref="DataItem.CurrentExtentImageCapable"/>.</summary>
    private static bool Composes(DataItem item, VarGroupUse use, bool window) =>
        use == VarGroupUse.TransferImage ? item.CurrentExtentTransferImageCapable
        : use == VarGroupUse.Store ? item.CurrentExtentImageCapable || (!window && item.CurrentExtentMessageImageCapable)
        : item.CurrentExtentImageCapable;

    /// <summary>The OCCURS DEPENDING count argument of the cell's group helpers: the operand's count, or zero for a
    /// group without the table (the helpers ignore it then — <c>OdoTail.Present</c> is false).</summary>
    private static string CellOdoCount(string? odo) => odo is null or "" ? "0" : odo;

    /// <summary>The WRITE half of <see cref="VarGroupImage"/> — the §2023:14.2.3 GR8 copy-back at an activation
    /// boundary, distributing the carrier's fixed run and its variable-length components back into the group's
    /// own members.</summary>
    /// <param name="formalStorage">True for the COPY-IN of a LINKAGE formal (§2023:14.2.3 GR8: the formal "occupies the
    /// same storage area as the argument"): a dynamic-length member keeps the argument's WHOLE content even when
    /// its own LIMIT is smaller, and a read through the formal's description then agrees with that LIMIT
    /// (§2023:14.6.13.2 GR5; kb/Work PB1937). Every other store — the copy-back into the caller's own item, a MOVE
    /// receiver — is a store through the receiving description and truncates (§2023:8.5.1.10.4).</param>
    /// <param name="receivingOperand">True for a STATEMENT's receiving operand (the MOVE, §2023:14.9.25.4 GR9): an OCCURS
    /// DEPENDING table it holds is then used only to its CURRENT count when the DEPENDING item lies outside the group
    /// (§2023:13.18.38.4 GR8 a - <see cref="UsesCurrentExtent"/>, the law <see cref="WriteGroupImage"/> already applies to a
    /// fixed-length receiver), and its remaining occurrences keep their content (kb/Work PB244). Every other writer -
    /// the activation boundary's copy-in and copy-out ("the maximum length is used", §2023:14.8.2.2), a record read back -
    /// stores the whole table.</param>
    public static string WriteVarGroupImage(Place group, string value, string context, bool formalStorage = false,
                                            bool receivingOperand = false) =>
        WriteVarGroupImageAt(group, value, context, formalStorage,
            receivingOperand && group is OdoGroupPlace o && UsesCurrentExtent(o, AccessDir.Receiving)
                ? OdoCountArgument(o, maximum: false)
                : null);

    private static string WriteVarGroupImageAt(Place group, string value, string context, bool formalStorage, string? odoCount) => group switch
    {
        OdoGroupPlace o => WriteVarGroupImageAt(o.Inner, value, context, formalStorage, odoCount),
        // A formal's copy-in keeps each dynamic-length member's whole content here too (kb/Work PB1937, PB2094: a
        // variable-length group formal's fresh area is a cell): no member LIMIT applies to that store.
        RedefViewPlace { Coding: VarGroupWindow g } v => $"{RuntimeApi.CellVarStoreCarrier(RenderPath(g.Cell, AccessDir.Receiving),
            $"(int)({PositionRenderer.Render(v.Offset)})", v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt,
            g.DynMax, g.DynStructure, g.DynTable, g.Odo,
            odoCount ?? g.Odo.Max.ToString(), value, g.DynElem, formalStorage)};",   // kb/Work PB1026, PB1042, PB244, PB2496
        _ when !group.Item.CurrentExtentImageCapable => EmitText.LoudStmt(TierCIsland.Reason(group.Item, context)),
        _ => $"{GroupTarget(group)}.FromVarImage({value}{(odoCount is null ? (formalStorage ? ", true" : "") : $", {(formalStorage ? "true" : "false")}, {odoCount}")});",
    };

    /// <summary>⛔ A VARIABLE-LENGTH GROUP'S CONTIGUOUS IMAGE at its current extent — ISO §2023:8.5.1.11.2: "a
    /// variable-length data item behaves in all respects as though it were in fact contiguous with its neighbors
    /// whenever a procedural operation is applied to a group containing it". The generated <c>CurrentImage()</c>
    /// (the A.1 item 57 composer DISPLAY already uses), behind the same capability guard and unwrap as
    /// <see cref="VarGroupImage"/>. It is what a WRITE / REWRITE / RELEASE of a variable-length RECORD sends
    /// (determination D-FRA; kb/Work PB981).</summary>
    /// <remarks>A record (WRITE / REWRITE / RELEASE) asks <see cref="DataItem.CurrentExtentImageCapable"/>, the carrier's
    /// capability, because it is read back (since kb/Work PB2497 one holding an OCCURS DEPENDING table of variable-length
    /// elements too, <see cref="WriteVarGroupContiguous"/>); a statement's operand that only sends (DISPLAY, FUNCTION
    /// LENGTH) passes <paramref name="transfer"/>.</remarks>
    /// <param name="transfer">True for a ONE-WAY transfer consumer (DISPLAY, FUNCTION LENGTH - kb/Work PB3358): the guard
    /// then asks <see cref="DataItem.CurrentExtentTransferImageCapable"/>, which also admits a group with a class
    /// pointer/object leaf (its pointer image or reserved placeholder), the twin of <see cref="GroupImage"/>'s flag. A
    /// record sent to a file and read back keeps it false.</param>
    public static string VarGroupCurrentImage(Place group, string context, bool transfer = false) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            // the cell composition (kb/Work PB1026), cut to the OCCURS DEPENDING count when it holds the table (kb/Work PB244)
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => CellVarContiguous(v, g, count, transfer),
            VarGroupComposition.Loud { Item: var item } => EmitText.LoudValue("string", TierCIsland.Reason(item, context)),
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } => $"{Read(inner)}.CurrentImage({odo})",
        };

    /// <summary>⛔ THE ONE-WAY CHARACTER IMAGE OF A VARIABLE-LENGTH GROUP OPERAND, or null when <paramref name="p"/> is not
    /// one (kb/Work PB3424): the current-extent image DISPLAY shows (CONFORMANCE.md A.1 item 57), gated by
    /// <see cref="DataItem.CurrentExtentTransferImageCapable"/> (kb/Work PB3358) - the capability of every consumer that
    /// takes a group's characters and never reads them back, so a class pointer/object leaf is its placeholder. The
    /// consumers: DISPLAY and an intrinsic function's string argument (<c>OperandText.AsTransferString</c>) and the digit
    /// decode of a group in a numeric position (<c>NumericRenderer.FieldNumCore</c>). The last two are reached only
    /// through <c>--permissive</c> (ISO 15.3 admits a variable-length group as a function argument only where the function
    /// says so; 8.8.1.1 bars a group arithmetic operand), which therefore cannot disagree with DISPLAY about the group's
    /// characters. A class-tier REDEFINES view is excluded (its Read() is a string window, so <c>.CurrentImage()</c> on it
    /// is CS1061 - the PB176 skeptic round) except the cell-backed <see cref="VarGroupWindow"/>, whose view composes the
    /// same image from its cell (kb/Work PB1026).</summary>
    public static string? VarGroupOperandImage(Place p, string context) =>
        p is { Item.IsGroup: true, ImageCapable: false, Item.CurrentExtentTransferImageCapable: true }
            && (p is not RedefViewPlace || p is RedefViewPlace { Coding: VarGroupWindow })
            ? VarGroupCurrentImage(p, context, transfer: true)
            : null;

    /// <summary>⛔ THE ONE §2023:8.5.1.12 CARRIER OF A GROUP OPERAND THAT MEETS A VARIABLE-LENGTH GROUP, IN ITS OWN SHAPE —
    /// for every statement that takes a compatible pair component by component: the §2023:14.9.25.4 GR9 MOVE's sending
    /// operand and both operands of the §2023:8.8.4.2.17 comparison (kb/Work PB1467 moved it here from the MOVE emitter so
    /// the two cannot decompose a group differently). A variable-length group is its own composer; a FIXED-length group
    /// is its record image with no components. <c>Shape</c> is the operand's own §2023:8.5.1.12 atoms
    /// (<c>VariableLengthCompatibility.GroupAtoms</c>, a USAGE BIT member laid by §2023:8.5.1.6.3's runs — kb/Work PB2691): the pair's
    /// correspondence is decided over the TWO shapes (<c>CobolVarGroup.Reshape</c> for a MOVE, <c>CobolVarGroup.Compare</c>
    /// for a relation), the same walk that decided the pair compatible, so a fixed table opposite a dynamic-capacity
    /// table (§2023:8.5.1.12.3 sentence 3) and a table of variable-length elements (§2023:14.6.9.2, kb/Work PB2496) are paired
    /// where the walk pairs them. Null when this implementation cannot compose the operand (the caller emits its named
    /// loud): a variable-length group whose current extent does not compose, a fixed-length group with no character
    /// image, or a group with no atoms (a dynamic-capacity table packed into a §2023:8.5.1.6.3 bit run, which §2023:8.5.1.12.1
    /// makes compatible with no group, so the binder has already refused the statement).
    /// <paramref name="variableContext"/> / <paramref name="fixedContext"/> name the operand in a run-time reason, as
    /// <see cref="GroupImage"/>'s <c>context</c> does.</summary>
    public static (string Carrier, GroupAtom[] Shape)? VarGroupOperand(Place g, string variableContext, string fixedContext)
    {
        if (VariableLengthCompatibility.GroupAtoms(g.Item) is not { } shape) return null;
        if (VariableLengthCompatibility.IsVariableLength(g.Item))
            return g.Item.CurrentExtentImageCapable ? (VarGroupImage(g, variableContext), shape) : null;
        return g.ImageCapable ? (RuntimeApi.VarGroupOfImage(SendingGroupImage(g, fixedContext)), shape) : null;
    }

    /// <summary>A §2023:8.5.1.12 carrier of shape <paramref name="from"/> seen in shape <paramref name="to"/>: the carrier
    /// itself when the shapes are the same, else <c>CobolVarGroup.Reshape</c> (kb/Work PB480, PB2496, PB2691).</summary>
    public static string VarGroupInShape(string carrier, GroupAtom[] from, GroupAtom[] to, GroupAtomTable atoms) =>
        GroupCompatibility.SameShape(from, to) ? carrier : RuntimeApi.VarGroupReshape(carrier, atoms.Ref(from), atoms.Ref(to));

    /// <summary>The EXTENT TABLE that travels beside <see cref="VarGroupCurrentImage"/> (determination D-FRA (v);
    /// kb/Work PB1053): where each variable-length component of the group ends in that image — the generated
    /// <c>CurrentExtents()</c>, or the cell's composition of the same table. Arm for arm the twin of
    /// <see cref="VarGroupCurrentImage"/>, so a record is never sent with a table computed from another shape than
    /// its image; a group whose image is the loud Tier-C island sends none (the statement is already loud). ⛔ Both read
    /// <see cref="ComposeVarGroup"/> with the SAME use (kb/Work PB6272: this twin's window arm used to drop
    /// <paramref name="transfer"/>, so a transfer-capable cell group composed its image from the cell and sent a null
    /// table).</summary>
    public static string VarGroupCurrentExtents(Place group, bool transfer = false) =>
        ComposeVarGroup(group, transfer ? VarGroupUse.TransferImage : VarGroupUse.Image) switch
        {
            VarGroupComposition.Cell { View: var v, Window: var g, Count: var count } => RuntimeApi.CellVarContiguousExtents(
                RenderPath(g.Cell, AccessDir.Sending), v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt, g.DynMax, g.DynStructure, g.DynTable,
                g.Odo, count),
            VarGroupComposition.Loud => "null",
            VarGroupComposition.Struct { Inner: var inner, Odo: var odo } => $"{Read(inner)}.CurrentExtents({odo})",
        };

    /// <summary>The inverse of <see cref="VarGroupCurrentImage"/> — a record read into a variable-length
    /// record, decomposed by the generated <c>FromContiguousImage</c> (the ONE decomposition,
    /// <c>CobolContiguousLayout.Decompose</c>; determination D-FRA, kb/Work PB981) by the record's own
    /// <paramref name="extents"/> when they describe it (D-FRA (v), kb/Work PB1053) and by the take step
    /// otherwise. <paramref name="fixedForm"/> marks a record of a file of FIXED-LENGTH records (D-FRA (vi),
    /// <c>CobolContiguousLayout.ToFixedForm</c>): each member takes its maximum width and drops the space padding.
    /// <para>⛔ AN OCCURS DEPENDING TABLE OF VARIABLE-LENGTH ELEMENTS (kb/Work PB2497; determination D-FRA (viii)): the
    /// record's length cannot say how many occurrences it holds, so the decomposition needs a count. The record states
    /// it when its extent table travelled with it (the number of components the table describes) and for the fixed form
    /// (the maximum: every occurrence sits at its fixed-form position). Otherwise data-name-1 is the count source: the
    /// record is first decomposed at the table's MAXIMUM — the receiving record area's maximum length, §2023:13.18.38.4 GR8
    /// b) — which places a data-name-1 the record holds itself when no variable-length member precedes it (§2023:13.18.38.3
    /// SR20 puts it before the table), and then decomposed again at data-name-1's value, clamped to the table's bounds;
    /// a data-name-1 outside the record keeps its value from the start of the statement (GR8 a). When data-name-1 does
    /// not read back the count it was decomposed at (a variable-length member before it was cut short by the maximum's
    /// fixed run), the smallest count it does read back is taken. The generated <c>FromContiguousImage</c> (and the
    /// cell's <c>StoreContiguousAt</c>) says which case it met.</para></summary>
    public static string WriteVarGroupContiguous(Place group, string record, string extents, string context,
                                                 bool fixedForm = false)
    {
        // data-name-1's value, clamped, for a group whose OCCURS DEPENDING table has variable-length elements
        string? count = group is OdoGroupPlace o && DataItem.HasOdoTableOfVariableLengthElements(o.Inner.Item)
            ? OdoCountArgument(o, maximum: false) : null;
        var composition = ComposeVarGroup(group, VarGroupUse.Store);
        string? Store(string ext, string? n) => composition switch
        {
            // the cell decomposition (kb/Work PB1026) — the same rule, over the cell's dynamic slots
            // (a window holding an OCCURS DEPENDING table takes it at the count the record holds — kb/Work PB244, PB2497)
            VarGroupComposition.Cell { View: var v, Window: var g } =>
                RuntimeApi.CellVarStoreContiguous(RenderPath(g.Cell, AccessDir.Receiving),
                    $"(int)({PositionRenderer.Render(v.Offset)})", v.Width, PositionRenderer.Render(g.DynBase), g.DynFixedAt,
                    g.DynMax, g.DynStructure, g.DynTable, g.Odo, record, ext, fixedForm, n),
            VarGroupComposition.Loud => null,
            VarGroupComposition.Struct { Inner: var inner } =>
                $"{GroupTarget(inner)}.FromContiguousImage({record}, {ext}{(fixedForm ? ", true" : "")}{(n is null ? "" : $", __odo: {n}")})",
        };
        if (Store(extents, null) is not { } store)
            return EmitText.LoudStmt(TierCIsland.Reason(((VarGroupComposition.Loud)composition).Item, context));
        if (count is null) return $"{store};";
        // The count data-name-1 gives after the first decomposition is right when nothing variable-length precedes it.
        // When something does, the first decomposition (at the maximum, whose fixed run is longest) leaves that member
        // too little of the record and misplaces data-name-1, so a count that data-name-1 does not read back after its
        // own decomposition is searched for: the SMALLEST count that does (the take step's rule of giving the excess to
        // the earlier member, D-FRA (ii)), else the first count again (train 1045 review; D-FRA (viii)).
        // "Reads back" compares data-name-1's own value, never the clamped count: a misplaced data-name-1 past the
        // maximum clamps to the maximum and would read back there.
        var odo = (OdoGroupPlace)group;
        string read = CountRead(odo.Depending);
        return $"if (!{store}) {{ int __odoAt = {count}; {Store("null", "__odoAt")}; "
             + $"if ({read} != __odoAt) {{ int __odoFirst = __odoAt; "
             + $"for (__odoAt = {odo.MinOccurs}; __odoAt <= {odo.MaxOccurs}; __odoAt++) {{ {Store("null", "__odoAt")}; if ({read} == __odoAt) break; }} "
             + $"if (__odoAt > {odo.MaxOccurs}) {Store("null", "__odoFirst")}; }} }}";
    }

    /// <summary>⛔ THE ONE READER OF A GROUP OPERAND'S IMAGE IN A <b>SENDING</b> CONTEXT — <see cref="GroupImage"/>,
    /// except that an occurs-depending group sends only its ISO §2023:13.18.38.4 GR8 CURRENT-count part. Both GR8 arms
    /// agree on the sending direction: GR8a (data-name-1 outside the group) and GR8b (data-name-1 inside, "and the
    /// group data item is referenced as a sending operand") each say "only that part of the table area that is
    /// specified by the value of the data item referenced by data-name-1 at the start of the operation will be
    /// used"; only a RECEIVING operand takes the maximum length, which is <see cref="WriteGroupImage"/>'s
    /// <c>DependingInside</c> split.
    /// <para>Three consumers used to spell this dispatch themselves — <c>OperandText.FieldAsString</c>,
    /// <c>OperandText.AsStorageImage</c> and <c>NumericRenderer.FieldNumCore</c> — and the third had the ODO arm
    /// MISSING, so <c>Read(OdoGroupPlace o) =&gt; Read(o.Inner)</c> handed a Tier-B / BASED string window straight
    /// into <c>.AsImage()</c> (CS1061), and it returned the MAXIMUM image where GR8 wants the current extent
    /// (kb/Work PB178). One rule, one place.</para></summary>
    public static string SendingGroupImage(Place group, string context = "whole-group image of", bool transfer = false) =>
        GroupImageAs(group, AccessDir.Sending, context, transfer);

    /// <summary>⛔ THE §2023:13.18.38.4 GR8 DIRECTION LAW, written once (kb/Work PB202): an occurs-depending group
    /// operand uses only its CURRENT-count part when it is SENDING (GR8a and GR8b agree) or when data-name-1 lies
    /// OUTSIDE it (GR8a, either direction); only a depending-INSIDE group as a RECEIVING operand takes the maximum
    /// length (GR8b's second sentence). Every channel reader below — image, bit, national — asks THIS, so the two
    /// directions cannot drift apart per channel again.</summary>
    internal static bool UsesCurrentExtent(OdoGroupPlace o, AccessDir dir) =>
        dir == AccessDir.Sending || !o.DependingInside;

    /// <summary>A group operand's character image as seen in direction <paramref name="dir"/> — the GR8
    /// current-extent slice when <see cref="UsesCurrentExtent"/>, otherwise the full (maximum) image.</summary>
    private static string GroupImageAs(Place group, AccessDir dir, string context, bool transfer = false) =>
        group is OdoGroupPlace o && UsesCurrentExtent(o, dir) ? SendingImage(o, context, transfer) : GroupImage(group, context, transfer);

    /// <summary>⛔ <b>THE ONE READER OF A GROUP OPERAND'S SENDING VALUE</b> — the dispatch over ISO §2023:13.18.29.4's
    /// three kinds of group, written once. A BIT group is "treated as though it were an elementary data item of
    /// usage bit … described with PICTURE 1(m)" (GR1b), so its value is its boolean positions
    /// (<see cref="ElementaryAs"/>); a NATIONAL group is the same with PICTURE N(m) (GR2b), so its value is its
    /// national positions (the same reader); an ALPHANUMERIC group (GR3) sends its storage image
    /// (<see cref="SendingGroupImage"/>). Each arm carries §2023:13.18.38.4 GR8's current-extent slice itself.
    /// <para>Three readers used to spell this dispatch, and one of them did not (kb/Work PB944's sibling sweep):
    /// <c>OperandText.FieldAsString</c> had the bit and national arms, while <c>NumericRenderer.FieldNumCore</c>
    /// decoded EVERY group through the alphanumeric image — so <c>MOVE NG TO PIC 9(3)</c> over a GROUP-USAGE
    /// NATIONAL group holding N"12" decoded the UTF-16BE BYTES 00 31 00 32 as digits, where §2023:14.9.25.4 GR6d 3
    /// treats a national sender "as if it were an unsigned integer" of its character positions — and the
    /// GR1 zero-length-item test in <c>MoveEmitter</c> read a national group's STRUCT <c>.Length</c> (CS1061).</para></summary>
    /// <param name="transfer">True for a ONE-WAY consumer of the alphanumeric arm (the digit decode of a group in a numeric
    /// position, kb/Work PB3424) - see <see cref="GroupImage"/>; the bit and national arms have no pointer-leaf shape.</param>
    public static string SendingGroupValue(Place group, string context = "whole-group image of", bool transfer = false) =>
        ChannelOf(group.Item) is var channel && channel == GroupValueChannel.Image ? SendingGroupImage(group, context, transfer)
        : ElementaryAs(group, channel, AccessDir.Sending);

    /// <summary>⛔ THE READ TWIN OF <see cref="WriteGroupValue"/>: the value of a group operand that a verb reads, rewrites and
    /// stores back through <see cref="WriteGroupValue"/> in the RECEIVING direction (STRING's identifier-3, ISO §2023:14.9.43.4
    /// GR7 — every position the transfer does not touch keeps its content). The image is the one the store replaces, so it
    /// follows the same <see cref="UsesCurrentExtent"/> law: an occurs-depending group whose data-name-1 lies INSIDE it is
    /// read at its MAXIMUM length, as GR8b's second sentence sizes a receiving operand (§1985:VI.5.8.4 GR3b), and every other
    /// group is read as <see cref="SendingGroupValue"/> reads it. Reading the current extent and storing at the maximum
    /// left the stored image short (kb/Work PB5776).</summary>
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
    /// bytes per national position since kb/Work PB327), <c>AsBits()</c> is m boolean positions and <c>AsNat()</c> m
    /// national positions, so a consumer that reaches for the image reader on a bit or national group compares packed
    /// bytes or UTF-16BE bytes against boolean or national literals (kb/Work PB173, PB1128).</summary>
    private enum GroupValueChannel { Image, Bits, National }

    /// <summary>⛔ THE ONE CHOICE OF A GROUP'S VALUE CHANNEL (kb/Work PB6271): every reader, writer and extent of a group's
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

    /// <summary>⛔ THE ONE READER OF A BIT OR NATIONAL GROUP'S VALUE (kb/Work PB6271): the generated <c>AsBits()</c> or
    /// <c>AsNat()</c> position string, cut to §2023:13.18.38.4 GR8's CURRENT extent in direction <paramref name="dir"/>
    /// (<see cref="UsesCurrentExtent"/>) when an occurs-depending table lies beneath it. A Tier-B <c>RedefViewPlace</c> has no
    /// struct to ask: its <see cref="BitWindow"/> or <see cref="NationalWindow"/> read already IS the position string
    /// (kb/Work PB1653). §2023:13.18.44.3 SR5 bars an occurs-depending table on either side of a REDEFINES, so an
    /// <c>OdoGroupPlace</c> over a view cannot carry one beyond a BASED record's.</summary>
    private static string ElementaryAs(Place group, GroupValueChannel channel, AccessDir dir) =>
        group is OdoGroupPlace o && UsesCurrentExtent(o, dir)
            ? $"{ElementaryValue(o.Inner, channel, Read(o.Inner))}.Substring(0, {Positions(o, channel)})"
            : ElementaryValue(group, channel, Read(group));

    /// <summary>The position string of a bit or national group, read through <paramref name="struct"/> (the place's
    /// <see cref="Read"/>, or its <see cref="GroupTarget"/> when the value is spliced and stored back): the generated
    /// <c>AsBits()</c> / <c>AsNat()</c>, or a Tier-B view's own window read.</summary>
    private static string ElementaryValue(Place group, GroupValueChannel channel, string @struct) =>
        group is RedefViewPlace ? Read(group)
        : $"{@struct}.{(channel == GroupValueChannel.Bits ? "AsBits" : "AsNat")}()";

    /// <summary>⛔ THE ONE WRITER OF A BIT OR NATIONAL GROUP'S VALUE (kb/Work PB6271): the generated <c>FromBits</c> /
    /// <c>FromNat</c> distributes the positions to the subordinates (re-serializing national positions to the group's
    /// byte image), or a Tier-B view's window write splices them into the class's backing. GR8a (data-name-1 OUTSIDE an
    /// occurs-depending table beneath the group) modifies only the current extent: the stored prefix is spliced over the
    /// live position string, the positions past the count untouched (a bit splice pads boolean zero). GR8b (data-name-1
    /// inside) keeps the maximum length, the plain arm. <paramref name="dir"/> is the extent law
    /// (<see cref="UsesCurrentExtent"/>).</summary>
    private static string ElementaryWrite(Place group, string value, GroupValueChannel channel, AccessDir dir) =>
        group is OdoGroupPlace o && UsesCurrentExtent(o, dir)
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
    /// kb/Work PB1128 — both verbs stored a national group's national-position string through the BYTE-image writer,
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
    /// kb/Work PB1653 — a national group's view was written as its BYTE window, so ten characters stood for five
    /// positions). The STORAGE image of a view is the other channel, <see cref="WriteGroupImage"/>.</para></summary>
    public static string WriteGroupValue(Place group, string value, string context, AccessDir dir = AccessDir.Receiving) =>
        group is RedefViewPlace ? Write(group, value)
        : !group.Item.IsAsIfElementary
            ? (group is OdoGroupPlace o && UsesCurrentExtent(o, dir) ? ReceiveInto(o, value) : WriteGroupImage(group, value, context))
        : ElementaryWrite(group, value, ChannelOf(group.Item), dir);

    /// <summary>⛔ THE CURRENT SIZE, IN REFERENCE-MODIFICATION POSITIONS, OF AN OCCURS-DEPENDING GROUP OPERAND — the
    /// quantity a read of <c>G (n:m)</c> measures its leftmost position against, because the read slices the SENDING
    /// string (<see cref="SendingGroupValue"/>), whose length is exactly this: bit positions for a bit group
    /// (<see cref="LengthExpr"/>), national positions for a national group, character
    /// positions of the storage image otherwise (<see cref="CharLengthExpr"/>). §2023:8.4.3.3.4 GR5 tests a position against
    /// "the area of identifier-1", and §2023:13.18.38.4 GR8 makes that area the group's current extent (kb/Work PB1969).
    /// The three arms are the three channels <see cref="SendingGroupValue"/> chooses between, so an operand that needs
    /// the SIZE and not the string — ADDRESS OF — cannot disagree with the read.</summary>
    public static string CurrentPositionsExpr(OdoGroupPlace p) => Positions(p, ChannelOf(p.Item));

    /// <summary>⛔ THE C# <c>int</c> EXPRESSION OF A SLICE'S EVALUATED LENGTH — §2023:8.4.3.3.4 GR5c: the specified length,
    /// through the ONE saturating narrowing of a reference modifier's length (kb/Work PB1033), or for the omitted form
    /// "up to and including the rightmost position of the data item referenced by identifier-1" from the leftmost one,
    /// computed in <c>long</c> so a saturated start cannot overflow it and floored at zero (the slice's own read or write
    /// raises EC-BOUND-REF-MOD for a leftmost position out of range, naming its exact value). identifier-1's positions are
    /// its static count (<see cref="RefModPlace.StaticInnerPositions"/>: a SIGN SEPARATE position and a bit group's
    /// as-if positions included) or, for an item whose length is a run-time value, its current one: a
    /// DYNAMIC LENGTH item's (§2023:8.5.1.10.4 "is treated as a fixed-length data item whose length is the dynamic-length
    /// elementary item's current length") and an ANY LENGTH item's, its argument's (§2023:13.18.2.4 GR1b), both the length
    /// of the read (the ANY LENGTH width idiom, <c>ReceivingStore.AnyLengthWidth</c>). The ACCEPT transfer and a CALL /
    /// INVOKE argument's area extent both take it, so the two cannot measure one slice two ways (kb/Work PB3128: ACCEPT
    /// re-spelled identifier-1's positions as its PICTURE length, one position for both run-time-length shapes and one
    /// short of a SIGN SEPARATE item).</summary>
    public static string SliceLength(RefModPlace r) =>
        r.Length is { } length ? RuntimeApi.HostInt32(RuntimeApi.RefModLength(length))
        : $"(int)global::System.Math.Max(0L, {InnerPositionsExpr(r)} - (long)({RmStart(r)}) + 1)";

    /// <summary>identifier-1's positions as a C# expression, at execution when its length is a run-time value (see
    /// <see cref="SliceLength"/>).</summary>
    private static string InnerPositionsExpr(RefModPlace r) =>
        r.StaticInnerPositions is { } size ? size.ToString(System.Globalization.CultureInfo.InvariantCulture)
        : $"{Read(r.Inner)}.Length";

    /// <summary>A receiving store over an occurs-depending GROUP operand's CURRENT extent (GR8a — depending-outside):
    /// splice the stored prefix over the live image, leaving positions past the count unmodified. A zero current
    /// extent (OCCURS 0 TO n DEPENDING at count 0, §2023:13.18.38.4 GR8a) is a no-op store, NOT a reference-modification
    /// violation — this is an image WINDOW the compiler chose (<see cref="RuntimeApi.StrWindowInto"/>), not a user
    /// ref-mod, so it never raises EC-BOUND-REF-MOD (review V48; kb/Work PB1707).</summary>
    public static string ReceiveInto(OdoGroupPlace p, string imageExpr) =>
        WriteGroupImage(p.Inner, RuntimeApi.StrWindowInto(GroupImage(p.Inner), "1", CharLengthExpr(p), imageExpr),
            "occurs-depending group receive");

    /// <summary>The C# <c>int</c> expression for an occurs-depending group operand's current POSITION extent (GR8):
    /// the fixed prefix plus data-name-1's clamped value × the element width, read at the operation site. The unit
    /// is the group's own — BIT positions for a subtree holding USAGE BIT leaves (§2023:8.5.1.6.3; kb/Work PB173),
    /// character positions otherwise — so this is the extent the <c>AsBits</c>/<c>FromBits</c> channel slices at.</summary>
    public static string LengthExpr(OdoGroupPlace p) =>
        RuntimeApi.TableOdoExtentTrimmed(CountRead(p.Depending), p.MinOccurs, p.MaxOccurs, p.FixedUnits, p.ElemUnits, p.TrailingUnits);

    /// <summary>The same extent in CHARACTER positions — <see cref="LengthExpr"/> rounded up (the identity when the
    /// positions already ARE characters). This is what the <c>AsImage</c>/<c>FromImage</c> channel slices at.</summary>
    public static string CharLengthExpr(OdoGroupPlace p) =>
        RuntimeApi.TableOdoExtentChars(CountRead(p.Depending), p.MinOccurs, p.MaxOccurs,
            p.FixedUnits, p.ElemUnits, p.TrailingUnits, p.PositionsPerCharacter);

    /// <summary>True for an elementary DYNAMIC-LENGTH item described in the LINKAGE SECTION — whose storage the
    /// activating element owns and wrote through its own DYNAMIC LENGTH clause (ISO §2023:14.2.3 GR8), so a sending read
    /// asks §2023:14.6.13.2 GR5's agreement (kb/Work PB1118). A dynamic-length item cannot be BASED (§2023:13.18.5.3 SR2)
    /// or redefined (§2023:13.18.44.3 SR17), so a LINKAGE one is a formal parameter's storage; the cell-backed twin is
    /// the <c>DynSlotWindow</c> read arm.</summary>
    private static bool ReadsForeignDynamicLength(DataItem item) =>
        item is { IsDynamicLength: true, IsGroup: false, Section: EntrySection.Linkage };

    /// <summary>⛔ THE ONE RENDERER OF A TABLE'S OCCURRENCE COUNT (the <see cref="AllCount"/> model): the fixed
    /// OCCURS count (ISO §2023:13.18.38.4 GR4); an occurs-depending table's data-name-1 value CLAMPED to
    /// [integer-1, integer-2] with EC-BOUND-ODO outside (GR7 — <c>CobolTable.OdoExtent</c> over a unit element,
    /// the same clamp the sending image applies); a dynamic-capacity table's current capacity (§2023:8.5.1.9.1).
    /// <para>Promoted here from <c>IntrinsicRenderer</c> when INITIALIZE's per-occurrence loop became the second
    /// consumer (kb/Work PB393): a <c>table(ALL)</c> argument's range and an INITIALIZE loop bound are the SAME
    /// question about the SAME model, and the second spelling is what this repo's one-rule-one-place rule
    /// forbids. The §2023:14.6.9.2 element moves of a variable-length group MOVE are the third (kb/Work PB1144).</para></summary>
    public static string OccurrenceCount(AllCount c) => c switch
    {
        AllCount.Fixed f => f.Occurs.ToString(),
        AllCount.Odo o => RuntimeApi.TableOdoExtent(CountRead(o.Depending), o.MinOccurs, o.MaxOccurs, 0, 1),
        AllCount.Capacity cap => Read(cap.Register),
        // A report writer OCCURS … DEPENDING level (§2023:13.18.38.4 GR13 — data-name-1 inside [integer-1, integer-2 − 1],
        // else integer-2; never clamped, never EC-BOUND-ODO).
        AllCount.ReportDepending d => RuntimeApi.ReportDependingCount(
            RuntimeApi.HostInt32(CountRead(d.Depending)), d.MinOccurs, d.MaxOccurs),
        _ => throw new InvalidOperationException($"unknown occurrence count {c.GetType().Name}"),
    };

    /// <summary>The ranges of a <see cref="TableAllPlace"/>'s enumerated levels, outermost first, each a C# lambda over the index vector
    /// (<c>v =&gt; (long)(count)</c>), so a nested dynamic-capacity table's capacity reads the OUTER occurrence's: the one spelling the
    /// two enumerations of the place share — a table(ALL) argument list (<c>CobolTable.AllArgs</c>) and a whole table's storage image
    /// (<c>CobolTable.AllImage</c>).</summary>
    public static IEnumerable<string> AllCountLambdas(TableAllPlace all)
    {
        string v = LocalNames.Of(all.Indices.Local);
        return all.Counts.Select(c => $"{v} => (long)({OccurrenceCount(c)})");
    }
}
