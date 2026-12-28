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
/// The typed INVOKE as nodes (ISO §2023:14.9.23; the ObjectOrientedStatements family): New, the invocation of a method of the class or interface the receiver is described with, the
/// invocation that locates no method, and the question to an object whose class resolves the name by a search of its own. Its arguments and its RETURNING delivery are
/// <see cref="InvokeArgumentEmitter"/>'s, the method it names <see cref="MethodCallNodes"/>'.
/// </summary>
internal sealed class InvokeEmitter(EmitContext ctx, NumericRenderer num, MoveEmitter move, OperandEvaluationEmitter operands, ArgumentFacts facts, ResultLengthNodes lengths, ActivationReturnEmitter returns, InvokeArgumentEmitter arguments, MethodCallNodes calls,
    UniversalObjectEmitter universal, OtherModules modules, MethodResolutionTable resolution)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    /// <summary>The statements of one bound INVOKE (the binder already resolved the call form and validated §2023:14.8.2 strict conformance; this states the
    /// type-preserving marshaling).</summary>
    public ImmutableArray<EmitStmt> EmitInvoke(BoundInvoke inv) => inv.Form switch
    {
        // An object whose class makes the search (ByName) answers for itself; any other invocation that locates no method raises here, New among them.
        _ when inv is { ByName: null, NoMatch: { } why } => EmitNotLocated(inv, why),
        InvokeForm.New or InvokeForm.NewSelf or InvokeForm.NewSuper or InvokeForm.NewSuperOf => EmitNew(inv),
        InvokeForm.Instance or InvokeForm.Self or InvokeForm.Super or InvokeForm.Factory when inv.ByName is { } named => EmitByClassOfObject(inv, named),
        InvokeForm.Instance or InvokeForm.Self or InvokeForm.Super or InvokeForm.SuperOf or InvokeForm.Factory => EmitInstanceInvoke(inv),
        _ => throw new InvalidOperationException($"InvokeEmitter: the binder produced an INVOKE of no call form ('{inv.Form}')"),
    };

    /// <summary>Every invocation of the standard class BASE's New (ISO §2023:16.2.1), through a class-name (§2023:14.9.23.3
    /// SR3), a FACTORY OF reference (§2023:14.9.23.3 SR4 a/c) or SELF/SUPER in a factory method (§2023:14.9.23.3 SR4 f/h),
    /// reaches the one body <c>__FACTORY_BASE.__New</c> on the factory object the form names, so
    /// §2023:16.2.1.2 GR1 (creation of the factory's runtime class through its covariant <c>__Create</c>) and GR2 (NULL +
    /// EC-OO-RESOURCE when the object cannot be created) hold identically for all of them. The receiving item is
    /// set to NULL before the call because GR2 says "the returned object reference is set to NULL" and
    /// EC-OO-RESOURCE, when checking for it is enabled, is raised from inside New, before any value could be
    /// delivered. The result is narrowed to the receiving item's type: the binder's §2023:14.8.3.3 check proved it
    /// conforms, and New's declared result is <c>BASE</c>.</summary>
    private ImmutableArray<EmitStmt> EmitNew(BoundInvoke inv)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var ret = inv.Returning!;
        var self = tree.Self;
        var newMethod = RuntimeRefs.__FACTORY_BASE.__New;
        EmitExpr call;
        if (inv.Form is InvokeForm.NewSelf)
            call = b.Call(newMethod, b.Load(b.ThisAt(self)));   // SELF in a factory method: the runtime factory, virtually (§2023:14.9.23.3 SR4f), an override runs
        else if (inv.Form is InvokeForm.NewSuper)
            // SUPER: New as GR3 selects it on the runtime class, through the SUPER entry (§2023:8.4.3.8.4 GR3; SR4 h), reached
            // non-virtually there, never the caller's override
            call = calls.SuperCall(b, self, inv.Method, newMethod, entry: true);
        else if (inv.Form is InvokeForm.NewSuperOf)
            call = calls.SuperCall(b, self, inv.Method, newMethod, entry: false);   // object-class-name-1 OF SUPER: GR4's New, non-virtually
        else if (inv.Receiver is { } recv)
        {
            // A FACTORY OF reference: GR5's null-receiver test comes first, and "execution of the INVOKE statement
            // is terminated" there, so the receiving item is untouched when it raises.
            var read = tree.Places.Read(recv);
            var factory = b.NewLocal(ctx.Names.Next(NameStems.NewFactory), read.Type);
            body.Add(b.Commented(b.LocalDecl(factory, ObjectNodes.RequireNonNull(b, read, read.Type)), "§2023:14.9.23.4 GR5"));
            // a reference typed by an interface (a carried class's factory interface) calls the member of the factory interface that has BASE's New among its methods
            // (EmitClassInterfaces); any other is a factory class, which derives from the runtime's factory base
            var calledOn = recv.Item.Pic?.ObjectRef is { IsClrInterface: true } ? newMethod with { DeclaringType = MethodCallNodes.ClassInterfaceOf(inv, inv.Method!) } : newMethod;
            call = modules.Linked(b, b.Call(calledOn, MethodCallNodes.ReceiverOf(b, inv, b.Load(b.LocalAt(factory)), calledOn)), "New");
        }
        else
            call = b.Call(newMethod, modules.Linked(b, b.Call(ObjectNodes.FactoryInstanceGetter(ObjectNodes.FactoryClassOf(inv.ClassClrName)), null), "New"));
        body.Add(b.Commented(tree.Places.Write(ret, b.Constant(new NullableType(ObjectNodes.ObjectTypeOf(ret)), null)), "§2023:16.2.1.2 GR2 — NULL unless New creates the object"));
        body.Add(b.Commented(tree.Places.Write(ret, ObjectNodes.AsObjectOf(b, call, ret)), "INVOKE … \"New\" (ISO §2023:16.2.1.2)"));
        body.AddRange(operands.ElementReturned());
        body.AddRange(returns.EmitActivationReturned(inv, out _));   // a NEW OVERRIDE is a user method: it returns like any other
        return body.ToImmutable();
    }

    /// <summary>No method is located (<see cref="BoundInvoke.NoMatch"/>): the source conforms (§2023:14.9.23.3 SR4, SR5c) and the search finds no
    /// method, because an argument does not match its formal (§2023:9.3.6 rule 3) or the class named before OF SUPER has no method of the name (§2023:8.4.3.8.4 GR4). The
    /// operands were identified ahead of this node (§2023:14.9.23.4 GR7a); a null identifier-1 is still GR5's EC-OO-NULL, which terminates the statement first; then GR7b's
    /// EC-OO-METHOD in place of the activation, nothing is passed, nothing returned.</summary>
    private ImmutableArray<EmitStmt> EmitNotLocated(BoundInvoke inv, string why)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var m = inv.Method ?? throw new InvalidOperationException($"InvokeEmitter: the INVOKE of '{inv.MethodClrName}' carries no method symbol");
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.AddRange(ReceivingElements(tree, inv));
        if (inv.Form is InvokeForm.Instance && inv.Receiver is { } nullable)
            body.Add(b.Commented(b.Do(ObjectNodes.RequireNonNull(b, tree.Places.Read(nullable), ObjectNodes.ObjectTypeOf(nullable))), "§2023:14.9.23.4 GR5"));
        body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationMatch.NoMatchingMethod, null, b.Constant(Str, m.DisplayName), b.Constant(Str, why))),
            "§2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b — no method is located: EC-OO-METHOD"));
        return body.ToImmutable();
    }

    /// <summary>Whether <paramref name="argument"/> is a sending address whose function, and so whose match with the parameter, only the run time knows (§2023:9.3.6 match rules 4 c) and 5).</summary>
    private static bool LocatesFunction(BoundInvokeArg argument) => argument is { IsSetFunctionPointer: true, Address.LocatesFunctionAtRunTime: true };

    /// <summary>The elements that the statement's receiving operands reference (§2023:14.9.23.3 SR20, SR22).</summary>
    private static ImmutableArray<EmitStmt> ReceivingElements(TreeEmission tree, BoundInvoke inv) =>
        [.. tree.Places.ReferenceElements([.. (inv.Args ?? []).Where(a => a.WriteBack).Select(a => a.Source), inv.Returning], AccessDir.Receiving)];

    /// <summary>The instance-call marshaling (§2023:14.9.23.4 GR6/GR7a/GR8): every formal crosses as its argument's carrier, its area and its omitted flag
    /// (<see cref="OoSignatureNodes.Parameters"/>). A BY REFERENCE identifier argument's carrier is a view over the argument itself (ISO §2023:14.2.3 GR8, "the activated runtime
    /// element operates as if the formal parameter occupies the same storage area as the argument"): each access reads the argument in the formal's crossing form
    /// (<see cref="InvokeArgumentEmitter.ArgumentValue"/>) and each store reaches it back (<see cref="InvokeArgumentEmitter.InvokeArgumentStore"/>), so there is no copy-out, and its area is the cell it lives in (an area formal
    /// is laid over it). Subscripts evaluate once at the beginning (GR7a, the binder's <c>BoundIdentify</c> froze them). Every other argument is a detached cell: BY CONTENT
    /// crossings convert into the formal's description per §2023:14.8.2.3.3 (COMPUTE/MOVE/SET), composing the formal's value or image through the owner class's internal profiles.
    /// The RETURNING delivery follows the call: identifier-4's store is the final effect (GR8).</summary>
    private ImmutableArray<EmitStmt> EmitInstanceInvoke(BoundInvoke inv)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var m = inv.Method ?? throw new InvalidOperationException($"InvokeEmitter: the typed INVOKE of '{inv.MethodClrName}' carries no method symbol");
        body.AddRange(ReceivingElements(tree, inv));
        int id = ctx.Names.Ordinal(NameSequence.Invoke);
        var argList = ImmutableArray.CreateBuilder<EmitExpr>();
        var args = inv.Args ?? [];
        // What the invocation tells the class of the object (§2023:9.3.6). An argument whose value depends on the kind of the parameter the object's method has waits in the
        // carrier for the answer, which the invocation then records: that one is this call's own.
        var presented = inv.Presented ?? m;
        EmitExpr Invocation() => inv.Invocation is { } stated
            ? args.Index().Aggregate(resolution.Invocation(b, stated), (told, a) => a.Item is { MatchingLength: { } matching, Source: RefModPlace slice }
                ? b.Call(RuntimeRefs.MethodInvocation.ForSlice, told, b.Constant(Int, a.Index), tree.Places.SlicePositions(slice), b.Constant(Int, matching)) : told)
            : OoSignatureNodes.NoInvocation(b);
        // A match that a run-time value decides is asked of an object there is: a null identifier-1 is GR5's EC-OO-NULL, which terminates the statement first.
        if (inv.Form is InvokeForm.Instance && inv.Receiver is { } nullable && args.Any(a => a is { MatchingLength: not null, Source: RefModPlace } || LocatesFunction(a)))
            body.Add(b.Commented(b.Do(ObjectNodes.RequireNonNull(b, tree.Places.Read(nullable), ObjectNodes.ObjectTypeOf(nullable))), "§2023:14.9.23.4 GR5"));
        if (inv.Invocation is null)
            foreach (var a in args)
                if (a is { MatchingLength: { } matching, Source: RefModPlace slice })
                    body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationMatch.RequireSlice, null, b.Constant(Str, m.DisplayName), tree.Places.SlicePositions(slice),
                        b.Constant(Int, matching))), "§2023:9.3.6 GRL3.3e — the evaluated length decides the match"));
        Local? answered = null;
        if (inv.Invocation is not null && args.Any(a => a.ConvertedForOtherKind is not null))
        {
            answered = b.NewLocal(NameStems.InvokeInvocation.At(id), RuntimeRefs.Types.MethodInvocation);
            body.Add(b.LocalDecl(answered, b.Call(RuntimeRefs.MethodInvocation.ForOneCall, Invocation())));
        }
        // The detached cells are one unit of evaluation: the statement states no order of its own for its arguments, so the operands of every one are evaluated before the
        // operators of any (OperandUnit).
        using var unit = num.OpenUnit();
        var cells = new List<(Local Cell, EmitExpr Value)>();
        var located = new List<(Local Address, DataItem Formal)>();
        for (int i = 0; i < args.Count; i++)
        {
            var a = args[i];
            var crossing = OoSignatureNodes.FormalCrossingType(a.Formal);
            var pointer = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [crossing]);
            // The omitted argument: spelled, or trailing-omitted: its carrier is a placeholder cell of the formal's crossing type, never read by the callee, paired with TRUE
            // (§2023:14.9.23.4 GR9).
            if (a.Omitted)
            {
                argList.Add(b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Default(crossing)));
                argList.Add(OoSignatureNodes.NoArea(b));
                argList.Add(b.Constant(Bool, true));
                continue;
            }
            // A forwarded formal (§2023:8.8.4.8.4 GR1c): an argument that is itself a whole formal parameter of this source element carries its presence on, and (because
            // §2023:14.9.23.4 GR10 / §2023:14.9.4.4 GR12 exempt a reference "as an argument") it is reached only when it is present (its view is built and a detached
            // cell's value is taken under the presence test). The recognition is the one ElementEmissionScope.WholeFormalProbe the CALL arm uses.
            var forwarded = a.Source is { } fsrc ? ctx.Element.WholeFormalProbe(fsrc) : null;
            EmitExpr Presence() => forwarded is { } probe ? facts.Omitted(probe) : b.Constant(Bool, false);
            var profile = arguments.OwnerProfile(b, inv, a.Formal);
            EmitExpr value;
            if (a.ContentExpr is not null || a.ContentBool is not null) value = num.Operator(arguments.ArgumentValue(b, tree, a, crossing, profile));
            else using (num.OutsideUnit()) value = arguments.ArgumentValue(b, tree, a, crossing, profile);
            if (a.WriteBack && a.Source is { } src)
            {
                var view = arguments.ArgumentView(b, tree, a, src, crossing, value);
                argList.Add(forwarded is null ? view
                    : b.Conditional(Presence(), b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Default(crossing)), view));
                argList.Add(facts.ArgumentAreaNode(src) ?? OoSignatureNodes.NoArea(b));
                argList.Add(Presence());
                continue;
            }
            var tmp = b.NewLocal(NameStems.InvokeArgument.At(id, i), crossing);
            if (LocatesFunction(a)) located.Add((tmp, a.Formal));
            cells.Add((tmp, forwarded is null ? value : b.Conditional(Presence(), b.Default(crossing), value)));
            using var convertedAgain = num.OutsideUnit();
            argList.Add(answered is not null && a.ConvertedForOtherKind is { } other
                ? b.Call(RuntimeRefs.MethodInvocation.Content, b.Load(b.LocalAt(answered)), b.Constant(Int, i), b.Load(b.LocalAt(tmp)),
                    b.Constant(new PrimitiveType(Primitive.Char), other.IsGroup ? MethodInvocation.GroupKind : MethodInvocation.ElementaryKind),
                    arguments.ArgumentValue(b, tree, a with { Formal = other }, crossing, null))
                : b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Load(b.LocalAt(tmp))));
            argList.Add(OoSignatureNodes.NoArea(b));
            argList.Add(Presence());
        }

        EmitExpr[] values = [.. cells.Select(c => c.Value)];
        body.AddRange(unit.Steps(values));
        for (int i = 0; i < values.Length; i++) body.Add(b.LocalDecl(cells[i].Cell, values[i]));
        foreach (var (address, formal) in located)
            body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationMatch.RequireFunction, null, b.Constant(Str, m.DisplayName), b.Load(b.LocalAt(address)),
                b.Constant(Str, PointerRestrictions.SignatureRestriction(formal)))), "§2023:9.3.6: the signature of the located function decides the match"));

        // The trailing __retLen of an ANY LENGTH RETURNING item (OoSignatureNodes; §2023:13.18.2.4 GR1b): the length of the item the result is delivered to, and, when the
        // statement has no RETURNING phrase, GR1 is silent, so the declared PICTURE length (docs/conformance; the program ABI's CobolArgAdapt.ReturningSeed agrees).
        if (inv.ReturningSource is { IsAnyLength: true, Pic: { } anyRetPic })
            argList.Add(inv.Returning is { } anyRecv ? MethodBoundary.ReceiverLength(b, tree, anyRecv) : b.Constant(Int, Math.Max(1, anyRetPic.Length)));

        // How much of the result is in use, asked when the result does not tell it (§2023:14.6.5, §2023:13.18.38.4 GR8 a).
        var length = lengths.AskLength(inv.Returning);
        if (OoSignatureNodes.TakesResultLength(presented))
            argList.Add(length is null ? OoSignatureNodes.NoQuestion(b) : b.Load(b.LocalAt(length.Asked)));
        else if (length is not null)
            throw new InvalidOperationException($"InvokeEmitter: the result of '{m.Name}' leaves its count behind, and the method cannot be asked for it");
        if (length is not null) body.Add(length.Declaration);

        if (presented.TakesInvocation) argList.Add(answered is not null ? b.Load(b.LocalAt(answered)) : Invocation());

        var call = modules.Linked(b, InvokeCall(b, tree, inv, presented, argList.ToImmutable()), m.DisplayName);
        if (inv.ReturningSource is { } rs && inv.Returning is { } recv)
        {
            // GR8, capture the result at return and store into identifier-4 last (the final effect of the INVOKE; every BY REFERENCE argument already holds the method's
            // stores, its carrier was a view over it).
            var result = b.NewLocal(NameStems.InvokeResult.At(id), call.Type);
            body.Add(b.Commented(b.LocalDecl(result, call), "INVOKE (§2023:14.9.23.4; null receiver → EC-OO-NULL, GR5)"));
            if (length is not null) body.Add(length.Received);
            body.AddRange(operands.ElementReturned());
            if (inv.ReturningVia is { } via)
            {
                // A returning item that matches identifier-4 by §2023:9.3.6 rule 7 without conforming to it: received unchanged into a temporary of its
                // own description, then MOVEd.
                // An ANY LENGTH result has the length of identifier-4 already (§2023:13.18.2.4 GR1b, __retLen above), which the temporary takes with it.
                var received = b.Load(b.LocalAt(result));
                body.Add(rs.IsAnyLength ? tree.Places.Write(via, received) : arguments.ReturningDelivery(b, tree, rs, via, received));
                body.AddRange(move.Emit(new BoundMove(new BoundFieldOperand(via), [recv])));
            }
            else
                body.Add(arguments.ReturningDelivery(b, tree, rs, recv, b.Load(b.LocalAt(result))));
        }
        else
        {
            body.Add(b.Commented(b.Do(call), "INVOKE (§2023:14.9.23; null receiver → EC-OO-NULL, §2023:14.9.23.4 GR5)"));
            body.AddRange(operands.ElementReturned());
        }
        body.AddRange(returns.EmitActivationReturned(inv, out _));   // after GR8: identifier-4 already holds the result
        return body.ToImmutable();
    }

    /// <summary>The call of the method an INVOKE names, on the object its form names: SELF's object (§2023:8.4.3.8.4 GR1), a SUPER call (GR3/GR4, <see cref="MethodCallNodes.SuperCall"/>), the
    /// factory singleton of a class-name (never null, no GR5 guard; virtual dispatch through the factory hierarchy realizes §2023:9.3.6 factory resolution), or
    /// identifier-1's reference through the null-receiver guard (GR5). The method is named in the type that declares it: the standard class BASE's in the runtime (§2023:16.2),
    /// an interface's prototype in the interface, any other in the type that renders its owner's definitions.</summary>
    private Call InvokeCall(EmitBuilder b, TreeEmission tree, BoundInvoke inv, OoMethodSymbol m, ImmutableArray<EmitExpr> args)
    {
        switch (inv.Form)
        {
            case InvokeForm.Super:
            case InvokeForm.SuperOf:
                return calls.SuperCall(b, tree.Self, m, calls.InvokedMethod(inv, m, null), entry: inv.Form is InvokeForm.Super, args);
            case InvokeForm.Self:
                return calls.SelfCall(b, tree.Self, inv, m, args);
            case InvokeForm.Factory:
            {
                var factory = b.Call(ObjectNodes.FactoryInstanceGetter(ObjectNodes.FactoryClassOf(inv.ClassClrName)), null);
                return b.Call(calls.InvokedMethod(inv, m, null), factory, args);
            }
            default:
            {
                var recv = inv.Receiver ?? throw new InvalidOperationException($"InvokeEmitter: the instance INVOKE of '{m.Name}' names no receiver");
                var target = ObjectNodes.RequireNonNull(b, tree.Places.Read(recv), ObjectNodes.ObjectTypeOf(recv));
                var method = calls.InvokedMethod(inv, m, recv);
                return b.Call(method, MethodCallNodes.ReceiverOf(b, inv, target, method), args);
            }
        }
    }

    /// <summary><paramref name="inv"/> as a question to the object: by the name when its class resolves it apart, else the call of the described class's member.</summary>
    private ImmutableArray<EmitStmt> EmitByClassOfObject(BoundInvoke inv, InvocationByName named)
    {
        var b = ObjectNodes.Open(ctx, out var tree, out var family);
        using var scope = family;
        var m = inv.Method!;
        string key = inv.Form is InvokeForm.Super && ctx.Element.Derivation is { } f ? NamingConvention.SuperSearchKey(f.Rendered, m.DispatchKey) : m.DispatchKey;
        EmitExpr Receiver() => inv.Receiver is { } reference ? tree.Places.Read(reference)
            : inv.Form is InvokeForm.Factory ? b.Call(ObjectNodes.FactoryInstanceGetter(ObjectNodes.FactoryClassOf(inv.ClassClrName)), null) : b.Load(b.ThisAt(tree.Self));
        return [b.Commented(b.If(b.Call(RuntimeRefs.CobolObject.ResolvesApart, null, b.Convert(Receiver(), ObjectNodes.NullableObject, ConversionKind.Reference), b.Constant(Str, key)),
                b.Block(universal.EmitInvokeByName(b, tree, inv, named, key, b.Convert(Receiver(), RuntimeRefs.Types.CobolObject, ConversionKind.Reference, isImplicit: false))),
                b.Block(EmitInvoke(inv with { ByName = null }))),
            "§2023:9.3.6 — the class of the object resolves the method")];
    }
}
