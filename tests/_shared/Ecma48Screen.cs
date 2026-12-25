// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// A small interpreter of the ECMA-48 control functions a terminal reads (docs/rearchitecture/DESIGN-screen-facility.md sections
/// 6.1 and 6.4): the grid of cells, the cursor and the rendition a real terminal would have after the same characters. The tests
/// of the writer feed it what the writer wrote, and the pseudo-terminal tests feed it what a console host wrote, so one reading of
/// the control functions judges both. A cell's attributes and colors are in COBOL's terms (<see cref="ScreenAttributes"/>, the
/// color numbers of §2023:9.2.7). The second cell of a character two cells wide holds an empty text.
/// </summary>
public sealed class Ecma48Screen
{
    /// <summary>One cell of the device: the character with the combining characters written after it, and its rendition.</summary>
    public readonly record struct Cell(string Text, ScreenAttributes Attributes, int Foreground, int Background);

    private static readonly Cell Blank = new(" ", ScreenAttributes.None, -1, -1);
    private static ReadOnlySpan<int> CobolColor => [0, 4, 2, 6, 1, 5, 3, 7];

    private readonly Func<int, int> _cellsOf;
    private Cell[,] _cells;
    private ScreenAttributes _attributes;
    private int _foreground = -1, _background = -1;
    private bool _wrapPending;
    private char _highSurrogate;

    private enum State { Ground, Escape, Sequence, String, StringEscape, Skip }
    private State _state;
    private readonly StringBuilder _parameters = new();

    /// <summary>A blank device of <paramref name="size"/>. <paramref name="cellsOf"/> answers how many cells a code point takes
    /// (0, 1 or 2).</summary>
    public Ecma48Screen(TerminalSize size, Func<int, int> cellsOf)
    {
        Size = size;
        _cellsOf = cellsOf;
        _cells = new Cell[size.Lines, size.Columns];
        Fill(1, 1, size.Lines, size.Columns);
    }

    /// <summary>The size.</summary>
    public TerminalSize Size { get; private set; }

    /// <summary>The cursor's line, from 1.</summary>
    public int CursorLine { get; private set; } = 1;

    /// <summary>The cursor's column, from 1.</summary>
    public int CursorColumn { get; private set; } = 1;

    /// <summary>Whether the cursor shows (DECTCEM).</summary>
    public bool CursorVisible { get; private set; } = true;

    /// <summary>How many times the bell sounded.</summary>
    public int Bells { get; private set; }

    /// <summary>Whether the device was asked to report its cursor position (DSR 6), which the terminal layer never does.</summary>
    public bool AskedCursorPosition { get; private set; }

    /// <summary>The control functions read that this interpreter does not know.</summary>
    public List<string> Unknown { get; } = [];

    /// <summary>The rendition in force is the default one.</summary>
    public bool RenditionIsDefault => _attributes == ScreenAttributes.None && _foreground < 0 && _background < 0;

    /// <summary>The cell at a line and column, both from 1.</summary>
    public Cell this[int line, int column] => _cells[line - 1, column - 1];

    /// <summary>The characters of a line, without the trailing spaces.</summary>
    public string Line(int line)
    {
        var text = new StringBuilder();
        for (int c = 0; c < Size.Columns; c++) text.Append(_cells[line - 1, c].Text);
        return text.ToString().TrimEnd(' ');
    }

    /// <summary>The lines, joined by line feeds, without the trailing empty lines.</summary>
    public string Text()
    {
        var lines = new List<string>();
        for (int l = 1; l <= Size.Lines; l++) lines.Add(Line(l));
        while (lines.Count > 0 && lines[^1].Length == 0) lines.RemoveAt(lines.Count - 1);
        return string.Join("\n", lines);
    }

    /// <summary>The device takes another size: what fits stays, as a terminal window does.</summary>
    public void Resize(TerminalSize size)
    {
        Cell[,] old = _cells;
        TerminalSize was = Size;
        Size = size;
        _cells = new Cell[size.Lines, size.Columns];
        Cell blank = Blank;
        for (int l = 0; l < size.Lines; l++)
            for (int c = 0; c < size.Columns; c++)
                _cells[l, c] = l < was.Lines && c < was.Columns ? old[l, c] : blank;
        CursorLine = Math.Min(CursorLine, size.Lines);
        CursorColumn = Math.Min(CursorColumn, size.Columns);
        _wrapPending = false;
    }

    /// <summary>The device reads characters.</summary>
    public void Write(ReadOnlySpan<char> text)
    {
        foreach (char c in text) Read(c);
    }

    private void Read(char c)
    {
        switch (_state)
        {
            case State.Ground:
                if (c == '\u001B') _state = State.Escape;
                else if (c < ' ' || c == '\u007F') Control(c);
                else Print(c);
                break;
            case State.Escape:
                _state = State.Ground;
                switch (c)
                {
                    case '[': _parameters.Clear(); _state = State.Sequence; break;
                    case ']' or 'P' or '_' or '^' or 'X': _state = State.String; break;
                    case '(' or ')' or '*' or '+' or '#' or '%': _state = State.Skip; break;
                    case '=' or '>' or '7' or '8' or '\\': break;
                    case 'M': if (CursorLine > 1) CursorLine--; break;
                    default: Unknown.Add("ESC " + c); break;
                }
                break;
            case State.Skip:
                _state = State.Ground;
                break;
            case State.String:
                if (c == '\u0007') _state = State.Ground;
                else if (c == '\u001B') _state = State.StringEscape;
                break;
            case State.StringEscape:
                _state = c == '\\' ? State.Ground : State.String;
                break;
            case State.Sequence:
                if (c is >= '@' and <= '~')
                {
                    _state = State.Ground;
                    Sequence(_parameters.ToString(), c);
                }
                else if (c < ' ') Control(c);
                else _parameters.Append(c);
                break;
        }
    }

    private void Control(char c)
    {
        switch (c)
        {
            case '\u0007': Bells++; break;
            case '\b': _wrapPending = false; if (CursorColumn > 1) CursorColumn--; break;
            case '\t': _wrapPending = false; CursorColumn = Math.Min(Size.Columns, (CursorColumn - 1) / 8 * 8 + 9); break;
            case '\n': _wrapPending = false; LineFeed(); break;
            case '\r': _wrapPending = false; CursorColumn = 1; break;
        }
    }

    private void LineFeed()
    {
        if (CursorLine < Size.Lines) { CursorLine++; return; }
        ScrollUp(1);
    }

    private void ScrollUp(int count)
    {
        for (int n = 0; n < count; n++)
        {
            for (int l = 1; l < Size.Lines; l++)
                for (int c = 0; c < Size.Columns; c++)
                    _cells[l - 1, c] = _cells[l, c];
            Fill(Size.Lines, 1, Size.Lines, Size.Columns);
        }
    }

    private void Print(char c)
    {
        int codePoint = c;
        if (char.IsHighSurrogate(c)) { _highSurrogate = c; return; }
        if (char.IsLowSurrogate(c))
        {
            if (_highSurrogate == 0) return;
            codePoint = char.ConvertToUtf32(_highSurrogate, c);
            _highSurrogate = '\0';
        }
        string text = char.ConvertFromUtf32(codePoint);
        int cells = _cellsOf(codePoint);
        if (cells == 0)
        {
            int column = _wrapPending ? CursorColumn : CursorColumn - 1;
            if (column >= 1) _cells[CursorLine - 1, column - 1] = _cells[CursorLine - 1, column - 1] with { Text = _cells[CursorLine - 1, column - 1].Text + text };
            return;
        }
        if (_wrapPending || CursorColumn + cells - 1 > Size.Columns)
        {
            _wrapPending = false;
            CursorColumn = 1;
            LineFeed();
        }
        _cells[CursorLine - 1, CursorColumn - 1] = new Cell(text, _attributes, _foreground, _background);
        if (cells == 2) _cells[CursorLine - 1, CursorColumn] = new Cell("", _attributes, _foreground, _background);
        CursorColumn += cells;
        if (CursorColumn > Size.Columns)
        {
            CursorColumn = Size.Columns;
            _wrapPending = true;
        }
    }

    private void Fill(int firstLine, int firstColumn, int lastLine, int lastColumn)
    {
        var blank = new Cell(" ", ScreenAttributes.None, -1, _background);
        for (int l = firstLine; l <= lastLine; l++)
            for (int c = l == firstLine ? firstColumn : 1; c <= (l == lastLine ? lastColumn : Size.Columns); c++)
                _cells[l - 1, c - 1] = blank;
    }

    private void Sequence(string parameters, char final)
    {
        if (parameters.StartsWith('?'))
        {
            if (final is 'h' or 'l')
            {
                foreach (string mode in parameters[1..].Split(';'))
                    if (mode == "25") CursorVisible = final == 'h';
                return;
            }
            Unknown.Add("CSI " + parameters + final);
            return;
        }
        int[] p = [.. parameters.Split(';').Select(s => int.TryParse(s, NumberStyles.None, CultureInfo.InvariantCulture, out int n) ? n : 0)];
        int first = p.Length > 0 ? p[0] : 0;
        int count = Math.Max(first, 1);
        if (final != 'm' && final != 'n') _wrapPending = false;
        switch (final)
        {
            case 'A': CursorLine = Math.Max(1, CursorLine - count); break;
            case 'B': CursorLine = Math.Min(Size.Lines, CursorLine + count); break;
            case 'C': CursorColumn = Math.Min(Size.Columns, CursorColumn + count); break;
            case 'D': CursorColumn = Math.Max(1, CursorColumn - count); break;
            case 'G': CursorColumn = Math.Clamp(count, 1, Size.Columns); break;
            case 'd': CursorLine = Math.Clamp(count, 1, Size.Lines); break;
            case 'H' or 'f':
                CursorLine = Math.Clamp(count, 1, Size.Lines);
                CursorColumn = Math.Clamp(p.Length > 1 ? Math.Max(p[1], 1) : 1, 1, Size.Columns);
                break;
            case 'J':
                if (first == 0) Fill(CursorLine, CursorColumn, Size.Lines, Size.Columns);
                else if (first == 1) Fill(1, 1, CursorLine, CursorColumn);
                else Fill(1, 1, Size.Lines, Size.Columns);
                break;
            case 'K':
                if (first == 0) Fill(CursorLine, CursorColumn, CursorLine, Size.Columns);
                else if (first == 1) Fill(CursorLine, 1, CursorLine, CursorColumn);
                else Fill(CursorLine, 1, CursorLine, Size.Columns);
                break;
            case 'X': Fill(CursorLine, CursorColumn, CursorLine, Math.Min(Size.Columns, CursorColumn + count - 1)); break;
            case 'S': ScrollUp(count); break;
            case 'm': Rendition(p); break;
            case 'n': if (first == 6) AskedCursorPosition = true; break;
            case 'h' or 'l' or 'r' or 't' or 'c' or 'q': break;
            default: Unknown.Add("CSI " + parameters + final); break;
        }
    }

    private void Rendition(int[] p)
    {
        if (p.Length == 0) p = [0];
        for (int i = 0; i < p.Length; i++)
        {
            int n = p[i];
            switch (n)
            {
                case 0: _attributes = ScreenAttributes.None; _foreground = _background = -1; break;
                case 1: _attributes |= ScreenAttributes.Highlight; break;
                case 2: _attributes |= ScreenAttributes.Lowlight; break;
                case 4: _attributes |= ScreenAttributes.Underline; break;
                case 5: _attributes |= ScreenAttributes.Blink; break;
                case 7: _attributes |= ScreenAttributes.ReverseVideo; break;
                case 22: _attributes &= ~(ScreenAttributes.Highlight | ScreenAttributes.Lowlight); break;
                case 24: _attributes &= ~ScreenAttributes.Underline; break;
                case 25: _attributes &= ~ScreenAttributes.Blink; break;
                case 27: _attributes &= ~ScreenAttributes.ReverseVideo; break;
                case >= 30 and <= 37: _foreground = CobolColor[n - 30]; break;
                case 39: _foreground = -1; break;
                case >= 40 and <= 47: _background = CobolColor[n - 40]; break;
                case 49: _background = -1; break;
                case >= 90 and <= 97: _foreground = CobolColor[n - 90]; _attributes |= ScreenAttributes.Highlight; break;
                case >= 100 and <= 107: _background = CobolColor[n - 100]; break;
                case 38 or 48:
                    if (i + 2 < p.Length && p[i + 1] == 5)
                    {
                        if (p[i + 2] is >= 0 and <= 7) { if (n == 38) _foreground = CobolColor[p[i + 2]]; else _background = CobolColor[p[i + 2]]; }
                        i += 2;
                    }
                    else if (i + 1 < p.Length && p[i + 1] == 2) i += 4;
                    break;
                default: Unknown.Add("SGR " + n.ToString(CultureInfo.InvariantCulture)); break;
            }
        }
    }
}
