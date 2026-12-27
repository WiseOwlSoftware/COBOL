// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Intrinsics;
using WiseOwl.Cobol.Runtime.Values.Numeric;

using static WiseOwl.Cobol.Lowering.Emit.FunctionNodes;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>A call whose value is formed in binary64 (<see cref="NumericRecipe.Binary64"/>, §2023:15.4.1): its argument run, the argument-domain screen
/// (§2023:15.3 AR14) and the landing of the result.</summary>
internal sealed class Binary64FunctionRenderer(EmitContext ctx, NumericRenderer num, FunctionArgumentLists lists, FunctionNumericArguments numbers, FunctionSettings settings)
{
    /// <summary>The §2023:15.4.1 floating-math family: arguments as doubles (through the one scaled→double
    /// conversion), the result a binary64 whatever takes it, or converted into an SDIDI under a standard mode.
    /// <para>§2023:15.4.1: "When native arithmetic is in effect, the characteristics and representation of the returned value are defined by the implementor", and
    /// the determination is a binary64 (docs/conformance DOC-A.1-92). It stays one beside an operator, in a relation, as text and in a MOVE, as a <c>COMP-2</c> item's content does,
    /// and a receiver's store lands it once in the receiver's mode (<c>FixedPointStore</c>), so every channel reads one value. No §15.x.4 bound on the returned value (ACOS's [0, π],
    /// RANDOM's [0, 1)) binds what the receiver takes: ACOS(-1) ROUNDED into <c>9V9999</c> is 3.1416, and RANDOM rounded to 1 in <c>V9(4)</c> is a size error.</para></summary>
    internal NumX RenderFloat(BoundIntrinsicCall ic, Binary64Body body, FloatKind kind)
    {
        EmitExpr call = FloatBody(ic, body);
        // SIGN's binary64 twin returns the integer -1, 0 or +1 (§2023:15.81.4); it joins the binary64 lane by C#'s implicit long-to-double widening.
        if (call.Type is PrimitiveType { Kind: Primitive.Int64 }) call = B.Convert(call, NumNodes.Dbl, ConversionKind.NumericWiden);
        // Whether the binary64 is an engine approximation (the floating-math family, or a function of approximations only) is asked once, by the
        // rule the bind-time prediction asks too. A value derived from a float item's content (ABS, MAX, FRACTION-PART, SUM ... of it) is of the
        // kind its arguments give it (FunctionCarrierLaw), and lands as an expression over them does (§2023:15.59.4 RV1 "the content of the argument", §2023:15.4.1).
        // The arithmetic mode is tested before the receiver shape. §2023:15.4.1: "When standard-decimal arithmetic or standard-binary
        // arithmetic is in effect, the returned value for numeric and integer functions is contained in a temporary standard data
        // item in the intermediate form defined for the arithmetic mode in effect", unconditional on whether the
        // function has an equivalent arithmetic expression and on the shape of whatever consumes the value, and
        // §2023:8.8.1.5.1 makes the mode "a method of evaluating an arithmetic expression, an arithmetic statement, the
        // SUM clause, and certain integer and numeric functions as specified in 15.4.1": the function itself, not
        // only its use as an operand. The last-paragraph exemption ("When a numeric or integer function does not have an
        // equivalent arithmetic expression, its returned value is implementor-defined unless otherwise specified in
        // the function definition") exempts the value (the binary64 approximation this family computes), never the
        // container. NumericRenderer.CombineCore, NumericRenderer.Power and NumericRenderer.Landed keep the same order:
        // the mode branch runs before the float branch. Reading the receiver first would make the SDIDI arm unreachable
        // for every receiver-less or float-receiver reference and let the raw binary64 escape, so that one function
        // with one argument could return two values in one run (for example through MOVE and through COMPUTE, or
        // through DISPLAY's binary64 E-notation and the SDIDI's own item-92 text, CobolDec.ToFunctionText), which
        // §2023:15.4.1 forbids ("the returned value is the same for all instances of a given function within a
        // single execution of the runtime element so long as the value and order of the arguments, the collating
        // sequence, and the locale are unchanged").
        // The functions this arm reaches are the prose family with no §2023:15.4.1 r1 equivalent arithmetic expression
        // and no RenderDec body (ACOS, ASIN, ATAN, COS, SIN, TAN, LOG, LOG10, RANDOM): everything else with
        // NativeFamily.Binary64 has another carrier under a standard mode (FunctionCarrierLaw.DecidedByFunction).
        //
        // Under a standard mode the result converts in, it does not quantize. The prose
        // family's returned value is an implementor-defined binary64 approximation in every mode (§2023:15.4.1 last ¶),
        // but under STANDARD-DECIMAL that approximation is contained in an SDIDI (§2023:15.4.1), CobolDec.FromApproximation,
        // its shortest round-trip decimal (an approximation is not a float data item, whose §2023:8.8.1.5.1 conversion is
        // the exact CobolDec.FromBinary64), and lands at the receiver once, instead of truncating to unscaled at a receiver-derived
        // working scale first (which would quantize the double twice). A domain row's RealResult stays inside the conversion:
        // it is the NaN → EC-ARGUMENT-FUNCTION raise site, so the screen fires identically in every mode and every receiver
        // shape (DomainScreenedResult).
        //
        // num.StandardDecimal is read here and nowhere below (StandardModeReturnedValueContainerDriftTests checks the property
        // over every function of NativeFamily.Binary64, so a new float function is covered automatically).
        // The standard-mode lift is the one operand lift (NumericRenderer.DecOperandNode): an approximation enters by its shortest
        // round-trip decimal, a value derived from a float item by §2023:8.8.1.5.1's conversion of the item (CobolDec.FromBinary64).
        EmitExpr result = DomainScreenedResult(ic, call);
        return num.StandardDecimal
            ? new NumX(num.DecOperandNode(new NumX(result, new Binary64Carrier(kind))), new SdidiCarrier())
            : new NumX(result, new Binary64Carrier(kind));
    }

    /// <summary>The binary64 call this family computes in: the argument run only, with no container or receiver
    /// decision in it (those belong to <see cref="RenderFloat"/> and the receiver's store).</summary>
    private EmitExpr FloatBody(BoundIntrinsicCall ic, Binary64Body body)
    {
        RuntimeBody method = body.Body;
        switch (body.Intake)
        {
            // RANDOM (§2023:15.75.3): the no-argument form continues the current sequence; the seeded form restarts it.
            // The seed takes its exact integer, or the wide intake, because the argument is TOTAL (see IntArgWide):
            // §2023:15.75.3 AR2 constrains the SIGN alone and §2023:15.75.4 RV3 makes the distinct-sequence subset a floor
            // ("from 0 through at least 32767"), not a domain, so §2023:15.3 has no incorrect value to raise on.
            case Binary64Intake.Seed:
                return ic.Args.Count == 0 ? Body(method)
                    : FunctionIntegerIntake.ExactInteger(numbers.RawWideArg(ic, 0)) is { } seed ? Body(method, Body(IntrinsicBody.RandomSeed, seed)) : Body(method, numbers.IntArgWide(ic, 0));
            // COMBINED-DATETIME's binary64 carrier takes the compilation group's LEAP-SECOND state, exactly as its
            // two exact-carrier twins do: §2023:15.17.3 AR2's bound is §2023:7.3.17.4 GR4/GR5's, so a screen
            // that could not see the directive would admit 86 400.5 on one carrier and refuse it on another.
            case Binary64Intake.CombinedDatetime:
                return BodyN(method, [numbers.Dbl(ic, 0), numbers.Dbl(ic, 1)], settings.LeapSecondFlag);
            // PRESENT-VALUE (§2023:15.74.2 `argument-1 { argument-2 } …`): the rate leads, the amounts are the params tail. With a floating
            // argument the lead is the discount base 1 + rate, formed on the rate's exact carrier after the one screen (see PresentValueBase).
            // Over an all-exact list the rate leads unscreened, exactly as on RenderDec's arm: the exact body decides §2023:15.74.3 AR2 on the
            // exact rate itself (PresentValueExact), so a leading table(ALL) stays one CobolExact[] enumeration.
            case Binary64Intake.PresentValue:
                return numbers.AnyRealArgument(ic)
                    ? lists.LeadThenTail(ic, method, [], NumNodes.Dbl, numbers.DblOf, lead: a => PresentValueBase(ic, a))
                    : lists.LeadThenTail(ic, method, [num.IntermediateModeNode], ExactType, a => numbers.ExactValueOf(ic, a));
            // A variadic body whose equivalent expression cancels across its list takes an all-exact list as its exact values: the expression
            // formed exactly and divided once in the native intermediate rounding mode, narrowed once.
            case Binary64Intake.ExactList when !numbers.AnyRealArgument(ic):
                return Body(method, [num.IntermediateModeNode, .. numbers.ExactValueArgList(ic)]);
            // ANNUITY's rate as its exact value and its period count as an SDIDI integer; a floating rate or count takes the binary64 body.
            case Binary64Intake.ExactThenDec when !numbers.AnyRealArgument(ic):
                return Body(method, num.IntermediateModeNode, numbers.ExactValueArg(ic, 0), numbers.DecArg(ic, 1));
            // A body of one exact argument handed an argument expression past the Int128 carrier takes the exact wide value, not its
            // 34-digit image (see WideLeadArg).
            case Binary64Intake.WideLead when WideLeadArg(ic) is { } wide:
                return Body(body.WideBody!.Value, wide);
            case Binary64Intake.Doubles or Binary64Intake.WideLead or Binary64Intake.ExactList or Binary64Intake.ExactThenDec:
                // A table(ALL) argument enumerates at run time (ISO §2023:15.3): the list becomes one array.
                return Body(method, lists.ArgArray(ic, 0, NumNodes.Dbl, numbers.DblOf) is { } array ? [array]
                    : [.. Enumerable.Range(0, ic.Args.Count).Select(i => i == 0 ? LeadArg(ic, body.Intake) : numbers.Dbl(ic, i))]);
            default:
                throw new UnreachableException($"FUNCTION {ic.Sig.Name}: no argument list for the binary64 intake {body.Intake}");
        }
    }

    /// <summary>Argument-1 of the default binary64-family arm: an operand the body's <see cref="Binary64Intake"/>
    /// takes exactly stays (or is lifted exactly into) a <c>CobolDec</c>, or stays the <c>CobolExact</c> it is when only the run time
    /// knows its form (a value MAX selected among fixed-point and floating-point arguments, whose content a 34-digit image does not
    /// hold: <c>NumericArguments.OfExact</c>), screened by the row's domain screen when it has a domain; every other operand is
    /// <see cref="DomainArg"/>'s screened binary64.</summary>
    /// <remarks>INTAKE(exact), a whole-range body's operand on an exact carrier, unnarrowed; any
    /// other operand falls through to <see cref="DomainArg"/>, whose contract is APPROXIMATED.</remarks>
    private EmitExpr LeadArg(BoundIntrinsicCall ic, Binary64Intake intake)
    {
        NumX x = numbers.RawArg(ic, 0);
        if (intake is Binary64Intake.WideLead && numbers.RawWideArg(ic, 0) is { Carrier: ExactCarrier } selected)
            return ic.Sig.Domain is IntrinsicDomain.None ? selected.Node : DomainExactAdmitted(ic, selected);
        return intake is Binary64Intake.WideLead && x.Carrier is not Binary64Carrier ? ExactArg(ic, x) : DomainArg(ic, x);
    }

    /// <summary>Argument-1 on an exact carrier as a <c>CobolDec</c> expression, an SDIDI as it is, a scaled or
    /// unsigned-wide operand lifted exactly (<c>CobolDec.From</c> holds any Int128 at any scale), and, when the
    /// row has a §15.x.3 value domain, through the one screen's admitted form
    /// (a <c>CobolDec?</c>, null = rejected). A float operand has no
    /// exact carrier beyond its binary64 and never reaches here.</summary>
    /// <remarks>INTAKE(exact): the carrier unnarrowed; the body narrows only what it computes from it.</remarks>
    private EmitExpr ExactArg(BoundIntrinsicCall ic, NumX x)
    {
        NumX dec = x.Carrier is SdidiCarrier ? x : new NumX(num.DecOperandNode(x), new SdidiCarrier());
        return ic.Sig.Domain is IntrinsicDomain.None ? dec.Node : DomainDecAdmitted(ic, dec);
    }

    /// <summary>Argument-1 of a <see cref="Binary64Intake.WideLead"/> body as the exact wide value: the argument
    /// expression's <see cref="CobolWide"/> and its scale, through the row's one domain screen
    /// (a <c>CobolWide?</c>, null = rejected) when it has a §15.x.3 value domain,
    /// for the <c>…Wide</c> body the recipe names (<see cref="Binary64Body.WideBody"/>); <c>null</c> when the argument is not wide
    /// (a call over data items and literals is answered without rendering its argument a further time).</summary>
    /// <remarks>INTAKE(exact), the operand's exact wide form, unnarrowed; the body narrows only what it computes from it.</remarks>
    internal EmitExpr[]? WideLeadArg(BoundIntrinsicCall ic)
    {
        if (ic.Args.Count != 1 || ic.Args[0] is not BoundComputedOperand) return null;
        NumX x = numbers.RawWideArg(ic, 0);
        if (x.Carrier is not WideCarrier) return null;
        EmitExpr value = ic.Sig.Domain is IntrinsicDomain.None ? x.Node : DomainWideAdmitted(ic, x);
        return [value, Int(x.Scale)];
    }

    /// <summary>PRESENT-VALUE's leading value: the discount base <c>1 + argument-1</c>
    /// (<c>FinancialFunctions.PresentValueBase</c>), from the rate's exact carrier after the one §2023:15.74.3 AR2 screen
    /// (<see cref="ExactArg"/>), or from a float rate's own binary64 after <see cref="DomainArg"/>.</summary>
    /// <remarks>The base, not the rate: <c>1 + rate</c> cancels at the domain's bound, so a body
    /// forming it from a narrowed rate would turn the legal −0.99999999999999999999 into a base of 0 and answer ∞.
    /// INTAKE(exact) for an exact carrier; INTAKE(APPROXIMATED) for a float one, whose binary64 is the argument.</remarks>
    private EmitExpr PresentValueBase(BoundIntrinsicCall ic, BoundOperand a)
    {
        NumX x = num.AsNum(a, numbers.NumericArgument);
        return Body(IntrinsicBody.PresentValueBase, x.Carrier is Binary64Carrier ? DomainArg(ic, x) : ExactArg(ic, x));
    }

    /// <summary>Argument-1 of a binary64-family call, screened against the row's §15.x.3 value domain on its exact
    /// carrier before it becomes the body's double; a row with
    /// no domain takes the plain <see cref="FunctionNumericArguments.DblOf"/>. The screen is the only place such a rule is decided: the
    /// runtime bodies carry no second test on the double (a legal argument rounded onto a bound would trip it).</summary>
    /// <remarks>INTAKE(APPROXIMATED), binary64 from the raw carrier, after an exact domain test on that carrier.</remarks>
    private EmitExpr DomainArg(BoundIntrinsicCall ic, NumX x) =>
        ic.Sig.Domain is IntrinsicDomain.None ? NumericRenderer.RealOf(x) : DomainScreen(ic, x);

    /// <summary>The one place a binary64 result is read for a domain violation, and only a domain row's. A
    /// row with a §15.x.3 value domain (<see cref="IntrinsicSig.Domain"/>: ACOS, ASIN, SQRT, LOG, LOG10, ANNUITY, PRESENT-VALUE)
    /// returns NaN exactly when its screen rejected argument-1 (§2023:15.3 AR14; a NaN argument satisfies no bound the rule
    /// states, so it is rejected too), and <c>NumericResults.RealResult</c> turns that NaN into the §2023:15.3 default. Any
    /// other row's NaN is a NaN argument carried through (FUNCTION MAX (X Y), FUNCTION EXP (X), X a NaN FLOAT-LONG item; a body with no value for one
    /// asks <c>NumericResults.NoReturnedValue</c> itself):
    /// §2023:14.6.13.2 GR3 makes its reference EC-DATA-NOT-FINITE, raised at the argument (<c>CobolFloat.Sending</c>), and
    /// with that checking off the value transfers unchanged (DOC-A.1-70), so its result is the body's own. Such a NaN is
    /// therefore not read as a domain breach, which would raise EC-ARGUMENT-FUNCTION and replace it by 0.</summary>
    private static EmitExpr DomainScreenedResult(BoundIntrinsicCall ic, EmitExpr call) =>
        ic.Sig.Domain is IntrinsicDomain.None ? call : Body(IntrinsicBody.RealResult, call);

    /// <summary>The row's domain rule as the run-time screen's message cites it: the compilation's edition's, through the one
    /// citation path of an intrinsic argument rule (<see cref="IntrinsicSig.DomainRuleAt"/>), so a
    /// COBOL-85 run is never sent to a 2023 clause.</summary>
    private string DomainRuleCited(BoundIntrinsicCall ic) => ic.Sig.DomainRuleAt(EditionInfo.Of(ctx.Data.DialectLevel));

    /// <summary>The trailing arguments of a domain screen: the domain, the function name and the rule cited.</summary>
    private EmitExpr[] DomainTail(BoundIntrinsicCall ic) =>
    [
        B.Constant(RuntimeRefs.Types.NumericArguments_ArgumentDomain, (int)Enum.Parse<NumericArguments.ArgumentDomain>(ic.Sig.Domain.ToString())),
        Txt(ic.Sig.Name),
        Txt(DomainRuleCited(ic)),
    ];

    /// <summary>The screen over an operand on its own carrier, returning the binary64 the body computes on (<c>DomainScaled</c> / <c>DomainDec</c> / <c>DomainReal</c>).</summary>
    private EmitExpr DomainScreen(BoundIntrinsicCall ic, NumX x) =>
        x.Carrier switch
        {
            SdidiCarrier => Plain(IntrinsicBody.DomainDec, [x.Node, .. DomainTail(ic)]),
            Binary64Carrier or UnsignedWideCarrier => Plain(IntrinsicBody.DomainReal, [NumericRenderer.RealOf(x), .. DomainTail(ic)]),
            ScaledCarrier => Plain(IntrinsicBody.DomainScaled, [x.Node, Int(x.Scale), .. DomainTail(ic)]),
            WideCarrier or ExactCarrier => throw x.Carrier.Unsettled(),
        };

    /// <summary>The same screen over an SDIDI operand whose body takes the carrier unnarrowed (<c>DomainDecAdmitted</c>).</summary>
    private EmitExpr DomainDecAdmitted(BoundIntrinsicCall ic, NumX dec) =>
        dec.Carrier is SdidiCarrier ? Plain(IntrinsicBody.DomainDecAdmitted, [dec.Node, .. DomainTail(ic)]) : throw new InvalidOperationException("DomainArgAdmitted screens an SDIDI operand only");

    /// <summary>The same screen over an exact wide operand (<c>DomainWideAdmitted</c>).</summary>
    private EmitExpr DomainWideAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainWideAdmitted, [x.Node, Int(x.Scale), .. DomainTail(ic)]);

    /// <summary>The same screen over an exact operand whose form only the run time knows (<c>DomainExactAdmitted</c>).</summary>
    private EmitExpr DomainExactAdmitted(BoundIntrinsicCall ic, NumX x) => Plain(IntrinsicBody.DomainExactAdmitted, [x.Node, .. DomainTail(ic)]);
}
