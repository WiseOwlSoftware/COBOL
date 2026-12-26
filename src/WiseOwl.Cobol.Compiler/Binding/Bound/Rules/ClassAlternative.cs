// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>One alternative of the ISO §2023:8.8.4.4.2 class-condition general format: the tag the bound node and
/// the renderer key on, the phrase a diagnostic names it by, and the §2023:8.8.4.4.3 rules that name it — in the
/// order they are APPLIED, category rules before usage rules, so an operand that breaks both is reported
/// against the rule that speaks about its category. <c>Rules1985</c> is the alternative's §1985:VI.6.3.1.2 rule set
/// (ISO/IEC 1989:2002 8.8.4.1.3.2 already states the 2023 set); an alternative the 1985 format does not print carries
/// none, its construct gate refusing it there.</summary>
internal readonly record struct ClassAlternative(char Kind, string Spelling, ClassOperandRule[] Rules,
    ClassOperandRule[]? Rules1985 = null)
{
    /// <summary>The rules this alternative's operand answers to in <paramref name="edition"/>.</summary>
    public ClassOperandRule[] RulesAt(EditionInfo edition) => edition.NumericTestBarsAlphabeticAndSignedGroup && Rules1985 is { } r ? r : Rules;
}
