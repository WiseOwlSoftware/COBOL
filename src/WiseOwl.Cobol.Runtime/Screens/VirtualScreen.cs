// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>One character position of the screen. A color of -1 is the terminal's own default.</summary>
public readonly record struct ScreenCell(char Character, ScreenAttributes Attributes, int Foreground, int Background);

/// <summary>The screen a run unit has, separate from the device that shows it (docs/rearchitecture/DESIGN-screen-facility.md section
/// 4.1). Lines and columns count from 1. It performs no input or output.</summary>
public sealed class VirtualScreen
{
    private ScreenCell[] _cells;

    /// <summary>A cleared screen.</summary>
    public VirtualScreen(TerminalSize size)
    {
        Size = size;
        _cells = new ScreenCell[size.Lines * size.Columns];
        Clear();
    }

    /// <summary>The size.</summary>
    public TerminalSize Size { get; private set; }

    /// <summary>The cursor's line.</summary>
    public int CursorLine { get; set; } = 1;

    /// <summary>The cursor's column.</summary>
    public int CursorColumn { get; set; } = 1;

    /// <summary>Whether the cursor shows.</summary>
    public bool CursorVisible { get; set; } = true;

    /// <summary>The screen's default foreground color (§2023:13.18.7.3 GR3), or -1.</summary>
    public int DefaultForeground { get; set; } = -1;

    /// <summary>The screen's default background color, or -1.</summary>
    public int DefaultBackground { get; set; } = -1;

    private ScreenCell Blank => new(' ', ScreenAttributes.None, DefaultForeground, DefaultBackground);

    /// <summary>The cell at a line and column.</summary>
    public ScreenCell this[int line, int column] => _cells[Index(line, column)];

    /// <summary>Put characters from a position to the right, cut at the end of the line.</summary>
    public void Put(int line, int column, ReadOnlySpan<char> text, ScreenAttributes attributes, int foreground, int background)
    {
        int count = Math.Min(text.Length, Size.Columns - column + 1);
        for (int i = 0; i < count; i++)
            _cells[Index(line, column + i)] = new ScreenCell(text[i], attributes, foreground, background);
    }

    /// <summary>Clear from a position to the end of its line.</summary>
    public void ClearToEndOfLine(int line, int column) =>
        _cells.AsSpan(Index(line, column), Size.Columns - column + 1).Fill(Blank);

    /// <summary>Clear from a position to the end of the screen.</summary>
    public void ClearToEndOfScreen(int line, int column) => _cells.AsSpan(Index(line, column)).Fill(Blank);

    /// <summary>Clear all and place the cursor at line 1, column 1 (§2023:13.18.7.3 GR2).</summary>
    public void Clear()
    {
        _cells.AsSpan().Fill(Blank);
        CursorLine = 1;
        CursorColumn = 1;
    }

    /// <summary>Move every line up by one and clear the last.</summary>
    public void Scroll()
    {
        Array.Copy(_cells, Size.Columns, _cells, 0, _cells.Length - Size.Columns);
        ClearToEndOfLine(Size.Lines, 1);
    }

    /// <summary>Take another size; what fits stays.</summary>
    public void Resize(TerminalSize size)
    {
        if (size == Size) return;
        ScreenCell[] old = _cells;
        TerminalSize was = Size;
        Size = size;
        _cells = new ScreenCell[size.Lines * size.Columns];
        _cells.AsSpan().Fill(Blank);
        for (int line = 0; line < Math.Min(was.Lines, size.Lines); line++)
            Array.Copy(old, line * was.Columns, _cells, line * size.Columns, Math.Min(was.Columns, size.Columns));
        CursorLine = Math.Min(CursorLine, size.Lines);
        CursorColumn = Math.Min(CursorColumn, size.Columns);
    }

    private int Index(int line, int column) => (line - 1) * Size.Columns + column - 1;
}
