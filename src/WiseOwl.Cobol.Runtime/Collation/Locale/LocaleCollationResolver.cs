// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Collections.Frozen;
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime.Collation.Locale;

/// <summary>
/// What a locale tag or an <c>ORDER TABLE</c> name means to the collation subsystem (kb/Work PB6425): the tag's CLDR
/// collation (its file along the parent chain, its <c>-u-co-</c> type and <c>-u-</c> settings — <see cref="CldrLocaleLoader"/>,
/// <see cref="CldrTailoringBuilder"/>) over the root table, then the site's numeric <see cref="TailoringRules"/>
/// (<c>.tailor</c>) layered on top, resolved once per canonical tag and cached; the ONE known-locale rule
/// (<see cref="IsKnownLocale"/>); and the resolution of an <c>ORDER TABLE … IS literal</c> name
/// (<see cref="TryGetOrderingTable"/>). It sits ABOVE the table and collator core: it asks
/// <see cref="CollationEngine.For"/> for a collator, and the core names neither the CLDR loader nor this resolver.
/// </summary>
public static class LocaleCollationResolver
{
    /// <summary>The name of the default ordering table STANDARD-COMPARE uses in the current edition (ISO/IEC 1989:2023
    /// §2023:15.85.3 AR5) — the spelling the standard gives; matched through <see cref="IsDefaultOrderingTableName"/>.</summary>
    public const string DefaultOrderingTableName = "ISO 14651_2020_TABLE1";

    /// <summary>The default ordering table's name in EACH edition that has STANDARD-COMPARE and the ORDER TABLE clause — the name
    /// the edition's own text gives, because the edition names the table of ITS ISO/IEC 14651: 'ISO14651_2002_TABLE1' of
    /// ISO/IEC 14651:2001 (§2002:15.69.2 AR4, the 2002 text of FUNCTION STANDARD-COMPARE), 'ISO14651_2010_TABLE1' of ISO/IEC
    /// 14651:2011 (§2014:15.79.2 AR5; its SPECIAL-NAMES NOTE writes 'ISO_14651_2010_TABLE1', the same name with the separator)
    /// and 'ISO 14651_2020_TABLE1' (<see cref="DefaultOrderingTableName"/>). One derived table (<see cref="CollationTable.Root"/>,
    /// the CLDR/UCA data ISO/IEC 14651's Common Template Table is kept synchronized with) is the default table of every
    /// edition (owner decision Q4, 2026-08-18; kb/Work PB5720): the clause's literal-9 content is the implementor's
    /// (§2002:12.2.6.3 GR17, §2014:12.3.6.3 GR17, §2023:12.3.7.4 GR17), so every edition's name resolves.</summary>
    public static readonly IReadOnlyList<string> DefaultOrderingTableNames =
        ["ISO14651_2002_TABLE1", "ISO14651_2010_TABLE1", DefaultOrderingTableName];

    /// <summary>Each locale's resolution, keyed by its canonical tag (<see cref="LocaleTag.Canonical"/>) and compared
    /// ordinally: the one spelling of a locale is the one key (kb/Work PB2763).</summary>
    private static readonly ConcurrentDictionary<string, ResolvedLocaleCollation> s_locales = new(StringComparer.Ordinal);

    /// <summary>Bumped by every <see cref="ClearLocaleCache"/>: a holder of a resolution (a named <c>IS LOCALE</c>
    /// sequence) keeps it while the generation it was resolved in is current.</summary>
    private static int s_generation;

    /// <summary>Each <c>ORDER TABLE</c> literal's resolution (<see cref="TryGetOrderingTable"/>), keyed by the literal as
    /// written: null is "not a supported ordering table". The literal is a compile-time constant, so a program resolves it
    /// once, not once per STANDARD-COMPARE call; <see cref="ClearLocaleCache"/> forgets it with the locales (kb/Work PB2763).</summary>
    private static readonly ConcurrentDictionary<string, CollationTable?> s_orderingTables = new(StringComparer.Ordinal);

    /// <summary>The canonical forms of the <see cref="DefaultOrderingTableNames"/>, computed once (kb/Work PB2763, PB5720).</summary>
    private static readonly FrozenSet<string> s_defaultOrderingTableCanons =
        DefaultOrderingTableNames.Select(CanonicalOrderingTableName).ToFrozenSet(StringComparer.Ordinal);

    /// <summary>The materialized key of <paramref name="text"/> under a locale's collation (null/empty/"root" = the
    /// root order), through that collator's <see cref="Cache.CollationKeyCache"/> — build once, compare many times.</summary>
    public static CollationKey GetKey(string? text, string? localeTag = null) =>
        Cache.CollationKeyCache.For(ForLocale(localeTag)).GetKey(text);

    /// <summary>The collator of a locale ("es-ES", "fr_FR", "en", "de-u-co-phonebk", …): the locale's CLDR collation
    /// plus its <c>.tailor</c> layer (<see cref="ResolveLocale"/>) at the locale's own settings, or at the given
    /// strength / alternate handling where stated. Null/empty/"root" is the root order. Cached.</summary>
    public static Collator ForLocale(string? localeTag, CollationStrength? strength = null, AlternateHandling? alternate = null)
    {
        var r = ResolveLocale(localeTag);
        if (strength is null && alternate is null) return r.Collator;
        return CollationEngine.For(r.Table, r.Options with { Strength = strength ?? r.Options.Strength, Alternate = alternate ?? r.Options.Alternate });
    }

    /// <summary>The (cached) table of a locale — the root table when the locale has no tailoring.</summary>
    public static CollationTable TableForLocale(string? localeTag) => ResolveLocale(localeTag).Table;

    /// <summary>Resolve (once per locale; cached) what a locale tag means to the engine: the CLDR collation of the tag
    /// (<see cref="CldrLocaleLoader.ResolveCollation"/> → <see cref="CldrTailoringBuilder"/>) over the root table,
    /// then the site's numeric tailoring for the tag or its language (<see cref="TailoringRules.ForLocale"/>) on top,
    /// the settings the CLDR collation and the tag's <c>-u-</c> keys declare, and whether the locale is available
    /// (<see cref="IsKnownLocale"/>). Any spelling of one tag is one locale: the cache is keyed by
    /// <see cref="LocaleTag.Canonical"/>, so "es_es", "es-ES" and " ES-es " share one resolution, and a caller that already
    /// holds the canonical spelling (a run unit's current locale, a SPECIAL-NAMES locale's tag) pays one lookup and no
    /// parse. Null/empty/"root"/"und" is the root order. Collation data that cannot be used (a malformed or stale site
    /// file) is never a silent fallback and never an exception: the resolution carries it as
    /// <see cref="ResolvedLocaleCollation.Failure"/> over the root order.</summary>
    public static ResolvedLocaleCollation ResolveLocale(string? localeTag) =>
        localeTag is not null && s_locales.TryGetValue(localeTag, out var resolved) ? resolved
            : s_locales.GetOrAdd(LocaleTag.Parse(localeTag).Canonical, static t => Resolve(t));

    /// <summary>⛔ THE ONE CATCH OF THE RESOLUTION PATH (kb/Work PB2773). Every data problem below it — the CLDR loader,
    /// the tailoring builder, the <c>.tailor</c> reader, <see cref="CollationTable.WithTailoring"/> — raises
    /// <see cref="LocaleCollationException"/>, and this records it (cached like any resolution, so a broken file is
    /// read once) instead of letting a compile, a run unit's start-up or a comparison die of it.</summary>
    private static ResolvedLocaleCollation Resolve(string tag)
    {
        try
        {
            var selection = CldrLocaleLoader.ResolveCollation(tag);
            var built = CldrTailoringBuilder.Build(selection, tag.Length == 0 ? "root" : tag);
            var table = built.Table;
            string baseTag = selection.Tag.BaseTag;
            var rules = tag.Length == 0 ? null : TailoringRules.ForLocale(baseTag);
            if (rules is not null) table = table.WithTailoring(rules);
            return new ResolvedLocaleCollation(tag, table, built.Options, selection, rules, built.Unsupported, built.Notes)
            {
                IsAvailable = LocaleTag.Parse(tag).IsWellFormed && IsAvailable(baseTag, rules),
            };
        }
        catch (LocaleCollationException failure)
        {
            // A locale whose resolution failed is not available, WHICHEVER source would otherwise make it known: its own
            // CLDR file can be sound while the site's .tailor layered over it is stale or malformed, and answering
            // available then would compare in the root order this failed resolution carries, silently (kb/Work PB2773,
            // train 1055 review).
            var rootOrder = new CldrCollationSelection(CldrLocaleTag.Parse(tag), null, null, null, "standard", []);
            return new ResolvedLocaleCollation(tag, CollationTable.Root, CollationOptions.Default, rootOrder, null,
                [failure.Message], []) { Failure = failure, IsAvailable = false };
        }
    }

    /// <summary>The known-locale rule over a resolution that succeeded, for a well-formed tag (<see cref="LocaleTag.IsWellFormed"/>:
    /// "es-ES@foo" — an <c>@modifier</c> that is no collation type, L1 — names no locale even though its language has a
    /// <c>.tailor</c>; see <see cref="IsKnownLocale"/>): the root; a <c>.tailor</c> for the tag or its language
    /// (<paramref name="rules"/>, which the resolution already found); a CLDR collation file of the base tag's own (never
    /// the parent chain alone); a culture .NET recognizes.</summary>
    private static bool IsAvailable(string baseTag, TailoringRules? rules) =>
        baseTag.Length == 0 || rules is not null || CldrLocaleLoader.LoadExact(baseTag) is not null
        || LocaleTag.PredefinedCulture(baseTag) is not null;

    /// <summary>The generation of the locale caches: <see cref="ClearLocaleCache"/> moves it, so a resolution held across
    /// uses (a named <c>IS LOCALE</c> sequence's) is resolved again once it is no longer current.</summary>
    public static int LocaleGeneration => Volatile.Read(ref s_generation);

    /// <summary>Forget every resolved locale (a test that writes a tailoring or CLDR file at run time). Tables already
    /// handed out stay valid; the next resolution re-reads the sources.</summary>
    public static void ClearLocaleCache()
    {
        s_locales.Clear();
        s_orderingTables.Clear();
        CldrLocaleLoader.ClearCache();
        Interlocked.Increment(ref s_generation);
    }

    /// <summary>Resolve an <c>ORDER TABLE ordering-name IS literal</c> name (§2023:12.3.7 / §2023:15.85): the standard's
    /// default table name (→ the root table), or a locale tag — one with CLDR collation data (its file, or a parent's;
    /// a <c>-u-co-</c> type is honored), one with a site <c>.tailor</c>, or one .NET recognizes whose order is the root
    /// order. Anything else is not a supported ordering table (→ EC-ORDER-NOT-SUPPORTED at the reference, §2023:15.85.4 RV2) —
    /// and so is a locale whose site collation data cannot be used, whose reason is
    /// <c>ResolveLocale(name).</c><see cref="ResolvedLocaleCollation.Failure"/> (kb/Work PB2773).</summary>
    public static bool TryGetOrderingTable(string? name, out CollationTable table)
    {
        table = CollationTable.Root;
        if (string.IsNullOrWhiteSpace(name)) return false;
        if (s_orderingTables.GetOrAdd(name, static n => ResolveOrderingTable(n)) is not { } resolved) return false;
        table = resolved;
        return true;
    }

    /// <summary>The one resolution <see cref="TryGetOrderingTable"/> memoizes: the table, or null when the name is not a
    /// supported ordering table.</summary>
    private static CollationTable? ResolveOrderingTable(string name)
    {
        if (IsDefaultOrderingTableName(name)) return CollationTable.Root;
        var resolved = ResolveLocale(name);
        return resolved.IsAvailable ? resolved.Table : null;
    }

    /// <summary>Is <paramref name="localeTag"/> a locale this implementation KNOWS — one with a CLDR collation file of
    /// its own (or of its region-less form, since a site may pass "de-AT" where CLDR has "de_AT" and .NET agrees), a
    /// <c>.tailor</c> for the tag or its language, or a culture .NET recognizes? The CLDR parent CHAIN alone does not
    /// make a tag known: "NO SUCH TABLE" parses as the tag <c>no-Such-TABLE</c>, whose chain reaches Norwegian's
    /// file — an <c>ORDER TABLE</c> literal or a LOCALE name that names nothing must stay unknown
    /// (EC-ORDER-NOT-SUPPORTED; an unselectable locale). The ONE rule <see cref="TryGetOrderingTable"/>,
    /// <see cref="LocaleIdentification.IsAvailable"/> and <see cref="Locale.LocaleManager"/> share, decided once per
    /// locale by its resolution (<see cref="ResolvedLocaleCollation.IsAvailable"/>); a <c>-u-</c> extension is ignored
    /// for the test and honored by the resolution. Null/empty/"root" is known (the root order). A locale whose own site
    /// data cannot be read is NOT known — it is not available in this operating environment (kb/Work PB2773).</summary>
    public static bool IsKnownLocale(string? localeTag) => ResolveLocale(localeTag).IsAvailable;

    /// <summary>One of the <see cref="DefaultOrderingTableNames"/> — case-insensitive, with every space and underscore ignored
    /// ("ISO 14651_2020_TABLE1", "iso_14651_2020_table1" and "ISO14651_2002_TABLE1" all name a default table).</summary>
    public static bool IsDefaultOrderingTableName(string name) => s_defaultOrderingTableCanons.Contains(CanonicalOrderingTableName(name));

    private static string CanonicalOrderingTableName(string name) =>
        string.Concat(name.Split([' ', '_'], StringSplitOptions.RemoveEmptyEntries)).ToUpperInvariant();

}
