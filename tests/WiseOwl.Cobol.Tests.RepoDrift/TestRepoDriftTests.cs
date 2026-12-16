// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// The one repo-root locator, <c>tests/_shared/TestRepo.cs</c>, finds this repository. The build targets audit
/// (<c>scripts/buildgraph.py</c> <c>root_anchors</c>) refuses a test source that finds the root another way.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class TestRepoDriftTests
{
    /// <summary>The locator resolves to a tree that really is this repo, not merely to some directory.</summary>
    [Fact]
    public void TestRepoRoot_IsThisRepository()
    {
        Assert.True(File.Exists(TestRepo.At("WiseOwl.Cobol.sln")), $"no WiseOwl.Cobol.sln at {TestRepo.Root}");
        Assert.True(Directory.Exists(TestRepo.Src("WiseOwl.Cobol.Compiler")), "src/WiseOwl.Cobol.Compiler is missing");
        Assert.True(TestRepo.ConstructRows().Count > 0, "tests/version-matrix/constructs/ holds no construct");
        Assert.True(File.Exists(TestRepo.Nist("corpus.tsv")), "tests/nist/corpus.tsv is missing");
        Assert.True(File.Exists(TestRepo.Specs("ISO_COBOL_2023.md")),
            "specs/ISO_COBOL_2023.md is missing — git submodule update --init --recursive");
        Assert.True(Directory.Exists(TestRepo.Scripts("spec")), "scripts/spec is missing");
    }
}
