// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.CodeGen.DataDivision;
using WiseOwl.Cobol.Compiler.CodeGen.Roslyn;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.CodeGen.Emit;

/// <summary>⛔ THE STORAGE-REPRESENTATION CODEC of an operand (kb/Work PB6285; docs/rearchitecture/DESIGN-architecture-review.md §8.3, census
/// R0-0065): the bytes an item occupies (<see cref="Of"/>, CONVERT's ANY source and every record-area image), the sending operand of a
/// non-elementary MOVE asked in both directions (§2023:14.9.25.4 GR4, <see cref="GroupMoveSender"/>), and the one test of whether a
/// sender's operand text is its representation, which the CALL and INVOKE crossings ask. The operand's character TEXT is
/// <see cref="OperandText"/>'s; this type holds the representation the text is not.</summary>
internal static class StorageImage
{
    /// <summary>The STORAGE image of a counter register (CONVERT's ANY source, §2023:15.19.3 AR7: the storage bits, never the display
    /// image): LINAGE-COUNTER's description is a DISPLAY integer item, whose storage IS its zoned digits (<see cref="OperandText.AsString"/>), and
    /// LINE-/PAGE-COUNTER's is the 32-bit unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, whose bytes are the ones the
    /// storage codec gives any declared item of that description, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, the one the receiving place reads). So CONVERT of PAGE-COUNTER and CONVERT of a
    /// declared BINARY-LONG UNSIGNED item agree, and FUNCTION BYTE-LENGTH's 4 matches (kb/Work PB4766 review R1-2).</summary>
    public static string OfCounterRegister(BoundComputedOperand op, NumericRenderer num) => op.Expr is BoundReportCounterRef report
        ? num.CounterStorageImage(report)
        : OperandText.AsString(op, num);

    /// <summary>⛔ <b>THE SENDING OPERAND OF A NON-ELEMENTARY MOVE — ISO §2023:14.9.25.4 GR4, asked in BOTH
    /// directions</b> (kb/Work PB430). GR4: "Any move that is not an elementary move, and does not reference a
    /// variable-length group, is treated exactly as if it were an alphanumeric to alphanumeric elementary move,
    /// EXCEPT THAT THERE IS NO CONVERSION OF DATA FROM ONE FORM OF INTERNAL REPRESENTATION TO ANOTHER." The
    /// operand TEXT (<see cref="OperandText.AsString"/>) is the wrong reader for that clause on an ELEMENTARY sender: it
    /// renders a COMP-3 / COMP / COMP-5 / floating-point item as its zoned DISPLAY digits, which is precisely a
    /// conversion of internal representation — and makes the item occupy the wrong number of character positions
    /// in the receiving area.
    /// <para>The compiler already owned the right answer, in the OTHER direction: the group-sender arm deposits
    /// the pinned representation bytes of exactly these items, through <see cref="Of"/>'s per-shape
    /// recipes. This is that one codec, so the two arms of the group move cannot answer the same question
    /// differently (feedback_two_arm_dispatch). An alphanumeric or boolean literal, an alphanumeric function value and a
    /// figurative sender keep the operand text: the text IS their representation - GR4's own first sentence names "a literal
    /// OR an elementary item" as the sending side, and §2023:8.3.3.6.4 GR2 sizes a figurative from the receiver. A NUMERIC literal
    /// or function value has no representation to preserve and sends its DIGITS only, through <see cref="CobolNum.GroupDigits"/>
    /// (kb/Work PB3570, PB3613; docs/CONFORMANCE.md D-B4). A value of usage NATIONAL (a national
    /// literal or function) or usage BIT (a boolean function) has a representation of its own, UTF-16BE pairs or packed
    /// bits, that the text is not: see the last arm.</para>
    /// <para>A <c>BoundCurrentRecord</c> also keeps <see cref="OperandText.AsString"/>, which routes it to
    /// <see cref="RecordAreaImage.CurrentRecord"/> — the record-area STORAGE image sliced to §2023:13.18.43.4 GR16's byte count,
    /// i.e. this same channel plus the rule only that operand has (kb/Work PB327/PB339).</para></summary>
    public static string GroupMoveSender(BoundOperand op, NumericRenderer num, string context) => op switch
    {
        // A MOVE's sending group is a ONE-WAY transfer (kb/Work PB244): its characters go to the receiver and are
        // never read back into it, so a strongly-typed group with a class pointer/object leaf sends its storage
        // image - the leaf's 8 positions (a pointer's storage image, kb/Work PB1071) - under §2023:14.9.25.4 GR4.
        BoundFieldOperand f => Of(f.Place, context, transfer: true),
        // ⛔ A NUMERIC LITERAL SENDS ITS DIGITS ONLY (kb/Work PB3570, owner decision 2026-10-23; docs/CONFORMANCE.md D-B4).
        // §2023:14.9.25.4 GR4 preserves a sender's internal representation, and a numeric literal has none: the standard does not
        // say what a literal sent to a group stores. Rule 1's precedence for implementor latitude (ISO, then GnuCOBOL) picks
        // GnuCOBOL's, whose literal data is the digits without the sign or the decimal point - the same characters an
        // elementary alphanumeric receiver takes by GR6 a) ("the operational sign is not moved"): MOVE -456 TO G stores 456,
        // as MOVE -456 TO PIC X(3) does. ⛔ A NUMERIC FUNCTION VALUE IS THE SAME SENDER (kb/Work PB3613): a function value folded
        // to a literal (FunctionValue) takes this arm, and its unfolded twin the next, so the answer never depends on whether the
        // compiler could fold the call. §2023:15.2 GR4-GR5 give a numeric or integer function "an operational sign" and no usage, and
        // §2023:15.4.1 leaves a returned value's "characteristics and representation" to the implementor under native arithmetic:
        // like a literal it states no representation for GR4 to preserve, so MOVE FUNCTION MIN(N 3) TO G (N = -15) stores 15,
        // not the -15 the operand text carries. The digits rule is CobolNum.GroupDigits, the ONE reader both arms call.
        BoundNumericLiteral lit => EmitText.CsLiteral(RuntimeApi.NumGroupDigitsOf(lit.Text)),
        BoundComputedOperand { IsNumericFunctionValue: true }
            => RuntimeApi.NumGroupDigits(OperandText.AsString(op, num, deSign: false)),
        // ⛔ A LITERAL OR FUNCTION VALUE OF USAGE NATIONAL OR BIT IS THE OTHER SENDER WITH A REPRESENTATION OF ITS OWN (kb/Work
        // PB3562): a national item sends its UTF-16BE pairs and a usage-bit item its packed bits (the field arm above), so
        // a value of the same usage sends the same bytes. `MOVE FUNCTION BOOLEAN-OF-INTEGER(255 8) TO G` deposited the
        // '0'/'1' TEXT (00110001) where a usage-bit sender deposits 11111111, and `MOVE N"EF" TO G` the two ALPHANUMERIC
        // bytes 'E' 'F' where `MOVE NI TO G` deposits 00 45 00 46. The usage is the ONE reader of an operand's static usage,
        // IntrinsicArgumentRules.StaticUsageOf (§2023:15.2 GR2 "Boolean functions have an implicit usage bit", §2023:15.2 GR3 national
        // functions usage national, §2023:8.3.3.5.4 GR3a a national literal "usage NATIONAL"); a boolean LITERAL is DISPLAY
        // there too - its characters are "boolean character[s], '0' or '1', from the computer's coded character set"
        // (§2023:8.3.3.4.3 SR2) - so it keeps its text (docs/CONFORMANCE.md D-B3). A MOVE's zero-length literal never gets here:
        // §2023:14.9.25.4 GR2/GR3 make it the figurative SPACE / ZERO (MoveClassifier.Sender); at a CALL it is an empty image
        // either way.
        _ => RepresentationOfText(op, OperandText.AsString(op, num, deSign: false)),
    };

    /// <summary>The representation of a sender whose operand text is <paramref name="text"/> (a C# string expression): the
    /// UTF-16BE pairs of a national value, the packed bits of a bit value, else the text itself. THE one codec by usage
    /// (<see cref="IntrinsicArgumentRules.StaticUsageOf"/>), read by <see cref="GroupMoveSender"/> and by
    /// <see cref="Converter"/>.</summary>
    private static string RepresentationOfText(BoundOperand op, string text) => IntrinsicArgumentRules.StaticUsageOf(op) switch
    {
        Usage.National => RuntimeApi.NatBytes(text),
        Usage.Bit => RuntimeApi.BitsPackAll(text),
        _ => text,
    };

    /// <summary>The codec of <see cref="RepresentationOfText"/> as a <c>static</c> lambda over the RUN-TIME text of an
    /// already-evaluated value - a national or boolean function, whose cell a CALL reads back rather than evaluating twice
    /// (<c>CobolArgAdapt.WithValueSending</c>) - or null when the text is the representation (kb/Work PB3587).</summary>
    public static string? Converter(BoundOperand op) =>
        RepresentationDiffersFromText(op) ? $"static __t => {RepresentationOfText(op, "__t")}" : null;

    /// <summary>True when an operand place's operand carrier (<see cref="OperandText.AsString"/>'s text, '0'/'1' per boolean position
    /// or one character per national position) is NOT its storage image (<see cref="Of"/>'s packed bits or
    /// UTF-16BE pairs): an item of USAGE BIT or USAGE NATIONAL (a bit or national group included, §2023:13.18.29.4 GR1b /
    /// GR2 b)), or a reference-modified slice of one - the usage asked of the ONE static-usage reader. The CALL and INVOKE
    /// boundaries ask it to send such an argument to a plain-group formal as GR4's unconverted move (kb/Work PB3562).</summary>
    public static bool CarrierDiffersFromStorage(Place p) => RepresentationDiffersFromText(new BoundFieldOperand(p));

    /// <summary>⛔ THE ONE TEST OF WHETHER A SENDER'S OPERAND TEXT IS NOT ITS REPRESENTATION (kb/Work PB3562, PB3587): a value
    /// of USAGE NATIONAL or USAGE BIT - an item, a national literal, a national or boolean function - whose operand text
    /// (<see cref="OperandText.AsString"/>) is one character per position where its representation is UTF-16BE pairs or packed bits. Asked
    /// of the ONE static-usage reader, so <see cref="GroupMoveSender"/>'s last arm, the CALL / INVOKE boundary's
    /// <see cref="CarrierDiffersFromStorage"/> and the argument <c>Sending</c> every Format-1 CALL states
    /// (<see cref="IfDiffers"/>) cannot answer it differently.</summary>
    public static bool RepresentationDiffersFromText(BoundOperand op) =>
        IntrinsicArgumentRules.StaticUsageOf(op) is Usage.National or Usage.Bit;

    /// <summary>The group-move representation (<see cref="GroupMoveSender"/>) of a sender whose operand text is not
    /// it (<see cref="RepresentationDiffersFromText"/>), or null when the text IS the representation. The second alphabet a
    /// CALL argument's <c>MoveSending</c> carries (kb/Work PB3587): an activating element that cannot see the formal sends
    /// its characters for an elementary formal and this image for a plain-group formal, which the activated unit chooses.</summary>
    public static string? IfDiffers(BoundOperand op, NumericRenderer num, string context) =>
        RepresentationDiffersFromText(op) ? GroupMoveSender(op, num, context) : null;

    /// <summary>The RAW-STORAGE byte image of a field — CONVERT's ANY source channel (§2023:15.19.3 AR7: "argument-1
    /// shall be of any usage … It is not necessary for the contents to be valid according to the usage" — the
    /// item's STORAGE BITS, never its display image; fix-queue PB59 family 5b / AR-15.19.3-7 leg b). The
    /// convention is char==byte (the <c>CobolBits.Pack</c> image convention), one representation per leaf shape,
    /// each THE mechanism that already defines that shape's storage (<c>GroupImageCodec.AsImageOf</c>'s recipes —
    /// never a second codec): a group is its generated <c>AsImage()</c>; a national leaf its UTF-16BE bytes
    /// (<c>NationalImage.Bytes</c>, D-N1); a USAGE BIT leaf its packed bits (<c>CobolBits.Pack</c> — which also
    /// materializes §2023:15.19.4 RV2's trailing zero-bit pad); a zoned/character leaf its carrier (the sign-AWARE
    /// image — storage, so no GR6a de-sign); a BINARY/PACKED/COMP-5 leaf its radix-2/BCD bytes
    /// (<c>CobolNum.FormatImage</c>, V59/§2023:14.4); a float leaf its IEEE interchange bytes
    /// (<c>CobolNum.FormatImageFloat</c> — kb/Work PB164 wave 2); an INDEX leaf its 8-byte occurrence-number
    /// bytes (R40). Only a VARIABLE-LENGTH group stages LOUD rather than returning a plausible wrong image;
    /// pointer/object shapes are unreachable — the §2023:15.19.3 AR7 bind screen rejected them.</summary>
    /// <param name="context">Names the operation in the Tier-C loud message — the same parameter
    /// <c>PlaceRenderer.GroupImage</c> carries, so a caller can route through THE ONE storage channel and keep
    /// its own site-specific reason (kb/Work PB178's law, PB327's second caller).</param>
    /// <param name="transfer">A ONE-WAY transfer consumer (kb/Work PB244) - see <c>PlaceRenderer.GroupImage</c>.</param>
    public static string Of(Place p, string context = "raw-storage image (CONVERT ANY) of", bool transfer = false)
    {
        // §2023:8.4.3.3.4 GR6 — a ref-mod view is an elementary item over the underlying item's characters; its
        // storage is the slice's characters (a NATIONAL slice keeps category national, so its bytes are UTF-16BE).
        // ⛔ A BIT-USAGE SLICE IS THE THIRD CASE, AND IT WAS MISSING (kb/Work PB173). §2023:8.4.3.3.4 GR5a gives a
        // usage-bit operand BIT positions, and GR6 preserves its class, category and usage — so the slice's
        // '0'/'1' carrier is NOT its storage, exactly as it is not for the whole item three arms below. §2023:15.19.3
        // r7 asks for the item's storage BITS and §2023:15.19.4 RV2 then pads: "If the number of bits in argument-1 is
        // not a multiple of those needed for a single alphanumeric character, the trailing portion needed to make
        // up a complete multiple is padded with zero bits". Measured before the fix: `CONVERT(XM(1:3) ANY ANUM
        // HEX)` returned 313130 — the three CHARACTERS '1','1','0' — where the unsliced `CONVERT(XM ANY ANUM
        // HEX)` correctly returned CA. Both the bit-GROUP slice (new with this place) and the ELEMENTARY USAGE
        // BIT slice (which predates it) take this arm, and both were wrong; one arm fixes both.
        // ⚠ A DISPLAY-FORM boolean slice must NOT pack: §2023:13.18.60.4 GR7 makes usage DISPLAY "an alphanumeric
        // coded character set", one character per boolean position, so its carrier IS its storage. That is why
        // the test reads the USAGE and not the category (measured: `PIC 1(8)` without USAGE BIT correctly
        // returns 3131303031303130 sliced and unsliced alike, and must keep doing so).
        // ⛔ The national arm is keyed on the USAGE, through the ONE unit reader (kb/Work PB546): a slice of a
        // usage-national item of category BOOLEAN keeps category boolean (GR6, PB73) and is still two bytes a
        // position (§2023:8.4.3.3.4 GR3 "as if it were redefined as a data item of class and category national of the
        // same size"), so the category test serialized `BN(1:2)` one byte per position and BYTE-LENGTH said 2.
        if (p is RefModPlace rmp)
            return rmp.Inner.Item.OperandPic is { BytesPerPosition: > 1 } ? RuntimeApi.NatBytes(PlaceRenderer.Read(p))
                : rmp.Inner.Item.OperandPic is { Category: PicCategory.Boolean, Usage: Usage.Bit }
                    ? RuntimeApi.BitsPackAll(PlaceRenderer.Read(p))
                    : PlaceRenderer.Read(p);
        // A GROUP's raw storage IS its character image — through THE ONE SENDING READER, never a self-spelled
        // `.AsImage()`. That routing is the fix for kb/Work PB178: a Tier-B REDEFINES group VIEW is fully
        // image-CAPABLE and its Read() is ALREADY the (offset, width) window over the class backing
        // (§2023:13.18.44.4 GR1 — one storage area, so the view's raw storage IS that window, never a second
        // encoding), so the capability guard this arm already had was the WRONG AXIS and
        // `CobolStr.RefMod(...).AsImage()` was a backend CS1061. `SendingGroupImage` owns all four arms —
        // the RedefViewPlace window, the OdoGroupPlace §2023:13.18.38.4 GR8 current-extent slice (the arm this site
        // used to spell itself, one line above), the capability guard, and the plain struct image.
        // ⛔ A VARIABLE-LENGTH group a ONE-WAY consumer reads is its CURRENT-extent image - the one DISPLAY shows (A.1 item
        // 57) - through the ONE reader PlaceRenderer.VarGroupOperandImage (kb/Work PB3424): CONVERT's ANY source
        // (IntrinsicRenderer.StorageArg) under --permissive, where §2023:15.3 AR14 bars the group argument and COBOL1627
        // warns. §2023:8.5.1.11.2 makes a variable-length item behave as though contiguous with its neighbours whenever a
        // procedural operation is applied to a group containing it, so the contiguous current-extent image is the
        // group's storage as an operation sees it: a dynamic-length NATIONAL member rides as the UTF-16BE bytes it
        // occupies, exactly as a fixed one does (A.1 items 57 and 63; kb/Work PB3441), so the image IS the storage.
        if (p.Item.IsGroup)
            return (transfer ? PlaceRenderer.VarGroupOperandImage(p, context) : null)
                ?? PlaceRenderer.SendingGroupImage(p, context, transfer);
        // ⛔ USAGE NATIONAL IS A SERIALIZATION OF THE CHARACTER IMAGE, NOT AN ALTERNATIVE TO IT (design D-N7 —
        // the group codec's AsImageOf composes the same way, kb/Work PB646). The category decides what the
        // item's CHARACTERS are — for category national its carrier, for the national-form NUMERIC of
        // §2023:13.18.60.3 SR12 the zoned digit run FormatImage writes — and the usage decides only that each
        // character occupies two bytes, UTF-16BE (D-N1). A national arm keyed on the CATEGORY alone sent a
        // national-form numeric as one byte per digit (kb/Work PB1556: `01 R PIC 9(3) USAGE NATIONAL` wrote
        // `37 38 39 20 20 20` into its 6-byte record).
        if (ElementaryCharacterImage(p) is not { } chars)
            return EmitText.LoudValue("string", TierCIsland.Reason(p.Item, context));
        return p.Item.Pic is { Usage: Usage.National } ? RuntimeApi.NatBytes(chars) : chars;
    }

    /// <summary>An elementary item's storage in its OWN character alphabet — <see cref="Of"/>
    /// serializes it (a national item's characters become byte pairs; every other item's are its bytes already).
    /// Null for a shape with no storage image (pointer/object — the Tier-C island).</summary>
    private static string? ElementaryCharacterImage(Place p)
    {
        return p.Item.Pic switch
        {
            { Category: PicCategory.National } => PlaceRenderer.Read(p),
            // A USAGE BIT leaf packs its own carrier (an elementary operand is a run of one — §2023:8.5.1.6.3's
            // shared-byte runs exist only INSIDE a group image, which the group arm above owns).
            // A RUN-TIME-LENGTH carrier (§2023:8.5.1.10.4: a function result's or a reference-modified slice's intermediate,
            // which has no PICTURE length) packs every position it currently holds.
            { Category: PicCategory.Boolean, Usage: Usage.Bit } when p.Item.IsDynamicLength =>
                RuntimeApi.BitsPackAll(PlaceRenderer.Read(p)),
            { Category: PicCategory.Boolean, Usage: Usage.Bit } pic =>
                RuntimeApi.BitsPack(PlaceRenderer.Read(p), pic.Length.ToString()),
            // Display-form boolean, alphanumeric, edited: the carrier IS the storage, one char per byte.
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.Boolean } =>
                PlaceRenderer.Read(p),
            // A numeric leaf stored as its image: the carrier ALREADY HOLDS the storage bytes, whatever byte form
            // they are — zoned digits, radix-2, BCD, or the IEEE interchange bytes of a windowed float. §2023:15.19.3 AR7
            // asks for the item's STORAGE, and a windowed item's window IS its storage, so it passes through
            // untouched. ⛔ THIS ARM MUST PRECEDE the native byte-form arms below (the same ordering pin
            // NumericRenderer's windowed-float arm carries): with an `IsFloat: false` conjunct here a windowed
            // float fell through to FormatImageFloat(<string window>) — a backend CS1503, the ONE shape
            // §2023:15.19.3 AR7's ANY source format can reach.
            { Category: PicCategory.Numeric } when p.Item.StoreAsImage => PlaceRenderer.Read(p),
            // A native numeric leaf: the bytes it occupies at a byte boundary (zoned digits, radix-2, BCD,
            // or the wave-2 IEEE forms — PicInfo.HasImageByteForm, THE ONE image predicate; kb/Work PB164) —
            // the same recipes the group codec uses, the float family through its distinctly-named lane.
            { HasImageByteForm: true, IsFloat: true } =>
                RuntimeApi.NumFormatImageFloat(PlaceRenderer.Read(p), p.Item.ProfileName, p.Item.Pic!.IsSingle),
            { HasImageByteForm: true } =>
                RuntimeApi.NumFormatImage(PlaceRenderer.Read(p), p.Item.ProfileName),
            _ => null,
        };
    }
}
