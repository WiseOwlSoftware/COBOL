// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ NO RECURSIVE ITERATOR IN THE BINDER (kb/Work PB4302, PB6820). A <c>foreach (var x in M(child)) yield return x;</c>
/// inside <c>M</c> hands every item up through one <c>MoveNext</c> per level and allocates an iterator per group; the data
/// forest, the parse tree and the unit tree are walked by explicit-stack walks (<c>DataItem.DescendantsOf</c>,
/// <c>DataBinder.WalkForest</c>, <c>ParseTreeWalk</c>). The guard reads every source file under <c>Binding/</c> and fails on a method that
/// re-yields its own result. A tree that is a BOUND tree walked a few levels deep may be added to the allowance with the reason written here.
/// </summary>
public sealed class RecursiveIteratorDriftTests
{
    /// <summary>A method that yields each item of a call to ITSELF: <c>foreach (var x in Name(…)) yield return x;</c> (one line or two).</summary>
    private static readonly Regex ReYield = new(
        @"foreach\s*\(\s*var\s+(?<v>\w+)\s+in\s+(?<m>\w+)\s*\([^;{}]*\)\s*\)\s*(?:\{\s*)?yield\s+return\s+\k<v>\s*;",
        RegexOptions.CultureInvariant);

    /// <summary>File#method pairs outside this guard's scope, each with its reason: the unit tree is a handful of levels deep in a real
    /// compilation and its walk belongs to the fused BinderDriver walk (kb/Work PB6816), which replaces it.</summary>
    private static readonly HashSet<string> Allowed = new(StringComparer.Ordinal)
    {
        "BinderDriver.cs#Containees",
        // The BOUND-statement trees (Bound/): a handful of levels, not the data forest; their own shape, owned by the bound-tree walkers.
        "DebugTriggerPlanner.cs#Leaves",
        "ProcedureReach.cs#ReturningTransfersIn",
        // A PARSE-tree operand walk that prunes whole branches by rule type; its depth is the expression nesting, not the data forest.
        "NativeArithmeticOperations.cs#OperandsOf",
        // Walks a RENAMES alias's leaves: one level of alias, never the forest.
        "StorageOverlap.cs#StorageItems",
        // The REDEFINES view walk carries per-occurrence offset and subscript state down each group; bounded by the record's group depth and
        // asked once per view place, not per pass.
        "Place.cs#Walk",
    };

    private static readonly Regex Decl = new(@"IEnumerable<[^;{}=]+>\s+(?<n>\w+)\s*\(", RegexOptions.CultureInvariant);

    [Fact]
    public void Binding_HasNoRecursiveYieldIterator()
    {
        string root = TestRepo.Src("WiseOwl.Cobol.Compiler", "Binding");
        int scanned = 0;
        var offenders = new List<string>();
        foreach (string file in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            scanned++;
            string text = File.ReadAllText(file);
            foreach (Match m in ReYield.Matches(text))
            {
                string name = m.Groups["m"].Value;
                // A recursion: the nearest iterator declaration before the match IS the method it calls (a delegation to another iterator is not).
                var enclosing = Decl.Matches(text[..m.Index]).LastOrDefault();
                if (enclosing is null || enclosing.Groups["n"].Value != name) continue;
                string key = Path.GetFileName(file) + "#" + name;
                if (!Allowed.Contains(key)) offenders.Add(key);
            }
        }
        Assert.True(scanned > 100, $"scanned only {scanned} Binding files: the root moved and the guard is vacuous");
        Assert.True(offenders.Count == 0, "recursive yield iterator(s) in Binding (use an explicit stack: kb/Work PB4302, PB6820): " + string.Join(", ", offenders));
    }

    [Fact]
    public void Guard_CanFail()
    {
        const string bad = "static IEnumerable<int> Walk(Node n) { yield return n.V; foreach (var x in Walk(n.Next)) yield return x; }";
        Assert.Matches(ReYield, bad);
        Assert.Matches(ReYield, "foreach (var d in Under(c)) yield return d;");
    }

    /// <summary>⛔ The §2023:8.9 funnel (<c>ParseArm.VisitCobolWord</c>) no longer asks <c>EnclosingDeclinedConstruct</c> of every word (kb/Work PB6819):
    /// that ancestor walk is answerable only because the arm's own <c>VisitValidationClause</c> and <c>VisitValidateValidPhrase</c> do not descend.
    /// This pins the premise: both return without visiting children.</summary>
    [Fact]
    public void ParseArm_DoesNotDescendIntoDeclinedConstructs()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Compiler", "Validation", "VersionConformancePass.cs"));
        foreach (string visit in new[] { "VisitValidationClause(CobolParserCore.ValidationClauseContext ctx)", "VisitValidateValidPhrase(CobolParserCore.ValidateValidPhraseContext ctx)" })
        {
            int at = text.IndexOf("public override object? " + visit, StringComparison.Ordinal);
            Assert.True(at >= 0, visit + " is gone from the parse arm");
            int end = text.IndexOf("\n        }", at, StringComparison.Ordinal);
            string body = text[at..end];
            Assert.Contains("return null;", body);
            Assert.DoesNotContain("VisitChildren", body);
        }
    }
}
