// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// ⛔ THE FACTS OF THE SOURCE ELEMENT BEING EMITTED ARE ONE IMMUTABLE VALUE, BUILT BY ONE FACTORY (kb/Work PB6335;
/// DESIGN-architecture-review §8.3). They were settable properties of the run-unit-lifetime <c>DispatchState</c>, <c>EcState</c>
/// and <c>CallUnitState</c>, written field by field by four writers with four save/restore mechanisms, and the class half
/// cleared only some of them, so a fact one writer missed was the element emitted before it. They are
/// <c>ElementEmissionScope</c>'s, made by <c>OfProgram</c>, <c>OfClassHalf</c>, <c>OfClassMembers</c> and <c>OfMethod</c>, a unit's the
/// root of its <c>EmitContext</c> and a method's pushed over it through <c>EmitContext.EnterElement</c>.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ElementEmissionScopeDriftTests
{
    private static readonly string[] ElementFacts =
        ["UseDecls", "OuterGlobalUse", "DeclCount", "F3HandlerBasePc", "UnitHasResume", "GlobalDeclIds", "DispatchName",
         "DebugActive", "DebugByPc", "DebugUseProcedure", "DebugSectionRanges", "UnitHasF3", "UnitHasF3Perform", "UnitHasF4",
         "Propagation", "PdRaisingObjectCsTypes", "SelfPath", "ReturningPlace", "Formals", "MethodFormals"];

    private static string CodeGen => Path.Combine(TestRepo.Src("WiseOwl.Cobol.Compiler"), "CodeGen");

    /// <summary>Structure: the run-unit states declare no element fact, and the third state type is gone.</summary>
    [Fact]
    public void TheRunUnitStates_DeclareNoElementFact()
    {
        string states = File.ReadAllText(Path.Combine(CodeGen, "EmitterState.cs"));
        Assert.DoesNotContain("class CallUnitState", states, StringComparison.Ordinal);
        foreach (string fact in ElementFacts)
            Assert.False(new Regex(@"\bpublic\s+[\w.?<>,()\s]+\s" + fact + @"\s*\{\s*get;", RegexOptions.CultureInvariant).IsMatch(states),
                $"EmitterState.cs declares the element fact {fact} (kb/Work PB6335: it is ElementEmissionScope's)");
    }

    /// <summary>Structure: an <c>ElementEmissionScope</c> is made or varied only in its own file, by its factories.</summary>
    [Fact]
    public void AScope_IsMadeOnlyByItsFactories()
    {
        var made = new Regex(@"new\s+ElementEmissionScope\s*\(|\bElement\s+with\s*\{|ElementEmissionScope\s+\w+\s*=\s*\w+\s+with\s*\{",
            RegexOptions.CultureInvariant);
        var offenders = Directory.EnumerateFiles(CodeGen, "*.cs", SearchOption.AllDirectories)
            .Where(f => !f.EndsWith("ElementEmissionScope.cs", StringComparison.Ordinal))
            .SelectMany(f => File.ReadLines(f).Select((line, i) => (f, line, i)))
            .Where(x => made.IsMatch(x.line))
            .Select(x => $"{Path.GetFileName(x.f)}:{x.i + 1}: {x.line.Trim()}")
            .ToList();
        Assert.True(offenders.Count == 0, "an element scope made outside ElementEmissionScope's factories (kb/Work PB6335):\n  "
            + string.Join("\n  ", offenders));
    }
}
