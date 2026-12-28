// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>How the record that stands for a formal parameter is filled from its argument (ISO §2023:14.2.3 GR9's second regime and GR10), a fact of the formal's description
/// alone (<see cref="ParameterRecord.FillOf"/>).</summary>
internal enum RecordFill
{
    /// <summary>"otherwise, a MOVE statement": an elementary formal, or a bit or national group ("Bit group items and national group items are treated as elementary items in the MOVE statement", §2023:14.9.25.4 GR4), of a category that is not
    /// numeric.</summary>
    Move,

    /// <summary>The same MOVE into a plain group, which §2023:14.9.25.4 GR4 makes a move "as if it were an alphanumeric to alphanumeric elementary move, except that there is no
    /// conversion": the sending operand's storage image is what the group holds.</summary>
    GroupMove,

    /// <summary>"a COMPUTE statement without the ROUNDED phrase": a formal of class numeric. A USAGE INDEX item is "of class index", so it is not one.</summary>
    Compute,

    /// <summary>"a SET statement": a formal of class index, object or pointer.</summary>
    Set,

    /// <summary>An ANY LENGTH formal: "a data item of the same category, usage, and length as the argument", so the argument itself.</summary>
    Argument,
}

/// <summary>The sending operand of an argument as §2023:14.2.3 GR9 and GR10 read it, whichever statement passes it: a data item, a literal or an evaluated value, a boolean value, or
/// an address. All are null for SELF, which no operand states.</summary>
/// <param name="Place">The data item, or null.</param>
/// <param name="Value">The literal, the figurative constant, the expression or function value, or the predefined NULL, or null.</param>
/// <param name="Boolean">The boolean expression or literal, or null.</param>
/// <param name="Address">The address-identifier, or null.</param>
/// <param name="ScreenedBySet">Whether the activating element performs the SET that sends a function pointer, and so screens its address (§2023:14.9.39.4 GR14). A function located at
/// run time can have another signature than the formal's prototype, and then the activation is not successful before any record is filled, so its address crosses as it is: the
/// activation of a program or function compares it and then performs the SET (<c>FunctionLanding</c>), and an INVOKE matches it (<c>ActivationMatch.RequireFunction</c>).</param>
internal readonly record struct ArgumentSender(Place? Place, BoundOperand? Value, BoundBoolExpr? Boolean, BoundAddressOperand? Address, bool ScreenedBySet)
{
    /// <summary>The sender of an argument of a CALL or of a function reference.</summary>
    public static ArgumentSender Of(BoundCallArg a) => new(a.Place, a.Value, a.ContentBool, a.Address, ScreensHere(a.IsSetFunctionPointer, a.Address));

    /// <summary>The sender of an argument of an INVOKE.</summary>
    public static ArgumentSender Of(BoundInvokeArg a) => new(a.Source, ValueOf(a), a.ContentBool, a.Address, ScreensHere(a.IsSetFunctionPointer, a.Address));

    private static bool ScreensHere(bool isSet, BoundAddressOperand? address) => isSet && address is not { LocatesFunctionAtRunTime: true };

    /// <summary>The operand a MOVE sends, or null when the argument is a boolean value, an address or SELF.</summary>
    public BoundOperand? Operand => Place is { } place ? new BoundFieldOperand(place) : Value;

    private static BoundOperand? ValueOf(BoundInvokeArg a) => a switch
    {
        { ContentFill: { } fill } => fill,
        { StringLiteral: { } text } => text,
        { NumericLiteral: { } number } => new BoundNumericLiteral(number),
        { ContentExpr: { } expression } => new BoundComputedOperand(expression) { FunctionValue = a.ContentFunctionValue },
        _ => null,
    };
}

/// <summary>The RECORD of a known formal parameter, filled by the activating element (ISO §2023:14.2.3 GR9, GR10; §2023:14.8.2.3.3): the one decision of which statement fills it
/// (<see cref="FillOf"/>) and the one value that statement gives it, for a CALL, a function reference and an INVOKE alike. The caller keeps only how its lane carries the value: a
/// CALL and a function wrap it in a <c>CobolArg</c> (<c>CallArgumentRenderer</c>), an INVOKE in the typed cell or view the method's signature takes (<c>InvokeArgumentEmitter</c>).
/// <para>What the activated unit registers for an argument its activating element could not land (<see cref="BoundaryItemNodes.RegisterFormal"/>) asks <see cref="FillOf"/> too, so the
/// two ends of a crossing cannot disagree about a formal.</para></summary>
internal sealed class ParameterRecord(EmitContext ctx, NumericRenderer num, EcState ecState, MovedRecordBuilder records, PtrEmitter ptr)
{
    /// <summary>The one test of which statement fills a formal's RECORD (<see cref="RecordFill"/>).</summary>
    public static RecordFill FillOf(DataItem formal) =>
        formal.IsPlainGroup ? RecordFill.GroupMove
        : formal.Pic is { IsClassNumeric: true } ? RecordFill.Compute
        : formal.IsAnyLength ? RecordFill.Argument
        : formal.OperandPic is { Category: not PicCategory.Numeric } && !SlotWindow.CarriedBySlot(formal) ? RecordFill.Move
        : RecordFill.Set;

    // ── The MOVE ───────────────────────────────────────────────────────────────────────────────

    /// <summary>The characters <paramref name="formal"/>'s record holds after the MOVE of <paramref name="sender"/>, whole and at the record's own size, or null when no MOVE states
    /// them: another statement fills the record (<see cref="FillOf"/>), or it is a plain group's, whose sending image <see cref="GroupMoveSender"/> gives.
    /// <para>A boolean value and a figurative constant or ALL literal are whole for a group formal too: neither has a storage image of its own, and the constant takes the
    /// record's size (§2023:8.3.3.6.4 GR2). Every other sender fills an elementary record as the MOVE statement does (<see cref="MovedRecordBuilder.RecordValue"/>): `12.5` into
    /// PIC ZZ9.99 is edited, `-5` into PIC X(4) loses its sign (§2023:14.9.25.4 GR6), a literal into a JUSTIFIED formal is right-justified, and SPACE into PIC XX/XX keeps the
    /// insertion character.</para>
    /// <para>The record of an ANY LENGTH formal is the argument itself (<see cref="RecordFill.Argument"/>): one that is no data item gives its characters at its own length
    /// (<see cref="OwnLength"/>), and an item's the carrier that reads it.</para>
    /// <para>A pair that no MOVE admits is refused at bind, and reaches this when the compilation does not check the conformance rules for parameters (§2023:4.2.2). An operand of class
    /// index, object, pointer or message-tag then has no characters to move, so the argument crosses as its own carrier, as it does to a program located by name at run time, and the
    /// activated element's adapter answers for the pair (docs/conformance/3/D-NONCONFORMING-ACTIVATION.md).</para></summary>
    public EmitExpr? Moved(ArgumentSender sender, DataItem formal)
    {
        if (sender.Boolean is { } boolean) return Boolean(boolean, formal);
        bool moved = FillOf(formal) is RecordFill.Move;
        return sender.Operand switch
        {
            null or BoundPredefinedNull => null,
            // §2023:14.9.25.3 SR1: no MOVE sends an operand of these classes, so none fills the record and the argument crosses as it is.
            var refused when OperandClass.ClassOf(refused) is Table2Class.Index or Table2Class.Object or Table2Class.Pointer or Table2Class.MessageTag => null,
            var sent when moved => records.RecordValue(sent, formal),
            var fill and (BoundFigurative or BoundAllLiteral) => Fill(fill, formal),
            var own when sender.Place is null && FillOf(formal) is RecordFill.Argument => OwnLength(own),
            _ => null,
        };
    }

    /// <summary>The characters of a literal or a function's value at its own length, which an ANY LENGTH formal takes: n is "the length of the corresponding argument"
    /// (§2023:13.18.2.4 GR1b), never the one symbol of the formal's PICTURE, and the record "a data item of the same category, usage, and length as the argument"
    /// (§2023:14.2.3 GR9). A numeric literal has a position for every digit written and a function's value one for every digit of its text (docs/conformance DOC-A.1-92), so
    /// a call the binder folded and the same call evaluated at run time are of one length; the sign of a negative one is over-punched
    /// (<see cref="NumericText.SignedDigits"/>).</summary>
    private EmitExpr OwnLength(BoundOperand argument)
    {
        var b = Tree.Builder;
        var characters = new OperandCharacters(num);
        return argument switch
        {
            BoundNumericLiteral literal => b.Constant(Text, NumericText.SignedDigits(
                NumericLiteral.TryUnscaledParts(literal.Text, out string unscaled, out _) ? unscaled : literal.Text, ctx.SignEncoding)),
            BoundComputedOperand { Expr: not BoundIntrinsicCall { ResultCategory: not PicCategory.Numeric } } value => b.Call(RuntimeRefs.NumericText.SignedDigits, null,
                characters.AsString(value), b.Constant(RuntimeRefs.Types.SignEncoding, (int)ctx.SignEncoding)),
            _ => characters.AsString(argument),
        };
    }

    /// <summary>The storage image <paramref name="sender"/> gives a plain GROUP formal (§2023:14.9.25.4 GR4: "no conversion of data from one form of internal representation to
    /// another"), at the sender's own size, or null when the formal is no plain group or the argument's own carrier already is its image. The one codec of a MOVE to the group
    /// (<see cref="StorageImage.GroupMoveSender"/>) gives the image of a numeric item (its storage, whatever its USAGE), of an item of USAGE BIT or NATIONAL, of a literal (docs/conformance D-B3, D-B4) and of the value of a
    /// function or of a counter register: its digits.</summary>
    /// <param name="sender">The argument.</param>
    /// <param name="formal">The formal parameter.</param>
    /// <param name="context">What the sender is, for the message of a construct with no image.</param>
    public EmitExpr? GroupMoveSender(ArgumentSender sender, DataItem formal, string context)
    {
        if (FillOf(formal) is not RecordFill.GroupMove) return null;
        bool ofItsImage = sender.Place is { } place ? place.DescribedItem is { Pic.IsClassNumeric: true } || StorageImage.CarrierDiffersFromStorage(place)
            : sender.Value is BoundStringLiteral or BoundNumericLiteral or BoundComputedOperand { IsNumericFunctionValue: true } or BoundComputedOperand { CounterRegisterValue: true }
                or BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } };
        return ofItsImage ? StorageImage.GroupMoveSender(Tree, new OperandCharacters(num), sender.Operand!, context) : null;
    }

    /// <summary>The characters a figurative constant or ALL literal has as an argument: repeated to the size of the record that is filled (§2023:8.3.3.6.4 GR2), in the formal's own
    /// category for HIGH-VALUE and LOW-VALUE; one occurrence when no formal is known or its record has no fixed size.</summary>
    public EmitExpr Fill(BoundOperand fill, DataItem? formal)
    {
        var b = Tree.Builder;
        int? width = FillWidth(formal);
        return fill switch
        {
            // §2023:8.3.3.6.4 GR2's repetition is the one runtime rule LongText.Repeated states.
            BoundAllLiteral all => width is { } w ? LongText.Repeated(b, all.Literal, w) : b.Constant(Text, all.Literal),
            BoundFigurative fig => b.New(RuntimeRefs.String.New_Char_Int32,
                b.Constant(new PrimitiveType(Primitive.Char), formal is null ? MoveClassifier.FillFor(fig, PicCategory.Alphanumeric) : MoveClassifier.FillFor(fig, formal)),
                b.Constant(new PrimitiveType(Primitive.Int32), width ?? 1)),
            _ => throw new ArgumentException($"{fill.GetType().Name} is not a figurative constant or ALL literal", nameof(fill)),
        };
    }

    /// <summary>The character positions of the record a figurative constant or ALL literal fills, or null when it has no fixed number of them. It is the formal's TEXT-crossing
    /// window (<see cref="BoundaryFacts.BoundaryImageWidth"/>, the width the callee's carrier and the INVOKE argument window use), so the fill and the window cannot disagree: an
    /// alphanumeric group's record image width, a bit / national group's as-if position count (§2023:14.8.2.1 NOTE: "A bit group or national group is treated as an elementary
    /// item"), a non-numeric elementary item's character positions.
    /// <para>An OCCURS DEPENDING group needs no run-time extent: GR9 allocates the record at the maximum length, which is the record image width. A VARIABLE-LENGTH group
    /// (§2023:8.5.1.12) has no fixed record at all, and needs none, because §2023:8.5.1.12.1 bars any move into it from an operand that is not a compatible group, which
    /// <c>ParameterConformance</c> reports at bind.</para></summary>
    private static int? FillWidth(DataItem? formal) =>
        formal is null || formal.IsAnyLength || formal.IsDynamicLength ? null
        : formal.IsElementary
            ? formal.Pic is { Category: not PicCategory.Numeric } && BoundaryFacts.BoundaryImageWidth(formal) is > 0 and var window ? window : null
        : VariableLengthCompatibility.IsVariableLength(formal) ? null
        : BoundaryFacts.BoundaryImageWidth(formal);

    /// <summary>The record filled from a BOOLEAN value: a BY CONTENT boolean-expression-1 or boolean literal-2.
    /// <para>An ANY LENGTH formal takes the value at its own length: §2023:13.18.2.3 SR1 admits the picture symbol '1' as well as 'N' and 'X', and §2023:13.18.2.4 GR1b makes n "the
    /// length of the corresponding argument", not the one symbol the PICTURE spells. Otherwise §2023:14.8.2.3.3 rule 2d makes the crossing a MOVE with the argument as its sending
    /// operand, so the value is that MOVE's sender (<see cref="BoundBoolOperand"/>, of the length §2023:8.8.2 GR10 gives the expression) and the record is the MOVE's own: a BOOLEAN
    /// receiver pads and truncates in boolean ZEROS (§2023:14.6.8.6), an ALPHANUMERIC or NATIONAL one in spaces with the boolean characters moved as they are (§2023:14.9.25.4 GR6a:
    /// "If the sending item is of class boolean, its boolean value shall be moved"), an alphanumeric-edited or national-edited one edits them (GR6: `B"10"` into PIC XBX is "1 0"),
    /// and a JUSTIFIED one right-justifies. A plain GROUP formal takes the characters as §2023:14.9.25.4 GR4's group move does, an alphanumeric copy to the group's image width,
    /// space-filled. A NUMERIC formal never reaches here: §2023:14.8.2.3.3 rule 2 a) refuses a boolean sender at bind (COBOL0828).</para></summary>
    private EmitExpr Boolean(BoundBoolExpr value, DataItem formal)
    {
        var sender = new BoundBoolOperand(value);
        return FillOf(formal) switch
        {
            RecordFill.Argument => new OperandCharacters(num).AsString(sender),
            RecordFill.GroupMove => AlphanumericMove.Fit(Tree.Builder, new OperandCharacters(num).AsString(sender), BoundaryFacts.BoundaryImageWidth(formal), justified: false),
            RecordFill.Move => records.RecordValue(sender, formal),
            _ => throw new InvalidOperationException(
                $"ParameterRecord.Boolean: a BY CONTENT boolean argument reached formal '{formal.CobolName}', which no MOVE fills (bind refuses it)"),
        };
    }

    // ── The COMPUTE ────────────────────────────────────────────────────────────────────────────

    /// <summary>The resultant OF THE COMPUTE that fills a numeric formal's record: an arithmetic expression sent there is evaluated for the formal's description
    /// (<see cref="ReceiverContext.Of"/>), truncating, never receiver-less at the 6-digit working scale, so a quotient lands at the formal's fraction digits (`1 / 3` into
    /// PIC S9(5)V9(20) is not cut to 6 places). Checking is the activating element's EC-SIZE state.</summary>
    public ReceiverContext ComputeResultant(PicInfo formalPic) =>
        ReceiverContext.Of(formalPic, CobolRounding.Truncation, rounded: false, ecState.EnabledChecks, FloatUnderflow.IsSizeError(ctx, formalPic, phrase: false));

    /// <summary>The value of the data item <paramref name="argument"/> as the COMPUTE that fills the record of a numeric formal of the description
    /// <paramref name="formalPic"/> sends it (§2023:14.2.3 GR9, GR10; §2023:14.8.2.3.3 rule 2 a, "the argument as the sending operand"): the statement's own operand
    /// conversion under the activating element's ARITHMETIC clause (<see cref="NumericRenderer.ComputeSent"/>).</summary>
    public NumX ComputeSending(Place argument, PicInfo formalPic)
    {
        using var arithmetic = InComputeArithmetic(argument, formalPic);
        return num.AsNum(new BoundFieldOperand(argument), ComputeResultant(formalPic), outermost: true);
    }

    /// <summary>The value of the data item <paramref name="argument"/> as the same COMPUTE sends it to a formal the activating element does not know, or null where the conversion
    /// changes nothing. The formal's usage then has no part in the choice of the arithmetic here; where it does, the activation boundary makes it
    /// (<see cref="NativeFormalWithholdsConversion"/>).</summary>
    public NumX? ComputeSending(Place argument)
    {
        using var arithmetic = InComputeArithmetic(argument, null);
        return num.ComputeConverts(num.ReadCarrier(argument))
            ? num.ComputeSent(num.AsNum(new BoundFieldOperand(argument), ReceiverContext.None, SendingRef.MoveToNumeric), rounded: false)
            : null;
    }

    /// <summary>Whether a formal of a native usage makes the COMPUTE native and so withholds that conversion: under ARITHMETIC IS STANDARD (§2002:8.8.1.3, §2014:8.8.1.3), where a
    /// FLOAT-BINARY item is converted for every other formal. Under standard-decimal arithmetic no usage does.</summary>
    public bool NativeFormalWithholdsConversion => num.StandardIntermediate;

    /// <summary>Whether that conversion may change the value of <paramref name="argument"/> (<see cref="NumericRenderer.ComputeConverts"/>), answered from its description. Where it
    /// cannot, the item's own carrier may cross and the formal lands the same value.</summary>
    public bool ComputeConverts(Place argument, PicInfo formalPic)
    {
        using var arithmetic = InComputeArithmetic(argument, formalPic);
        return num.ComputeConverts(num.ReadCarrier(argument));
    }

    /// <summary>The value of the arithmetic expression <paramref name="argument"/> as the same COMPUTE sends it.</summary>
    public NumX ComputeSending(BoundExpr argument, PicInfo formalPic) =>
        num.Render(NativeOperands.IsNativeOperand(formalPic) ? argument with { NativeArithmeticOperation = true } : argument, ComputeResultant(formalPic), outermost: true);

    /// <summary>The arithmetic of the COMPUTE as an operation of its own: under ARITHMETIC IS STANDARD it is native when its operand, the argument, or its resultant, the
    /// formal's record, is of a usage native arithmetic applies to (§2002:8.8.1.3, §2014:8.8.1.3).</summary>
    private Scoped<bool>.RestoreScope InComputeArithmetic(Place argument, PicInfo? formalPic) =>
        ctx.NativeArithmeticOperation.Push(NativeOperands.IsNativeOperand(formalPic) || NativeOperands.IsNativeOperand(argument.Item.OperandPic));

    // ── The SET ────────────────────────────────────────────────────────────────────────────────

    /// <summary>The address <paramref name="value"/> of a pointer argument as the SET sends it: a function pointer through the screen of §2023:14.9.39.4 GR14
    /// (<see cref="PtrEmitter.SentFunctionPointer"/>), every other address as it is.</summary>
    /// <param name="sender">The argument.</param>
    /// <param name="value">The address the argument has.</param>
    public EmitExpr SetAddress(ArgumentSender sender, EmitExpr value) =>
        sender.ScreenedBySet
            ? ptr.SentFunctionPointer(sender.Address is { } address ? address.Function!.Signature : PointerRestrictions.SignatureRestriction(sender.Place!.Item), value)
            : value;

    private static readonly PrimitiveType Text = new(Primitive.String);

    private TreeEmission Tree => ctx.RequiredTree("ParameterRecord");
}
