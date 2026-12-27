// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY MEMBER THE CODE GENERATOR WRITES INTO A RECORD STRUCT OR A PROGRAM CLASS UNDER A NAME A COBOL WORD CAN
/// SPELL IS RESERVED IN THAT SCOPE'S SEED (<see cref="CsNames"/>). A COBOL member is named by the ONE
/// allocator, <see cref="CsNames.Allocate"/>, over a scope seeded with the members the scope already carries; a
/// subordinate spelled <c>AsImage</c> or <c>Equals</c> draws CS0102 in the record struct, and a record spelled
/// <c>CloseFiles</c> in the program class, if the allocator knows only the COBOL siblings. So the seeds must be
/// TOTAL: this class holds the members C# synthesizes for a record struct and the <c>ICobolProgram</c> surface a program
/// class implements to the seeds, and pins the allocator's suffixes and its refusal of every C# reserved keyword.
/// </summary>
public sealed class CsNameReservationDriftTests
{
    [Fact]
    public void EveryMemberCSharpSynthesizesForARecordStruct_IsReserved()
    {
        var tree = CSharpSyntaxTree.ParseText("record struct S { public int X; }");
        var compilation = CSharpCompilation.Create("probe", [tree],
            [MetadataReference.CreateFromFile(typeof(object).Assembly.Location)],
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));
        var s = compilation.GetTypeByMetadataName("S")!;
        var synthesized = s.GetMembers().Where(m => m.CanBeReferencedByName || m.Kind == SymbolKind.Method)
            .Select(m => m.Name)
            .Where(n => n != "X" && !n.StartsWith('.') && !n.Contains('<'))
            .Distinct()
            .ToList();
        Assert.Contains("Equals", synthesized);   // the probe sees the synthesized members it guards
        var missing = synthesized.Where(n => !CsNames.RecordStructMembers.Contains(n)).ToList();
        Assert.True(missing.Count == 0,
            "C# synthesizes these members for every record struct, but CsNames.RecordStructMembers does not reserve "
            + "them: " + string.Join(", ", missing));
    }

    [Fact]
    public void EveryICobolProgramMember_IsReservedInTheProgramClass()
    {
        // A property's accessors are its METHODS to reflection, but the name the class scope holds is the property's own.
        var missing = typeof(ICobolProgram).GetMethods().Where(m => !m.IsSpecialName).Select(m => m.Name)
            .Concat(typeof(ICobolProgram).GetProperties().Select(p => p.Name))
            .Where(n => !CsNames.ProgramClassMembers.Contains(n)).Distinct().ToList();
        Assert.True(missing.Count == 0,
            "a program class implements ICobolProgram, but CsNames.ProgramClassMembers does not reserve: "
            + string.Join(", ", missing));
    }

    [Fact]
    public void Allocate_TakesTheSmallestFreeSuffix_InSourceOrder()
    {
        var scope = CsNameScope.RecordStruct();
        Assert.Equal("F", CsNames.Allocate("F", scope));
        Assert.Equal("F_2", CsNames.Allocate("F", scope));
        Assert.Equal("F_2_2", CsNames.Allocate("F_2", scope));   // a written F-2 after two F's
        Assert.Equal("AsImage_2", CsNames.Allocate("AsImage", scope));
        Assert.Equal("Equals_2", CsNames.Allocate("Equals", scope));
        var program = CsNameScope.ProgramClass();
        Assert.Equal("CloseFiles_2", CsNames.Allocate("CloseFiles", program));
        Assert.Equal("AsImage", CsNames.Allocate("AsImage", program));   // a record struct's member, not the class's
    }

    /// <summary>The next name of a repeated base is sought from its last suffix, and is still the smallest free one: a suffix taken by a word of the source is passed over.</summary>
    [Fact]
    public void Allocate_OfARepeatedBase_PassesOverTheSuffixesTaken()
    {
        var scope = CsNameScope.RecordStruct();
        Assert.Equal("F_3", CsNames.Allocate("F_3", scope));   // a written F-3
        Assert.Equal(["F", "F_2", "F_4", "F_5"], Enumerable.Range(0, 4).Select(_ => CsNames.Allocate("F", scope)));
        Assert.Equal("F_6", CsNames.Allocate("F_6", scope));
        Assert.Equal(["F_7", "F_8"], Enumerable.Range(0, 2).Select(_ => CsNames.Allocate("F", scope)));
    }

    /// <summary>⛔ AN ALLOCATED NAME IS NEVER A C# KEYWORD, AND NO NAME CARRIES A C#-ONLY <c>@</c>. The
    /// model's names are CLR names, the same for every backend (DESIGN-backend-abstraction §1.2, §2.4); the <c>@int</c>
    /// escape <see cref="CsNames.Sanitize"/> would append is a C# spelling stored on the model, and every name built
    /// from it — <c>_redef_@int</c>, <c>_scell_@int</c>, <c>__cap_@int</c>, <c>__sum_@int_1</c> — is refused by the C#
    /// compiler on legal COBOL. Every scope kind refuses every reserved keyword the Roslyn the compiler builds against
    /// knows, and <see cref="CsNames.CSharpReservedKeywords"/> — written in the model, which references no Roslyn
    /// — is exactly that set, so the list cannot fall behind a new C# version.</summary>
    [Fact]
    public void EveryScopeKind_RefusesEveryCSharpReservedKeyword_AndSanitizeNeverEscapes()
    {
        var keywords = Microsoft.CodeAnalysis.CSharp.SyntaxFacts.GetReservedKeywordKinds()
            .Select(Microsoft.CodeAnalysis.CSharp.SyntaxFacts.GetText).ToList();
        Assert.Contains("int", keywords);   // the probe sees what it guards
        Assert.Equal(keywords.Order(StringComparer.Ordinal), CsNames.CSharpReservedKeywords.Order(StringComparer.Ordinal));
        var scopes = new (string Kind, Func<CsNameScope> Make)[]
        {
            ("record struct", CsNameScope.RecordStruct), ("program class", CsNameScope.ProgramClass),
            ("host entry", () => CsNameScope.HostEntry("Host")), ("module types", () => CsNameScope.ModuleTypes(["Registrar"])),
        };
        var bad = new List<string>();
        foreach (var (kind, make) in scopes)
        {
            var scope = make();
            foreach (string k in keywords)
                if (CsNames.Allocate(k, scope) is var got && got != k + "_2") bad.Add($"{kind}: {k} -> {got}");
        }
        Assert.True(bad.Count == 0, "a scope allocated a C# keyword as a CLR name: " + string.Join(", ", bad));
        // A keyword a COBOL word can spell (letters only; '__arglist' cannot be a word, §2023:8.3.2.1) keeps its spelling as
        // the base: the scope, not an '@', keeps the allocated name legal.
        foreach (string k in keywords.Where(static k => k.All(char.IsAsciiLetterLower)))
            Assert.Equal(k, CsNames.Sanitize(k));
        Assert.Equal("_redef_int_2", "_redef_" + CsNames.Allocate(CsNames.Sanitize("int"), CsNameScope.ProgramClass()));
    }
}
