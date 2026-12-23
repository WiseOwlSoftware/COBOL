// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// ⛔ <b>THE ONE MATERIALIZATION OF A SENDING VALUE</b>.
///
/// <para><b>The rule, in two verbs.</b> ISO §2023:14.9.25.4 GR1 (MOVE): "If identifier-1 is reference-modified,
/// subscripted, or is a function-identifier, the reference modifier, subscript, or function-identifier is
/// evaluated only once, immediately before data is moved to the first of the receiving operands", and the rule
/// then writes the required shape out as an EQUIVALENCE — <c>MOVE a (b) TO b, c (b)</c> is "equivalent to:
/// MOVE a (b) TO temp / MOVE temp TO b / MOVE temp to c (b) … where 'temp' is an intermediate result item
/// provided by the implementor". ISO §2023:14.9.13.4 GR3 (EVALUATE): "At the beginning of the execution of the
/// EVALUATE statement, each selection subject is evaluated and assigned a value, a range of values, or a truth
/// value". Both sentences say ONE thing: <b>the sending value is materialized, once, before it is used.</b></para>
///
/// <para><b>Why it is a mechanism and not two edits (CLAUDE.md rule 5).</b> Before this, neither verb had
/// anywhere to PUT a value, so each re-ran the source EXPRESSION at every place it needed one — MOVE once per
/// receiver (<c>MoveEmitter.Emit</c>'s per-target loop re-rendered <c>BoundMove.Source</c> in all four
/// <c>MoveKind</c> arms), EVALUATE once per selection pair and TWICE per THRU arm. The two defects had one
/// cause, and the repair is the missing noun: an intermediate result item. Every future verb with one sender
/// and many uses (<c>SET … TO</c>, <c>ADD … TO</c>, <c>STRING … INTO</c>) asks this class for one rather than
/// growing its own hoist.</para>
///
/// <para><b>The item's description is the OPERAND's own</b>, so the store into it is an identity move and the
/// equivalence is exact rather than approximate:</para>
/// <list type="bullet">
///   <item><b>A data item</b> (<see cref="BoundFieldOperand"/> over an undecorated place,
///     <see cref="BoundCurrentRecord"/>) — the item's description, cloned. <c>CompilerTemps.Create</c>
///     copies the PICTURE and the description clauses at the root and deep-clones a group's subtree, and it does
///     NOT copy the root's OCCURS, which is exactly right: the sender <c>a (b)</c> is ONE OCCURRENCE, and the
///     temp holds one occurrence's value.</item>
///   <item><b>A reference-modified data item</b> — §2023:8.4.3.3.4 GR6's "unique data item", which "has the same
///     class, category, and usage as that defined for identifier-1" with the three lettered exceptions
///     (<see cref="RefModPlace.Category"/> is the ONE reader of that rule). Its LENGTH is a run-time value, so
///     the temp is a RUN-TIME-LENGTH item — see below.</item>
///   <item><b>A function-identifier</b> — §2023:15.4: "The evaluation of a function produces a returned value in a
///     temporary elementary data item", and §2023:15.4.1: "When native arithmetic is in effect, the characteristics
///     and representation of the returned value are defined by the implementor". A NUMERIC result lands in an
///     item DESCRIBED FOR ITS VALUE AND ITS RECEIVERS (<see cref="IntermediatePic"/>) — a binary64
///     for the float family, the widest receiver's fixed-point description otherwise — and never in the fixed
///     S9(21)V9(9) of <see cref="FunctionValuePic"/>, the nominal returned-value item whose extremes
///     IN-ARITHMETIC-RANGE reads: that would cut a receiver's fraction digits past 9 off a value `MOVE FUNCTION PI TO Q1`
///     keeps. An alphanumeric / national / boolean result has a
///     run-time length and lands in a run-time-length item.</item>
/// </list>
///
/// <para><b>The run-time-length carrier</b> is a dynamic-length elementary item (§2023:8.5.1.10), because
/// §2023:8.5.1.10.4 states precisely the property the intermediate needs: "A dynamic-length elementary item that is
/// used as a sending operand or is reference-modified is treated as a fixed-length data item whose length is
/// the dynamic-length elementary item's current length." ⚠ §2023:8.5.1.10.1's "may be category alphanumeric or
/// national" constrains what a programmer may DECLARE with the §2023:13.18.19 DYNAMIC LENGTH clause; this item is
/// not declared by anyone — it is §2023:14.9.25.4 GR1's "intermediate result item provided by the implementor" and
/// §2023:15.4.1's implementor-defined representation — so a BOOLEAN slice's carrier keeps category boolean and the
/// emitter's category-aware store still sees the right class.</para>
///
/// <para><b>What is NOT materialized, and why each is a decision rather than an omission:</b></para>
/// <list type="bullet">
///   <item>A <b>literal</b> or <b>figurative constant</b> — GR1's antecedent names only a reference-modified,
///     subscripted or function-identifier operand, a literal's value cannot change, and a figurative /
///     <c>ALL "literal"</c> operand has NO description of its own to clone: §2023:8.3.3.6.4 GR2 sizes it from THE
///     RECEIVER, so materializing it at one receiver's width would corrupt the others.</item>
///   <item>A <b>variable-length group</b> (§2023:8.5.1.12 — one with a dynamic-length elementary item or a
///     dynamic-capacity table beneath it) — the clone carries neither the member's current length nor the
///     table's capacity, so its extent would be a DIFFERENT number from the sender's rather than a frozen copy
///     of it. That is the one shape of GR1's "The length of the data item referenced by identifier-1 is
///     evaluated only once" this mechanism does not discharge, and it is recorded as the residual on row
///     GR-14.9.25.4-1 rather than silently claimed. ⭐ An <c>OCCURS … DEPENDING ON</c> group IS discharged:
///     its control value is an ordinary data item, so <see cref="FreezeOdoExtent"/> mints a second intermediate
///     for it and points the clone's OCCURS at that.</item>
///   <item>A <b>boolean expression</b> or an <b>error operand</b> — neither is a §2023:14.9.25 sending operand this
///     path can reach with more than one use (a boolean-expression sender is COMPUTE Format 2's channel), and
///     an error operand was already diagnosed.</item>
/// </list>
/// </summary>
internal sealed class SendingValueTemp(BinderContext ctx)
{
    /// <summary>The §2023:15.4 temporary's description for a NUMERIC function-identifier value (a function-bearing
    /// subscript's temporary is a different item — <c>StatementBinder.SegmentTempPic</c>, the saturated integer
    /// POSITION). §2023:15.4.1: "When native arithmetic is in effect, the
    /// characteristics and representation of the returned value are defined by the implementor."
    /// <para>21 integer digits × 9 fraction digits — 30 total, so the item takes the <c>Int128</c> wide tier
    /// (<c>PicInfo.IsWide</c>, &gt;18 digits) and no function value a program can consume overflows it; the
    /// fraction is carried because a scale-0 temp would TRUNCATE, turning a legal non-integer result into a
    /// different value. 9 is also the working scale an intrinsic renders at when no receiver widens it
    /// (<c>ReceiverContext</c>).</para>
    /// <para>⛔ IT IS THE NOMINAL RETURNED-VALUE ITEM (DOC-A.1-92: the extremes IN-ARITHMETIC-RANGE tests) AND NEITHER THE
    /// TEMPORARY <c>FUNCTION LENGTH</c> MEASURES NOR THE INTERMEDIATE THAT CARRIES A VALUE TO ITS RECEIVERS. The temporary
    /// whose size LENGTH answers is the one DISPLAY shows, <c>FunctionValueField</c>, whose description follows the function
    /// and its value, so no one item's extremes exist and the class condition reads this nominal one. The
    /// intermediate is described for the value and its receivers (<see cref="IntermediatePic"/>), because a
    /// receiver of more than 9 fraction digits is owed the digits a single-receiver MOVE stores.</para>
    /// <para>⛔ ITS USAGE DISPLAY IS THE IMPLEMENTOR'S REPRESENTATION, NEVER A §2023:15.2 DESCRIPTION
    /// (docs/CONFORMANCE.md D-FNUSE). §2023:15.4.1 leaves "the characteristics and representation of the returned value" to
    /// the implementor and §2023:15.2 4), 5) and 6) state no usage for a numeric, integer or index function's item; the
    /// representation here only gives that nominal item its digit capacity (DOC-A.1-92). The question
    /// "described … as usage display or national" that §2023:8.8.4.2.5, §2023:14.9.43.3 SR1 and §2023:14.9.22.3 SR2 ask is asked of the
    /// operand AS WRITTEN, through <c>IntrinsicSig.ImplicitUsageOf</c> (<see cref="IntrinsicArgumentRules.FunctionIsNotDisplayOrNational"/>),
    /// and no admission rule reads this description.</para></summary>
    internal static readonly PicInfo FunctionValuePic =
        new(PicCategory.Numeric, Usage.Display, Length: ReturnedIntegerDigits + ReturnedFractionDigits,
            Digits: ReturnedIntegerDigits + ReturnedFractionDigits, Scale: ReturnedFractionDigits, Signed: true);

    /// <summary>The integer digits of <see cref="FunctionValuePic"/>.</summary>
    private const int ReturnedIntegerDigits = 21;

    /// <summary>The fraction digits of <see cref="FunctionValuePic"/>.</summary>
    private const int ReturnedFractionDigits = 9;

    /// <summary>The §2023:15.4 temporary's description for an INTEGER function's returned value (§2023:15.2 GR5 — "no
    /// digits to the right of the decimal point"): the same 30-digit wide tier as <see cref="FunctionValuePic"/>,
    /// at scale 0, so the temporary's literal-form text image (DOC-A.1-92) is the integer the function renders
    /// directly, with no fraction digits.</summary>
    internal static readonly PicInfo IntegerFunctionValuePic =
        new(PicCategory.Numeric, Usage.Display, Length: 30, Digits: 30, Scale: 0, Signed: true);

    /// <summary>How a materialized value is going to be read — the one fact, besides the function itself, that
    /// decides the description of a NUMERIC function's intermediate (<see cref="IntermediatePic"/>). The default is a
    /// VALUE operand (an EVALUATE subject, a frozen function argument).</summary>
    /// <param name="Receivers">The items the value is about to be moved to (the MOVE's receiving operands), or null.</param>
    /// <param name="AsText">True when the value will be read as TEXT in a character formal (an INVOKE argument), the one
    /// consumer whose characters come from the intermediate's own scale (DOC-A.1-92).</param>
    internal readonly record struct ValueUse(IReadOnlyList<Place>? Receivers = null, bool AsText = false)
    {
        /// <summary>The value is moved to <paramref name="receivers"/> (§2023:14.9.25.4 GR1).</summary>
        public static ValueUse MovedTo(IReadOnlyList<Place> receivers) => new(receivers);

        /// <summary>The value is passed to a character formal and read as its literal-form text.</summary>
        public static readonly ValueUse Text = new(null, AsText: true);
    }

    /// <summary>The intermediate result item of a NUMERIC function whose value is a binary64: a COMP-2 item, the SAME
    /// carrier the float family's returned value has wherever no fixed-point scale governs the render
    /// (<c>ReceiverContext.FloatLanding</c>), so a store into it and a store from it lose nothing the function's own
    /// value did not. USAGE FLOAT-LONG is "held in a floating-point format suitable for the machine" (§2023:13.18.60.4 GR13);
    /// this compiler's format is the IEEE binary64 that GR15's FLOAT-BINARY-64 names.</summary>
    internal static readonly PicInfo Binary64ReturnedValuePic = PicInfo.FloatItem(Usage.FloatLong);

    /// <summary>⛔ THE ONE DESCRIPTION OF THE INTERMEDIATE RESULT ITEM THAT HOLDS A NUMERIC FUNCTION'S VALUE FOR ITS
    /// USES. It is a different item from the nominal returned-value item
    /// IN-ARITHMETIC-RANGE asks about (<see cref="FunctionValuePic"/>, DOC-A.1-92's S9(21)V9(9)): §2023:14.9.25.4 GR1's
    /// equivalence — "MOVE a TO temp / MOVE temp TO b / MOVE temp TO c" — makes the intermediate an item "provided by
    /// the implementor" whose job is to hand EVERY receiver the value `MOVE a TO that receiver` would, and §2023:15.4.1's
    /// "the returned value is the same for all instances of a given function" forbids a function's value depending
    /// on how many receivers its MOVE names. The scale-9 description did exactly that: `MOVE FUNCTION PI TO Q1 Q2`
    /// (PIC 9V9(15)) stored 3.141592653000000 where `MOVE FUNCTION PI TO Q3` stores 3.141592653589793.
    /// <para>The carrier follows the value, in the order the renderer chooses it:</para>
    /// <list type="number">
    ///   <item>an INTEGER function (§2023:15.2 GR5) read as TEXT — <see cref="IntegerFunctionValuePic"/> (its image is
    ///     DOC-A.1-92's);</item>
    ///   <item>a function the renderer returns as a BINARY64 (<see cref="FunctionValueLane.ReturnsBinary64"/>, asked of
    ///     the call and its ARGUMENTS' carriers — a floating-point literal argument takes a function with an SDIDI body
    ///     off the float lane, a binary64 argument puts any numeric-argument function onto it) —
    ///     <see cref="Binary64ReturnedValuePic"/>, so the store into the intermediate quantizes NOTHING and each
    ///     receiver's own transfer (the ONE float landing) quantizes once, at ITS scale;</item>
    ///   <item>any function whose every receiver is a floating-point item of ONE binary format
    ///     (<see cref="SharedFloatFormatPic"/>) — an item of that format, so the store into it is the one conversion each
    ///     receiver's single-receiver MOVE makes; a binary32 set never takes a binary64, which would round an exact value
    ///     twice;</item>
    ///   <item>any function whose every receiver is a numeric or numeric-edited item and at least one floating-point — a
    ///     floating-point numeric-edited item, a binary32 beside a binary64, a floating-point item beside a fixed-point
    ///     one (<see cref="FloatingPointNumericSet"/>) — the 36-digit decimal floating-point
    ///     <see cref="WidestFloatEditedPic"/>: no binary format converts once
    ///     for every such receiver, and no fixed-point window holds a floating-point receiver's range.
    ///     ⛔ AN INTEGER FUNCTION IS ASKED ALL THREE OF THESE BEFORE ITS SCALE-0 ITEM:
    ///     §2023:15.2 GR5 fixes the value's type, never its magnitude, so INTEGER of a COMP-2 holding 1.5E50
    ///     (<c>FloorReal</c>, a binary64) or INTEGER(1.5E40) into COMP-2 receivers is a 41- or 51-digit integer no
    ///     38-digit fixed item holds, and the integer item would store 9.99906754673275E+37 (or 0) where `MOVE … TO C3`
    ///     stores the value whole;</item>
    ///   <item>any other INTEGER function — <see cref="IntegerIntermediatePic"/>, the carrier's whole width at scale 0;</item>
    ///   <item>otherwise a fixed-point item described by the receivers (<see cref="ShapedPic"/>, the 36-digit decimal
    ///     item when every receiver is fixed-point and their digits pass the carrier), or, when no
    ///     receiver is known (an EVALUATE subject, an argument frozen for §2023:8.4.3.2.4 GR2's order),
    ///     <see cref="ValueOperandPicOf"/> — the item an arithmetic expression's own extent describes
    ///     (<see cref="ExpressionExtent"/>), else <see cref="ValueOperandPic"/>.</item>
    /// </list></summary>
    private PicInfo IntermediatePic(BoundOperand c, ValueUse use)
    {
        bool integer = IntrinsicResultType.IsIntegerOperand(c);
        if (integer && use.AsText) return IntegerFunctionValuePic;
        var receivers = use.Receivers;
        if (ReturnsBinary64Value(c)) return Binary64ReturnedValuePic;
        if (SharedFloatFormatPic(receivers) is { } floatPic) return floatPic;
        if (FloatingPointNumericSet(receivers)) return WidestFloatEditedPic();
        if (integer) return IntegerIntermediatePic;
        if (receivers is { Count: > 0 }) return ShapedPic(receivers);
        return use.AsText ? FunctionValuePic : ValueOperandPicOf(c);
    }

    /// <summary>⛔ THE INTERMEDIATE OF A VALUE NO RECEIVER BOUNDS, DESCRIBED FOR THE VALUE (an EVALUATE subject, a frozen
    /// function argument). A computed operand that is an ARITHMETIC EXPRESSION whose value
    /// <see cref="ExpressionExtent"/> bounds is held in the fixed-point item that bound describes, so the intermediate
    /// compares and passes on the very number the un-hoisted expression yields (§2023:14.9.13.4 GR3c) assigns the subject "a
    /// numeric value according to the rules for evaluating an arithmetic expression" and GR4 a) 6. compares THAT):
    /// `EVALUATE BIG * BIG WHEN BIG * BIG` over PIC 9(18) would take WHEN OTHER through <see cref="ValueOperandPic"/>, which
    /// keeps 21 of the product's 36 integer digits.
    /// <para>⛔ THE BOUND IS AN UPPER BOUND, NEVER THE VALUE, SO AN EXTENT PAST THE <c>Int128</c> CARRIER'S
    /// <see cref="PicInfo.ScaledCarrierDigits"/> IS STILL HELD: the expression is
    /// frozen because a later part of the statement may change an operand (GR3 "evaluated at the beginning"; §2023:8.4.3.2.4
    /// GR2 for a frozen function argument), and leaving it un-hoisted would re-read the changed operand, where the
    /// S9(21)V9(17) item holds every value that fits. When the bound's integer and fraction digits together
    /// pass the carrier, the item is a SUPERSET OF THAT ITEM ON BOTH AXES: the integer digits keep priority up to the bound (the order <see cref="ShapedPic"/> and
    /// <c>ReceiverContext.WorkingScale</c> keep) but never below the 17 fraction digits that item holds, and the
    /// fraction takes what the integer part leaves — so <c>PIC 9V9(19)</c> times <c>PIC 9V9(19)</c> (bound 2 + 38) is
    /// S9(2)V9(36) and holds 12 whole, where cutting the integer part to keep all 38 fraction digits would hold 2. A value
    /// this item is not known to hold is held with every digit instead (<see cref="MayPassTheScaledItem"/>); the item then states its scale.</para>
    /// Any other value (an expression with a quotient, a power or a function in it, a function value itself) has
    /// <see cref="ValueOperandPic"/>, the widest scaled item with the returned-value item's 21 integer digits, for its description.</summary>
    private static PicInfo ValueOperandPicOf(BoundOperand c)
    {
        if (c is not BoundComputedOperand { Expr: var expression and not BoundIntrinsicCall }
            || ExpressionExtent.Of(expression) is not { } extent)
            return ValueOperandPic;
        // ShapedPic's own floor: an item of no integer digits (a value below 1) still has one integer position.
        int integer = Math.Max(extent.IntegerDigits, 1);
        int scale = extent.Scale;
        if (integer + scale > PicInfo.ScaledCarrierDigits)
        {
            // Integer digits keep priority (ShapedPic's order), but never at the cost of the fraction digits
            // ValueOperandPic keeps (its Scale, 17 — read off the item, never a constant naming
            // another item: FunctionValuePic's 9 would cut a 30 + 24 bound to S9(29)V9(9)): the item is a
            // superset of ValueOperandPic on BOTH axes.
            integer = Math.Min(integer, PicInfo.ScaledCarrierDigits - Math.Min(scale, ValueOperandPic.Scale));
            scale = Math.Min(scale, PicInfo.ScaledCarrierDigits - integer);
        }
        int digits = integer + scale;
        return new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: scale, Signed: true);
    }

    /// <summary>⛔ MAY THE VALUE OF <paramref name="c"/> HAVE DIGITS NO 38-DIGIT SCALED ITEM IS KNOWN TO HOLD (the intermediate then holds it with every
    /// digit, <see cref="DataItem.HoldsExactValue"/>)? The held value is compared, and passed on, as the value the written operand has (§2023:14.9.13.4
    /// GR3c and GR4 a) 6.; §2023:8.4.3.2.4 GR2), so a carrier that cuts it answers another number: <c>EVALUATE FUNCTION INTEGER-OF-BOOLEAN (B128) WHEN
    /// 5 WHEN 2 ** 127</c> took WHEN OTHER. An integer function's value stays on the scaled item when its lane is the Int128 one
    /// (<see cref="NumericLanes.LaneOf(BoundExpr, LaneContext)"/>); an arithmetic expression when its extent is stated and fits
    /// (<see cref="ValueOperandPicOf"/>). An expression on the binary64 lane has no exact decimal value to keep and stays there too.</summary>
    private bool MayPassTheScaledItem(BoundComputedOperand c)
    {
        var arithmetic = c.Expr.NativeArithmeticOperation is true ? ArithmeticMode.Native : ctx.Options.Arithmetic;
        var lanes = NumericLanes.LaneOf(c.Expr, LaneContext.Argument(arithmetic)).Lanes;
        if (lanes.Any(NumericLanes.IsBinary64)) return false;
        return ExpressionExtent.Of(c.Expr) is { } extent
            ? Math.Max(extent.IntegerDigits, 1) + extent.Scale > PicInfo.ScaledCarrierDigits
            : !IntrinsicResultType.IsIntegerOperand(c) || lanes.Any(lane => lane is not NumericLane.Scaled);
    }

    /// <summary>True when <paramref name="c"/> is a function whose returned value the renderer produces as a binary64
    /// (<see cref="FunctionValueLane.ReturnsBinary64"/>): the intermediate that holds it is a binary64 item.</summary>
    private bool ReturnsBinary64Value(BoundOperand c) =>
        c is BoundComputedOperand { Expr: BoundIntrinsicCall call } && FunctionValueLane.ReturnsBinary64(call, call.Arithmetic);   // the arithmetic its own operation bound it under

    /// <summary>True when <paramref name="c"/> is a function whose binary64 returned value is an implementor-defined
    /// APPROXIMATION (<see cref="FunctionValueLane.ReturnsApproximation"/>: §2023:15.4.1 last paragraph; the renderer flags it
    /// <c>NumX.Approximate</c>), so the intermediate that holds it says so (<see cref="DataItem.HoldsApproximation"/>).
    /// A value derived from a float ITEM's content (ABS, MAX, FRACTION-PART ... of it) is not: its
    /// intermediate is read as the item it is, by its exact binary value.</summary>
    private bool ReturnsApproximationValue(BoundOperand c) =>
        c is BoundComputedOperand { Expr: BoundIntrinsicCall call } && FunctionValueLane.ReturnsApproximation(call, call.Arithmetic);

    /// <summary>The widest floating-point numeric-edited PICTURE: §2023:13.18.40.3 SR15's 36 significand
    /// digits and §2023:13.18.40.4 GR13b's four exponent digits, the point after the first digit.</summary>
    private const string WidestFloatEditedPicture = "+9.9(35)E+9999";

    /// <summary>⛔ THE DECIMAL INTERMEDIATE OF A VALUE THAT IS NOT A BINARY64, FOR RECEIVERS NO FIXED-POINT WINDOW
    /// SERVES: the widest floating-point numeric-edited item,
    /// <see cref="WidestFloatEditedPicture"/>, analyzed through the one PICTURE analyzer. It holds any decimal value of
    /// at most 36 significant digits wherever its point falls, and a receiver that takes it TRUNCATES it — an edited
    /// receiver to its own significand (§2023:14.6.8.4 GR2), a fixed-point one to its own digit positions (§2023:14.6.8.2 GR4) — and
    /// truncating to 36 digits first changes nothing. Two sets take it: every receiver numeric with at least one
    /// floating-point and no one binary format serving them all (<see cref="FloatingPointNumericSet"/>: a binary64
    /// intermediate cut <c>MOVE FUNCTION NUMVAL ("1.2345678901234567890123") TO D (I)</c> into <c>PIC +9.9(20)E+99</c> to
    /// 17 digits, and a fixed-point window cut a FLOAT-LONG beside a PIC S9(3)V99 to 12 integer digits),
    /// and every receiver fixed-point with more digit positions between them than the 38-digit carrier holds
    /// (<see cref="ShapedPic"/>: a <c>PIC 9(31)</c> beside a <c>PIC V9(28)</c>, where capping the scale cut the
    /// fraction receiver).</summary>
    private PicInfo WidestFloatEditedPic() =>
        PictureAnalyzer.Analyze(WidestFloatEditedPicture, Usage.Display, ImplementorItemEdition(),
            "the intermediate a MOVE freezes a function's value into");

    /// <summary>⛔ THE EDITION AN IMPLEMENTOR-PROVIDED INTERMEDIATE IS ANALYZED AT: the newest, whatever the program's. Its PICTURE is
    /// the implementor's, not the program's (§2023:14.9.25.4 GR1: "an intermediate result item provided by the implementor"), so the
    /// bounds a PICTURE written in the source answers to — COBOL-2002's 31 significand digits and three exponent digits
    /// (§2002:13.16.38.2 SR6, §2002:13.16.38.3 GR12) — do not bind it, and its 36 digits and four exponent digits
    /// are held by every edition. The context is fresh, the way <c>FlagConformancePass</c>'s discarding context is: the analysis of
    /// a fixed picture records no diagnostic.</summary>
    private static EditionContext ImplementorItemEdition() => new(EditionInfo.Latest.Year);

    /// <summary>A floating-point item (<see cref="PicInfo.IsFloat"/>) or a floating-point numeric-edited item
    /// (<see cref="PicInfo.IsFloatEdited"/>, design D21): a receiver with no fixed fraction scale.</summary>
    private static bool IsFloatingPoint(PicInfo? pic) => pic is { IsFloat: true } or { IsFloatEdited: true };

    /// <summary>True when every one of <paramref name="receivers"/> is a numeric or numeric-edited item, floating-point
    /// or fixed-point (never a character, boolean or reference-modified receiver, whose text image is written from the
    /// returned-value item's literal form), and at least one is floating-point (<see cref="IsFloatingPoint"/>): the set
    /// <see cref="WidestFloatEditedPic"/> serves once <see cref="SharedFloatFormatPic"/> has answered the sets of ONE
    /// binary format. A floating-point receiver keeps its significant digits at ANY magnitude, so no fixed-point split of
    /// the 38-digit carrier is exact for it: <c>MOVE FUNCTION NUMVAL ("1234567890123456.5") TO S C</c> (S PIC S9(3)V99,
    /// C FLOAT-LONG) would cut C to 567890123456.5 through a 12-integer-digit window, and <c>MOVE FUNCTION NUMVAL
    /// ("0.000000000000000000001234") TO H F</c> (FLOAT-SHORT, FLOAT-LONG) would store 0 in both through the S9(21)V9(17)
    /// value-operand item. The decimal floating-point item holds every value the exact
    /// lanes produce (an SDIDI's 34 digits, NUMVAL's 31) whole, so each receiver's store from it is the one conversion its
    /// single-receiver MOVE makes; an exact value of 37 or 38 significant digits, which only the <c>Int128</c> scaled
    /// lane carries, or more, is held with every digit instead (<see cref="MayPassTheScaledItem"/>).</summary>
    private static bool FloatingPointNumericSet(IReadOnlyList<Place>? receivers) =>
        receivers is { Count: > 0 }
        && receivers.All(r => r.DenotedItem is not null
            && r.Item.OperandPic is { Category: PicCategory.Numeric or PicCategory.NumericEdited })
        && receivers.Any(r => IsFloatingPoint(r.Item.OperandPic));

    /// <summary>The intermediate result item of a NUMERIC function whose value lands only in BINARY32 receivers (COMP-1,
    /// FLOAT-SHORT, FLOAT-BINARY-32 — <see cref="PicInfo.IsSingle"/>): a binary32 item, so the store into it is the ONE
    /// correctly rounded conversion `MOVE … TO that receiver` makes and each receiver's store from it is an identity.</summary>
    private static readonly PicInfo Binary32IntermediatePic = PicInfo.FloatItem(Usage.FloatShort);

    /// <summary>The floating-point intermediate for a value whose EVERY receiver is a floating-point item of ONE binary
    /// format: <see cref="Binary32IntermediatePic"/> when all are binary32, <see cref="Binary64ReturnedValuePic"/> when all
    /// are binary64; otherwise null. ⛔ THE FORMAT IS THE RECEIVERS' OWN, NEVER "ANY FLOAT":
    /// an exact value held on a binary64 and then narrowed to a binary32 receiver is rounded TWICE — a value a hair off a
    /// binary32 midpoint lands ON it in binary64 and the narrowing ties to even, the double rounding ISO §2023:14.6.8.3 GR2
    /// ("in a manner consistent with the specifications of ISO/IEC 60559:2020") forbids. A binary32
    /// receiver BESIDE a binary64 one has no one float format that converts once for both, so this returns null and
    /// <see cref="IntermediatePic"/> asks <see cref="FloatingPointNumericSet"/> next, BEFORE its INTEGER and
    /// <see cref="ShapedPic"/> arms: that set takes the 36-digit decimal floating-point <see cref="WidestFloatEditedPic"/>,
    /// and each binary receiver rounds the exact decimal value once, as its
    /// single-receiver MOVE does. No fixed-point item serves it: the S9(21)V9(17) value-operand item would store 1.234E-21
    /// as 0.</summary>
    private static PicInfo? SharedFloatFormatPic(IReadOnlyList<Place>? receivers)
    {
        if (receivers is not { Count: > 0 }) return null;
        bool? single = null;
        foreach (var receiver in receivers)
        {
            if (receiver.DenotedItem is null || receiver.Item.OperandPic is not { IsFloat: true } pic) return null;
            if (single is { } s && s != pic.IsSingle) return null;
            single = pic.IsSingle;
        }
        return single is true ? Binary32IntermediatePic : Binary64ReturnedValuePic;
    }

    /// <summary>The intermediate of an INTEGER function's value (§2023:15.2 GR5 — "no digits to the right of the decimal
    /// point") for every use but text: the whole <c>Int128</c> carrier at scale 0. The nominal returned-value item's 30 digits
    /// (<see cref="IntegerFunctionValuePic"/>) are IN-ARITHMETIC-RANGE's extremes, not a bound on the value: INTEGER
    /// of a PIC S9(31) item, or SUM over PIC 9(31) elements, is a 31-digit integer that `MOVE … TO R3` stores whole into a
    /// PIC S9(31) receiver, so the intermediate of `MOVE … TO R1 R2` would drop its leading digit (§2023:14.9.25.4
    /// GR1's temp is "an intermediate result item provided by the implementor", and it must hand each receiver the value
    /// the single-receiver MOVE does).</summary>
    private static readonly PicInfo IntegerIntermediatePic =
        new(PicCategory.Numeric, Usage.Display, Length: PicInfo.ScaledCarrierDigits, Digits: PicInfo.ScaledCarrierDigits,
            Scale: 0, Signed: true);

    /// <summary>The fixed-point intermediate of a NUMERIC, non-binary64 function value that is read as a VALUE
    /// operand — an EVALUATE subject compared with its WHEN objects, an argument frozen for §2023:8.4.3.2.4 GR2's order —
    /// where no receiver bounds the digits a comparison or the consuming function will ask of it: the widest scaled
    /// item the carrier holds with <see cref="FunctionValuePic"/>'s 21 integer digits, so `EVALUATE FUNCTION
    /// NUMVAL("1.23456789012") WHEN 1 WHEN 1.23456789012` compares the exact value the un-hoisted
    /// `IF FUNCTION NUMVAL("1.23456789012") = 1.23456789012` does. An arithmetic expression whose extent is known is
    /// NOT held here but in the item its own digits describe (<see cref="ValueOperandPicOf"/>); this
    /// item is for a value whose width no bound states.</summary>
    private static readonly PicInfo ValueOperandPic =
        new(PicCategory.Numeric, Usage.Display, Length: PicInfo.ScaledCarrierDigits, Digits: PicInfo.ScaledCarrierDigits,
            Scale: PicInfo.ScaledCarrierDigits - ReturnedIntegerDigits, Signed: true);

    /// <summary>The fixed-point intermediate for a value that lands in <paramref name="receivers"/>: the WIDEST
    /// receiver's description (§2023:14.9.25.4 GR1's `MOVE a TO temp` with temp described as the largest receiver, so
    /// every other receiver's store is a MOVE of a value the widest one already truncated the same way). A
    /// numeric or numeric-edited receiver contributes its fraction scale (<c>PicInfo.ReceiverScale</c>, the ONE
    /// rule) and integer digit positions; a receiver with no numeric scale (a character or boolean one, reachable only
    /// under --permissive for a NUMERIC function, Table 16) contributes the <see cref="FunctionValuePic"/> description
    /// its text image has always been written from. The fraction is capped so the item stays on the <c>Int128</c>
    /// carrier (<see cref="PicInfo.ScaledCarrierDigits"/>); integer digits keep priority, because an under-counted
    /// integer part is a wrong value and an under-counted fraction a truncated one (the order
    /// <c>ReceiverContext.WorkingScale</c> keeps). ⛔ When EVERY receiver is fixed-point and their digits together pass
    /// that carrier, no fixed-point window is exact for all of them, and the set takes the 36-digit decimal
    /// <see cref="WidestFloatEditedPic"/> instead.
    /// <para>A floating-point receiver (a floating-point item or numeric-edited item, <see cref="IsFloatingPoint"/>)
    /// reaches here only BESIDE a character, boolean or reference-modified receiver (under --permissive): every set of
    /// numeric receivers with a floating-point one among them takes its own binary format or the 36-digit decimal
    /// floating-point item first (<see cref="SharedFloatFormatPic"/>, <see cref="FloatingPointNumericSet"/>). Beside the text receiver's 21 integer digits it takes the fraction digits the
    /// carrier has left.</para></summary>
    private PicInfo ShapedPic(IReadOnlyList<Place> receivers)
    {
        bool sized = false, anyFloat = false, anyText = false;
        var fixedPoint = new List<PicInfo>();
        foreach (var receiver in receivers)
        {
            // A reference-modified receiver is the elementary ALPHANUMERIC unique data item of §2023:8.4.3.3.4 GR6, never
            // the numeric item under it; an index or object receiver has no description to size by.
            bool slice = receiver.DenotedItem is null;
            var pic = slice ? null : receiver.Item.OperandPic;
            if (!slice && pic is null) continue;
            sized = true;
            // A floating-point numeric-edited receiver has no fixed fraction scale (design D21): it asks of the
            // fixed-point intermediate what a floating-point item does.
            if (IsFloatingPoint(pic)) anyFloat = true;
            else if (pic is { Category: PicCategory.Numeric or PicCategory.NumericEdited }) fixedPoint.Add(pic);
            else anyText = true;
        }
        // The fixed-point receivers' widest scale and integer digits: the ONE fold of what a set of resultants holds.
        var (scale, integer) = PicInfo.WidestReceiving(fixedPoint);
        bool allFixedPoint = !anyFloat && !anyText;
        if (anyText) { scale = Math.Max(scale, ReturnedFractionDigits); integer = Math.Max(integer, ReturnedIntegerDigits); }
        // Every receiver fixed-point, and their digit positions together past the carrier: no fixed-point window is
        // exact for all of them, and the 36-digit decimal intermediate is (the beyond-the-carrier set;
        // an INTEGER function never reaches here, IntermediatePic gives it the carrier at scale 0).
        if (sized && allFixedPoint && integer + scale > PicInfo.ScaledCarrierDigits) return WidestFloatEditedPic();
        // No receiver had a description to size by (an index or object receiver is not a numeric MOVE receiver, so this
        // is unreachable from a legal MOVE): the value operand's item, never a one-digit guess.
        if (!sized) return ValueOperandPic;
        integer = Math.Clamp(integer, 1, PicInfo.ScaledCarrierDigits);
        scale = Math.Min(scale, PicInfo.ScaledCarrierDigits - integer);
        // A floating-point receiver beside a text one (above): the fraction digits the carrier has left.
        if (anyFloat) scale = PicInfo.ScaledCarrierDigits - integer;
        int digits = integer + scale;
        return new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: scale, Signed: true);
    }

    /// <summary>Materialize <paramref name="op"/>'s value into the implementor's intermediate result item and
    /// return the <see cref="Place"/> holding it, or <see langword="null"/> when the operand needs no
    /// materialization (a literal / figurative constant) or carries a description this clone cannot freeze (a
    /// variable-length group). The store registers as a statement-scoped PRE-op on the shared
    /// <c>ProcedureBindState.PendingPreOps</c>, which the <c>BindStatement</c> chokepoint drains into a
    /// <c>BoundSequence</c> ahead of the carrying statement — "immediately before data is moved to the first of
    /// the receiving operands" (§2023:14.9.25.4 GR1) and "at the beginning of the execution of the EVALUATE
    /// statement" (§2023:14.9.13.4 GR3) are the same position in the generated code.</summary>
    /// <param name="op">The sending operand / selection subject to freeze.</param>
    /// <param name="tag">A short source tag for the temp's synthesized names (diagnostics and readability only).</param>
    /// <param name="at">Where on the pending list the freeze belongs: the count of pre-ops registered when the
    /// operand finished binding, so the value is frozen AFTER its own pre-ops (the function-bearing subscripts and
    /// activations it reads) and BEFORE those the statement's LATER operands registered — §2023:14.6.4's left-to-right
    /// order, which a receiving operand's function-bearing subscript would otherwise overtake.
    /// <see langword="null"/> appends, for a caller whose later operands register nothing.</param>
    /// <param name="use">How the value will be read (<see cref="ValueUse"/>); a NUMERIC function's intermediate is
    /// described FOR it (<see cref="IntermediatePic"/>). Defaults to a VALUE operand.</param>
    internal Place? Materialize(BoundOperand op, string tag, int? at = null, ValueUse use = default) =>
        Positioned(at, () => Freeze(op, tag, use));

    /// <summary>The body of <see cref="Materialize"/>: the intermediate and its stores, appended.</summary>
    private Place? Freeze(BoundOperand op, string tag, ValueUse use) =>
        Model(op, use) is { } model ? FreezeAs(op, model, tag) : null;

    /// <summary>⛔ A NON-FIGURATIVE LITERAL HELD IN AN ITEM OF ITS OWN DESCRIPTION — the implicit record
    /// of <c>WRITE FILE file-name-1 FROM literal-1</c> and <c>REWRITE FILE …</c>, which §2023:14.9.51.4 GR8c and
    /// §2023:14.9.35.4 GR9a (§2002:14.8.47.3 GR5c, §2002:14.8.33.3 GR8c) describe "as though implicit-record-1 were a record
    /// description entry … having the same class, category, usage, and length as literal-1". The returned place is the
    /// item the literal is MOVEd into (a pre-op, ahead of the carrying statement) and whose image the statement releases.
    /// <see cref="Materialize"/> leaves a literal alone, and rightly: its callers hold a VALUE against a later change, which
    /// a literal's cannot suffer. A zero-length literal is held in a dynamic-length item (§2023:8.5.1.10) whose current length
    /// is 0 — §2023:14.9.51.4 GR14 sizes the record from the literal's own length and a length-0 record is legal.
    /// A boolean literal is <c>PIC 1(n)</c> with the USAGE DISPLAY a missing USAGE clause implies (§2023:13.18.24.4 GR2c,
    /// §2023:13.18.60.3 SR13b): one character position per digit, never the packed USAGE BIT.</summary>
    internal Place? MaterializeLiteral(BoundStringLiteral literal, string tag)
    {
        var (category, usage) = literal.Category switch
        {
            PicCategory.National => (PicCategory.National, Usage.National),
            PicCategory.Boolean => (PicCategory.Boolean, Usage.Display),
            _ => (PicCategory.Alphanumeric, Usage.Display),
        };
        var model = new DataItem
        {
            Level = 1, CobolName = "__LITERAL-MODEL", ClrName = "__literalModel",
            Pic = new PicInfo(category, usage, Length: Math.Max(literal.Value.Length, 1), Digits: 0, Scale: 0, Signed: false),
        };
        return Positioned(null, () => FreezeAs(literal, new TempModel(model, DynLimit: literal.Value.Length == 0 ? 1 : 0), tag));
    }

    /// <summary>The body of <see cref="Freeze"/> once the intermediate's description is known.</summary>
    private Place? FreezeAs(BoundOperand op, TempModel model, string tag)
    {
        var temp = ctx.Data.Temps.Create(model.Item, "__SENDVAL-", "__sendval", tag);
        // ⛔ GR1's OTHER sentence, for a group whose extent is decided at run time: "The length of the data item
        // referenced by identifier-1 is evaluated only once, immediately before the data is moved to the first of
        // the receiving operands", and the paragraph after it names the mechanism — "The evaluation of the length
        // of identifier-1 or identifier-2 may be affected by the DEPENDING ON phrase of the OCCURS clause". The
        // clone carries the DESCRIPTION, so it has to carry the CONTROL VALUE too.
        if (!FreezeOdoExtent(temp, model.Item, tag)) return null;
        // The run-time-length attributes are not part of the cloned DESCRIPTION (Temps.Create copies the
        // PICTURE and the description clauses); §2023:8.5.1.10 is a storage property, set here for the carrier shapes.
        // DynLimit 0 means "this clone is FIXED-length", not "a maximum size of zero" — the two are different
        // facts and DynMaxSize carries only the second (§2023:8.5.1.10.1), so a fixed-length clone keeps the real
        // default rather than being stamped with a bound no rule gives it.
        temp.IsDynamicLength = model.DynLimit > 0;
        if (model.FunctionValue) temp.FunctionValueSeparator = ctx.Data.State.Configuration.DecimalSeparator;   // the unit's spelling of the literal form
        temp.FunctionDeviceDigits = model.DeviceDigits;   // DATE-OF-INTEGER's fixed digits, kept by a held argument
        temp.HoldsApproximation = model.Approximation;   // every read of it is the returned value's read
        temp.HoldsNativeArithmeticValue = model.NativeArithmetic;   // a comparison with it is the written operand's
        temp.HoldsExactValue = model.ExactValue;   // the run-time-scaled exact carrier, whatever digits the description states
        if (temp.IsDynamicLength) temp.DynMaxSize = model.DynLimit;
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return null;
        // The store is a plain BoundMove, NOT a re-entry into MoveBinder.BindMoveOf: the statement's own syntax
        // rules (the SR5 edition gates, the Table-16 legality, SR2's strong-typing check, SR9's §2023:8.5.1.12
        // compatibility screen) are about the operands the PROGRAMMER wrote and have already been applied to
        // them; re-running them against the implementor's intermediate would report the same source twice and —
        // for a strongly-typed sender, whose clone is a DIFFERENT strongly-typed item (it carries the type-name,
        // but is not the sender's declaration) — report a violation that no rule
        // states. The move itself is an identity copy by construction (the temp's description IS the sender's).
        // ⛔ AN INDEX DATA ITEM IS STORED BY SET, NEVER BY MOVE. A USAGE INDEX item is class index, not
        // category numeric (§2023:13.16.3 SR10): §2023:14.9.39.4 GR2b is what stores a value into one, and a MOVE into it is not that
        // store — `EVALUATE IDA WHEN I2 WHEN I1` materialized its subject into an index clone through a MOVE and
        // then compared a value that never arrived, so it took WHEN OTHER. The identity copy of an index data item into
        // its own class-index clone is the SET it names.
        ctx.Data.Procedure.PendingPreOps.Add(IdentityStore(op, model.Item, place));
        return place;
    }

    /// <summary>⛔ THE ONE PLACEMENT OF A FREEZE ON THE PENDING LIST: run <paramref name="register"/>, then move every
    /// pre-op it registered (the identity copy, and the occurs-depending control-value copy before it when there is
    /// one), in their own order, to <paramref name="at"/> — the position the frozen operand's evaluation owns, ahead
    /// of the pre-ops a LATER operand of the statement registered (§2023:14.6.4's left-to-right order). A later function
    /// argument (<c>OperandOrder</c>, §2023:8.4.3.2.4 GR2) and a MOVE's receiving operand (§2023:14.9.25.4 GR1)
    /// are the two such later operands. <see langword="null"/>, or a position at the end, leaves the steps where they
    /// were registered; a freeze that answers <see langword="null"/> moves nothing.</summary>
    private Place? Positioned(int? at, Func<Place?> register)
    {
        var pending = ctx.Data.Procedure.PendingPreOps;
        int mark = pending.Mark();
        var place = register();
        if (place is not null && at is { } position && position < mark)
            pending.InsertAt(position, pending.DrainFrom(mark));
        return place;
    }

    /// <summary>The identity copy of <paramref name="op"/> into its own clone <paramref name="place"/>: a MOVE for
    /// every item MOVE can store, and the SET that names the copy for the classes MOVE does not store.
    /// <para>⛔ A CLASS-POINTER OR OBJECT-REFERENCE ITEM IS STORED BY SET, NEVER BY MOVE — the index rule's
    /// sibling. A pointer, program-pointer, function-pointer or object reference is not a
    /// MOVE operand (§2023:14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag,
    /// object, or pointer"); §2023:14.9.39 Format 7 (data-pointer), Format 8
    /// (function-pointer), Format 9 (program-pointer) and Format 5 (object-reference) are what store a value into
    /// one. A MOVE into the clone would store NOTHING, so
    /// `SET P TO ADDRESS OF B` / `EVALUATE P WHEN Q … WHEN P …` — a subject read by two arms, hence materialized
    /// (§2023:14.9.13.4 GR3) — compared a null clone and took WHEN OTHER: a wrong answer on conforming source.</para></summary>
    private static BoundStatement IdentityStore(BoundOperand op, DataItem model, Place place) =>
        (op, model.Pic?.Usage) switch
        {
            (BoundFieldOperand { Place: var src }, Usage.Index) =>
                new BoundSetTo([new SetPlaceTarget(place)], new BoundNumRef(src), ValueIsArithmeticExpression: false),
            (BoundFieldOperand { Place: var src }, Usage.Pointer) =>
                new BoundSetPointer([new BoundPointerReceiver(place, null)], src, ToNull: false),
            (BoundFieldOperand { Place: var src }, Usage.ProgramPointer) =>
                new BoundSetProgramPointer([place], src, ToNull: false),
            (BoundFieldOperand { Place: var src }, Usage.FunctionPointer) =>
                new BoundSetFunctionPointer([place], src, ToNull: false),
            (BoundFieldOperand { Place: var src }, Usage.ObjectReference) =>
                new BoundSetObjectRef([place], src, SourceIsNull: false, SourceIsSelf: false),
            _ => new BoundMove(op, [place]),
        };

    /// <summary>
    /// ⛔ <b>THE TRUTH-VALUE ARM — the condition→boolean bridge</b>. ISO §2023:14.9.13.4 GR3's
    /// stem assigns EVERY selection subject its value "at the beginning of the execution of the EVALUATE
    /// statement", and GR3 e) says what a condition subject is assigned: "Any selection subject specified by
    /// condition-1 is assigned a truth value according to the rules for evaluating conditional expressions".
    /// <see cref="Materialize"/> could hold a VALUE and nothing could hold a TRUTH value — <see cref="BoundCondition"/>
    /// and <see cref="BoundBoolExpr"/> are separate hierarchies — so a condition subject was re-bound and
    /// re-evaluated once per WHEN, and a user-defined function inside one was refused (COBOL1509) rather than
    /// over-activated.
    /// <para>The intermediate result item for a truth value is a ONE-POSITION BOOLEAN item: §2023:8.8.4.3.4 GR1 —
    /// "Boolean-expression-1 evaluates true if the result of the expression is 1" — reads exactly such an item, so
    /// the store (<c>IF condition-1 → B"1" ELSE B"0"</c>, a statement-scoped PRE-op on the same
    /// <c>ProcedureBindState.PendingPreOps</c> list, so it lands at the same "beginning of the execution" position as a
    /// value subject's store) and the read-back (<see cref="BoundBooleanCondition"/> over
    /// <see cref="BoundBoolRef"/>) are both ordinary nodes the emitter already renders. No new bound leaf.</para>
    /// <para>User-defined-function activations inside the condition stay on the pending list AHEAD of this
    /// store (they registered while the condition bound), so the statement hoist runs each of them once, before
    /// the truth value is computed from their temps — the exact §2023:8.4.3.2.4 GR1 cardinality for a window evaluated
    /// once per statement. A non-first AND, OR or XOR operand's activations were already attached per evaluation by
    /// <c>ConditionBinder.BindFlatSequence</c> and travel INSIDE the stored condition (§2023:8.8.4.13 GR2).</para>
    /// <para>An already-diagnosed <see cref="BoundConditionError"/> is returned as it stands.</para>
    /// </summary>
    internal BoundCondition MaterializeTruth(BoundCondition truth, string tag)
    {
        if (truth is BoundConditionError) return truth;
        var model = new DataItem
        {
            Level = 1, CobolName = "__SENDTRUTH", ClrName = "__sendtruth",
            Pic = new PicInfo(PicCategory.Boolean, Usage.Display, Length: 1, Digits: 0, Scale: 0, Signed: false),
        };
        var temp = ctx.Data.Temps.Create(model, "__SENDTRUTH-", "__sendtruth", tag);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return truth;
        ctx.Data.Procedure.PendingPreOps.Add(new BoundIf(truth, [StoreBit(place, "1")], [StoreBit(place, "0")]));
        return new BoundBooleanCondition(new BoundBoolRef(place));

        static BoundStatement StoreBit(Place p, string bit) => new BoundComputeBoolean(new BoundBoolLiteral(bit), [p]);
    }

    /// <summary>The BOOLEAN-EXPRESSION arm: store a boolean expression's value, of
    /// <paramref name="positions"/> boolean positions (§2023:8.8.2 GR10 — "the number of boolean positions of the
    /// larger item referenced"), into an intermediate boolean item, as a PRE-op on the same
    /// <c>ProcedureBindState.PendingPreOps</c> — so a function argument that IS a boolean expression is evaluated at its place
    /// in the argument list (§2023:8.4.3.2.4 GR2) and not after a later argument's activation changed an item it reads.
    /// The store is COMPUTE Format 2's own (<see cref="BoundComputeBoolean"/>), the channel a boolean expression has
    /// and <see cref="Materialize"/> deliberately does not reach. Null when the item cannot be resolved.</summary>
    internal Place? MaterializeBoolean(BoundBoolExpr expr, int positions, string tag, int? at = null) =>
        Positioned(at, () => FreezeBoolean(expr, positions, tag));

    private Place? FreezeBoolean(BoundBoolExpr expr, int positions, string tag)
    {
        var model = new DataItem
        {
            Level = 1, CobolName = "__SENDBOOL", ClrName = "__sendbool",
            Pic = new PicInfo(PicCategory.Boolean, Usage.Display, Length: positions, Digits: 0, Scale: 0, Signed: false),
        };
        var temp = ctx.Data.Temps.Create(model, "__SENDBOOL-", "__sendbool", tag);
        if (ctx.Refs.Places.ResolveItem(temp) is not { } place) return null;
        ctx.Data.Procedure.PendingPreOps.Add(new BoundComputeBoolean(expr, [place]));
        return place;
    }

    /// <summary>
    /// ⛔ <b>THE EXTENT FREEZE</b> — §2023:14.9.25.4 GR1's "The length of the data item referenced by identifier-1 is
    /// evaluated only once, immediately before the data is moved to the first of the receiving operands", for the
    /// one shape whose length is a run-time value the clone can hold: an <c>OCCURS … DEPENDING ON</c> table
    /// (§2023:13.18.38 Format 2) beneath the sending group. §2023:13.18.38.4 GR8a makes the group's extent "only that part
    /// of the table area that is specified by the value of the data item referenced by data-name-1", so the
    /// intermediate's own extent has to be pinned to data-name-1's value AT THE HOIST, not to whatever the value
    /// has become after the first receiver was stored.
    ///
    /// <para><b>What it does.</b> For every cloned node whose model carries a resolved DEPENDING item, a SECOND
    /// compiler temp is minted from data-name-1's own description, a store of data-name-1 into it is registered as
    /// a PRE-op <i>ahead of</i> the group store (<see cref="Materialize"/> adds the group store after this call
    /// returns, so the order is the rule's own: freeze the length, then move the data), and the clone's
    /// <see cref="OccursSpec.Depending"/> is repointed at it — which is what <c>PlaceBuilder.WrapIfOdoGroup</c>
    /// reads to build the GR8 extent slice, so the temp's every use inherits the frozen length with no second
    /// mechanism. The clone's <see cref="OccursSpec.DependingOperand"/> deliberately stays data-name-1 AS WRITTEN: it
    /// is a description-clause fact (the temp's description IS identifier-1's, §2023:14.9.25.4 GR1), nothing re-resolves
    /// a name after <c>OdoResolvePass</c>, and the RESOLVED item is the only thing the extent is read from.</para>
    ///
    /// <para><b>Case:</b> a 3-of-5 <c>OCCURS 1 TO 5 DEPENDING ON N</c> group into
    /// <c>N, Z</c> where <c>N</c> is the first receiver gives <c>Z=[1    ]</c> unfrozen — the second receiver sees a
    /// ONE-occurrence group — and gives <c>Z=[125  ]</c> once the extent is frozen.</para>
    ///
    /// <para>Returns <see langword="false"/> when data-name-1 cannot be resolved to a place of its own (it is
    /// within a table, so a reference to it needs subscripts this hoist has none of) — the caller then leaves the
    /// operand un-materialized, i.e. exactly the behaviour that stood before, rather than freezing it at a length
    /// no rule gives.</para>
    /// </summary>
    private bool FreezeOdoExtent(DataItem temp, DataItem model, string tag)
    {
        if (model.OccursSpec is { Depending: { } dep } && temp.OccursSpec is { } clonedSpec)
        {
            if (ctx.Refs.Places.ResolveDepending(model.OccursSpec) is not { } depPlace) return false;
            var frozen = ctx.Data.Temps.Create(dep, "__SENDODO-", "__sendodo", tag);
            if (ctx.Refs.Places.ResolveItem(frozen) is not { } frozenPlace) return false;
            ctx.Data.Procedure.PendingPreOps.Add(new BoundMove(new BoundFieldOperand(depPlace), [frozenPlace]));
            clonedSpec.Depending = frozen;
            clonedSpec.DependingOccurrence = ClauseOccurrence.None;   // the frozen copy is one scalar, whatever occurrence the model's object was
            clonedSpec.DependingWritten = null;
        }
        // The clone is node-for-node the model's (CompilerTemps.CloneNode walks Children in order), so the
        // parallel walk is exact; the bound is defensive only.
        for (int i = 0; i < model.Children.Count && i < temp.Children.Count; i++)
            if (!FreezeOdoExtent(temp.Children[i], model.Children[i], tag)) return false;
        return true;
    }

    /// <summary>⛔ THE HELD FORM OF A table(ALL) FUNCTION ARGUMENT (ISO §2023:8.4.3.2.4 GR2, §2023:15.3): copy the elements
    /// <paramref name="all"/> enumerates into a compiler-temporary table of the element's own description, as a PRE-op placed at
    /// <paramref name="at"/> (<see cref="Positioned"/>), and answer the enumeration over that table. §2023:15.3 makes <c>T (ALL)</c> "as if each
    /// table element associated with that subscript position were specified" - a sequence of arguments, each evaluated where it
    /// stands in the list - so a later argument's activation may not be the first to read the table. The copy is
    /// <see cref="BoundHoldTableAll"/>: one flat level in enumeration order, whatever the number of ALL levels, of the product of
    /// the levels' maxima (an OCCURS DEPENDING level counts at most its maximum, so no allocation exceeds the table it copies),
    /// and, when a range is a run-time value, the number of elements the copy counted in a numeric temporary the held enumeration
    /// ranges over (<see cref="AllCount.Odo"/>). A dynamic-capacity level has no allocated maximum (and a product of maxima may pass what one
    /// fixed table holds), so either makes the held table a dynamic-capacity one whose capacity the copy sets (§2023:8.5.1.9). Null - nothing
    /// held - for an element <see cref="Model"/> cannot describe (a variable-length group, which a function argument cannot be: COBOL1627).</summary>
    internal Place? MaterializeTableAll(TableAllPlace all, string tag, int? at = null) =>
        Positioned(at, () => FreezeTableAll(all, tag));

    private Place? FreezeTableAll(TableAllPlace all, string tag)
    {
        if (HoldTableAll(all, tag, copy: null) is not { } held) return null;
        ctx.Data.Procedure.PendingPreOps.Add(held.Hold);
        return held.Held;
    }

    /// <summary>The held form of <paramref name="all"/> (<see cref="MaterializeTableAll"/>) as its enumeration over the temporary table and the
    /// <see cref="BoundHoldTableAll"/> that fills it, for the caller to place: the pending list (<see cref="FreezeTableAll"/>), or a VALIDATE
    /// condition's evaluation steps, whose element store is <paramref name="copy"/> (given the source element's place and the held element's;
    /// null for the identity copy) and reads each element's default where one is established (§2023:13.18.17.4 GR1,
    /// <c>ValidateBinder.ReadOf</c>). A reference-modified argument views each element (<c>IntrinsicBinder</c>; §2023:8.4.3.3.4 GR5), so the
    /// whole elements are held and each held element is viewed the same way: a table of the modification's own description would be a
    /// table of run-time-length items. Null as <see cref="MaterializeTableAll"/> is.</summary>
    internal (TableAllPlace Held, BoundHoldTableAll Hold)? HoldTableAll(TableAllPlace all, string tag, Func<Place, Place, BoundStatement>? copy)
    {
        if (all.Element is RefModPlace refMod)
        {
            var whole = refMod.Inner is NumericImagePlace or GroupImagePlace or NatImagePlace or BitImagePlace ? ((PlaceDecorator)refMod.Inner).Inner : refMod.Inner;
            if (HoldTableAll(new TableAllPlace(whole, all.Indices, all.Counts), tag, copy) is not { } wholeHeld) return null;
            var heldCell = wholeHeld.Held.Element;
            var view = ctx.Refs.RefMods.RefModView(heldCell.Item, heldCell, new RefModSpec(refMod.Start, refMod.Length, refMod.AllowZeroLength))
                ?? throw new InvalidOperationException($"SendingValueTemp: the held table(ALL) cell '{heldCell.Item.DisplayName}' has no view of the reference "
                    + "modification its source element takes, which is of the same description");
            return (new TableAllPlace(view, wholeHeld.Held.Indices, wholeHeld.Held.Counts), wholeHeld.Hold);
        }
        long capacity = 1;
        bool dynamic = false;
        foreach (var level in all.Counts)
        {
            long max = level switch
            {
                AllCount.Fixed f => f.Occurs,
                AllCount.Odo o => o.MaxOccurs,
                AllCount.ReportDepending d => d.MaxOccurs,
                _ => 0,   // a dynamic-capacity level has no allocated maximum
            };
            // A level with no allocated maximum, or a product past what one fixed table holds, is held in a dynamic-capacity table.
            if (max < 1 || (capacity *= max) > int.MaxValue) { dynamic = true; break; }
        }
        var element = new BoundFieldOperand(all.Element);
        if (Model(element, default) is not { } model) return null;
        var table = ctx.Data.Temps.CreateTable(model.Item, dynamic ? null : (int)capacity, "__HELDALL-", "__heldall", tag, out var cell);
        cell.IsDynamicLength = model.DynLimit > 0;   // the run-time-length attributes are no part of the cloned description (Freeze)
        if (cell.IsDynamicLength) cell.DynMaxSize = model.DynLimit;
        var held = new LocalVector(new StatementLocal(StatementLocalRole.HeldTableAllIndices, table.Uid));
        // A compiler temporary always resolves; a refusal here would quietly leave the argument un-held, the defect this exists to remove.
        if (ctx.Refs.Places.ResolveItemAt(cell, [new PositionLocalElement(held, 0)]) is not { } heldElement)
            throw new InvalidOperationException($"SendingValueTemp: the held table(ALL) cell '{cell.DisplayName}' did not resolve to a place");
        Place? count = null;
        AllCount heldCount;
        if (dynamic)
        {
            // A dynamic-capacity table's count IS its current capacity, which the holder sets to the number of elements it counted.
            if (ctx.Refs.Places.CurrentOccurrenceCount(cell, []) is not { } capacityCount)
                throw new InvalidOperationException($"SendingValueTemp: the held dynamic-capacity table '{cell.DisplayName}' has no current-capacity count");
            heldCount = capacityCount;
        }
        else if (all.StaticCount is { } fixedCount) heldCount = new AllCount.Fixed((int)fixedCount);
        else
        {
            var numberModel = new DataItem
            {
                Level = 1, CobolName = "__HELDALLN", ClrName = "__heldalln",
                Pic = new PicInfo(PicCategory.Numeric, Usage.Display, Length: 10, Digits: 10, Scale: 0, Signed: false),
            };
            var number = ctx.Data.Temps.Create(numberModel, "__HELDALLN-", "__heldalln", tag);
            if (ctx.Refs.Places.ResolveItem(number) is not { } numberPlace)
                throw new InvalidOperationException($"SendingValueTemp: the held table(ALL) count '{number.DisplayName}' did not resolve to a place");
            (count, heldCount) = (numberPlace, new AllCount.Odo(numberPlace, 0, (int)capacity));
        }
        var heldAll = new TableAllPlace(heldElement, held, [heldCount]);
        return (heldAll, new BoundHoldTableAll(all, heldAll, count, copy?.Invoke(all.Element, heldElement) ?? IdentityStore(element, model.Item, heldElement)));
    }

    /// <summary>The intermediate result item's description: the cloned model plus, for a run-time-length
    /// carrier, its §2023:8.5.1.10 limit (0 = a fixed-length clone). Null when the operand is not materialized.
    /// <paramref name="FunctionValue"/> marks the §2023:15.4 temporary of a NUMERIC function's returned value, whose
    /// character image is DOC-A.1-92's literal form (<see cref="DataItem.FunctionValueSeparator"/>);
    /// <paramref name="Approximation"/> marks the binary64 intermediate of a float-family value
    /// (<see cref="DataItem.HoldsApproximation"/>); <paramref name="DeviceDigits"/> the fixed digits of a <c>FixedDigits</c> function's
    /// item (<see cref="DataItem.FunctionDeviceDigits"/>); <paramref name="NativeArithmetic"/> the intermediate of an expression or
    /// function native arithmetic evaluates under ARITHMETIC IS STANDARD (<see cref="DataItem.HoldsNativeArithmeticValue"/>);
    /// <paramref name="ExactValue"/> the intermediate that holds its value with every digit (<see cref="DataItem.HoldsExactValue"/>).</summary>
    private readonly record struct TempModel(DataItem Item, int DynLimit, bool FunctionValue = false, bool Approximation = false, int? DeviceDigits = null,
        bool NativeArithmetic = false, bool ExactValue = false);

    /// <summary>⛔ THE ONE description derivation — every <see cref="BoundOperand"/> leaf is named, so a leaf
    /// added tomorrow is a COMPILE error here rather than a silent fall-through to "no hoist" (the
    /// feedback_a_dead_lookup_is_also_unverified shape: a default arm that quietly means "correct as it is").</summary>
    private TempModel? Model(BoundOperand op, ValueUse use) => op switch
    {
        // §2023:8.3.3.6.4 GR2 sizes a figurative / ALL "literal" from the RECEIVER, and §2023:14.9.25.4 GR1's antecedent
        // names neither; a literal's value cannot change. No description of their own ⇒ no intermediate.
        BoundNumericLiteral or BoundStringLiteral or BoundFigurative or BoundAllLiteral => null,
        BoundOperandError => null,                 // already diagnosed
        BoundPredefinedNull => null,               // §2023:8.4.3.10.1 — a predefined address, no storage to change
        BoundBoolOperand => null,                  // the §2023:8.8.2 boolean-expression channel (COMPUTE Format 2)
        // An address-identifier is "a unique data item of class pointer" CREATED at the reference
        // (§2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1) — it has no storage an earlier store could change.
        BoundAddressOperand => null,
        BoundFieldOperand f => OfPlace(f.Place),
        BoundCurrentRecord cr => OfPlace(cr.Area),
        BoundComputedOperand c => OfComputed(c, use),
        // Every leaf of the closed hierarchy is named above and no discard arm stands beside them, so a new operand form is
        // CS8509 here, never a silent "no hoist" that would let it inherit the very defect this class removes.
    };

    /// <summary>A data item's intermediate: the item's own description, or §2023:8.4.3.3.4 GR6's "unique data item"
    /// for a reference-modified one.</summary>
    private TempModel? OfPlace(Place place)
    {
        // A reference modifier's LENGTH is an arithmetic expression (§2023:8.4.3.3.3 SR4) — a run-time value — so the
        // unique data item GR6 describes is carried by a run-time-length item, whose current length IS the slice
        // length (§2023:8.5.1.10.4). Its class/category/usage are GR6's, read through the ONE reader.
        if (place is RefModPlace rm)
            return CharacterCarrier("__SENDVAL-REFMOD", "__sendvalRefMod", rm.Category, UsageOf(rm.Inner.Item),
                // ⛔ THE CAPACITY IS COUNTED IN THE POSITIONS REFERENCE MODIFICATION INDEXES (§2023:8.4.3.3.4 GR5a),
                // through the ONE reader — never in the item's character OCCUPANCY. A slice of a
                // USAGE BIT item may be up to its BOOLEAN-position count long and a slice of a DYNAMIC LENGTH item
                // up to its §2023:13.18.19.4 GR2 LIMIT, both of which ImageWidth answers with a smaller number (1 and 0),
                // so the intermediate silently truncated the value it exists to preserve. An ANY LENGTH item's
                // description fixes no bound at all (§2023:13.18.2.4 GR1b): its slice's capacity is the carrier's
                // ceiling, never the one position its PICTURE spells.
                limit: Math.Max(1, rm.MaximumInnerPositions));
        var item = place.Item;
        // A DYNAMIC-LENGTH elementary sender IS frozen exactly, by the carrier the standard defines for it:
        // §2023:8.5.1.10.4 — "A dynamic-length elementary item that is used as a sending operand … is treated as a
        // fixed-length data item whose length is the dynamic-length elementary item's current length" — so the
        // intermediate is a dynamic-length item of the same limit, and GR1's "The length of the data item
        // referenced by identifier-1 is evaluated only once" holds for it.
        if (item is { IsDynamicLength: true, IsGroup: false })
            return new TempModel(item, DynLimit: Math.Max(1, item.DynMaxSize));
        // ⛔ A §2023:8.5.1.12 VARIABLE-LENGTH GROUP IS STILL NOT FROZEN BY A CLONE, AND THAT IS MEASURED, NOT ASSUMED.
        // The intermediate result item is a CLONED DESCRIPTION, and a clone of a dynamic-length member carries
        // neither its limit nor its current length, while a dynamic-capacity table's clone starts at capacity zero
        // (§2023:8.5.1.9) and is not image-capable at all — so the clone's extent is a DIFFERENT number from the
        // sender's, and §2023:14.9.25.4 GR1 requires the sender's. Measured on this tree with a 3-of-5 occurs-depending
        // group into a JUSTIFIED PIC X(5) receiver: the current-extent answer is "  125" (§2023:13.18.38.4 GR8a)'s
        // extent, right-aligned by §2023:13.18.34) and a maximum-extent intermediate gives "125  ".
        // <para>So THIS shape is left UN-MATERIALIZED — its sending operand is re-read per receiver — and is recorded as the residual on row GR-14.9.25.4-1 rather than papered over.
        // The OCCURS DEPENDING shape does not share this arm: its control value IS
        // representable, and <see cref="FreezeOdoExtent"/> freezes it.</para>
        if (item.IsGroup && VariableLengthCompatibility.IsVariableLength(item))
            return null;
        // ⛔ AN ALPHANUMERIC-EDITED OR NATIONAL-EDITED SENDER IS HELD AS THE CHARACTERS IT CONTAINS, NEVER RE-EDITED.
        // The identity copy into the intermediate is a MOVE, and a MOVE into an item whose PICTURE carries
        // insertion characters EDITS (§2023:14.9.25.4 GR6, "along with any editing specified for, or de-editing implied by") — so a
        // temp cloned WITH the sender's mask put the already-inserted blank or slash through the mask a second time, and
        // `MOVE SXE (PIC XBX, "A B") TO RX RX2` stored "A" in both receivers where GR1 moves "the content of the data
        // item referenced by identifier-1" to each. The intermediate result item's description is the implementor's
        // (§2023:14.9.25.4 GR1, "temp is an intermediate result item provided by the implementor"), so it is the
        // unedited item of the sender's category, usage and length: the copy is exact and the second move reads
        // the same characters the sender holds. (The sender's own validity against each receiver was screened on the
        // written statement, §2023:14.9.25.3 SR6 and Table 16.)
        if (item.Pic is { IsCharacterEdited: true } edited)
            return new TempModel(new DataItem
            {
                Level = 1, CobolName = "__SENDVAL-UNEDITED", ClrName = "__sendvalUnedited",
                Pic = new PicInfo(edited.Category, edited.Usage, edited.Length, Digits: 0, Scale: 0, Signed: false),
            }, DynLimit: 0);
        return new TempModel(item, DynLimit: 0);
    }

    /// <summary>The intermediate result item of a function-identifier's returned value. A NUMERIC result takes the
    /// description <see cref="IntermediatePic"/> derives (§2023:15.4.1 leaves it to the implementor); an alphanumeric / national /
    /// boolean result has a run-time length (FUNCTION TRIM's is its argument's content, CONCAT's the sum of its
    /// arguments') and takes the §2023:8.5.1.10.4 carrier.</summary>
    private TempModel? OfComputed(BoundComputedOperand c, ValueUse use)
    {
        // A counter register is the unsigned integer data item §2023:8.4.3.14.4 GR1 and §2023:8.4.3.15.4 GR1 describe, so its intermediate has
        // that description and moves its digits, never a function value's literal form.
        if (AlgebraicRanges.CounterRegisterDescription(c.Expr) is { } counter)
            return new TempModel(new DataItem { Level = 1, CobolName = "__SENDVAL-COUNTER", ClrName = "__sendvalCounter", Pic = counter }, DynLimit: 0);
        // §2023:15.2 classifies every function; the bound node carries the call's RESOLVED category
        // (BoundIntrinsicCall.ResultCategory — never the declared column, for the twenty argument-typed rows).
        // A folded arithmetic sum (FUNCTION LENGTH of a variable-length group, §2023:15.50.4 RV7) and every other
        // arithmetic-expression operand are numeric by §2023:8.8.1.
        PicCategory cat = c.Expr is BoundIntrinsicCall ic ? ic.ResultCategory : PicCategory.Numeric;
        // ⛔ THE TEMPORARY IS THE RETURNED VALUE, SO IT MUST MOVE AS THE FUNCTION MOVES. §2023:14.9.25.4
        // GR1's equivalence — MOVE a TO temp / MOVE temp TO b / MOVE temp TO c — is exact only if `MOVE temp TO b`
        // stores what `MOVE a TO b` stores, and for a character receiver that is DOC-A.1-92's literal form of the
        // value: the temporary is FLAGGED (FunctionValueSeparator) so its text image is that form, and an INTEGER
        // function (§2023:15.2 GR5, "no digits to the right of the decimal point", resolved per call by the ONE
        // IntrinsicResultType reader) is described at scale 0, so the literal form carries no fraction digits — the
        // form the function itself renders. The 30-digit image of FunctionValuePic, left-justified, would make
        // `MOVE FUNCTION INTEGER(N) TO A B` store 0000 in both where `MOVE FUNCTION INTEGER(N) TO A` stores 3.
        // ⛔ AND A BINARY64 INTERMEDIATE OF AN APPROXIMATION IS READ AS ONE: the cell is a float item to
        // the renderer, which reads a float item by its exact value, so `MOVE FUNCTION PI TO W1 W2` (floating-point
        // edited) would show the binary expansion where `MOVE FUNCTION PI TO W3` shows the shortest round-trip decimal.
        if (cat is PicCategory.Numeric)
        {
            var pic = IntermediatePic(c, use);
            // the description carries the class and the scale-0 fact; the value is held with every digit where the description is not known to hold it: an
            // integer function's, a value operand's, and the one several numeric receivers with a floating-point one among them share (WidestFloatEditedPic)
            bool exact = (ReferenceEquals(pic, IntegerIntermediatePic) || pic.IsFloatEdited || use is { Receivers: not { Count: > 0 }, AsText: false } && !pic.IsFloat) && MayPassTheScaledItem(c);
            if (exact && pic.IsFloatEdited) pic = ValueOperandPic;   // held as the number itself, never as an edited image
            return new TempModel(
                new DataItem { Level = 1, CobolName = "__SENDVAL-FN", ClrName = "__sendvalFn", Pic = pic },
                DynLimit: 0, FunctionValue: true, Approximation: pic.IsFloat && ReturnsApproximationValue(c),
                DeviceDigits: c.Expr is BoundIntrinsicCall { Sig.DeviceForm: FunctionDeviceForm.FixedDigits } fixedDigits
                    ? fixedDigits.Sig.DeviceDigits : null,
                NativeArithmetic: c.Expr.NativeArithmeticOperation is true, ExactValue: exact);
        }
        return CharacterCarrier("__SENDVAL-FNS", "__sendvalFns", cat, CharacterUsage(cat), FunctionTextLimit);
    }

    /// <summary>THE ONE description of a RUN-TIME-LENGTH character carrier (§2023:8.5.1.10.4 — a dynamic-length
    /// elementary item "used as a sending operand … is treated as a fixed-length data item whose length is the
    /// dynamic-length elementary item's current length"): a PICTURE of the category and usage with no static
    /// length, plus the §2023:8.5.1.10 limit. The reference-modified sender, the character function result and the
    /// conceptual item of <see cref="ConceptualCharacterItem"/> are all this one shape.</summary>
    private static TempModel CharacterCarrier(string cobolName, string csName, PicCategory category, Usage usage, int limit) =>
        new(new DataItem
            {
                Level = 1, CobolName = cobolName, ClrName = csName,
                Pic = new PicInfo(category, usage, Length: 0, Digits: 0, Scale: 0, Signed: false),
            },
            DynLimit: limit);

    /// <summary>The usage of a function result's character carrier: NATIONAL for category national, BIT for category boolean,
    /// DISPLAY otherwise. ⛔ A boolean function's returned value "is a boolean item of usage bit" (ISO §2023:15.13.4 RV1), and
    /// §2023:15.2 GR2 gives every boolean function "an implicit usage bit" - so the temporary that stands for it has that usage,
    /// or a MOVE of it into a group (§2023:14.9.25.4 GR4's move "without conversion of data from one form of internal
    /// representation to another") copies its '0'/'1' TEXT, a DISPLAY representation the function never had
    /// (`MOVE FUNCTION BOOLEAN-OF-INTEGER(255 8) TO G8` must store 11111111, not 00110001).</summary>
    private static Usage CharacterUsage(PicCategory category) => category switch
    {
        PicCategory.National => Usage.National,
        PicCategory.Boolean => Usage.Bit,
        _ => Usage.Display,
    };

    /// <summary>
    /// ⛔ <b>THE CONCEPTUAL SENDING ITEM</b> of a statement whose own general rule DEFINES an elementary sender and
    /// then stores it "according to the rules for the MOVE statement". ISO §2023:14.9.48.4 GR11c:
    /// "The characters examined, excluding any delimiting characters, shall be treated as an elementary national
    /// data item if identifier-1 is of category national, and otherwise as an elementary alphanumeric data item,
    /// and shall be moved into the current receiving area according to the rules for the MOVE statement" — and
    /// GR11 d) says the same of the delimiting characters.
    /// <para>The item has a RUN-TIME length (the number of characters examined), so it is the
    /// <see cref="CharacterCarrier"/> shape, limited only by the largest character value the runtime carries. The
    /// statement's emitter writes the characters into it and the receiver's store is an ordinary
    /// <see cref="BoundMove"/> from it, BOUND through <c>MoveBinder.BindMoveOf</c> — so every receiver shape the
    /// MOVE statement knows (ANY LENGTH, reference-modified, dynamic-length, national, group, JUSTIFIED, numeric)
    /// is stored by the one MOVE mechanism rather than by a verb-private copy of it.</para>
    /// <para>Unlike <see cref="Materialize"/> it registers NO pre-op: the item's value is produced INSIDE the
    /// statement, once per receiving area, by the carrying statement itself.</para></summary>
    /// <param name="category">Category alphanumeric or national — GR11 c)'s two cases.</param>
    /// <param name="tag">A short source tag for the temp's synthesized names.</param>
    internal Place? ConceptualCharacterItem(PicCategory category, string tag)
    {
        var model = CharacterCarrier("__CONCEPT", "__concept", category, CharacterUsage(category),
                                     WiseOwl.Cobol.Runtime.CobolDynString.MaxLength);
        var temp = ctx.Data.Temps.Create(model.Item, "__CONCEPT-", "__concept", tag);
        temp.IsDynamicLength = true;
        temp.DynMaxSize = model.DynLimit;
        return ctx.Refs.Places.ResolveItem(temp);
    }

    /// <summary>The implementor's maximum length for a §2023:15.4 returned value of a character category — the bound
    /// §2023:15.4 names ("If the length of the returned value exceeds the maximum length specified by the implementor
    /// for a returned value, an EC-ARGUMENT-FUNCTION exception condition is set to exist"). 32 767 character
    /// positions, the largest fixed-length alphanumeric item this compiler admits.</summary>
    private const int FunctionTextLimit = 32767;

    /// <summary>The usage the §2023:8.4.3.3.4 GR6 unique data item inherits ("the same class, category, and usage as
    /// that defined for identifier-1"), through THE ONE §2023:8.5.2.1 usage reader.
    /// <para>⛔ NOT <c>inner.Pic?.Usage ?? Usage.Display</c>. §2023:8.4.3.3.3 SR5 permits reference modification of "a data item of class alphanumeric, boolean, or
    /// national", so identifier-1 may be a GROUP-USAGE NATIONAL group — whose <c>Pic</c> is null and whose usage
    /// is NATIONAL (§2023:13.18.29.4 GR2b) — and the raw <c>Pic</c> read would give its intermediate usage DISPLAY beside
    /// the category NATIONAL <see cref="RefModPlace.Category"/> already answers: one item, two usages. The
    /// reader settles it once. DISPLAY remains the fallback for the shapes §2023:8.5.2.1 states no usage for (a
    /// strongly-typed or variable-length group), where GR6 still owes the intermediate one.</para></summary>
    private static Usage UsageOf(DataItem inner) => ItemCategory.UsageOf(inner) ?? Usage.Display;

}
