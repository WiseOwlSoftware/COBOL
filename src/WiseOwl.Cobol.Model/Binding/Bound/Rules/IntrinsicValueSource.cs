// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>⛔ WHAT FIXES A FUNCTION'S RETURNED VALUE: the type 6 classifier reads two references of a function as ONE
/// term only when its arguments fix its value (<c>TypeSixClassifier.SameTerm</c>), so <c>FUNCTION SQRT (N) - FUNCTION SQRT (N)</c>
/// cancels and <c>FUNCTION RANDOM - FUNCTION RANDOM</c> does not. Every catalogued function is held to a reviewed source by
/// <c>IntrinsicValueSourceDriftTests</c>, so a function added later states it.</summary>
public enum IntrinsicValueSource
{
    /// <summary>The arguments fix the value: two references over the same arguments return the same value.</summary>
    Arguments,

    /// <summary>The arguments fix the value only when argument-3 is written: an omitted argument-3 is the current year
    /// (§2023:15.100.3 AR5; DATE-TO-YYYYMMDD and DAY-TO-YYYYDDD by reference to it).</summary>
    ArgumentsOrCurrentYear,

    /// <summary>The run unit's state fixes the value, which can differ between two references in one statement: RANDOM's sequence,
    /// the clock, the time of compilation and the last exception raised.</summary>
    RunUnitState,
}
