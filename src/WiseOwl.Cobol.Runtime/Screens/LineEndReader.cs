// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// A character stream in which each line end is one line feed: a carriage return, a line feed, and a carriage return with its
/// line feed (docs/rearchitecture/DESIGN-screen-facility.md section 5.4, "The key stream"). It never reads a character it does
/// not return: a carriage return is given as a line feed at once, and the line feed that may follow it is dropped by the next
/// read, whoever makes it. So the Enter of an operator who drives the program through a pipe ends the ACCEPT when it is
/// written (§2023:9.2.3, termination "by the operator pressing the enter key"), and a line read from the same reader after
/// the keys of a screen ACCEPT is the next line whole. A reader of the stream that read a character it does not use gives it back
/// (<see cref="GiveBack"/>), and the next read returns it, whoever makes it.
/// </summary>
/// <remarks>Only <see cref="Read()"/> and <see cref="Peek"/> are overridden; every other read of <see cref="TextReader"/> is
/// built on them.</remarks>
internal sealed class LineEndReader(TextReader input) : TextReader
{
    private const int Nothing = -2;

    private static readonly Lock StandardInputGate = new();

    /// <summary>The reader of the process's standard input, and what <see cref="Console.In"/> is while it is that reader.</summary>
    private static (LineEndReader Reader, TextReader In)? _standardInput;

    /// <summary>The last character read was a carriage return: a line feed that comes next is the rest of its line end.</summary>
    private bool _afterCarriageReturn;

    /// <summary>The character given back, or <see cref="Nothing"/>.</summary>
    private int _givenBack = Nothing;

    /// <summary>The reader of <paramref name="input"/> by this rule. The process's standard input has one position: when
    /// <paramref name="input"/> is <see cref="Console.In"/>, that becomes the reader, and every terminal that reads standard input
    /// has the same one, so the keys of a screen ACCEPT and the lines of a device ACCEPT are read from one stream, whichever run
    /// unit executes them.</summary>
    internal static LineEndReader Of(TextReader input)
    {
        if (input is LineEndReader reader) return reader;
        lock (StandardInputGate)
        {
            if (_standardInput is { } shared && ReferenceEquals(input, shared.In)) return shared.Reader;
            reader = new LineEndReader(input);
            if (ReferenceEquals(input, Console.In))
            {
                Console.SetIn(reader);
                _standardInput = (reader, Console.In);
            }
            return reader;
        }
    }

    /// <summary>Give back the character that was read last: the next read returns it. One character at a time.</summary>
    internal void GiveBack(int character)
    {
        if (_givenBack != Nothing) throw new InvalidOperationException("a character is given back already");
        _givenBack = character;
    }

    /// <inheritdoc/>
    public override int Read()
    {
        if (_givenBack != Nothing)
        {
            int again = _givenBack;
            _givenBack = Nothing;
            return again;
        }
        int c = input.Read();
        if (_afterCarriageReturn)
        {
            _afterCarriageReturn = false;
            if (c == '\n') c = input.Read();
        }
        if (c != '\r') return c;
        _afterCarriageReturn = true;
        return '\n';
    }

    /// <inheritdoc/>
    public override int Peek()
    {
        if (_givenBack != Nothing) return _givenBack;
        int c = input.Peek();
        if (_afterCarriageReturn && c == '\n')
        {
            input.Read();
            _afterCarriageReturn = false;
            c = input.Peek();
        }
        return c == '\r' ? '\n' : c;
    }

    /// <inheritdoc/>
    protected override void Dispose(bool disposing)
    {
        if (disposing) input.Dispose();
        base.Dispose(disposing);
    }
}
