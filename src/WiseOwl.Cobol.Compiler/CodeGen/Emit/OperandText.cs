// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.CodeGen.DataDivision;
using WiseOwl.Cobol.Compiler.CodeGen.Roslyn;
using WiseOwl.Cobol.Compiler.CodeGen.Verbs;

namespace WiseOwl.Cobol.Compiler.CodeGen.Emit;

/// <summary>Renders a bound operand to its C# DISPLAY-image string (used by DISPLAY, MOVE-to-alphanumeric, and
/// string comparisons). A numeric field's image goes through <c>CobolNum.FormatDisplay</c> (sign-aware); an
/// alphanumeric field is its <see cref="Place"/> value.</summary>
internal static class OperandText
{
    /// <summary>⛔ HOW MUCH OF AN OCCURS DEPENDING GROUP AN OPERATION USES OF ITS RECORD AREA - the one vocabulary of the callers of
    /// <see cref="RecordAreaImage"/> (kb/Work PB5309, PB5377). <see cref="Sending"/> is §1985:VI.5.8.4 GR3's sending reading (and
    /// §2023:13.18.38.4 GR8): the part the DEPENDING item's value at the start of the operation specifies.
    /// <see cref="Receiving"/> is the area the operation FILLS: the part so specified when the DEPENDING item lies outside the
    /// group (GR3a), the group's maximum length when it lies inside (GR3b - "If the group is a receiving item, the maximum length of
    /// the group will be used"), as <c>PlaceRenderer.WriteGroupImage</c> stores it. <see cref="Whole"/> is the area's whole storage,
    /// for an operation whose length a rule of its own fixes (a READ ... INTO sender, §1985:VII.3.8.4 GR12).</summary>
    internal enum AreaUse { Sending, Receiving, Whole }

    private static bool UsesWholeTable(this AreaUse use, OdoGroupPlace o) => use switch
    {
        AreaUse.Whole => true,
        AreaUse.Receiving => !PlaceRenderer.UsesCurrentExtent(o, AccessDir.Receiving),
        _ => false,
    };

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
        : op is BoundComputedOperand { Expr: var reg } && AlgebraicRanges.CounterRegisterDigits(reg) is { } regDigits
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
            ? $"new string({FigurativeConstants.Fill(fig.Kind, num.Collating, characterCategory, num.NationalCollating)}, 1)"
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
    public static bool IsCounterRegister(BoundComputedOperand op) => AlgebraicRanges.CounterRegisterDigits(op.Expr) is not null;

    /// <summary>The STORAGE image of a counter register (CONVERT's ANY source, §2023:15.19.3 AR7: the storage bits, never the display
    /// image): LINAGE-COUNTER's description is a DISPLAY integer item, whose storage IS its zoned digits (<see cref="AsString"/>), and
    /// LINE-/PAGE-COUNTER's is the 32-bit unsigned binary item <see cref="PicInfo.ReportCounterItem"/>, whose bytes are the ones the
    /// storage codec gives any declared item of that description, through the profile the report's counter item declares
    /// (<c>ReportModel.PageCounterRegister</c>, the one the receiving place reads). So CONVERT of PAGE-COUNTER and CONVERT of a
    /// declared BINARY-LONG UNSIGNED item agree, and FUNCTION BYTE-LENGTH's 4 matches (kb/Work PB4766 review R1-2).</summary>
    public static string CounterRegisterStorageImage(BoundComputedOperand op, NumericRenderer num) => op.Expr is BoundReportCounterRef report
        ? num.CounterStorageImage(report)
        : AsString(op, num);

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

    /// <summary>⛔ THE RECORD-AREA IMAGE — what a WRITE / REWRITE / RELEASE sends to a connector and what a
    /// READ / RETURN distributes back (kb/Work PB327). It IS <see cref="AsStorageImage"/>, because a file record
    /// is the record area's STORAGE: ISO §2023:14.9.30.4 GR14/GR15 state the short/long-record rules over "the number
    /// of BYTES in the record" and §2023:9.1.6 records the record size as a fixed file attribute in bytes. These sites
    /// used to send <see cref="AsString"/> — the OPERAND text — which agreed with storage for every leaf shape
    /// except the ones whose carrier is not their bytes: a NATIONAL record area wrote one byte per position
    /// (measured: `01 L-REC PIC N(5).` holding N"AB" wrote `41 42` where D-N1's representation is
    /// `00 41 00 42`), and a USAGE BIT one wrote its '0'/'1' carrier into a ceil(n/8)-byte record. A GROUP record
    /// took the same string either way, which is exactly why the elementary half went unnoticed.
    /// <para>⛔ AN OUT-OF-LINE RECORD (<c>RecordLayout.IsOutOfLineRecord</c> — determination D-FRA, kb/Work PB981)
    /// has no character window, so its record image is stated by the determination rather than read from one: a
    /// VARIABLE-LENGTH GROUP sends its contiguous image at its current extent (ISO §2023:8.5.1.11.2 — the
    /// <c>CurrentImage()</c> composer; §2023:13.18.43.4 GR13c sizes it), a DYNAMIC-LENGTH record its content at its
    /// current length (§2023:8.5.1.10.4 — a sending operand "is treated as a fixed-length data item whose length is
    /// the dynamic-length elementary item's current length"; the storage arm below already renders exactly that),
    /// and a POINTER or MESSAGE-TAG record its 8-position TOKEN (kb/Work PB4838; A.1 items 212/216 - the file carries the token and READ decodes it back);
    /// an object-reference record the zero-length image - it has no character image (A.1 item 210), so there is nothing of it for a file to carry.
    /// <paramref name="transfer"/> asks for the one-way current-extent image of a variable-length group holding a message tag, the SEND's (kb/Work PB4744).
    /// <paramref name="use"/> is how much of an OCCURS DEPENDING group the operation uses (<see cref="AreaUse"/>).</para></summary>
    public static string RecordAreaImage(Place record, bool transfer = false, AreaUse use = AreaUse.Sending) =>
        // A use's whole table is a CHARACTER-WINDOW record's: an out-of-line variable-length group has no window, so its image
        // is its current composition whatever the use (D-FRA, the arm below; kb/Work PB5217).
        record is OdoGroupPlace o && use.UsesWholeTable(o) && !IsVarGroupRecord(record)
            ? RecordAreaImage(o.Inner, transfer, use)
        : IsVarGroupRecord(record)
            ? PlaceRenderer.VarGroupCurrentImage(record, "record-area image of", transfer)
        // An ELEMENTARY pointer or message-tag record sends its 8-position token, as one inside a group does (kb/Work PB4838);
        // an object-reference record has no image (and no file section holds one, §2023:13.18.57.3 SR8).
        : record.Item.IsElementary && SlotWindow.CarriedBySlot(record.Item)
            ? SlotWindow.CarriesTokenImage(record.Item) ? RuntimeApi.SlotImageOf(record.Item, PlaceRenderer.Read(record)) : "\"\""
        // A record with a pointer or message-tag leaf sends the leaf's 8-position TOKEN (kb/Work PB4838): the group's AsImage, which
        // READ / RETURN decode back through FromImage (PlaceRenderer.WriteRecordAreaImage).
        : AsStorageImage(record, "record-area image of", transfer: transfer || (!record.ImageCapable && record.RecordImageCapable));

    /// <summary>⛔ THE EXTENT TABLE that travels beside <see cref="RecordAreaImage"/> (docs/CONFORMANCE.md §3
    /// determination D-FRA (v); kb/Work PB1053), or null when the record has none to send. A VARIABLE-LENGTH GROUP
    /// record's image is its contiguous composition (§2023:8.5.1.11.2), which carries no marker of where a dynamic member
    /// ends, so it is sent with the table that says so (<see cref="PlaceRenderer.VarGroupCurrentExtents"/>); every
    /// other record — a character-window record, a dynamic-length elementary record (its image IS its one
    /// component), a pointer record — has nothing to describe. Decided by the SAME predicate as the image's own
    /// arm, so an image and its table can never come from different shapes. Every emitter that hands a record-area
    /// image to the runtime (WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key the record's
    /// members may precede) passes this beside it.</summary>
    public static string? RecordAreaExtents(Place record, bool transfer = false) =>
        IsVarGroupRecord(record) ? PlaceRenderer.VarGroupCurrentExtents(record, transfer) : null;

    /// <summary>⛔ THE IMAGE A RECORD IS SENT AS — the record the FILE (or the sort store) holds, which is
    /// <see cref="RecordAreaImage"/> (the procedural, contiguous view, §2023:8.5.1.11.2) except where a DYNAMIC LENGTH
    /// STRUCTURE lays a member out (ISO §2023:12.3.7.4 GR18, GR19; docs/CONFORMANCE.md §3 D-DL3; kb/Work PB1094): each
    /// structured member then carries its length field and delimiter around its data in the MEDIUM image
    /// (<c>CobolContiguousLayout.MediumImage</c>). Every emitter that hands a record to a connector or the sort store —
    /// WRITE, REWRITE, RELEASE, and the keyed READ / START / DELETE whose key is read out of the same image — asks
    /// THIS, never <see cref="RecordAreaImage"/>, and the READ / RETURN landing
    /// (<c>SequentialIoEmitter.EmitOutOfLineInto</c>) is its exact inverse. A record with no structured member answers
    /// <see cref="RecordAreaImage"/> and renders as before (<see cref="RecordLayout.CarriesStructure"/> is the gate). The
    /// READ INTO sender (<see cref="CurrentRecordImage"/>) is a procedural operation and keeps the contiguous view.
    /// <para><paramref name="use"/> is how much of an OCCURS DEPENDING record the image spans (<see cref="AreaUse"/>): a
    /// record-name-1 sends the part its DEPENDING item specifies; the record AREA, which a statement sends for the bytes past a
    /// shorter record-name-1 or reads a key out of, is <see cref="AreaUse.Whole"/> (kb/Work PB5217).</para></summary>
    public static string RecordSendImage(Place record, AreaUse use = AreaUse.Sending) =>
        !RecordLayout.CarriesStructure(record.Item) ? RecordAreaImage(record, use: use)
        : IsVarGroupRecord(record)
            ? $"{PlaceRenderer.VarGroupCurrentExtents(record)}.MediumImage({RecordAreaImage(record, use: use)})"
            : RuntimeApi.DynStructureFrame(RecordLayout.StructureOf(record.Item)!.Code, RecordAreaImage(record, use: use));

    /// <summary>The extent table that travels beside <see cref="RecordSendImage"/> — <see cref="RecordAreaExtents"/>,
    /// widened to describe the MEDIUM image where a DYNAMIC LENGTH STRUCTURE lays a member out (kb/Work PB1094). A
    /// structured dynamic-length elementary record sends none: its image is its one component and the structure
    /// itself says where its data ends.</summary>
    public static string? RecordSendExtents(Place record) =>
        RecordLayout.CarriesStructure(record.Item) && IsVarGroupRecord(record)
            ? $"{RecordAreaExtents(record)}.Medium()"
            : RecordAreaExtents(record);

    /// <summary>Is <paramref name="record"/> a variable-length GROUP record — the one arm of
    /// <see cref="RecordAreaImage"/> and <see cref="RecordAreaExtents"/> whose image is a contiguous composition.</summary>
    private static bool IsVarGroupRecord(Place record) =>
        record.Item.IsGroup && RecordLayout.IsVariableLengthRecord(record.Item);

    /// <summary>THE CURRENT RECORD's character image — the sending operand of a <c>READ … INTO</c> /
    /// <c>RETURN … INTO</c> implicit MOVE (ISO §2023:14.9.30.4 GR4b / §2023:14.9.34.4 GR5b: the record area's image
    /// (through THE ONE record-area channel above) sliced to the §2023:13.18.43.4 GR16 byte count. The slice starts at
    /// position 1 because the record occupies the leading positions of the area; the area's remaining positions
    /// are padding, and sending them is what kb/Work PB339 fixes. The area is read WHOLE (<see cref="AreaUse.Whole"/>): the positions that
    /// participate are fixed by §1985:VII.3.8.4 GR12 alone, so an OCCURS DEPENDING item of the area's first record description
    /// does not cut the sender short (kb/Work PB5309).
    /// <para>ZERO IS A LEGAL LENGTH here and must not raise EC-BOUND-REF-MOD: GR16's closing sentence is "If the
    /// number of bytes determined as above is zero, the record is a zero-length item", and §2023:14.9.25.4 GR1/GR2
    /// then space-fill the receiver — which is exactly what a zero-length window moves. It is an image WINDOW
    /// (<see cref="RuntimeApi.StrWindow"/>), not a reference modification the program wrote, so no range
    /// violation exists to raise (kb/Work PB1707).</para>
    /// <para>⛔ WHERE THE RECORD CLAUSE SIZES THE RECORD LARGER THAN EVERY DESCRIPTION
    /// (<see cref="FileModel.RecordClauseExceedsDescriptions"/>, kb/Work PB5785) the record area holds only the
    /// description-wide leading part of the record, so the image is the CONNECTOR's current record, which the READ made
    /// available at its own length (<c>CobolFile.CurrentRecord</c>; the sort store's returned image for a RETURN): the
    /// record §2023:13.18.43.4 GR6/GR7 sizes and GR16 counts.</para></summary>
    public static string CurrentRecordImage(BoundCurrentRecord n) =>
        RuntimeApi.StrWindow(
            n.File.RecordClauseExceedsDescriptions
                ? n.File.IsSortMerge ? RuntimeApi.SortLastReturnedImage(EmitText.FileKeyExpr(n.File))
                                     : RuntimeApi.FileCurrentRecord(EmitText.FileKeyExpr(n.File))
                : RecordAreaImage(n.Area, use: AreaUse.Whole),
            "1", CurrentRecordLength(n));

    /// <summary>§2023:13.18.43.4 GR16's two arms, rendered — "the number of bytes in the current record that
    /// participate as the sending operands in the implicit MOVE statement": GR16 a) "If data-name-1 is specified,
    /// by the content of the data item referenced by data-name-1" (the SAME expression GR13 a) renders for
    /// RELEASE/REWRITE/WRITE — <c>SequentialIoEmitter.VaryingLengthArg</c>; one rule text, one renderer), and
    /// GR16 b) "If data-name-1 is not specified, by the value that would have been moved into the data item
    /// referenced by data-name-1 had data-name-1 been specified" — GR15's just-read length, which the runtime
    /// already holds per connector (a READ) or per sort store (a RETURN).</summary>
    public static string CurrentRecordLength(BoundCurrentRecord n) =>
        n.Depending is { } dep
            ? RuntimeApi.HostInt32(PlaceRenderer.CountRead(dep))
            : $"(int){(n.File.IsSortMerge
                ? RuntimeApi.SortLastReturnedLength(EmitText.FileKeyExpr(n.File))
                : RuntimeApi.FileLastReadLength(EmitText.FileKeyExpr(n.File)))}";

    /// <summary>⛔ <b>THE SENDING OPERAND OF A NON-ELEMENTARY MOVE — ISO §2023:14.9.25.4 GR4, asked in BOTH
    /// directions</b> (kb/Work PB430). GR4: "Any move that is not an elementary move, and does not reference a
    /// variable-length group, is treated exactly as if it were an alphanumeric to alphanumeric elementary move,
    /// EXCEPT THAT THERE IS NO CONVERSION OF DATA FROM ONE FORM OF INTERNAL REPRESENTATION TO ANOTHER." The
    /// operand TEXT (<see cref="AsString"/>) is the wrong reader for that clause on an ELEMENTARY sender: it
    /// renders a COMP-3 / COMP / COMP-5 / floating-point item as its zoned DISPLAY digits, which is precisely a
    /// conversion of internal representation — and makes the item occupy the wrong number of character positions
    /// in the receiving area.
    /// <para>The compiler already owned the right answer, in the OTHER direction: the group-sender arm deposits
    /// the pinned representation bytes of exactly these items, through <see cref="AsStorageImage"/>'s per-shape
    /// recipes. This is that one codec, so the two arms of the group move cannot answer the same question
    /// differently (feedback_two_arm_dispatch). An alphanumeric or boolean literal, an alphanumeric function value and a
    /// figurative sender keep the operand text: the text IS their representation - GR4's own first sentence names "a literal
    /// OR an elementary item" as the sending side, and §2023:8.3.3.6.4 GR2 sizes a figurative from the receiver. A NUMERIC literal
    /// or function value has no representation to preserve and sends its DIGITS only, through <see cref="CobolNum.GroupDigits"/>
    /// (kb/Work PB3570, PB3613; docs/CONFORMANCE.md D-B4). A value of usage NATIONAL (a national
    /// literal or function) or usage BIT (a boolean function) has a representation of its own, UTF-16BE pairs or packed
    /// bits, that the text is not: see the last arm.</para>
    /// <para>A <c>BoundCurrentRecord</c> also keeps <see cref="AsString"/>, which routes it to
    /// <see cref="CurrentRecordImage"/> — the record-area STORAGE image sliced to §2023:13.18.43.4 GR16's byte count,
    /// i.e. this same channel plus the rule only that operand has (kb/Work PB327/PB339).</para></summary>
    public static string NonElementaryMoveSender(BoundOperand op, NumericRenderer num, string context) => op switch
    {
        // A MOVE's sending group is a ONE-WAY transfer (kb/Work PB244): its characters go to the receiver and are
        // never read back into it, so a strongly-typed group with a class pointer/object leaf sends its storage
        // image - the leaf's 8 positions (a pointer's storage image, kb/Work PB1071) - under §2023:14.9.25.4 GR4.
        BoundFieldOperand f => AsStorageImage(f.Place, context, transfer: true),
        // ⛔ A NUMERIC LITERAL SENDS ITS DIGITS ONLY (kb/Work PB3570, owner decision 2026-10-23; docs/CONFORMANCE.md D-B4).
        // §2023:14.9.25.4 GR4 preserves a sender's internal representation, and a numeric literal has none: the standard does not
        // say what a literal sent to a group stores. Rule 1's precedence for implementor latitude (ISO, then GnuCOBOL) picks
        // GnuCOBOL's, whose literal data is the digits without the sign or the decimal point - the same characters an
        // elementary alphanumeric receiver takes by GR6 a) ("the operational sign is not moved"): MOVE -456 TO G stores 456,
        // as MOVE -456 TO PIC X(3) does. ⛔ A NUMERIC FUNCTION VALUE IS THE SAME SENDER (kb/Work PB3613): a function value folded
        // to a literal (FunctionValue) takes this arm, and its unfolded twin the next, so the answer never depends on whether the
        // compiler could fold the call. §2023:15.2 4)-5) give a numeric or integer function "an operational sign" and no usage, and
        // §2023:15.4.1 leaves a returned value's "characteristics and representation" to the implementor under native arithmetic:
        // like a literal it states no representation for GR4 to preserve, so MOVE FUNCTION MIN(N 3) TO G (N = -15) stores 15,
        // not the -15 the operand text carries. The digits rule is CobolNum.GroupDigits, the ONE reader both arms call.
        BoundNumericLiteral lit => EmitText.CsLiteral(RuntimeApi.NumGroupDigitsOf(lit.Text)),
        BoundComputedOperand { IsNumericFunctionValue: true }
            => RuntimeApi.NumGroupDigits(AsString(op, num, deSign: false)),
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
        _ => RepresentationOfText(op, AsString(op, num, deSign: false)),
    };

    /// <summary>The representation of a sender whose operand text is <paramref name="text"/> (a C# string expression): the
    /// UTF-16BE pairs of a national value, the packed bits of a bit value, else the text itself. THE one codec by usage
    /// (<see cref="IntrinsicArgumentRules.StaticUsageOf"/>), read by <see cref="NonElementaryMoveSender"/> and by
    /// <see cref="StorageImageConverter"/>.</summary>
    private static string RepresentationOfText(BoundOperand op, string text) => IntrinsicArgumentRules.StaticUsageOf(op) switch
    {
        Usage.National => RuntimeApi.NatBytes(text),
        Usage.Bit => RuntimeApi.BitsPackAll(text),
        _ => text,
    };

    /// <summary>The codec of <see cref="RepresentationOfText"/> as a <c>static</c> lambda over the RUN-TIME text of an
    /// already-evaluated value - a national or boolean function, whose cell a CALL reads back rather than evaluating twice
    /// (<c>CobolArgAdapt.WithValueSending</c>) - or null when the text is the representation (kb/Work PB3587).</summary>
    public static string? StorageImageConverter(BoundOperand op) =>
        RepresentationDiffersFromText(op) ? $"static __t => {RepresentationOfText(op, "__t")}" : null;

    /// <summary>True when an operand place's operand carrier (<see cref="AsString"/>'s text, '0'/'1' per boolean position
    /// or one character per national position) is NOT its storage image (<see cref="AsStorageImage"/>'s packed bits or
    /// UTF-16BE pairs): an item of USAGE BIT or USAGE NATIONAL (a bit or national group included, §2023:13.18.29.4 GR1b /
    /// GR2 b)), or a reference-modified slice of one - the usage asked of the ONE static-usage reader. The CALL and INVOKE
    /// boundaries ask it to send such an argument to a plain-group formal as GR4's unconverted move (kb/Work PB3562).</summary>
    public static bool CarrierDiffersFromStorage(Place p) => RepresentationDiffersFromText(new BoundFieldOperand(p));

    /// <summary>⛔ THE ONE TEST OF WHETHER A SENDER'S OPERAND TEXT IS NOT ITS REPRESENTATION (kb/Work PB3562, PB3587): a value
    /// of USAGE NATIONAL or USAGE BIT - an item, a national literal, a national or boolean function - whose operand text
    /// (<see cref="AsString"/>) is one character per position where its representation is UTF-16BE pairs or packed bits. Asked
    /// of the ONE static-usage reader, so <see cref="NonElementaryMoveSender"/>'s last arm, the CALL / INVOKE boundary's
    /// <see cref="CarrierDiffersFromStorage"/> and the argument <c>Sending</c> every Format-1 CALL states
    /// (<see cref="StorageImageIfDiffers"/>) cannot answer it differently.</summary>
    public static bool RepresentationDiffersFromText(BoundOperand op) =>
        IntrinsicArgumentRules.StaticUsageOf(op) is Usage.National or Usage.Bit;

    /// <summary>The group-move representation (<see cref="NonElementaryMoveSender"/>) of a sender whose operand text is not
    /// it (<see cref="RepresentationDiffersFromText"/>), or null when the text IS the representation. The second alphabet a
    /// CALL argument's <c>MoveSending</c> carries (kb/Work PB3587): an activating element that cannot see the formal sends
    /// its characters for an elementary formal and this image for a plain-group formal, which the activated unit chooses.</summary>
    public static string? StorageImageIfDiffers(BoundOperand op, NumericRenderer num, string context) =>
        RepresentationDiffersFromText(op) ? NonElementaryMoveSender(op, num, context) : null;

    /// <summary>⛔ THE ONE-WAY STRING CHANNEL FOR A READ-ONLY CONSUMER OF A GROUP'S CHARACTERS (kb/Work PB244, PB1901):
    /// <see cref="AsString"/>, except that a strongly-typed group holding a class pointer/object leaf — a legal
    /// operand, the only conforming spelling of such a group being §2023:13.18.60.3 SR14 — reads its STORAGE image, each
    /// such leaf as its 8 positions - a pointer's storage image, an object's reserved placeholder (CONFORMANCE.md A.1 items 56, 214 and 216, D-SLOT), instead of
    /// the Tier-C whole-group refusal. Comparison and read-back keep <see cref="AsString"/>: the placeholder image is
    /// neither injective nor invertible, so only a consumer that reads the characters and never reads them back may
    /// take it — DISPLAY, a MOVE's sending group (<see cref="NonElementaryMoveSender"/>), and an intrinsic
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

    /// <summary>⛔ DISPLAY'S GR1 DEVICE CONVERSION of one operand (ISO §2023:14.9.11.4 GR1 — "Any conversion of data required
    /// between literal-1 or the data item referenced by identifier-1 and the device is defined by the implementor";
    /// Annex A.1 item 56, docs/CONFORMANCE.md DOC-A.1-56; kb/Work PB3505, owner decision PB3467). A fixed-point numeric
    /// ELEMENTARY item under <see cref="NumericDisplayForm.Decimal"/> shows its value with the decimal point at the scale
    /// and a signed item's leading sign (<c>CobolNum.DisplayDecimal</c>), the form of the program's decimal separator;
    /// under <see cref="NumericDisplayForm.Digits"/> it is the digit image. The returned value of a numeric FUNCTION is a
    /// temporary data item (§2023:15.4) and shows by the description its function gives it under <c>decimal</c>
    /// (<see cref="FunctionDeviceText"/>, DOC-A.1-92, kb/Work PB3514); under <c>digits</c> it keeps DOC-A.1-92's literal form.
    /// Every other operand — an alphanumeric or edited item, a group (its storage image), a float, a literal, a figurative —
    /// is <see cref="AsTransferString"/>'s, whatever the option says.
    /// <para>⛔ DISPLAY ONLY. <see cref="AsString"/> serves MOVE and the other character uses of a numeric item, whose
    /// results §2023:14.9.25.4 GR6 fixes, and keeps the digit image there; this method is the one place the option is read.</para></summary>
    public static string AsDeviceString(BoundOperand op, NumericRenderer num, NumericDisplayForm form, string context) =>
        form is NumericDisplayForm.Decimal
        && op is BoundFieldOperand { Place: { Item.IsGroup: false, Item.Pic: { Category: PicCategory.Numeric, IsFloat: false } } and not RefModPlace } field
            ? FieldAsString(field.Place, deSign: false, SendingRef.Normal, deviceComma: num.UnitDecimalPointIsComma)
        // A numeric FUNCTION's returned value is a temporary data item (§2023:15.4) with an implementor-defined description (§2023:15.4.1),
        // shown by the description GnuCOBOL gives it (FunctionDeviceText, DOC-A.1-92; kb/Work PB3514). Under `digits` it keeps
        // DOC-A.1-92's literal form, like every operand the option leaves alone.
        : form is NumericDisplayForm.Decimal && FunctionDeviceText.Of(op, num) is { } function
            ? function
            : AsTransferString(op, num, context);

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
    public static string AsStorageImage(Place p, string context = "raw-storage image (CONVERT ANY) of", bool transfer = false)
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

    /// <summary>An elementary item's storage in its OWN character alphabet — <see cref="AsStorageImage"/>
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
    /// determination: docs/CONFORMANCE.md Annex A.1 items 56/92). The three lanes below are the three carriers
    /// a byte-form numeric leaf can have, and they mirror <c>NumericRenderer.FieldNumCore</c>'s windowed arms
    /// one for one — the float lane FIRST (its <c>IsFloat</c> exclusion is what printed raw IEEE bytes), then
    /// the UInt128 lane (a signed decode of a 16-byte unsigned window is a silent wrong answer above
    /// <c>Int128.MaxValue</c>'s bit pattern), then the signed Int128 lane every other form rides. An 8-byte
    /// UNSIGNED window needs no twin: <c>ParseImage</c> already returns its full [0, 2^64) range as an
    /// Int128.</para></summary>
    private static string? NonTextBytes(Place p, bool deSign, SendingRef sending, bool? deviceComma = null)
    {
        if (p.Item.Pic is not { Category: PicCategory.Numeric } pic
            || pic.ByteForm is NumericByteForm.Zoned or NumericByteForm.None) return null;
        // A FLOAT window holds the item's IEEE interchange bytes (§2023:13.18.60.4 GR13–GR15, the wave-2 pin): decode
        // through the distinctly-named float lane and render through the SAME CobolFloat.Display the native float
        // arm below uses, including the CobolFloat.Sending guard (EC-DATA-NOT-FINITE, §2023:14.6.13.2 GR3) unless
        // the caller is an exempt context. deSign is a no-op: §2023:14.9.25.4 GR6a speaks of an item "described as
        // being signed numeric" — a float item has no PICTURE and no operational sign to drop.
        if (pic.IsFloat)
        {
            string dec = RuntimeApi.NumParseImageFloat(PlaceRenderer.Read(p), p.Item.ProfileName, binary32Carrier: pic.IsSingle);
            return RuntimeApi.FloatDisplay(sending.FloatChecked(pic) ? RuntimeApi.FloatSending(dec) : dec);
        }
        // A 16-byte UNSIGNED BinaryCapacity window (UInt128 carrier, kb/Work R10): the unsigned parse twin
        // reinterprets the signed lane's Int128 bit-identically, and the U-named format lane keeps the full
        // [0, 2^128) range — picked by NAME, never by overload (see CobolNum.FormatDisplayU).
        if (pic.IsUnsignedWideBinary)
        {
            string uv = RuntimeApi.NumParseImageU128(PlaceRenderer.Read(p), p.Item.ProfileName, sending.FixedPointChecked());
            return deSign
                ? PExpand(RuntimeApi.NumFormatUnsignedDisplayU(uv, pic.Digits), pic)
                : NumericText(uv, p.Item.ProfileName, deviceComma, u: true);
        }
        string value = RuntimeApi.NumParseImage(PlaceRenderer.Read(p), p.Item.ProfileName, sending.FixedPointChecked());
        // GR6a: an alphanumeric move/compare drops the operational sign — the magnitude digits, never the
        // BinaryMinus form (which is VARIABLE width and would shift a fixed receiver).
        return deSign
            ? PExpand(RuntimeApi.NumFormatUnsignedDisplay(value, pic.Digits), pic)
            : NumericText(value, p.Item.ProfileName, deviceComma);
    }

    /// <summary>⛔ THE ONE PLACE A FIXED-POINT NUMERIC ITEM'S VALUE BECOMES CHARACTERS FOR A READER, in the form its
    /// consumer asks for (kb/Work PB3505): the digit image <c>CobolNum.FormatDisplay</c> writes — MOVE's, a comparison's,
    /// every character use whose result §2023:14.9.25.4 GR6 fixes — or, when <paramref name="deviceComma"/> is set, DISPLAY's
    /// GR1 device conversion under <c>--numeric-display decimal</c> (<c>CobolNum.DisplayDecimal</c>: the decimal point
    /// at the scale and a signed item's leading sign; the flag is the unit's decimal-separator mode). The flag is
    /// DISPLAY's and nothing else's: <see cref="AsDeviceString"/> is the only caller that sets it.</summary>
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
        // operand rendered as the EMPTY string. `SendingBits` is the ONE bit reader and carries the GR8a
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
        public string Visit(BoundCurrentRecord n) => CurrentRecordImage(n);
        // A bare figurative is intercepted PCS-aware at AsString's ENTRY (the collating context lives on the
        // renderer, not this visitor); this arm is the unreachable native-pin fallback the visitor interface requires.
        public string Visit(BoundFigurative n) => $"new string({FigurativeConstants.Fill(n.Kind, null)}, 1)";   // DISPLAY shows one occurrence (GR3)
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
