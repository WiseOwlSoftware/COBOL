// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ RUN-UNIT STATE LIVES ON <see cref="RunUnit"/>, NEVER IN A PROCESS-GLOBAL MUTABLE STATIC.
/// </summary>
/// <remarks>
/// <para><see cref="RunUnit"/> is "the single owner of all run-unit-lifetime state (ISO §2023:14.6.1)", replacing five
/// process-global stores — and FUNCTION RANDOM's sequence was a SIXTH the consolidation missed:
/// <c>private static Random _random</c> on the intrinsic functions' class, whose own doc-comment said "ONE current
/// pseudo-random sequence per run unit". §2023:15.75.3 AR4 scopes the implementor seed to "the first reference to this
/// function in the run unit", so a second run unit in one .NET process (the <see cref="RunUnit.Run"/> /
/// <see cref="RunUnit.Begin"/> host shape) must NOT continue the first's sequence — and it did.</para>
/// <para>The INSTANCE side has the same hazard: a run-unit start that resets a
/// HAND LIST of members (programs, EXTERNAL, MODULE-NAME, RANDOM) lets the switch, locale and report-flow state —
/// and every class's factory object, a process static — survive into the next run unit. A new run unit is a
/// new <see cref="RunUnit"/> object, and <see cref="EveryMember_IsFreshInTheNextRunUnit"/> holds that by
/// reflection over the members, never by a list.</para>
/// <para>STATIC storage of a compiled unit is reset when a run unit adopts it and again at its termination
/// (<see cref="StaticStorage_IsResetAtAdoption_OnceEach_AndAgainAtTermination"/>).</para>
/// </remarks>
public sealed class RunUnitStateDriftTests
{
    /// <summary>The note's witness. It needs no knowledge of the implementor seed: it is an INEQUALITY against a
    /// value §2023:15.75.4 RV2 makes deterministic (draw 4 of the seed-7 sequence).</summary>
    [Fact]
    public void Random_DoesNotContinueAcrossARunUnitReset()
    {
        double draw4 = 0, afterReset = 0;
        RunUnit.Run(_ =>
        {
            NumericFunctions.Random((Int128)7);
            NumericFunctions.Random();
            NumericFunctions.Random();
            draw4 = new Random(7).Skip(3);
            RunUnit.Begin();                   // cross the run-unit boundary (the emitted driver's ProgramRegistry.Reset)
            afterReset = NumericFunctions.Random();
        });
        Assert.NotEqual(draw4, afterReset);
    }

    /// <summary>The same through the host lifecycle boundary: a fresh <see cref="RunUnit.Run"/> scope begins its
    /// own sequence, while INSIDE one run unit §2023:15.75.3 AR5 continues the current sequence and r3 restarts it.</summary>
    [Fact]
    public void Random_IsScopedToTheRunUnit_AndContinuesWithinIt()
    {
        double[] first = new double[3];
        double secondRunUnit = 0;
        RunUnit.Run(_ =>
        {
            first[0] = NumericFunctions.Random((Int128)7);
            first[1] = NumericFunctions.Random();
            first[2] = NumericFunctions.Random((Int128)7);   // r3: a new sequence from the same seed
        });
        RunUnit.Run(_ => secondRunUnit = NumericFunctions.Random());

        var reference = new Random(7);
        Assert.Equal(reference.NextDouble(), first[0]);
        Assert.Equal(reference.NextDouble(), first[1]);     // r5: the NEXT number of the current sequence
        Assert.Equal(first[0], first[2]);                   // r3 + §2023:15.75.4 RV2: same seed, same sequence
        Assert.NotEqual(new Random(7).Skip(2), secondRunUnit);
    }

    /// <summary>The structure: EVERY instance field of <see cref="RunUnit"/> (reflected, so a member
    /// added tomorrow is covered today) is fresh in the run unit <see cref="RunUnit.Begin"/> starts, except the
    /// declared <see cref="RunUnit.HostConfiguration"/>, which carries over. Each field of the first run unit is
    /// DIRTIED first where a COBOL statement can dirty it (a switch set ON, a termination status, the host
    /// configuration changed), so "fresh" cannot pass by the old object's state happening to be the default.</summary>
    [Fact]
    public void EveryMember_IsFreshInTheNextRunUnit()
    {
        RunUnit first = null!, second = null!;
        var fixedClock = new FixedClockForTest();
        RunUnit.Run(ru =>
        {
            first = ru;
            ru.Switches.Set("SWITCH-1", true);             // §2023:12.3.7.4 GR4 NOTE 1 — run-unit scope
            int hostExitCode = Environment.ExitCode;
            ru.ExitStatus = 7;                            // a STOP RUN WITH STATUS 7
            ru.Clock = fixedClock;                        // host configuration: carried over
            ru.DebugMode = false;
            _ = ru.FactoryObject<ProbeFactory>();         // §2023:9.3.14.2 — created in THIS run unit
            second = RunUnit.Begin();                     // the emitted driver's ProgramRegistry.Reset()
            Assert.Same(second, RunUnit.Current);
            Assert.Equal(hostExitCode, Environment.ExitCode);   // a run unit's status is its own: the HOST's exit code is untouched
        });

        // A host-configuration member's storage is its auto-property's backing field, or, for a member computed on first
        // use (DebugMode reads WISEOWL_COBOL_DEBUG then), the private field `_<camelName>` its accessors
        // keep. Each member has exactly one of the two.
        var hostBacking = RunUnit.HostConfiguration
            .Select(p => new[] { $"<{p}>k__BackingField", $"_{char.ToLowerInvariant(p[0])}{p[1..]}" }
                .Single(n => typeof(RunUnit).GetField(n, BindingFlags.Instance | BindingFlags.NonPublic) is not null))
            .ToHashSet(StringComparer.Ordinal);
        Assert.Equal(RunUnit.HostConfiguration.Count, hostBacking.Count);
        var stale = new List<string>();
        foreach (FieldInfo f in typeof(RunUnit).GetFields(BindingFlags.Instance | BindingFlags.Public
                                                           | BindingFlags.NonPublic | BindingFlags.DeclaredOnly))
        {
            object? a = f.GetValue(first), b = f.GetValue(second);
            if (hostBacking.Contains(f.Name))
            {
                if (!Equals(a, b)) stale.Add($"{f.Name}: host configuration was NOT carried over ({a} -> {b})");
                continue;
            }
            bool fresh = f.FieldType.IsValueType ? Equals(b, f.GetValue(new RunUnit())) : !ReferenceEquals(a, b);
            if (!fresh) stale.Add($"{f.Name}: carried from the previous run unit");
        }
        Assert.True(stale.Count == 0, "run-unit member(s) not fresh after RunUnit.Begin (kb/Work PB1069):\n  "
            + string.Join("\n  ", stale));

        // The dirtied values, read back through the public surface.
        Assert.False(second.Switches.Get("SWITCH-1"));
        Assert.Equal(0, second.ExitStatus);
        Assert.Same(fixedClock, second.Clock);
        Assert.False(second.DebugMode);
        Assert.NotSame(first.FactoryObject<ProbeFactory>(), second.FactoryObject<ProbeFactory>());
        Assert.Same(second.FactoryObject<ProbeFactory>(), second.FactoryObject<ProbeFactory>());
    }

    /// <summary>STATIC storage is the one kind of run-unit state a new
    /// <see cref="RunUnit"/> object cannot make fresh by construction, so the run unit ADOPTS each unit's static reset:
    /// it runs at adoption (§2023:14.6.2.3.2 1) — initial state at the first activation in a run unit), once per reset
    /// however many factories on a subclass chain adopt it, and again at <see cref="RunUnit.Terminate"/> (§2023:14.6.11 3/4/6 —
    /// what the static held is released). Both run-unit boundaries end in that one epilogue.</summary>
    [Fact]
    public void StaticStorage_IsResetAtAdoption_OnceEach_AndAgainAtTermination()
    {
        StaticProbe.Resets = 0;
        RunUnit.Run(ru =>
        {
            ru.AdoptStaticStorage(StaticProbe.Reset);
            ru.AdoptStaticStorage(StaticProbe.Reset);      // a second factory on the chain — no second reset
            Assert.Equal(1, StaticProbe.Resets);
        });
        Assert.Equal(2, StaticProbe.Resets);                // RunUnit.Run's termination ran the adopted reset
    }

    private static class StaticProbe
    {
        public static int Resets;
        public static void Reset() => Resets++;
    }

    private sealed class ProbeFactory : CobolObject;

    private sealed class FixedClockForTest : IClock
    {
        public DateTimeOffset Now() => new(2001, 2, 3, 4, 5, 6, TimeSpan.Zero);
    }
}

file static class RandomDraws
{
    /// <summary>The value the <paramref name="n"/>+1-th draw of <paramref name="r"/> returns.</summary>
    public static double Skip(this Random r, int n)
    {
        for (int i = 0; i < n; i++) r.NextDouble();
        return r.NextDouble();
    }
}
