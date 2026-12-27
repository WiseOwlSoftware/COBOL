// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The sending half of an argument's MOVE (ISO §2023:14.2.3 GR9), a <c>MoveSending</c> node: what the activating element states of a BY CONTENT operand when the formal that receives it
/// is known only at run time. The receiving half is the formal's record builder (<see cref="BoundaryItemNodes"/>).
/// </summary>
internal sealed class MoveSendingNodes(EmitContext ctx, NumericRenderer num, ParameterRecord record, ArgumentFacts facts)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Real = new(Primitive.Double);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly EmitType NullableSending = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.MoveSending]);
    private static readonly EmitType NullableReal = new GenericInstance(RuntimeRefs.Types.Nullable_1, [new PrimitiveType(Primitive.Double)]);
    private static readonly EmitType DeEditFunction = new GenericInstance(RuntimeRefs.Types.Func_2, [new PrimitiveType(Primitive.String), RuntimeRefs.Types.CobolDec]);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>The activating element's half of §2023:14.2.3 GR9's MOVE at a site that cannot see the formal: the BY CONTENT argument's <c>CobolArg</c> with its
    /// <c>Sending</c> stated, what a MOVE's sender decides, for the activated unit's <c>MoveLanding</c> to apply the receiver's half to (<c>ActivationConformance.LandArguments</c>).
    /// A group sends its storage image (§2023:14.9.25.4 GR4); an elementary item or literal its characters (GR6 a) drops the operational sign) and, numeric, its value; a figurative
    /// one occurrence flagged for repetition (§2023:8.3.3.6.4 GR2); an expression, a function value or a boolean expression is read back from the cell it was evaluated into
    /// once (§2023:14.9.4.4 GR3a; <c>CobolArgAdapt.WithValueSending</c>), a numeric one marked computed (§2023:15.4.1: it has no representation of its own). Nothing for an
    /// argument with no MOVE to send, or whose formal the site knows (then it performed the MOVE itself).</summary>
    public EmitExpr WithMoveSending(BoundCallArg a, EmitExpr built)
    {
        var b = B;
        if (a.Omitted || a.Mode is not CobolPassMode.Content || a.Formal is not null) return built;
        var imageParameter = RuntimeRefs.CobolArgAdapt.WithValueSending.ParameterTypes[1];
        if (a.ContentBool is not null)
            return b.Call(RuntimeRefs.CobolArgAdapt.WithValueSending, null, built, b.Constant(imageParameter, null));
        if (a.Value is BoundComputedOperand computed)
            return b.Call(RuntimeRefs.CobolArgAdapt.WithValueSending, null, built,
                StorageImage.Converter(b, computed, imageParameter) ?? b.Constant(imageParameter, null));
        EmitExpr? sending = a.Place is { } p ? PlaceSending(p) : a.Value switch
        {
            BoundStringLiteral or BoundNumericLiteral => ElementarySending(a.Value),
            // A figurative constant has no usage of its own: its characters are what it sends (no image).
            BoundFigurative f => NewSending(record.Fill(f, null), null, fill: true, value: f.Kind == 'Z' ? (ToWide(b.Constant(Int, 0)), 0) : null),
            BoundAllLiteral all => NewSending(record.Fill(all, null), null, fill: true),
            _ => null,
        };
        return sending is null ? built : b.CloneWith(built, b.PropertyInit(RuntimeRefs.CobolArg.Sending, sending));
    }

    /// <summary>The sending operand of an argument place (<see cref="WithMoveSending"/>), read under the forwarded formal's presence guard exactly as its carrier is
    /// (§2023:8.8.4.8.4 GR1c, §2023:14.9.4.4 GR12), or null for storage a MOVE cannot send: a pointer or object reference, an index item, a group with no boundary image.</summary>
    private EmitExpr? PlaceSending(Place p)
    {
        var b = B;
        if (SlotWindow.CarriedBySlot(p.Item) || p.DescribedItem is { Pic.Usage: Usage.Index } || BoundaryFacts.HasNoBoundaryImage(p)) return null;
        var op = new BoundFieldOperand(p);
        // A group's characters are its storage image (GR4): the one alphabet, so no image.
        var sending = MoveClassifier.IsGroupSender(op)
            ? NewSending(GroupMoveSender(op), null, group: true)
            : ElementarySending(op);
        return ctx.Element.WholeFormalProbe(p) is { } probe ? b.Conditional(facts.Omitted(probe), b.Constant(NullableSending, null), sending) : sending;
    }

    /// <summary>An elementary sender's characters as a MOVE sends them and the value of a numeric one; a numeric-edited one states its de-edit, which the record performs where
    /// §2023:14.9.25.4 GR5 has it take place (<see cref="DeEditOf"/>). A sender of usage national or bit states its representation beside its characters (<see cref="StorageImage.IfDiffers"/>). A numeric function the binder folded to
    /// a literal (FUNCTION LENGTH) is still a function's returned value (§2023:15.4.1), so it is marked computed.</summary>
    private EmitExpr ElementarySending(BoundOperand op)
    {
        var b = B;
        var chars = new OperandCharacters(num).AsString(op, deSign: true);
        var image = StorageImage.IfDiffers(Tree, new OperandCharacters(num), op, "CALL argument");
        bool numeric = op switch
        {
            BoundNumericLiteral => true,
            BoundFieldOperand f => f.Place.DescribedItem?.Pic?.Category is PicCategory.Numeric,
            _ => false,
        };
        if (op is BoundFieldOperand { Place.DescribedItem: { Pic: { Category: PicCategory.NumericEdited } edited } item }
            && (edited.LocaleEdit is not null || edited.EditMask is not null))
            return NewSending(chars, image, deEdit: DeEditOf(item));
        if (!numeric) return NewSending(chars, image, nationalGroup: MoveClassifier.IsNationalGroupSender(op));
        bool computed = op is BoundNumericLiteral { FunctionValue: true };
        NumX x = num.AsNum(op, ReceiverContext.None, SendingRef.MoveToNumeric);
        // The record's cell is an Int128: a 16-byte unsigned value enters with the low-order 38 digits an edited receiver, of at most 31, reads.
        if (x.Carrier is UnsignedWideCarrier) x = new NumX(new NumNodes(b).RescaleStoreU(x.Node, x.Scale, x.Scale, CobolRounding.Truncation, checkedPath: false), x.Scale);
        return x.Carrier is Binary64Carrier real ? NewSending(chars, image, real: ToReal(x.Node), kind: real.Kind, computed: computed)
            : x.Carrier is SdidiCarrier ? NewSending(chars, image, computed: computed)
            : NewSending(chars, image, value: (ToWide(x.Node), x.Scale), computed: computed);
    }

    /// <summary><see cref="DeEditOf"/> for an item that sends one, or null for any other.</summary>
    public EmitExpr? DeEditOfSender(DataItem item) =>
        item is { IsGroup: false, Pic: { Category: PicCategory.NumericEdited } edited } && (edited.LocaleEdit is not null || edited.EditMask is not null) ? DeEditOf(item) : null;

    /// <summary>A numeric-edited sender's de-edit, <c>static __e => value</c> over the characters it sends (§2023:14.9.25.4 GR5; <see cref="NumValue.DeEditedExact"/>, which holds
    /// the §2023:14.6.13.2 GR4 test).</summary>
    private EmitExpr DeEditOf(DataItem item)
    {
        var b = B;
        using var family = b.Family(EmitFamily.EditedData);
        var parameter = b.Stamp(new ParameterDecl("__e", Text, Nullability.Oblivious, null));
        return b.Lambda(null, [parameter], b.Block(b.Return(NumValue.DeEditedExact(ctx, b, b.Load(b.ParamAt(0, "__e", Text)), item))), DeEditFunction, isStatic: true);
    }

    /// <summary><c>new MoveSending(characters, Group, Fill, Numeric, Unscaled, Scale, Real, StorageImage, Kind, Computed, NationalGroup, DeEdit)</c>, every argument stated, as a
    /// <c>MoveSending?</c> (the argument's <c>Sending</c>).</summary>
    private EmitExpr NewSending(EmitExpr characters, EmitExpr? image, bool group = false, bool fill = false, (EmitExpr Unscaled, int Scale)? value = null,
        EmitExpr? real = null, FloatKind kind = FloatKind.Long, bool computed = false, bool nationalGroup = false, EmitExpr? deEdit = null)
    {
        var b = B;
        bool numeric = value is not null || real is not null || deEdit is not null;
        var sending = b.New(RuntimeRefs.MoveSending.New, characters, b.Constant(Bool, group), b.Constant(Bool, fill), b.Constant(Bool, numeric),
            value is { } v ? v.Unscaled : b.Default(Wide), b.Constant(Int, value?.Scale ?? 0),
            real is null ? b.Constant(NullableReal, null) : b.New(RuntimeRefs.Nullable_1.New.On(Real), real),
            image ?? b.Constant(Text, null), new NumNodes(b).Kind(kind), b.Constant(Bool, computed), b.Constant(Bool, nationalGroup),
            deEdit ?? b.Constant(DeEditFunction, null));
        return b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.MoveSending), sending);
    }

    /// <summary>A group move's sending image of <paramref name="sender"/> (<see cref="StorageImage.GroupMoveSender"/>, the one group-move sender).</summary>
    private EmitExpr GroupMoveSender(BoundOperand sender) => StorageImage.GroupMoveSender(Tree, new OperandCharacters(num), sender, "CALL argument");

    /// <summary>A fixed-point value as the <c>Int128</c> the argument's cell holds: <c>(Int128)(value)</c>, through <c>Int128</c>'s implicit operator from a narrower
    /// integer.</summary>
    public EmitExpr ToWide(EmitExpr value) =>
        EmitTypeText.Is(value.Type, Primitive.Int32) ? B.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32)
        : NumValue.Widened(B, value) ?? throw new InvalidOperationException($"internal: a CALL argument's fixed-point value of type {EmitTypeText.Format(value.Type)} has no Int128 widening");

    /// <summary>A binary64 value as <c>double</c>: <c>(double)(value)</c>, an identity conversion on a double and a widening on a float.</summary>
    public EmitExpr ToReal(EmitExpr value) =>
        // Stated even on a double: an explicit conversion to double rounds an intermediate held at a wider precision to binary64 (ECMA-335 III.3.27 conv.r8), the
        // value the cell holds
        B.Convert(value, Real, EmitTypeText.Is(value.Type, Primitive.Double) ? ConversionKind.Identity : ConversionKind.NumericWiden);
}
