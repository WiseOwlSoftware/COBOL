// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// ⛔ THE BINDER'S IDENTIFICATION OF THE REFERENCES A DEBUGGING SECTION DESCRIBES (X3.23-1985 USE FOR DEBUGGING; DESIGN-binder-bound-tree.md "Identification points"). A
/// subscript is "evaluated only once as the first operation of the execution of that statement" (§1985:IV.4.3.8), and DEBUG-SUB-n and DEBUG-CONTENTS describe "the occurrence
/// number of each level" of that reference (§1985:XV.3.2.4 GR14) and the content of the item it names "at the time that control passes to the debugging section" (§1985:XV.3.2.4 GR24).
/// A <see cref="Place"/> reads its subscripts where it is used, so a fire that runs after <c>MOVE TE (SUB) TO SUB</c> would describe the occurrence the NEW SUB names; each data fire's
/// place is therefore identified through <see cref="OperandIdentification"/> into statement locals, by ONE <see cref="BoundIdentify"/> that runs before anything of the statement does
/// (<see cref="BoundDebugTriggered.Identify"/>).
/// <para>Not identified: a place the binder already identified (<see cref="ItemIdentification.HoldsUnidentifiedFragment"/>: INSPECT, STRING, UNSTRING, CALL, INVOKE and RECEIVE, whose
/// <c>BoundIdentify</c> runs inside the statement the wrapper encloses and declares the locals the place reads, so the fire reads the statement's own identification), a loop phase (each
/// evaluation of a VARYING, AFTER or UNTIL phrase is the statement that references the item, so its own subscripts are read then), a fire guarded by a phrase (the phrase may never be
/// evaluated, and identifying its operands first could raise an exception the statement would not), and a fire with no data place (file-name, cd-name, counter register).</para>
/// <para>⛔ A RECEIVER ITS STATEMENT IDENTIFIES AT ITS STORE IS IDENTIFIED AGAIN THERE, INTO THE SAME LOCALS. The statement-start rule holds "unless otherwise specified by the rules for a
/// statement" (§1985:IV.4.3.8), and MOVE ("Any length evaluation or subscripting associated with identifier-2 is evaluated immediately before the data is moved to the respective data
/// item", §1985:VI.6.19.4 GR2), the arithmetic statements with several results (§1985:VI.6.4.6 GR2), DIVIDE's REMAINDER (§1985:VI.6.11.4 GR4) and SET (§1985:VI.6.23.4 GR3d) specify
/// otherwise: <c>MOVE 3 TO SUB TE (SUB)</c> stores TE (3), and its section must say so. Each identified reference therefore carries the place its store identifies it through
/// (<see cref="DebugIdentification.AtStore"/>: each fragment assigned into its local where the store evaluates it) and, for an implicit statement of its own (INITIALIZE,
/// §2023:14.9.20.4 GR3), the step that assigns the locals again (<see cref="DebugIdentification.Again"/>); a path that never reached the store (a size error raised by the initial
/// evaluation) keeps the statement-start identification.</para>
/// </summary>
internal static class DebugTriggerIdentification
{
    /// <summary><paramref name="fires"/> with each identifiable reference identified once (every fire through one reference shares the identification), the one step that evaluates
    /// them, and each reference's re-identification; the fires unchanged and no step when none is identifiable.</summary>
    public static (IReadOnlyList<DebugFire> Fires, BoundIdentify? Step, IReadOnlyList<DebugIdentification> Identifications) Identify(DataBinder data, IReadOnlyList<DebugFire> fires)
    {
        if (!fires.Any(Identifiable)) return (fires, null, []);
        var identification = new OperandIdentification(data);
        var identifications = new List<DebugIdentification>();
        // One identification per reference the statement holds: every fire through it describes the one identification.
        var frozen = new Dictionary<Place, Place>(ReferenceEqualityComparer.Instance);
        var identified = fires.Select(f => Identifiable(f) ? f with { Referenced = Frozen(f.Referenced!) } : f).ToList();
        return (identified, identification.Step(), identifications);

        Place Frozen(Place referenced)
        {
            if (frozen.TryGetValue(referenced, out var place)) return place;
            var (identifiedPlace, fragments) = identification.IdentifyWithFragments(referenced);
            identifications.Add(new DebugIdentification(referenced, AtStore(referenced, fragments), new BoundIdentify(fragments, Again: true)));
            return frozen[referenced] = identifiedPlace;
        }
    }

    private static bool Identifiable(DebugFire f) =>
        f is { Referenced: not null, Phrases: null, Contents: DebugContents.Referenced }
        && f.Referenced.Undecorated is MemberPlace or DynTablePlace
        && f.Target.Kind is DebugTargetKind.DataName or DebugTargetKind.AllReferences
        && f.When is not (DebugWhen.LoopInit or DebugWhen.LoopAugment or DebugWhen.LoopTest)
        && ItemIdentification.HoldsUnidentifiedFragment(f.Referenced);

    /// <summary><paramref name="written"/> with its k-th run-time fragment the assignment of the fragment into <paramref name="fragments"/>[k]'s local (<see cref="IdentifyingLocal"/>,
    /// <see cref="IdentifyingCell"/>): the same freeze of the same place, so the fragments are met in the order the statement-start identification evaluated them.</summary>
    private static Place AtStore(Place written, IReadOnlyList<IdentifiedFragment> fragments)
    {
        var into = new IntoLocals(fragments);
        var place = ItemIdentification.Freeze(written, into);
        if (into.Taken != fragments.Count)
            throw new InvalidOperationException($"the place identified at its store has {into.Taken} run-time fragments where its identification evaluated {fragments.Count}");
        return place;
    }

    /// <summary><see cref="AtStore"/>'s hoist: the k-th fragment reads as an assignment of its value into the k-th fragment's local.</summary>
    private sealed class IntoLocals(IReadOnlyList<IdentifiedFragment> fragments) : IIdentificationHoist
    {
        public int Taken { get; private set; }

        public Position Hoist(Position position) => new PositionLocal(new IdentifyingLocal(Next().Local, position));

        public MethodLocal HoistCell(RootFieldSegment root) => new IdentifyingCell(Next().Local, root);

        private IdentifiedFragment Next() => Taken < fragments.Count
            ? fragments[Taken++]
            : throw new InvalidOperationException($"the place identified at its store has more run-time fragments than the {fragments.Count} its identification evaluated");
    }
}
