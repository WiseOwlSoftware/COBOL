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
        var identified = Freeze(place);
        Test(identified);
        return identified;
    }

    private Place Freeze(Place place)
    {
        int before = _fragments.Count;
        var identified = ItemIdentification.Freeze(place, this);
        return _fragments.Count == before ? place : data.Symbols.Entries.Group.Relink(place, identified);
    }

    /// <summary>State the tests of <paramref name="place"/>'s bounds as part of the identification (<see cref="IdentifiedFragment.WhenChecked"/>): its subscripts
    /// against their tables, its reference modification against identifier-1, its occurs-depending bounds. A place whose bounds cannot fail, and every
    /// place of a compilation group that never enables a condition they set, states none.</summary>
    public void Test(Place place)
    {
        if (data.OperandBoundsChecking && ItemIdentification.BoundsTests(place).Any())
            _fragments.Add(new IdentifiedFragment(new StatementLocal(StatementLocalRole.IdentifiedOperand, State.NextIdentifiedOperand()), null, null, place, WhenChecked: true));
    }

    /// <summary>The place with its run-time fragments identified, and the fragments it identified, in its freeze's order: the locals a rule that
    /// identifies the same place again at a point of its own (a store, an implicit statement) assigns into.</summary>
    public (Place Place, IReadOnlyList<IdentifiedFragment> Fragments) IdentifyWithFragments(Place place)
    {
        int before = _fragments.Count;
        var identified = Freeze(place);
        return (identified, _fragments.GetRange(before, _fragments.Count - before));
    }

    /// <summary>A BY REFERENCE argument's place identified (§2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter
    /// occupies the same storage area as the argument"). ⛔ EVERY ACTIVATION PASSES ITS BY REFERENCE ARGUMENTS HERE, whatever its written
    /// form, and the argument's storage must be the cell the two elements share. That was decided before the procedure division was bound, from the
    /// parse (<see cref="StorageClaimScan"/>); an argument it did not claim would cross as a copy evaluated only when the formal is used, a
    /// wrong answer with no diagnostic, so the compilation stops. Not asked of a formal, whose storage is its own argument's, of a compiler
    /// temporary, or of an area no cell can carry.
    /// <para>The bounds the argument's identification tests besides its subscripts (<see cref="ItemIdentification.TestsBounds"/>) are tested here too: "Each
    /// argument-1 is evaluated at the beginning of the evaluation of the function-identifier. If an exception condition exists, no function is
    /// activated" (§2023:8.4.3.2.4 GR6a; CALL §2023:14.9.4.4 GR3a, INVOKE §2023:14.9.23.4 GR7a).</para></summary>
    public Place IdentifyShared(Place place)
    {
        var root = place.Item.Root;
        if (root.Section is not (null or EntrySection.Linkage) && root.Class is not { IsCellBacked: true } && DataBinder.CellCanCarry(root))
            throw new InvalidOperationException($"'{place.Item.DisplayName}' is passed BY REFERENCE and its storage is no cell: the storage-claim "
                + "scan does not read this form of an activation (StorageClaimScan, PB8060)");
        var identified = Freeze(place);
        bool own = ItemIdentification.TestsBounds(identified);
        Test(own ? identified.Undecorated : identified);
        if (own)
            _fragments.Add(new IdentifiedFragment(new StatementLocal(StatementLocalRole.IdentifiedOperand, State.NextIdentifiedOperand()), null, null, identified));
        return identified;
    }

    /// <summary>The optional place with its run-time fragments identified; null stays null.</summary>
    public Place? IdentifyOptional(Place? place) => place is null ? null : Identify(place);

    /// <summary>The operand an activation places its result in, identified; null when there is none. The temporary of a function-identifier or an
    /// inline invocation (<c>CompilerTemps</c>) is no operand the statement references before the result is in it, so nothing of it is tested:
    /// its bounds are those of the result, and the operand that references the result tests them.</summary>
    public Place? IdentifyResult(Place? returning) => returning is { Item.Root.IsCompilerTemp: true } ? returning : IdentifyOptional(returning);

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
