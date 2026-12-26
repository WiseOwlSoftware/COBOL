// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// The names only the implementor gives, as a portable test writes them (DESIGN-conformance-suite.md §3.3): a test writes a
/// placeholder (<see cref="Placeholders"/>), and a runner stages the test's source with every whole word of its program text
/// that is one replaced by the name the compiler's adapter supplies (<c>implementor-names</c>, §5). The table and what each
/// name promises stand in <c>harness/implementor_names.py</c>. The rule exists in two languages by nature:
/// <c>implementor_names.substitute</c>, which <c>run.py</c>'s <c>stage</c> calls, and this class, which
/// <see cref="SuiteSource"/>, the one reader of a test's program, calls. The harness's self-test and <c>SuiteImplementorNamesTests</c>
/// hold both to the one shared fixture (<c>conformance-suite/harness/implementor-names-fixture.json</c>).
/// </summary>
internal static partial class SuiteImplementorNames
{
    /// <summary>The words a portable test writes for names of the implementor's (<c>implementor_names.PLACEHOLDERS</c>).</summary>
    internal static IReadOnlySet<string> Placeholders { get; } = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
    {
        "SUITE-COMPUTER", "SUITE-SWITCH", "SUITE-SWITCH-2", "SUITE-FEATURE", "SUITE-DISPLAY-DEVICE", "SUITE-ACCEPT-DEVICE",
        "SUITE-LOCALE", "SUITE-LOCALE-2", "SUITE-OTHER-LC-TIME", "SUITE-OTHER-LC-COLLATE", "SUITE-OTHER-LC-CTYPE",
        "SUITE-OTHER-LC-MONETARY", "SUITE-OTHER-LC-MONETARY-SIGN", "SUITE-OTHER-LC-MONETARY-GROUP",
        "SUITE-LOCALE-CURRENCY", "SUITE-WIDER-LC-CTYPE", "SUITE-DISTINCT-LC-NUMERIC", "SUITE-LOCALE-NAME", "SUITE-LOCALE-MISSING",
        "SUITE-LOCALE-INCOMPLETE", "SUITE-ORDER-TABLE",
        "SUITE-ORDER-TABLE-MISSING", "SUITE-OTHER-ORDER-TABLE",
        "SUITE-RECORD-DELIMITER", "SUITE-ENTRY-CONVENTION", "SUITE-SEND-FEATURE", "SUITE-LONGER-LC-TIME",
        "SUITE-PARTIAL-LC-COLLATE", "SUITE-LOCALE-NATIONAL", "SUITE-ORDER-TABLE-NATIONAL",
        "SUITE-CODE-NAME", "SUITE-LABEL-ITEM", "SUITE-LABEL-ITEM-2",
    };

    /// <summary>The format of a declared file that is no COBOL text: no comment, literal or area, so every whole word that is a placeholder is
    /// replaced (<c>implementor_names.DATA</c>).</summary>
    internal const string Data = "data";

    private const int SequenceArea = 6;    // the fixed form's columns 1-6; the indicator is column 7
    private const int FixedTextEnd = 72;   // margin R
    private const int FixedAreaWidth = FixedTextEnd - SequenceArea - 1;

    /// <summary><paramref name="text"/> (a test's source, starting in <paramref name="sourceFormat"/>, <c>fixed</c> or
    /// <c>free</c>) with every whole word of its program text that is a placeholder replaced by the value
    /// <paramref name="names"/> gives it. Comment lines, floating comments and literals are left alone; the fixed form's
    /// sequence number area, indicator area and the columns past margin R are kept, a continued literal stays open across its
    /// continuation line, and a SOURCE FORMAT directive switches the form of the lines after it. A line whose program text does
    /// not change is kept as it is. A text of format <see cref="Data"/> has none of these parts.</summary>
    /// <exception cref="ArgumentException">A placeholder without a value, or a fixed-form line whose program text the longer
    /// name would carry past margin R: moving text across it changes the program.</exception>
    internal static string Substitute(string text, string sourceFormat, IReadOnlyDictionary<string, string> names)
    {
        if (sourceFormat == Data)
            return Replace(text, null, names, data: true).Code;
        string format = sourceFormat;
        char? quote = null;
        string[] lines = text.Split('\n');
        var output = new List<string>(lines.Length);
        for (int index = 0; index < lines.Length; index++)
        {
            string raw = lines[index];
            string body = raw.TrimEnd('\r');
            string ending = raw[body.Length..];
            string directiveText = format == "fixed" ? Slice(body, SequenceArea + 1, FixedTextEnd) : body;
            Match directive = SourceFormatDirective().Match(directiveText.Trim());
            if (directive.Success)
            {
                format = directive.Groups[1].Value.ToLowerInvariant();
                quote = null;
                output.Add(raw);
                continue;
            }
            if (format == "fixed")
            {
                char indicator = body.Length > SequenceArea ? body[SequenceArea] : ' ';
                if (indicator is '*' or '/')
                {
                    output.Add(raw);
                    continue;
                }
                string area = Slice(body, SequenceArea + 1, FixedTextEnd), tail = Slice(body, FixedTextEnd, body.Length);
                string lead = "";
                if (indicator == '-')
                {
                    int start = area.Length - area.TrimStart().Length;
                    if (quote is { } open && start < area.Length && area[start] == open)
                    {
                        start++;   // a continued literal resumes after its continuation quote, as read_lines reads it
                        lead = area[..start];
                        area = area[start..];
                    }
                }
                else
                {
                    quote = null;
                }
                (string replaced, quote) = Replace(area, quote, names);
                if (replaced == area)
                {
                    output.Add(raw);
                    continue;
                }
                replaced = lead + replaced;
                if (replaced.Length > FixedAreaWidth)
                {
                    if (replaced[FixedAreaWidth..].Trim().Length > 0)
                        throw new ArgumentException(
                            $"line {index + 1}: the name the adapter supplies carries program text past column {FixedTextEnd}, margin R");
                    replaced = replaced[..FixedAreaWidth];
                }
                else if (tail.Length > 0)
                {
                    replaced = replaced.PadRight(FixedAreaWidth);
                }
                output.Add(body[..(SequenceArea + 1)] + replaced + tail + ending);
            }
            else
            {
                if (body.TrimStart().StartsWith("*>", StringComparison.Ordinal))
                {
                    output.Add(raw);
                    continue;
                }
                (string replaced, _) = Replace(body, null, names);
                quote = null;
                output.Add(replaced == body ? raw : replaced + ending);
            }
        }
        return string.Join('\n', output);
    }

    /// <summary><paramref name="code"/> with every whole word that is a placeholder, outside a literal and before a floating
    /// comment, replaced by its value, and the quote still open at its end (<paramref name="quote"/>: the literal open when it
    /// begins). A word is a maximal run of the basic letters, digits, hyphen and underscore, matched without regard to case; a
    /// value that is the placeholder keeps the word as the test writes it. In <paramref name="data"/> a quote and a comment's <c>*&gt;</c> are
    /// ordinary characters.</summary>
    private static (string Code, char? Quote) Replace(string code, char? quote, IReadOnlyDictionary<string, string> names, bool data = false)
    {
        var output = new StringBuilder(code.Length);
        int i = 0;
        while (i < code.Length)
        {
            char ch = code[i];
            if (quote is { } open)
            {
                output.Append(ch);
                if (ch == open)
                {
                    if (i + 1 < code.Length && code[i + 1] == open)
                    {
                        output.Append(code[i + 1]);
                        i += 2;
                        continue;
                    }
                    quote = null;
                }
                i++;
                continue;
            }
            if (!data && (ch is '"' or '\''))
            {
                quote = ch;
                output.Append(ch);
                i++;
                continue;
            }
            if (!data && string.CompareOrdinal(code, i, "*>", 0, 2) == 0)
            {
                output.Append(code, i, code.Length - i);
                break;
            }
            if (IsWordCharacter(ch))
            {
                int j = i;
                while (j < code.Length && IsWordCharacter(code[j]))
                    j++;
                string word = code[i..j];
                if (Placeholders.Contains(word))
                {
                    if (!names.TryGetValue(word.ToUpperInvariant(), out string? value))
                        throw new ArgumentException($"the adapter supplies no name for {word}");
                    if (!string.Equals(word, value, StringComparison.OrdinalIgnoreCase))
                        word = value;
                }
                output.Append(word);
                i = j;
                continue;
            }
            output.Append(ch);
            i++;
        }
        return (output.ToString(), quote);
    }

    private static bool IsWordCharacter(char ch) => char.IsAsciiLetterOrDigit(ch) || ch is '-' or '_';

    /// <summary>Python's <c>s[start:end]</c>: the characters from <paramref name="start"/> to <paramref name="end"/>,
    /// clipped to the string.</summary>
    private static string Slice(string s, int start, int end) =>
        start >= s.Length ? "" : s[start..Math.Min(end, s.Length)];

    [GeneratedRegex(@"^>>\s*SOURCE(?:\s+FORMAT)?(?:\s+IS)?\s+(FIXED|FREE)\b", RegexOptions.IgnoreCase | RegexOptions.CultureInvariant)]
    private static partial Regex SourceFormatDirective();
}
