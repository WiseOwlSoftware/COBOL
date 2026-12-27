// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The registered description of a formal or a RETURNING item, a <c>BoundaryItem</c> node: what an activated unit states for a CALL that locates it by name at run time to compare
/// its operands with (ISO §2023:14.8.2, §2023:14.8.3) and to land them by (§2023:14.2.3 GR9, GR10). An invocation by name states the same of a method's parameters.
/// </summary>
internal sealed class BoundaryItemNodes(EmitContext ctx, MovedRecordBuilder records)
{
    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);

    /// <summary>The registered description of a unit's RETURNING item (<c>BoundaryItem</c>): the same
    /// facts the activating element's <c>CobolArg</c> states for its receiver, <see cref="BoundaryFacts.BoundaryProfileNode"/> and
    /// <see cref="BoundaryFacts.BoundaryLength(Place)"/> always, and its §2023:14.8.3 <paramref name="description"/> when the unit checks
    /// EC-PROGRAM-ARG-MISMATCH itself (null otherwise; the binder built it, <see cref="BoundUnit.ReturningDescription"/>), emitted at the unit's <c>ProgramTable.Register</c>, so §2023:14.9.4.4 GR3d can compare the pair at call
    /// initiation. A node: every fact is one. Null when it states nothing.</summary>
    public EmitExpr? RegisteredReturning(EmitBuilder b, Place p, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, p.DescribedItem, BoundaryFacts.BoundaryLength(p), description, landing: null);
    }

    /// <summary>The registered description of one formal (<c>BoundaryItem</c>): what the activated unit
    /// states for a formal so that §2023:14.8.2 has something to compare an argument with at a CALL whose activated program is
    /// located by name at run time, its storage length, measured by the function that measures the activating element's
    /// argument (<see cref="BoundaryFacts.ArgumentLength(Place)"/>), and its <paramref name="description"/>, which the binder built with the builder
    /// that describes that argument (<see cref="BoundUnit.FormalDescriptions"/>), so the two sides cannot
    /// disagree about what they compare, both stated only by a unit that checks EC-PROGRAM-ARG-MISMATCH
    /// (<paramref name="describe"/>; the description is null otherwise). A NUMERIC formal also states its
    /// carrier (<c>CarrierLanding</c>) whatever the unit checks, so that §2023:14.2.3 GR9's second regime and
    /// GR10 can land an argument into it at a CALL whose activating element did not know it (<c>BoundaryItem.Land</c>):
    /// the same profile and the same carrier type argument <see cref="CallArgumentRenderer.LandedForFormal"/> lands with, from the one
    /// <see cref="ParameterRecord.FillOf"/>. A non-numeric elementary formal (<see cref="RecordFill.Move"/>) states its record
    /// builder instead (<c>MoveLanding</c>): GR9's "otherwise, a MOVE statement", the receiving half
    /// rendered by the MOVE emitter (<see cref="MovedRecordBuilder.MovedRecord"/>) over the sending half the activating element states. A function-pointer formal states the signature of its prototype (<c>FunctionLanding</c>), for the SET of an address
    /// whose function is located at run time.
    /// <para>A formal that states nothing has no registration (null), and the registrar states the unstated <see cref="UnstatedItem"/> in its place, so the
    /// array stays positional.</para></summary>
    public EmitExpr? RegisterFormal(EmitBuilder b, Place p, bool describe, ActivationDescription? description)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, p.DescribedItem, describe ? BoundaryFacts.ArgumentLength(p) : CobolArg.Unstated, description, p.DescribedItem is { } formal ? LandingOf(b, formal) : null);
    }

    /// <summary>The <c>BoundaryItem</c> that lands a sending operand in a record of <paramref name="item"/>'s description, and states nothing to compare: a method's parameter
    /// or an invocation's returning item, for a value the other element sends (<see cref="CobolInvokeArg"/>).</summary>
    public EmitExpr LandingItem(EmitBuilder b, DataItem item)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return RegisteredBoundary(b, item, CobolArg.Unstated, null, LandingOf(b, item)) ?? UnstatedItem(b);
    }

    /// <summary>How a sending operand is landed in a record of <paramref name="formal"/>'s description (<see cref="RegisterFormal"/>), or null for the SET of an operand that is no function's address, which the adapter performs.</summary>
    private EmitExpr? LandingOf(EmitBuilder b, DataItem formal) =>
            // the numeric COMPUTE's carrier: CarrierLanding<T>.Instance, or .UnderflowChecked where the edition makes an underflow into the formal a size error
            // (FloatUnderflow), as the CarrierLanding the parameter takes (an upcast, which C# and the IL leave implicit)
            ParameterRecord.FillOf(formal) switch
            {
                RecordFill.Compute => b.Convert(b.Load(b.FieldAt(null, (FloatUnderflow.IsSizeError(ctx, formal.Pic!, phrase: false) ? RuntimeRefs.CarrierLanding_1.UnderflowChecked
                    : RuntimeRefs.CarrierLanding_1.Instance).On(CarrierTypes.Of(formal.Pic!.Carrier)))), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference),
                RecordFill.Move => b.Convert(MoveLandingNode(b, formal), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference),
                _ when formal.Pic is { Category: PicCategory.FunctionPointer } && PointerRestrictions.SignatureRestriction(formal) is { } signature =>
                    b.Convert(b.New(RuntimeRefs.FunctionLanding.New, b.Constant(new PrimitiveType(Primitive.String), signature)), RuntimeRefs.Types.CarrierLanding, ConversionKind.Reference),
                _ => null,
            };

    /// <summary>A moved formal's record builder, <c>new MoveLanding(static __s => record)</c>: the receiving half of GR9's MOVE (<see cref="MovedRecordBuilder.MovedRecord"/>)
    /// over the run-time <c>MoveSending</c> parameter <c>__s</c>.</summary>
    private EmitExpr MoveLandingNode(EmitBuilder b, DataItem formal)
    {
        var sendingType = RuntimeRefs.Types.MoveSending;
        var parameter = b.Stamp(new ParameterDecl("__s", sendingType, Nullability.Oblivious, null));
        var record = records.MovedRecord(formal, () => b.AddressOf(b.ParamAt(0, "__s", sendingType), EmitRefKind.In));
        var builder = b.Lambda(null, [parameter], b.Block(b.Return(record)), new GenericInstance(RuntimeRefs.Types.Func_2, [sendingType, new PrimitiveType(Primitive.String)]),
            isStatic: true);
        return b.New(RuntimeRefs.MoveLanding.New, builder);
    }

    /// <summary>The registered item that states nothing, <c>new BoundaryItem(null)</c>: neither compared nor landed, present so the registered formals stay
    /// positional and a header's RETURNING item is registered whatever it states (§2023:14.8.3.1).</summary>
    public static EmitExpr UnstatedItem(EmitBuilder b)
    {
        using var family = b.Family(EmitFamily.ParametersAndLinkage);
        return BoundaryItemNew(b, null, CobolArg.Unstated, null, null);
    }

    /// <summary>The <c>BoundaryItem</c> of <paramref name="item"/>'s storage: its profile (<see cref="BoundaryFacts.BoundaryProfileNode"/>), <paramref name="length"/>, <paramref name="description"/> and
    /// <paramref name="landing"/>, or null when it states none of them.</summary>
    private EmitExpr? RegisteredBoundary(EmitBuilder b, DataItem? item, int length, ActivationDescription? description, EmitExpr? landing)
    {
        var profile = BoundaryFacts.BoundaryProfileNode(item, ctx.SignEncoding);
        return profile is null && length == CobolArg.Unstated && description is null && landing is null ? null
            : BoundaryItemNew(b, profile, length, description is null ? null : ActivationDescriptionTree.Of(description), landing);
    }

    /// <summary><c>new BoundaryItem(profile, length, description, landing)</c>, every argument positional (the C# printer drops the trailing ones at their defaults).</summary>
    private static EmitExpr BoundaryItemNew(EmitBuilder b, EmitExpr? profile, int length, EmitExpr? description, EmitExpr? landing) =>
        b.New(RuntimeRefs.BoundaryItem.New,
            profile is null ? b.Constant(NullableProfile, null) : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), profile),
            b.Constant(new PrimitiveType(Primitive.Int32), length),
            description ?? b.Constant(RuntimeRefs.Types.ActivationDescription, null),
            landing ?? b.Constant(RuntimeRefs.Types.CarrierLanding, null));
}
