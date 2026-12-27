// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>The lines and columns of a terminal.</summary>
/// <param name="Lines">The number of lines.</param>
/// <param name="Columns">The number of columns.</param>
public readonly record struct TerminalSize(int Lines, int Columns);

/// <summary>A key the field editor knows.</summary>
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
/// <param name="Kind">What key it is.</param>
/// <param name="Character">The character of a character key, else NUL.</param>
/// <param name="Number">The number of a function key, from 1, else 0.</param>
public readonly record struct TerminalKey(TerminalKeyKind Kind, char Character = '\0', int Number = 0)
{
    /// <summary>A character key.</summary>
    /// <param name="character">The character, one UTF-16 code unit.</param>
    public static TerminalKey Of(char character) => new(TerminalKeyKind.Character, character);

    /// <summary>A function key.</summary>
    /// <param name="number">The number of the key, from 1.</param>
    public static TerminalKey Function(int number) => new(TerminalKeyKind.Function, '\0', number);
}

/// <summary>The device of a run unit's screens. A run unit is given
/// one, as it is given its clock; a host or a test supplies another. The terminal owns its screen and its screen mode, and the run
/// units that have it use them: the runtime calls <see cref="EnterScreenMode"/> when the first of them shows a screen,
/// <see cref="LeaveScreenMode"/> when the last of them ends, and gives every <see cref="Present"/> between the two the screen it
/// gave <see cref="EnterScreenMode"/>. An <see cref="IOException"/> of <see cref="EnterScreenMode"/>, <see cref="Present"/> or
/// <see cref="Bell"/> says that the device does not show the screen.</summary>
public interface ITerminal
{
    /// <summary>The size now.</summary>
    TerminalSize Size { get; }

    /// <summary>False: ACCEPT of a screen completes with CRT status 9001.</summary>
    bool HasKeyboard { get; }

    /// <summary>The first screen statement on the terminal since it last left screen mode. <paramref name="screen"/> is the
    /// terminal's screen until <see cref="LeaveScreenMode"/>.</summary>
    /// <param name="screen">The screen the terminal shows from now on.</param>
    void EnterScreenMode(VirtualScreen screen);

    /// <summary>Make the device show the screen.</summary>
    /// <param name="screen">The screen to show.</param>
    void Present(VirtualScreen screen);

    /// <summary>The next key; null when the input has ended. Blocks.</summary>
    TerminalKey? ReadKey();

    /// <summary>Sound the bell.</summary>
    void Bell();

    /// <summary>The last run unit that uses the screen ends, normally or abnormally, or the device failed. Idempotent, and it
    /// does not throw for a device that is gone.</summary>
    void LeaveScreenMode();
}
