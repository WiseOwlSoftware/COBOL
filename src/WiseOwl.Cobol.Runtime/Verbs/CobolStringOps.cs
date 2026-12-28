// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Verbs;

/// <summary>
/// The STRING (ISO/IEC 1989:2023 §2023:14.9.43) and UNSTRING (§2023:14.9.48) runtime kernels over the typed-native string
/// substrate: values come in and go out as .NET <see cref="string"/>s; the POINTER item travels as a 1-based
/// <c>ref long</c>. One <see cref="StringTransfer"/> call per STRING sending operand, each writing the one working image the
/// statement holds, or a transfer of the receiver's own storage (<see cref="Control.StorageCell.StringTransfer"/>, <see cref="Control.TextViews.StringTransfer"/>) where its characters stand there; one
/// <see cref="UnstringExtract"/> call per UNSTRING receiving area (plus one <see cref="UnstringSkipRun"/> after its
/// INTO store when the statement has an ALL delimiter): the emitter unrolls the operand lists and stores the
/// receivers back through the compiler's established store paths.
/// </summary>
[GeneratedCodeCallable]
public static class CobolStringOps
{
    /// <summary>
    /// Transfer one STRING sending operand into the receiver image (§2023:14.9.43.4 GR3-GR8). The receiver travels as
    /// its full character image in the statement's one working buffer <paramref name="image"/>, which the emitter makes
    /// once per statement and turns into the receiver's content once after the last transfer, so a statement of k sending
    /// operands into an n-character receiver costs O(n), not O(k·n). Only the touched positions change,
    /// no space filling is ever applied (GR3a / GR7: every untouched position keeps its prior content). A <see langword="null"/> or zero-length
    /// <paramref name="delimiter"/> means DELIMITED BY SIZE (SR9 / GR3c, a zero-length delimiter item behaves as
    /// SIZE); otherwise the transfer stops before the first occurrence of the delimiter in the sender, and the
    /// delimiter characters are not transferred (GR3b; a delimiter that never occurs, including one longer than
    /// the sender, moves the whole sender). Characters move one at a time at position <paramref name="pointer"/>,
    /// which increments after each character and is changed by nothing else (GR6); before each move, a pointer
    /// &lt; 1 or &gt; the receiver size sets <paramref name="overflow"/> and stops all transfer (GR8a/b, note the
    /// &lt; 1 arm: a zero/negative POINTER overflows without writing). An
    /// already-set <paramref name="overflow"/> short-circuits: GR8a terminates transfer for the rest of the
    /// statement, not just the current operand. A sending operand with nothing to move performs no pointer check
    /// (GR8 guards each character move, zero moves, zero checks, no overflow).
    /// </summary>
    /// <param name="image">The characters of the receiving item, changed in place.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The DELIMITED BY operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The 1-based position of the receiving item the next character goes to.</param>
    /// <param name="overflow">Whether the statement has overflowed.</param>
    [GeneratedCodeCallable]
    public static void StringTransfer(char[] image, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = Moved(image.Length, source, delimiter, ref pointer, ref overflow, out int at);
        moved.CopyTo(image.AsSpan(at));                              // GR7: only referenced positions change
    }

    /// <summary><see cref="StringTransfer"/> into the content of a dynamic-length item, whose size as a receiver is its maximum (determination D-DL2): the content grows to the last
    /// position a character is moved to, spaces before it (ISO §2023:14.9.43.4 GR7, §2023:8.5.1.10.4), and never to the maximum.</summary>
    /// <param name="content">The content of the receiving item.</param>
    /// <param name="maxSize">The maximum size of the item in characters.</param>
    /// <param name="source">The characters of the sending operand.</param>
    /// <param name="delimiter">The DELIMITED BY operand, or null for DELIMITED BY SIZE.</param>
    /// <param name="pointer">The 1-based position of the receiving item the next character goes to.</param>
    /// <param name="overflow">Whether the statement has overflowed.</param>
    [GeneratedCodeCallable]
    public static void DynStringTransfer(ref string content, int maxSize, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = Moved(maxSize, source, delimiter, ref pointer, ref overflow, out int at);
        if (!moved.IsEmpty) content = CobolString.Spliced(content, at, moved);
    }

    /// <summary>The one rule of what a STRING sending operand moves, whatever holds the receiver: the characters of <paramref name="source"/> that go into a receiver of
    /// <paramref name="size"/> positions, from the zero-based position <paramref name="at"/> on, with <paramref name="pointer"/> and <paramref name="overflow"/> advanced as
    /// <see cref="StringTransfer"/> states.</summary>
    internal static ReadOnlySpan<char> Moved(int size, ExaminedText source, string? delimiter, ref long pointer, ref bool overflow, out int at)
    {
        at = 0;
        if (overflow) return default;                                // GR8a: no further data is transferred
        // Only the characters the receiver has room for are examined, and one more, which would be moved past the last position (GR8).
        bool outside = pointer < 1 || pointer > size;
        int room = outside ? 0 : size - (int)pointer + 1;
        var characters = new TextCursor(source);
        int count = Math.Min(characters.Length, room + 1);           // SIZE / no delimiter: the whole sender (GR3c)
        if (delimiter is { Length: > 0 })
        {
            int cut = characters.IndexOf(delimiter, 0, (int)Math.Min(characters.Length, (long)count + delimiter.Length - 1));
            if (cut >= 0) count = cut;                               // GR3b: stop at, and exclude, the delimiter
        }
        if (count == 0) return default;                              // no character to move, so no check of the pointer (GR8)
        if (outside) { overflow = true; return default; }            // GR8: before the first move
        at = (int)pointer - 1;
        if (count > room) { count = room; overflow = true; }         // GR8: before the move past the last position
        pointer += count;                                            // GR6: incremented per character moved
        return characters.Span(0, count);
    }

    /// <summary>Can a character of the next STRING sending operand be moved into a receiver of <paramref name="size"/> positions (§2023:14.9.43.4 GR8)? False once the statement has
    /// overflowed, and where <paramref name="pointer"/> is below 1 or past the receiver: GR8 a) then moves no further data, so the content of that operand is not referenced.</summary>
    /// <param name="size">The number of character positions of the receiving item.</param>
    /// <param name="pointer">The 1-based position of the receiving item the next character goes to.</param>
    /// <param name="overflow">Whether the statement has overflowed.</param>
    [GeneratedCodeCallable]
    public static bool StringAccepts(int size, long pointer, bool overflow) => !overflow && pointer >= 1 && pointer <= size;

    /// <summary>
    /// Examine the UNSTRING sending field for one receiving area (§2023:14.9.48.4 GR11) starting at the 1-based
    /// <paramref name="pointer"/> (GR11a; the caller has already established pointer ≥ 1, the initiation
    /// range check is GR15a/GR16a, performed once per statement before any receiver). Returns the number of
    /// characters examined excluding delimiter characters (the COUNT IN value, GR11e / GR4), with the examined
    /// characters in <paramref name="field"/> (GR11c) and one occurrence of the matched delimiter in
    /// <paramref name="delimiter"/> (GR11d; empty when the delimiting condition was the end of the sender, the
    /// caller space-fills via the MOVE). Returns −1 when the sender is already exhausted: this receiver is not
    /// acted upon (GR11g ends the repetition; exhaustion alone is not an overflow, GR15), the caller leaves the
    /// receiver, its DELIMITER IN / COUNT IN, and the tally untouched.
    /// <para>Delimiter selection (GR9/GR10): a zero-length delimiter is ignored; every delimiter is applied in
    /// statement order and the earliest match in the sender wins, a same-position tie going to the first listed;
    /// a multi-character delimiter matches only contiguous, in-order characters; when ALL delimiters are
    /// zero-length the statement behaves as if DELIMITED were absent. The matched delimiter's position in the list
    /// is returned in <paramref name="matched"/> (−1 when the examination ended at the end of the sender, so nothing
    /// was matched): exact, never guessed back from the text. Only one occurrence of the matched delimiter is
    /// consumed here: with the ALL phrase the contiguous repeats (GR7) are consumed by
    /// <see cref="UnstringSkipRun"/>, which the caller runs after the receiving area's INTO store, because an
    /// identifier delimiter that store overwrote governs the run (GR18, docs/conformance D-UNS2). With no (effective) delimiters,
    /// exactly <paramref name="receiverSize"/> characters are examined, the receiving area's size in character
    /// positions, one less when its sign occupies a separate position (GR11b, computed by the binder), or fewer
    /// when the sender ends first.</para>
    /// <para><paramref name="initiating"/> marks the first receiving area of the statement (GR13: "When the UNSTRING statement is
    /// initiated, the current receiving area is the data item referenced by identifier-4. Data is transferred"): it is acted upon even
    /// when the sender has no character to examine.</para>
    /// <para>On return <paramref name="pointer"/> has advanced by every character examined including the one
    /// consumed delimiter occurrence (GR13).</para>
    /// </summary>
    /// <param name="source">The characters of the sending item.</param>
    /// <param name="delimiters">The delimiters in the order written.</param>
    /// <param name="receiverSize">The number of characters the receiving area holds, a separate sign not counted.</param>
    /// <param name="pointer">The 1-based position of the sending item where the examination starts; moved past what was
    /// examined.</param>
    /// <param name="field">The characters examined, without the delimiter.</param>
    /// <param name="delimiter">The delimiter that ended the examination, or an empty string when the sender ended
    /// first.</param>
    /// <param name="matched">The 0-based index of the delimiter that ended the examination, or -1 when the sender ended
    /// first.</param>
    /// <param name="initiating">Whether this is the first receiving area of the statement.</param>
    [GeneratedCodeCallable]
    public static int UnstringExtract(
        ExaminedText source, string[] delimiters, int receiverSize,
        ref long pointer, out string field, out string delimiter, out int matched, bool initiating)
    {
        return UnstringExamination.Extract(source, delimiters, receiverSize, ref pointer, out field, out delimiter, out matched, initiating);
    }

    /// <summary>
    /// Consume the contiguous repeats of an ALL delimiter after its first occurrence (§2023:14.9.48.4 GR7: "one occurrence
    /// or two or more contiguous occurrences of literal-1 … or the content of the data item referenced by
    /// identifier-2 are treated as if they were only one occurrence"), starting at the 1-based
    /// <paramref name="pointer"/> that <see cref="UnstringExtract"/> left just past that first occurrence. Run by the
    /// emitter after the receiving area's INTO store and before its DELIMITER IN and COUNT IN stores, over the
    /// sender and the delimiter as that store left them (libcob <c>cob_unstring_into</c>: the repeat loop follows the
    /// <c>cob_memcpy</c> into the receiving area and compares against the delimiter item's own storage), so an INTO
    /// store into the delimiter or the sender changes the run (GR18, Annex A.2 item 61; D-UNS2). Does nothing for a
    /// delimiter that is not an ALL delimiter (<paramref name="matched"/> −1, or its flag false) or one that is now
    /// zero-length: an empty delimiter would match without end.
    /// </summary>
    /// <param name="source">The characters of the sending item.</param>
    /// <param name="delimiters">The delimiters in the order written.</param>
    /// <param name="allFlags">Whether the ALL phrase is written for each delimiter.</param>
    /// <param name="matched">The 0-based index of the delimiter that ended the examination, or -1 when the sender ended
    /// first.</param>
    /// <param name="pointer">The 1-based position after the first occurrence of the delimiter; moved past the
    /// repeats.</param>
    [GeneratedCodeCallable]
    public static void UnstringSkipRun(ExaminedText source, string[] delimiters, bool[] allFlags, int matched, ref long pointer)
    {
        UnstringExamination.SkipRun(source, delimiters, allFlags, matched, ref pointer);
    }
}
