// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE BINDER'S IDENTIFICATION POINT (ISO §2023:14.6.4 GR7; DESIGN-binder-bound-tree.md "Identification points"): one
/// statement's operands identified ONCE, in the order the caller offers them (SOURCE order). Each operand is rewritten by
/// <see cref="ItemIdentification.Freeze(Place, IIdentificationHoist)"/>, which hands every run-time address fragment to this hoist; the hoist mints
/// a <see cref="StatementLocal"/> (<see cref="StatementLocalRole.IdentifiedOperand"/>, ordinal from the unit's
/// <see cref="ProcedureBindState.NextIdentifiedOperand"/>) and records the <see cref="IdentifiedFragment"/>. <see cref="Queue"/>
/// queues the resulting <see cref="BoundIdentify"/> before the statement; a statement with no run-time fragment queues nothing.</summary>
internal sealed class OperandIdentification(ProcedureBindState state) : IIdentificationHoist
{
    private readonly List<IdentifiedFragment> _fragments = [];

    /// <summary>The place with its run-time fragments identified into locals.</summary>
    public Place Identify(Place place) => ItemIdentification.Freeze(place, this);

    /// <summary>The optional place with its run-time fragments identified; null stays null.</summary>
    public Place? IdentifyOptional(Place? place) => place is null ? null : Identify(place);

    /// <summary>The operand with its data reference identified; a literal, a figurative or a function result has no run-time address of its own and is
    /// returned unchanged (a function result is not thereby identified: only a function-bearing subscript was hoisted at bind time).</summary>
    public BoundOperand Identify(BoundOperand op) => op is BoundFieldOperand f ? f with { Place = Identify(f.Place) } : op;

    /// <summary>The optional operand identified; null stays null.</summary>
    public BoundOperand? IdentifyOptional(BoundOperand? op) => op is null ? null : Identify(op);

    /// <summary>Queue the identification step before the statement being bound.</summary>
    public void Queue()
    {
        if (_fragments.Count > 0) state.PendingPreOps.Add(new BoundIdentify(_fragments));
    }

    Position IIdentificationHoist.Hoist(Position position)
    {
        var local = new StatementLocal(StatementLocalRole.IdentifiedOperand, state.NextIdentifiedOperand());
        _fragments.Add(new IdentifiedFragment(local, position, null));
        return new PositionLocal(local);
    }

    MethodLocal IIdentificationHoist.HoistCell(RootFieldSegment root)
    {
        var local = new StatementLocal(StatementLocalRole.IdentifiedOperand, state.NextIdentifiedOperand());
        _fragments.Add(new IdentifiedFragment(local, null, root));
        return local;
    }
}
