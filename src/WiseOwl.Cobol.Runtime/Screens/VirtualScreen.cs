// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>One character position of the screen. A color of -1 is the terminal's own default.</summary>
/// <param name="Character">The character shown.</param>
/// <param name="Attributes">The attributes it is shown with.</param>
/// <param name="Foreground">The number of the foreground color, 0 to 7, or -1 for the terminal's own.</param>
/// <param name="Background">The number of the background color, 0 to 7, or -1 for the terminal's own.</param>
public readonly record struct ScreenCell(char Character, ScreenAttributes Attributes, int Foreground, int Background);

/// <summary>
/// The screen a run unit has, separate from the device that shows it: a
/// grid of cells of the terminal's size, a cursor, and the screen's default colors. Lines and columns count from 1. It performs no
/// input or output.
/// </summary>
/// <remarks>
/// <para>Every operation that writes cells keeps to the screen: the part of a run of characters or of a clearing that lies outside
/// the grid is left out. A statement's placement stands when the terminal's size changes during the statement (docs/conformance,
/// D-SCREEN-RESIZE), so a field placed on the old size can lie outside the new one.</para>
/// <para>The screen records what happened to it since <see cref="MarkPresented"/>, so that a device writes only the difference:
/// how many lines it scrolled (<see cref="ScrolledLines"/>), and one range of changed columns for each line
/// (<see cref="TryGetChanged"/>). The ranges describe the difference from what the device shows after it has scrolled by that
/// many lines. A new screen, a resized one and one after <see cref="Invalidate"/> have every cell changed and no scroll.</para>
/// <para>The screen also records where a run begins (<see cref="BeginsRun"/>): what one <see cref="Put"/> or one clearing wrote is a
/// run, and a device that shows a character in two cells or in none lays out each run in the cells of its own columns,
/// so a field starts at its column whatever the field before it holds. Where the runs begin is no part of the record of
/// changes: a device that lays out a line by its runs reads them when it presents the line.</para>
/// </remarks>
public sealed class VirtualScreen
{
    private ScreenCell[] _cells;

    // For each cell, whether a run begins there. Column 1 of a line begins a run without a mark.
    private bool[] _begins;

    // For each line, the first and last changed column since the screen was presented; the first is 0 for an unchanged line.
    private int[] _changedFrom;
    private int[] _changedTo;

    /// <summary>A cleared screen with every cell changed. A size below one line or one column is taken as one.</summary>
    /// <param name="size">The number of lines and columns.</param>
    public VirtualScreen(TerminalSize size)
    {
        Size = AtLeastOne(size);
        _cells = new ScreenCell[Size.Lines * Size.Columns];
        _cells.AsSpan().Fill(Blank);
        _begins = new bool[_cells.Length];
        _changedFrom = new int[Size.Lines];
        _changedTo = new int[Size.Lines];
        Invalidate();
    }

    /// <summary>The size.</summary>
    public TerminalSize Size { get; private set; }

    /// <summary>The cursor's line.</summary>
    public int CursorLine { get; set; } = 1;

    /// <summary>The cursor's column.</summary>
    public int CursorColumn { get; set; } = 1;

    /// <summary>Whether the cursor shows.</summary>
    public bool CursorVisible { get; set; } = true;

    /// <summary>The screen's default foreground color (§2023:13.18.7.3 GR4), or -1 for the terminal's own.</summary>
    public int DefaultForeground { get; set; } = -1;

    /// <summary>The screen's default background color (§2023:13.18.7.3 GR3), or -1 for the terminal's own.</summary>
    public int DefaultBackground { get; set; } = -1;

    /// <summary>
    /// The lines the screen scrolled since it was presented, at most its number of lines. A device that shows what the screen held
    /// when it was presented shows the screen again after it scrolls up by this many lines (a line feed for each, with the cursor
    /// in the last line), takes each line that came in at the bottom as unknown, and writes the changed columns. At the number of
    /// lines nothing the device showed is left, and every cell is changed.
    /// </summary>
    public int ScrolledLines { get; private set; }

    /// <summary>Whether the screen scrolled or any cell changed since the screen was presented.</summary>
    public bool HasChanges
    {
        get
        {
            if (ScrolledLines != 0) return true;
            foreach (int from in _changedFrom)
            {
                if (from != 0) return true;
            }
            return false;
        }
    }

    private ScreenCell Blank => new(' ', ScreenAttributes.None, DefaultForeground, DefaultBackground);

    /// <summary>The cell at a line and column of the screen.</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="column">The column, from 1.</param>
    public ScreenCell this[int line, int column]
    {
        get
        {
            ArgumentOutOfRangeException.ThrowIfLessThan(line, 1);
            ArgumentOutOfRangeException.ThrowIfGreaterThan(line, Size.Lines);
            ArgumentOutOfRangeException.ThrowIfLessThan(column, 1);
            ArgumentOutOfRangeException.ThrowIfGreaterThan(column, Size.Columns);
            return _cells[Index(line, column)];
        }
    }

    /// <summary>Whether a run begins at a position: column 1 of a line, the first position of what one <see cref="Put"/> or one
    /// clearing wrote, and the position after the last one a <see cref="Put"/> wrote.</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="column">The column, from 1.</param>
    public bool BeginsRun(int line, int column)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(line, 1);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(line, Size.Lines);
        ArgumentOutOfRangeException.ThrowIfLessThan(column, 1);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(column, Size.Columns);
        return column == 1 || _begins[Index(line, column)];
    }

    /// <summary>Put characters from a position to the right, one character for each column, cut at the end of the line. A color of
    /// -1, the color of an item that specifies none or one out of range, is the screen's default color. The characters
    /// are one run (<see cref="BeginsRun"/>).</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="column">The column, from 1.</param>
    /// <param name="text">The characters to write.</param>
    /// <param name="attributes">The attributes to show them with.</param>
    /// <param name="foreground">The number of the foreground color, 0 to 7, or -1 for the default.</param>
    /// <param name="background">The number of the background color, 0 to 7, or -1 for the default.</param>
    public void Put(int line, int column, ReadOnlySpan<char> text, ScreenAttributes attributes, int foreground, int background)
    {
        if (line < 1 || line > Size.Lines) return;
        if (foreground < 0) foreground = DefaultForeground;
        if (background < 0) background = DefaultBackground;
        bool first = true;
        for (int i = 0; i < text.Length; i++)
        {
            long at = (long)column + i;
            if (at < 1) continue;
            if (at > Size.Columns) break;
            Set(line, (int)at, new ScreenCell(text[i], attributes, foreground, background), first);
            first = false;
        }
        long after = (long)column + text.Length;
        if (!first && after <= Size.Columns) _begins[Index(line, (int)after)] = true;
    }

    /// <summary>Clear from a position to the end of its line (ERASE EOL, §2023:13.18.21.4 GR1; from column 1 it is BLANK LINE,
    /// §2023:13.18.7.3 GR1). A cleared cell is a space in the screen's default colors.</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="column">The column, from 1.</param>
    public void ClearToEndOfLine(int line, int column)
    {
        if (line < 1 || line > Size.Lines) return;
        ScreenCell blank = Blank;
        int first = Math.Max(column, 1);
        for (int at = first; at <= Size.Columns; at++)
            Set(line, at, blank, beginsRun: at == first);
    }

    /// <summary>Clear from a position to the end of the screen (ERASE EOS, §2023:13.18.21.4 GR1).</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="column">The column, from 1.</param>
    public void ClearToEndOfScreen(int line, int column)
    {
        if (line > Size.Lines) return;
        if (line < 1) (line, column) = (1, 1);
        ClearToEndOfLine(line, column);
        for (int below = line + 1; below <= Size.Lines; below++)
            ClearToEndOfLine(below, 1);
    }

    /// <summary>Clear all in the screen's default colors and place the cursor at line 1, column 1 (§2023:13.18.7.3 GR2).</summary>
    public void Clear()
    {
        ClearToEndOfScreen(1, 1);
        CursorLine = 1;
        CursorColumn = 1;
    }

    /// <summary>
    /// BLANK SCREEN. A color number of 0 to 7, the color the hierarchy of the item with BLANK SCREEN specifies, becomes the screen's
    /// default color and stays it until another BLANK SCREEN gives another (§2023:13.18.7.3 GR3 and GR4); any other value leaves the
    /// default as it is. Then the screen is cleared in the default colors, "the background color for the entire screen is set to the
    /// value applicable at the time", and the cursor is placed at line 1, column 1 (GR2).
    /// </summary>
    /// <param name="foreground">The number of the foreground color, 0 to 7, or -1 for the default.</param>
    /// <param name="background">The number of the background color, 0 to 7, or -1 for the default.</param>
    public void BlankScreen(int foreground, int background)
    {
        if (foreground is >= 0 and <= 7) DefaultForeground = foreground;
        if (background is >= 0 and <= 7) DefaultBackground = background;
        Clear();
    }

    /// <summary>Move every line up by one and clear the last in the default colors. The cursor keeps its position. The scroll is
    /// recorded as a scroll: the changed columns of each line move up with the line, and the new last line is changed in every
    /// column, so a device scrolls and writes one line where a redraw would write them all.</summary>
    public void Scroll()
    {
        Array.Copy(_cells, Size.Columns, _cells, 0, _cells.Length - Size.Columns);
        _cells.AsSpan(_cells.Length - Size.Columns).Fill(Blank);
        Array.Copy(_begins, Size.Columns, _begins, 0, _begins.Length - Size.Columns);
        _begins.AsSpan(_begins.Length - Size.Columns).Clear();
        Array.Copy(_changedFrom, 1, _changedFrom, 0, Size.Lines - 1);
        Array.Copy(_changedTo, 1, _changedTo, 0, Size.Lines - 1);
        _changedFrom[^1] = 1;
        _changedTo[^1] = Size.Columns;
        if (ScrolledLines < Size.Lines) ScrolledLines++;
    }

    /// <summary>Take another size: what fits stays, a new cell is a space in the default colors, the cursor moves into the screen,
    /// and every cell is changed, because the device shows a resized window as it pleases.</summary>
    /// <param name="size">The number of lines and columns.</param>
    public void Resize(TerminalSize size)
    {
        size = AtLeastOne(size);
        if (size == Size) return;
        ScreenCell[] old = _cells;
        bool[] oldBegins = _begins;
        TerminalSize was = Size;
        Size = size;
        _cells = new ScreenCell[size.Lines * size.Columns];
        _cells.AsSpan().Fill(Blank);
        _begins = new bool[_cells.Length];
        for (int line = 0; line < Math.Min(was.Lines, size.Lines); line++)
        {
            Array.Copy(old, line * was.Columns, _cells, line * size.Columns, Math.Min(was.Columns, size.Columns));
            Array.Copy(oldBegins, line * was.Columns, _begins, line * size.Columns, Math.Min(was.Columns, size.Columns));
            if (size.Columns > was.Columns) _begins[line * size.Columns + was.Columns] = true;   // the new columns are a run
        }
        CursorLine = Math.Clamp(CursorLine, 1, size.Lines);
        CursorColumn = Math.Clamp(CursorColumn, 1, size.Columns);
        _changedFrom = new int[size.Lines];
        _changedTo = new int[size.Lines];
        Invalidate();
    }

    /// <summary>The columns of a line that changed since the screen was presented: false when none did. After a scroll the
    /// line is compared with the line that moved up into its place, not with the one it replaced.</summary>
    /// <param name="line">The line, from 1.</param>
    /// <param name="firstColumn">The first column that changed, or 0 when none did.</param>
    /// <param name="lastColumn">The last column that changed, or 0 when none did.</param>
    public bool TryGetChanged(int line, out int firstColumn, out int lastColumn)
    {
        ArgumentOutOfRangeException.ThrowIfLessThan(line, 1);
        ArgumentOutOfRangeException.ThrowIfGreaterThan(line, Size.Lines);
        firstColumn = _changedFrom[line - 1];
        lastColumn = _changedTo[line - 1];
        return firstColumn != 0;
    }

    /// <summary>The device shows the screen: no cell is changed and no scroll is outstanding.</summary>
    public void MarkPresented()
    {
        ScrolledLines = 0;
        Array.Clear(_changedFrom);
        Array.Clear(_changedTo);
    }

    /// <summary>The device may show anything (another program wrote to it): every cell is changed, and a scroll of what it
    /// shows would bring nothing, so none is outstanding.</summary>
    public void Invalidate()
    {
        ScrolledLines = 0;
        Array.Fill(_changedFrom, 1);
        Array.Fill(_changedTo, Size.Columns);
    }

    /// <summary>The characters of the screen as text: the lines from line 1, separated by a line feed, without the trailing
    /// spaces of a line and without the empty lines after the last line that has a character. An empty screen is the empty
    /// string.</summary>
    public string ToText()
    {
        var text = new StringBuilder();
        int pendingLines = 0;
        for (int line = 1; line <= Size.Lines; line++)
        {
            ReadOnlySpan<ScreenCell> cells = _cells.AsSpan(Index(line, 1), Size.Columns);
            int length = cells.Length;
            while (length > 0 && cells[length - 1].Character == ' ') length--;
            if (length > 0)
            {
                text.Append('\n', pendingLines);
                pendingLines = 0;
                foreach (ScreenCell cell in cells[..length])
                    text.Append(cell.Character);
            }
            pendingLines++;
        }
        return text.ToString();
    }

    private void Set(int line, int column, ScreenCell cell, bool beginsRun)
    {
        int index = Index(line, column);
        _begins[index] = beginsRun;
        if (_cells[index] == cell) return;
        _cells[index] = cell;
        ref int from = ref _changedFrom[line - 1];
        ref int to = ref _changedTo[line - 1];
        if (from == 0)
        {
            from = column;
            to = column;
        }
        else
        {
            from = Math.Min(from, column);
            to = Math.Max(to, column);
        }
    }

    private int Index(int line, int column) => (line - 1) * Size.Columns + column - 1;

    private static TerminalSize AtLeastOne(TerminalSize size) => new(Math.Max(size.Lines, 1), Math.Max(size.Columns, 1));
}
