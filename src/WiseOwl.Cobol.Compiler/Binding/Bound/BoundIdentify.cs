// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One run-time address fragment a statement's identification point evaluated: <paramref name="Local"/> is the
/// statement local (by identity, <see cref="MethodLocal"/>) the fragment is evaluated INTO, and exactly one of
/// <paramref name="Value"/> (a subscript, a reference-modification start or length, a window offset: the position
/// expression), <paramref name="Cell"/> (a class's storage cell, whose root the activation machinery re-seats, §2023:14.2.3 GR8) or
/// <paramref name="Bounds"/> is set.
/// The places the statement carries read the local in the fragment's stead (<c>ItemIdentification.Freeze</c>).
/// <para>⛔ <paramref name="Bounds"/> IS A TEST AND NO ADDRESS: the identified place whose own bounds are tested here, a reference
/// modification against identifier-1's positions (§2023:8.4.3.3.4 GR5c) or an occurs-depending group's data-name-1 against integer-1 and
/// integer-2 (§2023:13.18.38.4 GR7). A statement that reads or stores its operand makes the test in doing so; an argument passed BY REFERENCE
/// is used by the activated element alone, after the activation the condition shall prevent, so its identification makes it
/// (<c>OperandIdentification.IdentifyShared</c>). Nothing reads the local.</para>
/// <para>⛔ <paramref name="WhenChecked"/> MAKES IT A TEST THE STATEMENT'S CHECKING DECIDES: each subscript of the place and its own bounds
/// (<c>ItemIdentification.BoundsTests</c>) are tested where the statement checks the condition the test sets, and nothing is emitted where it
/// checks none. Identification takes in the evaluation of the subscripts and of the reference modifier (§2023:14.6.4), so a subscript out of
/// range is found before a later operand of the statement is identified and before the statement stores anything.</para></summary>
public sealed record IdentifiedFragment(MethodLocal Local, Position? Value, RootFieldSegment? Cell, Place? Bounds = null, bool WhenChecked = false);

/// <summary>⛔ AN IDENTIFICATION POINT (DESIGN-binder-bound-tree.md, "Identification points"): the bound step that evaluates, in
/// SOURCE order, every run-time address fragment of the operands of the statement it precedes, each into a statement local
/// (<see cref="IdentifiedFragment"/>), before that statement reads or stores anything — ISO §2023:14.6.4 GR7 ("the identifiers
/// within a statement are evaluated in left to right order as the first operation of the execution of that statement"). The
/// statement's own places were rewritten by the binder to read the locals, so every reader of the bound tree before the backend sees
/// the identified places, and a backend only renders the step. The binder registers it as a pre-op of the statement
/// (<c>ProcedureBindState.PendingPreOps</c>), after every operand's own pre-ops.
///
/// <para>⛔ <paramref name="Again"/> IS THE SAME STEP RUN A SECOND TIME, as an ASSIGNMENT into locals an earlier step of the statement declared: a rule that
/// identifies an item again at a point of its own (INITIALIZE's implicit statement per identifier-1, §2023:14.9.20.4 GR3: "the same as if a separate
/// INITIALIZE statement had been written for each identifier-1 in the same order") re-evaluates each fragment into the local the statement-start step
/// holds it in, so a reader of the identified place afterwards (a debugging section's DEBUG-SUB-n and DEBUG-CONTENTS) describes the occurrence it identified.</para></summary>
public sealed record BoundIdentify(IReadOnlyList<IdentifiedFragment> Fragments, bool Again = false) : BoundStatement;
