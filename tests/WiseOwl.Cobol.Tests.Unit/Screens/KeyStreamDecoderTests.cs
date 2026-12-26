// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Screens;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The key stream of a standard input that is not a terminal (docs/rearchitecture/DESIGN-screen-facility.md section 5.4): which
/// keys a character stream carries. The keys are the implementor's (§2023:9.2.4 the cursor keys, §2023:9.2.2 the function keys;
/// rows I8 and I9 of the design's section 2.14), so each expected key is the design's, and the sequences are the ones xterm and a
/// VT220 send.
/// </summary>
public sealed class KeyStreamDecoderTests
{
    private const string Esc = "\u001B";

    private static List<TerminalKey> Keys(string stream)
    {
        var decoder = new KeyStreamDecoder(new StringReader(stream));
        var keys = new List<TerminalKey>();
        while (decoder.Read() is { } key) keys.Add(key);
        Assert.Null(decoder.Read());   // the end of the input stays the end
        return keys;
    }

    private static TerminalKey Named(TerminalKeyKind kind) => new(kind);

    [Fact]
    public void TypedTextAndALineEnd_AreTheCharactersAndEnter()
    {
        Assert.Equal(
            [TerminalKey.Of('A'), TerminalKey.Of('b'), TerminalKey.Of(' '), TerminalKey.Of('9'), Named(TerminalKeyKind.Enter)],
            Keys("Ab 9\n"));
    }

    [Theory]
    [InlineData("\n")]
    [InlineData("\r\n")]
    [InlineData("\r")]
    public void EachLineEnd_IsOneEnter(string lineEnd)
    {
        Assert.Equal(
            [TerminalKey.Of('A'), Named(TerminalKeyKind.Enter), TerminalKey.Of('B'), Named(TerminalKeyKind.Enter)],
            Keys("A" + lineEnd + "B" + lineEnd));
    }

    [Fact]
    public void TwoLineEnds_AreTwoEnters()
    {
        Assert.Equal([Named(TerminalKeyKind.Enter), Named(TerminalKeyKind.Enter)], Keys("\r\n\r\n"));
        Assert.Equal([Named(TerminalKeyKind.Enter), Named(TerminalKeyKind.Enter)], Keys("\n\n"));
    }

    /// <summary>The decoder never looks ahead of the key it gives (a pipe whose writer has not written the line feed yet): the
    /// line feed that arrives next belongs to the Enter already given.</summary>
    [Fact]
    public void ALineFeedAfterACarriageReturn_BelongsToTheEnterAlreadyGiven()
    {
        var decoder = new KeyStreamDecoder(new NoPeekReader("A\r\nB"));
        Assert.Equal(TerminalKey.Of('A'), decoder.Read());
        Assert.Equal(Named(TerminalKeyKind.Enter), decoder.Read());
        Assert.Equal(TerminalKey.Of('B'), decoder.Read());
        Assert.Null(decoder.Read());
    }

    /// <summary>After the Enter of a screen ACCEPT the reader the decoder reads stands at the next line, whichever line end the
    /// Enter was, so a device ACCEPT reads that line whole.</summary>
    [Theory]
    [InlineData("\n")]
    [InlineData("\r")]
    [InlineData("\r\n")]
    public void AfterEnter_TheReaderStandsAtTheNextLine(string lineEnd)
    {
        var reader = new LineEndReader(new StringReader("AB" + lineEnd + "second line" + lineEnd));
        var decoder = new KeyStreamDecoder(reader);
        Assert.Equal(TerminalKey.Of('A'), decoder.Read());
        Assert.Equal(TerminalKey.Of('B'), decoder.Read());
        Assert.Equal(Named(TerminalKeyKind.Enter), decoder.Read());
        Assert.Equal("second line", reader.ReadLine());
    }

    [Theory]
    [InlineData("\t", TerminalKeyKind.Tab)]
    [InlineData("\b", TerminalKeyKind.Backspace)]
    [InlineData("\u007F", TerminalKeyKind.Backspace)]
    [InlineData("\u001B[A", TerminalKeyKind.Up)]
    [InlineData("\u001B[B", TerminalKeyKind.Down)]
    [InlineData("\u001B[C", TerminalKeyKind.Right)]
    [InlineData("\u001B[D", TerminalKeyKind.Left)]
    [InlineData("\u001BOA", TerminalKeyKind.Up)]
    [InlineData("\u001BOD", TerminalKeyKind.Left)]
    [InlineData("\u001B[H", TerminalKeyKind.Home)]
    [InlineData("\u001B[F", TerminalKeyKind.End)]
    [InlineData("\u001B[1~", TerminalKeyKind.Home)]
    [InlineData("\u001B[4~", TerminalKeyKind.End)]
    [InlineData("\u001B[7~", TerminalKeyKind.Home)]
    [InlineData("\u001B[8~", TerminalKeyKind.End)]
    [InlineData("\u001B[2~", TerminalKeyKind.Insert)]
    [InlineData("\u001B[3~", TerminalKeyKind.Delete)]
    [InlineData("\u001B[5~", TerminalKeyKind.PageUp)]
    [InlineData("\u001B[6~", TerminalKeyKind.PageDown)]
    [InlineData("\u001B[Z", TerminalKeyKind.BackTab)]
    [InlineData("\u0001", TerminalKeyKind.Other)]          // a control character is no graphic character
    [InlineData("\u001B[1;5C", TerminalKeyKind.Other)]     // Control and Right
    [InlineData("\u001B[99~", TerminalKeyKind.Other)]
    [InlineData("\u001B[?1h", TerminalKeyKind.Other)]      // a sequence that is no key
    public void ANamedKey(string stream, TerminalKeyKind kind)
    {
        Assert.Equal([Named(kind)], Keys(stream));
    }

    [Theory]
    [InlineData("\u001BOP", 1)]
    [InlineData("\u001BOQ", 2)]
    [InlineData("\u001BOR", 3)]
    [InlineData("\u001BOS", 4)]
    [InlineData("\u001B[11~", 1)]
    [InlineData("\u001B[12~", 2)]
    [InlineData("\u001B[13~", 3)]
    [InlineData("\u001B[14~", 4)]
    [InlineData("\u001B[15~", 5)]
    [InlineData("\u001B[17~", 6)]
    [InlineData("\u001B[18~", 7)]
    [InlineData("\u001B[19~", 8)]
    [InlineData("\u001B[20~", 9)]
    [InlineData("\u001B[21~", 10)]
    [InlineData("\u001B[23~", 11)]
    [InlineData("\u001B[24~", 12)]
    [InlineData("\u001B[25~", 13)]
    [InlineData("\u001B[26~", 14)]
    [InlineData("\u001B[28~", 15)]
    [InlineData("\u001B[29~", 16)]
    [InlineData("\u001B[31~", 17)]
    [InlineData("\u001B[32~", 18)]
    [InlineData("\u001B[33~", 19)]
    [InlineData("\u001B[34~", 20)]
    [InlineData("\u001B[1;2P", 13)]     // Shift and F1
    [InlineData("\u001B[1;2S", 16)]
    [InlineData("\u001B[15;2~", 17)]    // Shift and F5
    [InlineData("\u001B[20;2~", 21)]
    [InlineData("\u001B[24;2~", 24)]    // Shift and F12
    public void AFunctionKey(string stream, int number)
    {
        Assert.Equal([TerminalKey.Function(number)], Keys(stream));
    }

    [Fact]
    public void AnEscapeThatBeginsNoSequence_IsEscape_AndWhatFollowsStays()
    {
        Assert.Equal([Named(TerminalKeyKind.Escape)], Keys(Esc));
        Assert.Equal([Named(TerminalKeyKind.Escape), TerminalKey.Of('x')], Keys(Esc + "x"));
        Assert.Equal([Named(TerminalKeyKind.Escape), Named(TerminalKeyKind.Enter)], Keys(Esc + "\r\n"));
        Assert.Equal([Named(TerminalKeyKind.Escape), TerminalKey.Function(3)], Keys(Esc + Esc + "OR"));
    }

    /// <summary>A character that a sequence does not use stays in the reader, not in the decoder, so the line that a device ACCEPT
    /// reads next is whole.</summary>
    [Theory]
    [InlineData("", TerminalKeyKind.Escape, "second")]
    [InlineData("[1\u0001", TerminalKeyKind.Other, "\u0001second")]
    [InlineData("O\u0001", TerminalKeyKind.Other, "\u0001second")]
    [InlineData("\r\n", TerminalKeyKind.Escape, "")]
    [InlineData("O\n", TerminalKeyKind.Other, "")]
    public void AfterAKey_TheReaderHoldsEveryCharacterTheKeyDidNotUse(string afterEscape, TerminalKeyKind kind, string line)
    {
        var reader = new LineEndReader(new StringReader(Esc + afterEscape + "second\nthird\n"));
        var decoder = new KeyStreamDecoder(reader);
        Assert.Equal(Named(kind), decoder.Read());
        Assert.Equal(line, reader.ReadLine());
        if (line.Length == 0) Assert.Equal("second", reader.ReadLine());
        Assert.Equal("third", reader.ReadLine());
        Assert.Null(decoder.Read());
    }

    [Fact]
    public void ASequenceTheStreamCutsOff_IsAKeyTheEditorRefuses_AndThenTheEnd()
    {
        Assert.Equal([Named(TerminalKeyKind.Other)], Keys(Esc + "[1"));
        Assert.Equal([Named(TerminalKeyKind.Other)], Keys(Esc + "O"));
    }

    [Fact]
    public void KeysBetweenText_KeepTheirOrder()
    {
        Assert.Equal(
            [TerminalKey.Of('A'), Named(TerminalKeyKind.Tab), TerminalKey.Of('B'), Named(TerminalKeyKind.Left), TerminalKey.Of('C'),
             TerminalKey.Function(3)],
            Keys("A\tB" + Esc + "[DC" + Esc + "OR"));
    }

    /// <summary>A character outside the Basic Multilingual Plane arrives as its two code units (the contract of
    /// <see cref="TerminalKey"/>).</summary>
    [Fact]
    public void ACharacterOfTwoCodeUnits_IsTwoKeys()
    {
        Assert.Equal([TerminalKey.Of('\u4E2D'), TerminalKey.Of('\uD83D'), TerminalKey.Of('\uDE00')], Keys("\u4E2D\uD83D\uDE00"));
    }

    private sealed class NoPeekReader(string text) : TextReader
    {
        private int _at;
        public override int Peek() => throw new InvalidOperationException("the decoder looked ahead");
        public override int Read() => _at < text.Length ? text[_at++] : -1;
    }
}
