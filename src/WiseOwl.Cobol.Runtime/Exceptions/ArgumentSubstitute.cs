// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The two substituted TEXT results of a rejected FUNCTION reference, each written down exactly once.
/// §2023:15.3 AR14 hands the result of a function reference whose argument rules were
/// violated to the implementor when EC-ARGUMENT-FUNCTION checking is off, and docs/conformance row
/// <c>DOC-A.1-90</c> states the determination. Its NUMERIC half is
/// <see cref="ArgumentExceptions.ArgumentError(string)"/>'s own <c>return 0</c>; its TEXT half is these two class
/// values, and <see cref="ArgumentExceptions.ArgumentErrorZeroLength(string)"/> /
/// <see cref="ArgumentExceptions.ArgumentErrorSpaces(string, int)"/> are the raise-and-substitute expressions
/// built over them.
/// <para>A guard never spells its own substitute. That is not style: separately written substitutes can disagree
/// with each other or with row DOC-A.1-90, silently, in a user's program. The two members
/// below exist so a site that has already raised (a <c>bool</c> screening predicate whose callers substitute
/// differently by return type, <c>NumericTimeForm.SecondsOutOfStandardForm</c>, <c>DateTimeFunctions.OffsetOutOfRange</c>)
/// still reads the class rather than writing a literal.</para>
/// </summary>
public static class ArgumentSubstitute
{
    /// <summary>Row DOC-A.1-90's zero-length class: the returned length is itself derived from the rejected
    /// argument, so nothing survives the rejection to size a result. Also the value §2023:15.87.4 RV1 states
    /// outright for SUBSTITUTE, that site shares the mechanism, not the determination.</summary>
    public static string ZeroLength => string.Empty;

    /// <summary>Row DOC-A.1-90's general alphanumeric/national clause ("the zero value of the type the
    /// function returns") at the <paramref name="positions"/> the call site derives (see
    /// <see cref="ArgumentExceptions.ArgumentErrorSpaces(string, int)"/>).</summary>
    /// <param name="positions">The length of the result, in positions.</param>
    public static string Spaces(int positions) => positions == 1 ? " " : new string(' ', positions);
}
