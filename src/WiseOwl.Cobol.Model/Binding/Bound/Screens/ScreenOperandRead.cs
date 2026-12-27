// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>The read of an identifier operand of a LINE, COLUMN or color clause of a screen description entry.</summary>
/// <param name="Steps">What the identification of the operand evaluates before the read, in order: the value of a subscript that
/// is itself a subscripted item, a function or an arithmetic expression (§2023:8.4.2.3.4 GR1b). Empty for an operand whose place is known
/// without evaluation.</param>
/// <param name="Operand">The unsigned integer item.</param>
public sealed record ScreenOperandRead(IReadOnlyList<BoundStatement> Steps, BoundOperand Operand);
