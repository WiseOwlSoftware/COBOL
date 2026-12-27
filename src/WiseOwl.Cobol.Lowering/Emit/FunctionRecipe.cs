// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;

using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>A body that forms a call's value on the scaled Int128 carrier.</summary>
internal delegate NumX ScaledBody(ScaledFunctionRenderer renderer, BoundIntrinsicCall call);

/// <summary>A body that forms a call's value as the SDIDI of its equivalent expression.</summary>
internal delegate EmitExpr ExpressionBody(DecimalFunctionRenderer renderer, BoundIntrinsicCall call);

/// <summary>A body that forms a call's value as characters.</summary>
internal delegate EmitExpr TextBody(TextFunctionRenderer renderer, BoundIntrinsicCall call);

/// <summary>How a function is lowered, one row per function in the recipe table (<see cref="FunctionRecipes"/>). Each runtime body is named
/// through its <c>nameof</c>-anchored constant (<see cref="IntrinsicBody"/>, <see cref="DateBody"/>), so a renamed or deleted body fails the build
/// and the member-reference census sees each one a program reaches. The table is the lowering's: the catalog row names no runtime member.
/// Closed: <see cref="IntrinsicRenderer"/> switches on it.</summary>
internal closed record FunctionRecipe
{
    /// <summary>Refuses a recipe whose bodies are not the columns <see cref="NumericProfile.Columns"/> declares for the function: the carrier law
    /// chooses among the declared columns, so a column without a body is a call nothing serves and a body without a column is one nothing
    /// reaches.</summary>
    internal static FunctionRecipe Checked(IntrinsicFunction function, FunctionRecipe recipe)
    {
        var profile = NumericProfiles.Of(function);
        bool agrees = recipe switch
        {
            NumericRecipe numeric => profile is not null && numeric.Columns == profile.Columns
                && numeric.Binary64 is null or { Intake: Binary64Intake.WideLead, WideBody: not null } or { Intake: not Binary64Intake.WideLead, WideBody: null },
            CharacterRecipe => profile is null,
            FoldedRecipe => true,
        };
        return agrees ? recipe : throw new UnreachableException(
            $"FUNCTION {IntrinsicFunctionNames.NameOf(function)}: its recipe has {(recipe is NumericRecipe n ? $"bodies on {n.Columns}" : "no numeric body")}, "
            + $"and its profile declares {profile?.Columns.ToString() ?? "no numeric value"}");
    }
}

/// <summary>A numeric function: one body for each carrier its <see cref="NumericProfile"/> declares. How the bodies over the exact wide form, the
/// run-time-scaled exact form and the SDIDI take their arguments' and return their value's scale follows from the profile's
/// <see cref="ValueShape"/>.</summary>
internal sealed record NumericRecipe : FunctionRecipe
{
    /// <summary>The body on the scaled Int128 carrier, which takes its arguments its own way (<see cref="CarrierColumns.Scaled"/>).</summary>
    public ScaledBody? Scaled { get; init; }

    /// <summary>The body over the exact wide intermediate (<see cref="CarrierColumns.Wide"/>, <see cref="DecimalFunctionRenderer.RenderWide"/>).</summary>
    public RuntimeBody? Wide { get; init; }

    /// <summary>The body of a native list whose common-scale value may leave the Int128 carrier: the exact arguments in, the whole value out
    /// (<see cref="CarrierColumns.WholeAligned"/>).</summary>
    public RuntimeBody? WholeAligned { get; init; }

    /// <summary>The body over one run-time-scaled exact argument (<see cref="CarrierColumns.ExactUnary"/>).</summary>
    public RuntimeBody? ExactUnary { get; init; }

    /// <summary>The SDIDI body under native arithmetic (<see cref="CarrierColumns.NativeSdidi"/>).</summary>
    public SdidiBody? NativeSdidi { get; init; }

    /// <summary>The SDIDI body under a standard arithmetic mode (<see cref="CarrierColumns.StandardSdidi"/>).</summary>
    public SdidiBody? StandardSdidi { get; init; }

    /// <summary>The one SDIDI body of a function that has the same one under every arithmetic mode.</summary>
    public SdidiBody Sdidi { init { NativeSdidi = value; StandardSdidi = value; } }

    /// <summary>The constant or the power a standard mode evaluates in place of a body (<see cref="CarrierColumns.StandardExpression"/>).</summary>
    public ExpressionBody? StandardExpression { get; init; }

    /// <summary>The binary64 body (<see cref="CarrierColumns.Binary64"/>).</summary>
    public Binary64Body? Binary64 { get; init; }

    /// <summary>MAX and MIN of arguments compared as strings (<see cref="BoundIntrinsicCall.ComparesStrings"/>), whose value is
    /// characters.</summary>
    public TextBody? OfCharacters { get; init; }

    /// <summary>The carriers the recipe has a body on.</summary>
    public CarrierColumns Columns =>
        (Scaled is null ? 0 : CarrierColumns.Scaled) | (Wide is null ? 0 : CarrierColumns.Wide)
        | (WholeAligned is null ? 0 : CarrierColumns.WholeAligned) | (ExactUnary is null ? 0 : CarrierColumns.ExactUnary)
        | (NativeSdidi is null ? 0 : CarrierColumns.NativeSdidi) | (StandardSdidi is null ? 0 : CarrierColumns.StandardSdidi)
        | (StandardExpression is null ? 0 : CarrierColumns.StandardExpression) | (Binary64 is null ? 0 : CarrierColumns.Binary64);
}

/// <summary>A function that returns characters or bits, with a body of its own.</summary>
internal sealed record CharacterRecipe(TextBody Value) : FunctionRecipe;

/// <summary>A function the binder evaluates in every call (HIGHEST-ALGEBRAIC, LOWEST-ALGEBRAIC, SMALLEST-ALGEBRAIC): no call of it reaches the
/// lowering.</summary>
internal sealed record FoldedRecipe : FunctionRecipe;

/// <summary>One SDIDI body: the runtime body and how its arguments enter it. The carrier it returns its value on is the profile's
/// (<see cref="NumericProfile.SdidiResultFor"/>). <paramref name="LocaleBody"/> is NUMVAL-C's LOCALE form (§2023:15.68.2), the one body that
/// depends on the call.</summary>
internal sealed record SdidiBody(RuntimeBody Body, SdidiIntake Intake, RuntimeBody? LocaleBody = null);

/// <summary>How a <see cref="SdidiBody"/>'s arguments enter it. <c>Mode</c> is the intermediate rounding mode (the exact-value
/// bodies round once in it), <c>Arithmetic</c> the decimal engine's mode, <c>Dec</c> an SDIDI operand, <c>Exact</c> the argument's
/// exact value, <c>Int</c> the §2023:15.3 integer landing.</summary>
internal enum SdidiIntake
{
    /// <summary>NUMVAL's string, comma flag and digit cap.</summary>
    Numval,
    /// <summary>NUMVAL-C's string and currency (or LOCALE) operand and its flags.</summary>
    NumvalC,
    /// <summary>NUMVAL-F's mode, string, comma flag, digit cap and exponent width.</summary>
    NumvalF,
    /// <summary>COMBINED-DATETIME's arithmetic mode, integer date, SDIDI seconds and LEAP-SECOND state (a date body).</summary>
    CombinedDatetime,
    /// <summary>One SDIDI operand.</summary>
    Dec,
    /// <summary>The arithmetic mode and one SDIDI operand.</summary>
    ArithmeticDec,
    /// <summary>The arithmetic mode and one integer operand.</summary>
    ArithmeticInt,
    /// <summary>One integer operand.</summary>
    Int,
    /// <summary>One operand's characters (a boolean value's positions).</summary>
    Text,
    /// <summary>The arithmetic mode and one operand's characters.</summary>
    ArithmeticText,
    /// <summary>The arithmetic mode and two SDIDI operands.</summary>
    ArithmeticDecPair,
    /// <summary>The SDIDI operand list.</summary>
    DecList,
    /// <summary>The arithmetic mode and the SDIDI operand list.</summary>
    ArithmeticDecList,
    /// <summary>The arithmetic mode, the leading SDIDI operand and the SDIDI tail (PRESENT-VALUE's rate, then the amounts).</summary>
    ArithmeticDecLeadTail,
    /// <summary>Two exact operands.</summary>
    ExactPair,
    /// <summary>The exact operand list.</summary>
    ExactList,
    /// <summary>The intermediate rounding mode and the exact operand list.</summary>
    ModeExactList,
    /// <summary>The intermediate rounding mode, the leading exact operand and the exact tail (PRESENT-VALUE).</summary>
    ModeExactLeadTail,
    /// <summary>The intermediate rounding mode, an exact operand and an SDIDI operand (ANNUITY's rate and period count).</summary>
    ModeExactThenDec,
}

/// <summary>One binary64 body, how its arguments enter it, and the body that takes an argument past the Int128 carrier exactly
/// (<see cref="Binary64Intake.WideLead"/>).</summary>
internal sealed record Binary64Body(RuntimeBody Body, Binary64Intake Intake = Binary64Intake.Doubles, RuntimeBody? WideBody = null);

/// <summary>How a binary64 body's arguments enter it.</summary>
/// <remarks>
/// <para>The §2023:15.4.1 licence makes the returned value an implementor-defined approximation; it does not make
/// the argument one. One rule (docs/conformance DOC-A.1-92b): where a function's value over exact arguments can be a decimal number, the
/// returned value is the binary64 nearest it, because the value is shown by its shortest decimal and a truncating store of the binary64
/// next to 1.1 shows 1.0. <c>Annuity</c> (<see cref="ExactThenDec"/>), <c>Sqrt</c>, <c>Exp10</c> of an integer, the list bodies of
/// <see cref="ExactList"/> and the native power (<c>CobolPower.Binary64</c>) keep it; the other functions of the family are irrational but at
/// isolated arguments, where their bodies are exact.</para>
/// <para>A body whose result for the narrowed substitute is not an approximation of
/// its result for the real argument takes argument-1 on its exact carrier, through a <c>CobolDec</c> overload of the body:</para>
/// <list type="bullet">
///   <item><see cref="WideLead"/> of <c>Sqrt</c> (the native arm; the standard modes are <c>SqrtDec</c>'s), §2023:15.84.4 RV4: the root of
///         0.053824 is 0.232, where the root of its binary64 is the binary64 below; and the root of 10^−400 is the representable 10^−200.</item>
///   <item><see cref="WideLead"/> of the others, the body is ill-conditioned somewhere in its domain (its
///         condition number |x·f′(x)/f(x)| is unbounded, or reaches hundreds), so even the relative error of a
///         scaled operand's binary64 is amplified into the result, and every exact operand, scaled or SDIDI, is
///         taken exactly. <c>Sin</c> / <c>Cos</c> / <c>Tan</c> (§2023:15.82.4 RV1 / §2023:15.20.4 RV1 /
///         §2023:15.89.4 RV1) at every multiple of π/2 and at magnitude, reduced to a quadrant and residue on the
///         exact carrier: from the binary64 alone, SIN(3.14159265358979323) would be 1.22·10^−16 where the value is 8.46·10^−18,
///         sin(1.0E40) +0.6468 where sin(10^40) is −0.5696, and sin(10^400) sin(+∞) = NaN;
///         <c>Log</c> / <c>Log10</c> (§2023:15.55.4 RV1 / §2023:15.56.4 RV1) at 1 (LOG(1 + 10^−26) would be 0) and past the
///         range (log10(10^−400) is −400, not log10(+0.0) = −∞); <c>Acos</c> / <c>Asin</c> (§2023:15.8.4 RV1 /
///         §2023:15.10.4 RV1) at ±1 (ACOS(1 − 10^−26) would be 0, not 1.414·10^−13); <c>Exp</c> / <c>Exp10</c>
///         (§2023:15.34.1 / §2023:15.35.1, condition number |x|: 150 ulps at EXP(700.12…)).</item>
/// </list>
/// <para>ATAN takes the binary64: its condition number is at most 1 on the whole domain and its value is irrational but at 0, so the
/// substitute's result is the approximation. A float operand is its binary64 and keeps the double body. <c>WholeRangeBodiesDriftTests</c>
/// holds the values each arm owes.</para>
/// <para>A function with a domain still passes the one argument-domain screen (§2023:15.3 AR14): its
/// operand is <c>NumericArguments.DomainDecAdmitted</c>, <c>DomainDec</c>'s predicate returning the admitted
/// carrier instead of its binary64, so the rule is decided in one place on either lane.</para>
/// <para>The equivalent expression of each <see cref="ExactList"/> body subtracts its arguments from one another, so narrowing each exact argument first is
/// not an approximation of the returned value, its low digits cancel away: <c>Variance</c> (§2023:15.98.4 RV1, the
/// deviations from FUNCTION MEAN: VARIANCE(100000000000000001 100000000000000002) would be 0, not 0.25),
/// <c>StandardDeviation</c> (§2023:15.86.4 RV1, SQRT of that: 0, not 0.5), <c>PresentValue</c> (§2023:15.74.4 RV1, a Σ of
/// signed amounts: PRESENT-VALUE(0 100000000000000001 −100000000000000000) would be 0, not 1). Nor is a 34-digit
/// evaluation of it: a mean off by δ adds exactly δ² to the variance, so an SDIDI-evaluated mean would make
/// VARIANCE of the 31-digit items 10^30, 10^30 + 1, 10^30 + 1 0.2222223333 for 2/9, and 34-digit term quotients would make
/// PRESENT-VALUE (0, P, 1 − P) of a 36-digit P 0 for 1. Under native arithmetic the value is the expression's exact
/// value rounded once (docs/conformance DOC-A.1-123, following GnuCOBOL), on every lane: here for a fixed-point
/// list, through <see cref="DecimalFunctionRenderer.RenderDec"/>'s native arms for an SDIDI or wide argument.</para>
/// <para>A list with a floating argument keeps the binary64 body, its equivalent expression is evaluated in binary64, the
/// determination docs/conformance DOC-A.1-92b states for the exact family's floating arm. An SDIDI argument is
/// claimed by the native SDIDI body (<see cref="FunctionCarrierLaw"/>) before the float family is reached.</para>
/// </remarks>
internal enum Binary64Intake
{
    /// <summary>Every argument as its binary64.</summary>
    Doubles,
    /// <summary>RANDOM's optional seed (§2023:15.75.3).</summary>
    Seed,
    /// <summary>COMBINED-DATETIME's date and seconds as their binary64, and the LEAP-SECOND state.</summary>
    CombinedDatetime,
    /// <summary>Argument-1 exact when it is on the SDIDI or scaled (lifted exactly by <c>CobolDec.From</c>): the body is ill-conditioned
    /// somewhere, so the narrowing's relative error is amplified into the result, or its value is a decimal number the narrowed argument's
    /// is not; and the exact wide intermediate too (<c>WideCarrier</c>, an
    /// argument expression of 39 to 77 digits), through <see cref="Binary64Body.WideBody"/>: the body is ill-conditioned at a place the SDIDI's 34-digit round-to-odd image cannot
    /// name, every multiple of π/2 for the periodic trio (a 39-digit angle's image is hundreds of radians away), 1 and ±1 for
    /// LOG, LOG10, ACOS and ASIN (a value 10^−25 from 1 has an image that is the whole answer). <c>Exp</c> / <c>Exp10</c> are here because
    /// a value that is a binary64 has an image that is none, and one argument value has one result (<see cref="WiseOwl.Cobol.Runtime.Intrinsics.NumericArguments"/>), and
    /// <c>Sqrt</c> takes that image, for its condition number is ½.</summary>
    WideLead,
    /// <summary>A list with no floating argument as its exact values: the runtime overload <c>(CobolRounding mode, …CobolExact…)</c> forms the
    /// function's equivalent arithmetic expression exactly, divides once and narrows only the result.</summary>
    ExactList,
    /// <summary>PRESENT-VALUE: <see cref="ExactList"/>, its rate leading; with a floating argument the discount base <c>1 + argument-1</c> leads the
    /// amounts' binary64 (<c>Binary64FunctionRenderer.PresentValueBase</c>).</summary>
    PresentValue,
    /// <summary>ANNUITY: with no floating argument the runtime overload <c>(CobolRounding mode, CobolExact rate, CobolDec periods)</c>, which forms the
    /// expression in the decimal intermediate and narrows only the result.</summary>
    ExactThenDec,
}
