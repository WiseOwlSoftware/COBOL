// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE ONE LINE-LEVEL ANSWER TO "DOES A COMPILATION UNIT START HERE?" for the text-level directive stage that must
/// know where the first unit begins — the §2023:7.3.10.3 SR1 COBOL-WORDS placement rule ("may be specified only before the
/// first IDENTIFICATION DIVISION within a compilation group"), whose boundary <c>CobolWordsDirectiveProcessor</c> reads
/// and <c>DirectiveSiteProcessor.JudgeFirstUnitPlacement</c> judges against.
/// <para>ISO §2023:11.2.1 prints the division header in BRACKETS — <c>[ IDENTIFICATION DIVISION. ]</c> — so a unit's
/// identification division may begin on its PROGRAM-ID, FUNCTION-ID, CLASS-ID or INTERFACE-ID paragraph with no
/// header line at all (kb/Work PB829). The stages each carried a private copy of this test, and they had
/// drifted: the COBOL-WORDS copy knew only the header, so a directive AFTER a header-less <c>PROGRAM-ID.</c> line
/// was accepted in silence. FACTORY, OBJECT and METHOD-ID are absent on purpose: they open units NESTED in a class
/// definition, which the CLASS-ID line has already started.</para>
/// </summary>
internal static class CompilationUnitStart
{
    /// <summary>True when <paramref name="trimmed"/> (a line with its leading blanks removed) opens a compilation
    /// unit's identification division — the header (or its <c>ID DIVISION</c> abbreviation), or, the header being
    /// optional, the unit's own first paragraph.</summary>
    public static bool IsAt(string trimmed)
    {
        var first = NextWord(trimmed, 0, out int after);
        if (first.IsEmpty) return false;
        if (CobolKeywords.Same(first, "IDENTIFICATION") || CobolKeywords.Same(first, "ID"))   // keywords: the basic letters alone (kb/Work PB4240)
            return CobolKeywords.Same(NextWord(trimmed, after, out _), "DIVISION");   // any run of separator spaces between the words (§2023:8.3.2.1; kb/Work PB6439)
        foreach (string name in UnitParagraphNames)
            if (CobolKeywords.Same(first, name)) return true;   // a whole word, never a prefix: PROGRAM-IDX is a user's name
        return false;
    }

    /// <summary>The text-word of <paramref name="text"/> at or after <paramref name="from"/>: the separator spaces are
    /// skipped, then the run of word characters is returned (empty when none), and <paramref name="after"/> is the index
    /// past it.</summary>
    private static ReadOnlySpan<char> NextWord(string text, int from, out int after)
    {
        int i = from;
        while (i < text.Length && CobolSpace.IsSeparator(text[i])) i++;
        int start = i;
        while (i < text.Length && CobolCharacterRepertoire.IsWordCharacter(text[i])) i++;
        after = i;
        return text.AsSpan(start, i - start);
    }

    /// <summary>The paragraphs that open a compilation unit's identification division when its header is left out
    /// (§2023:11.2.1 General format: program-id-paragraph, function-id-paragraph, class-id-paragraph,
    /// interface-id-paragraph). The one list: <see cref="DivisionCursor"/> reads it too, adding METHOD-ID, which opens a
    /// unit NESTED in a class definition.</summary>
    public static readonly IReadOnlyList<string> UnitParagraphNames = ["PROGRAM-ID", "CLASS-ID", "FUNCTION-ID", "INTERFACE-ID"];

    /// <summary>The 1-based line of the first compilation unit of <paramref name="text"/>, or <see cref="int.MaxValue"/>
    /// when none begins — for a text with NO <c>&gt;&gt;COBOL-WORDS</c> directive left in it, where no synonym can spell a
    /// header and the plain test is exact (a PUSH or POP naming COBOL-WORDS is consumed, and its line blanked, before the
    /// directive stage runs, but its placement is still judged against this boundary).</summary>
    public static int FirstLine(string text)
    {
        int line = 1;
        for (int start = 0; start <= text.Length; line++)
        {
            int end = text.IndexOf('\n', start);
            if (end < 0) end = text.Length;
            if (IsAt(text[start..end].TrimSpacesStart())) return line;
            start = end + 1;
        }
        return int.MaxValue;
    }

    /// <summary>The same question asked of the line AS THE GROUP'S OWN DIRECTIVES READ IT (kb/Work PB1373): after
    /// <c>&gt;&gt;COBOL-WORDS EQUATE "IDENTIFICATION" WITH "IDENT"</c> (or SUBSTITUTE), <c>IDENT DIVISION.</c> IS the
    /// identification division header — §2023:7.3.10.4 GR2 lets the equated word be "used in any syntax requiring the use of"
    /// the reserved word — so the first two words of the line are read through the <paramref name="words"/> synonyms
    /// before the test. Only the leading words can make the line a unit start, and only a SYNONYM can change one (a
    /// de-reserved spelling stays a unit start here: the line is then an error of its own, and the wrong answer costs
    /// that program one more diagnostic, never a legal program its source).</summary>
    public static bool IsAt(string trimmed, CobolWordsMap words)
    {
        if (IsAt(trimmed)) return true;
        if (words.Synonyms.Count == 0) return false;
        var read = new System.Text.StringBuilder(trimmed.Length);
        int i = 0;
        for (int word = 0; word < 2 && i < trimmed.Length; word++)
        {
            int start = i;
            while (i < trimmed.Length && CobolCharacterRepertoire.IsWordCharacter(trimmed[i])) i++;
            string written = trimmed[start..i];
            read.Append(written.Length > 0 && words.Synonyms.TryGetValue(written, out string? canonical) ? canonical : written);
            int gap = i;
            while (i < trimmed.Length && CobolSpace.IsSeparator(trimmed[i])) i++;
            read.Append(trimmed, gap, i - gap);
        }
        read.Append(trimmed, i, trimmed.Length - i);
        return IsAt(read.ToString());
    }
}
