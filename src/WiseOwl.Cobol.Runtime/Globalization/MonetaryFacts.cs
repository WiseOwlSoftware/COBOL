// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Globalization;

/// <summary>
/// The one LC_MONETARY model (ISO/IEC 1989:2023 §2023:8.2.2's field table + §2023:8.2.1's ISO/IEC 9945:2009 clause-7
/// incorporation): the resolved snapshot of one locale's
/// monetary fields, shared by both consumers, <c>CobolLocaleEdit</c> (PICTURE format 2, §2023:13.18.40.5 rules 9/12)
/// and the NUMVAL-C / TEST-NUMVAL-C LOCALE scan (§2023:15.68.3 rule 5b), so editing and recognition read one table
/// and cannot drift. Built from <see cref="LocaleFacts"/> (the one place a <see cref="CultureInfo"/> is read),
/// cached per <see cref="LocaleFacts"/> instance.
/// <para>Every field is a string, not a char (currency symbols, separators and sign strings are routinely
/// multi-character in CLDR data) and every string is normalized by <see cref="LocaleFacts.NormalizeLocaleText(string)"/>
/// (determination L12: strip Unicode Cf, map U+00A0/U+202F/U+2009 to the plain space). Unlike LC_TIME patterns
/// these strings consume character positions of a fixed-width integer-1 item, so a host-varying byte changes the
/// §2023:13.18.40.5 GR14b truncation arithmetic and EC-LOCALE-SIZE itself, the same host-varying-byte failure, in monetary data
/// (fr-FR's mon_thousands_sep is U+00A0 before ICU 72 and U+202F from it; every ar-* currency_symbol carries a
/// trailing U+200F). U+2212 is not mapped, a genuinely different character, not a spacing artifact.</para>
/// <para>Documented .NET-mapping determinations (docs/conformance): <c>int_curr_symbol</c> is
/// <see cref="RegionInfo.ISOCurrencySymbol"/> + one space, and is null for a neutral or invariant culture (no
/// region, the §2023:15.68.3 AR5b.3 international alternative can then never match); <c>int_frac_digits</c> has no
/// .NET carrier and equals <c>frac_digits</c>; <c>positive_sign</c> is .NET's numeric positive sign ("+",
/// POSIX locales usually leave it empty; without it §2023:15.68.3 AR5b.4's positive half and §2023:13.18.40.5 GR13's
/// positive half are dead); the placement conventions come from <see cref="MonetaryPlacement"/>'s derived
/// tables with <c>p_sign_posn</c> = 1.</para>
/// </summary>
public sealed class MonetaryFacts
{
    private MonetaryFacts(LocaleFacts facts)
    {
        var nf = facts.NumberFormat;
        CurrencySymbol = LocaleFacts.NormalizeLocaleText(nf.CurrencySymbol);
        IntCurrencySymbol = facts.Region is { ISOCurrencySymbol.Length: 3 } r ? r.ISOCurrencySymbol + " " : null;
        DecimalPoint = LocaleFacts.NormalizeLocaleText(nf.CurrencyDecimalSeparator);
        ThousandsSep = LocaleFacts.NormalizeLocaleText(nf.CurrencyGroupSeparator);
        // mon_grouping: .NET CurrencyGroupSizes → the POSIX right-to-left list (measured semantics): {3} = 3
        // repeating; {3,2} = 3 then 2 repeating; a trailing 0 = "no further grouping" (POSIX CHAR_MAX); {0} = no
        // grouping at all.
        int[] sizes = nf.CurrencyGroupSizes;
        GroupStops = sizes.Length > 0 && sizes[^1] == 0;
        GroupSizes = GroupStops ? [.. sizes[..^1]] : [.. sizes];
        FracDigits = nf.CurrencyDecimalDigits;
        PositiveSign = LocaleFacts.NormalizeLocaleText(nf.PositiveSign);
        NegativeSign = LocaleFacts.NormalizeLocaleText(nf.NegativeSign);
        int pp = nf.CurrencyPositivePattern, np = nf.CurrencyNegativePattern;
        Positive = pp >= 0 && pp < MonetaryPlacement.PositiveByPattern.Length
            ? MonetaryPlacement.PositiveByPattern[pp]
            : new MonetaryConvention(true, 0, 1);
        Negative = np >= 0 && np < MonetaryPlacement.NegativeByPattern.Length
            ? MonetaryPlacement.NegativeByPattern[np]
            : new MonetaryConvention(true, 0, 1);
    }

    /// <summary>POSIX <c>currency_symbol</c>, the local currency string, normalized (L12). Determination: this
    /// (never <c>int_curr_symbol</c>) is what a format-2 edit emits, §2023:13.18.40.5 GR9 gives the locale "the
    /// position, length, and character(s)" without choosing between §2023:8.2.2's two symbols; recognition
    /// (§2023:15.68.3 AR5b.3) matches either.</summary>
    public string CurrencySymbol { get; }

    /// <summary>POSIX <c>int_curr_symbol</c>: the region's ISO 4217 code + one space, or null for a neutral or
    /// invariant culture. §2023:15.68.3 AR5b.3 only ever matches "the first three characters".</summary>
    public string? IntCurrencySymbol { get; }

    /// <summary>POSIX <c>mon_decimal_point</c> (§2023:8.2.2 "decimal delimiter"), normalized.</summary>
    public string DecimalPoint { get; }

    /// <summary>POSIX <c>mon_thousands_sep</c> (§2023:8.2.2 "string used to group digits to the left of the decimal
    /// delimiter"), normalized; may be empty (no grouping separator exists then).</summary>
    public string ThousandsSep { get; }

    /// <summary>POSIX <c>mon_grouping</c> as group sizes applied right to left from the decimal delimiter; the
    /// last element repeats unless <see cref="GroupStops"/>. Empty = no grouping.</summary>
    public ImmutableArray<int> GroupSizes { get; }

    /// <summary>True when the size list terminates (POSIX CHAR_MAX; .NET trailing 0): digits left of the listed
    /// groups are not grouped further.</summary>
    public bool GroupStops { get; }

    /// <summary>The size of the digit group at right-to-left index <paramref name="g"/> (0 = the group nearest the
    /// decimal delimiter) under POSIX <c>mon_grouping</c> (§2023:8.2.2 "size of each group of digits"): the listed size,
    /// the last listed size repeated past the list, or 0 = "no such group" (the list terminated,
    /// <see cref="GroupStops"/>, or there is no grouping at all), in which case every digit further left is
    /// ungrouped. The one reading of the size list: format-2 editing's separator placement
    /// (<c>CobolLocaleEdit</c>, §2023:13.18.40.5 GR12), its de-edit (§2023:14.6.13.2 GR4) and the NUMVAL-C LOCALE scan
    /// (§2023:15.68.3 AR5b.6) all walk it through here.</summary>
    /// <param name="g">The 0-based index of the group, counted from the decimal delimiter to the left.</param>
    public int GroupSize(int g)
    {
        if (ThousandsSep.Length == 0 || GroupSizes.Length == 0) return 0;
        if (g < GroupSizes.Length) return Math.Max(GroupSizes[g], 0);
        return GroupStops ? 0 : Math.Max(GroupSizes[^1], 0);
    }

    /// <summary>Is <paramref name="groups"/>, the digit counts of an integer part's runs, left to right, split at
    /// its <c>mon_thousands_sep</c> occurrences (so <c>groups.Length - 1</c> separators), grouped "in accordance
    /// with locale fields mon_thousands_sep and mon_grouping" (§2023:15.68.3 AR5b.6)? With
    /// <paramref name="complete"/> the runs are the whole integer part and must be exactly the mon_grouping
    /// grouping of its digits: every run but the leftmost is its group's size and the leftmost is 1..its size
    /// (any length once the list has terminated). Without it the runs are a prefix still being scanned (the last
    /// run may be short and further groups may follow) and the answer is whether some completion is grouped.
    /// No separator at all (one run) is always admitted: r5b.6 "may contain". Determination:
    /// once a separator appears, every mon_grouping position carries one, a partially grouped run ("1234 567"
    /// under fr-FR) is not in accordance with the size list; the reading "each separator at SOME legal boundary"
    /// is rejected.</summary>
    /// <param name="groups">The digit counts of the runs, from left to right.</param>
    /// <param name="complete">Whether the runs are the whole integer part.</param>
    public bool GroupingAdmits(ReadOnlySpan<int> groups, bool complete)
    {
        int k = groups.Length - 1;                                          // separators
        if (k <= 0) return true;
        if (complete) return GroupingFits(groups, k, complete: true);
        for (int top = k; top <= k + GroupSizes.Length + 1; top++)          // past the list every size repeats
            if (GroupingFits(groups, top, complete: false)) return true;
        return false;
    }

    /// <summary>Are <paramref name="groups"/> (as for <see cref="GroupingAdmits"/>, the whole integer part) exactly
    /// what format-2 editing writes: every mon_grouping position carries a separator, so a run of more digits
    /// than the first group's size with no separator is not a possible result either (the §2023:14.6.13.2 GR4 de-edit;
    /// §2023:13.18.40.5 GR12 always inserts them).</summary>
    /// <param name="groups">The digit counts of the runs, from left to right.</param>
    public bool GroupingIsExact(ReadOnlySpan<int> groups)
    {
        int k = groups.Length - 1;
        if (k > 0) return GroupingFits(groups, k, complete: true);
        int first = GroupSize(0);
        return first == 0 || groups[0] <= first;
    }

    /// <summary>Do <paramref name="groups"/> fit a grouped number whose leftmost group has right-to-left index
    /// <paramref name="top"/>?</summary>
    private bool GroupingFits(ReadOnlySpan<int> groups, int top, bool complete)
    {
        int k = groups.Length - 1;
        int lead = GroupSize(top);
        if (groups[0] < 1 || (lead > 0 && groups[0] > lead)) return false;  // leftmost: 1..size, or unbounded
        for (int j = 1; j < k; j++)
        {
            int sz = GroupSize(top - j);
            if (sz <= 0 || groups[j] != sz) return false;
        }
        int last = GroupSize(top - k);
        if (last <= 0) return false;
        return complete ? top == k && groups[k] == last : groups[k] <= last;
    }

    /// <summary>POSIX <c>frac_digits</c> / <c>int_frac_digits</c> (one .NET carrier for both, documented limit).
    /// A recognition input only (§2023:15.68.3 AR5b.5): no format-2 editing rule reads it, §2023:13.18.40.5 GR12 takes
    /// only the separators and group sizes from LC_MONETARY, and the fraction width is the picture's.</summary>
    public int FracDigits { get; }

    /// <summary>POSIX <c>positive_sign</c> (§2023:8.2.2), normalized: .NET's numeric positive sign stands in.</summary>
    public string PositiveSign { get; }

    /// <summary>POSIX <c>negative_sign</c> (§2023:8.2.2), normalized. Not always U+002D (sv-SE: U+2212), and when the
    /// negative convention's <c>SignPosn</c> is 0, the parentheses are the convention and this string is unused.</summary>
    public string NegativeSign { get; }

    /// <summary>The nonnegative placement convention: (<c>p_cs_precedes</c>, <c>p_sep_by_space</c>) derived from
    /// <see cref="NumberFormatInfo.CurrencyPositivePattern"/>, <c>p_sign_posn</c> the determined constant 1.</summary>
    public MonetaryConvention Positive { get; }

    /// <summary>The negative placement convention: (<c>n_cs_precedes</c>, <c>n_sep_by_space</c>,
    /// <c>n_sign_posn</c>) derived from <see cref="NumberFormatInfo.CurrencyNegativePattern"/>.</summary>
    public MonetaryConvention Negative { get; }

    private static readonly System.Runtime.CompilerServices.ConditionalWeakTable<LocaleFacts, MonetaryFacts> s_cache = new();

    /// <summary>The monetary snapshot of one locale's facts (cached per <see cref="LocaleFacts"/> instance).</summary>
    /// <param name="facts">The locale's facts.</param>
    public static MonetaryFacts Of(LocaleFacts facts) => s_cache.GetValue(facts, static f => new MonetaryFacts(f));

    /// <summary>Resolve the named-else-current LC_MONETARY locale at the time of use (§2023:13.18.40.5 GR11 / §2023:14.6.6 GR6 for the
    /// edit; §2023:15.68.3 AR5a for NUMVAL-C, "If locale-name-1 is not specified, category LC_MONETARY in the current
    /// locale is used") through the one §2023:8.2.1 gate (<see cref="LocaleFacts.Require"/>): an unavailable locale is
    /// EC-LOCALE-MISSING (checking-gated; the root's monetary content stands when checking is off), incomplete
    /// content EC-LOCALE-INVALID (the invariant stand-in stands).</summary>
    /// <param name="localeTag">The locale the statement names, or null for the current one of LC_MONETARY.</param>
    /// <param name="operation">The name of the operation, for the message.</param>
    /// <param name="rule">The citation that requires the locale, for the message.</param>
    public static MonetaryFacts Require(string? localeTag, string operation, string rule)
    {
        string tag = localeTag ?? RunUnit.Current.Locale.Current(LocaleCategory.Monetary);
        var facts = LocaleFacts.For(tag).Require(LocaleCategory.Monetary, operation, rule) ?? LocaleFacts.Root;
        return Of(facts);
    }
}
