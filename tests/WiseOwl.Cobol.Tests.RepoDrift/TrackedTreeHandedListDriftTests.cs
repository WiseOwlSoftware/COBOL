// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>⛔ THE TRACKED-FILE LIST A HOST READS IS THE TREE'S LISTING (docs/rearchitecture/DESIGN-landing-pipeline.md
/// section 3.3). In a gate every host reads the list the gate wrote once (<see cref="TrackedTree.HandedListVariable"/>) instead of
/// starting its own <c>git ls-files</c>; this proves the list it read equals the listing of the tree it runs in (its C# sources), and that the
/// reader splits <c>git ls-files -z</c> output verbatim. Outside a gate both sides are listings of their own.</summary>
[Trait("Sweep", "tree")]
public sealed class TrackedTreeHandedListDriftTests
{
    /// <summary>Every tracked C# source: over a thousand paths to tell two listings apart, and no file a compiler test may
    /// not open.</summary>
    private static readonly TreeScope Sources = new(Under: [""], Kinds: [".cs"]);

    [Fact]
    public void TheListAHostReads_EqualsTheTreesListing()
    {
        var psi = new ProcessStartInfo("git", "ls-files -z") { WorkingDirectory = TestRepo.Root };
        ProcessObservation obs = ProcessObserver.ObserveOrThrow(psi);
        Assert.True(obs.ExitCode == 0, $"`git ls-files -z` exited {obs.ExitCode}: {obs.Stderr}");
        IReadOnlyList<string> listed = [.. TrackedTree.Split(obs.Stdout).Where(Sources.Holds)], read = TrackedTree.Files(Sources);
        Assert.True(listed.Count > 1000, $"the listing holds only {listed.Count} path(s)");
        Assert.True(listed.SequenceEqual(read, StringComparer.Ordinal),
            $"the tracked-file list this host read ({read.Count} paths"
            + (Environment.GetEnvironmentVariable(TrackedTree.HandedListVariable) is { Length: > 0 } f ? $", handed in {f}" : ", listed itself")
            + $") is not the tree's listing ({listed.Count} paths); first difference: "
            + (listed.Zip(read).FirstOrDefault(p => p.First != p.Second) is var (a, b) && a is not null ? $"{a} / {b}" : "in the count"));
    }

    /// <summary>The reader on planted <c>git ls-files -z</c> bytes: a space, a quote and a non-ASCII character arrive
    /// verbatim, and the trailing NUL makes no empty path.</summary>
    [Fact]
    public void TheReader_SplitsTheListingVerbatim() =>
        Assert.Equal(["a b.txt", "q\"uote.cs", "dir/Ω.cbl"], TrackedTree.Split("a b.txt\0q\"uote.cs\0dir/Ω.cbl\0"));
}
