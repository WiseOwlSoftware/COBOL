// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Collation.Cldr;

/// <summary>
/// The <c>[import]</c> expansion of one CLDR collation (kb/Work PB6424): its rules with every <c>[import]</c> replaced by
/// the imported collation's own rules, recursively, and the effective settings (the imports' first, the collation's own on
/// top). An import that names no collation, and one that would expand a collation already being expanded, imports
/// nothing and is listed in <c>unsupported</c> as a rule-level problem of that import.
/// </summary>
/// <param name="unsupported">The build's list of what could not be honored; the expansion appends to it.</param>
internal sealed class CldrImportExpander(List<string> unsupported)
{
    private readonly HashSet<string> _importing = new(StringComparer.OrdinalIgnoreCase);

    /// <summary>The rules of <paramref name="collation"/> (of the file of locale <paramref name="ownerTag"/>) with every
    /// <c>[import]</c> expanded, and the effective settings.</summary>
    public (List<CldrRule> Rules, CldrSettings Settings) Expand(CldrCollation collation, string ownerTag)
    {
        _importing.Add(ImportKey(collation, ownerTag));
        var settings = new CldrSettings();
        var rules = new List<CldrRule>();
        foreach (var rule in collation.Rules)
        {
            if (rule is CldrImportRule imp)
            {
                // Exactly the named type along the imported locale's chain: a type the chain lacks is NOT
                // replaced by the locale's default collation (a misspelt [import es-u-co-tradtional] would
                // otherwise splice es/standard in silently).
                if (CldrLocaleLoader.FindCollation(imp.Import.LocaleTag, imp.Import.Type) is not (var found, var imported))
                {
                    unsupported.Add($"line {rule.Line}: {imp} — no such collation; nothing imported");
                    continue;
                }
                // A collation already being expanded: a rule-level problem of THIS import, listed like the missing
                // type above (it used to throw NotSupportedException past Run's per-rule catch; kb/Work PB2773).
                if (_importing.Contains(ImportKey(imported, found.Tag)))
                {
                    unsupported.Add($"line {rule.Line}: {imp} — circular [import] through {ImportKey(imported, found.Tag)}; nothing imported");
                    continue;
                }
                var (inner, innerSettings) = Expand(imported, found.Tag);
                rules.AddRange(inner);
                settings = settings.Merge(innerSettings);
                foreach (string u in imported.Unsupported) unsupported.Add($"(imported {imp}) {u}");
            }
            else rules.Add(rule);
        }
        _importing.Remove(ImportKey(collation, ownerTag));
        return (rules, settings.Merge(collation.Settings));
    }

    /// <summary>The identity of one collation of one file, as the import-cycle check compares it.</summary>
    private static string ImportKey(CldrCollation collation, string ownerTag) =>
        ownerTag + "/" + collation.Type + "/" + (collation.Alt ?? "");
}
