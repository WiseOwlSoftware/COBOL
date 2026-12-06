// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE ONE SPELLING OF A QUOTED C# CHARACTER OR STRING LITERAL in generated code (kb/Work PB6839; DESIGN-backend-abstraction.md §3.2): a
/// text that is escaped so that no control character, no unassigned or line-separating code point and no unpaired surrogate reaches the
/// generated source raw (a raw NUL in emitted C# is the DEVLOG 788/790 hazard), and so that the generated C# is byte-for-byte the text the
/// emitters have always produced. The lowering assembly references no Roslyn package, so the rule that
/// <c>Microsoft.CodeAnalysis.CSharp.SymbolDisplay.FormatLiteral(value, quote: true)</c> implements is stated here, and
/// <c>CSharpLiteralDriftTests</c> holds the two equal over every UTF-16 code unit, every surrogate pair shape and the oracle population's
/// literals.
/// <para>The rule: a character is written as itself unless it is a backslash or the quote that delimits the literal (a backslash before
/// it), one of the characters C# has a letter escape for (<c>\0 \a \b \f \n \r \t \v</c>), or a character that is not printable (a
/// control, an unassigned, a line or paragraph separator, or an unpaired surrogate), which is <c>\u</c> and four lower-case hexadecimal
/// digits. A well-formed surrogate pair is written as the two characters it is, or, when its code point is not printable, <c>\U</c> and
/// eight lower-case hexadecimal digits.</para>
/// </summary>
internal static class CSharpLiteral
{
    /// <summary>The C# string literal for <paramref name="value"/>: with its delimiting quotes when <paramref name="quote"/>, else the
    /// escaped text alone.</summary>
    public static string Format(string value, bool quote)
    {
        var sb = new StringBuilder(value.Length + 2);
        if (quote) sb.Append('"');
        for (int i = 0; i < value.Length; i++)
        {
            char c = value[i];
            if (char.IsSurrogate(c))
            {
                // A surrogate pair is one code point, written as itself when it is printable and as \U and eight digits when it is not (an
                // unassigned one); a surrogate with no partner is escaped as a code unit.
                if (char.IsHighSurrogate(c) && i + 1 < value.Length && char.IsLowSurrogate(value[i + 1]))
                {
                    int codePoint = char.ConvertToUtf32(c, value[i + 1]);
                    if (IsPrintable(CharUnicodeInfo.GetUnicodeCategory(codePoint))) sb.Append(c).Append(value[i + 1]);
                    else sb.Append("\\U").Append(codePoint.ToString("x8", CultureInfo.InvariantCulture));
                    i++;
                    continue;
                }
                AppendUnicodeEscape(sb, c);
                continue;
            }
            if (quote && c == '"') sb.Append("\\\"");
            else AppendCharacter(sb, c);
        }
        if (quote) sb.Append('"');
        return sb.ToString();
    }

    /// <summary>The C# character literal for <paramref name="value"/>: with its delimiting apostrophes when <paramref name="quote"/>, else
    /// the escaped character alone.</summary>
    public static string Format(char value, bool quote)
    {
        var sb = new StringBuilder(8);
        if (quote) sb.Append('\'');
        if (quote && value == '\'') sb.Append("\\'");
        else AppendCharacter(sb, value);
        if (quote) sb.Append('\'');
        return sb.ToString();
    }

    private static void AppendCharacter(StringBuilder sb, char c)
    {
        switch (c)
        {
            case '\\': sb.Append("\\\\"); break;
            case '\0': sb.Append("\\0"); break;
            case '\a': sb.Append("\\a"); break;
            case '\b': sb.Append("\\b"); break;
            case '\f': sb.Append("\\f"); break;
            case '\n': sb.Append("\\n"); break;
            case '\r': sb.Append("\\r"); break;
            case '\t': sb.Append("\\t"); break;
            case '\v': sb.Append("\\v"); break;
            default:
                if (IsPrintable(c)) sb.Append(c);
                else AppendUnicodeEscape(sb, c);
                break;
        }
    }

    private static void AppendUnicodeEscape(StringBuilder sb, char c) =>
        sb.Append("\\u").Append(((int)c).ToString("x4", CultureInfo.InvariantCulture));

    private static bool IsPrintable(char c) => IsPrintable(CharUnicodeInfo.GetUnicodeCategory(c));

    private static bool IsPrintable(UnicodeCategory category) => category switch
    {
        UnicodeCategory.Control or UnicodeCategory.OtherNotAssigned or UnicodeCategory.ParagraphSeparator
            or UnicodeCategory.LineSeparator or UnicodeCategory.Surrogate => false,
        _ => true,
    };
}
