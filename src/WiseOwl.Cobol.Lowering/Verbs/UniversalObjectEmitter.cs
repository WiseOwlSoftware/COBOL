// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The activating half of an invocation by name (ISO §2023:14.9.23.4 GR7c): the statement boxes each argument in its own canonical form and hands the invocation to the
/// object's <c>__CobolInvoke</c>, whose arm (<see cref="UniversalDispatchEmitter"/>) unboxes it into the formal's.
/// <para>Two statements take it: the universal INVOKE, whose receiver is described with no class, and a typed INVOKE of an object whose class resolves the name by a search of its own
/// (§2023:9.3.6; <see cref="CobolObject.ResolvesApart"/>). A CLR member stands for the methods of one signature, so CLR dispatch finds the
/// method of every class whose methods of the name share one. A class that inherits methods of several signatures can be compiled after the statement, which names no such class: it asks
/// the object, and hands it the invocation by name. An argument passed by reference crosses as a universal one's does; one passed by content or by value crosses as the sending operand a
/// CALL states to a program it does not see, which the bound method's arm lands in its parameter's record (<see cref="MethodBoundary.Landed"/>).</para>
/// </summary>
internal sealed class UniversalObjectEmitter(EmitContext ctx, NumericRenderer num, PtrEmitter ptr, OperandEvaluationEmitter operands, CallArgumentRenderer arguments, BoundaryImages images, ArgumentFacts facts, BoundaryItemNodes items, ResultLengthNodes lengths, ActivationReturnEmitter returns, MethodBoundary boundary, EcState ecState)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly EmitType NullableInvokeArg = new NullableType(RuntimeRefs.Types.CobolInvokeArg);
    private static readonly EmitType NullableDescription = new NullableType(RuntimeRefs.Types.ActivationDescription);

    /// <summary>Caller-side universal dispatch: box every argument per its own descriptor's canonical form, dispatch through the GR5 null guard with the bind-normalized
    /// literal or the runtime-normalized identifier-2 value, and deliver RETURNING (GR8) through the receiver's own storage form. Every identifier argument's box is live over the
    /// argument (SR6, all BY REFERENCE; §2023:14.2.3 GR8): the callee's formal is a view over it and its area is the argument's cell, so there is no copy-out.</summary>
    public ImmutableArray<EmitStmt> EmitUniversalInvoke(BoundInvokeUniversal u)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = ctx.Names.Ordinal(NameSequence.StoreTemporary);
        // every identifier argument is BY REFERENCE (§2023:14.9.23.3 SR6), so each is a receiving operand (SR20), as the RETURNING item is (SR22)
        body.AddRange(tree.Places.ReferenceElements([.. u.Args.Select(a => a.Source), u.Returning], AccessDir.Receiving));
        var argType = RuntimeRefs.Types.CobolInvokeArg;
        var boxes = ImmutableArray.CreateBuilder<EmitExpr>();
        foreach (var a in u.Args)
        {
            if (a.Address is { } ao)
            {
                // An address-identifier boxes its pointer VALUE (the one address-operand node the typed path uses) under its class-pointer descriptor; SR19 makes it sending, so
                // nothing copies back.
                var boxed = NewInvokeArg(b, RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, facts.DescribedItem(null, a.Description), ObjectNodes.ToObject(b, ptr.AddressOperand(ao)));
                boxes.Add(boxed);
                continue;
            }
            if (a.Source is not { } src)
            {
                boxes.Add(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null));   // a spelled OMITTED argument boxes as the omitted sentinel
                continue;
            }
            boxes.Add(LiveArgument(b, tree, src, a.Description));
        }
        var boxArray = b.NewLocal(NameStems.UniversalArguments.At(id), new ArrayType(argType));
        body.Add(b.LocalDecl(boxArray, b.ArrayInit(argType, boxes.ToImmutable())));
        var returned = b.NewLocal(NameStems.UniversalReturned.At(id), u.Returning is not null ? argType : new NullableType(argType));
        body.Add(b.LocalDecl(returned, u.ReturningDescription is { } rd && u.Returning is not null
            ? NewInvokeArg(b, RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, facts.DescribedItem(u.Returning, rd))
            : b.Constant(new NullableType(argType), null)));
        EmitExpr selector, written;
        if (u.MethodLiteral is { } lit) (selector, written) = (b.Constant(Str, WiseOwl.Cobol.Runtime.Control.CobolObject.NormalizeMethodName(lit)), b.Constant(Str, lit));
        else
        {
            // identifier-2's CHARACTER VALUE (§2023:14.9.23.4 GR2a: "the content of the data item referenced by identifier-2"), formed in the edition's spelling as the literal's
            // is (the one unit-name reader, PtrEmitter.UnitName), then normalized for dispatch
            var named = b.NewLocal(NameStems.UniversalMethodName.At(id), Str);
            body.Add(b.LocalDecl(named, ptr.UnitName(null, u.MethodSource!)));
            written = b.Load(b.LocalAt(named));
            selector = b.Call(RuntimeRefs.CobolObject.NormalizeMethodName, null, written);
        }
        var receiver = ObjectNodes.RequireNonNull(b, tree.Places.Read(u.Receiver), ObjectNodes.ObjectTypeOf(u.Receiver));
        body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__CobolInvoke, receiver, selector, written, b.Load(b.LocalAt(boxArray)), b.Load(b.LocalAt(returned)))));
        body.AddRange(operands.ElementReturned());
        if (u.Returning is { } ret)
            body.Add(b.Commented(UniversalWrite(b, tree, ret, b.Call(RuntimeRefs.CobolInvokeArg.get_Value, b.Load(b.LocalAt(returned))), argumentView: false),
                "RETURNING delivery (§2023:14.9.23.4 GR8)"));
        body.AddRange(returns.EmitActivationReturned(u, out _));   // the universal path returns the same way a typed INVOKE does
        return body.ToImmutable();
    }

    public ImmutableArray<EmitStmt> EmitInvokeByName(EmitBuilder b, TreeEmission tree, BoundInvoke inv, InvocationByName named, string key, EmitExpr receiver)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var args = (inv.Args ?? []).Take(named.Written).ToList();
        int id = ctx.Names.Ordinal(NameSequence.StoreTemporary);
        body.AddRange(tree.Places.ReferenceElements([.. args.Where(a => a.WriteBack).Select(a => a.Source), inv.Returning], AccessDir.Receiving));   // §2023:14.9.23.3 SR20, SR22
        var argType = RuntimeRefs.Types.CobolInvokeArg;
        var boxArray = b.NewLocal(NameStems.UniversalArguments.At(id), new ArrayType(argType));
        using (var unit = num.OpenUnit())
            body.Add(b.LocalDecl(boxArray, unit.Evaluated(b.ArrayInit(argType, [.. args.Select(a => NamedArgument(b, tree, a) is var arg && (a.ContentExpr ?? (object?)a.ContentBool) is not null ? num.Operator(arg) : arg)]))));
        var length = lengths.AskLength(inv.Returning);
        if (length is not null) body.Add(length.Declaration);
        var returned = b.NewLocal(NameStems.UniversalReturned.At(id), inv.Returning is null ? NullableInvokeArg : argType);
        body.Add(b.LocalDecl(returned, inv.Returning is not { } receiving ? b.Constant(NullableInvokeArg, null)
            : b.Call(RuntimeRefs.CobolInvokeArg.Receiving, null, facts.DescribedItem(receiving, named.Returning!), MethodBoundary.ReceiverLength(b, tree, receiving),
                length is null ? OoSignatureNodes.NoQuestion(b) : b.Load(b.LocalAt(length.Asked)), MovedResult(b, receiving))));
        body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__CobolInvoke, receiver, b.Constant(Str, key), b.Constant(Str, inv.Method!.DisplayName), b.Load(b.LocalAt(boxArray)), b.Load(b.LocalAt(returned)))));
        if (length is not null) body.Add(length.Received);
        body.AddRange(operands.ElementReturned());
        if (inv.Returning is { } ret)
            body.Add(b.Commented(UniversalWrite(b, tree, ret, b.Call(RuntimeRefs.CobolInvokeArg.get_Value, b.Load(b.LocalAt(returned))), argumentView: false),
                "RETURNING delivery (§2023:14.9.23.4 GR8)"));
        body.AddRange(returns.EmitActivationReturned(inv, out _));
        return body.ToImmutable();
    }

    /// <summary>One argument of an invocation by name (<see cref="CobolInvokeArg.Passed"/>, <see cref="CobolInvokeArg.Typed"/>).</summary>
    private EmitExpr NamedArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a)
    {
        EmitExpr Typed(EmitExpr box) => b.Call(RuntimeRefs.CobolInvokeArg.Typed, box);
        if (a.Omitted) return Typed(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null));
        var named = a.ByName ?? throw new InvalidOperationException($"UniversalObjectEmitter: the argument for '{a.Formal.DisplayName}' has no description for a method of another signature");
        if (named.Mode is CobolPassMode.Reference) return Typed(LiveArgument(b, tree, a.Source!, named.Description));
        var sent = a.Sent;
        // a strongly-typed group that no characters represent crosses as its leaves, which only a parameter of its type takes
        var leaves = sent?.Place is { } typed && ActivationCrossing.LeafCarried(typed.Item) ? typed : null;
        EmitExpr Described(ActivationDescription d) => facts.DescribedItem(sent?.Place, d);
        var passed = b.Call(RuntimeRefs.CobolInvokeArg.Passed, null, Described(named.Description),
            named.Equivalent is { } equivalent ? Described(equivalent) : b.Constant(NullableDescription, null),
            named.Literal is { } literal ? LiteralNodes.Shape(b, literal) : b.Constant(new NullableType(RuntimeRefs.Types.LiteralShape), null),
            leaves is null ? b.Constant(ObjectNodes.NullableObject, null) : ObjectNodes.ToObject(b, tree.Places.GroupLeaves(leaves)),
            sent is null ? arguments.ObjectArgument(named.Mode, tree.Self, b.Load(b.ThisAt(tree.Self)))   // SELF
                : leaves is null ? arguments.Arg(sent, describe: false, landsAtRunTime: true) : arguments.ObjectArgument(named.Mode, ObjectNodes.ObjectType, b.Constant(ObjectNodes.NullableObject, null)),
            b.Constant(Bool, ecState.SizeTruncationChecking));
        return leaves is not null && ctx.Element.WholeFormalProbe(leaves) is { } probe
            ? b.Conditional(facts.Omitted(probe), Typed(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null)), passed) : passed;
    }

    /// <summary>The box of the argument <paramref name="src"/>, passed by reference and described by <paramref name="described"/>.</summary>
    private EmitExpr LiveArgument(EmitBuilder b, TreeEmission tree, Place src, ActivationDescription described)
    {
        // The box is live over the argument (§2023:14.2.3 GR8): its accessors read and write the argument's own storage, so the method's formal (a view over the box) is
        // the argument, and there is no copy-out. An argument whose characters stand in place states them too (CobolInvokeArg.Characters), by the carrier a CALL gives it.
        var getter = b.Lambda(null, [], b.Block(b.Return(ObjectNodes.ToObject(b, UniversalRead(b, tree, src)))), new GenericInstance(RuntimeRefs.Types.Func_1, [ObjectNodes.ObjectType]), isStatic: false);
        var v = b.Stamp(new ParameterDecl("__v", ObjectNodes.ObjectType, Nullability.Nullable, null));
        var setter = b.Lambda(null, [v], b.Block(UniversalWrite(b, tree, src, b.Load(b.ParamAt(0, "__v", ObjectNodes.ObjectType)), argumentView: true)),
            new GenericInstance(RuntimeRefs.Types.Action_1, [ObjectNodes.ObjectType]), isStatic: false);
        var area = facts.ArgumentAreaNode(src) ?? OoSignatureNodes.NoArea(b);
        EmitExpr live = b.New(RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Func_Object_Action_Object_CellPointer, facts.DescribedItem(src, described), getter, setter, area);
        if (ActivationCrossing.Of(src) is CallCrossing.Text && !ActivationCrossing.LeafCarried(src.Item) && tree.Places.CharactersCarrier(src) is { } characters)
            live = b.ObjectInit((New)live, b.PropertyInit(RuntimeRefs.CobolInvokeArg.Characters, images.Selected(src, Str, characters, BoundaryFacts.GroupWindow(src))));
        // A forwarded formal (§2023:8.8.4.8.4 GR1c) boxes its presence and is read only when present (§2023:14.9.23.4 GR10's "except as an argument").
        return ctx.Element.WholeFormalProbe(src) is { } probe
            ? b.Conditional(facts.Omitted(probe),
                b.New(RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, facts.DescribedItem(null, described), b.Constant(ObjectNodes.NullableObject, null), b.Constant(Bool, true)),
                live)
            : live;
    }

    /// <summary><c>new CobolInvokeArg(description[, value])</c>, the trailing defaults left to the constructor.</summary>
    private static EmitExpr NewInvokeArg(EmitBuilder b, CtorRef ctor, EmitExpr description, EmitExpr? value = null) =>
        b.New(ctor, description, value ?? b.Omitted(ctor, 1), b.Omitted(ctor, 2));

    /// <summary>The caller's box of one universal argument, the canonical box, in the argument's own form (the callee converts a group box it admits in another shape,
    /// <see cref="UniversalGroupCarrier"/>): a string-carried item → string, a variable-length group → its carrier (its storage: every universal argument is BY REFERENCE,
    /// §2023:14.9.23.3 SR6), a strong group with no image → its leaf vector, an object reference → the reference, a numeric → the form in which it
    /// crosses a method boundary (<see cref="MethodBoundary.NumericAs"/>), so the content of an item with a byte image reaches the formal as it stands (§2023:14.2.3 GR8). Any other group is string-carried, so its box is its character image, the one boundary reader the CALL and the typed INVOKE use.
    /// <see cref="UniversalWrite"/> carries the twin of every arm here.</summary>
    private EmitExpr UniversalRead(EmitBuilder b, TreeEmission tree, Place p) =>
        p is RefModPlace ? tree.Places.Read(p)
        : ActivationCrossing.Of(p) is CallCrossing.VarGroup ? tree.Places.VarGroupBoundaryImage(p, "INVOKE argument", byReference: true)
        : ActivationCrossing.LeafCarried(p.Item) ? tree.Places.GroupLeaves(p)
        : p.Item.IsGroup ? images.BoundaryImage(p)
        : boundary.NumericAs(p.Item, tree.Places.Read(p), OoSignatureNodes.CrossingType(p.Item));

    /// <summary>The caller's copy-out or RETURNING delivery of a universal box: the twin of <see cref="UniversalRead"/>, arm for arm. The box comes back in the argument's own form
    /// (a smaller formal group's write-back is spliced over the argument's image by the callee, §2023:14.8.2.2 SR1), so a fixed group takes its whole image back through the
    /// boundary writer that distributes the full image.
    /// <para><paramref name="argumentView"/> is true for the write half of an argument's live box, false for the RETURNING delivery. The write half of a group's box is the method's
    /// whole image stored back at its return, so it is a boundary copy that records no receiving reference (<see cref="BoundaryImages.BoundaryCopy"/>); the RETURNING delivery is the
    /// INVOKE statement's own store into its receiving item (§2023:14.9.23.4 GR8), recorded like any other store (<see cref="BoundaryImages.BoundaryStore"/>).</para></summary>
    private EmitStmt UniversalWrite(EmitBuilder b, TreeEmission tree, Place p, EmitExpr box, bool argumentView)
    {
        if (p is RefModPlace) return tree.Places.Write(p, ObjectNodes.FromObject(b, box, Str));
        if (ActivationCrossing.Of(p) is CallCrossing.VarGroup) return tree.Places.WriteVarGroupImage(p, ObjectNodes.FromObject(b, box, RuntimeRefs.Types.CobolVarGroup), "INVOKE copy-out into");
        if (ActivationCrossing.LeafCarried(p.Item)) return tree.Places.WriteGroupLeaves(p, ObjectNodes.FromObject(b, box, new ArrayType(ObjectNodes.NullableObject)));
        if (p.Item.IsGroup) return argumentView ? images.BoundaryCopy(p, ObjectNodes.FromObject(b, box, Str)) : images.BoundaryStore(p, ObjectNodes.FromObject(b, box, Str));
        if (p.Item.Pic is { Category: PicCategory.Numeric }) return tree.Places.Write(p, boundary.NumericAs(p.Item, ObjectNodes.FromObject(b, box, OoSignatureNodes.CrossingType(p.Item)), MethodBoundary.StoredType(p.Item)));
        if (ActivationCrossing.StringCarried(p.Item)) return tree.Places.Write(p, ObjectNodes.FromObject(b, box, Str));
        if (p.Item.Pic is { Category: PicCategory.ObjectReference })
            return tree.Places.Write(p, b.Call(new MethodInstance(RuntimeRefs.CobolObject.NarrowUniversal, [ObjectNodes.ObjectTypeOf(p)]), null, box,
                b.Constant(Str, $"INVOKE (universal) delivery into '{p.Item.CobolName}'"), b.Constant(Str, "ISO §2023:14.9.23.4 GR7c; §2023:14.8.3.3")));
        return tree.Places.Write(p, ObjectNodes.FromObject(b, box, p.Item.ElementTreeType()));
    }

    /// <summary>The receiving half of the MOVE of a result of another description to <paramref name="receiving"/> (§2023:9.3.6 match rule 7), a <c>Func&lt;CobolArg, object?&gt;</c> that
    /// answers with the item's box form; null for a reference-modified item, whose store takes the characters.</summary>
    private EmitExpr MovedResult(EmitBuilder b, Place receiving)
    {
        var type = new GenericInstance(RuntimeRefs.Types.Func_2, [RuntimeRefs.Types.CobolArg, ObjectNodes.NullableObject]);
        if (receiving is RefModPlace || receiving.Item.Pic is { Category: PicCategory.ObjectReference } || ActivationCrossing.LeafCarried(receiving.Item)) return b.Constant(type, null);
        var sent = b.Stamp(new ParameterDecl("__r", RuntimeRefs.Types.CobolArg, Nullability.Oblivious, null));
        var landed = b.Call(RuntimeRefs.CobolInvokeArg.LandedResult, null, items.LandingItem(b, receiving.Item), b.Load(b.ParamAt(0, "__r", RuntimeRefs.Types.CobolArg)));
        return b.Lambda(null, [sent], b.Block(b.Return(ObjectNodes.ToObject(b, boundary.Landed(b, receiving.Item, landed)))), type, isStatic: false);
    }
}
