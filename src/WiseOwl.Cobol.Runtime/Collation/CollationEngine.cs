// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Collation;

/// <summary>
/// The collator factory of WiseOwl COBOL's collation subsystem — the configurations a COBOL program reaches, each a
/// cached, thread-safe <see cref="Collator"/> over the derived <see cref="CollationTable"/>:
/// <list type="bullet">
/// <item><see cref="Compare(string?,string?)"/> / <see cref="Root"/> — the CLDR root order (tertiary, non-ignorable),
/// the order ICU gives an untailored locale.</item>
/// <item><see cref="OrderingAtLevel"/> — STANDARD-COMPARE's ISO/IEC 14651-style ordering of an ordering table (an edition's
/// <see cref="DefaultOrderingTable"/>, or a locale's table) at an ordering level: spaces, punctuation and symbols other than
/// currency signs ignored through level 3 and weighted at level 4 (<see cref="CollationOptions.Standard"/>).</item>
/// <item><see cref="For"/> — any table at full settings, cached per (table, options); a locale's table and settings
/// come from the locale resolver (<c>Locale.LocaleCollationResolver</c>), which sits above this core.</item>
/// </list>
/// ⚖ Conformance statement, verbatim (owner decision Q4): "Implements collation behavior consistent
/// with ISO/IEC 14651 through derived tables and CLDR/UCA data."
/// </summary>
public static class CollationEngine
{
    private static readonly ConcurrentDictionary<(CollationTable Table, CollationOptions Options), Collator> s_collators = new();

    /// <summary>The per-(table, level) shifted collators <see cref="OrderingAtLevel"/> hands out: STANDARD-COMPARE asks once
    /// per call, so the configuration is built once per pair, never a <see cref="CollationOptions"/> per call.</summary>
    private static readonly ConcurrentDictionary<(CollationTable Table, int Level), Collator> s_orderingLevels = new();

    /// <summary>The CLDR root default — root table, tertiary strength, non-ignorable variables.</summary>
    public static Collator Root => Collator.Root;

    /// <summary>Compare two texts under the CLDR root default: &lt;0, 0, &gt;0.</summary>
    public static int Compare(string? a, string? b) => Root.Compare(a, b);

    /// <summary>Compare two texts under the root table at an explicit strength and alternate handling.</summary>
    public static int Compare(string? a, string? b, CollationStrength strength, AlternateHandling alternate = AlternateHandling.NonIgnorable) =>
        Cached(CollationTable.Root, strength, alternate).Compare(a, b);

    /// <summary>The 14651-style ordering of <paramref name="table"/> at ordering level <paramref name="level"/> (1–4;
    /// STANDARD-COMPARE's argument-4), variables shifted: the levels above <paramref name="level"/> do not distinguish.
    /// Cached per (table, level).</summary>
    public static Collator OrderingAtLevel(CollationTable table, int level)
    {
        ArgumentNullException.ThrowIfNull(table);
        if (level is < 1 or > 4) throw new ArgumentOutOfRangeException(nameof(level), level, "ordering level must be 1..4");
        return s_orderingLevels.GetOrAdd((table, level),
            static k => For(k.Table, CollationOptions.Standard with { Strength = (CollationStrength)k.Level }));
    }

    /// <summary>The cached collator for a table and full settings.</summary>
    public static Collator For(CollationTable table, CollationOptions options)
    {
        ArgumentNullException.ThrowIfNull(table);
        ArgumentNullException.ThrowIfNull(options);
        return options.IsPlain ? Cached(table, options.Strength, options.Alternate)
            : s_collators.GetOrAdd((table, options), static k => new Collator(k.Table, k.Options));
    }


    private static Collator Cached(CollationTable table, CollationStrength strength, AlternateHandling alternate)
    {
        if (ReferenceEquals(table, CollationTable.Root) && strength == CollationStrength.Tertiary && alternate == AlternateHandling.NonIgnorable)
            return Collator.Root;
        return s_collators.GetOrAdd((table, new CollationOptions(strength, alternate)), static k => new Collator(k.Table, k.Options));
    }
}
