// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE §2023:8.5.1.12 WALK MEASURES A PAIR, NOT EITHER GROUP ALONE.
/// <para>ISO §2023:8.5.1.12.3: "Two corresponding tables match when the byte length of their elements is equal and their
/// elements are compatible", and "If one of the corresponding tables is not a dynamic-capacity table ... the
/// dynamic-capacity table is considered to be the same length as the corresponding table". So when two corresponding
/// tables' elements are groups, the element lengths compared are the ones the element walk measures for the pair — an
/// element holding <c>OCCURS DYNAMIC</c> opposite one holding <c>OCCURS 2</c> is 2 bytes there, although its
/// one-occurrence atom is 1. The walk compared the atoms' static <see cref="GroupAtom.ElementBytes"/> first and refused
/// the pair.</para>
/// <para>§2023:8.5.1.12.2's latitude for unequal lengths covers a dynamic-capacity table "beyond the last character of the
/// shorter group" only. Once the shorter group's atoms were spent the walk stopped checking positions, so a
/// dynamic-capacity table that still started INSIDE the shorter group's last item was accepted with no corresponding
/// table.</para>
/// </summary>
public sealed class GroupCompatibilityWalkTests
{
    private static GroupAtom Fx(int n) => new(GroupAtomKind.Fixed, n, n);

    // 10 IA PIC X OCCURS DYNAMIC · 10 KA PIC X — the element of a dynamic table (one element: 1 + 1 bytes).
    private static readonly GroupAtom[] DynInnerElement = [new(GroupAtomKind.DynamicTable, 1, 1, 1, 1), Fx(1)];
    // 10 IB PIC X OCCURS 2 · 10 KB PIC X — 2 + 1 bytes.
    private static readonly GroupAtom[] FixedInnerElement = [new(GroupAtomKind.Table, 2, 2, 1, 1), Fx(1)];

    private static GroupAtom DynTableOf(GroupAtom[] element, int elementBytes) =>
        new(GroupAtomKind.DynamicTable, elementBytes, elementBytes, elementBytes, elementBytes, element);

    [Fact]
    public void ElementsHoldingADynamicTableOppositeAFixedOne_MatchAtTheLengthThePairGivesThem()
    {
        GroupAtom[] g1 = [DynTableOf(DynInnerElement, 2), Fx(2)];
        GroupAtom[] g2 = [DynTableOf(FixedInnerElement, 3), Fx(2)];
        Assert.Null(GroupCompatibility.Walk(g2, g1));
        Assert.Equal([(0, 0)], GroupCompatibility.Pair(g1, g2, out _)!.Pairs);
    }

    [Fact]
    public void ElementsWhoseMeasuredLengthsDiffer_DoNotMatch_AndTheReasonNamesTheMeasuredLengths()
    {
        // 10 IB PIC X OCCURS 2 · 10 KB PIC X(2): the pair measures 2 + 1 against 2 + 2.
        GroupAtom[] longer = [new(GroupAtomKind.Table, 2, 2, 1, 1), Fx(2)];
        var m = GroupCompatibility.Walk([DynTableOf(DynInnerElement, 2)], [DynTableOf(longer, 4)]);
        Assert.NotNull(m);
        Assert.Equal(GroupMismatchKind.ElementBytesDiffer, m.Kind);
        Assert.Equal((3L, 4L), (m.FirstLength, m.SecondLength));
    }

    [Fact]
    public void ADynamicTableStartingInsideTheShorterGroup_HasNoCorrespondingTable()
    {
        // 01 G1. 05 X1 PIC X(5).  against  01 G2. 05 Y2 PIC X(2). 05 T2 PIC X OCCURS DYNAMIC.
        GroupAtom[] g1 = [Fx(5)];
        GroupAtom[] g2 = [Fx(2), new(GroupAtomKind.DynamicTable, 1, 1, 1, 1)];
        var m = GroupCompatibility.Walk(g1, g2);
        Assert.NotNull(m);
        Assert.Equal((GroupMismatchKind.DynamicTableUnpaired, false, 2L), (m.Kind, m.OnFirst, m.Position));
        Assert.Same(g2[1], m.Atom);
    }

    [Fact]
    public void ADynamicLengthItemStartingInsideTheShorterGroup_IsUnpaired_NotBeyondTheEnd()
    {
        GroupAtom[] g1 = [Fx(5)];
        GroupAtom[] g2 = [Fx(2), new(GroupAtomKind.DynamicLength, 0, 0)];
        Assert.Equal(GroupMismatchKind.DynamicLengthUnpaired, GroupCompatibility.Walk(g1, g2)!.Kind);
    }

    [Fact]
    public void ADynamicTableBeyondTheShorterGroupsLastCharacter_KeepsItsLatitude()
    {
        // §2023:8.5.1.12.2: it "is treated as if it corresponds to a space-filled fixed-length table".
        GroupAtom[] g1 = [Fx(2)];
        GroupAtom[] g2 = [Fx(2), new(GroupAtomKind.DynamicTable, 1, 1, 1, 1)];
        Assert.Null(GroupCompatibility.Walk(g1, g2));
        Assert.Null(GroupCompatibility.Walk(g2, g1));
    }

    // 10 F PIC X · 10 D PIC X DYNAMIC LENGTH — the element of a table of variable-length groups.
    private static readonly GroupAtom[] VariableElement = [Fx(1), new(GroupAtomKind.DynamicLength, 0, 0)];

    private static GroupAtom FixedTableOf(GroupAtom[] element, int elementBytes, int occurs) =>
        new(GroupAtomKind.Table, elementBytes * occurs, elementBytes * occurs, elementBytes, elementBytes, element) { Occurs = occurs };

    [Fact]
    public void AFixedTableOfVariableLengthElements_IsATableOppositeADynamicOne_AndItsItemsOppositeItems()
    {
        GroupAtom[] table = [FixedTableOf(VariableElement, 1, 2), Fx(3)];
        // §2023:8.5.1.12.3 sentence 3: the dynamic-capacity table is as long as the fixed one, so what follows both is at byte 2.
        GroupAtom[] dynamic = [DynTableOf(VariableElement, 1), Fx(3)];
        var pair = GroupCompatibility.Pair(dynamic, table, out _)!;
        Assert.Equal([(0, 0)], pair.Pairs);
        Assert.Same(table, pair.Second);
        // §2023:8.5.1.12.2 sentence 1: the same items written out correspond one by one.
        pair = GroupCompatibility.Pair([.. VariableElement, .. VariableElement, Fx(3)], table, out _)!;
        Assert.Equal([(1, 1), (3, 3)], pair.Pairs);
        Assert.Null(GroupCompatibility.Pair([.. VariableElement, Fx(4)], table, out var why));
        Assert.Equal(GroupMismatchKind.DynamicLengthUnpaired, why!.Kind);
    }

    [Fact]
    public void ADynamicTableThatStartsTheElementOfAFixedTable_IsATableAtThatPosition_InEitherOrder()
    {
        // 05 T OCCURS 2. 10 DT PIC X(2) OCCURS DYNAMIC.  against  05 DU PIC X(2) OCCURS DYNAMIC: DU does not match T, whose
        // element is a group, and it matches the DT that starts at the same position.
        GroupAtom inner = new(GroupAtomKind.DynamicTable, 2, 2, 2, 2);
        GroupAtom[] nested = [FixedTableOf([inner], 2, 2)], flat = [inner];
        Assert.Null(GroupCompatibility.Walk(nested, flat));
        Assert.Null(GroupCompatibility.Walk(flat, nested));
        // 05 T1 OCCURS 1. 10 DT OCCURS DYNAMIC. 15 the element.  against  05 T2 OCCURS 2. the element.
        GroupAtom[] outer = [FixedTableOf([DynTableOf(VariableElement, 1)], 1, 1)], two = [FixedTableOf(VariableElement, 1, 2)];
        Assert.Null(GroupCompatibility.Walk(outer, two));
        Assert.Null(GroupCompatibility.Walk(two, outer));
    }

    [Fact]
    public void TheReasonOfATablePairThatDoesNotMatch_IsTheTables()
    {
        GroupAtom[] table = [FixedTableOf([Fx(2), new(GroupAtomKind.DynamicLength, 0, 0)], 2, 2)];
        GroupAtom[] dynamic = [DynTableOf(VariableElement, 1)];
        var why = GroupCompatibility.Walk(table, dynamic)!;
        Assert.Equal(GroupMismatchKind.ElementsIncompatible, why.Kind);
        Assert.Same(table[0], why.Atom);
        Assert.Same(dynamic[0], why.OtherAtom);
    }

    [Fact]
    public void AMissingOccurrenceInFrontOfOtherComponents_IsNotCarried()
    {
        // §2023:14.6.9.2 item 2: the remaining element is space filled, and the dynamic-length item after the table is moved.
        GroupAtom[] from = [DynTableOf(VariableElement, 1), new(GroupAtomKind.DynamicLength, 0, 0)];
        GroupAtom[] to = [FixedTableOf(VariableElement, 1, 2), new(GroupAtomKind.DynamicLength, 0, 0)];
        var sent = new CobolVarGroup("", [new VarComponent("", [new CobolVarGroup("a", ["one"])]), "after"]);
        var got = VarGroupConversion.Reshape(sent, from, to);
        Assert.Equal("a ", got.Fixed);
        Assert.Equal((true, false, true), (got.HasDyn(0), got.HasDyn(1), got.HasDyn(2)));
        Assert.Equal(("one", "after"), (got.Dyn(0), got.Dyn(2)));
        Assert.Equal(0, VarGroupComparison.Compare(sent, from, got, to));
    }
}
