// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What one <c>integer-n</c> operand position of a general format admits.</summary>
internal enum IntegerSlotKind
{
    /// <summary>§2023:5.5 SR1's default: "unsigned and nonzero". The unsigned half is the grammar's own shape
    /// (<c>integerLiteral : INTEGERLIT</c>); the nonzero half is checked by <c>IntegerOperandPass</c>.</summary>
    NonZero,

    /// <summary>An associated rule "otherwise specifies": zero is permitted, and <see cref="IntegerSlot.Basis"/>
    /// names the rule that says so.</summary>
    ZeroPermitted,

    /// <summary>The grammar spells the operand with <c>integerLiteral</c>, but the standard does not print it as
    /// an <c>integer-n</c> of an ISO general format this pass governs: its range is its own rule, owned elsewhere
    /// (<see cref="IntegerSlot.Basis"/> says which and where).</summary>
    NotGoverned,
}

/// <summary>One operand position's classification, and the rule (or reason) that decides it.</summary>
/// <param name="Kind">What the standard admits at the position.</param>
/// <param name="Basis">The rule that decides it, or for an ungoverned position the reason and the owner of its
/// range.</param>
/// <param name="Since">For a <see cref="IntegerSlotKind.ZeroPermitted"/> slot, the first edition (a year,
/// <see cref="EditionContext.DialectLevel"/>) whose text carries the rule that permits zero; below it the slot is the
/// default, nonzero (§1985:III.2: an integer is "neither signed nor zero unless explicitly allowed by the rules for that
/// format"). A value of 0 means every edition; it is 0 for every other kind.</param>
internal readonly record struct IntegerSlot(IntegerSlotKind Kind, string Basis, int Since = 0)
{
    internal static readonly IntegerSlot Default = new(IntegerSlotKind.NonZero, "ISO §2023:5.5 1)");
    internal static IntegerSlot Zero(string basis) => new(IntegerSlotKind.ZeroPermitted, basis);

    /// <summary>Zero permitted by a rule that first appears in edition <paramref name="since"/>.</summary>
    internal static IntegerSlot ZeroFrom(int since, string basis) => new(IntegerSlotKind.ZeroPermitted, basis, since);
    internal static IntegerSlot Not(string reason) => new(IntegerSlotKind.NotGoverned, reason);

    /// <summary>This slot at the targeted edition: a zero-permitting rule the edition does not have is the default.</summary>
    internal IntegerSlot At(int dialectLevel) =>
        Kind == IntegerSlotKind.ZeroPermitted && !new EditionWindow(Since).IsInForceAt(dialectLevel) ? Default : this;
}
