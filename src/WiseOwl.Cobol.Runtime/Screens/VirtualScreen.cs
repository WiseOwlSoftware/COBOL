// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>One character position of the screen. A color of -1 is the terminal's own default.</summary>
public readonly record struct ScreenCell(char Character, ScreenAttributes Attributes, int Foreground, int Background);

/// <summary>
/// The screen a run unit has, separate from the device that shows it (docs/rearchitecture/DESIGN-screen-facility.md section 4.1): a
/// grid of cells of the terminal's size, a cursor, and the screen's default colors. Lines and columns count from 1. It performs no
/// input or output.
/// </summary>
/// <remarks>
/// <para>Every operation that writes cells keeps to the screen: the part of a run of characters or of a clearing that lies outside
/// the grid is left out. A statement's placement stands when the terminal's size changes during the statement (row U10), so a field
/// placed on the old size can lie outside the new one.</para>
/// <para>The screen records what happened to it since <see cref="MarkPresented"/>, so that a device writes only the difference:
/// how many lines it scrolled (<see cref="ScrolledLines"/>), and one range of changed columns for each line
/// (<see cref="TryGetChanged"/>). The ranges describe the difference from what the device shows after it has scrolled by that
/// many lines. A new screen, a resized one and one after <see cref="Invalidate"/> have every cell changed and no scroll.</para>
/// </remarks>
public sealed class VirtualScreen
{
    private ScreenCell[] _cells;

    // For each line, the first and last changed column since the screen was presented; the first is 0 for an unchanged line.
    private int[] _changedFrom;
    private int[] _changedTo;

    /// <summary>A cleared screen with every cell changed. A size below one line or one column is taken as one.</summary>
    public VirtualScreen(TerminalSize size)
    {
        Size = AtLeastOne(size);
        _cells = new ScreenCell[Size.Lines * Size.Columns];
        _cells.AsSpan().Fill(Blank);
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

    /// <summary>Put characters from a position to the right, one character for each column, cut at the end of the line. A color of
    /// -1, the color of an item that specifies none or one out of range, is the screen's default color (row I5).</summary>
    public void Put(int line, int column, ReadOnlySpan<char> text, ScreenAttributes attributes, int foreground, int background)
    {
        if (line < 1 || line > Size.Lines) return;
        if (foreground < 0) foreground = DefaultForeground;
        if (background < 0) background = DefaultBackground;
        for (int i = 0; i < text.Length; i++)
        {
            long at = (long)column + i;
            if (at < 1) continue;
            if (at > Size.Columns) break;
            Set(line, (int)at, new ScreenCell(text[i], attributes, foreground, background));
        }
    }

    /// <summary>Clear from a position to the end of its line (ERASE EOL, §2023:13.18.21.4 GR1; from column 1 it is BLANK LINE,
    /// §2023:13.18.7.3 GR1). A cleared cell is a space in the screen's default colors.</summary>
    public void ClearToEndOfLine(int line, int column)
    {
        if (line < 1 || line > Size.Lines) return;
        ScreenCell blank = Blank;
        for (int at = Math.Max(column, 1); at <= Size.Columns; at++)
            Set(line, at, blank);
    }

    /// <summary>Clear from a position to the end of the screen (ERASE EOS, §2023:13.18.21.4 GR1).</summary>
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
        Array.Copy(_changedFrom, 1, _changedFrom, 0, Size.Lines - 1);
        Array.Copy(_changedTo, 1, _changedTo, 0, Size.Lines - 1);
        _changedFrom[^1] = 1;
        _changedTo[^1] = Size.Columns;
        if (ScrolledLines < Size.Lines) ScrolledLines++;
    }

    /// <summary>Take another size: what fits stays, a new cell is a space in the default colors, the cursor moves into the screen,
    /// and every cell is changed, because the device shows a resized window as it pleases.</summary>
    public void Resize(TerminalSize size)
    {
        size = AtLeastOne(size);
        if (size == Size) return;
        ScreenCell[] old = _cells;
        TerminalSize was = Size;
        Size = size;
        _cells = new ScreenCell[size.Lines * size.Columns];
        _cells.AsSpan().Fill(Blank);
        for (int line = 0; line < Math.Min(was.Lines, size.Lines); line++)
            Array.Copy(old, line * was.Columns, _cells, line * size.Columns, Math.Min(was.Columns, size.Columns));
        CursorLine = Math.Clamp(CursorLine, 1, size.Lines);
        CursorColumn = Math.Clamp(CursorColumn, 1, size.Columns);
        _changedFrom = new int[size.Lines];
        _changedTo = new int[size.Lines];
        Invalidate();
    }

    /// <summary>The columns of a line that changed since the screen was presented: false when none did. After a scroll the
    /// line is compared with the line that moved up into its place, not with the one it replaced.</summary>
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

    private void Set(int line, int column, ScreenCell cell)
    {
        int index = Index(line, column);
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
