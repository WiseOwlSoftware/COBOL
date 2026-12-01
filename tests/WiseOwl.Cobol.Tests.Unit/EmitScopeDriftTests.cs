// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY BACKEND EMISSION RUNS INSIDE <c>InvariantCultureScope</c> (kb/Work PB6282, PB3239). Code generation states no culture at
/// its formatting sites: the folder's <c>.editorconfig</c> turns CA1305 off because the scope is the one rule, so a backend reached
/// outside the scope would format a negative PICTURE P scale as U+2212 on an sv-SE host and its C# would not compile (CS1056).
/// Every product call of a backend builds its <c>BackendOptions</c> at the call (the seam's one input record), so this holds each
/// <c>new BackendOptions(</c> in <c>src/</c> to a statement under a <c>using (InvariantCultureScope.Enter())</c>, and holds the
/// rule's statement in the folder's analyzer configuration. <see cref="EmittedTextCultureTests"/> proves the behaviour end to end.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class EmitScopeDriftTests
{
    private static readonly Regex ScopeThenEmit = new(
        @"using\s*\(\s*InvariantCultureScope\.Enter\(\)\s*\)\s*(?:\{\s*)?(?:[\w.<>\[\]?]+\s+)?\w+\s*=\s*\w+\.Emit\([^;]*?new BackendOptions\(",
        RegexOptions.Compiled | RegexOptions.CultureInvariant);

    [Fact]
    public void EveryBackendEmission_IsUnderTheInvariantCultureScope()
    {
        string src = Path.Combine(TestRepo.Root, "src");
        var calls = new List<string>();
        var outside = new List<string>();
        foreach (string file in Directory.EnumerateFiles(src, "*.cs", SearchOption.AllDirectories))
        {
            if (file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal)) continue;
            string text = File.ReadAllText(file);
            int sites = Regex.Matches(text, @"new BackendOptions\(").Count;
            if (sites == 0) continue;
            string rel = Path.GetRelativePath(TestRepo.Root, file).Replace('\\', '/');
            calls.Add(rel);
            int scoped = ScopeThenEmit.Matches(text).Count;
            if (scoped != sites) outside.Add($"{rel}: {sites - scoped} of {sites} backend emission(s) outside InvariantCultureScope");
        }
        Assert.True(calls.Count > 0, "no product file builds BackendOptions; the scan's anchor moved, fix the scan rather than drop it");
        Assert.True(outside.Count == 0, string.Join("\n", outside));
    }

    [Fact]
    public void CodeGeneration_StatesTheScopeAsItsCultureRule()
    {
        string config = File.ReadAllText(Path.Combine(TestRepo.Root, "src", "WiseOwl.Cobol.Compiler", "CodeGen", ".editorconfig"));
        Assert.Contains("dotnet_diagnostic.CA1305.severity = none", config, StringComparison.Ordinal);
        Assert.Contains("InvariantCultureScope", config, StringComparison.Ordinal);
    }
}
