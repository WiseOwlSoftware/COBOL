// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>A copy of the screen a terminal was asked to present: its cells and its cursor.</summary>
public sealed class PresentedScreen
{
    private readonly ScreenCell[,] _cells;

    internal PresentedScreen(VirtualScreen screen)
    {
        Size = screen.Size;
        CursorLine = screen.CursorLine;
        CursorColumn = screen.CursorColumn;
        CursorVisible = screen.CursorVisible;
        _cells = new ScreenCell[Size.Lines, Size.Columns];
        for (int line = 1; line <= Size.Lines; line++)
            for (int column = 1; column <= Size.Columns; column++)
                _cells[line - 1, column - 1] = screen[line, column];
    }

    /// <summary>The size.</summary>
    public TerminalSize Size { get; }

    /// <summary>The cursor's line.</summary>
    public int CursorLine { get; }

    /// <summary>The cursor's column.</summary>
    public int CursorColumn { get; }

    /// <summary>Whether the cursor shows.</summary>
    public bool CursorVisible { get; }

    /// <summary>The cell at a line and column, both from 1.</summary>
    public ScreenCell this[int line, int column] => _cells[line - 1, column - 1];

    /// <summary>The characters of <paramref name="length"/> positions from a line and column.</summary>
    public string Text(int line, int column, int length) =>
        string.Create(length, (this, line, column), static (span, at) =>
        {
            for (int i = 0; i < span.Length; i++) span[i] = at.Item1[at.line, at.column + i].Character;
        });

    /// <summary>The characters of a line, without the spaces at its end.</summary>
    public string Line(int line) => Text(line, 1, Size.Columns).TrimEnd(' ');
}

/// <summary>
/// The terminal of a test (docs/rearchitecture/DESIGN-screen-facility.md section 6.1): a size, a list of keys, and a copy of every
/// screen it was asked to present. A test of the engine passes it to the run unit (<c>RunUnit.Terminal</c>), and so does a test
/// that runs a compiled program in its own process.
/// </summary>
public sealed class ScriptedTerminal : ITerminal
{
    private readonly Queue<TerminalKey> _keys;

    /// <summary>A terminal of a size whose operator presses the keys of <paramref name="keys"/> (<see cref="Keys"/>) and then
    /// nothing more: the input ends.</summary>
    public ScriptedTerminal(int lines = 24, int columns = 80, string keys = "", bool hasKeyboard = true)
    {
        Size = new TerminalSize(lines, columns);
        HasKeyboard = hasKeyboard;
        _keys = new Queue<TerminalKey>(Keys(keys));
    }

    /// <inheritdoc/>
    public TerminalSize Size { get; set; }

    /// <inheritdoc/>
    public bool HasKeyboard { get; }

    /// <summary>Every presented screen, in order.</summary>
    public List<PresentedScreen> Presented { get; } = [];

    /// <summary>The last presented screen.</summary>
    public PresentedScreen Last => Presented[^1];

    /// <summary>How many times the bell sounded.</summary>
    public int Bells { get; private set; }

    /// <summary>The terminal is in screen mode.</summary>
    public bool InScreenMode { get; private set; }

    /// <summary>How many times screen mode was entered.</summary>
    public int Entered { get; private set; }

    /// <summary>How many times screen mode was left.</summary>
    public int Left { get; private set; }

    // The screen of the session: the one EnterScreenMode was given.
    private VirtualScreen? _screen;

    /// <summary>The keys not yet read.</summary>
    public int KeysLeft => _keys.Count;

    /// <summary>More keys for the operator to press.</summary>
    public void Type(string keys)
    {
        foreach (TerminalKey key in Keys(keys)) _keys.Enqueue(key);
    }

    /// <summary>Enter screen mode. The runtime enters once for a session (docs/rearchitecture/DESIGN-screen-facility.md section
    /// 4.2): a second call without a leaving between them fails the test.</summary>
    public void EnterScreenMode(VirtualScreen screen)
    {
        if (InScreenMode) throw new InvalidOperationException("EnterScreenMode was called on a terminal that is in screen mode");
        InScreenMode = true;
        Entered++;
        _screen = screen;
    }

    /// <summary>Copy the screen. The runtime presents only in screen mode and always the session's screen: anything else fails
    /// the test.</summary>
    public void Present(VirtualScreen screen)
    {
        if (!InScreenMode) throw new InvalidOperationException("Present was called on a terminal that is not in screen mode");
        if (!ReferenceEquals(screen, _screen)) throw new InvalidOperationException("Present was given another screen than EnterScreenMode");
        Presented.Add(new PresentedScreen(screen));
    }

    /// <inheritdoc/>
    public TerminalKey? ReadKey() => _keys.TryDequeue(out TerminalKey key) ? key : null;

    /// <inheritdoc/>
    public void Bell() => Bells++;

    /// <inheritdoc/>
    public void LeaveScreenMode()
    {
        if (InScreenMode) Left++;
        InScreenMode = false;
        _screen = null;
    }

    /// <summary>The keys a script names: <c>{Enter}</c>, <c>{Tab}</c>, <c>{F3}</c> and the other members of
    /// <see cref="TerminalKeyKind"/> in braces are named keys, and every other character is itself.</summary>
    public static IEnumerable<TerminalKey> Keys(string script)
    {
        for (int i = 0; i < script.Length; i++)
        {
            int close = script[i] == '{' ? script.IndexOf('}', i) : -1;
            if (close < 0)
            {
                yield return TerminalKey.Of(script[i]);
                continue;
            }
            string name = script[(i + 1)..close];
            i = close;
            if (name.Length > 1 && name[0] == 'F' && int.TryParse(name.AsSpan(1), out int number))
                yield return TerminalKey.Function(number);
            else
                yield return new TerminalKey(Enum.Parse<TerminalKeyKind>(name));
        }
    }
}
