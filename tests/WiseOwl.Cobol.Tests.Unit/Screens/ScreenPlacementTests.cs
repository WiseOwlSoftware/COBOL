// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The position of each field of a screen record (ISO/IEC 1989:2023 §2023:13.18.35.4 GR10 to GR14, §2023:13.18.14.4 GR13 to GR19,
/// §2023:13.18.38.4 GR6, §2023:14.9.11.4 GR13 and GR14, §2023:14.9.1.4 GR22). Every expected line, column and condition is worked out
/// from the clause its test names: the layouts are written in the comments as the COBOL entries they stand for.
/// </summary>
public sealed class ScreenPlacementTests
{
    private static readonly TerminalSize Size = new(24, 80);

    private static ScreenOperand At(long value) => new(ScreenPositionKind.Absolute, value, -1);

    private static ScreenOperand Plus(long value) => new(ScreenPositionKind.Plus, value, -1);

    private static ScreenOperand Minus(long value) => new(ScreenPositionKind.Minus, value, -1);

    private static ScreenFieldSpec Group(int parent, ScreenOperand line = default, ScreenOperand column = default, int occurs = 0) =>
        new(parent, isGroup: true, 0, ScreenFieldCategory.Alphanumeric, ScreenAttributes.None, ScreenBehavior.None, line, column,
            default, default, occurs);

    private static ScreenFieldSpec Item(int parent, int size, ScreenOperand line = default, ScreenOperand column = default,
        int occurs = 0, ScreenBehavior behavior = ScreenBehavior.Output) =>
        new(parent, isGroup: false, size, ScreenFieldCategory.Alphanumeric, ScreenAttributes.None, behavior, line, column, default,
            default, occurs);

    private static long NoOperand(int index) => throw new InvalidOperationException($"operand {index} read");

    private static PlacedField[] Place(ScreenFieldSpec[] layout, long line = 1, long column = 1) =>
        Place(layout, out _, line, column);

    private static PlacedField[] Place(ScreenFieldSpec[] layout, out ScreenConditionLog log, long line = 1, long column = 1,
        TerminalSize? size = null, int item = 0)
    {
        log = default;
        PlacedField[] fields = ScreenPlacement.Place(layout, item, line, column, NoOperand, size ?? Size);
        foreach (PlacedField field in fields) log.Add(field);
        return fields;
    }

    private static (int Line, int Column)[] Positions(PlacedField[] fields) => [.. fields.Select(f => (f.Line, f.Column))];

    // ---- the defaults ----------------------------------------------------------------------------------------------

    /// <summary>§2023:13.18.14.4 GR17 a: with no LINE and no COLUMN clause and no previous item, "LINE 1 COLUMN 1 of the screen is
    /// assumed"; GR17 b: with a previous item, "the line of that previous item and COLUMN PLUS 1", and COLUMN PLUS 1 "starts
    /// immediately following the preceding screen item" (GR15).</summary>
    [Fact]
    public void ItemsWithoutClauses_FollowEachOtherFromLine1Column1()
    {
        // 01 S.  05 A PIC X(5).  05 B PIC X(3).  05 C PIC X(2).
        PlacedField[] fields = Place([Group(-1), Item(0, 5), Item(0, 3), Item(0, 2)], out ScreenConditionLog log);

        Assert.Equal([(1, 1), (1, 6), (1, 9)], Positions(fields));
        Assert.Equal([1, 2, 3], fields.Select(f => f.Item));
        Assert.All(fields, f => Assert.True(f.Participates));
        Assert.Equal([5, 3, 2], fields.Select(f => f.VisibleLength));
        Assert.Equal(ScreenConditions.None, log.All);
        Assert.Equal(ScreenConditions.None, log.First);
    }

    /// <summary>§2023:13.18.14.4 GR16: "A setting of COLUMN 1 is assumed for screen descriptions that specify the LINE clause but
    /// omit the COLUMN clause"; §2023:13.18.35.4 GR13 b: with no LINE clause "the line of that previous item is assumed".</summary>
    [Fact]
    public void LineWithoutColumn_IsColumn1_AndColumnWithoutLine_KeepsTheLine()
    {
        // 01 S.  05 A PIC X(5) LINE 3 COLUMN 20.  05 B PIC X(4) LINE 5.  05 C PIC X(2) COLUMN 30.
        PlacedField[] fields = Place([Group(-1), Item(0, 5, At(3), At(20)), Item(0, 4, At(5)), Item(0, 2, column: At(30))]);

        Assert.Equal([(3, 20), (5, 1), (5, 30)], Positions(fields));
    }

    // ---- absolute and relative clauses -----------------------------------------------------------------------------

    /// <summary>§2023:13.18.35.4 GR11: the line number is "relative to the start of the screen record. A line number of 1
    /// represents the first line of the screen record"; §2023:13.18.14.4 GR14 says the same of the column; §2023:14.9.11.4 GR14:
    /// the LINE and COLUMN phrases of the statement "give the position on the terminal display screen at which the screen record
    /// ... is to start".</summary>
    [Fact]
    public void AbsoluteClauses_CountFromTheRecordsStart()
    {
        // 01 S.  05 A PIC X(5) LINE 1 COLUMN 1.  05 B PIC X(4) LINE 2 COLUMN 3.     DISPLAY S AT LINE 5 COLUMN 10
        PlacedField[] fields = Place([Group(-1), Item(0, 5, At(1), At(1)), Item(0, 4, At(2), At(3))], line: 5, column: 10);

        Assert.Equal([(5, 10), (6, 12)], Positions(fields));
    }

    /// <summary>§2023:13.18.14.4 GR15: with PLUS or MINUS "the column number is relative to the end of the preceding screen item
    /// in the same screen record, such that if COLUMN PLUS 1 is specified, the screen item starts immediately following the
    /// preceding screen item". A ends in column 8, so PLUS 1 is 9; B ends in column 10, so PLUS 3 is 13; C ends in column 14, so
    /// MINUS 2 is 12.</summary>
    [Fact]
    public void ColumnPlusAndMinus_CountFromTheEndOfThePrecedingItem()
    {
        // 01 S.  05 A PIC X(4) COLUMN 5.  05 B PIC X(2) COLUMN PLUS 1.  05 C PIC X(2) COLUMN PLUS 3.  05 D PIC X COLUMN MINUS 2.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 4, column: At(5)), Item(0, 2, column: Plus(1)), Item(0, 2, column: Plus(3)),
             Item(0, 1, column: Minus(2))]);

        Assert.Equal([(1, 5), (1, 9), (1, 13), (1, 12)], Positions(fields));
    }

    /// <summary>§2023:13.18.35.4 GR12: "PLUS denotes a line position that is increased by the value ... MINUS denotes a line
    /// position that is decreased", counted from the preceding item; B writes LINE and no COLUMN, so its column is 1
    /// (§2023:13.18.14.4 GR16).</summary>
    [Fact]
    public void LinePlusAndMinus_CountFromTheLineOfThePrecedingItem()
    {
        // 01 S.  05 A PIC X(4) LINE 4 COLUMN 7.  05 B PIC X(2) LINE PLUS 2.  05 C PIC X(2) LINE MINUS 3 COLUMN PLUS 5.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 4, At(4), At(7)), Item(0, 2, Plus(2)), Item(0, 2, Minus(3), Plus(5))]);

        // B: line 4 + 2, column 1, ending in column 2. C: line 6 - 3, column 2 + 5.
        Assert.Equal([(4, 7), (6, 1), (3, 7)], Positions(fields));
    }

    /// <summary>§2023:13.18.35.3 SR12 and §2023:13.18.14.3 SR12 admit an identifier: its value at the statement is the clause's
    /// number, for each occurrence of an entry that writes it (§2023:13.18.38.4 GR6 a).</summary>
    [Fact]
    public void IdentifierOperands_GiveTheClausesNumber()
    {
        // 01 S.  05 A PIC X(4) LINE WS-L COLUMN WS-C.  05 B PIC X(2) COLUMN PLUS WS-GAP OCCURS 3.
        static long Operand(int index) => index switch { 0 => 7, 1 => 11, 2 => 4, _ => throw new InvalidOperationException() };
        ScreenFieldSpec[] layout =
        [
            Group(-1),
            Item(0, 4, new ScreenOperand(ScreenPositionKind.Absolute, 0, 0), new ScreenOperand(ScreenPositionKind.Absolute, 0, 1)),
            Item(0, 2, column: new ScreenOperand(ScreenPositionKind.Plus, 0, 2), occurs: 3),
        ];

        PlacedField[] fields = ScreenPlacement.Place(layout, 0, 1, 1, Operand, Size);

        // A: line 7, columns 11 to 14. B(1): 14 + 4 = 18 to 19. B(2): 23 to 24. B(3): 28.
        Assert.Equal([(7, 11), (7, 18), (7, 23), (7, 28)], Positions(fields));
        Assert.False(ScreenPlacement.HasConstantPositions(layout, 0));
        Assert.True(ScreenPlacement.HasConstantPositions([Group(-1), Item(0, 4, At(2), Plus(3))], 0));
    }

    // ---- validity --------------------------------------------------------------------------------------------------

    /// <summary>§2023:13.18.35.4 GR14: "If the explicit or implicit line number of a screen item is zero or exceeds the number of
    /// lines available for a terminal, the EC-SCREEN-LINE-NUMBER exception condition is set to exist and that screen item does
    /// not take part". C has no LINE clause: its implicit line is B's, 25 of 24.</summary>
    [Fact]
    public void LineZeroOrBeyondTheLastLine_DoesNotParticipate()
    {
        // 01 S.  05 A PIC X(3) LINE 0 COLUMN 1.  05 B PIC X(3) LINE 25.  05 C PIC X(3).  05 D PIC X(3) LINE 24.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 3, At(0), At(1)), Item(0, 3, At(25)), Item(0, 3), Item(0, 3, At(24))], out ScreenConditionLog log);

        Assert.Equal([false, false, false, true], fields.Select(f => f.Participates));
        Assert.Equal(
            [ScreenConditions.LineNumber, ScreenConditions.LineNumber, ScreenConditions.LineNumber, ScreenConditions.None],
            fields.Select(f => f.Conditions));
        Assert.Equal([0, 0, 0, 3], fields.Select(f => f.VisibleLength));
        Assert.Equal((24, 1), (fields[3].Line, fields[3].Column));
        Assert.Equal(ScreenConditions.LineNumber, log.All);
        Assert.Equal(ScreenConditions.LineNumber, log.First);
    }

    /// <summary>The record's start counts: with the record at line 20 its line 6 is line 25 of a terminal of 24 lines
    /// (§2023:14.9.11.4 GR14, §2023:13.18.35.4 GR14).</summary>
    [Fact]
    public void LineBeyondTheTerminal_ThroughTheRecordsStart_DoesNotParticipate()
    {
        // 01 S.  05 A PIC X(3) LINE 5.  05 B PIC X(3) LINE 6.       DISPLAY S AT LINE 20
        PlacedField[] fields = Place([Group(-1), Item(0, 3, At(5)), Item(0, 3, At(6))], out ScreenConditionLog log, line: 20);

        Assert.Equal([true, false], fields.Select(f => f.Participates));
        Assert.Equal((24, 1), (fields[0].Line, fields[0].Column));
        Assert.Equal(ScreenConditions.LineNumber, log.All);
    }

    /// <summary>§2023:13.18.14.4 GR18: "If a column number of zero is specified, the EC-SCREEN-STARTING-COLUMN exception condition
    /// is set to exist and the results are as if 1 were specified for the column number". B follows an item that stands in
    /// columns 1 to 3.</summary>
    [Fact]
    public void ColumnZero_IsColumn1_WithTheCondition()
    {
        // 01 S.  05 A PIC X(3) COLUMN 0.  05 B PIC X(2).
        PlacedField[] fields = Place([Group(-1), Item(0, 3, column: At(0)), Item(0, 2)], out ScreenConditionLog log);

        Assert.Equal([(1, 1), (1, 4)], Positions(fields));
        Assert.Equal([true, true], fields.Select(f => f.Participates));
        Assert.Equal([ScreenConditions.StartingColumn, ScreenConditions.None], fields.Select(f => f.Conditions));
        Assert.Equal(ScreenConditions.StartingColumn, log.First);
    }

    /// <summary>A number below 1 that a MINUS phrase gives is treated as the zero of the same rule (row U11): B's column is
    /// 4 - 6, so EC-SCREEN-STARTING-COLUMN exists and B is in column 1 (§2023:13.18.14.4 GR18); D's line is 2 - 2, so
    /// EC-SCREEN-LINE-NUMBER exists and D does not take part (§2023:13.18.35.4 GR14). An item that does not take part is still
    /// the preceding item of the next: E is one line after D's line 0.</summary>
    [Fact]
    public void MinusBelowTheRecordsStart_IsTreatedAsZero()
    {
        // 01 S.  05 A PIC X(2) COLUMN 3.  05 B PIC X(2) COLUMN MINUS 6.  05 C PIC X(2) LINE 2.  05 D PIC X(2) LINE MINUS 2.
        // 05 E PIC X(2) LINE PLUS 1.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 2, column: At(3)), Item(0, 2, column: Minus(6)), Item(0, 2, At(2)), Item(0, 2, Minus(2)),
             Item(0, 2, Plus(1))],
            out ScreenConditionLog log);

        Assert.Equal((1, 1), (fields[1].Line, fields[1].Column));
        Assert.Equal(ScreenConditions.StartingColumn, fields[1].Conditions);
        Assert.True(fields[1].Participates);
        Assert.Equal(ScreenConditions.LineNumber, fields[3].Conditions);
        Assert.False(fields[3].Participates);
        Assert.Equal((1, 1, true), (fields[4].Line, fields[4].Column, fields[4].Participates));
        Assert.Equal(ScreenConditions.StartingColumn, log.First);
        Assert.Equal(ScreenConditions.StartingColumn | ScreenConditions.LineNumber, log.All);
    }

    /// <summary>A record that the statement starts at line 0 or column 0 (row U11): the record's line 1 is line 0 of the
    /// terminal, which is no line (§2023:13.18.35.4 GR14), and its line 2 is line 1; the record's column 1 is column 0 of the
    /// terminal, which is taken as column 1 (§2023:13.18.14.4 GR18).</summary>
    [Fact]
    public void RecordStartedAtZero_IsTreatedAsZero()
    {
        // 01 S.  05 A PIC X(3).  05 B PIC X(3) LINE 2.      DISPLAY S AT LINE 0 COLUMN 0
        PlacedField[] fields = Place([Group(-1), Item(0, 3), Item(0, 3, At(2))], out ScreenConditionLog log, line: 0, column: 0);

        Assert.False(fields[0].Participates);
        Assert.Equal(ScreenConditions.LineNumber | ScreenConditions.StartingColumn, fields[0].Conditions);
        Assert.Equal((1, 1, true), (fields[1].Line, fields[1].Column, fields[1].Participates));
        Assert.Equal(ScreenConditions.StartingColumn, fields[1].Conditions);
        Assert.Equal(ScreenConditions.LineNumber, log.First);
    }

    /// <summary>§2023:13.18.14.4 GR19: "If the explicit or implicit column number of the first character of the screen item
    /// exceeds the number of columns available for a terminal, the EC-SCREEN-STARTING-COLUMN exception condition is set to exist
    /// and that screen item does not take part". B's implicit column is 81: A ends in column 80.</summary>
    [Fact]
    public void StartingColumnBeyondTheLastColumn_DoesNotParticipate()
    {
        // 01 S.  05 A PIC X(4) COLUMN 77.  05 B PIC X(2).  05 C PIC X(2) COLUMN 81.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 4, column: At(77)), Item(0, 2), Item(0, 2, column: At(81))], out ScreenConditionLog log);

        Assert.Equal([true, false, false], fields.Select(f => f.Participates));
        Assert.Equal(
            [ScreenConditions.None, ScreenConditions.StartingColumn, ScreenConditions.StartingColumn],
            fields.Select(f => f.Conditions));
        Assert.Equal(ScreenConditions.StartingColumn, log.All);
    }

    /// <summary>An identifier of 18 digits can hold a number far beyond the terminal; the sums of such numbers stay numbers
    /// beyond the terminal (§2023:13.18.14.4 GR19, §2023:13.18.35.4 GR14) and never come back into it.</summary>
    [Fact]
    public void NumbersFarBeyondTheTerminal_StayBeyondIt()
    {
        // 01 S.  05 A PIC X COLUMN WS-HUGE.  05 B PIC X COLUMN PLUS WS-HUGE.  05 C PIC X LINE PLUS WS-HUGE.
        // 05 D PIC X LINE PLUS WS-HUGE.  05 E PIC X LINE 2 COLUMN 2.
        ScreenOperand Huge(ScreenPositionKind kind) => new(kind, 0, 0);
        ScreenFieldSpec[] layout =
        [
            Group(-1),
            Item(0, 1, column: Huge(ScreenPositionKind.Absolute)),
            Item(0, 1, column: Huge(ScreenPositionKind.Plus)),
            Item(0, 1, Huge(ScreenPositionKind.Plus)),
            Item(0, 1, Huge(ScreenPositionKind.Plus)),
            Item(0, 1, At(2), At(2)),
        ];

        PlacedField[] fields = ScreenPlacement.Place(layout, 0, long.MaxValue, 1, _ => long.MaxValue, Size);

        Assert.Equal([false, false, false, false, false], fields.Select(f => f.Participates));
        Assert.Equal(
            [ScreenConditions.LineNumber | ScreenConditions.StartingColumn, ScreenConditions.LineNumber | ScreenConditions.StartingColumn,
             ScreenConditions.LineNumber, ScreenConditions.LineNumber, ScreenConditions.LineNumber],
            fields.Select(f => f.Conditions));
    }

    /// <summary>§2023:13.18.14.4 GR19, second paragraph: "if the starting column and length of a screen item are such that the
    /// field would extend outside the end of the terminal line, the EC-SCREEN-ITEM-TRUNCATED exception condition is set to exist
    /// and the field is truncated at the end of the line". Columns 78 to 80 hold 3 of A's 10 positions; A is an input item, and
    /// only its visible positions can be keyed (row U8). B ends in column 80 and is whole.</summary>
    [Fact]
    public void ItemPastTheEndOfTheLine_IsTruncated()
    {
        // 01 S.  05 A PIC X(10) COLUMN 78 TO WS-A.  05 B PIC X(3) LINE 2 COLUMN 78.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 10, column: At(78), behavior: ScreenBehavior.Input), Item(0, 3, At(2), At(78))],
            out ScreenConditionLog log);

        Assert.True(fields[0].Participates);
        Assert.Equal(3, fields[0].VisibleLength);
        Assert.Equal(ScreenConditions.ItemTruncated, fields[0].Conditions);
        Assert.Equal(3, fields[1].VisibleLength);
        Assert.Equal(ScreenConditions.None, fields[1].Conditions);
        Assert.Equal(ScreenConditions.ItemTruncated, log.All);
    }

    /// <summary>The conditions are logged in the order detected: by item in declaration order (row U7). A is truncated
    /// (§2023:13.18.14.4 GR19), B has line 0 (§2023:13.18.35.4 GR14), C has column 0 (§2023:13.18.14.4 GR18).</summary>
    [Fact]
    public void Conditions_AreLoggedInDeclarationOrder()
    {
        // 01 S.  05 A PIC X(10) COLUMN 75.  05 B PIC X LINE 0.  05 C PIC X LINE 2 COLUMN 0.
        Place([Group(-1), Item(0, 10, column: At(75)), Item(0, 1, At(0)), Item(0, 1, At(2), At(0))], out ScreenConditionLog log);

        Assert.Equal(ScreenConditions.ItemTruncated, log.First);
        Assert.Equal(ScreenConditions.ItemTruncated | ScreenConditions.LineNumber | ScreenConditions.StartingColumn, log.All);
    }

    /// <summary>The size is the terminal's at the start of the statement (row I12): the same record on a terminal of 10 columns
    /// loses the item that starts in column 13 and cuts the one that crosses column 10.</summary>
    [Fact]
    public void Validity_IsTestedAgainstTheTerminalsSize()
    {
        // 01 S.  05 A PIC X(8) COLUMN 5.  05 B PIC X(2).
        ScreenFieldSpec[] layout = [Group(-1), Item(0, 8, column: At(5)), Item(0, 2)];

        PlacedField[] wide = Place(layout, out ScreenConditionLog none);
        PlacedField[] narrow = Place(layout, out ScreenConditionLog log, size: new TerminalSize(24, 10));

        Assert.Equal(ScreenConditions.None, none.All);
        Assert.Equal([8, 2], wide.Select(f => f.VisibleLength));
        Assert.Equal([6, 0], narrow.Select(f => f.VisibleLength));
        Assert.Equal([true, false], narrow.Select(f => f.Participates));
        Assert.Equal(ScreenConditions.ItemTruncated, log.First);
        Assert.Equal(ScreenConditions.ItemTruncated | ScreenConditions.StartingColumn, log.All);
    }

    // ---- a group's clauses (row U1) --------------------------------------------------------------------------------

    /// <summary>A group's LINE clause "establishes the starting coordinates for a screen item within a screen record"
    /// (§2023:13.18.35.4 GR10) once, where the group begins: the first item starts at the group's line, column 1
    /// (§2023:13.18.14.4 GR16), and the later items follow the preceding item (GR17 b) and their own clauses.</summary>
    [Fact]
    public void GroupLine_PlacesItsFirstItem_AndLaterItemsFollow()
    {
        // 01 G LINE 5.  05 A PIC X(3).  05 B PIC X(3).  05 C PIC X(3) COLUMN 20.  05 D PIC X(3).  05 E PIC X(3) LINE 7.
        // 05 F PIC X(3).
        PlacedField[] fields = Place(
            [Group(-1, At(5)), Item(0, 3), Item(0, 3), Item(0, 3, column: At(20)), Item(0, 3), Item(0, 3, At(7)), Item(0, 3)]);

        Assert.Equal([(5, 1), (5, 4), (5, 20), (5, 23), (7, 1), (7, 4)], Positions(fields));
    }

    /// <summary>A group's LINE and COLUMN: the first item that writes neither clause starts there; an item's own COLUMN is the
    /// record's column, not one counted from the group (§2023:13.18.14.4 GR14); an item's own LINE without COLUMN is column 1
    /// (GR16).</summary>
    [Fact]
    public void GroupLineAndColumn_SetTheRunningPositionOnce()
    {
        // 01 S.  05 G LINE 5 COLUMN 10.  10 A PIC X(3).  10 B PIC X(3).  10 C PIC X(3) COLUMN 30.  10 D PIC X(3) LINE 7.
        PlacedField[] fields = Place(
            [Group(-1), Group(0, At(5), At(10)), Item(1, 3), Item(1, 3), Item(1, 3, column: At(30)), Item(1, 3, At(7))]);

        Assert.Equal([(5, 10), (5, 13), (5, 30), (7, 1)], Positions(fields));
    }

    /// <summary>A group's relative clauses count from the item before the group (§2023:13.18.35.4 GR12, §2023:13.18.14.4 GR15),
    /// and a group's first item that writes its own COLUMN keeps the group's line.</summary>
    [Fact]
    public void GroupRelativeClauses_CountFromThePrecedingItem()
    {
        // 01 S.  05 H PIC X(6) LINE 2 COLUMN 3.  05 G LINE PLUS 2 COLUMN PLUS 4.  10 A PIC X(2).
        // 05 K COLUMN PLUS 3.  10 B PIC X(2).  05 M LINE PLUS 1.  10 C PIC X(2) COLUMN 9.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 6, At(2), At(3)), Group(0, Plus(2), Plus(4)), Item(2, 2), Group(0, column: Plus(3)), Item(4, 2),
             Group(0, Plus(1)), Item(6, 2, column: At(9))]);

        // H ends in column 8. G: line 4, column 12; A ends in column 13. K: column 13 + 3 on line 4. M: line 5; C writes COLUMN 9.
        Assert.Equal([(2, 3), (4, 12), (4, 16), (5, 9)], Positions(fields));
    }

    // ---- OCCURS ----------------------------------------------------------------------------------------------------

    /// <summary>§2023:13.18.38.4 GR6 a: "If the description of that screen item contains a COLUMN clause, each occurrence behaves
    /// as though it had the same COLUMN clause specified". Each occurrence is a field, numbered from 1.</summary>
    [Fact]
    public void Occurs_WithColumnPlus_RepeatsTheClauseForEachOccurrence()
    {
        // 01 S.  05 H PIC X(5).  05 T PIC X(4) COLUMN PLUS 3 OCCURS 3.
        PlacedField[] fields = Place([Group(-1), Item(0, 5), Item(0, 4, column: Plus(3), occurs: 3)]);

        // H: 1 to 5. T(1): 8 to 11. T(2): 14 to 17. T(3): 20.
        Assert.Equal([(1, 1), (1, 8), (1, 14), (1, 20)], Positions(fields));
        Assert.Equal([(1, 0, 0), (2, 1, 0), (2, 2, 0), (2, 3, 0)], fields.Select(f => (f.Item, f.Occurrence1, f.Occurrence2)));
    }

    /// <summary>§2023:13.18.38.4 GR6 c: "If the description of that screen item contains a LINE clause with the PLUS or MINUS
    /// phrase, each occurrence behaves as though it had the same LINE clause specified"; with it the COLUMN clause may be
    /// absolute (§2023:13.18.38.3 SR14) and each occurrence has the same one (GR6 a).</summary>
    [Fact]
    public void Occurs_WithLinePlus_PutsEachOccurrenceOnItsOwnLine()
    {
        // 01 S.  05 H PIC X(5) LINE 3.  05 T PIC X(4) LINE PLUS 1 COLUMN 10 OCCURS 3.  05 U PIC X(2) LINE PLUS 2 OCCURS 2.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 5, At(3)), Item(0, 4, Plus(1), At(10), occurs: 3), Item(0, 2, Plus(2), occurs: 2)]);

        Assert.Equal([(3, 1), (4, 10), (5, 10), (6, 10), (8, 1), (10, 1)], Positions(fields));
    }

    /// <summary>§2023:13.18.38.4 GR6 b: a group with OCCURS that has "a subordinate screen item whose description contains a
    /// COLUMN clause with the PLUS or MINUS phrase" and is subordinate to an entry with a LINE clause: "each occurrence behaves as
    /// though it had the same subordinate entries with the same COLUMN clause specified".</summary>
    [Fact]
    public void OccursGroup_RepeatsItsSubordinateColumnClauses()
    {
        // 01 S.  05 R LINE 3.  10 G OCCURS 3.  15 A PIC X(2) COLUMN PLUS 2.  15 B PIC X(3) COLUMN PLUS 1.
        PlacedField[] fields = Place(
            [Group(-1), Group(0, At(3)), Group(1, occurs: 3), Item(2, 2, column: Plus(2)), Item(2, 3, column: Plus(1))]);

        // Occurrence 1: A 2 to 3, B 4 to 6. Occurrence 2: A 8 to 9, B 10 to 12. Occurrence 3: A 14 to 15, B 16 to 18.
        Assert.Equal([(3, 2), (3, 4), (3, 8), (3, 10), (3, 14), (3, 16)], Positions(fields));
        Assert.Equal(
            [(3, 1), (4, 1), (3, 2), (4, 2), (3, 3), (4, 3)], fields.Select(f => (f.Item, f.Occurrence1)));
    }

    /// <summary>§2023:13.18.38.4 GR6 d: a group with OCCURS that has "a subordinate screen item whose description contains a LINE
    /// clause with the PLUS or MINUS phrase": "each occurrence behaves as though it had the same subordinate entries with the
    /// same LINE clause specified".</summary>
    [Fact]
    public void OccursGroup_RepeatsItsSubordinateLineClauses()
    {
        // 01 S.  05 H PIC X(5).  05 G OCCURS 3.  10 A PIC X(4) LINE PLUS 1.  10 B PIC X(2) COLUMN PLUS 2.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 5), Group(0, occurs: 3), Item(2, 4, Plus(1)), Item(2, 2, column: Plus(2))]);

        // A is in columns 1 to 4 of each line (§2023:13.18.14.4 GR16), B in column 4 + 2.
        Assert.Equal([(1, 1), (2, 1), (2, 6), (3, 1), (3, 6), (4, 1), (4, 6)], Positions(fields));
    }

    /// <summary>§2023:13.18.38.3 SR12 admits two dimensions: the outer table is the first occurrence number. The group's
    /// LINE PLUS 1 repeats for each of its occurrences (§2023:13.18.38.4 GR6 c) and puts the group at column 1
    /// (§2023:13.18.14.4 GR16); the item's COLUMN PLUS 2 repeats for each of its own (GR6 a).</summary>
    [Fact]
    public void TwoDimensions_NumberTheOuterTableFirst()
    {
        // 01 S.  05 H PIC X(5).  05 G LINE PLUS 1 OCCURS 2.  10 C PIC X(3) COLUMN PLUS 2 OCCURS 3.
        PlacedField[] fields = Place([Group(-1), Item(0, 5), Group(0, Plus(1), occurs: 2), Item(2, 3, column: Plus(2), occurs: 3)]);

        // On each line: columns 2 to 4, 6 to 8, 10 to 12.
        Assert.Equal([(1, 1), (2, 2), (2, 6), (2, 10), (3, 2), (3, 6), (3, 10)], Positions(fields));
        Assert.Equal(
            [(0, 0), (1, 1), (1, 2), (1, 3), (2, 1), (2, 2), (2, 3)], fields.Select(f => (f.Occurrence1, f.Occurrence2)));
    }

    /// <summary>§2023:13.18.38.4 GR5: "the data values for corresponding table elements are moved from the data table element to
    /// the screen table element or from the screen table element to the data table element". The corresponding element of a
    /// field is named by its number in each entry of its hierarchy that writes OCCURS, the outermost first, and a table of one
    /// occurrence is a dimension like any other: under G1 OCCURS <paramref name="outer"/> and G2 OCCURS
    /// <paramref name="inner"/> the fields are F(1,1), F(1,2), ... in declaration order.</summary>
    [Theory]
    [InlineData(1, 3)]
    [InlineData(3, 1)]
    [InlineData(1, 1)]
    [InlineData(2, 3)]
    public void EveryWrittenOccurs_IsADimension_NumberedFrom1(int outer, int inner)
    {
        // 01 S.  03 G1 OCCURS outer.  05 G2 OCCURS inner.  07 F PIC X USING T.
        PlacedField[] fields = Place([Group(-1), Group(0, occurs: outer), Group(1, occurs: inner), Item(2, 1)]);

        var expected = new List<(int, int)>();
        for (int first = 1; first <= outer; first++)
            for (int second = 1; second <= inner; second++)
                expected.Add((first, second));
        Assert.Equal(expected, fields.Select(f => (f.Occurrence1, f.Occurrence2)));
        // No LINE or COLUMN clause anywhere: the fields follow each other on line 1 (§2023:13.18.14.4 GR17).
        Assert.Equal(Enumerable.Range(1, outer * inner).Select(column => (1, column)), Positions(fields));
    }

    /// <summary>One dimension: the number is the first, whether the item or a group above it writes the clause, and
    /// OCCURS 1 TIMES gives the number 1. An item whose hierarchy writes no OCCURS has no number.</summary>
    [Fact]
    public void OneDimension_IsTheFirstNumber_AlsoForOccurs1()
    {
        // 01 S.  05 A PIC X.  05 B PIC X OCCURS 1.  05 G OCCURS 1.  10 C PIC X.  05 K OCCURS 2.  10 D PIC X OCCURS 1.
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 1), Item(0, 1, occurs: 1), Group(0, occurs: 1), Item(3, 1), Group(0, occurs: 2), Item(5, 1, occurs: 1)]);

        Assert.Equal(
            [(1, 0, 0), (2, 1, 0), (4, 1, 0), (6, 1, 1), (6, 2, 1)], fields.Select(f => (f.Item, f.Occurrence1, f.Occurrence2)));
    }

    /// <summary>A layout says "no OCCURS clause" with 0; a negative number is no layout.</summary>
    [Fact]
    public void ANegativeOccursNumber_IsRefused() =>
        Assert.Throws<ArgumentOutOfRangeException>(() => Item(0, 1, occurs: -1));

    // ---- the referenced item and the overlap -----------------------------------------------------------------------

    /// <summary>§2023:13.18.35.4 GR10: "Positioning of the screen record and within the screen record appears the same on the
    /// terminal display regardless of whether the whole screen record or just a portion of it is referenced". The fields of a
    /// statement are those of the entry it names and of its subordinates, at the places they have in the whole record.</summary>
    [Fact]
    public void ANamedEntry_HasItsOwnFields_AtTheirPlaces()
    {
        // 01 S.  05 G.  10 A PIC X(2) LINE 3 COLUMN 4.  10 K.  15 B PIC X.  05 C PIC X LINE PLUS 1.
        ScreenFieldSpec[] layout =
            [Group(-1), Group(0), Item(1, 2, At(3), At(4)), Group(1), Item(3, 1), Item(0, 1, Plus(1))];

        (int, int, int)[] Fields(int item) => [.. Place(layout, out _, item: item).Select(f => (f.Item, f.Line, f.Column))];
        Assert.Equal([(2, 3, 4), (4, 3, 6), (5, 4, 1)], Fields(0));
        Assert.Equal([(2, 3, 4), (4, 3, 6)], Fields(1));
        Assert.Equal([(2, 3, 4)], Fields(2));
        Assert.Equal([(4, 3, 6)], Fields(3));
        Assert.Equal([(5, 4, 1)], Fields(5));
    }

    /// <summary>A screen-name takes no subscript, so the name of an entry below one with OCCURS stands for the entry in every
    /// occurrence: "the data values for corresponding table elements are moved" (§2023:13.18.38.4 GR5).</summary>
    [Fact]
    public void ANamedEntryBelowOccurs_HasAFieldInEveryOccurrence()
    {
        // 01 S.  05 G LINE PLUS 1 OCCURS 3.  10 A PIC X(2).  10 B PIC X(3) COLUMN PLUS 2.
        ScreenFieldSpec[] layout = [Group(-1), Group(0, Plus(1), occurs: 3), Item(1, 2), Item(1, 3, column: Plus(2))];

        Assert.Equal([(2, 1), (3, 1), (4, 1)], Positions(Place(layout, out _, item: 2)));
        PlacedField[] fields = Place(layout, out _, item: 3);
        Assert.Equal([(2, 4), (3, 4), (4, 4)], Positions(fields));
        Assert.Equal([1, 2, 3], fields.Select(f => f.Occurrence1));
    }

    /// <summary>The condition of a position belongs to the item that then "does not take part in the execution of the ACCEPT
    /// screen or DISPLAY screen statement" (§2023:13.18.35.4 GR14, §2023:13.18.14.4 GR19). An item the statement does not name takes
    /// no part in it whatever its position, before the named entry or after it.</summary>
    [Fact]
    public void Conditions_AreThoseOfTheNamedEntry()
    {
        // 01 S.  05 A PIC X LINE 30.  05 B PIC X(3) LINE 2 COLUMN 0.  05 C PIC X(5) COLUMN 78.  05 D PIC X LINE 99.
        ScreenFieldSpec[] layout =
            [Group(-1), Item(0, 1, At(30)), Item(0, 3, At(2), At(0)), Item(0, 5, column: At(78)), Item(0, 1, At(99))];

        ScreenConditions Conditions(int item)
        {
            Place(layout, out ScreenConditionLog log, item: item);
            return log.All;
        }
        Assert.Equal(ScreenConditions.LineNumber | ScreenConditions.StartingColumn | ScreenConditions.ItemTruncated, Conditions(0));
        Assert.Equal(ScreenConditions.LineNumber, Conditions(1));
        Assert.Equal(ScreenConditions.StartingColumn, Conditions(2));
        Assert.Equal(ScreenConditions.ItemTruncated, Conditions(3));
        Assert.Equal(ScreenConditions.LineNumber, Conditions(4));
    }

    /// <summary>An absolute clause counts from the start of the screen record (§2023:13.18.35.4 GR11, §2023:13.18.14.4 GR14), and so
    /// does the column 1 of an entry that writes LINE alone (§2023:13.18.14.4 GR16); a relative or an omitted clause counts from the
    /// preceding item (GR12, GR13 b; GR15, GR17 b). The position of an entry reads the operands on that way and no other.</summary>
    [Fact]
    public void Operands_AreReadOnlyWhereAPositionCountsFromThem()
    {
        static ScreenOperand Var(ScreenPositionKind kind, int operand) => new(kind, 0, operand);
        const ScreenPositionKind Absolute = ScreenPositionKind.Absolute, Relative = ScreenPositionKind.Plus;
        ScreenFieldSpec[] layout =
        [
            Group(-1),
            Item(0, 2, Var(Absolute, 0), Var(Absolute, 1)),     // 1: LINE v0 COLUMN v1
            Item(0, 2, Var(Relative, 2)),                       // 2: LINE PLUS v2
            Item(0, 2, column: Var(Relative, 3)),               // 3: COLUMN PLUS v3
            Item(0, 2, column: At(9)),                          // 4: COLUMN 9
            Item(0, 2, At(5), Var(Relative, 4)),                // 5: LINE 5 COLUMN PLUS v4
            Item(0, 2),                                         // 6: neither clause
            Item(0, 2, At(7), At(7)),                           // 7: LINE 7 COLUMN 7
            Group(0, Var(Absolute, 5), Var(Absolute, 6)),       // 8: a group, LINE v5 COLUMN v6
            Item(8, 2, At(8)),                                  // 9: LINE 8
            Item(8, 2),                                         // 10: neither clause
            Item(0, 2, Var(Absolute, 7)),                       // 11: LINE v7
        ];
        int[] Read(int item)
        {
            var read = new SortedSet<int>();
            ScreenPlacement.Place(layout, item, 1, 1, index => { read.Add(index); return 1; }, Size);
            Assert.Equal(read.Count == 0, ScreenPlacement.HasConstantPositions(layout, item));
            return [.. read];
        }

        Assert.Equal([0, 1], Read(1));
        Assert.Equal([0, 2], Read(2));          // the line of 1; column 1
        Assert.Equal([0, 2, 3], Read(3));
        Assert.Equal([0, 2], Read(4));          // the line of 3, which is that of 2; column 9
        Assert.Equal([4], Read(5));             // line 5; the column of 4, which is 9
        Assert.Equal([4], Read(6));
        Assert.Equal([], Read(7));
        Assert.Equal([], Read(9));
        Assert.Equal([], Read(10));             // the line and the column of 9
        Assert.Equal([], Read(8));              // both clauses of the group are followed by an absolute place
        Assert.Equal([7], Read(11));
        Assert.Equal([0, 1, 2, 3, 4, 7], Read(0));
    }

    /// <summary>§2023:13.18.35.4 GR10 over drawn records: the fields of a statement that names an entry are the fields the
    /// statement that names the whole record has for it, with the same places and the same conditions.</summary>
    [Fact]
    public void ANamedEntry_IsPlacedAsInTheWholeRecord()
    {
        var random = new Random(20261227);
        for (int number = 0; number < 2000; number++)
        {
            var layout = new List<ScreenFieldSpec> { Group(-1) };
            Fill(0, 1, 0);
            ScreenFieldSpec[] record = [.. layout];
            PlacedField[] whole = Place(record);
            for (int item = 0; item < record.Length; item++)
                Assert.Equal(whole.Where(f => Within(f.Item, item)), Place(record, out _, item: item));

            void Fill(int parent, int depth, int dimensions)
            {
                for (int entries = random.Next(1, 5); entries > 0; entries--)
                {
                    int occurs = dimensions < 2 && random.Next(6) == 0 ? random.Next(1, 4) : 0;
                    if (depth < 3 && random.Next(3) == 0)
                    {
                        layout.Add(Group(parent, Operand(27), Operand(83), occurs));
                        Fill(layout.Count - 1, depth + 1, dimensions + (occurs > 0 ? 1 : 0));
                    }
                    else layout.Add(Item(parent, random.Next(0, 9), Operand(27), Operand(83), occurs));
                }
            }

            ScreenOperand Operand(int most) => random.Next(6) switch
            {
                0 or 1 => At(random.Next(0, most)),
                2 => Plus(random.Next(0, 5)),
                3 => Minus(random.Next(0, 5)),
                _ => default,
            };

            bool Within(int entry, int item)
            {
                for (; entry >= 0; entry = record[entry].Parent)
                    if (entry == item) return true;
                return false;
            }
        }
    }

    /// <summary>§2023:14.9.11.4 GR13: the items "specified with the FROM, USING, or VALUE clause" are referenced by the DISPLAY,
    /// and "If two or more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to
    /// exist"; §2023:14.9.1.4 GR22 says it of the items with TO or USING for ACCEPT. A (output, columns 1 to 5) and B (input,
    /// columns 4 to 6) have positions in common, but neither statement references both; C (input and output, columns 6 to 8)
    /// overlaps B, and both are input items.</summary>
    [Fact]
    public void Overlap_IsAmongTheItemsTheStatementReferences()
    {
        // 01 S.  05 A PIC X(5) FROM X.  05 B PIC X(3) COLUMN 4 TO Y.  05 C PIC X(3) COLUMN 6 USING Z.
        ScreenFieldSpec[] layout =
        [
            Group(-1),
            Item(0, 5),
            Item(0, 3, column: At(4), behavior: ScreenBehavior.Input),
            Item(0, 3, column: At(6), behavior: ScreenBehavior.Input | ScreenBehavior.Output),
        ];
        PlacedField[] fields = Place(layout);

        Assert.Equal((-1, -1), ScreenPlacement.FindOverlap(layout, fields, ScreenBehavior.Output));
        Assert.Equal((1, 2), ScreenPlacement.FindOverlap(layout, fields, ScreenBehavior.Input));
    }

    /// <summary>Only the fields of the item the statement names count, only on one line, and a field that does not take part
    /// in the statement (§2023:13.18.35.4 GR14) overlaps nothing.</summary>
    [Fact]
    public void Overlap_NeedsACommonPositionOfTwoParticipatingFieldsOfTheItem()
    {
        // 01 S.  05 G.  10 A PIC X(5).  10 B PIC X(5) LINE 2.  05 K.  10 C PIC X(5) LINE 1 COLUMN 5.  10 D PIC X(9) LINE 30.
        // 10 E PIC X(9) LINE 30.
        ScreenFieldSpec[] layout =
        [
            Group(-1), Group(0), Item(1, 5), Item(1, 5, At(2)), Group(0), Item(4, 5, At(1), At(5)), Item(4, 9, At(30)),
            Item(4, 9, At(30)),
        ];
        (int, int) Overlap(int item) => ScreenPlacement.FindOverlap(layout, Place(layout, out _, item: item), ScreenBehavior.Output);
        Assert.Equal((0, 2), Overlap(0));
        Assert.Equal((-1, -1), Overlap(1));
        Assert.Equal((-1, -1), Overlap(4));
    }

    /// <summary>An item without data (BLANK SCREEN, ERASE: §2023:13.17.3 SR7) is a field with a position and no length; the item
    /// after it starts in the same column.</summary>
    [Fact]
    public void ItemWithoutData_HasAPositionAndNoLength()
    {
        // 01 S.  05 FILLER BLANK SCREEN.  05 A PIC X(3).  05 FILLER LINE 3 COLUMN 5 ERASE EOL.  05 B PIC X(2).
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 0, behavior: ScreenBehavior.BlankScreen), Item(0, 3),
             Item(0, 0, At(3), At(5), behavior: ScreenBehavior.EraseLine), Item(0, 2)]);

        Assert.Equal([(1, 1), (1, 1), (3, 5), (3, 5)], Positions(fields));
        Assert.Equal([0, 3, 0, 2], fields.Select(f => f.VisibleLength));
        Assert.All(fields, f => Assert.True(f.Participates));
    }

    /// <summary>§2023:13.18.14.4 GR19 leaves out an item whose "first character" stands beyond the last column. An item with no
    /// character (§2023:13.17.3 SR7) takes part there, and the next item without a COLUMN clause starts in the same column. The line
    /// rule (§2023:13.18.35.4 GR14) has no such words, so an item without a character at a line the terminal lacks is left out.</summary>
    [Fact]
    public void ItemWithoutData_TakesPartBeyondTheLastColumn_ButNotBeyondTheLastLine()
    {
        PlacedField[] fields = Place(
            [Group(-1), Item(0, 80), Item(0, 0, behavior: ScreenBehavior.BlankScreen), Item(0, 1),
             Item(0, 0, At(25), behavior: ScreenBehavior.BlankScreen), Item(0, 0, At(2), At(200), behavior: ScreenBehavior.EraseScreen)]);

        Assert.Equal([true, true, false, false, true], fields.Select(f => f.Participates));
        Assert.Equal([80, 0, 0, 0, 0], fields.Select(f => f.VisibleLength));
        Assert.Equal((1, 81), (fields[1].Line, fields[1].Column));
        Assert.Equal((1, 81), (fields[2].Line, fields[2].Column));
        Assert.Equal([ScreenConditions.None, ScreenConditions.None, ScreenConditions.StartingColumn, ScreenConditions.LineNumber,
            ScreenConditions.None], fields.Select(f => f.Conditions));
    }

    /// <summary>The definition of an overlap ("two or more of these elementary screen items overlap", §2023:14.9.11.4 GR13), applied
    /// to every pair: the answer is the first field, in declaration order, that has a character position in common with an earlier
    /// one, and the first such earlier one. The layouts are drawn from a fixed seed, with fields of 0 to 6 positions on 6 lines.</summary>
    [Fact]
    public void FindOverlap_AnswersTheFirstPairOfTheDefinition()
    {
        var random = new Random(20261226);
        int overlapping = 0;
        for (int number = 0; number < 2000; number++)
        {
            var layout = new List<ScreenFieldSpec> { Group(-1) };
            int count = random.Next(2, 14);
            for (int i = 0; i < count; i++) layout.Add(Item(0, random.Next(0, 7), At(random.Next(1, 7)), At(random.Next(1, 60))));
            PlacedField[] fields = Place([.. layout]);

            (int, int) expected = (-1, -1);
            for (int later = 1; later < fields.Length && expected == (-1, -1); later++)
                for (int earlier = 0; earlier < later && expected == (-1, -1); earlier++)
                    if (Taken(fields[earlier]).Intersect(Taken(fields[later])).Any()) expected = (earlier, later);

            Assert.Equal(expected, ScreenPlacement.FindOverlap([.. layout], fields, ScreenBehavior.Output));
            if (expected != (-1, -1)) overlapping++;
        }
        Assert.InRange(overlapping, 200, 1800);   // the layouts hold both kinds

        static IEnumerable<(int, int)> Taken(PlacedField field) =>
            Enumerable.Range(field.Column, field.VisibleLength).Select(column => (field.Line, column));
    }
}
