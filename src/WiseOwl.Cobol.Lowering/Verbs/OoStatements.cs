// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using static WiseOwl.Cobol.Lowering.Emit.EmitText;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE OBJECT-ORIENTED STATEMENTS AS NODES (kb/Work PB7251 wave D6; the ObjectOrientedStatements family): the typed and the universal INVOKE (§2023:14.9.23), INVOKE NULL,
/// SET of an object reference (§2023:14.9.39 Format 5), an object view (§2023:8.4.3.5) and SELF as an operand (§2023:8.4.3.8). An INVOKE's arguments and its RETURNING delivery
/// are built from the activation boundary's one set of readers and writers (<see cref="CallEmitter.BoundaryImage"/>, <see cref="CallEmitter.ContentImage"/>,
/// <see cref="CallEmitter.BoundaryCopy"/>, <see cref="CallEmitter.BoundaryStore"/>, <see cref="CallEmitter.FigurativeArgument"/>, <see cref="CallEmitter.ArgumentAreaNode"/>) and the
/// place tree's variable-length and leaf-vector carriers, so a CALL and an INVOKE cross the same storage the same way.
/// </summary>
internal sealed partial class OoEmitter
{
    private static readonly EmitType ObjectType = new PrimitiveType(Primitive.Object);
    private static readonly EmitType NullableObject = new NullableType(new PrimitiveType(Primitive.Object));
    private static readonly IReadOnlyDictionary<string, TypeDecl> NoDeclaredTypes = new Dictionary<string, TypeDecl>();

    /// <summary>The statements of one bound INVOKE (deep-dive D5/D6 — the binder already resolved the call form and validated §2023:14.8.2 strict conformance; this states the
    /// type-preserving marshaling).</summary>
    public ImmutableArray<EmitStmt> EmitInvoke(BoundInvoke inv) => inv.Form switch
    {
        InvokeForm.New or InvokeForm.NewSelf or InvokeForm.NewSuper or InvokeForm.NewSuperOf => EmitNew(inv),
        InvokeForm.Instance or InvokeForm.Self or InvokeForm.Super when inv.OfSubclasses.Count > 0 => EmitByClassOfObject(inv),
        InvokeForm.Instance or InvokeForm.Self or InvokeForm.Super or InvokeForm.SuperOf or InvokeForm.Factory => EmitInstanceInvoke(inv),
        _ => throw new InvalidOperationException($"OoEmitter: the binder produced an INVOKE of no call form ('{inv.Form}')"),
    };

    /// <summary>Every invocation of the standard class BASE's New (ISO §2023:16.2.1) — through a class-name (§2023:14.9.23.3
    /// SR3), a FACTORY OF reference (§2023:14.9.23.3 SR4 a/c) or SELF/SUPER in a factory method (§2023:14.9.23.3 SR4 f/h) —
    /// reaches the ONE body <c>__FACTORY_BASE.__New</c> on the factory object the form names, so
    /// §2023:16.2.1.2 GR1 (creation of the factory's RUNTIME class through its covariant <c>__Create</c>) and GR2 (NULL +
    /// EC-OO-RESOURCE when the object cannot be created) hold identically for all of them. The receiving item is
    /// set to NULL before the call because GR2 says "the returned object reference is set to NULL" and
    /// EC-OO-RESOURCE, when checking for it is enabled, is raised from inside New — before any value could be
    /// delivered. The result is narrowed to the receiving item's type: the binder's §2023:14.8.3.3 check proved it
    /// conforms, and New's declared result is <c>BASE</c>.</summary>
    private ImmutableArray<EmitStmt> EmitNew(BoundInvoke inv)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var ret = inv.Returning!;
        var self = tree.Self;
        var newMethod = RuntimeRefs.__FACTORY_BASE.__New;
        EmitExpr call;
        if (inv.Form is InvokeForm.NewSelf)
            call = b.Call(newMethod, b.Load(b.ThisAt(self)));   // SELF in a factory method: the RUNTIME factory, virtually (§2023:14.9.23.3 SR4f) — an override runs
        else if (inv.Form is InvokeForm.NewSuper)
            // SUPER: New as GR3 selects it on the runtime class, through the SUPER entry (§2023:8.4.3.8.4 GR3; SR4 h), reached
            // non-virtually there — never the caller's override
            call = SuperCall(b, self, inv.Method, newMethod, entry: true);
        else if (inv.Form is InvokeForm.NewSuperOf)
            call = SuperCall(b, self, inv.Method, newMethod, entry: false);   // object-class-name-1 OF SUPER: GR4's New, non-virtually
        else if (inv.Receiver is { } recv)
        {
            // A FACTORY OF reference: GR5's null-receiver test comes first, and "execution of the INVOKE statement
            // is terminated" there, so the receiving item is untouched when it raises.
            var read = tree.Places.Read(recv);
            var factory = b.NewLocal(Ctx.Names.Next(NameStems.NewFactory), read.Type);
            body.Add(b.Commented(b.LocalDecl(factory, RequireNonNull(b, read, read.Type)), "§2023:14.9.23.4 GR5"));
            // a reference typed by an interface (a carried class's factory interface, which declares BASE's New among its methods: EmitClassInterfaces) calls the
            // interface's member; any other is a factory class, which derives from the runtime's factory base
            var calledOn = recv.Item.Pic?.ObjectRef is { IsClrInterface: true } ? newMethod with { DeclaringType = ObjectTypeOf(recv) } : newMethod;
            call = Linked(b, b.Call(calledOn, b.Load(b.LocalAt(factory))), "New");
        }
        else
            call = b.Call(newMethod, Linked(b, b.Call(FactoryInstanceGetter(FactoryClassOf(inv.ClassClrName)), null), "New"));
        body.Add(b.Commented(tree.Places.Write(ret, b.Constant(new NullableType(ObjectTypeOf(ret)), null)), "§2023:16.2.1.2 GR2 — NULL unless New creates the object"));
        body.Add(b.Commented(tree.Places.Write(ret, AsObjectOf(b, call, ret)), "INVOKE … \"New\" (ISO §2023:16.2.1.2)"));
        body.AddRange(U.Call.ElementReturned());
        body.AddRange(U.Call.EmitActivationReturned(inv, out _));   // a NEW OVERRIDE is a user method: it returns like any other
        return body.ToImmutable();
    }

    /// <summary>Whether the class or factory type <paramref name="clrName"/> lives in another assembly: a class or interface IMPORTED
    /// from the external repository, or an EXPANSION placed in one (imported, or written to an assembly of its own; DESIGN-external-repository
    /// §2023:10.5), which this module names through a <c>using</c> alias of its local name. The owner's internal profile fields are that
    /// assembly's own, named by ITS binder's uids, so they are never spelled through the owner.</summary>
    private bool OwnerIsInAnotherAssembly(string? clrName) =>
        clrName is not null && (imported.Declares(clrName) || expansions.LivesElsewhere(clrName));

    /// <summary>⛔ THE ONE WAY A STATEMENT CALLS A METHOD THAT MAY BE ANOTHER MODULE'S: <paramref name="call"/> through its link (<see cref="MethodLinkTable"/>) when a type of
    /// another module declares it, so a method the deployed module does not have is EC-OO-METHOD where the statement executes it (§2023:14.9.23.4 GR7b); a call within the module
    /// is itself. <paramref name="method"/> is the method's name for the reason a user reads.</summary>
    private Call Linked(EmitBuilder b, Call call, string method) =>
        call.Target.Definition.DeclaringType is ModuleType { QualifiedName: var name } && (NamingConvention.IsImportedTypeName(name) || expansions.LivesElsewhere(name))
            ? links.Through(b, call, NamingConvention.ClassOfType(name), method)
            : call;

    /// <summary>An INVOKE that the class of its object can resolve in several C# members (<see cref="BoundInvoke.OfSubclasses"/>, §2023:9.3.6): the object is asked for each class in turn, and
    /// the call of the first it is of is made, else the described class's. A null reference is of none, so the described class's call raises GR5's EC-OO-NULL.</summary>
    private ImmutableArray<EmitStmt> EmitByClassOfObject(BoundInvoke inv)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        return [inv.OfSubclasses.Reverse().Aggregate(b.Block(EmitInstanceInvoke(inv)), (otherwise, call) => b.Block(b.Commented(
            b.If(b.IsType(ObjectOf(b, tree, call), CarrierTypes.OfClass(call.FoundClass!.Value.Class)), b.Block(EmitInstanceInvoke(call)), otherwise),
            "§2023:9.3.6 — the class of the object resolves the method")))];
    }

    /// <summary>The object <paramref name="inv"/> is made on, as the runtime root every class derives from, for a question its description does not answer.</summary>
    private static EmitExpr ObjectOf(EmitBuilder b, TreeEmission tree, BoundInvoke inv) =>
        b.Convert(inv.Receiver is { } reference ? tree.Places.Read(reference) : b.Load(b.ThisAt(tree.Self)), RuntimeRefs.Types.CobolObject, ConversionKind.Reference);

    // ── The typed INVOKE ─────────────────────────────────────────────────────────────────────────

    /// <summary>The instance-call marshaling (D6; §2023:14.9.23.4 GR6/GR7a/GR8): every formal crosses as its argument's CARRIER, its AREA and its omitted flag
    /// (<see cref="OoSignatureNodes.Parameters"/>). ⛔ A BY REFERENCE identifier argument's carrier is a VIEW over the argument itself (ISO §2023:14.2.3 GR8 — "the activated runtime
    /// element operates as if the formal parameter occupies the same storage area as the argument"): each access reads the argument in the formal's crossing form
    /// (<see cref="ArgumentValue"/>) and each store reaches it back (<see cref="InvokeArgumentStore"/>), so there is no copy-out, and its area is the cell it lives in (an area formal
    /// is laid over it). Subscripts evaluate once at the beginning (GR7a — the binder's <c>BoundIdentify</c> froze them). Every other argument is a detached cell: BY CONTENT
    /// crossings CONVERT into the formal's description per §2023:14.8.2.3.3 (COMPUTE/MOVE/SET), composing the formal's value or image through the OWNER class's internal profiles.
    /// The RETURNING delivery follows the call — identifier-4's store is the FINAL effect (GR8).</summary>
    private ImmutableArray<EmitStmt> EmitInstanceInvoke(BoundInvoke inv)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var m = inv.Method ?? throw new InvalidOperationException($"OoEmitter: the typed INVOKE of '{inv.MethodClrName}' carries no method symbol");
        body.AddRange(tree.Places.ReferenceElements([.. (inv.Args ?? []).Where(a => a.WriteBack).Select(a => a.Source), inv.Returning], AccessDir.Receiving));   // §2023:14.9.23.3 SR20, SR22
        // ⛔ NO METHOD MATCHES (kb/Work PB7491): the arguments conform (§2023:14.9.23.3 SR5c) and one does not match its formal (§2023:9.3.6 rule 3), so the method
        // is never located (§2023:14.9.23.4 GR7b, §2023:9.3.6 6)). The operands were identified ahead of this node (GR7a); a null identifier-1 is still GR5's
        // EC-OO-NULL, which terminates the statement first; then EC-OO-METHOD in place of the activation — nothing is passed, nothing returned.
        if (inv.NoMatch is { } noMatch)
        {
            if (inv.Form is InvokeForm.Instance && inv.Receiver is { } nullable)
                body.Add(b.Commented(b.Do(RequireNonNull(b, tree.Places.Read(nullable), ObjectTypeOf(nullable))), "§2023:14.9.23.4 GR5"));
            body.Add(b.Commented(b.Do(b.Call(RuntimeRefs.ActivationMatch.NoMatchingMethod, null, b.Constant(Str, m.DisplayName), b.Constant(Str, noMatch))),
                "§2023:9.3.6 GRL2.6; §2023:14.9.23.4 GR7b — no method matches: EC-OO-METHOD"));
            return body.ToImmutable();
        }
        int id = Ctx.Names.Ordinal(NameSequence.Invoke);
        var argList = ImmutableArray.CreateBuilder<EmitExpr>();
        var args = inv.Args ?? [];
        // What the invocation tells the class of the object (§2023:9.3.6). An argument whose value depends on the kind of the parameter the object's method has waits in the
        // carrier for the answer, which the invocation then records: that one is this call's own.
        var presented = inv.Presented ?? m;
        EmitExpr Invocation() => inv.Invocation is { } stated
            ? args.Index().Aggregate(resolution.Invocation(b, stated), (told, a) => a.Item is { MatchingLength: { } matching, Source: RefModPlace slice }
                ? b.Call(RuntimeRefs.MethodInvocation.ForSlice, told, b.Constant(Int, a.Index), tree.Places.SlicePositions(slice), b.Constant(Int, matching)) : told)
            : NoInvocation(b);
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
        using var unit = Num.OpenUnit();
        var cells = new List<(Local Cell, EmitExpr Value)>();
        for (int i = 0; i < args.Count; i++)
        {
            var a = args[i];
            var crossing = OoSignatureNodes.FormalCrossingType(a.Formal);
            var pointer = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [crossing]);
            // ⛔ THE OMITTED ARGUMENT — spelled, or trailing-omitted: its carrier is a placeholder cell of the formal's crossing type, never read by the callee, paired with TRUE
            // (§2023:14.9.23.4 GR9).
            if (a.Omitted)
            {
                argList.Add(b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Default(crossing)));
                argList.Add(NoArea(b));
                argList.Add(b.Constant(Bool, true));
                continue;
            }
            // ⛔ A FORWARDED FORMAL (§2023:8.8.4.8.4 GR1c): an argument that is itself a whole formal parameter of this source element carries its presence on, and — because
            // §2023:14.9.23.4 GR10 / §2023:14.9.4.4 GR12 exempt a reference "as an argument" — it is read only when it is present (a view reads lazily; a detached cell's value is
            // taken under the presence test). The recognition is the ONE ElementEmissionScope.WholeFormalProbe the CALL arm uses.
            var forwarded = a.Source is { } fsrc ? Ctx.Element.WholeFormalProbe(fsrc) : null;
            EmitExpr Presence() => forwarded is { } probe ? U.Call.Omitted(probe) : b.Constant(Bool, false);
            var profile = OwnerProfile(b, inv, a.Formal);
            EmitExpr value;
            if (a.ContentExpr is not null || a.ContentBool is not null) value = Num.Operator(ArgumentValue(b, tree, a, crossing, profile));
            else using (Num.OutsideUnit()) value = ArgumentValue(b, tree, a, crossing, profile);
            if (a.WriteBack && a.Source is { } src)
            {
                argList.Add(ArgumentView(b, tree, a, src, crossing, value));
                argList.Add(U.Call.ArgumentAreaNode(src) ?? NoArea(b));
                argList.Add(Presence());
                continue;
            }
            var tmp = b.NewLocal(NameStems.InvokeArgument.At(id, i), crossing);
            cells.Add((tmp, forwarded is null ? value : b.Conditional(Presence(), b.Default(crossing), value)));
            using var convertedAgain = Num.OutsideUnit();
            argList.Add(answered is not null && a.ConvertedForOtherKind is { } other
                ? b.Call(RuntimeRefs.MethodInvocation.Content, b.Load(b.LocalAt(answered)), b.Constant(Int, i), b.Load(b.LocalAt(tmp)),
                    b.Constant(new PrimitiveType(Primitive.Char), other.IsGroup ? MethodInvocation.GroupKind : MethodInvocation.ElementaryKind),
                    ArgumentValue(b, tree, a with { Formal = other }, crossing, null))
                : b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Load(b.LocalAt(tmp))));
            argList.Add(NoArea(b));
            argList.Add(Presence());
        }

        EmitExpr[] values = [.. cells.Select(c => c.Value)];
        body.AddRange(unit.Steps(values));
        for (int i = 0; i < values.Length; i++) body.Add(b.LocalDecl(cells[i].Cell, values[i]));

        // The trailing __retLen of an ANY LENGTH RETURNING item (OoSignatureNodes; §2023:13.18.2.4 GR1b): the length of the item the result is delivered to — and, when the
        // statement has no RETURNING phrase, GR1 is silent, so the declared PICTURE length (docs/CONFORMANCE.md; the program ABI's CobolArgAdapt.ReturningSeed agrees).
        if (inv.ReturningSource is { IsAnyLength: true, Pic: { } anyRetPic })
            argList.Add(inv.Returning is { } anyRecv ? ReceiverLength(b, tree, anyRecv) : b.Constant(Int, Math.Max(1, anyRetPic.Length)));

        // How much of the result is in use, asked when the result does not tell it (§2023:14.6.5, §2023:13.18.38.4 GR8 a).
        var length = U.Call.AskLength(inv.Returning);
        if (OoSignatureNodes.TakesResultLength(presented))
            argList.Add(length is null ? NoQuestion(b) : b.Load(b.LocalAt(length.Asked)));
        else if (length is not null)
            throw new InvalidOperationException($"OoEmitter: the result of '{m.Name}' leaves its count behind, and the method cannot be asked for it");
        if (length is not null) body.Add(length.Declaration);

        if (presented.TakesInvocation) argList.Add(answered is not null ? b.Load(b.LocalAt(answered)) : Invocation());

        var call = Linked(b, InvokeCall(b, tree, inv, presented, argList.ToImmutable()), m.DisplayName);
        if (inv.ReturningSource is { } rs && inv.Returning is { } recv)
        {
            // GR8 — capture the result AT RETURN and store into identifier-4 LAST (the final effect of the INVOKE; every BY REFERENCE argument already holds the method's
            // stores — its carrier was a view over it).
            var result = b.NewLocal(NameStems.InvokeResult.At(id), call.Type);
            body.Add(b.Commented(b.LocalDecl(result, call), "INVOKE (§2023:14.9.23.4; null receiver → EC-OO-NULL, GR5)"));
            if (length is not null) body.Add(length.Received);
            body.AddRange(U.Call.ElementReturned());
            if (inv.ReturningVia is { } via)
            {
                // A returning item that matches identifier-4 by §2023:9.3.6 rule 7 without conforming to it: received unchanged into a temporary of its
                // own description, then MOVEd (kb/Work PB7521).
                // An ANY LENGTH result has the length of identifier-4 already (§2023:13.18.2.4 GR1b, __retLen above), which the temporary takes with it.
                var received = b.Load(b.LocalAt(result));
                body.Add(rs.IsAnyLength ? tree.Places.Write(via, received) : ReturningDelivery(b, tree, rs, via, received));
                body.AddRange(U.Move.Emit(new BoundMove(new BoundFieldOperand(via), [recv])));
            }
            else
                body.Add(ReturningDelivery(b, tree, rs, recv, b.Load(b.LocalAt(result))));
        }
        else
        {
            body.Add(b.Commented(b.Do(call), "INVOKE (§2023:14.9.23; null receiver → EC-OO-NULL, §2023:14.9.23.4 GR5)"));
            body.AddRange(U.Call.ElementReturned());
        }
        body.AddRange(U.Call.EmitActivationReturned(inv, out _));   // after GR8: identifier-4 already holds the result
        return body.ToImmutable();
    }

    /// <summary>The call of the method an INVOKE names, on the object its form names: SELF's object (§2023:8.4.3.8.4 GR1), a SUPER call (GR3/GR4, <see cref="SuperCall"/>), the
    /// factory singleton of a class-name (never null — no GR5 guard, brief D11; virtual dispatch through the factory hierarchy realizes §2023:9.3.6 factory resolution), or
    /// identifier-1's reference through the null-receiver guard (GR5). The method is named in the type that declares it: the standard class BASE's in the runtime (§2023:16.2),
    /// an interface's prototype in the interface, any other in the type that renders its owner's definitions.</summary>
    private Call InvokeCall(EmitBuilder b, TreeEmission tree, BoundInvoke inv, OoMethodSymbol m, ImmutableArray<EmitExpr> args)
    {
        if (inv.FoundClass is { } found)
        {
            if (inv.Form is InvokeForm.Super) return SuperTargetCall(b, tree.Self, inv.ReceiverClass!, m, MethodRefOf(DeclaringTypeOf(inv.ReceiverClass!, m), m.ClrName, m), args);
            var type = CarrierTypes.OfClass(found.Class);
            return b.Call(found.IsClrInterface ? MethodRefOf(type, m.ClrName, m, typed: m.OverriddenRoot) : MethodRefOf(DeclaringTypeOf(inv.ReceiverClass!, m), m.ClrName, m),
                b.Convert(ObjectOf(b, tree, inv), type, ConversionKind.Reference), args);
        }
        switch (inv.Form)
        {
            case InvokeForm.Super:
            case InvokeForm.SuperOf:
                return SuperCall(b, tree.Self, m, InvokedMethod(inv, m, null), entry: inv.Form is InvokeForm.Super, args);
            case InvokeForm.Self:
                return b.Call(InvokedMethod(inv, m, null), b.Load(b.ThisAt(tree.Self)), args);
            case InvokeForm.Factory:
            {
                var factory = b.Call(FactoryInstanceGetter(FactoryClassOf(inv.ClassClrName)), null);
                return b.Call(InvokedMethod(inv, m, null), factory, args);
            }
            default:
            {
                var recv = inv.Receiver ?? throw new InvalidOperationException($"OoEmitter: the instance INVOKE of '{m.Name}' names no receiver");
                var target = RequireNonNull(b, tree.Places.Read(recv), ObjectTypeOf(recv));
                return b.Call(InvokedMethod(inv, m, recv), target, args);
            }
        }
    }

    /// <summary>⛔ THE C# METHOD AN INVOKE CALLS, as the type that declares it states it (C# member lookup from the receiver's type): the method of the interface that presents
    /// it for a reference described with an interface-name (<see cref="BoundInvoke.ReceiverInterface"/>); for a class that crosses as its C# interface, that interface's, which
    /// declares the class's every method typed by the root of its override chain (<c>EmitClassInterfaces</c>); the runtime's <c>BASE</c> or <c>__FACTORY_BASE</c> for a method of
    /// the standard class BASE (§2023:16.2); for SELF, the method a call on <c>this</c> finds in the definition being rendered (<see cref="OoClassSymbol.SelfCallReach"/>: a
    /// copy renders no method an earlier class of the emitted base's lineage defines); the type of the derivation that renders the method's owner, of the class it was resolved
    /// in (<see cref="BoundInvoke.ReceiverClass"/>) or, for SUPER, of the class being rendered; and otherwise the type of the method's owner (<see cref="BoundInvoke.OwnerClrName"/>:
    /// an accessor's class).</summary>
    private MethodRef InvokedMethod(BoundInvoke inv, OoMethodSymbol m, Place? receiver)
    {
        string name = m.ClrName;
        if (inv.ReceiverInterface is { } through) return MethodRefOf(CarrierTypes.OfInterface(through.Presenting(m).ClrName), name, m);
        if (receiver?.Item.Pic?.ObjectRef is { IsClrInterface: true }) return MethodRefOf(ObjectTypeOf(receiver), name, m, typed: m.OverriddenRoot);
        if (m.Standard is not StandardMethod.None) return MethodRefOf(m.IsFactory ? RuntimeRefs.Types.__FACTORY_BASE : RuntimeRefs.Types.BASE, name, m);
        if (inv.ReceiverClass is { } resolvedIn) return MethodRefOf(DeclaringTypeOf(resolvedIn, m), name, m);
        if (_frame is { } f && m.Owner is not null)
        {
            if (inv.Form is InvokeForm.Self && f.Stack.SelfCallReach(f.Position, m.Slot) is { } found)
                return MethodRefOf(DeclaringTypeOf(f.Stack, found), name, found);
            if (inv.Form is InvokeForm.Self or InvokeForm.Super or InvokeForm.SuperOf) return MethodRefOf(DeclaringTypeOf(f.Stack, m), name, m);
        }
        return MethodRefOf(ClassNamed(inv.OwnerClrName ?? throw new InvalidOperationException($"OoEmitter: the INVOKE of '{m.Name}' names no owning class")), name, m);
    }

    /// <summary>The result-length argument of a call that asks nothing.</summary>
    private static EmitExpr NoQuestion(EmitBuilder b) => b.Constant(new NullableType(RuntimeRefs.Types.ResultLength), null);

    /// <summary>The area argument of a formal that is laid over no caller storage: <c>null</c>.</summary>
    private static EmitExpr NoArea(EmitBuilder b) => b.Constant(RuntimeRefs.Types.CellPointer, null);

    /// <summary>The numeric profile of <paramref name="formal"/> in the method's OWNER class, or null for a formal that is not numeric: the owner's internal profile field when the
    /// owner is a class of this module; for a class of another assembly (whose profile fields are its own internals, named by ITS binder's uids) the same profile, stated.</summary>
    private EmitExpr? OwnerProfile(EmitBuilder b, BoundInvoke inv, DataItem formal)
    {
        if (formal.Pic is not { Category: PicCategory.Numeric } pic) return null;
        if (OwnerIsInAnotherAssembly(inv.OwnerClrName)) return b.AddressOf(b.ValueAt(NumProfileTree.Of(pic, Ctx.SignEncoding)), EmitRefKind.In);
        var owner = inv.OwnerClrName ?? throw new InvalidOperationException($"OoEmitter: the numeric formal '{formal.CobolName}' of an INVOKE names no owning class");
        return b.AddressOf(b.FieldAt(null, new FieldRef(ClassNamed(owner), formal.ProfileName, RuntimeRefs.Types.NumProfile, true)), EmitRefKind.In);
    }

    /// <summary>The carrier of a VARIABLE-length group argument: an OCCURS DEPENDING table in it at its current count BY CONTENT, at its maximum BY REFERENCE (§2023:14.8.2.2).</summary>
    private static EmitExpr VarGroupArgument(PlaceTree places, BoundInvokeArg a, Place group) => a.ByContent
        ? places.VarGroupContentImage(group, "INVOKE argument")
        : places.VarGroupBoundaryImage(group, "INVOKE argument", byReference: a.WriteBack);

    /// <summary>⛔ THE VALUE OF ONE ARGUMENT IN ITS FORMAL'S CROSSING FORM (<paramref name="crossing"/>, the type the C# signature takes), stated once: what a BY CONTENT cell
    /// holds and what a BY REFERENCE view reads. <paramref name="profile"/> is the formal's profile in its owner (<see cref="OwnerProfile"/>).</summary>
    private EmitExpr ArgumentValue(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, EmitType crossing, EmitExpr? profile) =>
        NumericAs(a.Formal, FormedArgument(b, tree, a, crossing, profile), crossing, () => Required(profile, a));

    /// <summary><see cref="ArgumentValue"/> before a numeric value formed on the formal's native carrier takes the form the formal crosses in.</summary>
    private EmitExpr FormedArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, EmitType crossing, EmitExpr? profile)
    {
        var places = tree.Places;
        bool stringCarried = ActivationCrossing.MethodCrossesAsCharacters(a.Formal);
        // BY CONTENT boolean-expression-1 / boolean literal-2 (§2023:14.9.23.2) — its OWN value channel (D-B1: a '0'/'1' bit string), rendered by the BOOLEAN renderer at the
        // length §2023:8.8.2 GR9 and GR10 give it. FIRST in the chain because a boolean and an alphanumeric formal are both string-carried, and the
        // string arm below reads a Source or a literal this argument does not have.
        if (a.ContentBool is { } cb) return U.Call.BooleanArgumentRecord(b, cb, a.Formal);
        // A figurative-constant / ALL-literal literal-2: §2023:14.2.3 GR9's MOVE into the method formal's allocated record, filled to that record's character positions
        // (§2023:8.3.3.6.4 GR2) by the ONE argument fill the CALL and function lanes use; an ELEMENTARY non-numeric formal's record is the MOVE's, so an edited formal's insertion
        // positions keep their own characters (`SPACE` into PIC XX/XX is "  /  ", §2023:14.9.25.4 GR6).
        if (a.ContentFill is { } fill)
            return CallEmitter.IsMovedFormal(a.Formal) ? U.Records.RecordValue(fill, a.Formal) : U.Call.FigurativeArgument(fill, a.Formal);
        if (OoVarGroupCarried(a.Formal))
        {
            // §2023:14.8.2.2's variable-length sentence at the INVOKE boundary: the carrier is the group's §2023:8.5.1.12 components, not a width-fitted image. ⛔ A FIXED-length
            // group argument is admitted too (§2023:8.5.1.12.1 "only one of the operands may be a variable-length group"): its image is a carrier in its OWN shape, reshaped into
            // the formal's by the same two-shape conversion a MOVE uses. Two variable-length groups of DIFFERENT shapes: the argument's carrier is rebuilt in the formal's.
            // The formal is the method's the compiler sees; the one that runs may describe a longer group (§2023:9.3.8.2.3), so both keep the whole of the argument's last run.
            if (a.Source is not { } vgp) return b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty));
            if (FixedArgumentShapes(vgp, a.Formal) is var (argImageShape, formalShapeOfFixed))
                return a.ByContent
                    ? b.Call(RuntimeRefs.VarGroupConversion.ArgumentView, null, places.FixedGroupCarrier(vgp, argImageShape, U.Call.ContentImage(vgp)), AtomsNode(b, argImageShape),
                        AtomsNode(b, formalShapeOfFixed))
                    : b.Call(RuntimeRefs.VarGroupConversion.ArgumentImageView, null, U.Call.BoundaryImage(vgp), AtomsNode(b, argImageShape), AtomsNode(b, formalShapeOfFixed));
            var carrier = VarGroupArgument(places, a, vgp);
            return VarGroupShapes(vgp, a.Formal) is var (argShape, formalShape)
                ? b.Call(RuntimeRefs.VarGroupConversion.ArgumentView, null, carrier, AtomsNode(b, argShape), AtomsNode(b, formalShape))
                : carrier;
        }
        // ⛔ A VARIABLE-length group argument into a FIXED-length group formal (§2023:14.8.2.2): the formal reads the argument's carrier in its own shape, each corresponding table
        // fitted to the formal's occurrence count (§2023:8.5.1.12.3 sentence 3) — BY REFERENCE the argument's STORAGE, whose tables show the occurrences past their capacity.
        if (a.Source is { } vsp && VarPlaceShapes(vsp, a.Formal) is var (vsArg, vsFormal))
            return b.Call(RuntimeRefs.VarGroupConversion.ToImage, null, VarGroupArgument(places, a, vsp),
                AtomsNode(b, vsArg), AtomsNode(b, vsFormal), b.Constant(Int, a.Formal.ImageWidth));
        // ⛔ A BY CONTENT VALUE INTO A FLOATING-POINT FORMAL OF ANOTHER DESCRIPTION. §2023:14.8.2.3.3 2) a) — "the same as for a COMPUTE statement" — and §2023:14.2.3 GR9's "a
        // COMPUTE statement without the ROUNDED phrase" have no floating-point exemption, so a fixed-point or other-usage float sender, a literal-2 or an arithmetic-expression-1
        // lands through FloatResultant, THE one transfer of an arithmetic value into a float resultant identifier (implied TRUNCATION).
        if (IsFloatLanding(a))
        {
            var fpF = a.Formal.Pic!;
            NumX fv = a.Source is { } lsrc ? Num.AsNum(new BoundFieldOperand(lsrc), ReceiverContext.None)
                : a.ContentExpr is { } fex ? FormalValue(fex, fpF)
                : UnscaledLit(a.NumericLiteral!);
            var landed = new NumNodes(b).FloatResultantStore(fv, CobolRounding.Truncation, fpF.IsSingle, ecState.SizeTruncationChecking,
                FloatUnderflow.IsSizeError(Ctx, fpF, phrase: false));
            var carrierType = CarrierTypes.Of(fpF.Carrier);
            return b.Convert(landed, carrierType, EmitTypeText.Is(carrierType, Primitive.Double) ? ConversionKind.Identity : ConversionKind.NumericNarrowUnchecked);
        }
        // ⛔ A NUMERIC VALUE INTO AN IMAGE-CARRIED FIXED-POINT FORMAL: a method formal is a character channel (§2023:14.2.3 GR8), so a numeric-DISPLAY formal is carried as its
        // image — and a literal-2 or an arithmetic-expression-1 has no image, only a VALUE. GR9 fills the formal's record by "a COMPUTE statement without the ROUNDED phrase", so
        // the value is the SAME store the native arms below take (MethodNumericContent — one rule, two carriers), and the image is that record's storage image.
        if (stringCarried && a.Source is null && a.StringLiteral is null && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: false }
            && MethodNumericContent(a, profile) is { } imageValue)
            return NumValue.ImageOfNarrowed(b, imageValue, Required(profile, a));
        // ⛔ A STRONG GROUP WITH NO CHARACTER IMAGE: the argument is of the formal's type (bind proved it), so it crosses as its leaf vector — a fresh vector, so BY CONTENT is a
        // copy and BY REFERENCE is copied back. FIRST among the group arms: StringCarried is true of every group.
        if (ActivationCrossing.LeafCarried(a.Formal)) return places.GroupLeaves(a.Source!);
        if (a.Formal.IsGroup || (stringCarried && a.Source?.Item.IsGroup == true)) return GroupArgument(b, tree, a);
        if (stringCarried) return StringArgument(b, tree, a, profile);
        // The PICTURE-less carriers (object reference, data pointer, program pointer) cross VERBATIM: no picture, no scale and no character image, so the crossing is a
        // reference or handle copy. An ADDRESS-IDENTIFIER argument crosses the same verbatim carrier, its value the ONE address-operand node — a detached pointer value
        // (§2023:14.9.23.3 SR19).
        if (a.Address is { } ao) return U.Ptr.AddressOperand(ao);
        // The predefined NULL (§2023:8.4.3.7 / §2023:8.4.3.10) — BY CONTENT, the FORMAL's own null, the value INITIALIZE's implicit SET TO NULL stores.
        if (a.PredefinedNull)
            return a.Formal.Pic is { Category: PicCategory.ObjectReference } ? b.Constant(crossing, null) : SeedNodes.DefaultOf(b, a.Formal.Pic!, a.Formal.Carrier);
        // SELF (§2023:8.4.3.8) — the object the containing method runs on, the SET F5 rendering.
        if (a.SelfObject) return ReferenceAs(b, b.Load(b.ThisAt(tree.Self)), crossing, cast: false);
        if (a.IsSetFunctionPointer) return U.Ptr.SentFunctionPointer(a.Source!, a.Formal, places.Read(a.Source!));   // §2023:14.2.3 GR9: a SET, which screens the address
        if (a.Formal.Pic is { Category: PicCategory.ObjectReference or PicCategory.Pointer or PicCategory.ProgramPointer or PicCategory.FunctionPointer })
            // a universal crossing of an interface-typed reference is a cast: C# converts an interface to a class only explicitly
            return ReferenceAs(b, places.Read(a.Source!), crossing,
                cast: EmitTypeText.Same(crossing, RuntimeRefs.Types.CobolObject) && a.Source!.Item.Pic?.ObjectRef is { IsClrInterface: true });
        // Same-usage float — a BY REFERENCE pairing (§2023:14.8.2.3.2, bind-enforced), or a BY CONTENT identifier of the formal's own usage (every other BY CONTENT shape took
        // IsFloatLanding above): the float value on the item's OWN carrier, a same-usage transfer being §2023:14.9.25.4 GR6c's "without change".
        if (a.Formal.Pic is { IsFloat: true }) return FloatContent(b, tree, a.Source!, a.ByContent ? SendingRef.Normal : SendingRef.SameUsageMove);
        var element = a.Formal.ElementTreeType();
        // BY CONTENT arithmetic-expression-1 (§2023:14.9.23.2) — §2023:14.8.2.3.3 2) a) and §2023:14.2.3 GR9: the formal's record is filled by "a COMPUTE statement without the
        // ROUNDED phrase", rescaled and truncated into the formal's description through the OWNER's profile, by the ONE store (NumericRenderer.StoreNode).
        if (a.ContentExpr is not null && MethodNumericContent(a, profile) is { } exprValue) return NumValue.OnCarrier(b, exprValue, a.Formal);
        if (a.ByContent && a.Source is { } cp
            && Num.AsNum(new BoundFieldOperand(cp), ReceiverContext.None) is var cx
            && (cp.Item.Pic?.Digits != a.Formal.Pic!.Digits || cp.Item.Pic?.Scale != a.Formal.Pic.Scale
                // …and the SIGN rule, which the digit/scale pair does not imply. §2023:14.9.25.4 GR6d.2.b: "When an unsigned numeric item is the receiving item, the ABSOLUTE
                // VALUE of the sending value is used". The reverse (unsigned → signed) needs no conversion: GR6d2a makes the sign positive and the value is unchanged.
                || (cp.Item.Pic is { Signed: true } && !a.Formal.Pic!.Signed)))
            return NumValue.OnCarrier(b, NumericRenderer.StoreNode(cx, a.Formal.Pic!.Scale, Required(profile, a), raiseOnSizeError: ecState.SizeTruncationChecking), a.Formal);
        if (a.Source is { } np) return NativeAs(b, Num.AsNum(new BoundFieldOperand(np), ReceiverContext.None).Node, element);
        // A numeric LITERAL argument: its exact value as the (unscaled, scale) pair, stored through the formal's own profile (§2023:14.8.2.3.3 rule 2a's COMPUTE regime), through
        // the SAME store as the identifier and expression arms (the unsigned-wide lane and the raising kernel included) — the third arm of one rule.
        return NumValue.OnCarrier(b, MethodNumericContent(a, profile)
            ?? throw new InvalidOperationException($"OoEmitter: the INVOKE argument for '{a.Formal.CobolName}' is neither an identifier, an expression nor a literal"), a.Formal);
    }

    private static EmitExpr Required(EmitExpr? profile, BoundInvokeArg a) =>
        profile ?? throw new InvalidOperationException($"OoEmitter: the numeric crossing of '{a.Formal.CobolName}' has no profile");

    /// <summary>The image crossing into a GROUP formal, or of a group argument into a string-carried formal. BY REFERENCE allows a SMALLER formal (§2023:14.8.2.2 SR1 — a PREFIX
    /// of the argument): the leading formal-width characters cross, and the write-back splices the prefix back (<see cref="InvokeArgumentStore"/>). BY CONTENT pads and truncates
    /// per MOVE; an ELEMENTARY USAGE BIT / NATIONAL argument into a plain GROUP formal, and a literal, cross as their storage image (§2023:14.9.25.4 GR4; docs/CONFORMANCE.md
    /// D-B3, D-B4), and a group argument BY CONTENT into an elementary formal is GR9's MOVE into the formal's record (MovedRecordBuilder.RecordValue).</summary>
    private EmitExpr GroupArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a)
    {
        int fw = a.Formal.IsGroup ? CallEmitter.BoundaryImageWidth(a.Formal) : CallEmitter.ElementaryFormalWindow(a.Formal);
        BoundOperand? literal = a.StringLiteral is { } sl ? sl : a.NumericLiteral is { } nl ? new BoundNumericLiteral(nl) : null;
        EmitExpr GroupMoveSender(BoundOperand sender) => StorageImage.GroupMoveSender(tree, new OperandCharacters(Num), sender, "INVOKE argument");
        EmitExpr read = a.Source is { } gsp
            ? a.ByContent
                ? a.Formal.IsPlainGroup && StorageImage.CarrierDiffersFromStorage(gsp) ? GroupMoveSender(new BoundFieldOperand(gsp)) : U.Call.ContentImage(gsp)
                : U.Call.BoundaryImage(gsp)
            : literal is not null ? GroupMoveSender(literal)
            // A numeric FUNCTION's value is the same unconverted move: its digits, through the one codec.
            : a is { ContentFunctionValue: true, ContentExpr: { } fn } ? GroupMoveSender(new BoundComputedOperand(fn) { FunctionValue = true })
            : throw new InvalidOperationException("an INVOKE argument into a group formal is neither an identifier, a literal nor a numeric function");
        if (a.ByContent && CallEmitter.IsMovedFormal(a.Formal) && (a.Source is { } gms ? new BoundFieldOperand(gms) : literal) is { } moved)
            return U.Records.RecordValue(moved, a.Formal);
        // ⛔ AN ANY LENGTH FORMAL TAKES THE ARGUMENT'S LENGTH, never its one-symbol PICTURE's: n is "the length of the corresponding argument" (§2023:13.18.2.4 GR1b), its
        // BY CONTENT record "a data item of the same category, usage, and length as the argument" (§2023:14.2.3 GR9) — an occurs-depending group's current extent
        // (ContentImage, §2023:14.8.2.2), a zero-length item when that is zero (GR1a).
        if (a.Formal is { IsGroup: false, IsAnyLength: true }) return a is { ByContent: true, Source: { } content } ? U.Call.WholeContent(content, read) : read;
        return StringStore(b, read, b.Constant(Int, fw));
    }

    /// <summary>An argument into an ELEMENTARY string-carried formal: an identifier through <see cref="StringRead"/>; a literal at its own length into an ANY LENGTH formal
    /// (§2023:13.18.2.4 GR1), GR9's MOVE into a non-numeric formal's record (a JUSTIFIED formal right-justifies, an edited one edits, §2023:14.9.25.4 GR6), or width-fitted; a numeric
    /// literal or an arithmetic expression into a formal of another category through the receiving category's ONE MOVE store (§2023:14.8.2.3.3 rule 2d).</summary>
    private EmitExpr StringArgument(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, EmitExpr? profile)
    {
        if (a.Source is { } sp) return StringRead(b, tree, sp, a, profile);
        if (a.StringLiteral is { } slit)
            return a.Formal.IsAnyLength ? b.Constant(Str, slit.Value)
                : CallEmitter.IsMovedFormal(a.Formal) ? U.Records.RecordValue(slit, a.Formal)
                : StringStore(b, b.Constant(Str, slit.Value), b.Constant(Int, CallEmitter.ElementaryFormalWindow(a.Formal)));
        BoundOperand sender = a.ContentExpr is { } cexpr ? new BoundComputedOperand(cexpr) : new BoundNumericLiteral(a.NumericLiteral!);
        return U.Converter.Convert(sender, a.Formal);
    }

    /// <summary>The characters fitted to <paramref name="width"/> positions, padded with spaces on the right (§2023:14.9.25.4 GR6a): the alphanumeric MOVE's one fit
    /// (<see cref="AlphanumericMove.Fit(EmitBuilder, EmitExpr, EmitExpr, bool)"/>), unjustified.</summary>
    private static EmitExpr StringStore(EmitBuilder b, EmitExpr value, EmitExpr width) => AlphanumericMove.Fit(b, value, width, justified: false);

    /// <summary>An identifier argument into an ELEMENTARY string-carried formal. An ANY LENGTH formal takes the argument's characters AT the argument's length (ISO §2023:13.18.2.4
    /// GR1), an occurrence out of range at its item's (<see cref="CallEmitter.WholeContent"/>); a BY REFERENCE argument crosses as it reads. ⛔ A FIXED-POINT NUMERIC formal carried
    /// as its image (a redefined formal) BY CONTENT from a numeric argument (a float one included: §2023:14.2.3 GR9 has no float exemption on the sender): the argument's VALUE stored into the formal's description through the OWNER's profile, and the carrier
    /// that record's STORAGE image. ⭐ Any other BY CONTENT crossing takes the receiving category's MOVE store (§2023:14.8.2.3.3 rule 2d — ElementaryMoveConverter.Convert:
    /// a boolean receiver pads in boolean zeros, a national one in national spaces, a numeric-edited one edits), the identical-category alphanumeric fast path through the ONE
    /// elementary character store (which right-justifies a JUSTIFIED formal, §2023:14.9.25.4 GR6a).</summary>
    private EmitExpr StringRead(EmitBuilder b, TreeEmission tree, Place sp, BoundInvokeArg a, EmitExpr? profile)
    {
        var read = tree.Places.Read(sp is RefModPlace || ActivationCrossing.StringCarried(sp.Item) ? sp : new NumericImagePlace(sp));
        if (!a.ByContent || a.Formal.Pic is not { } fp) return read;
        if (a.Formal.IsAnyLength) return U.Call.WholeContent(sp, read);
        if (fp.IsClassNumericFixedPoint && sp.DescribedItem is { Pic.IsClassNumeric: true })
            return NumValue.ImageOfNarrowed(b, NumericRenderer.StoreNode(Num.AsNum(new BoundFieldOperand(sp), ReceiverContext.None), fp.Scale, Required(profile, a),
                raiseOnSizeError: ecState.SizeTruncationChecking), Required(profile, a));
        return fp.Category is PicCategory.Alphanumeric && sp.Item.Pic?.Category == PicCategory.Alphanumeric && fp.EditMask is null
            ? U.Converter.CharacterStore(a.Formal, read, () => b.Constant(Int, Math.Max(1, fp.Length)))
            : U.Converter.Convert(new BoundFieldOperand(sp), a.Formal, receiverProfile: profile);
    }

    /// <summary>A same-usage floating-point argument's value on the item's OWN carrier (§2023:14.9.25.4 GR6c's "without change", which a windowed binary32 decoded through binary64
    /// is not): a windowed item through the one windowed reader as a content read, any other through the §2023:14.6.13.2 GR3 read check when its sending reference is not exempt
    /// (<c>NumericRenderer.FloatCarrier</c>'s rule). ⛔ BY CONTENT and BY VALUE the argument is the sending operand of a COMPUTE (§2023:14.2.3 GR9, GR10), and GR3's third exemption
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
        if (EmitTypeText.Is(element, Primitive.Int128)) return NumValue.Widened(b, value) ?? throw new InvalidOperationException($"OoEmitter: a {EmitTypeText.Format(value.Type)} has no Int128 widening");
        if (value.Type is PrimitiveType from && element is PrimitiveType to && EmitOperators.IsConvertibleNumeric(from.Kind) && EmitOperators.IsConvertibleNumeric(to.Kind))
            return b.Convert(value, element, EmitOperators.IsWidening(from.Kind, to.Kind) ? ConversionKind.NumericWiden : ConversionKind.NumericNarrowUnchecked);
        throw new InvalidOperationException($"OoEmitter: an INVOKE argument's value of type {EmitTypeText.Format(value.Type)} does not cross as {EmitTypeText.Format(element)}");
    }

    /// <summary>A reference <paramref name="value"/> as the crossing type <paramref name="crossing"/>: the value itself when the two are one type, else its reference conversion —
    /// a cast where the source states one (<paramref name="cast"/>), an upcast otherwise, stated as a conversion because it stands as an argument (rule B2).</summary>
    private static EmitExpr ReferenceAs(EmitBuilder b, EmitExpr value, EmitType crossing, bool cast) =>
        !cast && EmitTypeText.Same(value.Type, crossing) ? value : b.Convert(value, crossing, ConversionKind.Reference, isImplicit: false);

    /// <summary>The module's static field holding a §2023:8.5.1.12 atom array, as a node (<see cref="GroupAtomTable.RefNode"/>).</summary>
    private EmitExpr AtomsNode(EmitBuilder b, GroupAtom[] shape) => Ctx.Atoms.RefNode(b, shape);

    /// <summary>⛔ A BY REFERENCE ARGUMENT'S CARRIER: a VIEW over the argument (§2023:14.2.3 GR8), <c>ManagedPointer&lt;T&gt;.OverField(() =&gt; value, __v =&gt; { store })</c>, or
    /// <c>OverStorage(() =&gt; value, (__v, __r) =&gt; { store })</c> where the store overlays a variable-length argument's storage and so takes the receiving references the method
    /// made (§2023:8.5.1.9.3; <see cref="InvokeArgumentStore"/>).</summary>
    private EmitExpr ArgumentView(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, Place src, EmitType crossing, EmitExpr value)
    {
        var (written, received) = ViewParameters(b, crossing);
        var store = InvokeArgumentStore(b, tree, a, src, written, received, out bool overStorage);
        // an argument or a formal that is a group crosses at the formal's width (InvokeArgumentStore's prefix splice), every other one at the argument's
        return U.Call.Selected(src, crossing, CarrierView(b, crossing, value, store, overStorage), !a.Formal.IsGroup && !src.Item.IsGroup || src is RefModPlace ? null
            : a.Formal.IsGroup ? CallEmitter.BoundaryImageWidth(a.Formal) : CallEmitter.ElementaryFormalWindow(a.Formal));
    }

    /// <summary>The value a <see cref="CarrierView"/> of <paramref name="crossing"/> stores (its setter's <c>__v</c>) and the receiving references the method made through it (its
    /// <c>__r</c>, read only by a view over storage).</summary>
    private static (EmitExpr Written, EmitExpr Received) ViewParameters(EmitBuilder b, EmitType crossing) =>
        (b.Load(b.ParamAt(0, "__v", ViewParameterType(crossing).Type)), b.Load(b.ParamAt(1, "__r", RuntimeRefs.Types.ReceivingReferences)));

    /// <summary>The type and nullability a view's <c>__v</c> is declared with: a nullable reference type's annotation is the declaration's (rule D10).</summary>
    private static (EmitType Type, Nullability Nullability) ViewParameterType(EmitType crossing) =>
        crossing is NullableType { Inner: var inner and not PrimitiveType } ? (inner, Nullability.Nullable) : (crossing, Nullability.Oblivious);

    /// <summary>⛔ THE ONE CARRIER VIEW of a formal (§2023:14.2.3 GR8), on both sides of an INVOKE: <c>ManagedPointer&lt;T&gt;.OverField(() =&gt; value, __v =&gt; { store })</c>, or
    /// <c>OverStorage(() =&gt; value, (__v, __r) =&gt; { store })</c> when <paramref name="overStorage"/>: <paramref name="store"/> reads <see cref="ViewParameters"/>.</summary>
    private static EmitExpr CarrierView(EmitBuilder b, EmitType crossing, EmitExpr value, EmitStmt store, bool overStorage)
    {
        var (parameterType, nullability) = ViewParameterType(crossing);
        var getter = b.Lambda(null, [], b.Block(b.Return(value)), new GenericInstance(RuntimeRefs.Types.Func_1, [crossing]), isStatic: false);
        var v = b.Stamp(new ParameterDecl("__v", parameterType, nullability, null));
        if (overStorage)
        {
            // OverStorage's store is an Action<T, ReceivingReferences?>: the receiving references are declared as the delegate annotates them (rule D10)
            var r = b.Stamp(new ParameterDecl("__r", RuntimeRefs.Types.ReceivingReferences, Nullability.Nullable, null));
            var setter = b.Lambda(null, [v, r], b.Block(store), new GenericInstance(RuntimeRefs.Types.Action_2, [crossing, RuntimeRefs.Types.ReceivingReferences]), isStatic: false);
            return b.Call(RuntimeRefs.ManagedPointer_1.OverStorage.On(crossing), null, getter, setter);
        }
        var fieldSetter = b.Lambda(null, [v], b.Block(store), new GenericInstance(RuntimeRefs.Types.Action_1, [crossing]), isStatic: false);
        return b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(crossing), null, getter, fieldSetter);
    }

    /// <summary>⛔ HOW A STORE THROUGH A METHOD FORMAL REACHES ITS BY REFERENCE ARGUMENT (ISO §2023:14.2.3 GR8): <paramref name="value"/>, in the formal's crossing form, written into
    /// the argument's own storage — the inverse of <see cref="ArgumentValue"/>, so the formal's carrier (a view over the argument) round-trips on every access. It is the write half
    /// of the view, never a copy-out after the call.
    /// <para>The two arms that OVERLAY a variable-length argument's storage set <paramref name="overStorage"/>: their store can create occurrences of its dynamic-capacity tables,
    /// so the view is <c>ManagedPointer.OverStorage</c> and the store takes the receiving references the method made (<paramref name="received"/>; §2023:8.5.1.9.3).</para></summary>
    private EmitStmt InvokeArgumentStore(EmitBuilder b, TreeEmission tree, BoundInvokeArg a, Place src, EmitExpr value, EmitExpr received, out bool overStorage)
    {
        var places = tree.Places;
        overStorage = false;
        if (OoVarGroupCarried(a.Formal))
        {
            // No prefix splice: a variable-length crossing carries whole components, so the write-back is the exact inverse of the read — for a FIXED-length argument, the inverse
            // of its decomposition, each component fitted to its fixed table as §2023:14.6.9.2 fits a dynamic sender into a non-dynamic receiver.
            if (FixedArgumentShapes(src, a.Formal) is var (fixedArgShape, fixedFormalShape))
                return U.Call.BoundaryCopy(src, b.Call(RuntimeRefs.VarGroupConversion.OverlaidImage, null, U.Call.BoundaryImage(src), AtomsNode(b, fixedArgShape), value,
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
            // …and its write-back OVERLAYS the argument's storage (§2023:14.2.3 GR8): the argument's tables keep their current capacities, but for the occurrences the method
            // stored into past one (§2023:8.5.1.9.3), and its material past the formal survives.
            overStorage = true;
            return places.WriteVarGroupImage(src, b.Call(RuntimeRefs.VarGroupConversion.OverlayImage, null, places.VarGroupBoundaryImage(src, "INVOKE copy-out into", byReference: true),
                AtomsNode(b, wvArg), value, AtomsNode(b, wvFormal), received), "INVOKE copy-out into");
        }
        if (ActivationCrossing.LeafCarried(a.Formal)) return places.WriteGroupLeaves(src, value);   // the leaf vector's copy-back
        if (a.Formal.IsGroup || src.Item.IsGroup)
        {
            int fw = a.Formal.IsGroup ? CallEmitter.BoundaryImageWidth(a.Formal) : CallEmitter.ElementaryFormalWindow(a.Formal);
            // The §2023:14.8.2.2 rule-1 prefix: splice the formal's characters back over the argument's LEADING positions, preserving the tail beyond the formal's width — a
            // to-the-end window from fw+1 (the OMITTED-length sentinel), empty when the argument is no wider than the formal: an image WINDOW the compiler chose, not a program's
            // reference modification, so it neither raises nor terminates.
            var tail = b.Call(RuntimeRefs.CobolString.Window, null, U.Call.BoundaryImage(src), b.Constant(Int, fw + 1), b.Constant(Int, CobolString.OmittedRefModLength));
            return U.Call.BoundaryCopy(src, b.Concat(value, tail));
        }
        // The universal crossing narrows back into the argument: §2023:14.8.2.3.2 rule 4 / §2023:14.8.2.3.3 proved the argument is of the active class, so the cast cannot fail.
        if (OoIsActiveClassFormal(a.Formal)) return tree.Places.Write(src, b.Convert(value, src.Item.ElementTreeType(), ConversionKind.Reference));
        if (src is RefModPlace) return tree.Places.Write(src, value);   // the slice is spliced back (§2023:8.4.3.3.4 GR6)
        if (ActivationCrossing.MethodCrossesAsCharacters(a.Formal))
            return tree.Places.Write(ActivationCrossing.StringCarried(src.Item) ? src : new NumericImagePlace(src), value);
        return tree.Places.Write(src, PlaceFacts.HoldsNumericImage(src) ? NumValue.ImageOfCarrier(b, value, src.Item, tree.Places.Profile(src.Item)) : value);
    }

    /// <summary>A RETURNING receiver's length in character positions — the n of §2023:13.18.2.4 GR1b when the method's RETURNING item is ANY LENGTH: a varying receiver (ANY LENGTH,
    /// DYNAMIC LENGTH, a reference-modified window) is measured at run time; a group is its image width; any other elementary item its PICTURE's length.</summary>
    private static EmitExpr ReceiverLength(EmitBuilder b, TreeEmission tree, Place recv) =>
        recv is RefModPlace || recv.Item is { IsAnyLength: true } or { IsDynamicLength: true }
            ? b.Call(RuntimeRefs.String.get_Length, tree.Places.Read(recv))
            : b.Constant(Int, recv.Item.IsGroup ? CallEmitter.BoundaryImageWidth(recv.Item) : CallEmitter.ElementaryFormalWindow(recv.Item));

    /// <summary>⛔ THE RETURNING DELIVERY OF A TYPED INVOKE (§2023:14.9.23.4 GR8; §2023:14.8.3.3), the result <paramref name="result"/> stored into identifier-4 LAST. A pair with ONE
    /// variable-length side (§2023:14.8.3.2: "shall be compatible, as described in 8.5.1.12") is delivered through the pair's correspondence — a dynamic table's occurrences fitted
    /// to the fixed table (§2023:14.6.9.2), a fixed table crossing at its occurrence count (§2023:8.5.1.12.3 sentence 3), the two legs the program ABI's StoreReturn takes; a
    /// variable-length receiver of another shape takes the result rebuilt in its own; a strong group its leaf vector; any other group its whole image; an object reference
    /// "as if a SET statement were performed" (§2023:14.8.3.3 rule 1, which bind proved, an ACTIVE-CLASS result narrowed); a string result at the receiver's own length when
    /// either side is ANY LENGTH (rules 4/5); and a numeric result converted between its carrier and the receiver's image.</summary>
    private EmitStmt ReturningDelivery(EmitBuilder b, TreeEmission tree, DataItem rs, Place recv, EmitExpr result)
    {
        var places = tree.Places;
        const string Context = "INVOKE RETURNING delivery into";
        if (OoVarGroupCarried(rs) && recv.DescribedItem is { } ri && ActivationCrossing.Of(recv) is not CallCrossing.VarGroup && ItemCategory.IsGroupItem(ri)
            && VariableLengthCompatibility.GroupAtoms(rs) is { } rsShape && VariableLengthCompatibility.GroupAtoms(ri) is { } riShape)
            return U.Call.BoundaryStore(recv, b.Call(RuntimeRefs.VarGroupConversion.ToImage, null, result, AtomsNode(b, rsShape), AtomsNode(b, riShape), b.Constant(Int, ri.ImageWidth)));
        if (OoVarGroupCarried(rs))
            return places.WriteVarGroupImage(recv, VarGroupShapes(recv, rs) is var (recvShape, sendShape)
                ? b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, result, AtomsNode(b, sendShape), AtomsNode(b, recvShape))
                : result, Context);
        if (ItemCategory.IsGroupItem(rs) && VarPlaceShapes(recv, rs) is var (recvVarShape, rsFixedShape))
            return places.WriteVarGroupImage(recv, b.Call(RuntimeRefs.VarGroupConversion.FromImage, null, result, AtomsNode(b, rsFixedShape), AtomsNode(b, recvVarShape)), Context);
        if (ActivationCrossing.LeafCarried(rs)) return places.WriteGroupLeaves(recv, result);
        if (rs.IsGroup || recv.Item.IsGroup) return U.Call.BoundaryStore(recv, result);
        if (recv is RefModPlace) return tree.Places.Write(recv, result);
        if (recv.Item.Pic is { Category: PicCategory.ObjectReference }) return tree.Places.Write(recv, AsObjectOf(b, result, recv));
        bool retString = ActivationCrossing.MethodCrossesAsCharacters(rs);
        if (retString == ActivationCrossing.StringCarried(recv.Item))
            return tree.Places.Write(recv,
                recv.Item.IsAnyLength ? StringStore(b, result, b.Call(RuntimeRefs.String.get_Length, tree.Places.Read(recv)))
                : rs.IsAnyLength && recv.Item.Pic is { } rvp ? StringStore(b, result, b.Constant(Int, Math.Max(1, rvp.Length)))
                : result);
        var profile = places.Profile(recv.Item);
        return tree.Places.Write(recv, retString ? NumValue.CarrierOfImage(b, result, recv.Item, profile) : NumValue.ImageOfCarrier(b, result, recv.Item, profile));
    }

    /// <summary>True when a BY CONTENT argument lands in a FLOATING-POINT method formal by the §2023:14.2.3 GR9 COMPUTE: the formal is floating-point, and the argument is a
    /// literal-2, an arithmetic expression or an identifier that is NOT a same-usage float — a same-usage float identifier crosses verbatim, which is §2023:14.9.25.4 GR6 c)'s
    /// "without change". One predicate, for the arm that lands and the arms that must leave the same-usage crossing alone.</summary>
    private static bool IsFloatLanding(BoundInvokeArg a) =>
        a.ByContent && !a.Formal.IsGroup && a.Formal.Pic is { Category: PicCategory.Numeric, IsFloat: true } fp
        && !(a.Source?.Item.Pic is { IsFloat: true } sp && sp.Usage == fp.Usage);

    /// <summary>⛔ AN ARITHMETIC-EXPRESSION-1 ARGUMENT EVALUATED FOR THE FORMAL'S DESCRIPTION (the INVOKE twin of the CALL lane's computed-operand arm). §2023:14.2.3 GR9 fills the
    /// formal's record by "a COMPUTE statement without the ROUNDED phrase", so the expression is the sending operand and the formal the resultant: it renders as the FINAL
    /// TRANSFER into a resultant of the formal's description (<see cref="ReceiverContext.Of"/>), never receiver-less at the 6-digit working scale. Checking is the ambient EC-SIZE
    /// state.</summary>
    private NumX FormalValue(BoundExpr expr, PicInfo formalPic) =>
        Num.Render(expr, ReceiverContext.Of(formalPic, CobolRounding.Truncation, rounded: false, ecState.EnabledChecks, FloatUnderflow.IsSizeError(Ctx, formalPic, phrase: false)), outermost: true);

    /// <summary>The stored unscaled VALUE a literal-2 or arithmetic-expression-1 argument takes in a fixed-point numeric method formal: §2023:14.2.3 GR9's "COMPUTE statement without
    /// the ROUNDED phrase", the ONE numeric store (<see cref="NumericRenderer.StoreNode"/> — its SDIDI lane and raising kernel) into the formal's scale through the OWNER's profile,
    /// the literal the exact scaled integer of both notations. Null when the argument is neither.</summary>
    private EmitExpr? MethodNumericContent(BoundInvokeArg a, EmitExpr? profile)
    {
        NumX? value = a.ContentExpr is { } cex ? FormalValue(cex, a.Formal.Pic!)
            : a.NumericLiteral is { } lit ? UnscaledLit(lit)
            : null;
        return value is not { } v ? null : NumericRenderer.StoreNode(v, a.Formal.Pic!.Scale, Required(profile, a), raiseOnSizeError: ecState.SizeTruncationChecking);
    }

    // ── The universal INVOKE ──────────────────────────────────────────────────────────────────────

    /// <summary>Caller-side universal dispatch (D-U6): box every argument per ITS OWN descriptor's canonical form, dispatch through the GR5 null guard with the bind-normalized
    /// literal or the runtime-normalized identifier-2 value, and deliver RETURNING (GR8) through the receiver's own storage form. Every identifier argument's box is LIVE over the
    /// argument (SR6 — all BY REFERENCE; §2023:14.2.3 GR8): the callee's formal is a view over it and its area is the argument's cell, so there is no copy-out.</summary>
    public ImmutableArray<EmitStmt> EmitUniversalInvoke(BoundInvokeUniversal u)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        int id = Ctx.Names.Ordinal(NameSequence.StoreTemporary);
        // every identifier argument is BY REFERENCE (§2023:14.9.23.3 SR6), so each is a receiving operand (SR20), as the RETURNING item is (SR22)
        body.AddRange(tree.Places.ReferenceElements([.. u.Args.Select(a => a.Source), u.Returning], AccessDir.Receiving));
        var argType = RuntimeRefs.Types.CobolInvokeArg;
        var boxes = ImmutableArray.CreateBuilder<EmitExpr>();
        foreach (var a in u.Args)
        {
            var description = ActivationDescriptionTree.Of(a.Description);
            if (a.Address is { } ao)
            {
                // An ADDRESS-IDENTIFIER boxes its pointer VALUE — the ONE address-operand node the typed path uses — under its class-pointer descriptor; SR19 makes it sending, so
                // nothing copies back.
                var boxed = NewInvokeArg(b, RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, description, ToObject(b, U.Ptr.AddressOperand(ao)));
                boxes.Add(boxed);
                continue;
            }
            if (a.Source is not { } src)
            {
                boxes.Add(b.Call(RuntimeRefs.CobolInvokeArg.OmittedArgument, null));   // a spelled OMITTED argument boxes as the omitted sentinel
                continue;
            }
            // ⛔ THE BOX IS LIVE OVER THE ARGUMENT (§2023:14.2.3 GR8): its accessors read and write the argument's own storage, so the method's formal (a view over the box) is
            // the argument, and there is no copy-out. A reference-modified argument's length is its EVALUATED length (§2023:8.4.3.3.4 GR5c): the runtime measures the slice the
            // box reads.
            var getter = b.Lambda(null, [], b.Block(b.Return(ToObject(b, UniversalRead(b, tree, src)))), new GenericInstance(RuntimeRefs.Types.Func_1, [ObjectType]), isStatic: false);
            var v = b.Stamp(new ParameterDecl("__v", ObjectType, Nullability.Nullable, null));
            var setter = b.Lambda(null, [v], b.Block(UniversalWrite(b, tree, src, b.Load(b.ParamAt(0, "__v", ObjectType)), argumentView: true)),
                new GenericInstance(RuntimeRefs.Types.Action_1, [ObjectType]), isStatic: false);
            var area = U.Call.ArgumentAreaNode(src) ?? NoArea(b);
            EmitExpr live = src is RefModPlace
                ? b.Call(RuntimeRefs.CobolInvokeArg.ReferenceModified, null, description, getter, setter, area)
                : b.New(RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Func_Object_Action_Object_CellPointer, description, getter, setter, area);
            // A forwarded formal (§2023:8.8.4.8.4 GR1c) boxes its presence and is read only when present (§2023:14.9.23.4 GR10's "except as an argument").
            boxes.Add(Ctx.Element.WholeFormalProbe(src) is { } probe
                ? b.Conditional(U.Call.Omitted(probe),
                    b.New(RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, ActivationDescriptionTree.Of(a.Description), b.Constant(NullableObject, null), b.Constant(Bool, true)),
                    live)
                : live);
        }
        var boxArray = b.NewLocal(NameStems.UniversalArguments.At(id), new ArrayType(argType));
        body.Add(b.LocalDecl(boxArray, b.ArrayInit(argType, boxes.ToImmutable())));
        var returned = b.NewLocal(NameStems.UniversalReturned.At(id), u.Returning is not null ? argType : new NullableType(argType));
        body.Add(b.LocalDecl(returned, u.ReturningDescription is { } rd && u.Returning is not null
            ? NewInvokeArg(b, RuntimeRefs.CobolInvokeArg.New_ActivationDescription_Object_Boolean, U.Call.DescribedItem(u.Returning, rd))
            : b.Constant(new NullableType(argType), null)));
        EmitExpr selector, written;
        if (u.MethodLiteral is { } lit) (selector, written) = (b.Constant(Str, WiseOwl.Cobol.Runtime.CobolObject.NormalizeMethodName(lit)), b.Constant(Str, lit));
        else
        {
            // identifier-2's CHARACTER VALUE (§2023:14.9.23.4 GR2a: "the content of the data item referenced by identifier-2"), formed in the edition's spelling as the literal's
            // is (the one unit-name reader, PtrEmitter.UnitName), then normalized for dispatch
            var named = b.NewLocal(NameStems.UniversalMethodName.At(id), Str);
            body.Add(b.LocalDecl(named, U.Ptr.UnitName(null, u.MethodSource!)));
            written = b.Load(b.LocalAt(named));
            selector = b.Call(RuntimeRefs.CobolObject.NormalizeMethodName, null, written);
        }
        var receiver = RequireNonNull(b, tree.Places.Read(u.Receiver), ObjectTypeOf(u.Receiver));
        body.Add(b.Do(b.Call(RuntimeRefs.CobolObject.__CobolInvoke, receiver, selector, written, b.Load(b.LocalAt(boxArray)), b.Load(b.LocalAt(returned)))));
        body.AddRange(U.Call.ElementReturned());
        if (u.Returning is { } ret)
            body.Add(b.Commented(UniversalWrite(b, tree, ret, b.Call(RuntimeRefs.CobolInvokeArg.get_Value, b.Load(b.LocalAt(returned))), argumentView: false),
                "RETURNING delivery (§2023:14.9.23.4 GR8)"));
        body.AddRange(U.Call.EmitActivationReturned(u, out _));   // the universal path returns identically (D-EO6)
        return body.ToImmutable();
    }

    /// <summary><c>new CobolInvokeArg(description[, value])</c>, the trailing defaults left to the constructor.</summary>
    private static EmitExpr NewInvokeArg(EmitBuilder b, CtorRef ctor, EmitExpr description, EmitExpr? value = null) =>
        b.New(ctor, description, value ?? b.Omitted(ctor, 1), b.Omitted(ctor, 2));

    /// <summary>A value as the universal box's <c>object</c>: a box of a value type, a reference conversion of anything else.</summary>
    private static EmitExpr ToObject(EmitBuilder b, EmitExpr value) =>
        b.Convert(value, ObjectType, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, value.Type) ? ConversionKind.Box : ConversionKind.Reference);

    /// <summary>A box as <paramref name="type"/>: the unbox of a value type, the cast of anything else.</summary>
    private static EmitExpr FromObject(EmitBuilder b, EmitExpr box, EmitType type) =>
        b.Convert(box, type, EmitDeclarationChecker.IsValueType(NoDeclaredTypes, type) ? ConversionKind.Unbox : ConversionKind.Reference);

    /// <summary>⛔ THE CALLER'S BOX OF ONE UNIVERSAL ARGUMENT — D10's canonical box, in the ARGUMENT's own form (the callee converts a group box it admits in another shape,
    /// <see cref="UniversalGroupCarrier"/>): a string-carried item → string, a variable-length group → its carrier (its STORAGE: every universal argument is BY REFERENCE,
    /// §2023:14.9.23.3 SR6), a strong group with no image → its leaf vector, an object reference → the reference, a numeric → the form in which it
    /// crosses a method boundary (<see cref="NumericAs"/>), so the content of an item with a byte image reaches the formal as it stands (§2023:14.2.3 GR8). Any other GROUP is string-carried, so its box is its character IMAGE, the ONE boundary reader the CALL and the typed INVOKE use.
    /// <see cref="UniversalWrite"/> carries the twin of every arm here.</summary>
    private EmitExpr UniversalRead(EmitBuilder b, TreeEmission tree, Place p) =>
        p is RefModPlace ? tree.Places.Read(p)
        : ActivationCrossing.Of(p) is CallCrossing.VarGroup ? tree.Places.VarGroupBoundaryImage(p, "INVOKE argument", byReference: true)
        : ActivationCrossing.LeafCarried(p.Item) ? tree.Places.GroupLeaves(p)
        : p.Item.IsGroup ? U.Call.BoundaryImage(p)
        : NumericAs(p.Item, tree.Places.Read(p), OoSignatureNodes.CrossingType(p.Item));

    /// <summary>The caller's copy-out or RETURNING delivery of a universal box — the twin of <see cref="UniversalRead"/>, arm for arm. The box comes back in the argument's own form
    /// (a smaller formal group's write-back is spliced over the argument's image by the callee, §2023:14.8.2.2 SR1), so a fixed group takes its whole image back through the
    /// boundary writer that distributes the FULL image.
    /// <para>⛔ <paramref name="argumentView"/> is true for the WRITE HALF of an argument's live box, false for the RETURNING delivery. The write half of a group's box is the method's
    /// whole image stored back at its return, so it is a boundary copy that records no receiving reference (<see cref="CallEmitter.BoundaryCopy"/>); the RETURNING delivery is the
    /// INVOKE statement's own store into its receiving item (§2023:14.9.23.4 GR8), recorded like any other store (<see cref="CallEmitter.BoundaryStore"/>).</para></summary>
    private EmitStmt UniversalWrite(EmitBuilder b, TreeEmission tree, Place p, EmitExpr box, bool argumentView)
    {
        if (p is RefModPlace) return tree.Places.Write(p, FromObject(b, box, Str));
        if (ActivationCrossing.Of(p) is CallCrossing.VarGroup) return tree.Places.WriteVarGroupImage(p, FromObject(b, box, RuntimeRefs.Types.CobolVarGroup), "INVOKE copy-out into");
        if (ActivationCrossing.LeafCarried(p.Item)) return tree.Places.WriteGroupLeaves(p, FromObject(b, box, new ArrayType(NullableObject)));
        if (p.Item.IsGroup) return argumentView ? U.Call.BoundaryCopy(p, FromObject(b, box, Str)) : U.Call.BoundaryStore(p, FromObject(b, box, Str));
        if (p.Item.Pic is { Category: PicCategory.Numeric }) return tree.Places.Write(p, NumericAs(p.Item, FromObject(b, box, OoSignatureNodes.CrossingType(p.Item)), StoredType(p.Item)));
        if (ActivationCrossing.StringCarried(p.Item)) return tree.Places.Write(p, FromObject(b, box, Str));
        if (p.Item.Pic is { Category: PicCategory.ObjectReference })
            return tree.Places.Write(p, b.Call(new MethodInstance(RuntimeRefs.CobolObject.NarrowUniversal, [ObjectTypeOf(p)]), null, box,
                b.Constant(Str, $"INVOKE (universal) delivery into '{p.Item.CobolName}'"), b.Constant(Str, "ISO §2023:14.9.23.4 GR7c; §2023:14.8.3.3")));
        return tree.Places.Write(p, FromObject(b, box, p.Item.ElementTreeType()));
    }

    // ── INVOKE NULL, SET object reference, object view, SELF ───────────────────────────────────────

    /// <summary>INVOKE NULL: identifier-1 is the predefined NULL object reference, so §2023:14.9.23.4 GR5 sets EC-OO-NULL and terminates the statement. It is raised by the ONE
    /// null-receiver guard every instance dispatch goes through (<c>CobolObject.RequireNonNull</c>) — the same checking-gated raise an INVOKE through a data item holding NULL takes,
    /// inside the same statement guard (the EC-OO-NULL row of <c>StatementRaiseDeclarations.NodeKindRaises</c>), so a USE declarative on EC-OO-NULL receives it exactly as it does
    /// that one.</summary>
    public ImmutableArray<EmitStmt> EmitNullInvoke(BoundInvokeNull n)
    {
        var b = Statement(out _, out var family);
        using (family)
            return [b.Commented(b.Do(RequireNonNull(b, b.Constant(new NullableType(RuntimeRefs.Types.CobolObject), null), RuntimeRefs.Types.CobolObject)),
                "INVOKE NULL → EC-OO-NULL (§2023:14.9.23.4 GR5)")];
    }

    /// <summary>SET Format 5 (D-U7; §2023:14.9.39.4 GR9/GR10): copy the ONE sender reference into each target in
    /// order. The cast renders total: conformance was bind-checked (0867), and C# reference conversions
    /// cover the widening directions (typed→universal, subclass→base, null, this).</summary>
    public ImmutableArray<EmitStmt> EmitSetObjectRef(BoundSetObjectRef s)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var str = new PrimitiveType(Primitive.String);
        if (s.FromExceptionObject)
        {
            // The register is a universal object reference (§2023:8.4.3.6.3 SR2), so every receiver is one too (§2023:14.9.39.3 SR10, SR12 and SR14, screened by
            // the binder) and takes a copy of the reference.
            foreach (var tp in s.Targets)
                body.Add(b.Commented(tree.Places.Write(tp, AsObjectOf(b, b.Call(RuntimeRefs.ExceptionState.get_ExceptionObject, null), tp)), "SET universal TO EXCEPTION-OBJECT (§2023:8.4.3.6)"));
            return body.ToImmutable();
        }
        // §2023:14.9.39.4 GR9 — the reference is stored in each receiver "in the order specified", so the SENDER is
        // evaluated once. NULL / SELF / a factory singleton are constants; only a data-item read
        // (which may be subscripted, and which a prior receiver may alias) needs the local (§2023:14.9.39.4 GR16).
        Func<Place, EmitExpr> sender;
        if (s.SourceIsNull) sender = tp => b.Constant(new NullableType(ObjectTypeOf(tp)), null);
        else if (s.SourceIsSelf) sender = _ => b.Load(b.ThisAt(tree.Self));
        else if (s.SourceFactoryCs is { } fac)
        {
            sender = _ => Linked(b, b.Call(FactoryInstanceGetter(fac), null), "FactoryObject");
        }
        else if (s.Targets.Count > 1)
        {
            var read = tree.Places.Read(s.Source!);
            var once = b.NewLocal(Ctx.Names.Next(NameStems.SetObjectReferenceOnce), read.Type);
            body.Add(b.Commented(b.LocalDecl(once, read), "ONE evaluation of the sending operand (ISO §2023:14.9.39.4 GR16)"));
            sender = _ => b.Load(b.LocalAt(once));
        }
        else sender = _ => tree.Places.Read(s.Source!);
        foreach (var tp in s.Targets)
            body.Add(b.Commented(tree.Places.Write(tp, AsObjectOf(b, sender(tp), tp)), "SET F5 (ISO §2023:14.9.39.4 GR9 — reference copy)"));
        return body.ToImmutable();
    }

    /// <summary>An object-view's pre-op (ISO §2023:8.4.3.5.4): store identifier-1's reference into the
    /// view's temporary under the AS phrase's description. GR7's UNIVERSAL view checks nothing — every object is a
    /// <c>CobolObject</c>, so the reference converts up; every other description takes the run-time conformance
    /// check (GR2–GR6, EC-OO-CONFORMANCE).</summary>
    public ImmutableArray<EmitStmt> EmitObjectView(BoundObjectView v)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        EmitExpr source = v.Source is { } s ? tree.Places.Read(s) : b.Load(b.ThisAt(tree.Self));
        EmitExpr viewed = v.View.IsUniversal
            ? AsObjectOf(b, source, v.Target)
            : b.Call(new MethodInstance(RuntimeRefs.CobolObject.ObjectView, [CarrierTypes.OfClass(v.View.Class)]), null,
                b.Convert(source, new PrimitiveType(Primitive.Object), ConversionKind.Reference, isImplicit: false),
                b.Constant(new PrimitiveType(Primitive.Boolean), v.View.Only), b.Constant(new PrimitiveType(Primitive.String), v.Written));
        return [b.Commented(tree.Places.Write(v.Target, viewed), "object-view (ISO §2023:8.4.3.5.4)")];
    }

    /// <summary>SELF as an identifier operand (ISO §2023:8.4.3.8.4 GR1): store the reference to the object the
    /// method was invoked on into the ACTIVE-CLASS temporary. The object is of that class by GR1, so nothing is
    /// checked.</summary>
    public ImmutableArray<EmitStmt> EmitSelfReference(BoundSelfReference s)
    {
        var b = Statement(out var tree, out var family);
        using var scope = family;
        return [b.Commented(tree.Places.Write(s.Target, AsObjectOf(b, b.Load(b.ThisAt(tree.Self)), s.Target)), "SELF (ISO §2023:8.4.3.8.4 GR1)")];
    }

    /// <summary>The builder and places of an object-oriented statement, under its family's scope (<paramref name="family"/>, which the caller disposes).</summary>
    private EmitBuilder Statement(out TreeEmission tree, out IDisposable family)
    {
        tree = Ctx.RequiredTree("OoEmitter: an object-oriented statement");
        family = tree.Builder.Family(EmitFamily.ObjectOrientedStatements);
        return tree.Builder;
    }

    /// <summary>The null-receiver guard of an invocation (§2023:14.9.23.4 GR5: EC-OO-NULL), <c>CobolObject.RequireNonNull&lt;T&gt;</c> over <paramref name="receiver"/> of the object type
    /// <paramref name="type"/>: the one guard every instance dispatch goes through.</summary>
    private static Call RequireNonNull(EmitBuilder b, EmitExpr receiver, EmitType type) =>
        b.Call(new MethodInstance(RuntimeRefs.CobolObject.RequireNonNull, [type]), null, receiver);

    /// <summary>The object type an object reference <paramref name="target"/> holds, which a reference stored into it converts to (§2023:14.9.39.4 GR9, §2023:8.4.3.5.4).</summary>
    private static EmitType ObjectTypeOf(Place target) => CarrierTypes.Of(target.Item.Carrier);

    /// <summary>The explicit reference conversion of <paramref name="value"/> to the object type <paramref name="target"/> holds: total, since bind proved the conformance
    /// (§2023:14.8.3.3, §2023:14.9.39.3), and a reference conversion changes no object.</summary>
    private static EmitExpr AsObjectOf(EmitBuilder b, EmitExpr value, Place target) =>
        b.Convert(value, ObjectTypeOf(target), ConversionKind.Reference, isImplicit: false);
}
