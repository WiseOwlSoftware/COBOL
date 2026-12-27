// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// The selection of a back end: the option <c>--backend</c>, else the variable <c>WISEOWL_COBOL_BACKEND</c>, else the default, which <c>auto</c> also selects and which is the C# back end; the back end a
/// compilation used is the one its <c>--timings</c> line and its listing name; and the string a compiled-program cache keys a back end by, which no two back ends share.
/// </summary>
public sealed class BackendSelectionTests
{
    /// <summary>A default compilation is the C# back end's: it writes the generated C#, and its <c>--timings</c> line and its listing say <c>csharp</c>.</summary>
    [Theory]
    [InlineData(null)]
    [InlineData("auto")]
    [InlineData("csharp")]
    public void ACompilationByTheDefault_IsTheCSharpBackEnds_AndSaysSo(string? option)
    {
        string dir = ScratchDirectory.Create("default-backend-");
        try
        {
            string source = Path.Combine(dir, CilWitnesses.Cil2.SourceFile);
            File.WriteAllText(source, CilWitnesses.Cil2.Source);
            var options = new CompilerDriver.Options(source, EditionInfo.Of(CilWitnesses.Cil2.Edition), Path.Combine(dir, CilWitnesses.Cil2.AssemblyFile),
                SourceFormat: CilWitnesses.Cil2.Format) { Listing = new WiseOwl.Cobol.Listing.ListingRequest(OutputBase: Path.Combine(dir, "lst")) };
            CompilerDriver.Result result = CompilerDriver.Compile(options, Backends.Create(BackendSelection.Resolve(option, null, out _)!.Value));
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            Assert.Equal(BackendId.CSharp, result.Backend);
            Assert.Equal("back end: csharp", Program.BackendLine(result));
            Assert.True(File.Exists(Path.ChangeExtension(result.OutputDll, ".g.cs")), "the default compilation writes the .g.cs");
            Assert.Equal("csharp", result.Listing!.Header.Backend);
            Assert.Matches(@"(?m)^--backend +default +csharp *\r?$", File.ReadAllText(Path.Combine(dir, "lst.lst")));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A cache keys a compiled program by the back end's composition, so an image of one back end never answers for another's; <c>auto</c> and <c>csharp</c> are one back end and share the key.</summary>
    [Fact]
    public void NoTwoBackEnds_ShareAComposition()
    {
        Assert.Equal(["csharp", "srm", "cecil"], Enum.GetValues<BackendId>().Select(id => Backends.Create(id).Composition));
    }

    /// <summary>A default compilation loads no assembly of the CIL back ends: the C# back end's references none.</summary>
    [Fact]
    public void TheDefaultBackEnd_ReferencesNoCilBackEnd() =>
        Assert.DoesNotContain(Backends.Create(BackendNames.Default).GetType().Assembly.GetReferencedAssemblies(),
            static name => name.Name!.StartsWith("WiseOwl.Cobol.Backend.Cil", StringComparison.Ordinal) || name.Name == "Mono.Cecil");

    [Theory]
    [InlineData(null, null, BackendId.CSharp, null)]
    [InlineData(null, "", BackendId.CSharp, null)]
    [InlineData(null, "csharp", BackendId.CSharp, null)]
    [InlineData("cecil", "csharp", BackendId.CilCecil, null)]
    [InlineData("auto", "srm", BackendId.CSharp, null)]
    [InlineData(null, "srm", BackendId.CilSrm, null)]
    public void TheSelection_IsTheOptionThenTheVariableThenTheDefault(string? option, string? variable, BackendId expected, string? error)
    {
        Assert.Equal(expected, BackendSelection.Resolve(option, variable, out string? problem));
        Assert.Equal(error, problem);
    }

    [Fact]
    public void ABackEndNameThatIsNoBackEnd_IsAnErrorNamingItsSource_NeverADefault()
    {
        Assert.Null(BackendSelection.Resolve(null, "roslyn", out string? fromVariable));
        Assert.Contains("WISEOWL_COBOL_BACKEND must be one of auto, csharp, srm, cecil (got roslyn)", fromVariable, StringComparison.Ordinal);
        Assert.Null(BackendSelection.Resolve("roslyn", "csharp", out string? fromOption));
        Assert.Contains("--backend must be one of auto, csharp, srm, cecil (got roslyn)", fromOption, StringComparison.Ordinal);
    }
}
