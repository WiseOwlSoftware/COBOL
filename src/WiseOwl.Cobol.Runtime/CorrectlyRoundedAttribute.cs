// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>Marks a runtime body whose binary64 result is the same bits on every platform (kb/Work PB6898). IEC 60559 requires its basic operations (addition, subtraction,
/// multiplication, division, remainder, square root, conversion, round-to-integral, the sign operations) to be correctly rounded, and a fixed constant is one value; a body made
/// only of these returns identical bits whatever the processor or math library. A body that calls the platform's <c>sin</c>, <c>log</c>, <c>exp</c> or <c>pow</c> is NOT so marked: IEC 60559 does
/// not require those to be correctly rounded, so its bits depend on the library. The compile-time fold of an intrinsic call (<c>ConstantFold</c>) folds a binary64-returning body
/// only when it carries this mark; the mark is the one place the rule is stated, and a new body is folded by adding it.</summary>
[AttributeUsage(AttributeTargets.Method, Inherited = false)]
public sealed class CorrectlyRoundedAttribute : Attribute;
