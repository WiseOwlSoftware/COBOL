// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// A character stream in which each line end is one line feed: a carriage return, a line feed, and a carriage return with its
/// line feed (docs/rearchitecture/DESIGN-screen-facility.md section 5.4, "The key stream"). It never reads a character it does
/// not return: a carriage return is given as a line feed at once, and the line feed that may follow it is dropped by the next
/// read, whoever makes it. So the Enter of an operator who drives the program through a pipe ends the ACCEPT when it is
/// written (§2023:9.2.3, termination "by the operator pressing the enter key"), and a line read from the same reader after
/// the keys of a screen ACCEPT is the next line whole.
/// </summary>
/// <remarks>Only <see cref="Read()"/> and <see cref="Peek"/> are overridden; every other read of <see cref="TextReader"/> is
/// built on them.</remarks>
internal sealed class LineEndReader(TextReader input) : TextReader
{
    /// <summary>The last character read was a carriage return: a line feed that comes next is the rest of its line end.</summary>
    private bool _afterCarriageReturn;

    /// <summary>The process's standard input as such a reader. <see cref="Console.In"/> becomes it, so the keys of a screen
    /// ACCEPT and the lines of a device ACCEPT are read from one stream by one rule.</summary>
    internal static LineEndReader OfStandardInput()
    {
        var reader = new LineEndReader(Console.In);
        Console.SetIn(reader);
        return reader;
    }

    /// <inheritdoc/>
    public override int Read()
    {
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
