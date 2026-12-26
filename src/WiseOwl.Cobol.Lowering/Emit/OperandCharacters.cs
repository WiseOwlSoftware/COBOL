// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE CHARACTERS OF A BOUND OPERAND, AS EMIT-TREE NODES (docs/rearchitecture/DESIGN-architecture-review.md §8.3; DESIGN-emit-tree.md section 4): the one reader of what an
/// operand's characters are, for DISPLAY, MOVE to a character receiver, the text relations, STRING, UNSTRING, INSPECT and an intrinsic function's character argument. ONE job,
/// the operand's character TEXT: the record-area channel is <see cref="RecordAreaImage"/>'s, the storage-representation codec <see cref="PlaceTree.StorageImage"/>'s, and
/// DISPLAY's GR1 device form asks <see cref="DeviceImage"/>. Every place is read through <see cref="PlaceTree"/> and every runtime member named through <c>RuntimeRefs</c>.
/// <list type="bullet">
/// <item>A numeric field's image is its sign-carrying DISPLAY image (<c>CobolNum.FormatDisplay</c>), or with <c>deSign</c> its unsigned magnitude digits: §2023:14.9.25.4 GR6a, "If
/// the sending operand is described as being signed numeric, the operational sign is not moved"; a P scaling position is a zero counted in the sending size (§2023:13.18.40.4
/// GR14, symbol P).</item>
/// <item>An item whose stored image IS its value (a REDEFINES view, an item stored as its image) passes its window on verbatim, checked by §2023:14.6.13.2 for its category; a
/// window of a non-zoned byte form decodes and re-renders, so the view prints what its native twin prints (§2023:13.18.44.4 GR1).</item>
/// <item>A group's characters are its value (<see cref="PlaceTree.SendingGroupValue"/>): an alphanumeric group its record image, a bit group its boolean positions, a national group its
/// national positions (§2023:13.18.29.4 GR1b, GR2b), an occurs-depending group its current extent (§2023:13.18.38.4 GR8).</item>
/// <item>A literal is its characters (a numeric literal as written, its sign dropped under <c>deSign</c>), a figurative constant one occurrence of its fill character in the context's
/// collating sequence (§2023:8.3.3.6.4 GR3b, GR6), an <c>ALL literal</c> its literal once (GR3c).</item>
/// <item>A function's returned value: a character-class function's characters, a numeric function's value in DOC-A.1-92's literal form; a counter register an unsigned integer item
/// of its implicit description's digits (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1); a boolean expression its '0'/'1' image; the current record its record area's image sliced to
/// §2023:13.18.43.4 GR16's byte count.</item>
/// </list>
/// </summary>
internal sealed class OperandCharacters(NumericRenderer num)
{
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly CtorRef StringOfFill = new(Text, [Char, Int]);

    private TreeEmission Tree => num.Context.RequiredTree("an operand's characters");
    private EmitBuilder B => Tree.Builder;
    private PlaceTree Places => Tree.Places;
    private FieldCharacters Fields => new(Tree);
    private NumNodes K => new(B);

    /// <summary>True if an operand is compared as text (an alphanumeric literal, or an alphanumeric, edited, boolean or group field: an alphanumeric group item "has class and category
    /// alphanumeric", §2023:8.5.2.1, and §2023:8.8.4.2.1 treats it as an elementary alphanumeric data item for comparison).</summary>
    public static bool IsString(BoundOperand op) => op.Accept(s_isString);

    private static readonly IsStringVisitor s_isString = new();

    /// <summary>Whether a computed operand IS a counter register (LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER), which <see cref="AsString"/> images as an unsigned integer item.</summary>
    public static bool IsCounterRegister(BoundComputedOperand op) => CounterRegisterDigits(op.Expr) is not null;

    /// <summary>The digit count of a counter register's implicit description (<c>AlgebraicRanges.CounterRegisterDigits</c>), or null for any other expression: the one reader of it
    /// in the Lowering layer.</summary>
    public static int? CounterRegisterDigits(BoundExpr register) => AlgebraicRanges.CounterRegisterDigits(register);

    /// <summary>The characters of <paramref name="op"/>. <paramref name="deSign"/> drops a signed numeric operand's operational sign (§2023:14.9.25.4 GR6a); <paramref name="sending"/>
    /// names the §2023:14.6.13.2 exempt context of the reads; <paramref name="category"/> is the category of the characters the context requires, read by the figurative arm alone
    /// (§2023:8.3.3.6.4 GR6: a national context takes the national program collating sequence's HIGH-VALUE and LOW-VALUE, every other context the alphanumeric one).</summary>
    public EmitExpr AsString(BoundOperand op, bool deSign = false, SendingRef sending = SendingRef.Normal, PicCategory? category = null)
    {
        using var own = Own();
        var b = B;
        return op switch
        {
            BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } call } =>
                num.Intrinsics.RenderStringNode(call),
            // A NUMERIC-result intrinsic in a string context: §2023:8.4.3.1.2 Format 1 makes a function-identifier an identifier, and §2023:15.4 puts the returned value in a
            // temporary elementary data item, shown in DOC-A.1-92's literal form.
            BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } call } => NumericValueText(call, deSign),
            // A counter register is "a temporary unsigned integer data item" (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1): its digits, zero-filled to its description's digit count.
            BoundComputedOperand { Expr: var register } when CounterRegisterDigits(register) is { } digits =>
                Fields.UnsignedDigits(num.Render(register, ReceiverContext.None).Node, digits),
            // A function-identifier the binder folded into an arithmetic sum (FUNCTION LENGTH of a variable-length group, §2023:15.50.4 RV7), or the --permissive coercion of an
            // arithmetic expression at a character position: the value's text, in the same form.
            BoundComputedOperand { Expr: BoundBinary or BoundNegate or BoundPower or BoundHeldValue } sum => NumericValueText(sum.Expr, deSign),
            BoundFigurative f => b.New(StringOfFill, b.Constant(Char, MoveClassifier.FillFor(f, category ?? PicCategory.Alphanumeric)), b.Constant(Int, 1)),
            BoundBoolOperand bo => BooleanRenderer.Node(bo.Expr, num, sending),
            BoundStringLiteral s => b.Constant(Text, s.Value),
            // A signed numeric literal de-signs as a signed numeric item does (§2023:14.9.25.4 GR6a); the image is the literal as written, its separator the program's.
            BoundNumericLiteral n => b.Constant(Text, deSign && n.Image is ['+' or '-', ..] ? n.Image[1..] : n.Image),
            BoundAllLiteral all => b.Constant(Text, all.Literal),
            BoundFieldOperand field => Fields.Of(field.Place, deSign, sending, deviceComma: null),
            BoundCurrentRecord record => CurrentRecord(record),
            BoundPredefinedNull => throw new InvalidOperationException("the predefined NULL reached a character rendering: only a §2023:8.4.3.10.3 SR1 context "
                + "binds it (LiteralOperandBinder.NullAdmittingOperand), and every such context renders it itself (kb/Work PB1427)"),
            // An arithmetic expression in a string position no general format admits, an index-name (refused in every character slot by §2023:13.18.38.3 SR7), an
            // address-identifier (class pointer) and a bind error are refused before emit; reaching one is a binder hole.
            _ => throw new InvalidOperationException($"no character image for the operand {op.GetType().Name}: the binder admits none in a character position (§2023:8.5.2.1 Table 2)"),
        };
    }

    /// <summary>⛔ THE CHARACTERS A NUMERIC ITEM HOLDS, for a statement that reads the item "as alphanumeric" (INSPECT, §1985:VI.6.18.4 GR3b; the 1985 mixed comparison): a P
    /// scaling position "is not counted in the size of the data item" (§1985:VI.5.9.4 GR8), so the zeros <see cref="AsString"/> laid for it are cut. Every other operand is
    /// <see cref="AsString"/>'s.</summary>
    public EmitExpr AsItemCharacters(BoundOperand op, bool deSign, PicCategory? category = null, SendingRef sending = SendingRef.Normal)
    {
        using var own = Own();
        if (!deSign || op is not BoundFieldOperand { Place: var p and not RefModPlace }
            || p.Item.Pic is not { Category: PicCategory.Numeric, IsFloat: false, HasPScaling: true } pic)
            return AsString(op, deSign, sending, category);
        // the zeros a trailing P laid follow the item's digits, and those a leading P laid precede them
        var b = B;
        var text = AsString(op, deSign, sending, category);
        return pic.TrailingPScaling > 0
            ? b.Call(RuntimeRefs.String.Substring_Int32_Int32, text, b.Constant(Int, 0), b.Constant(Int, pic.Digits))
            : b.Call(RuntimeRefs.String.Substring_Int32, text, b.Constant(Int, pic.LeadingPScaling));
    }

    /// <summary>⛔ THE 1985 COMPARISON TEMPORARY of a numeric operand opposite an elementary nonnumeric one, "treated as though it were moved to an elementary alphanumeric data item
    /// of the same size as the numeric data item (in terms of standard data format characters)" (§1985:VI.6.3.1.1.2 GR1): the size counts a SIGN SEPARATE item's sign position
    /// (§1985:VI.5.12.4 GR6), and the de-signed sending image is cut on the right or space-filled to it.</summary>
    public EmitExpr AsComparisonTemporary1985(BoundOperand op, bool deSign)
    {
        using var own = Own();
        if (!deSign || op is not BoundFieldOperand { Place: var p and not RefModPlace }
            || p.Item.Pic is not { Category: PicCategory.Numeric, IsFloat: false } pic
            || DataItemLayout.DisplayTextWidthOf(pic) == pic.Digits)
            return AsItemCharacters(op, deSign);
        int size = DataItemLayout.DisplayTextWidthOf(pic);
        var text = AsString(op, deSign);
        var b = B;
        // The operand is an integer (a noninteger one is refused, COBOL2532): with a trailing P its image fills the size and is cut, else it is space-filled.
        return pic.TrailingPScaling > 0
            ? b.Call(RuntimeRefs.String.Substring_Int32_Int32, text, b.Constant(Int, 0), b.Constant(Int, size))
            : b.Call(RuntimeRefs.String.PadRight, text, b.Constant(Int, size));
    }

    /// <summary>⛔ THE CHARACTER IMAGE OF AN OPERAND OF A CHARACTER COMPARISON (§1985:VI.6.3.1.1.2 GR1, §2023:8.8.4.2.5): the sending image, except at --std 85 where the numeric
    /// operand is the temporary <see cref="AsComparisonTemporary1985"/> states. A numeric literal is its digits whatever <paramref name="deSign"/> says (§1985:IV.4.2.2.2.2 GR4).</summary>
    public EmitExpr AsComparisonString(BoundOperand op, bool deSign, int dialectLevel)
    {
        deSign |= op is BoundNumericLiteral;
        return DialectBehaviors.IsActive(DialectBehavior.NumericComparandIsSizedInDigits, dialectLevel) ? AsString(op, deSign) : AsComparisonTemporary1985(op, deSign);
    }

    /// <summary>The characters of a boolean item <paramref name="p"/>: a bit group's boolean image (<see cref="FieldImage"/>), an elementary boolean item's own read.</summary>
    public EmitExpr BooleanItemRead(Place p)
    {
        using var own = Own();
        return p.Item.IsAsIfElementary ? FieldImage(p) : Places.Read(p);
    }

    /// <summary>⛔ THE ONE-WAY CHARACTERS OF A READ-ONLY CONSUMER (DISPLAY, a MOVE's sending group, an intrinsic function's string argument): <see cref="AsString"/>, except that a
    /// variable-length group is its current-extent image (DOC-A.1-57) and a strongly-typed group with a class pointer or object leaf its storage image, each such leaf its 8
    /// positions (DOC-A.1-56, D-SLOT). Comparison and read-back keep <see cref="AsString"/>: that image is neither injective nor invertible.</summary>
    public EmitExpr AsTransferString(BoundOperand op, string context)
    {
        using var own = Own();
        return op switch
        {
            BoundFieldOperand { Place: var vp } when PlaceFacts.IsVarGroupOperand(vp) => Places.CurrentImage(vp, transfer: true, context),
            BoundFieldOperand { Place: { Item.IsGroup: true, ImageCapable: false, TransferImageCapable: true } tp } => Places.SendingGroupImage(tp, transfer: true, context),
            _ => AsString(op),
        };
    }

    /// <summary>A data item's characters, <see cref="AsString"/> over a field.</summary>
    public EmitExpr FieldImage(Place p, bool deSign = false, SendingRef sending = SendingRef.Normal) => Fields.Of(p, deSign, sending, deviceComma: null);

    /// <summary>The place family's scope around the nodes an operand's characters are (EmitBuilder: a renderer that makes another family's decision opens that family's scope).</summary>
    private EmitBuilder.FamilyScope Own() => B.Family(EmitFamily.PlaceAccess);

    /// <summary>⛔ DISPLAY'S GR1 DEVICE FORM of one operand (§2023:14.9.11.4 GR1 — "Any conversion of data required between literal-1 or the data item referenced by identifier-1 and
    /// the device is defined by the implementor"; DOC-A.1-56): under <see cref="NumericDisplayForm.Decimal"/> a fixed-point elementary item shows its value with the decimal point
    /// at its scale and a signed item's leading sign (<c>CobolNum.DisplayDecimal</c>, in the program's decimal separator), and a numeric function's returned value the temporary its
    /// function describes (<see cref="FunctionDeviceText"/>, DOC-A.1-92). Every other operand, and every operand under <see cref="NumericDisplayForm.Digits"/>, is
    /// <see cref="AsTransferString"/>'s. DISPLAY is the one statement that asks.</summary>
    public EmitExpr DeviceImage(BoundOperand op, NumericDisplayForm form, string context)
    {
        using var own = Own();
        if (form is NumericDisplayForm.Decimal)
        {
            if (op is BoundFieldOperand { Place: { Item.IsGroup: false, Item.Pic: { Category: PicCategory.Numeric, IsFloat: false } } place and not RefModPlace })
                return Fields.Of(place, deSign: false, SendingRef.Normal, deviceComma: num.UnitDecimalPointIsComma);
            if (FunctionDeviceText.Node(op, num) is { } function) return function;
        }
        return AsTransferString(op, context);
    }

    /// <summary>The item-92 text of a numeric function-identifier's value, whatever shape the binder left it in (the call, or a fold's arithmetic sum). A value on the exact wide
    /// intermediate settles here into the text of its every digit; the separator is the evaluating unit's (§2023:12.3.7.4 GR14a), as a literal operand's is; a binary64 result keeps
    /// <c>CobolFloat.Display</c>'s form. <paramref name="deSign"/> is honoured (§2023:14.9.25.4 GR6a carries no implementor latitude).</summary>
    private EmitExpr NumericValueText(BoundExpr expr, bool deSign)
    {
        var b = B;
        NumX x = num.Render(expr, ReceiverContext.None, keepWide: true);
        var sign = b.Constant(Bool, deSign);
        var comma = b.Constant(Bool, num.UnitDecimalPointIsComma);
        if (x.Real) return K.FloatDisplay(x.Node);
        if (x.Dec) return b.Call(RuntimeRefs.CobolDec.ToFunctionText, x.Node, sign, comma);
        if (x.Wide) return b.Call(RuntimeRefs.CobolNum.FormatWideFunctionText, null, x.Node, b.Constant(Int, x.Scale), sign, comma);
        if (x.Exact) return b.Call(RuntimeRefs.CobolNum.FormatExactFunctionText, null, x.Node, sign, comma);
        return b.Call(RuntimeRefs.CobolNum.FormatFunctionText, null, K.W(x.Node), b.Constant(Int, x.Scale), sign, comma);
    }

    /// <summary>THE CURRENT RECORD's character image — the sending operand of a <c>READ … INTO</c> /
    /// <c>RETURN … INTO</c> implicit MOVE (ISO §2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b: the record area's image
    /// (through THE ONE record-area channel, <see cref="RecordAreaImage.Expr"/>) sliced to the §2023:13.18.43.4 GR16 byte count. The slice starts at
    /// position 1 because the record occupies the leading positions of the area; the area's remaining positions
    /// are padding, and sending them would send positions that are not part of the record. The area is read WHOLE (<see cref="AreaUse.Whole"/>): the positions that
    /// participate are fixed by §1985:VII.3.8.4 GR12 alone, so an OCCURS DEPENDING item of the area's first record description
    /// does not cut the sender short.
    /// <para>ZERO IS A LEGAL LENGTH here and must not raise EC-BOUND-REF-MOD: GR16's closing sentence is "If the
    /// number of bytes determined as above is zero, the record is a zero-length item", and §2023:14.9.25.4 GR1/GR2
    /// then space-fill the receiver — which is exactly what a zero-length window moves. It is an image WINDOW
    /// (<c>CobolString.Window</c>), not a reference modification the program wrote, so no range
    /// violation exists to raise.</para>
    /// <para>⛔ WHERE THE RECORD CLAUSE SIZES THE RECORD LARGER THAN EVERY DESCRIPTION
    /// (<see cref="FileModel.RecordClauseExceedsDescriptions"/>) the record area holds only the
    /// description-wide leading part of the record, so the image is the CONNECTOR's current record, which the READ made
    /// available at its own length (<c>CobolFile.CurrentRecord</c>; the sort store's returned image for a RETURN): the
    /// record §2023:13.18.43.4 GR6/GR7 sizes and GR16 counts.</para></summary>
    public EmitExpr CurrentRecord(BoundCurrentRecord n)
    {
        using var own = Own();
        var b = B;
        var key = UseTierEmitter.FileKey(b, n.File, Tree.Self);
        EmitExpr area = n.File.RecordClauseExceedsDescriptions
            ? b.Call(n.File.IsSortMerge ? RuntimeRefs.CobolSort.LastReturnedImage : RuntimeRefs.CobolFile.CurrentRecord, null, key)
            : RecordAreaImage.Expr(Tree, n.Area, use: AreaUse.Whole);
        return b.Call(RuntimeRefs.CobolString.Window, null, area, b.Constant(Int, 1), CurrentRecordLength(n));
    }

    /// <summary>§2023:13.18.43.4 GR16's byte count of the current record, an <c>int</c>: GR16 a) the content of data-name-1 when it is specified, GR16 b) the length the READ or RETURN
    /// just made available otherwise (<c>CobolFile.LastReadLength</c>, <c>CobolSort.LastReturnedLength</c>).</summary>
    public EmitExpr CurrentRecordLength(BoundCurrentRecord n)
    {
        using var own = Own();
        var b = B;
        if (n.Depending is { } depending) return K.HostInt32(Places.CountRead(depending));
        var key = UseTierEmitter.FileKey(b, n.File, Tree.Self);
        return n.File.IsSortMerge
            ? b.Call(RuntimeRefs.CobolSort.LastReturnedLength, null, key)
            : b.Call(RuntimeRefs.CobolFile.LastReadLength, null, key);
    }

    /// <summary>The "compared as text?" predicate (PHASE-07 Step 6f) — the former <c>IsString</c> switch, with the
    /// four <c>_ => false</c> leaves now explicit.</summary>
    private sealed class IsStringVisitor : IBoundOperandVisitor<bool>
    {
        public bool Visit(BoundStringLiteral n) => true;
        public bool Visit(BoundAllLiteral n) => true;   // ALL "literal" is an alphanumeric figurative
        // ⛔ A REFERENCE-MODIFIED operand's category is its UNIQUE DATA ITEM'S (RefModPlace.Category):
        // "the categories numeric, numeric edited, and alphanumeric edited are considered class and category
        // alphanumeric" (§1985:IV.4.3.8.4.4 GR5; §2023:8.4.3.3.4 GR6), so `N3 (1:3) = 5` compares characters, never the
        // inner numeric item's value.
        public bool Visit(BoundFieldOperand n) => n.Place is RefModPlace rm
            ? IsTextCategory(rm.Category)
            : n.Place.Item.IsGroup || n.Place.Item.Pic?.Category is { } c && IsTextCategory(c);
        private static bool IsTextCategory(PicCategory c) =>
            c is PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National or PicCategory.Boolean;
        // The current record is an ALPHANUMERIC value — §2023:14.9.30.4 GR4b calls the implied move "an
        // alphanumeric group move" and §2023:13.18.43.4 GR16 counts its size in BYTES.
        public bool Visit(BoundCurrentRecord n) => true;
        // An intrinsic result compares by its §2023:15.2 function type: alphanumeric functions are class/category
        // alphanumeric (IF107A's `IF FUNCTION CURRENT-DATE >= TEMP1` is a STRING comparison); a boolean
        // function's '0'/'1' image compares as text likewise (§2023:8.8.4.3 over the D-B1 substrate);
        // numeric/integer functions stay numeric operands. A computed operand that is NOT an intrinsic is not text.
        public bool Visit(BoundComputedOperand n) =>
            n.Expr is BoundIntrinsicCall ic
                && ic.ResultCategory is PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean;
        public bool Visit(BoundFigurative n) => false;
        public bool Visit(BoundPredefinedNull n) => false;   // an identifier of class pointer / object, never a string
        public bool Visit(BoundNumericLiteral n) => false;
        public bool Visit(BoundOperandError n) => false;
        public bool Visit(BoundAddressOperand n) => false;   // class pointer — never string-carried
        public bool Visit(BoundBoolOperand n) => true;   // its '0'/'1' positions: a boolean relation compares them by value (§2023:8.8.4.2.8)
    }
}
