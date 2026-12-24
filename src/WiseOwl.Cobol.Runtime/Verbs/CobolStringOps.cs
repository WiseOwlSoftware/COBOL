// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The STRING (ISO/IEC 1989:2023 §2023:14.9.43) and UNSTRING (§2023:14.9.48) runtime kernels over the typed-native string
/// substrate: values come in and go out as .NET <see cref="string"/>s; the POINTER item travels as a 1-based
/// <c>ref long</c>. One <see cref="StringTransfer"/> call per STRING sending operand, each writing the ONE working image the
/// statement holds; one
/// <see cref="UnstringExtract"/> call per UNSTRING receiving area (plus one <see cref="UnstringSkipRun"/> after its
/// INTO store when the statement has an ALL delimiter) — the emitter unrolls the operand lists and stores the
/// receivers back through the compiler's established store paths.
/// </summary>
[GeneratedCodeCallable]
public static class CobolStringOps
{
    /// <summary>
    /// Transfer ONE STRING sending operand into the receiver image (§2023:14.9.43.4 GR3–GR8). The receiver travels as
    /// its full character image in the statement's ONE working buffer <paramref name="image"/>, which the emitter makes
    /// once per statement and turns into the receiver's content once after the last transfer, so a statement of k sending
    /// operands into an n-character receiver costs O(n), not O(k·n). Only the touched positions change —
    /// no space filling is ever applied (GR3a / GR7: every untouched position keeps its prior content). A <see langword="null"/> or zero-length
    /// <paramref name="delimiter"/> means DELIMITED BY SIZE (SR9 / GR3c — a zero-length delimiter item behaves as
    /// SIZE); otherwise the transfer stops BEFORE the first occurrence of the delimiter in the sender, and the
    /// delimiter characters are not transferred (GR3b; a delimiter that never occurs — including one longer than
    /// the sender — moves the whole sender). Characters move one at a time at position <paramref name="pointer"/>,
    /// which increments after each character and is changed by nothing else (GR6); before EACH move, a pointer
    /// &lt; 1 or &gt; the receiver size sets <paramref name="overflow"/> and stops all transfer (GR8a/b — note the
    /// &lt; 1 arm: a zero/negative POINTER overflows without writing). An
    /// already-set <paramref name="overflow"/> short-circuits: GR8a terminates transfer for the REST of the
    /// statement, not just the current operand. A sending operand with nothing to move performs no pointer check
    /// (GR8 guards each character move — zero moves, zero checks, no overflow).
    /// </summary>
    [GeneratedCodeCallable]
    public static void StringTransfer(char[] image, string? source, string? delimiter, ref long pointer, ref bool overflow)
    {
        var moved = Moved(image.Length, source, delimiter, ref pointer, ref overflow, out int at);
        moved.CopyTo(image.AsSpan(at));                              // GR7 — only referenced positions change
    }

    /// <summary>⛔ THE ONE RULE OF WHAT A STRING SENDING OPERAND MOVES, whatever holds the receiver: the characters of <paramref name="source"/> that go into a receiver of
    /// <paramref name="size"/> positions, from the zero-based position <paramref name="at"/> on, with <paramref name="pointer"/> and <paramref name="overflow"/> advanced as
    /// <see cref="StringTransfer"/> states.</summary>
    internal static ReadOnlySpan<char> Moved(int size, string? source, string? delimiter, ref long pointer, ref bool overflow, out int at)
    {
        at = 0;
        if (overflow) return default;                                // GR8a — no further data is transferred
        ReadOnlySpan<char> moved = source;                           // SIZE / no delimiter: the whole sender (GR3c)
        if (delimiter is { Length: > 0 })
        {
            int cut = moved.IndexOf(delimiter);
            if (cut >= 0) moved = moved[..cut];                      // GR3b — stop at, and exclude, the delimiter
        }
        if (moved.IsEmpty) return default;                           // no character to move, so no check of the pointer (GR8)
        if (pointer < 1 || pointer > size) { overflow = true; return default; }   // GR8 — before the first move
        at = (int)pointer - 1;
        if (moved.Length > size - at) { moved = moved[..(size - at)]; overflow = true; }   // GR8 — before the move past the last position
        pointer += moved.Length;                                     // GR6 — incremented per character moved
        return moved;
    }

    /// <summary>Can a character of the next STRING sending operand be moved into a receiver of <paramref name="size"/> positions (§2023:14.9.43.4 GR8)? False once the statement has
    /// overflowed, and where <paramref name="pointer"/> is below 1 or past the receiver: GR8 a) then moves no further data, so the content of that operand is not referenced.</summary>
    [GeneratedCodeCallable]
    public static bool StringAccepts(int size, long pointer, bool overflow) => !overflow && pointer >= 1 && pointer <= size;

    /// <summary>
    /// Examine the UNSTRING sending field for ONE receiving area (§2023:14.9.48.4 GR11) starting at the 1-based
    /// <paramref name="pointer"/> (GR11a; the caller has already established pointer ≥ 1 — the initiation
    /// range check is GR15a/GR16a, performed once per statement before any receiver). Returns the number of
    /// characters examined excluding delimiter characters (the COUNT IN value, GR11e / GR4), with the examined
    /// characters in <paramref name="field"/> (GR11c) and one occurrence of the matched delimiter in
    /// <paramref name="delimiter"/> (GR11d; empty when the delimiting condition was the end of the sender — the
    /// caller space-fills via the MOVE). Returns −1 when the sender is already exhausted: this receiver is NOT
    /// acted upon (GR11g ends the repetition; exhaustion alone is not an overflow, GR15) — the caller leaves the
    /// receiver, its DELIMITER IN / COUNT IN, and the tally untouched.
    /// <para>Delimiter selection (GR9/GR10): a zero-length delimiter is ignored; every delimiter is applied in
    /// statement order and the EARLIEST match in the sender wins, a same-position tie going to the first listed;
    /// a multi-character delimiter matches only contiguous, in-order characters; when ALL delimiters are
    /// zero-length the statement behaves as if DELIMITED were absent. The matched delimiter's position in the list
    /// is returned in <paramref name="matched"/> (−1 when the examination ended at the end of the sender, so nothing
    /// was matched) — exact, never guessed back from the text. Only ONE occurrence of the matched delimiter is
    /// consumed here: with the ALL phrase the contiguous repeats (GR7) are consumed by
    /// <see cref="UnstringSkipRun"/>, which the caller runs AFTER the receiving area's INTO store, because an
    /// identifier delimiter that store overwrote governs the run (GR18, docs/CONFORMANCE.md D-UNS2). With no (effective) delimiters,
    /// exactly <paramref name="receiverSize"/> characters are examined — the receiving area's size in character
    /// positions, one less when its sign occupies a separate position (GR11b, computed by the binder) — or fewer
    /// when the sender ends first.</para>
    /// <para><paramref name="initiating"/> marks the first receiving area of the statement (GR13: "When the UNSTRING statement is
    /// initiated, the current receiving area is the data item referenced by identifier-4. Data is transferred"): it is acted upon even
    /// when the sender has no character to examine.</para>
    /// <para>On return <paramref name="pointer"/> has advanced by every character examined INCLUDING the one
    /// consumed delimiter occurrence (GR13).</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static int UnstringExtract(
        string? source, string[] delimiters, int receiverSize,
        ref long pointer, out string field, out string delimiter, out int matched, bool initiating)
    {
        source ??= "";
        field = "";
        delimiter = "";
        matched = -1;
        int pos = (int)(pointer - 1);
        if (pos >= source.Length)
            // GR11g — sender exhausted: not acted upon. The INITIATING receiving area is the exception: §1985:VI.6.27.4 GR13 makes the
            // transfer at initiation unconditional, so a sender of size 0 with no POINTER phrase (the one way the initiation
            // reaches here; a written pointer past the end is the GR17a overflow, 2002+ ends at GR2) examines ZERO characters,
            // delimited by the end of the sender, and the receiving area is acted upon with an empty field.
            return initiating ? 0 : -1;

        bool anyDelim = false;                                       // GR9 — all zero-length ⇒ as if DELIMITED absent
        for (int d = 0; d < delimiters.Length; d++)
            if (delimiters[d].Length > 0) { anyDelim = true; break; }

        int extractLen;
        int consumed = 0;
        if (!anyDelim)
        {
            int size = receiverSize < 0 ? 0 : receiverSize;
            extractLen = Math.Min(size, source.Length - pos);        // GR11b — size-bounded examination
        }
        else
        {
            var (best, bestIdx) = FirstDelimiter(source, delimiters, pos);
            if (best >= 0)
            {
                extractLen = best - pos;
                string del = delimiters[bestIdx];
                delimiter = del;                                     // ONE occurrence for DELIMITER IN (GR7 / GR11d)
                matched = bestIdx;
                consumed = del.Length;                               // the ALL repeats are UnstringSkipRun's (GR7)
            }
            else
                extractLen = source.Length - pos;                    // GR11b — sender end ends the examination
        }

        field = source.Substring(pos, extractLen);
        pointer = pos + extractLen + consumed + 1;                    // GR13 — per character examined, delimiters included
        return extractLen;                                            // GR11e / GR4 — delimiter characters excluded
    }

    /// <summary>The first occurrence of a delimiter in <paramref name="source"/> from <paramref name="from"/> on, and which one it is; at one position the first listed wins
    /// (§2023:14.9.48.4 GR10), and a zero-length one never matches (GR9). −1 when none occurs. Each later delimiter is sought only up to where an earlier one was found, and
    /// a window that doubles bounds the first, so one that is rare or absent does not cost every examination the rest of the sender.</summary>
    private static (int Position, int Index) FirstDelimiter(string source, string[] delimiters, int from)
    {
        if (delimiters.Length == 1)
        {
            int only = source.IndexOf(delimiters[0], from, StringComparison.Ordinal);
            return (only, only < 0 ? -1 : 0);
        }
        for (int window = 64; ; window *= 2)
        {
            bool whole = window <= 0 || window >= source.Length - from;   // the window reaches the end of the sender, or passed the largest int
            int limit = whole ? source.Length - from : window;            // the positions a delimiter may start at
            int best = -1, index = -1;
            for (int d = 0; d < delimiters.Length; d++)
            {
                string delimiter = delimiters[d];
                if (delimiter.Length == 0) continue;
                int span = (int)Math.Min(source.Length - from, (long)limit + delimiter.Length - 1);
                int found = source.AsSpan(from, span).IndexOf(delimiter);
                if (found >= 0 && found < limit) { best = found; index = d; limit = found; }   // strictly earlier from here on: the first listed keeps a tie
            }
            if (best >= 0 || whole) return (best < 0 ? -1 : from + best, index);
        }
    }

    /// <summary>
    /// Consume the contiguous repeats of an ALL delimiter after its first occurrence (§2023:14.9.48.4 GR7: "one occurrence
    /// or two or more contiguous occurrences of literal-1 … or the content of the data item referenced by
    /// identifier-2 are treated as if they were only one occurrence"), starting at the 1-based
    /// <paramref name="pointer"/> that <see cref="UnstringExtract"/> left just past that first occurrence. Run by the
    /// emitter AFTER the receiving area's INTO store and BEFORE its DELIMITER IN and COUNT IN stores, over the
    /// sender and the delimiter as that store left them (libcob <c>cob_unstring_into</c>: the repeat loop follows the
    /// <c>cob_memcpy</c> into the receiving area and compares against the delimiter item's own storage), so an INTO
    /// store into the delimiter or the sender changes the run (GR18, Annex A.2 item 61; D-UNS2). Does nothing for a
    /// delimiter that is not an ALL delimiter (<paramref name="matched"/> −1, or its flag false) or one that is now
    /// zero-length — an empty delimiter would match without end.
    /// </summary>
    [GeneratedCodeCallable]
    public static void UnstringSkipRun(string? source, string[] delimiters, bool[] allFlags, int matched, ref long pointer)
    {
        if (matched < 0 || !allFlags[matched]) return;
        source ??= "";
        string del = delimiters[matched];
        if (del.Length == 0) return;
        int skip = (int)(pointer - 1);
        while (skip + del.Length <= source.Length
               && string.CompareOrdinal(source, skip, del, 0, del.Length) == 0)
            skip += del.Length;
        pointer = skip + 1;
    }
}
