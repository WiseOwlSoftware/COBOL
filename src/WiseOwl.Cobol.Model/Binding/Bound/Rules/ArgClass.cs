// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The one vocabulary of an intrinsic argument position: what the function's §15.x.3 argument rule
/// requires at that position, as the §2023:15.3 argument types group it. A position has one
/// declaration, on the function's catalog row, and every reader, the class screen (<see cref="IntrinsicArgumentRules.Admissible"/>), the binder's
/// polymorphism and locale-name arms, the FLAG-NATIVE-ARITHMETIC pass (<see cref="IntrinsicSig.FlagsAsArithmetic"/>),
/// asks the same member.</summary>
public enum ArgClass
{
    /// <summary>The function takes no argument (§15.x.2 prints none): the row exists so that every function declares its arguments.</summary>
    None,

    /// <summary>"shall be of class numeric" - §2023:15.3 type 10 (Numeric).</summary>
    Numeric,

    /// <summary>"shall be an integer" - §2023:15.3 type 6 (Integer): class numeric plus the integer test
    /// (<see cref="IntegerArgumentRules.IntegerViolation"/>).</summary>
    Integer,

    /// <summary>"shall be of class alphabetic, alphanumeric, or national" - the CLASS-worded string rule.</summary>
    AlphabeticAlphanumericOrNational,

    /// <summary>"shall be of class alphanumeric or national" (class alphabetic left out); a CATEGORY-worded rule adds the
    /// <see cref="ArgPredicateKind.CharacterCategory"/> predicate on top.</summary>
    AlphanumericOrNational,

    /// <summary>CONCAT's set (§2023:15.18.3 AR1): class alphabetic, alphanumeric, boolean, numeric or national.</summary>
    Concat,

    /// <summary>"shall be of class boolean" (§2023:15.45.3 AR1).</summary>
    Boolean,

    /// <summary>The MAX/MIN family's NEGATIVE list (§2023:15.59.3 AR1 and siblings): any class but the excluded ones, the
    /// result type following the arguments.</summary>
    Polymorphic,

    /// <summary>A declared position whose rule is not a class (BASECONVERT argument-1's USAGE, §2023:15.12.3 AR1): no class
    /// screen, the function's own binder arm owns it.</summary>
    Unscreened,

    /// <summary>"a data item of category numeric or numeric-edited" (§2023:15.43.3 AR1, §2023:15.58.3 AR1; SMALLEST-ALGEBRAIC's
    /// §2023:15.83.3 AR1 says "of category numeric"), the algebraic family: a category rule that
    /// <c>AlgebraicLimitBinder.BindAlgebraicFold</c> enforces in full, so there is no class screen; the operand is a numeric data
    /// item whose PICTURE alone the function reads (§2002:15.33.3 RV1), so it is no arithmetic operand and
    /// FLAG-NATIVE-ARITHMETIC never asks it.</summary>
    NumericDataItem,

    /// <summary>§2023:15.3 type 12, an ordering-name: a name the function's own binder resolves, never an operand.</summary>
    OrderingName,

    /// <summary>§2023:15.3 type 8, a locale-name: a name the function's own binder resolves, never an operand.</summary>
    LocaleName,
}
