// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

using Core = CobolParserCore;

/// <summary>
/// One data description entry AS WRITTEN: its place and name, and what each clause of its clause list says (ISO §2023:13.16.2 format 1).
/// <see cref="EntryClauseReader"/> fills it from the parse tree and the rules of each clause group read it. A rule that refuses a clause
/// CLEARS it here, so the entry binds as though the clause had not been written, under an already-failed compile;
/// <see cref="DataEntryBinder"/> builds the <see cref="DataItem"/> from what is left. <see cref="Written"/> alone keeps every clause,
/// because a syntax rule asks what was SPECIFIED.
/// </summary>
internal sealed class EntryClauses(Core.DataDescriptionEntryContext entry, int level, bool levelRefused, EntrySection section)
{
    internal Core.DataDescriptionEntryContext Entry { get; } = entry;

    /// <summary>The entry's level-number, or, when <see cref="LevelRefused"/>, the place <see cref="EntryRunWalk"/> gives the entry.</summary>
    internal int Level { get; } = level;
    internal bool LevelRefused { get; } = levelRefused;
    internal EntrySection Section { get; } = section;

    internal string? CobolName { get; init; }
    internal bool IsFiller { get; init; }

    /// <summary>The name a diagnostic about this entry prints: the declaring token as written, or FILLER.</summary>
    internal required string Name { get; init; }

    /// <summary>The entry as the subject of a diagnostic: <c>data item 'X'</c>.</summary>
    internal required string Where { get; init; }

    internal required string ClrName { get; init; }

    /// <summary>The §2023:13.16.2 Format-1 clause slots this entry WRITES. ⛔ THE operand of every §2023:13.16.3
    /// permitted-set rule: SR12, SR13, SR17, SR18 are all "…in the same data description entry…" rules
    /// over the WHOLE clause list. Read from the CST rather than reconstructed from the clauses below, because a syntax rule
    /// asks what was SPECIFIED and several of them are CLEARED by their own recovery paths.</summary>
    internal DataClauseKind Written { get; init; }

    /// <summary>The clauses the reference-composition screen refused (§2023:13.16.3 SR12 / SR14): dropped, never decoded.</summary>
    internal DataClauseKind CompositionRefused { get; init; }

    /// <summary>The clauses the clause-placement screen refused (<see cref="EntryClausePlacement.ScreenEntry"/>).</summary>
    internal DataClauseKind PlacementRefused { get; set; }

    // ── PICTURE (§2023:13.18.40) ──

    internal string? PictureText { get; set; }

    /// <summary>The PICTURE string's token, where a repetition constant-name is written.</summary>
    internal Antlr4.Runtime.IToken? PictureToken { get; set; }

    /// <summary>The EDITING phrases (§2023:13.18.40.2), for <see cref="PictureAnalyzer"/>.</summary>
    internal List<EditingPhraseSpec>? EditingSpecs { get; set; }

    /// <summary>The LOCALE phrase of format 2 (§2023:13.18.40.2).</summary>
    internal LocaleEditSpec? PictureLocale { get; set; }

    // ── USAGE and GROUP-USAGE (§2023:13.18.60, §2023:13.18.29) ──

    /// <summary>The entry's first USAGE clause. §2023:13.18.60.3 SR21's subject is the SET of usage clauses in the entry, split in two so
    /// that the overwhelmingly common ONE-clause entry allocates nothing.</summary>
    internal Core.UsageClauseContext? FirstUsage { get; set; }

    /// <summary>The USAGE clauses after the first; null unless a SECOND clause is written.</summary>
    internal List<Core.UsageClauseContext>? ExtraUsages { get; set; }

    internal GroupUsage GroupUsage { get; set; } = GroupUsage.None;

    // ── VALUE (§2023:13.18.63) ──

    internal string? RawValue { get; set; }

    /// <summary>The phrases of a Format 2 (table) VALUE clause (§2023:13.18.63.2).</summary>
    internal List<TableValueSpec>? TableValues { get; set; }

    /// <summary>A Format 1 VALUE clause with more than one operand and no FROM phrase (<see cref="ValueClauseReader.RefuseLiteralList"/>).</summary>
    internal bool ValueIsLiteralList { get; set; }

    // ── OCCURS (§2023:13.18.38) ──

    /// <summary>The OCCURS clause, whose bounds bind after the item exists (<see cref="EntryRunWalk"/>).</summary>
    internal Core.OccursClauseContext? Occurs { get; set; }
    internal List<string> IndexNames { get; } = [];
    internal List<string> IndexNamesWritten { get; } = [];

    // ── REDEFINES (§2023:13.18.44) ──

    internal string? RedefinesTargetName { get; set; }

    /// <summary>Data-name-2 as written: its occurrence, for the listing.</summary>
    internal Core.DataReferenceContext? RedefinesWritten { get; set; }

    // ── TYPEDEF, TYPE and SAME AS (§2023:13.18.58, §2023:13.18.57, §2023:13.18.49) ──

    internal bool IsTypedef { get; set; }
    internal bool TypedefStrong { get; set; }

    /// <summary>TYPE IS type-name: the type this entry clones, expanded post-build.</summary>
    internal string? TypeRefName { get; set; }

    /// <summary>SAME AS data-name-1 and its OF/IN qualifiers: the entry this one copies, expanded post-build.</summary>
    internal WrittenDataName? SameAs { get; set; }

    /// <summary>Data-name-1 of the SAME AS clause as written, its subscripts included.</summary>
    internal Core.DataReferenceContext? SameAsWritten { get; set; }

    // ── ANY LENGTH (§2023:13.18.2) and DYNAMIC LENGTH (§2023:13.18.19) ──

    internal bool IsAnyLength { get; set; }
    internal bool IsDynamicLength { get; set; }

    /// <summary>Integer-1 of the LIMIT phrase (§2023:13.18.19.4 GR2); null when the phrase is absent.</summary>
    internal Int128? LengthLimit { get; set; }

    /// <summary>Integer-1 AS WRITTEN, for the COBOL2027 report.</summary>
    internal string LengthLimitText { get; set; } = "";

    /// <summary>The optional dynamic-length-structure-name-1 (§2023:13.18.19.2).</summary>
    internal string? LengthStructureName { get; set; }

    /// <summary>Where <see cref="LengthStructureName"/> is written: its §2023:8.3.2.2 use.</summary>
    internal Antlr4.Runtime.ParserRuleContext? LengthStructureAt { get; set; }

    // ── The other clauses ──

    /// <summary>The EXTERNAL clause (§2023:13.18.22), whose <c>AS literal-1</c> names the record.</summary>
    internal Core.ExternalClauseContext? External { get; set; }

    internal SignSpec? OwnSign { get; set; }
    internal bool Justified { get; set; }
    internal bool BlankWhenZero { get; set; }
    internal SynchronizedPhrase? Synchronized { get; set; }

    /// <summary>ALIGNED (§2023:13.18.1): bit alignment at the first bit of the first available byte.</summary>
    internal bool IsAligned { get; set; }

    /// <summary>BASED (§2023:13.18.5): a storage template.</summary>
    internal bool IsBased { get; set; }

    /// <summary>CONSTANT RECORD (§2023:13.18.15): a structured constant.</summary>
    internal bool IsConstantRecord { get; set; }

    internal PropertyClauseSpec? Property { get; set; }

    /// <summary>SELECT WHEN (§2023:13.18.51): the record description entry's selection condition.</summary>
    internal SelectWhenSpec? SelectWhen { get; set; }

    /// <summary>The validation-clauses group (§2023:13.16.2), in the order written.</summary>
    internal List<Antlr4.Runtime.ParserRuleContext>? Validation { get; set; }

    /// <summary>How many of <see cref="Validation"/> stand before the TYPE clause (<see cref="ValidationClauses.BeforeTypeClause"/>).</summary>
    internal int ValidationBeforeType { get; set; }
}
