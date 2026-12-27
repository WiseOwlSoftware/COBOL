// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>Builds the small C# program a test starts as a process of its own and kills. It is compiled in this process, never with
/// <c>dotnet run</c> or <c>dotnet build</c>: those leave host-wide servers (<c>VBCSCompiler</c>, MSBuild nodes) that other builds use, and when
/// one of them starts under the test's child, killing the child's tree kills it too.</summary>
internal static class ChildProgram
{
    /// <summary>Compile <paramref name="source"/> to <c>&lt;name&gt;.dll</c> in <paramref name="directory"/>, started with
    /// <c>dotnet &lt;name&gt;.dll</c>, and return its path.</summary>
    internal static string Build(string directory, string name, string source)
    {
        string dll = Path.Combine(directory, name + ".dll");
        var compilation = CSharpCompilation.Create(name, [CSharpSyntaxTree.ParseText(source)],
            AssemblyPackager.ReferenceAssemblyPaths.Select(p => (MetadataReference)MetadataReference.CreateFromFile(p)),
            new CSharpCompilationOptions(OutputKind.ConsoleApplication, nullableContextOptions: NullableContextOptions.Enable));
        var emit = compilation.Emit(dll);
        Assert.True(emit.Success, string.Join("\n", emit.Diagnostics));
        AssemblyPackager.Package(dll, library: false);   // the runtimeconfig.json that makes it launchable by `dotnet`
        return dll;
    }
}
