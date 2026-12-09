// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// ⛔ NO TRACKED C# FILE IMPORTS ITS OWN NAMESPACE OR AN ENCLOSING ONE (kb/Work PB6367): a file declaring
/// <c>namespace A.B.C</c> already sees every type of <c>A.B.C</c>, <c>A.B</c> and <c>A</c>, so a <c>using A.B.C;</c> or
/// <c>using A.B;</c> directive in it is dead text (IDE0005). The instance: the PB2245 rename of
/// <c>WiseOwl.Cobol.Frontend.Generated</c> to <c>WiseOwl.Cobol.Frontend.Parsing</c> rewrote every import textually, and
/// the 34 files of <c>src/WiseOwl.Cobol.Frontend/Parsing/</c> that already declared the new namespace kept a line
/// importing themselves (one with a comment that still described the old import); three files of namespace
/// <c>WiseOwl.Cobol.Compiler.Binding.Model</c> imported their parent. The build does not enforce IDE0005, so a rename
/// leaves the line behind silently; this test is the witness every later rename meets.
/// <para>
/// ⭐ A directive and a declaration count only at column 0, the shape every source of the tree writes them in, so a
/// namespace written inside a test's planted source string (an indented raw literal) is not a declaration of the file.
/// <see cref="TheSweepFiresOnAPlantedSelfImport"/> aims <see cref="OffendersOf"/>, the code path the tree sweep uses, at
/// planted sources, and <see cref="TheSweepActuallyReadsTheTrackedCSharpTree"/> requires the population to be real.
/// </para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class SelfNamespaceImportDriftTests
{
    /// <summary>The files swept (kb/Work PB3531): every tracked C# file of the compiler and its tests.</summary>
    private static readonly TreeScope CSharpSources = new(Under: ["src/", "tests/"], Kinds: [".cs"]);

    private static readonly Regex NamespaceDeclaration = new(@"^namespace\s+([\w.]+)", RegexOptions.Multiline | RegexOptions.Compiled);

    /// <summary>A plain import (no <c>static</c>, no alias, no <c>global</c>), with whatever trails it.</summary>
    private static readonly Regex Import = new(@"^using\s+([\w.]+)\s*;", RegexOptions.Multiline | RegexOptions.Compiled);

    private static readonly Lazy<(IReadOnlyList<string> Offenders, int Scanned)> s_tree = new(() =>
    {
        var offenders = new List<string>();
        int scanned = 0;
        foreach (string path in TrackedTree.Files(CSharpSources))
        {
            string full = Path.Combine(TestRepo.Root, path);
            if (!File.Exists(full)) continue;
            scanned++;
            offenders.AddRange(OffendersOf(File.ReadAllText(full)).Select(o => $"{path}: {o}"));
        }

        return (offenders, scanned);
    });

    /// <summary>No tracked C# file imports its own namespace or an enclosing one.</summary>
    [Fact]
    public void NoFileImportsItsOwnOrAnEnclosingNamespace()
    {
        IReadOnlyList<string> offenders = s_tree.Value.Offenders;
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} using directive(s) import the file's own namespace or an enclosing one, whose types the "
            + "file already sees; delete each line (a rename that rewrites imports textually leaves them behind):"
            + Environment.NewLine + string.Join(Environment.NewLine, offenders.Select(o => "    " + o)));
    }

    /// <summary>The sweep read the tree it claims to have swept.</summary>
    [Fact]
    public void TheSweepActuallyReadsTheTrackedCSharpTree() =>
        Assert.True(s_tree.Value.Scanned >= 2000,
            $"the self-import sweep read only {s_tree.Value.Scanned} C# file(s) under {TestRepo.Root}: the enumeration is broken");

    /// <summary>The sweep fires on the PB6367 shape (an own-namespace import with a trailing comment) and on a parent
    /// import, and passes a sibling namespace, a child namespace, a <c>using static</c> of the own namespace and a
    /// namespace written indented inside a string.</summary>
    [Fact]
    public void TheSweepFiresOnAPlantedSelfImport()
    {
        const string source =
            "using A.B.C;   // stale comment\n"
            + "using A.B;\n"
            + "using A.Bx;\n"
            + "using A.B.C.D;\n"
            + "using static A.B.C.Helpers;\n"
            + "using X.Y;\n"
            + "\n"
            + "namespace A.B.C;\n"
            + "\n"
            + "class T { const string S = \"\"\"\n"
            + "    namespace X.Y { }\n"
            + "    \"\"\"; }\n";

        Assert.Equal(["using A.B.C; imports namespace A.B.C", "using A.B; imports namespace A.B"], OffendersOf(source));
    }

    /// <summary>The import directives of <paramref name="source"/> that name a namespace the file declares, or one
    /// enclosing a namespace it declares.</summary>
    internal static IReadOnlyList<string> OffendersOf(string source)
    {
        string[] declared = NamespaceDeclaration.Matches(source).Select(m => m.Groups[1].Value).ToArray();
        return Import.Matches(source)
            .Select(m => m.Groups[1].Value)
            .Where(u => declared.Any(n => n == u || n.StartsWith(u + ".", StringComparison.Ordinal)))
            .Select(u => $"using {u}; imports namespace {u}")
            .ToList();
    }
}
