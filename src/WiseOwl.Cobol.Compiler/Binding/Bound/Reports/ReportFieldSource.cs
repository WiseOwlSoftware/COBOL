// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Reports;

/// <summary>A printable item's value source, by clause kind.</summary>
public closed record ReportFieldSource
{
    /// <summary>Where the SOURCE operand stands; unset for a literal and a sum counter.</summary>
    public DiagnosticCursor At { get; init; }

    /// <summary>The words the SOURCE operand writes, or null for a literal and a sum counter: which VARYING counters it names.</summary>
    public WrittenWords? Words { get; init; }

    /// <summary>The operand-evaluation steps the SOURCE operand's value needs before each evaluation — a function
    /// activation, a §2023:15.4 subscript temporary store — or null. Bound with the operand, outside every
    /// statement, and run by the compose before the placement that reads the value and by a rolled addition before it
    /// adds it (§2023:13.18.53.4 GR1/GR2, §2023:13.18.54.4 GR6).</summary>
    public IReadOnlyList<BoundStatement>? Steps { get; set; }
}

/// <summary>ONE format-4 VALUE clause operand (raw operand text — figurative word or literal; ISO §2023:13.18.63.2
/// format 4). A multi-operand clause contributes one of these PER OPERAND to
/// <see cref="ReportFieldModel.Sources"/> — the raw text of the operands is never glued together.</summary>
public sealed record FieldValueSource(string Raw) : ReportFieldSource;

/// <summary>A SOURCE clause <b>identifier-1</b> (ISO §2023:13.18.53.2), kept as the WRITTEN REFERENCE and bound in the
/// PROCEDURE phase through the ONE operand binder a MOVE's sending operand takes (<c>OperandBinder.FieldOperand</c>)
/// — which is §2023:13.18.53.4 GR1's "sending operand of an implicit MOVE statement" said as code. That one binder is the
/// only place that knows every shape an identifier-1 can have: a subscript, a reference-modification, a LINE-COUNTER
/// or PAGE-COUNTER of this or another report (§2023:8.4.2.2.3 SR9/SR10), a sum counter of the current report (§2023:13.18.53.3
/// SR4), a VARYING counter in scope (§2023:13.18.64.3 SR2) and a constant-name (§2023:13.10.3 SR2).
/// (The identifier arm does not capture name + qualifiers at data bind and look the name up in ordinary storage: each of those shapes would then be a separate staged refusal of legal source.)
/// <para>The identifier as written (<see cref="ClauseSyntax.SourceIdentifiers"/>) is a <c>dataReference</c> (<see cref="IsDataReference"/>), or a function-identifier, inline method
/// invocation, object-view or SELF / SUPER written as the whole operand (<c>SoleOperand.TemporaryIdentifier</c>). Each is an
/// identifier (§2023:8.4.3.1.2), so each is identifier-1 and never arithmetic-expression-1: §2023:15.2 lets a function "be
/// used anywhere a sending data item of that class and category may be specified", and §1985:IV.4.3.8.3.3 SR3 admits an
/// alphanumeric function wherever an identifier is (`SOURCE FUNCTION UPPER-CASE(T)` was refused as an
/// arithmetic expression at every edition).</para>
/// <para><see cref="Value"/> is null until that bind; a screen that already named its rule sets
/// <see cref="Rejected"/>, so the rejected words are never bound or reported twice (the
/// <see cref="FieldComputeSource.Rejected"/> discipline).</para></summary>
public sealed record FieldReferenceSource(string Written) : ReportFieldSource
{
    /// <summary>True for a reference to a data item; false for an identifier whose value is a temporary item: a function-identifier, an
    /// inline method invocation, an object view, SELF or SUPER.</summary>
    public required bool IsDataReference { get; init; }

    /// <summary>The bound sending operand (procedure phase).</summary>
    public BoundOperand? Value { get; set; }

    /// <summary>A screen has already rejected this operand and named its rule.</summary>
    public bool Rejected { get; set; }
}

/// <summary>A SOURCE clause operand that is an <b>arithmetic-expression-1</b> (ISO §2023:13.18.53.2), or an
/// identifier-1 written WITH the ROUNDED phrase — §2023:13.18.53.3 SR5: "If identifier-1 is specified with the
/// ROUNDED phrase, it is considered to be an arithmetic-expression." Its rule is §2023:13.18.53.4 GR2:
/// "Arithmetic-expression-1 specifies the operand of an implicit COMPUTE statement that is executed implicitly
/// whenever the associated item is printed. If the ROUNDED phrase is specified, the implicit COMPUTE statement
/// has the corresponding ROUNDED phrase."
/// <para>The operand is kept as WRITTEN (<see cref="ClauseSyntax.SourceExpressions"/>) and bound in the PROCEDURE phase through the ONE expression
/// binder — the same route the SUM addend takes, and for the same reason: a subscript may
/// be an index-name or an expression and has no value at data bind.</para></summary>
public sealed record FieldComputeSource(string Written) : ReportFieldSource
{
    /// <summary>Whether the clause has the ROUNDED phrase (§2023:13.18.53.2's trailing <c>[ rounded-phrase ]</c>, §2023:14.7.4); without
    /// it GR2's implicit COMPUTE has no ROUNDED phrase and the transfer truncates (§2023:14.7.4.3 GR2).</summary>
    public required bool HasRoundedPhrase { get; init; }

    /// <summary>The bound expression (procedure phase); null when a screen rejected the operand.</summary>
    public BoundExpr? Value { get; set; }

    /// <summary>A screen has already rejected this operand and named its rule: no binding, no emission, and no
    /// second diagnostic about the same words (the <c>ReportSumAddend.Rejected</c> discipline).</summary>
    public bool Rejected { get; set; }

    /// <summary>The rounding mode the ROUNDED phrase selects (§2023:14.7.4.3), resolved in the procedure phase
    /// through the ONE <c>ArithmeticReceiverBinder.RoundingOf</c>.</summary>
    public WiseOwl.Cobol.Runtime.CobolRounding Rounding { get; set; } = WiseOwl.Cobol.Runtime.CobolRounding.Truncation;
}

/// <summary>The printable face of a SUM entry (ISO §2023:13.18.54.4 GR4 — the sum counter acts as the source item).
/// <paramref name="CounterId"/> is the counter's ENTRY ORDINAL (GR1; <see cref="ReportSumModel.Id"/>), never a
/// data-name — two entries may legally carry the same one.</summary>
public sealed record FieldSumSource(int CounterId) : ReportFieldSource;
