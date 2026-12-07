// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A CLASS'S INHERITS LINEAGE AND AN INTERFACE'S INHERITS CLOSURE ARE EACH WALKED IN ONE PLACE (kb/Work PB6249):
/// <c>OoClassSymbol.Lineage</c> (the class first, then each superclass depth-first in INHERITS-clause order, each class once;
/// kb/Work PB5580) and <c>OoInterfaceSymbol.InheritedClosure</c>
/// (nearest first, breadth-first in INHERITS-clause order). About a dozen sites once walked them by hand in three traversal
/// orders (a stack, a queue, a recursion), so the IMPLEMENTS closure, the method surface and the run-time descriptions listed one
/// graph in different orders, and a fix to one walk (cycle safety, the order) reached only its own site. This scan fails when a
/// compiler file walks <c>.Base</c> in a loop (<c>c = c.Base</c>), hands an interface's <c>.Inherits</c> to a worklist or a
/// recursion one element at a time, or builds a worklist of class or interface symbols, outside the two homes. The emit tree's own graph, a declared type's
/// <c>TypeDecl.Base</c> chain, has its one walk too, <c>Tree/EmitBaseChain.cs</c> (kb/Work PB6848), which the same scan holds every other file of the
/// lowering to.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class InheritanceClosureDriftTests
{
    /// <summary>A loop that steps to the superclass: the iterator of a <c>for</c> (<c>c = c.Base)</c>).</summary>
    private static readonly Regex BaseStep = new(@"=\s*\w+\.Base\s*\)", RegexOptions.Compiled);

    /// <summary>An interface's inherited interfaces handed one by one to a worklist or a recursion:
    /// <c>foreach (var b in i.Inherits) stack.Push(b)</c>, <c>… queue.Enqueue(b)</c>, <c>… AddWithInherits(b)</c>.</summary>
    private static readonly Regex InheritsStep = new(
        @"foreach\s*\(\s*var\s+(\w+)\s+in\s+[\w.?!]+\.Inherits\s*\)\s*[\w.]+\(\s*\1\s*\)", RegexOptions.Compiled);

    /// <summary>A worklist of class or interface symbols (the shape every hand walk of the graph took).</summary>
    private static readonly Regex SymbolWorklist = new(@"(?:Stack|Queue)<Oo(?:Class|Interface)Symbol>", RegexOptions.Compiled);

    private static readonly string ClassHome = Path.Combine("Binding", "Model", "OoClassSymbol.cs");
    private static readonly string InterfaceHome = Path.Combine("Binding", "Model", "OoInterfaceSymbol.cs");
    private static readonly string EmitTreeHome = Path.Combine("Tree", "EmitBaseChain.cs");

    [Fact]
    public void EveryInheritanceWalk_IsLineageOrInheritedClosure()
    {
        var offenders = new List<string>();
        bool classHomeSeen = false, interfaceHomeSeen = false, emitTreeHomeSeen = false;
        foreach (string root in new[] { TestRepo.Src("WiseOwl.Cobol.Compiler"), TestRepo.Src("WiseOwl.Cobol.Lowering"), TestRepo.Src("WiseOwl.Cobol.Backend.CSharp") })
        foreach (string file in Directory.EnumerateFiles(root, "*.cs", SearchOption.AllDirectories))
        {
            string rel = Path.GetRelativePath(root, file);
            if (rel.StartsWith("bin" + Path.DirectorySeparatorChar, StringComparison.Ordinal)
                || rel.StartsWith("obj" + Path.DirectorySeparatorChar, StringComparison.Ordinal)) continue;
            string code = string.Join('\n', File.ReadAllLines(file)
                .Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal)));
            int baseSteps = BaseStep.Matches(code).Count;
            int worklists = SymbolWorklist.Matches(code).Count;
            int inheritsSteps = InheritsStep.Matches(code).Count;
            if (rel == ClassHome)
            {
                // Multiple inheritance (kb/Work PB5580): the lineage is a symbol worklist over Superclasses, not a .Base step.
                classHomeSeen = worklists > 0;
                baseSteps = worklists = 0;
            }
            if (rel == InterfaceHome)
            {
                interfaceHomeSeen = worklists > 0 && inheritsSteps > 0;
                worklists = inheritsSteps = 0;
            }
            if (rel == EmitTreeHome) emitTreeHomeSeen = code.Contains("SelfAndBases", StringComparison.Ordinal);
            int n = baseSteps + worklists + inheritsSteps;
            if (n > 0) offenders.Add($"{rel} ({n})");
        }
        // The population: each home still writes its walk, so a rename fails here instead of passing vacuously.
        Assert.True(classHomeSeen, $"{ClassHome} no longer keeps a symbol worklist — the guard must follow OoClassSymbol.Lineage");
        Assert.True(interfaceHomeSeen,
            $"{InterfaceHome} no longer keeps a symbol worklist — the guard must follow OoInterfaceSymbol.InheritedClosure");
        Assert.True(emitTreeHomeSeen, $"{EmitTreeHome} no longer holds the emit tree's base walk — the guard must follow it");
        Assert.True(offenders.Count == 0,
            "an INHERITS graph is walked by hand outside its home — iterate OoClassSymbol.Lineage() or "
            + "OoInterfaceSymbol.InheritedClosure(includeSelf), the one walk and the one order of each (kb/Work PB6249):\n  "
            + string.Join("\n  ", offenders));
    }
}
