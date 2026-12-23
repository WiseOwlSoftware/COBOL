// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE WORDS A DIRECTIVE'S GENERAL FORMAT WRITES BESIDE ITS OPERANDS — <c>OTHER</c>, <c>THROUGH</c> and <c>THRU</c> of
/// <c>&gt;&gt;WHEN</c> (§2023:7.3.13.2), <c>AS</c>, <c>OFF</c>, <c>PARAMETER</c> and <c>OVERRIDE</c> of <c>&gt;&gt;DEFINE</c> (§2023:7.3.11.2) — found
/// among the text-words of the operand. A space is one separator of several: the parentheses are separators too, and the space
/// beside one is optional (§2023:8.3.5 SR4, SR8, SR9), so <c>&gt;&gt;WHEN (1)THRU(5)</c> writes the words
/// <c>&gt;&gt;WHEN (1) THRU (5)</c> writes. What separates two words is therefore asked of the one text-word scanner
/// (<see cref="TextWordScanner"/>), never of a space test at the phrase's own site. A literal ends the word before it there
/// too; the space it lacks is <see cref="InitialTextLiterals.OfDirectiveLine"/>'s to report.
/// </summary>
internal static class DirectivePhrase
{
    /// <summary>Whether <paramref name="operand"/> begins with the word <paramref name="word"/>; <paramref name="rest"/> is what
    /// follows it.</summary>
    public static bool Begins(string operand, string word, out string rest)
    {
        rest = "";
        int pos = 0;
        if (!TextWordScanner.TryNext(operand, ref pos, out var first, directiveLines: false) || !first.IsWord(word)) return false;
        rest = operand[pos..].TrimSpaces();
        return true;
    }

    /// <summary>Whether <paramref name="operand"/> ends with the word <paramref name="word"/>; <paramref name="before"/> is what
    /// precedes it.</summary>
    public static bool Ends(string operand, string word, out string before)
    {
        before = "";
        if (Words(operand) is not [.., var last] || !last.IsWord(word)) return false;
        before = operand[..last.Start].TrimSpaces();
        return true;
    }

    /// <summary>Split <paramref name="operand"/> at the first of <paramref name="words"/> that stands outside parentheses: the
    /// text on each side of it, or the whole operand and null when none is written.</summary>
    public static (string Before, string? After) SplitAt(string operand, params ReadOnlySpan<string> words)
    {
        int depth = 0;
        foreach (var w in Words(operand))
        {
            if (IsParenthesis(w)) depth += w.Span[0] == '(' ? 1 : -1;
            if (depth != 0) continue;
            foreach (string word in words)
                if (w.IsWord(word)) return (operand[..w.Start].TrimSpaces(), operand[w.End..].TrimSpaces());
        }
        return (operand.TrimSpaces(), null);
    }

    /// <summary>The first word of <paramref name="operand"/>, as far as a space, a parenthesis or a literal, and what follows it.
    /// Characters no COBOL word holds stay in it (<c>A&amp;B</c>), so the caller's word rule names the whole of what was
    /// written.</summary>
    public static (string Word, string After) TakeWord(string operand)
    {
        var words = Words(operand);
        if (words.Count == 0) return ("", "");
        int count = 1;
        if (GoesOn(words[0]))
            while (count < words.Count && words[count].Start == words[count - 1].End && GoesOn(words[count])) count++;
        int end = words[count - 1].End;
        return (operand[words[0].Start..end], operand[end..].TrimSpaces());
    }

    private static List<TextWord> Words(string operand) => TextWordScanner.Scan(operand, directiveLines: false);

    private static bool GoesOn(in TextWord word) => word.Kind != TextWordKind.Literal && !IsParenthesis(word);

    private static bool IsParenthesis(in TextWord word) => word.Kind == TextWordKind.Separator && word.Span[0] is '(' or ')';
}
