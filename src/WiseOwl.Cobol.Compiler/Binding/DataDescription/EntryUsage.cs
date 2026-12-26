// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>What the USAGE clause of one data description entry says (ISO §2023:13.18.60), resolved once: the clause the entry binds
/// (<see cref="UsageClauseRules.BoundUsageClause"/>), its keyword, the usage it names, and what its phrases add. A rule that refuses an operand
/// clears it here.</summary>
internal sealed class EntryUsage(Core.UsageClauseContext? clause, string? keyword, Usage usage, bool refused)
{
    internal Core.UsageClauseContext? Clause { get; } = clause;

    /// <summary>The usage word (<see cref="UsageClauseRules.UsageKeyword"/>), or null when the entry writes no USAGE clause.</summary>
    internal string? Keyword { get; } = keyword;

    internal Usage Usage { get; } = usage;

    /// <summary>A usage the edition in force lacks (a 2002 usage at COBOL-85, a 2014 one at 2002): its introduction gate is the
    /// entry's one report, so the rules written about the usage — §2023:13.16.3 SR8 and SR10, the TO phrases of
    /// §2023:13.18.60.2 — are not asked of it, and the entry binds as a refused description (kb/Work PB7430).</summary>
    internal bool Refused { get; } = refused;

    /// <summary>The optional phrases the usage admits (<see cref="UsageClauseRules.ScreenUsagePhrases"/>).</summary>
    internal UsageClausePhrases Phrases { get; set; }

    /// <summary>Type-name-1 of <c>POINTER [TO type-name-1]</c>.</summary>
    internal string? RestrictedTypeName { get; set; }

    /// <summary>The operand of <c>PROGRAM-POINTER [TO program-prototype-name-1]</c> or <c>FUNCTION-POINTER TO function-prototype-name-1</c>:
    /// ONE field for BOTH prototype carriers (§2023:14.9.39.3 SR20 and SR22 are one same-signature rule over two carriers; the CATEGORY says
    /// which namespace resolves the name).</summary>
    internal string? RestrictedPrototypeName { get; set; }

    /// <summary>The §2023:13.18.60.2 description of USAGE OBJECT REFERENCE.</summary>
    internal ObjectRefDescriptor ObjectReference { get; set; } = ObjectRefDescriptor.Universal;
}
