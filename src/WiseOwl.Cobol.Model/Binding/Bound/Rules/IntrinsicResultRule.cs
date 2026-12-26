// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>
/// How a function's §2023:15.2 type is decided: the shape of the rule, as a catalog column.
/// </summary>
/// <remarks>
/// <para>
/// ISO §2023:15.2 classifies every intrinsic function by type (alphanumeric · boolean · national · numeric · integer ·
/// index), and <see cref="IntrinsicSig.Type"/> is that column. For most functions the type is a constant. For
/// twenty of them it is not: their §15.x.1 "General" clause carries a table whose left column is an argument
/// property and whose right column is the function type, "The type of this function depends on the type of
/// argument-1 as follows". A national argument makes the function national; an all-integer argument list makes it
/// integer. That table is a rule, and a rule needs a place to live.
/// </para>
/// <para>
/// <b>Why this enum exists.</b> The rule is data on the catalog row, and
/// <see cref="IntrinsicResultType.Resolve"/> is its one reader, asked once per call when its node is built
/// (<see cref="Bound.BoundIntrinsicCall.ResultType"/>). Deciding a result's category in several places would
/// leave a new argument-following function mislabelled unless every place were edited, and a national result
/// mislabelled alphanumeric passes straight through the §2023:14.9.25.3 Table-16 MOVE guard, so
/// <c>MOVE FUNCTION TRIM(national-item) TO alphanumeric-item</c> would compile clean where the standard requires a
/// diagnostic.
/// </para>
/// <para>
/// <b>The members are spec shapes, not function names.</b> Twenty functions carry a result-type table and they
/// use six distinct shapes (every member but <see cref="Fixed"/>): ten of them share <see cref="FollowsArgument1"/> alone. A member is added only when
/// the standard genuinely states a new shape, and <c>IntrinsicResultTypeDriftTests</c> re-derives the population
/// from the 2023 standard's text, so a function whose §15.x.1 grows a table and whose row still says
/// <see cref="Fixed"/> fails that test.
/// </para>
/// </remarks>
public enum IntrinsicResultRule
{
    /// <summary>
    /// The type is a CONSTANT: <see cref="IntrinsicSig.Type"/> is the whole answer. Either §15.x.1 states it
    /// outright ("The function type is boolean", the prose-typed clauses such as §2023:15.13, §2023:15.45, §2023:15.51, §2023:15.54,
    /// §2023:15.85) or §15.x.1 says nothing and the type comes from the §2023:15.6 summary table. The default.
    /// </summary>
    Fixed,

    /// <summary>
    /// The type follows ARGUMENT-1's category through the two-way string table
    /// (<c>Alphabetic → Alphanumeric · Alphanumeric → Alphanumeric · National → National</c>).
    /// <para>
    /// Ten functions, the largest group: §2023:15.12 BASECONVERT · §2023:15.38 FORMATTED-CURRENT-DATE · §2023:15.39
    /// FORMATTED-DATE · §2023:15.40 FORMATTED-DATETIME · §2023:15.41 FORMATTED-TIME · §2023:15.57 LOWER-CASE · §2023:15.78 REVERSE ·
    /// §2023:15.87 SUBSTITUTE · §2023:15.96 TRIM · §2023:15.97 UPPER-CASE.
    /// </para>
    /// <para>
    /// For the four formatted-* functions argument-1 is the FORMAT (a national or alphanumeric literal,
    /// §2023:15.38.3 AR1 / §2023:15.39.3 AR1 / §2023:15.40.3 AR1 / §2023:15.41.3 AR1), so <c>FUNCTION FORMATTED-DATE(N"YYYYMMDD" D)</c>
    /// is a NATIONAL function even though the DATE it renders is an integer. The table keys on argument-1's type,
    /// not on what the function is "about".
    /// </para>
    /// <para>
    /// The <c>Alphabetic → Alphanumeric</c> row needs no separate arm: <see cref="PicCategory"/> deliberately
    /// folds <c>PIC A</c> into <see cref="PicCategory.Alphanumeric"/> (see <c>Table2Class</c>'s remarks, inventing
    /// a class the model cannot produce would be dead code reading as coverage), and the row's OUTPUT is
    /// alphanumeric regardless, so the fold is observationally exact here rather than an approximation.
    /// </para>
    /// </summary>
    FollowsArgument1,

    /// <summary>
    /// INTEGER when argument-1 is an integer, otherwise NUMERIC.
    /// <para>
    /// §2023:15.7 ABS and §2023:15.83 SMALLEST-ALGEBRAIC state exactly that two-row table. §2023:15.43 HIGHEST-ALGEBRAIC and
    /// §2023:15.58 LOWEST-ALGEBRAIC state a four-row one (<c>Alphanumeric → Numeric · Integer → Integer ·
    /// National → Numeric · Numeric → Numeric</c>) which is the same rule: every non-integer row yields numeric.
    /// The extra rows record which argument categories are admitted, not a different type rule.
    /// </para>
    /// </summary>
    IntegerFollowsArgument1,

    /// <summary>
    /// INTEGER when every argument is an integer, otherwise NUMERIC, the variadic form of
    /// <see cref="IntegerFollowsArgument1"/>. §2023:15.76 RANGE and §2023:15.88 SUM: "All arguments integer → Integer ·
    /// Numeric (some arguments may be integer) → Numeric".
    /// </summary>
    IntegerFollowsAllArguments,

    /// <summary>
    /// The full uniform-argument-list table of §2023:15.59.1 (MAX) and §2023:15.63.1 (MIN), six rows, the only shape that
    /// reaches every §2023:15.2 type: <c>Alphabetic → Alphanumeric · Alphanumeric → Alphanumeric · Index → Index ·
    /// All arguments integer → Integer · National → National · Numeric (some arguments may be integer) → Numeric</c>.
    /// The argument list is uniform by §2023:15.59.3 / §2023:15.63.3, so the rule reads all arguments and not just the first.
    /// </summary>
    FollowsUniformArguments,

    /// <summary>
    /// §2023:15.18.1 CONCAT: keyed on class <i>and</i> usage, because a numeric or boolean argument of usage national
    /// makes the function national while the same class of usage display makes it alphanumeric:
    /// <c>All alphabetic → Alphabetic · Alphanumeric → Alphanumeric · Boolean usage Display → Alphanumeric ·
    /// Numeric usage Display → Alphanumeric · Boolean usage National → National · Numeric usage National →
    /// National · National → National</c>.
    /// <para>
    /// §2023:15.18.4 RV2 states the same rule in prose and is the authority for the last row, whose Function-type cell is
    /// empty in the transcription: "If argument-1 is of class or usage national, the function will return a
    /// national value." §2023:15.18.3 AR2 makes the argument list uniform in usage, so one national argument decides for all.
    /// </para>
    /// </summary>
    FollowsConcatArguments,

    /// <summary>
    /// §2023:15.19.1 CONVERT: the odd one out: the type is keyed on the destination FORMAT keywords, not on any
    /// argument's category. <c>ALPHANUMERIC alone → Alphanumeric · ALPHANUMERIC and HEX → Alphanumeric ·
    /// NATIONAL alone → National · NATIONAL and HEX → National · BYTE → Alphanumeric</c>. Reading it as an
    /// argument rule would give <c>FUNCTION CONVERT(x NATIONAL)</c> an alphanumeric result.
    /// </summary>
    FollowsDestinationFormat,
}
