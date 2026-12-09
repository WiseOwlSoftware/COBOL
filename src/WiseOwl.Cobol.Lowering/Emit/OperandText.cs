// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>Renders a bound operand to its C# DISPLAY-image string (used by DISPLAY, MOVE-to-alphanumeric, and
/// string comparisons). A numeric field's image goes through <c>CobolNum.FormatDisplay</c> (sign-aware); an
/// alphanumeric field is its <see cref="Place"/> value. ONE job, the operand's character TEXT (kb/Work PB6285;
/// docs/rearchitecture/DESIGN-architecture-review.md §8.3, census R0-0065): the record-area channel is <see cref="RecordAreaImage"/>'s,
/// the storage-representation codec <see cref="StorageImage"/>'s and DISPLAY's GR1 device form <see cref="DisplayDeviceText"/>'s.</summary>
internal static class OperandText
{
    /// <summary>A bound operand rendered as a C# <see cref="string"/> (its character image). When
    /// <paramref name="deSign"/> is set, a SIGNED numeric operand drops its operational sign (ISO §2023:14.9.25.4 GR6a /
    /// §2023:8.8.4.2.5 — a signed numeric used as / compared against an alphanumeric operand moves the de-signed magnitude
    /// digits, not the zoned/overpunch image). DISPLAY leaves it unset (it shows the sign-aware image).
    /// <paramref name="num"/> is the caller's per-unit expression renderer: an ALPHANUMERIC/NATIONAL-result
    /// intrinsic operand (ISO §2023:15.2 type 1 — the one case that lets MOVE-to-alphanumeric, string comparisons,
    /// and group moves take FUNCTION operands) renders through its INSTANCE intrinsic channel (P7 Step 12 —
    /// the context-free static channel is deleted); deSign is a no-op for it (no operational sign).</summary>
    // The cached operand-visitors render the image with zero per-call allocation; a single cached IsString
    // visitor answers the text-comparison predicate. The generated IBoundOperandVisitor makes both
    // exhaustive (PHASE-07 Step 6f) — a new BoundOperand leaf is a COMPILE error, the loud `_ =>` defaults are gone.
    // The intrinsic-operand case is intercepted at the entry (it needs the PER-UNIT renderer, which the cached
    // static visitors cannot hold); the visitor's computed arm keeps the loud non-intrinsic case.
    // One cached instance per (deSign × SendingRef) pair — both carried on the instance so every call is
    // allocation-free. SendingRef names the §2023:14.6.13.2 EXEMPT CONTEXT of the reads in this operand (see that
    // type): rule 3's float wrap (CobolFloat.Sending, EC-DATA-NOT-FINITE) and rule 2's fixed-point windowed wrap
    // (CobolNum.ParseImageSending / CobolNum.SendingImage, EC-DATA-INCOMPATIBLE) each read their OWN exemption
    // list off it. The table is INDEXED, not a hand-written ladder: a SendingRef member added tomorrow gets its
    // pair by construction rather than by somebody remembering to extend a switch (kb/Work PB230).
    private static readonly AsStringVisitor[] _asString = BuildVisitors();

    /// <summary>One visitor per (<c>deSign</c> × <see cref="SendingRef"/>) pair, indexed by the enum's VALUE.
    /// Written as an explicit fill rather than a <c>SelectMany</c> over <c>GetValues</c> so the contiguity it
    /// needs is CHECKED: a <see cref="SendingRef"/> whose values stopped being <c>0..n-1</c> throws here at type
    /// initialization instead of silently handing one context another's visitor.</summary>
    private static AsStringVisitor[] BuildVisitors()
    {
        var values = Enum.GetValues<SendingRef>();
        var a = new AsStringVisitor[values.Length * 2];
        foreach (var s in values)
        {
            a[(int)s * 2] = new AsStringVisitor(deSign: false, s);
            a[((int)s * 2) + 1] = new AsStringVisitor(deSign: true, s);
        }
        return a;
    }
    private static readonly IsStringVisitor _isString = new();

    private static AsStringVisitor Visitor(bool deSign, SendingRef sending) =>
        _asString[((int)sending * 2) + (deSign ? 1 : 0)];

    /// <param name="characterCategory">The category of the characters the operand's CONTEXT requires, as the
    /// statement's own rule states it (STRING §2023:14.9.43.4 GR2 — identifier-3's usage; UNSTRING §2023:14.9.48.4 GR7 —
    /// identifier-1's category). It is read by the figurative arm alone: ISO §2023:8.3.3.6.4 GR6 — "If the context of the
    /// figurative constant requires national characters, the national program collating sequence is used;
    /// otherwise, the alphanumeric program collating sequence is used" — so National takes a HIGH-VALUE /
    /// LOW-VALUE from the national sequence (kb/Work PB1185), and null (every length-unspecified alphanumeric
    /// context: DISPLAY, STOP, an intrinsic argument) from the alphanumeric one.</param>
    public static string AsString(BoundOperand op, NumericRenderer num, bool deSign = false, SendingRef sending = SendingRef.Normal,
        PicCategory? characterCategory = null) =>
        op is BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } ic }
            ? num.Intrinsics.RenderString(ic)
        // A NUMERIC-result intrinsic in a string context — DISPLAY FUNCTION ORD(C), MOVE FUNCTION MAX(…) TO a
        // PIC X item. §2023:8.4.3.1.2 Format 1 makes a function-identifier an IDENTIFIER, so every "identifier-1"
        // position admits one unless a syntax rule excludes it (§2023:14.9.11.3 SR1 excludes only message-tag, object
        // and pointer), and §2023:15.4 puts the returned value in a temporary elementary data item. Intercepted at the
        // ENTRY beside the string channel because it needs the PER-UNIT renderer, which the cached static
        // visitors cannot hold. Before this, ONLY the compile-time-FOLDED cases worked — a fold turns the call
        // into a numeric literal, which is why FUNCTION LENGTH printed and FUNCTION ORD threw.
        : op is BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } nic }
            ? NumericIntrinsicText(num, nic, deSign)
        // A COUNTER REGISTER — LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER — in a string context (DISPLAY, MOVE to
        // an alphanumeric item, STRING, a relation with an alphanumeric operand). The binder carries it as a computed
        // operand because it is runtime state, but §2023:8.4.3.14.4 GR1 / §2023:8.4.3.15.4 GR1 make it a "temporary unsigned
        // integer data item" of class and category numeric, and §2023:8.4.3.15.3 SR1 admits it "in any context where an
        // integer data item may appear". So its image is an unsigned integer ITEM's: its digits, zero-filled to the
        // digit count of the register's implicit description (AlgebraicRanges.CounterRegisterDigits: LINAGE-COUNTER's
        // PIC 9(d), 10 for LINE-/PAGE-COUNTER's 32-bit binary integer — kb/Work PB1746), exactly the image
        // FieldAsString gives an unsigned integer item of that many digits. Unsigned, so deSign has nothing to drop. These used to
        // reach the visitor's loud computed arm and abort at run time (kb/Work PB1153, PB1199, PB1318).
        : op is BoundComputedOperand { Expr: var reg } && CounterRegisterDigits(reg) is { } regDigits
            ? RuntimeApi.NumFormatUnsignedDisplay(num.Render(reg, ReceiverContext.None).Expr, regDigits)
        // A function-identifier the binder FOLDED into an arithmetic sum — FUNCTION LENGTH / BYTE-LENGTH of a
        // variable-length group is §2023:15.50.4 RV7's fixed-plus-dynamic-leaves sum (kb/Work PB61): still a numeric
        // function's returned value in a string position, rendered in the same item-92 literal form. No general
        // format admits a bare arithmetic expression here, so the only other way to reach this arm is the --permissive
        // coercion of one at a character position of a string function (`TRIM (I2 + 1)`, kb/Work PB4710), whose text is
        // the value's, in the same form (an arithmetic expression is a negation, a power or a binary operation).
        : op is BoundComputedOperand { Expr: BoundBinary or BoundNegate or BoundPower } sum
            ? NumericExprText(num, sum.Expr, deSign)
        // A bare figurative (HIGH-VALUE/LOW-VALUE/SPACE/…) in a DISPLAY/STRING/STOP value position is an
        // alphanumeric value (§2023:8.3.3.6.4 GR1) of one character (GR3b). Materialize it through the declared collating
        // tables so HIGH-/LOW-VALUE is the runtime-collating extreme (§2023:8.3.3.6.4 GR6/GR7), matching the MOVE and
        // relation paths — not the native pin. Intercepted at the ENTRY (like the intrinsic channel) because the
        // AsStringVisitor has no access to the renderer's collating context. WHICH sequence is §2023:8.3.3.6.4 GR6's
        // question, answered by the caller's characterCategory: a national context takes the national sequence,
        // any other the alphanumeric one (kb/Work PB1185 — this arm passed null for every caller, so an UNSTRING
        // delimiter against a national sender took the ALPHANUMERIC sequence's HIGH-/LOW-VALUE and never matched).
        : op is BoundFigurative fig
            ? $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(fig, characterCategory ?? PicCategory.Alphanumeric))}, 1)"
        // A boolean EXPRESSION operand's string is its '0'/'1' image through the ONE boolean renderer (kb/Work PB65
        // — a legal intrinsic argument, §2023:8.4.3.2.3 SR8, and any other string position a boolean expression reaches);
        // intercepted at the ENTRY because the renderer needs the per-unit NumericRenderer (shift counts).
        // …at §2023:8.8.2 GR10's item width when it is the sending operand of a CALL / INVOKE argument's MOVE (AtItemWidth).
        : op is BoundBoolOperand bo
            ? bo.AtItemWidth ? BooleanRenderer.RenderAtItemWidth(bo.Expr, num, sending) : BooleanRenderer.Render(bo.Expr, num, sending)
            : op.Accept(Visitor(deSign, sending));

    /// <summary>⛔ THE CHARACTERS A NUMERIC ITEM HOLDS, for a statement that reads the item "as alphanumeric" or as a temporary
    /// "of the same size" in standard data format characters: a P scaling position "is not counted in the size of the data item"
    /// (§1985:VI.5.9.4 GR8, symbol P), so it is no character of the item. <see cref="AsString"/> is the MOVE's sending image, in
    /// which a P scaling position is a zero counted in the sending size (§1985:VI.6.19.4 GR4), so this cuts the zeros it laid:
    /// the trailing zeros of <c>PIC 99PP</c> holding 1200 and the leading zeros of <c>PIC PP9</c> holding .007, leaving "12" and
    /// "7". Its consumers are the 1985 mixed comparison (through <see cref="AsComparisonTemporary1985"/>), "treated as though it were moved to an elementary alphanumeric data
    /// item of the same size as the numeric data item (in terms of standard data format characters)" (§1985:VI.6.3.1.1.2 GR1;
    /// kb/Work PB5187), and INSPECT, which inspects an unsigned numeric item "as though it had been redefined as alphanumeric"
    /// (§1985:VI.6.18.4 GR3b; kb/Work PB5375). Only an elementary numeric item with P scaling differs from the sending image, so
    /// every other operand is <see cref="AsString"/>'s unchanged. The editions that state the comparison's temporary by the
    /// number of digits in the integer (§2023:8.8.4.2.5) ask <see cref="AsString"/> directly.</summary>
    public static string AsItemCharacters(BoundOperand op, NumericRenderer num, bool deSign, PicCategory? characterCategory = null)
    {
        string text = AsString(op, num, deSign, characterCategory: characterCategory);
        // Only the sending image that drops the sign (deSign) lays the P zeros: opposite a GROUP the image is the item's own
        // storage characters (§1985:VI.6.3.1.1.2 GR2; ConditionRenderer.DropsOperationalSign), which hold no P position.
        if (!deSign || op is not BoundFieldOperand { Place: var p and not RefModPlace }
            || p.Item.Pic is not { Category: PicCategory.Numeric, IsFloat: false, HasPScaling: true } pic)
            return text;
        return pic.TrailingPScaling > 0 ? $"({text})[..{pic.Digits}]" : $"({text})[{pic.LeadingPScaling}..]";
    }

    /// <summary>⛔ THE 1985 COMPARISON TEMPORARY of a numeric operand opposite an elementary nonnumeric one: the operand "treated
    /// as though it were moved to an elementary alphanumeric data item of the same size as the numeric data item (in terms of
    /// standard data format characters)" (§1985:VI.6.3.1.1.2 GR1). The SIZE counts a SIGN SEPARATE item's sign position, which
    /// "is counted in determining the size of the item" (§1985:VI.5.12.4 GR6), as <see cref="DataItem.DisplayTextWidthOf"/>
    /// counts it; the de-signed sending image (<see cref="AsString"/>, the P zeros laid) is moved into that size left-justified,
    /// cut on the right or space-filled, as a move to an alphanumeric item is. So <c>S99PP SIGN SEPARATE</c> holding -1200
    /// (size 3) is "120", the image <c>MOVE</c> stores in a <c>PIC X(3)</c>, and <c>S9(3) SIGN SEPARATE</c> holding 121
    /// (size 4) is "121 ", against which an ALL literal repeats to four positions (§1985:IV.4.2.2.2.3 GRL2.1; kb/Work PB5569).
    /// An item whose size is its digits is <see cref="AsItemCharacters"/>' image (kb/Work PB5187), and INSPECT, which reads
    /// the item's own characters, never this temporary.</summary>
    public static string AsComparisonTemporary1985(BoundOperand op, NumericRenderer num, bool deSign)
    {
        if (!deSign || op is not BoundFieldOperand { Place: var p and not RefModPlace }
            || p.Item.Pic is not { Category: PicCategory.Numeric, IsFloat: false } pic
            || DataItem.DisplayTextWidthOf(pic) == pic.Digits)
            return AsItemCharacters(op, num, deSign);
        int size = DataItem.DisplayTextWidthOf(pic);
        string text = AsString(op, num, deSign);
        // The operand is an integer (a noninteger one is refused, COBOL2532), so its sending image is its digits followed by
        // its trailing P zeros: with one P or more it already fills the size and is cut on the right, else it is space-filled.
        return pic.TrailingPScaling > 0 ? $"({text})[..{size}]" : $"({text}).PadRight({size})";
    }

    /// <summary>Whether a computed operand IS a counter register (LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER), the shape
    /// <see cref="AsString"/> images as an unsigned integer item — the ONE test, so a string-argument visitor that renders a
    /// register asks it here and the Emit layer reads <c>AlgebraicRanges</c> from this class alone (kb/Work PB4766).</summary>
    public static bool IsCounterRegister(BoundComputedOperand op) => CounterRegisterDigits(op.Expr) is not null;

    /// <summary>The digit count of a counter register's implicit description (<c>AlgebraicRanges.CounterRegisterDigits</c>), or null for any other expression: the ONE
    /// reader of it in the Lowering layer, shared by <see cref="AsString"/>'s counter-register arm and the emit tree's DISPLAY of LINAGE-COUNTER (kb/Work PB4766, PB6895).</summary>
    public static int? CounterRegisterDigits(BoundExpr register) => AlgebraicRanges.CounterRegisterDigits(register);

    /// <summary>The text image of a NUMERIC-result intrinsic (DA2), across all three shapes a numeric
    /// intermediate can take. A FLOAT-valued function renders through the same <c>CobolFloat.Display</c> a float
    /// ITEM does (shortest round-trip, §2023:14.9.11.4 GR1 implementor-defined) — the two must agree, since
    /// <c>FUNCTION SQRT(2)</c> and a COMP-2 item holding that value are the same value; an SDIDI intermediate and
    /// an ordinary scaled value share <c>FormatFunctionText</c>. No float SENDING guard here: the value is a
    /// freshly computed temporary, not a stored item that could hold a NaN deposited earlier.
    /// <para>⛔ <see cref="ReceiverContext.None"/>, NEVER the ambient receiver — the same convention
    /// <c>IntrinsicRenderer.ArgNum</c> uses for the string channel. A text context HAS no numeric receiver, and an
    /// intrinsic's landing derives from the receiver (<c>ReceiverContext.FloatLanding</c>), so reading the ambient one made a function's
    /// printed text depend on whatever arithmetic statement happened to run BEFORE it.</para>
    /// <para>⛔ <paramref name="deSign"/> is honoured, because §2023:14.9.25.4 GR6a is a GENERAL rule carrying no
    /// implementor latitude: "If the sending operand is described as being signed numeric, the operational sign is
    /// not moved". The §2023:15.4.1 / §2023:14.9.11.4 GR1 latitude covers the FORM of the text (padding, radix), never
    /// whether the sign travels. So a de-signing caller — MOVE to an alphanumeric/national/edited receiver, a text
    /// relation (§2023:8.8.4.2.5 routes it through the MOVE rules), INSPECT — gets the MAGNITUDE, exactly as a signed
    /// FIELD operand does via <see cref="FieldAsString"/>. Without this, a signed item and a function returning
    /// the same value rendered differently in identical statements.</para></summary>
    private static string NumericIntrinsicText(NumericRenderer num, BoundIntrinsicCall ic, bool deSign) =>
        NumericExprText(num, ic, deSign);

    /// <summary>The item-92 text form of a numeric function-identifier's value, whatever bound shape the binder
    /// left it in — the intrinsic call itself, or a fold's arithmetic sum (<see cref="AsString"/>).</summary>
    private static string NumericExprText(NumericRenderer num, BoundExpr expr, bool deSign)
    {
        // A value on the exact wide intermediate (an exact function over an argument expression past the Int128 carrier,
        // kb/Work PB3953) is kept, and SETTLES here into the text of its every digit (CobolNum.FormatWideFunctionText), so a
        // MOVE to an alphanumeric item sends the value's digits and not its 34-digit image's.
        NumX x = num.Render(expr, ReceiverContext.None, keepWide: true);
        // ⛔ The image is the LITERAL form of the value, so its decimal separator is the evaluating unit's (§2023:12.3.7.4
        // GR14 a — kb/Work PB2507), exactly as the literal operand's image is (BoundNumericLiteral.Image, PB1643).
        // A float result keeps CobolFloat.Display's '.' in both compilers (a PICTURE-less float has no separator rule).
        bool comma = num.UnitDecimalPointIsComma;
        return x.Real ? RuntimeApi.FloatDisplay(x.Expr)
             : x.Dec ? RuntimeApi.DecFunctionText(x.Expr, deSign, comma)
             : x.Wide ? RuntimeApi.WideFunctionText(x.Expr, x.Scale, deSign, comma)
             // A run-time-scaled exact value (kb/Work PB4575: ABS (P + 2.0E0)) settles into the same text of its every digit.
             : x.Exact ? RuntimeApi.ExactFunctionText(x.Expr, deSign, comma)
             : RuntimeApi.NumFormatFunctionText(x.Expr, x.Scale, deSign, comma);
    }

    /// <summary>A data item's character image directly from its <see cref="Place"/> — the num-free entry for
    /// callers that hold a Place (a FIELD can never be an intrinsic operand, so no per-unit renderer is
    /// needed). Same rendering as <see cref="AsString"/> over a field operand.</summary>
    public static string FieldImage(Place p, bool deSign = false, SendingRef sending = SendingRef.Normal) => FieldAsString(p, deSign, sending);

    /// <summary>A fixed-point numeric item's text in DISPLAY's GR1 device form under <c>--numeric-display decimal</c> (kb/Work PB3505):
    /// <see cref="FieldAsString"/> with the device flag set to the unit's decimal-separator mode <paramref name="comma"/>.
    /// <see cref="DisplayDeviceText.Of"/>, the one reader of the option, is its one caller.</summary>
    public static string FieldDeviceImage(Place p, bool comma) => FieldAsString(p, deSign: false, SendingRef.Normal, deviceComma: comma);

    /// <summary>⛔ THE ONE-WAY STRING CHANNEL FOR A READ-ONLY CONSUMER OF A GROUP'S CHARACTERS (kb/Work PB244, PB1901):
    /// <see cref="AsString"/>, except that a strongly-typed group holding a class pointer/object leaf — a legal
    /// operand, the only conforming spelling of such a group being §2023:13.18.60.3 SR14 — reads its STORAGE image, each
    /// such leaf as its 8 positions - a pointer's storage image, an object's reserved placeholder (CONFORMANCE.md A.1 items 56, 214 and 216, D-SLOT), instead of
    /// the Tier-C whole-group refusal. Comparison and read-back keep <see cref="AsString"/>: the placeholder image is
    /// neither injective nor invertible, so only a consumer that reads the characters and never reads them back may
    /// take it — DISPLAY, a MOVE's sending group (<see cref="StorageImage.GroupMoveSender"/>), and an intrinsic
    /// function's string argument (§2023:15.3 type 2 treats a strongly-typed group as alphanumeric; the function returns a
    /// value and never stores into the argument). One rule in one place: DISPLAY used to carry this arm alone, and
    /// <c>FUNCTION UPPER-CASE(G)</c> over such a group compiled clean and aborted at run time (kb/Work PB1901).</summary>
    public static string AsTransferString(BoundOperand op, NumericRenderer num, string context) =>
        // A VARIABLE-LENGTH group has no fixed record window, so none of the group arm below reads it: its image is
        // the one DISPLAY shows - the current-extent image, CONFORMANCE.md A.1 item 57 - through the ONE reader
        // PlaceRenderer.VarGroupOperandImage. DISPLAY and an intrinsic function's string argument both ask this
        // method, so the variable-length group a --permissive build coerces to a function argument (ISO 15.3 admits
        // one only where the function says so - LENGTH and BYTE-LENGTH - and COBOL1627 warns) is that same image,
        // never the Tier-C refusal (kb/Work PB3424).
        op is BoundFieldOperand { Place: var vp } && PlaceRenderer.VarGroupOperandImage(vp, context) is { } varImage
            ? varImage
        : op is BoundFieldOperand { Place: { Item.IsGroup: true, ImageCapable: false, TransferImageCapable: true } tp }
            ? PlaceRenderer.SendingGroupImage(tp, context, transfer: true)
            : AsString(op, num);

    /// <summary>True if an operand is compared as text (an alphanumeric literal, or an alphanumeric/edited/group
    /// field — an alphanumeric group item "has class and category alphanumeric", ISO §2023:8.5.2.1, and §2023:8.8.4.2.1 makes
    /// it "treated as an elementary alphanumeric data item" for comparison; §2023:8.8.4.2.3 SR2 admits it as a relation
    /// operand). ⚠ §8.8.4.1.1 DOES NOT EXIST (kb/Work PB182 — the repo-wide sweep).</summary>
    public static bool IsString(BoundOperand op) => op.Accept(_isString);

    /// <summary>⛔ BYTES ARE NOT TEXT (V59). An image-STORED BINARY/PACKED leaf holds its radix-2 / BCD bytes, and
    /// those bytes are not the item's alphanumeric text: an ELEMENTARY numeric operand used as text is "treated as
    /// though it were moved to an alphanumeric data item" (ISO §2023:14.9.25.4 GR6, and §2023:8.8.4.2.2 for a numeric ↔
    /// nonnumeric comparison), which yields its DIGITS. So decode the stored bytes and re-render the DISPLAY image.
    /// Returns null for every ZONED item — there the stored image IS the text, and passing the window through
    /// verbatim also preserves the incompatible content a group MOVE can legitimately deposit (spaces in a numeric
    /// leaf), which a decode-and-reformat round trip would silently turn into zeros.
    /// <para>A GROUP operand is the opposite case and is handled before this: §2023:8.5.2.1 makes it class and category
    /// alphanumeric over the items' REPRESENTATION, so its text IS the record image, bytes and all.</para>
    /// <para>⛔ EVERY byte form the window can hold decodes here, keyed on the item's own carrier lane — the
    /// decode is the exact inverse of the encode the group codec / REDEFINES backing used, so a WINDOWED leaf
    /// and its NATIVE twin print identical text. §2023:13.18.44.4 GR1 associates the two descriptions with ONE
    /// storage area, so "same value, two descriptions, two different printed images" is never a defensible
    /// answer, whatever latitude §2023:14.9.11.4 GR1 leaves the implementor over the FORM of that text (WiseOwl COBOL's
    /// determination: docs/CONFORMANCE.md Annex A.1 items 56/92). The decode is the ONE windowed reader's,
    /// <c>NumericRenderer.WindowedNum</c> (kb/Work PB6287), whose three lanes are the three carriers a byte-form numeric leaf
    /// can have (the float lane, the UInt128 lane for a 16-byte unsigned window, the signed Int128 lane every other form
    /// rides), so a lane added there reaches this text too; a <see cref="WindowedRead.Content"/> read, so a binary32 window
    /// keeps its own carrier. This method only FORMATS the value it returns.</para></summary>
    private static string? NonTextBytes(Place p, bool deSign, SendingRef sending, bool? deviceComma = null)
    {
        if (p.Item.Pic is not { Category: PicCategory.Numeric } pic
            || pic.ByteForm is NumericByteForm.Zoned or NumericByteForm.None) return null;
        NumX x = NumericRenderer.WindowedNum(PlaceRenderer.Read(p), p.Item, pic, sending, WindowedRead.Content);
        // A FLOAT window (§2023:13.18.60.4 GR13–GR15, the wave-2 pin) renders through the SAME CobolFloat.Display the native
        // float arm of FieldAsString uses, the CobolFloat.Sending guard (EC-DATA-NOT-FINITE, §2023:14.6.13.2 GR3) already applied
        // by the reader unless the caller is an exempt context. deSign is a no-op: §2023:14.9.25.4 GR6a speaks of an item
        // "described as being signed numeric" — a float item has no PICTURE and no operational sign to drop.
        if (x.Real) return RuntimeApi.FloatDisplay(x.Expr);
        // GR6a: an alphanumeric move/compare drops the operational sign — the magnitude digits, never the BinaryMinus form
        // (which is VARIABLE width and would shift a fixed receiver). A UInt128 value (kb/Work R10) formats through the
        // U-named lane, which keeps the full [0, 2^128) range — picked by NAME, never by overload (see CobolNum.FormatDisplayU).
        return deSign
            ? PExpand(x.U ? RuntimeApi.NumFormatUnsignedDisplayU(x.Expr, pic.Digits) : RuntimeApi.NumFormatUnsignedDisplay(x.Expr, pic.Digits), pic)
            : NumericText(x.Expr, p.Item.ProfileName, deviceComma, u: x.U);
    }

    /// <summary>⛔ THE ONE PLACE A FIXED-POINT NUMERIC ITEM'S VALUE BECOMES CHARACTERS FOR A READER, in the form its
    /// consumer asks for (kb/Work PB3505): the digit image <c>CobolNum.FormatDisplay</c> writes — MOVE's, a comparison's,
    /// every character use whose result §2023:14.9.25.4 GR6 fixes — or, when <paramref name="deviceComma"/> is set, DISPLAY's
    /// GR1 device conversion under <c>--numeric-display decimal</c> (<c>CobolNum.DisplayDecimal</c>: the decimal point
    /// at the scale and a signed item's leading sign; the flag is the unit's decimal-separator mode). The flag is
    /// DISPLAY's and nothing else's: <see cref="DisplayDeviceText.Of"/> is the only caller that sets it, through <see cref="FieldDeviceImage"/>.</summary>
    /// <param name="value">A native carrier read, or (device form only) the item's character image — the runtime has
    /// an overload per carrier.</param>
    private static string NumericText(string value, string profile, bool? deviceComma, bool u = false) =>
        deviceComma is { } comma
            ? RuntimeApi.NumDisplayDecimal(value, profile, comma, u)
            : RuntimeApi.NumFormatDisplay(value, profile, u);

    /// <summary>The device form's wrapper for an item whose stored image IS its text (a REDEFINES view, a
    /// reference-modification window, an item stored as its character image): the image passes through to the
    /// runtime, which reads only the sign position and carries the digit positions as stored. The digit-image arm
    /// returns the image itself.</summary>
    private static string ImageText(string image, Place p, bool? deviceComma) =>
        deviceComma is { } comma && p.Item.Pic is { Category: PicCategory.Numeric, IsFloat: false }
            ? RuntimeApi.NumDisplayDecimal(image, p.Item.ProfileName, comma)
            : image;

    /// <summary>
    /// ⛔ THE VERBATIM CHARACTER READ of a place whose STORED IMAGE IS ITS VALUE — checked per ISO §2023:14.6.13.2
    /// for the item's CATEGORY, which is the one thing the three verbatim-return sites in
    /// <see cref="FieldAsString"/> must not each decide for themselves. They used to: the REDEFINES-view return,
    /// the <c>StoreAsImage</c> return and the elementary switch all spelled a bare <c>PlaceRenderer.Read(p)</c>,
    /// and a rule that applies to one CATEGORY across all three of them has no place to live in that shape. It is
    /// written here once (kb/Work PB230).
    /// </summary>
    /// <list type="bullet">
    /// <item>NUMERIC — rule 2, via <c>CobolNum.SendingImage</c>. The window goes on VERBATIM: its stored image
    /// IS its text, and a decode-and-reformat round trip would silently turn the very incompatible content the
    /// rule exists to report into zeros.</item>
    /// <item>BOOLEAN — rule 1, via <c>CobolBool.Sending</c>. The string half of the boolean chokepoint pair
    /// (<c>BooleanRenderer</c>'s <c>BoundBoolRef</c> is the value half): <c>DISPLAY B</c> references a boolean
    /// item's content exactly as <c>COMPUTE R = B</c> does.</item>
    /// <item>Alphanumeric / numeric-edited / national — not subjects of the clause (its rules name a boolean
    /// sending item, a numeric one, and a de-editing MOVE's numeric-edited SENDER, which is the de-edit's own
    /// site and not this text read), so they read RAW.</item>
    /// </list>
    private static string SendingVerbatim(Place p, SendingRef sending) =>
        !sending.FixedPointChecked() ? PlaceRenderer.Read(p)
        : p.Item.Pic?.Category switch
        {
            PicCategory.Numeric => RuntimeApi.NumSendingImage(PlaceRenderer.Read(p), p.Item.ProfileName, true),
            PicCategory.Boolean => RuntimeApi.BoolSending(PlaceRenderer.Read(p)),
            _ => PlaceRenderer.Read(p),
        };

    /// <summary>The verbatim image arm's last step (REDEFINES view, StoreAsImage item): the stored image, and for the sending
    /// image that drops the sign (<paramref name="deSign"/>) the P scaling zeros every other numeric arm lays after
    /// <see cref="PExpand"/> (§2023:14.9.25.4 GR6 a; kb/Work PB5187): an unsigned P-scaled item compared in such a context
    /// kept only its stored digits, so `PIC 99PP` holding 1200 compared as "12" from 2002 on.</summary>
    private static string VerbatimImage(Place p, bool deSign, SendingRef sending, bool? deviceComma)
    {
        string image = ImageText(SendingVerbatim(p, sending), p, deviceComma);
        return deSign && p.Item.Pic is { Category: PicCategory.Numeric, HasPScaling: true } pic ? PExpand(image, pic) : image;
    }

    private static string FieldAsString(Place p, bool deSign = false, SendingRef sending = SendingRef.Normal, bool? deviceComma = null)
    {
        // A reference-modified result is an elementary ALPHANUMERIC item regardless of the underlying item's
        // category (ISO §2023:8.4.3.3.4 GR6) — its Read() is already the character slice (a numeric inner goes through
        // NumericImagePlace), never the numeric format path.
        if (p is RefModPlace) return PlaceRenderer.Read(p);
        // A Tier-B REDEFINES view's Read() is already its character-image window (a string), for a group or an
        // elementary view alike — use it directly (no .AsImage(), no FormatDisplay). EXCEPT for a NUMERIC view
        // whose bytes are not text: every non-zoned byte form (binary / packed / COMP-5 / IEEE float) decodes
        // through NonTextBytes and re-renders its DISPLAY image, so the view prints what its NATIVE twin prints
        // (§2023:13.18.44.4 GR1 — one storage, two descriptions). The zoned case falls through to the window verbatim,
        // and a signed zoned view that is the de-signed source of an alphanumeric move/compare re-emits its
        // magnitude digits (ISO §2023:14.9.25.4 GR6a) exactly as the StoreAsImage branch below does.
        // ⛔ "A Tier-B view's Read() is its character image" IS THE ARM'S PREMISE, so it is asked rather than
        // assumed (kb/Work PB231). It holds for the identity coding, for a BIT window (the boolean carrier) and
        // for a NATIONAL window (the transcoded characters) — and NOT for a SlotWindow, whose read is a managed
        // pointer/object reference and not a string. A SlotWindow member therefore falls THROUGH to the
        // category switch below, where a class-pointer operand meets exactly the same arm its non-cell-backed
        // twin meets: `01 P USAGE POINTER BASED.` and `01 P USAGE POINTER.` must produce the same text for the
        // same statement, whatever that text is. `RedefViewPlace.ReadsCharacterImage` states the premise once.
        if (p is RedefViewPlace { ReadsCharacterImage: true })
            return NonTextBytes(p, deSign, sending, deviceComma) is { } rvBytes ? rvBytes
                : deSign && p.Item.Pic is { Category: PicCategory.Numeric, Signed: true } rvp
                ? PExpand(RuntimeApi.NumDeSignImage(PlaceRenderer.Read(p), p.Item.ProfileName, rvp.Digits, sending.FixedPointChecked()), rvp)
                // The zoned window goes through VERBATIM, checked on the way — see SendingVerbatim.
                : VerbatimImage(p, deSign, sending, deviceComma);
        // A group operand's character image is the generated AsImage(): each string-stored leaf contributes its
        // characters; a DISPLAY leaf its zoned digits; and a BINARY/PACKED leaf ⛔ ITS TRUE BYTES — radix-2
        // two's complement of StorageWidth, or BCD with a trailing sign nibble (V59). Implementor-defined
        // territory (§2023:8.8.4.2.1 + §2023:8.8.4.2.7: an ALPHANUMERIC group is compared as an elementary alphanumeric
        // item, over its REPRESENTATION, and §2023:13.18.60.4 GR4/GR11 leave a binary/packed item's representation,
        // including its sign, to the implementor — DESIGN §14.4 and docs/CONFORMANCE.md items 205–215 are
        // the ONE total definition). A STRONGLY-TYPED group (class = its type-name, §2023:8.5.2.1) may hold the same
        // BINARY/PACKED leaves and reaches this path as a sender (DISPLAY of one shows its BINARY leaf's true
        // bytes), but never as a compare operand: §2023:8.8.4.2.3 SR1 admits only a same-type strong pair, which
        // §2023:8.8.4.2.12 compares element by element (lowered at bind by StrongGroupComparison, kb/Work PB1469), not
        // over this image.
        // ⚠ THIS COMMENT USED TO SAY "its zoned decimal digit image … with a trailing-overpunch sign", which was
        // true of the PRE-V59 image and is now false — the bytes are not digits. Corrected rather than left, since
        // a stale comment describing the old representation is exactly how the two-predicate residue below spread.
        // Only a VARIABLE-LENGTH group or a group with a pointer/object-class leaf has no image and stays loud
        // (kb/Work PB164 + R40 — there is no "Tier-C island" left for a numeric leaf: every numeric usage has a
        // pinned byte form). This is the WRITE / RELEASE / DISPLAY / compare sender path. (A pointer/object-leafed
        // group's ONE-WAY transfer image is served before this by the DISPLAY and MOVE-sender arms — kb/Work PB244;
        // this two-way path keeps refusing it, since compare needs an injective image.)
        // A BIT GROUP operates as an elementary boolean item of PICTURE 1(m) (§2023:13.18.29.4 GR1b; D20/PB79): its
        // operand value is its BIT STRING (the subordinates' boolean positions concatenated), never the packed
        // byte image AsImage yields; a NATIONAL group's operand value IS its character image (GR2b).
        // ⛔ THIS TEST PRECEDES THE OdoGroupPlace ARM, AND THE ORDER IS THE FIX (kb/Work PB173): the ODO early
        // return used to sit above it and steal every bit group with an occurs-depending table into the CHARACTER
        // reader — two different alphabets on one operand (`IF G = B"1100"` compared packed bytes against a boolean
        // literal), and the character-unit extent it then computed was NEGATIVE for a sub-byte element, so the
        // operand rendered as the EMPTY string. `PlaceRenderer.ElementaryAs` is the ONE bit reader and carries the GR8a
        // current-extent arm itself, so the ODO shape is served here rather than routed past.
        // ⛔ THE NATIONAL TWIN, AND IT IS THE SAME DEFECT SHAPE ONE CATEGORY OVER (kb/Work PB327). A national
        // group operates as an elementary NATIONAL item of PICTURE N(m) (§2023:13.18.29.4 GR2b), so its operand value
        // is its m national CHARACTER positions — never AsImage()'s 2m UTF-16BE bytes, which is what AsImage()
        // became when a national leaf was admitted to the byte-addressed record codec.
        // An occurs-depending GROUP operand SENDS only the current-count part (ISO §2023:13.18.38.4 GR8 — "that part of the
        // table area specified by data-name-1 at the start of the operation"); a zero count with no fixed prefix is
        // the zero-length item of §2023:8.5.4. This is the read side of every quadrant (MOVE/compare/INSPECT/STRING/
        // UNSTRING source); the receiving direction split lives at the store sites.
        // All three kinds of group, and the GR8 current-extent arm of each, are THE ONE group value reader's
        // (PlaceRenderer.SendingGroupValue — kb/Work PB178's one-reader law, which BoundaryImageChannelTests holds).
        if (p.Item.IsGroup) return PlaceRenderer.SendingGroupValue(p);
        // ⛔ THE §2023:15.4 TEMPORARY OF A NUMERIC FUNCTION'S RETURNED VALUE IS TEXT IN THE FUNCTION'S OWN FORM — DOC-A.1-92's
        // literal form, exactly as NumericIntrinsicText renders the un-materialized call, so a materialized function
        // (the MOVE multi-receiver hoist, an EVALUATE subject, an INVOKE argument) and the call it froze produce the
        // same characters in a character receiver (kb/Work PB1007 — the wide description's zero-padded digits did not).
        // The separator is the TEMPORARY's own (the materializing unit's, kb/Work PB2507), so a text image of the frozen
        // value spells its radix exactly as the un-materialized call does.
        if (p.Item is { FunctionValueSeparator: { } fvSeparator, Pic: { Category: PicCategory.Numeric, IsFloat: false } fvp })
            return RuntimeApi.NumFormatFunctionText(PlaceRenderer.Read(p), fvp.Scale, deSign, fvSeparator == ',');
        // A numeric-DISPLAY leaf stored as its character image is already a string holding the (sign-aware) image; when
        // it is the de-signed source of an alphanumeric move/compare, decode and re-emit the magnitude digits (GR6a).
        if (p.Item.StoreAsImage)
            return NonTextBytes(p, deSign, sending, deviceComma) is { } siBytes ? siBytes
                : deSign && p.Item.Pic is { Category: PicCategory.Numeric, Signed: true } sip
                ? PExpand(RuntimeApi.NumDeSignImage(PlaceRenderer.Read(p), p.Item.ProfileName, sip.Digits, sending.FixedPointChecked()), sip)
                // The StoreAsImage twin of the RedefViewPlace arm above — same rule, same one reader.
                : VerbatimImage(p, deSign, sending, deviceComma);
        return p.Item.Pic switch
        {
            // ISO §2023:14.9.25.4 GR6a: a signed numeric moved to / compared as an alphanumeric item drops its operational
            // sign — the de-signed magnitude digits (FormatUnsignedDisplay), not the zoned/overpunch image. FormatDisplay
            // already yields these for an unsigned item, so deSign on an unsigned numeric is a no-op.
            // A UInt128-carrier item (kb/Work R10) renders through the U-named lane — picked by name, never by
            // overload (an int constant converts implicitly to both Int128 and UInt128; see CobolNum.FormatDisplayU).
            { IsUnsignedWideBinary: true } pic => deSign
                ? PExpand(RuntimeApi.NumFormatUnsignedDisplayU(PlaceRenderer.Read(p), pic.Digits), pic)
                : NumericText(PlaceRenderer.Read(p), p.Item.ProfileName, deviceComma, u: true),
            { Category: PicCategory.Numeric, IsFloat: false } pic => deSign
                ? PExpand(RuntimeApi.NumFormatUnsignedDisplay(PlaceRenderer.Read(p), pic.Digits), pic)
                : NumericText(PlaceRenderer.Read(p), p.Item.ProfileName, deviceComma),
            // A float item (COMP-1/2/FLOAT-*, D16): DISPLAY renders the algebraic value via CobolFloat.Display
            // (invariant-culture shortest round-trip, §2023:14.9.11.4 GR1 implementor-defined) — never a bare .ToString().
            // The sending read is wrapped in CobolFloat.Sending (raises EC-DATA-NOT-FINITE for NaN/±Inf under checking,
            // §2023:14.6.13.2 GR3) UNLESS this is an exempt context — SendingRef.FloatChecked() false.
            { Category: PicCategory.Numeric } => sending.FloatChecked(p.Item.Pic!)
                ? RuntimeApi.FloatDisplay(RuntimeApi.FloatSending(PlaceRenderer.Read(p)))
                : RuntimeApi.FloatDisplay(PlaceRenderer.Read(p)),
            // ⛔ THE BOOLEAN ARM IS SPLIT OUT, and the reason is the defect this whole change is about: it used to
            // ride the alphanumeric/national arm, and a shared arm cannot carry a rule that applies to only one of
            // its categories. §2023:14.6.13.2 GR1 makes a boolean sending item whose content is not all '0'/'1'
            // EC-DATA-INCOMPATIBLE, and `DISPLAY B` references that content exactly as `COMPUTE R = B` does — this
            // is the STRING half of the boolean chokepoint pair, the twin of BooleanRenderer's numeric-channel half
            // (kb/Work PB230). Fixing one channel and not the other is the two-arm shape, again.
            { Category: PicCategory.Boolean } => SendingVerbatim(p, sending),
            // National items are string-stored (D-N1) — the value IS the character image; an alphanumeric or
            // numeric-edited item is its own storage. None of the three is a subject of §2023:14.6.13.2 (its rules name
            // a BOOLEAN sending item, a NUMERIC one, and a de-editing MOVE's numeric-edited SENDER — the last of
            // which is the de-edit's own site, not this text read).
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited
                or PicCategory.National } => PlaceRenderer.Read(p),
            // ⛔ NO FALL-THROUGH, AND ITS ABSENCE IS THE POINT (kb/Work PB664). The categories that reach here
            // are the four the model gives a MANAGED carrier — data-pointer, program-pointer, function-pointer
            // and object reference — and none of them has a character image: §2023:8.5.2.1 Table 2 puts them in class
            // pointer and class object, and every statement that asks for one is refused at BIND (MOVE
            // §2023:14.9.25.3 SR1 → COBOL0809; DISPLAY §2023:14.9.11.3 SR1 → COBOL1694; INSPECT §2023:14.9.22.3 SR1 and
            // UNSTRING §2023:14.9.48.3 SR2 → COBOL1626/1651; STRING §2023:14.9.43.3 SR1 → COBOL1626; a relation
            // §2023:8.8.4.2.3 SR5 → COBOL0869). This arm used to be `Read(p).ToString()`, which turned that
            // missing screen into TEXT: `MOVE P TO A66` stored the first characters of the CLR carrier's type
            // name, and so did `STRING P …` for a year after the MOVE arm was fixed. A wrong answer is worse
            // than a crash, so the renderer now states the invariant instead of inventing a value.
            _ => throw new InvalidOperationException(
                $"no character image for category {p.Item.Pic?.Category.ToString() ?? "(none)"} on '"
                + $"{p.Item.CobolName ?? "FILLER"}' — a class pointer/object operand must be refused at bind "
                + "(ISO §2023:8.5.2.1 Table 2); reaching the sending-image renderer is a missing syntax-rule screen"),
        };
    }

    /// <summary>The sending character image of a numeric item whose PICTURE has <c>P</c> scaling positions: the Ps
    /// are counted in the sending size and are ZEROS (ISO §2023:13.18.40.4 GR14 symbol P, operations b); §2023:14.9.25.4 GR6a)
    /// — appended for trailing P (a negative scale), prepended for leading P (scale &gt; digit count). The zero
    /// runs are compile-time constants, so they concatenate as literals.</summary>
    private static string PExpand(string digitsExpr, PicInfo pic)
    {
        int trailing = pic.TrailingPScaling;
        int leading = pic.LeadingPScaling;
        if (trailing > 0) return $"({digitsExpr} + \"{new string('0', trailing)}\")";
        if (leading > 0) return $"(\"{new string('0', leading)}\" + {digitsExpr})";
        return digitsExpr;
    }

    /// <summary>A numeric LITERAL's magnitude text — its own characters with the §2023:8.3.3.3.2 rule-2 leading sign
    /// removed, which leaves exactly the "number of digits in the integer" character positions §2023:8.8.4.2.5 asks
    /// for (leading zeros are digits and stay). The literal's own text is otherwise untouched.</summary>
    private static string DeSign(string text) =>
        text.Length > 0 && text[0] is '+' or '-' ? text[1..] : text;

    /// <summary>The operand→DISPLAY-image dispatch (PHASE-07 Step 6f). <paramref name="deSign"/> carried on the
    /// instance so the two cached instances need no per-call allocation. Each Visit is the former <c>AsString</c>
    /// switch arm verbatim.</summary>
    private sealed class AsStringVisitor(bool deSign, SendingRef sending) : IBoundOperandVisitor<string>
    {
        public string Visit(BoundStringLiteral n) => EmitText.CsLiteral(n.Value);
        // ⛔ A SIGNED numeric LITERAL de-signs exactly as a signed numeric ITEM does (kb/Work PB400). §2023:14.9.25.4
        // GR6a — "If the sending operand is described as being signed numeric, the operational sign is not
        // moved" — is a rule about the SENDING VALUE, not about how it was written, and §2023:8.8.4.2.5 routes a text
        // relation through those same MOVE rules, moving the integer operand to an item "of the same length in
        // terms of character positions as the NUMBER OF DIGITS in the integer" — a count the sign is not part of.
        // This arm ignored deSign while the FIELD arm beside it honoured it, so `MOVE WS-S TO WS-X` over
        // PIC S9 VALUE -5 gave "5 " and `MOVE -5 TO WS-X` gave "-5": the same value, two answers, one of them
        // wrong. It went unmeasured for as long as it did because the RELATION half of the arm was unreachable —
        // a signed literal was classified as an arithmetic expression, so it could never arrive here at all.
        // The image is the literal AS WRITTEN: its decimal separator is the program's (BoundNumericLiteral.Image, PB1643).
        public string Visit(BoundNumericLiteral n) => EmitText.CsLiteral(deSign ? DeSign(n.Image) : n.Image);
        public string Visit(BoundFieldOperand n) => FieldAsString(n.Place, deSign, sending);
        // THE CURRENT RECORD (ISO §2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b — kb/Work PB339): the record area's
        // image sliced to the §2023:13.18.43.4 GR16 byte count. deSign is moot (the operand is alphanumeric by
        // designation, never a signed numeric item), and so is the SendingRef exempt context (a record area's
        // image is characters, never a float or windowed fixed-point READ).
        public string Visit(BoundCurrentRecord n) => RecordAreaImage.CurrentRecord(n);
        // A bare figurative is intercepted PCS-aware at AsString's ENTRY (the collating context lives on the
        // renderer, not this visitor); this arm is the unreachable native-pin fallback the visitor interface requires.
        public string Visit(BoundFigurative n) => $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(n, PicCategory.Alphanumeric))}, 1)";   // DISPLAY shows one occurrence (GR3)
        public string Visit(BoundPredefinedNull n) =>
            throw new InvalidOperationException("the predefined NULL reached a character rendering: only a §2023:8.4.3.10.3 SR1 context "
            + "binds it (ExpressionBinder.NullAdmittingOperand), and every such context renders it itself (kb/Work PB1427)");
        public string Visit(BoundAllLiteral n) => EmitText.CsLiteral(n.Literal);                          // length-unspecified: the literal once (GR3c)
        // EVERY intrinsic-result operand is intercepted at AsString's ENTRY (it needs the per-unit INSTANCE
        // renderer — P7 Step 12): alphanumeric/national/boolean through the string channel, numeric through
        // NumericIntrinsicText (DA2), and so is every COUNTER REGISTER (an integer data item by §2023:8.4.3.14.4 GR1 /
        // §2023:8.4.3.15.4 GR1 — kb/Work PB1153/PB1199/PB1318). What reaches this arm is a computed operand that is
        // neither — an arithmetic expression in a string position, which no general format admits, or an
        // index-name, which the §2023:13.18.38.3 SR7 screen refuses in every character slot (R16) — so it stays loud.
        public string Visit(BoundComputedOperand n) =>
            EmitText.LoudValue("string", "computed expression in a string context");
        public string Visit(BoundOperandError n) => EmitText.LoudValue("string", n.Feature);
        // An address-identifier (kb/Work PB1021) is class pointer: the binder admits it only as a relation operand, which
        // ConditionRenderer's pointer arms render, and an INVOKE argument, which OoEmitter renders — never a
        // character or numeric value. Reaching this is a binder hole, so it is LOUD, never a guessed value.
        public string Visit(BoundAddressOperand n) => EmitText.LoudValue("string", "address-identifier as a character operand");
        // A boolean EXPRESSION operand is intercepted at AsString's ENTRY (it needs the per-unit renderer); this
        // cached visitor arm is the unreachable backstop.
        public string Visit(BoundBoolOperand n) => EmitText.LoudValue("string", $"bound operand '{nameof(BoundBoolOperand)}'");
    }

    /// <summary>The "compared as text?" predicate (PHASE-07 Step 6f) — the former <c>IsString</c> switch, with the
    /// four <c>_ => false</c> leaves now explicit.</summary>
    private sealed class IsStringVisitor : IBoundOperandVisitor<bool>
    {
        public bool Visit(BoundStringLiteral n) => true;
        public bool Visit(BoundAllLiteral n) => true;   // ALL "literal" is an alphanumeric figurative
        // ⛔ A REFERENCE-MODIFIED operand's category is its UNIQUE DATA ITEM'S (kb/Work PB5780; RefModPlace.Category, kb/Work
        // PB70): "the categories numeric, numeric edited, and alphanumeric edited are considered class and category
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
        public bool Visit(BoundAddressOperand n) => false;   // class pointer — never string-carried (kb/Work PB1021)
        public bool Visit(BoundBoolOperand n) => false;
    }
}
