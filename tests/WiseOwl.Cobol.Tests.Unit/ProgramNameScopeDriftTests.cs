// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE SCOPE OF A PROGRAM-NAME (ISO §2023:8.4.6.3), <see cref="ProgramNameScope.ArmReaching"/>: its arms, with
/// the COMMON-program exception, answered by value over a containment chain.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ProgramNameScopeDriftTests
{
    private sealed record P(string Name, P? Container);

    /// <summary>The rule by value over a generated containment chain: OUTER ⊃ Q (common) ⊃ Q1 ⊃ Q2, and a sibling S.</summary>
    [Theory]
    [InlineData("S", false, true)]    // a program elsewhere in the container: always referable
    [InlineData("OUTER", false, true)]
    [InlineData("Q", false, false)]   // the common program itself …
    [InlineData("Q1", false, false)]  // … and every program within it: only when RECURSIVE
    [InlineData("Q2", false, false)]
    [InlineData("Q", true, true)]
    [InlineData("Q2", true, true)]
    public void CommonProgramException_ByValue(string caller, bool recursive, bool referable)
    {
        var outer = new P("OUTER", null);
        var q = new P("Q", outer);
        var q1 = new P("Q1", q);
        var progs = new Dictionary<string, P>
        {
            ["OUTER"] = outer, ["Q"] = q, ["Q1"] = q1, ["Q2"] = new("Q2", q1), ["S"] = new("S", outer),
        };
        Assert.Equal(referable, ProgramNameScope.CommonProgramReferable(q, recursive, progs[caller], (outer, inner) => Within(outer, inner, p => p.Container)));
    }

    private static bool Within<T>(T outer, T inner, Func<T, T?> containerOf) where T : class
    {
        for (var p = containerOf(inner); p is not null; p = containerOf(p)) if (ReferenceEquals(p, outer)) return true;
        return false;
    }

    private sealed class N(string name, bool common = false, bool recursive = false)
    {
        public string Name { get; } = name;
        public bool Common { get; } = common;
        public bool Recursive { get; } = recursive;
        public N? Container { get; private set; }
        public N Add(N child) { child.Container = this; return child; }
    }

    /// <summary>⛔ The arms of the whole rule by value. OUTER ⊃ {C (common) ⊃ CC, D ⊃ {K, E (common)}, R (recursive), Q (common, recursive) ⊃ QQ, P}.</summary>
    [Theory]
    [InlineData("OUTER", "D", ProgramNameArm.Contained)]
    [InlineData("OUTER", "C", ProgramNameArm.Contained)]
    [InlineData("OUTER", "K", null)]                       // contained indirectly: K is D's
    [InlineData("D", "K", ProgramNameArm.Contained)]
    [InlineData("P", "K", null)]
    [InlineData("P", "E", null)]                           // common in D, which does not contain P
    [InlineData("K", "E", ProgramNameArm.Common)]
    [InlineData("D", "C", ProgramNameArm.Common)]
    [InlineData("K", "C", ProgramNameArm.Common)]          // a container's container
    [InlineData("C", "C", null)]                           // the COMMON exception: C is not recursive
    [InlineData("CC", "C", null)]
    [InlineData("QQ", "Q", ProgramNameArm.Common)]         // Q possesses the recursive attribute
    [InlineData("Q", "Q", ProgramNameArm.Common)]          // both attributes: rule 2, so AS NESTED reaches it too
    [InlineData("R", "R", ProgramNameArm.RecursiveSelf)]
    [InlineData("D", "D", null)]                           // D is not recursive and not COMMON
    [InlineData("P", "R", null)]                           // recursive only: its container's name alone
    [InlineData("K", "D", null)]
    public void ArmReaching_IsTheArmOfTheRule(string caller, string name, ProgramNameArm? arm)
    {
        var outer = new N("OUTER");
        var progs = new Dictionary<string, N> { ["OUTER"] = outer };
        N In(N container, N child) => progs[child.Name] = container.Add(child);
        In(In(outer, new N("C", common: true)), new N("CC"));
        var d = In(outer, new N("D"));
        In(d, new N("K"));
        In(d, new N("E", common: true));
        In(outer, new N("R", recursive: true));
        In(In(outer, new N("Q", common: true, recursive: true)), new N("QQ"));
        In(outer, new N("P"));
        Assert.Equal(arm, ProgramNameScope.ArmReaching(progs[caller], progs[name], n => n.Container, (o, i) => Within(o, i, n => n.Container), n => n.Recursive, n => n.Common));
    }
}
