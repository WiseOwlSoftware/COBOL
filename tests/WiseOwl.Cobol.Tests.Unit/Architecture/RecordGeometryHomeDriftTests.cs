// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE VARIABLE-LENGTH EXTENT LAW OF A RECORD IS RECORD GEOMETRY, AND THE LAYOUT TYPE NEVER ASKS THE FILE TYPE FOR IT (kb/Work
/// PB6661). <c>IsVariableLengthRecord</c>, <c>MaxDynamicExtent</c>, the dynamic-leaf walk, <c>StructureOf</c>, <c>LayoutCodeOf</c>,
/// <c>StructureOverhead</c> and <c>CarriesStructure</c> lived on <c>FileModel</c>, and <c>RecordLayout</c> (its key window, its
/// fixed-run walk) and <c>Place</c> called them there while <c>FileModel</c> called <c>RecordLayout</c> for every width, so each type
/// did part of the other's job. They are <c>RecordLayout</c>'s; <c>FileModel</c> asks them. In the other direction the §2023 file-key
/// matching rules (a key's window, which key an operand is, a generic key, "within a record of the file") are rules about a file's
/// keys, not geometry: they are <c>FileKeyMatching</c>'s, which reads the geometry, and <c>RecordLayout</c>'s code names no
/// <c>FileModel</c> at all.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RecordGeometryHomeDriftTests
{
    private static readonly string[] Law =
        ["IsVariableLengthRecord", "MaxDynamicExtent", "DynamicLeafMaximum", "DynamicLeafSum", "MinimumStructureOverhead",
         "StructureOf", "LayoutCodeOf", "StructureOverhead", "CarriesStructure",
         // kb/Work PB6656: the GR8 record sizes and the out-of-line predicate, item facts that read no file state.
         "MaxRecordSize", "MinRecordSize", "MinExtent", "IsOutOfLineRecord"];

    private static string Model(string file) => Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "Binding", "Model", file);

    /// <summary>Structure: <c>RecordLayout.cs</c> invokes no member of <c>FileModel</c> (a parameter of that type and a doc
    /// reference are no call).</summary>
    [Fact]
    public void RecordLayout_CallsNoFileModelMember()
    {
        var calls = new Regex(@"(?<!cref="")\bFileModel\.\w+\s*\(", RegexOptions.CultureInvariant)
            .Matches(File.ReadAllText(Model("RecordLayout.cs"))).Select(m => m.Value).ToList();
        Assert.True(calls.Count == 0, "RecordLayout asks FileModel for record geometry (kb/Work PB6661):\n  " + string.Join("\n  ", calls));
    }

    /// <summary>Structure: the extent law is declared in <c>RecordLayout.cs</c> and nowhere in <c>FileModel.cs</c>.</summary>
    [Fact]
    public void TheExtentLaw_IsDeclaredByRecordLayoutAlone()
    {
        string layout = File.ReadAllText(Model("RecordLayout.cs"));
        string file = File.ReadAllText(Model("FileModel.cs"));
        foreach (string member in Law)
        {
            var declaration = new Regex(@"\bstatic\s+[\w.?<>]+\s+" + member + @"\s*\(", RegexOptions.CultureInvariant);
            Assert.True(declaration.IsMatch(layout), $"RecordLayout.cs does not declare {member}");
            Assert.False(declaration.IsMatch(file), $"FileModel.cs declares {member}, record geometry (kb/Work PB6661)");
        }
    }

    private static readonly string[] KeyRules =
        ["KeyWindowOf", "KeyWindowInFile", "KeyIndexOfKeyItem", "GenericKeyIndex", "IsInRecordOfFile", "KeyIndexAtOffset"];

    /// <summary>Structure: the file-key matching rules are declared in <c>FileKeyMatching.cs</c> and not in <c>RecordLayout.cs</c>,
    /// and no line of <c>RecordLayout.cs</c>'s code (a comment aside) names <c>FileModel</c> (kb/Work PB6661, the file-key half).</summary>
    [Fact]
    public void TheFileKeyRules_AreFileKeyMatchings_AndRecordLayoutNamesNoFile()
    {
        string layout = File.ReadAllText(Model("RecordLayout.cs"));
        string keys = File.ReadAllText(Model("FileKeyMatching.cs"));
        foreach (string member in KeyRules)
        {
            var declaration = new Regex(@"\bstatic\s+[\w.?<>]+\s+" + member + @"\s*\(", RegexOptions.CultureInvariant);
            Assert.True(declaration.IsMatch(keys), $"FileKeyMatching.cs does not declare {member}");
            Assert.False(declaration.IsMatch(layout), $"RecordLayout.cs declares {member}, a file-key rule (kb/Work PB6661)");
        }
        var named = File.ReadLines(Model("RecordLayout.cs"))
            .Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal) && Regex.IsMatch(l, @"\bFileModel\b"))
            .ToList();
        Assert.True(named.Count == 0, "RecordLayout's code names FileModel (kb/Work PB6661):\n  " + string.Join("\n  ", named));
    }
}
