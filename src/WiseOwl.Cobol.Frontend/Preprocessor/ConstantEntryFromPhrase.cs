// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>
/// ⛔ THE CONSTANT ENTRY THAT SPECIFIES A FROM PHRASE, AS TEXT MANIPULATION SEES IT: the text-words
/// <c>{1 | 01} constant-name-1 CONSTANT [IS GLOBAL] FROM compilation-variable-name-1 .</c> of the general format
/// (§2002:13.9.1; §2014:13.10.1; §2023:13.10.2), recognized in text-words before the parse. Text manipulation reads such
/// an entry twice, and both readings ask this one recognizer:
/// <list type="bullet">
/// <item>STEP 2b substitutes the compilation variable's value into the entry (§2002:7.1, "substitution of compilation-variable
/// values into constant entries"; §2014:7.2; §2023:7.2.1), BEFORE the REPLACE statements of step 3 are applied, so the FROM
/// operand is no longer a text-word REPLACE can match (<see cref="SubstitutedOperands"/>). The binder reads the value in force
/// where the entry stands, which is the value step 2 met in encounter order (<c>ConstantOperandEvaluator.BindConstantFrom</c>).</item>
/// <item>The entry is one of the elements that "shall be syntactically correct in the initial source text and library text"
/// (§2002:7.1; §2014:7.2; §2023:7.2.1), the false path of an IF or EVALUATE directive included
/// (<see cref="FalsePathSyntax"/>), and correct as WRITTEN: a replacing action that would make it so comes too late
/// (<see cref="ReplacedElementSyntax"/>).</item>
/// </list>
/// The level-number and constant-name before CONSTANT are part of the recognition: below COBOL-2002 CONSTANT is no reserved
/// word, and a >>COBOL-WORDS directive may unreserve it, so <c>SUBTRACT CONSTANT FROM X</c> is a statement whose X a REPLACE
/// statement shall still reach.
/// </summary>
internal static class ConstantEntryFromPhrase
{
    /// <summary>One constant entry that specifies a FROM phrase, in the matching text-words it was read from: its first word (the
    /// level-number), the word after FROM (which may be past the last word, when the text ends there), and what is incorrect in
    /// it before that word, null when nothing is.</summary>
    public readonly record struct Entry(int First, int Operand, (string Complaint, int At)? Incorrect);

    /// <summary>The constant entry whose word CONSTANT is <c>words[constantAt]</c>, or null when that word is of no constant entry
    /// that specifies a FROM phrase. <paramref name="words"/> are the matching text-words
    /// (<see cref="TextWordScanner.MatchWords"/>).
    /// <para>An entry whose level-number, constant-name or GLOBAL is not what the format prints is recognized where a sentence
    /// begins with a number or a tag such as <c>:L:</c>: no statement begins so. Its one use is to be refused.</para></summary>
    public static Entry? At(IReadOnlyList<TextWord> words, int constantAt)
    {
        if (constantAt < 1 || !words[constantAt].IsWord("CONSTANT")) return null;
        (string Complaint, int At)? incorrect = null;
        int i = constantAt + 1;
        if (i < words.Count && words[i].IsWord("IS")) i++;
        if (i < words.Count && words[i].IsWord("GLOBAL")) i++;
        else if (i < words.Count && IsColon(words[i]))
        {
            int end = i + 1;
            while (end < words.Count && Adjoins(words, end)) end++;
            incorrect = ($"'{Written(words, i, end)}' is written between CONSTANT and FROM, where only IS GLOBAL may be", i);
            i = end;
        }
        if (i >= words.Count || !words[i].IsWord("FROM")) return null;

        int name = RunStart(words, constantAt);
        if (Begins(words, name))
            return IsNumber(words, name, constantAt)
                ? new Entry(name, i + 1, ("constant-name-1 is not written after the level-number", constantAt)) : null;
        int level = RunStart(words, name);
        bool levelIsOne = name - level == 1 && (words[level].IsWord("1") || words[level].IsWord("01"));
        bool nameIsWord = constantAt - name == 1 && words[name].Kind == TextWordKind.CharacterString;
        if (!levelIsOne || !nameIsWord || incorrect is not null)
        {
            if (!Begins(words, level) || !(IsNumber(words, level, name) || IsColon(words[level]))) return null;
            if (!nameIsWord) incorrect = ($"'{Written(words, name, constantAt)}' is written where constant-name-1 is", name);
            if (!levelIsOne) incorrect = ($"the level-number is written '{Written(words, level, name)}', not 1 or 01", level);
        }
        return new Entry(level, i + 1, incorrect);
    }

    /// <summary>What is not syntactically correct in the constant entry <paramref name="entry"/> as it is written, and the word it
    /// is reported at; null when the entry is correct. <paramref name="textMayGoOn"/> says that the text around
    /// <paramref name="words"/> may hold the rest of an entry they end inside (library text whose COPY statement is followed by
    /// the period, a REPLACE statement within the entry): what the words do not hold is then not judged here.</summary>
    public static (string Complaint, int At)? Incorrect(IReadOnlyList<TextWord> words, Entry entry, bool textMayGoOn)
    {
        if (entry.Incorrect is not null) return entry.Incorrect;
        int operand = entry.Operand;
        if (operand >= words.Count)
            return textMayGoOn ? null : ("FROM is not followed by compilation-variable-name-1", operand - 1);
        if (words[operand].Kind != TextWordKind.CharacterString || !CobolCharacterRepertoire.IsLetteredWordShape(words[operand].Value))
        {
            int end = operand + 1;
            while (IsColon(words[operand]) && end < words.Count && Adjoins(words, end)) end++;
            return ($"FROM is followed by '{Written(words, operand, end)}' where compilation-variable-name-1 is written", operand);
        }
        if (operand + 1 >= words.Count ? textMayGoOn : words[operand + 1].IsSeparatorPeriod) return null;
        return ($"compilation-variable-name-1 '{words[operand].Value}' is not followed by the separator period that ends the entry", operand);
    }

    /// <summary>The general format of the constant entry, in the edition's numbering.</summary>
    public static string FormatCitation(EditionInfo edition) =>
        edition.Cite("§2023:13.10.2", "§2023:13.10.2", y2002: "§2002:13.9.1", y2014: "§2014:13.10.1");

    /// <summary>The first word of the run of words, written with no space between them, that ends before <paramref name="end"/>.</summary>
    private static int RunStart(IReadOnlyList<TextWord> words, int end)
    {
        int start = end - 1;
        while (start > 0 && Adjoins(words, start)) start--;
        return start;
    }

    private static bool Adjoins(IReadOnlyList<TextWord> words, int at) =>
        words[at - 1].End == words[at].Start && !words[at - 1].IsSeparatorPeriod && !words[at].IsSeparatorPeriod;

    /// <summary>Whether <c>words[at]</c> begins a sentence, or the text.</summary>
    private static bool Begins(IReadOnlyList<TextWord> words, int at) => at == 0 || words[at - 1].IsSeparatorPeriod;

    private static bool IsNumber(IReadOnlyList<TextWord> words, int start, int end)
    {
        if (end - start != 1 || words[start].Kind != TextWordKind.CharacterString) return false;
        foreach (char c in words[start].Span)
            if (!char.IsAsciiDigit(c)) return false;
        return true;
    }

    private static bool IsColon(TextWord word) => word.Kind == TextWordKind.Separator && word.Span is ":";

    private static string Written(IReadOnlyList<TextWord> words, int start, int end) =>
        words[start].Source[words[start].Start..words[end - 1].End];

    /// <summary>The offsets in <paramref name="text"/>, the conditionally-processed compilation group, at which step 2b
    /// substituted a compilation variable's value into a constant entry: the start of each FROM operand that is a
    /// character-string. REPLACE (step 3) reads the group after the substitution, so no operand of a REPLACE statement
    /// matches such a word (§2002:7.1 steps 2b and 3; §2014:7.2; §2023:7.2.1). The text a REPLACE statement holds as
    /// pseudo-text is no entry. Empty at an edition without the constant entry (COBOL-85).</summary>
    public static IReadOnlySet<int> SubstitutedOperands(string text, EditionInfo edition)
    {
        if (!edition.HasCompilerDirectives || text.IndexOf("CONSTANT", StringComparison.OrdinalIgnoreCase) < 0) return EmptySet;
        var words = TextWordScanner.MatchWords(text, edition.HasCompilerDirectives);
        HashSet<int>? substituted = null;
        for (int i = 0; i < words.Count; i++)
        {
            if (words[i].Kind == TextWordKind.PseudoTextDelimiter)
            {
                while (++i < words.Count && words[i].Kind != TextWordKind.PseudoTextDelimiter) { }
                continue;
            }
            if (At(words, i) is { Operand: var operand } && operand < words.Count && words[operand].Kind == TextWordKind.CharacterString)
                (substituted ??= []).Add(words[operand].Start);
        }
        return substituted ?? EmptySet;
    }

    private static readonly IReadOnlySet<int> EmptySet = new HashSet<int>();
}
