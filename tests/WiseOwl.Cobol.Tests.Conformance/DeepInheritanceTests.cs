// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Text;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A long derivation in which every class overrides one method. An INVOKE on an object of the last class runs that class's method (ISO §2023:9.3.5),
/// through a typed and through a universal object reference, and a method only the first class has is reached from the last.
/// The number of levels is one at which work that doubles with each level does not come to an end.
/// </summary>
public sealed class DeepInheritanceTests
{
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnOverrideAtEveryLevel_RunsTheMethodOfTheObjectsClass(int edition)
    {
        const int levels = 40;
        var source = new StringBuilder();
        for (int i = 0; i < levels; i++)
        {
            string parent = i == 0 ? "BASE" : $"K{i - 1}";
            source.Append($"""
                IDENTIFICATION DIVISION.
                CLASS-ID. K{i} INHERITS {parent}.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS {parent}.
                OBJECT.
                PROCEDURE DIVISION.
                {(i == 0 ? "METHOD-ID. FIRST-ONLY.\nPROCEDURE DIVISION.\n    DISPLAY \"FIRST\".\nEND METHOD FIRST-ONLY.\n" : "")}METHOD-ID. WHO{(i == 0 ? "" : " OVERRIDE")}.
                PROCEDURE DIVISION.
                    DISPLAY "LEVEL {i}".
                END METHOD WHO.
                END OBJECT.
                END CLASS K{i}.

                """);
        }
        source.Append($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DEEPINH.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K0 CLASS K{levels - 1}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE K0.
            01 U USAGE OBJECT REFERENCE.
            PROCEDURE DIVISION.
                INVOKE K{levels - 1} "NEW" RETURNING O
                SET U TO O
                INVOKE O "WHO"
                INVOKE U "WHO"
                INVOKE O "FIRST-ONLY"
                STOP RUN.
            END PROGRAM DEEPINH.
            """);
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source.ToString());
        Assert.Equal((0, ""), (exit, stderr));
        Assert.Equal($"LEVEL {levels - 1}\nLEVEL {levels - 1}\nFIRST", stdout.ReplaceLineEndings("\n").TrimEnd());
    }

    /// <summary>The same for interfaces: at every level two interfaces inherit from the one below and one inherits from both, so the last inherits from the first
    /// along two to the power of the number of levels paths. It has the first's method once (§2023:9.3.10), and an object of a class that
    /// implements the last is one of the first.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TwoInterfacesOfOneBase_AtEveryLevel_AreOneInheritance(int edition)
    {
        const int levels = 40;
        var source = new StringBuilder("""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. K0.
            PROCEDURE DIVISION.
            METHOD-ID. WHO.
            PROCEDURE DIVISION.
            END METHOD WHO.
            END INTERFACE K0.

            """);
        void Interface(string name, params string[] parents) => source.Append($"""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. {name} INHERITS FROM {string.Join(' ', parents)}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                {string.Join(' ', parents.Select(p => $"INTERFACE {p}"))}.
            PROCEDURE DIVISION.
            END INTERFACE {name}.

            """);
        for (int i = 1; i <= levels; i++)
        {
            Interface($"A{i}", $"K{i - 1}");
            Interface($"B{i}", $"K{i - 1}");
            Interface($"K{i}", $"A{i}", $"B{i}");
        }
        source.Append($"""
            IDENTIFICATION DIVISION.
            CLASS-ID. C INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE K{levels}.
            OBJECT. IMPLEMENTS K{levels}.
            PROCEDURE DIVISION.
            METHOD-ID. WHO.
            PROCEDURE DIVISION.
                DISPLAY "WHO OF C".
            END METHOD WHO.
            END OBJECT.
            END CLASS C.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DEEPINT.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS C INTERFACE K0.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE C.
            01 I USAGE OBJECT REFERENCE K0.
            PROCEDURE DIVISION.
                INVOKE C "NEW" RETURNING O
                SET I TO O
                INVOKE I "WHO"
                STOP RUN.
            END PROGRAM DEEPINT.
            """);
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source.ToString());
        Assert.Equal((0, ""), (exit, stderr));
        Assert.Equal("WHO OF C", stdout.Trim());
    }

    /// <summary>What a line of classes or interfaces costs the loader and the compiler is counted, not timed: the search for the implementation of each interface that a type lists, and the check of each
    /// member that is mapped apart (ECMA-335 II.12.2, II.22.23, II.22.27). Four times as many classes or interfaces name four times as many interfaces, and no member is mapped apart, on every back end.
    /// A class names its class interface, its factory object's, and the one interface that its superclass does not name; an INTERFACE-ID names the interface it inherits.</summary>
    [Theory]
    [InlineData(BackendId.CSharp, true, false)]
    [InlineData(BackendId.CSharp, false, true)]
    [InlineData(BackendId.CSharp, true, true)]
    [InlineData(BackendId.CilCecil, true, false)]
    [InlineData(BackendId.CilCecil, false, true)]
    [InlineData(BackendId.CilCecil, true, true)]
    [InlineData(BackendId.CilSrm, true, false)]
    [InlineData(BackendId.CilSrm, false, true)]
    [InlineData(BackendId.CilSrm, true, true)]
    public void ALineFourTimesAsLong_ListsFourTimesAsManyInterfaces(BackendId backend, bool classes, bool interfaces)
    {
        const int levels = 8;
        var shorter = Listed(levels, backend, classes, interfaces);
        var longer = Listed(4 * levels, backend, classes, interfaces);
        int each = (classes ? 2 : 0) + (interfaces ? 2 : 0), methods = (longer.Methods - shorter.Methods) / (3 * levels);
        Assert.Equal((shorter.Interfaces + 3 * levels * each, shorter.Methods + 3 * levels * methods, shorter.Apart), longer);
    }

    /// <summary>The interfaces of the module that its types name, the methods and the members mapped apart in the module of a line of <paramref name="levels"/> classes, of interfaces, or of
    /// both, where each class implements the interface of its level. What a type names is read from the C# where a back end writes C#, because the C# compiler adds to the module's rows every interface
    /// that a named one extends, and from the rows of the module otherwise.</summary>
    private static (int Interfaces, int Methods, int Apart) Listed(int levels, BackendId backend, bool classes, bool interfaces)
    {
        string dir = ScratchDirectory.Create("deep-inheritance");
        try
        {
            NonCobolElement.CompileCobol(dir, "DEEPLINE", (interfaces ? InterfaceLine(levels) : "") + (classes ? ClassLine(levels, interfaces) : Implementing(levels)), 2023, backend: backend);
            using var file = File.OpenRead(Path.Combine(dir, "DEEPLINE.dll"));
            using var pe = new PEReader(file);
            var metadata = pe.GetMetadataReader();
            int named = backend is BackendId.CSharp
                ? NamedInCSharp(File.ReadAllText(Path.Combine(dir, "DEEPLINE.g.cs")))
                : metadata.TypeDefinitions.SelectMany(t => metadata.GetTypeDefinition(t).GetInterfaceImplementations())
                    .Count(i => metadata.GetInterfaceImplementation(i).Interface.Kind is HandleKind.TypeDefinition);
            return (named, metadata.GetTableRowCount(TableIndex.MethodDef), metadata.GetTableRowCount(TableIndex.MethodImpl));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static int NamedInCSharp(string source)
    {
        var root = CSharpSyntaxTree.ParseText(source).GetRoot();
        var interfaces = root.DescendantNodes().OfType<InterfaceDeclarationSyntax>().Select(i => i.Identifier.ValueText).ToHashSet();
        return root.DescendantNodes().OfType<BaseListSyntax>().SelectMany(b => b.Types).Count(t => interfaces.Contains(t.Type.ToString()));
    }

    private static string ClassLine(int levels, bool implementing)
    {
        var source = new StringBuilder();
        for (int i = 0; i < levels; i++)
        {
            string parent = i == 0 ? "BASE" : $"K{i - 1}";
            source.Append($"""
                IDENTIFICATION DIVISION.
                CLASS-ID. K{i} INHERITS FROM {parent}.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS {parent}{(implementing ? $" INTERFACE I{i}" : "")}.
                FACTORY.
                PROCEDURE DIVISION.
                METHOD-ID. F{i}.
                PROCEDURE DIVISION.
                END METHOD F{i}.
                END FACTORY.
                OBJECT.{(implementing ? $" IMPLEMENTS I{i}." : "")}
                PROCEDURE DIVISION.
                METHOD-ID. M{i}.
                PROCEDURE DIVISION.
                END METHOD M{i}.
                END OBJECT.
                END CLASS K{i}.

                """);
        }
        return source.ToString();
    }

    private static string InterfaceLine(int levels)
    {
        var source = new StringBuilder();
        for (int i = 0; i < levels; i++)
            source.Append($"""
                IDENTIFICATION DIVISION.
                INTERFACE-ID. I{i}{(i == 0 ? "." : $" INHERITS FROM I{i - 1}.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    INTERFACE I{i - 1}.")}
                PROCEDURE DIVISION.
                METHOD-ID. M{i}.
                PROCEDURE DIVISION.
                END METHOD M{i}.
                END INTERFACE I{i}.

                """);
        return source.ToString();
    }

    /// <summary>A class that implements the last interface of a line, and so every one of them (§2023:11.8.4 GR2 b)).</summary>
    private static string Implementing(int levels) => $"""
            IDENTIFICATION DIVISION.
            CLASS-ID. C INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE I{levels - 1}.
            OBJECT. IMPLEMENTS I{levels - 1}.
            PROCEDURE DIVISION.
            {string.Concat(Enumerable.Range(0, levels).Select(i => $"METHOD-ID. M{i}.\nPROCEDURE DIVISION.\nEND METHOD M{i}.\n"))}
            END OBJECT.
            END CLASS C.
            """;
}
