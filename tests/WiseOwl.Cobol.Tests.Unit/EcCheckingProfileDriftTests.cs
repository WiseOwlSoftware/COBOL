// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ §2023:14.9.18.4 GR1b's ENABLEMENT QUESTION IS ASKED IN THE ACTIVATING RUNTIME ELEMENT, AND ONLY THERE.
///
/// <para><b>The rule.</b> "If the RAISING phrase is specified, an exception condition is raised in the activating
/// runtime element if checking for that exception condition is enabled in the activating runtime element" — one
/// element, named twice. The compiler must not fold the <b>callee's</b> own <c>&gt;&gt;TURN</c> state into
/// <c>BoundRaising.Enabled</c> at bind time and branch on it, so a declarative in an activator that enabled
/// the condition would never run when the callee had it off, and one in an activator that disabled it would run when the
/// callee had it on. §2023:7.3.25.4 GR6/GR8 scope a directive to the statements "that follow in the compilation
/// group", so the two elements differ inside ONE file and both wrong answers are reachable without separate
/// compilation.</para>
///
/// <para><b>What is guarded here.</b> Two things the behavioural goldens cannot see.
/// (1) Every <see cref="IProfiledStatement"/> really carries and
/// round-trips a profile, so the central stamp at the one <c>BindStatement</c> exit reaches it. (2) The RUNTIME
/// fold and the COMPILE-TIME fold agree for every catalogued level-3 name over every directive shape — they are
/// two readers of §2023:7.3.25.4's expansion, and <c>ExceptionCatalog.DirectiveCovers</c> exists so the expansion is
/// written once; this test is what keeps the two ANSWERS equal after that.</para>
/// </summary>
public sealed class EcCheckingProfileDriftTests
{
    /// <summary>(2) Every activating node carries the profile and round-trips it, so the one stamping site
    /// (<c>EcNameSetBinder.EcWrap</c>, the exit every statement funnels through) can reach a new one through the
    /// interface alone.</summary>
    [Fact]
    public void EveryActivatingStatement_RoundTripsItsProfile()
    {
        var kinds = typeof(BoundRaising).Assembly.GetTypes()
            .Where(t => t is { IsAbstract: false, IsInterface: false } && typeof(IProfiledStatement).IsAssignableFrom(t))
            .ToList();
        Assert.True(kinds.Count >= 3,
            "expected at least the CALL, INVOKE and universal-INVOKE activating nodes; found "
            + string.Join(", ", kinds.Select(t => t.Name)));
        var profile = EcCheckingProfile.FromEvents([("EC-USER", true)], 2023);
        foreach (var t in kinds)
        {
            var blank = (IProfiledStatement)System.Runtime.CompilerServices
                .RuntimeHelpers.GetUninitializedObject(t);
            Assert.True(blank.WithCheckingProfile(profile) is IProfiledStatement stamped
                && ReferenceEquals(stamped.CheckingProfile, profile),
                $"{t.Name}.WithCheckingProfile must return a node carrying the profile it was given");
        }
    }

    /// <summary>(3) THE AGREEMENT. For every edition, every directive shape and every catalogued level-3 name, the runtime
    /// profile answers exactly what the compile-time fold answers. Two folds over one rule is how a hierarchy
    /// expansion (EC-ALL / a level-2 family / EC-I-O-WARNING's explicit-only carve-out, §2023:7.3.25.4 GR2/GR3/GR4, over
    /// the edition's own list of names, §2002:7.2.19.3 GR3) comes to mean different things on the two sides of an
    /// activation boundary.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TheRuntimeProfileAgreesWithTheCompileTimeFold_ForEveryCatalogedName(int dialectLevel)
    {
        string[] names = [ExceptionCatalog.EcAll, "EC-USER", "EC-I-O", "EC-SIZE", "EC-DATA", "EC-BOUND",
                          "EC-SIZE-OVERFLOW", "EC-USER-Q", "EC-RAISING", "EC-RAISING-NOT-SPECIFIED"];
        if (dialectLevel >= 2023) names = [.. names, "EC-I-O-WARNING"];
        var edition = new EditionContext(EditionInfo.Of(dialectLevel));
        var level3 = ExceptionCatalog.Level3Rows.Select(r => r.Name).Concat(["EC-USER-Q", "EC-USER-Z"]).ToList();
        Assert.NotEmpty(level3);   // a vacuous agreement is not agreement (feedback_green_gates_arent_evidence)

        int compared = 0;
        foreach (string a in names)
            foreach (string b in names)
                foreach (bool onA in (bool[])[true, false])
                    foreach (bool onB in (bool[])[true, false])
                    {
                        var turn = TurnState.Build(
                            [new TurnEvent(1, [(a, null)], onA, false),
                             // a FILE-scoped event, which the profile must drop exactly as the file: null fold does
                             new TurnEvent(2, [("EC-I-O", "F1")], true, false),
                             new TurnEvent(3, [(b, null)], onB, false)],
                            edition);
                        var profile = turn.ProfileAt(10);
                        foreach (string n in level3)
                        {
                            Assert.Equal(turn.Enabled(n, null, 10), profile.Enabled(n));
                            compared++;
                        }
                    }
        Assert.True(compared > 1000, $"the agreement matrix collapsed to {compared} comparisons");
    }
}
