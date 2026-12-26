// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE NATIVE SDIDI LANE OVER EXACT ARGUMENTS (docs/CONFORMANCE.md DOC-A.1-123): the bodies that evaluate
/// a function under NATIVE arithmetic when its value is returned on the SDIDI — beside an argument the SDIDI carries (a
/// floating-point literal, a power), an argument expression the exact wide lane could not take, a binary64 beside an exact
/// selection — and VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE in every native call. Each takes its arguments as their EXACT
/// values (<see cref="CobolExact"/>), forms the value of the function's equivalent arithmetic expression from them on the 256-bit
/// wide form and, where a step leaves it, on the arbitrary-precision form, and rounds it ONCE into the returned-value
/// carrier; a selection compares the exact values (<see cref="CobolExact.Compare"/>) and returns the selected one, whole.
/// <para>WHY. Under native arithmetic the method of evaluating "all integer and numeric functions" is the implementor's (ISO/IEC
/// 1989:2023 §2023:8.8.1.3), and §2023:15.4.1 makes the value of a function with an equivalent arithmetic expression "an implementor-defined
/// approximation of the value of that expression". CLAUDE.md rule 1 sends that latitude to GnuCOBOL, which evaluates these
/// functions from the exact argument values (3.2.0: <c>VARIANCE (P, P - 1)</c> of a 39-digit P is 0.25, <c>ORD-MAX (P - 1, P, 2.0E0)</c>
/// is 2, <c>MOD (P, 2 ** 10)</c> is 999). The SDIDI bodies of <c>CobolIntrinsics.Dec.cs</c> took each argument as its 34-digit image
/// and rounded each step — a 34-digit mean is no approximation of a variance at all, since a mean off by δ adds exactly δ² — and
/// stay the STANDARD-DECIMAL bodies, where §2023:15.4.1 1) makes the 34-digit SDIDI evaluation the value.</para>
/// <para>WHAT IS ROUNDED, ONCE. A computed value (a sum, a difference, a remainder, a quotient) is rounded to the SDIDI's 34 digits in
/// the native intermediate rounding mode; a selection returns the content of the selected argument itself, every digit of it
/// (§2023:15.59.4 RV1, §2023:15.63.4 RV1, §2023:15.61.1: a float item's 41-digit expansion included); an ordinal is exact. The SUM,
/// RANGE, MEAN, MIDRANGE, MEDIAN, MOD and REM bodies are exact at any size the arbitrary-precision form holds (|value| &lt; 10^6145);
/// VARIANCE, STANDARD-DEVIATION and PRESENT-VALUE take the wide form first and, where their work leaves it, the same identity on the
/// arbitrary-precision form; none of them evaluates an SDIDI image.</para>
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>ORD-MAX (§2023:15.71.4): the ordinal position of the argument having the greatest value.</summary>
    [GeneratedCodeCallable]
    public static long OrdMaxExact(params ReadOnlySpan<CobolExact> xs) => ExtremeIndex(new ExactOrder(xs), true, "ORD-MAX") + 1;

    /// <summary>ORD-MIN (§2023:15.72.4): the ordinal position of the argument having the least value.</summary>
    [GeneratedCodeCallable]
    public static long OrdMinExact(params ReadOnlySpan<CobolExact> xs) => ExtremeIndex(new ExactOrder(xs), false, "ORD-MIN") + 1;

    /// <summary>MAX (§2023:15.59.4): the content of the argument having the greatest value.</summary>
    [GeneratedCodeCallable]
    public static CobolExact MaxExact(params ReadOnlySpan<CobolExact> xs) => xs[ExtremeIndex(new ExactOrder(xs), true, "MAX")];

    /// <summary>MIN (§2023:15.63.4): the content of the argument having the least value.</summary>
    [GeneratedCodeCallable]
    public static CobolExact MinExact(params ReadOnlySpan<CobolExact> xs) => xs[ExtremeIndex(new ExactOrder(xs), false, "MIN")];
}
