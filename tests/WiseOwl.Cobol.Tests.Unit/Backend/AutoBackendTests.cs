// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// The default back end (kb/Work PB6838 plan sections 1, 3, F8, F9; PB6855). While no family is Lowered auto is the C# back end: it names the C# printer as the one that ran and why, and constructs no IL
/// printer; its composition names its parts, the admission floor and the family statuses; once a family is Lowered it needs an IL emitter, asks the admission predicate of the lowered tree, and a decline
/// is not a failure; the selection (<c>--backend</c>, else <c>WISEOWL_COBOL_BACKEND</c>, else auto) reads the one variable.
/// </summary>
public sealed class AutoBackendTests
{
    private sealed class StubIlPrinter : TreePrinterBackend
    {
        public override BackendId Id => BackendId.CilCecil;
        internal override BackendArtifact PrintModule(EmitModule module, BoundCompilation program, BackendOptions options) =>
            throw new InvalidOperationException("the IL emitter printed a module Admission declined");
    }

    private static CompilerDriver.Result Compile(CodeGenBackend backend, out string dir)
    {
        dir = ScratchDirectory.Create("auto-backend-");
        string source = Path.Combine(dir, CilWitnesses.Cil2.SourceFile);
        File.WriteAllText(source, CilWitnesses.Cil2.Source);
        return CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Of(CilWitnesses.Cil2.Edition), Path.Combine(dir, CilWitnesses.Cil2.AssemblyFile),
            SourceFormat: CilWitnesses.Cil2.Format), backend);
    }

    [Fact]
    public void WithNoFamilyLowered_AutoIsTheCSharpBackEnd_NamesItsReason_AndConstructsNoIlPrinter()
    {
        int constructed = 0;
        var auto = new AutoBackend(new RoslynBackend(), BackendId.CilCecil, () => { constructed++; return new StubIlPrinter(); });
        CompilerDriver.Result result = Compile(auto, out string dir);
        try
        {
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            Assert.Equal(BackendId.CSharp, result.Backend);
            Assert.Equal("no construct family is lowered to IL yet", result.BackendReason);
            Assert.True(File.Exists(Path.ChangeExtension(result.OutputDll, ".g.cs")), "auto always prints the .g.cs");
            Assert.Equal(0, constructed);
            Assert.Equal("back end: csharp (auto: no construct family is lowered to IL yet)", Program.BackendLine(BackendId.Auto, result));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void TheListing_NamesTheBackEndUsed_AndWhyAutoChoseIt()
    {
        string dir = ScratchDirectory.Create("auto-listing-");
        try
        {
            string source = Path.Combine(dir, CilWitnesses.Cil2.SourceFile);
            File.WriteAllText(source, CilWitnesses.Cil2.Source);
            var options = new CompilerDriver.Options(source, EditionInfo.Of(CilWitnesses.Cil2.Edition), Path.Combine(dir, CilWitnesses.Cil2.AssemblyFile),
                SourceFormat: CilWitnesses.Cil2.Format) { Listing = new WiseOwl.Cobol.Listing.ListingRequest(OutputBase: Path.Combine(dir, "lst")) };
            CompilerDriver.Result result = CompilerDriver.Compile(options, Backends.Create(BackendId.Auto));
            Assert.Equal("csharp", result.Listing!.Header.Backend);
            Assert.Equal("no construct family is lowered to IL yet", result.Listing.Header.BackendReason);
            Assert.Equal("csharp (auto: no construct family is lowered to IL yet)", BackendOption(result));
            Assert.Matches(@"(?m)^--backend +default +csharp \(auto: no construct family is lowered to IL yet\)", File.ReadAllText(Path.Combine(dir, "lst.lst")));
            // A back end the user named is named by itself.
            result = CompilerDriver.Compile(options, Backends.Create(BackendId.CSharp));
            Assert.Equal("csharp", result.Listing!.Header.Backend);
            Assert.Null(result.Listing.Header.BackendReason);
            Assert.Equal("csharp", BackendOption(result));

            static string BackendOption(CompilerDriver.Result compiled) =>
                Assert.Single(compiled.Listing!.Options, o => o.Name == "--backend").Value;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void WithAFamilyLowered_AProgramOfAnotherFamilyIsDeclined_NotFailed_AndCompilesByCSharp()
    {
        int constructed = 0;
        EmitFamilyStatuses lowered = EmitFamilyStatuses.Current.With(EmitFamily.Display, EmitFamilyStatus.Lowered);
        var auto = new AutoBackend(new RoslynBackend(), BackendId.CilCecil, () => { constructed++; return new StubIlPrinter(); }, lowered);
        CompilerDriver.Result result = Compile(auto, out string dir);
        try
        {
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            Assert.Equal(BackendId.CSharp, result.Backend);
            // the first decline: the program shell, whose module header is a node, is not lowered
            Assert.Contains("program definitions is not lowered, so the auto back end prints the program as C#", result.BackendReason, StringComparison.Ordinal);
            Assert.Equal(0, constructed);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void ALoweredFamilyWithNoIlPrinter_IsRefusedAtConstruction()
    {
        EmitFamilyStatuses lowered = EmitFamilyStatuses.Current.With(EmitFamily.Move, EmitFamilyStatus.Lowered);
        Assert.Throws<InvalidOperationException>(() => new AutoBackend(new RoslynBackend(), BackendId.CilCecil, il: null, lowered));
        Assert.Throws<ArgumentOutOfRangeException>(() => new AutoBackend(new RoslynBackend(), BackendId.CSharp));
    }

    [Fact]
    public void TheComposition_NamesTheWriterTheFloorTheFamiliesAndTheCSharpPart()
    {
        var auto = new AutoBackend(new RoslynBackend(), BackendId.CilCecil);
        Assert.Equal($"auto(il=cecil,admit=lowered,families={EmitFamilyStatuses.Current.Fingerprint}; cs=csharp)", auto.Composition);
        Assert.NotEqual(auto.Composition, new AutoBackend(new RoslynBackend(), BackendId.CilSrm).Composition);
        var moved = new AutoBackend(new RoslynBackend(), BackendId.CilCecil, () => new StubIlPrinter(), EmitFamilyStatuses.Current.With(EmitFamily.Display, EmitFamilyStatus.Lowered));
        Assert.NotEqual(auto.Composition, moved.Composition);
        Assert.Equal("csharp", new RoslynBackend().Composition);
        Assert.Equal("cecil", Backends.Create(BackendId.CilCecil).Composition);
        Assert.Equal("srm", Backends.Create(BackendId.CilSrm).Composition);
        Assert.Equal(auto.Composition, Backends.Create(BackendId.Auto).Composition);
    }

    [Fact]
    public void TheClosure_OfAutoWithNoFamilyLowered_IsTheCSharpPartsAndTheLoweringOnly()
    {
        var names = Backends.Create(BackendId.Auto).ClosureAssemblies.Select(a => a.GetName().Name).ToList();
        Assert.Contains("WiseOwl.Cobol.Backend.CSharp", names);
        Assert.Contains("WiseOwl.Cobol.Lowering", names);
        Assert.DoesNotContain(names, n => n!.StartsWith("WiseOwl.Cobol.Backend.Cil", StringComparison.Ordinal));
    }

    [Theory]
    [InlineData(null, null, BackendId.Auto, null)]
    [InlineData(null, "", BackendId.Auto, null)]
    [InlineData(null, "csharp", BackendId.CSharp, null)]
    [InlineData("cecil", "csharp", BackendId.CilCecil, null)]
    [InlineData("auto", "srm", BackendId.Auto, null)]
    [InlineData(null, "srm", BackendId.CilSrm, null)]
    public void TheSelection_IsTheOptionThenTheVariableThenAuto(string? option, string? variable, BackendId expected, string? error)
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
