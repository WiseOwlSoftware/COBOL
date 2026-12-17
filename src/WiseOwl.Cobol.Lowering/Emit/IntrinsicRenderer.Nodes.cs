// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;
using Named = WiseOwl.Cobol.Lowering.Emit.IntrinsicNodes.Named;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The node kernels the intrinsic renderer builds its calls from (DESIGN-emit-tree.md section 4): constants, the runtime body calls (<see cref="IntrinsicNodes"/>), the optional
/// arguments a call names, the §2023:15.3 integer intake and the argument-domain screen, each one member whose node is the one spelling of its rule. Every member runs under the
/// <see cref="EmitFamily.IntrinsicFunctions"/> scope its caller holds.
/// </summary>
internal sealed partial class IntrinsicRenderer
{
    private static NumNodes K => NumNodes.Shared;

    private static EmitBuilder B => K.B;

    private static IntrinsicNodes N => new(B);

    /// <summary>The family scope every node of this renderer is stamped under.</summary>
    private static EmitBuilder.FamilyScope Own() => B.Family(EmitFamily.IntrinsicFunctions);

    private static EmitExpr Int(int value) => K.I(value);

    private static EmitExpr Lng(long value) => K.L(value);

    private static EmitExpr Txt(string value) => K.S(value);

    private static EmitExpr Flg(bool value) => K.Flag(value);

    private static EmitExpr Body(string method, params EmitExpr[] arguments) => N.Body(method, arguments);

    /// <summary>A body call of the helpers the renderer wrote as plain text and never folded (the integer intakes, the domain screens): folded only as a part of the call that holds them, as the text twin did.</summary>
    private static EmitExpr Plain(string method, params EmitExpr[] arguments) => N.StaticUnfolded("CobolIntrinsics", method, arguments);

    private static EmitExpr BodyN(string method, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.BodyNamed(method, arguments, [.. named.SelectMany(n => n)]);

    private static EmitExpr DateB(string method, params EmitExpr[] arguments) => N.Date(method, arguments);

    private static EmitExpr DateN(string method, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.DateNamed(method, arguments, [.. named.SelectMany(n => n)]);

    private static EmitExpr LocaleB(string method, params EmitExpr[] arguments) => N.Locale(method, arguments);

    private static EmitExpr LocaleN(string method, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.LocaleNamed(method, arguments, [.. named.SelectMany(n => n)]);

    private static EmitExpr EcB(string method, params EmitExpr[] arguments) => N.Ec(method, arguments);

    private static IEnumerable<Named> Flag(string parameter, bool when) => when ? [new Named(parameter, Flg(true))] : [];

    private static EmitType DecType => RuntimeRefs.Types.CobolDec;

    private static EmitType ExactType => RuntimeRefs.Types.CobolExact;

    private static EmitType WideType => RuntimeRefs.Types.CobolWide;

    private static EmitType NullableOf(EmitType inner) => new GenericInstance(RuntimeRefs.Types.Nullable_1, [inner]);

    /// <summary>The span of the written <paramref name="items"/> of <paramref name="element"/> (the array a <c>ReadOnlySpan</c> parameter converts from).</summary>
    private static EmitExpr ArrayOfItems(EmitType element, IEnumerable<EmitExpr> items) => N.Array(element, items);

    // ── the optional arguments a call names ────────────────────────────────────────────────────────────────────────────────────

    private IEnumerable<Named> CommaFlag => Flag("commaMode", ctx.Data.Configuration.DecimalPointIsComma);

    private static IEnumerable<Named> AnycaseFlag(BoundIntrinsicCall ic) => Flag("anycase", ic.Anycase);

    private IEnumerable<Named> AnycaseClassification(BoundIntrinsicCall ic) =>
        ctx.Data.Configuration.Classification is not null
        && (ic.Anycase || (ic.SubstituteModes?.Any(m => (m & 4) != 0) ?? false))
            ? [new Named("classification", IntrinsicDoors.Classification(ic.Args[0]))] : [];

    private IEnumerable<Named> DigitCapFlag =>
        ArithmeticModes.NumvalDigitCap(ctx.CurrentOptions.Arithmetic) is var cap && cap != ArithmeticModes.DefaultDigitCap
            ? [new Named("digitCap", Int(cap))] : [];

    private IEnumerable<Named> ExponentDigitsFlag =>
        DialectBehaviors.IsActive(DialectBehavior.NumvalFExponentRules, ctx.Data.DialectLevel) ? [] : [new Named("exponentDigits", Int(3))];

    private IEnumerable<Named> CapacityExponentFlag =>
        ArithmeticModes.NumvalFCapacityExponent(ctx.CurrentOptions.Arithmetic, ctx.Data.DialectLevel) is int cap ? [new Named("capacityExponent", Int(cap))] : [];

    private IEnumerable<Named> LeapSecondFlag => Flag("leapSecond", ctx.Data.LeapSecond);

    /// <summary>The program collating sequence the PCS-relative functions name as their trailing argument, or none.</summary>
    private static EmitExpr[] Collate(BoundIntrinsicCall ic) =>
        ic.Collate ? [IntrinsicDoors.Collation(false)] : ic.CollateNat ? [IntrinsicDoors.Collation(true)] : [];

    // ── the §2023:15.3 integer intake ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The site of a run-time integer check of argument <paramref name="i"/> (the function and argument number the EC detail names), or null when the argument is decided at compile time.</summary>
    private static (string Function, int Argument)? UndecidedIntegerSite(BoundIntrinsicCall ic, int i) =>
        IntrinsicArgumentRules.NeedsRunTimeIntegerCheck(ic.Args[i], ic.Arithmetic) ? (ic.Sig.Name, i + 1) : null;

    private static EmitExpr Checked(string body, EmitExpr value, int? scale, (string Function, int Argument) site) =>
        scale is { } s ? Plain(body, value, Int(s), Txt(site.Function), Int(site.Argument)) : Plain(body, value, Txt(site.Function), Int(site.Argument));

    /// <summary>⛔ THE ONE INTEGER INTAKE OF AN ARGUMENT (§2023:15.3 type 6 and its siblings), on the operand's own carrier: the binary64, the SDIDI or the scaled integer, narrowed
    /// to a <c>long</c> (<paramref name="wide"/> false, <c>IntegerArg</c>) or kept on the <c>Int128</c> carrier (<paramref name="wide"/> true). <paramref name="site"/> adds the run-time
    /// integrality check where the value is undecided at compile time.</summary>
    internal static EmitExpr IntegerIntake(NumX a, bool wide, (string Function, int Argument)? site = null)
    {
        a = NumericRenderer.DeU(a);
        switch (a.Carrier)
        {
            case NumXCarrier.Binary64:
                return Plain(wide ? IntrinsicBody.IntegerArgWideReal : IntrinsicBody.IntegerArgReal, site is { } r ? Checked(IntrinsicBody.CheckedIntegerArgumentReal, a.Node, null, r) : a.Node);
            case NumXCarrier.Sdidi:
                return Plain(wide ? IntrinsicBody.IntegerArgWideDec : IntrinsicBody.IntegerArgDec, site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, a.Node, null, d) : a.Node);
            case NumXCarrier.Scaled:
                EmitExpr value = site is { } s && a.Scale != 0 ? Checked(IntrinsicBody.CheckedIntegerArgumentScaled, a.Node, a.Scale, s) : a.Node;
                if (a.Scale != 0) return Plain(wide ? IntrinsicBody.IntegerArgWideScaled : IntrinsicBody.IntegerArgScaled, value, Int(a.Scale));
                return wide ? value : Plain(IntrinsicBody.IntegerArg, value);
            default:
                throw new InvalidOperationException($"unsigned-wide operand survived the Widen funnel ({a.Carrier})");
        }
    }

    // ── the argument-domain screen (§2023:15.3 AR14) ──────────────────────────────────────────────────────────────────────────

    /// <summary>The trailing arguments of a domain screen: the domain, the function name and the rule cited.</summary>
    private EmitExpr[] DomainTail(BoundIntrinsicCall ic) =>
    [
        B.Constant(RuntimeRefs.Types.CobolIntrinsics_ArgumentDomain, (int)Enum.Parse<CobolIntrinsics.ArgumentDomain>(ic.Sig.Domain.ToString())),
        Txt(ic.Sig.Name),
        Txt(DomainRuleCited(ic)),
    ];

    /// <summary>The screen over an operand on its own carrier, returning the binary64 the body computes on (<c>DomainScaled</c> / <c>DomainDec</c> / <c>DomainReal</c>).</summary>
    private EmitExpr DomainScreen(BoundIntrinsicCall ic, NumX x) =>
        x.Dec ? Plain(IntrinsicBody.DomainDec, [x.Node, .. DomainTail(ic)])
        : x.Real || x.U ? Plain(IntrinsicBody.DomainReal, [NumericRenderer.RealOf(x), .. DomainTail(ic)])
        : Plain(IntrinsicBody.DomainScaled, [x.Node, Int(x.Scale), .. DomainTail(ic)]);

    /// <summary>The same screen over an SDIDI operand whose body takes the carrier unnarrowed (<c>DomainDecAdmitted</c>).</summary>
    private EmitExpr DomainDecAdmitted(BoundIntrinsicCall ic, NumX dec) =>
        dec.Dec ? Plain(IntrinsicBody.DomainDecAdmitted, [dec.Node, .. DomainTail(ic)]) : throw new InvalidOperationException("DomainArgAdmitted screens an SDIDI operand only");

    /// <summary>The same screen over an exact wide operand (<c>DomainWideAdmitted</c>).</summary>
    private EmitExpr DomainWideAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainWideAdmitted, [x.Node, Int(x.Scale), .. DomainTail(ic)]);

    // ── the arithmetic a decimal body evaluates in ─────────────────────────────────────────────────────────────────────────────

    /// <summary>The arithmetic a decimal intrinsic body evaluates its equivalent arithmetic expression in: the receiver renderer's own node (<see cref="NumericRenderer.DecArithmeticNode"/>).</summary>
    private EmitExpr DecArithmetic => num.DecArithmeticNode;

    private EmitExpr Mode => num.IntermediateModeNode;

    // ── the spans a selection body takes ───────────────────────────────────────────────────────────────────────────────────────

    private static EmitExpr IntSpan(IEnumerable<int> values) => B.SpanInit(NumNodes.Int, [.. values.Select(Int)]);

    // ── a data item's characters as an argument ────────────────────────────────────────────────────────────────────────────────

    /// <summary>The characters of a data item or group argument: <c>OperandText.AsTransferString</c>'s arms for an item held in its own carrier, as the place tree's read (an alphanumeric or
    /// national elementary item, a group's image), and the text door for every other shape (a numeric item's digit image, an edited item, a reference-modified slice, a view).</summary>
    private EmitExpr FieldString(BoundFieldOperand n)
    {
        if (ctx.Tree is { } tree && NodeField(tree.Places, n.Place) is { } node) return node;
        return IntrinsicDoors.TransferString(n, num);
    }

    private static EmitExpr? NodeField(PlaceTree places, Place place)
    {
        if (place is not (MemberPlace or DynTablePlace or OdoGroupPlace)) return null;
        var item = place.Item;
        if (item.IsGroup) return place is OdoGroupPlace or MemberPlace or DynTablePlace ? Verbs.DisplayNodes.Group(places, place, "intrinsic function argument") : null;
        if (place is OdoGroupPlace || item is not { StoreAsImage: false, FunctionValueSeparator: null, Pic: { Category: PicCategory.Alphanumeric or PicCategory.National } }) return null;
        return places.TryRead(place, out var read) && read.Type is PrimitiveType { Kind: Primitive.String } ? read : null;
    }
}
