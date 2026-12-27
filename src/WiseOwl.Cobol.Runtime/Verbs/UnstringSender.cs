// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Verbs;

/// <summary>
/// Identifier-1 of an UNSTRING, examined where its characters stand (ISO §2023:14.9.48.4 GR11): the characters of a string, or the positions of a view of a storage area
/// (<see cref="CharacterArea.UnstringFrom"/>, <see cref="CharacterArea.NationalUnstringFrom"/>). An examination costs the positions it examines and never the sender, so a loop
/// that takes a long item apart by a POINTER is linear in the item, whatever holds it. Its two operations are what <see cref="CobolStringOps.UnstringExtract"/> and
/// <see cref="CobolStringOps.UnstringSkipRun"/> state.
/// <para>A value over an area sees the stores made into the area's characters until the area is given a new image, so a statement whose own stores can reach its sender takes
/// the value again after them, as it reads a string again (docs/conformance D-UNS1).</para>
/// </summary>
[GeneratedCodeCallable]
public readonly struct UnstringSender
{
    /// <summary>The characters of the sender, or, where <see cref="_national"/>, its byte pairs (<see cref="NationalImage"/>).</summary>
    private readonly ReadOnlyMemory<char> _storage;
    private readonly bool _national;

    internal UnstringSender(ReadOnlyMemory<char> storage, bool national)
    {
        _storage = storage;
        _national = national;
    }

    /// <summary>A sender that is the characters of <paramref name="text"/>.</summary>
    internal UnstringSender(string? text) : this(text.AsMemory(), national: false) { }

    /// <summary>The number of positions of the sender.</summary>
    [GeneratedCodeCallable]
    public int Length => Positions(_storage.Length, _national);

    private static int Positions(int stored, bool national) => national ? stored / NationalImage.BytesPerNational : stored;

    /// <summary>Examine the sender for one receiving area (<see cref="CobolStringOps.UnstringExtract"/>).</summary>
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
    public int Extract(string[] delimiters, int receiverSize, ref long pointer, out string field, out string delimiter, out int matched, bool initiating) =>
        Extract(_storage.Span, _national, delimiters, receiverSize, ref pointer, out field, out delimiter, out matched, initiating);

    /// <summary>The examination of <paramref name="storage"/>, the characters of a sender or the byte pairs of a <paramref name="national"/> one.</summary>
    internal static int Extract(ReadOnlySpan<char> storage, bool national, string[] delimiters, int receiverSize, ref long pointer, out string field, out string delimiter,
        out int matched, bool initiating)
    {
        int length = Positions(storage.Length, national);
        field = "";
        delimiter = "";
        matched = -1;
        int pos = (int)(pointer - 1);
        if (pos >= length)
            // GR11g: sender exhausted: not acted upon. The INITIATING receiving area is the exception: §1985:VI.6.27.4 GR13 makes the
            // transfer at initiation unconditional, so a sender of size 0 with no POINTER phrase (the one way the initiation
            // reaches here; a written pointer past the end is the GR17a overflow, 2002+ ends at GR2) examines ZERO characters,
            // delimited by the end of the sender, and the receiving area is acted upon with an empty field.
            return initiating ? 0 : -1;

        bool anyDelim = false;                                       // GR9: all zero-length ⇒ as if DELIMITED absent
        for (int d = 0; d < delimiters.Length; d++)
            if (delimiters[d].Length > 0) { anyDelim = true; break; }

        int extractLen;
        int consumed = 0;
        if (!anyDelim)
        {
            int size = receiverSize < 0 ? 0 : receiverSize;
            extractLen = Math.Min(size, length - pos);               // GR11b: size-bounded examination
        }
        else
        {
            int best = national ? FirstInNational(storage, delimiters, pos, length - pos, out int bestIdx) : First(storage[pos..], delimiters, out bestIdx);
            if (best >= 0)
            {
                extractLen = best;
                string del = delimiters[bestIdx];
                delimiter = del;                                     // One occurrence for DELIMITER IN (GR7 / GR11d)
                matched = bestIdx;
                consumed = del.Length;                               // the ALL repeats are SkipRun's (GR7)
            }
            else
                extractLen = length - pos;                           // GR11b: sender end ends the examination
        }

        field = extractLen == 0 ? ""
            : national ? NationalImage.ReadWindow(storage, pos * NationalImage.BytesPerNational, extractLen) : new string(storage.Slice(pos, extractLen));
        pointer = pos + extractLen + consumed + 1;                    // GR13: per character examined, delimiters included
        return extractLen;                                            // GR11e / GR4: delimiter characters excluded
    }

    /// <summary>Consume the repeats of an ALL delimiter (<see cref="CobolStringOps.UnstringSkipRun"/>).</summary>
    /// <param name="delimiters">The delimiters in the order written.</param>
    /// <param name="allFlags">Whether the ALL phrase is written for each delimiter.</param>
    /// <param name="matched">The 0-based index of the delimiter that ended the examination, or -1 when the sender ended
    /// first.</param>
    /// <param name="pointer">The 1-based position after the first occurrence of the delimiter; moved past the
    /// repeats.</param>
    [GeneratedCodeCallable]
    public void SkipRun(string[] delimiters, bool[] allFlags, int matched, ref long pointer) => SkipRun(_storage.Span, _national, delimiters, allFlags, matched, ref pointer);

    /// <summary>The run of an ALL delimiter in <paramref name="storage"/>, as <see cref="Extract(ReadOnlySpan{char}, bool, string[], int, ref long, out string, out string, out int, bool)"/> takes it.</summary>
    internal static void SkipRun(ReadOnlySpan<char> storage, bool national, string[] delimiters, bool[] allFlags, int matched, ref long pointer)
    {
        if (matched < 0 || !allFlags[matched]) return;
        string delimiter = delimiters[matched];
        if (delimiter.Length == 0) return;
        int skip = (int)(pointer - 1);
        while (Holds(storage, national, skip, delimiter)) skip += delimiter.Length;
        pointer = skip + 1;
    }

    private static bool Holds(ReadOnlySpan<char> storage, bool national, int at, string text)
    {
        if (text.Length > Positions(storage.Length, national) - at) return false;
        if (!national) return storage.Slice(at, text.Length).SequenceEqual(text);
        var pairs = storage[(at * NationalImage.BytesPerNational)..];
        for (int i = 0; i < text.Length; i++)
            if (NationalImage.Examined(pairs, i) != text[i]) return false;
        return true;
    }

    /// <summary>The positions the first window of a search covers. A window that doubles bounds the first delimiter sought, so one that is rare or absent does not cost every
    /// examination the rest of the sender.</summary>
    private const int FirstWindow = 64;

    /// <summary>The first occurrence of a delimiter in <paramref name="text"/>, and which one it is (§2023:14.9.48.4 GR10); −1 when none occurs.</summary>
    private static int First(ReadOnlySpan<char> text, string[] delimiters, out int index)
    {
        // one delimiter is sought to the end at once: nothing else ends the examination before it
        if (delimiters.Length > 1)
            for (int window = FirstWindow; window > 0 && window < text.Length; window *= 2)
                if (FirstWithin(text, window, delimiters, out index) is >= 0 and int found) return found;
        return FirstWithin(text, text.Length, delimiters, out index);
    }

    /// <summary><see cref="First"/> among the <paramref name="rest"/> national positions from <paramref name="from"/> on. Only the windows the search reaches are decoded.</summary>
    private static int FirstInNational(ReadOnlySpan<char> pairs, string[] delimiters, int from, int rest, out int index)
    {
        int longest = 0;
        foreach (string delimiter in delimiters) longest = Math.Max(longest, delimiter.Length);
        char[]? buffer = null;
        try
        {
            for (int window = FirstWindow; ; window *= 2)
            {
                bool whole = window <= 0 || window >= rest;   // the window reaches the end of the sender, or passed the largest int
                int limit = whole ? rest : window, size = (int)Math.Min(rest, (long)limit + longest - 1);
                if (buffer is null || buffer.Length < size)
                {
                    if (buffer is not null) ArrayPool<char>.Shared.Return(buffer);
                    buffer = ArrayPool<char>.Shared.Rent(size);
                }
                NationalImage.Examine(pairs.Slice(from * NationalImage.BytesPerNational, size * NationalImage.BytesPerNational), buffer);
                int found = FirstWithin(buffer.AsSpan(0, size), limit, delimiters, out index);
                if (found >= 0 || whole) return found;
            }
        }
        finally
        {
            if (buffer is not null) ArrayPool<char>.Shared.Return(buffer);
        }
    }

    /// <summary>The first occurrence that starts in the first <paramref name="limit"/> positions of <paramref name="text"/>. Each later delimiter is sought only up to where an
    /// earlier one was found, so at one position the first listed wins (§2023:14.9.48.4 GR10). A zero-length one never matches (GR9).</summary>
    private static int FirstWithin(ReadOnlySpan<char> text, int limit, string[] delimiters, out int index)
    {
        int best = -1;
        index = -1;
        for (int d = 0; d < delimiters.Length; d++)
        {
            string delimiter = delimiters[d];
            if (delimiter.Length == 0) continue;
            int found = text[..(int)Math.Min(text.Length, (long)limit + delimiter.Length - 1)].IndexOf(delimiter);
            if (found >= 0) { best = limit = found; index = d; }
        }
        return best;
    }
}
