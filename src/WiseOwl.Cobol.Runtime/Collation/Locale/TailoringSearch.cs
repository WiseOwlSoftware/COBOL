// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Globalization;

namespace WiseOwl.Cobol.Runtime.Collation.Locale;

/// <summary>
/// Which <see cref="TailoringRules"/> a locale tag takes (<see cref="ForLocale"/>): <c>&lt;tag&gt;.tailor</c> is searched in the directory named by
/// the <c>WISEOWL_COBOL_COLLATION_DIR</c> environment variable, then in <c>Collation/</c> and <c>Collation/Locales/</c> beside
/// the running application (<see cref="SearchDirectories"/>), then among the tailorings embedded in this assembly
/// (<c>Collation/Tailoring/*.tailor</c>: en-US, fr-FR, es-ES, es); then each parent in the CLDR inheritance chain (<see cref="Candidates"/>). A
/// locale with no file collates by the root order, which is the CLDR order for English, French, German and most
/// European languages.
/// </summary>
public static class TailoringSearch
{
    /// <summary>The environment variable naming a directory of site <c>.tailor</c> files (searched first;
    /// <see cref="SearchDirectories"/>). Registered in <see cref="RuntimeConfig"/>.</summary>
    public const string EnvDirectory = "WISEOWL_COBOL_COLLATION_DIR";
    private const string ResourcePrefix = "Collation/Tailoring/";
    private const string FileExtension = ".tailor";

    /// <summary>The tailoring for a locale tag ("es-ES", "es_ES", "es"), searched as the class summary describes;
    /// null when the locale collates by the root order. A malformed file is an error, not a silent fallback.</summary>
    /// <param name="localeTag">The tag in either spelling; null or blank has no tailoring.</param>
    public static TailoringRules? ForLocale(string? localeTag)
    {
        if (string.IsNullOrWhiteSpace(localeTag)) return null;
        foreach (string candidate in Candidates(localeTag))
        {
            foreach (string dir in SearchDirectories())
                if (FromDirectory(dir, candidate) is { } fromDisk) return fromDisk;
            if (FromResource(candidate) is { } embedded) return embedded;
        }
        return null;
    }

    /// <summary>The disk directories a tailoring is looked for in, in precedence order, existing ones only: the
    /// <c>WISEOWL_COBOL_COLLATION_DIR</c> directory, then <c>Collation/</c> and <c>Collation/Locales/</c> beside the running
    /// application. The embedded tailorings come after all of them.</summary>
    public static IEnumerable<string> SearchDirectories()
    {
        string? env = Environment.GetEnvironmentVariable(EnvDirectory);
        if (!string.IsNullOrWhiteSpace(env) && Directory.Exists(env)) yield return env;
        string app = Path.Combine(AppContext.BaseDirectory, "Collation");
        if (Directory.Exists(app)) yield return app;
        string locales = Path.Combine(app, "Locales");
        if (Directory.Exists(locales)) yield return locales;
    }

    /// <summary>The tailoring names (file names without the <c>.tailor</c> extension) a directory holds.</summary>
    /// <param name="directory">The directory to list; one that does not exist holds none.</param>
    public static IEnumerable<string> TailoringsIn(string directory) =>
        Directory.Exists(directory)
            ? Directory.EnumerateFiles(directory, "*" + FileExtension).Select(f => Path.GetFileNameWithoutExtension(f) ?? "").Where(n => n.Length > 0)
            : [];

    /// <summary>A one-line description of where <see cref="ForLocale"/> looked for a tag, for diagnostics.</summary>
    /// <param name="localeTag">The tag that was searched for.</param>
    public static string DescribeSearch(string localeTag)
    {
        var dirs = SearchDirectories().ToList();
        string where = dirs.Count == 0 ? "no tailoring directory exists" : "searched " + string.Join(", ", dirs);
        return $"{string.Join(" / ", Candidates(localeTag).Select(c => c + FileExtension))}: {where}, then the embedded tailorings ({string.Join(", ", EmbeddedNames())})";
    }

    /// <summary>The embedded tailorings' names (the shipped locale set), for diagnostics and tests.</summary>
    public static IEnumerable<string> EmbeddedNames() =>
        typeof(TailoringSearch).Assembly.GetManifestResourceNames()
            .Where(n => n.StartsWith(ResourcePrefix, StringComparison.Ordinal) && n.EndsWith(FileExtension, StringComparison.Ordinal))
            .Select(n => n[ResourcePrefix.Length..^FileExtension.Length])
            .OrderBy(n => n, StringComparer.Ordinal);

    /// <summary>The lookup chain for a tag: the CLDR inheritance chain of <see cref="CldrLocaleLoader.Chain"/> (the tag
    /// without its <c>-u-</c> extension, then its explicit parents and script / region truncations: "nb" → "nb", "no";
    /// "es-MX" → "es-MX", "es-419", "es"), spelled as BCP 47 tags, root excluded because no tailoring changes the root
    /// order. A site <c>no.tailor</c> therefore applies to <c>nb</c> and an <c>es-419.tailor</c> to <c>es-MX</c>, exactly as
    /// the CLDR data does (one chain, so the two lookups cannot disagree).</summary>
    internal static IEnumerable<string> Candidates(string localeTag) =>
        LocaleTag.Parse(localeTag).IsRoot
            ? []
            : CldrLocaleLoader.Chain(localeTag)
                .Where(c => !c.Equals("root", StringComparison.OrdinalIgnoreCase))
                .Select(c => c.Replace('_', '-'));

    private static TailoringRules? FromDirectory(string? directory, string tag)
    {
        if (string.IsNullOrEmpty(directory) || !Directory.Exists(directory)) return null;
        // Case-insensitive file match, so "es-es" finds "es-ES.tailor" on a case-sensitive file system too.
        string? match;
        try
        {
            match = Directory.EnumerateFiles(directory, "*" + FileExtension)
                .FirstOrDefault(path => string.Equals(Path.GetFileNameWithoutExtension(path), tag, StringComparison.OrdinalIgnoreCase));
        }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            throw new LocaleCollationException(directory, null, ex.Message, ex);   // a site directory it cannot list
        }
        return match is null ? null : TailoringRules.Load(match);
    }

    private static TailoringRules? FromResource(string tag)
    {
        var asm = typeof(TailoringSearch).Assembly;
        string? name = asm.GetManifestResourceNames()
            .FirstOrDefault(n => string.Equals(n, ResourcePrefix + tag + FileExtension, StringComparison.OrdinalIgnoreCase));
        if (name is null) return null;
        using var stream = asm.GetManifestResourceStream(name)!;
        using var reader = new StreamReader(stream, System.Text.Encoding.UTF8, detectEncodingFromByteOrderMarks: true);
        return TailoringRules.Parse(reader, "resource:" + name);
    }
}
