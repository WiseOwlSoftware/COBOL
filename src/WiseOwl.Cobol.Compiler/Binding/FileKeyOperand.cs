// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>ONE operand of a file control entry, as the screen sees it: the clause's data-name-1 as WRITTEN
/// (<paramref name="Name"/>, null when the clause is absent), what it resolved to (<paramref name="Item"/>, null
/// when it referenced nothing describable), and the cursor its rules report at.
/// <para>An ABSENT clause is an operand too — with a null name — because §2023:12.4.5.1's required members and
/// §2023:12.4.5.2 SR10 are violated by the absence itself. Modelling absence as a missing operand instead would need a
/// second kind of rule and a second arm to dispatch on, which is the shape this file exists to avoid.</para>
/// <para><paramref name="ClauseFace"/> is the clause's name as the standard prints it, and it is the ONLY
/// spelling of it: every message below renders it rather than repeating a literal, so a role and its
/// diagnostics cannot drift apart.</para>
/// <para>⛔ A SOURCE-PHRASE CLAUSE IS ONE OPERAND PER data-name-2 (kb/Work PB1099 Q1). §2023:12.4.5.12.3 SR1–SR4 and
/// §2023:12.4.5.6.3 SR1–SR3/SR5 are each stated of "data-name-1 and data-name-2" (or "each data-name-2"), so the rows
/// that screen data-name-1 screen every data-name-2 by the same predicate — <paramref name="Source"/> is the
/// phrase and <paramref name="SourceIndex"/> the operand's position in it (−1 for data-name-1). A rule about the
/// CLAUSE rather than an operand — the §2023:12.4.5.2 SR8 placement rows, SR4's coincidence, SR7's SUPPRESS WHEN —
/// asks only the clause's <see cref="IsClauseHead"/> operand, so a clause is reported once whatever its
/// operand count.</para>
/// <para><paramref name="SuppressWhen"/> is an ALTERNATE RECORD KEY clause's SUPPRESS WHEN literal-1 as read
/// (§2023:12.4.5.6.3 SR7's subject); null on every other role, on a clause without the phrase, and on every
/// data-name-2 after the first.</para>
/// <para><paramref name="Ordinal"/> is an ALTERNATE RECORD KEY clause's position among the entry's alternate
/// clauses as written — what lets §2023:12.4.5.6.3 SR4's "another alternate record key" exclude the clause itself
/// without excluding a SECOND clause that names the same item; 0 on every other role.</para>
/// <para><paramref name="Edition"/> is the edition the entry is compiled under: a rule worded "category alphanumeric" is asked
/// through <see cref="ItemCategory.IsAlphanumeric(DataItem, EditionInfo)"/>, which admits an alphabetic item at COBOL-2002 alone
/// (§2002:8.5.2.1; kb/Work PB5871).</para>
/// <para><paramref name="Refused"/>: this operand was refused and reported while it was resolved, so no row speaks about it
/// again (<see cref="FileControlKeyScreen.Screen"/>).</para></summary>
internal readonly record struct FileKeyOperand(
    FileKeyRole Role, string ClauseFace, string? Name, DataItem? Item, DiagnosticCursor At, EditionInfo Edition,
    SuppressWhenOperand? SuppressWhen = null, int Ordinal = 0, RecordKeySource? Source = null, int SourceIndex = -1,
    IReadOnlyList<int>? Subscripts = null, bool Refused = false)
{
    /// <summary>The occurrence of <see cref="Item"/> the operand's integer-literal subscripts select (COBOL-2002, §2002:5.1.3;
    /// kb/Work PB5602): empty when none was written.</summary>
    public IReadOnlyList<int> Occurrence => Subscripts ?? [];

    /// <summary>The operand the clause-level rules ask: data-name-1, or the first data-name-2 of a SOURCE phrase.</summary>
    public bool IsClauseHead => SourceIndex <= 0;

    /// <summary>Which operand of the general format this is, as a message names it.</summary>
    public string OperandFace => Source is null ? "data-name-1" : "data-name-2";

    /// <summary>The operand as a message names it: data-name-1, or <c>record-key-name-1 SOURCE … data-name-2</c>.</summary>
    public string Written => Source is null ? $"'{Name}'" : $"'{Source.Name}' SOURCE operand '{Name}'";

    /// <summary>The first data-name-2 as a message names it — the operand the same-category rows compare against:
    /// its name and what it is, or the bare phrase on an operand that carries no SOURCE phrase.</summary>
    public string FirstSourceFace => Source?.Operands[0] is { Item: { } first } op
        ? $"'{op.Operand.Name}' is {ItemCategory.Face(first)}" : "the first data-name-2 is of another category";

    /// <summary>§2023:12.4.5.12.3 SR2 / §2023:12.4.5.6.3 SR2's last sentence — "All occurrences of data-name-2 shall be of the
    /// same category" — broken by this data-name-2 when its category differs from the FIRST data-name-2's (the one
    /// record-key-name-1 takes its class and category from, SR5 / SR6). Only an operand both of whose items are of a
    /// category SR2 admits is compared: SR2's own category row speaks about any other.</summary>
    public bool CategoryDiffersFromFirstSource =>
        Source is not null && SourceIndex > 0 && Item is { } mine && Source.Operands[0].Item is { } first
        && ItemCategory.IsAlphanumericOrNational(mine, Edition) && ItemCategory.IsAlphanumericOrNational(first, Edition)
        && ItemCategory.IsAlphanumeric(mine, Edition) != ItemCategory.IsAlphanumeric(first, Edition);
}
