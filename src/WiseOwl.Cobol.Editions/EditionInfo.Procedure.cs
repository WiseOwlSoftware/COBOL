// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>The rules of statements, conditions, operands and intrinsic functions that differ by edition.</summary>
public readonly partial record struct EditionInfo
{
    /// <summary>Whether this is the newest edition the compiler targets, the one a compiled element has when it states none.</summary>
    public bool IsLatest => Year == Latest.Year;

    /// <summary>Whether the operand of a class condition is ruled by the class condition's own 1985 text (§1985:VI.6.3.1.2), which bars NUMERIC
    /// from an item described as alphabetic and from a group that holds a signed item. The later editions state one set of rules
    /// (§2002:8.8.4.1.3.2; §2023:8.8.4.4.3).</summary>
    public bool NumericTestBarsAlphabeticAndSignedGroup => Year < 2002;

    /// <summary>Whether an index data item may be an argument of an intrinsic function (§2002:13.16.58.2 SR9; §2023:13.18.60.3 SR10). The
    /// contexts COBOL-85 lists do not include it (§1985:VI.5.14.3 SR5).</summary>
    public bool IndexItemMayBeFunctionArgument => Year >= 2002;

    /// <summary>Whether every operand of the USING phrase of CALL is ruled by one sentence on the sections it is described in
    /// (§1985:X.5.2.3 SR3). From COBOL-2002 the rule is of the operands passed by reference and of the RETURNING item, and an
    /// address-identifier is admitted (§2002:14.8.4.2 SR3; §2023:14.9.4.3 SR3).</summary>
    public bool CallUsingHasOneSectionRule => Year < 2002;

    /// <summary>Whether the operands of MOVE, ADD and SUBTRACT CORRESPONDING shall not contain level 66 or the USAGE IS INDEX clause
    /// (§1985:VI.6.4.3 GR3). From COBOL-2002 each statement has a rule of its own.</summary>
    public bool CorrespondingBarsRenamesAndIndex => Year < 2002;

    /// <summary>Whether the composite of operands leaves out a floating-point literal: from COBOL-2014 (§2014:14.7.6 SR2). COBOL-2002 leaves out
    /// functions and the binary and floating-point usages alone (§2002:14.6.6 SR2).</summary>
    public bool CompositeLeavesOutFloatingLiterals => Year >= 2014;

    /// <summary>Whether the composite of the operands of MULTIPLY and DIVIDE is of the receiving items alone (§1985:VI.6.20.3 SR3;
    /// §1985:VI.6.11.3 SR3). From COBOL-2002 every operand is in it (§2023:14.9.26.3 SR4).</summary>
    public bool CompositeOfProductIsOfReceivers => Year < 2002;

    /// <summary>Whether the inline invocation of a method admits a returning item described with the ACTIVE-CLASS phrase: COBOL-2002 bars
    /// ANY LENGTH alone (§2002:8.4.2.4.2 SR4). COBOL-2014 adds the phrase (§2014:8.4.2.4.2 SR4; §2023:8.4.3.4.3 SR4).</summary>
    public bool InlineInvocationMayReturnActiveClass => Year < 2014;

    /// <summary>Whether the rules that place a bit item passed by reference on literal positions leave the length of its reference modification
    /// free: from COBOL-2023 for CALL, INVOKE and the function-identifier (§2023:14.9.4.3 SR6; §2023:14.9.23.3 SR12;
    /// §2023:8.4.3.2.3 SR14). COBOL-2002 and COBOL-2014 ask it of the length too (§2002:14.8.4.2 SR6; §2014:14.9.4.2 SR6).</summary>
    public bool PassedBitItemLengthIsFree => Year >= 2023;

    /// <summary>Whether TRIM has the second argument that says which characters it removes: from COBOL-2023 (§2023:15.96; §2023:E.3.3 item 31).
    /// COBOL-2014, which introduced the function, removes spaces alone.</summary>
    public bool TrimNamesItsCharacters => Year >= 2023;

    /// <summary>Whether NUMVAL-C without argument-2 and LOCALE needs a compilation unit with one currency string (§2002:15.55.2 AR4;
    /// §2023:15.68.3 AR3). COBOL-85 admits one CURRENCY SIGN clause (§1985:VI.4.5.4 GR11), so it states no such rule.</summary>
    public bool NumvalCNeedsOneCurrencyString => Year >= 2002;

    /// <summary>Whether HIGHEST-ALGEBRAIC and LOWEST-ALGEBRAIC bar the standard floating-point usages under standard arithmetic: COBOL-2014 alone
    /// (§2014:15.39.2 AR2; §2014:15.54.2 AR2). COBOL-2002 has neither the functions nor those usages, and COBOL-2023 has no
    /// ARITHMETIC IS STANDARD (§2023:E.2 item 21).</summary>
    public bool AlgebraicLimitsBarStandardFloats => Year < 2023;

    /// <summary>Whether the edition has exception conditions, which a statement of another element's SORT can raise in a declarative
    /// (§2002:14.5.12; §2023:14.9.40.4 GR17). COBOL-85 has none.</summary>
    public bool HasExceptionConditions => Year >= 2002;
}
