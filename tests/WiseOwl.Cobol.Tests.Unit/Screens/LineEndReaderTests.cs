// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.IO.Pipes;
using System.Text;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The line ends of a key stream (docs/rearchitecture/DESIGN-screen-facility.md section 5.4): a carriage return, a line feed, and
/// a carriage return with its line feed are each one line end, and the reader never waits for a character it does not return, so
/// an operator's Enter ends the ACCEPT when it is written (§2023:9.2.3, CRT status 0000: "Termination was achieved by the operator
/// pressing the enter key").
/// </summary>
public sealed class LineEndReaderTests
{
    private static readonly TimeSpan Limit = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);

    [Theory]
    [InlineData("A\nB\n")]
    [InlineData("A\rB\r")]
    [InlineData("A\r\nB\r\n")]
    public void EachLineEnd_IsReadAsOneLineFeed(string text)
    {
        var reader = new LineEndReader(new StringReader(text));
        Assert.Equal("A\nB\n", reader.ReadToEnd());
    }

    [Fact]
    public void TwoLineEnds_AreTwoLineFeeds_HoweverTheyAreWritten()
    {
        Assert.Equal("\n\n", new LineEndReader(new StringReader("\r\n\r\n")).ReadToEnd());
        Assert.Equal("\n\n", new LineEndReader(new StringReader("\r\r")).ReadToEnd());
        Assert.Equal("\n\n", new LineEndReader(new StringReader("\n\r")).ReadToEnd());
        Assert.Equal("\n\n", new LineEndReader(new StringReader("\r\n\n")).ReadToEnd());
    }

    [Fact]
    public void ALine_IsTheSameLine_ForEveryLineEnd()
    {
        var reader = new LineEndReader(new StringReader("first\r\nsecond\rthird\n\r\nlast"));
        Assert.Equal("first", reader.ReadLine());
        Assert.Equal("second", reader.ReadLine());
        Assert.Equal("third", reader.ReadLine());
        Assert.Equal("", reader.ReadLine());
        Assert.Equal("last", reader.ReadLine());
        Assert.Null(reader.ReadLine());
    }

    /// <summary>The line feed of a carriage return that one reader of the stream consumed is dropped for the next one: the keys
    /// of a screen ACCEPT end at the carriage return, and the line a device ACCEPT reads next is the next line whole.</summary>
    [Fact]
    public void AfterACarriageReturnReadAsACharacter_TheNextLineIsWhole()
    {
        var reader = new LineEndReader(new StringReader("AB\r\nsecond line\r\n"));
        Assert.Equal('A', reader.Read());
        Assert.Equal('B', reader.Read());
        Assert.Equal('\n', reader.Read());
        Assert.Equal("second line", reader.ReadLine());
        Assert.Null(reader.ReadLine());
    }

    [Fact]
    public void Peek_ShowsWhatReadGivesNext()
    {
        var reader = new LineEndReader(new StringReader("A\r\nB\rC"));
        Assert.Equal('A', reader.Peek());
        Assert.Equal('A', reader.Read());
        Assert.Equal('\n', reader.Peek());
        Assert.Equal('\n', reader.Read());
        Assert.Equal('B', reader.Peek());     // the line feed of the pair is gone
        Assert.Equal('B', reader.Read());
        Assert.Equal('\n', reader.Read());
        Assert.Equal('C', reader.Peek());
        Assert.Equal('C', reader.Read());
        Assert.Equal(-1, reader.Peek());
        Assert.Equal(-1, reader.Read());
    }

    /// <summary>A reader that fails when it is asked for a character after the ones it has: the stream of a pipe whose writer
    /// has written a carriage return and waits for the program's answer.</summary>
    [Fact]
    public void ACarriageReturn_IsGivenWithoutAskingTheStreamForWhatFollows()
    {
        var reader = new LineEndReader(new NothingMoreReader("A\r"));
        Assert.Equal('A', reader.Read());
        Assert.Equal('\n', reader.Read());
    }

    /// <summary>The same on a real pipe that stays open: the key stream decoder gives Enter for a carriage return while the
    /// writer of the pipe has written nothing after it. The limit only ends a run in which the read waits.</summary>
    [Fact]
    public void OnAnOpenPipe_ACarriageReturnIsEnterAtOnce()
    {
        using var server = new AnonymousPipeServerStream(PipeDirection.Out);
        using var client = new AnonymousPipeClientStream(PipeDirection.In, server.ClientSafePipeHandle);
        using var input = new StreamReader(client, new UTF8Encoding(false), detectEncodingFromByteOrderMarks: false);
        var decoder = new KeyStreamDecoder(input);
        server.Write("A\r"u8);
        server.Flush();

        (TerminalKey?, TerminalKey?) keys = default;
        var reading = new Thread(() => keys = (decoder.Read(), decoder.Read())) { IsBackground = true };
        reading.Start();
        bool answered = reading.Join(Limit);
        if (!answered) server.Dispose();   // the end of the pipe lets the waiting read return

        Assert.True(answered, "the decoder waited for a character after the carriage return");
        Assert.Equal((TerminalKey.Of('A'), new TerminalKey(TerminalKeyKind.Enter)), keys);

        server.Write("\nB"u8);
        server.Flush();
        Assert.Equal(TerminalKey.Of('B'), decoder.Read());   // the line feed belonged to the Enter already given
    }

    private sealed class NothingMoreReader(string text) : TextReader
    {
        private int _at;

        public override int Peek() => throw new InvalidOperationException("the reader was asked to look ahead");

        public override int Read() =>
            _at < text.Length ? text[_at++] : throw new InvalidOperationException("the reader was asked for a character it does not have");
    }
}
