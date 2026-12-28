// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE CONFORMANCE SUITE AS WISEOWL COBOL'S OWN PIPELINE READS IT (DESIGN-conformance-suite.md §5 "In Wise Owl's own
/// pipeline", §13 S1c): the generator's <c>wiseowl</c> manifest, the Wise Owl adapter's diagnostic
/// pattern and the Wise Owl profile (the manifest itself is <see cref="SuiteManifest"/>, which the Unit tests read
/// too). <see cref="ConformanceSuiteRunner"/> executes them in-process.
/// </summary>
/// <remarks>
/// <para><b>It never reads a test header.</b> <c>harness/generate.py</c> is the ONE reader of the headers (§10: two
/// parsers of the headers would be two implementations of the suite's semantics), so the manifest is generated once
/// per test process into a directory of this process's own (<c>generate.py --out</c>), and read from there; the repository's <c>suites/</c> is never written under a concurrent <c>run.py</c>.
/// A refused tree makes both theories
/// of <see cref="ConformanceSuiteTests"/> red at discovery, with the generator's refusals; a missing interpreter is a
/// loud failure, never a skip (<see cref="PythonInstrument"/>).</para>
/// <para><b>The adapter and the profile are read, never restated.</b> <c>harness/config.py</c> is their one loader
/// and validator, and the generator's audit (<c>generate.py --check</c>, a gate audit) validates every one of them, so
/// this class reads only the fields the in-process runner needs, from files already proved well formed: how a
/// Wise Owl diagnostic names its line (the adapter's <c>diagnostic</c>, a Python pattern whose one Python-only form,
/// <c>(?P&lt;name&gt;</c>, is .NET's <c>(?&lt;name&gt;</c>), which exit statuses say how a run unit ended (its
/// <c>termination</c>) and what the profile claims.
/// <see cref="BothRunnersRealCommandDriftTests"/> compares the two runners' verdicts on a rotating sample, which is what keeps this reading
/// and <c>run.py</c>'s the same.</para>
/// </remarks>
internal static class ConformanceSuite
{
    /// <summary>The compiler this pipeline runs the suite on: the name of its adapter (<c>adapters/wiseowl.json</c>).</summary>
    internal const string Compiler = "wiseowl";

    /// <summary>The compiler-neutral runner, <c>harness/run.py</c>.</summary>
    internal static string Harness { get; } = TestRepo.At("conformance-suite", "harness", "run.py");

    private static readonly Lazy<(SuiteProfile Profile, Regex Diagnostic, IReadOnlyDictionary<int, string> Terminations)> s_compiler =
        new(LoadCompiler, LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>The Wise Owl profile.</summary>
    internal static SuiteProfile Profile => s_compiler.Value.Profile;

    /// <summary>A Wise Owl diagnostic as its adapter reads one: a <c>line</c> group, and a <c>file</c> group.</summary>
    internal static Regex Diagnostic => s_compiler.Value.Diagnostic;

    /// <summary>How a run unit that ended with <paramref name="exit"/> tells the operating system it ended, <c>normal</c> or
    /// <c>error</c>, as the adapter's <c>termination</c> reads an exit status; null for a status that indicates neither.</summary>
    internal static string? Terminated(int exit) => s_compiler.Value.Terminations.GetValueOrDefault(exit);

    private static (SuiteProfile, Regex, IReadOnlyDictionary<int, string>) LoadCompiler()
    {
        using var adapter = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "adapters", Compiler + ".json")));
        string profileName = adapter.RootElement.GetProperty("profile").GetString()!;
        string pattern = adapter.RootElement.GetProperty("diagnostic").GetString()!;
        if (pattern.Contains("(?P=", StringComparison.Ordinal))
            throw new InvalidOperationException(
                $"adapters/{Compiler}.json's diagnostic uses a Python back-reference (?P=…), which this reader does not translate");
        var diagnostic = new Regex(pattern.Replace("(?P<", "(?<", StringComparison.Ordinal), RegexOptions.CultureInvariant);

        var terminations = adapter.RootElement.GetProperty("termination").EnumerateObject()
            .SelectMany(how => how.Value.EnumerateArray().Select(status => (Status: status.GetInt32(), how.Name)))
            .ToDictionary(t => t.Status, t => t.Name);
        return (SuiteProfile.Read(profileName), diagnostic, terminations);
    }
}

