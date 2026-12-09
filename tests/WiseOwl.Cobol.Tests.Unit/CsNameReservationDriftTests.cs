// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY MEMBER THE CODE GENERATOR WRITES INTO A RECORD STRUCT OR A PROGRAM CLASS UNDER A NAME A COBOL WORD CAN
/// SPELL IS RESERVED IN THAT SCOPE'S SEED (<see cref="CsNames"/>; kb/Work PB2093). A COBOL member is named by the ONE
/// allocator, <see cref="CsNames.Allocate"/>, over a scope seeded with the members the scope already carries; a
/// subordinate spelled <c>AsImage</c> or <c>Equals</c> drew CS0102 in the record struct, and a record spelled
/// <c>CloseFiles</c> in the program class, because the allocator knew only the COBOL siblings. So the seeds must be
/// TOTAL: this class reads every member declaration the generator emits under a name that begins with a letter (a
/// sanitized word begins with a letter, or with <c>_</c> and a digit — never <c>_</c> and a letter: ISO §2023:8.3.2.1, "The
/// hyphen or underscore shall not appear as the first or last character in such words") and the members C#
/// synthesizes for a record struct and the
/// <c>ICobolProgram</c> surface a program class implements, and is red when one is in neither seed.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class CsNameReservationDriftTests
{
    /// <summary>An emitted member declaration — a string literal that opens with an accessibility modifier:
    /// <c>w.Line($"public readonly string AsImage() …</c>, <c>w.Block("public void FromImage(…</c>, or a declaration
    /// handed to a helper as its signature (<c>"public void DescribeExternals()"</c>); the captured group is the
    /// member's name.</summary>
    private static readonly Regex EmittedMember = new(
        @"\$?@?""\s*(?:public|private|internal|protected)(?:\s+(?:static|readonly|override|sealed|new|const|ref))*\s+[^""(=;]*?\s(?<name>[A-Za-z][A-Za-z0-9_]*)\s*[(=;]",
        RegexOptions.Compiled);

    /// <summary>Members of the two generated classes that carry NO COBOL-named member, so nothing can collide with
    /// them: the <c>__CobolModule</c> registrar's <c>EnsureRegistered</c> and <c>Register</c>, and the entry class <c>Program</c>'s <c>Main</c>
    /// (<c>ModuleRegistrarEmitter.EmitEntryWrapper</c>).</summary>
    private static readonly HashSet<string> MembersOfClassesWithoutDataMembers = new(StringComparer.Ordinal)
    {
        "Main", "Register", "EnsureRegistered",
    };

    /// <summary>A member an emitter declares as an emit-tree node (kb/Work PB6902): <c>new MethodDecl("CloseFiles", …</c>,
    /// <c>new PropertyDecl("IsCobol85", …</c>, <c>new FieldDecl("…", …</c>; the captured group is the member's name.</summary>
    private static readonly Regex DeclaredMember = new(
        @"\bnew\s+(?:MethodDecl|PropertyDecl|FieldDecl)\(\s*""(?<name>[A-Za-z][A-Za-z0-9_]*)""", RegexOptions.Compiled);

    private static IEnumerable<(string Rel, string Name)> EmittedMemberNames()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Lowering");
        foreach (string f in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
            foreach (string line in File.ReadLines(f))
            {
                if (line.TrimStart().StartsWith("//", StringComparison.Ordinal)) continue;
                foreach (Match m in EmittedMember.Matches(line).Concat(DeclaredMember.Matches(line)))
                    yield return (Path.GetRelativePath(root, f), m.Groups["name"].Value);
            }
    }

    [Fact]
    public void EveryEmittedMemberName_IsReservedInItsScope()
    {
        var all = EmittedMemberNames().ToList();
        // The scan finds the members it guards — a regex that matched nothing would pass vacuously.
        Assert.Contains(all, e => e.Name == "AsImage");
        Assert.Contains(all, e => e.Name == "CloseFiles");   // a declared node (DeclaredMember)
        Assert.Contains(all, e => e.Name == "DescribeExternals");   // text
        var unreserved = all
            .Where(e => !CsNames.RecordStructMembers.Contains(e.Name) && !CsNames.ProgramClassMembers.Contains(e.Name)
                        && !CsNames.HostEntryMembers.Contains(e.Name)
                        && !MembersOfClassesWithoutDataMembers.Contains(e.Name))
            .Select(e => $"{e.Rel}: {e.Name}")
            .Distinct()
            .ToList();
        Assert.True(unreserved.Count == 0,
            "the code generator writes these members under a name a COBOL word can spell, but no CsNames seed reserves "
            + "it, so a data item spelled the same draws CS0102 (kb/Work PB2093) — add each to CsNames.RecordStructMembers "
            + "or CsNames.ProgramClassMembers (or, for a host-entry class, CsNames.HostEntryMembers):\n  "
            + string.Join("\n  ", unreserved));
    }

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

    /// <summary>⛔ AN ALLOCATED NAME IS NEVER A C# KEYWORD, AND NO NAME CARRIES A C#-ONLY <c>@</c> (kb/Work PB4265). The
    /// model's names are CLR names, the same for every backend (DESIGN-backend-abstraction §1.2, §2.4); the <c>@int</c>
    /// escape <see cref="DataItem.Sanitize"/> used to append was a C# spelling stored on the model, and every name built
    /// from it — <c>_redef_@int</c>, <c>_scell_@int</c>, <c>__cap_@int</c>, <c>__sum_@int_1</c> — was refused by the C#
    /// compiler on legal COBOL. Every scope kind refuses every reserved keyword the Roslyn the compiler builds against
    /// knows, and <see cref="CsNames.CSharpReservedKeywords"/> — written in the model, which references no Roslyn
    /// (kb/Work PB4272) — is exactly that set, so the list cannot fall behind a new C# version.</summary>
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
            Assert.Equal(k, DataItem.Sanitize(k));
        Assert.Equal("_redef_int_2", "_redef_" + CsNames.Allocate(DataItem.Sanitize("int"), CsNameScope.ProgramClass()));
    }
}
