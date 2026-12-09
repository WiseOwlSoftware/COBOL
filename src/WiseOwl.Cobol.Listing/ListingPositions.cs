// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Listing;

/// <summary>
/// ⛔ THE LISTING'S ONE DEFINITION OF A CHARACTER POSITION (kb/Work PB6227), the front end's <c>CharacterPositions</c> on the
/// listing's side of the assembly boundary: a position is one CHARACTER, a valid surrogate pair one position and a surrogate that
/// is not half of one a character of its own (kb/Work PB1966; docs/CONFORMANCE.md DOC-A.1-157). Every column of a listing record
/// (<see cref="ListingSpan.Column"/>, <see cref="ListingNameUse.Column"/>, <see cref="ListingDiagnostic.Column"/>) counts
/// positions so, and every site that turns such a column back into an index of a line's text, or counts the positions of a text,
/// asks THIS type: the renderers, the compiler's span builder, and a tool that reads a JSON listing.
/// <para>The Listing assembly references no project (DESIGN-listing.md section 4.2), so it cannot call <c>CharacterPositions</c>;
/// <c>PhysicalLinesDriftTests.TheListingPositions_AreTheFrontEndsPositions</c> holds the two to one answer on every text of up to
/// four characters drawn from a letter, a space and both surrogate halves, and
/// <c>PhysicalLinesDriftTests.NoListingSite_ReDerivesACharacterPosition</c> pins that no other listing or front-end site re-derives
/// the rule.</para>
/// </summary>
public static class ListingPositions
{
    /// <summary>The number of character positions <paramref name="text"/> occupies.</summary>
    /// <param name="text">The text.</param>
    /// <returns>Its positions: its length less one for each valid surrogate pair.</returns>
    public static int Count(ReadOnlySpan<char> text)
    {
        if (!HasSurrogate(text)) return text.Length;
        int n = 0;
        for (int i = 0; i < text.Length; i += UnitsAt(text, i)) n++;
        return n;
    }

    /// <summary>The index in <paramref name="text"/> of the first UTF-16 unit of the character at 0-based
    /// <paramref name="position"/>, or <c>text.Length</c> when the text holds no character there.</summary>
    /// <param name="text">The text.</param>
    /// <param name="position">The 0-based character position.</param>
    /// <returns>The index of that character's first unit, or the text's length.</returns>
    public static int IndexAt(ReadOnlySpan<char> text, int position)
    {
        if (!HasSurrogate(text)) return Math.Min(position, text.Length);
        int i = 0;
        for (int n = 0; n < position && i < text.Length; n++) i += UnitsAt(text, i);
        return i;
    }

    /// <summary>The 0-based character position of the character that begins at <paramref name="index"/> of
    /// <paramref name="text"/>: the number of characters before it.</summary>
    /// <param name="text">The text.</param>
    /// <param name="index">A UTF-16 index of the text, at most its length.</param>
    /// <returns>The positions of the text before the index.</returns>
    public static int PositionAt(ReadOnlySpan<char> text, int index) => Count(text[..index]);

    /// <summary>The UTF-16 units of the character at <paramref name="index"/>: two for a valid surrogate pair, else one.</summary>
    /// <param name="text">The text.</param>
    /// <param name="index">The index of the character's first unit.</param>
    /// <returns>2 or 1.</returns>
    public static int UnitsAt(ReadOnlySpan<char> text, int index)
        => char.IsHighSurrogate(text[index]) && index + 1 < text.Length && char.IsLowSurrogate(text[index + 1]) ? 2 : 1;

    /// <summary>Whether any UTF-16 unit of <paramref name="text"/> is a surrogate, the only text in which a position and an index
    /// differ (a vectorized scan, so the BMP-only text of nearly every line pays one pass).</summary>
    private static bool HasSurrogate(ReadOnlySpan<char> text) => text.IndexOfAnyInRange('\uD800', '\uDFFF') >= 0;
}
