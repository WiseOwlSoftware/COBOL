// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>⛔ THE STORAGE-REPRESENTATION CODEC of an operand (docs/rearchitecture/DESIGN-architecture-review.md §8.3):
/// the bytes an item occupies (<see cref="PlaceTree.StorageImage"/>, CONVERT's ANY source and every record-area image), the sending operand of a
/// non-elementary MOVE asked in both directions (§2023:14.9.25.4 GR4, <see cref="GroupMoveSender"/>), and the one test of whether a
/// sender's operand text is its representation, which the CALL and INVOKE crossings ask. The operand's character TEXT is
/// <see cref="OperandCharacters"/>'s; this type holds the representation the text is not.</summary>
internal static class StorageImage
{
    /// <summary>The STORAGE image of a counter register (CONVERT's ANY source, §2023:15.19.3 AR7: the storage bits, never the display
    /// image): LINAGE-COUNTER's description is a DISPLAY integer item, whose storage IS its zoned digits (<see cref="OperandCharacters.AsString"/>), and
    /// LINE-/PAGE-COUNTER's is the 32-bit unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, whose bytes are the ones the
    /// storage codec gives any declared item of that description, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, the one the receiving place reads). So CONVERT of PAGE-COUNTER and CONVERT of a
    /// declared BINARY-LONG UNSIGNED item agree, and FUNCTION BYTE-LENGTH's 4 matches.</summary>
    public static EmitExpr OfCounterRegister(BoundComputedOperand op, NumericRenderer num) => op.Expr is BoundReportCounterRef report
        ? num.CounterStorageImage(report)
        : new OperandCharacters(num).AsString(op);

    /// <summary>⛔ <b>THE SENDING OPERAND OF A NON-ELEMENTARY MOVE — ISO §2023:14.9.25.4 GR4, asked in BOTH
    /// directions</b>. GR4: "Any move that is not an elementary move, and does not reference a
    /// variable-length group, is treated exactly as if it were an alphanumeric to alphanumeric elementary move,
    /// EXCEPT THAT THERE IS NO CONVERSION OF DATA FROM ONE FORM OF INTERNAL REPRESENTATION TO ANOTHER." The
    /// operand TEXT (<see cref="OperandCharacters.AsString"/>) is the wrong reader for that clause on an ELEMENTARY sender: it
    /// renders a COMP-3 / COMP / COMP-5 / floating-point item as its zoned DISPLAY digits, which is precisely a
    /// conversion of internal representation — and makes the item occupy the wrong number of character positions
    /// in the receiving area.
    /// <para>The compiler already owned the right answer, in the OTHER direction: the group-sender arm deposits
    /// the pinned representation bytes of exactly these items, through <see cref="PlaceTree.StorageImage"/>'s per-shape
    /// recipes. This is that one codec, so the two arms of the group move cannot answer the same question
    /// differently (feedback_two_arm_dispatch). An alphanumeric or boolean literal, an alphanumeric function value and a
    /// figurative sender keep the operand text: the text IS their representation - GR4's own first sentence names "a literal
    /// OR an elementary item" as the sending side, and §2023:8.3.3.6.4 GR2 sizes a figurative from the receiver. A NUMERIC literal
    /// or function value has no representation to preserve and sends its DIGITS only, through <see cref="CobolNum.GroupDigits"/>
    /// (docs/CONFORMANCE.md D-B4). A value of usage NATIONAL (a national
    /// literal or function) or usage BIT (a boolean function) has a representation of its own, UTF-16BE pairs or packed
    /// bits, that the text is not: see the last arm.</para>
    /// <para>A <c>BoundCurrentRecord</c> also keeps <see cref="OperandCharacters.AsString"/>, which routes it to
    /// <see cref="OperandCharacters.CurrentRecord"/> — the record-area STORAGE image sliced to §2023:13.18.43.4 GR16's byte count,
    /// i.e. this same channel plus the rule only that operand has.</para></summary>
    /// <para>The sender is built as nodes of <paramref name="tree"/>, its characters by <paramref name="chars"/>.</para></summary>
    public static EmitExpr GroupMoveSender(TreeEmission tree, OperandCharacters chars, BoundOperand op, string context) => op switch
    {
        // A MOVE's sending group is a ONE-WAY transfer: its characters go to the receiver and are
        // never read back into it, so a strongly-typed group with a class pointer/object leaf sends its storage
        // image - the leaf's 8 positions (a pointer's storage image) - under §2023:14.9.25.4 GR4.
        BoundFieldOperand f => tree.Places.StorageImage(f.Place, transfer: true, context),
        // ⛔ A NUMERIC LITERAL SENDS ITS DIGITS ONLY (docs/CONFORMANCE.md D-B4).
        // §2023:14.9.25.4 GR4 preserves a sender's internal representation, and a numeric literal has none: the standard does not
        // say what a literal sent to a group stores. Rule 1's precedence for implementor latitude (ISO, then GnuCOBOL) picks
        // GnuCOBOL's, whose literal data is the digits without the sign or the decimal point - the same characters an
        // elementary alphanumeric receiver takes by GR6 a) ("the operational sign is not moved"): MOVE -456 TO G stores 456,
        // as MOVE -456 TO PIC X(3) does. ⛔ A NUMERIC FUNCTION VALUE IS THE SAME SENDER: a function value folded
        // to a literal (FunctionValue) takes this arm, and its unfolded twin the next, so the answer never depends on whether the
        // compiler could fold the call. §2023:15.2 GR4-GR5 give a numeric or integer function "an operational sign" and no usage, and
        // §2023:15.4.1 leaves a returned value's "characteristics and representation" to the implementor under native arithmetic:
        // like a literal it states no representation for GR4 to preserve, so MOVE FUNCTION MIN(N 3) TO G (N = -15) stores 15,
        // not the -15 the operand text carries. The digits rule is CobolNum.GroupDigits, the ONE reader both arms call.
        BoundNumericLiteral lit => tree.Builder.Constant(Str, CobolNum.GroupDigits(lit.Text)),
        BoundComputedOperand { IsNumericFunctionValue: true }
            => tree.Builder.Call(RuntimeRefs.CobolNum.GroupDigits, null, chars.AsString(op, deSign: false)),
        // ⛔ A LITERAL OR FUNCTION VALUE OF USAGE NATIONAL OR BIT IS THE OTHER SENDER WITH A REPRESENTATION OF ITS OWN: a
        // national item sends its UTF-16BE pairs and a usage-bit item its packed bits (the field arm above), so
        // a value of the same usage sends the same bytes. `MOVE FUNCTION BOOLEAN-OF-INTEGER(255 8) TO G` must not deposit the
        // '0'/'1' TEXT (00110001) where a usage-bit sender deposits 11111111, nor `MOVE N"EF" TO G` the two ALPHANUMERIC
        // bytes 'E' 'F' where `MOVE NI TO G` deposits 00 45 00 46. The usage is the ONE reader of an operand's static usage,
        // IntrinsicArgumentRules.StaticUsageOf (§2023:15.2 GR2 "Boolean functions have an implicit usage bit", §2023:15.2 GR3 national
        // functions usage national, §2023:8.3.3.5.4 GR3a a national literal "usage NATIONAL"); a boolean LITERAL is DISPLAY
        // there too - its characters are "boolean character[s], '0' or '1', from the computer's coded character set"
        // (§2023:8.3.3.4.3 SR2) - so it keeps its text (docs/CONFORMANCE.md D-B3). A MOVE's zero-length literal never gets here:
        // §2023:14.9.25.4 GR2/GR3 make it the figurative SPACE / ZERO (MoveClassifier.Sender); at a CALL it is an empty image
        // either way.
        _ => RepresentationOf(tree.Builder, op, chars.AsString(op, deSign: false)),
    };

    /// <summary>The representation of a sender whose characters are <paramref name="text"/>: the UTF-16BE pairs of a national value, the packed bits of a bit value,
    /// else the characters themselves.</summary>
    private static EmitExpr RepresentationOf(EmitBuilder b, BoundOperand op, EmitExpr text) => IntrinsicArgumentRules.StaticUsageOf(op) switch
    {
        Usage.National => b.Call(RuntimeRefs.NationalImage.Bytes, null, text),
        Usage.Bit => b.Call(RuntimeRefs.CobolBits.Pack_String, null, text),
        _ => text,
    };

    private static readonly PrimitiveType Str = new(Primitive.String);

    /// <summary>The codec of <see cref="RepresentationOf"/> as a <c>static</c> lambda <c>__t =&gt; representation</c> of <paramref name="delegateType"/> over the RUN-TIME characters
    /// of an already-evaluated value - a national or boolean function, whose cell a CALL reads back rather than evaluating twice (<c>CobolArgAdapt.WithValueSending</c>) - or
    /// null when the characters are the representation.</summary>
    public static EmitExpr? Converter(EmitBuilder b, BoundOperand op, EmitType delegateType)
    {
        if (!RepresentationDiffersFromText(op)) return null;
        var parameter = b.Stamp(new ParameterDecl("__t", Str, Nullability.Oblivious, null));
        return b.Lambda(null, [parameter], b.Block(b.Return(RepresentationOf(b, op, b.Load(b.ParamAt(0, "__t", Str))))), delegateType, isStatic: true);
    }

    /// <summary>True when an operand place's operand carrier (<see cref="OperandCharacters.AsString"/>'s text, '0'/'1' per boolean position
    /// or one character per national position) is NOT its storage image (<see cref="PlaceTree.StorageImage"/>'s packed bits or
    /// UTF-16BE pairs): an item of USAGE BIT or USAGE NATIONAL (a bit or national group included, §2023:13.18.29.4 GR1b /
    /// GR2 b)), or a reference-modified slice of one - the usage asked of the ONE static-usage reader. The CALL and INVOKE
    /// boundaries ask it to send such an argument to a plain-group formal as GR4's unconverted move.</summary>
    public static bool CarrierDiffersFromStorage(Place p) => RepresentationDiffersFromText(new BoundFieldOperand(p));

    /// <summary>⛔ THE ONE TEST OF WHETHER A SENDER'S OPERAND TEXT IS NOT ITS REPRESENTATION: a value
    /// of USAGE NATIONAL or USAGE BIT - an item, a national literal, a national or boolean function - whose operand text
    /// (<see cref="OperandCharacters.AsString"/>) is one character per position where its representation is UTF-16BE pairs or packed bits. Asked
    /// of the ONE static-usage reader, so <see cref="GroupMoveSender"/>'s last arm, the CALL / INVOKE boundary's
    /// <see cref="CarrierDiffersFromStorage"/> and the argument <c>Sending</c> every Format-1 CALL states
    /// (<see cref="IfDiffers"/>) cannot answer it differently.</summary>
    public static bool RepresentationDiffersFromText(BoundOperand op) =>
        IntrinsicArgumentRules.StaticUsageOf(op) is Usage.National or Usage.Bit;

    /// <summary>The group-move representation (<see cref="GroupMoveSender"/>) of a sender whose operand text is not
    /// it (<see cref="RepresentationDiffersFromText"/>), or null when the text IS the representation. The second alphabet a
    /// CALL argument's <c>MoveSending</c> carries: an activating element that cannot see the formal sends
    /// its characters for an elementary formal and this image for a plain-group formal, which the activated unit chooses.</summary>
    public static EmitExpr? IfDiffers(TreeEmission tree, OperandCharacters chars, BoundOperand op, string context) =>
        RepresentationDiffersFromText(op) ? GroupMoveSender(tree, chars, op, context) : null;
}
