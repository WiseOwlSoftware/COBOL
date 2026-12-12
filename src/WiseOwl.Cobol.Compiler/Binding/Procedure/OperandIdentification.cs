// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>⛔ THE BINDER'S IDENTIFICATION POINT (ISO §2023:14.6.4 GR7; DESIGN-binder-bound-tree.md "Identification points"): one
/// statement's operands identified ONCE, in the order the caller offers them (SOURCE order). Each operand is rewritten by
/// <see cref="ItemIdentification.Freeze(Place, IIdentificationHoist)"/>, which hands every run-time address fragment to this hoist; the hoist mints
/// a <see cref="StatementLocal"/> (<see cref="StatementLocalRole.IdentifiedOperand"/>, ordinal from the unit's
/// <c>ProcedureBindState.NextIdentifiedOperand</c>) and records the <see cref="IdentifiedFragment"/>. <see cref="Queue"/>
/// queues the resulting <see cref="BoundIdentify"/> before the statement; a statement with no run-time fragment queues nothing.</summary>
internal sealed class OperandIdentification(DataBinder data) : IIdentificationHoist
{
    private readonly List<IdentifiedFragment> _fragments = [];
    private ProcedureBindState State => data.Procedure;

    /// <summary>The place with its run-time fragments identified into locals. A place with none is returned as it is: the symbol table links a written
    /// reference's place INSTANCE to its occurrence (<c>ReferenceResolver.Linked</c>), so the listing's use of the reference (written, modified, read) is found
    /// by that instance; an identified place is a new instance and takes the original's link (<c>EntryStore.Relink</c>).</summary>
    public Place Identify(Place place)
    {
        int before = _fragments.Count;
        var identified = ItemIdentification.Freeze(place, this);
        return _fragments.Count == before ? place : data.Symbols.Entries.Group.Relink(place, identified);
    }

    /// <summary>The place with its run-time fragments identified, and the fragments it identified, in its freeze's order: the locals a rule that
    /// identifies the same place again at a point of its own (a store, an implicit statement) assigns into.</summary>
    public (Place Place, IReadOnlyList<IdentifiedFragment> Fragments) IdentifyWithFragments(Place place)
    {
        int before = _fragments.Count;
        var identified = Identify(place);
        return (identified, _fragments.GetRange(before, _fragments.Count - before));
    }

    /// <summary>The optional place with its run-time fragments identified; null stays null.</summary>
    public Place? IdentifyOptional(Place? place) => place is null ? null : Identify(place);

    /// <summary>The operand with its data reference identified; a literal, a figurative or a function result has no run-time address of its own and is
    /// returned unchanged (a function result is not thereby identified: only a function-bearing subscript was hoisted at bind time).</summary>
    public BoundOperand Identify(BoundOperand op) =>
        op is BoundFieldOperand f && Identify(f.Place) is var place && !ReferenceEquals(place, f.Place) ? f with { Place = place } : op;

    /// <summary>The optional operand identified; null stays null.</summary>
    public BoundOperand? IdentifyOptional(BoundOperand? op) => op is null ? null : Identify(op);

    /// <summary>Queue the identification step before the statement being bound.</summary>
    public void Queue()
    {
        if (Step() is { } step) State.PendingPreOps.Add(step);
    }

    /// <summary>The identification step itself, for a statement that places it where its own evaluation runs rather than ahead of the whole
    /// statement (an object-property accessor's invocation, §2023:8.4.3.9.4 GR1); null when no operand had a run-time fragment.</summary>
    public BoundIdentify? Step() => _fragments.Count > 0 ? new BoundIdentify(_fragments) : null;

    Position IIdentificationHoist.Hoist(Position position)
    {
        var local = new StatementLocal(StatementLocalRole.IdentifiedOperand, State.NextIdentifiedOperand());
        _fragments.Add(new IdentifiedFragment(local, position, null));
        return new PositionLocal(local);
    }

    MethodLocal IIdentificationHoist.HoistCell(RootFieldSegment root)
    {
        var local = new StatementLocal(StatementLocalRole.IdentifiedOperand, State.NextIdentifiedOperand());
        _fragments.Add(new IdentifiedFragment(local, null, root));
        return local;
    }
}
