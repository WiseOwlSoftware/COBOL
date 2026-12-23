// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ACTIVATED HALF OF THE UNIVERSAL INVOKE (D10/D-U2/D-U4; the object-oriented units family): a class half's <c>__CobolInvoke</c> override and the method descriptions it asks
/// the run-time relations of, as nodes. Its activating twin is <see cref="EmitUniversalInvoke"/>, which boxes each argument in its own canonical form; this half unboxes each box
/// into the formal's crossing form and re-boxes what the method stores, by the same descriptor-decided box forms (<see cref="OoUnivImageBridged"/>,
/// <see cref="OoUnivNativeBoxOverImage"/>, <see cref="OoUnivGroupCarried"/>).
/// </summary>
internal sealed partial class OoEmitter
{
    private static readonly EmitType Description = RuntimeRefs.Types.ActivationDescription;
    private static readonly EmitType InvokeArgs = new ArrayType(RuntimeRefs.Types.CobolInvokeArg);
    private static readonly EmitType NullableInvokeArg = new NullableType(RuntimeRefs.Types.CobolInvokeArg);
    private static readonly EmitType NullableText = new NullableType(Str);

    /// <summary>The class's <c>__CobolInvoke</c> override and the descriptions it reads (D10/D-U2/D-U4): a switch over the names this type answers
    /// (<see cref="UniversalCasesOf"/>), keyed by each
    /// method's EXTERNALIZED name (<see cref="OoMethodSymbol.DispatchKey"/>), each section asking the methods of the name in the order §2023:9.3.6 inspects their classes. A name
    /// that is absent, or whose methods do not MATCH, falls out of the switch into
    /// <c>base.__CobolInvoke</c>, the inherited class's search, and the CobolObject root raises EC-OO-METHOD (§2023:9.3.6 6); GR7 b)). Every argument of a universal INVOKE is passed
    /// by reference (§2023:14.9.23.3 SR6) and so is an exact match, so the first method that matches is the one resolution binds (<see cref="MethodRoster.Resolve"/>). Each case asks the run-time
    /// relations (<see cref="ActivationMatch"/>, <see cref="ArgumentConformance"/>, <see cref="ReturningConformance"/>) of the caller's <see cref="ActivationDescription"/>s and the
    /// method's, which are <c>static readonly</c> fields of the type (<see cref="CobolInvokeCase"/>). Box forms are CANONICAL BY DESCRIPTION (D-U6a — never by either side's
    /// StoreAsImage): a string-carried item → string; a zoned numeric → its display IMAGE string (bridged by the FormatDisplay/StoreDisplay overload pair); another numeric → the
    /// native value; an object reference → the reference; a variable-length group → its carrier; a strong group with no image → its leaf vector. A type that answers no name
    /// declares no override.</summary>
    private ImmutableArray<EmitMember> CobolInvokeMembers(ModuleType self, string cobolName, IReadOnlyList<OoMethodSymbol> roster)
    {
        var names = UniversalCasesOf(roster);
        if (names.Count == 0) return [];
        var cases = names.SelectMany(n => n).ToList();
        // the unit's builder, whose places (a numeric formal's profile) the conversions read
        var b = Ctx.Tree!.Builder;
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        // The method side's descriptions, declared once per type: the binder built them (OoMethodBinding.FormalDescriptions, by the ONE builder the caller's side is built by too).
        FieldDecl Described(int c, int i, ActivationDescription d) =>
            b.Stamp(new FieldDecl(CaseDescription(c, i), Description, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], ActivationDescriptionTree.Of(d)));
        for (int c = 0; c < cases.Count; c++)
        {
            var binding = cases[c].Binding!;
            if (binding.Formals.Any(f => f.ByValue)) continue;   // never a match (CobolInvokeCase), so never asked
            var described = FormalDescriptionsOf(cases[c]);
            for (int i = 0; i < binding.Formals.Count; i++)
                if (described[i] is { } fd) members.Add(Described(c, i, fd));
            if (binding.ReturningDescription is { } rd) members.Add(Described(c, -1, rd));
        }
        // public override void __CobolInvoke(string __name, string __written, CobolInvokeArg[] __a, CobolInvokeArg? __ret): its body reads the parameters as locals (Closures.Body captures the
        // arguments the formals' views read)
        var name = b.NewLocal("__name", Str);
        var written = b.NewLocal("__written", Str);
        var args = b.NewLocal("__a", InvokeArgs);
        var ret = b.NewLocal("__ret", NullableInvokeArg);
        var next = b.NewLabel("__inherited");
        var sections = ImmutableArray.CreateBuilder<StringSwitchSection>();
        int asked = 0;
        foreach (var methods in names)
        {
            var section = ImmutableArray.CreateBuilder<EmitStmt>();
            for (int i = 0; i < methods.Count; i++, asked++)
            {
                // a method that does not match hands the search to the next one of the name, the last to the inherited class
                var otherwise = i == methods.Count - 1 ? next : b.NewLabel($"__next{asked}");
                var invocation = new UniversalInvocation(b, self, b.Load(b.LocalAt(args)), b.Load(b.LocalAt(ret)), otherwise);
                var arm = CobolInvokeCase(invocation, cobolName, methods[i], asked);
                if (methods.Count == 1) section.AddRange(arm);
                else section.Add(b.Block(arm));
                if (i < methods.Count - 1) section.Add(b.Label(otherwise));
            }
            // ⛔ THE CASE LABEL IS THE METHOD'S DISPATCH KEY: §2023:8.3.2.2 1) maps a universal INVOKE's method-name "to the externalized name of the method to be invoked", which is
            // the roster key the TYPED path resolves by — never the declared METHOD-ID word, which an AS phrase replaces.
            sections.Add(b.Stamp(new StringSwitchSection([b.Stamp(new ConstantCase(b.Constant(Str, methods[0].DispatchKey)))], b.Block(section.ToImmutable()))));
        }
        var overridden = RuntimeRefs.CobolObject.__CobolInvoke;
        var body = ImmutableArray.Create<EmitStmt>(
            b.StringSwitch(b.Load(b.LocalAt(name)), sections.ToImmutable()),
            b.Label(next),
            // §2023:9.3.6 2)/4): a class that declares no method of this name, or whose method does not MATCH the invocation, hands the search to the class it inherits from; the
            // CobolObject root is step 6) — EC-OO-METHOD (§2023:14.9.23.4 GR7b).
            b.Do(b.BaseCall(self, overridden, b.Load(b.LocalAt(name)), b.Load(b.LocalAt(written)), b.Load(b.LocalAt(args)), b.Load(b.LocalAt(ret)))));
        members.Add(b.Stamp(new MethodDecl(overridden.Name,
            [
                b.Stamp(new ParameterDecl(name.Name, Str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl(written.Name, Str, Nullability.Oblivious, null)),
                b.Stamp(new ParameterDecl(args.Name, InvokeArgs, Nullability.Oblivious, null)),
                b.Stamp(new ParameterDecl(ret.Name, RuntimeRefs.Types.CobolInvokeArg, Nullability.Nullable, null)),
            ], OoSignatureNodes.Void, Nullability.Oblivious, IsStatic: false, Visibility.Public, b.Block(Closures.Body(b, [name, written, args, ret], body)), []))
            with { Slot = MethodSlot.Override, Overridden = overridden });
        return members.ToImmutable();
    }

    /// <summary>The methods the switch of the type being rendered asks, one list per name, each in the order §2023:9.3.6 inspects them: for a class's own type what the binder
    /// recorded (<see cref="OoClassSymbol.UniversalSearches"/>); for a copy of a superclass, whose objects' own type answers first, the methods that override nothing there.</summary>
    private IReadOnlyList<IReadOnlyList<OoMethodSymbol>> UniversalCasesOf(IReadOnlyList<OoMethodSymbol> roster) =>
        _frame is { Position: 0 } f ? [.. f.Stack.UniversalSearches.Where(s => s.Factory == f.Factory).Select(s => s.Methods)]
            : [.. roster.Where(m => !Overrides(m)).Select(m => (IReadOnlyList<OoMethodSymbol>)[m])];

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
        public EmitExpr Constant(int value) => B.Constant(new PrimitiveType(Primitive.Int32), value);
    }

    /// <summary>The descriptions the binder wrote for a method that has a case in the universal dispatch switch (<see cref="OoMethodBinding.FormalDescriptions"/>); a case with none is
    /// a bind defect, never a method without one.</summary>
    private static IReadOnlyList<ActivationDescription?> FormalDescriptionsOf(OoMethodSymbol m) =>
        m.Binding!.FormalDescriptions ?? throw new InvalidOperationException(
            $"OoEmitter: method '{m.Name}' has a universal dispatch case and no bound descriptions (BackendAnswers writes them)");

    /// <summary>The name of the <c>static readonly</c> description of case <paramref name="c"/>'s formal <paramref name="i"/> (−1: its returning item).</summary>
    private static string CaseDescription(int c, int i) => i < 0 ? $"__ad{c}_r" : $"__ad{c}_{i}";

    /// <summary>One method's arm of the universal dispatch switch, in the order §2023:14.9.23.4 GR7 prescribes.
    /// <para><b>GR7 b) — does this method MATCH?</b> §2023:9.3.6's match rules are conditions of METHOD RESOLUTION: rule 1 (an equal argument count, trailing OPTIONAL formals
    /// counting as equal; RETURNING present on both sides or neither), rule 3 for every argument (all BY REFERENCE, §2023:14.9.23.3 SR6 — <see cref="ActivationMatch.Matches"/>: an
    /// OMITTED one needs an OPTIONAL formal, an object reference the 3 d) description or, for an ACTIVE-CLASS formal, an object of the class the method is invoked on; any other the
    /// same class, category and 3 e) clauses), and rules 6)/7) for the RETURNING items (<see cref="ActivationMatch.ReturningMatches"/>). A method that does not match is not bound:
    /// the arm leaves the switch for the inherited class's search, and when no class matches, §2023:9.3.6 6) sets EC-OO-METHOD.</para>
    /// <para><b>GR7 c) — the bound method's conformance.</b> "neither a formal parameter nor the returning item in the invoked method shall be described with the ANY LENGTH clause,
    /// and the rules for conformance specified in 14.8.2 … and 14.8.3 … apply" — <see cref="ArgumentConformance.ParameterViolation"/> and
    /// <see cref="ReturningConformance.ReturningViolation"/>, raised as EC-OO-UNIVERSAL through <see cref="UniversalStop"/>; the ANY LENGTH ban, a ban on the METHOD's description
    /// rather than a relation of a pair, is this arm's unconditional stop for such a method (the typed lane asks the same two relations at compile time, and the ban does not
    /// govern it).</para>
    /// <para>A GROUP formal whose argument has another shape the relations admitted — a smaller formal (§2023:14.8.2.2 rule 1's prefix) or a fixed / variable-length pair
    /// (§2023:8.5.1.12) — is carried by <see cref="UniversalGroupCarrier"/>, which the RETURNING delivery uses too.</para></summary>
    private ImmutableArray<EmitStmt> CobolInvokeCase(UniversalInvocation u, string cobolName, OoMethodSymbol m, int c)
    {
        var b = u.B;
        var formalsList = m.Binding!.Formals;
        var returning = m.Binding!.Returning;
        int formals = formalsList.Count;
        var arm = ImmutableArray.CreateBuilder<EmitStmt>();
        EmitStmt Inherited(string why) => b.Commented(b.Goto(u.Inherited), why);
        // §2023:9.3.6 match rule 3 a): every argument of a universal invocation is BY REFERENCE (§2023:14.9.23.3 SR6), and "for each parameter of the invocation that is passed by
        // reference there shall be a corresponding parameter in the invoked method that is specified with the BY REFERENCE phrase" — a method with a BY VALUE formal never matches
        // one, so the search continues upward and ends in EC-OO-METHOD (§2023:9.3.6 resolution step 6).
        // ⛔ COBOL-2002 BINDS BY THE METHOD-NAME ALONE (DialectBehavior.MethodResolutionBySignatureMatch): §2002:9.3.5 binds "a method with the method-name specified in the
        // invocation" found in the class, so no §2023:9.3.6 MATCH is asked and no arm leaves for the inherited search; every pairing the match would have refused is instead a
        // violation of the §2002:14.7 conformance the bound method owes (§2002:14.8.22.3 GR7c: EC-OO-UNIVERSAL).
        bool byName = !DialectBehaviors.IsActive(DialectBehavior.MethodResolutionBySignatureMatch, Ctx.Data.DialectLevel);
        if (formalsList.Any(f => f.ByValue))
        {
            if (!byName) return [Inherited("a BY VALUE formal: not a §2023:9.3.6 match for a universal (all BY REFERENCE) invocation — the search continues upward")];
            return [.. UniversalThrow(b, m, b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}': a formal parameter is specified BY VALUE and a universal invocation passes "
                + "every argument by reference (ISO §2002:14.8.22.2 SR5a, SR6; §2002:14.8.22.3 GR7c)"))];
        }
        // A formal or returning item with no universal crossing form (a Tier-C group) can match no argument: the binder refuses every such argument (COBOL0866), so no description
        // of the caller's can be its.
        var described = FormalDescriptionsOf(m);
        var returningDescription = m.Binding!.ReturningDescription;
        if (described.Any(d => d is null) || returning is not null && returningDescription is null)
        {
            if (!byName) return [Inherited("a formal or returning item with no universal crossing form matches no invocation")];
            return [.. UniversalThrow(b, m, b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}': a formal parameter or the returning item has no universal crossing form, "
                + "so no argument conforms to it (ISO §2002:14.8.22.3 GR7c)"))];
        }
        // §2023:14.8.2.1 and §2023:9.3.6 match rule 1: fewer arguments than formals is an EQUAL number when every formal to the right of the last argument is OPTIONAL — so the
        // least admissible count is one past the last NON-optional formal.
        int minArgs = formalsList.FindLastIndex(f => !f.Optional) + 1;
        EmitExpr ArityDiffers() => minArgs == formals
            ? b.Binary(BinaryOp.NotEqual, u.Count, u.Constant(formals))
            : b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Less, u.Count, u.Constant(minArgs)), b.Binary(BinaryOp.Greater, u.Count, u.Constant(formals)));
        EmitExpr ReturningDiffers() => b.IsNull(u.Ret, negated: returning is null);
        // A position past the supplied arguments is a trailing omission (§2023:14.9.23.4 GR9); the arity term has already proved every such formal OPTIONAL.
        EmitExpr Supplied(int i, EmitExpr term) => i < minArgs ? term : b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Greater, u.Count, u.Constant(i)), term);
        if (!byName)
        {
            var noMatch = new List<EmitExpr> { ArityDiffers(), ReturningDiffers() };
            for (int i = 0; i < formals; i++)
                noMatch.Add(Supplied(i, b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.ActivationMatch.Matches, null, u.ArgDescription(i), u.ArgValue(i), u.Case(c, i),
                    b.Convert(b.Load(b.ThisAt(u.Self)), RuntimeRefs.Types.CobolObject, ConversionKind.Reference)))));
            if (returning is not null)
                noMatch.Add(b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.ActivationMatch.ReturningMatches, null, u.RetDescription, u.Case(c, -1))));
            arm.Add(b.Commented(b.If(b.Logical(LogicalOp.OrElse, [.. noMatch]), b.Block(b.Goto(u.Inherited))), "not a §2023:9.3.6 match — the search continues upward"));
        }
        // GR7 c): the bound method's conformance — §2023:14.8.2 per argument, §2023:14.8.3 for the returning item. The by-name relation is §2002:14.7.1's by definition; the match
        // arm cites its edition's chapter.
        var clauses = b.Load(b.FieldAt(null, ConformanceField(ConformanceChapter.Of(EditionInfo.Of(Ctx.Data.DialectLevel)).Field)));
        var violations = new List<EmitExpr>();
        if (byName)
        {
            // The by-name arm asks no match: the arity and returning-presence terms are the first violations (§2002:14.7.1 "The number of arguments ... shall be equal"; §2002:14.7.2
            // "A returning item shall be specified ... if and only if"), and each argument's relation is §2002:14.7.1's whole (ArgumentConformance.NameBoundParameterViolation).
            EmitExpr Violation(EmitExpr when, string text) => b.Conditional(when, b.Constant(Str, text), b.Constant(NullableText, null));
            violations.Add(Violation(ArityDiffers(), "the invocation's number of arguments differs from the method's number of formal parameters "
                + $"({formals}{(minArgs == formals ? "" : $", {minArgs} without the trailing OPTIONAL ones")}) (ISO §2002:14.7.1)"));
            violations.Add(Violation(ReturningDiffers(), "a returning item is specified for the invocation if and only if the method has one (ISO §2002:14.7.2)"));
        }
        for (int i = 0; i < formals; i++)
        {
            EmitExpr relation = byName
                ? b.Call(RuntimeRefs.ArgumentConformance.NameBoundParameterViolation, null, u.ArgDescription(i), u.Case(c, i))
                : b.Call(RuntimeRefs.ArgumentConformance.ParameterViolation, null, u.ArgDescription(i), u.Case(c, i), clauses);
            violations.Add(i < minArgs ? relation : b.Conditional(b.Binary(BinaryOp.LessOrEqual, u.Count, u.Constant(i)), b.Constant(NullableText, null), relation));
        }
        if (returning is not null)
            violations.Add(b.Call(RuntimeRefs.ReturningConformance.ReturningViolation, null, u.RetDescription, u.Case(c, -1), clauses));
        if (violations.Count > 0)
        {
            // string? __viol = v0 ?? v1 ?? …, C#'s right-associative chain
            var chain = violations[^1];
            for (int i = violations.Count - 2; i >= 0; i--) chain = b.Coalesce(violations[i], chain);
            var violation = b.NewLocal("__viol", NullableText);
            arm.Add(b.LocalDecl(violation, chain));
            var detail = b.Concat(b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}': "), b.Load(b.LocalAt(violation)),
                b.Constant(Str, byName ? " (ISO §2002:14.8.22.3 GR7c)" : " (ISO §2023:14.9.23.4 GR7c)"));
            arm.Add(UniversalStop(b, m, b.IsNull(b.Load(b.LocalAt(violation)), negated: true), detail));
        }
        var enabledInMethod = b.Constant(Bool, m.Checking.OoUniversalChecking);
        // ⛔ AN ACTIVE-CLASS RETURNING ITEM IS SENT AS A UNIVERSAL OBJECT REFERENCE (§2023:14.8.3.3 rule 2 b) 4.): the invoking reference is universal, so the item conforms only to
        // a universal receiving item. Its own check, not a __viol term: unchecked, the invocation proceeds and the delivery's class narrowing is the floor.
        if (returning is not null && returningDescription is { ObjectKind: ObjectReferenceKind.ActiveClass })
            arm.Add(b.Do(b.Call(RuntimeRefs.CobolObject.CheckActiveClassReturning, null, enabledInMethod, b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}'"), u.RetDescription,
                u.Case(c, -1))));
        // ⛔ AN ACTIVE-CLASS FORMAL IS HANDED ITS ARGUMENT BY A UNIVERSAL INVOCATION (§2023:14.8.2.3.2 rule 4): the invoking reference is neither SELF, SUPER, ACTIVE-CLASS nor an
        // object-class-name, so the argument cannot conform. The returning item's twin — its own check, not a __viol term: unchecked, the invocation proceeds (the match,
        // §2023:9.3.6 3 d) 4./5., already required an object of the class the method runs on). A trailing OMITTED position has no argument to ask.
        for (int i = 0; i < formals; i++)
            if (described[i] is { Shape: ActivationShape.ObjectReference, ObjectKind: ObjectReferenceKind.ActiveClass })
            {
                EmitStmt check = b.Do(b.Call(RuntimeRefs.CobolObject.CheckActiveClassFormal, null, enabledInMethod, b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}'"),
                    u.ArgDescription(i), u.Case(c, i)));
                arm.Add(i < minArgs ? check : b.If(b.Binary(BinaryOp.Greater, u.Count, u.Constant(i)), b.Block(check)));
            }
        // An ANY LENGTH formal or returning item is a violation whatever the arguments (GR7 c) bans the DESCRIPTION) — including an OPTIONAL one whose argument is OMITTED or
        // trailing-omitted, which no relation is asked about — so the bound method's stop is unconditional here: no activation of the method is made (its ANY LENGTH signature takes
        // lengths a box cannot supply).
        if (formalsList.Any(f => f.Item.IsAnyLength) || returning is { IsAnyLength: true })
        {
            arm.AddRange(UniversalThrow(b, m, b.Constant(Str, $"INVOKE '{cobolName}' '{m.Name}': a formal parameter or the returning item is described with the ANY "
                + "LENGTH clause, which a method invoked through a universal object reference shall not have (ISO §2023:14.9.23.4 GR7c)")));
            return arm.ToImmutable();
        }
        // ⛔ EACH FORMAL'S CARRIER IS A VIEW OVER ITS ARGUMENT'S BOX, AND THE BOX IS THE ARGUMENT'S STORAGE (ISO §2023:14.2.3 GR8): every argument of a universal invocation is BY
        // REFERENCE (§2023:14.9.23.3 SR6), the caller's box reads and writes the argument itself (CobolInvokeArg's live accessors), and this view converts between the box's
        // canonical form and the formal's crossing form on every access — so a store through the formal is a store to the argument at once, and an area formal is laid over the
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
            // ⛔ BY NAME, AN ALPHANUMERIC ELEMENTARY FORMAL CAN BE HANDED A GROUP (§2002:14.7.1.1: "that argument or the formal parameter ... shall be an alphanumeric group item or
            // an elementary item of category alphanumeric, and the formal parameter shall be described with the same number or a smaller number of bytes as the corresponding
            // argument"): it sees the argument's leading positions and stores back over only those (§2023:14.2.3 GR8's shared storage area), the fixed-image carrier a smaller
            // group formal takes. The §2023:9.3.6 match never lets that pair through.
            bool? carried = OoUnivGroupCarried(fi) ?? (byName && AcceptsGroupArgumentByName(fi) ? false : null);
            var (written, received) = ViewParameters(b, crossing);
            EmitExpr unbox, rebox;
            if (carried is { } variable)
            {
                // A GROUP formal's write-back is a view over STORAGE (ManagedPointer.OverStorage): the method's fresh area hands it the receiving references made through the formal
                // (__r), so a store past the capacity of the argument's dynamic-capacity table creates the occurrence whatever image it stored (§2023:8.5.1.9.3).
                unbox = b.Call(variable ? RuntimeRefs.UniversalGroupCarrier.VariableCarrier : RuntimeRefs.UniversalGroupCarrier.FixedImage, null, u.ArgValue(i), u.ArgDescription(i), u.Case(c, i));
                rebox = b.Call(variable ? RuntimeRefs.UniversalGroupCarrier.WriteBackVariable : RuntimeRefs.UniversalGroupCarrier.WriteBackFixed, null, u.ArgValue(i), u.ArgDescription(i),
                    u.Case(c, i), written, received);
            }
            else
            {
                unbox = UniversalUnbox(b, fi, u.ArgValue(i));
                rebox = UniversalRebox(b, fi, written);
            }
            var store = b.Do(b.Call(RuntimeRefs.CobolInvokeArg.set_Value, u.Arg(i), rebox));
            var carrier = new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [crossing]);
            var view = b.NewLocal($"__p{i}", carrier);
            arm.Add(b.LocalDecl(view, b.Conditional(b.Load(b.LocalAt(omitted)), b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(crossing), null, b.Default(crossing)),
                CarrierView(b, crossing, unbox, store, overStorage: carried is not null))));
            callArgs.Add(b.Load(b.LocalAt(view)));
            callArgs.Add(b.Conditional(b.Load(b.LocalAt(omitted)), b.Constant(new NullableType(RuntimeRefs.Types.CellPointer), null), b.Call(RuntimeRefs.CobolInvokeArg.get_Area, u.Arg(i))));
            callArgs.Add(b.Load(b.LocalAt(omitted)));
        }
        if (m.TakesInvocation) callArgs.Add(NoInvocation(b));   // bound here
        // The method on this object: by C# dispatch of its name, which runs the object's override, or its own body where another method of the name stands above it.
        // A copy, and a class for its own method, asks what the type itself declares.
        var definition = _frame is { Position: 0 } f && !ReferenceEquals(f.Stack, m.Owner) ? MethodRefOf(DeclaringTypeOf(f.Stack, m), m.ClrName, m) : MethodRefOf(u.Self, m.ClrName, m);
        var call = _frame is { Position: 0 } at && !ReferenceEquals(at.Stack.SelfCallReach(0, m.RosterKey, m.IsFactory), m)
            ? SuperCall(b, u.Self, m, definition, entry: false, callArgs.ToImmutable())
            : b.Call(definition, b.Load(b.ThisAt(u.Self)), callArgs.ToImmutable());
        if (returning is null) arm.Add(b.Do(call));
        else
        {
            var result = b.NewLocal("__rv", call.Type);
            arm.Add(b.LocalDecl(result, call));
            var reboxed = UniversalRebox(b, returning, b.Load(b.LocalAt(result)));
            // GR8 delivery in the receiving item's form
            arm.Add(b.Do(b.Call(RuntimeRefs.CobolInvokeArg.set_Value, u.Ret, OoUnivGroupCarried(returning) is not null
                ? b.Call(RuntimeRefs.UniversalGroupCarrier.Deliver, null, reboxed, u.RetDescription, u.Case(c, -1))
                : reboxed)));
        }
        arm.Add(b.Return(null));
        return arm.ToImmutable();
    }

    /// <summary>The §2023:14.9.23.4 GR7c two-arm stop for one <c>__CobolInvoke</c> conformance check: <c>if (condition) { stop }</c> (<see cref="UniversalThrow"/>).</summary>
    private static EmitStmt UniversalStop(EmitBuilder b, OoMethodSymbol m, EmitExpr condition, EmitExpr detail) => b.If(condition, b.Block(UniversalThrow(b, m, detail)));

    /// <summary>The unconditional form of <see cref="UniversalStop"/>, for a violation the bound method carries whatever the arguments (an ANY LENGTH formal or returning item,
    /// §2023:14.9.23.4 GR7c).
    /// <para>GR7c sets EC-OO-UNIVERSAL "if checking for it is enabled in BOTH the activated method and the activating runtime element". The activator's half is
    /// <c>ExceptionState.OoUniversalChecking</c>, set by the statement guard around the INVOKE; the METHOD's half is a compile-time fact folded at bind time
    /// (<see cref="MethodChecking.OoUniversalChecking"/>) — it is a property of the callee's SOURCE, not of run-unit state, so it cannot be a flag, and a method that does not enable
    /// it states no raise at all.</para>
    /// <para>When it is not enabled in both, no exception condition exists and none may be attributed — but a nonconforming crossing still cannot proceed into typed-native code, so
    /// the stop is a <c>CobolImplementorFatalException</c>, which carries NO EC name and therefore cannot be selected by any statement guard's <c>EcName ==</c> match
    /// (§2023:14.6.13.1.1 NOTE 3 undefined-results latitude).</para></summary>
    private static ImmutableArray<EmitStmt> UniversalThrow(EmitBuilder b, OoMethodSymbol m, EmitExpr detail)
    {
        var stop = b.Throw(b.New(RuntimeRefs.CobolImplementorFatalException.New, detail));
        if (!m.Checking.OoUniversalChecking) return [stop];
        return [b.If(b.Call(RuntimeRefs.ExceptionState.get_OoUniversalChecking, null), b.Block(b.Throw(b.New(RuntimeRefs.CobolFatalException.New, b.Constant(Str, "EC-OO-UNIVERSAL"), detail)))),
            stop];
    }

    /// <summary>The callee-side unbox: the box <paramref name="box"/> as a value in the FORMAL's own crossing form (<see cref="OoSignatureNodes.FormalCrossingType"/>).</summary>
    private EmitExpr UniversalUnbox(EmitBuilder b, DataItem item, EmitExpr box)
    {
        // The variable-length carrier boxes and unboxes VERBATIM — it is already the crossing form, and its descriptor (V:…) is what the GR7c check compares.
        if (OoVarGroupCarried(item)) return FromObject(b, box, RuntimeRefs.Types.CobolVarGroup);
        // A strong group's leaf vector: the relations admit only an argument of the same type, which the caller boxes as the same vector (UniversalRead).
        if (ActivationCrossing.LeafCarried(item)) return FromObject(b, box, new ArrayType(NullableObject));
        var profile = Ctx.RequiredTree("OoEmitter: a universal dispatch case").Places;
        if (OoUnivNativeBoxOverImage(item)) return NumValue.ImageOfCarrier(b, FromObject(b, box, CarrierTypes.Of(item.Pic!.Carrier)), item, profile.Profile(item));
        if (ActivationCrossing.StringCarried(item)) return FromObject(b, box, Str);
        if (OoUnivImageBridged(item))
        {
            var native = item.ElementTreeType();
            // the current value's type selects the conversion of the storage form (a 64-bit carrier's zero is a constant, a 128-bit one's its default)
            EmitExpr current = native is PrimitiveType { Kind: Primitive.Int64 } ? b.Constant(native, 0L)
                : native is PrimitiveType { Kind: Primitive.UInt64 } ? b.Constant(native, 0UL)
                : b.Default(native);
            return NumValue.CarrierOfDisplay(b, FromObject(b, box, Str), profile.Profile(item), current);
        }
        // An ACTIVE-CLASS formal crosses as the universal type (OoSignatureNodes.FormalCrossingType); an object reference as its own type.
        if (OoIsActiveClassFormal(item)) return FromObject(b, box, new NullableType(RuntimeRefs.Types.CobolObject));
        return FromObject(b, box, item.ElementTreeType());
    }

    /// <summary>The callee-side re-box: <paramref name="value"/>, in the item's crossing form, as the canonical box form.</summary>
    private EmitExpr UniversalRebox(EmitBuilder b, DataItem item, EmitExpr value)
    {
        if (OoUnivImageBridged(item))
        {
            var profile = Ctx.RequiredTree("OoEmitter: a universal dispatch case").Places.Profile(item);
            if (value.Type is PrimitiveType { Kind: Primitive.UInt128 }) return ToObject(b, b.Call(RuntimeRefs.CobolNum.FormatDisplayU, null, value, profile));
            var unscaled = NumValue.Widened(b, value)
                ?? throw new InvalidOperationException($"OoEmitter: the zoned universal item '{item.CobolName}' is carried as {EmitTypeText.Format(value.Type)}, which no CobolNum.FormatDisplay overload takes");
            return ToObject(b, b.Call(RuntimeRefs.CobolNum.FormatDisplay_Int128_RefNumProfile, null, unscaled, profile));
        }
        if (OoUnivNativeBoxOverImage(item))
            return ToObject(b, NumValue.CarrierOfImage(b, value, item, Ctx.RequiredTree("OoEmitter: a universal dispatch case").Places.Profile(item)));
        return ToObject(b, value);
    }

    /// <summary>The run-time conformance clauses of an edition's chapter (<see cref="ConformanceClauses.Field"/>), as the field the runtime declares them in.</summary>
    private static FieldRef ConformanceField(string field) => field switch
    {
        nameof(ConformanceClauses.Iso2002) => RuntimeRefs.ConformanceClauses.Iso2002,
        nameof(ConformanceClauses.Iso2014) => RuntimeRefs.ConformanceClauses.Iso2014,
        nameof(ConformanceClauses.Iso2023) => RuntimeRefs.ConformanceClauses.Iso2023,
        _ => throw new InvalidOperationException($"OoEmitter: no runtime field holds the conformance clauses '{field}'"),
    };
}
