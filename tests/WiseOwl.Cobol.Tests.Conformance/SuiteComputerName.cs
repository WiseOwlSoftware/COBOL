// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The conformance suite's computer-name placeholder (DESIGN-conformance-suite.md §3.3): a portable test writes its
/// computer-name as <see cref="Placeholder"/>, and a runner stages the test's source with every whole word
/// <see cref="Placeholder"/> of its program text replaced by the computer-name the compiler's adapter declares
/// (<c>computer-name</c>, §5). The rule exists in two languages by nature: <c>cobol_source.substitute_computer_name</c>,
/// which <c>run.py</c>'s <c>stage</c> calls, and this class, which <see cref="ConformanceSuiteRunner"/>'s <c>Stage</c>
/// calls. <see cref="ConformanceSuiteRunnerDriftTests"/> holds both to the one shared fixture
/// (<c>conformance-suite/harness/computer-name-fixture.json</c>), and the runner-drift replay holds that <c>run.py</c>
/// stages every test's source as this class does (<see cref="RunnerReplay"/>).
/// </summary>
internal static partial class SuiteComputerName
{
    /// <summary>The word a portable test writes for its computer-name.</summary>
    internal const string Placeholder = "SUITE-COMPUTER";

    private const int SequenceArea = 6;    // the fixed form's columns 1-6; the indicator is column 7
    private const int FixedTextEnd = 72;   // margin R
    private const int FixedAreaWidth = FixedTextEnd - SequenceArea - 1;

    /// <summary><paramref name="text"/> (a test's source, starting in <paramref name="sourceFormat"/>, <c>fixed</c> or
    /// <c>free</c>) with every whole word <see cref="Placeholder"/> of its program text replaced by <paramref name="name"/>.
    /// Comment lines, floating comments and literals are left alone; the fixed form's sequence number area, indicator
    /// area and the columns past margin R are kept, a continued literal stays open across its continuation line, and a
    /// SOURCE FORMAT directive switches the form of the lines after it. A line holding no placeholder is kept as it is,
    /// and a <paramref name="name"/> that is the placeholder (in any case) returns <paramref name="text"/> itself.</summary>
    /// <exception cref="ArgumentException">A fixed-form line whose program text the longer name would carry past
    /// margin R: moving text across it changes the program.</exception>
    internal static string Substitute(string text, string sourceFormat, string name)
    {
        if (string.Equals(name, Placeholder, StringComparison.OrdinalIgnoreCase))
            return text;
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
                (string replaced, quote) = ReplacePlaceholder(area, quote, name);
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
                            $"line {index + 1}: the computer-name {name} carries program text past column {FixedTextEnd}, margin R");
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
                (string replaced, _) = ReplacePlaceholder(body, null, name);
                quote = null;
                output.Add(replaced == body ? raw : replaced + ending);
            }
        }
        return string.Join('\n', output);
    }

    /// <summary><paramref name="code"/> with every whole word <see cref="Placeholder"/> outside a literal and before a
    /// floating comment replaced by <paramref name="name"/>, and the quote still open at its end
    /// (<paramref name="quote"/>: the literal open when it begins). A word is a maximal run of the basic letters, digits,
    /// hyphen and underscore, matched without regard to case.</summary>
    private static (string Code, char? Quote) ReplacePlaceholder(string code, char? quote, string name)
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
            if (ch is '"' or '\'')
            {
                quote = ch;
                output.Append(ch);
                i++;
                continue;
            }
            if (string.CompareOrdinal(code, i, "*>", 0, 2) == 0)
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
                output.Append(string.Equals(word, Placeholder, StringComparison.OrdinalIgnoreCase) ? name : word);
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
