// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The compiler the tests start is the one of the last build (DESIGN-test-build-ci.md section 3.21): the build releases what its
/// output holds, so no test measures an older compiler.</summary>
public class ReleasedCompilerTests
{
    [Theory]
    [InlineData("cobol.dll")]
    [InlineData("WiseOwl.Cobol.Compiler.dll")]
    [InlineData("WiseOwl.Cobol.Model.dll")]
    [InlineData("WiseOwl.Cobol.Runtime.dll")]
    public void TheReleasedCompiler_IsTheOneTheBuildMade(string assembly) =>
        Assert.Equal(File.ReadAllBytes(TestRepo.SrcBin("WiseOwl.Cobol.Cli", assembly)),
                     File.ReadAllBytes(Path.Combine(Path.GetDirectoryName(TestRepo.CobolCommand)!, assembly)));
}
