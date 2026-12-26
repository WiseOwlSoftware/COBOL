// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The number of character positions an alphanumeric or national function's returned value has, where its definition
/// fixes it at compile time: "The number of character positions in this data item is specified in the function
/// definition" (§1989:A.2.3 GR1 for the 1989 module's alphanumeric functions). <see cref="Positions"/> is a constant count (CHAR's
/// one, CURRENT-DATE's 21), <see cref="OfArgument1"/> the length of argument-1 (LOWER-CASE, UPPER-CASE, REVERSE: "the same length
/// as argument-1"); the default is neither, a length only the run time knows or one this table does not state, which every static
/// size reader (<c>OperandWidth.KnownWidth</c>) answers as unknown.</summary>
public readonly record struct IntrinsicResultLength(int? Positions, bool OfArgument1)
{
    /// <summary>The most character positions a returned value of run-time length can have, where the definition says so as a number (the 31 of
    /// EXCEPTION-STATUS). EXCEPTION-STATEMENT's 31 is that of the editions whose FLAG-85 asks it, 2002 and 2014 (§2014:15.29.2 RV2); 2023 has 63.</summary>
    public int? AtMost { get; private init; }

    /// <summary>The arguments a returned value of run-time length is never longer than.</summary>
    public IntrinsicLengthBound LongestOf { get; private init; }

    /// <summary>Whether the returned value can have no character positions although no argument is a zero-length item: TRIM of spaces
    /// (§2014:15.89.3 RV4).</summary>
    public bool CanBeEmpty { get; private init; }

    /// <summary>A returned value of exactly <paramref name="positions"/> character positions.</summary>
    public static IntrinsicResultLength Fixed(int positions) => new(positions, false);

    /// <summary>A returned value as long as argument-1.</summary>
    public static IntrinsicResultLength SameAsArgument1 => new(null, true) { LongestOf = IntrinsicLengthBound.Argument1 };

    /// <summary>A returned value of at most <paramref name="positions"/> character positions, whose own count an edition or the run time fixes.</summary>
    public static IntrinsicResultLength UpTo(int positions) => new(null, false) { AtMost = positions };

    /// <summary>A returned value of run-time length made of argument-1's characters, or of one character for each of them.</summary>
    public static IntrinsicResultLength UpToArgument1 => new(null, false) { LongestOf = IntrinsicLengthBound.Argument1 };

    /// <summary>TRIM's: argument-1 without the characters it removes, which can be all of them.</summary>
    public static IntrinsicResultLength PartOfArgument1 => UpToArgument1 with { CanBeEmpty = true };

    /// <summary>MAX's and MIN's: the content of one of the arguments.</summary>
    public static IntrinsicResultLength OfOneArgument => new(null, false) { LongestOf = IntrinsicLengthBound.EveryArgument };
}
