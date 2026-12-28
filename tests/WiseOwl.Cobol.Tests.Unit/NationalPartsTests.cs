// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Tables;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Runtime.Verbs;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A PART OF A NATIONAL VIEW IS READ, STORED, STRUNG INTO AND UNSTRUNG WHERE IT STANDS, AND COSTS THE PART (ISO §2023:8.4.3.3.4 GR5, §2023:14.9.43.4 GR7,
/// §2023:14.9.48.4 GR11). Each operation on an area is held to what the string kernels answer of the view's characters, from every byte an item can start at, over the characters
/// whose bytes are not their own codes; the codec that takes eight positions at a time is held to the one-position rule of D-N1 (two bytes, the high-order one first); and the
/// cost is counted in bytes allocated, never timed.
/// </summary>
public sealed class NationalPartsTests
{
    /// <summary>Characters with a byte 0xFF in either half, NUL, the space, Latin-1 and beyond.</summary>
    private static readonly char[] s_characters = ['a', ' ', '\0', '\u00FF', '\uFF00', '\uFFFF', '\u20AC', '\uFFFE', 'Z', '\u0100', '\uD83D', ';'];

    private static string Text(int length, int seed)
    {
        var characters = new char[length];
        for (int i = 0; i < length; i++) characters[i] = (i / 11 + seed) % 3 == 0 ? (char)('a' + (i + seed) % 26) : s_characters[(i * 7 + seed * 5 + i / 5) % s_characters.Length];
        return new string(characters);
    }

    private static Occurrence Position(long value) => (Occurrence)value;

    [Fact]
    public void TheCodec_IsItsOnePositionRule_AtEveryLengthAndAlignment()
    {
        for (int length = 0; length <= 40; length++)
            for (int seed = 0; seed < 12; seed++)
            {
                string text = Text(length, seed);
                string image = string.Concat(text.Select(static c => $"{StorageByte.ToChar((byte)(c >> 8))}{StorageByte.ToChar((byte)c)}"));
                Assert.Equal(image, NationalImage.Bytes(text));
                for (int at = 0; at <= 3; at++)
                {
                    string area = new string('#', at) + image + "#";
                    Assert.Equal(text + "  ", NationalImage.ReadWindow(area, at, length + 2));   // a pair the area does not hold in full is a space
                    char[] stored = new string('#', area.Length).ToCharArray();
                    NationalImage.StoreWindow(stored, at, length, text);
                    Assert.Equal(area, new string(stored));
                }
            }
    }

    /// <summary>A character with no byte image, which an alphanumeric view of the area may have stored, reads as <c>?</c> wherever it stands among the eight positions.</summary>
    [Fact]
    public void ACharacterWithNoByteImage_ReadsAsTheSubstitute_AtEveryPosition()
    {
        for (int at = 0; at < 40; at++)
        {
            string image = NationalImage.Bytes(new string('k', 20));
            image = image[..at] + "\u20AC" + image[(at + 1)..];
            char expected = at % 2 == 0 ? (char)('?' << 8 | 'k') : '?';
            string text = new string('k', at / 2) + expected + new string('k', 19 - at / 2);
            Assert.Equal(text, NationalImage.ReadWindow(image, 0, 20));
            var sought = new char[20];
            NationalImage.Take(image, sought, referenced: false);
            Assert.Equal(text, new string(sought));
        }
    }

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(3)]
    public void AViewsParts_FollowTheRulesOfTheStringKernels(int startByte)
    {
        const int positions = 21;
        string item = Text(positions, startByte);
        string before = new string('<', startByte), image = before + NationalImage.Bytes(item) + ">";
        int raised = 0, answered = 0;
        string Whole(string characters) => before + NationalImage.Bytes(characters) + ">";
        foreach (bool zero in new[] { false, true })
            for (long leftmost = -1; leftmost <= positions + 2; leftmost++)
                foreach (long length in (long[])[-1, 0, 1, 2, 7, 8, 9, 17, positions, positions + 1, CobolString.OmittedRefModLength])
                {
                    Same(() => CobolString.RefMod(item, Position(leftmost), Position(length), zero),
                        () => new CharacterArea(image).NationalSlice(startByte, positions, Position(leftmost), Position(length), zero));
                    foreach (string? slice in new[] { null, "", "\u20AC", Text(9, 4), Text(30, 5) })
                        foreach (bool repeat in new[] { false, true })
                            Same(() => Whole(CobolString.SpliceInto(item, Position(leftmost), Position(length), slice, ' ', zero, repeat)),
                                () =>
                                {
                                    var area = new CharacterArea(image);
                                    area.StoreNationalSlice(startByte, positions, Position(leftmost), Position(length), slice, ' ', zero, repeat);
                                    return area.Image;
                                });
                }
        Assert.True(raised > 0 && answered > 0, $"{raised} raised, {answered} answered");

        foreach (string source in new[] { "", "\u20AC", "ab;cd", Text(12, 7), Text(25, 8) })
            foreach (string? delimiter in new[] { null, "", ";", "zz" })
                for (long pointer = -1; pointer <= positions + 2; pointer++)
                {
                    var (kernel, area) = (item.ToCharArray(), new CharacterArea(image));
                    var (p1, p2, o1, o2) = (pointer, pointer, false, false);
                    CobolStringOps.StringTransfer(kernel, source, delimiter, ref p1, ref o1);
                    area.NationalStringTransfer(startByte, positions, source, delimiter, ref p2, ref o2);
                    Assert.Equal((Whole(new string(kernel)), p1, o1), (area.Image, p2, o2));
                }

        void Same(Func<string> kernel, Func<string> area) => Assert.Equal(Outcome(kernel), Outcome(area));

        string Outcome(Func<string> of)
        {
            try
            {
                string value = of();
                answered++;
                return "= " + value;
            }
            catch (Exception e)
            {
                raised++;
                return e.GetType().Name;
            }
        }
    }

    /// <summary>The first delimiter from each position of a sender longer than the first window of the search, as a scan of one position after another finds it (§2023:14.9.48.4 GR10:
    /// the earliest, and at one position the first listed), whatever holds the sender.</summary>
    [Fact]
    public void AnUnstringSender_IsExaminedAsOnePositionAfterAnother()
    {
        var characters = new string('.', 300).ToCharArray();
        foreach (int at in new[] { 5, 63, 64, 65, 127, 128, 200, 299 }) characters[at] = ';';
        foreach (int at in new[] { 61, 125, 190, 250 }) "<>".CopyTo(characters.AsSpan(at));
        "\u20AC\u20AC".CopyTo(characters.AsSpan(260));
        string text = new(characters), national = "#" + NationalImage.Bytes(text), alphanumeric = "#" + text + "#";
        foreach (string[] delimiters in new string[][] { [";"], ["<>"], ["<>", ";"], [";", "", "<>", "<"], ["<", "<>"], ["absent"], ["absent", "\u20AC"], ["\u20AC\u20AC", "\u20AC"], ["", ""], [] })
            for (int from = 1; from <= text.Length + 1; from++)
            {
                Examined(new CharacterArea(national).NationalWindowText(1, text.Length));
                Examined(new CharacterArea(alphanumeric).WindowText(2, text.Length));
                Examined(text);

                void Examined(ExaminedText sender)
                {
                    long pointer = from;
                    int count = UnstringExamination.Extract(sender, delimiters, 4, ref pointer, out string field, out string delimiter, out int matched, initiating: false);
                    int at = from - 1, index = -1;
                    if (at == text.Length) { Assert.Equal((-1, (long)from, -1), (count, pointer, matched)); return; }
                    if (delimiters.All(static d => d.Length == 0)) at = Math.Min(text.Length, at + 4);
                    else for (; at < text.Length; at++)
                        if ((index = Array.FindIndex(delimiters, d => d.Length > 0 && string.CompareOrdinal(text, at, d, 0, d.Length) == 0)) >= 0) break;
                    string found = index < 0 ? "" : delimiters[index];
                    Assert.Equal((text[(from - 1)..at], found, index, (long)at + found.Length + 1, at - from + 1), (field, delimiter, matched, pointer, count));
                }
            }
    }

    [Fact]
    public void AnAllDelimitersRun_IsConsumedInANationalSender()
    {
        var sender = new CharacterArea("#" + NationalImage.Bytes("a\u20AC;\u20AC;\u20AC;b\u20AC")).NationalWindowText(1, 9);
        long pointer = 4;
        UnstringExamination.SkipRun(sender, ["x", "\u20AC;"], [true, true], 1, ref pointer);
        Assert.Equal(8, pointer);
        pointer = 9;
        UnstringExamination.SkipRun(sender, ["\u20AC"], [true], 0, ref pointer);
        Assert.Equal(10, pointer);   // the run ends with the sender
    }

    /// <summary>A view its area does not hold in full is its window, padded with spaces, and one of no storage is empty.</summary>
    [Fact]
    public void AnUnstringSender_PastItsArea_IsItsWindow()
    {
        Assert.Equal((5, 3), (new CharacterArea("abc").WindowText(2, 5).Length, new CharacterArea("\0a\0").NationalWindowText(0, 3).Length));
        Assert.Equal((0, 0, 0), (default(CharacterArea).WindowText(1, 5).Length, default(CharacterArea).NationalWindowText(0, 5).Length, new CharacterArea("abc").WindowText(-1, 2).Length));
        long pointer = 1;
        UnstringExamination.Extract(new CharacterArea("abc").WindowText(2, 5), [";"], 0, ref pointer, out string field, out _, out _, initiating: true);
        Assert.Equal("bc   ", field);
    }

    /// <summary>⛔ The bytes a fixed number of statements allocate do not depend on how long the item is: a slice stored and read, a transfer of a STRING and an examination of an
    /// UNSTRING, on a view beside other bytes, by the area and by the carrier of a formal over it.</summary>
    [Fact]
    public void PartsOfAView_AllocateThePart_WhateverTheItemsLength()
    {
        Assert.Equal(Least(1_000), Least(64_000));

        // the least of several passes: the first rents the buffer of the search, and a collection may give a pooled buffer back between two others
        static long Least(int positions) => Enumerable.Range(0, 5).Min(_ => Allocated(positions));

        static long Allocated(int positions)
        {
            var cell = new StorageCell("<" + NationalImage.Bytes(new string(',', positions)) + ">");
            var formal = TextViews.AnyLength(cell.NationalCarrier(1, positions));
            string[] delimiters = [","];
            Statements(1);
            long before = GC.GetAllocatedBytesForCurrentThread();
            Statements(100);
            return GC.GetAllocatedBytesForCurrentThread() - before;

            void Statements(int times)
            {
                for (int i = 1; i <= times; i++)
                {
                    long pointer = i * 5;
                    bool overflow = false;
                    cell.StoreNationalSlice(1, positions, Position(i * 5), Position(4), "abc", ' ', false, false);
                    cell.NationalSlice(1, positions, Position(i * 5), Position(4), false);
                    cell.NationalStringTransfer(1, positions, "de", null, ref pointer, ref overflow);
                    UnstringExamination.Extract(cell.NationalWindowText(1, positions), delimiters, 0, ref pointer, out _, out _, out _, initiating: true);
                    pointer = i * 5;
                    TextViews.StoreSlice(formal, Position(i * 5), Position(4), "abc", ' ', false, false);
                    TextViews.Slice(formal, Position(i * 5), Position(4), false);
                    TextViews.StringTransfer(formal, 1, TextViews.Positions(formal), "de", null, ref pointer, ref overflow);
                    UnstringExamination.Extract(TextViews.ValueText(formal), delimiters, 0, ref pointer, out _, out _, out _, initiating: true);
                }
            }
        }
    }
}
