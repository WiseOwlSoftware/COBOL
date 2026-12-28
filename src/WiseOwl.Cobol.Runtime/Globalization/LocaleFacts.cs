// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Globalization;

/// <summary>
/// The resolved snapshot of one locale's COBOL-relevant categories (ISO/IEC 1989:2023 §2023:8.2.1, LC_COLLATE,
/// LC_CTYPE, LC_MONETARY, LC_TIME): the one place a <see cref="CultureInfo"/> is read for a locale, cached per tag. LC_COLLATE is not read
/// from .NET, it is Wise Owl COBOL's own derived CLDR/UCA engine (<see cref="CollationEngine"/>; <see cref="Collate"/>
/// is the tag the engine resolves); the other three categories are .NET culture data: LC_CTYPE the
/// <see cref="TextInfo"/> (determination L9, simple 1:1 case mapping), LC_MONETARY the <see cref="NumberFormatInfo"/>
/// currency fields + <see cref="RegionInfo"/>, LC_TIME the <see cref="DateTimeFormatInfo"/> with determination L10:
/// ISO 9945's <c>d_fmt</c> is the culture's <see cref="DateTimeFormatInfo.ShortDatePattern"/> and <c>t_fmt</c> its
/// <see cref="DateTimeFormatInfo.LongTimePattern"/> (the pattern that carries seconds, §2023:15.53.4 RV2 requires "hours,
/// minutes, and seconds").
/// <para><b>Availability vs content.</b> §2023:8.2.1: "If the locale is not found during an operation requiring a locale,
/// the EC-LOCALE-MISSING exception condition is set to exist … If the locale content is invalid or incomplete during
/// an operation using a locale, the EC-LOCALE-INVALID exception condition is set to exist". A locale is available by
/// the one known-locale rule (<see cref="LocaleIdentification.IsAvailable"/>, its own CLDR collation data, a site
/// tailoring, or a culture .NET recognizes); its culture data (LC_CTYPE / LC_MONETARY / LC_TIME) comes from the
/// nearest .NET culture of its tag (the tag, then its parents, <c>sr-Latn-RS</c> → <c>sr-Latn</c> → <c>sr</c>),
/// and when no ancestor is a predefined .NET culture the content is incomplete: <see cref="HasCultureData"/> is
/// false, the invariant culture's fields stand in, and an operation that needs the category raises
/// EC-LOCALE-INVALID (gated; with checking off the invariant-formatted result stands). Under .NET's invariant
/// globalization mode every culture collapses to the invariant one: detected once (<see cref="InvariantMode"/>),
/// and every non-root locale's culture data is then incomplete for the same reason. <see cref="Require"/> is the
/// one place both conditions are raised: every operation that needs a category (the LOCALE functions, the case
/// functions and class tests under a CHARACTER CLASSIFICATION, PICTURE format 2) asks it when it uses the locale.</para>
/// </summary>
public sealed class LocaleFacts
{
    /// <summary>Each locale's facts, keyed by its canonical tag (<see cref="LocaleTag.Canonical"/>), compared ordinally.</summary>
    private static readonly ConcurrentDictionary<string, LocaleFacts> s_cache = new(StringComparer.Ordinal);

    /// <summary>True when the process runs in .NET invariant globalization mode (every culture is the invariant
    /// one, probed once through the runtime switch and a culture-data probe).</summary>
    public static bool InvariantMode { get; } = DetectInvariantMode();

    private LocaleFacts(string tag, CultureInfo culture, bool hasCultureData)
    {
        Collate = tag;
        Culture = culture;
        HasCultureData = hasCultureData;
        IsAvailable = tag.Length == 0 || LocaleIdentification.IsAvailable(tag);
        DateTimeFormat = culture.DateTimeFormat;
        NumberFormat = culture.NumberFormat;
        TextInfo = culture.TextInfo;
        try { Region = culture.IsNeutralCulture || culture.Equals(CultureInfo.InvariantCulture) ? null : new RegionInfo(culture.Name); }
        catch (ArgumentException) { Region = null; }
    }

    /// <summary>The facts for a locale tag (L1-normalized or not, normalized here). Cached by the canonical tag, so a
    /// caller holding it (a run unit's current locale) pays one lookup and no normalization.</summary>
    /// <param name="tag">The locale in any spelling; null or "" is the root.</param>
    public static LocaleFacts For(string? tag) =>
        tag is not null && s_cache.TryGetValue(tag, out var facts) ? facts
            : s_cache.GetOrAdd(LocaleIdentification.Normalize(tag), static k => Resolve(k));

    /// <summary>The root / invariant locale's facts.</summary>
    public static LocaleFacts Root => For("");

    /// <summary>The L1-normalized tag: what LC_COLLATE resolves through <see cref="Collation.Locale.LocaleCollationResolver.ResolveLocale"/>.</summary>
    public string Collate { get; }

    /// <summary>The .NET culture the LC_CTYPE / LC_MONETARY / LC_TIME data comes from (the invariant culture when
    /// <see cref="HasCultureData"/> is false).</summary>
    public CultureInfo Culture { get; }

    /// <summary>True when a predefined .NET culture backs the tag (itself or an ancestor) and the process is not in
    /// invariant globalization mode: i.e. the category data is the locale's own, not the invariant stand-in.</summary>
    public bool HasCultureData { get; }

    /// <summary>True when the locale is available in this operating environment (the one known-locale rule,
    /// <see cref="LocaleIdentification.IsAvailable"/>; the root always is). A CHARACTER CLASSIFICATION or LOCALE
    /// phrase may name a declared locale no environment provides, the compiler never resolves an external
    /// identification (determination L1), so its facts exist, unavailable, until an operation asks <see cref="Require"/>.</summary>
    public bool IsAvailable { get; }

    /// <summary>The one §2023:8.2.1 gate, "If the locale is not found during an operation requiring a locale, the
    /// EC-LOCALE-MISSING exception condition is set to exist and the operation is unsuccessful. If the locale content
    /// is invalid or incomplete during an operation using a locale, the EC-LOCALE-INVALID exception condition is set
    /// to exist and the operation is unsuccessful." Called by every operation that needs <paramref name="category"/>
    /// of this locale, at the time of use (a class test, a case function, a LOCALE function, an edit): an unavailable locale
    /// raises EC-LOCALE-MISSING (checking-gated, §2023:14.6.13.1.1) and returns null, the caller's "no locale content"
    /// arm, the coded character set's behavior, stands when checking is off (the implementor's determination under
    /// §2023:14.6.13.1.3 #8); an available locale without culture data for the category raises EC-LOCALE-INVALID (gated)
    /// and returns itself, the invariant stand-in fields are what the caller then reads. <paramref name="operation"/>
    /// names the operation for the message ("FUNCTION LOCALE-DATE", "class condition ALPHABETIC"), <paramref
    /// name="rule"/> the rule that makes the locale required there ("ISO §2023:15.52.4 RV1").</summary>
    /// <param name="category">The category the operation reads.</param>
    /// <param name="operation">The name of the operation, for the message.</param>
    /// <param name="rule">The citation that requires the locale, for the message.</param>
    public LocaleFacts? Require(LocaleCategory category, string operation, string rule)
    {
        if (!IsAvailable)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleMissing, $"{operation}: the locale '{Collate}' is not available in this operating environment ({rule}; ISO §2023:8.2.1)");
            return null;
        }
        if (!HasCultureData && Collate.Length > 0)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleInvalid, $"{operation}: the locale '{Collate}' has no {CategoryName(category)} content in this environment — its locale content is incomplete ({rule}; ISO §2023:8.2.1)");
        return this;
    }

    private static string CategoryName(LocaleCategory category) => category switch
    {
        LocaleCategory.Collate => "LC_COLLATE",
        LocaleCategory.Ctype => "LC_CTYPE",
        LocaleCategory.Messages => "LC_MESSAGES",
        LocaleCategory.Monetary => "LC_MONETARY",
        LocaleCategory.Numeric => "LC_NUMERIC",
        LocaleCategory.Time => "LC_TIME",
        _ => "category",
    };

    /// <summary>LC_TIME: the culture's date/time formats (<c>d_fmt</c> = <see cref="DateTimeFormatInfo.ShortDatePattern"/>,
    /// <c>t_fmt</c> = <see cref="DateTimeFormatInfo.LongTimePattern"/>; L10). Raw .NET culture data: its separators,
    /// designators and names carry the host ICU's U+200F / U+00A0 bytes, so nothing that builds a COBOL result reads
    /// it, <see cref="TimeFacts"/> is the LC_TIME snapshot that normalizes each string (determination L12;
    /// <c>LocaleTextNormalizationDriftTests</c>).</summary>
    internal DateTimeFormatInfo DateTimeFormat { get; }

    /// <summary>ISO 9945 <c>d_fmt</c>: the culture's short date pattern (L10), normalized by
    /// <see cref="NormalizeLocaleText(string)"/>.</summary>
    internal string DateFormat => NormalizeLocaleText(DateTimeFormat.ShortDatePattern);

    /// <summary>ISO 9945 <c>t_fmt</c>: the culture's long time pattern, hours, minutes and seconds (L10),
    /// normalized by <see cref="NormalizeLocaleText(string)"/>.</summary>
    internal string TimeFormat => NormalizeLocaleText(DateTimeFormat.LongTimePattern);

    /// <summary>Determination L12 (docs/conformance, generalizing L10): the
    /// one per-character equivalence of locale-sourced text. A Unicode format character (category Cf: the ar-* currency
    /// symbols' trailing U+200F, the U+061C/U+200E marks inside sign strings) is removed (the method returns false)
    /// and U+00A0 NO-BREAK SPACE, U+202F narrow NO-BREAK SPACE and U+2009 THIN SPACE fold to the plain SPACE; every
    /// other character is itself. U+2212 MINUS SIGN is not folded: it is a genuinely different character (sv-SE's
    /// negative_sign), not a spacing artifact.
    /// <para>Grounds (L10's own): the host ICU version varies by host (Windows' bundled ICU lags the Linux runners';
    /// from ICU 72, en-US's day-period separator is U+202F rather than ' ' and fr-FR's mon_thousands_sep U+202F rather
    /// than U+00A0), and locale text occupies character positions of a fixed-width result (a LOCALE-TIME field, a PICTURE
    /// format-2 item whose §2023:13.18.40.5 GR14b truncation arithmetic and EC-LOCALE-SIZE would otherwise move with the
    /// host) so the bytes must not depend on where the program runs; and the plain
    /// forms are what ISO 9945's locale data and GnuCOBOL's C-library rendition use. Mapping only U+202F would be
    /// insufficient: the fr-FR byte would still differ between an old-ICU host (U+00A0) and a new one.</para>
    /// <para>Both sides of a locale comparison fold through this method: the snapshots
    /// (<see cref="MonetaryFacts"/>, <see cref="TimeFacts"/>) through <see cref="NormalizeLocaleText(string)"/>, and
    /// the text matched against them (NUMVAL-C / TEST-NUMVAL-C LOCALE's argument-1) through
    /// <see cref="NormalizeLocaleText(string, out int[])"/>, so the next character a CLDR/ICU release introduces is
    /// added here once and recognition and editing cannot drift apart.</para></summary>
    internal static bool TryFoldLocaleChar(char c, out char canonical)
    {
        if (char.GetUnicodeCategory(c) == UnicodeCategory.Format)
        {
            canonical = default;
            return false;
        }
        canonical = c is '\u00A0' or '\u202F' or '\u2009' ? ' ' : c;
        return true;
    }

    /// <summary>The L12 normalization of locale-sourced text (<see cref="TryFoldLocaleChar"/> over every character):
    /// every LC_TIME string, the patterns above and the separators, designators, era, names and decimal point
    /// (<see cref="TimeFacts"/>), and every LC_MONETARY string (<see cref="MonetaryFacts"/>). A text
    /// the fold leaves unchanged is returned as is (no copy).</summary>
    internal static string NormalizeLocaleText(string text) => Fold(text, trackOrigins: false, out _);

    /// <summary>The same L12 normalization over a text that is matched against locale data rather than taken from it
    /// (NUMVAL-C / TEST-NUMVAL-C LOCALE's argument-1, ISO §2023:15.68.3 AR5b): <paramref name="origins"/>[k] is the
    /// 0-based ordinal in <paramref name="text"/> of the normalized text's character k, so a position the scan
    /// reports is the argument's own (§2023:15.94.4 RV1); it is null when nothing was folded or removed (the identity).</summary>
    internal static string NormalizeLocaleText(string text, out int[]? origins) => Fold(text, trackOrigins: true, out origins);

    private static string Fold(string text, bool trackOrigins, out int[]? origins)
    {
        origins = null;
        int first = 0;
        while (first < text.Length && TryFoldLocaleChar(text[first], out char same) && same == text[first]) first++;
        if (first == text.Length) return text;
        var sb = new StringBuilder(text.Length);
        sb.Append(text, 0, first);
        if (trackOrigins)
        {
            origins = new int[text.Length];
            for (int k = 0; k < first; k++) origins[k] = k;
        }
        for (int i = first; i < text.Length; i++)
        {
            if (!TryFoldLocaleChar(text[i], out char c)) continue;
            if (origins is not null) origins[sb.Length] = i;
            sb.Append(c);
        }
        return sb.ToString();
    }

    /// <summary>LC_MONETARY: the culture's number format (currency symbol, separators, grouping, digits, signs,
    /// patterns; PICTURE format 2 and NUMVAL-C LOCALE read these). Raw .NET culture data, like
    /// <see cref="DateTimeFormat"/>: only the snapshots that normalize it (<see cref="MonetaryFacts"/> for LC_MONETARY,
    /// <see cref="TimeFacts"/> for the decimal point of a seconds fraction) read it.</summary>
    internal NumberFormatInfo NumberFormat { get; }

    /// <summary>LC_MONETARY <c>int_curr_symbol</c>: the region's ISO 4217 code, or null for a neutral / invariant culture.</summary>
    public RegionInfo? Region { get; }

    /// <summary>LC_CTYPE: the culture's case mapping (determination L9: simple 1:1).</summary>
    public TextInfo TextInfo { get; }

    /// <summary>Forget the cached facts (tests that change the process's culture data; a host that toggles modes).</summary>
    public static void ClearCache() => s_cache.Clear();

    private static LocaleFacts Resolve(string tag)
    {
        // The root (the empty tag, or the root with a -u- extension such as und-u-co-phonebk: an empty base) has its
        // own complete content, as the root counts as a recognized culture in CollationEngine.IsAvailable (§2023:8.2.1).
        string baseTag = LocaleTag.Parse(tag).Base;
        if (baseTag.Length == 0) return new LocaleFacts(tag, CultureInfo.InvariantCulture, hasCultureData: true);
        if (InvariantMode) return new LocaleFacts(tag, CultureInfo.InvariantCulture, hasCultureData: false);
        // The .NET culture: the tag's base (no -u- extension), then its ancestors by truncation.
        for (string t = baseTag; t.Length > 0; t = ParentTag(t))
        {
            if (LocaleTag.PredefinedCulture(t) is { } ci) return new LocaleFacts(tag, ci, hasCultureData: true);
        }
        return new LocaleFacts(tag, CultureInfo.InvariantCulture, hasCultureData: false);
    }

    private static string ParentTag(string t)
    {
        int i = t.LastIndexOf('-');
        return i > 0 ? t[..i] : "";
    }

    private static bool DetectInvariantMode()
    {
        if (AppContext.TryGetSwitch("System.Globalization.Invariant", out bool inv) && inv) return true;
        // The probe: in invariant mode every culture collapses to the invariant one, so a culture whose data
        // certainly differs from the invariant's (French month names) comes back identical.
        try
        {
            var fr = CultureInfo.GetCultureInfo("fr-FR", predefinedOnly: true);
            return string.Equals(fr.DateTimeFormat.MonthNames[0], CultureInfo.InvariantCulture.DateTimeFormat.MonthNames[0], StringComparison.Ordinal);
        }
        catch (CultureNotFoundException) { return true; }
        catch (ArgumentException) { return true; }
    }

    public override string ToString() => $"{(Collate.Length == 0 ? "root" : Collate)} → {Culture.Name switch { "" => "invariant", var n => n }}{(HasCultureData ? "" : " (no culture data)")}";
}
