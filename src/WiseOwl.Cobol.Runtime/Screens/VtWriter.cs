// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// Makes a device that reads ECMA-48 control sequences show a <see cref="VirtualScreen"/>
/// (docs/rearchitecture/DESIGN-screen-facility.md section 5.3). It keeps a copy of what the device shows and writes only what
/// differs, on the lines the screen records as changed: cursor position (CUP) before everything it draws, select graphic
/// rendition (SGR) when the rendition changes, erase in display (ED) when it begins, when the size changes and when every line
/// of the screen is changed (<see cref="VirtualScreen.Invalidate"/>: the device may show anything), a line feed in the last
/// line for each line the screen scrolled (<see cref="VirtualScreen.ScrolledLines"/>), cursor visibility (DECTCEM: the cursor
/// is hidden while it draws), and BEL.
/// It never asks the device for anything.
/// </summary>
/// <remarks>
/// <para><b>Colors.</b> COBOL numbers the colors black 0, blue 1, green 2, cyan 3, red 4, magenta 5, brown or yellow 6 and
/// white 7 (§2023:9.2.7); ECMA-48 numbers them black, red, green, yellow, blue, magenta, cyan, white. A color outside
/// 0 to 7 is the device's default (SGR 39, 49; row I5 of the design's section 2.14). Without color (row I6) no color is
/// written and the other attributes stay.</para>
/// <para><b>Characters wider or narrower than a cell (section 5.6, row I11).</b> A position of the virtual screen is one
/// character; a device shows a character of East Asian width W or F in two cells and a combining character in none
/// (<see cref="ScreenCellWidth"/>). The writer lays out each run of the screen by itself (<see cref="VirtualScreen.BeginsRun"/>:
/// what one statement put for one field, or one clearing): the run begins at its own column and takes exactly its count of
/// cells. Inside the run a wide character moves what follows it one cell to the right until a space of the run is left out, a
/// combining character moves it one cell to the left until a space is added, and what does not fit at the end of the run is
/// cut. A line that holds such a character is drawn whole when any of it, or where its runs begin, changes.</para>
/// <para><b>Control characters</b> of the data are drawn as spaces: a data item never sends the device a control function.</para>
/// </remarks>
internal sealed class VtWriter
{
    private const string Csi = "\u001B[";
    private static readonly ScreenCell Empty = new(' ', ScreenAttributes.None, -1, -1);

    /// <summary>The ECMA-48 number of each COBOL color.</summary>
    private static ReadOnlySpan<byte> Ecma48Color => [0, 4, 2, 6, 1, 5, 3, 7];

    private readonly TextWriter _output;
    private readonly bool _color;
    private readonly StringBuilder _text = new();

    private TerminalSize _size;
    private ScreenCell[] _shown = [];
    /// <summary>For each position of a line that was laid out by its runs, whether a run begins there.</summary>
    private bool[] _shownBegins = [];
    /// <summary>For each line, whether what the device shows of it holds a character that is not one cell wide.</summary>
    private bool[] _uneven = [];
    private int[] _cellOf = [];
    private Rendition _pen = Plain;
    private bool _cursorShown = true;
    private VirtualScreen? _presented;
    private bool _drawn;

    /// <summary>A writer to <paramref name="output"/>; <paramref name="color"/> false leaves the colors out (row I6).</summary>
    public VtWriter(TextWriter output, bool color)
    {
        _output = output;
        _color = color;
    }

    private readonly record struct Rendition(ScreenAttributes Attributes, int Foreground, int Background);

    /// <summary>The rendition of a device after SGR 0: no attribute, the default colors.</summary>
    private static readonly Rendition Plain = new(ScreenAttributes.None, -1, -1);

    /// <summary>Begin showing screens on a device of <paramref name="size"/>: what the device shows now moves up into its
    /// scrollback (a line feed for every line, wherever the cursor is), and the display is erased.</summary>
    public void Begin(TerminalSize size)
    {
        _text.Clear();
        _text.Append('\n', size.Lines);
        Erase(size);
        Flush();
    }

    /// <summary>Make the device show <paramref name="screen"/>.</summary>
    public void Present(VirtualScreen screen)
    {
        _text.Clear();
        // Another screen's record of changes says nothing about what this device shows.
        bool whole = screen.Size != _size || !ReferenceEquals(screen, _presented) || EveryLineChanged(screen);
        _presented = screen;
        if (whole) Erase(screen.Size);
        else if (screen.ScrolledLines > 0) Scroll(screen.ScrolledLines);
        int columns = _size.Columns;
        ScreenCell[] row = new ScreenCell[columns];
        bool[] begins = new bool[columns];
        for (int line = 1; line <= _size.Lines; line++)
        {
            // Where the runs begin is no part of the screen's record of changes, so a line laid out by its runs is read again.
            if (!whole && !_uneven[line - 1] && !screen.TryGetChanged(line, out _, out _)) continue;
            bool uneven = false;
            for (int c = 0; c < columns; c++)
            {
                ScreenCell cell = Drawable(screen[line, c + 1]);
                row[c] = cell;
                begins[c] = screen.BeginsRun(line, c + 1);
                uneven |= cell.Character >= '\u0300' && (char.IsSurrogate(cell.Character) || ScreenCellWidth.Of((int)cell.Character) != 1);
            }
            Span<ScreenCell> shown = _shown.AsSpan((line - 1) * columns, columns);
            Span<bool> shownBegins = _shownBegins.AsSpan((line - 1) * columns, columns);
            bool byRuns = uneven || _uneven[line - 1];
            if (shown.SequenceEqual(row) && (!byRuns || shownBegins.SequenceEqual(begins))) continue;
            if (byRuns) DrawLine(line, row, begins);
            else DrawChanges(line, row, shown);
            row.CopyTo(shown);
            begins.CopyTo(shownBegins);
            _uneven[line - 1] = uneven;
            _drawn = true;
        }
        // The cursor is hidden while anything is drawn (docs/conformance, D-SCREEN-DISPLAY-CURSOR) and shows only in its own place.
        if (_cursorShown && (_text.Length > 0 || !screen.CursorVisible))
        {
            _text.Insert(0, Csi + "?25l");
            _cursorShown = false;
        }
        MoveTo(screen.CursorLine, CellOf(screen.CursorLine, screen.CursorColumn));
        if (screen.CursorVisible && !_cursorShown)
        {
            _text.Append(Csi).Append("?25h");
            _cursorShown = true;
        }
        Flush();
        screen.MarkPresented();
    }

    /// <summary>Scroll the device up by <paramref name="lines"/>, as the screen scrolled: a line feed for each, with the cursor
    /// in the last line and in the plain rendition, so that a line that comes in is empty in the device's own colors. What the
    /// device showed moves up with it, the top lines into the device's scrollback, and the writer's copy moves the same way.
    /// The screen's changed columns are counted from there (<see cref="VirtualScreen.TryGetChanged"/>).</summary>
    private void Scroll(int lines)
    {
        Select(Plain);
        MoveTo(_size.Lines, 1);
        _text.Append('\n', lines);
        int moved = lines * _size.Columns;
        Array.Copy(_shown, moved, _shown, 0, _shown.Length - moved);
        _shown.AsSpan(_shown.Length - moved).Fill(Empty);
        Array.Copy(_shownBegins, moved, _shownBegins, 0, _shownBegins.Length - moved);
        _shownBegins.AsSpan(_shownBegins.Length - moved).Clear();
        Array.Copy(_uneven, lines, _uneven, 0, _uneven.Length - lines);
        _uneven.AsSpan(_uneven.Length - lines).Clear();
    }

    private static bool EveryLineChanged(VirtualScreen screen)
    {
        for (int line = 1; line <= screen.Size.Lines; line++)
        {
            if (!screen.TryGetChanged(line, out int first, out int last) || first != 1 || last != screen.Size.Columns) return false;
        }
        return true;
    }

    /// <summary>Sound the bell.</summary>
    public void Bell()
    {
        _output.Write('\u0007');
        _output.Flush();
    }

    /// <summary>Stop showing screens: the rendition is reset, the cursor shows, and it stands at the start of the line below
    /// the lowest line that holds anything, so what the process writes next does not cover the screen.</summary>
    public void End()
    {
        _text.Clear();
        _text.Append(Csi).Append("0m").Append(Csi).Append("?25h");
        _pen = Plain;
        _cursorShown = true;
        if (_drawn)
        {
            int lowest = 1;
            for (int i = _shown.Length - 1; i >= 0; i--)
            {
                if (_shown[i] == Empty) continue;
                lowest = i / _size.Columns + 1;
                break;
            }
            MoveTo(lowest, 1);
            _text.Append("\r\n");
        }
        Flush();
    }

    private void Flush()
    {
        _output.Write(_text);
        _output.Flush();
        _text.Clear();
    }

    /// <summary>Erase the display and take <paramref name="size"/>: the device shows nothing, in the default rendition.</summary>
    private void Erase(TerminalSize size)
    {
        _size = size;
        _shown = new ScreenCell[size.Lines * size.Columns];
        _shown.AsSpan().Fill(Empty);
        _shownBegins = new bool[_shown.Length];
        _uneven = new bool[size.Lines];
        _cellOf = new int[size.Columns + 1];
        _pen = Plain;
        _text.Append(Csi).Append("0m").Append(Csi).Append('H').Append(Csi).Append("2J");
    }

    /// <summary>The cell as the device can show it: no bell (a sound, not a rendition), no color without color, a color
    /// outside COBOL's eight as the default, a control character as a space.</summary>
    private ScreenCell Drawable(ScreenCell cell)
    {
        char c = cell.Character;
        if (c < ' ' || (c >= '\u007F' && c <= '\u009F')) c = ' ';
        return new ScreenCell(c, cell.Attributes & ~ScreenAttributes.Bell,
            _color && cell.Foreground is >= 0 and <= 7 ? cell.Foreground : -1,
            _color && cell.Background is >= 0 and <= 7 ? cell.Background : -1);
    }

    private static Rendition RenditionOf(ScreenCell cell) => new(cell.Attributes, cell.Foreground, cell.Background);

    private void MoveTo(int line, int column) =>
        _text.Append(CultureInfo.InvariantCulture, $"{Csi}{line};{column}H");

    private void Select(Rendition rendition)
    {
        if (rendition == _pen) return;
        _pen = rendition;
        _text.Append(Csi).Append('0');
        if ((rendition.Attributes & ScreenAttributes.Highlight) != 0) _text.Append(";1");
        if ((rendition.Attributes & ScreenAttributes.Lowlight) != 0) _text.Append(";2");
        if ((rendition.Attributes & ScreenAttributes.Underline) != 0) _text.Append(";4");
        if ((rendition.Attributes & ScreenAttributes.Blink) != 0) _text.Append(";5");
        if ((rendition.Attributes & ScreenAttributes.ReverseVideo) != 0) _text.Append(";7");
        if (rendition.Foreground >= 0) _text.Append(CultureInfo.InvariantCulture, $";{30 + Ecma48Color[rendition.Foreground]}");
        if (rendition.Background >= 0) _text.Append(CultureInfo.InvariantCulture, $";{40 + Ecma48Color[rendition.Background]}");
        _text.Append('m');
    }

    /// <summary>A line of one-cell characters: each position that differs. The cursor is positioned before the first, and
    /// before a later one unless writing the positions between again is shorter (<see cref="IsShorterWritten"/>).</summary>
    private void DrawChanges(int line, ReadOnlySpan<ScreenCell> row, ReadOnlySpan<ScreenCell> shown)
    {
        int at = -1;   // the position the device's cursor stands at in this line, once the writer has put it there
        for (int c = 0; c < row.Length; c++)
        {
            if (row[c] == shown[c]) continue;
            if (at >= 0 && IsShorterWritten(row, at, c))
            {
                for (; at < c; at++) _text.Append(row[at].Character);
            }
            else MoveTo(line, c + 1);
            Select(RenditionOf(row[c]));
            _text.Append(row[c].Character);
            at = c + 1;
        }
    }

    /// <summary>Whether the positions from <paramref name="from"/> up to <paramref name="to"/>, which the device shows
    /// already, cost fewer characters written again than a cursor position over them does: they are fewer than the shortest
    /// cursor position has characters (six), and they have the rendition that is selected.</summary>
    private bool IsShorterWritten(ReadOnlySpan<ScreenCell> row, int from, int to)
    {
        if (to - from >= 6) return false;
        for (int c = from; c < to; c++)
        {
            if (RenditionOf(row[c]) != _pen) return false;
        }
        return true;
    }

    /// <summary>A whole line: each run, at its own column and in exactly its cells.</summary>
    private void DrawLine(int line, ReadOnlySpan<ScreenCell> row, ReadOnlySpan<bool> begins)
    {
        int first = 0;
        while (first < row.Length)
        {
            int end = RunEnd(row, begins, first);
            MoveTo(line, first + 1);
            Select(RenditionOf(row[first]));
            LayOut(row, first, end, _text, null);
            first = end;
        }
    }

    /// <summary>The position after the run that begins at <paramref name="first"/>: where the next run begins, or where the
    /// rendition changes (what a device draws in one rendition is the most a run can be).</summary>
    private static int RunEnd(ReadOnlySpan<ScreenCell> row, ReadOnlySpan<bool> begins, int first)
    {
        Rendition rendition = RenditionOf(row[first]);
        int end = first + 1;
        while (end < row.Length && !begins[end] && RenditionOf(row[end]) == rendition) end++;
        return end;
    }

    /// <summary>The device column of a position of the screen: the position's own column, unless a character of its run that
    /// is not one cell wide stands before it.</summary>
    private int CellOf(int line, int column)
    {
        if (line < 1 || line > _size.Lines || column < 1 || column > _size.Columns || !_uneven[line - 1]) return column;
        ReadOnlySpan<ScreenCell> row = _shown.AsSpan((line - 1) * _size.Columns, _size.Columns);
        ReadOnlySpan<bool> begins = _shownBegins.AsSpan((line - 1) * _size.Columns, _size.Columns);
        Rendition rendition = RenditionOf(row[column - 1]);
        int first = column - 1;
        while (first > 0 && !begins[first] && RenditionOf(row[first - 1]) == rendition) first--;
        LayOut(row, first, RunEnd(row, begins, first), null, _cellOf);
        return _cellOf[column - 1] + 1;
    }

    /// <summary>Lay out the positions <paramref name="first"/> up to <paramref name="end"/> of a row, one run, in
    /// the cells of the same numbers: the rule of the class remarks. The characters go to <paramref name="text"/>, and the cell
    /// of each position to <paramref name="cellOf"/>, when given.</summary>
    private static void LayOut(ReadOnlySpan<ScreenCell> row, int first, int end, StringBuilder? text, int[]? cellOf)
    {
        int cell = first;
        bool cut = false;   // a character did not fit: nothing after it is drawn
        for (int position = first; position < end; position++)
        {
            char c = row[position].Character;
            if (cellOf is not null) cellOf[position] = Math.Min(cell, end - 1);
            if (cut) continue;
            if (c == ' ')
            {
                if (cell > position) continue;   // a space left out: the wide character before it has its second cell
                for (; cell < position; cell++) text?.Append(' ');   // spaces added: a character before it took no cell
                text?.Append(' ');
                cell++;
                continue;
            }
            int width;
            bool pair = char.IsHighSurrogate(c) && position + 1 < end && char.IsLowSurrogate(row[position + 1].Character);
            if (pair) width = ScreenCellWidth.Of(char.ConvertToUtf32(c, row[position + 1].Character));
            else if (char.IsSurrogate(c)) { c = '\uFFFD'; width = 1; }
            else width = ScreenCellWidth.Of((int)c);

            if (width == 0)
            {
                if (cell > first) text?.Append(c);   // it joins the character before it; with none before it, it is not drawn
                continue;
            }
            if (cell + width > end)
            {
                for (; cell < end; cell++) text?.Append(' ');   // half a wide character does not fit
                cut = true;
                continue;
            }
            text?.Append(c);
            if (pair)
            {
                position++;
                text?.Append(row[position].Character);
                if (cellOf is not null) cellOf[position] = cell;
            }
            cell += width;
        }
        for (; cell < end; cell++) text?.Append(' ');
    }
}
