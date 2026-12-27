// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Values.Text;

/// <summary>
/// The one collating-sequence carrier: every consumer of a COBOL
/// collating sequence, relation and condition-name comparisons (ISO §2023:8.8.4.2.7/.9), SORT/MERGE keys (§2023:14.9.40.4 GR5),
/// indexed-file keys (§2023:12.4.5.7), MAX/MIN (§2023:15.61/§2023:15.63), ORD/CHAR (§2023:15.70/§2023:15.15) and the HIGH-VALUE/LOW-VALUE
/// extremes (§2023:8.3.3.6.4 GR6/GR7), takes one of these, and the compiler emits one per declared sequence
/// (<c>__COLLATE</c> for the alphanumeric program collating sequence, <c>__COLLATE_NAT</c> for the national one, an
/// inline instance for a statement or file alphabet). The arms:
/// <list type="bullet">
/// <item><see cref="AlphanumericCollation"/> (an <c>ALPHABET</c> literal phrase over the alphanumeric set, and
/// <see cref="NationalCollation"/>) its <c>FOR NATIONAL</c> twin. Both are named arms of the one
/// <see cref="LiteralPhraseCollation"/> implementation of §2023:12.3.7.4 GR7 k: sparse over the 65,536 code units of
/// either native repertoire, with a materialized O(1) weight cache below the highest specified character.</item>
/// <item><see cref="LocaleCollation"/>, a LOCALE-based sequence (§2023:8.8.4.2.11): the derived
/// CLDR/UCA collation engine of <c>Runtime/Collation/</c>.</item>
/// </list>
/// The NATIVE sequence has no carrier: it is the two-argument <see cref="CobolString.Compare(string?,string?,char)"/>
/// and a <c>null</c> in every optional collation slot, so an ordinary program's generated text is unchanged by the
/// existence of this class. Without it the runtime would need a <c>CobolString.Compare</c> overload per arm (a <c>char</c>
/// pad, a raw <c>ushort[]</c>, a <c>NationalCollation</c>), every emitter would re-choose among them, and a fourth arm
/// would need a fourth overload at every site: this class is the single carrier.
/// </summary>
public abstract class CobolCollation
{
    /// <summary>Compare two character values under this sequence: &lt;0, 0, &gt;0. Each arm applies its own
    /// operand rule, the table arms space-extend the shorter operand (§2023:8.8.4.2.1, the pad itself weighed through
    /// the sequence), the locale arm truncates trailing spaces (§2023:8.8.4.2.11), so a caller never pads or trims.</summary>
    /// <param name="left">The characters of the first operand; null counts as empty.</param>
    /// <param name="right">The characters of the second operand; null counts as empty.</param>
    public abstract int Compare(string? left, string? right);

    /// <summary>The 0-based collating position of <paramref name="c"/>: the ORD arithmetic (§2023:15.70.4 RV1).</summary>
    /// <param name="c">The character.</param>
    public abstract int Weight(char c);

    /// <summary>The number of collating positions the sequence defines (§2023:15.15.3 AR2's domain bound for CHAR).</summary>
    public abstract int PositionCount { get; }

    /// <summary>The character at 0-based <paramref name="position"/>: the CHAR inverse (§2023:15.15.4 RV2: the first
    /// character defined for a shared position), or −1 outside the sequence.</summary>
    /// <param name="position">The 0-based position in the sequence.</param>
    public abstract int CharAt(long position);

    /// <summary>The HIGH-VALUE character of the sequence (§2023:8.3.3.6.4 GR6, the highest ordinal position).</summary>
    public abstract char HighValue { get; }

    /// <summary>The LOW-VALUE character of the sequence (§2023:8.3.3.6.4 GR7, the lowest ordinal position).</summary>
    public abstract char LowValue { get; }

    /// <summary>True when the sequence can hand out a materialized, cacheable sort key (<see cref="KeyOf"/>) whose
    /// order equals <see cref="Compare"/>: the locale arm (the derived engine's <see cref="Collation.CollationKey"/>,
    /// through the <see cref="Collation.Cache.CollationKeyCache"/>). A consumer that compares the same values many
    /// times (SORT/MERGE, an INDEXED file) keys each value once and compares keys; the table arms answer false: their
    /// comparison is a table lookup per character, cheaper than any key.</summary>
    public virtual bool SupportsKeys => false;

    /// <summary>True when this sequence is compared by the standard comparison of ISO §2023:8.8.4.2.7 GR1 (<i>"comparing
    /// alphanumeric characters in corresponding alphanumeric character positions starting from the high-order end"</i>,
    /// the first unequal pair deciding) and false for a locale-based one (§2023:8.8.4.2.11: <i>"is not necessarily performed
    /// character-by-character"</i>; under the CLDR/UCA engine a primary difference late in an operand outranks a secondary
    /// difference early in it). A consumer that relies on the position-by-position shape asks this: the keyed store's
    /// partial-key seek (<see cref="IO.Store.IKeyOrder.PrefixNarrows"/>) narrows a key shorter than the record key by
    /// binary search only over a standard comparison. Abstract, so every arm states its shape.</summary>
    internal abstract bool UsesStandardComparison { get; }

    /// <summary>The primary-level bound of a partial key, part 1 (the keyed store's START under a sequence that is not
    /// compared position by position): the
    /// <see cref="Collation.PrefixShape"/> of a stored key under this sequence's operand rule, which the store keeps as its
    /// tree's high-water marks. Asked only when <see cref="UsesStandardComparison"/> is false (a standard comparison's
    /// prefixes are themselves one run of its order) and the default, no deficit and no overhang, goes with
    /// <see cref="PrimaryBound"/>'s empty bound: the sequential search of §2023:14.9.41.4 GR17 c) and d) as written.</summary>
    internal virtual Collation.PrefixShape PrefixShapeOf(ReadOnlySpan<char> value) => default;

    /// <summary>Part 2: the bound of a partial key <paramref name="prefix"/>, the first level-1 weights of the prefix that
    /// every stored key's truncation to the prefix's length shares with the stored key itself, at most
    /// <paramref name="margin"/> of them (the prefix's length less the tree's marks). Empty: no bound, every entry is a
    /// candidate.</summary>
    internal virtual int[] PrimaryBound(ReadOnlySpan<char> prefix, int margin) => [];

    /// <summary>Part 3: <paramref name="value"/>'s leading level-1 weights, as many as <paramref name="bound"/> holds,
    /// against it, negative, zero or positive, a shorter run of weights below a longer one it begins; monotone in this
    /// sequence's order. 0 against an empty bound.</summary>
    internal virtual int ComparePrimary(ReadOnlySpan<char> value, int[] bound) => 0;

    /// <summary>Two values compared the way a consumer of many comparisons (an INDEXED file's keys) compares them: through
    /// materialized keys built by one resolution of the sequence when it <see cref="SupportsKeys"/>, so both keys come
    /// from one collator, else by <see cref="Compare"/>. The order is <see cref="Compare"/>'s either way. Spans, so a
    /// consumer that decodes its operands into a buffer (the keyed store's key order) makes no string for a key the
    /// sequence's cache holds.</summary>
    internal virtual int CompareByKeys(ReadOnlySpan<char> left, ReadOnlySpan<char> right) => Compare(left.ToString(), right.ToString());

    /// <summary>One operand <paramref name="probe"/> compared against many (a search of an INDEXED file's keys), prepared
    /// once: <see cref="CollationProbe.Against"/> is <see cref="CompareByKeys"/> of a value against it,
    /// with the probe's own work (its key, when the sequence <see cref="SupportsKeys"/>) done here and not per
    /// comparison.</summary>
    internal virtual CollationProbe ProbeOf(ReadOnlySpan<char> probe) => new ComparedProbe(this, probe.ToString());

    /// <summary>The probe of a sequence with no materialized keys: each comparison is <see cref="CompareByKeys"/>.</summary>
    private sealed class ComparedProbe : CollationProbe
    {
        private readonly CobolCollation _sequence;
        private readonly string _probe;

        public ComparedProbe(CobolCollation sequence, string probe)
        {
            _sequence = sequence;
            _probe = probe;
        }

        public override int Against(ReadOnlySpan<char> value) => _sequence.CompareByKeys(value, _probe);
    }

    /// <summary>The materialized key of <paramref name="value"/> under this sequence (its operand rule applied), or
    /// null when <see cref="SupportsKeys"/> is false. Keys of one sequence order exactly as <see cref="Compare"/>.</summary>
    /// <param name="value">The characters of the operand; null counts as empty.</param>
    public virtual Collation.CollationKey? KeyOf(string? value) => null;

    /// <summary>This sequence frozen for one statement or one open file (ISO §2023:14.6.6 GR5, a SORT/MERGE keeps the
    /// collating sequence in effect when it began; a locale switch during its execution has no effect on it, and
    /// §2023:12.4.5.7.4 GR1, an indexed file's key sequence is a fixed file attribute): a table sequence is already immutable
    /// and returns itself; a LOCALE sequence returns itself bound to the locale current now and to one collator.</summary>
    public virtual CobolCollation Snapshot() => this;

    /// <summary>Settle now whatever this sequence settles at its first use: an OPEN asks it of each key's
    /// <see cref="Snapshot"/>, so that a sequence whose locale is not available sets EC-LOCALE-MISSING in the statement that
    /// establishes the key order (ISO §2023:8.2.1; §2023:12.4.5.7.4 GR1) and never in a later one. A table sequence has
    /// nothing to settle.</summary>
    internal virtual void Require() { }

    /// <summary>The sequence an OPEN file's keys are kept in: <see cref="Snapshot"/>, whose comparisons set no exception
    /// condition. A search of the file's trees meets stored keys the statement does not name, and which ones depends on the
    /// shape of the trees, so the condition of ISO §2023:8.8.4.2.11 is asked of the statement's own key, once
    /// (<see cref="RequireOrdered"/>), and never of a comparison inside the store.</summary>
    internal virtual CobolCollation KeyOrderSnapshot() => Snapshot();

    /// <summary>Set the condition this sequence sets for <paramref name="operand"/> when it does not order all of the
    /// operand's characters (ISO §2023:8.8.4.2.11, EC-LOCALE-INCOMPATIBLE): the check a statement makes of its key before it
    /// searches a file by it. A table sequence orders every character.</summary>
    internal virtual void RequireOrdered(ReadOnlySpan<char> operand) { }

    /// <summary>Membership of <paramref name="read"/> in the THROUGH range [<paramref name="lo"/>, <paramref name="hi"/>]
    /// under this sequence (ISO §2023:14.7.8; a level-88 VALUE THRU or an EVALUATE WHEN range). When <paramref name="lo"/>
    /// collates after <paramref name="hi"/> (rule 2) the nonfatal EC-RANGE-INVALID is set and the range is treated as
    /// empty (false); otherwise the inclusive bound test. One implementation for every arm: one copy serves what
    /// an overload per arm would each repeat.</summary>
    /// <param name="read">The characters to test.</param>
    /// <param name="lo">The first value of the range.</param>
    /// <param name="hi">The last value of the range.</param>
    public bool ThruMember(string? read, string? lo, string? hi)
    {
        if (Compare(lo, hi) > 0) { RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.RangeInvalid, CobolString.InvertedRange); return false; }
        return Compare(read, lo) >= 0 && Compare(read, hi) <= 0;
    }
}
