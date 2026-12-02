// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Runtime.Collation.Cldr;

/// <summary>The mappings the tailoring rules have built so far (kb/Work PB6424), the overlay a reset, an extension
/// and a prefix read their current elements from.</summary>
public static partial class CldrTailoringBuilder
{
    // =========================================================================================================
    // The mappings built so far
    // =========================================================================================================

    /// <summary>
    /// The mappings the rules have built SO FAR, over the base table, in the shape the UTS #10 S2.1 walk reads — what
    /// a reset string (<c>&amp;X</c>), an extension (<c>x/y</c>) and a prefix (<c>p|x</c>) take their current elements
    /// from. ICU's CollationBuilder reads each of the three as <c>getCEs</c> of the string's NFD over the data built so
    /// far (<c>addReset</c>, <c>addRelation</c>), so this does the same: the string is normalized to NFD and walked by
    /// the one <see cref="ContractionWalker"/> — the longest contraction, tailored or base, then the discontiguous
    /// extension over unblocked non-starters — and each step takes the tailored mapping when these rules made one,
    /// else the base table's. A tailored string is keyed by its NFD spelling (ICU's data builder maps the NFD string;
    /// the precomposed spellings are canonical closure's, <see cref="CollationTable.Rebuild"/>). A first code point's
    /// base contractions are copied in when it is first walked or first given a tailored contraction (ICU's
    /// <c>copyFromBaseCE32</c>), so a tailored contraction is matched beside them, longest first; the base
    /// contractions of a <c>[suppressContractions]</c> code point are never copied.
    /// </summary>
    private sealed class BuiltSoFar(CollationTable baseTable, Func<CollationElement, BuildElement> fromBase)
    {
        private readonly List<BuildElement> _pool = [];
        private readonly Dictionary<int, (int Offset, int Count)> _singles = new();
        private readonly Dictionary<int, CollationTable.Contraction[]?> _contractions = new();   // null: none
        private HashSet<int>? _suppressed;

        /// <summary>The code points whose base contractions <c>[suppressContractions]</c> removes. Set before the first
        /// rule, as CLDR writes the setting before its rules.</summary>
        public void Suppress(IReadOnlyList<int>? codePoints) =>
            _suppressed = codePoints is { Count: > 0 } ? new HashSet<int>(codePoints) : null;

        /// <summary>Record that these rules map <paramref name="key"/> (a relation's string, a prefix context's
        /// prefix+string) to <paramref name="elements"/>, replacing any earlier mapping of its NFD spelling. A key whose
        /// NFD spelling the built table does not map (<see cref="CollationTable.MapsItsNfdSpelling"/>: one led by a
        /// Hangul syllable) is never met by a walk over NFD text, so it is not recorded.</summary>
        public void Map(string key, List<BuildElement> elements)
        {
            if (!CollationTable.MapsItsNfdSpelling(CodePoints(key))) return;
            var cps = CodePoints(Nfd(key));
            int offset = _pool.Count;
            _pool.AddRange(elements);
            if (cps.Length == 1)
            {
                _singles[cps[0]] = (offset, elements.Count);
                return;
            }
            var existing = ContractionsStartingWith(cps[0]) ?? [];
            _contractions[cps[0]] = CollationTable.WithContraction(existing, cps[1..], offset, elements.Count, out _);
        }

        /// <summary>The current elements of <paramref name="text"/>: its NFD walked over the mappings built so far.
        /// Never empty for a non-empty text (a completely ignorable code point yields one all-zero element).</summary>
        public List<BuildElement> ElementsOf(string text)
        {
            string nfd = Nfd(text);
            var result = new List<BuildElement>(nfd.Length + 1);
            var walker = new ContractionWalker(nfd, baseTable);
            while (walker.NextCodePoint(out int cp, out int after))
            {
                if (ContractionsStartingWith(cp) is { } candidates && walker.TryMatchContraction(after, candidates, out var c))
                    result.AddRange(CollectionsMarshal.AsSpan(_pool).Slice(c.Offset, c.Count));
                else if (_singles.TryGetValue(cp, out var single))
                    result.AddRange(CollectionsMarshal.AsSpan(_pool).Slice(single.Offset, single.Count));
                else
                    foreach (var e in baseTable.GetElements(cp).Span) result.Add(fromBase(e));
            }
            return result;
        }

        /// <summary>The NFD of a string (the string itself when nothing in it decomposes or combines).</summary>
        private string Nfd(string s) =>
            Normalizer.NeedsNfd(s, baseTable, forIdentical: true) ? Normalizer.ToNfd(s, baseTable) : s;

        /// <summary>The contractions beginning with <paramref name="codePoint"/>, longest first, or null: the
        /// tailored ones and the base table's (copied in on first use).</summary>
        private CollationTable.Contraction[]? ContractionsStartingWith(int codePoint)
        {
            if (_contractions.TryGetValue(codePoint, out var known)) return known;
            CollationTable.Contraction[]? copied = null;
            if (_suppressed?.Contains(codePoint) != true && baseTable.ContractionsStartingWith(codePoint) is { } fromTable)
            {
                copied = new CollationTable.Contraction[fromTable.Length];
                for (int i = 0; i < fromTable.Length; i++)
                {
                    var b = fromTable[i];
                    int offset = _pool.Count;
                    foreach (var e in baseTable.Slice(b.Offset, b.Count)) _pool.Add(fromBase(e));
                    copied[i] = new CollationTable.Contraction(b.Rest, offset, b.Count);
                }
            }
            _contractions[codePoint] = copied;
            return copied;
        }
    }
}
