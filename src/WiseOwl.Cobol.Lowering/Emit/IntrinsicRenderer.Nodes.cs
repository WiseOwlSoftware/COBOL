// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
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

    private static EmitExpr Body(RuntimeBody body, params EmitExpr[] arguments) => N.Body(body, arguments);

    /// <summary>A body call of the helpers the renderer wrote as plain text and never folded (the integer intakes, the domain screens): folded only as a part of the call that holds them, as the text twin did.</summary>
    private static EmitExpr Plain(RuntimeBody body, params EmitExpr[] arguments) => N.StaticUnfolded(body.Type, body.Method, arguments);

    private static EmitExpr BodyN(RuntimeBody body, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.BodyNamed(body, arguments, [.. named.SelectMany(n => n)]);

    private static EmitExpr DateB(RuntimeBody body, params EmitExpr[] arguments) => N.Date(body, arguments);

    private static EmitExpr DateN(RuntimeBody body, EmitExpr[] arguments, params IEnumerable<Named>[] named) => N.DateNamed(body, arguments, [.. named.SelectMany(n => n)]);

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
            ? [new Named("classification", Classification(ic.Args[0]))] : [];

    private IEnumerable<Named> DigitCapFlag =>
        ArithmeticModes.NumvalDigitCap(ctx.CurrentOptions.Arithmetic, ctx.Data.DialectLevel) is var cap && cap != ArithmeticModes.DefaultDigitCap
            ? [new Named("digitCap", Int(cap))] : [];

    /// <summary>NUMVAL's embedded-space rule (<see cref="DialectBehavior.NumvalSpacesBeforeFirstDigitIgnored"/>): named only at 85 and
    /// 2002, whose figure alone admits spaces; omitted at the runtime's default (the 2014 rule).</summary>
    private IEnumerable<Named> NumvalSpacesFlag =>
        DialectBehaviors.IsActive(DialectBehavior.NumvalSpacesBeforeFirstDigitIgnored, ctx.Data.DialectLevel)
            ? [] : [new Named("spacesBeforeFirstDigitIgnored", Flg(false))];

    /// <summary>The edition's NUMVAL-F argument rules as named arguments (<see cref="NumvalFArgumentRules"/>), omitted at the runtime's own defaults (the 2014
    /// rules), so every later edition's call stays byte-stable.</summary>
    private IEnumerable<Named> ExponentRulesFlags =>
        NumvalFArgumentRules.Of(ctx.Data.DialectLevel) is var rules && rules != NumvalFArgumentRules.From2014
            ? [new Named("exponentDigits", Int(rules.ExponentDigits)), new Named("embeddedSpacesIgnored", Flg(rules.EmbeddedSpacesIgnored))] : [];

    private IEnumerable<Named> CapacityExponentFlag =>
        ArithmeticModes.NumvalFCapacityExponent(ctx.CurrentOptions.Arithmetic, ctx.Data.DialectLevel) is int cap ? [new Named("capacityExponent", Int(cap))] : [];

    private IEnumerable<Named> LeapSecondFlag => Flag("leapSecond", ctx.Data.LeapSecond);

    /// <summary>The program collating sequence the PCS-relative functions name as their trailing argument, or none.</summary>
    private EmitExpr[] Collate(BoundIntrinsicCall ic) =>
        ic.Collate ? [Collation(national: false)] : ic.CollateNat ? [Collation(national: true)] : [];

    /// <summary>The unit's program collating sequence carrier (<see cref="ObjectComputerEmit.CollationCarrier"/>), the national one when <paramref name="national"/>.</summary>
    private EmitExpr Collation(bool national)
    {
        using var own = Own();
        return ObjectComputerEmit.CollationCarrier(B, ctx.RequiredTree("a collating sequence argument"), national);
    }

    /// <summary>The character classification that governs <paramref name="operand"/> (<see cref="ObjectComputerEmit.Classification"/>).</summary>
    private EmitExpr Classification(BoundOperand operand)
    {
        using var own = Own();
        return ObjectComputerEmit.Classification(B, ctx.RequiredTree("a classification argument"), operand);
    }

    /// <summary>A file connector's key (<see cref="UseTierEmitter.FileKey"/>).</summary>
    private EmitExpr FileKey(FileModel file)
    {
        using var own = Own();
        return UseTierEmitter.FileKey(B, file, ctx.RequiredTree("a file connector's key").Self);
    }

    // ── the §2023:15.3 integer intake ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The site of a run-time integer check of argument <paramref name="i"/> (the function and argument number the EC detail names), or null when the argument is decided at compile time.</summary>
    private static (string Function, int Argument)? UndecidedIntegerSite(BoundIntrinsicCall ic, int i) =>
        TypeSixClassifier.NeedsRunTimeIntegerCheck(ic.Args[i], ic.Arithmetic) ? (ic.Sig.Name, i + 1) : null;

    private static EmitExpr Checked(RuntimeBody body, EmitExpr value, int? scale, (string Function, int Argument) site) =>
        scale is { } s ? Plain(body, value, Int(s), Txt(site.Function), Int(site.Argument)) : Plain(body, value, Txt(site.Function), Int(site.Argument));

    /// <summary>A refused argument of a function whose own rule refuses a negative integer.</summary>
    private const long RefusedBySign = -1;

    /// <summary>⛔ THE ONE INTEGER INTAKE OF AN ARGUMENT (§2023:15.3 type 6 and its siblings), on the operand's own carrier: the binary64, the SDIDI or the scaled integer, narrowed
    /// to a <c>long</c> (<paramref name="wide"/> false, <c>IntegerArg</c>) or kept on the <c>Int128</c> carrier (<paramref name="wide"/> true). <paramref name="site"/> adds the run-time
    /// integrality check where the value is undecided at compile time. <paramref name="refused"/> is the integer an infinity or a NaN is handed on as with checking off
    /// (<c>NumericArguments.NoInteger</c>): one for which the function gives its documented result; the <c>long</c> landing hands on the extreme of the sign.</summary>
    internal static EmitExpr IntegerIntake(NumX a, bool wide, (string Function, int Argument)? site = null, long refused = RefusedBySign)
    {
        a = NumericRenderer.DeU(a);
        switch (a.Carrier)
        {
            case NumXCarrier.Binary64:
                EmitExpr real = site is { } r ? Checked(IntrinsicBody.CheckedIntegerArgumentReal, a.Node, null, r) : a.Node;
                return wide ? Plain(IntrinsicBody.IntegerArgWideReal, real, Lng(refused)) : Plain(IntrinsicBody.IntegerArgReal, real);
            case NumXCarrier.Sdidi:
                EmitExpr dec = site is { } d ? Checked(IntrinsicBody.CheckedIntegerArgumentDec, a.Node, null, d) : a.Node;
                return wide ? Plain(IntrinsicBody.IntegerArgWideDec, dec, Lng(refused)) : Plain(IntrinsicBody.IntegerArgDec, dec);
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
        B.Constant(RuntimeRefs.Types.NumericArguments_ArgumentDomain, (int)Enum.Parse<NumericArguments.ArgumentDomain>(ic.Sig.Domain.ToString())),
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

    /// <summary>The same screen over an exact operand whose form only the run time knows (<c>DomainExactAdmitted</c>).</summary>
    private EmitExpr DomainExactAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainExactAdmitted, [x.Node, .. DomainTail(ic)]);

    // ── the arithmetic a decimal body evaluates in ─────────────────────────────────────────────────────────────────────────────

    /// <summary>The arithmetic a decimal intrinsic body evaluates its equivalent arithmetic expression in: the receiver renderer's own node (<see cref="NumericRenderer.DecArithmeticNode"/>).</summary>
    private EmitExpr DecArithmetic => num.DecArithmeticNode;

    private EmitExpr Mode => num.IntermediateModeNode;

    // ── the spans a selection body takes ───────────────────────────────────────────────────────────────────────────────────────

    private static EmitExpr IntSpan(IEnumerable<int> values) => B.SpanInit(NumNodes.Int, [.. values.Select(Int)]);

    // ── a data item's characters as an argument ────────────────────────────────────────────────────────────────────────────────

    /// <summary>The characters of a data item or group argument (<see cref="OperandCharacters.AsTransferString"/>).</summary>
    private EmitExpr FieldString(BoundFieldOperand n) => new OperandCharacters(num).AsTransferString(n, "intrinsic function argument");

    // ── table(ALL) argument lists ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>⛔ A TABLE(ALL) ARGUMENT LIST OVER ONE ELEMENT EXPRESSION (<c>IntrinsicArguments.AllArgs&lt;T&gt;</c>, ISO §2023:15.3 AR13): the ranges of the enumerated levels, outermost
    /// first, each a lambda over the index vector (<c>v =&gt; (long)count</c>, so a nested dynamic-capacity table's capacity reads the outer occurrence's), the element lambda, and an
    /// optional lead lambda for the first. <paramref name="element"/> is <c>T</c>; <paramref name="elementValue"/> and <paramref name="lead"/> build each value over the index vector,
    /// which the place tree reads as the lambda's parameter while it is built (<see cref="PlaceTree.Bind"/>).</summary>
    private static EmitExpr TableAllArgs(EmitBuilder b, PlaceTree places, EmitType element, TableAllPlace all, Func<EmitExpr> elementValue, Func<EmitExpr>? lead)
    {
        var counts = all.Counts.Select(c => (EmitExpr)OverIndices(b, places, all, LongType, () => places.LongOf(places.OccurrenceCount(c)))).ToImmutableArray();
        var range = new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, LongType]);
        ImmutableArray<EmitExpr> args = [b.ArrayInit(range, counts), OverIndices(b, places, all, element, elementValue)];
        args = args.Add(lead is null ? b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [IndexVector, element]), null) : OverIndices(b, places, all, element, lead));
        return b.Call(new MethodInstance(RuntimeRefs.IntrinsicArguments.AllArgs, [element]), null, args);
    }

    /// <summary><paramref name="value"/> as the <paramref name="result"/> a lambda returns or an argument array holds: C#'s implicit conversion of a native integer to the <c>Int128</c> an exact element is
    /// (<see cref="NumValue.Widened"/>) or of an <c>int</c> to a <c>long</c>; any other pair is a defect of the element's renderer.</summary>
    private static EmitExpr Returned(EmitBuilder b, EmitExpr value, EmitType result) => value.Type == result ? value
        : EmitTypeText.Is(result, Primitive.Int128) && NumValue.Widened(b, value) is { } wide ? wide
        : EmitTypeText.Is(result, Primitive.Int64) && EmitTypeText.Is(value.Type, Primitive.Int32) ? b.Convert(value, result, ConversionKind.NumericWiden, isImplicit: true)
        : throw new InvalidOperationException($"a table(ALL) element of {EmitTypeText.Format(value.Type)} where the enumeration takes {EmitTypeText.Format(result)}");

    private static readonly EmitType LongType = new PrimitiveType(Primitive.Int64);
    private static readonly EmitType IndexVector = new ArrayType(LongType);

    /// <summary>The lambda <c>v =&gt; value</c> of <c>Func&lt;long[], T&gt;</c> over <paramref name="all"/>'s index vector <c>v</c>, its parameter declared to the place tree while
    /// <paramref name="value"/> is built. It is no static lambda: an element of a program's table reads the program's fields.</summary>
    private static Lambda OverIndices(EmitBuilder b, PlaceTree places, TableAllPlace all, EmitType result, Func<EmitExpr> value) =>
        places.OverIndices(all, result, () => Returned(b, value(), result));
}
