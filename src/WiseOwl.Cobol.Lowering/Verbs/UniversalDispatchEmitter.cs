// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The activated half of the universal INVOKE (the object-oriented units family): a class half's <c>__CobolInvoke</c> override and the method descriptions it asks
/// the run-time relations of, as nodes. Its activating twin is <see cref="UniversalObjectEmitter"/>, which boxes each argument in its own canonical form; this half unboxes each box
/// into the formal's crossing form and re-boxes what the method stores, by the same descriptor-decided box forms: every box holds the
/// form in which the item crosses a method boundary (<see cref="OoSignatureNodes.CrossingType"/>), a group's its image or carrier (<see cref="UniversalGroupCarried"/>). One instance per
/// emitted type of a class's derivation.
/// </summary>
internal sealed class UniversalDispatchEmitter(EmitContext ctx, DerivationFrame frame, ModuleType self, MethodBoundary boundary, MethodCallNodes calls, BoundaryItemNodes items, MoveSendingNodes sending, OtherModules modules)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly EmitType NullableInvokeArg = new NullableType(RuntimeRefs.Types.CobolInvokeArg);
    private static readonly EmitType InvokeArgs = new ArrayType(RuntimeRefs.Types.CobolInvokeArg);
    private static readonly EmitType Description = RuntimeRefs.Types.ActivationDescription;
    private static readonly EmitType Capacities = new ArrayType(RuntimeRefs.Types.LiteralCapacity);
    private static readonly EmitType NullableProfile = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]);

    /// <summary>The class's <c>__CobolInvoke</c> override and the descriptions it reads: a switch over the names this type answers
    /// (<see cref="UniversalCasesOf"/>), keyed by each
    /// method's externalized name (<see cref="OoMethodSymbol.DispatchKey"/>), each section asking the methods of the name in the order §2023:9.3.6 inspects their classes. A name
    /// that is absent, or whose methods do not match, falls out of the switch into
    /// <c>base.__CobolInvoke</c>, the inherited class's search, and the CobolObject root raises EC-OO-METHOD (§2023:9.3.6 6); GR7 b)). Every argument of a universal INVOKE is passed
    /// by reference (§2023:14.9.23.3 SR6) and so is an exact match, so the first method that matches is the one resolution binds (<see cref="MethodRoster.Resolve"/>). Each case asks the run-time
    /// relations (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>) of the caller's <see cref="ActivationDescription"/>s and the
    /// method's, which are <c>static readonly</c> fields of the type (<see cref="CobolInvokeCase"/>). Box forms are canonical by description (never by either side's
    /// StoreAsImage): a string-carried item → string; a zoned numeric → its display image string (bridged by the FormatDisplay/StoreDisplay overload pair); another numeric → the
    /// native value; an object reference → the reference; a variable-length group → its carrier; a strong group with no image → its leaf vector. A type that answers no name
    /// declares no override.</summary>
    public ImmutableArray<EmitMember> CobolInvokeMembers(string cobolName, IReadOnlyList<OoMethodSymbol> roster)
    {
        var names = UniversalCasesOf(roster);
        if (names.Count == 0) return [];
        var cases = names.SelectMany(n => n.Methods.Select(m => (Method: m, Several: n.IsApart))).ToList();
        // the unit's builder, whose places (a numeric formal's profile) the conversions read
        var b = ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        // The method side's descriptions, declared once per type: the binder built them (OoMethodBinding.FormalDescriptions, by the one builder the caller's side is built by too).
        FieldDecl Described(int c, int i, ActivationDescription d) =>
            b.Stamp(new FieldDecl(CaseDescription(c, i), Description, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], ActivationDescriptionTree.Of(d)));
        for (int c = 0; c < cases.Count; c++)
        {
            var (method, several) = cases[c];
            var binding = method.Binding!;
            if (!several && binding.Formals.Any(f => f.ByValue)) continue;   // never a match (CobolInvokeCase), so never asked
            var described = FormalDescriptionsOf(method);
            for (int i = 0; i < binding.Formals.Count; i++)
                if (described[i] is { } fd) members.Add(Described(c, i, fd));
            if (binding.ReturningDescription is { } rd) members.Add(Described(c, -1, rd));
            if (several)
                members.Add(b.Stamp(new FieldDecl(CaseCapacities(c), Capacities, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [],
                    b.ArrayInit(RuntimeRefs.Types.LiteralCapacity, [.. binding.FormalCapacities!.Select(held => LiteralNodes.Capacity(b, held))]))));
        }
        // public override void __CobolInvoke(string __name, string __written, CobolInvokeArg[] __a, CobolInvokeArg? __ret): its body names the parameters as locals (Closures.Body)
        var name = b.NewLocal("__name", Str);
        var written = b.NewLocal("__written", Str);
        var args = b.NewLocal("__a", InvokeArgs);
        var ret = b.NewLocal("__ret", NullableInvokeArg);
        var next = b.NewLabel("__inherited");
        var sections = ImmutableArray.CreateBuilder<StringSwitchSection>();
        int asked = 0;
        foreach (var search in names)
        {
            var methods = search.Methods;
            var section = ImmutableArray.CreateBuilder<EmitStmt>();
            var searched = b.NewLabel($"__searched{asked}");
            for (int i = 0; i < methods.Count; i++, asked++)
            {
                // a method that does not match hands the search to the next one of the name, the last to the inherited class
                var otherwise = i < methods.Count - 1 ? b.NewLabel($"__next{asked}") : search.IsApart ? searched : next;
                var invocation = new UniversalInvocation(b, self, b.Load(b.LocalAt(args)), b.Load(b.LocalAt(ret)), otherwise);
                var arm = CobolInvokeCase(invocation, cobolName, methods[i], asked, search);
                if (methods.Count == 1) section.AddRange(arm);
                else section.Add(b.Block(arm));
                if (i < methods.Count - 1) section.Add(b.Label(otherwise));
                else if (search.IsApart)
                {
                    // every method the object's class can bind has been asked, so a typed invocation is searched for here again in the next step, or ends
                    section.Add(b.Label(searched));
                    section.Add(b.If(b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.CobolInvokeArg.Searched, null, b.Convert(b.Load(b.ThisAt(self)), RuntimeRefs.Types.CobolObject, ConversionKind.Reference),
                        b.Load(b.LocalAt(name)), b.Load(b.LocalAt(written)), b.Load(b.LocalAt(args)), b.Load(b.LocalAt(ret)))), b.Block(b.Goto(next))));
                    section.Add(b.Return(null));
                }
            }
            // The case label is the method's dispatch key: §2023:8.3.2.2 1) maps a universal INVOKE's method-name "to the externalized name of the method to be invoked", which is
            // the roster key the typed path resolves by, never the declared METHOD-ID word, which an AS phrase replaces.
            sections.Add(b.Stamp(new StringSwitchSection([b.Stamp(new ConstantCase(b.Constant(Str, search.Key)))], b.Block(section.ToImmutable()))));
        }
        var overridden = RuntimeRefs.CobolObject.__CobolInvoke;
        var body = ImmutableArray.Create<EmitStmt>(
            b.StringSwitch(b.Load(b.LocalAt(name)), sections.ToImmutable()),
            b.Label(next),
            // §2023:9.3.6 2)/4): a class that declares no method of this name, or whose method does not match the invocation, hands the search to the class it inherits from; the
            // CobolObject root is step 6), EC-OO-METHOD (§2023:14.9.23.4 GR7b).
            b.Do(b.BaseCall(self, overridden, b.Load(b.LocalAt(name)), b.Load(b.LocalAt(written)), b.Load(b.LocalAt(args)), b.Load(b.LocalAt(ret)))));
        members.Add(b.Stamp(new MethodDecl(overridden.Name,
            [
                b.Stamp(new ParameterDecl(name.Name, Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl(written.Name, Str, Nullability.Oblivious, null)),
                b.Stamp(new ParameterDecl(args.Name, InvokeArgs, Nullability.Oblivious, null)),
                b.Stamp(new ParameterDecl(ret.Name, RuntimeRefs.Types.CobolInvokeArg, Nullability.Nullable, null)),
            ], OoSignatureNodes.Void, Nullability.Oblivious, IsStatic: false, Visibility.Public, b.Block(Closures.Body([name, written, args, ret], body)), []))
            with { Slot = MethodSlot.Override, Overridden = overridden });
        if (ResolvesApartMember(b) is { } apart) members.Add(apart);
        return members.ToImmutable();
    }

    /// <summary>The methods the switch of the type being rendered asks, one list per name, each in the order §2023:9.3.6 inspects them: for a class's own type what the binder
    /// recorded (<see cref="OoClassSymbol.UniversalSearches"/>); for a copy of a superclass, whose objects' own type answers first, the methods that override nothing there.</summary>
    private IReadOnlyList<MethodSearchByName> UniversalCasesOf(IReadOnlyList<OoMethodSymbol> roster) =>
        frame.Position == 0 ? [.. frame.Stack.UniversalSearches.Where(s => s.Factory == frame.Factory)]
            : [.. roster.Where(m => !frame.Overrides(m)).Select(m => new MethodSearchByName(m.IsFactory, [m], ResultsHeld: true))];

    /// <summary>What every arm of one <c>__CobolInvoke</c> reads: its builder, the type, the invocation's arguments (<c>__a</c>) and receiving item (<c>__ret</c>), and the label
    /// after the switch, where a method that does not match hands the search to the inherited class.</summary>
    private sealed record UniversalInvocation(EmitBuilder B, ModuleType Self, EmitExpr Args, EmitExpr Ret, LabelRef Inherited)
    {
        public EmitExpr Arg(int i) => B.Load(B.ElementAt(Args, B.Constant(new PrimitiveType(Primitive.Int32), i)));
        public EmitExpr ArgDescription(int i) => B.Call(RuntimeRefs.CobolInvokeArg.get_Description, Arg(i));
        public EmitExpr ArgValue(int i) => B.Call(RuntimeRefs.CobolInvokeArg.get_Value, Arg(i));
        public EmitExpr Count => B.ArrayLength(Args);
        public EmitExpr RetDescription => B.Call(RuntimeRefs.CobolInvokeArg.get_Description, Ret);
        public EmitExpr Case(int c, int i) => B.Load(B.FieldAt(null, new FieldRef(Self, CaseDescription(c, i), Description, true)));
        public EmitExpr CaseCapacities(int c) => B.Load(B.FieldAt(null, new FieldRef(Self, UniversalDispatchEmitter.CaseCapacities(c), Capacities, true)));
        public EmitExpr Constant(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    }

    /// <summary>The descriptions the binder wrote for a method that has a case in the universal dispatch switch (<see cref="OoMethodBinding.FormalDescriptions"/>); a case with none is
    /// a bind defect, never a method without one.</summary>
    private static IReadOnlyList<ActivationDescription?> FormalDescriptionsOf(OoMethodSymbol m) =>
        m.Binding!.FormalDescriptions ?? throw new InvalidOperationException(
            $"UniversalDispatchEmitter: method '{m.Name}' has a universal dispatch case and no bound descriptions (BackendAnswers writes them)");

    /// <summary>The name of the <c>static readonly</c> description of case <paramref name="c"/>'s formal <paramref name="i"/> (−1: its returning item).</summary>
    private static string CaseDescription(int c, int i) => i < 0 ? $"__ad{c}_r" : $"__ad{c}_{i}";

    /// <summary>The name of the <c>static readonly</c> array of what case <paramref name="c"/>'s formals hold of a literal (<see cref="LiteralCapacity"/>).</summary>
    private static string CaseCapacities(int c) => $"__ac{c}";

    /// <summary>One method's arm of the universal dispatch switch, in the order §2023:14.9.23.4 GR7 prescribes.
    /// <para><b>GR7 b), does this method match?</b> §2023:9.3.6's match rules are conditions of METHOD resolution: rule 1 (an equal argument count, trailing OPTIONAL formals
    /// counting as equal; RETURNING present on both sides or neither), rule 3 for every argument (all BY REFERENCE, §2023:14.9.23.3 SR6, <see cref="ActivationMatch.Matches"/>: an
    /// OMITTED one needs an OPTIONAL formal, an object reference the 3 d) description or, for an ACTIVE-CLASS formal, an object of the class the method is invoked on; any other the
    /// same class, category and 3 e) clauses), and rules 6)/7) for the RETURNING items (<see cref="ActivationMatch.ReturningMatches"/>). A method that does not match is not bound:
    /// the arm leaves the switch for the inherited class's search, and when no class matches, §2023:9.3.6 6) sets EC-OO-METHOD.</para>
    /// <para><b>GR7 c), the bound method's conformance.</b> "neither a formal parameter nor the returning item in the invoked method shall be described with the ANY LENGTH clause,
    /// and the rules for conformance specified in 14.8.2 … and 14.8.3 … apply", <see cref="ArgumentConformance.ParameterViolation"/> and
    /// <see cref="ReturningConformance.ReturningViolation"/>, raised as EC-OO-UNIVERSAL; the ANY LENGTH ban, a ban on the method's description
    /// rather than a relation of a pair, is an unconditional stop for such a method (the typed INVOKE path asks the same two relations at compile time, and the ban does not
    /// govern it). The runtime's <see cref="WiseOwl.Cobol.Runtime.Control.UniversalInvocation.Binds"/> asks both, by the edition of the element that contains the INVOKE.</para>
    /// <para>A group formal whose argument has another shape the relations admitted, a smaller formal (§2023:14.8.2.2 rule 1's prefix) or a fixed / variable-length pair
    /// (§2023:8.5.1.12), is carried by <see cref="UniversalGroupCarrier"/>, which the RETURNING delivery uses too.</para>
    /// <para>An arm of a search over several CLR members serves typed invocations too (<see cref="UniversalObjectEmitter.EmitInvokeByName"/>; <see cref="WiseOwl.Cobol.Runtime.Control.UniversalInvocation.BindsOneOfSeveral"/>), which can pass an
    /// argument by content or by value, meet an ANY LENGTH item, and receive the result by a MOVE.</para></summary>
    private ImmutableArray<EmitStmt> CobolInvokeCase(UniversalInvocation u, string cobolName, OoMethodSymbol m, int c, MethodSearchByName search)
    {
        bool several = search.IsApart;
        var b = u.B;
        var formalsList = m.Binding!.Formals;
        var returning = m.Binding!.Returning;
        int formals = formalsList.Count;
        var arm = ImmutableArray.CreateBuilder<EmitStmt>();
        string what = $"INVOKE '{cobolName}' '{m.Name}'";
        var enabledInMethod = b.Constant(Bool, m.Checking.OoUniversalChecking);
        // §2023:9.3.6 match rule 3 a): every argument of a universal invocation is BY REFERENCE (§2023:14.9.23.3 SR6), and "for each parameter of the invocation that is passed by
        // reference there shall be a corresponding parameter in the invoked method that is specified with the BY REFERENCE phrase", a method with a BY VALUE formal never matches
        // one, so the search continues upward and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6).
        // An invocation written in COBOL-2002 binds the method by its name (§2002:9.3.5) and owes it the §2002:14.7 conformance instead, so UniversalInvocation asks whose rule it is.
        ImmutableArray<EmitStmt> MatchesNone(string why, string reason) =>
            [b.Do(b.Call(RuntimeRefs.UniversalInvocation.MatchesNone, null, enabledInMethod, b.Constant(Str, $"{what}: {reason}"))), b.Commented(b.Goto(u.Inherited), why)];
        if (!several && formalsList.Any(f => f.ByValue))
            return MatchesNone("a BY VALUE formal: not a §2023:9.3.6 match for a universal (all BY REFERENCE) invocation — the search continues upward",
                "a formal parameter is specified BY VALUE and a universal invocation passes every argument by reference (ISO §2002:14.8.22.2 SR5a, SR6; §2002:14.8.22.3 GR7c)");
        // A formal or returning item with no universal crossing form (a Tier-C group) can match no argument: the binder refuses every such argument (COBOL0866), so no description
        // of the caller's can be its.
        var described = FormalDescriptionsOf(m);
        var returningDescription = m.Binding!.ReturningDescription;
        if (described.Any(d => d is null) || returning is not null && returningDescription is null)
            return MatchesNone("a formal or returning item with no universal crossing form matches no invocation",
                "a formal parameter or the returning item has no universal crossing form, so no argument conforms to it (ISO §2002:14.8.22.3 GR7c)");
        // §2023:14.8.2.1 and §2023:9.3.6 match rule 1: fewer arguments than formals is an EQUAL number when every formal to the right of the last argument is OPTIONAL, so the
        // least admissible count is one past the last NON-optional formal.
        int minArgs = formalsList.FindLastIndex(f => !f.Optional) + 1;
        arm.Add(b.Commented(b.If(b.Unary(UnaryOp.Not, b.Call(several ? RuntimeRefs.UniversalInvocation.BindsOneOfSeveral : RuntimeRefs.UniversalInvocation.Binds, null,
                [
                    b.Convert(b.Load(b.ThisAt(u.Self)), RuntimeRefs.Types.CobolObject, ConversionKind.Reference),
                    b.Constant(Str, what), enabledInMethod, u.Args, u.Ret, b.ArrayInit(Description, [.. Enumerable.Range(0, formals).Select(i => u.Case(c, i))]),
                    returning is null ? b.Constant(new NullableType(Description), null) : u.Case(c, -1),
                    .. several ? [u.CaseCapacities(c)] : ImmutableArray<EmitExpr>.Empty,
                ])), b.Block(b.Goto(u.Inherited))),
            "§2023:14.9.23.4 GR7 b), c) — not bound: the search continues upward"));
        // An ANY LENGTH formal or returning item stops every invocation in Binds: no activation of the method is made, whose ANY LENGTH signature takes lengths a box cannot supply.
        if (!several && (formalsList.Any(f => f.Item.IsAnyLength) || returning is { IsAnyLength: true }))
        {
            arm.Add(b.Return(null));
            return arm.ToImmutable();
        }
        // Each formal's carrier is a view over its argument's box, and the box is the argument's storage (ISO §2023:14.2.3 GR8): every argument of a universal invocation is BY
        // REFERENCE (§2023:14.9.23.3 SR6), the caller's box reads and writes the argument itself (CobolInvokeArg's live accessors), and this view converts between the box's
        // canonical form and the formal's crossing form on every access, so a store through the formal is a store to the argument at once, and an area formal is laid over the
        // argument's own cell (__a[i].Area).
        var callArgs = ImmutableArray.CreateBuilder<EmitExpr>();
        for (int i = 0; i < formals; i++)
        {
            var fi = formalsList[i].Item;
            var omitted = b.NewLocal($"__o{i}", Bool);
            EmitExpr argOmitted = b.Call(RuntimeRefs.CobolInvokeArg.get_Omitted, u.Arg(i));
            arm.Add(b.Commented(b.LocalDecl(omitted, i < minArgs ? argOmitted : b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.LessOrEqual, u.Count, u.Constant(i)), argOmitted)),
                "§2023:14.9.23.4 GR9"));
            var crossing = OoSignatureNodes.FormalCrossingType(fi);
            // An invocation by name can hand an alphanumeric elementary formal a group (§2002:14.7.1.1: "that argument or the formal parameter ... shall be an alphanumeric group item or
            // an elementary item of category alphanumeric, and the formal parameter shall be described with the same number or a smaller number of bytes as the corresponding
            // argument"): it sees the argument's leading positions and stores back over only those (§2023:14.2.3 GR8's shared storage area), the fixed-image carrier a smaller
            // group formal takes. A §2023:9.3.6 match hands it an argument of its own length, which the same carrier sees whole.
            bool? carried = UniversalGroupCarried(fi) ?? (AcceptsGroupArgumentByName(fi) ? false : null);
            var carrier = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [crossing]);
            var view = b.NewLocal($"__p{i}", carrier);
            var overArgument = carried is false ? b.Call(RuntimeRefs.UniversalGroupCarrier.FixedView, null, u.Arg(i), u.Case(c, i))
                : carried is null && EmitTypeText.Is(crossing, Primitive.String) ? b.Call(RuntimeRefs.CobolInvokeArg.CharacterView, u.Arg(i))
                : ViewOverBox(carried is true);
            if (several)
                overArgument = b.Conditional(b.Call(RuntimeRefs.CobolInvokeArg.get_IsSent, u.Arg(i)),
                    b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, ActivationCrossing.LeafCarried(fi) ? UniversalUnbox(b, fi, u.ArgValue(i))
                        : boundary.Landed(b, fi, b.Call(RuntimeRefs.CobolInvokeArg.Landed, u.Arg(i), items.LandingItem(b, fi)))),
                    overArgument);
            arm.Add(b.LocalDecl(view, b.Conditional(b.Load(b.LocalAt(omitted)), b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Default(crossing)), overArgument)));
            callArgs.Add(b.Load(b.LocalAt(view)));
            callArgs.Add(b.Conditional(b.Load(b.LocalAt(omitted)), b.Constant(new NullableType(RuntimeRefs.Types.CellPointer), null), b.Call(RuntimeRefs.CobolInvokeArg.get_Area, u.Arg(i))));
            callArgs.Add(b.Load(b.LocalAt(omitted)));

            // A view over the whole box. A variable-length group formal's is a view over storage (ManagedPointer.OverStorage): the method's fresh area hands it the receiving references
            // made through the formal (__r), so a store past the capacity of the argument's dynamic-capacity table creates the occurrence whatever content it stored (§2023:8.5.1.9.3).
            EmitExpr ViewOverBox(bool variable)
            {
                var (written, received) = CarrierView.Parameters(b, crossing);
                var unbox = variable ? b.Call(RuntimeRefs.UniversalGroupCarrier.VariableCarrier, null, u.ArgValue(i), u.ArgDescription(i), u.Case(c, i)) : UniversalUnbox(b, fi, u.ArgValue(i));
                var rebox = variable ? b.Call(RuntimeRefs.UniversalGroupCarrier.WriteBackVariable, null, u.ArgValue(i), u.ArgDescription(i), u.Case(c, i), written, received)
                    : ObjectNodes.ToObject(b, written);
                return CarrierView.Over(b, crossing, unbox, b.Do(b.Call(RuntimeRefs.CobolInvokeArg.set_Value, u.Arg(i), rebox)), overStorage: variable);
            }
        }
        if (OoSignatureNodes.ReturnsAnyLength(m)) callArgs.Add(b.Call(RuntimeRefs.CobolInvokeArg.get_Length, u.Ret));
        // a universal INVOKE delivers into a declared item, which has its own count, and asks nothing
        if (OoSignatureNodes.TakesResultLength(m)) callArgs.Add(several ? b.Call(RuntimeRefs.CobolInvokeArg.get_Asked, u.Ret) : OoSignatureNodes.NoQuestion(b));
        if (m.TakesInvocation) callArgs.Add(OoSignatureNodes.NoInvocation(b));   // bound here
        // The method on this object: by C# dispatch of its name, which runs the object's override, or its own body where another method of the name stands above it.
        // A copy, and a class for its own method, asks what the type itself declares.
        var definition = frame.Position == 0 && !ReferenceEquals(frame.Stack, m.Owner) ? OoSignatureNodes.MethodRefOf(DerivationFrame.DeclaringTypeOf(frame.Stack, m), m.ClrName, m) : OoSignatureNodes.MethodRefOf(u.Self, m.ClrName, m);
        var call = frame.Position == 0 && (search.Containing is not null || !ReferenceEquals(frame.Stack.SelfCallReach(0, m.Slot), m))
            ? calls.SuperCall(b, u.Self, m, definition, entry: false, callArgs.ToImmutable())
            : modules.Linked(b, b.Call(definition, b.Load(b.ThisAt(u.Self)), callArgs.ToImmutable()), m.DisplayName);
        if (returning is null) arm.Add(b.Do(call));
        else
        {
            var result = b.NewLocal("__rv", call.Type);
            arm.Add(b.LocalDecl(result, call));
            var reboxed = ObjectNodes.ToObject(b, b.Load(b.LocalAt(result)));
            // GR8 delivery in the receiving item's form
            if (several) arm.Add(DeliveredResult(b, u.Ret, reboxed, u.Case(c, -1), returning));
            else arm.Add(b.Do(b.Call(RuntimeRefs.CobolInvokeArg.set_Value, u.Ret, UniversalGroupCarried(returning) is not null
                ? b.Call(RuntimeRefs.UniversalGroupCarrier.Deliver, null, reboxed, u.RetDescription, u.Case(c, -1))
                : reboxed)));
        }
        arm.Add(b.Return(null));
        return arm.ToImmutable();
    }

    /// <summary>The callee-side unbox: the box <paramref name="box"/> as a value in the formal's own crossing form (<see cref="OoSignatureNodes.FormalCrossingType"/>).</summary>
    private static EmitExpr UniversalUnbox(EmitBuilder b, DataItem item, EmitExpr box)
    {
        // The variable-length carrier boxes and unboxes verbatim: it is already the crossing form, and its descriptor (V:…) is what the GR7c check compares.
        if (OoSignatureNodes.VarGroupCarried(item)) return ObjectNodes.FromObject(b, box, RuntimeRefs.Types.CobolVarGroup);
        // A strong group's leaf vector: the relations admit only an argument of the same type, which the caller boxes as the same vector (UniversalRead).
        if (ActivationCrossing.LeafCarried(item)) return ObjectNodes.FromObject(b, box, new ArrayType(ObjectNodes.NullableObject));
        // An ACTIVE-CLASS formal crosses as the universal type (OoSignatureNodes.FormalCrossingType); an object reference as its own type.
        if (OoSignatureNodes.IsActiveClassFormal(item)) return ObjectNodes.FromObject(b, box, new NullableType(RuntimeRefs.Types.CobolObject));
        return ObjectNodes.FromObject(b, box, OoSignatureNodes.CrossingType(item));
    }

    /// <summary>The bound method's result, in its box form <paramref name="result"/>, handed to the invocation's returning item (<see cref="CobolInvokeArg.Deliver"/>) with what the MOVE
    /// to an item of another description reads of its sender: a numeric item's profile, a numeric-edited one's de-edit.</summary>
    private EmitStmt DeliveredResult(EmitBuilder b, EmitExpr receiver, EmitExpr result, EmitExpr description, DataItem returning) =>
        b.Do(b.Call(RuntimeRefs.CobolInvokeArg.Deliver, receiver, result, description,
            returning is { IsGroup: false, Pic: { Category: PicCategory.Numeric } pic }
                ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), NumProfileTree.Of(pic, ctx.SignEncoding)) : b.Constant(NullableProfile, null),
            sending.DeEditOfSender(returning) ?? b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [Str, RuntimeRefs.Types.CobolDec]), null)));

    /// <summary>The class's <c>__ResolvesApart</c> override: the names, and the unqualified SUPERs of its superclasses, whose search an object of it makes itself
    /// (<see cref="OoClassSymbol.SearchedApart"/>); null when it answers as the class it is derived from does.</summary>
    private MethodDecl? ResolvesApartMember(EmitBuilder b)
    {
        if (frame.Position != 0 || frame.Stack.SearchedApart(frame.Factory).ToList() is not { Count: > 0 } answers) return null;
        var overridden = RuntimeRefs.CobolObject.__ResolvesApart;
        var name = b.NewLocal("__name", Str);
        var body = ImmutableArray.Create<EmitStmt>(
            b.StringSwitch(b.Load(b.LocalAt(name)), [.. answers.GroupBy(a => a.Apart).Select(same =>
                b.Stamp(new StringSwitchSection([.. same.Select(a => b.Stamp(new ConstantCase(b.Constant(Str, a.Key))))], b.Block(b.Return(b.Constant(Bool, same.Key))))))]),
            b.Return(b.BaseCall(self, overridden, b.Load(b.LocalAt(name)))));
        return b.Stamp(new MethodDecl(overridden.Name, [b.Stamp(new ParameterDecl(name.Name, Str, Nullability.Oblivious, null))], Bool, Nullability.Oblivious, IsStatic: false,
            Visibility.Public, b.Block(Closures.Body([name], body)), [])) with { Slot = MethodSlot.Override, Overridden = overridden };
    }

    /// <summary>Whether <paramref name="item"/> is an elementary formal opposite which §2002:14.7.1.1 admits an alphanumeric group argument: an item of
    /// category alphanumeric (§2002:14.7.1.1: "an elementary item of category alphanumeric"), the JUSTIFIED clause included
    /// (it governs only what a MOVE stores into the formal, never which of the argument's positions the formal shares) with
    /// no editing (alphanumeric-edited is another category) and no ANY LENGTH and no DYNAMIC LENGTH (that formal's length is the argument's, so it
    /// shares the whole image and the plain unbox and re-box are already exact).</summary>
    private static bool AcceptsGroupArgumentByName(DataItem item) =>
        !item.IsGroup && item.Pic is { Category: PicCategory.Alphanumeric, EditMask: null } && !item.IsAnyLength && !item.IsDynamicLength
        && ActivationCrossing.StringCarried(item);

    /// <summary>Whether a group formal or returning item crosses through <see cref="UniversalGroupCarrier"/>: true for
    /// a VARIABLE-length group, false for a FIXED-length alphanumeric group (the two shapes §2023:14.8.2.2 / §2023:8.5.1.12 pair
    /// with an argument of another shape), null for every other item, whose argument the relations admit only in its own
    /// shape and form.</summary>
    private static bool? UniversalGroupCarried(DataItem item) =>
        item.IsPlainGroup && !StrongTypeModel.IsStrongGroup(item)
            ? OoSignatureNodes.VarGroupCarried(item) ? true : item.IsImageCapable ? false : null
            : null;
}
