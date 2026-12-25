// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>The lines and columns of a terminal.</summary>
public readonly record struct TerminalSize(int Lines, int Columns);

/// <summary>A key the field editor knows (docs/rearchitecture/DESIGN-screen-facility.md section 4.4, rows I8 and I9).</summary>
public enum TerminalKeyKind
{
    /// <summary>A graphic character: <see cref="TerminalKey.Character"/>.</summary>
    Character,
    /// <summary>The terminator.</summary>
    Enter,
    /// <summary>Tab.</summary>
    Tab,
    /// <summary>Shift and Tab.</summary>
    BackTab,
    /// <summary>Cursor up.</summary>
    Up,
    /// <summary>Cursor down.</summary>
    Down,
    /// <summary>Cursor left.</summary>
    Left,
    /// <summary>Cursor right.</summary>
    Right,
    /// <summary>Home.</summary>
    Home,
    /// <summary>End.</summary>
    End,
    /// <summary>Backspace.</summary>
    Backspace,
    /// <summary>Delete.</summary>
    Delete,
    /// <summary>Insert.</summary>
    Insert,
    /// <summary>F1 to F24: <see cref="TerminalKey.Number"/>.</summary>
    Function,
    /// <summary>Page Up.</summary>
    PageUp,
    /// <summary>Page Down.</summary>
    PageDown,
    /// <summary>Escape.</summary>
    Escape,
    /// <summary>Any other key: the editor refuses it.</summary>
    Other,
}

/// <summary>One key: a character (one UTF-16 code unit) or a named key.</summary>
public readonly record struct TerminalKey(TerminalKeyKind Kind, char Character = '\0', int Number = 0)
{
    /// <summary>A character key.</summary>
    public static TerminalKey Of(char character) => new(TerminalKeyKind.Character, character);

    /// <summary>A function key.</summary>
    public static TerminalKey Function(int number) => new(TerminalKeyKind.Function, '\0', number);
}

/// <summary>The device of a run unit's screens (docs/rearchitecture/DESIGN-screen-facility.md section 4.2). The run unit owns it, as
/// it owns its clock; a host or a test supplies another.</summary>
public interface ITerminal
{
    /// <summary>The size now.</summary>
    TerminalSize Size { get; }

    /// <summary>False: ACCEPT of a screen completes with CRT status 9001.</summary>
    bool HasKeyboard { get; }

    /// <summary>The run unit's first screen statement. Idempotent.</summary>
    void EnterScreenMode(VirtualScreen screen);

    /// <summary>Make the device show the screen.</summary>
    void Present(VirtualScreen screen);

    /// <summary>The next key; null when the input has ended. Blocks.</summary>
    TerminalKey? ReadKey();

    /// <summary>Sound the bell.</summary>
    void Bell();

    /// <summary>The run unit ends, normally or abnormally. Idempotent.</summary>
    void LeaveScreenMode();
}
