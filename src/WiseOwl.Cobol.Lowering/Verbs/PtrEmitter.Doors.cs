// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE POINTER FAMILY'S TEXT DOORS (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the address-identifier values as holes, for the callers that still compose C#
/// text (an object-oriented argument, a relation condition's text door). Each is the node of its tree twin as a hole; the doors die with their callers at the switchover.
/// </summary>
internal sealed partial class PtrEmitter
{
    /// <summary><see cref="AddressOf"/> as a hole.</summary>
    public string AddressOfText(BoundAddressOf a) => EmitHole.Text(AddressOf(a));

    /// <summary><see cref="ProgramAddress"/> as a hole.</summary>
    public string ProgramAddressText(BoundProgramAddress pa, bool callArgument) => EmitHole.Text(ProgramAddress(pa, callArgument));

    /// <summary><see cref="AddressOperand"/> as a hole.</summary>
    public string AddressOperandText(BoundAddressOperand a) => EmitHole.Text(AddressOperand(a));
}
