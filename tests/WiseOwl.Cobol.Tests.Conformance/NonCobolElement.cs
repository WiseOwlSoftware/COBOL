// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE ONE BUILDER OF A REAL NON-COBOL ELEMENT FOR A TEST. The corpus cannot carry a rule whose
/// subject is a non-COBOL runtime element (every golden's activator is the operating system), so the tests that pin
/// those determinations build one: a C# assembly compiled here with Roslyn and placed beside Wise Owl COBOL modules,
/// which a .NET host loads exactly as a user's would. Before this the Roslyn reference set and the host's runtime
/// configuration were written out in each such test, three copies that could drift (a host missing the runtime
/// reference compiles in one test and not the next).
/// </summary>
internal static class NonCobolElement
{
    /// <summary>Compile COBOL <paramref name="source"/> to <c>&lt;dir&gt;/&lt;name&gt;.dll</c> at
    /// <paramref name="dialect"/>, asserting success — a module a host loads by its file name. <paramref name="format"/> is the
    /// reference format the text is written in (<see cref="TestSourceFormat"/>; a witness of a 1985 row passes
    /// <see cref="InitialReferenceFormat.Fixed"/>), and <paramref name="backend"/> the back end, null for the one in force.</summary>
    public static void CompileCobol(string dir, string name, string source, int dialect = 2023,
        InitialReferenceFormat format = TestSourceFormat.Inline, BackendId? backend = null, bool definitions = false)
    {
        string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialect), Path.Combine(dir, name + ".dll"), SourceFormat: format, RepositoryDefinitions: definitions), backend);
        Assert.True(r.Success, $"compile {name}: {string.Join("; ", r.Diagnostics.Errors())}");
    }

    /// <summary>Compile C# <paramref name="source"/> to <c>&lt;dir&gt;/&lt;assemblyName&gt;.dll</c> against the
    /// framework and the Wise Owl COBOL runtime. A HOST (<paramref name="runtimeConfigOf"/> names a COBOL module in
    /// <paramref name="dir"/>) is a console application and takes that module's runtime configuration, because it is
    /// a framework-dependent app like the modules beside it; a LIBRARY (<paramref name="runtimeConfigOf"/> null) is a
    /// class library. <paramref name="cobolModules"/> names the COBOL modules in <paramref name="dir"/> the element
    /// references at compile time — a host that calls their generated host entries (DESIGN-external-repository §4.3).</summary>
    public static void CompileCSharp(string dir, string assemblyName, string source, string? runtimeConfigOf,
        params string[] cobolModules)
    {
        // An ordinary MSBuild host's reference set: the framework's REFERENCE assemblies, never the implementation
        // assemblies (System.Private.CoreLib) this process runs on; a module that referenced one of those fails such a
        // host with CS0012.
        var refs = AssemblyPackager.ReferenceAssemblyPaths
            .Select(p => (MetadataReference)MetadataReference.CreateFromFile(p))
            .Append(MetadataReference.CreateFromFile(typeof(WiseOwl.Cobol.Runtime.Control.ProgramTable).Assembly.Location))
            .Concat(cobolModules.Select(m => MetadataReference.CreateFromFile(Path.Combine(dir, m + ".dll"))))
            .ToList();
        var compilation = CSharpCompilation.Create(assemblyName, [CSharpSyntaxTree.ParseText(source)], refs,
            new CSharpCompilationOptions(runtimeConfigOf is null ? OutputKind.DynamicallyLinkedLibrary : OutputKind.ConsoleApplication,
                allowUnsafe: true, nullableContextOptions: NullableContextOptions.Enable));
        var emit = compilation.Emit(Path.Combine(dir, assemblyName + ".dll"));
        Assert.True(emit.Success, string.Join("\n", emit.Diagnostics));
        if (runtimeConfigOf is not null)
            File.Copy(Path.Combine(dir, runtimeConfigOf + ".runtimeconfig.json"), Path.Combine(dir, assemblyName + ".runtimeconfig.json"));
    }
}
