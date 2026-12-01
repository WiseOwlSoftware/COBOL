// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime.Collation.Locale;

/// <summary>
/// Everything the engine resolved for one locale tag: the tailored table, the settings, and where each came from —
/// the CLDR collation (<see cref="Cldr"/>: which file, which type, the <c>-u-</c> keys) that
/// <see cref="CldrTailoringBuilder"/> applied FIRST, then the site's numeric <c>.tailor</c> layer
/// (<see cref="Tailoring"/>) on top. <see cref="Unsupported"/> lists what the tag or its CLDR collation asked for
/// that the engine does not honor (empty for the vast majority of locales). <see cref="Failure"/> is set when the
/// locale's collation DATA could not be used at all (kb/Work PB2773): the resolution is then the root order — the
/// nearest available order — and every consumer reads the failure to reach its own defined outcome.
/// <para>It is also what the host's locale selection reports (<see cref="LocaleManager.GetLocale"/>): the one
/// description of a locale, resolved once per canonical tag and cached by <see cref="LocaleCollationResolver"/> (kb/Work PB2763).</para>
/// </summary>
/// <param name="Tag">The canonical tag (<see cref="LocaleTag.Canonical"/>: "es-ES", "de-u-co-phonebk"); "" is the root.</param>
/// <param name="Table">The collation table: the root table with the CLDR collation and the <c>.tailor</c> layer applied, or the root table itself. Never mutated.</param>
/// <param name="Options">The settings the locale collates with — the CLDR collation's own with the tag's <c>-u-</c> keys applied.</param>
/// <param name="Cldr">The CLDR collation selected for the tag: the file it was found in, the type in effect and the tag's <c>-u-</c> keys.</param>
/// <param name="Tailoring">The site's numeric <c>.tailor</c> layer (its <see cref="TailoringRules.Source"/> names the file or resource), or null.</param>
/// <param name="Unsupported">What the tag or its CLDR collation asked for that the engine does not honor.</param>
/// <param name="Notes">What the builder noted while building the table.</param>
public sealed record ResolvedLocaleCollation(string Tag, CollationTable Table, CollationOptions Options,
    CldrCollationSelection Cldr, TailoringRules? Tailoring, IReadOnlyList<string> Unsupported, IReadOnlyList<string> Notes)
{
    /// <summary>Why the locale's collation data could not be used, or null when it resolved (kb/Work PB2773).</summary>
    public LocaleCollationException? Failure { get; init; }

    /// <summary>Is the locale available in this operating environment — the ONE known-locale rule
    /// (<see cref="LocaleCollationResolver.IsKnownLocale"/>), decided once when the tag is resolved.</summary>
    public bool IsAvailable { get; init; }

    /// <summary>The collator for the resolution's own settings (determination L11), built once with the resolution, so a
    /// comparison under the locale costs no collator lookup and no <see cref="CollationOptions"/> (kb/Work PB2763).</summary>
    public Collator Collator { get; } = CollationEngine.For(Table, Options);

    /// <summary>True when the table differs from the root's (a CLDR tailoring or a <c>.tailor</c> changed something).</summary>
    public bool IsTailored => !ReferenceEquals(Table, CollationTable.Root);

    /// <summary>True when .NET recognizes the tag's base as a culture (<see cref="LocaleTag.PredefinedCulture"/>); the root
    /// counts as one.</summary>
    public bool IsRecognizedCulture => Cldr.Tag.BaseTag.Length == 0 || LocaleTag.PredefinedCulture(Cldr.Tag.BaseTag) is not null;

    public override string ToString() =>
        $"{(Tag.Length == 0 ? "root" : Tag)} ({(IsTailored ? "tailored: " : "root order")}{(Cldr.HasRules ? $"CLDR {Cldr.Found!.Tag}/{Cldr.Type}" : "")}{(Tailoring is not null ? $"{(Cldr.HasRules ? " + " : "")}{Tailoring.Source}" : "")})";
}
