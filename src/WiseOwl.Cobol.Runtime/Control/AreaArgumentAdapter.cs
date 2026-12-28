// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>The argument adapter of a formal whose description is laid over an AREA of storage: the area it shares with its argument
/// (ISO §2023:14.2.3 GR8), or the fresh one it holds.</summary>
internal static class AreaArgumentAdapter
{
    /// <summary>The storage of a formal whose description is an area (a group formal, a formal
    /// another LINKAGE entry REDEFINES, a formal whose ADDRESS OF is taken): the data pointer its description is laid
    /// over, exactly as a BASED item's is (the emitter declares the formal's carrier as that item's implicit
    /// data-address pointer, so every reference windows the cell this returns at its offset).
    /// <para>ISO §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if
    /// the formal parameter occupies the same storage area as the argument". When the argument is supplied BY
    /// REFERENCE with an <see cref="CobolArg.Area"/> that can hold the formal's <paramref name="areaWidth"/>
    /// positions, the answer is that area: no copy is made, so a second formal passed the same argument, the
    /// activating element's own references while this one is active, and an EXTERNAL record also passed all see
    /// every store at once. §2023:14.8.2.3.2 rule 1 gives a conforming pair "the same length", and a differently
    /// structured group of that length describes the same positions (its own description laid over them). A formal that divides
    /// the argument's storage in another way, a fixed table opposite a dynamic-capacity one, is a view of that area
    /// (<see cref="StorageView"/>): its positions and components are the argument's too.</para>
    /// <para>Every other argument, BY CONTENT (§2023:14.2.3 GR9's record "allocated by the activating runtime element"),
    /// a BY VALUE formal (GR10's record allocated in the activated one), or a BY REFERENCE argument that states no
    /// area, gets a fresh cell of <paramref name="areaWidth"/> positions, which the activated element fills
    /// from the argument's carrier (and, BY REFERENCE, stores back at return); <see cref="Aliased(CobolArg[], int, ManagedPointer)"/> tells the two
    /// apart. An omitted argument (GR11) gets a fresh cell whose pointer answers <see cref="ManagedPointer.IsNull"/>
    /// true, so the omitted-argument condition (§2023:8.8.4.8.4 GR1) reads the same carrier every other formal's does
    /// while an unchecked reference still has storage to read (the documented GR12 leniency).</para>
    /// <para>A group formal with a table or a variable-length member states its §2023:8.5.1.12 atoms as <paramref name="formalShape"/>,
    /// null for any other formal; <paramref name="fresh"/> makes the cell its description starts from (its dynamic-capacity tables
    /// already present, §2023:8.5.1.9.1), null for spaces.</para></summary>
    internal static CellPointer Area(CobolArg[] args, int i, int areaWidth, bool byValueFormal, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh) =>
        ArgumentAdoption.Present(args, i)
            // A BY CONTENT argument states an area only when the activating element allocated its record as one
            // (ContentRecord: a group whose values ride managed slots), and that record IS GR9's.
            ? Area(args[i].Mode is CobolPassMode.Reference or CobolPassMode.Content && !byValueFormal ? args[i].Area : null,
                present: true, areaWidth, formalShape, fresh)
            : Area(null, present: false, areaWidth, formalShape, fresh);

    /// <summary>The one area decision behind <see cref="Area(CobolArg[], int, int, bool, GroupAtom[], Func{StorageCell})"/>,
    /// for the program ABI and the METHOD ABI alike (a method formal crosses as its carrier, its
    /// <paramref name="sharedArea"/> and its omitted flag): <paramref name="sharedArea"/> (the argument's own area,
    /// supplied only BY REFERENCE to a BY REFERENCE formal) when it can hold <paramref name="areaWidth"/> positions in a
    /// live cell, within its <see cref="CellPointer.Extent"/> when it states one (a run-time-length slice),
    /// and the formal's description can be laid over it; a view of it when the two are compatible in another way; else a fresh cell, which answers
    /// <see cref="ManagedPointer.IsNull"/> when the argument is not <paramref name="present"/> (§2023:14.9.4.4 GR11 /
    /// §2023:14.9.23.4 GR9).
    /// <para>A variable-length group is laid over only its own storage. Its components are slots of the
    /// cell, not character positions, so a description lies over an area holding components exactly when both have the
    /// same storage, or the formal describes a prefix of it (<see cref="GroupCompatibility.LaysOver"/>): then each of the formal's components is the argument's,
    /// displaced by the area's <see cref="CellPointer.DynBase"/>. A compatible pair of another shape (§2023:8.5.1.12, a
    /// fixed-capacity table opposite a dynamic-capacity one, a fixed-length group opposite a variable-length one) takes a
    /// view (<see cref="StorageView"/>), which finds each position and component where the argument has it.</para></summary>
    internal static CellPointer Area(CellPointer? sharedArea, bool present, int areaWidth, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh)
    {
        if (!present)
            return new CellPointer(FreshArea(areaWidth, fresh), 0) { OmittedArgument = true, Shape = formalShape };
        if (sharedArea is { } shared && shared.Generation == shared.Cell.Generation && shared.Offset >= 0 && shared.Positioned is var a)
        {
            long positions = a.Extent ?? (long)a.Cell.Length - a.Offset;
            if (areaWidth <= positions && GroupCompatibility.LaysOver(formalShape ?? GroupCompatibility.FixedRun(areaWidth),
                    a.Shape ?? GroupCompatibility.FixedRun((int)positions)))
                return a;
            if (!shared.Component && Viewed(a, (int)positions, areaWidth, formalShape, fresh) is { } view) return view;
        }
        return new CellPointer(FreshArea(areaWidth, fresh), 0) { Shape = formalShape };
    }

    /// <summary>A formal whose description divides its argument's storage in another way (<see cref="StorageView"/>): a cell of its own that is a view of
    /// <paramref name="argument"/>. Null when the two are not compatible (ISO §2023:8.5.1.12): then the crossing of the value sets the condition.</summary>
    private static CellPointer? Viewed(CellPointer argument, int positions, int areaWidth, GroupAtom[]? formalShape, Func<StorageCell>? fresh)
    {
        var (formal, own) = (formalShape ?? GroupCompatibility.FixedRun(areaWidth), argument.Shape ?? GroupCompatibility.FixedRun(positions));
        if (GroupCompatibility.Walk(formal, own) is not null) return null;
        var plan = StorageViewPlan.Of(formal, own);
        // the description's own cell has the tables a component without a counterpart is; what it shows in the positions is the view's to say
        var cell = plan.ComponentCount == 0 ? new StorageCell(plan.Blank) : FreshArea(areaWidth, fresh);
        cell.Ref = plan.Blank;
        return new CellPointer(cell.LieOver(new StorageView(plan, new AreaStorage(argument), argument)), 0) { Shape = formalShape };
    }

    /// <summary>A fresh area of <paramref name="areaWidth"/> positions: the formal's own seeded cell when it states one,
    /// else a space-filled cell.</summary>
    private static StorageCell FreshArea(int areaWidth, Func<StorageCell>? fresh) =>
        fresh?.Invoke() ?? new StorageCell(new string(' ', areaWidth));

    /// <summary>The storage area a carrier-resident formal occupies when argument <paramref name="i"/> is supplied BY
    /// REFERENCE from a cell: its <see cref="CobolArg.Area"/>, else null. ISO §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", so when the activated element passes the formal on BY
    /// REFERENCE this is the area the next argument states, and an area formal of the next activation is laid over
    /// the same positions instead of holding a copy.</summary>
    internal static CellPointer? ArgumentArea(CobolArg[] args, int i) =>
        ArgumentAdoption.Present(args, i) && args[i] is { Mode: CobolPassMode.Reference, Area: { } a } ? a : null;

    /// <summary>True when <paramref name="area"/> (the formal's storage <see cref="Area(CobolArg[], int, int, bool, GroupAtom[], Func{StorageCell})"/> answered) is argument
    /// <paramref name="i"/>'s own storage (§2023:14.2.3 GR8 realized by identity), so there is nothing to fill at entry and
    /// nothing to store back at return.</summary>
    internal static bool Aliased(CobolArg[] args, int i, ManagedPointer area) =>
        i < args.Length && Aliased(args[i].Area, area);

    /// <summary><see cref="Aliased(CobolArg[], int, ManagedPointer)"/> of an argument whose own area is <paramref name="argument"/>.</summary>
    internal static bool Aliased(CellPointer? argument, ManagedPointer area) =>
        ReferenceEquals(argument, area)
        || argument is not null && area is CellPointer { Cell.ViewedArgument: { } viewed } && ReferenceEquals(viewed, argument)
        || argument is { Component: true } && area is CellPointer formal && ReferenceEquals(formal.Cell, argument.Positioned.Cell);

    /// <summary>An area formal the main-program entry finds unbound (docs/conformance DOC-A.1-116).
    /// ISO §2023:13.7.4 GR3 and GR5 leave to the implementor whether a non-COBOL activator's access to the formals is
    /// guaranteed and what a linkage item's initial value is. <see cref="ICobolProgram.Activate"/> supplies no argument,
    /// so a formal whose data-address pointer is still the never-set <see cref="ManagedPointer.Null"/> takes a fresh
    /// area from <paramref name="fresh"/> (its description's category-default image, the initial state an elementary
    /// formal's cell is declared with) and keeps it for the instance. A pointer an earlier
    /// <see cref="ICobolProgram.Call"/> set is returned unchanged, whether it lies over that call's argument or is an
    /// omitted argument's fresh area: the formal still refers to what that activation bound.</summary>
    internal static ManagedPointer Unbound(ManagedPointer carrier, int areaWidth, GroupAtom[]? formalShape,
                                        Func<StorageCell> fresh) =>
        ReferenceEquals(carrier, ManagedPointer.Null) ? Area(null, present: true, areaWidth, formalShape, fresh) : carrier;

    /// <summary>The by content record of a group whose values ride managed slots (ISO §2023:14.2.3 GR9, "as if
    /// the record in the linkage section were allocated by the activating runtime element … and as if this record does
    /// not occupy the same storage area as the argument"): a detached copy of the <paramref name="width"/> positions of
    /// <paramref name="area"/>, its references included (<see cref="StorageCell.CopyArea"/>), and, for a variable-length
    /// group, its <paramref name="components"/> components from the area's
    /// <see cref="CellPointer.DynBase"/>, which the record holds from ordinal zero and states the area's
    /// <see cref="CellPointer.Shape"/> for, so the formal of the same type is laid over it. Null when there is no live
    /// area to copy (an omitted formal forwarded on), so the formal takes a fresh one.</summary>
    internal static CellPointer? ContentRecord(CellPointer? area, int width, int components) =>
        area is { } a && a.Generation == a.Cell.Generation && a.Offset >= 0
            ? new CellPointer(a.Cell.CopyArea(a.Offset, width, a.DynBase, components), 0) { Shape = a.Shape }
            : null;

    /// <summary>The carrier of a BY REFERENCE argument that stands at <paramref name="position"/>: <paramref name="view"/>, its
    /// storage, or a cell of its own when the position is below zero, that is, when a subscript selected no occurrence
    /// (docs/conformance D-FATAL-UNCHECKED). Such an argument has no storage to share, so the formal parameter is an area no item of the
    /// activating element names, and it holds the empty value; that is so whether the formal is held in this carrier or as an area
    /// (<see cref="Area(CellPointer, bool, int, GroupAtom[], Func{StorageCell})"/>). With checking on the view stands as it is: the
    /// activated element's first use of it sets the condition.</summary>
    internal static ManagedPointer<T> Selected<T>(long position, ManagedPointer<T> view) =>
        OwnArea(position) ? ManagedPointer<T>.Cell(view.Value) : view;

    /// <summary><see cref="Selected{T}"/> for an argument that crosses as <paramref name="width"/> characters: the empty value is spaces.</summary>
    internal static ManagedPointer<string> Selected(long position, ManagedPointer<string> view, int width) =>
        OwnArea(position) ? ManagedPointer<string>.Cell(CobolString.Store(view.Value, width)) : view;

    private static bool OwnArea(long position) => position < 0 && !RunUnit.Current.Exceptions.IsChecked(CheckedCondition.BoundSubscript);
}
