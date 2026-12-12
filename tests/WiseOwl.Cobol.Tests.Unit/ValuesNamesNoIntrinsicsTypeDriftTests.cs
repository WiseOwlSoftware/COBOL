// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE VALUE LIBRARY NAMES NO TYPE OF THE INTRINSICS LAYER (docs/rearchitecture/DESIGN-architecture-review.md §8.1: values
/// <c>&lt;-</c> exceptions <c>&lt;-</c> control <c>&lt;-</c> I/O, verbs and intrinsics; kb/Work PB6245). The type list is DERIVED from the
/// declarations under <c>src/WiseOwl.Cobol.Runtime/Intrinsics</c>, so a type added there is covered with no edit here, and every code
/// line (comment lines excluded) under <c>Values/</c> is scanned for each name.
/// </summary>
public sealed class ValuesNamesNoIntrinsicsTypeDriftTests
{
    private static readonly Regex TypeDecl = new(
        @"^(?:(?:public|internal|private|protected|static|sealed|abstract|readonly|partial|unsafe|ref|file)\s+)*(?:class|struct|enum|interface|record(?:\s+struct)?)\s+(\w+)",
        RegexOptions.Compiled);

    internal static IReadOnlyCollection<string> TypesOf(IEnumerable<string> lines) =>
        lines.Where(l => !IsComment(l)).Select(l => TypeDecl.Match(l)).Where(m => m.Success).Select(m => m.Groups[1].Value).ToHashSet(StringComparer.Ordinal);

    internal static List<string> Offenders(IEnumerable<(string Path, string[] Lines)> files, IReadOnlyCollection<string> types)
    {
        var found = new List<string>();
        if (types.Count == 0) return found;
        var any = new Regex(@"\b(?:" + string.Join("|", types.Select(Regex.Escape)) + @")\b", RegexOptions.Compiled);
        foreach (var (path, lines) in files)
            for (int i = 0; i < lines.Length; i++)
                if (!IsComment(lines[i]) && any.Match(lines[i]) is { Success: true } m)
                    found.Add($"{path}:{i + 1}: names {m.Value}");
        return found;
    }

    private static bool IsComment(string line)
    {
        string t = line.TrimStart();
        return t.StartsWith("//", StringComparison.Ordinal) || t.StartsWith("*", StringComparison.Ordinal) || t.StartsWith("/*", StringComparison.Ordinal);
    }

    [Fact]
    public void NoValuesCodeLineNamesATypeOfTheIntrinsicsFolder()
    {
        string intrinsics = TestRepo.Src("WiseOwl.Cobol.Runtime", "Intrinsics");
        var types = TypesOf(Directory.EnumerateFiles(intrinsics, "*.cs", SearchOption.AllDirectories).SelectMany(File.ReadAllLines));
        Assert.Contains("CobolIntrinsics", types);
        Assert.Contains("IntrinsicArguments", types);
        Assert.Contains("FunctionValueField", types);
        string values = TestRepo.Src("WiseOwl.Cobol.Runtime", "Values");
        var files = Directory.EnumerateFiles(values, "*.cs", SearchOption.AllDirectories).Select(f => (Path.GetRelativePath(values, f), File.ReadAllLines(f))).ToList();
        Assert.True(files.Count > 20, "the scan must follow the values layer");
        var offenders = Offenders(files, types);
        Assert.True(offenders.Count == 0,
            "a Values/ code line names a type of Intrinsics/ (the value library sits below it; move the use up or the type down):\n  " + string.Join("\n  ", offenders));
    }

    [Fact]
    public void TheScan_FailsOnAPlantedReference_AndIgnoresComments()
    {
        var types = TypesOf(["public static partial class CobolIntrinsics", "internal readonly struct FunctionValueField", "    private enum Shape"]);
        Assert.Equal(["CobolIntrinsics", "FunctionValueField"], types.Order().ToArray());
        var planted = new[] { ("Numeric/X.cs", new[] { "int a = 1;", "    CobolIntrinsics.RequireArguments(n, \"MAX\");" }) };
        Assert.Single(Offenders(planted, types));
        var clean = new[] { ("Numeric/Y.cs", new[] { "    /// see <see cref=\"CobolIntrinsics\"/>", "    // FunctionValueField", "int b;" }) };
        Assert.Empty(Offenders(clean, types));
    }
}
