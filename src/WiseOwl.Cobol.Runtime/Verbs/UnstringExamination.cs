// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.Verbs;

/// <summary>
/// The two operations of an UNSTRING on its identifier-1, examined where its characters stand (ISO §2023:14.9.48.4 GR11): what <see cref="CobolStringOps.UnstringExtract"/> and
/// <see cref="CobolStringOps.UnstringSkipRun"/> state. An examination costs the positions it examines and never the sender, so a loop that takes a long item, or a part of one,
/// apart by a POINTER is linear in the item, whatever holds it. A statement whose own stores can reach its sender takes it again after them (docs/conformance D-UNS1).
/// </summary>
internal static class UnstringExamination
{
    /// <summary>Examine <paramref name="sender"/> for one receiving area (<see cref="CobolStringOps.UnstringExtract"/>).</summary>
    public static int Extract(ExaminedText sender, string[] delimiters, int receiverSize, ref long pointer, out string field, out string delimiter, out int matched, bool initiating)
    {
        int length = sender.Length;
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
            int best = First(sender, delimiters, pos, out int bestIdx);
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

        field = sender.Text(pos, extractLen);
        pointer = pos + extractLen + consumed + 1;                    // GR13: per character examined, delimiters included
        return extractLen;                                            // GR11e / GR4: delimiter characters excluded
    }

    /// <summary>Consume the repeats of an ALL delimiter (<see cref="CobolStringOps.UnstringSkipRun"/>).</summary>
    public static void SkipRun(ExaminedText sender, string[] delimiters, bool[] allFlags, int matched, ref long pointer)
    {
        if (matched < 0 || !allFlags[matched]) return;
        string delimiter = delimiters[matched];
        if (delimiter.Length == 0) return;
        int skip = (int)(pointer - 1);
        var text = new TextCursor(sender, referenced: false);
        while (delimiter.Length <= text.Length - skip && text.Span(skip, delimiter.Length).SequenceEqual(delimiter)) skip += delimiter.Length;
        pointer = skip + 1;
    }

    /// <summary>The positions the first window of a search covers. A window that doubles bounds the first delimiter sought, so one that is rare or absent does not cost every
    /// examination the rest of the sender.</summary>
    private const int FirstWindow = 64;

    /// <summary>The first occurrence of a delimiter in <paramref name="sender"/> from the zero-based position <paramref name="from"/> on, counted from there, and which one it is
    /// (§2023:14.9.48.4 GR10); −1 when none occurs. Only the windows the search reaches are decoded.</summary>
    private static int First(in ExaminedText sender, string[] delimiters, int from, out int index)
    {
        var text = new TextCursor(sender, referenced: false);
        int rest = text.Length - from, longest = 0;
        foreach (string delimiter in delimiters) longest = Math.Max(longest, delimiter.Length);
        // one delimiter among characters is sought to the end at once: nothing else ends the examination before it
        for (int window = delimiters.Length == 1 && sender.IsCharacters ? rest : FirstWindow; ; window *= 2)
        {
            bool whole = window <= 0 || window >= rest;   // the window reaches the end of the sender, or passed the largest int
            int limit = whole ? rest : window;
            int found = FirstWithin(text.Span(from, (int)Math.Min(rest, (long)limit + longest - 1)), limit, delimiters, out index);
            if (found >= 0 || whole) return found;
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
