// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The edition's NUMVAL-F argument rules (<see cref="DialectBehavior.NumvalFExponentRules"/>), the two arguments every runtime NUMVAL-F scan a compiled
/// program calls takes: <c>exponentDigits</c>, the width of the exponent's <c>n</c> ("n is one, two, or three digits representing the exponent" at 2002,
/// §2002:15.56.2 AR1; "one, two, three, or four digits" from 2014, §2014:15.64.2 AR1), and <c>embeddedSpacesIgnored</c>, §2014:15.64.2 AR5 ("Embedded
/// spaces in argument-1 are ignored except between the first numeric digit and the last digit that precedes a letter 'E'"), which 2002 does not have: its
/// figure alone admits spaces, so a space inside <c>n</c> or after a lone decimal point is a character in error. The one decision of them, read by
/// <c>FunctionSettings</c> for FUNCTION NUMVAL-F and TEST-NUMVAL-F and by <c>AcceptNodes</c> for an ACCEPT into a floating-point item, whose device record is
/// read in the NUMVAL-F argument format (docs/conformance/7/DOC-A.1-1.md).
/// </summary>
internal readonly record struct NumvalFArgumentRules(int ExponentDigits, bool EmbeddedSpacesIgnored)
{
    /// <summary>The rules from 2014, which are the runtime parameters' defaults (<c>NumvalFunctions.NumvalFDec</c>, <c>TestNumvalF</c>).</summary>
    public static NumvalFArgumentRules From2014 { get; } = new(4, true);

    /// <summary>The rules of 2002 (and of 85, which has no NUMVAL-F function but compiles an ACCEPT into a floating-point item).</summary>
    public static NumvalFArgumentRules Before2014 { get; } = new(3, false);

    /// <summary>The rules of the edition <paramref name="dialectLevel"/>.</summary>
    public static NumvalFArgumentRules Of(int dialectLevel) =>
        DialectBehaviors.IsActive(DialectBehavior.NumvalFExponentRules, dialectLevel) ? From2014 : Before2014;
}
