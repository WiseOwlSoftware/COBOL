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
/// <item><see cref="Standard"/> — the ISO/IEC 14651-style four-level ordering STANDARD-COMPARE's default table
/// "ISO 14651_2020_TABLE1" names: variable characters ignored through level 3 and weighted at level 4
/// (<see cref="AlternateHandling.Shifted"/>, <see cref="CollationStrength.Quaternary"/>); <see cref="Standard"/>
/// with an explicit level for its ordering-level argument.</item>
/// <item><see cref="For"/> — any table at full settings, cached per (table, options); a locale's table and settings
/// come from the locale resolver (<c>Locale.LocaleCollationResolver</c>), which sits above this core (kb/Work PB6425).</item>
/// </list>
/// ⚖ Conformance statement, verbatim (owner decision Q4, 2026-08-18): "Implements collation behavior consistent
/// with ISO/IEC 14651 through derived tables and CLDR/UCA data."
/// </summary>
public static class CollationEngine
{
    private static readonly Lazy<Collator> s_standard = new(
        () => new Collator(CollationTable.Root, CollationStrength.Quaternary, AlternateHandling.Shifted),
        LazyThreadSafetyMode.ExecutionAndPublication);
    private static readonly ConcurrentDictionary<(CollationTable Table, CollationOptions Options), Collator> s_collators = new();

    /// <summary>The per-(table, level) shifted collators <see cref="OrderingAtLevel"/> hands out: STANDARD-COMPARE asks once
    /// per call, so the configuration is built once per pair, never a <see cref="CollationOptions"/> per call (kb/Work PB2763).</summary>
    private static readonly ConcurrentDictionary<(CollationTable Table, int Level), Collator> s_orderingLevels = new();

    /// <summary>The CLDR root default — root table, tertiary strength, non-ignorable variables.</summary>
    public static Collator Root => Collator.Root;

    /// <summary>The ISO/IEC 14651-style default: root table, all four levels, variables shifted to level 4.</summary>
    public static Collator Standard => s_standard.Value;

    /// <summary>Compare two texts under the CLDR root default: &lt;0, 0, &gt;0.</summary>
    public static int Compare(string? a, string? b) => Root.Compare(a, b);

    /// <summary>Compare two texts under the root table at an explicit strength and alternate handling.</summary>
    public static int Compare(string? a, string? b, CollationStrength strength, AlternateHandling alternate = AlternateHandling.NonIgnorable) =>
        Cached(CollationTable.Root, strength, alternate).Compare(a, b);

    /// <summary>The 14651-style ordering of <paramref name="table"/> at ordering level <paramref name="level"/> (1–4;
    /// STANDARD-COMPARE's argument-4), variables shifted: the levels above <paramref name="level"/> do not distinguish.
    /// The root table's level 4 is <see cref="Standard"/> itself. Cached per (table, level).</summary>
    public static Collator OrderingAtLevel(CollationTable table, int level)
    {
        ArgumentNullException.ThrowIfNull(table);
        if (level is < 1 or > 4) throw new ArgumentOutOfRangeException(nameof(level), level, "ordering level must be 1..4");
        return s_orderingLevels.GetOrAdd((table, level),
            static k => Cached(k.Table, (CollationStrength)k.Level, AlternateHandling.Shifted));
    }

    /// <summary>The cached collator for a table and full settings.</summary>
    public static Collator For(CollationTable table, CollationOptions options)
    {
        ArgumentNullException.ThrowIfNull(table);
        ArgumentNullException.ThrowIfNull(options);
        return options.IsPlain ? Cached(table, options.Strength, options.Alternate)
            : s_collators.GetOrAdd((table, options), static k => new Collator(k.Table, k.Options));
    }

    /// <summary>True when the text is well-formed UTF-16 (no unpaired surrogate) — the derived table orders every
    /// well-formed text; see <see cref="Collator.IsWellFormed"/>.</summary>
    public static bool IsWellFormed(ReadOnlySpan<char> text) => Collator.IsWellFormed(text);

    private static Collator Cached(CollationTable table, CollationStrength strength, AlternateHandling alternate)
    {
        if (ReferenceEquals(table, CollationTable.Root))
        {
            if (strength == CollationStrength.Tertiary && alternate == AlternateHandling.NonIgnorable) return Collator.Root;
            if (strength == CollationStrength.Quaternary && alternate == AlternateHandling.Shifted) return Standard;
        }
        return s_collators.GetOrAdd((table, new CollationOptions(strength, alternate)), static k => new Collator(k.Table, k.Options));
    }
}
