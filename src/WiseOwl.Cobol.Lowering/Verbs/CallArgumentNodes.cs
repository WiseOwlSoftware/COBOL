// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ACTIVATING ELEMENT'S ARGUMENTS AS EMIT-TREE NODES (ISO §2023:14.2.3 GR8–GR10, §2023:14.9.4.4 GR3a, GR3d, GR11 and GR12; DESIGN-emit-tree.md section 4, the
/// InterProgramCommunication family): one <c>CobolArg</c> per argument and for the RETURNING item, built from the ONE classification of a place's crossing
/// (<see cref="ActivationCrossing"/>), so the activating element's carrier and the activated element's formal cannot drift apart. A BY REFERENCE carrier is an accessor over the
/// argument's storage (<c>ManagedPointer&lt;T&gt;.OverField</c>, GR8's "same storage area") whose lambdas read the CALL's identified storage through the CALL's closure environment
/// (<see cref="EmitCall"/>); a BY CONTENT or BY VALUE carrier is a snapshot cell (GR9, GR10). The CALL, the function activation and the INVOKE build their arguments here. A
/// place reads and stores through <see cref="PlaceTree"/>, and through <see cref="InterProgramDoors"/> where the tree builds none; a value another family still renders as
/// text (a MOVE's record, a group move's sender, a boolean value) enters as that family's door hole.
/// </summary>
internal sealed partial class CallEmitter
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Real = new(Primitive.Double);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly EmitType Pointer = RuntimeRefs.Types.ManagedPointer;
    private static readonly EmitType ArgType = RuntimeRefs.Types.CobolArg;
    private static readonly EmitType NullableArg = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.CobolArg]);
    private static readonly EmitType NullableSending = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.MoveSending]);
    private static readonly EmitType NullableReal = new GenericInstance(RuntimeRefs.Types.Nullable_1, [new PrimitiveType(Primitive.Double)]);
    private static readonly EmitType DeEditFunction = new GenericInstance(RuntimeRefs.Types.Func_2, [new PrimitiveType(Primitive.String), RuntimeRefs.Types.CobolDec]);
    private static readonly EmitType AtomArray = new ArrayType(RuntimeRefs.Types.GroupAtom);
    private static readonly EmitType VarGroup = RuntimeRefs.Types.CobolVarGroup;

    private TreeEmission Tree => ctx.Tree ?? throw new InvalidOperationException("internal: an activation stands in a unit that lowers no tree");

    private EmitBuilder B => Tree.Builder;

    // ── The argument ───────────────────────────────────────────────────────────────────────────

    /// <summary>The <c>CobolArg</c> of one bound argument (caller side; design D1/D2): the carrier (<see cref="ArgCarrier"/>), landed for a known numeric formal
    /// (<see cref="LandedForFormal"/>, §2023:14.2.3 GR9/GR10), described for §2023:14.9.4.4 GR3d (<see cref="Described(BoundCallArg, EmitExpr, bool)"/>), and, at a site that leaves the
    /// crossing to the activation boundary, with GR9's sending operand stated (<see cref="WithMoveSending"/>). BY CONTENT and BY VALUE snapshot the value AT CALL INITIATION,
    /// which also realizes GR3a's once-only evaluation for those modes.</summary>
    internal EmitExpr Arg(BoundCallArg a, bool describe, bool landsAtRunTime)
    {
        bool approximateReal = false;
        var built = Described(a, LandedForFormal(a, ArgCarrier(a, ref approximateReal)), describe);
        return landsAtRunTime ? WithMoveSending(a, built, approximateReal) : built;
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
    internal EmitExpr ObjectArgument(CobolPassMode mode, EmitType type, EmitExpr value) => NewArg(mode, Cell(type, value));

    private EmitExpr Mode(CobolPassMode mode) => B.Constant(RuntimeRefs.Types.CobolPassMode, (int)mode);

    /// <summary>A carrier as the <c>ManagedPointer</c> the argument holds: a <c>ManagedPointer&lt;T&gt;</c> upcast, which C# and the IL leave implicit.</summary>
    private EmitExpr AsPointer(EmitExpr carrier) =>
        EmitTypeText.Same(carrier.Type, Pointer) ? carrier : B.Convert(carrier, Pointer, ConversionKind.Reference);

    private EmitExpr NullableProfileOf(EmitExpr? profile) =>
        profile is null ? B.Constant(NullableProfile, null) : B.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), profile);

    /// <summary><c>ManagedPointer&lt;T&gt;.Cell(value)</c>: a detached cell holding <paramref name="value"/>.</summary>
    private EmitExpr Cell(EmitType carrier, EmitExpr value) => B.Call(RuntimeRefs.ManagedPointer_1.Cell.On(carrier), null, value);

    /// <summary>A construct the compiler gives no argument value: <c>NotImplemented.Value&lt;string&gt;(feature)</c>, which fails loud when it is reached (§1.4).</summary>
    private EmitExpr LoudText(string feature) => B.Call(RuntimeRefs.NotImplemented.Value.On(Text), null, B.Constant(Text, feature));

    /// <summary>The argument's <c>CobolArg</c> before the §2023:14.2.3 GR9/GR10 landing <see cref="LandedForFormal"/> wraps around it.</summary>
    /// <param name="a">The argument.</param>
    /// <param name="approximateReal">Set when the argument is an expression whose binary64 value is an engine's APPROXIMATION (a function's returned value;
    /// <c>NumX.Approximate</c>): the cell cannot say so, and the MOVE that sends it must read it by its shortest round-trip decimal (<c>MoveSending.Approximate</c>).</param>
    private EmitExpr ArgCarrier(BoundCallArg a, ref bool approximateReal)
    {
        var b = B;
        // §2023:14.9.4.4 GR11: the omitted argument crosses as the NULL carrier — CobolArgAdapt.Present answers false, the formal's adapters hand out the GR12 checked-raise
        // carrier, and a forwarded omitted formal stays omitted (GR1c) because IsNull rides the carrier itself.
        if (a.Omitted) return NewArg(CobolPassMode.Reference, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)));
        // §2023:14.9.4.2 Format 2's boolean-expression-1 — FIRST, because a boolean value is string-carried like an alphanumeric one and the arms below read a place or an
        // operand this argument does not have. A known formal's record is filled by GR9's MOVE through the one boolean-argument record the INVOKE lane uses; with no formal
        // known the value crosses as itself at the length §2023:8.8.2 rule 10 gives it (GR9's first regime).
        if (a.ContentBool is { } cb)
            return NewArg(a.Mode, Cell(Text, a.Formal is { } bf
                ? BooleanArgumentRecord(b, cb, bf)
                : BooleanRenderer.Node(cb, num)));
        // ⛔ AN ADDRESS-IDENTIFIER CROSSES AS A DETACHED POINTER VALUE IN EVERY MODE: §2023:14.9.4.3 SR4 makes it a SENDING operand even BY REFERENCE and SR5 withholds the
        // receiving role, so the carrier is a cell holding "the unique data item of class pointer" §2023:8.4.3.11.4 GR1 / §2023:8.4.3.13.4 GR1 create (Annex D.6.5.6.4: "it will
        // never be updated even when passed by reference"). The mode still rides the wire for the activated element's adapters.
        if (a.Address is { Data: { } da }) return NewArg(a.Mode, Cell(Pointer, AsPointer(ptr.AddressOf(da))));
        if (a.Address is { Program: { } pa }) return NewArg(a.Mode, Cell(RuntimeRefs.Types.ProgramPointer, ptr.ProgramAddress(pa, callArgument: true)));
        if (a.Address is { Function: { } fa })
        {
            var located = ptr.FunctionAddress(fa, callArgument: true);
            return NewArg(a.Mode, Cell(RuntimeRefs.Types.FunctionPointer, a.IsSetFunctionPointer ? ptr.SentFunctionPointer(fa.Restriction, a.Formal, located) : located));
        }
        if (a.Place is { } p) return PlaceArg(a, p);
        return ValueArg(a, ref approximateReal);
    }

    /// <summary>The <c>CobolArg</c> of an argument that is a data item (<see cref="ArgCarrier"/>), with the argument's CARRIED DESCRIPTION (<see cref="PlaceDescription"/>):
    /// its whole numeric profile, because a formal that sees this storage as characters sees its representation (§2023:14.2.3 GR8 / GR9's first branch), and a group's
    /// §2023:8.5.1.12 layout, the one description a variable-length group formal needs to meet a fixed-length group argument (§2023:14.8.2.2).</summary>
    private EmitExpr PlaceArg(BoundCallArg a, Place p)
    {
        var b = B;
        var (profile, atoms) = PlaceDescription(p);
        // ⛔ Only a group with NO boundary image at all (a pointer or object-class leaf, a variable-length shape outside the current-extent gate) is loud: §2023:14.8.2.2
        // admits a variable-length group across the boundary "subject to compatibility as described in 8.5.1.12", checked at bind.
        if (HasNoBoundaryImage(p))
            return NewArg(a.Mode, Cell(Text, LoudText(TierCIsland.Reason(p.Item, "CALL USING group"))));
        // ⛔ FORWARDING A FORMAL PARAMETER AS AN ARGUMENT — §2023:8.8.4.8.4 GR1c and §2023:14.9.4.4 GR12, for every passing mode and every residency: omission is
        // TRANSITIVE through any number of forwardings, and GR12 exempts this reference form ("except as an argument"), so the forward must not read the formal either.
        // WholeFormal recognizes the case structurally, so a SUBITEM or subscripted reference keeps the ordinary build and still raises inside an omitted formal.
        var forward = WholeFormal(p);
        var probe = ctx.Element.WholeFormalProbe(p);
        if (a.Mode == CobolPassMode.Reference)
        {
            // A CARRIER-RESIDENT formal's carrier IS the caller's storage (GR8), so passing it through is both the presence fact and the aliasing, and its argument's AREA
            // rides along, so an area formal of the next activation is laid over the same positions.
            if (forward is { CarrierResident: true } resident)
                return NewArg(CobolPassMode.Reference, ActivatedFormalEmitter.CarrierPointer(b, Tree, resident, ctx.Element.FormalCrossings[resident]), profile, atoms, ArgumentAreaNode(p));
            // ...and a carrier-resident METHOD formal's carrier is its method local, which stands for the argument's storage in the same way. It holds a cell of the formal's
            // initial state when the formal was omitted, so the presence is carried on from the formal's flag (GR1c).
            if (ResidentMethodFormal(p) is { } local)
                return NewArg(CobolPassMode.Reference, Forwarded(probe, b.Load(b.LocalAt(local))), profile, atoms, ArgumentAreaNode(p));
            // A NON-resident formal (an AREA formal, a variable-length group's image) is passed on as a fresh view over its storage, and only the PRESENCE is taken from the
            // incoming carrier: rebuilding it unconditionally made an omitted group formal arrive at the next activation as PRESENT.
            return NewArg(CobolPassMode.Reference, Forwarded(probe, RefCarrier(p)), profile, atoms, ArgumentAreaNode(p));
        }
        // §2023:14.2.3 GR9's MOVE leg: the record of a known non-numeric formal's description, filled by the MOVE, read through the same omitted-formal guard as the
        // snapshot below (§2023:8.8.4.8.4 GR1c, §2023:14.9.4.4 GR12).
        if (MovedFormal(a) is { } record)
            return MovedArg(Forwarded(probe, Cell(Text, records.RecordValue(new BoundFieldOperand(p), record))));
        // ⛔ …and a KNOWN GROUP FORMAL's is GR4's non-elementary MOVE: "no conversion of data from one form of internal representation to another", so a USAGE BIT or
        // USAGE NATIONAL elementary argument crosses as its STORAGE image, the one codec a MOVE to the group uses (StorageImage.GroupMoveSender).
        if (GroupFormal(a) is not null && StorageImage.CarrierDiffersFromStorage(p))
            return NewArg(a.Mode, Forwarded(probe, Cell(Text, GroupMoveSender(new BoundFieldOperand(p)))), profile, atoms);
        // ⛔ …and an argument GR9/GR10's COMPUTE sends is a SENDING operand, so its content is checked where it is read (§2023:14.6.13.2 GR2, GR3).
        if (ComputeSender(a, p) is { } sender)
            return NewArg(a.Mode, Forwarded(probe, sender), profile, atoms);
        // BY CONTENT — "a record … allocated by the activating element" (GR9) — and BY VALUE with an identifier argument (a function's BY VALUE formal, §2023:8.4.3.2.4 GR5c):
        // both are value snapshots at activation initiation. ⛔ The snapshot READS the operand, so a forwarded formal's read is guarded (GR12), which also carries the
        // omission on (GR1c). ⛔ A GROUP WHOSE VALUES RIDE MANAGED SLOTS crosses BY CONTENT as its detached record (ContentRecord), which the formal of the same type is laid
        // over; its carrier is read only by a formal that cannot be, so it is a VIEW, read when (if ever) it is asked for.
        var contentRecord = ContentRecordArea(a, p);
        EmitExpr snapshot = contentRecord is not null
            ? ReadOnlyTextView(ContentImage(p))
            : ActivationCrossing.Of(p) switch
            {
                CallCrossing.VarGroup => Cell(VarGroup, Tree.Places.VarGroupContentImage(p, "CALL argument")),
                CallCrossing.Text => Cell(Text, WholeContent(p, ContentImage(p))),
                // Native and Managed both snapshot the storage's own value into a detached cell of its own carrier — GR9/GR10's allocated record, whose filling is "a COMPUTE
                // statement without the ROUNDED phrase" for a numeric formal and "a SET statement" for one of class object or pointer.
                _ => Cell(p.Item.ElementTreeType(), a.IsSetFunctionPointer ? ptr.SentFunctionPointer(p.Item.RestrictedPrototype, a.Formal, CarrierRead(p)) : CarrierRead(p)),
            };
        var argument = NewArg(a.Mode, Forwarded(probe, snapshot), profile, atoms, contentRecord);
        // an OCCURS DEPENDING group's length by content is its current one (§2023:14.8.2.2), which the image of packed occurrences does not tell
        if (VariableLengthCompatibility.GroupAtoms(p.Item) is not { } shape || Tree.Places.OccurrencesInUse(p, shape) is not { } count) return argument;
        return b.CloneWith(argument, b.PropertyInit(RuntimeRefs.CobolArg.Occurrences,
            probe is null ? count : b.Conditional(Omitted(probe), b.Constant(Int, CobolArg.Unstated), count)));
    }

    /// <summary>⛔ THE CARRIER OF A NUMERIC ITEM THAT §2023:14.2.3 GR9 OR GR10 SENDS IN "a COMPUTE statement without the ROUNDED phrase", READ AS THAT STATEMENT'S SENDING OPERAND
    /// (§2023:14.6.13.2): the image of a fixed-point item, whose incompatible content is GR2's EC-DATA-INCOMPATIBLE, and the value of a standard floating-point one, whose NaN or
    /// infinity is GR3's EC-DATA-NOT-FINITE. The formal is numeric where this site knows it (<see cref="NumericLandingPic"/>), and BY VALUE on every lane, because
    /// §2023:14.9.4.3 SR22 admits no other argument of class numeric there. Null for every other argument: one that is not numeric, one that is moved or set, a native fixed-point
    /// item (it holds no incompatible content), and a BY CONTENT argument whose formal this site does not know, which is read by <see cref="WithMoveSending"/>.</summary>
    private EmitExpr? ComputeSender(BoundCallArg a, Place p)
    {
        if (p.DescribedItem is not { Pic: { IsClassNumeric: true } pic } item) return null;
        if (a.Formal is { } formal ? NumericLandingPic(formal) is null : a.Mode is not CobolPassMode.Value) return null;
        if (!pic.IsFloat)
            return IsImageCarriedNumeric(p)
                ? Cell(Text, B.Call(RuntimeRefs.CobolNum.SendingImage, null, Tree.Places.Read(p), Tree.Places.Profile(item)))
                : null;
        if (!SendingRef.Normal.FloatChecked(pic)) return null;
        var value = NumericRenderer.FloatCarrier(Tree.Places, p, SendingRef.Normal);
        return Cell(value.Type, value);
    }

    /// <summary>The <c>CobolArg</c> of an argument that is no data item (<see cref="ArgCarrier"/>): a literal, a figurative constant, an arithmetic expression, a function
    /// value or NULL.</summary>
    private EmitExpr ValueArg(BoundCallArg a, ref bool approximateReal)
    {
        var b = B;
        switch (a.Value)
        {
            // §2023:14.2.3 GR9's MOVE leg for every operand shape a MOVE can send, into the record of a known non-numeric formal's description: `12.5` into PIC ZZ9.99 is
            // edited and `-5` into PIC X(4) loses its sign (§2023:14.9.25.4 GR6), a literal into a JUSTIFIED formal is right-justified.
            case { } sent when sent is not BoundPredefinedNull && MovedFormal(a) is { } record:
                return MovedArg(Cell(Text, records.RecordValue(sent, record)));
            // ⛔ A national literal (usage national, §2023:8.3.3.5.4 GR3a) into a KNOWN GROUP formal is GR4's unconverted move, so it crosses as its storage image; into any other
            // formal it crosses as its characters.
            case BoundStringLiteral s:
                return NewArg(a.Mode, Cell(Text, GroupFormal(a) is not null ? GroupMoveSender(s) : b.Constant(Text, s.Value)));
            // ⛔ ONE NUMERIC-ARGUMENT FUNNEL, except into a known formal of another category: a GROUP formal is §2023:14.9.25.4 GR4's non-elementary move, so the literal crosses as a
            // MOVE of it to the group stores it (docs/CONFORMANCE.md D-B4).
            case BoundNumericLiteral n when a.Formal is { IsGroup: true }:
                return NewArg(a.Mode, Cell(Text, GroupMoveSender(n)));
            // The greatest or lowest value of a floating-point item (BoundNumLiteral.Carrier) is that binary value, not the decimal its text shows, so it crosses as the
            // function's value it is.
            case BoundNumericLiteral { Carrier: { } carrier } extreme:
                return ComputedArg(a, new BoundComputedOperand(new BoundNumLiteral(extreme.Text, carrier)), ref approximateReal);
            case BoundNumericLiteral n:
                return NumericLiteralArg(a.Mode, n.Text);
            // ⛔ A CHARACTER-VALUED INTRINSIC FUNCTION-IDENTIFIER CROSSES ON THE STRING CHANNEL: §2023:15.4 puts the returned value in "a temporary elementary data item" of the
            // function's category, so it crosses exactly as a nonnumeric literal of that category does — and into a KNOWN GROUP formal as GR4's unconverted move.
            case BoundComputedOperand { Expr: BoundIntrinsicCall { ResultCategory: PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean } } sc:
                return NewArg(a.Mode, Cell(Text, GroupFormal(a) is not null ? GroupMoveSender(sc) : new OperandCharacters(num).AsString(sc)));
            // ⛔ A NUMERIC FUNCTION'S VALUE, OR A COUNTER REGISTER'S, INTO A KNOWN PLAIN-GROUP FORMAL IS GR4's UNCONVERTED MOVE: the digits of its value through the one group-move sender.
            case BoundComputedOperand sent when (sent.IsNumericFunctionValue || sent.CounterRegisterValue) && GroupFormal(a) is not null:
                return NewArg(a.Mode, Cell(Text, GroupMoveSender(sent)));
            case BoundComputedOperand expr:
                return ComputedArg(a, expr, ref approximateReal);
            // ⛔ NULL IS AN IDENTIFIER, NOT A FILL (§2023:8.4.3.1.2 Format 8, §2023:8.4.3.10.3 SR1a): it crosses in its OWN mode as the storage-free NULL carrier whose value the
            // formal's own slot adapter supplies (§2023:14.8.2.3.3 hands it to a pointer or object-reference formal by a SET).
            case BoundPredefinedNull:
                return NewArg(a.Mode, b.Load(b.FieldAt(null, RuntimeRefs.PredefinedNullArgument.Instance)));
            // ⛔ A FIGURATIVE CONSTANT / ALL LITERAL FILLS THE FORMAL'S ALLOCATED RECORD through the ONE fill the INVOKE lane shares (FigurativeArgument).
            case BoundAllLiteral or BoundFigurative:
                return NewArg(CobolPassMode.Content, Cell(Text, FigurativeArgument(a.Value, a.Formal)));
            default:
                return NewArg(CobolPassMode.Content, Cell(Text, LoudText("CALL USING argument form")));
        }
    }

    /// <summary>⛔ AN ARITHMETIC EXPRESSION OR NUMERIC FUNCTION VALUE snapshots its computed value (§2023:14.2.3 GR9/GR10; the CALL BY VALUE grammar leg binds Mode=Value, a
    /// function's expression argument to a BY REFERENCE formal Mode=Content per §2023:8.4.3.2.4 GR5b).
    /// <list type="bullet">
    ///   <item>⛔ It is evaluated FOR THE FORMAL'S DESCRIPTION when the activating element knows it: GR9's second branch and GR10 make the crossing "a COMPUTE statement without
    ///     the ROUNDED phrase" into a record of the formal's description, so a quotient lands at the formal's fraction digits (`AS NESTED USING BY VALUE 1 / 3` into
    ///     PIC S9(5)V9(20) is not cut to 6 places). GR9's FIRST branch (no formal known) moves it "without conversion" and keeps the receiver-less render.</item>
    ///   <item>⛔ An SDIDI value crosses at its own exponent (<c>CobolArgAdapt.SdidiValue</c>), so its formal's description alone cuts it, and into a floating-point formal as
    ///     the binary64 the COMPUTE stores there, which has the range an <c>Int128</c> at a decimal scale lacks (1.0E+300, 1.0E-50, an infinity). An engine's approximation
    ///     that no formal can cut crosses by its shortest round-trip decimal (§2023:15.4: one value in every channel).</item>
    ///   <item>⛔ The float lane crosses as a float (`01 F FLOAT-LONG VALUE 1.5` to a PIC S9(3)V99 formal is 001.50, GR10), and the fixed-point lane as an Int128 cell, the
    ///     conversion WIDENING: a narrowing would cross an argument beyond 18 digits as its modular low-order bits.</item>
    /// </list></summary>
    private EmitExpr ComputedArg(BoundCallArg a, BoundComputedOperand expr, ref bool approximateReal)
    {
        var b = B;
        ReceiverContext rcv = !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value
                              && a.Formal is { IsGroup: false, Pic: { IsClassNumeric: true } formalPic }
            ? ReceiverContext.Of(formalPic, CobolRounding.Truncation, rounded: false, ecState.EnabledChecks, FloatUnderflow.IsSizeError(ctx, formalPic, phrase: false))
            : ReceiverContext.None;
        NumX rendered = NumericRenderer.DeU(num.Render(expr.Expr, rcv, outermost: !rcv.Receiverless, keepWide: rcv.Receiverless));
        // An exact value whose own scale the Int128 cell holds crosses with every digit; any other as the 34-digit SDIDI value.
        if (rcv.Receiverless)
            rendered = rendered.Wide && (rendered.Scale == 0 || NumericLanes.DigitBound(NumericRenderer.Facts(rendered)) <= PicInfo.CarrierDigitBound)
                ? NumericRenderer.TransferWide(rendered, rendered.Scale, CobolRounding.Truncation, checkedTransfer: true, unsignedWide: false, lowOrderBits: 0)
                : NumericRenderer.LowerWide(rendered);
        if (num.SdidiOfNode(rendered) is { } dec)
            return rcv.Real
                ? NewArg(a.Mode, Cell(Real, ToReal(new NumNodes(b).FloatResultantStore(new NumX(dec, 0, Dec: true), rcv.Rounding, rcv.Single,
                    raise: ecState.SizeTruncationChecking, rcv.UnderflowIsSizeError ?? false))))
                : SdidiArg(a.Mode, dec);
        if (rcv.Receiverless && rendered is { Real: true, Approximate: true })
            return SdidiArg(a.Mode, b.Call(RuntimeRefs.CobolDec.FromNativeApproximation, null, rendered.Node));   // a standard mode's value is an SDIDI already
        NumX x = rendered;
        // An engine's approximation that reaches the transfer still a binary64 (a sum over a function's value, a held one) lands at a fixed-point formal's scale as the
        // COMPUTE lands it, by its shortest round-trip decimal; a float item's content crosses as itself.
        if (x is { Real: true, Approximate: true } && rcv.RoundsAtItsScale)
        {
            using var landing = NumNodes.Shared.B.Family(EmitFamily.NumericExpressions);
            x = new NumX(NumNodes.Shared.FromDouble(x.Node, rcv.Scale, rcv.Rounding, num.CheckedFlagNode), rcv.Scale);
        }
        if (x.Real)
        {
            approximateReal = x.Approximate;
            return NewArg(a.Mode, Cell(Real, ToReal(x.Node)));
        }
        return NewArg(a.Mode, Cell(Wide, ToWide(x.Node)), ValueProfile(38, x.Scale, signed: true));
    }

    /// <summary><c>CobolArgAdapt.SdidiValue(mode, dec, signEncoding)</c>: an SDIDI value crossing at its own exponent.</summary>
    private EmitExpr SdidiArg(CobolPassMode mode, EmitExpr dec) =>
        B.Call(RuntimeRefs.CobolArgAdapt.SdidiValue, null, Mode(mode), dec, B.Constant(RuntimeRefs.Types.SignEncoding, (int)ctx.SignEncoding));

    /// <summary>A fixed-point value as the <c>Int128</c> the argument's cell holds: <c>(Int128)(value)</c>, through <c>Int128</c>'s implicit operator from a narrower
    /// integer.</summary>
    private EmitExpr ToWide(EmitExpr value) =>
        EmitTypeText.Is(value.Type, Primitive.Int32) ? B.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32)
        : NumValue.Widened(B, value) ?? throw new InvalidOperationException($"internal: a CALL argument's fixed-point value of type {EmitTypeText.Format(value.Type)} has no Int128 widening");

    /// <summary>A native or managed place's value as its item's carrier type (<c>ElementTreeType</c>), the type the argument's cell is of.</summary>
    private EmitExpr CarrierRead(Place p) => CarrierValue(p.Item.ElementTreeType(), Tree.Places.Read(p));

    /// <summary>A read as the carrier type: the read itself, or its upcast to an object reference's carrier. The read and the carrier are of one type for every native
    /// and managed item (the carrier IS the storage, §2023:14.2.3 GR8), so any other pair is a defect.</summary>
    private EmitExpr CarrierValue(EmitType carrier, EmitExpr read) =>
        EmitTypeText.Same(read.Type, carrier) ? read
        : read.Type is not PrimitiveType && carrier is not PrimitiveType ? B.Convert(read, carrier, ConversionKind.Reference, isImplicit: true)
        : throw new InvalidOperationException($"internal: a CALL argument's read of type {EmitTypeText.Format(read.Type)} is not of its carrier type {EmitTypeText.Format(carrier)}");

    /// <summary>A binary64 value as <c>double</c>: <c>(double)(value)</c>, an identity conversion on a double and a widening on a float.</summary>
    private EmitExpr ToReal(EmitExpr value) =>
        // ⛔ stated even on a double: an explicit conversion to double rounds an intermediate held at a wider precision to binary64 (ECMA-335 III.3.27 conv.r8), the
        // value the cell holds
        B.Convert(value, Real, EmitTypeText.Is(value.Type, Primitive.Double) ? ConversionKind.Identity : ConversionKind.NumericWiden);

    /// <summary>⛔ THE ONE numeric-LITERAL argument carrier, for every notation and every pass mode: the <c>(unscaled value, scale)</c> pair
    /// <see cref="NumericLiteral.TryUnscaledParts"/> derives EXACTLY from the literal (§2023:8.3.3.3.2 rule 4; §2023:8.3.3.3.3 rule 5), so the two notations of one value cross
    /// identically and the activated element's own conformance (GR9, GR10) receives the value the program wrote. The carrier and the digit meta come from the rendered value,
    /// never from the source text (an exponent's digits are no significand digits).</summary>
    private EmitExpr NumericLiteralArg(CobolPassMode mode, string literalText)
    {
        var b = B;
        // Not a canonical numeric literal — the binder has already diagnosed it (COBOL1661, the §2023:8.3.3.3.3 SR2/SR3 form checks): loud, never a silent value.
        if (!NumericLiteral.TryUnscaledParts(literalText, out string unscaled, out int scale))
            return NewArg(mode, Cell(Text, LoudText($"CALL USING numeric literal '{literalText}'")));
        var literal = new NumNodes(b).IntLiteral(unscaled, out _);
        int digits = unscaled.Count(char.IsAsciiDigit);
        return NewArg(mode, Cell(literal.Type, literal), ValueProfile(digits, scale, signed: unscaled.Contains('-')));
    }

    /// <summary>The carried description of a numeric argument with NO data item behind it — a literal or a computed expression: a DISPLAY item of the value's own digit count
    /// and scale, signed when the value can be negative (§2023:14.2.3 GR9's first branch allocates such an argument's record "of the same length as the argument").</summary>
    private EmitExpr ValueProfile(int digits, int scale, bool signed) =>
        NumProfileTree.Of(new PicInfo(PicCategory.Numeric, Usage.Display, Length: digits, Digits: digits, Scale: scale, Signed: signed), ctx.SignEncoding);

    /// <summary>The <c>CobolArg</c> of GR9's moved record (<see cref="MovedFormal"/>): <paramref name="carrier"/>, a cell holding the record's characters, BY CONTENT and with no
    /// numeric description — the record is of the formal's non-numeric description, which the activated element's own text adapter reads (GR11).</summary>
    private EmitExpr MovedArg(EmitExpr carrier) => NewArg(CobolPassMode.Content, carrier);

    /// <summary>A group move's sending image of <paramref name="sender"/> (<see cref="StorageImage.GroupMoveSender"/>, the Move family's text).</summary>
    private EmitExpr GroupMoveSender(BoundOperand sender) => StorageImage.GroupMoveSender(Tree, new OperandCharacters(num), sender, "CALL argument");

    /// <summary>The ONE value of a figurative-constant / ALL-literal argument: the fill at the record's width (§2023:8.3.3.6.4 GR2), in the formal's own category for HIGH-/LOW-VALUE.</summary>
    internal EmitExpr FigurativeArgument(BoundOperand fill, DataItem? formal)
    {
        var b = B;
        int? width = FigurativeFillWidth(formal);
        return fill switch
        {
            // §2023:8.3.3.6.4 GR2's repetition is the ONE runtime rule LongText.Repeated states.
            BoundAllLiteral all => width is { } w ? LongText.Repeated(b, all.Literal, w) : b.Constant(Text, all.Literal),
            BoundFigurative fig => b.New(RuntimeRefs.String.New_Char_Int32,
                b.Constant(new PrimitiveType(Primitive.Char), formal is null ? MoveClassifier.FillFor(fig, PicCategory.Alphanumeric) : MoveClassifier.FillFor(fig, formal)),
                b.Constant(Int, width ?? 1)),
            _ => throw new ArgumentException($"{fill.GetType().Name} is not a figurative constant or ALL literal", nameof(fill)),
        };
    }

    // ── The forward of a formal ────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE ONE PRESENCE FACT AS A NODE (§2023:8.8.4.8.4 GR1): true when the formal's argument was omitted. The program arm tests its null carrier; the method arm
    /// reads its presence parameter, the one the method being built declared (<see cref="PlaceTree.MethodPresence"/>).</summary>
    internal EmitExpr Omitted(OmittedProbe probe) => probe switch
    {
        OmittedProbe.Carrier c => ActivatedFormalEmitter.CarrierOmitted(B, Tree, ctx.Element, c),
        OmittedProbe.MethodFlag m => Tree.Places.MethodPresence(m),
    };

    /// <summary>The carrier local of <paramref name="p"/> when it is a whole carrier-resident BY REFERENCE formal of the method being emitted (<c>OoFormal.Carrier</c>), else null:
    /// the formal's storage is its argument's (§2023:14.2.3 GR8), so a forward passes the carrier on rather than an accessor over it.</summary>
    private Local? ResidentMethodFormal(Place p) =>
        ctx.Element.WholeFormalArea(p) is FormalArea.AreaParameter { Formal: var formal } && Tree.Places.TryLocal(formal.Carrier, out var local) ? local : null;

    /// <summary>Guard a freshly built argument carrier with the FORWARDED formal's presence (§2023:8.8.4.8.4 GR1c — omission is transitive; §2023:14.9.4.4 GR12 — a reference
    /// "as an argument" is exempt, so the built carrier's read must not happen at all when the formal is omitted); <paramref name="built"/> itself when the argument is not a
    /// formal forward. A conditional, not a runtime helper taking a factory: the omitted case allocates nothing and the present case allocates what it did before.</summary>
    private EmitExpr Forwarded(OmittedProbe? formal, EmitExpr built) =>
        formal is null ? built : B.Conditional(Omitted(formal), B.Load(B.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), AsPointer(built));

    // ── The storage area ───────────────────────────────────────────────────────────────────────

    /// <summary>The area of a BY REFERENCE argument for any activation lane: a whole formal of the current source element passes on the area it occupies
    /// (<see cref="ElementEmissionScope.WholeFormalArea"/>, §2023:14.2.3 GR8) — a carrier-resident program formal its kept argument area, a carrier-resident BY REFERENCE method
    /// formal its area parameter (<see cref="PlaceTree.MethodParameter"/>), an area formal its own data-address pointer when that is a <c>CellPointer</c> (<c>as</c>: a pointer
    /// to no cell is no area) — and any other operand its own cell area (<see cref="AreaNode"/>); null when it has none.</summary>
    internal EmitExpr? ArgumentAreaNode(Place p) => ctx.Element.WholeFormalArea(p) switch
    {
        null => AreaNode(p),
        FormalArea.None => null,
        FormalArea.AreaParameter area => Tree.Places.MethodParameter(area.Formal.AreaParam),
        FormalArea.KeptArea kept => B.Load(Tree.Places.ArgumentAreaPlace(kept.Field)),
        FormalArea.AreaPointer pointer => B.Convert(B.Load(Tree.Places.PointerFieldPlace(pointer.Field)), RuntimeRefs.Types.CellPointer, ConversionKind.TryReference),
        var other => throw new InvalidOperationException($"a whole formal's area of kind {other.GetType().Name}"),
    };

    /// <summary>⛔ THE STORAGE AREA OF A BY REFERENCE ARGUMENT — the <c>CellPointer</c> of the cell area it occupies, or null when its storage is not a cell. ISO §2023:14.2.3
    /// GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal parameter occupies the same storage area as the argument."
    /// An argument whose class lives in a <c>StorageCell</c> (a group a CALL claims, <c>PtrBindBasedAndAddressablesPass</c>; an EXTERNAL, BASED or ADDRESS-OF-taken record;
    /// an area formal passed on) states the cell and the offset it begins at, the pair <c>ADDRESS OF</c> takes (<see cref="PtrEmitter.AddressOf"/>), and an area formal is
    /// laid over exactly those positions. A reference-modified operand is "a subset of the data item referenced by identifier-1" (§2023:8.4.3.3.4 GR5) beginning at its
    /// leftmost position: the inner view's offset displaced by the one-based start less one. A CALL states it as the <c>CobolArg</c>'s <c>Area</c> and an INVOKE passes it as
    /// the method formal's area parameter; a whole formal of the current source element answers through <see cref="ArgumentAreaNode"/>.
    /// <para>⛔ A SLICE WHOSE LENGTH IS A RUN-TIME VALUE STATES ITS EVALUATED EXTENT (docs/CONFORMANCE.md D-RM1 a)). §2023:14.8.2.2 SR1 was proved on its MAXIMUM extent, so
    /// the evaluated slice can be shorter than a group formal, and a formal laid over identifier-1 would then read and write the positions past the slice. The area still
    /// states the slice (GR8: a second argument over the same positions sees the formal's stores), and its <c>Extent</c> (<see cref="PlaceTree.SlicePositions"/>) lets the
    /// boundary (<c>CobolArgAdapt.Area</c>) give a SHORTER slice a fresh copy: the slice padded to the formal's width, written back through the slice's own receiving store.</para>
    /// <para>⛔ A BIT ITEM HAS AN AREA TOO: its window is stated in BIT positions of the cell (<c>BitWindow.Offset</c>), and §2023:14.9.4.3 SR6 ("identifier-2 shall be
    /// described such that it is aligned on a byte boundary") makes a BY REFERENCE bit item's first bit a whole number of characters into the cell, so its area begins at that
    /// bit offset over the bits a character holds, the unit the activated element's bit-group area formal windows its bits in. Only an identity-coded view's start is a
    /// character offset a reference-modified slice can be displaced by.</para>
    /// <para>⛔ A VARIABLE-LENGTH GROUP'S AREA ALSO BEGINS AT A COMPONENT: its dynamic-length items and dynamic-capacity tables are slots of the cell numbered from the group's
    /// first component ordinal (<c>VarGroupWindow.DynBase</c>), so the area states that ordinal and the group's §2023:8.5.1.12 atoms, and a formal of the same storage numbers
    /// its own components from there. A group whose atoms cannot be stated (one the binder already refused) states no area: no description could be shown to share its storage,
    /// so the formal holds a copy. A variable-length group cannot be reference-modified (§2023:8.4.3.3.3 SR1), so no area states both a component base and an extent.</para></summary>
    internal EmitExpr? AreaNode(Place p)
    {
        var b = B;
        var places = Tree.Places;
        EmitExpr? start = null, extent = null;
        if (p is RefModPlace rm)
        {
            if (rm.Inner is not RedefViewPlace) return null;
            if (rm.StaticLength(rm.StaticInnerPositions) is null) extent = places.SlicePositions(rm);
            start = places.LongPositionOf(rm.Start);
            p = rm.Inner;
        }
        if (FullAllocation(p) is not RedefViewPlace { Cell: { } cell } view || start is not null && view.Coding is not null) return null;
        var at = view.Bit is { } bit
            ? b.Binary(BinaryOp.Divide, places.LongPositionOf(bit.Offset), b.Constant(Long, (long)BitLayout.BitsPerCharacter))
            : places.LongPositionOf(view.Offset);
        var offset = start is null ? at : b.Binary(BinaryOp.Subtract, b.Binary(BinaryOp.Add, at, start), b.Constant(Long, 1L));
        var area = b.New(RuntimeRefs.CellPointer.New_StorageCell_Int64, places.PathValue(cell, AccessDir.Sending), offset);
        if (view.Coding is VarGroupWindow g)
        {
            if (view.DescribedItem is not { } group || VariableLengthCompatibility.GroupAtoms(group) is not { } atoms) return null;
            return b.ObjectInit(area,
                b.PropertyInit(RuntimeRefs.CellPointer.DynBase, places.Int32Of(g.DynBase)),
                b.PropertyInit(RuntimeRefs.CellPointer.Shape, ctx.Atoms.RefNode(b, atoms)));
        }
        // a dynamic-length elementary item has no character position either: its content is the component its window names
        if (view.Coding is DynSlotWindow d)
        {
            return b.ObjectInit(area, b.PropertyInit(RuntimeRefs.CellPointer.DynBase, places.Int32Of(d.Ordinal)));
        }
        return extent is null ? area
            : b.ObjectInit(area, b.PropertyInit(RuntimeRefs.CellPointer.Extent, b.New(RuntimeRefs.Nullable_1.New.On(Int), extent)));
    }

    /// <summary>⛔ THE BY CONTENT RECORD OF A GROUP WHOSE VALUES RIDE MANAGED SLOTS (§2023:14.2.3 GR9 — "as if this record does not occupy the same storage area as the
    /// argument"): a DETACHED COPY of its area, the characters and every reference (<c>CobolArgAdapt.ContentRecord</c>), stated as the argument's <c>Area</c>, which the formal
    /// (of the same type, §2023:14.8.2.2) is laid over. Null for every other argument, which crosses as its value.</summary>
    private EmitExpr? ContentRecordArea(BoundCallArg a, Place p) =>
        a.Mode is CobolPassMode.Content && ActivationCrossing.LeafCarried(p.Item) && ArgumentAreaNode(p) is { } area
            ? B.Call(RuntimeRefs.CobolArgAdapt.ContentRecord, null, area, B.Constant(Int, p.Item.ByteWidth), B.Constant(Int, CellComponents.PerOccurrence(p.Item)))
            : null;

    /// <summary><c>ManagedPointer&lt;string&gt;.OverField(() =&gt; read, static _ =&gt; { })</c>: a view of <paramref name="read"/> that stores nothing.</summary>
    private EmitExpr ReadOnlyTextView(EmitExpr read)
    {
        var b = B;
        var ignored = b.Stamp(new ParameterDecl("_", Text, Nullability.Oblivious, null));
        return b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(Text), null, Getter(Text, read), b.Lambda(null, [ignored], b.Block(), Setter(Text), isStatic: true));
    }

    // ── The description ────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE DESCRIPTION a place's storage carries across the activation boundary, as the <c>CobolArg</c>'s profile and atoms: an elementary NUMERIC item's whole
    /// <c>NumProfile</c> (<see cref="BoundaryProfileNode"/>) and a GROUP's §2023:8.5.1.12 atoms when it has a table or a variable-length member (<see cref="BoundaryAtomsNode"/>).
    /// ONE renderer for the argument and the RETURNING item.</summary>
    private (EmitExpr? Profile, EmitExpr? Atoms) PlaceDescription(Place p) =>
        (BoundaryProfileNode(p.DescribedItem, ctx.SignEncoding), BoundaryAtomsNode(p));

    /// <summary>The §2023:8.5.1.12 ATOMS of a group place that has a table or a variable-length member (<c>CobolArg.Atoms</c>), or null when it has neither (its one
    /// §2023:8.5.1.12 fact is then its length, which the runtime reads off the carrier). A redefinition or cell view of a group is that group's storage and states its atoms
    /// like any other; a reference-modified view denotes no item, and a bit or national group crosses as its elementary value, which has no image layout.</summary>
    internal EmitExpr? BoundaryAtomsNode(Place p) =>
        p.DescribedItem is { IsAsIfElementary: false } item && VariableLengthCompatibility.GroupAtoms(item) is { } atoms && VariableLengthCompatibility.HasTableOrVariable(atoms)
            ? ctx.Atoms.RefNode(B, atoms)
            : null;

    /// <summary>⛔ THE ACTIVATING ELEMENT'S STATEMENT OF ONE ARGUMENT for §2023:14.9.4.4 GR3d's run-time comparison — wrapped around EVERY argument shape, so no arm can be left
    /// undescribed: the argument's storage LENGTH and its DESCRIPTION (<see cref="BoundCallArg.Description"/>). A whole item's length is its description's
    /// (<see cref="ArgumentLength(Place)"/>). A reference-modified argument is an item of its own (§2023:8.4.3.3.4 GR5) whose length is the EVALUATED one (GR5c), which both facts
    /// state (<see cref="PlaceTree.SlicePositions"/>): rule 1 of §2023:14.8.2.3.2 and §2023:14.8.2.3.3 compares it with an elementary formal's length and §2023:14.8.2.2 rule 1 with
    /// a group formal's. Emitted only at a site that describes its arguments (<paramref name="describe"/>).</summary>
    private EmitExpr Described(BoundCallArg a, EmitExpr built, bool describe)
    {
        if (!describe) return built;
        EmitExpr? length = a.Place switch
        {
            null => null,
            RefModPlace slice => Tree.Places.SlicePositions(slice),
            var item => StatedLength(B, ArgumentLength(item)),
        };
        return Described(B, built, length, a.Description is { } d ? DescribedItem(a.Place, d) : null);
    }

    /// <summary>⛔ THE ACTIVATING ELEMENT'S §2023:14.2.3 GR9/GR10 COMPUTE — wrapped around EVERY argument carrier shape, which is why it is a wrapper and not a branch. Only BY
    /// CONTENT / BY VALUE into a known NUMERIC formal (<see cref="NumericLandingPic"/>: a USAGE INDEX formal is "of class index", GR9's SET leg). The landing is INSIDE the
    /// argument expression, so its EC-SIZE-TRUNCATION raise (§2023:14.7.5 rule 4) happens while the arguments are built — before the activation, GR3g's ordering — under the
    /// activating element's checking state, chosen at compile time (<c>EcState.SizeTruncationChecking</c>). The carrier is the PICTURE's (<c>PicInfo.Carrier</c>): the
    /// allocated record is a data item of the formal's description.</summary>
    private EmitExpr LandedForFormal(BoundCallArg a, EmitExpr built) =>
        !a.Omitted && a.Mode is CobolPassMode.Content or CobolPassMode.Value && a.Formal is { } f && NumericLandingPic(f) is { } fp
            ? B.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.LandForFormal, [CarrierTypes.Of(fp.Carrier)]), null,
                built, NumProfileTree.Of(fp, ctx.SignEncoding), B.Constant(Int, fp.Scale), B.Constant(Bool, ecState.SizeTruncationChecking),
                B.Constant(Bool, FloatUnderflow.IsSizeError(ctx, fp, phrase: false)))
            : built;

    // ── GR9's sending operand ──────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE ACTIVATING ELEMENT'S HALF OF §2023:14.2.3 GR9's MOVE AT A SITE THAT CANNOT SEE THE FORMAL: the BY CONTENT argument's <c>CobolArg</c> with its
    /// <c>Sending</c> stated — what a MOVE's SENDER decides, for the activated unit's <c>MoveLanding</c> to apply the receiver's half to (<c>ActivationConformance.LandArguments</c>).
    /// A GROUP sends its storage image (§2023:14.9.25.4 GR4); an elementary item or literal its characters (GR6 a) drops the operational sign) and, numeric, its value; a figurative
    /// one occurrence flagged for repetition (§2023:8.3.3.6.4 GR2); an expression, a function value or a boolean expression is read back from the cell it was evaluated into
    /// ONCE (§2023:14.9.4.4 GR3a; <c>CobolArgAdapt.WithValueSending</c>), a numeric one marked computed (§2023:15.4.1: it has no representation of its own). Nothing for an
    /// argument with no MOVE to send, or whose formal the site knows (then it performed the MOVE itself).</summary>
    private EmitExpr WithMoveSending(BoundCallArg a, EmitExpr built, bool approximateReal)
    {
        var b = B;
        if (a.Omitted || a.Mode is not CobolPassMode.Content || a.Formal is not null) return built;
        var imageParameter = RuntimeRefs.CobolArgAdapt.WithValueSending.ParameterTypes[1];
        if (a.ContentBool is not null)
            return b.Call(RuntimeRefs.CobolArgAdapt.WithValueSending, null, built, b.Constant(imageParameter, null), b.Constant(Bool, false));
        if (a.Value is BoundComputedOperand computed)
            return b.Call(RuntimeRefs.CobolArgAdapt.WithValueSending, null, built,
                StorageImage.Converter(b, computed, imageParameter) ?? b.Constant(imageParameter, null), b.Constant(Bool, approximateReal));
        EmitExpr? sending = a.Place is { } p ? PlaceSending(p) : a.Value switch
        {
            BoundStringLiteral or BoundNumericLiteral => ElementarySending(a.Value),
            // A figurative constant has no usage of its own: its characters are what it sends (no image).
            BoundFigurative f => NewSending(FigurativeArgument(f, null), null, fill: true, value: f.Kind == 'Z' ? (ToWide(b.Constant(Int, 0)), 0) : null),
            BoundAllLiteral all => NewSending(FigurativeArgument(all, null), null, fill: true),
            _ => null,
        };
        return sending is null ? built : b.CloneWith(built, b.PropertyInit(RuntimeRefs.CobolArg.Sending, sending));
    }

    /// <summary>The sending operand of an argument PLACE (<see cref="WithMoveSending"/>), read under the forwarded formal's presence guard exactly as its carrier is
    /// (§2023:8.8.4.8.4 GR1c, §2023:14.9.4.4 GR12), or null for storage a MOVE cannot send: a pointer or object reference, an index item, a group with no boundary image.</summary>
    private EmitExpr? PlaceSending(Place p)
    {
        var b = B;
        if (SlotWindow.CarriedBySlot(p.Item) || p.DescribedItem is { Pic.Usage: Usage.Index } || HasNoBoundaryImage(p)) return null;
        var op = new BoundFieldOperand(p);
        // A group's characters ARE its storage image (GR4): the one alphabet, so no image.
        var sending = MoveClassifier.IsGroupSender(op)
            ? NewSending(GroupMoveSender(op), null, group: true)
            : ElementarySending(op);
        return ctx.Element.WholeFormalProbe(p) is { } probe ? b.Conditional(Omitted(probe), b.Constant(NullableSending, null), sending) : sending;
    }

    /// <summary>An elementary sender's characters as a MOVE sends them and the value of a numeric one; a numeric-edited one states its de-edit, which the record performs where
    /// §2023:14.9.25.4 GR5 has it take place (<see cref="DeEditOf"/>). A sender of usage national or bit states its representation beside its characters (<see cref="StorageImage.IfDiffers"/>). ⛔ A NUMERIC FUNCTION THE BINDER FOLDED TO
    /// A LITERAL (FUNCTION LENGTH) is still a function's returned value (§2023:15.4.1), so it is marked computed.</summary>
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
        NumX x = NumericRenderer.DeU(num.AsNum(op, ReceiverContext.None, SendingRef.MoveToNumeric));
        return x.Real ? NewSending(chars, image, real: ToReal(x.Node), computed: computed)
            : x.Dec ? NewSending(chars, image, computed: computed)
            : NewSending(chars, image, value: (ToWide(x.Node), x.Scale), computed: computed);
    }

    /// <summary><see cref="DeEditOf"/> for an item that sends one, or null for any other.</summary>
    internal EmitExpr? DeEditOfSender(DataItem item) =>
        item is { IsGroup: false, Pic: { Category: PicCategory.NumericEdited } edited } && (edited.LocaleEdit is not null || edited.EditMask is not null) ? DeEditOf(item) : null;

    /// <summary>A numeric-edited sender's de-edit, <c>static __e => value</c> over the characters it sends (§2023:14.9.25.4 GR5; <see cref="NumValue.DeEditedExact"/>, which holds
    /// the §2023:14.6.13.2 GR4 test).</summary>
    private EmitExpr DeEditOf(DataItem item)
    {
        var b = B;
        using var family = b.Family(EmitFamily.EditedData);
        var parameter = b.Stamp(new ParameterDecl("__e", Text, Nullability.Oblivious, null));
        return b.Lambda(null, [parameter], b.Block(b.Return(NumValue.DeEditedExact(b, b.Load(b.ParamAt(0, "__e", Text)), item))), DeEditFunction, isStatic: true);
    }

    /// <summary><c>new MoveSending(characters, Group, Fill, Numeric, Unscaled, Scale, Real, StorageImage, Approximate, Computed, NationalGroup, DeEdit)</c>, every argument stated, as a
    /// <c>MoveSending?</c> (the argument's <c>Sending</c>).</summary>
    private EmitExpr NewSending(EmitExpr characters, EmitExpr? image, bool group = false, bool fill = false, (EmitExpr Unscaled, int Scale)? value = null,
        EmitExpr? real = null, bool computed = false, bool nationalGroup = false, EmitExpr? deEdit = null)
    {
        var b = B;
        bool numeric = value is not null || real is not null || deEdit is not null;
        var sending = b.New(RuntimeRefs.MoveSending.New, characters, b.Constant(Bool, group), b.Constant(Bool, fill), b.Constant(Bool, numeric),
            value is { } v ? v.Unscaled : b.Default(Wide), b.Constant(Int, value?.Scale ?? 0),
            real is null ? b.Constant(NullableReal, null) : b.New(RuntimeRefs.Nullable_1.New.On(Real), real),
            image ?? b.Constant(Text, null), b.Constant(Bool, false), b.Constant(Bool, computed), b.Constant(Bool, nationalGroup),
            deEdit ?? b.Constant(DeEditFunction, null));
        return b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.MoveSending), sending);
    }

    // ── The accessor carrier ───────────────────────────────────────────────────────────────────

    /// <summary>⛔ AN ACCESSOR CARRIER OVER A CALLER PLACE — the BY REFERENCE / RETURNING aliasing form (design D1: <c>OverField</c> over the storage; a whole group crosses as
    /// its character image, distributed back through its image store). One arm per <see cref="CallCrossing"/>, so the ACTIVATING element's carrier and the ACTIVATED element's
    /// formal are built from the ONE classification. The lambdas read the activation's identified storage through its closure environment (<see cref="EmitCall"/>).</summary>
    internal EmitExpr RefCarrier(Place p)
    {
        var tree = Tree;
        var b = tree.Builder;
        switch (ActivationCrossing.Of(p))
        {
            // §2023:14.8.2.2's variable-length sentence: the carrier is the group's current-extent components, aliased through the SAME OverField shape. ⛔ It reads the
            // argument's STORAGE: a formal's fixed table past a dynamic-capacity table's capacity sees, and creates, the occurrences the table creates (§2023:14.2.3 GR8).
            case CallCrossing.VarGroup:
            {
                var read = tree.Places.VarGroupBoundaryImage(p, "CALL argument", byReference: true);
                return OverField(p, VarGroup, read, value => tree.Places.WriteVarGroupImage(p, value, "CALL boundary copy into"));
            }
            case CallCrossing.Text:
                return tree.Places.CharactersCarrier(p) is { } characters
                    ? Selected(p, Text, characters, p.Item.IsGroup && !p.Item.IsAsIfElementary ? CallEmitter.BoundaryImageWidth(p.Item) : null)
                    : OverField(p, Text, BoundaryImage(p), value => BoundaryCopy(p, value));
            // Native AND Managed share one rendering — the item's own carrier over its own field — because both ARE their storage rather than an image of it (GR8's "same
            // storage area"); two arms so the activated element's matching arms have something to be matched against.
            default:
            {
                var carrier = p.Item.ElementTreeType();
                return OverField(p, carrier, CarrierRead(p), value => tree.Places.Write(p, value));
            }
        }
    }

    /// <summary><c>ManagedPointer&lt;T&gt;.OverField(() =&gt; read, __v =&gt; { write(__v); })</c>, both lambdas of the activation's closure environment
    /// (<see cref="Selected"/>).</summary>
    private EmitExpr OverField(Place p, EmitType carrier, EmitExpr read, Func<EmitExpr, EmitStmt> write)
    {
        var b = B;
        // an object reference's carrier is held as possibly null (StorageTypes.ElementTreeType): the parameter states it by its annotation, the type argument by its type
        var (parameterType, nullability) = carrier is NullableType { Inner: var inner and not PrimitiveType } ? (inner, Nullability.Nullable) : (carrier, Nullability.Oblivious);
        var value = b.Stamp(new ParameterDecl("__v", parameterType, nullability, null));
        var store = b.Lambda(null, [value], b.Block(write(b.Load(b.ParamAt(0, "__v", parameterType)))), Setter(carrier), isStatic: false);
        return Selected(p, carrier, b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(carrier), null, Getter(carrier, read), store),
            p.Item.IsGroup && !p.Item.IsAsIfElementary ? CallEmitter.BoundaryImageWidth(p.Item) : null);
    }

    /// <summary>The carrier <paramref name="view"/> of the BY REFERENCE argument <paramref name="p"/>, a CALL's or an INVOKE's: the view itself, and where a subscript can
    /// select no occurrence (<see cref="PlaceTree.SelectionOf"/>) <c>CobolArgAdapt.Selected</c>, which then gives the formal parameter an area of its own that holds the empty value
    /// (D-FATAL-UNCHECKED). A character argument's is spaces, <paramref name="width"/> of them or the item's own number; a number, a boolean item, a pointer and a
    /// variable-length group are whole as the view reads them.</summary>
    internal EmitExpr Selected(Place p, EmitType carrier, EmitExpr view, int? width = null)
    {
        if (Tree.Places.SelectionOf(p) is not { } position) return view;
        var b = B;
        int positions = EmitTypeText.Is(carrier, Primitive.String) ? EmptyPositions(p, width) : 0;
        return positions == 0 ? b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.Selected_Int64_ManagedPointer_T, [carrier]), null, position, view)
            : b.Call(RuntimeRefs.CobolArgAdapt.Selected_Int64_ManagedPointer_String_Int32, null, position, view, b.Constant(Int, positions));
    }

    /// <summary>The characters <paramref name="image"/> of a BY CONTENT argument as the record the activating element allocates for it (§2023:14.2.3 GR9): at the item's own
    /// number of positions, which an occurrence out of range does not have, so its record is spaces.</summary>
    internal EmitExpr WholeContent(Place p, EmitExpr image)
    {
        if (!PlaceTree.CanSelectNone(p)) return image;
        int positions = EmptyPositions(p, p.Item.IsGroup && !p.Item.IsAsIfElementary ? CallEmitter.BoundaryImageWidth(p.Item) : null);
        return positions == 0 ? image
            : B.Call(RuntimeRefs.CobolString.Store, null, image, B.Constant(Int, positions), B.Constant(Bool, false), B.Constant(new PrimitiveType(Primitive.Char), ' '));
    }

    /// <summary>How many spaces stand for the empty value of <paramref name="p"/> as an argument, <paramref name="width"/> when it is stated; zero where the value read is
    /// whole already (a number, a boolean item) or the item states no number of positions.</summary>
    private static int EmptyPositions(Place p, int? width) =>
        width ?? (p is RefModPlace || p.Item.IsDynamicLength || p.Item.IsAnyLength ? 0
            : p.Item.OperandPic is { Category: PicCategory.Numeric or PicCategory.Boolean } ? 0
            : p.Item.IsAsIfElementary ? p.Item.AsIfPic!.Length
            : p.Item.Pic is { } pic ? p.Item.ByteWidth / Math.Max(1, pic.BytesPerPosition) : 0);

    /// <summary><c>() =&gt; value</c>, a <c>Func&lt;T&gt;</c> of the activation's closure environment.</summary>
    private Lambda Getter(EmitType carrier, EmitExpr value) =>
        B.Lambda(null, [], B.Block(B.Return(value)), new GenericInstance(RuntimeRefs.Types.Func_1, [carrier]), isStatic: false);

    private static EmitType Setter(EmitType carrier) => new GenericInstance(RuntimeRefs.Types.Action_1, [carrier]);

    // ── The boundary image ─────────────────────────────────────────────────────────────────────

    /// <summary>⛔ THE STRING IMAGE A PLACE CONTRIBUTES ACROSS THE ACTIVATION BOUNDARY: a reference-modified operand's slice (an elementary alphanumeric item over the slice,
    /// §2023:8.4.3.3.4 GR6, never the group arm), a bit or national group's ELEMENTARY value (§2023:14.8.2.1 NOTE: "A bit group or national group is treated as an elementary
    /// item"), a group's FULL storage image — not its operand value, and not an occurs-depending group's current extent: a BY REFERENCE formal "occupies the same storage area as
    /// the argument" (§2023:14.2.3 GR8) — an image-carried numeric leaf's storage bytes (GR9 moves the argument "without conversion"), and otherwise the item's operand text.
    /// <see cref="BoundaryStore"/> is its mirror, arm for arm.
    /// <para>⛔ A CROSSING BY REFERENCE REFERENCES NO CONTENT. An identifier is a sending operand of the CALL only where BY REFERENCE is neither specified nor implied (§2023:14.9.4.3
    /// SR4), so <paramref name="sending"/> checks nothing here (§2023:14.6.13.2 GR1) and content that is not valid reaches the formal as it stands: the activated element's class
    /// condition is what tells it. <see cref="ContentImage"/> passes the ordinary reference.</para></summary>
    internal EmitExpr BoundaryImage(Place p, SendingRef sending = SendingRef.NotReferenced)
    {
        var tree = Tree;
        var b = tree.Builder;
        var places = tree.Places;
        if (p is RefModPlace slice) return new OperandCharacters(num).FieldImage(slice, sending: sending);
        if (IsAsIfGroupCrossing(p)) return places.SendingGroupValue(FullAllocation(p));
        if (p.Item.IsGroup) return places.GroupImage(p, transfer: false);
        if (IsImageCarriedNumeric(p)) return tree.Places.Read(p);
        return new OperandCharacters(num).FieldImage(p, sending: sending);
    }

    /// <summary>⛔ THE BY CONTENT READ of a character-image argument — <see cref="BoundaryImage"/>, except that an OCCURS DEPENDING group sends only its current extent
    /// (§2023:14.8.2.2: "For an occurs-depending group item passed by content, the length of the argument is determined by the rules of the OCCURS clause for a sending data item").</summary>
    internal EmitExpr ContentImage(Place p)
    {
        if (p is not OdoGroupPlace) return BoundaryImage(p, SendingRef.Normal);
        return Tree.Places.SendingGroupValue(p);
    }

    /// <summary>⛔ A BOUNDARY COPY of a character image into its storage — the write half of a BY REFERENCE argument's view and a formal's copy-in: <see cref="BoundaryStore"/>,
    /// except that a GROUP of a cell-backed class takes the image as the copy it is, which records no receiving reference (a group's write half is a whole-image copy at the
    /// return, whichever occurrences the activated element stored into).</summary>
    internal EmitStmt BoundaryCopy(Place p, EmitExpr value) =>
        p.Item.IsGroup && FullAllocation(p) is RedefViewPlace v
            ? Tree.Places.WriteGroupCopy(v, value)
            : BoundaryStore(p, value);

    /// <summary>⛔ THE BOUNDARY WRITE HALF (the mirror of <see cref="BoundaryImage"/> arm for arm): a reference-modified operand splices
    /// its slice back, a bit or national group distributes its elementary value, a group its FULL image, and an image-carried numeric leaf stores the text as it stands, fitted
    /// to its character positions (content in, content out: §2023:14.2.3 GR8, §2023:14.6.5).</summary>
    internal EmitStmt BoundaryStore(Place p, EmitExpr value)
    {
        var tree = Tree;
        var b = tree.Builder;
        if (p is RefModPlace) return tree.Places.Write(p, value);
        if (IsAsIfGroupCrossing(p)) return tree.Places.Write(FullAllocation(p), value);
        if (p.Item.IsGroup && p is not RedefViewPlace)
            return tree.Places.WriteFullGroupImage(p, value);
        if (IsImageCarriedNumeric(p))
            return tree.Places.Write(p, b.Call(RuntimeRefs.CobolString.Store, null, value, b.Constant(Int, p.Item.ImageWidth), b.Constant(Bool, false), b.Constant(new PrimitiveType(Primitive.Char), ' ')));
        return tree.Places.Write(p, value);
    }

    /// <summary>⛔ THE RECORD OF A KNOWN FORMAL FILLED FROM A BOOLEAN VALUE — the C# string
    /// expression a BY CONTENT boolean-expression-1 or boolean literal-2 (<paramref name="value"/>) crosses as into
    /// <paramref name="formal"/>, for the CALL and function lanes (<see cref="ArgCarrierText"/>) and the INVOKE lane alike.
    /// <para>⛔ ANY LENGTH IS TESTED FIRST, AND THE ORDER IS THE WHOLE POINT. §2023:13.18.2.3 SR1 admits the picture symbol '1'
    /// as well as 'N' and 'X', so a category-BOOLEAN formal can carry ANY LENGTH — and §2023:13.18.2.4 GR1b then makes n "the
    /// length of the corresponding argument", not the one symbol its PICTURE spells (measured: `01 AL PIC 1 ANY LENGTH`
    /// received B"1000" as B"1" while the category test came first). Otherwise §2023:14.8.2.3.3 rule 2d makes the crossing a MOVE
    /// with the argument as its sending operand, so the value is that MOVE's sender (<see cref="BoundBoolOperand"/>, of the
    /// length §2023:8.8.2 GR10 gives the expression) and the record is the MOVE's own (<see cref="MovedRecordBuilder.RecordValue"/>): the one receiving
    /// store of every category — a BOOLEAN receiver pads and truncates in boolean ZEROS (§2023:14.6.8.6), an ALPHANUMERIC or
    /// NATIONAL one in spaces with the boolean characters moved as-is (§2023:14.9.25.4 GR6a — "If the sending item is of class
    /// boolean, its boolean value shall be moved"), an alphanumeric-edited or national-edited one EDITS them (GR6 —
    /// `B"10"` into PIC XBX is "1 0"), and a JUSTIFIED one right-justifies — and a plain GROUP formal takes the characters
    /// as §2023:14.9.25.4 GR4's group move does, an alphanumeric copy to the group's image width, space-filled.
    /// There is no second store of a boolean beside the MOVE's (a hand-written one would skip the editing).
    /// A NUMERIC formal never reaches here: §2023:14.8.2.3.3 rule 2 a) refuses a boolean sender at bind (COBOL0828).</para></summary>
    internal EmitExpr BooleanArgumentRecord(EmitBuilder b, BoundBoolExpr value, DataItem formal)
    {
        var sender = new BoundBoolOperand(value);
        if (formal.IsAnyLength) return new OperandCharacters(num).AsString(sender);
        if (formal.IsPlainGroup)
            return AlphanumericMove.Fit(b, new OperandCharacters(num).AsString(sender), BoundaryImageWidth(formal), justified: false);
        return IsMovedFormal(formal)
            ? records.RecordValue(sender, formal)
            : throw new InvalidOperationException(
                $"CallEmitter.BooleanArgumentRecord: a BY CONTENT boolean argument reached formal '{formal.CobolName}', which no MOVE fills (bind refuses it)");
    }
}
