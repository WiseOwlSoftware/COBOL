// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Xunit;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A COBOL WORD THAT SPELLS A TYPE THE GENERATED CODE NAMES BY SIMPLE NAME IS NEVER GIVEN THAT SPELLING AS A C# NAME
/// (<see cref="CsNames.ImportedTypeNames"/>). The generated file imports <c>System</c> and the runtime's
/// namespaces and writes <c>CobolString.Store(…)</c>, <c>HostLanding.LandText(…)</c> and <c>Int128</c> unqualified, so a
/// field, member, parameter or host class spelled the same shadows the type and the module draws CS0236 / CS0120 /
/// CS1061 on legal COBOL. Every <see cref="CsNameScope"/> is therefore seeded with the imported type names, DERIVED
/// from <see cref="CsNames.ImportedNamespaces"/>. This class holds the runtime's side of the seed to every top-level
/// public type Roslyn sees in those namespaces, and gives a COBOL word spelled like an imported type the next free name
/// in every scope kind.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ImportedTypeNameDriftTests
{
    /// <summary>The compilation the generated code is compiled against, as far as its names go: the framework's reference
    /// set (the host's own, as <c>RoslynBackend</c> builds it) and the runtime assembly.</summary>
    private static CSharpCompilation FrameworkCompilation()
    {
        var refs = AssemblyPackager.ReferenceAssemblyPaths
            .Select(p => (MetadataReference)MetadataReference.CreateFromFile(p))
            .Append(MetadataReference.CreateFromFile(typeof(ICobolProgram).Assembly.Location));
        return CSharpCompilation.Create("probe", [], refs, new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
    }

    private static INamespaceSymbol NamespaceOf(CSharpCompilation compilation, string dotted) =>
        dotted.Split('.').Aggregate(compilation.GlobalNamespace, (ns, part) => ns.GetNamespaceMembers().Single(n => n.Name == part));

    private static IEnumerable<string> PublicTypeNames(CSharpCompilation compilation, string dotted) =>
        NamespaceOf(compilation, dotted).GetTypeMembers()
            .Where(t => t.DeclaredAccessibility == Accessibility.Public)
            .Select(t => t.Name)
            .Distinct();

    [Fact]
    public void ImportedTypeNames_HoldEveryPublicTypeOfTheRuntimeNamespacesTheGeneratedFileImports()
    {
        var compilation = FrameworkCompilation();
        var missing = new List<string>();
        foreach (string ns in CsNames.ImportedNamespaces.Where(n => n != "System"))
            foreach (string name in PublicTypeNames(compilation, ns))
                if (!CsNames.ImportedTypeNames.Contains(name))
                    missing.Add($"{ns}.{name}");
        Assert.Contains("CobolString", CsNames.ImportedTypeNames.Items);   // the probe sees the names it guards
        Assert.Contains("HostLanding", CsNames.ImportedTypeNames.Items);
        Assert.Contains("Int128", CsNames.ImportedTypeNames.Items);
        Assert.True(missing.Count == 0,
            "these public runtime types are imported by the generated file but CsNames.ImportedTypeNames lacks them: "
            + string.Join(", ", missing));
    }

    [Fact]
    public void ACobolWordSpelledLikeAnImportedType_IsGivenTheNextFreeNameInEveryScopeKind()
    {
        foreach (var scope in new[] { CsNameScope.RecordStruct(), CsNameScope.ProgramClass(), CsNameScope.HostEntry("Host"),
                                      CsNameScope.ModuleTypes(["Registrar"]) })
        {
            Assert.Equal("CobolString_2", CsNames.Allocate("CobolString", scope));
            Assert.Equal("CobolString_3", CsNames.Allocate("CobolString", scope));
            Assert.Equal("Int128_2", CsNames.Allocate("Int128", scope));
            Assert.Equal("HostLanding_2", CsNames.Allocate("HostLanding", scope));
            Assert.Equal("HostLanding_2_2", CsNames.Allocate("HostLanding_2", scope));   // a written HostLanding-2 after the rename
            Assert.Equal("HOSTLANDING", CsNames.Allocate("HOSTLANDING", scope));         // C# is case-sensitive: a different identifier
            Assert.Equal("CobolStringX", CsNames.Allocate("CobolStringX", scope));
        }
    }
}
