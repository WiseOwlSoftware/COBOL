// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One run-time address fragment a statement's identification point evaluated: <paramref name="Local"/> is the
/// statement local (by identity, <see cref="MethodLocal"/>) the fragment is evaluated INTO, and exactly one of
/// <paramref name="Value"/> (a subscript, a reference-modification start or length, a window offset: the position
/// expression) or <paramref name="Cell"/> (a class's storage cell, whose root the activation machinery re-seats, §2023:14.2.3 GR8) is set.
/// The places the statement carries read the local in the fragment's stead (<c>ItemIdentification.Freeze</c>).</summary>
public sealed record IdentifiedFragment(MethodLocal Local, Position? Value, RootFieldSegment? Cell);

/// <summary>⛔ AN IDENTIFICATION POINT (DESIGN-binder-bound-tree.md, "Identification points"): the bound step that evaluates, in
/// SOURCE order, every run-time address fragment of the operands of the statement it precedes, each into a statement local
/// (<see cref="IdentifiedFragment"/>), before that statement reads or stores anything — ISO §2023:14.6.4 GR7 ("the identifiers
/// within a statement are evaluated in left to right order as the first operation of the execution of that statement"). The
/// statement's own places were rewritten by the binder to read the locals, so every reader of the bound tree before the backend sees
/// the identified places, and a backend only renders the step. The binder registers it as a pre-op of the statement
/// (<c>ProcedureBindState.PendingPreOps</c>), after every operand's own pre-ops.</summary>
public sealed record BoundIdentify(IReadOnlyList<IdentifiedFragment> Fragments) : BoundStatement;
