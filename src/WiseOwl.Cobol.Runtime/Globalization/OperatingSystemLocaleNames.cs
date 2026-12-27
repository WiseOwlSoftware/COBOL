// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Globalization;

namespace WiseOwl.Cobol.Runtime.Globalization;

/// <summary>
/// The names operating systems give their locales that are no BCP 47 tag, as part of determination L1 (<see cref="LocaleIdentification"/>): the modifiers of the GNU C library's
/// locales, which say in which script a language is written (<c>sr_RS@latin</c>) or what the locale's currency is (<c>de_DE@euro</c>), and the names Windows' C library uses
/// (<c>German_Germany.1252</c>) or .NET Framework used (<c>zh-CHS</c>).
/// </summary>
internal static class OperatingSystemLocaleNames
{
    /// <summary>The tag of a locale with a modifier of the GNU C library, or null when the modifier is none of them.
    /// <para>.NET names the culture of the process by the modifier as well, as one more subtag (<c>LANG=de_DE@euro</c> is its <c>de-DE-EURO</c>), so
    /// <see cref="LocaleIdentification.Normalize"/> asks this for a last subtag too.</para></summary>
    /// <param name="tag">The tag without the modifier.</param>
    /// <param name="modifier">The modifier, in any case.</param>
    internal static LocaleTag? WithModifier(LocaleTag tag, string modifier)
    {
        if (tag.IsRoot) return null;
        string[] subtags = tag.Base.Split('-');
        string? script = modifier.ToLowerInvariant() switch
        {
            "euro" => "",       // the euro is the region's currency in the culture data
            "valencia" when subtags[0] == "ca" => "",   // the GNU C library copies its conventions from ca_ES
            // Belarusian and Tatar in Latin letters: the culture data has the language in Cyrillic only. What a program sees of a locale beside the order of characters is how its
            // region writes numbers, amounts, dates and times, which does not depend on the script.
            "latin" when subtags[0] == "be" => "",
            "iqtelif" when subtags[0] == "tt" => "",
            "latin" => "Latn",
            "cyrillic" => "Cyrl",
            "devanagari" => "Deva",
            _ => null,
        };
        if (script is null) return null;
        bool written = subtags.Length > 1 && subtags[1].Length == 4;
        if (script.Length > 0 && written && subtags[1] != script) return null;   // two scripts
        string named = script.Length == 0 || written ? tag.Base : string.Join('-', [subtags[0], script, .. subtags[1..]]);
        return LocaleTag.Parse(tag.Extension.Length == 0 ? named : named + "-u-" + tag.Extension);
    }

    /// <summary>The tag of a name of Windows' C library (<c>Language</c> or <c>Language_Country</c>, both in English, and <c>.codepage</c>) or of .NET Framework's two
    /// names for Chinese, or null when <paramref name="name"/> is none.</summary>
    /// <param name="name">The name as written.</param>
    internal static string? OfWindows(string name)
    {
        if (name.Equals("zh-CHS", StringComparison.OrdinalIgnoreCase)) return "zh-Hans";   // not a COBOL word: a locale identification
        if (name.Equals("zh-CHT", StringComparison.OrdinalIgnoreCase)) return "zh-Hant";   // not a COBOL word: a locale identification
        int language = name.AsSpan().IndexOfAny('_', '-', '.');
        if ((language < 0 ? name.Length : language) < 4) return null;   // a language subtag has two or three letters
        int dot = name.LastIndexOf('.');
        if (dot >= 0 && name[(dot + 1)..] is var page
            && (page.All(char.IsAsciiDigit) || page.StartsWith("utf", StringComparison.OrdinalIgnoreCase)))   // not a COBOL word: a code page
            name = name[..dot];
        return s_english.Value.GetValueOrDefault(Ampersand(name));
    }

    private static readonly Lazy<FrozenDictionary<string, string>> s_english = new(EnglishNames);

    /// <summary>The tag of each culture's English name. Windows writes "Bosnia and Herzegovina", CLDR "Bosnia &amp; Herzegovina".</summary>
    private static FrozenDictionary<string, string> EnglishNames()
    {
        var names = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        // The shortest tag first: en-US before en-US-POSIX.
        foreach (var culture in CultureInfo.GetCultures(CultureTypes.AllCultures).Where(c => c.Name.Length > 0)
                     .OrderBy(c => c.Name.Length).ThenBy(c => c.Name, StringComparer.Ordinal))
            if (culture.IsNeutralCulture) names.TryAdd(culture.EnglishName, culture.Name);
            else if (CountryOf(culture) is { } country) names.TryAdd(culture.Parent.EnglishName + "_" + Ampersand(country), culture.Name);
        return names.ToFrozenDictionary(StringComparer.OrdinalIgnoreCase);
    }

    private static string Ampersand(string name) => name.Replace(" and ", " & ", StringComparison.OrdinalIgnoreCase);

    private static string? CountryOf(CultureInfo culture)
    {
        try { return new RegionInfo(culture.Name).EnglishName; }
        catch (ArgumentException) { return null; }   // a culture of no region
    }
}
