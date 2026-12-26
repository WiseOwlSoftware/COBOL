// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>What the rule of a nonfatal condition says of the interrupted operation when a USE procedure or a WHEN phrase that
/// ran for it completes normally: an attribute of the condition's <see cref="EcInfo"/> row, read by <see cref="ExceptionEngine"/>'s one rule of where control
/// goes after a nonfatal condition.</summary>
internal enum AfterProcedure
{
    /// <summary>Nothing: §2023:14.9.49.4 GR13 a) and §2023:14.9.28.4 GR20 send control after the statement.</summary>
    LeavesTheStatement,

    /// <summary>The rule names what follows (§2023:14.7.8 GR2: "upon completion of any exception processing, execution proceeds as
    /// if the range of values were empty"), or it states the whole result of the operation beside the condition (§2023:14.9.39.4 GR37,
    /// GR38; §2023:14.9.6.4 GR5), so completing it is the end of the statement that raised.</summary>
    GoesOn,

    /// <summary>EC-BOUND-OVERFLOW: §2023:8.5.1.9.6 GR1 lets the operation continue when the procedure "executes a RESUME statement
    /// with the NEXT STATEMENT phrase", and names no other completion of the procedure that does.</summary>
    GoesOnAfterResumeNext,

    /// <summary>EC-BOUND-SET: the rule leaves the capacity unchanged for EC-BOUND-TABLE-LIMIT alone, and "In all other cases, the new
    /// capacity of the table shall become the current capacity" (§2023:14.9.39.4 GR30), whether the procedure completes normally or
    /// executes RESUME AT NEXT STATEMENT; the statement after the SET is where either sends control.</summary>
    GoesOnEitherWay,
}
