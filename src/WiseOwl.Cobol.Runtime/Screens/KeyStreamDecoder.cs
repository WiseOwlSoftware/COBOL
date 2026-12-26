// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// The keys a character stream carries, for a standard input that is not a terminal
/// (docs/rearchitecture/DESIGN-screen-facility.md section 5.4, "The key stream"). A line feed, a carriage return, and a carriage
/// return with its line feed are each one Enter; a horizontal tab is Tab; backspace and delete (U+007F) are Backspace; the xterm
/// and VT220 sequences are the named keys; an escape that begins no such sequence is Escape, and the character after it stays in
/// the stream; any other control character is a key the editor refuses; any other character is itself; the end of the stream is
/// the end of the input.
/// </summary>
/// <remarks>
/// The decoder reads the stream through a <see cref="LineEndReader"/>: a carriage return is Enter when it arrives, and its line
/// feed is dropped by the next read of that reader. A character it read to decide a sequence and does not use goes back to that
/// reader. So the reader stands after the last key's own characters, and a device ACCEPT after a screen ACCEPT, which reads the same
/// reader when the keys are those of <see cref="Console.In"/> (<see cref="LineEndReader.Of"/>), gets every character that follows.
/// </remarks>
internal sealed class KeyStreamDecoder
{
    private const int EndOfStream = -1;
    private const char Esc = '\u001B';

    private readonly LineEndReader _input;

    /// <summary>The decoder of <paramref name="input"/>.</summary>
    public KeyStreamDecoder(TextReader input) => _input = LineEndReader.Of(input);

    /// <summary>The next key; null at the end of the stream.</summary>
    public TerminalKey? Read()
    {
        int c = _input.Read();
        switch (c)
        {
            case EndOfStream: return null;
            case '\n': return new TerminalKey(TerminalKeyKind.Enter);
            case '\t': return new TerminalKey(TerminalKeyKind.Tab);
            case '\b' or '\u007F': return new TerminalKey(TerminalKeyKind.Backspace);
            case Esc: return AfterEscape();
            default:
                return char.IsControl((char)c) ? new TerminalKey(TerminalKeyKind.Other) : TerminalKey.Of((char)c);
        }
    }

    /// <summary>A character read to decide a sequence that does not use it stays in the stream.</summary>
    private void GiveBack(int c)
    {
        if (c != EndOfStream) _input.GiveBack(c);
    }

    private TerminalKey AfterEscape()
    {
        int c = _input.Read();
        switch (c)
        {
            case '[': return ControlSequence();
            case 'O': return SingleShiftThree();
            default:
                GiveBack(c);
                return new TerminalKey(TerminalKeyKind.Escape);
        }
    }

    /// <summary>The keys of <c>ESC O</c> and a graphic character: the application-mode cursor keys and F1 to F4 of a VT220. Another
    /// character is no part of the sequence.</summary>
    private TerminalKey SingleShiftThree()
    {
        int c = _input.Read();
        switch (c)
        {
            case >= 'P' and <= 'S': return TerminalKey.Function(c - 'P' + 1);
            case >= ' ' and <= '~': return Cursor(c);
            default:
                GiveBack(c);
                return new TerminalKey(TerminalKeyKind.Other);
        }
    }

    private static TerminalKey Cursor(int final) => new(final switch
    {
        'A' => TerminalKeyKind.Up,
        'B' => TerminalKeyKind.Down,
        'C' => TerminalKeyKind.Right,
        'D' => TerminalKeyKind.Left,
        'H' => TerminalKeyKind.Home,
        'F' => TerminalKeyKind.End,
        'Z' => TerminalKeyKind.BackTab,
        _ => TerminalKeyKind.Other,
    });

    /// <summary>The key of <c>ESC [</c>, parameters and a final character (ECMA-48 5.4: parameter bytes 3/0 to 3/15, intermediate
    /// bytes 2/0 to 2/15, a final byte 4/0 to 7/14). The first parameter of a <c>~</c> sequence numbers the key; a second
    /// parameter of 2 says Shift, and xterm's F13 to F24 are Shift with F1 to F12.</summary>
    private TerminalKey ControlSequence()
    {
        int first = 0, second = 0, parameter = 0;
        while (true)
        {
            int c = _input.Read();
            if (c is >= '0' and <= '9')
            {
                if (parameter == 0) first = Math.Min(first * 10 + (c - '0'), 999);
                else if (parameter == 1) second = Math.Min(second * 10 + (c - '0'), 999);
            }
            else if (c == ';') parameter++;
            else if (c is (>= ' ' and <= '/') or (>= ':' and <= '?')) { /* a parameter or intermediate byte no key of ours has */ }
            else if (c is >= '@' and <= '~') return Key(c, first, second);
            else
            {
                GiveBack(c);
                return new TerminalKey(TerminalKeyKind.Other);
            }
        }
    }

    private static TerminalKey Key(int final, int first, int modifier)
    {
        bool shift = modifier == 2;
        bool plain = modifier is 0 or 1;
        if (final == '~')
        {
            int function = first switch
            {
                >= 11 and <= 15 => first - 10,
                >= 17 and <= 21 => first - 11,
                >= 23 and <= 26 => first - 12,
                28 or 29 => first - 13,
                >= 31 and <= 34 => first - 14,
                _ => 0,
            };
            if (function != 0)
            {
                if (plain) return TerminalKey.Function(function);
                return shift && function <= 12 ? TerminalKey.Function(function + 12) : new TerminalKey(TerminalKeyKind.Other);
            }
            return new TerminalKey(!plain ? TerminalKeyKind.Other : first switch
            {
                1 or 7 => TerminalKeyKind.Home,
                2 => TerminalKeyKind.Insert,
                3 => TerminalKeyKind.Delete,
                4 or 8 => TerminalKeyKind.End,
                5 => TerminalKeyKind.PageUp,
                6 => TerminalKeyKind.PageDown,
                _ => TerminalKeyKind.Other,
            });
        }
        if (final is >= 'P' and <= 'S')
        {
            int function = final - 'P' + 1;
            return plain ? TerminalKey.Function(function)
                : shift ? TerminalKey.Function(function + 12) : new TerminalKey(TerminalKeyKind.Other);
        }
        return plain ? Cursor(final) : new TerminalKey(TerminalKeyKind.Other);
    }
}
