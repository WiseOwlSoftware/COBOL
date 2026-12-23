// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ WHAT DISPLAY WRITES FOR A NUMERIC FUNCTION'S RETURNED VALUE under <c>--numeric-display decimal</c>
/// (ISO/IEC 1989:2023 §2023:15.4 - "The evaluation of a function produces a returned value in a temporary elementary data item";
/// §2023:15.4.1 - "When native arithmetic is in effect, the characteristics and representation of the returned value are defined
/// by the implementor"; §2023:14.9.11.4 GR1; docs/CONFORMANCE.md DOC-A.1-92). A function's temporary is a data item, DISPLAY shows a
/// data item by its description (<c>CobolNum.DisplayDecimal</c>, DOC-A.1-56), and the standard leaves the description to
/// the implementor - so the precedence of CLAUDE.md rule 1 gives it to GnuCOBOL 3.2.0, whose temporary is
/// <list type="bullet">
///   <item>for ABS, MAX, MIN, an odd count's MEDIAN and a single argument's MEAN (<see cref="FunctionDeviceForm.Argument"/>), a COPY of
///         the argument whose content is returned: <c>FUNCTION MAX(U S)</c> shows what DISPLAY of the greater item shows;</item>
///   <item>for DATE-OF-INTEGER and DAY-OF-INTEGER (<see cref="FunctionDeviceForm.FixedDigits"/>), an unsigned DISPLAY integer of eight
///         and seven digits;</item>
///   <item>for every other exact function, an item its VALUE describes (<c>CobolNum.DeviceFunctionText</c>).</item>
/// </list>
/// <para>The same temporary is what FUNCTION LENGTH and FUNCTION BYTE-LENGTH measure (<see cref="Field"/>, <c>FunctionValueField.ByteLength</c>):
/// the item is described once and asked two questions, what it shows and how long it is.</para>
/// A binary64 result keeps the image a floating-point item has, and a call the binder FOLDED into a literal shows as that
/// literal when GnuCOBOL folds the same call (<see cref="FunctionDeviceForm.Literal"/>: LENGTH, BYTE-LENGTH) and as the value
/// of the call it replaced otherwise (the ALGEBRAIC family).
/// <para>⛔ DISPLAY ONLY, like <see cref="OperandCharacters.DeviceImage"/> that asks it: <see cref="OperandCharacters.AsString"/> serves MOVE, STRING
/// and the comparisons, whose text §2023:14.9.25.4 GR6 fixes, and keeps DOC-A.1-92's literal form there.</para>
/// <para>The arguments are evaluated ONCE: a selecting function builds one <c>FunctionValueField</c> per argument (its value and
/// its description) and the runtime picks, so a nested function, a RANDOM argument and a table(ALL) are each read a single time.</para>
/// </summary>
internal sealed class FunctionDeviceText(NumericRenderer num)
{
    /// <summary>The C# string expression DISPLAY evaluates for <paramref name="op"/> when it is a numeric function's returned value
    /// (a call, the binder's run-time LENGTH sum, or a folded call GnuCOBOL does not fold), else null.</summary>
    public static EmitExpr? Node(BoundOperand op, NumericRenderer num)
    {
        using var own = Own();
        return op switch
        {
            BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } ic } => new FunctionDeviceText(num).CallText(ic),
            BoundComputedOperand { Expr: BoundHeldValue held } => new FunctionDeviceText(num).HeldText(held),
            // FUNCTION LENGTH / BYTE-LENGTH of a variable-length group: the binder's arithmetic sum, the run-time LENGTH GnuCOBOL does not fold.
            BoundComputedOperand { Expr: BoundBinary sum } => new FunctionDeviceText(num).ValueText(num.Render(sum, ReceiverContext.None)),
            // A folded value written as a floating-point literal (the algebraic extreme of a floating-point item: 999E+999) is a
            // floating-point value, which keeps the image a floating-point literal has.
            BoundNumericLiteral { FunctionValue: true } lit when IsUnfoldedByGnuCobol(lit) =>
                new FunctionDeviceText(num).ValueText(num.AsNum(lit, ReceiverContext.None)),
            _ => null,
        };
    }

    private static EmitBuilder B => NumNodes.Shared.B;

    private static NumNodes K => NumNodes.Shared;

    private static EmitBuilder.FamilyScope Own() => B.Family(EmitFamily.IntrinsicFunctions);

    private static EmitExpr Int(int value) => K.I(value);

    private static EmitExpr Fold(EmitExpr call) => ConstantFold.Fold(B, call);

    /// <summary>The length of the temporary a numeric function's returned value is: <c>FunctionValueField.Length</c> (positions, §2023:15.50.4) or <c>ByteLength</c> (§2023:15.14.4 RV1).</summary>
    public EmitExpr Length(BoundOperand function, bool bytes)
    {
        using var own = Own();
        return Fold(B.Call(bytes ? RuntimeRefs.FunctionValueField.get_ByteLength : RuntimeRefs.FunctionValueField.get_Length, Field(function)));
    }

    /// <summary>⛔ IS THIS OPERAND A NUMERIC OR INTEGER FUNCTION'S RETURNED VALUE, whose temporary <see cref="Field"/> describes?
    /// A call, the run-time LENGTH sum of a variable-length group (<c>FUNCTION LENGTH (VG)</c>: GnuCOBOL's 4-byte
    /// binary LENGTH temporary, which the value describes), or the literal the binder FOLDED a call to (<c>FUNCTION LENGTH(FUNCTION LENGTH(X))</c>). The ONE predicate the LENGTH and
    /// BYTE-LENGTH fold asks (<c>IntrinsicBinder.FunctionResultLength</c>) and their renderer arm answers by, so the operand the binder sends to
    /// the runtime is the operand the renderer measures.</summary>
    public static bool IsNumericFunctionResult(BoundOperand op) => op is
        BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } }
            or BoundComputedOperand { FunctionValue: true, Expr: BoundBinary or BoundHeldValue }
            or BoundNumericLiteral { FunctionValue: true };

    private static bool IsFloatingPoint(string literal) => literal.AsSpan().IndexOfAny('E', 'e') >= 0;

    /// <summary>Is this literal a call the binder FOLDED that GnuCOBOL leaves a call (the ALGEBRAIC family), so that it is a function's
    /// returned value described by its value? A floating-point value keeps the image a floating-point literal has, and LENGTH and
    /// BYTE-LENGTH are the literals GnuCOBOL folds them to. One predicate for the top-level call and for an argument.</summary>
    internal static bool IsUnfoldedByGnuCobol(BoundNumericLiteral lit) =>
        lit.FoldedFunction is { } folded && !FoldsToLiteral(folded) && !IsFloatingPoint(lit.Text);

    /// <summary>Does GnuCOBOL fold this function's call into a literal, so that DISPLAY shows the literal (LENGTH, BYTE-LENGTH)?</summary>
    private static bool FoldsToLiteral(string function) =>
        IntrinsicCatalog.TryGet(function, out IntrinsicSig sig) && sig.DeviceForm == FunctionDeviceForm.Literal;

    private bool Comma => num.UnitDecimalPointIsComma;

    private EmitExpr CallText(BoundIntrinsicCall ic) => Describes(ic)
        ? FieldText(CallField(ic))
        : ValueText(num.Render(ic, ReceiverContext.None, keepWide: true));

    /// <summary>⛔ A HELD VALUE IS SHOWN AND DESCRIBED AS THE EXPRESSION IT WAS COMPUTED FROM: by its value, or by the fixed digits its function gives it
    /// (<see cref="FunctionDeviceForm.FixedDigits"/>). A function whose temporary is a copy of an argument's item is not held as a value where its text is read
    /// (<c>OperandOrder.NeedsItsArguments</c>); its arguments are.</summary>
    private EmitExpr HeldText(BoundHeldValue held) =>
        FixedDigitsOf(held) is null ? ValueText(num.Render(held, ReceiverContext.None, keepWide: true)) : FieldText(HeldField(held));

    private EmitExpr HeldField(BoundHeldValue held) => FixedDigitsOf(held) is { } digits
        ? B.Call(RuntimeRefs.FunctionValueField.OfDigits, null, num.DecOperandNode(num.Render(held, ReceiverContext.None)), Int(digits))
        : ValueField(num.Render(held, ReceiverContext.None, keepWide: true));

    private static int? FixedDigitsOf(BoundHeldValue held) =>
        held.Source is BoundIntrinsicCall { Sig.DeviceForm: FunctionDeviceForm.FixedDigits } call ? call.Sig.DeviceDigits : null;

    /// <summary>The characters DISPLAY writes for a <c>FunctionValueField</c>: its <c>DeviceText</c>.</summary>
    private EmitExpr FieldText(EmitExpr field) => Fold(B.Call(RuntimeRefs.FunctionValueField.DeviceText, field, K.Flag(Comma)));

    /// <summary>Does the call's temporary come from its arguments' items rather than from its value alone?</summary>
    private static bool Describes(BoundIntrinsicCall ic) => ic.Sig.DeviceForm switch
    {
        FunctionDeviceForm.FixedDigits => true,
        FunctionDeviceForm.Argument => ic.Sig.Name != "MEAN" || SingleArgument(ic),
        _ => false,
    };

    /// <summary>MEAN of one argument returns that argument's content; of several, a computed value.</summary>
    private static bool SingleArgument(BoundIntrinsicCall ic) =>
        ic.Args is [var only] && only is not BoundFieldOperand { Place: TableAllPlace };

    /// <summary>The text of a value whose temporary the value alone describes.</summary>
    /// <remarks>INTAKE(EXACT) - the value is read as the renderer carries it, a scaled integer, an SDIDI or the exact wide form
    /// (a call's value is rendered with keepWide, and this is where that value SETTLES, into its every digit),
    /// never lifted or rounded.</remarks>
    private EmitExpr ValueText(NumX x)
    {
        if (HoldsMoreThanSdidi(x)) x = new NumX(NumericRenderer.WideOperand(x), x.Scale, Wide: true);
        if (x.Real) return K.FloatDisplay(x.Node);
        if (x.Dec) return Fold(B.Call(RuntimeRefs.CobolNum.DeviceFunctionText_CobolDec_Boolean, null, x.Node, K.Flag(Comma)));
        if (x.Wide) return B.Call(RuntimeRefs.CobolNum.DeviceFunctionText_CobolWide_Int32_Boolean, null, x.Node, Int(x.Scale), K.Flag(Comma));
        // A run-time-scaled exact value (INTEGER (P + NUMVAL ("2"))) settles into the temporary that keeps every digit.
        if (x.Exact) return FieldText(B.Call(RuntimeRefs.FunctionValueField.OfExact, null, x.Node, num.IntermediateModeNode));
        if (x.U) return Fold(B.Call(RuntimeRefs.CobolNum.DeviceFunctionText_CobolDec_Boolean, null, num.DecOperandNode(x), K.Flag(Comma)));
        return Fold(B.Call(RuntimeRefs.CobolNum.DeviceFunctionText_Int128_Int32_Boolean, null, K.W(x.Node), Int(x.Scale), K.Flag(Comma)));
    }

    /// <summary>Is <paramref name="x"/> a fixed-point value that may have more digits than an SDIDI holds, where every digit is the value (native
    /// arithmetic: a 16-byte binary container's 39)? The temporary takes it whole. Under a standard mode the returned value is contained in the
    /// mode's intermediate (§2023:15.4.1), into which the operand lift rounds it.</summary>
    private bool HoldsMoreThanSdidi(NumX x) => !num.StandardDecimal && num.LiftRounds(x.Shape) && (x.U || x.Digits > 0);

    /// <summary>The <c>FunctionValueField</c> a call evaluates to, as a C# expression.</summary>
    private EmitExpr CallField(BoundIntrinsicCall ic)
    {
        if (Describes(ic))
        {
            // A MAX or MIN whose arguments are compared as strings has a string result and no numeric temporary.
            switch (ic.Sig.DeviceForm, ic.ComparesStrings ? null : ic.Sig.Name)
            {
                case (FunctionDeviceForm.FixedDigits, _):
                    return B.Call(RuntimeRefs.FunctionValueField.OfDigits, null, num.DecOperandNode(num.Render(ic, ReceiverContext.None)), Int(ic.Sig.DeviceDigits));
                case (_, "ABS"): return B.Call(RuntimeRefs.FunctionValueField.Abs, Field(ic.Args[0]));
                case (_, "MAX"): return new IntrinsicNodes(B).StaticUnfolded("FunctionValueField", nameof(FunctionValueField.Max), ArgumentList(ic));
                case (_, "MIN"): return new IntrinsicNodes(B).StaticUnfolded("FunctionValueField", nameof(FunctionValueField.Min), ArgumentList(ic));
                case (_, "MEDIAN"):
                    return new IntrinsicNodes(B).StaticUnfolded("FunctionValueField", num.StandardDecimal ? nameof(FunctionValueField.MedianStandard) : nameof(FunctionValueField.Median),
                        [num.IntermediateModeNode, .. ArgumentList(ic)]);
                case (_, "MEAN"): return Field(ic.Args[0]);
            }
        }
        return ValueField(num.Render(ic, ReceiverContext.None, keepWide: true));
    }

    /// <summary>A binary64 value's temporary. An engine-produced approximation (a nested function's value) orders by the shortest
    /// image that names it, as the operand lift <c>DecFromApproximation</c> reads it; a binary64 the program computed (F + 0, which is no
    /// approximation) orders by its EXACT value, as <c>DecFromBinary64</c> lifts it - the one order MAX, MIN and an odd MEDIAN take on
    /// COMPUTE, so DISPLAY selects the same argument.</summary>
    private EmitExpr FloatField(NumX x) =>
        x.Approximate ? B.Call(RuntimeRefs.FunctionValueField.OfFloat, null, x.Node) : B.Call(RuntimeRefs.FunctionValueField.OfBinary64, null, x.Node, num.IntermediateModeNode);

    /// <summary>A value that describes its own temporary, as a field.</summary>
    /// <remarks>INTAKE(LIFTED) - an exact scaled value is lifted to the SDIDI through the one operand lift; an SDIDI and a binary64 pass
    /// through, and a value on the exact wide form SETTLES here into a temporary that keeps every digit.</remarks>
    private EmitExpr ValueField(NumX x) =>
        HoldsMoreThanSdidi(x) ? B.Call(RuntimeRefs.FunctionValueField.OfWide, null, NumericRenderer.WideOperand(x), Int(x.Scale))
        : x.Real ? FloatField(x)
        : x.Dec ? B.Call(RuntimeRefs.FunctionValueField.OfValue, null, x.Node)
        : x.Wide ? B.Call(RuntimeRefs.FunctionValueField.OfWide, null, x.Node, Int(x.Scale))
        : x.Exact ? B.Call(RuntimeRefs.FunctionValueField.OfExact, null, x.Node, num.IntermediateModeNode)
        : B.Call(RuntimeRefs.FunctionValueField.OfValue, null, num.DecOperandNode(x));

    /// <summary>The argument list of a selecting function: the comma list, or one array expression when a table(ALL) is among
    /// the arguments (each of its elements is an argument).</summary>
    private EmitExpr[] ArgumentList(BoundIntrinsicCall ic) =>
        num.Intrinsics.ArgArray(ic, 0, RuntimeRefs.Types.FunctionValueField, Field) is { } array ? [array] : [.. ic.Args.Select(Field)];

    /// <summary>One operand as the <c>FunctionValueField</c> expression it evaluates to - its value and its description. For an argument of a
    /// selecting function it is the field the returned value would copy; for a numeric function's returned value
    /// (<see cref="IsNumericFunctionResult"/>) it is the temporary that DISPLAY shows (<see cref="Of"/>) and LENGTH measures
    ///.</summary>
    /// <remarks>INTAKE(EXACT) - the argument's value and description are read once, unlanded and unrounded within the SDIDI's lift.</remarks>
    public EmitExpr Field(BoundOperand a)
    {
        using var own = Own();
        switch (a)
        {
            case BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Numeric } nested }:
                return CallField(nested);
            case BoundComputedOperand { Expr: BoundHeldValue held }:
                return HeldField(held);
            // ⛔ A PARENTHESIZED ITEM OR LITERAL IS DESCRIBED AS THE ITEM OR LITERAL. The binder makes (I2) a
            // computed operand (an arithmetic expression, §2023:8.8.1.1, whose position rules refuse it where a data item is required), but
            // the description of the returned value's temporary is implementor-defined (§2023:15.4.1), CLAUDE.md rule 1 gives it to GnuCOBOL
            // 3.2.0 (DOC-A.1-92), and its parser makes `(I2)` the identifier I2: ABS((I3)) shows +03 as ABS(I3) does, not the 9-digit
            // image of an expression such as I3 + 0.
            case BoundComputedOperand { EnclosedOperand: { } enclosed }:
                return Field(enclosed);
            // A call the binder folded that GnuCOBOL does not fold (the ALGEBRAIC family) is a function's returned value, described
            // by its value exactly as Of() describes it at top level; one GnuCOBOL folds (LENGTH) is the literal it folded to.
            case BoundNumericLiteral { FunctionValue: true } lit when IsUnfoldedByGnuCobol(lit):
                return ValueField(num.AsNum(lit, ReceiverContext.None));
            case BoundNumericLiteral lit:
                return LiteralField(lit);
            // ⛔ THE INTERMEDIATE RESULT ITEM A FROZEN ARGUMENT WAS HELD IN IS NOT A DATA ITEM THE PROGRAM DECLARED:
            // an argument that is a function's returned value or an arithmetic expression (the arguments this method describes by
            // their value, below) is held for §2023:8.4.3.2.4 GR2's order in a temporary whose description is the carrier's - 8 digits
            // for A * B, 38 for a nested function's value - and describing the copy by THAT item made LENGTH (MAX (A * B, 3)) 4 and
            // LENGTH (MAX (A * B, UDF (A))) 8, one call with two answers. The held value is exactly the value the unheld argument
            // has, so it is described as the unheld argument is: by its value.
            // A held DATE-OF-INTEGER / DAY-OF-INTEGER keeps its fixed digits: they do not depend on the value (CallField).
            case BoundFieldOperand { Place.Item.FunctionDeviceDigits: int deviceDigits }:
                return B.Call(RuntimeRefs.FunctionValueField.OfDigits, null, num.DecOperandNode(num.AsNum(a, ReceiverContext.None)), Int(deviceDigits));
            case BoundFieldOperand { Place.Item.FunctionValueSeparator: not null }:
                return ValueField(num.AsNum(a, ReceiverContext.None, keepWide: true));
            // A whole data item (a reference-modified slice is no declared item, Place.DescribedItem); a floating-point item orders by
            // its exact value (the one float-item lift) and shows its own DISPLAY image.
            case BoundFieldOperand { Place: { DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic } } place }:
                NumX read = num.AsNum(a, ReceiverContext.None);
                // The copy's length is the item's own, by the one reading the binder gives FUNCTION LENGTH(field) and BYTE-LENGTH(field):
                // positions (§2023:15.50.4 RV2/r3) and bytes (§2023:15.14.4 RV1) differ for a usage-national item.
                // An item of more digits than an SDIDI holds (a 16-byte binary container) is copied whole under native arithmetic, whose returned value is the
                // argument's content; a standard mode holds it in the intermediate (§2023:15.4.1), which the lift below rounds it into.
                if (!pic.IsFloat && HoldsMoreThanSdidi(read))
                    return B.Call(RuntimeRefs.FunctionValueField.OfWideItem, null, NumericRenderer.WideOperand(read), Int(read.Scale), num.Context.RequiredTree("a function value field").Places.Profile(place.Item), Int(ItemLength.Positions(place.Item)), Int(place.Item.ByteWidth));
                return pic.IsFloat
                    ? B.Call(RuntimeRefs.FunctionValueField.OfFloatItem, null, num.DecOperandNode(read), num.Context.RequiredTree("a function value field").Places.Profile(place.Item), new OperandCharacters(num).AsTransferString(a, "DISPLAY of"), Int(place.Item.ByteWidth))
                    : B.Call(RuntimeRefs.FunctionValueField.OfItem, null, num.DecOperandNode(read), num.Context.RequiredTree("a function value field").Places.Profile(place.Item), Int(ItemLength.Positions(place.Item)), Int(place.Item.ByteWidth));
            default:
                // An arithmetic expression (GnuCOBOL evaluates it into a temporary), a register, an index: described by its value, and
                // an expression past the Int128 carrier holds every digit (GnuCOBOL's temporary is arbitrary-precision).
                // So does one in which a wide value met an SDIDI operand (NumX.Exact), whose scale is the run time's.
                NumX value = num.AsNum(a, ReceiverContext.None, keepWide: true);
                // A binary64 expression (F + 0, NumX.Real) is a binary64 temporary, as ValueField describes a nested function's, so a
                // MEDIAN's mean reads the same middle kind on DISPLAY as on COMPUTE.
                return ValueField(value);
        }
    }

    /// <summary>A numeric literal argument: GnuCOBOL's literal field has a digit position for every digit written (a leading
    /// zero too), the fraction digits written, and a sign position when a sign was written. A floating-point literal is described
    /// by its value. <see cref="BoundNumericLiteral.Text"/> is always the canonical dot-decimal spelling.</summary>
    private EmitExpr LiteralField(BoundNumericLiteral lit)
    {
        EmitExpr value = num.DecOperandNode(num.AsNum(lit, ReceiverContext.None));
        string text = lit.Text;
        if (IsFloatingPoint(text)) return B.Call(RuntimeRefs.FunctionValueField.OfValue, null, value);
        bool signed = text.Length > 0 && text[0] is '+' or '-';
        string magnitude = signed ? text[1..] : text;
        int point = magnitude.IndexOf('.');
        int digits = magnitude.Count(char.IsAsciiDigit);
        int scale = point < 0 ? 0 : magnitude.Length - point - 1;
        return B.Call(RuntimeRefs.FunctionValueField.OfLiteral, null, value, Int(digits), Int(scale), K.Flag(signed));
    }
}
