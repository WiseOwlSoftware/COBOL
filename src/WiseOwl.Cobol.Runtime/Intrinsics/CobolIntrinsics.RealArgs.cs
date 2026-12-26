// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// Family F2-R — the FLOATING-POINT argument overloads of the exact numeric/statistics intrinsics
/// (fix-queue PB2).
/// </summary>
/// <remarks>
/// <para>
/// ⛔ WHY THESE EXIST. The F2 family computes in exact base-10 <see cref="Int128"/> at a known decimal scale,
/// which is right and is the design (deep-dive D1). But a floating-point ARGUMENT is legal for every one of these
/// functions — ISO §2023:15.7.3 AR1 and its siblings require class NUMERIC, and a COMP-2 item is class numeric — and
/// there was no path for one. The emitter dispatched on the FUNCTION's family (<c>sig.Float</c>) rather than on
/// the ARGUMENT's type, so a double expression was handed to an <c>Int128</c> parameter and the user saw a raw
/// Roslyn error escape the compiler:
/// </para>
/// <code>
///   01 D USAGE COMP-2 VALUE -3.5.
///       COMPUTE R = FUNCTION ABS(D)
///   error: backend compilation failed (generated source at F1.g.cs):
///     (43,69): error CS1503: Argument 1: cannot convert from 'double' to 'System.Int128'
/// </code>
/// <para>
/// Ten of the eleven functions probed failed that way. That is worse than a wrong answer: legal COBOL produced an
/// INTERNAL failure, phrased in the generated C# the user never asked to see.
/// </para>
/// <para>
/// <b>Why a double body is the CONFORMING answer here, not a shortcut.</b> Under native arithmetic — the default —
/// §2023:15.4.1 makes "the characteristics and representation of the returned value … defined by the implementor", and
/// each of these functions is defined by an equivalent arithmetic expression evaluated in that same native
/// arithmetic. With a floating-point argument the EAE's own operands are binary64, so evaluating it in binary64 IS
/// the equivalent expression. Nothing exact is being given up: there was no exact value to preserve once the
/// argument arrived as a float.
/// </para>
/// <para>
/// ⛔ <b>THESE ARE NOT OVERLOADS, AND THE FIRST ATTEMPT PROVED WHY.</b> Sharing the F2 names looked ideal: the
/// emitter's float path already renders each argument through <c>Dbl()</c> and calls the exact body by name, so one
/// dispatch line would have routed everything with no second naming scheme. It does not compile.
/// <c>Int128</c> has no implicit conversion from <see cref="double"/>, but an integer LITERAL converts implicitly
/// to BOTH — so <c>FUNCTION MAX(5 7)</c> emitted <c>MaxScaled(5, 7)</c> and C# reported
/// <c>CS0121: The call is ambiguous between 'MaxScaled(params Int128[])' and 'MaxScaled(params double[])'</c>,
/// breaking six previously-green corpus programs that had nothing to do with floats.
/// <para>
/// So the real bodies carry a <c>…Real</c> name, and the renderer names each through its <c>nameof</c>-anchored <c>IntrinsicBody</c> constant in the
/// function's recipe (<c>NumericRecipe.Binary64</c>): a missing or renamed body fails the build, and the recipe table is refused when a
/// function that declares a binary64 body has none.
/// </para>
/// <para>
/// ⛔ <b>NO BODY HERE TAKES A §2023:15.3 TYPE-6 (INTEGER) ARGUMENT AS A DOUBLE</b>. An integer has no
/// binary64-ness: the renderer's one argument entry (<c>IntrinsicRenderer.RawArg</c>) takes a type-6 operand's
/// INTEGER through the one type-6 intake before any lane is chosen, so a float there does not move a call to this
/// lane, and the integer-only functions' bodies (the date family, the TEST- validators, the windowing trio, MOD) are
/// absent rather than kept as unreachable code. A mixed row keeps its body for its type-10 position:
/// <see cref="CombinedDatetimeReal"/> is reached by a float argument-2, and its argument-1 arrives an integer.
/// </para>
/// </remarks>
public static partial class CobolIntrinsics
{
    /// <summary>§2023:15.59 MAX — the leftmost argument with the greatest value (the one selection rule).</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MaxReal(params ReadOnlySpan<double> xs) => xs[ExtremeIndex(new ValueOrder<double>(xs), true, "MAX")];

    /// <summary>§2023:15.63 MIN — the leftmost argument with the least value.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double MinReal(params ReadOnlySpan<double> xs) => xs[ExtremeIndex(new ValueOrder<double>(xs), false, "MIN")];

    /// <summary>§2023:15.71 ORD-MAX — the 1-based ORDINAL POSITION of the greatest argument, leftmost on a tie
    /// (§2023:15.71.4 RV3). Returns a position, never a value, so the count — not the arguments — bounds the result.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrdMaxReal(params ReadOnlySpan<double> xs) => ExtremeIndex(new ValueOrder<double>(xs), true, "ORD-MAX") + 1;

    /// <summary>
    /// §2023:15.17 COMBINED-DATETIME — <c>argument-1 + (argument-2 / 100000)</c> exactly as §2023:15.17.4 RV1 writes it.
    /// </summary>
    /// <remarks>
    /// Argument-2 is "in standard numeric time form" (§2023:15.17.3 AR2) and §2023:15.6 types it <c>Num2</c>, so it may
    /// legitimately be a floating-point item — which is why this body is needed even though argument-1 is an
    /// integer date. The exact twin in <c>CobolDate</c> expresses the same expression as a scale shift
    /// (<c>date × 10^(scale+5) + secUnscaled</c> read at scale+5), and the two agree by construction.
    /// <para>⛔ AND IT ASKS THE ONE §2023:15.17.3 SCREEN, like its two exact-carrier twins. This body
    /// without an argument rule, a COMP-2 argument-2 of 86400 would compute a fabricated 1.8639999999999 in
    /// silence where the identical VALUE in a fixed-point item terminates the run unit with
    /// EC-ARGUMENT-FUNCTION — a rule about a VALUE answering differently for each CARRIER, which is the one-rule-per-carrier
    /// shape. The substituted result is §2023:15.3's documented default 0, the one both other carriers return, and
    /// the LEAP-SECOND state reaches here for the same reason it reaches them: §2023:7.3.17.4 GR4/GR5 is what sets
    /// the bound.</para>
    /// </remarks>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double CombinedDatetimeReal(double integerDate, double seconds, bool leapSecond = false) =>
        CobolDate.CombinedDatetimeOutOfRangeReal(integerDate, seconds, leapSecond)
            ? 0
            : integerDate + (seconds / 100000.0);

    /// <summary>§2023:15.72 ORD-MIN — the 1-based ordinal position of the least argument, leftmost on a tie.</summary>
    [GeneratedCodeCallable, CorrectlyRounded]
    public static double OrdMinReal(params ReadOnlySpan<double> xs) => ExtremeIndex(new ValueOrder<double>(xs), false, "ORD-MIN") + 1;
}
