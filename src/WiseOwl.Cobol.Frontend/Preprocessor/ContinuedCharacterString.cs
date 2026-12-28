// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>What a fixed-form line break divides, where the continuation line carries the fixed continuation indicator and the
/// break stands outside the content of a literal.</summary>
internal enum BrokenElement
{
    /// <summary>Nothing: the break stands between two character-strings or separators.</summary>
    None,

    /// <summary>A COBOL word, a special-character word (<c>**</c>, <c>&gt;=</c>) included.</summary>
    CobolWord,

    /// <summary>A numeric literal.</summary>
    NumericLiteral,

    /// <summary>A PICTURE character-string.</summary>
    PictureString,

    /// <summary>The opening delimiter of a literal that is more than a quotation symbol (<c>X"</c>, <c>NX"</c>), a
    /// multiple-character separator (§2023:8.3.5 SR5).</summary>
    OpeningDelimiter,
}

/// <summary>
/// The one reading of what a hyphen continuation breaks. The editions let different elements be broken across lines: "A COBOL
/// word, literal, or picture character-string may be broken" at 2002 (§2002:6.2.4) and at 2014 (§2014:6.3.4); at 2023 only an
/// alphanumeric, a boolean or a national literal (§2023:6.3.5); and at each of the three "All characters composing any
/// multiple-character separator or multiple-character indicator shall be specified on the same line". So the question is which
/// element the break stands in, and the two characters beside the break do not answer it: <c>X</c> before <c>(4)</c> is the
/// middle of a PICTURE character-string and the end of a subscripted name. This reads the joined text from the start of a line,
/// with the words before it that say whether a PICTURE character-string begins.
/// </summary>
internal static class ContinuedCharacterString
{
    /// <summary>The special-character words of more than one character that are no separator and no indicator
    /// (§2023:8.3.2.4.2).</summary>
    private static readonly string[] MultipleCharacterWords = ["**", ">=", "<=", "<>"];

    /// <summary>The multiple-character separators and indicators that hold no letter. Their own checks refuse a break in one
    /// (<see cref="ReferenceFormatDiagnostics.OnSplitSeparator"/>, <see cref="ReferenceFormatDiagnostics.OnSplitFloatingIndicator"/>).</summary>
    private static readonly string[] MultipleCharacterMarks = ["==", "::", CobolSourceText.CommentIndicator, CompilerDirectiveLine.Indicator];

    /// <summary>How far a joined text is read: the elements before <paramref name="At"/> are complete whatever is appended to the text, and
    /// <paramref name="Word"/> and <paramref name="WordBefore"/> are the last two of them if they are words, the later one first.</summary>
    public readonly record struct Reading(int At, string? Word, string? WordBefore);

    /// <summary>The characters after an element that its reading can look at (<see cref="NumericLiteralEnd"/>: an exponent's E, its sign and its first digit).</summary>
    private const int LookAhead = 4;

    /// <summary>What the break at <paramref name="seam"/> of <paramref name="text"/> divides, and that element's text.
    /// <paramref name="text"/> is the joined program text from where <paramref name="read"/> stands on, begun at a line that is outside any literal; the reading goes on
    /// to the last element that the next break cannot change.</summary>
    public static (BrokenElement Element, string Text) At(string text, int seam, ref Reading read)
    {
        string word = read.Word ?? "", wordBefore = read.WordBefore ?? "";   // the last two words read; empty after anything else
        int at = 0, begun = read.At;
        while (at < seam)
        {
            if (text[at] == ' ' || IsSpacedPunctuation(text, at)) { at++; continue; }
            var (element, end) = Read(text, at, word, wordBefore);
            if (element == BrokenElement.OpeningDelimiter)
            {
                if (seam < end) return (element, text[at..end]);
                end = CobolSourceText.LiteralEnd(text, end - 1);
            }
            if (seam < end) return element is BrokenElement.None or BrokenElement.OpeningDelimiter ? default : (element, text[at..end]);
            (wordBefore, word) = element == BrokenElement.CobolWord ? (word, text[at..end]) : ("", "");
            at = end;
            if (at + LookAhead <= seam) read = new Reading(begun + at, word, wordBefore);
        }
        return default;
    }

    /// <summary>The element that begins at <paramref name="at"/> and where it ends. A literal is answered by its opening delimiter,
    /// and a separator or a one-character operator as <see cref="BrokenElement.None"/>.</summary>
    private static (BrokenElement Element, int End) Read(string text, int at, string word, string wordBefore)
    {
        if (BeginsPictureString(word, wordBefore) && text.AsSpan(at, WordEnd(text, at) - at) is var next
            && !Is(next, "IS") && !Is(next, "SYMBOL"))   // PICTURE IS; CURRENCY SIGN ... PICTURE SYMBOL
            return (BrokenElement.PictureString, PictureStringEnd(text, at));
        if (CobolSourceText.TryOpeningDelimiterAt(text, at, out var opening)) return (BrokenElement.OpeningDelimiter, at + opening.PrefixLength + 1);
        int number = NumericLiteralEnd(text, at), wordEnd = WordEnd(text, at);
        if (number > at && number >= wordEnd) return (BrokenElement.NumericLiteral, number);
        if (wordEnd > at && text[at] != '-') return (BrokenElement.CobolWord, wordEnd);
        if (Starting(MultipleCharacterMarks, text, at) is { } mark) return (BrokenElement.None, at + mark.Length);
        if (Starting(MultipleCharacterWords, text, at) is { } special) return (BrokenElement.CobolWord, at + special.Length);
        return (BrokenElement.None, at + 1);
    }

    /// <summary>Whether a PICTURE character-string follows: the word PICTURE or PIC, or is after one (§2023:13.18.40.2).</summary>
    private static bool BeginsPictureString(string word, string wordBefore)
        => IsPictureWord(word) || Is(word, "IS") && IsPictureWord(wordBefore);

    private static bool IsPictureWord(string word) => Is(word, "PIC") || Is(word, "PICTURE");

    private static bool Is(ReadOnlySpan<char> word, string name) => word.Equals(name, StringComparison.OrdinalIgnoreCase);

    private static string? Starting(string[] tokens, string text, int at)
        => Array.Find(tokens, t => string.CompareOrdinal(text, at, t, 0, t.Length) == 0);

    /// <summary>Whether a separator comma, semicolon or period stands at <paramref name="at"/>: a space or the end of the text
    /// follows it (§2023:8.3.5 SR2, §2023:8.3.5 SR3).</summary>
    private static bool IsSpacedPunctuation(string text, int at)
        => text[at] is ',' or ';' or '.' && (at + 1 == text.Length || text[at + 1] == ' ');

    private static int PictureStringEnd(string text, int at)
    {
        while (at < text.Length && text[at] != ' ' && !IsSpacedPunctuation(text, at)) at++;
        return at;
    }

    private static int WordEnd(string text, int at)
    {
        while (at < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[at])) at++;
        return at;
    }

    /// <summary>The end of the numeric literal that begins at <paramref name="at"/> (§2023:8.3.3.3.2, and with an exponent
    /// §2023:8.3.3.3.3), or <paramref name="at"/> when none does. The significand of a floating-point literal "shall include a decimal
    /// point", so digits and an E without one are a word. A sign beside a digit is the literal's: an operator is followed by a space
    /// (§2023:8.7.1).</summary>
    private static int NumericLiteralEnd(string text, int at)
    {
        int first = text[at] is '+' or '-' ? at + 1 : at;
        int end = DigitsEnd(text, first);
        bool point = false;
        if (end + 1 < text.Length && text[end] is '.' or ',' && DigitsEnd(text, end + 1) is var fraction && fraction > end + 1)
            (end, point) = (fraction, true);
        if (end == first) return at;
        if (point && end < text.Length && text[end] is 'E' or 'e')
        {
            int digits = end + 1 < text.Length && text[end + 1] is '+' or '-' ? end + 2 : end + 1;
            if (DigitsEnd(text, digits) is var exponent && exponent > digits) end = exponent;
        }
        return end;
    }

    private static int DigitsEnd(string text, int at)
    {
        while (at < text.Length && char.IsAsciiDigit(text[at])) at++;
        return at;
    }
}
