// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The ACCEPT / DISPLAY verb emitter (P7 Step 9c — a real collaborator over the per-unit
/// <see cref="EmitContext"/>; the DISPLAY half moved in from the orchestrator partial, making the Step-5
/// filename honest). Every runtime-member fragment routes through <see cref="RuntimeApi"/>.</summary>
internal sealed class AcceptDisplayEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move)
{
    /// <summary>DISPLAY (ISO §2023:14.9.11): shows the sign-aware image (deSign defaults false — the operational sign is
    /// part of the displayed zoned representation, unlike a move to an alphanumeric receiver). The UPON device routing
    /// (§2023:14.9.11.3 SR2 / §2023:14.9.11.4 GR8): a mnemonic bound to SYSERR writes the standard-error stream; CONSOLE / SYSOUT
    /// and the no-UPON default use the standard display device (standard output) — the latter path is byte-identical.</summary>
    public void EmitDisplay(BoundDisplay d)
    {
        // A VARIABLE-LENGTH group operand displays in the implementor-defined format §2023:14.9.11.4 GR7 leaves to
        // us, documented as CONFORMANCE.md A.1 item 57: the generated CurrentImage() — fixed
        // members by the record-image member law, dynamic members at their CURRENT extent, following the
        // §2023:15.50.4 RV7 LENGTH-sum geometry, so LENGTH(G) equals the displayed width (a NATIONAL member contributes
        // the two bytes it occupies — D-N1 dissolved the old one-character divergence. An ODO table
        // beside a dynamic member displays at its CURRENT count, and a table of variable-length elements - OCCURS
        // DEPENDING or dynamic-capacity, in a declared group or a CELL-BACKED one - shows each
        // occurrence's own current image: the gate is CurrentExtentTransferImageCapable, the one-way twin of the
        // carrier's CurrentExtentImageCapable that also admits a class pointer/object leaf; a
        // WRITE / RELEASE of such a record reads it back and asks the carrier's).
        // ⛔ `vp is not RedefViewPlace`: a Tier-B class-tier VIEW's Read() is its string WINDOW — spelling
        // .CurrentImage() on it is CS1061 on `string` (whether a dynamic-length
        // member under REDEFINES is even legal is a screening question — the emitter defends
        // regardless, per the GroupImage doc's own law about window shapes).
        // A CELL-BACKED variable-length group view (an EXTERNAL record, an ADDRESS-OF-taken record)
        // is the exception: its view composes the same current-extent image from the cell, through the
        // same dispatcher (PlaceRenderer.VarGroupCurrentImage).
        // A strongly-typed group with a class pointer/object leaf: a legal identifier-1
        // (§2023:14.9.11.3 SR1 bars only an item OF class pointer/object; a strongly-typed group's class is its
        // type-name, §2023:8.5.2.1) whose GR1 device conversion is ours to define — CONFORMANCE.md A.1 item 56:
        // its STORAGE image, each such leaf as its 8 positions (a pointer's storage image an object's reserved placeholder, D-SLOT). The ONE-WAY
        // transfer reader (OperandText.AsTransferString), so comparison and read-back keep refusing a
        // non-injective, non-invertible image; an intrinsic function's string argument asks the same reader. The
        // variable-length arm described above lives in that reader too, so DISPLAY and a function
        // argument cannot answer "what are this group's characters" differently.
        // A fixed-point numeric item is DISPLAY's GR1 device conversion, in the form the compilation selected
        // (--numeric-display DOC-A.1-56); every other operand is the transfer reader's, as above.
        // The statement is nodes when every operand is a shape DisplayNodes builds (kb/Work PB6892), and this text otherwise; the option is read
        // here, once, and handed to both paths.
        if (DisplayNodes.TryBuild(ctx, num, d, ctx.NumericDisplay, num.UnitDecimalPointIsComma, out var node))
        {
            ctx.Writer.Node(node);
            return;
        }
        DisplayText(d);
    }

    /// <summary>⛔ DISPLAY'S DOOR (kb/Work PB6906 decision 9, PB6939): the statement as text, for an operand <see cref="DisplayNodes"/> does not build (an operand whose
    /// characters only the unconverted expression, intrinsic-function and place families still write: a computed operand, a reference modification, a view, a numeric
    /// function's returned value). It records the <see cref="UnconvertedStatements"/> hatch, which admission declines by this site; it belongs to no family until those
    /// producers convert (<see cref="EmitFamilies.Doors"/>).</summary>
    private void DisplayText(BoundDisplay d)
    {
        var parts = d.Operands.Select(o => DisplayDeviceText.Of(o, num, ctx.NumericDisplay, "DISPLAY of")).ToList();
        string image = parts.Count == 0 ? "\"\"" : string.Join(" + ", parts);
        string sink = d.ToStdErr ? "global::System.Console.Error" : "global::System.Console";
        ctx.Writer.Line(d.NoAdvancing ? $"{sink}.Write({image});" : $"{sink}.WriteLine({image});");
    }

    /// <summary>ACCEPT (ISO §2023:14.9.1). Format 1 (device) is the GR1–GR4 transfer: 80-character card-image records
    /// from standard input (<c>AcceptSource.Device</c>), stored ALIGNED LEFT by SIZE — explicitly NOT the MOVE
    /// rules (JUSTIFIED is irrelevant; GR4a left-aligned fill / GR4b leftmost truncation). Format 2 (temporal) is
    /// the GR6 transfer: the clock value as a conceptual UNSIGNED INTEGER USAGE DISPLAY item of fixed width
    /// (GR7–GR12) stored BY THE MOVE RULES — the bound implicit MOVE <see cref="BoundAccept.Store"/>, which the
    /// MOVE emitter renders. (The legacy stored temporal text left-justified-raw for every
    /// receiver — a §2023:14.9.1.4 GR6 deviation its exact-width NIST receivers never exposed.)</summary>
    public void EmitAccept(BoundAccept a)
    {
        if (a.Kind == AcceptKind.Device) EmitAcceptDevice(a.Target);
        else EmitAcceptTemporal(a);
    }

    /// <summary>The Format 1 transfer as nodes (<see cref="AcceptNodes"/>) where the receiver is one the tree states, and <see cref="AcceptDeviceText"/> otherwise.</summary>
    private void EmitAcceptDevice(Place target)
    {
        if (AcceptNodes.TryBuildDevice(ctx, target, ctx.NumericDisplay, num.UnitDecimalPointIsComma, out var node)) ctx.Writer.Node(node);
        else AcceptDeviceText(target);
    }

    /// <summary>⛔ ACCEPT'S DOOR (kb/Work PB6906 decision 9; <see cref="Tree.EmitFamilies.Doors"/>): Format 1 as text, for a receiver <see cref="AcceptNodes"/> does not build (a REDEFINES
    /// view's window, a numeric byte view, an occurs-depending group's current extent: places whose trees the place family has not stated). It records the hatch, which admission declines by
    /// this site; it belongs to no family until those places convert. Format 1 — the device transfer (ISO §2023:14.9.1.4 GR1–GR5). <c>AcceptSource.Device(n)</c> returns
    /// EXACTLY n characters (left-aligned, space-padded, excess ignored), so each receiver shape stores it whole:
    /// a character group distributes via <c>FromImage</c>; an elementary string field takes it directly; a native
    /// numeric receiver converts per the compile option <c>--numeric-display</c> (GR1 — conversion is
    /// implementor-defined): <c>decimal</c> (the default) reads DISPLAY's own decimal form back
    /// (<c>AcceptSource.DeviceNumeric</c>), <c>digits</c> decodes the zoned/separate-sign image per the receiver's
    /// profile through <c>ParseDisplay</c>, non-digits contributing no digit.</summary>
    private void AcceptDeviceText(Place target)
    {
        var w = ctx.Writer;
        var item = target.Item;

        // A ref-modified receiver: the slice length IS the transfer size; the splice left-justifies/space-fills
        // into the slice (§2023:8.4.3.3.4 GR6), which coincides with the GR4 left-aligned store.
        // ⛔ THE OMITTED-LENGTH WIDTH READS OperandPic, NOT RAW Pic — the THIRD arm of the pad family
        // (the other two are PlaceRenderer.Write's boolean ref-mod pad and MoveEmitter.SliceStore's figurative
        // fill). §2023:8.4.3.3.4 GR5c: "If length is not specified, the unique data item extends from and includes the
        // position identified by leftmost-position up to and including the rightmost POSITION of the data item
        // referenced by identifier-1", and GR5a fixes what a POSITION is: "If the usage of identifier-1 is bit,
        // positions used in evaluation are bit positions". `Pic` is NULL for any group, so a BIT group fell back
        // to `ImageWidth` — ceil(m/8) PACKED CHARACTERS — and every omitted-length ACCEPT into a bit-group slice
        // transferred too few characters at EVERY start (an 8-bit group's `ACCEPT XM(3:)` computed 1 - 3 + 1 = -1;
        // its `ACCEPT XM(1:)` computed 1, storing one character into an 8-position slice and zero-filling the
        // rest). `OperandPic` is the ONE category/position reader (DataItem §D20): it answers the bit group's
        // as-if PICTURE 1(m) length, the same units RefModPlace.Category and the write-side pad already use.
        if (target is RefModPlace rm)
        {
            // The transfer width is a host `int` (AcceptSource.Device): the slice's evaluated length, the ONE renderer
            // (PlaceRenderer.SliceLength) a CALL / INVOKE argument's area extent takes too — identifier-1's positions
            // through the ONE reader, never re-spelled here as its PICTURE length (one position for a
            // DYNAMIC LENGTH or ANY LENGTH identifier-1, whose length is a run-time value, and one short of a SIGN
            // SEPARATE item). The slice write below raises EC-BOUND-REF-MOD for an out-of-range start or length
            // (§2023:8.4.3.3.4 GR5c), naming the position's exact value.
            string len = PlaceRenderer.SliceLength(rm);
            w.Line(PlaceRenderer.Write(target, $"{RuntimeApi.Access.AcceptSourceDevice}({len})"));
            return;
        }

        // ⛔ THE TRANSFER SIZE IS THE RECEIVER'S, AT EXECUTION — §2023:14.9.1.4 GR3/GR4 are written over "the size of the
        // receiving data item", and an ANY LENGTH receiver's size is its carrier's (§2023:13.18.2.4 GR1b), never the one
        // symbol its PICTURE spells (§2023:13.18.2.3 SR1). Every arm below, the group arm included, reads this ONE
        // expression (ReceivingStore.CharacterPositions — a group's is its character positions, a bit / national
        // group's its as-if positions); each reads the character positions, never the declared width, which would store ONE character of the
        // record for an ANY LENGTH receiver bound to a 6-character argument.
        string size = ReceivingStore.CharacterPositions(target);

        if (item.IsGroup)
        {
            // A group receiver takes the device characters positionally — the ONE group-value store: an alphanumeric
            // group's character image (§2023:14.9.25.4 GR4), and for a BIT / NATIONAL group the ELEMENTARY item of its
            // as-if PICTURE (§2023:13.18.29.4 GR1b/GR2b) — m boolean or m national positions, converted exactly as the
            // elementary arms below convert them, NOT m characters poured through the 2m-byte / ceil(m/8)-byte
            // storage image (`ACCEPT NG` of "HELLO" into a national group stored five characters as
            // ten UTF-16BE bytes and read back as five CJK characters).
            string device = item.GroupUsage is GroupUsage.Bit
                ? $"{RuntimeApi.Access.AcceptSourceDeviceBoolean}({size})"
                : $"{RuntimeApi.Access.AcceptSourceDevice}({size})";
            w.Line(PlaceRenderer.WriteGroupValue(target, device, "ACCEPT into group"));
            return;
        }

        var pic = item.Pic!;
        switch (pic)
        {
            case { Category: PicCategory.Numeric, IsFloat: false }:
                // The DEVICE window is CHARACTERS — digit count + a SIGN SEPARATE position (ISO §2023:13.18.52
                // GR6a) — never the item's byte width: a PIC 9(4) COMP receiver reads FOUR typed digits and
                // stores TWO bytes (V59). EVERY numeric receiver converts (§2023:14.9.1.4 GR1 — the documented
                // determination this emitter's own doc states: decode the typed characters per the
                // receiver's profile), then an image-stored/windowed receiver re-encodes through the ONE
                // byte-form recipe. ⛔ the old image arm stored the DEVICE CHARACTERS RAW
                // ("the characters ARE the storage") — true only of the pre-V59 zoned windows; against a
                // V59 byte-form window it spliced DisplayTextWidth characters into a StorageWidth window
                // (PIC 9(4) COMP under REDEFINES: "1234" became the two bytes 31 32 = 12594).
                // The conversion is the form the compilation selected (--numeric-display DOC-A.1-1): under
                // `decimal` the inverse of DISPLAY's decimal form (CobolNum.ParseDeviceDecimal — a decimal point, a leading
                // sign), under `digits` the digit window decoded as the item's own display image.
                string converted = ctx.NumericDisplay is NumericDisplayForm.Decimal
                    ? RuntimeApi.AcceptDeviceNumeric(item.ProfileName, size, num.UnitDecimalPointIsComma)
                    : RuntimeApi.NumParseDisplay($"{RuntimeApi.Access.AcceptSourceDevice}({size})", item.ProfileName);
                string value = ArithmeticEmitter.Narrow(converted, item);
                w.Line(PlaceRenderer.WriteCarrier(target, value));
                return;
            case { Category: PicCategory.Numeric } fpic:   // COMP-1/COMP-2/FLOAT-* — a float receiver
                // §2023:14.9.1.4 GR1 leaves the device conversion to the implementor, and §2023:14.9.1.3 SR1 does not
                // exclude a float receiver, so this is legal source with a DOCUMENTED conversion (CONFORMANCE.md §7
                // DOC-A.1-1 — this arm was a run-time LoudStmt that aborted the run unit): ONE
                // record read as the inverse of the DISPLAY image (AcceptSource.DeviceFloat — the NUMVAL-F format;
                // a non-conforming record is zero). The value lands in the receiver's carrier by a plain cast of a
                // value already converted ONCE into the receiver's own format (§2023:14.6.8.3 GR2;
                // DeviceFloat(single) — a binary32 receiver is never rounded through binary64). This is the device
                // conversion, NOT a MOVE (GR1–GR4 are explicitly not the MOVE rules), so no EC-DATA-OVERFLOW; a
                // WINDOWED receiver re-encodes its IEEE window bytes.
                string fvalue = $"({fpic.EmitType()}){RuntimeApi.Access.AcceptSourceDeviceFloat}({(fpic.IsSingle ? "true" : "false")})";
                w.Line(PlaceRenderer.WriteCarrier(target, fvalue));
                return;
            case { Category: PicCategory.Boolean }:
                // A BOOLEAN device receiver (SR1 does not exclude it): GR1's implementor-defined conversion is
                // AcceptSource.DeviceBoolean — each transferred '1' converts to boolean one, EVERY other
                // character (a '0', a pad space, any device character) to boolean zero, so the §2023:13.18.40.4
                // GR14 '0'/'1' representation invariant holds for any input (the old default-arm raw store put
                // pad SPACES into boolean storage).
                w.Line(PlaceRenderer.Write(target, $"{RuntimeApi.Access.AcceptSourceDeviceBoolean}({size})"));
                return;
            default:
                // Alphanumeric / alphabetic / national / edited: the characters store as-is (GR3/GR4 — no
                // editing; an edited PICTURE's Length counts every mask position). For a NATIONAL receiver the
                // GR1 conversion is DEFINED as the identity on the UTF-16 character substrate — one device
                // character per national position, so Device(pic.Length) is exact.
                // A DYNAMIC-LENGTH receiver's size is its MAXIMUM size (D-DL2), and the transferred characters
                // become its content through the ONE receiving store (§2023:8.5.1.10.4) — the PICTURE's
                // single symbol (§2023:13.18.19.3 SR1) must not limit an ACCEPT to one character. An ANY LENGTH
                // receiver takes exactly its carrier's length of characters.
                w.Line(PlaceRenderer.Write(target, item.IsDynamicLength
                    ? ReceivingStore.Characters(item, $"{RuntimeApi.Access.AcceptSourceDevice}({size})", "")
                    : $"{RuntimeApi.Access.AcceptSourceDevice}({size})"));
                return;
        }
    }

    /// <summary>Format 2 — the temporal transfer (ISO §2023:14.9.1.4 GR6–GR12). Two steps, and only the FIRST is
    /// ACCEPT's: the clock reading fills the GR7–GR12 conceptual item (an unsigned integer of usage display, the
    /// binder's compiler temp <see cref="BoundAccept.Conceptual"/>), then GR6's transfer "according to the rules for
    /// the MOVE statement" is the BOUND implicit MOVE <see cref="BoundAccept.Store"/>, rendered by the MOVE emitter.
    /// ⛔ This method carries no receiver-category arm: it does not write its own numeric / edited /
    /// alphanumeric / national / float / group stores — a second copy of <c>ElementaryMoveConverter.ConvertSource</c>.</summary>
    private void EmitAcceptTemporal(BoundAccept a)
    {
        if (AcceptNodes.TryBuildClock(ctx, a, out var fill)) ctx.Writer.Node(fill);
        else AcceptClockText(a);
        move.Emit(a.Store!);
    }

    /// <summary>⛔ ACCEPT'S DOOR (<see cref="Tree.EmitFamilies.Doors"/>): the clock fill of <see cref="EmitAcceptTemporal"/> as text, for a conceptual item <see cref="AcceptNodes"/> does not build.</summary>
    private void AcceptClockText(BoundAccept a)
    {
        var conceptual = a.Conceptual!;
        var item = conceptual.Item;
        string call = a.Kind switch
        {
            AcceptKind.Date => $"{RuntimeApi.Access.AcceptSourceDate}()",                   // GR7 — YYMMDD
            AcceptKind.DateYYYYMMDD => $"{RuntimeApi.Access.AcceptSourceDateYYYYMMDD}()",   // GR8 — YYYYMMDD (2002+)
            AcceptKind.Day => $"{RuntimeApi.Access.AcceptSourceDay}()",                     // GR9 — YYDDD
            AcceptKind.DayYYYYDDD => $"{RuntimeApi.Access.AcceptSourceDayYYYYDDD}()",       // GR10 — YYYYDDD (2002+)
            AcceptKind.Time => $"{RuntimeApi.Access.AcceptSourceTime}()",                   // GR11 — HHMMSScc
            _ => $"{RuntimeApi.Access.AcceptSourceDayOfWeek}()",                            // GR12 — 1=Monday … 7=Sunday
        };
        // The clock value is an unsigned integer that fits the conceptual item by construction (each AcceptSource
        // reading is at most GR7–GR12's digit count), so the fill is the plain scale-0 numeric store.
        string stored = ArithmeticEmitter.Narrow(RuntimeApi.NumStore(call, "0", item.ProfileName), item);
        ctx.Writer.Line(PlaceRenderer.WriteCarrier(conceptual, stored));
    }
}
