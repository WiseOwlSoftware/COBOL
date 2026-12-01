// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PENDING-LIST DRAIN HAS ONE OWNER, THE OPERAND-EVALUATION WINDOW (kb/Work PB6312; DESIGN-architecture-review §8.3).
/// <para>Every step drained off <c>ProcedureBindState.PendingPreOps</c> is stamped an operand evaluation of the statement
/// now binding, with its checking profile (kb/Work PB892, PB1432); a binder that drains the list itself must remember the
/// stamp by hand, and the one that forgets ships steps without either. So the only <c>DrainFrom</c> of the pre-op list or
/// of <c>PropertyOps</c> is <c>OperandEvaluationWindow</c>'s, save the two hand-offs DESIGN-architecture-review §8.3 names, which stamp nothing:
/// <c>SendingValueTemp.Positioned</c>'s reorder and the property prelude of
/// <c>ObjectPropertyResolver.ResolveObjectProperty</c>. <c>ReceiverIdentifications</c> is another list, drained by the
/// statement funnel.</para>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class OperandEvaluationWindowDriftTests
{
    private static readonly string CompilerDir = TestRepo.Src("WiseOwl.Cobol.Compiler");

    /// <summary>The file's code with every comment removed — prose naming a method is not a call to it.</summary>
    private static string CodeOf(string path)
    {
        string text = File.ReadAllText(path);
        text = Regex.Replace(text, @"/\*.*?\*/", "", RegexOptions.Singleline);
        return Regex.Replace(text, @"//[^\r\n]*", "");
    }

    [Fact]
    public void OnlyTheWindowDrainsThePendingLists()
    {
        string[] sanctioned = ["OperandEvaluationWindow.cs", "SendingValueTemp.cs", "ObjectPropertyResolver.cs", "RestoringScopes.cs"];
        var drainers = Directory.EnumerateFiles(CompilerDir, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.Contains(Path.DirectorySeparatorChar + "obj" + Path.DirectorySeparatorChar)
                        && !f.Contains(Path.DirectorySeparatorChar + "bin" + Path.DirectorySeparatorChar))
            .Where(f => !sanctioned.Contains(Path.GetFileName(f)))
            .Where(f => Regex.IsMatch(Regex.Replace(CodeOf(f), @"ReceiverIdentifications\.DrainFrom\(", ""), @"\.DrainFrom\("))
            .Select(Path.GetFileName)
            .ToList();
        Assert.True(drainers.Count == 0,
            $"{string.Join(", ", drainers)} drains a pending list itself — take the suffix through OperandEvaluationWindow "
            + "(TakeOperandSteps, Capture, TakePropertyOps), which stamps each step an operand evaluation (kb/Work PB6312).");
    }

    [Fact]
    public void TheTwoHandOffs_StayHandOffs()
    {
        // Each sanctioned site drains exactly once; the reorder puts back what it took, and the prelude stamps nothing.
        string positioned = CodeOf(Path.Combine(CompilerDir, "Binding", "Procedure", "SendingValueTemp.cs"));
        Assert.Single(Regex.Matches(positioned, @"\.DrainFrom\("));
        Assert.Matches(@"InsertAt\(\s*\w+\s*,\s*\w+\.DrainFrom\(", positioned);
        string resolver = CodeOf(Path.Combine(CompilerDir, "Binding", "ObjectPropertyResolver.cs"));
        Assert.Single(Regex.Matches(resolver, @"\.DrainFrom\("));
        Assert.Matches(@"PendingPreOps\.DrainFrom\(", resolver);
        Assert.DoesNotMatch(@"OperandSteps\(", resolver);
    }

    [Fact]
    public void ArgumentOrder_MarksThroughTheWindow()
    {
        // One mark type for the pair of lists: ArgumentOrder kept its own (int, int) tuple beside PendingMark (kb/Work PB6312).
        string order = CodeOf(Path.Combine(CompilerDir, "Binding", "Procedure", "ArgumentOrder.cs"));
        Assert.DoesNotMatch(@"\(int PreOps, int Properties\)|PropertyOps\.Mark\(", order);
        Assert.Contains("OperandEvaluationWindow.PendingMark before", order);
    }
}
