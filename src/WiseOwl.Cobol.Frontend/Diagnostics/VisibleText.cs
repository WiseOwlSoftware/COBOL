// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>The text of a message with every character that a terminal, a log or an editor does not show written as its code (<c>U+0001</c>): a message
/// that quotes the source quotes what is there, and a control character of the source is not sent to the terminal that shows the message.</summary>
public static class VisibleText
{
    /// <summary><paramref name="text"/> with each control character, format character, separator other than the space, and unpaired surrogate as
    /// <c>U+</c> and its code. The line breaks and tabulations of a text are its layout and stay.</summary>
    public static string Of(string text)
    {
        foreach (char c in text)
            if (!char.IsBetween(c, ' ', '~')) return Written(text);
        return text;
    }

    private static string Written(string text)
    {
        var visible = new StringBuilder(text.Length);
        for (int i = 0; i < text.Length;)
        {
            bool isWhole = Rune.TryGetRuneAt(text, i, out Rune rune);
            int length = isWhole ? rune.Utf16SequenceLength : 1, code = isWhole ? rune.Value : text[i];
            if (isWhole && IsVisible(rune)) visible.Append(text, i, length);
            else visible.Append(CultureInfo.InvariantCulture, $"U+{code:X4}");
            i += length;
        }
        return visible.ToString();
    }

    private static bool IsVisible(Rune rune) => rune.Value is ' ' or '\t' or '\r' or '\n'
        || Rune.GetUnicodeCategory(rune) is not (UnicodeCategory.Control or UnicodeCategory.Format or UnicodeCategory.SpaceSeparator
            or UnicodeCategory.LineSeparator or UnicodeCategory.ParagraphSeparator);
}
