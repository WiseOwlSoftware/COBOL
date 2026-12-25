// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TYPED INVOCATION OF AN OBJECT WHOSE CLASS RESOLVES THE NAME BY A SEARCH OF ITS OWN (§2023:9.3.6; <see cref="CobolObject.ResolvesApart"/>; docs/OO_DESIGN.md, "Reaching the method").
/// A CLR member stands for the methods of one signature, so CLR dispatch finds the method of every class whose methods of the name share one. A class that inherits methods of several
/// signatures can be compiled after the statement, which names no such class: it asks the object, and hands it the invocation by name through the switch a universal one goes to
/// (<see cref="CobolInvokeMembers"/>). An argument passed by reference crosses as a universal one's does; one passed by content or by value crosses as the sending operand a CALL
/// states to a program it does not see, which the bound method's arm lands in its parameter's record (<see cref="LandedValue"/>).
/// </summary>
internal sealed partial class OoEmitter
{
    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);
    private static readonly EmitType NullableDescription = new NullableType(RuntimeRefs.Types.ActivationDescription);

    /// <summary><paramref name="inv"/> as a question to the object: by the name when its class resolves it apart, else the call of the described class's member.</summary>
    private ImmutableArray<EmitStmt> EmitByClassOfObject(BoundInvoke inv, InvocationByName named)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var m = inv.Method!;
        string key = inv.Form is InvokeForm.Super && _frame is { } f ? NamingConvention.SuperSearchKey(f.Rendered, m.DispatchKey) : m.DispatchKey;
        EmitExpr Receiver() => inv.Receiver is { } reference ? tree.Places.Read(reference)
            : inv.Form is InvokeForm.Factory ? b.Call(FactoryInstanceGetter(FactoryClassOf(inv.ClassClrName)), null) : b.Load(b.ThisAt(tree.Self));
        return [b.Commented(b.If(b.Call(RuntimeRefs.CobolObject.ResolvesApart, null, b.Convert(Receiver(), NullableObject, ConversionKind.Reference), b.Constant(Str, key)),
                b.Block(EmitInvokeByName(b, tree, inv, named, key, b.Convert(Receiver(), RuntimeRefs.Types.CobolObject, ConversionKind.Reference, isImplicit: false))),
                b.Block(EmitInvoke(inv with { ByName = null }))),
            "§2023:9.3.6 — the class of the object resolves the method")];
    }

    private ImmutableArray<EmitStmt> EmitInvokeByName(EmitBuilder b, TreeEmission tree, BoundInvoke inv, InvocationByName named, string key, EmitExpr receiver)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var args = (inv.Args ?? []).Take(named.Written).ToList();
        int id = Ctx.Names.Ordinal(NameSequence.StoreTemporary);
        body.AddRange(tree.Places.ReferenceElements([.. args.Where(a => a.WriteBack).Select(a => a.Source), inv.Returning], AccessDir.Receiving));   // §2023:14.9.23.3 SR20, SR22
        var argType = RuntimeRefs.Types.CobolInvokeArg;
        var boxArray = b.NewLocal(NameStems.UniversalArguments.At(id), new ArrayType(argType));
        using (var unit = Num.OpenUnit())
            body.Add(b.LocalDecl(boxArray, unit.Evaluated(b.ArrayInit(argType, [.. args.Select(a => NamedArgument(b, tree, a) is var arg && (a.ContentExpr ?? (object?)a.ContentBool) is not null ? Num.Operator(arg) : arg)]))));
        var length = U.Call.AskLength(inv.Returning);
        if (length is not null) body.Add(length.Declaration);
        var returned = b.NewLocal(NameStems.UniversalReturned.At(id), inv.Returning is null ? NullableInvokeArg : argType);
        body.Add(b.LocalDecl(returned, inv.Returning is not { } receiving ? b.Constant(NullableInvokeArg, null)
            : b.Call(RuntimeRefs.CobolInvokeArg.Receiving, null, U.Call.DescribedItem(receiving, named.Returning!), ReceiverLength(b, tree, receiving),
                length is null ? NoQuestion(b) : b.Load(b.LocalAt(length.Asked)), MovedResult(b, receiving))));
        body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__CobolInvoke, receiver, b.Constant(Str, key), b.Constant(Str, inv.Method!.DisplayName), b.Load(b.LocalAt(boxArray)), b.Load(b.LocalAt(returned)))));
        if (length is not null) body.Add(length.Received);
        body.AddRange(U.Call.ElementReturned());
        if (inv.Returning is { } ret)
            body.Add(b.Commented(UniversalWrite(b, tree, ret, b.Call(RuntimeRefs.CobolInvokeArg.get_Value, b.Load(b.LocalAt(returned))), argumentView: false),
                "RETURNING delivery (§2023:14.9.23.4 GR8)"));
        body.AddRange(U.Call.EmitActivationReturned(inv, out _));
        return body.ToImmutable();
    }

    /// <summary>One argument of an invocation by name (<see cref="CobolInvokeArg.Passed"/>, <see cref="CobolInvokeArg.Typed"/>).</summary>
    private EmitExpr NamedArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a)
    {
        EmitExpr Typed(EmitExpr box) => b.Call(RuntimeRefs.CobolInvokeArg.Typed, box);
        if (a.Omitted) return Typed(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null));
        var named = a.ByName ?? throw new InvalidOperationException($"OoEmitter: the argument for '{a.Formal.DisplayName}' has no description for a method of another signature");
        if (named.Mode is CobolPassMode.Reference) return Typed(LiveArgument(b, tree, a.Source!, named.Description));
        var sent = a.Sent;
        // a strongly-typed group that no characters represent crosses as its leaves, which only a parameter of its type takes
        var leaves = sent?.Place is { } typed && ActivationCrossing.LeafCarried(typed.Item) ? typed : null;
        EmitExpr Described(ActivationDescription d) => U.Call.DescribedItem(sent?.Place, d);
        var passed = b.Call(RuntimeRefs.CobolInvokeArg.Passed, null, Described(named.Description),
            named.Equivalent is { } equivalent ? Described(equivalent) : b.Constant(NullableDescription, null),
            named.Literal is { } literal ? LiteralNodes.Shape(b, literal) : b.Constant(new NullableType(RuntimeRefs.Types.LiteralShape), null),
            leaves is null ? b.Constant(NullableObject, null) : ToObject(b, tree.Places.GroupLeaves(leaves)),
            sent is null ? U.Call.ObjectArgument(named.Mode, tree.Self, b.Load(b.ThisAt(tree.Self)))   // SELF
                : leaves is null ? U.Call.Arg(sent, describe: false, landsAtRunTime: true) : U.Call.ObjectArgument(named.Mode, ObjectType, b.Constant(NullableObject, null)),
            b.Constant(Bool, ecState.SizeTruncationChecking));
        return leaves is not null && Ctx.Element.WholeFormalProbe(leaves) is { } probe
            ? b.Conditional(U.Call.Omitted(probe), Typed(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null)), passed) : passed;
    }

    /// <summary>The receiving half of the MOVE of a result of another description to <paramref name="receiving"/> (§2023:9.3.6 match rule 7), a <c>Func&lt;CobolArg, object?&gt;</c> that
    /// answers with the item's box form; null for a reference-modified item, whose store takes the characters.</summary>
    private EmitExpr MovedResult(EmitBuilder b, Place receiving)
    {
        var type = new GenericInstance(RuntimeRefs.Types.Func_2, [RuntimeRefs.Types.CobolArg, NullableObject]);
        if (receiving is RefModPlace || receiving.Item.Pic is { Category: PicCategory.ObjectReference } || ActivationCrossing.LeafCarried(receiving.Item)) return b.Constant(type, null);
        var sent = b.Stamp(new ParameterDecl("__r", RuntimeRefs.Types.CobolArg, Nullability.Oblivious, null));
        var landed = b.Call(RuntimeRefs.CobolInvokeArg.LandedResult, null, U.Call.LandingItem(b, receiving.Item), b.Load(b.ParamAt(0, "__r", RuntimeRefs.Types.CobolArg)));
        return b.Lambda(null, [sent], b.Block(b.Return(ToObject(b, LandedValue(b, receiving.Item, landed)))), type, isStatic: false);
    }

    /// <summary>The value of the one argument of <paramref name="args"/>, which was landed in a record of <paramref name="item"/>'s description, in the form the item crosses a method
    /// boundary in (<see cref="OoSignatureNodes.FormalCrossingType"/>): read through the adapter a program's formal of that description reads it by
    /// (<see cref="ActivatedFormalEmitter"/>).</summary>
    private EmitExpr LandedValue(EmitBuilder b, DataItem item, EmitExpr args)
    {
        var first = b.Constant(Int, 0);
        EmitExpr Value(EmitType type, EmitExpr carrier) => b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(type), carrier);
        var crossing = OoSignatureNodes.FormalCrossingType(item);
        if (OoVarGroupCarried(item)) return Value(RuntimeRefs.Types.CobolVarGroup, b.Call(RuntimeRefs.CobolArgAdapt.VarGroupValue, null, args, first, ActivatedFormalEmitter.FormalAtoms(b, Ctx.Atoms, item)));
        if (item is { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic })
        {
            var native = CarrierTypes.Of(pic.Carrier);
            EmitExpr Profile() => NumProfileTree.Of(pic, Ctx.SignEncoding);
            return NumericAs(item, Value(native, b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.NumValue, [native]), null, args, first, Profile(), b.Constant(Int, pic.Scale))), crossing,
                () => b.AddressOf(b.ValueAt(Profile()), EmitRefKind.In));
        }
        if (!EmitTypeText.Is(crossing, Primitive.String)) return Value(crossing, b.Call(new MethodInstance(RuntimeRefs.CobolArgAdapt.SlotValue, [crossing]), null, args, first));
        return Value(Str, item.IsDynamicLength ? b.Call(RuntimeRefs.CobolArgAdapt.DynText, null, args, first, b.Constant(Int, item.DynMaxSize))
            : b.Call(RuntimeRefs.CobolArgAdapt.Text, null, args, first,
                b.Constant(Int, item.IsAnyLength ? -1 : item.IsGroup ? Math.Max(1, CallEmitter.BoundaryImageWidth(item)) : CallEmitter.ElementaryFormalWindow(item)),
                ActivatedFormalEmitter.GroupFormalAtoms(b, Ctx.Atoms, item),
                b.Lambda(null, [], b.Block(b.Return(b.Constant(Str, ""))), new GenericInstance(RuntimeRefs.Types.Func_1, [Str]), isStatic: true)));
    }

    /// <summary>The bound method's result, in its box form <paramref name="result"/>, handed to the invocation's returning item (<see cref="CobolInvokeArg.Deliver"/>) with what the MOVE
    /// to an item of another description reads of its sender: a numeric item's profile, a numeric-edited one's de-edit.</summary>
    private EmitStmt DeliveredResult(EmitBuilder b, EmitExpr receiver, EmitExpr result, EmitExpr description, DataItem returning) =>
        b.Do(b.Call(RuntimeRefs.CobolInvokeArg.Deliver, receiver, result, description,
            returning is { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic }
                ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), NumProfileTree.Of(pic, Ctx.SignEncoding)) : b.Constant(NullableProfile, null),
            U.Call.DeEditOfSender(returning) ?? b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [Str, RuntimeRefs.Types.CobolDec]), null)));

    /// <summary>The class's <c>__ResolvesApart</c> override: the names, and the unqualified SUPERs of its superclasses, whose search an object of it makes itself
    /// (<see cref="OoClassSymbol.SearchedApart"/>); null when it answers as the class it is derived from does.</summary>
    private MethodDecl? ResolvesApartMember(EmitBuilder b, ModuleType self)
    {
        if (_frame is not { Position: 0 } f || f.Stack.SearchedApart(f.Factory).ToList() is not { Count: > 0 } answers) return null;
        var overridden = RuntimeRefs.CobolObject.__ResolvesApart;
        var name = b.NewLocal("__name", Str);
        var body = ImmutableArray.Create<EmitStmt>(
            b.StringSwitch(b.Load(b.LocalAt(name)), [.. answers.GroupBy(a => a.Apart).Select(same =>
                b.Stamp(new StringSwitchSection([.. same.Select(a => b.Stamp(new ConstantCase(b.Constant(Str, a.Key))))], b.Block(b.Return(b.Constant(Bool, same.Key))))))]),
            b.Return(b.BaseCall(self, overridden, b.Load(b.LocalAt(name)))));
        return b.Stamp(new MethodDecl(overridden.Name, [b.Stamp(new ParameterDecl(name.Name, Str, Nullability.Oblivious, null))], Bool, Nullability.Oblivious, IsStatic: false,
            Visibility.Public, b.Block(Closures.Body([name], body)), [])) with { Slot = MethodSlot.Override, Overridden = overridden };
    }
}

/// <summary>The two sides of the literal question (<see cref="LiteralCapacity.Truncates"/>) as nodes.</summary>
internal static class LiteralNodes
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    public static EmitExpr Shape(EmitBuilder b, LiteralShape s) =>
        b.New(RuntimeRefs.LiteralShape.New, b.Constant(Int, s.Length), b.Constant(Flag, s.National), Optional(b, s.Digits), b.Constant(Int, s.Low), b.Constant(Flag, s.Negative));

    public static EmitExpr Capacity(EmitBuilder b, LiteralCapacity c) =>
        b.New(RuntimeRefs.LiteralCapacity.New, b.Constant(Int, c.Positions), b.Constant(Flag, c.AlphanumericGroup), b.Constant(Int, c.Digits), b.Constant(Int, c.Scale),
            b.Constant(Int, c.SignificantDigits), Optional(b, c.Least), Optional(b, c.Greatest));

    private static EmitExpr Optional(EmitBuilder b, string? text) => b.Constant(text is null ? new NullableType(Text) : Text, text);
}
