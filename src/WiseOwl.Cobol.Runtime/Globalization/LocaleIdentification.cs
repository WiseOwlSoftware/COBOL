// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation.Locale;
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// The external identification of a locale (ISO §2023:12.3.7.4 GR5 — "locale-name-1 references a locale identified by
/// external-locale-name-1 or the value of literal-4. The implementor specifies the allowable external-locale-names
/// and the allowable content of literal-4"; §2023:8.3.2.3.7 — "An external-locale-name identifies a locale that
/// specifies a set of cultural elements. This locale is provided in the operating environment").
/// <para><b>⚖ DETERMINATION L1 (DESIGN-locale-facility §4.1):</b> the identification is a locale TAG — a BCP-47 tag
/// (<c>fr-FR</c>, <c>de-CH</c>, <c>ja-JP</c>, <c>zh-Hant</c>), which is every CLDR locale, or the
/// invariant/root locale spelled <c>INVARIANT</c> / <c>ROOT</c> / <c>C</c> / <c>POSIX</c>. A POSIX spelling is
/// NORMALIZED before lookup: <c>ll_CC[.codeset][@modifier]</c> → <c>ll-CC</c>; the <c>.codeset</c> suffix is
/// ignored (the repertoire is UTF-16 — D-N1 — so a codeset cannot change it); an <c>@modifier</c> that is a CLDR
/// collation type (<c>@phonebook</c>, <c>@pinyin</c>, <c>@stroke</c>, <c>@trad</c> …) becomes the BCP-47 extension
/// <c>-u-co-&lt;type&gt;</c>, any other modifier makes the locale unavailable (EC-LOCALE-MISSING at use).
/// <c>fr_FR</c>, <c>fr_FR.UTF-8</c> and <c>fr-FR</c> therefore SELECT the same locale — which matters because
/// <c>fr_FR</c> is a legal COBOL word (§2023:8.3.2.1 admits the underscore) and appears in the external-locale-name
/// branch while <c>"fr_FR.UTF-8"</c> appears in the literal branch. ⚠ Selecting the same locale is not having
/// "the same external identification": §2023:8.5.3.1 and the §2023:9.3.8.2.3 / §2023:14.8.2.3.2 / §2023:14.8.3.3 PICTURE-clause
/// rules define that identification as "the external-locale-name or literal value" itself, so those compare the
/// identification as WRITTEN (the compiler's <c>LocaleSymbol.SameExternalIdentificationAs</c>) and
/// never this normalization.
/// Availability is a RUN-TIME property (§2023:8.1.5 — the ordering "is determined at runtime"): the compiler never
/// resolves a tag; <see cref="IsAvailable"/> is the one rule, <see cref="LocaleCollationResolver.IsKnownLocale"/>.</para>
/// </summary>
public static class LocaleIdentification
{
    /// <summary>Do two LOCALE phrases carry "the same external identification, where the external identification is
    /// the external-locale-name or literal value associated with a locale-name in the LOCALE clause" (ISO §2023:8.5.3.1
    /// "Additionally", §2023:9.3.6 match rule 3 e) 3. b., §2023:9.3.8.2.3 GR3 "Additionally", §2023:14.8.2.3.2 "Additionally" a),
    /// §2023:14.8.3.3 "Additionally" 1))? The identification AS WRITTEN — never the locale <see cref="Normalize"/> resolves it
    /// to: <c>"en-US"</c> and <c>"en_US.UTF-8"</c> select one locale but are two literal values. A
    /// literal value compares character for character; an external-locale-name is a COBOL word, and COBOL basic letters
    /// outside a literal are case-insensitive (§2023:8.1.3.2 GR3a), so any pair involving one compares without regard to
    /// case. The ONE copy of the rule: the compiler's <c>LocaleSymbol</c> and the run-time universal-dispatch relation
    /// (<see cref="ActivationMatch"/>, <see cref="ActivationSignature"/>, <see cref="ReturningConformance"/>) all ask it.</summary>
    public static bool SameExternalIdentification(string a, bool aFromLiteral, string b, bool bFromLiteral) =>
        aFromLiteral && bFromLiteral ? string.Equals(a, b, StringComparison.Ordinal) : CobolNames.Same(a, b);

    /// <summary>Normalize an external identification to its canonical locale tag (L1; <see cref="LocaleTag.Canonical"/>,
    /// the spelling every locale cache is keyed by). The POSIX and .NET names of the root (<c>INVARIANT</c>, <c>C</c>,
    /// <c>POSIX</c>), the <c>.codeset</c> suffix and the <c>@modifier</c> are this rule's; the root's BCP 47 names, the
    /// <c>_</c> spelling and the subtag case are <see cref="LocaleTag"/>'s. Never throws; an unusable spelling comes back
    /// in canonical form and is simply not available.</summary>
    public static string Normalize(string? external)
    {
        string s = (external ?? "").Trim();
        if (s.Length == 0) return "";
        if (s.Equals("INVARIANT", StringComparison.OrdinalIgnoreCase)   // not a COBOL word: a locale identification (.NET / POSIX text)
            || s.Equals("C", StringComparison.OrdinalIgnoreCase) || s.Equals("POSIX", StringComparison.OrdinalIgnoreCase))   // not a COBOL word: a locale identification (BCP 47 / POSIX text)
            return "";
        string? modifier = null;
        int at = s.IndexOf('@');
        if (at >= 0) { modifier = s[(at + 1)..].Trim(); s = s[..at]; }
        int dot = s.IndexOf('.');
        if (dot >= 0) s = s[..dot];                     // the codeset suffix: ignored (UTF-16 repertoire)
        if (modifier is { Length: > 0 })
        {
            // A CLDR collation type modifier (bcp47/collation.xml's `co` key — name or alias) → the -u-co- extension,
            // APPENDED to any -u- keys the tag already carries ("de-u-kf-upper@phonebook" → "de-u-kf-upper-co-phonebook").
            // Any other modifier stays in the tag as written — no locale of that name exists, so the locale is
            // unavailable (EC-LOCALE-MISSING at use), never silently the plain locale.
            if (!Collation.Cldr.CldrLocaleLoader.IsCollationType(modifier)) return LocaleTag.Parse(s + "@" + modifier).Canonical;
            var tag = LocaleTag.Parse(s);
            string type = Collation.Cldr.CldrCollation.CanonicalType(modifier);
            return LocaleTag.Parse(tag.Canonical + (tag.Extension.Length == 0 ? "-u-co-" : "-co-") + type).Canonical;   // not a COBOL word: a locale identification (BCP 47 / POSIX text)
        }
        return LocaleTag.Parse(s).Canonical;
    }

    /// <summary>Is the locale available in this operating environment (§2023:14.9.39.4 GR24 — "If the locale specified by
    /// locale-name-1 is not available, the EC-LOCALE-MISSING exception condition is set to exist")? The ONE rule
    /// (<see cref="LocaleCollationResolver.IsKnownLocale"/>): the root; a locale with CLDR collation data of its own; a
    /// site <c>.tailor</c>; a culture .NET recognizes. A <c>-u-</c> extension is allowed.</summary>
    public static bool IsAvailable(string? tag) => LocaleCollationResolver.IsKnownLocale(Normalize(tag));
}
