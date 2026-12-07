// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Runtime.Loader;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// ⛔ D9, THE CONFINEMENT OF THE BACK ENDS' ASSEMBLIES (kb/Work PB6838 plan sections 2.2 and 5 F9, PB6855): a compile loads only the assemblies of the back end it uses.
/// <list type="bullet">
/// <item>With no family Lowered, <c>auto</c> is the C# back end exactly: after a default compile and after <c>--backend csharp</c> no <c>WiseOwl.Cobol.Backend.Cil*</c> and no Mono.Cecil assembly is
/// loaded, so the default compile pays nothing for the IL printer it never constructs;</item>
/// <item>after a Cecil-compiled program no <c>Microsoft.CodeAnalysis*</c> assembly is loaded: the IL route is Roslyn-free.</item>
/// </list>
/// The command's own entry (<c>Main</c>) runs in a collectible <see cref="AssemblyLoadContext"/> that loads every compiler and toolchain assembly itself, so what it lists is exactly what
/// the compile loaded, whatever the test host loaded before.
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class BackendLoadingDriftTests
{
    private sealed class IsolatedContext(string root) : AssemblyLoadContext("backend-loading", isCollectible: true)
    {
        private static bool Isolated(string name) =>
            name.StartsWith("WiseOwl.Cobol.", StringComparison.Ordinal) || name == "cobol" || name.StartsWith("Mono.Cecil", StringComparison.Ordinal)
            || name.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal);

        protected override Assembly? Load(AssemblyName assemblyName) =>
            assemblyName.Name is { } name && Isolated(name) && File.Exists(Path.Combine(root, name + ".dll"))
                ? ScratchDirectory.LoadAssembly(this, Path.Combine(root, name + ".dll")) : null;
    }

    private static string[] LoadedByACompile(params string[] arguments)
    {
        string root = Path.GetDirectoryName(typeof(Backends).Assembly.Location)!;
        string dir = ScratchDirectory.Create("backend-loading-");
        var context = new IsolatedContext(root);
        TextWriter savedOut = Console.Out, savedError = Console.Error;
        try
        {
            string source = Path.Combine(dir, CilWitnesses.Cil2.SourceFile);
            File.WriteAllText(source, CilWitnesses.Cil2.Source);
            Assembly cobol = ScratchDirectory.LoadAssembly(context, Path.Combine(root, "cobol.dll"));
            var output = new StringWriter();
            Console.SetOut(output);
            Console.SetError(output);
            object? exit = cobol.EntryPoint!.Invoke(null, [(string[])[source, .. arguments, "-o", Path.Combine(dir, "prog.dll")]]);
            Assert.True(exit is 0, $"the compile of {string.Join(" ", arguments)} ended with {exit}:\n{output}");
            return [.. context.Assemblies.Select(a => a.GetName().Name!).Order(StringComparer.Ordinal)];
        }
        finally
        {
            Console.SetOut(savedOut);
            Console.SetError(savedError);
            ScratchDirectory.Remove(dir);
            context.Unload();
        }
    }

    [Theory]
    [InlineData]
    [InlineData("--backend", "auto")]
    [InlineData("--backend", "csharp")]
    public void AutoAndCSharp_LoadNoIlAssembly_WhileNoFamilyIsLowered(params string[] arguments)
    {
        string[] loaded = LoadedByACompile(arguments);
        Assert.Contains("WiseOwl.Cobol.Backend.CSharp", loaded);
        Assert.Contains("WiseOwl.Cobol.Lowering", loaded);
        Assert.DoesNotContain(loaded, n => n.StartsWith("WiseOwl.Cobol.Backend.Cil", StringComparison.Ordinal) || n.StartsWith("Mono.Cecil", StringComparison.Ordinal));
    }

    [Fact]
    public void ACecilCompile_LoadsNoRoslynAssembly()
    {
        string[] loaded = LoadedByACompile("--backend", "cecil");
        Assert.Contains("WiseOwl.Cobol.Backend.Cil.Cecil", loaded);
        Assert.DoesNotContain(loaded, n => n.StartsWith("Microsoft.CodeAnalysis", StringComparison.Ordinal) || n == "WiseOwl.Cobol.Backend.CSharp");
    }
}
