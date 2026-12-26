// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The STANDARD-DECIMAL intrinsic bodies — every §2023:15.4.1 r1 function evaluated ON <see cref="CobolDec"/>,
/// the SDIDI (§2023:8.8.1.5.2), with per-operation intermediate rounding, landing at the receiver ONCE.
/// </summary>
/// <remarks>
/// <para>⛔ EVERY BODY THAT EVALUATES AN EXPRESSION TAKES ITS ARITHMETIC AS A <see cref="DecArithmetic"/>: the SDIDI's
/// 34 digits under STANDARD-DECIMAL, or the 32-digit standard intermediate data item of ARITHMETIC IS STANDARD, each operation's
/// result truncated (§2002:8.8.1.3.2), so one body is each function's value in both models.</para>
/// <para>⛔ WHY THIS PARTIAL EXISTS: under a standard arithmetic mode, a Dec or float
/// operand must not LAND to unscaled Int128 at ws = max(receiver scale, 6) with truncation BEFORE the exact
/// body sees it, since <c>FUNCTION SIGN(A − 0)</c> of a 1e-9 operand would return 0 where §2023:15.81.4 RV1a and
/// §2023:15.4.1 r1 ("the returned value shall equal the value of the equivalent arithmetic expression") require
/// +1. Any fixed working scale is the same defect at a smaller epsilon, so the remedy is structural: the EAE
/// evaluates here on the SDIDI carrier and no argument is ever quantized. The dispatch is
/// <c>IntrinsicRenderer.RenderNum</c>'s standard-mode arm; an all-fixed-point argument list stays on the
/// exact Int128 family (documented equivalence — <c>NUMERIC_DESIGN.md</c> D3).</para>
/// <para>The four financial/statistical functions (ANNUITY / PRESENT-VALUE / VARIANCE / STANDARD-DEVIATION)
/// were staged LOUD (COBOL0899) "until CobolDec evaluations land" — these are those evaluations, so the
/// stage is removed in the same change set. Their EAEs are Add/Sub/Mul/Div/Pow chains, all existing
/// <see cref="CobolDec"/> operations; STANDARD-DEVIATION's square root is a prose approximation
/// (§2023:15.4.1 last ¶ — no EAE), computed in binary64 and converted in per §2023:8.8.1.5.1, exactly like the
/// SQRT/trig/log family's own standard-mode results.</para>
/// <para>Tie and selection rules are the exact family's: MAX/MIN return the LEFTMOST extreme argument
/// (§2023:15.59.4 RV2 / §2023:15.63.4 RV2), ORD-MAX/ORD-MIN the first extreme ordinal (§2023:15.71.4 RV2 / §2023:15.72.4 RV2),
/// via strict <see cref="CobolDec.Compare"/> — value comparison needs no scale alignment on this carrier.
/// MOD's zero divisor funnels through the ONE §2023:15.64.3 AR2 raise site (<see cref="ModZeroDivisor"/>) and REM's
/// through the ONE §2023:15.77.3 AR2 site (<see cref="RemZeroDivisor"/>), the one-raise-site-per-rule discipline —
/// the two rules are worded identically, so each body must name its OWN.</para>
/// <para>⛔ UNDER NATIVE ARITHMETIC THE MOD, REM, SELECTION, STATISTICAL AND VARIANCE-FAMILY BODIES HERE ARE NOT REACHED (
/// ANNUITY's and the unary bodies are): there the
/// standard leaves the method of evaluation to the implementor (§2023:8.8.1.3), and the native SDIDI lane takes its arguments as their
/// EXACT values and rounds the function's value once (<c>CobolIntrinsics.ExactValue.cs</c>, the <c>…Exact</c> bodies). The
/// per-argument 34-digit lift and per-operation rounding below are §2023:8.8.1.5.2's and §2023:15.4.1 1)'s, the STANDARD-DECIMAL value.</para>
/// </remarks>
public static partial class CobolIntrinsics
{
    /// <summary>§2023:15.59 MAX — the leftmost argument with the greatest value (§2023:15.59.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MaxDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), true, "MAX")];

    /// <summary>§2023:15.63 MIN — the leftmost argument with the least value (§2023:15.63.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static CobolDec MinDec(params ReadOnlySpan<CobolDec> xs) => xs[ExtremeIndex(new DecOrder(xs), false, "MIN")];

    /// <summary>§2023:15.71 ORD-MAX — the 1-based ordinal of the first greatest argument (§2023:15.71.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static long OrdMaxDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>§2023:15.72 ORD-MIN — the 1-based ordinal of the first least argument (§2023:15.72.4 RV1/r2).</summary>
    [GeneratedCodeCallable]
    public static long OrdMinDec(params ReadOnlySpan<CobolDec> xs) => ExtremeIndex(new DecOrder(xs), false, "ORD-MIN") + 1;
}
