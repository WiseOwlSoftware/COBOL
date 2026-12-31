// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>What a back end does with one run-time address fragment <see cref="ItemIdentification.Freeze"/> finds: it evaluates the
/// fragment into a local of its own and answers what the frozen place reads instead.</summary>
internal interface IIdentificationHoist
{
    /// <summary>The position that reads the local <paramref name="position"/> (never self-evaluating) was evaluated into.</summary>
    Position Hoist(Position position);

    /// <summary>The local the storage cell <paramref name="root"/> names was read into.</summary>
    MethodLocal HoistCell(RootFieldSegment root);
}

/// <summary>
/// Item identification, done once (ISO §2023:14.6.4): the structural half, which the binder asks and every back
/// end drives. <see cref="Freeze"/> walks a <see cref="Place"/> whose address is computed from run-time values (a subscript, a
/// reference-modification start or length, a Tier-B window offset, a storage cell) and hands each such fragment to a back end's
/// <see cref="IIdentificationHoist"/>, returning the place rewritten to read the locals; <see cref="IdentifiesAtRunTime(Place)"/>
/// is the same walk asked whether it finds any. A fragment that is self-evaluating is left alone. A place kind this does not
/// know how to rewrite (a leaf with no run-time address, or a decoration that answers a question about the operand's extent)
/// is returned unchanged.
/// </summary>
internal static class ItemIdentification
{
    /// <summary>Does identifying this operand EVALUATE anything at run time?: the question a sender-first store
    /// asks of each side. A field operand answers by its <see cref="Place"/>; a literal, a figurative constant, the
    /// predefined NULL and an operand already refused evaluate nothing; every other operand (a function-identifier's
    /// value, an arithmetic expression, a record area) is evaluated when it is read, and answers true.</summary>
    public static bool IdentifiesAtRunTime(BoundOperand operand) => operand switch
    {
        BoundFieldOperand f => IdentifiesAtRunTime(f.Place),
        BoundStringLiteral or BoundNumericLiteral or BoundFigurative or BoundAllLiteral or BoundPredefinedNull
            or BoundOperandError => false,
        _ => true,
    };

    /// <summary>True when identifying <paramref name="place"/> evaluates something at run time: an address fragment
    /// <see cref="Freeze(Place, IIdentificationHoist)"/> would hoist (a subscript, a reference modifier, a window
    /// offset, asked of Freeze itself, so the two cannot drift), an occurs-depending length (§2023:14.6.4 step 6, which
    /// reads the DEPENDING ON item and may raise EC-BOUND-ODO), a reference modification's range test, or the guard
    /// of a formal that may be omitted (EC-PROGRAM-ARG-OMITTED).
    /// <para>A reference modification is range-tested at run time whatever its positions. ISO §2023:8.4.3.3.4 GR5c: "The sum of leftmost-position and length minus the value one shall be less than or
    /// equal to the number of positions in the data item referenced by identifier-1", and every read and splice of a
    /// <see cref="RefModPlace"/> tests it when it executes (<c>CobolString.RefMod</c> / <c>CobolString.SpliceInto</c>), raising
    /// EC-BOUND-REF-MOD. Integer-literal positions are no exception: over a DYNAMIC LENGTH or ANY LENGTH identifier-1
    /// the number of positions is the item's current one, so in <c>MOVE DL(1:5) TO T(I)</c> with DL holding two
    /// characters the sender's test fails, and it has to fail before the receiver's subscript is evaluated; and over a fixed-size item a
    /// literal out of range binds (with its warning) where EC-BOUND-REF-MOD checking is on
    /// (<c>RefModBinder.LiteralRefModRangeViolation</c>). Answering "can this test fail?" would restate that
    /// screen here; a test that cannot fail costs the hoist one block-scoped local, so the answer is the rule's,
    /// true.</para></summary>
    public static bool IdentifiesAtRunTime(Place place)
    {
        var probe = new Probe();
        Freeze(place, probe);
        return probe.Hoisted || EvaluatesBesidesItsAddress(place);
    }

    /// <summary>The run-time steps of identification that leave no fragment for <see cref="Freeze(Place,
    /// IIdentificationHoist)"/> to hoist. A literal subscript is still tested at run time where the table's extent is: §2023:13.18.38.4 GR7, "At the time the subject of entry is referenced or any data item subordinate or
    /// superordinate to the subject of entry is referenced, the value of the data item referenced by data-name-1 shall
    /// fall within the bounds from integer-1 through integer-2", is tested by the table step itself
    /// (<see cref="OdoReferenceCheck"/>), and an OCCURS DYNAMIC element is located against the table's current capacity
    /// (§2023:8.5.1.9.3). Freeze leaves a bare literal alone, so without this question <c>MOVE N (I) TO O (1)</c> over an occurs-depending O
    /// would answer "nothing" for the receiver and raise its EC-BOUND-ODO before the sender's EC-BOUND-SUBSCRIPT.
    /// <para>One arm per Place kind, no discard: a new kind is a
    /// compile error here, never a silent "nothing evaluates".</para></summary>
    private static bool EvaluatesBesidesItsAddress(Place place) => place switch
    {
        OdoGroupPlace or RefModPlace or DynTablePlace => true,
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            => EvaluatesBesidesItsAddress(((PlaceDecorator)place).Inner),
        MemberPlace m => PathEvaluates(m.Path),
        RedefViewPlace v => PathEvaluates(v.Backing),
        RenamesPlace or CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or LinageCounterPlace or DebugRegisterPlace
            or ExceptionObjectPlace or RunUnitRegisterPlace => false,
    };

    /// <summary>A path step that evaluates whatever its subscript: a formal's omitted-argument guard
    /// (EC-PROGRAM-ARG-OMITTED), an occurs-depending bound test, an OCCURS DYNAMIC element.</summary>
    private static bool PathEvaluates(AccessPath path) =>
        path.Segments is [RootSegment { Guard: not null }, ..]
        || path.Segments.Any(s => s is FixedTableSegment { Odo: not null } or DynTableSegment);

    /// <summary>Whether <paramref name="place"/>'s own bounds are tested when the program runs, a test its address fragments do not make: a
    /// reference modification whose leftmost position and length are not both known to lie within identifier-1 (§2023:8.4.3.3.4 GR5c), and an
    /// occurs-depending group, whose data-name-1 "shall fall within the bounds" whenever the group "is referenced" (§2023:13.18.38.4 GR7). GR7 asks it of a
    /// receiving group that holds its data-name-1 too: GR8 b) takes the maximum length for the operation there, and says nothing of the bounds
    /// (docs/conformance D-ODO-RECEIVING).</summary>
    public static bool TestsBounds(Place place) => place switch
    {
        RefModPlace r => !(r.StaticInnerPositions is { } size && r.Start.Int32Literal is >= 1 and var left && left <= size
            && (r.Length is null || r.Length.Int32Literal is >= 1 and var length && length <= size - left + 1)),
        OdoGroupPlace o => !o.DependingInside || o.TestedWhenReceived,
        _ => false,
    };

    /// <summary>One test an operand's identification makes of its bounds: a subscript of one of its tables, or the bounds of the place itself
    /// (<see cref="TestsBounds"/>).</summary>
    /// <param name="Condition">The exception condition the test sets.</param>
    /// <param name="Subscript">The subscript, against <paramref name="Highest"/> (null: a dynamic-capacity table, whose receiving reference has no
    /// upper bound, §2023:8.5.1.9.3) and with the occurs-depending bound <paramref name="Odo"/> of its table; null for the place's own bounds.</param>
    /// <param name="Highest">The highest permissible occurrence number, null when the subscript has no fixed upper bound or
    /// there is no subscript.</param>
    /// <param name="Odo">The occurs-depending bound of the subscript's table, null when the table has none or the test is
    /// not of a subscript.</param>
    /// <param name="Place">The operand whose bounds are tested.</param>
    /// <param name="DynamicTable">The dynamic-capacity table the subscript is of, whose current capacity bounds a sending reference (§2023:8.5.1.9.2).</param>
    internal readonly record struct BoundsTest(string Condition, Position? Subscript, int? Highest, OdoReferenceCheck? Odo, Place Place, AccessPath? DynamicTable = null);

    /// <summary>The tests of <paramref name="place"/>'s bounds that can fail when the program runs, in the order of its identification
    /// (§2023:14.6.4: each subscript, then the length, then the reference modifier). A subscript evaluated into a local by a view's window offset
    /// was tested where the offset was (<see cref="OffsetTerm.Bound"/>), so an identified view has none left.</summary>
    internal static IEnumerable<BoundsTest> BoundsTests(Place place) => place switch
    {
        MemberPlace m => PathTests(m.Path, place),
        DynTablePlace d => PathTests(d.Path, place),
        RedefViewPlace v => PathTests(v.Backing, place).Concat(v.Offset is PositionOffset offset
            ? offset.Terms.Where(t => t.Bound is not null).SelectMany(t => SubscriptTests(t.Index, t.Bound!.Highest, t.Bound.Odo, place)) : []),
        RefModPlace or OdoGroupPlace => BoundsTests(((PlaceDecorator)place).Inner).Concat(TestsBounds(place)
            ? [new BoundsTest(place is RefModPlace ? "EC-BOUND-REF-MOD" : "EC-BOUND-ODO", null, null, null, place)] : Enumerable.Empty<BoundsTest>()),
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace
            => BoundsTests(((PlaceDecorator)place).Inner),
        RenamesPlace or CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or LinageCounterPlace or DebugRegisterPlace or ExceptionObjectPlace or RunUnitRegisterPlace => [],
    };

    private static IEnumerable<BoundsTest> PathTests(AccessPath path, Place place) => path.Segments.SelectMany((s, i) => s switch
    {
        FixedTableSegment f => SubscriptTests(f.OneBasedIndex, f.Highest, f.Odo, place),
        DynTableSegment d => SubscriptTests(d.OneBasedIndex, null, null, place).Select(t => t with { DynamicTable = new AccessPath([.. path.Segments.Take(i)]) }),
        _ => [],
    });

    private static IEnumerable<BoundsTest> SubscriptTests(Position subscript, int? highest, OdoReferenceCheck? odo, Place place) =>
        odo is null && subscript.Int32Literal is >= 1 and var written && !(written > highest) ? []
            : [new BoundsTest(odo is null ? "EC-BOUND-SUBSCRIPT" : "EC-BOUND-ODO", subscript, highest, odo, place)];

    /// <summary>The place with every run-time address fragment hoisted through <paramref name="hoist"/>, which returns what the
    /// frozen place reads in the fragment's stead (a local of the back end's own).</summary>
    public static Place Freeze(Place place, IIdentificationHoist hoist) => place switch
    {
        MemberPlace m => m with { Path = FreezePath(m.Path, hoist) },
        DynTablePlace d => d with { Path = FreezePath(d.Path, hoist) },
        RedefViewPlace v => FreezeView(v, hoist),
        // The decorations that carry an address of their own: the slice, and the occurs-depending wrapper whose inner
        // is the addressed storage. A reference modifier is evaluated AFTER its identifier's subscripts (§2023:14.6.4
        // steps 6 and 7), so the inner is frozen first.
        RefModPlace r => FreezeRefMod(r, hoist),
        OdoGroupPlace o => o with { Inner = Freeze(o.Inner, hoist) },
        // The other decorations (a table(ALL) enumeration, a storage-form view) answer a question about the operand, not
        // its address.
        TableAllPlace or NumericImagePlace or NationalBytesPlace or GroupImagePlace or BitImagePlace or NatImagePlace => place,
        // The kinds with no run-time address fragment of their own. One arm per Place kind, no discard: a new kind that carries a run-time
        // subscript is a compile error here, where a discard would return it unfrozen and IdentifiesAtRunTime would answer false for it.
        RenamesPlace or CapacityRegisterPlace or ReportSumCounterPlace or ReportPageCounterPlace or LinageCounterPlace or DebugRegisterPlace
            or ExceptionObjectPlace or RunUnitRegisterPlace => place,
    };

    /// <summary>A window's address fragments, and (for a window over a class's own storage cell) the cell itself.
    /// The cell a class lives in is a run-time address fragment too. The root that names it is a
    /// member the activation machinery RE-SEATS: a method's per-activation cell (LOCAL-STORAGE claimed onto a cell) and an
    /// area formal's data-address pointer are instance members saved and re-seeded at every activation of the method
    /// (§2023:8.6.4), and a BASED item's cell follows its pointer. A place that rendered the root at each access would therefore
    /// follow it: an INVOKE of the same method, while the argument's view is still live as the formal of the
    /// activated element, would redirect the view to the inner activation's storage, although ISO §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", the area identified when the statement began (§2023:14.6.4 7);
    /// §2023:14.9.23.4 GR7a / §2023:14.9.4.4 GR3a). So the cell is held in a statement-local, and the backing (the cell's image,
    /// <c>Ref</c>, in every cell-backed class) and every coding that names the same cell are re-anchored on it. A
    /// formal's *-ARG-OMITTED guard stays on the new root (the hoist reads the cell without it, because §2023:14.9.4.4 GR12 /
    /// §2023:14.9.23.4 GR10 exempt a reference "as an argument", and an omitted formal's cell is a real, blank one), so a
    /// reference through the place is still checked where it was. A cell reached through a dynamic-capacity table's
    /// element (more than a root) keeps its own rendering: its receiving accessor grows the table (§2023:8.5.1.9.3). A cell
    /// rooted at a method local (<see cref="LocalRootSegment"/>: a cell this hoist already holds, a recreated table's
    /// element cell) is no member any activation re-seats, so it is the statement's own already and is not hoisted again.</summary>
    private static RedefViewPlace FreezeView(RedefViewPlace v, IIdentificationHoist hoist)
    {
        var frozen = v with
        {
            Backing = FreezePath(v.Backing, hoist),
            Offset = Hoist(v.Offset, hoist),
            Coding = FreezeCoding(v.Coding, hoist),
            Cell = v.Cell is { } cell ? FreezePath(cell, hoist) : null,
            DynOrdinal = v.DynOrdinal is { } ordinal ? Hoist(ordinal, hoist) : null,
        };
        if (v.Cell is not { Segments: [RootFieldSegment root] }) return frozen;
        // The hoist reads the cell's storage, never through the guard; the local is the back end's own (never a name on a
        // member root).
        var local = hoist.HoistCell(root);
        var anchored = new AccessPath([LocalRootSegment.HoistedFrom(root, local, root.Guard is { } g ? g with { PassesCarrier = true } : null)]);
        return frozen with
        {
            Backing = anchored.Add(CellBackingSegment.Instance),
            Cell = anchored,
            Coding = frozen.Coding is CellWindowCoding c && c.Cell is { Segments: [RootFieldSegment cr] }
                     && cr.MemberClrName == root.MemberClrName
                ? c with { Cell = anchored } : frozen.Coding,
        };
    }

    private static RefModPlace FreezeRefMod(RefModPlace r, IIdentificationHoist hoist)
    {
        var inner = Freeze(r.Inner, hoist);
        var start = Hoist(r.Start, hoist);
        var length = r.Length is null ? null : Hoist(r.Length, hoist);
        return r with { Inner = inner, Start = start, Length = length };
    }

    /// <summary>A cell window's own address fragments: the cell path (which, inside a
    /// dynamic-capacity table's element, carries that table's subscript) and the component ordinal, which carries a
    /// subscript term per enclosing fixed table. A <see cref="BitWindow"/>'s position is hoisted like the byte <see cref="RedefViewPlace.Offset"/>
    /// every other coding reads: a bit group with a run-time subscript is an operand of MOVE CORRESPONDING, whose pairs all lie in the
    /// occurrence identified when the statement starts (§2023:14.7.6).</summary>
    private static WindowCoding? FreezeCoding(WindowCoding? coding, IIdentificationHoist hoist) => coding switch
    {
        SlotWindow s => s with { Cell = FreezePath(s.Cell, hoist) },
        DynSlotWindow d => d with { Cell = FreezePath(d.Cell, hoist), Ordinal = Hoist(d.Ordinal, hoist) },
        VarGroupWindow g => g with { Cell = FreezePath(g.Cell, hoist), DynBase = Hoist(g.DynBase, hoist) },
        BitWindow b => b with { Offset = Hoist(b.Offset, hoist) },
        _ => coding,
    };

    private static AccessPath FreezePath(AccessPath path, IIdentificationHoist hoist)
    {
        if (!path.HasIndex) return path;
        var segments = new List<AccessSegment>(path.Segments.Count);
        foreach (var s in path.Segments)
            segments.Add(s switch
            {
                FixedTableSegment f => f with { OneBasedIndex = Hoist(f.OneBasedIndex, hoist) },
                DynTableSegment d => d with { OneBasedIndex = Hoist(d.OneBasedIndex, hoist) },
                CellTableSegment c => c with { Ordinal = Hoist(c.Ordinal, hoist) },
                _ => s,
            });
        return new AccessPath(segments);
    }

    /// <summary>A self-evaluating position (<see cref="Position.IsSelfEvaluating"/>) is the same at any time; everything
    /// else is a run-time read, hoisted into a statement local (the constancy test is structural, never
    /// a scan of text).</summary>
    private static Position Hoist(Position position, IIdentificationHoist hoist) =>
        position.IsSelfEvaluating ? position : hoist.Hoist(position);

    /// <summary>Whether <paramref name="place"/> still holds a fragment its statement has not identified: a run-time address fragment
    /// <see cref="Freeze"/> would hoist that is not already a local the binder's identification point evaluated
    /// (<see cref="StatementLocalRole.IdentifiedOperand"/>, <c>BoundIdentify</c>). A place the binder identified reads only those locals, which
    /// hold the statement's one identification (§2023:14.6.4 GR7), so a reader that freezes the place again (a debugging section's
    /// <c>DebugTriggerEmitter</c>) has nothing left to freeze: it reads the place as it is. Its storage cell, once identified, is a
    /// <see cref="LocalRootSegment"/> that <see cref="Freeze"/> never hoists again.</summary>
    public static bool HoldsUnidentifiedFragment(Place place)
    {
        var probe = new UnidentifiedProbe();
        Freeze(place, probe);
        return probe.Found;
    }

    /// <summary>The hoist of <see cref="HoldsUnidentifiedFragment"/>: it evaluates nothing and records a fragment no identification point evaluated.</summary>
    private sealed class UnidentifiedProbe : IIdentificationHoist
    {
        public bool Found { get; private set; }

        public Position Hoist(Position position)
        {
            if (position is not PositionLocal { Local: StatementLocal { Role: StatementLocalRole.IdentifiedOperand } }) Found = true;
            return position;
        }

        public MethodLocal HoistCell(RootFieldSegment root) { Found = true; return ProbedCell.Instance; }
    }

    /// <summary>The hoist of <see cref="IdentifiesAtRunTime(Place)"/>: it evaluates nothing and records that it was asked.</summary>
    private sealed class Probe : IIdentificationHoist
    {
        public bool Hoisted { get; private set; }

        public Position Hoist(Position position) { Hoisted = true; return position; }

        public MethodLocal HoistCell(RootFieldSegment root) { Hoisted = true; return ProbedCell.Instance; }
    }
}

/// <summary>The local <see cref="ItemIdentification.IdentifiesAtRunTime(Place)"/>'s probe answers for a cell: it names nothing, since the
/// probed place is discarded. Top-level, so the generated walks can name every kind of <see cref="MethodLocal"/> in this assembly.</summary>
internal sealed record ProbedCell : MethodLocal
{
    public static readonly ProbedCell Instance = new();
}
