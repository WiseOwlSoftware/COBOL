// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE SLOTS OF ONE EMITTED TYPE OF A CLASS'S DERIVATION (D7; ISO §2023:9.3.6): which slot each method has in the type, the class's own search among several methods of one name,
/// and the members that present a method whose body stands under another name: the SUPER entries and targets (§2023:8.4.3.8.4 GR3/GR4) and the selectors. One instance per type.
/// </summary>
internal sealed class MethodSlotEmitter(DerivationFrame frame, ModuleType self, MethodCallNodes calls, MethodResolutionTable resolution)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);

    /// <summary>The slot of <paramref name="m"/>'s C# method in the type being rendered (D7's total modifier table): virtual by default (§2023:9.3.6 runtime-class dispatch); an
    /// override (<see cref="DerivationFrame.Overrides"/>) overrides the method a base call there reaches, sealed when it is FINAL and its class is not already sealed; a FINAL root method, or any
    /// fresh slot of a FINAL class, is direct, because a virtual member of a sealed class is CS0549. A FINAL method whose name can stand for several signatures stays
    /// overridable: a subclass's method of another signature overrides nothing (§2023:11.7.3 SR3) and shares the CLR member, which the subclass overrides to select between them.
    /// COBOL never expresses hiding (§2023:11.7.3 SR4a), so the table is total.</summary>
    public (MethodSlot Slot, MethodRef? Overridden) SlotOf(OoMethodSymbol m)
    {
        if (frame.Overrides(m))
        {
            var reached = frame.Stack.BaseCallReach(frame.Position, m.Slot)
                ?? throw new InvalidOperationException($"MethodSlotEmitter: '{m.Owner.Name}'.'{m.Name}' is an override that no base call of '{frame.Stack.Name}' reaches (OoClassTable binds OVERRIDE to a method below)");
            return (m.IsFinal && !m.Owner.IsFinal && !m.TakesInvocation ? MethodSlot.SealedOverride : MethodSlot.Override, OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(frame.Stack, reached), reached.ClrName, reached));
        }
        return (m.Owner.IsFinal || m.IsFinal && !m.TakesInvocation ? MethodSlot.Direct : MethodSlot.Virtual, null);
    }

    /// <summary>The first statement of a member that presents the one method <paramref name="m"/>, or none: the invocation is asked whether it matches it. One written in
    /// COBOL-2002 states nothing and binds the method by its name (§2002:9.3.5), whichever edition this class is compiled for.</summary>
    public ImmutableArray<EmitStmt> Matched(EmitBuilder b, OoMethodSymbol m, Func<EmitExpr> invocation) =>
        m.TakesInvocation ? [b.Commented(b.Do(Selected(b, [m], invocation())), "§2023:9.3.6 — the method the class of the object binds")] : [];

    /// <summary>⛔ THE OBJECT'S SEARCH (§2023:9.3.6): which of <paramref name="methods"/>, the class's methods of one name in the order it inspects them, the invocation
    /// <paramref name="invocation"/> binds, by its position. No method raises EC-OO-METHOD.</summary>
    private Call Selected(EmitBuilder b, IReadOnlyList<OoMethodSymbol> methods, EmitExpr invocation)
    {
        // An ACTIVE-CLASS returning item has one description in every method of the name, so it decides nothing.
        var returning = methods.All(m => m.ReturningVaries && m.Binding!.ReturningDescription is { ObjectKind: not ObjectReferenceKind.ActiveClass })
            ? resolution.Returning(b, methods.Select(m => m.Binding!.ReturningDescription!)) : b.Constant(new NullableType(new ArrayType(RuntimeRefs.Types.ActivationDescription)), null);
        return b.Call(RuntimeRefs.MethodInvocation.Select, null, invocation, b.Constant(Str, methods[0].DisplayName),
            b.Constant(Str, string.Concat(methods.Select(m => m.ParameterKinds))), b.Constant(Int, methods.Count), returning);
    }

    /// <summary>⛔ THE SUPER ENTRIES of the type being rendered: the virtual entry of each unqualified SUPER search of the class whose definitions it renders
    /// (<see cref="OoClassSymbol.SuperEntries"/>), whose body selects among the methods the class's superclass has of the name, and, in a class's own type, an override of each entry
    /// of its lineage where the class, as the runtime class, answers §2023:8.4.3.8.4 GR3 otherwise (<see cref="OoClassSymbol.SuperEntryOverrides"/>). Each takes the signature of
    /// the first method the superclass has of the name and passes its parameters through, as a covariant adapter does.</summary>
    public ImmutableArray<EmitMember> SuperEntries(EmitBuilder b)
    {
        var entries = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var (key, factory) in frame.Rendered.SuperEntries.Where(e => e.Factory == frame.Factory))
            foreach (var declared in frame.Rendered.SuperEntryDefaults(key, factory).GroupBy(m => m.Slot).Select(member => member.ToList()))
                entries.Add(SuperEntry(b, frame.Rendered, declared[0], declared, overridden: null));
        if (frame.Position == 0)
            foreach (var o in frame.Stack.SuperEntryOverrides.Where(o => o.Factory == frame.Factory))
                entries.Add(SuperEntry(b, o.Containing, o.Declared, o.Answers,
                    OoSignatureNodes.MethodRefOf(CarrierTypes.OfClass(DerivationFrame.TypeName(frame.Stack.DefinitionSite(o.Containing).Stack, frame.Stack.DefinitionSite(o.Containing).Position, o.Factory)),
                        NamingConvention.SuperEntryName(o.Containing, o.Declared.ClrName), o.Declared)));
        return entries.ToImmutable();
    }

    /// <summary>One SUPER entry of <paramref name="containing"/> (see <see cref="SuperEntries"/>): protected, a new virtual slot or the override of <paramref name="overridden"/>,
    /// declared with the signature of <paramref name="declared"/>, its body the object's search of <paramref name="methods"/> and the SUPER call that reaches the one it binds.</summary>
    private MethodDecl SuperEntry(EmitBuilder b, OoClassSymbol containing, OoMethodSymbol declared, IReadOnlyList<OoMethodSymbol> methods, MethodRef? overridden)
    {
        var parameters = OoSignatureNodes.Parameters(b, declared, null);
        var (returns, nullability) = OoSignatureNodes.Return(declared);
        return b.Stamp(new MethodDecl(NamingConvention.SuperEntryName(containing, declared.ClrName), parameters, returns, nullability, false, Visibility.Protected,
                SelectingBody(b, methods, parameters, returns), []))
            with { Slot = overridden is null ? MethodSlot.Virtual : MethodSlot.Override, Overridden = overridden };
    }

    /// <summary>The body of a member that presents <paramref name="methods"/>, the methods of one name an invocation can bind on the object in the order §2023:9.3.6 inspects them: the
    /// object's search, then the call of the method it binds, reached without dispatch (<see cref="MethodCallNodes.SuperCall"/>; the class's own method, by its SUPER target), its result cast to
    /// the member's type where the two differ.</summary>
    private Block SelectingBody(EmitBuilder b, IReadOnlyList<OoMethodSymbol> methods, ImmutableArray<ParameterDecl> parameters, EmitType returns)
    {
        ImmutableArray<EmitStmt> Bound(OoMethodSymbol m)
        {
            var type = DerivationFrame.DeclaringTypeOf(frame.Stack, m);
            var args = ForwardingNodes.PassBound(b, m, parameters);
            var call = frame.Position == 0 && ReferenceEquals(m.Owner, frame.Stack)
                ? b.Call(OoSignatureNodes.MethodRefOf(self, NamingConvention.SuperTargetName(m.Owner, m.ClrName), m), b.Load(b.ThisAt(self)), args)
                : calls.SuperCall(b, self, m, OoSignatureNodes.MethodRefOf(type, m.ClrName, m), entry: false, args);
            // through the root type, because the member's type can be of a class the method's result is not of: no invocation binds that method here (MethodSearchByName.IsApart)
            bool cast = m.Standard is StandardMethod.None && !EmitTypeText.Same(OoSignatureNodes.ReturnTypeOf(m), returns);
            return EmitTypeText.Is(returns, Primitive.Void) ? [b.Do(call), b.Return(null)]
                : [b.Return(ForwardingNodes.Returned(b, cast ? b.Convert(call, ObjectNodes.ObjectType, ConversionKind.Reference) : call, returns, cast))];
        }
        if (methods.Count == 1) return b.Block([.. Matched(b, methods[0], () => ForwardingNodes.InvocationOf(b, parameters)), .. Bound(methods[0])]);
        var bound = b.NewLocal("__bound", Int);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.Commented(b.LocalDecl(bound, Selected(b, methods, ForwardingNodes.InvocationOf(b, parameters))), "§2023:9.3.6 — the method the class of the object binds"));
        for (int i = 1; i < methods.Count; i++)
            body.Add(b.If(b.Binary(BinaryOp.Equal, b.Load(b.LocalAt(bound)), b.Constant(Int, i)), b.Block(Bound(methods[i]))));
        body.AddRange(Bound(methods[0]));
        return b.Block(body.ToImmutable());
    }

    /// <summary>⛔ THE CLR MEMBER OF A NAME FOR WHICH THE CLASS HAS SEVERAL METHODS (<see cref="OoClassSymbol.UniversalSearches"/>), in the class's own type: every typed invocation of the
    /// name on an object of the class arrives here, whatever class or interface its receiver is described with and whenever that was compiled, and
    /// the member makes §2023:9.3.6's search. It is the first method's slot when the class declares that method, whose body stands under its SUPER target, else an override of the
    /// member the class's derivation reaches.</summary>
    public MethodDecl MethodSelector(EmitBuilder b, IReadOnlyList<OoMethodSymbol> methods, MethodRecord? record)
    {
        var first = methods[0];
        if (!first.TakesInvocation)
            throw new InvalidOperationException($"MethodSlotEmitter: '{frame.Stack.Name}' has {methods.Count} methods '{first.Name}' of different signatures, and the method ABI holds that the name can "
                + "have one only (ItemDescriptions.KindOf)");
        var parameters = OoSignatureNodes.Parameters(b, first, record);
        var (returns, nullability) = OoSignatureNodes.Return(first);
        var (slot, overridden) = ReferenceEquals(first.Owner, frame.Stack) ? SlotOf(first) : (MethodSlot.Override, OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(frame.Stack, first), first.ClrName, first));
        return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(first.ClrName, parameters, returns, nullability, false, Visibility.Public, SelectingBody(b, methods, parameters, returns), []))
            with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {first.Name}: {methods.Count} methods of the name (ISO §2023:9.3.6)", CommentPlacement.OwnLine))] }, record);
    }

    /// <summary>The method slot of a method its type renders as a SUPER TARGET (<see cref="MethodEmitter.EmitMethod"/>): the slot's modifiers and repository record, its body a call of the
    /// target with the slot's own parameters, so the method has one body however it is reached (kb/Work PB5580).</summary>
    public MethodDecl SuperTargetSlot(EmitBuilder b, OoMethodSymbol m, string target, MethodRecord? record)
    {
        var parameters = OoSignatureNodes.Parameters(b, m, record);
        var (returns, nullability) = OoSignatureNodes.Return(m);
        var (slot, overridden) = SlotOf(m);
        var call = b.Call(OoSignatureNodes.MethodRefOf(self, target, m), b.Load(b.ThisAt(self)), ForwardingNodes.PassBound(b, m, parameters));
        var body = b.Block([.. Matched(b, m, () => ForwardingNodes.InvocationOf(b, parameters)), .. ForwardingNodes.ForwardingBody(b, call, returns, cast: false).Statements]);
        return OoSignatureNodes.WithRecord(b, b.Stamp(new MethodDecl(m.ClrName, parameters, returns, nullability, false, Visibility.Public, body, []))
            with { Slot = slot, Overridden = overridden, Comments = [b.Stamp(new Comment($"METHOD-ID {m.Name}: its SUPER target's body (kb/Work PB5580)", CommentPlacement.OwnLine))] }, record);
    }
}
