// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;

namespace WiseOwl.Cobol.Runtime.Collation;

/// <summary>
/// The collator factory of Wise Owl COBOL's collation subsystem, the configurations a COBOL program reaches, each a
/// cached, thread-safe <see cref="Collator"/> over the derived <see cref="CollationTable"/>
/// (<see cref="Collator.Root"/> is the CLDR root order, the order ICU gives an untailored locale):
/// <list type="bullet">
/// <item><see cref="OrderingAtLevel"/>, STANDARD-COMPARE's ISO/IEC 14651-style ordering of an ordering table (an edition's
/// <see cref="DefaultOrderingTable"/>, or a locale's table) at an ordering level: spaces, punctuation and symbols other than
/// currency signs ignored through level 3 and weighted at level 4 (<see cref="CollationOptions.Standard"/>).</item>
/// <item><see cref="For"/>, any table at full settings, cached per (table, options); a locale's table and settings
/// come from the locale resolver (<c>Locale.LocaleCollationResolver</c>), which sits above this core.</item>
/// </list>
/// Conformance statement, verbatim: "Implements collation behavior consistent
/// with ISO/IEC 14651 through derived tables and CLDR/UCA data."
/// </summary>
public static class CollationEngine
{
    private static readonly ConcurrentDictionary<(CollationTable Table, CollationOptions Options), Collator> s_collators = new();

    /// <summary>The per-(table, level) shifted collators <see cref="OrderingAtLevel"/> hands out: STANDARD-COMPARE asks once
    /// per call, so the configuration is built once per pair, never a <see cref="CollationOptions"/> per call.</summary>
    private static readonly ConcurrentDictionary<(CollationTable Table, int Level), Collator> s_orderingLevels = new();

    /// <summary>The 14651-style ordering of <paramref name="table"/> at ordering level <paramref name="level"/> (1-4;
    /// STANDARD-COMPARE's argument-4), variables shifted: the levels above <paramref name="level"/> do not distinguish.
    /// Cached per (table, level).</summary>
    /// <param name="table">The ordering table.</param>
    /// <param name="level">How many levels take part, 1 to 4.</param>
    public static Collator OrderingAtLevel(CollationTable table, int level)
    {
        ArgumentNullException.ThrowIfNull(table);
        if (level is < 1 or > 4) throw new ArgumentOutOfRangeException(nameof(level), level, "ordering level must be 1..4");
        return s_orderingLevels.GetOrAdd((table, level),
            static k => For(k.Table, CollationOptions.Standard with { Strength = (CollationStrength)k.Level }));
    }

    /// <summary>The cached collator for a table and full settings.</summary>
    /// <param name="table">The collation table.</param>
    /// <param name="options">The settings of every comparison the collator makes.</param>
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
