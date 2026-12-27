// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The one comparison of two type identities written as text (ISO §2023:8.5.3.1, §2014:8.5.3, §2002:8.5.3). A type identity crosses
/// from one compilation to another as a string (the compiler's <c>StrongTypeModel.TypeIdentityKey</c>), and every fact in
/// it but one is the same exactly when its text is the same. The exception is a LOCALE phrase's external identification, "the external-locale-name
/// or literal value associated with a locale-name": two literal values are compared character for character, and a pair that involves an
/// external-locale-name, a COBOL word, without regard to case (<see cref="LocaleIdentification.SameExternalIdentification"/>). That relation
/// is not transitive, so no spelling of an identification makes equal texts of the same identifications and of no others. The identity
/// therefore carries its identifications in a block of their own (<see cref="LocaleBlock"/>), and <see cref="Same(string?, string?)"/> compares the blocks by
/// that relation and all other text ordinally.
/// <para>An identity is the same text whichever edition compiled it, and the asking statement's edition decides what is compared. COBOL-2023
/// compares facts that COBOL-2002 and COBOL-2014 do not (<see cref="ConformanceClauses.ComparesStrongAndAligned"/>): the STRONG phrase and the EXTERNAL
/// clause of the declaration and the ALIGNED clauses of its elementary items. The text holds the facts every edition compares, and the complete ones
/// as a mark at its end (<see cref="Of"/>), which only a relation of COBOL-2023 reads (<see cref="Same(string?, string?, ConformanceClauses)"/>).</para>
/// <para>A type identity can stand inside a larger text (a data-pointer's <c>TO</c> phrase), so <see cref="Same(string?, string?)"/> takes any two texts.</para>
/// </summary>
public static class TypeIdentityText
{
    private const string Opening = "{locales ";
    private const char Closing = '}';

    /// <summary>The block that carries <paramref name="locales"/>, in the order of the elementary items they belong to: each identification as
    /// written, whether it is a literal value (an external-locale-name otherwise), and the number of times it repeats: <c>{locales 3*W5:fr_FR 1*L5:fr-FR }</c>. The length before each identification makes any character of a
    /// literal safe. Empty for no identification.</summary>
    /// <param name="locales">One entry for each identification: its text, whether it is a literal's value, and how many
    /// elementary items in a row have it.</param>
    public static string LocaleBlock(IReadOnlyList<(string External, bool FromLiteral, long Count)> locales)
    {
        if (locales.Count == 0) return "";
        var block = new StringBuilder(Opening);
        foreach (var (external, fromLiteral, count) in locales)
            block.Append(CultureInfo.InvariantCulture, $"{count}*{(fromLiteral ? 'L' : 'W')}{external.Length}:{external} ");
        return block.Append(Closing).ToString();
    }

    private const string CompleteOpening = "{complete ";
    private const int CompleteLength = 10 + 64 + 1;   // the opening, a SHA-256 digest in hexadecimal digits, the closing

    /// <summary>The identity whose facts every edition compares are <paramref name="common"/> and whose facts COBOL-2023 compares are
    /// <paramref name="complete"/>, both without their locale identifications: the first, marked with a digest of the second when the two differ.</summary>
    /// <param name="common">The identity with the facts every edition compares.</param>
    /// <param name="complete">The identity with the facts COBOL-2023 compares.</param>
    public static string Of(string common, string complete) => string.Equals(common, complete, StringComparison.Ordinal) ? common
        : common + CompleteOpening + Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(Encoding.UTF8.GetBytes(complete))) + Closing;

    /// <summary><paramref name="text"/> with the facts alone that every edition compares: without the mark of <see cref="Of"/>.</summary>
    /// <param name="text">A type identity, or a text that ends with one; null gives null.</param>
    [return: System.Diagnostics.CodeAnalysis.NotNullIfNotNull(nameof(text))]
    public static string? Common(string? text)
    {
        if (text is null || text.LastIndexOf(CompleteOpening, StringComparison.Ordinal) is not (>= 0 and var at) || at + CompleteLength > text.Length) return text;
        int end = at + CompleteLength;
        // The mark ends the identity, or its locale identifications follow. Anything else is a currency string's own text.
        return text[end - 1] == Closing && text.AsSpan(at + CompleteOpening.Length, 64).IndexOfAnyExcept("0123456789ABCDEF") < 0
               && (end == text.Length || text.AsSpan(end).StartsWith(Opening, StringComparison.Ordinal))
            ? string.Concat(text.AsSpan(0, at), text.AsSpan(end)) : text;
    }

    /// <summary>Do the two texts state the same type identity under the edition of <paramref name="clauses"/>?</summary>
    /// <param name="a">One text, or null for no identity.</param>
    /// <param name="b">The other text, or null for no identity.</param>
    /// <param name="clauses">The rules of the edition that asks.</param>
    public static bool Same(string? a, string? b, ConformanceClauses clauses)
    {
        ArgumentNullException.ThrowIfNull(clauses);
        return clauses.ComparesStrongAndAligned ? Same(a, b) : Same(Common(a), Common(b));
    }

    /// <summary>Do the two texts state the same type identity, with every fact compared? Two absent identities are the same.</summary>
    /// <param name="a">One text, or null for no identity.</param>
    /// <param name="b">The other text, or null for no identity.</param>
    public static bool Same(string? a, string? b)
    {
        if (string.Equals(a, b, StringComparison.Ordinal)) return true;
        if (a is null || b is null) return false;
        int i = 0, j = 0;
        while (true)
        {
            int blockA = a.IndexOf(Opening, i, StringComparison.Ordinal), blockB = b.IndexOf(Opening, j, StringComparison.Ordinal);
            if (blockA < 0 || blockB < 0) return a.AsSpan(i).SequenceEqual(b.AsSpan(j));
            if (!a.AsSpan(i, blockA - i).SequenceEqual(b.AsSpan(j, blockB - j))) return false;
            // Opening characters that open no block (a currency string can hold them) are ordinary text.
            if (ReadBlock(a, blockA, out int endA) is { } localesA && ReadBlock(b, blockB, out int endB) is { } localesB)
            {
                if (!SameLocales(localesA, localesB)) return false;
                (i, j) = (endA, endB);
            }
            else (i, j) = (blockA + 1, blockB + 1);
        }
    }

    /// <summary><paramref name="text"/> without the content of its blocks, each left as an empty mark, and in
    /// <paramref name="locales"/> the blocks themselves, in order. A digest of a text that states type identities is taken of the first and
    /// carries the second beside it: the two together are compared by <see cref="Same(string?, string?)"/> as the text itself is.</summary>
    /// <param name="text">The text to split.</param>
    /// <param name="locales">The blocks, one after the other; empty without any.</param>
    public static string WithoutLocales(string text, out string locales)
    {
        var (plain, blocks) = (new StringBuilder(), new StringBuilder());
        int i = 0;
        for (int at; (at = text.IndexOf(Opening, i, StringComparison.Ordinal)) >= 0;)
        {
            if (ReadBlock(text, at, out int end) is not null)
            {
                plain.Append(text, i, at - i).Append(Opening).Append(Closing);
                blocks.Append(text, at, end - at);
                i = end;
            }
            else
            {
                plain.Append(text, i, at + 1 - i);
                i = at + 1;
            }
        }
        locales = blocks.ToString();
        return plain.Append(text, i, text.Length - i).ToString();
    }

    /// <summary>The identifications one by one, whatever repeats each side counted together.</summary>
    private static bool SameLocales(List<(string External, bool FromLiteral, long Count)> a, List<(string External, bool FromLiteral, long Count)> b)
    {
        int i = 0, j = 0;
        long leftA = 0, leftB = 0;
        while (true)
        {
            if (leftA == 0)
            {
                if (i == a.Count) return leftB == 0 && j == b.Count;
                leftA = a[i++].Count;
            }
            if (leftB == 0)
            {
                if (j == b.Count) return false;
                leftB = b[j++].Count;
            }
            var (x, y) = (a[i - 1], b[j - 1]);
            if (!LocaleIdentification.SameExternalIdentification(x.External, x.FromLiteral, y.External, y.FromLiteral)) return false;
            long both = Math.Min(leftA, leftB);
            leftA -= both;
            leftB -= both;
        }
    }

    /// <summary>The block that opens at <paramref name="at"/>, or null when the text there is no block.</summary>
    private static List<(string External, bool FromLiteral, long Count)>? ReadBlock(string s, int at, out int end)
    {
        end = at;
        var locales = new List<(string, bool, long)>();
        int i = at + Opening.Length;
        while (i < s.Length && s[i] != Closing)
        {
            if (ReadNumber(s, ref i) is not (> 0 and var count) || i + 1 >= s.Length || s[i] != '*' || s[i + 1] is not ('L' or 'W')) return null;
            bool literal = s[i + 1] == 'L';
            i += 2;
            if (ReadNumber(s, ref i) is not { } length || i >= s.Length || s[i] != ':' || length > s.Length - i - 2) return null;
            string external = s.Substring(i + 1, (int)length);
            i += 1 + (int)length;
            if (s[i++] != ' ') return null;
            locales.Add((external, literal, count));
        }
        if (i >= s.Length || locales.Count == 0) return null;
        end = i + 1;
        return locales;
    }

    private static long? ReadNumber(string s, ref int i)
    {
        int from = i;
        while (i < s.Length && char.IsAsciiDigit(s[i])) i++;
        return long.TryParse(s.AsSpan(from, i - from), NumberStyles.None, CultureInfo.InvariantCulture, out long n) ? n : null;
    }
}
