// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;
using static WiseOwl.Cobol.Lowering.Emit.EmitText;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// What a typed INVOKE hands to its method and takes from it (ISO §2023:14.2.3 GR8, GR9; §2023:14.9.23.4 GR8): each argument's value in its formal's crossing form, the view a BY
/// REFERENCE argument crosses as, and the delivery of the result. It is built from the activation boundary's one set of readers and writers (<see cref="BoundaryImages.BoundaryImage"/>,
/// <see cref="BoundaryImages.ContentImage"/>, <see cref="BoundaryImages.BoundaryCopy"/>, <see cref="BoundaryImages.BoundaryStore"/>) and the place tree's variable-length and leaf-vector
/// carriers, so a CALL and an INVOKE cross the same storage the same way.
/// </summary>
internal sealed class InvokeArgumentEmitter(EmitContext ctx, NumericRenderer num, ElementaryMoveConverter converter, ParameterRecord parameterRecord, PtrEmitter ptr, BoundaryImages images,
    MethodBoundary boundary, OtherModules modules, EcState ecState)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary>The numeric profile of <paramref name="formal"/> in the class or interface that declares the method, or null for a formal that is not numeric: the owner's internal profile field when the
    /// owner is of this module; for one of another assembly (whose profile fields are its own internals, named by its binder's uids) the same profile, stated.</summary>
    public EmitExpr? OwnerProfile(EmitBuilder b, BoundInvoke inv, DataItem formal)
    {
        if (formal.Pic is not { Category: PicCategory.Numeric } pic) return null;
        var owner = (inv.Method ?? throw new InvalidOperationException($"InvokeArgumentEmitter: the numeric formal '{formal.CobolName}' of an INVOKE names no method")).ProfileOwnerClrName;
        if (modules.Declares(owner)) return b.AddressOf(b.ValueAt(NumProfileTree.Of(pic, ctx.SignEncoding)), EmitRefKind.In);
        return b.AddressOf(b.FieldAt(null, new FieldRef(CarrierTypes.OfClass(owner), formal.ProfileName, RuntimeRefs.Types.NumProfile, true)), EmitRefKind.In);
    }

    /// <summary>The carrier of a variable-length group argument: an OCCURS DEPENDING table in it at its current count BY CONTENT, at its maximum BY REFERENCE (§2023:14.8.2.2).</summary>
    private static EmitExpr VarGroupArgument(PlaceTree places, BoundInvokeArg a, Place group) => a.ByContent
        ? places.VarGroupContentImage(group, "INVOKE argument")
        : places.VarGroupBoundaryImage(group, "INVOKE argument", byReference: a.WriteBack);

    /// <summary>The value of one argument in its formal's crossing form (<paramref name="crossing"/>, the type the C# signature takes), stated once: what a BY CONTENT cell
    /// holds and what a BY REFERENCE view reads. <paramref name="profile"/> is the formal's profile in its owner (<see cref="OwnerProfile"/>).</summary>
    public EmitExpr ArgumentValue(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, EmitType crossing, EmitExpr? profile) =>
        boundary.NumericAs(a.Formal, FormedArgument(b, tree, a, crossing, profile), crossing, () => Required(profile, a));

    /// <summary><see cref="ArgumentValue"/> before a numeric value formed on the formal's native carrier takes the form the formal crosses in.</summary>
    private EmitExpr FormedArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, EmitType crossing, EmitExpr? profile)
    {
        var places = tree.Places;
        bool stringCarried = ActivationCrossing.MethodCrossesAsCharacters(a.Formal);
        // The record of the formal that a MOVE fills (ParameterRecord): a boolean value, a figurative constant or ALL literal, and every sender of an elementary formal that is not
        // numeric.
        var sender = ArgumentSender.Of(a);
        if (a.ByContent && parameterRecord.Moved(sender, a.Formal) is { } moved) return moved;
        if (OoSignatureNodes.VarGroupCarried(a.Formal))
        {
            // §2023:14.8.2.2's variable-length sentence at the INVOKE boundary: the carrier is the group's §2023:8.5.1.12 components, not a width-fitted image. A fixed-length
            // group argument is admitted too (§2023:8.5.1.12.1 "only one of the operands may be a variable-length group"): its image is a carrier in its own shape, reshaped into
            // the formal's by the same two-shape conversion a MOVE uses. Two variable-length groups of different shapes: the argument's carrier is rebuilt in the formal's.
            // The formal is the method's the compiler sees; the one that runs may describe a longer group (§2023:9.3.8.2.3), so both keep the whole of the argument's last run.
            if (a.Source is not { } vgp) return b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty));
            if (FixedArgumentShapes(vgp, a.Formal) is var (argImageShape, formalShapeOfFixed))
                return a.ByContent
                    ? b.Call(RuntimeRefs.VarGroupConversion.ArgumentView, null, places.FixedGroupCarrier(vgp, argImageShape, images.ContentImage(vgp)), AtomsNode(b, argImageShape),
                        AtomsNode(b, formalShapeOfFixed))
                    : b.Call(RuntimeRefs.VarGroupConversion.ArgumentImageView, null, images.BoundaryImage(vgp), AtomsNode(b, argImageShape), AtomsNode(b, formalShapeOfFixed));
            var carrier = VarGroupArgument(places, a, vgp);
            return VarGroupShapes(vgp, a.Formal) is var (argShape, formalShape)
                ? b.Call(RuntimeRefs.VarGroupConversion.ArgumentView, null, carrier, AtomsNode(b, argShape), AtomsNode(b, formalShape))
                : carrier;
        }
        // A variable-length group argument into a fixed-length group formal (§2023:14.8.2.2): the formal reads the argument's carrier in its own shape, each corresponding table
        // fitted to the formal's occurrence count (§2023:8.5.1.12.3 sentence 3), BY REFERENCE the argument's storage, whose tables show the occurrences past their capacity.
        if (a.Source is { } vsp && VarPlaceShapes(vsp, a.Formal) is var (vsArg, vsFormal))
            return b.Call(RuntimeRefs.VarGroupConversion.ToImage, null, VarGroupArgument(places, a, vsp),
                AtomsNode(b, vsArg), AtomsNode(b, vsFormal), b.Constant(Int, a.Formal.ImageWidth));
        // A by content value into a floating-point formal of another description. §2023:14.8.2.3.3 2) a), "the same as for a COMPUTE statement", and §2023:14.2.3 GR9's "a
        // COMPUTE statement without the ROUNDED phrase" have no floating-point exemption, so a fixed-point or other-usage float sender, a literal-2 or an arithmetic-expression-1
        // lands through FloatResultant, the one transfer of an arithmetic value into a float resultant identifier (implied TRUNCATION).
        if (IsFloatLanding(a))
        {
            var fpF = a.Formal.Pic!;
            NumX fv = a.Source is { } lsrc ? parameterRecord.ComputeSending(lsrc, fpF)
                : a.ContentExpr is { } fex ? parameterRecord.ComputeSending(fex, fpF)
                : a.StringLiteral is { } text ? num.AsNum(text, ReceiverContext.None)   // no COMPUTE takes one, so it is met only when the conformance rules are not checked
                : UnscaledLit(a.NumericLiteral!);
            var landed = new NumNodes(b).FloatResultantStore(fv, CobolRounding.Truncation, fpF.IsSingle, ecState.SizeTruncationChecking,
                FloatUnderflow.IsSizeError(ctx, fpF, phrase: false));
            var carrierType = CarrierTypes.Of(fpF.Carrier);
            return b.Convert(landed, carrierType, EmitTypeText.Is(carrierType, Primitive.Double) ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked);
        }
        // A numeric value into an image-carried fixed-point formal: a method formal is a character channel (§2023:14.2.3 GR8), so a numeric-DISPLAY formal is carried as its
        // image, and a literal-2 or an arithmetic-expression-1 has no image, only a value. GR9 fills the formal's record by "a COMPUTE statement without the ROUNDED phrase", so
        // the value is the same store the native arms below take (MethodNumericContent, one rule, two carriers), and the image is that record's storage image.
        if (stringCarried && a.Source is null && a.StringLiteral is null && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: false }
            && MethodNumericContent(a, profile) is { } imageValue)
            return NumValue.ImageOfNarrowed(b, imageValue, Required(profile, a));
        // A strong group with no character image: the argument is of the formal's type (bind proved it), so it crosses as its leaf vector, a fresh vector, so BY CONTENT is a
        // copy and BY REFERENCE is copied back. This test comes first among the group arms: StringCarried is true of every group.
        if (ActivationCrossing.LeafCarried(a.Formal)) return places.GroupLeaves(a.Source!);
        if (a.Formal.IsGroup || (stringCarried && a.Source?.Item.IsGroup == true)) return GroupArgument(b, a, sender);
        if (stringCarried) return StringArgument(b, tree, a, sender, profile);
        // The PICTURE-less carriers (object reference, data pointer, program pointer) cross verbatim: no picture, no scale and no character image, so the crossing is a
        // reference or handle copy. An address-identifier argument crosses the same verbatim carrier, its value the one address-operand node: a detached pointer value
        // (§2023:14.9.23.3 SR19).
        if (a.Address is { } ao) return parameterRecord.SetAddress(sender, ptr.AddressOperand(ao));
        // The predefined NULL (§2023:8.4.3.7 / §2023:8.4.3.10): BY CONTENT, the formal's own null, the value INITIALIZE's implicit SET TO NULL stores.
        if (a.PredefinedNull)
            return a.Formal.Pic is { Category: PicCategory.ObjectReference } ? b.Constant(crossing, null) : SeedNodes.DefaultOf(b, a.Formal.Pic!.InitialState);
        // SELF (§2023:8.4.3.8): the object the containing method runs on, the SET F5 rendering.
        if (a.SelfObject) return ObjectNodes.ReferenceAs(b, b.Load(b.ThisAt(tree.Self)), crossing, cast: false);
        if (a.IsSetFunctionPointer) return parameterRecord.SetAddress(sender, places.Read(a.Source!));   // §2023:14.2.3 GR9: a SET, which screens the address
        if (a.Formal.Pic is { Category: PicCategory.ObjectReference or PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer })
            // a universal crossing of an interface-typed reference is a cast: C# converts an interface to a class only explicitly
            return ObjectNodes.ReferenceAs(b, places.Read(a.Source!), crossing,
                cast: EmitTypeText.Same(crossing, RuntimeRefs.Types.CobolObject) && a.Source!.Item.Pic?.ObjectRef is { IsClrInterface: true });
        // Same-usage float: a BY REFERENCE pairing (§2023:14.8.2.3.2, bind-enforced), or a BY CONTENT identifier of the formal's own usage (every other BY CONTENT shape took
        // IsFloatLanding above): the float value on the item's own carrier, a same-usage transfer being §2023:14.9.25.4 GR6c's "without change".
        if (a.Formal.Pic is { IsFloat: true }) return FloatContent(b, tree, a.Source!, a.ByContent ? SendingRef.Normal : SendingRef.SameUsageMove);
        // the formal's native carrier, whatever its method stores it as: a method boundary carries the description, never the storage form
        var element = CarrierTypes.Of(a.Formal.Pic!.Carrier);
        // BY CONTENT arithmetic-expression-1 (§2023:14.9.23.2), §2023:14.8.2.3.3 2) a) and §2023:14.2.3 GR9: the formal's record is filled by "a COMPUTE statement without the
        // ROUNDED phrase", rescaled and truncated into the formal's description through the owner's profile, by the one store (NumericRenderer.StoreNode).
        if (a.ContentExpr is not null && MethodNumericContent(a, profile) is { } exprValue) return NumValue.OnCarrier(b, exprValue, a.Formal);
        if (a.ByContent && a.Source is { } cp
            && parameterRecord.ComputeSending(cp, a.Formal.Pic!) is var cx
            && (cx.Carrier is SdidiCarrier   // the COMPUTE converted it (NumericRenderer.ComputeSent), so its value may not be the item's
                || cp.Item.Pic?.Digits != a.Formal.Pic!.Digits || cp.Item.Pic?.Scale != a.Formal.Pic.Scale
                // …and the sign rule, which the digit/scale pair does not imply. §2023:14.9.25.4 GR6d.2.b: "When an unsigned numeric item is the receiving item, the ABSOLUTE
                // VALUE of the sending value is used". The reverse (unsigned → signed) needs no conversion: GR6d2a makes the sign positive and the value is unchanged.
                || (cp.Item.Pic is { Signed: true } && !a.Formal.Pic!.Signed)))
            return NumValue.OnCarrier(b, NumericRenderer.StoreNode(cx, Required(profile, a), raiseOnSizeError: ecState.SizeTruncationChecking), a.Formal);
        if (a.Source is { } np) return NativeAs(b, num.AsNum(new BoundFieldOperand(np), ReceiverContext.None).Node, element);
        // A numeric literal argument: its exact value as the (unscaled, scale) pair, stored through the formal's own profile (§2023:14.8.2.3.3 rule 2a's COMPUTE regime), through
        // the same store as the identifier and expression arms (the unsigned-wide lane and the raising kernel included), the third arm of one rule.
        return NumValue.OnCarrier(b, MethodNumericContent(a, profile)
            ?? throw new InvalidOperationException($"InvokeArgumentEmitter: the INVOKE argument for '{a.Formal.CobolName}' is neither an identifier, an expression nor a literal"), a.Formal);
    }

    private static EmitExpr Required(EmitExpr? profile, BoundInvokeArg a) =>
        profile ?? throw new InvalidOperationException($"InvokeArgumentEmitter: the numeric crossing of '{a.Formal.CobolName}' has no profile");

    /// <summary>The image crossing into a group formal, or of a group argument into a string-carried formal. BY REFERENCE allows a smaller formal (§2023:14.8.2.2 SR1, a prefix
    /// of the argument): the leading formal-width characters cross, and the write-back splices the prefix back (<see cref="InvokeArgumentStore"/>). BY CONTENT the sending image of
    /// GR4's move (<see cref="ParameterRecord.GroupMoveSender"/>) pads and truncates as a MOVE's.</summary>
    private EmitExpr GroupArgument(EmitBuilder b, BoundInvokeArg a, ArgumentSender sender)
    {
        EmitExpr read = a.ByContent && parameterRecord.GroupMoveSender(sender, a.Formal, "INVOKE argument") is { } image ? image
            : a.Source is not { } source ? throw new InvalidOperationException("an INVOKE argument into a group formal is neither an identifier, a literal nor a numeric function")
            : a.ByContent ? images.ContentImage(source) : images.BoundaryImage(source);
        // An ANY LENGTH formal takes the argument's length, never its one-symbol PICTURE's: n is "the length of the corresponding argument" (§2023:13.18.2.4 GR1b), its
        // BY CONTENT record "a data item of the same category, usage, and length as the argument" (§2023:14.2.3 GR9), an occurs-depending group's current extent
        // (ContentImage, §2023:14.8.2.2), a zero-length item when that is zero (GR1a).
        if (a.Formal is { IsGroup: false, IsAnyLength: true }) return a is { ByContent: true, Source: { } content } ? images.WholeContent(content, read) : read;
        return StringStore(b, read, b.Constant(Int, BoundaryFacts.FormalWindow(a.Formal)));
    }

    /// <summary>An argument into an elementary string-carried formal whose record no MOVE fills whole (<see cref="ParameterRecord.Moved"/>): an identifier through
    /// <see cref="StringRead"/>, and any other sender through the receiving category's one MOVE store (§2023:14.8.2.3.3 rule 2d).</summary>
    private EmitExpr StringArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, ArgumentSender sender, EmitExpr? profile)
    {
        if (a.Source is { } sp) return StringRead(b, tree, sp, a, profile);
        if (a.StringLiteral is { } slit)
            return StringStore(b, b.Constant(Str, slit.Value), b.Constant(Int, BoundaryFacts.ElementaryFormalWindow(a.Formal)));
        return converter.Convert(sender.Operand!, a.Formal);
    }

    /// <summary>The characters fitted to <paramref name="width"/> positions, padded with spaces on the right (§2023:14.9.25.4 GR6a): the alphanumeric MOVE's one fit
    /// (<see cref="AlphanumericMove.Fit(EmitBuilder, EmitExpr, EmitExpr, bool)"/>), unjustified.</summary>
    private static EmitExpr StringStore(EmitBuilder b, EmitExpr value, EmitExpr width) => AlphanumericMove.Fit(b, value, width, justified: false);

    /// <summary>An identifier argument into an elementary string-carried formal whose record no MOVE fills whole (<see cref="ParameterRecord.Moved"/>). An ANY LENGTH formal takes the
    /// argument's characters at the argument's length (ISO §2023:13.18.2.4 GR1), an occurrence out of range at its item's (<see cref="BoundaryImages.WholeContent"/>); a BY REFERENCE
    /// argument crosses as it reads. A fixed-point numeric formal carried as its image (a redefined formal) BY CONTENT from a numeric argument (a float one included:
    /// §2023:14.2.3 GR9 has no float exemption on the sender): the argument's value stored into the formal's description through the owner's profile, and the carrier that record's
    /// storage image; from any other argument, the receiving category's store (<see cref="ElementaryMoveConverter.Convert"/>).</summary>
    private EmitExpr StringRead(EmitBuilder b, TreeEmission tree, Place sp, BoundInvokeArg a, EmitExpr? profile)
    {
        var read = tree.Places.Read(sp is RefModPlace || ActivationCrossing.StringCarried(sp.Item) ? sp : new NumericImagePlace(sp));
        if (!a.ByContent || a.Formal.Pic is not { } fp) return read;
        if (a.Formal.IsAnyLength) return images.WholeContent(sp, read);
        if (fp.IsClassNumericFixedPoint && sp.DescribedItem is { Pic.IsClassNumeric: true })
            return NumValue.ImageOfNarrowed(b, NumericRenderer.StoreNode(parameterRecord.ComputeSending(sp, fp), Required(profile, a),
                raiseOnSizeError: ecState.SizeTruncationChecking), Required(profile, a));
        return converter.Convert(new BoundFieldOperand(sp), a.Formal, receiverProfile: profile);
    }

    /// <summary>A same-usage floating-point argument's value on the item's own carrier (§2023:14.9.25.4 GR6c's "without change", which a windowed binary32 decoded through binary64
    /// is not): a windowed item through the one windowed reader as a content read, any other through the §2023:14.6.13.2 GR3 read check when its sending reference is not exempt
    /// (<c>NumericRenderer.FloatCarrier</c>'s rule). BY CONTENT and BY VALUE the argument is the sending operand of a COMPUTE (§2023:14.2.3 GR9, GR10), and GR3's third exemption
    /// names a MOVE only, so <paramref name="sending"/> is an ordinary reference there; BY REFERENCE sends nothing (GR8).</summary>
    private EmitExpr FloatContent(EmitBuilder b, TreeEmission tree, Place p, SendingRef sending)
    {
        var pic = p.Item.Pic!;
        var read = tree.Places.Read(p);
        if (p.Item.StoreAsImage) return NumericRenderer.WindowedNode(read, p.Item, pic, sending, WindowedRead.Content, tree.Places.Profile(p.Item)).Node;
        return sending.FloatChecked(pic) ? new NumNodes(b).FloatSending(read) : read;
    }

    /// <summary>A native numeric value as the formal's carrier <paramref name="element"/>: the value itself, or the C# cast the activation states (<c>(T)(value)</c>).</summary>
    private static EmitExpr NativeAs(EmitBuilder b, EmitExpr value, EmitType element)
    {
        if (EmitTypeText.Same(value.Type, element)) return value;
        if (EmitTypeText.Is(value.Type, Primitive.Int128) && element is PrimitiveType carrier) return NumValue.Narrowed(b, value, carrier);
        if (EmitTypeText.Is(element, Primitive.Int128)) return NumValue.Widened(b, value) ?? throw new InvalidOperationException($"InvokeArgumentEmitter: a {EmitTypeText.Format(value.Type)} has no Int128 widening");
        if (value.Type is PrimitiveType from && element is PrimitiveType to && EmitOperators.IsConvertibleNumeric(from.Kind) && EmitOperators.IsConvertibleNumeric(to.Kind))
            return b.Convert(value, element, EmitOperators.IsWidening(from.Kind, to.Kind) ? ConversionKind.NumericWiden : ConversionKind.NumericNarrowUnchecked);
        throw new InvalidOperationException($"InvokeArgumentEmitter: an INVOKE argument's value of type {EmitTypeText.Format(value.Type)} does not cross as {EmitTypeText.Format(element)}");
    }

    /// <summary>The module's static field holding a §2023:8.5.1.12 atom array, as a node (<see cref="GroupAtomTable.RefNode"/>).</summary>
    private EmitExpr AtomsNode(EmitBuilder b, GroupAtom[] shape) => ctx.Atoms.RefNode(b, shape);

    /// <summary>A by reference argument's carrier: a view over the argument (§2023:14.2.3 GR8; <see cref="CarrierView"/>), over storage where the store overlays a variable-length
    /// argument's (<see cref="InvokeArgumentStore"/>).</summary>
    public EmitExpr ArgumentView(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, Place src, EmitType crossing, EmitExpr value)
    {
        // An argument that is characters of a cell crosses as the carrier a CALL gives it, whose parts the method reads and stores where they stand; a formal opposite a whole
        // group, or a group itself, is a window of its leading positions (§2023:14.8.2.2 rule 1), and one of ANY LENGTH is as long as its argument (§2023:13.18.2.4 GR1).
        if (EmitTypeText.Is(crossing, Primitive.String) && ActivationCrossing.Of(src) is CallCrossing.Text && !ActivationCrossing.LeafCarried(src.Item)
            && tree.Places.CharactersCarrier(src) is { } characters)
            return !a.Formal.IsAnyLength && (a.Formal.IsGroup || src.Item.IsGroup && src is not RefModPlace)
                ? images.Selected(src, crossing, b.Call(RuntimeRefs.TextViews.Window, null, characters, b.Constant(Int, BoundaryFacts.FormalWindow(a.Formal))), BoundaryFacts.FormalWindow(a.Formal))
                : images.Selected(src, crossing, characters);
        var (written, received) = CarrierView.Parameters(b, crossing);
        var store = InvokeArgumentStore(b, tree, a, src, written, received, out bool overStorage);
        // an argument or a formal that is a group crosses at the formal's width (InvokeArgumentStore's prefix splice), every other one at the argument's
        return images.Selected(src, crossing, CarrierView.Over(b, crossing, value, store, overStorage), !a.Formal.IsGroup && !src.Item.IsGroup || src is RefModPlace ? null
            : BoundaryFacts.FormalWindow(a.Formal));
    }

    /// <summary>How a store through a method formal reaches its by reference argument (ISO §2023:14.2.3 GR8): <paramref name="value"/>, in the formal's crossing form, written into
    /// the argument's own storage, the inverse of <see cref="ArgumentValue"/>, so the formal's carrier (a view over the argument) round-trips on every access. It is the write half
    /// of the view, never a copy-out after the call.
    /// <para>The two arms that overlay a variable-length argument's storage set <paramref name="overStorage"/>: their store can create occurrences of its dynamic-capacity tables,
    /// so the view is <c>ManagedPointer.OverStorage</c> and the store takes the receiving references the method made (<paramref name="received"/>; §2023:8.5.1.9.3).</para></summary>
    private EmitStmt InvokeArgumentStore(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, Place src, EmitExpr value, EmitExpr received, out bool overStorage)
    {
        var places = tree.Places;
        overStorage = false;
        if (OoSignatureNodes.VarGroupCarried(a.Formal))
        {
            // No prefix splice: a variable-length crossing carries whole components, so the write-back is the exact inverse of the read, for a FIXED-length argument, the inverse
            // of its decomposition, each component fitted to its fixed table as §2023:14.6.9.2 fits a dynamic sender into a non-dynamic receiver.
            if (FixedArgumentShapes(src, a.Formal) is var (fixedArgShape, fixedFormalShape))
                return images.BoundaryCopy(src, b.Call(RuntimeRefs.VarGroupConversion.OverlaidImage, null, images.BoundaryImage(src), AtomsNode(b, fixedArgShape), value,
                    AtomsNode(b, fixedFormalShape)));
            // …and of a variable-length argument of another shape, the formal's store overlaid on the argument's storage: its material past the formal and its components the
            // formal does not reach survive (§2023:14.2.3 GR8).
            if (VarGroupShapes(src, a.Formal) is not var (argShape, formalShape)) return places.WriteVarGroupImage(src, value, "INVOKE copy-out into");
            overStorage = true;
            return places.WriteVarGroupImage(src, b.Call(RuntimeRefs.VarGroupConversion.Overlay, null, places.VarGroupBoundaryImage(src, "INVOKE copy-out into", byReference: true),
                value, AtomsNode(b, argShape), AtomsNode(b, formalShape), received), "INVOKE copy-out into");
        }
        if (VarPlaceShapes(src, a.Formal) is var (wvArg, wvFormal))
        {
            // …and its write-back overlays the argument's storage (§2023:14.2.3 GR8): the argument's tables keep their current capacities, but for the occurrences the method
            // stored into past one (§2023:8.5.1.9.3), and its material past the formal survives.
            overStorage = true;
            return places.WriteVarGroupImage(src, b.Call(RuntimeRefs.VarGroupConversion.OverlayImage, null, places.VarGroupBoundaryImage(src, "INVOKE copy-out into", byReference: true),
                AtomsNode(b, wvArg), value, AtomsNode(b, wvFormal), received), "INVOKE copy-out into");
        }
        if (ActivationCrossing.LeafCarried(a.Formal)) return places.WriteGroupLeaves(src, value);   // the leaf vector's copy-back
        if (a.Formal.IsGroup || src.Item.IsGroup)
        {
            int fw = BoundaryFacts.FormalWindow(a.Formal);
            // The §2023:14.8.2.2 rule-1 prefix: splice the formal's characters back over the argument's leading positions, preserving the tail beyond the formal's width, a
            // to-the-end window from fw+1 (the OMITTED-length sentinel), empty when the argument is no wider than the formal: an image window the compiler chose, not a program's
            // reference modification, so it neither raises nor terminates.
            var tail = b.Call(RuntimeRefs.CobolString.Window, null, images.BoundaryImage(src), b.Constant(Int, fw + 1), b.Constant(Int, CobolString.OmittedRefModLength));
            return images.BoundaryCopy(src, b.Concat(value, tail));
        }
        // The universal crossing narrows back into the argument: §2023:14.8.2.3.2 rule 4 / §2023:14.8.2.3.3 proved the argument is of the active class, so the cast cannot fail.
        if (OoSignatureNodes.IsActiveClassFormal(a.Formal)) return tree.Places.Write(src, b.Convert(value, src.Item.ElementTreeType(), ConversionKind.Reference));
        if (src is RefModPlace) return tree.Places.Write(src, value);   // the slice is spliced back (§2023:8.4.3.3.4 GR6)
        if (ActivationCrossing.MethodCrossesAsCharacters(a.Formal))
            return tree.Places.Write(ActivationCrossing.StringCarried(src.Item) ? src : new NumericImagePlace(src), value);
        return tree.Places.Write(src, PlaceFacts.HoldsNumericImage(src) ? NumValue.ImageOfCarrier(b, value, src.Item, tree.Places.Profile(src.Item)) : value);
    }

    /// <summary>The RETURNING delivery of a typed INVOKE (§2023:14.9.23.4 GR8; §2023:14.8.3.3), the result <paramref name="result"/> stored into identifier-4 last. A pair with one
    /// variable-length side (§2023:14.8.3.2: "shall be compatible, as described in 8.5.1.12") is delivered through the pair's correspondence, a dynamic table's occurrences fitted
    /// to the fixed table (§2023:14.6.9.2), a fixed table crossing at its occurrence count (§2023:8.5.1.12.3 sentence 3), the two legs the program ABI's StoreReturn takes; a
    /// variable-length receiver of another shape takes the result rebuilt in its own; a strong group its leaf vector; any other group its whole image; an object reference
    /// "as if a SET statement were performed" (§2023:14.8.3.3 rule 1, which bind proved, an ACTIVE-CLASS result narrowed); a string result at the receiver's own length when
    /// either side is ANY LENGTH (rules 4/5); and a numeric result converted between its carrier and the receiver's image.</summary>
    public EmitStmt ReturningDelivery(EmitBuilder b, TreeEmission tree, DataItem rs, Place recv, EmitExpr result)
    {
        var places = tree.Places;
        const string Context = "INVOKE RETURNING delivery into";
        if (OoSignatureNodes.VarGroupCarried(rs) && recv.DescribedItem is { } ri && ActivationCrossing.Of(recv) is not CallCrossing.VarGroup && ItemCategory.IsGroupItem(ri)
            && VariableLengthCompatibility.GroupAtoms(rs) is { } rsShape && VariableLengthCompatibility.GroupAtoms(ri) is { } riShape)
            return images.BoundaryStore(recv, b.Call(RuntimeRefs.VarGroupConversion.ToImage, null, result, AtomsNode(b, rsShape), AtomsNode(b, riShape), b.Constant(Int, ri.ImageWidth)));
        if (OoSignatureNodes.VarGroupCarried(rs))
            return places.WriteVarGroupImage(recv, VarGroupShapes(recv, rs) is var (recvShape, sendShape)
                ? b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, result, AtomsNode(b, sendShape), AtomsNode(b, recvShape))
                : result, Context);
        if (ItemCategory.IsGroupItem(rs) && VarPlaceShapes(recv, rs) is var (recvVarShape, rsFixedShape))
            return places.WriteVarGroupImage(recv, b.Call(RuntimeRefs.VarGroupConversion.FromImage, null, result, AtomsNode(b, rsFixedShape), AtomsNode(b, recvVarShape)), Context);
        if (ActivationCrossing.LeafCarried(rs)) return places.WriteGroupLeaves(recv, result);
        if (rs.IsGroup || recv.Item.IsGroup) return images.BoundaryStore(recv, result);
        if (recv is RefModPlace) return tree.Places.Write(recv, result);
        if (recv.Item.Pic is { Category: PicCategory.ObjectReference }) return tree.Places.Write(recv, ObjectNodes.AsObjectOf(b, result, recv));
        bool retString = ActivationCrossing.MethodCrossesAsCharacters(rs);
        if (retString == ActivationCrossing.StringCarried(recv.Item))
            return tree.Places.Write(recv,
                recv.Item.IsAnyLength ? StringStore(b, result, b.Call(RuntimeRefs.String.get_Length, tree.Places.Read(recv)))
                : rs.IsAnyLength && recv.Item.Pic is { } rvp ? StringStore(b, result, b.Constant(Int, Math.Max(1, rvp.Length)))
                : result);
        var profile = places.Profile(recv.Item);
        return tree.Places.Write(recv, retString ? NumValue.CarrierOfImage(b, result, recv.Item, profile) : NumValue.ImageOfCarrier(b, result, recv.Item, profile));
    }

    /// <summary>True when a BY CONTENT argument lands in a floating-point method formal by the §2023:14.2.3 GR9 COMPUTE: the formal is floating-point, and the argument is a
    /// literal-2, an arithmetic expression or an identifier that is not a same-usage float, or one whose value that COMPUTE converts (<see cref="ParameterRecord.ComputeConverts"/>);
    /// any other same-usage float identifier crosses verbatim, the value the COMPUTE stores. One predicate, for the arm that lands and the arms that must leave the same-usage crossing alone.</summary>
    private bool IsFloatLanding(BoundInvokeArg a) =>
        a.ByContent && !a.Formal.IsGroup && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: true } fp
        && !(a.Source?.Item.Pic is { IsFloat: true } sp && sp.Usage == fp.Usage && !parameterRecord.ComputeConverts(a.Source, fp));

    /// <summary>The stored unscaled value a literal-2 or arithmetic-expression-1 argument takes in a fixed-point numeric method formal: §2023:14.2.3 GR9's "COMPUTE statement without
    /// the ROUNDED phrase", the one numeric store (<see cref="NumericRenderer.StoreNode"/>, its SDIDI lane and raising kernel) into the formal's scale through the owner's profile,
    /// the literal the exact scaled integer of both notations. Null when the argument is neither.</summary>
    private EmitExpr? MethodNumericContent(BoundInvokeArg a, EmitExpr? profile)
    {
        NumX? value = a.ContentExpr is { } cex ? parameterRecord.ComputeSending(cex, a.Formal.Pic!)
            : a.NumericLiteral is { } lit ? UnscaledLit(lit)
            : null;
        return value is not { } v ? null : NumericRenderer.StoreNode(v, Required(profile, a), raiseOnSizeError: ecState.SizeTruncationChecking);
    }

    /// <summary>The two §2023:8.5.1.12 shapes of a FIXED-length group argument and the variable-length group formal it meets:
    /// what <c>VarGroupConversion.FromImage</c> / <c>OverlaidImage</c> convert between; null when the
    /// argument is itself variable-length (it composes its own carrier) or is not a group place a shape can be stated for.
    /// A redefinition or cell view of a group is that group's storage and has its shape like any other (a group passed BY
    /// REFERENCE is claimed onto a cell, the INVOKE twin of <c>ArgumentFacts.BoundaryAtomsNode</c>); a
    /// reference-modified operand denotes no item, so it has none. Bind has already run the §2023:8.5.1.12 relation, so the
    /// pair is compatible here, as it is for a MOVE.</summary>
    private static (GroupAtom[] Argument, GroupAtom[] Formal)? FixedArgumentShapes(Place arg, DataItem formal) =>
        ActivationCrossing.Of(arg) is not CallCrossing.VarGroup
        && arg.DescribedItem is { OccurrenceImageCapable: true } item
        && VariableLengthCompatibility.GroupAtoms(item) is { } argShape
        && VariableLengthCompatibility.GroupAtoms(formal) is { } formalShape
            ? (argShape, formalShape)
            : null;

    /// <summary>The mirror of <see cref="FixedArgumentShapes"/>: the shapes of the variable-length
    /// group place <paramref name="varSide"/> and of the fixed-length group <paramref name="fixedSide"/> it meets, a
    /// variable-length argument into a fixed-length group formal, or a RETURNING pair with one side of each (§2023:14.8.2.2 /
    /// §2023:14.8.3.2: "shall be compatible, as described in 8.5.1.12"). Null for any other pair, including two
    /// variable-length groups, which cross component-wise (<see cref="VarGroupShapes"/>).</summary>
    private static (GroupAtom[] Variable, GroupAtom[] Fixed)? VarPlaceShapes(Place varSide, DataItem fixedSide) =>
        ActivationCrossing.Of(varSide) is CallCrossing.VarGroup && ItemCategory.IsGroupItem(fixedSide)
        && !VariableLengthCompatibility.IsVariableLength(fixedSide)
        && VariableLengthCompatibility.GroupAtoms(varSide.Item) is { } varShape
        && VariableLengthCompatibility.GroupAtoms(fixedSide) is { } fixedShape
            ? (varShape, fixedShape)
            : null;

    /// <summary>The §2023:8.5.1.12 atoms of the variable-length group place <paramref name="place"/> and of the
    /// variable-length group <paramref name="other"/> it crosses to or from, when the two are of different shapes:
    /// compatible (bind proved it) but not carried alike, so the carrier is rebuilt (<c>VarGroupConversion.Reshape</c>) and a
    /// store overlaid back (<c>VarGroupConversion.Overlay</c>). Null when the shapes are the same (the carrier
    /// crosses as it is) or either side is not a variable-length group.</summary>
    private static (GroupAtom[] PlaceShape, GroupAtom[] OtherShape)? VarGroupShapes(Place place, DataItem other) =>
        ActivationCrossing.Of(place) is CallCrossing.VarGroup && place.DescribedItem is { } item
        && VariableLengthCompatibility.IsVariableLength(other)
        && VariableLengthCompatibility.GroupAtoms(item) is { } placeShape
        && VariableLengthCompatibility.GroupAtoms(other) is { } otherShape
        && !GroupCompatibility.SameShape(placeShape, otherShape)
            ? (placeShape, otherShape)
            : null;
}
