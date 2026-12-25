// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE CHECK OF A RETURNED VALUE: an argument that no argument rule refuses, for which the function's returned-value rule gives
/// no value. §2023:15.3 AR14: "If the evaluation of an argument results in an incorrect value for that argument or for the returned value
/// according to the rules specified in the function definition" the EC-ARGUMENT-FUNCTION exception condition is set to exist.
/// <para>Only an infinity or a NaN is such an argument here; every finite argument of these functions has a value:</para>
/// <list type="bullet">
/// <item>SIN and COS of an infinity: the value approximates a sine or a cosine and lies in −1 to +1 (§2023:15.82.4 RV1, §2023:15.20.4 RV1),
/// and there is none; TAN of an infinity the same (§2023:15.89.4 RV1). ATAN of an infinity has its limit, half of pi.</item>
/// <item>INTEGER of an infinity: no integer is "the greatest integer less than or equal to the value of argument-1" (§2023:15.44.4 RV1).
/// INTEGER-PART, FRACTION-PART and REM name FUNCTION INTEGER in their equivalent expressions (§2023:15.49.4, §2023:15.42.4,
/// §2023:15.77.4), REM of the quotient of its arguments.</item>
/// <item>All of these, ATAN, ABS and SIGN of a NaN: it has no sine and no greatest integer below it, and none of the cases by which ABS and
/// SIGN choose their expression (zero, positive, negative) holds for it (§2023:15.7.4 RV1, §2023:15.81.4 RV1).</item>
/// </list>
/// <para>A function whose rule does give a value returns it: SQRT, LOG, LOG10, EXP and EXP10 of an infinity, and an equivalent expression
/// that is an operation over an infinity or a NaN (SUM, MEAN, RANGE, EXP ...).</para>
/// <para>The words on the returned value are COBOL-2023's. The earlier texts set the condition for "an incorrect value for that argument"
/// alone (§2014:15.3 AR13, §2002:15.2 AR13), and no argument rule is broken here, so below 2023 the function returns the infinity or the
/// NaN its operations give (<c>ExceptionEngine.ReturnedValueError</c>). From 2023 the unchecked result is the 0
/// of every other argument in error (docs/conformance DOC-A.1-90).</para>
/// </summary>
public static partial class CobolIntrinsics
{
    /// <summary>Does the edition refuse a reference whose returned-value rule gives no value? The condition is then set to exist (it is fatal
    /// when checked), and the caller returns 0.</summary>
    /// <param name="none">Has the function no value for its argument?</param>
    /// <param name="function">The function the program names.</param>
    /// <param name="rule">Its returned-value rule.</param>
    private static bool NoReturnedValue(bool none, string function, string rule) =>
        none && ExceptionState.ReturnedValueError($"FUNCTION {function} has no value for its argument, an infinity or a NaN (ISO {rule})");

    /// <summary>The binary64 result, or 0 where it is no number and <paramref name="rule"/> asks for one.</summary>
    private static double Returned(double result, string function, string rule) =>
        NoReturnedValue(!double.IsFinite(result), function, rule) ? 0 : result;

    /// <inheritdoc cref="Returned(double, string, string)"/>
    private static CobolExact Returned(CobolExact result, string function, string rule) =>
        NoReturnedValue(result.IsNaN, function, rule) ? CobolExact.From(0, 0) : result;
}
