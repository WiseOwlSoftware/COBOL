// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One ISO §2023:8.8.4.4.3 OPERAND rule, as a member of the set a class-condition alternative carries.
/// Each member is a rule of the standard's own shape — "shall reference a data item whose usage is …",
/// "shall not be specified if the category … is …" — so the alternative table below states WHICH rules name
/// an alternative and this enum states WHAT each rule says, once.</summary>
internal enum ClassOperandRule
{
    /// <summary>§2023:8.8.4.4.3 SR4 — "ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, or class-name-1 shall not be
    /// specified if the category of the data item referenced by identifier-1 is boolean, numeric, or
    /// numeric-edited." ⚠ alphabet-name-1 is NOT in this rule's list, which is why the alphabet-name
    /// alternative carries its own <see cref="ClassConditionModel.AlphabetName"/> kind rather than being folded
    /// onto the class-name one (it was: one kind served both, so broadening SR4 from its boolean half to the
    /// rule as written would have rejected `IF NUM-ITEM IS SOME-ALPHABET`, which SR4 does not name).</summary>
    NotBooleanNumericOrNumericEdited,

    /// <summary>§2023:8.8.4.4.3 SR5 — "BOOLEAN shall not be specified if the category of the data item referenced by
    /// identifier-1 is numeric or numeric-edited." One category short of SR4's list, deliberately: a BOOLEAN
    /// class test over a category-boolean item is the ordinary case.</summary>
    NotNumericOrNumericEdited,

    /// <summary>§2023:8.8.4.4.3 SR3 — "If the alphabet-name-1, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER,
    /// BOOLEAN, or class-name-1 phrase is specified, identifier-1 shall reference a data-item whose usage is
    /// display or national."</summary>
    UsageDisplayOrNational,

    /// <summary>§2023:8.8.4.4.3 SR8 — "If the NUMERIC phrase is specified, identifier-1 shall reference a data item
    /// whose usage is display or national or whose category is numeric." SR3's rule with the category escape,
    /// which is why NUMERIC is absent from SR3's list and present here.</summary>
    NumericUsageOrCategory,

    /// <summary>§2023:8.8.4.4.3 SR6 — "If FARTHEST-FROM-ZERO, IN-ARITHMETIC-RANGE, or NEAREST-TO-ZERO is specified,
    /// identifier-1 shall reference a data item whose category is numeric." A POSITIVE requirement, unlike SR3–SR5
    /// and SR8: an alphanumeric group and a reference-modified slice (category alphanumeric, §2023:8.4.3.3.4 GR6c)
    /// BREAK it — the operand's CATEGORY is asked, never its base item's.</summary>
    NumericCategory,

    /// <summary>§2023:8.8.4.4.3 SR7 — "If the FLOAT-INFINITY, FLOAT-NOT-A-NUMBER, FLOAT-NOT-A-NUMBER-QUIET, or
    /// FLOAT-NOT-A-NUMBER-SIGNALING phrase is specified, identifier-1 shall reference a data item described with a
    /// standard floating-point usage." STANDARD — §2023:3.166's FLOAT-BINARY-32/-64/-128 and §2023:3.167's
    /// FLOAT-DECIMAL-16/-34, read from <see cref="UsageFamilies"/> — so FLOAT-SHORT / FLOAT-LONG / FLOAT-EXTENDED /
    /// COMP-1 / COMP-2 break it, exactly as they break the SET Format 15 twin, §2023:14.9.39.3 SR32.</summary>
    StandardFloatUsage,

    /// <summary>§1985:VI.6.3.1.2 — "The ALPHABETIC test cannot be used with an item whose data description describes the item
    /// as numeric" (ALPHABETIC-LOWER, ALPHABETIC-UPPER and class-name-1 the same). The COBOL-85 arm of
    /// <see cref="NotBooleanNumericOrNumericEdited"/>: a numeric edited item is of the alphanumeric class (§1985:IV.4.3.3), so
    /// it is tested by content, and there is no boolean category.</summary>
    NotNumeric1985,

    /// <summary>§1985:VI.6.3.1.2 — "The NUMERIC test cannot be used with an item whose data description describes the item as
    /// alphabetic or as a group item composed of elementary items whose data description indicates the presence of
    /// operational sign(s)." ISO/IEC 1989:2002 dropped both bars.</summary>
    NumericNotAlphabeticOrSignedGroup1985,

    /// <summary>§1985:VI.6.3.1.2 — "Identifier-1 must reference a data item whose usage is explicitly or implicitly DISPLAY. If
    /// identifier-1 is a function-identifier, it must reference an alphanumeric function." It names every alternative,
    /// NUMERIC included: the category escape of <see cref="NumericUsageOrCategory"/> is the 2002 rule.</summary>
    UsageDisplay1985,
}
