// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ A NATIONAL KEY IS ORDERED BY ITS NATIONAL CHARACTERS. Under a declared national sequence (§2023:12.4.5.7.4 GR3 and GR6)
/// <see cref="WeightedKeyOrder"/> compares the key's two-byte character positions, never its bytes. The expected sign is
/// computed here on strings: the key's characters compared by the sequence's own <see cref="CobolCollation.Compare"/>. The
/// bytes are that text's UTF-16 big-endian image (D-N1), each passed through the CODE-SET correspondence when there is one.
/// </summary>
[Collection("process-globals")]   // resolves locales, which read WISEOWL_COBOL_CLDR_DIR / WISEOWL_COBOL_COLLATION_DIR
public sealed class WeightedKeyOrderNationalTests
{
    private const int KeyPositions = 5;
    private const int KeyBytes = 2 * KeyPositions;

    /// <summary>Characters whose order by characters, by either byte, and by the declared sequence all differ: U+4100 and
    /// U+0041 share the byte 0x41, U+00FF and U+FFFF hold the byte 0xFF, and the space pads a shorter operand.</summary>
    private const string Repertoire = " AZMaz\u00E9\u00C1\u00FF\u0100\u3041\u4100\u5A00\uFFFF\u0000";

    /// <summary>A correspondence that reverses every byte but the highest, which every coded character set reads as HIGH-VALUE's
    /// byte (<see cref="CodeSetConversion.HighUnit"/>).</summary>
    private static readonly CodeSetConversion ReversedBytes = new(Enumerable.Range(0, 256).Select(u => (char)Reversed((byte)u)).ToArray());

    private static byte Reversed(byte unit) => unit == 0xFF ? unit : (byte)(0xFE - unit);

    public static TheoryData<string, bool> Orders => new()
    {
        { "literal", false }, { "literal", true }, { "root", false }, { "root", true }, { "cs", false },
    };

    /// <summary>ALPHABET … FOR NATIONAL IS N"Z" "M" NX"4100" ALSO "A", and every other character after them in the native order
    /// (§2023:12.3.7.4 GR7k3).</summary>
    private static CobolCollation Literal() =>
        new NationalCollation(['A', 'M', 'Z', '\u4100'], [2, 1, 0, 2], ['Z', 'M', '\u4100'], 3, '\uFFFF', 'Z');

    private static CobolCollation Sequence(string name) => name == "literal" ? Literal() : new LocaleCollation(name).Snapshot();

    private static byte[] Image(string text, bool codeSet)
    {
        byte[] bytes = new byte[2 * text.Length];
        for (int i = 0; i < text.Length; i++) (bytes[2 * i], bytes[2 * i + 1]) = ((byte)(text[i] >> 8), (byte)text[i]);
        return codeSet ? Array.ConvertAll(bytes, Reversed) : bytes;
    }

    private static WeightedKeyOrder Order(CobolCollation collation, bool codeSet) =>
        new(codeSet ? ReversedBytes : null, collation, KeyBytes, national: true);

    [Theory]
    [MemberData(nameof(Orders))]
    public void Every_comparison_partial_key_and_prepared_probe_has_the_sign_of_the_characters(string name, bool codeSet)
    {
        var collation = Sequence(name);
        var order = Order(collation, codeSet);
        var random = new Random(7695);
        int prefixes = 0;
        for (int n = 0; n < 3000; n++)
        {
            string left = Text(random), right = Text(random);
            int expected = Math.Sign(collation.Compare(left, right));
            Assert.Equal(expected, Math.Sign(order.Compare(Image(left, codeSet), Image(right, codeSet))));
            Assert.Equal(expected, Math.Sign(order.Prepare(Image(right, codeSet), prefix: false)!.Against(Image(left, codeSet))));
            if (right.Length == 0) continue;
            string probe = right[..random.Next(1, right.Length + 1)];
            int truncated = Math.Sign(collation.Compare(left[..Math.Min(left.Length, probe.Length)], probe));
            Assert.Equal(truncated, Math.Sign(order.ComparePrefix(Image(left, codeSet), Image(probe, codeSet))));
            Assert.Equal(truncated, Math.Sign(order.Prepare(Image(probe, codeSet), prefix: true)!.Against(Image(left, codeSet))));
            prefixes++;
        }
        Assert.True(prefixes > 2000, $"{prefixes} prefix comparisons");
    }

    /// <summary>The sequence decides equality as well as order: U+4100 and "A" share a position (ALSO), and a shorter key equals
    /// the one its padding makes (§2023:8.8.4.2.7 GR2).</summary>
    [Fact]
    public void Characters_of_one_position_and_padding_spaces_are_equal()
    {
        var order = Order(Literal(), codeSet: false);
        Assert.Equal(0, order.Compare(Image("A", false), Image("\u4100", false)));
        Assert.Equal(0, order.Compare(Image("ZM", false), Image("ZM  ", false)));
        Assert.True(order.Compare(Image("Z", false), Image("M", false)) < 0);
        Assert.True(order.Compare(Image("A", false), Image(" ", false)) < 0);        // a specified character precedes an unspecified one
        Assert.True(order.Compare(Image("\u0041", false), Image("\u0100", false)) < 0);
    }

    /// <summary>A literal sequence compares position by position, so a prefix narrows at every length and there is nothing to
    /// bound; a locale's bound is measured in characters, not in the bytes that hold them.</summary>
    [Fact]
    public void A_prefix_narrows_and_is_bounded_in_character_positions()
    {
        var literal = Order(Literal(), codeSet: false);
        Assert.True(literal.PrefixNarrows(2));
        Assert.Empty(literal.BoundOf(Image("abc", false), default));
        var locale = Order(new LocaleCollation("root"), codeSet: false);
        Assert.False(locale.PrefixNarrows(KeyBytes - 2));
        Assert.True(locale.PrefixNarrows(KeyBytes));
        int[] bound = locale.BoundOf(Image("abc", false), default);
        Assert.Equal(3, bound.Length);
        Assert.Equal(0, locale.CompareBound(Image("abcz", false), bound));
        Assert.True(locale.CompareBound(Image("abd", false), bound) > 0);
        Assert.Equal(1, locale.MarksOf(Image("a\u0001bc", false)).Deficit);
        Assert.Equal(2, locale.BoundOf(Image("abc", false), locale.MarksOf(Image("a\u0001bc", false))).Length);
    }

    [Theory]
    [InlineData("literal")]
    [InlineData("root")]
    public void A_comparison_of_cached_keys_allocates_nothing(string name)
    {
        var order = Order(Sequence(name), codeSet: false);
        byte[] left = Image("AZMa", false), right = Image("AZMz", false);
        order.Compare(left, right);
        order.ComparePrefix(left, right.AsSpan(0, 4));
        long before = GC.GetAllocatedBytesForCurrentThread();
        int sum = 0;
        for (int i = 0; i < 1000; i++) sum += order.Compare(left, right) + order.ComparePrefix(left, right.AsSpan(0, 4));
        long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.NotEqual(0, sum);
        Assert.Equal(0, allocated);
    }

    [Fact]
    public void What_is_no_national_key_is_refused()
    {
        var order = Order(Literal(), codeSet: false);
        Assert.Throws<ArgumentException>(() => order.Compare(new byte[3], new byte[2]));             // half a position
        Assert.Throws<ArgumentException>(() => order.Compare(new byte[KeyBytes + 2], new byte[2]));  // longer than the key
        Assert.Throws<ArgumentException>(() => new WeightedKeyOrder(null, null, KeyBytes, national: true));
    }

    /// <summary>One locale's sequence orders a national key's image and an alphanumeric one's differently, so a file created with
    /// the one and described with the other has a fixed file attribute conflict (§2023:12.4.5.7.4 GR1): the recorded identity
    /// holds the class. The two native sequences order the same bytes alike.</summary>
    [Fact]
    public void The_recorded_sequence_identity_holds_the_class_of_a_declared_sequence()
    {
        var locale = new LocaleCollation("root").Snapshot();
        Assert.NotEqual(FixedFileAttributes.Fingerprint(locale), FixedFileAttributes.Fingerprint(locale, national: true));
        Assert.Equal(FixedFileAttributes.Fingerprint(Literal(), national: true), FixedFileAttributes.Fingerprint(Literal(), national: true));
        Assert.Equal(FixedFileAttributes.Fingerprint(null), FixedFileAttributes.Fingerprint(null, national: true));
        Assert.True(Encoding.ASCII.GetByteCount(FixedFileAttributes.Fingerprint(locale, national: true)) <= byte.MaxValue);
    }

    private static string Text(Random random)
    {
        var sb = new StringBuilder();
        for (int i = random.Next(0, KeyPositions + 1); i > 0; i--) sb.Append(Repertoire[random.Next(Repertoire.Length)]);
        return sb.ToString();
    }
}
