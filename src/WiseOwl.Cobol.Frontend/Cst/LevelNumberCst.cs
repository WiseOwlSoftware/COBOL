// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Cst;

using Core = CobolParserCore;

/// <summary>⛔ THE ONE READER OF A LEVEL-NUMBER'S VALUE (kb/Work PB6392). Every grammar arm that spells a level-number (a data
/// description entry, a report group entry, a screen entry, a constant entry) writes it as <c>levelNumber : INTEGERLIT</c>, and every
/// stage after <c>LevelNumberPass</c> asks its value here, never by parsing the token text itself: seven readers used to give four
/// answers for one spelling (0, -1 or null on a failed parse, and one compared the TEXT with "66" and "88", so <c>088</c> was no
/// condition-name to it while the data binder bound it as one).
/// <para>The answer is the value of the digit run: <c>088</c> is 88. Whether that SPELLING is a level-number is
/// <c>LevelNumberPass</c>'s question (§2023:8.3.2.2.13 and §2023:13.18.33.3 SR3 allow one or two digits), asked once where every
/// level-number passes; it reports the three-digit spelling and the binder goes on with the value, so every later stage agrees
/// with the binder. A digit run too long for an <see cref="int"/>, which the same pass refuses as out of range, and an absent
/// level-number answer null, and each caller states what an entry with no usable level-number is to it.</para></summary>
public static class LevelNumberCst
{
    /// <summary>The level-number's value, or null when <paramref name="ln"/> is absent or its digits exceed an <see cref="int"/>.</summary>
    public static int? Value(this Core.LevelNumberContext? ln) =>
        ln is not null && int.TryParse(ln.GetText(), System.Globalization.NumberStyles.None,
            System.Globalization.CultureInfo.InvariantCulture, out int n) ? n : null;
}
