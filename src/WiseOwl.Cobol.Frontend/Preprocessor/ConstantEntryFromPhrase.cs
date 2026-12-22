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
/// (<see cref="FalsePathSyntax"/>).</item>
/// </list>
/// The level-number and constant-name before CONSTANT are part of the recognition: below COBOL-2002 CONSTANT is no reserved
/// word, and a >>COBOL-WORDS directive may unreserve it, so <c>SUBTRACT CONSTANT FROM X</c> is a statement whose X a REPLACE
/// statement shall still reach.
/// </summary>
internal static class ConstantEntryFromPhrase
{
    /// <summary>The index in <paramref name="words"/> (the matching text-words, <see cref="TextWordScanner.MatchWords"/>) of the
    /// word written where compilation-variable-name-1 stands — the word after FROM, whatever it is — when
    /// <c>words[constantAt]</c> is the CONSTANT of a constant entry that specifies a FROM phrase; else -1. The index may equal
    /// <c>words.Count</c> when the text ends after FROM.</summary>
    public static int OperandIndex(IReadOnlyList<TextWord> words, int constantAt)
    {
        if (constantAt < 2 || !words[constantAt].IsWord("CONSTANT")) return -1;
        var level = words[constantAt - 2];
        if (level.Kind != TextWordKind.CharacterString || !(level.IsWord("1") || level.IsWord("01"))
            || words[constantAt - 1].Kind != TextWordKind.CharacterString) return -1;
        int i = constantAt + 1;
        if (i < words.Count && words[i].IsWord("IS")) i++;
        if (i < words.Count && words[i].IsWord("GLOBAL")) i++;
        return i < words.Count && words[i].IsWord("FROM") ? i + 1 : -1;
    }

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
            int operand = OperandIndex(words, i);
            if (operand >= 0 && operand < words.Count && words[operand].Kind == TextWordKind.CharacterString)
                (substituted ??= []).Add(words[operand].Start);
        }
        return substituted ?? EmptySet;
    }

    private static readonly IReadOnlySet<int> EmptySet = new HashSet<int>();
}
