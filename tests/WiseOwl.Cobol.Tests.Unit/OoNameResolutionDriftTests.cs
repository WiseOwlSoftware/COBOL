// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A WRITTEN object-class-name OR interface-name RESOLVES THROUGH ONE FUNNEL (<c>OoNameResolution.Resolve</c> and the table's
/// non-diagnosing half <c>ObjectClassNames.Lookup</c>), AND THIS KEEPS IT TRUE. ISO §2023:8.4.6.4 scopes both to "the name of the
/// containing object class definition or declared in the REPOSITORY paragraph of that or a containing source element"; the
/// compilation group's tier holds the GROUP's names, which is a strictly wider set, so a lookup that skipped the scope would answer
/// a different question than the one the standard asks — silently, because widening a set cannot fail a lookup.
///
/// <para>Since listing step 6b (the OO names, docs/rearchitecture/DESIGN-listing.md section 6.7.1) the tier's name tables are
/// private and keyed by <c>CobolName</c>, and no member takes a name as a string and answers a class
/// (<c>NameTableOwnershipDriftTests</c>): a name a SYMBOL carries resolves from the carrier (<c>ClassOf</c>, <c>InterfaceOf</c>,
/// re-lookups of names scope-checked where they were written), and a written word reaches a class either through the funnel or
/// through <c>ResolveSpecifier</c>, which answers what a REPOSITORY specifier ITSELF stands for (a declaration, not a reference:
/// it records no use) by the one word-to-symbol rule the funnel also asks. The group-wide readers
/// <c>GroupClassNamed</c> and <c>GroupInterfaceNamed</c>, which ignored the scope and the import, are deleted. This guard
/// adjudicates the specifier readers: each caller with its reason and its call count. A new reading of a written name outside the
/// funnel fails here until it goes through the funnel or is adjudicated.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class OoNameResolutionDriftTests
{
    /// <summary>Adjudicated specifier readers: file → (expected call count, reason). Adding or moving a call is an adjudication.</summary>
    private static readonly Dictionary<string, (int Count, string Reason)> Adjudicated =
        new(StringComparer.Ordinal)
    {
        [Path.Combine("Oo", "RepositorySpecifierAnswers.cs")] =
            (3, "a REPOSITORY specifier's own question of the external repository's information: §2023:12.3.8.3 SR6 "
                + "(UnansweredClassSpecifier) and SR9 (UnansweredInterfaceSpecifier) ask whether a class or interface answers the "
                + "specifier, and SR16 (CheckPropertySpecifiers) whether a class or interface a specifier of the paragraph names has the "
                + "property — each word a specifier, never a reference"),
        [Path.Combine("Binding", "Repository", "ExpansionPlacementPass.cs")] =
            (4, "the expansion key of a parameterized definition reads what each specifier and each actual it names stands for "
                + "(its identity and its record), a declaration, never a reference"),
        [Path.Combine("Binding", "Repository", "CarriedDefinitions.cs")] =
            (1, "a carried definition (a skeleton's or a class's) records what each specifier of its own REPOSITORY paragraph stands for, "
                + "so that the compilation that binds it again resolves the word as this one did: a declaration, never a reference"),
    };

    /// <summary>A reading of a specifier's written word outside the funnel.</summary>
    private static readonly Regex GroupReader = new(@"\.\s*(?:ResolveSpecifier|Group(?:Class|Interface)Named)\(", RegexOptions.Compiled);

    /// <summary>A call of the funnel: the reporter <c>OoNameResolution.Resolve</c>, or the table's non-diagnosing half
    /// <c>ObjectClassNames.Lookup</c>.</summary>
    private static readonly Regex Funnel = new(@"OoNameResolution\.Resolve\(|\.Names\??\.\s*Lookup\(", RegexOptions.Compiled);

    private static IEnumerable<(string Rel, string Text)> CompilerSources()
    {
        foreach (string root in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") })
        foreach (string f in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            if (f.Contains("Generated", StringComparison.Ordinal)) continue;
            yield return (Path.GetRelativePath(root, f), File.ReadAllText(f));
        }
    }

    [Fact]
    public void EveryGroupWideReadingOfAWrittenName_IsAdjudicated()
    {
        var found = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var (rel, text) in CompilerSources())
        {
            int n = GroupReader.Matches(text).Count;
            if (n > 0) found[rel] = n;
        }

        // Population: the readers exist and this scan saw their callers. A rename must fail loudly, not vacuously.
        Assert.True(found.ContainsKey(Path.Combine("Oo", "RepositorySpecifierAnswers.cs")),
            "RepositorySpecifierAnswers.cs no longer calls ResolveSpecifier — this guard must follow the specifier readers");

        var unadjudicated = found.Where(kv =>
            !Adjudicated.TryGetValue(kv.Key, out var a) || a.Count != kv.Value).ToList();
        Assert.True(unadjudicated.Count == 0,
            "ObjectClassNames.ResolveSpecifier call site(s) outside the adjudicated set (or an adjudicated "
            + "file whose call count changed) — resolve a WRITTEN class-name / interface-name through OoNameResolution.Resolve "
            + "or Lookup so the ISO §2023:8.4.6.4 REPOSITORY scope applies, or adjudicate the specifier reading here WITH its reason "
            + "(kb/Work PB365):\n  "
            + string.Join("\n  ", unadjudicated.Select(kv => $"{kv.Key} ({kv.Value} call(s))")));
    }

    [Fact]   // The complement of the scan above, which can only prove that nobody ELSE reads a name group-wide: the sites the
             // funnel's doc comment names really do call it (feedback_measure_the_selectors_complement).
    public void TheNamedReferenceSites_CallTheFunnel()
    {
        foreach (string rel in new[]
                 {
                     Path.Combine("Oo", "OoClassTableBuilder.cs"),                   // INHERITS, IMPLEMENTS
                     Path.Combine("Binding", "Procedure", "UseStatementBinder.cs"),   // USE Format 4
                     // USAGE OBJECT REFERENCE and the object-view's AS phrase: OoDataBinder.DescribeNamedReference.
                     Path.Combine("Binding", "OoDataBinder.cs"),
                     Path.Combine("Binding", "RaisingPhrase.cs"),                     // PD-header + METHOD-ID RAISING
                     Path.Combine("Binding", "Procedure", "Verbs", "OoBinder.cs"),    // INVOKE / SET class-name
                     Path.Combine("Binding", "ObjectPropertyResolver.cs"),  // property-ref class-name object
                 })
        {
            string text = File.ReadAllText(Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), rel));
            Assert.True(Funnel.IsMatch(text),
                $"{rel} no longer resolves its written class-name / interface-name through OoNameResolution.Resolve or Lookup "
                + "(kb/Work PB365 — ISO §2023:8.4.6.4 scopes the name to the referring source element)");
        }
    }
}
