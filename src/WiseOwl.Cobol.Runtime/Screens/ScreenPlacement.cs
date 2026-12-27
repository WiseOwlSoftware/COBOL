// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.ComponentModel;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// One field of a placed screen record: one occurrence of an elementary screen item (ISO/IEC 1989:2023 §2023:9.2.1).
/// <paramref name="Item"/> is the entry's index in the layout; <paramref name="Occurrence1"/> is the occurrence number in the
/// outermost entry of the item's hierarchy that writes an OCCURS clause and <paramref name="Occurrence2"/> the number in the next
/// one: each counts from 1, also for <c>OCCURS 1 TIMES</c>, and is 0 when the hierarchy has no such entry; <paramref name="Line"/> and <paramref name="Column"/> are positions of the
/// terminal, valid when <paramref name="Participates"/>; <paramref name="VisibleLength"/> is the number of character positions that fit
/// on the line (§2023:13.18.14.4 GR19), 0 for a field that does not participate and for an item with no character positions, whose
/// column can lie beyond the last one of the terminal; <paramref name="Conditions"/> are the conditions this
/// field's position sets to exist.
/// </summary>
/// <param name="Item">The 0-based index of the entry in the layout.</param>
/// <param name="Occurrence1">The occurrence number of the outer dimension, from 1, or 0 when there is none.</param>
/// <param name="Occurrence2">The occurrence number of the inner dimension, from 1, or 0 when there is none.</param>
/// <param name="Line">The line of the terminal, from 1.</param>
/// <param name="Column">The column of the terminal, from 1.</param>
/// <param name="VisibleLength">The number of character positions that fit on the line.</param>
/// <param name="Participates">Whether the field is shown or read; false when its position is not on the terminal.</param>
/// <param name="Conditions">The conditions its position sets to exist.</param>
public readonly record struct PlacedField(int Item, int Occurrence1, int Occurrence2, int Line, int Column, int VisibleLength,
    bool Participates, ScreenConditions Conditions);

/// <summary>The conditions of one screen statement in the order detected: every one, and the first.</summary>
public struct ScreenConditionLog
{
    /// <summary>Every condition detected.</summary>
    public ScreenConditions All { get; private set; }

    /// <summary>The condition detected first, or none.</summary>
    public ScreenConditions First { get; private set; }

    /// <summary>Record one condition.</summary>
    /// <param name="condition">The condition that arose; <see cref="ScreenConditions.None"/> records nothing.</param>
    public void Add(ScreenConditions condition)
    {
        if (condition == ScreenConditions.None) return;
        if (All == ScreenConditions.None) First = condition;
        All |= condition;
    }
}

/// <summary>
/// The position rules of a screen record. Pure: it reads a layout,
/// the record's start, the values of the identifier operands and the terminal's size, and performs no input or output. The engine
/// calls it at the start of each statement; the compiler calls it for a record whose positions are all constants, to warn of an
/// overlap. It is public because the runtime grants the compiler no <c>InternalsVisibleTo</c>; it is the compiler's and the engine's
/// interface, not one for a hand-written caller.
/// </summary>
/// <remarks>
/// <para>A running position, the line and the last column of the preceding screen item, walks the entries in declaration order.
/// Both are numbers of the screen record: line 1, column 1 is the record's start (§2023:13.18.35.4 GR11, §2023:13.18.14.4 GR14).
/// Before the first item the running position is line 1 with no column used, which gives the first item line 1, column 1
/// (§2023:13.18.35.4 GR13 a, §2023:13.18.14.4 GR17 a).</para>
/// <para>One rule places every entry. A LINE clause without PLUS or MINUS gives the line; PLUS and MINUS add to and subtract from
/// the line of the preceding item (§2023:13.18.35.4 GR12); no LINE clause takes that line (GR13 b). A COLUMN clause without PLUS or
/// MINUS gives the column; PLUS and MINUS count from the last column of the preceding item, so PLUS 1 is the next column
/// (§2023:13.18.14.4 GR15); no COLUMN clause is COLUMN 1 when the entry writes LINE (GR16) and COLUMN PLUS 1 when it does not
/// (GR17 b).</para>
/// <para>A group entry is placed by the same rule as an item of no character positions: its clauses move the running position
/// once, where the group begins, and its first elementary item that writes neither clause starts there (docs/conformance,
/// D-SCREEN-GROUP-POSITION).</para>
/// <para>An entry with OCCURS is placed once for each occurrence, with its clauses and its subordinate entries: "each occurrence
/// behaves as though it had the same COLUMN clause specified", "the same subordinate entries with the same COLUMN clause", and the
/// same for LINE (§2023:13.18.38.4 GR6 a to d).</para>
/// </remarks>
[EditorBrowsable(EditorBrowsableState.Never)]
public static class ScreenPlacement
{
    /// <summary>
    /// Every field of the whole record, in declaration order, an entry with OCCURS once for each occurrence.
    /// <paramref name="line"/> and <paramref name="column"/> are the record's start, the values of the statement's AT phrase or 1
    /// (§2023:14.9.11.4 GR14 to GR16, §2023:14.9.1.4 GR15 to GR17); <paramref name="operand"/> answers the value of an identifier
    /// operand of a LINE or COLUMN clause, the same value each time it is asked in one statement (the engine reads each data item
    /// once for a statement); <paramref name="size"/> is the terminal's size at the start of the statement. The conditions are
    /// added to <paramref name="log"/> in the order detected: by field, and within a field the line, then the starting column,
    /// then the truncation.
    /// </summary>
    /// <param name="layout">The entries of the screen record in the order of the source.</param>
    /// <param name="line">The line the record starts at, from 1.</param>
    /// <param name="column">The column the record starts at, from 1.</param>
    /// <param name="operand">Gives the value of the identifier operand with the given index.</param>
    /// <param name="size">The size of the terminal when the statement starts.</param>
    /// <param name="log">Receives the conditions the positions set to exist.</param>
    public static PlacedField[] Place(ScreenFieldSpec[] layout, long line, long column, Func<int, long> operand, TerminalSize size,
        ref ScreenConditionLog log)
    {
        ArgumentNullException.ThrowIfNull(layout);
        ArgumentNullException.ThrowIfNull(operand);
        var walk = new Walk(layout, Bound(line), Bound(column), operand, size);
        for (int index = 0; index < layout.Length;)
            index = walk.PlaceEntry(index, 0, 0);
        foreach (PlacedField field in walk.Fields)
            AddInOrder(ref log, field.Conditions);
        return [.. walk.Fields];
    }

    /// <summary>The index after the last entry subordinate to <paramref name="item"/>: the fields of a statement that names
    /// <paramref name="item"/> are those whose item index is from <paramref name="item"/> up to this index.</summary>
    /// <param name="layout">The entries of the screen record in the order of the source.</param>
    /// <param name="item">The 0-based index of the entry in <paramref name="layout"/>.</param>
    public static int EndOf(ScreenFieldSpec[] layout, int item)
    {
        ArgumentNullException.ThrowIfNull(layout);
        int end = item + 1;
        while (end < layout.Length && IsWithin(layout, end, item)) end++;
        return end;
    }

    /// <summary>
    /// The first two fields that overlap among the participating fields of <paramref name="item"/> and its subordinates whose
    /// behavior has a flag of <paramref name="kind"/>: <see cref="ScreenBehavior.Output"/> for DISPLAY (§2023:14.9.11.4 GR13),
    /// <see cref="ScreenBehavior.Input"/> for ACCEPT (§2023:14.9.1.4 GR22). The result holds two indexes into
    /// <paramref name="fields"/>, the earlier field first, or (-1, -1) when no two overlap. Two fields overlap when they have a
    /// character position of the terminal in common.
    /// </summary>
    /// <param name="layout">The entries of the screen record in the order of the source.</param>
    /// <param name="fields">The placed fields of the whole record.</param>
    /// <param name="item">The 0-based index of the entry in <paramref name="layout"/>.</param>
    /// <param name="kind">The behavior the compared fields have.</param>
    public static (int Earlier, int Later) FindOverlap(ScreenFieldSpec[] layout, ReadOnlySpan<PlacedField> fields, int item,
        ScreenBehavior kind)
    {
        ArgumentNullException.ThrowIfNull(layout);
        int end = EndOf(layout, item);
        // For each line, the fields read so far in the order of their columns. No two of them overlap, so the fields that a later
        // one overlaps stand next to each other in that order.
        var lines = new Dictionary<int, List<int>>();
        for (int later = 0; later < fields.Length; later++)
        {
            PlacedField field = fields[later];
            if (!TakesPart(layout, field, item, end, kind)) continue;
            if (!lines.TryGetValue(field.Line, out List<int>? line)) lines.Add(field.Line, line = []);
            int at = FirstNotLeftOf(fields, line, field.Column);
            int earliest = int.MaxValue;
            for (int k = at; k < line.Count && Share(fields[line[k]], field); k++) earliest = Math.Min(earliest, line[k]);
            if (earliest != int.MaxValue) return (earliest, later);
            line.Insert(at, later);
        }
        return (-1, -1);
    }

    /// <summary>Whether no LINE or COLUMN clause of the layout has an identifier operand: the positions are known at compile
    /// time, apart from the statement's AT phrase and the terminal's size.</summary>
    /// <param name="layout">The entries of the screen record in the order of the source.</param>
    public static bool HasConstantPositions(ScreenFieldSpec[] layout)
    {
        ArgumentNullException.ThrowIfNull(layout);
        foreach (ScreenFieldSpec entry in layout)
        {
            if (IsIdentifier(entry.Line) || IsIdentifier(entry.Column)) return false;
        }
        return true;
    }

    // A number of a thousand million is beyond every terminal. A larger one is taken as that, so that the sums of a walk stay
    // within a long whatever the operands hold.
    private const long Limit = 1_000_000_000;

    private static long Bound(long number) => Math.Clamp(number, -Limit, Limit);

    private static bool IsIdentifier(ScreenOperand operand) => operand.Kind != ScreenPositionKind.Absent && operand.Operand >= 0;

    private static bool IsWithin(ScreenFieldSpec[] layout, int entry, int ancestor)
    {
        for (int at = layout[entry].Parent; at >= 0; at = layout[at].Parent)
        {
            if (at == ancestor) return true;
        }
        return false;
    }

    private static bool TakesPart(ScreenFieldSpec[] layout, PlacedField field, int item, int end, ScreenBehavior kind) =>
        field.Participates && field.VisibleLength > 0 && field.Item >= item && field.Item < end
        && (layout[field.Item].Behavior & kind) != 0;

    /// <summary>Whether two fields of one line have a character position in common.</summary>
    private static bool Share(PlacedField a, PlacedField b) =>
        a.Column < b.Column + b.VisibleLength && b.Column < a.Column + a.VisibleLength;

    /// <summary>The place in <paramref name="line"/>, fields without a common position in the order of their columns, of the first
    /// that does not end to the left of <paramref name="column"/>. Fields are mostly declared from left to right, so the end of
    /// the line is looked at first.</summary>
    private static int FirstNotLeftOf(ReadOnlySpan<PlacedField> fields, List<int> line, int column)
    {
        int low = 0, high = line.Count;
        if (high > 0 && EndsLeftOf(fields[line[high - 1]])) return high;
        while (low < high)
        {
            int middle = (low + high) / 2;
            if (EndsLeftOf(fields[line[middle]])) low = middle + 1;
            else high = middle;
        }
        return low;

        bool EndsLeftOf(PlacedField field) => field.Column + field.VisibleLength <= column;
    }

    private static void AddInOrder(ref ScreenConditionLog log, ScreenConditions conditions)
    {
        log.Add(conditions & ScreenConditions.LineNumber);
        log.Add(conditions & ScreenConditions.StartingColumn);
        log.Add(conditions & ScreenConditions.ItemTruncated);
    }

    /// <summary>One walk over a layout: the running position and the fields placed so far.</summary>
    private sealed class Walk(ScreenFieldSpec[] layout, long startLine, long startColumn, Func<int, long> operand, TerminalSize size)
    {
        // The running position, in numbers of the screen record: the line of the preceding item and its last column.
        private long _line = 1;
        private long _lastColumn;

        public List<PlacedField> Fields { get; } = [];

        /// <summary>Place every occurrence of an entry and of its subordinates; answer the index after them.</summary>
        public int PlaceEntry(int index, int occurrence1, int occurrence2)
        {
            int occurs = layout[index].Occurs;
            if (occurs == 0) return PlaceOccurrence(index, occurrence1, occurrence2);
            int end = index + 1;
            for (int occurrence = 1; occurrence <= occurs; occurrence++)
            {
                // Every entry that writes OCCURS is a dimension, the outermost the first (§2023:13.18.38.3 SR12 admits two). A
                // number of 0 says that no entry above this one writes the clause. A third dimension, which the compiler
                // refuses, repeats its entry under the numbers of the first two.
                end = occurrence1 == 0 ? PlaceOccurrence(index, occurrence, 0)
                    : occurrence2 == 0 ? PlaceOccurrence(index, occurrence1, occurrence)
                    : PlaceOccurrence(index, occurrence1, occurrence2);
            }
            return end;
        }

        private int PlaceOccurrence(int index, int occurrence1, int occurrence2)
        {
            ScreenFieldSpec entry = layout[index];
            long line = entry.Line.Kind switch
            {
                ScreenPositionKind.Absolute => Value(entry.Line),
                ScreenPositionKind.Plus => _line + Value(entry.Line),
                ScreenPositionKind.Minus => _line - Value(entry.Line),
                _ => _line,
            };
            long column = entry.Column.Kind switch
            {
                ScreenPositionKind.Absolute => Value(entry.Column),
                ScreenPositionKind.Plus => _lastColumn + Value(entry.Column),
                ScreenPositionKind.Minus => _lastColumn - Value(entry.Column),
                _ => entry.Line.Kind == ScreenPositionKind.Absent ? _lastColumn + 1 : 1,
            };

            if (entry.IsGroup)
            {
                _line = line;
                _lastColumn = column - 1;
            }
            else
            {
                Fields.Add(Field(index, occurrence1, occurrence2, entry.Size, line, ref column));
                _line = line;
                _lastColumn = column + entry.Size - 1;
            }

            int next = index + 1;
            while (next < layout.Length && layout[next].Parent == index)
                next = PlaceEntry(next, occurrence1, occurrence2);
            return next;
        }

        /// <summary>The validity rules of one elementary item's position (§2023:13.18.35.4 GR14, §2023:13.18.14.4 GR18 and GR19).
        /// A column number below 1 becomes 1 for this item and for the items placed after it. GR19 is about "the column number of
        /// the first character of the screen item", so it says nothing of an item with no character positions (BLANK, ERASE or
        /// BELL alone, §2023:13.17.3 SR7): such an item takes part at any column of a line the terminal has.</summary>
        private PlacedField Field(int index, int occurrence1, int occurrence2, int length, long line, ref long column)
        {
            var conditions = ScreenConditions.None;
            bool participates = true;

            long screenLine = startLine + line - 1;
            if (line < 1 || screenLine < 1 || screenLine > size.Lines)
            {
                conditions |= ScreenConditions.LineNumber;
                participates = false;
            }

            if (column < 1)
            {
                conditions |= ScreenConditions.StartingColumn;
                column = 1;
            }
            long screenColumn = startColumn + column - 1;
            if (screenColumn < 1)
            {
                conditions |= ScreenConditions.StartingColumn;
                screenColumn = 1;
            }
            if (length > 0 && screenColumn > size.Columns)
            {
                conditions |= ScreenConditions.StartingColumn;
                participates = false;
            }

            int visible = 0;
            if (participates)
            {
                visible = (int)Math.Min(length, Math.Max(size.Columns - screenColumn + 1, 0));
                if (visible < length) conditions |= ScreenConditions.ItemTruncated;
            }
            return new PlacedField(index, occurrence1, occurrence2, Saturate(screenLine), Saturate(screenColumn), visible,
                participates, conditions);
        }

        private long Value(ScreenOperand clause) => Bound(clause.Operand < 0 ? clause.Constant : operand(clause.Operand));

        private static int Saturate(long value) => (int)Math.Clamp(value, int.MinValue, int.MaxValue);
    }
}
