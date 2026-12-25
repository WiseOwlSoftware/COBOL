// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;

namespace WiseOwl.Cobol.Runtime.Screens;

/// <summary>
/// How many cells of a device a character takes (docs/rearchitecture/DESIGN-screen-facility.md section 5.6; row I11 of section
/// 2.14): two for a character of East Asian width W or F, none for a combining or format character, one for any other. .NET has
/// no East Asian width property, so the ranges are written here: the wide and fullwidth blocks of the Unicode Character
/// Database's <c>EastAsianWidth.txt</c> by their block limits, and the zero-width characters by general category.
/// </summary>
internal static class DeviceWidth
{
    /// <summary>The cells of a character of the Basic Multilingual Plane. A surrogate answers 1: <see cref="OfPair"/> has the pair.</summary>
    internal static int Of(char c)
    {
        if (c < '\u0300') return 1;
        if (c is >= '\u1160' and <= '\u11FF') return 0;   // the medial vowels and final consonants of a Hangul syllable block
        if (IsWide(c)) return 2;
        return CharUnicodeInfo.GetUnicodeCategory(c) is UnicodeCategory.NonSpacingMark or UnicodeCategory.EnclosingMark or UnicodeCategory.Format
            ? 0 : 1;
    }

    /// <summary>The cells of a character outside the Basic Multilingual Plane: two in the ideographic planes and the emoji blocks.</summary>
    internal static int OfPair(char high, char low)
    {
        int codePoint = char.ConvertToUtf32(high, low);
        return codePoint is (>= 0x20000 and <= 0x3FFFD) or (>= 0x1F300 and <= 0x1F64F) or (>= 0x1F900 and <= 0x1FAFF) ? 2 : 1;
    }

    private static bool IsWide(char c) => c is
        (>= '\u1100' and <= '\u115F')      // Hangul Jamo initial consonants
        or (>= '\u2E80' and <= '\u303E')   // CJK radicals, Kangxi, CJK symbols and punctuation
        or (>= '\u3041' and <= '\u33FF')   // Hiragana, Katakana, Bopomofo, Hangul compatibility Jamo, enclosed CJK
        or (>= '\u3400' and <= '\u4DBF')   // CJK unified ideographs extension A
        or (>= '\u4E00' and <= '\u9FFF')   // CJK unified ideographs
        or (>= '\uA000' and <= '\uA4CF')   // Yi
        or (>= '\uA960' and <= '\uA97F')   // Hangul Jamo extended A
        or (>= '\uAC00' and <= '\uD7A3')   // Hangul syllables
        or (>= '\uF900' and <= '\uFAFF')   // CJK compatibility ideographs
        or (>= '\uFE30' and <= '\uFE4F')   // CJK compatibility forms
        or (>= '\uFF00' and <= '\uFF60')   // fullwidth forms
        or (>= '\uFFE0' and <= '\uFFE6');  // fullwidth signs
}
