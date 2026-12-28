// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>What a compiler's profile (<c>conformance-suite/profiles/&lt;name&gt;.json</c>) claims: the editions, the
/// Annex A.4 modules, the A.3 elements, the optional construct rows and the assumed forms of A.1 items (<c>A.1-159</c>) it provides, its value of each Annex A.1 item the
/// standard enumerates, and the words it reserves beyond the standard's, per edition. <c>harness/config.py</c> is the profile's loader and validator; this
/// reads only the fields the in-process consumers need, from a file the generator's audit has proved well formed.</summary>
internal sealed record SuiteProfile(
    IReadOnlySet<string> Editions, IReadOnlySet<string> Claims, IReadOnlyDictionary<int, string> ImplementorDefined,
    IReadOnlyDictionary<string, IReadOnlySet<string>> ExtraReservedWords)
{
    private static readonly Lazy<SuiteProfile> s_wiseowl = new(() =>
    {
        using var adapter = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "adapters", "wiseowl.json")));
        return Read(adapter.RootElement.GetProperty("profile").GetString()!);
    }, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>The profile the Wise Owl adapter names (<c>adapters/wiseowl.json</c>'s <c>profile</c>).</summary>
    internal static SuiteProfile WiseOwl => s_wiseowl.Value;

    /// <summary>Does the profile claim every module, element and construct row the test requires? A test it does not is NOT APPLICABLE
    /// (DESIGN-conformance-suite.md §5): no run of it judges the compiler.</summary>
    internal bool Applies(SuiteTest test) => test.Requires.All(Claims.Contains);

    /// <summary>The profile <paramref name="name"/>.</summary>
    internal static SuiteProfile Read(string name)
    {
        using var profile = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "profiles", name + ".json")));
        JsonElement p = profile.RootElement;
        var claims = new HashSet<string>(StringComparer.Ordinal);
        foreach (string key in new[] { "modules", "elements", "constructs" })
            if (p.TryGetProperty(key, out JsonElement claimed))
                claims.UnionWith(claimed.EnumerateObject().Select(c => c.Name));
        var a1 = p.TryGetProperty("implementor-defined", out JsonElement values)
            ? values.EnumerateObject().ToDictionary(v => int.Parse(v.Name, System.Globalization.CultureInfo.InvariantCulture), v => v.Value.GetString()!)
            : [];
        var extra = p.TryGetProperty("extra-reserved-words", out JsonElement words)
            ? words.EnumerateObject().ToDictionary(
                e => e.Name, e => (IReadOnlySet<string>)e.Value.EnumerateArray().Select(w => w.GetString()!).ToHashSet(StringComparer.Ordinal))
            : [];
        var editions = p.GetProperty("editions").EnumerateArray().Select(e => e.GetString()!).ToHashSet(StringComparer.Ordinal);
        return new SuiteProfile(editions, claims, a1, extra);
    }
}
