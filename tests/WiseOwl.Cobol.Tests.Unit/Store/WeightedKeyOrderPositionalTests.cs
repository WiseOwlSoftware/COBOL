// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ A POSITIONAL WEIGHTED KEY ORDER IS THE DECODED ORDER, COMPUTED WITH NO STRING PER COMPARISON (kb/Work PB6552).
/// <see cref="WeightedKeyOrder"/> compares a key under native ordinal or a standard comparison through one byte-weight
/// table. Its answer must be the one its rule states: the channel bytes decoded (<see cref="FileCharacterSet.FromChannel"/>)
/// and then compared ordinally, or by the sequence's <see cref="CobolCollation.Compare"/>, which pads the shorter operand
/// with spaces (§2023:8.8.4.2.7 GR2). The expected sign here is computed by that rule on strings, independently of the
/// table; and the search loop it serves allocates nothing per comparison.
/// </summary>
public sealed class WeightedKeyOrderPositionalTests
{
    private const int KeyLength = 6;

    private static readonly CodeSetConversion ReversedBytes =
        new(Enumerable.Range(0, 256).Select(u => (char)(255 - u)).ToArray());

    public static TheoryData<string> Orders => ["ordinal-code-set", "alphabet", "alphabet-code-set"];

    private static (CodeSetConversion? CodeSet, CobolCollation? Collation) Parts(string order) => order switch
    {
        "ordinal-code-set" => (ReversedBytes, null),
        "alphabet" => (null, BTreeModelTests.ReversedAlphabet()),
        "alphabet-code-set" => (ReversedBytes, BTreeModelTests.ReversedAlphabet()),
        _ => throw new ArgumentOutOfRangeException(nameof(order)),
    };

    /// <summary>The rule on strings: decode each key, then ordinal with no sequence or the sequence's comparison.</summary>
    private static int Expected(CodeSetConversion? codeSet, CobolCollation? collation, byte[] left, byte[] right)
    {
        string l = FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(left), codeSet);
        string r = FileCharacterSet.FromChannel(FileCharacterSet.Medium.GetString(right), codeSet);
        return Math.Sign(collation is null ? string.CompareOrdinal(l, r) : collation.Compare(l, r));
    }

    [Theory]
    [MemberData(nameof(Orders))]
    public void Every_comparison_has_the_sign_the_decoded_rule_gives(string order)
    {
        var (codeSet, collation) = Parts(order);
        var keyOrder = new WeightedKeyOrder(codeSet, collation, KeyLength);
        // Letters, the space and the bytes whose decoding is special (0x00, 0xFF: HIGH-VALUE under the storage-byte law),
        // at every length up to the key's, so a shorter operand meets both the ordinal rule and the space padding.
        byte[] alphabet = [0x00, 0x20, (byte)'A', (byte)'B', (byte)'Y', (byte)'Z', 0xBE, 0xDF, 0xFF];
        var random = new Random(6552);
        int compared = 0, prefixes = 0;
        for (int n = 0; n < 4000; n++)
        {
            byte[] left = Key(random, alphabet), right = Key(random, alphabet);
            Assert.Equal(Expected(codeSet, collation, left, right), Math.Sign(keyOrder.Compare(left, right)));
            compared++;
            if (right.Length == 0) continue;
            int prefix = random.Next(1, right.Length + 1);
            byte[] probe = right[..prefix];
            byte[] truncated = left[..Math.Min(left.Length, prefix)];
            Assert.Equal(Expected(codeSet, collation, truncated, probe), Math.Sign(keyOrder.ComparePrefix(left, probe)));
            prefixes++;
        }
        Assert.Equal(4000, compared);
        Assert.True(prefixes > 3000, $"{prefixes} prefix comparisons");
    }

    [Theory]
    [MemberData(nameof(Orders))]
    public void A_space_padded_shorter_key_ties_or_orders_by_its_padding(string order)
    {
        var (codeSet, collation) = Parts(order);
        var keyOrder = new WeightedKeyOrder(codeSet, collation, KeyLength);
        byte space = (byte)FileCharacterSet.ToChannel(" ", codeSet)[0], letter = (byte)FileCharacterSet.ToChannel("A", codeSet)[0];
        byte[] shorter = [letter], padded = [letter, space, space];
        // Under a declared sequence "A" is "A  " (§2023:8.8.4.2.7 GR2); under ordinal the shorter key is below the longer one.
        Assert.Equal(Expected(codeSet, collation, shorter, padded), Math.Sign(keyOrder.Compare(shorter, padded)));
        Assert.Equal(collation is null ? -1 : 0, Math.Sign(keyOrder.Compare(shorter, padded)));
    }

    [Theory]
    [MemberData(nameof(Orders))]
    public void A_comparison_allocates_nothing(string order)
    {
        var (codeSet, collation) = Parts(order);
        var keyOrder = new WeightedKeyOrder(codeSet, collation, KeyLength);
        byte[] left = "ABZYA"u8.ToArray(), right = "ABZYB"u8.ToArray();
        keyOrder.Compare(left, right);
        long before = GC.GetAllocatedBytesForCurrentThread();
        int sum = 0;
        for (int i = 0; i < 1000; i++)
            sum += keyOrder.Compare(left, right) + keyOrder.ComparePrefix(left, right.AsSpan(0, 3));
        long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.NotEqual(0, sum);
        Assert.Equal(0, allocated);
    }

    [Fact]
    public void A_key_longer_than_the_record_key_is_refused()
    {
        var keyOrder = new WeightedKeyOrder(null, BTreeModelTests.ReversedAlphabet(), 2);
        Assert.Throws<ArgumentException>(() => keyOrder.Compare("ABC"u8, "AB"u8));
    }

    private static byte[] Key(Random random, byte[] alphabet)
    {
        var key = new byte[random.Next(0, KeyLength + 1)];
        for (int i = 0; i < key.Length; i++) key[i] = alphabet[random.Next(alphabet.Length)];
        return key;
    }
}
