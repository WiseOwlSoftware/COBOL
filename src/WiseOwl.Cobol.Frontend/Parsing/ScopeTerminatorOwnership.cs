// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Which open statement owns an explicit scope terminator (<see cref="ParserGrammarFacts.ScopeTerminator"/>).</summary>
internal static class ScopeTerminatorOwnership
{
    /// <summary>The explicit scope terminator (ISO §2023:14.5.3.2) a token TYPE is when no open statement owns it: keyed on
    /// the type and on the statement rules the ATN says can match it, never on the word's spelling, so
    /// END-SEARCH closes both SEARCH rules and a word that closes no statement (END-OF-PAGE, a user word spelled END-…)
    /// is no terminator at all. Null where the type is no terminator, an open rule (<paramref name="openRules"/>, the
    /// position's <see cref="OffendingPosition.OpenRules"/>) owns it, or the open rules are unknown. The one question
    /// hint 13 (COBOL0306) and the §2023:8.9 decision (<c>CobolErrorStrategy.ReservedWordUse</c>) ask.</summary>
    internal static ScopeTerminatorInfo? UnownedScopeTerminator(int tokenType, string[]? openRules)
        => ParserGrammarFacts.ScopeTerminator(tokenType) is { } terminator && openRules is not null
           && !openRules.Any(terminator.Statements.Contains)
            ? terminator
            : null;
}
