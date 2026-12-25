// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Security.Cryptography;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The cells a character takes on a terminal (docs/rearchitecture/DESIGN-screen-facility.md section 5.6, row I11). The expected
/// values come from the Unicode Character Database files pinned in <c>data/unicode/</c>: East_Asian_Width W or F is two cells
/// (Unicode Standard Annex #11), General_Category Mn, Me or Cf is none.
/// </summary>
public sealed class ScreenCellWidthTests
{
    private static readonly string UnicodeDir = Path.Combine(TestRepo.Root, "data", "unicode");

    /// <summary>The generated table was made from the committed files: a change of either file without a new table fails.</summary>
    [Fact]
    public void Table_WasMadeFromThePinnedInputs()
    {
        Assert.Equal(ScreenCellWidth.EastAsianWidthSha256, Sha256("EastAsianWidth.txt"));
        Assert.Equal(ScreenCellWidth.UnicodeDataSha256, Sha256("UnicodeData.txt"));
        Assert.StartsWith($"# EastAsianWidth-{ScreenCellWidth.UnicodeVersion}.txt",
            File.ReadLines(Path.Combine(UnicodeDir, "EastAsianWidth.txt")).First(), StringComparison.Ordinal);
    }

    /// <summary>Every code point the East_Asian_Width file lists has the width its property value gives, unless its
    /// General_Category makes it a character of no cell.</summary>
    [Fact]
    public void EveryListedCodePoint_HasTheWidthOfItsEastAsianWidth()
    {
        HashSet<int> zero = ZeroWidthOfUnicodeData();
        int wide = 0;
        foreach (string raw in File.ReadLines(Path.Combine(UnicodeDir, "EastAsianWidth.txt")))
        {
            string line = raw.Split('#')[0];
            if (line.Trim().Length == 0) continue;
            string[] fields = line.Split(';');
            string[] range = fields[0].Trim().Split("..");
            int first = int.Parse(range[0], NumberStyles.HexNumber, CultureInfo.InvariantCulture);
            int last = int.Parse(range[^1], NumberStyles.HexNumber, CultureInfo.InvariantCulture);
            string value = fields[1].Trim();
            int expected = value is "W" or "F" ? 2 : 1;
            for (int codePoint = first; codePoint <= last; codePoint++)
            {
                if (zero.Contains(codePoint) || IsConjoiningJamo(codePoint)) continue;
                if (ScreenCellWidth.Of(codePoint) != expected)
                    Assert.Fail($"U+{codePoint:X4} (East_Asian_Width {value}): {ScreenCellWidth.Of(codePoint)} cells, expected {expected}");
                if (expected == 2) wide++;
            }
        }
        // The file lists more than 100,000 wide code points (the CJK ideographs alone): the loop saw them.
        Assert.True(wide > 100_000, $"{wide} wide code points seen");
    }

    /// <summary>Every code point of General_Category Mn, Me or Cf takes no cell, except U+00AD SOFT HYPHEN.</summary>
    [Fact]
    public void EveryMarkAndFormatCharacter_TakesNoCell()
    {
        HashSet<int> zero = ZeroWidthOfUnicodeData();

        Assert.True(zero.Count > 2000, $"{zero.Count} code points of Mn, Me and Cf read");
        foreach (int codePoint in zero)
        {
            if (ScreenCellWidth.Of(codePoint) != 0) Assert.Fail($"U+{codePoint:X4}: {ScreenCellWidth.Of(codePoint)} cells, expected 0");
        }
        Assert.Equal(1, ScreenCellWidth.Of(0x00AD));
    }

    /// <summary>Known characters of each kind. U+4E2D is a CJK ideograph (W), U+FF21 FULLWIDTH LATIN CAPITAL LETTER A (F),
    /// U+AC00 a Hangul syllable (W), U+1F600 an emoji (W), U+FF71 HALFWIDTH KATAKANA LETTER A (H), U+00E9 (A, ambiguous: one
    /// cell), U+0301 COMBINING ACUTE ACCENT (Mn), U+20DD COMBINING ENCLOSING CIRCLE (Me), U+200D ZERO WIDTH JOINER (Cf),
    /// U+1161 HANGUL JUNGSEONG A, U+3099 a combining mark of East Asian width W (no cell).</summary>
    [Theory]
    [InlineData(0x0041, 1)]
    [InlineData(0x0020, 1)]
    [InlineData(0x00E9, 1)]
    [InlineData(0xFF71, 1)]
    [InlineData(0x4E2D, 2)]
    [InlineData(0xFF21, 2)]
    [InlineData(0xAC00, 2)]
    [InlineData(0x1100, 2)]
    [InlineData(0x1F600, 2)]
    [InlineData(0x0301, 0)]
    [InlineData(0x20DD, 0)]
    [InlineData(0x200D, 0)]
    [InlineData(0x1161, 0)]
    [InlineData(0xD7B0, 0)]
    [InlineData(0x3099, 0)]
    [InlineData(0x10FFFF, 1)]
    public void KnownCharacters(int codePoint, int cells) => Assert.Equal(cells, ScreenCellWidth.Of(codePoint));

    /// <summary>An unassigned code point of a range the East_Asian_Width file gives the default W is wide: "All undesignated
    /// code points in Planes 2 and 3, whether inside or outside of allocated blocks, default to "W"", U+20000 to U+2FFFD and
    /// U+30000 to U+3FFFD. U+3FFFE and U+40000 are outside the ranges: one cell.</summary>
    [Fact]
    public void UnassignedCodePoints_OfTheDefaultWideBlocks_AreWide()
    {
        Assert.Equal(2, ScreenCellWidth.Of(0x2FFFD));
        Assert.Equal(2, ScreenCellWidth.Of(0x3FFFD));
        Assert.Equal(1, ScreenCellWidth.Of(0x3FFFE));
        Assert.Equal(1, ScreenCellWidth.Of(0x40000));
    }

    /// <summary>A character position is one UTF-16 code unit (row I11): a supplementary character is two positions, its cells
    /// count at the first and the second has none. "中A" + U+0301 + U+1F600 is five positions and 2 + 1 + 0 + 2 cells.</summary>
    [Fact]
    public void Text_CountsACharactersCellsAtItsFirstPosition()
    {
        string text = "\u4E2DA\u0301" + char.ConvertFromUtf32(0x1F600);

        Assert.Equal(5, text.Length);
        Assert.Equal([2, 1, 0, 2, 0], Enumerable.Range(0, text.Length).Select(index => ScreenCellWidth.Of(text, index)));
        Assert.Equal(5, ScreenCellWidth.Of(text));
        Assert.Equal(0, ScreenCellWidth.Of(""));
    }

    /// <summary>A surrogate without its partner is one position and one cell.</summary>
    [Fact]
    public void LoneSurrogates_TakeOneCell()
    {
        Assert.Equal(1, ScreenCellWidth.Of("\uD83DA", 0));
        Assert.Equal(1, ScreenCellWidth.Of("A\uDE00", 1));
        Assert.Equal(1, ScreenCellWidth.Of("\uD83D", 0));
    }

    private static string Sha256(string file) =>
        Convert.ToHexStringLower(SHA256.HashData(File.ReadAllBytes(Path.Combine(UnicodeDir, file))));

    private static bool IsConjoiningJamo(int codePoint) => codePoint is (>= 0x1160 and <= 0x11FF) or (>= 0xD7B0 and <= 0xD7FF);

    /// <summary>The code points of General_Category Mn, Me and Cf in UnicodeData.txt, without U+00AD.</summary>
    private static HashSet<int> ZeroWidthOfUnicodeData()
    {
        var zero = new HashSet<int>();
        foreach (string line in File.ReadLines(Path.Combine(UnicodeDir, "UnicodeData.txt")))
        {
            string[] fields = line.Split(';');
            if (fields.Length < 3 || fields[2] is not ("Mn" or "Me" or "Cf")) continue;
            // No range of UnicodeData.txt (a "First" and "Last" pair of lines) has one of these categories.
            Assert.False(fields[1].EndsWith(", First>", StringComparison.Ordinal), line);
            zero.Add(int.Parse(fields[0], NumberStyles.HexNumber, CultureInfo.InvariantCulture));
        }
        zero.Remove(0x00AD);
        return zero;
    }
}
