// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>ONE SUM addend written as <c>identifier-1</c> (ISO §2023:13.18.54.3 SR1 — "Each data-name-1,
/// identifier-1 or arithmetic-expression-1 is an addend"), kept as the WRITTEN REFERENCE rather than a resolved
/// item. §2023:8.4.3.1.2 Format 2 makes an identifier a <i>qualified-data-name-with-subscripts</i>, so the subscript
/// is part of the reference and can be evaluated only where the ordinary identifier machinery lives — the
/// procedure phase. The reference (<see cref="ClauseSyntax.SumAddends"/>) is bound there through the ONE expression binder into <see cref="Value"/>;
/// <see cref="Operand"/> (the written data-name and its qualifiers) answers the DATA-phase question (which arm of SR4/SR5 this is)
/// and <see cref="Item"/> is what that lookup found.
/// <para>⛔ The addend is not captured by <c>KeyReference</c> — base word + qualifiers, with
/// the subscript and the reference modification dropped on the floor — that would let <c>SUM WS-CELL(2)</c> compile and
/// then ABORT at run time in the addend delegate, and <c>SUM WS-TXT(1:2)</c> silently sum the whole
/// item.</para></summary>
public sealed class ReportSumAddend
{
    /// <summary>Where the operand stands: the position of a diagnostic about it.</summary>
    public required DiagnosticCursor At { get; init; }

    /// <summary>The words the operand writes: which VARYING counters a subscript of it names.</summary>
    public required WrittenWords Words { get; init; }

    /// <summary>True when the addend is written as arithmetic-expression-1 (ISO §2023:13.18.54.3 SR1's third form), whose rules are SR6's
    /// rather than SR4/SR5's — the §2023:13.18.54.4 GR3 COMPUTE-with-ON-SIZE-ERROR accumulation rather than GR3's ADD; false when it is
    /// the bare reference of SR1's first two forms.</summary>
    public required bool IsExpression { get; init; }

    /// <summary>The addend's data-name and IN/OF qualifiers as written (empty for an arithmetic-expression-1): only the symbol table
    /// resolves it (<c>SymbolTable.IdentifyDataName</c>).</summary>
    public required WrittenDataName Operand { get; init; }
    /// <summary>The operand exactly as written — what every diagnostic about it quotes.</summary>
    public required string Written { get; init; }
    /// <summary>The item the base name resolves to (the SR5 screen's subject); null when the addend was
    /// rejected or staged, in which case <see cref="Value"/> stays null and the emitter stays loud.</summary>
    public DataItem? Item { get; set; }
    /// <summary>A screen has already rejected this operand and named its rule: no resolution, no binding, no
    /// emission, and above all NO SECOND DIAGNOSTIC about the same words.</summary>
    public bool Rejected { get; set; }
    /// <summary>The addend's value, bound in the procedure phase through <c>ArithmeticExpressionBinder.BindExpr</c> — the
    /// same route a procedure-division identifier takes, so subscripts (literal, index-name or expression) and
    /// qualification are resolved by the ONE machinery. Null when a screen already rejected the operand.</summary>
    public BoundExpr? Value { get; set; }

    /// <summary>⛔ THIS ADDEND IS DATA-NAME-1 — A ROLLED TOTAL (ISO §2023:13.18.54.3 SR4): the name of an
    /// entry in the report section, whose value §2023:13.18.54.4 GR6 adds when ITS group is processed (GR7 a)/b)) rather
    /// than when a GENERATE is executed, so it has no <see cref="Value"/> of its own to bind and the emitter's
    /// GENERATE-driven addition leaves it out. Set by the one resolution (<c>ResolveSumAddend</c>).</summary>
    public bool Rolled { get; set; }

    /// <summary>The occurrences of data-name-1 this addend adds into THE COUNTER OCCURRENCE THAT OWNS IT — §2023:13.18.54.4
    /// GR8: "each occurrence of the addend is added into the corresponding occurrence of the sum counter" when both
    /// have the same number of levels of repetition, and when the addend has more, "forming the total of a complete
    /// table of occurrences of the addend at one or more levels into each occurrence of the sum counter". One
    /// addition per occurrence listed; a non-repeating addend is the one occurrence of every counter occurrence.</summary>
    public List<ReportItemOccurrence> RolledFrom { get; } = [];
}
