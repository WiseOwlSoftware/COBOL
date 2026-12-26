// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The text of device DISPLAY statements on a virtual screen (docs/rearchitecture/DESIGN-screen-facility.md section 5.4, row I13):
/// it goes at the screen's cursor, a carriage return goes to column 1, a line feed to column 1 of the next line, and the screen
/// scrolls at its last line. What is written on a line, for as long as nothing else moves the cursor, is one run of the screen
/// that takes as many positions as its characters take cells, so the text is shown whole whatever the width of its characters,
/// and the cursor stands after it.
/// </summary>
internal sealed class DeviceText
{
    // The run being written: its characters, where it begins, and the positions it takes on the screen.
    private char[] _run = new char[128];
    private int _length;
    private int _line;
    private int _column;
    private int _positions;

    /// <summary>Write at the cursor.</summary>
    public void Write(VirtualScreen screen, ReadOnlySpan<char> text)
    {
        foreach (char c in text)
        {
            switch (c)
            {
                case '\r':
                    screen.CursorColumn = 1;
                    _length = 0;
                    break;
                case '\n':
                    NextLine(screen);
                    break;
                default:
                    Type(screen, c);
                    break;
            }
        }
    }

    /// <summary>Column 1 of the next line. At the last line the screen scrolls.</summary>
    public void NextLine(VirtualScreen screen)
    {
        _length = 0;
        screen.CursorColumn = 1;
        if (screen.CursorLine < screen.Size.Lines) screen.CursorLine++;
        else screen.Scroll();
    }

    /// <summary>One character of a device DISPLAY: it joins the run the cursor stands after, or begins one at the cursor; a
    /// character that does not fit on the line begins the next line.</summary>
    private void Type(VirtualScreen screen, char c)
    {
        if (!ContinuesRun(screen))
        {
            _length = 0;
            _positions = 0;
            _line = screen.CursorLine;
            _column = screen.CursorColumn;
        }
        Append(c);
        int positions = Positions();
        if (_column + positions - 1 > screen.Size.Columns && (_length > 1 || _column > 1))
        {
            // The character goes to the next line, with the first half of its pair when it is the second half.
            char before = _length > 1 ? _run[_length - 2] : ' ';
            bool pair = char.IsLowSurrogate(c) && char.IsHighSurrogate(before);
            _length -= pair ? 2 : 1;
            if (pair) PutRun(screen, _positions);   // the first half leaves the line it was put on
            NextLine(screen);
            _line = screen.CursorLine;
            _column = 1;
            if (pair) Append(before);
            Append(c);
            positions = Positions();
        }
        PutRun(screen, positions);
    }

    private void Append(char c)
    {
        if (_length == _run.Length) Array.Resize(ref _run, _run.Length * 2);
        _run[_length++] = c;
    }

    /// <summary>The positions the run takes: one for each of its characters, and one for each cell they take.</summary>
    private int Positions() => Math.Max(ScreenCellWidth.Of(_run.AsSpan(0, _length)), _length);

    /// <summary>Whether the cursor stands after the run and the screen still holds it: no screen statement, no carriage
    /// return and no line end came between.</summary>
    private bool ContinuesRun(VirtualScreen screen)
    {
        if (_length == 0 || screen.CursorLine != _line || _line > screen.Size.Lines) return false;
        int columns = screen.Size.Columns;
        if (_column > columns || screen.CursorColumn != Math.Min(_column + _positions, columns)) return false;
        for (int i = 0; i < _positions && _column + i <= columns; i++)
        {
            ScreenCell cell = screen[_line, _column + i];
            if (cell.Character != (i < _length ? _run[i] : ' ') || cell.Attributes != ScreenAttributes.None) return false;
            if (screen.BeginsRun(_line, _column + i) != (i == 0)) return false;
        }
        return true;
    }

    /// <summary>Put the run in <paramref name="positions"/> positions, its characters and then spaces, and stand the
    /// cursor after it.</summary>
    private void PutRun(VirtualScreen screen, int positions)
    {
        _positions = positions;
        Span<char> text = positions <= 256 ? stackalloc char[positions] : new char[positions];
        text.Fill(' ');
        _run.AsSpan(0, _length).CopyTo(text);
        screen.Put(_line, _column, text, ScreenAttributes.None, -1, -1);
        int after = _column + positions;
        screen.CursorColumn = Math.Min(after, screen.Size.Columns);
    }
}
