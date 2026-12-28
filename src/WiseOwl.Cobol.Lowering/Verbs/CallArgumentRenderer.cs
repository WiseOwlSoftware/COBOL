// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The arguments of a CALL or a function activation as emit-tree nodes (ISO §2023:14.2.3 GR8 to GR10, §2023:14.9.4.4 GR3a, GR3d, GR11 and GR12; the
/// InterProgramCommunication family): one <c>CobolArg</c> per argument (<see cref="Arg"/>) and for the RETURNING item (<see cref="ReturningArg"/>), built from the one classification of a
/// place's crossing (<see cref="ActivationCrossing"/>), so the activating element's carrier and the activated element's formal cannot drift apart. A BY REFERENCE carrier is an
/// accessor over the argument's storage (<c>ManagedPointer&lt;T&gt;.OverField</c>, GR8's "same storage area") whose lambdas read the CALL's identified storage through the CALL's closure
/// environment (<see cref="CallSiteEmitter.EmitCall"/>); a BY CONTENT or BY VALUE carrier is a snapshot cell (GR9, GR10). The activated half is <see cref="ActivatedFormalEmitter"/>.
/// </summary>
internal sealed class CallArgumentRenderer(EmitContext ctx, NumericRenderer num, EcState ecState, ParameterRecord record, PtrEmitter ptr, BoundaryImages images, ArgumentFacts facts, MoveSendingNodes sending)
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Real = new(Primitive.Double);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly EmitType Pointer = RuntimeRefs.Types.ManagedPointer;
    private static readonly EmitType NullableSending = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.MoveSending]);
    private static readonly EmitType AtomArray = new ArrayType(RuntimeRefs.Types.GroupAtom);
    private static readonly EmitType VarGroup = RuntimeRefs.Types.CobolVarGroup;
    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);
    private static readonly EmitType NullableExactCell = new NullableType(new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [RuntimeRefs.Types.CobolExact]));
    private static readonly EmitType NullableRounding = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolRounding]);

    private TreeEmission Tree => ctx.RequiredTree("an activation");

    private EmitBuilder B => Tree.Builder;

    /// <summary>The <c>CobolArg</c> of one bound argument (caller side): the carrier (<see cref="ArgCarrier"/>), landed for a known numeric formal
    /// (<see cref="LandedForFormal"/>, §2023:14.2.3 GR9/GR10), described for §2023:14.9.4.4 GR3d (<see cref="Described(BoundCallArg, EmitExpr, bool)"/>), and, at a site that leaves the
    /// crossing to the activation boundary, with GR9's sending operands stated, the MOVE's (<see cref="MoveSendingNodes.WithMoveSending"/>) and the COMPUTE's
    /// (<see cref="WithComputeSending"/>). BY CONTENT and BY VALUE snapshot the value at CALL initiation,
    /// which also realizes GR3a's once-only evaluation for those modes.</summary>
    public EmitExpr Arg(BoundCallArg a, bool describe, bool landsAtRunTime)
    {
        var built = Described(a, LandedForFormal(a, ArgCarrier(a)), describe);
        return landsAtRunTime ? WithComputeSending(a, sending.WithMoveSending(a, built)) : built;
    }

    /// <summary>The activating element's half of the COMPUTE of §2023:14.2.3 GR9 and GR10 at a site that cannot see the formal: the argument <paramref name="built"/> with the value
    /// that statement transfers stated (<c>CobolArg.ComputeSent</c>) where its operand conversion may give another than the item's own, for the activation boundary to land. A
    /// computed value states it with its cell (<see cref="ExactArg"/>).</summary>
    private EmitExpr WithComputeSending(BoundCallArg a, EmitExpr built)
    {
        if (a.Omitted || a.Mode is CobolPassMode.Reference || a.Formal is not null || a.Place is not { DescribedItem.Pic.IsClassNumeric: true } p
            || record.ComputeSending(p) is not { } value) return built;
        var b = B;
        EmitExpr sent = Cell(RuntimeRefs.Types.CobolExact, NumericRenderer.ExactOperandNode(value));
        var stated = ctx.Element.WholeFormalProbe(p) is { } probe ? b.Conditional(facts.Omitted(probe), b.Constant(NullableExactCell, null), sent) : sent;
        return record.FormalChoosesArithmetic ? b.Call(RuntimeRefs.CobolArgAdapt.WithStandardSending, null, built, stated)
            : b.CloneWith(built, b.PropertyInit(RuntimeRefs.CobolArg.ComputeSent, stated));
    }

    /// <summary><c>new CobolArg(mode, carrier, num, atoms, Length, Description, Area, Sending)</c>, every argument stated (the C# printer leaves out the trailing ones at their defaults).</summary>
    private EmitExpr NewArg(CobolPassMode mode, EmitExpr carrier, EmitExpr? profile = null, EmitExpr? atoms = null, EmitExpr? area = null)
    {
        var b = B;
        return b.New(RuntimeRefs.CobolArg.New, Mode(mode), AsPointer(carrier), NullableProfileOf(profile), atoms ?? b.Constant(AtomArray, null),
            b.Constant(Int, CobolArg.Unstated), b.Constant(RuntimeRefs.Types.ActivationDescription, null), area ?? b.Constant(RuntimeRefs.Types.CellPointer, null),
            b.Constant(NullableSending, null));
    }

    /// <summary>The argument that is the value <paramref name="value"/> of the CLR type <paramref name="type"/>, which no data item or operand states: SELF.</summary>
    public EmitExpr ObjectArgument(CobolPassMode mode, EmitType type, EmitExpr value) => NewArg(mode, Cell(type, value));

    private EmitExpr Mode(CobolPassMode mode) => B.Constant(RuntimeRefs.Types.CobolPassMode, (int)mode);

    /// <summary>A carrier as the <c>ManagedPointer</c> the argument holds: a <c>ManagedPointer&lt;T&gt;</c> upcast, which C# and the IL leave implicit.</summary>
    private EmitExpr AsPointer(EmitExpr carrier) =>
        EmitTypeText.Same(carrier.Type, Pointer) ? carrier : B.Convert(carrier, Pointer, ConversionKind.Reference);

    private EmitExpr NullableProfileOf(EmitExpr? profile) =>
        profile is null ? B.Constant(NullableProfile, null) : B.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), profile);

    /// <summary><c>ManagedPointer&lt;T&gt;.Cell(value)</c>: a detached cell holding <paramref name="value"/>.</summary>
    private EmitExpr Cell(EmitType carrier, EmitExpr value) => B.Call(RuntimeRefs.ManagedPointer_1.Cell.On(carrier), null, value);

    /// <summary>A construct the compiler gives no argument value: <c>NotImplemented.Value&lt;string&gt;(feature)</c>, which fails loud when it is reached.</summary>
    private EmitExpr LoudText(string feature) => new NumNodes(B).Loud(Text, feature);

    /// <summary>The argument's <c>CobolArg</c> before the §2023:14.2.3 GR9/GR10 landing <see cref="LandedForFormal"/> wraps around it.</summary>
    private EmitExpr ArgCarrier(BoundCallArg a)
    {
        var b = B;
        // §2023:14.9.4.4 GR11: the omitted argument crosses as the NULL carrier, CobolArgAdapt.Present answers false, the formal's adapters hand out the omitted carrier
        // (the GR12 raise belongs to a reference to the formal), and a forwarded omitted formal stays omitted (GR1c) because IsNull rides the carrier itself.
        if (a.Omitted) return NewArg(CobolPassMode.Reference, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)));
        if (a.Place is { } p) return PlaceArg(a, p);
        // The record of a known formal that a MOVE fills (ParameterRecord): "a program for which there is a program-specifier", a NESTED CALL and a function (§2023:14.2.3 GR9).
        var sender = ArgumentSender.Of(a);
        if (ContentFormal(a) is { } formal && (record.Moved(sender, formal) ?? record.GroupMoveSender(sender, formal, "CALL argument")) is { } characters)
            return MovedArg(Cell(Text, characters));
        // §2023:14.9.4.2 Format 2's boolean-expression-1 with no formal known crosses as itself at the length §2023:8.8.2 rule 10 gives it (GR9's first regime).
        if (a.ContentBool is { } cb) return NewArg(a.Mode, Cell(Text, BooleanRenderer.Node(cb, num)));
        // An address-identifier crosses as a detached pointer value in every mode: §2023:14.9.4.3 SR4 makes it a sending operand even BY REFERENCE and SR5 withholds the
        // receiving role, so the carrier is a cell holding "the unique data item of class pointer" §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 create (Annex D.6.5.6.4: "it will
        // never be updated even when passed by reference"). The mode still rides the wire for the activated element's adapters.
        if (a.Address is { } address)
        {
            var value = record.SetAddress(sender, ptr.AddressOperand(address, callArgument: true));
            var argument = NewArg(a.Mode, address.Data is null ? Cell(value.Type, value) : Cell(Pointer, AsPointer(value)));
            return address.LocatesFunctionAtRunTime && a.IsSetFunctionPointer ? ptr.SentByActivation(argument) : argument;
        }
        return ValueArg(a);
    }

    /// <summary>The <c>CobolArg</c> of an argument that is a data item (<see cref="ArgCarrier"/>), with the argument's carried description (<see cref="ArgumentFacts.PlaceDescription"/>):
    /// its whole numeric profile, because a formal that sees this storage as characters sees its representation (§2023:14.2.3 GR8 / GR9's first branch), and a group's
    /// §2023:8.5.1.12 layout, the one description a variable-length group formal needs to meet a fixed-length group argument (§2023:14.8.2.2).</summary>
    private EmitExpr PlaceArg(BoundCallArg a, Place p)
    {
        var b = B;
        var (profile, atoms) = facts.PlaceDescription(p);
        // Only a group with no boundary image at all (a pointer or object-class leaf, a variable-length shape outside the current-extent gate) is loud: §2023:14.8.2.2
        // admits a variable-length group across the boundary "subject to compatibility as described in 8.5.1.12", checked at bind.
        if (BoundaryFacts.HasNoBoundaryImage(p))
            return NewArg(a.Mode, Cell(Text, LoudText(ImagelessGroup.Reason(p.Item, "CALL USING group"))));
        // Forwarding a formal parameter as an argument, §2023:8.8.4.8.4 GR1c and §2023:14.9.4.4 GR12, for every passing mode and every residency: omission is
        // transitive through any number of forwardings, and GR12 exempts this reference form ("except as an argument"), so the forward must not read the formal either.
        // WholeFormal recognizes the case structurally, so a SUBITEM or subscripted reference keeps the ordinary build and still raises inside an omitted formal.
        var forward = WholeFormal(p);
        var probe = ctx.Element.WholeFormalProbe(p);
        if (a.Mode == CobolPassMode.Reference)
        {
            // A carrier-resident formal's carrier is the caller's storage (GR8), so passing it through is both the presence fact and the aliasing, and its argument's AREA
            // rides along, so an area formal of the next activation is laid over the same positions.
            if (forward is { CarrierResident: true } resident)
                return NewArg(CobolPassMode.Reference, ActivatedFormalEmitter.CarrierPointer(b, Tree, resident, ctx.Element.FormalCrossings[resident]), profile, atoms, facts.ArgumentAreaNode(p));
            // ...and a carrier-resident METHOD formal's carrier is its method local, which stands for the argument's storage in the same way. It holds a cell of the formal's
            // initial state when the formal was omitted, so the presence is carried on from the formal's flag (GR1c).
            if (facts.ResidentMethodFormal(p) is { } local)
                return NewArg(CobolPassMode.Reference, Forwarded(probe, b.Load(b.LocalAt(local))), profile, atoms, facts.ArgumentAreaNode(p));
            // A formal that is not carrier-resident (an area formal, a variable-length group's image) is passed on as a fresh view over its storage, and only the presence is
            // taken from the incoming carrier: rebuilding it unconditionally would make an omitted group formal arrive at the next activation as present.
            return NewArg(CobolPassMode.Reference, Forwarded(probe, RefCarrier(p)), profile, atoms, facts.ArgumentAreaNode(p));
        }
        // The record of a known formal that a MOVE fills (ParameterRecord), read through the same omitted-formal guard as the snapshot below (§2023:8.8.4.8.4 GR1c,
        // §2023:14.9.4.4 GR12): an elementary formal's whole record has no numeric description of the argument's, a group formal's sending image keeps it.
        var sender = ArgumentSender.Of(a);
        if (ContentFormal(a) is { } formal)
        {
            if (record.Moved(sender, formal) is { } moved) return MovedArg(Forwarded(probe, Cell(Text, moved)));
            if (record.GroupMoveSender(sender, formal, "CALL argument") is { } image) return NewArg(a.Mode, Forwarded(probe, Cell(Text, image)), profile, atoms);
        }
        // …and an argument GR9/GR10's COMPUTE sends is a sending operand, so its content is checked where it is read (§2023:14.6.13.2 GR2, GR3).
        if (ComputeConverted(a, p) is { } converted)
            return probe is null ? converted
                : b.Conditional(facts.Omitted(probe), NewArg(a.Mode, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), profile, atoms), converted);
        if (ComputeSender(a, p) is { } computed)
            return NewArg(a.Mode, Forwarded(probe, computed), profile, atoms);
        // BY CONTENT, "a record … allocated by the activating element" (GR9), and BY VALUE with an identifier argument (a function's BY VALUE formal, §2023:8.4.3.2.4 GR5c):
        // both are value snapshots at activation initiation. The snapshot reads the operand, so a forwarded formal's read is guarded (GR12), which also carries the
        // omission on (GR1c). A GROUP whose values ride managed slots crosses BY CONTENT as its detached record (ContentRecord), which the formal of the same type is laid
        // over; its carrier is read only by a formal that cannot be, so it is a view, read when (if ever) it is asked for.
        var contentRecord = ContentRecordArea(a, p);
        EmitExpr snapshot = contentRecord is not null
            ? CarrierView.ReadOnly(b, Text, images.ContentImage(p))
            : ActivationCrossing.Of(p) switch
            {
                CallCrossing.VarGroup => Cell(VarGroup, Tree.Places.VarGroupContentImage(p, "CALL argument")),
                CallCrossing.Text => Cell(Text, images.WholeContent(p, images.ContentImage(p))),
                // Native and Managed both snapshot the storage's own value into a detached cell of its own carrier: GR9/GR10's allocated record, whose filling is "a COMPUTE
                // statement without the ROUNDED phrase" for a numeric formal and "a SET statement" for one of class object or pointer.
                _ => Cell(p.Item.ElementTreeType(), record.SetAddress(sender, CarrierRead(p))),
            };
        var argument = NewArg(a.Mode, Forwarded(probe, snapshot), profile, atoms, contentRecord);
        // an OCCURS DEPENDING group's length by content is its current one (§2023:14.8.2.2), which the image of packed occurrences does not tell
        if (VariableLengthCompatibility.GroupAtoms(p.Item) is not { } shape || Tree.Places.OccurrencesInUse(p, shape) is not { } count) return argument;
        return b.CloneWith(argument, b.PropertyInit(RuntimeRefs.CobolArg.Occurrences,
            probe is null ? count : b.Conditional(facts.Omitted(probe), b.Constant(Int, CobolArg.Unstated), count)));
    }

    /// <summary>The carrier of a numeric item that §2023:14.2.3 GR9 or GR10 sends in "a COMPUTE statement without the ROUNDED phrase", read as that statement's sending operand
    /// (§2023:14.6.13.2): the image of a fixed-point item, whose incompatible content is GR2's EC-DATA-INCOMPATIBLE, and the value of a standard floating-point one, whose NaN or
    /// infinity is GR3's EC-DATA-NOT-FINITE. The formal is numeric where this site knows it (<see cref="RecordFill.Compute"/>), and BY VALUE whether or not it does, because
    /// §2023:14.9.4.3 SR22 admits no other argument of class numeric there. Null for every other argument: one that is not numeric, one that is moved or set, a native fixed-point
    /// item (it holds no incompatible content), and a BY CONTENT argument whose formal this site does not know, which is read by <see cref="MoveSendingNodes.WithMoveSending"/>.</summary>
    private EmitExpr? ComputeSender(BoundCallArg a, Place p)
    {
        if (p.DescribedItem is not { Pic: { IsClassNumeric: true } pic } item || !SentByCompute(a)) return null;
        if (!pic.IsFloat)
            return BoundaryFacts.IsImageCarriedNumeric(p)
                ? Cell(Text, B.Call(RuntimeRefs.NumericImage.SendingImage, null, Tree.Places.Read(p), Tree.Places.Profile(item)))
                : null;
        if (!SendingRef.Normal.FloatChecked(pic)) return null;
        var value = NumericRenderer.FloatCarrier(Tree.Places, p, SendingRef.Normal);
        return Cell(value.Type, value);
    }

    /// <summary>Whether a COMPUTE sends this argument by content or by value (<see cref="ComputeSender"/>).</summary>
    private static bool SentByCompute(BoundCallArg a) =>
        a.Formal is { } formal ? ParameterRecord.FillOf(formal) is RecordFill.Compute : a.Mode is CobolPassMode.Value;

    /// <summary>The argument of a numeric item whose value that COMPUTE's operand conversion may change (<see cref="ParameterRecord.ComputeConverts"/>), crossing as the value
    /// converted. Null for every other argument: its value is the same either way, and its own carrier crosses.</summary>
    private EmitExpr? ComputeConverted(BoundCallArg a, Place p) =>
        p.DescribedItem is { Pic.IsClassNumeric: true } && a.Formal?.Pic is { } formal && SentByCompute(a) && record.ComputeConverts(p, formal)
            ? DecimalArg(a.Mode, record.ComputeResultant(formal), record.ComputeSending(p, formal))
            : null;

    /// <summary>The formal parameter whose allocated record this argument's value fills (§2023:14.2.3 GR9's second regime), when the activating element knows it: a BY CONTENT
    /// argument's, or null. BY VALUE has no MOVE (GR10 names only the COMPUTE and the SET).</summary>
    private static DataItem? ContentFormal(BoundCallArg a) => !a.Omitted && a.Mode is CobolPassMode.Content ? a.Formal : null;

    /// <summary>The <c>CobolArg</c> of an argument that is no data item (<see cref="ArgCarrier"/>) and whose record no MOVE fills: a literal, a figurative constant, an arithmetic
    /// expression, a function value or NULL.</summary>
    private EmitExpr ValueArg(BoundCallArg a)
    {
        var b = B;
        switch (a.Value)
        {
            case BoundStringLiteral s:
                return NewArg(a.Mode, Cell(Text, b.Constant(Text, s.Value)));
            // The greatest or lowest value of a floating-point item (BoundNumLiteral.Carrier) is that binary value, not the decimal its text shows, so it crosses as the
            // function's value it is.
            case BoundNumericLiteral { Carrier: { } carrier } extreme:
                return ComputedArg(a, new BoundComputedOperand(new BoundNumLiteral(extreme.Text, carrier)));
            case BoundNumericLiteral n:
                return NumericLiteralArg(a.Mode, n.Text);
            // A character-valued intrinsic function-identifier crosses as a string: §2023:15.4 puts the returned value in "a temporary elementary data item" of the
            // function's category, so it crosses exactly as a nonnumeric literal of that category does.
            case BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } } sc:
                return NewArg(a.Mode, Cell(Text, new OperandCharacters(num).AsString(sc)));
            case BoundComputedOperand expr:
                return ComputedArg(a, expr);
            // NULL is an identifier, not a fill (§2023:8.4.3.1.2 Format 8, §2023:8.4.3.10.3 SR1a): it crosses in its own mode as the storage-free NULL carrier whose value the
            // formal's own slot adapter supplies (§2023:14.8.2.3.3 hands it to a pointer or object-reference formal by a SET).
            case BoundPredefinedNull:
                return NewArg(a.Mode, b.Load(b.FieldAt(null, RuntimeRefs.PredefinedNullArgument.Instance)));
            // A figurative constant or ALL literal is one occurrence of its characters (ParameterRecord.Fill, §2023:8.3.3.6.4 GR2).
            case BoundAllLiteral or BoundFigurative:
                return NewArg(CobolPassMode.Content, Cell(Text, record.Fill(a.Value, a.Formal)));
            default:
                return NewArg(CobolPassMode.Content, Cell(Text, LoudText("CALL USING argument form")));
        }
    }

    /// <summary>An arithmetic expression or NUMERIC function value snapshots its computed value (§2023:14.2.3 GR9/GR10; a CALL's BY VALUE argument binds Mode=Value, a
    /// function's expression argument to a BY REFERENCE formal Mode=Content per §2023:8.4.3.2.4 GR5b).
    /// <list type="bullet">
    ///   <item>It is evaluated for the formal's description when the activating element knows it: GR9's second branch and GR10 make the crossing "a COMPUTE statement without
    ///     the ROUNDED phrase" into a record of the formal's description, so a quotient lands at the formal's fraction digits (`AS NESTED USING BY VALUE 1 / 3` into
    ///     PIC S9(5)V9(20) is not cut to 6 places). Where the formal is not seen it is evaluated for any numeric formal (<see cref="ReceiverContext.Unseen"/>), and the
    ///     activation boundary makes that statement's transfer.</item>
    ///   <item>An SDIDI value, an engine's approximation and an exact value past the <c>Int128</c> cell cross with every digit (<c>CobolArgAdapt.ComputedValue</c>), so the
    ///     formal's description alone cuts them; into a floating-point formal this site sees an SDIDI value crosses as the binary64 the COMPUTE stores there.</item>
    ///   <item>The float lane crosses as a float (`01 F FLOAT-LONG VALUE 1.5` to a PIC S9(3)V99 formal is 001.50, GR10), and the fixed-point lane as an Int128 cell, the
    ///     conversion widening: a narrowing would cross an argument beyond 18 digits as its modular low-order bits.</item>
    /// </list></summary>
    private EmitExpr ComputedArg(BoundCallArg a, BoundComputedOperand expr)
    {
        PicInfo? seen = !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value && a.Formal is { } formal && ParameterRecord.FillOf(formal) is RecordFill.Compute ? formal.Pic : null;
        if (seen is null) return UnseenArg(a, expr.Expr);
        ReceiverContext rcv = record.ComputeResultant(seen);
        NumX rendered = record.ComputeSending(expr.Expr, seen);
        // A value landed for an unsigned 16-byte formal reaches 2^128 − 1, past the Int128 cell: it crosses in the formal's own carrier, of the formal's description.
        if (rendered.Carrier is UnsignedWideCarrier && rcv.UnsignedWide && rendered.Scale == rcv.Scale)
            return NewArg(a.Mode, Cell(rendered.Node.Type, rendered.Node), NumProfileTree.Of(seen, ctx.SignEncoding));
        rendered = NumericRenderer.DeU(rendered);
        // The COMPUTE into a known formal has made its operand conversion (ParameterRecord.ComputeSending), in the arithmetic that is its own.
        return rendered.Carrier is SdidiCarrier ? DecimalArg(a.Mode, rcv, rendered) : CellArg(a.Mode, rendered);
    }

    /// <summary>The argument of a computed value whose formal is not seen. The COMPUTE of the crossing forms its expression for its resultant, and the activation boundary, which knows
    /// the formal, takes the one it is formed for: by native arithmetic for a formal of a native usage, where the formal chooses the arithmetic
    /// (<see cref="ParameterRecord.FormalChoosesArithmetic"/>) and the operands have not (<c>CobolArg.NativeSent</c>), and in binary64 for a floating-point one
    /// (<see cref="FormedArg"/>). Its operands are read for each, and a function whose evaluation changes the next one's value is evaluated once
    /// (<see cref="NumericRenderer.EvaluateEffectsOnce"/>). The conditions of the evaluation are the first one's: what another could not hold is the size error of the store.</summary>
    private EmitExpr UnseenArg(BoundCallArg a, BoundExpr value)
    {
        if (a.Formal is not null) return ValueArg(a.Mode, value, ReceiverContext.Unseen(ecState.EnabledChecks));   // no COMPUTE fills its record
        using var once = num.EvaluateEffectsOnce();
        var argument = FormedArg(a.Mode, value, ecState.EnabledChecks);
        if (record.FormalChoosesArithmetic && value.NativeArithmeticOperation is not true)
            argument = B.CloneWith(argument, B.PropertyInit(RuntimeRefs.CobolArg.NativeSent,
                Cell(RuntimeRefs.Types.CobolArg, FormedArg(a.Mode, once.Native(value), SizeChecks.None))));
        return once.Evaluated(argument);
    }

    /// <summary><paramref name="value"/> in its own arithmetic, for any formal, and where it depends on the kind of its resultant (<see cref="NumericRenderer.DependsOnResultant"/>) for a
    /// floating-point one too (<c>CobolArg.FloatSent</c>).</summary>
    private EmitExpr FormedArg(CobolPassMode mode, BoundExpr value, SizeChecks checks)
    {
        var b = B;
        var argument = ValueArg(mode, value, ReceiverContext.Unseen(checks));
        return !num.DependsOnResultant(value, scaleOnly: false) ? argument
            : b.CloneWith(argument, b.PropertyInit(RuntimeRefs.CobolArg.FloatSent, Cell(RuntimeRefs.Types.CobolArg, ValueArg(mode, value, ReceiverContext.UnseenFloat))));
    }

    /// <summary><paramref name="value"/> evaluated for <paramref name="resultant"/>. It crosses with every digit, unless its cell holds them as they are: a scaled value, or the content
    /// of a floating-point item.</summary>
    private EmitExpr ValueArg(CobolPassMode mode, BoundExpr value, in ReceiverContext resultant)
    {
        using var arithmetic = ctx.InOperationArithmetic(value);
        NumX x = num.Render(value, resultant, outermost: true, keepWide: true);
        if (resultant.Receiverless) x = num.ComputeSent(x, rounded: true);
        x = NumericRenderer.DeU(NumericRenderer.ExactWhole(x));
        return num.SdidiOfNode(x) is not null || x.Carrier is not (ScaledCarrier or Binary64Carrier { Approximate: false }) ? ExactArg(mode, x) : CellArg(mode, x);
    }

    /// <summary>The argument of a value a cell holds as it is: a binary64 as itself, of its kind, which the landing at the formal asks (an engine's approximation lands by its shortest
    /// decimal), and a fixed-point value at its scale.</summary>
    private EmitExpr CellArg(CobolPassMode mode, NumX x)
    {
        var b = B;
        if (x.Carrier is not Binary64Carrier real) return NewArg(mode, Cell(Wide, sending.ToWide(x.Node)), ValueProfile(38, x.Scale, signed: true));
        var argument = NewArg(mode, Cell(Real, sending.ToReal(x.Node)));
        return real.Kind == FloatKind.Long ? argument : b.CloneWith(argument, b.PropertyInit(RuntimeRefs.CobolArg.ExpressionKind, new NumNodes(b).Kind(real.Kind)));
    }

    /// <summary>The argument of an SDIDI value sent to <paramref name="resultant"/>: the binary64 the COMPUTE stores in a floating-point one, else the value itself
    /// (<see cref="ExactArg"/>).</summary>
    private EmitExpr DecimalArg(CobolPassMode mode, in ReceiverContext resultant, NumX dec) =>
        resultant.Real
            ? NewArg(mode, Cell(Real, sending.ToReal(new NumNodes(B).FloatResultantStore(dec, resultant.Rounding, resultant.Single,
                raise: ecState.SizeTruncationChecking, resultant.UnderflowIsSizeError ?? false))))
            : ExactArg(mode, dec);

    /// <summary><c>CobolArgAdapt.ComputedValue(mode, value, signEncoding, intermediateRounding)</c>: a computed value crossing with every digit. A standard intermediate data item is
    /// rounded where the COMPUTE of the crossing moves it (§2002:8.8.1.3.1.3 situation 3), and nowhere else.</summary>
    private EmitExpr ExactArg(CobolPassMode mode, NumX value)
    {
        var b = B;
        EmitExpr rounding = num.StandardIntermediate && value.Carrier is SdidiCarrier
            ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.CobolRounding), new NumNodes(b).Mode(num.SidiRoundingOf))
            : b.Constant(NullableRounding, null);
        return b.Call(RuntimeRefs.CobolArgAdapt.ComputedValue, null, Mode(mode), NumericRenderer.ExactOperandNode(value),
            b.Constant(RuntimeRefs.Types.SignEncoding, (int)ctx.SignEncoding), rounding);
    }

    /// <summary>A native or managed place's value as its item's carrier type (<c>ElementTreeType</c>), the type the argument's cell is of.</summary>
    private EmitExpr CarrierRead(Place p) => CarrierValue(p.Item.ElementTreeType(), Tree.Places.Read(p));

    /// <summary>A read as the carrier type: the read itself, or its upcast to an object reference's carrier. The read and the carrier are of one type for every native
    /// and managed item (the carrier is the storage, §2023:14.2.3 GR8), so any other pair is a defect.</summary>
    private EmitExpr CarrierValue(EmitType carrier, EmitExpr read) =>
        EmitTypeText.Same(read.Type, carrier) ? read
        : read.Type is not PrimitiveType && carrier is not PrimitiveType ? B.Convert(read, carrier, ConversionKind.Reference, isImplicit: true)
        : throw new InvalidOperationException($"internal: a CALL argument's read of type {EmitTypeText.Format(read.Type)} is not of its carrier type {EmitTypeText.Format(carrier)}");

    /// <summary>The one numeric-LITERAL argument carrier, for every notation and every pass mode: the <c>(unscaled value, scale)</c> pair
    /// <see cref="NumericLiteral.TryUnscaledParts"/> derives exactly from the literal (§2023:8.3.3.3.2 rule 4; §2023:8.3.3.3.3 rule 5), so the two notations of one value cross
    /// identically and the activated element's own conformance (GR9, GR10) receives the value the program wrote. The carrier and the digit meta come from the rendered value,
    /// never from the source text (an exponent's digits are no significand digits).</summary>
    private EmitExpr NumericLiteralArg(CobolPassMode mode, string literalText)
    {
        var b = B;
        // Not a canonical numeric literal, the binder has already diagnosed it (COBOL1661, the §2023:8.3.3.3.3 SR2/SR3 form checks): loud, never a silent value.
        if (!NumericLiteral.TryUnscaledParts(literalText, out string unscaled, out int scale))
            return NewArg(mode, Cell(Text, LoudText($"CALL USING numeric literal '{literalText}'")));
        var literal = new NumNodes(b).IntLiteral(unscaled, out _);
        int digits = unscaled.Count(char.IsAsciiDigit);
        return NewArg(mode, Cell(literal.Type, literal), ValueProfile(digits, scale, signed: unscaled.Contains('-')));
    }

    /// <summary>The carried description of a numeric argument with no data item behind it, a literal or a computed expression: a DISPLAY item of the value's own digit count
    /// and scale, signed when the value can be negative (§2023:14.2.3 GR9's first branch allocates such an argument's record "of the same length as the argument").</summary>
    private EmitExpr ValueProfile(int digits, int scale, bool signed) =>
        NumProfileTree.Of(new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: scale, Signed: signed), ctx.SignEncoding);

    /// <summary>The <c>CobolArg</c> of a record a MOVE fills (<see cref="ParameterRecord"/>): <paramref name="carrier"/>, a cell holding its characters, BY CONTENT and with no
    /// numeric description, the record is of the formal's non-numeric description, which the activated element's own text adapter reads (GR11).</summary>
    private EmitExpr MovedArg(EmitExpr carrier) => NewArg(CobolPassMode.Content, carrier);

    /// <summary>The PROCEDURE DIVISION USING formal this argument place denotes as a whole, or null
    /// (ISO §2023:8.8.4.8.4 GR1c / §2023:14.9.4.4 GR12).
    /// <para>The test is identity against the unit's formal list, not a <c>__lnk</c> prefix match on the
    /// emitted field name. A name match would only see a carrier-resident formal (only those are reached
    /// through a <c>__lnk{Uid}</c> carrier), so a group formal, whose carrier is a copy-in field with
    /// an ordinary name, would fall through and lose its omitted state on every forward. Identity sees both, however
    /// the formal is stored.</para>
    /// <para>Identity against the formal's own <c>DataItem</c> is itself the whole-item test: a SUBITEM
    /// resolves to the subordinate item, never to the level-01 root, and a level-01 entry cannot carry OCCURS,
    /// so no subscripted place has a formal root as its item. A reference-modified view is excluded
    /// explicitly: §2023:8.8.4.8.4 GR1c speaks of an argument that "is itself a formal parameter", and a window
    /// into one is not; referencing inside an omitted formal is exactly the error GR12 states.</para></summary>
    private LinkageFormal? WholeFormal(Place p) =>
        p is RefModPlace ? null : ctx.Element.Formals.FirstOrDefault(f => ReferenceEquals(f.Item, p.Item));

    /// <summary>Guard a freshly built argument carrier with the forwarded formal's presence (§2023:8.8.4.8.4 GR1c, omission is transitive; §2023:14.9.4.4 GR12, a reference
    /// "as an argument" is exempt, so the built carrier's read must not happen at all when the formal is omitted); <paramref name="built"/> itself when the argument is not a
    /// formal forward. A conditional, not a runtime helper taking a factory: the omitted case allocates nothing and the present case allocates only what the built carrier does.</summary>
    private EmitExpr Forwarded(OmittedProbe? formal, EmitExpr built) =>
        formal is null ? built : B.Conditional(facts.Omitted(formal), B.Load(B.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), AsPointer(built));

    /// <summary>The by content record of a GROUP whose values ride managed slots (§2023:14.2.3 GR9, "as if this record does not occupy the same storage area as the
    /// argument"): a detached copy of its area, the characters and every reference (<c>CobolArgAdapt.ContentRecord</c>), stated as the argument's <c>Area</c>, which the formal
    /// (of the same type, §2023:14.8.2.2) is laid over. Null for every other argument, which crosses as its value.</summary>
    private EmitExpr? ContentRecordArea(BoundCallArg a, Place p) =>
        a.Mode is CobolPassMode.Content && ActivationCrossing.LeafCarried(p.Item) && facts.ArgumentAreaNode(p) is { } area
            ? B.Call(RuntimeRefs.CobolArgAdapt.ContentRecord, null, area, B.Constant(Int, p.Item.ByteWidth), B.Constant(Int, CellComponents.PerOccurrence(p.Item)))
            : null;

    /// <summary>The activating element's statement of one argument for §2023:14.9.4.4 GR3d's run-time comparison, wrapped around every argument shape, so no arm can be left
    /// undescribed: the argument's storage length and its description (<see cref="BoundCallArg.Description"/>). A whole item's length is its description's
    /// (<see cref="BoundaryFacts.ArgumentLength(Place)"/>). A reference-modified argument is an item of its own (§2023:8.4.3.3.4 GR5) whose length is the evaluated one (GR5c), which both facts
    /// state (<see cref="PlaceTree.SlicePositions"/>): rule 1 of §2023:14.8.2.3.2 and §2023:14.8.2.3.3 compares it with an elementary formal's length and §2023:14.8.2.2 rule 1 with
    /// a group formal's. Emitted only at a site that describes its arguments (<paramref name="describe"/>).</summary>
    private EmitExpr Described(BoundCallArg a, EmitExpr built, bool describe)
    {
        if (!describe) return built;
        EmitExpr? length = a.Place switch
        {
            null => null,
            RefModPlace slice => Tree.Places.SlicePositions(slice),
            var item => ArgumentFacts.StatedLength(B, BoundaryFacts.ArgumentLength(item)),
        };
        return ArgumentFacts.Described(B, built, length, a.Description is { } d ? facts.DescribedItem(a.Place, d) : null);
    }

    /// <summary>The activating element's §2023:14.2.3 GR9/GR10 COMPUTE: wrapped around every argument carrier shape, which is why it is a wrapper and not a branch. Only BY
    /// CONTENT / BY VALUE into a known NUMERIC formal (<see cref="RecordFill.Compute"/>). The landing is inside the
    /// argument expression, so its EC-SIZE-TRUNCATION raise (§2023:14.7.5 rule 4) happens while the arguments are built (before the activation, GR3g's ordering) under the
    /// activating element's checking state, chosen at compile time (<c>EcState.SizeTruncationChecking</c>). The carrier is the PICTURE's (<c>PicInfo.Carrier</c>): the
    /// allocated record is a data item of the formal's description.</summary>
    private EmitExpr LandedForFormal(BoundCallArg a, EmitExpr built) =>
        !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value && a.Formal is { } f && ParameterRecord.FillOf(f) is RecordFill.Compute && f.Pic is { } fp
            ? B.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.LandForFormal, [CarrierTypes.Of(fp.Carrier)]), null,
                built, NumProfileTree.Of(fp, ctx.SignEncoding), B.Constant(Int, fp.Scale), B.Constant(Bool, ecState.SizeTruncationChecking),
                B.Constant(Bool, FloatUnderflow.IsSizeError(ctx, fp, phrase: false)))
            : built;

    /// <summary>An accessor carrier over a caller place: the BY REFERENCE / RETURNING aliasing form (<c>OverField</c> over the storage; a whole group crosses as
    /// its character image, distributed back through its image store). One arm per <see cref="CallCrossing"/>, so the activating element's carrier and the activated element's
    /// formal are built from the one classification. The lambdas read the activation's identified storage through its closure environment (<see cref="CallSiteEmitter.EmitCall"/>).</summary>
    public EmitExpr RefCarrier(Place p)
    {
        var tree = Tree;
        var b = tree.Builder;
        switch (ActivationCrossing.Of(p))
        {
            // §2023:14.8.2.2's variable-length sentence: the carrier is the group's current-extent components, aliased through the SAME OverField shape. It reads the
            // argument's storage: a formal's fixed table past a dynamic-capacity table's capacity sees, and creates, the occurrences the table creates (§2023:14.2.3 GR8).
            case CallCrossing.VarGroup:
            {
                var read = tree.Places.VarGroupBoundaryImage(p, "CALL argument", byReference: true);
                return OverField(p, VarGroup, read, value => tree.Places.WriteVarGroupImage(p, value, "CALL boundary copy into"));
            }
            case CallCrossing.Text:
                return tree.Places.CharactersCarrier(p) is { } characters
                    ? images.Selected(p, Text, characters, p.Item.IsGroup && !p.Item.IsAsIfElementary ? BoundaryFacts.BoundaryImageWidth(p.Item) : null)
                    : OverField(p, Text, images.BoundaryImage(p), value => images.BoundaryCopy(p, value));
            // Native AND Managed share one rendering (the item's own carrier over its own field) because both are their storage rather than an image of it (GR8's "same
            // storage area"); two arms so the activated element's matching arms have something to be matched against.
            default:
            {
                var carrier = p.Item.ElementTreeType();
                return OverField(p, carrier, CarrierRead(p), value => tree.Places.Write(p, value));
            }
        }
    }

    /// <summary>The one view over the argument's storage (<see cref="CarrierView.Over"/>), <paramref name="write"/> its store (<see cref="BoundaryImages.Selected"/>).</summary>
    private EmitExpr OverField(Place p, EmitType carrier, EmitExpr read, Func<EmitExpr, EmitStmt> write) =>
        images.Selected(p, carrier, CarrierView.Over(B, carrier, read, write(CarrierView.Parameters(B, carrier).Written)),
            p.Item.IsGroup && !p.Item.IsAsIfElementary ? BoundaryFacts.BoundaryImageWidth(p.Item) : null);

    /// <summary>The RETURNING item's <c>CobolArg</c>: the same BY REFERENCE carrier an argument gets (§2023:14.2.3 GR6 NOTE 1, "the storage for the returning item is
    /// allocated in the activating source unit") plus the same description, so the activated element's delivery places the result by the receiver's shape. It also states the
    /// receiver's fixed character length (<see cref="BoundaryFacts.BoundaryLength(Place)"/>), §2023:14.8.3.3's same-PICTURE rule for the one boundary fact a string carrier does not carry
    /// itself, and, at a site that describes its operands, the receiver's §2023:14.8.3 <paramref name="description"/>; a receiver whose values ride managed slots states its
    /// AREA, the storage §2023:14.6.5's delivery places the result in.</summary>
    public EmitExpr ReturningArg(Place rp, ActivationDescription? description, Local? asked)
    {
        var b = B;
        // a function result's storage is its carrier (FormalCarrier.Result), and the activated element delivers into that
        var carrier = rp is MemberPlace { Item.ResidentCarrier: FormalCarrier.Result } result ? Tree.Places.ResultCarrier(result) : RefCarrier(rp);
        var (profile, atoms) = facts.PlaceDescription(rp);
        var item = b.New(RuntimeRefs.CobolArg.New, Mode(CobolPassMode.Reference), AsPointer(carrier), NullableProfileOf(profile), atoms ?? b.Constant(AtomArray, null),
            b.Constant(Int, BoundaryFacts.BoundaryLength(rp)),
            description is null ? b.Constant(RuntimeRefs.Types.ActivationDescription, null) : facts.DescribedItem(rp, description),
            (rp.DescribedItem is { } g && ActivationCrossing.LeafCarried(g) ? facts.ArgumentAreaNode(rp) : null) ?? b.Constant(RuntimeRefs.Types.CellPointer, null),
            b.Constant(NullableSending, null));
        return asked is null ? item : b.CloneWith(item, b.PropertyInit(RuntimeRefs.CobolArg.Asked, b.Load(b.LocalAt(asked))));
    }
}
