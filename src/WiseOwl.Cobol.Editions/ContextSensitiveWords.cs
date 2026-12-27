// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Editions;

/// <summary>One ISO §2023:8.10 context-sensitive word: the word, the language construct or context that reserves it, and
/// the first edition it is a keyword. "If a context-sensitive word is used where the context-sensitive word is
/// permitted in the general format, the word is treated as a keyword; otherwise it is treated as a user-defined word"
/// (§2023:8.10), so unlike a §2023:8.9 reserved word this never bars a user-defined name on its own.</summary>
/// <param name="Word">The word, uppercase.</param>
/// <param name="Context">The §2023:8.10 table's second column: the construct the word is a keyword in.</param>
/// <param name="Introduced">The first edition (2002, 2014 or 2023) whose general formats print the word as a keyword:
/// the edition of its first §2023:8.10 listing, from the 2002 list and Annex E.3.3 item 13 of the 2023
/// standard (as <c>scripts/gen-reserved-words.ps1</c> derives it). A diagnostic names the word as expected only from this
/// edition on (<see cref="ReservedWords.AdmitsAsKeyword"/>); before it §2023:8.3.2.1 1) makes the word a user-defined one.</param>
public sealed record ContextSensitiveWordEntry(string Word, string Context, int Introduced);

/// <summary>
/// The generated ISO §2023:8.10 context-sensitive word table (the partial half is
/// <c>ContextSensitiveWords.Table.cs</c>, emitted by <c>scripts/gen-reserved-words.ps1</c> straight from the
/// spec section; <c>tests/version-matrix/context-sensitive-words.json</c> is the same data and
/// <c>ContextSensitiveWordsDriftTests</c> asserts the three agree).
/// <para><b>Why the compiler needs this population and not just the lexer's</b>. §2023:7.3.10.3 SR3
/// admits "a reserved word, a context-sensitive word, or an intrinsic function name" as the existing word of a
/// <c>&gt;&gt;COBOL-WORDS</c> directive, and SR4 bars all three as the NEW word. The category test does not answer
/// "context-sensitive?" from the lexer vocabulary, which knows only the context words this compiler happens to
/// tokenize, that would reject a legal <c>&gt;&gt;COBOL-WORDS EQUATE "HEX" WITH …</c> outright (COBOL1623), and
/// with it every §15 phrase word, SET-statement locale category and ALPHABET coded-set name that arrives as a
/// bare IDENTIFIER. §2023:8.10's own NOTE points the other way: "Words can be added or deleted from this list for a
/// specific compilation group by use of the COBOL-WORDS directive."</para>
/// <para>The table is the 2023 transcription, the population the directive speaks about (the directive is a COBOL-2023
/// introduction, <c>cobol-words-directive-2023</c>; §2023:7.3.10, Annex E.3.3 item 12); each row's
/// <see cref="ContextSensitiveWordEntry.Introduced"/> is asked only by the diagnostics that name the words expected at a
/// refused token.</para>
/// </summary>
public static partial class ContextSensitiveWords
{
    private static Dictionary<string, ContextSensitiveWordEntry>? _byWord;

    private static Dictionary<string, ContextSensitiveWordEntry> ByWord =>
        _byWord ??= Entries.ToDictionary(e => e.Word, CobolNames.Comparer);

    /// <summary>The §2023:8.10 row for <paramref name="word"/> (case-insensitive), or null when the word is not a
    /// context-sensitive word.</summary>
    public static ContextSensitiveWordEntry? Find(string word) => ByWord.GetValueOrDefault(word);

    /// <summary>The §2023:8.10 row for <paramref name="word"/> when the list of <paramref name="edition"/> holds it (§2002:8.10,
    /// §2014:8.10, §2023:8.10), or null: COBOL-85 has no context-sensitive word, and BACKWARD is one from COBOL-2023 only.</summary>
    public static ContextSensitiveWordEntry? FindAt(string word, EditionInfo edition) =>
        Find(word) is { } entry && edition.Year >= entry.Introduced ? entry : null;

    /// <summary>True when <paramref name="word"/> is an ISO §2023:8.10 context-sensitive word.</summary>
    public static bool Contains(string word) => ByWord.ContainsKey(word);
}
