// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A NAME JOINS THE NAME INDEX OF THE SOURCE ELEMENT THAT OWNS ITS RECORD, AT EVERY REGISTRATION (kb/Work PB3192). A
/// method definition is a source element of its own, and its data-names, condition-names, index-names and type-names are
/// local names (ISO §2023:8.4.6.2.2; §2023:13.18.27.3 SR4) that hide its object's of the spelling inside the method (§2023:11.7.4 GR5).
/// They used to join the CLASS's maps as they were bound and move to the method's scope only after the whole method had
/// bound (<c>OoScopeSubtree</c>), while type-names never moved: so a method constant's <c>LENGTH OF W</c> measured the
/// object's <c>W</c>, a method's <c>TYPEDEF</c> spelled like its object's drew "duplicate type-name", and the members of a
/// TYPE copy composed after the move leaked to every sibling method (the backend then failed CS0103). Every registration
/// now asks <c>NameScopeOf</c> (the owner of the item's root, recorded when a method's entry opens the record) — so a
/// copy made at any time lands in the right element — and the move is gone. This pins the funnels: the forest's
/// data-name and condition-name tables (the symbol table's) are written only by them (and by the
/// contained-program inheritance of a container's GLOBAL names, which no method has), and the type-name table only through
/// the declaring element's own table.
/// </summary>
public sealed class MethodNameRegistrationDriftTests
{
    private static readonly string BindingDir = TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding");

    /// <summary>The calls that write the data-name and condition-name tables (the symbol table's since listing step 6b's closing
    /// slice, kb/Work PB5932; its data-name and condition-name tables' since the decomposition's step 12, kb/Work PB6484), and the one member (and its file) that may make each: the data binder's two registration funnels,
    /// and the symbol table's inheritance of a container's GLOBAL item (<c>SymbolTable.InheritGlobalItem</c>, which
    /// <c>DataBinder.InheritGlobalSubtree</c> calls for each item).</summary>
    private static readonly (Regex Call, string File, string Member)[] MapWriters =
    [
        (new(@"Symbols\.DataNames\.DeclareDataName\(", RegexOptions.Compiled), "DataBinder.cs", "RegisterName"),
        (new(@"Symbols\.ConditionNames\.DeclareConditionName\(", RegexOptions.Compiled), "DataBinder.cs", "RegisterCondition"),
        (new(@"(?<![.\w])DataNames\.DeclareDataName\(item, name, null\)", RegexOptions.Compiled), "SymbolTable.cs", "InheritGlobalItem"),
        (new(@"(?<![.\w])ConditionNames\.DeclareConditionName\(cond, null\)", RegexOptions.Compiled), "SymbolTable.cs", "InheritGlobalItem"),
    ];

    [Fact]
    public void TheForestsNameMaps_AreWrittenOnlyByTheRegistrationFunnelsAndTheContainedProgramInheritance()
    {
        List<string> offenders = [];
        var found = new int[MapWriters.Length];
        foreach (var file in Directory.EnumerateFiles(BindingDir, "*.cs", SearchOption.AllDirectories))
        {
            string[] lines = File.ReadAllLines(file);
            for (int i = 0; i < lines.Length; i++)
                for (int w = 0; w < MapWriters.Length; w++)
                {
                    if (!MapWriters[w].Call.IsMatch(lines[i]) || lines[i].TrimStart().StartsWith("//", StringComparison.Ordinal)) continue;
                    found[w]++;
                    if (!(Path.GetFileName(file) == MapWriters[w].File && EnclosingMember(lines, i) == MapWriters[w].Member))
                        offenders.Add($"{Path.GetFileName(file)}:{i + 1}: {lines[i].Trim()}");
                }
        }
        Assert.True(found.All(n => n > 0), "the scan found no call of a map writer — the pin measured nothing");
        Assert.True(offenders.Count == 0, "a data-name or condition-name is written into the forest's map instead of "
            + "through RegisterName / RegisterCondition, which ask NameScopeOf (kb/Work PB3192):\n" + string.Join("\n", offenders));
    }

    [Fact]
    public void EveryRegistrationFunnel_AsksTheOwningElement()
    {
        string text = File.ReadAllText(Path.Combine(BindingDir, "DataBinder.cs"));
        foreach (var funnel in new[] { "RegisterName", "RegisterCondition", "RegisterIndexes", "RegisterTypeDecl" })
        {
            // A funnel is private, or internal when a binder carved from the data binder registers through it (the TYPE and
            // SAME AS composition's clones, TypeExpansion; kb/Work PB6468).
            int at = Regex.Match(text, $@"(?:private|internal) void {funnel}\(").Index;
            Assert.True(at > 0, $"{funnel} is gone — the pin measured nothing");
            int end = text.IndexOf("\n    }", at, StringComparison.Ordinal);
            string body = text[at..end];
            Assert.True(body.Contains("NameScopeOf(", StringComparison.Ordinal)
                    || body.Contains("DeclareType(item, item.CobolName, ScopeOf(", StringComparison.Ordinal),
                $"{funnel} no longer asks which source element owns the item (NameScopeOf / TypeNames.DeclareType(…, ScopeOf(…))).");
        }
        // The type-names are the symbol table's (listing step 6b, kb/Work PB5932): a declaration joins a forest or a method directly,
        // past the table's DeclareType, only as a bypass.
        Assert.False(Regex.IsMatch(text, @"\.AddTypeDeclaration\("),
            "a type declaration is added to a forest or a method directly instead of through TypeNames.DeclareType(…, ScopeOf(…)).");
    }

    [Fact]
    public void NoNameMovesAfterTheMethodBinds()
    {
        foreach (var file in Directory.EnumerateFiles(BindingDir, "*.cs", SearchOption.AllDirectories))
            Assert.DoesNotContain("OoScopeSubtree(", File.ReadAllText(file));
    }

    /// <summary>The name of the member whose body holds line <paramref name="index"/>: the nearest member header above it.</summary>
    private static string EnclosingMember(string[] lines, int index)
    {
        var header = new Regex(@"^    (?:internal |private |public )[^=;(]*?\b(\w+)\(");
        for (int i = index; i >= 0; i--)
            if (header.Match(lines[i]) is { Success: true } m) return m.Groups[1].Value;
        return "";
    }
}
