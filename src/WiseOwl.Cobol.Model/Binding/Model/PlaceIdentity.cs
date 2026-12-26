// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// Whether two bound places are one storage reference, compared structurally. Asked where a rule must know that the same data
/// item is written twice: the type 6 integer screen, comparing the operands of an arithmetic expression (<c>TypeSixClassifier</c>),
/// and a START statement's data-name-1 against the RELATIVE KEY clause's subscripted item (§2002:14.8.37.2 SR5), whose
/// subscript may be read at run time.
/// </summary>
internal static class PlaceIdentity
{
    /// <summary>Two places that are one storage reference: the same item reached by access paths whose
    /// segments are the same, compared structurally, subscripts and reference modification included (a subscript's data item is
    /// itself a place, read at the same time), so <c>T (I)</c> and <c>T (I)</c> are one place and <c>T (I)</c> and <c>T (J)</c>, or
    /// <c>T (1)</c> and <c>T (2)</c>, two. A list inside a record compares by instance, which is new at every bind, so every list is
    /// walked here; a shape this does not walk compares as a record, where a fresh list makes it unequal: two atoms where there is
    /// one only refuses more.</summary>
    public static bool Same(Place a, Place b) => ReferenceEquals(a, b) || a == b || (a, b) switch
    {
        (MemberPlace x, MemberPlace y) => SamePath(x.Path, y.Path) && x with { Path = y.Path } == y,
        (DynTablePlace x, DynTablePlace y) => SamePath(x.Path, y.Path) && x with { Path = y.Path } == y,
        (RefModPlace x, RefModPlace y) => Same(x.Inner, y.Inner) && SamePosition(x.Start, y.Start)
            && (x.Length is null ? y.Length is null : y.Length is not null && SamePosition(x.Length, y.Length))
            && x with { Inner = y.Inner, Start = y.Start, Length = y.Length } == y,
        _ => false,
    };

    /// <summary>Two access paths of the same segments, compared structurally (see <see cref="Same"/>).</summary>
    private static bool SamePath(AccessPath a, AccessPath b) =>
        a.Segments.Count == b.Segments.Count && a.Segments.Zip(b.Segments).All(p => SameSegment(p.First, p.Second));

    private static bool SameSegment(AccessSegment a, AccessSegment b) => a == b || (a, b) switch
    {
        (FixedTableSegment x, FixedTableSegment y) => SamePosition(x.OneBasedIndex, y.OneBasedIndex)
            && (x.Odo is null ? y.Odo is null : y.Odo is not null && Same(x.Odo.Depending, y.Odo.Depending)
                && x.Odo with { Depending = y.Odo.Depending } == y.Odo),
        (DynTableSegment x, DynTableSegment y) => SamePosition(x.OneBasedIndex, y.OneBasedIndex),
        (CellTableSegment x, CellTableSegment y) => SamePosition(x.Ordinal, y.Ordinal) && x with { Ordinal = y.Ordinal } == y,
        _ => false,
    };

    /// <summary>Two subscript or reference-modification positions that are one value: the same constant, the same index, the same item
    /// read (by <see cref="SamePath"/>), and the same operations over such positions.</summary>
    private static bool SamePosition(Position a, Position b) => a == b || (a, b) switch
    {
        (PositionItemRead x, PositionItemRead y) => ReferenceEquals(x.Item, y.Item) && x.Form == y.Form && SamePath(x.Path, y.Path),
        (PositionBinary x, PositionBinary y) => x.Op == y.Op && SamePosition(x.Left, y.Left) && SamePosition(x.Right, y.Right),
        (PositionNegate x, PositionNegate y) => SamePosition(x.Operand, y.Operand),
        (PositionGroup x, PositionGroup y) => SamePosition(x.Inner, y.Inner),
        (PositionLiteralExpression x, PositionLiteralExpression y) => SamePosition(x.Value, y.Value),
        (PositionOffset x, PositionOffset y) => SamePosition(x.Origin, y.Origin) && x.Terms.Count == y.Terms.Count
            && x.Terms.Zip(y.Terms).All(t => t.First.Stride == t.Second.Stride && SamePosition(t.First.Index, t.Second.Index)),
        _ => false,
    };
}
