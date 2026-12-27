// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The invariant that keeps §2023:14.9.28.4 GR14's "implicit PUSH ALL followed by TURN OFF ALL" COMPLETE as
/// exception conditions are added.
///
/// <para><b>Why this test exists.</b> GR14 disables EVERY ambient checking flag for the duration of an
/// exception-checking PERFORM's handler bodies. Expressed as a hand-maintained save/restore list, the failure
/// mode is silent: a condition added later that forgets to join the list simply stops obeying GR14 — no test
/// fails, no diagnostic fires, and the defect surfaces as a program that terminates abnormally inside a handler
/// that the standard says cannot raise. So the flags live in ONE <see cref="CheckingFlags"/> struct and PUSH ALL
/// is a struct copy. These tests hold PUSH ALL, TURN OFF ALL and the restore to clearing and restoring every flag.</para>
/// </summary>
public sealed class ExceptionCheckingFlagsDriftTests
{
    [Fact]   // PUSH ALL clears every flag and returns the prior state; POP ALL restores every flag exactly.
    public void PushAllCheckingOff_ClearsEveryFlag_AndPopRestoresThem()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        var conditions = Enum.GetValues<CheckedCondition>();

        foreach (var c in conditions) engine.SetChecking(c, true);
        engine.NonfatalGoesOnChecking = true;

        var saved = engine.PushAllCheckingOff();
        foreach (var c in conditions)
            Assert.False(engine.IsChecked(c),
                $"{c} survived PUSH ALL / TURN OFF ALL — GR14 requires every flag off inside a handler body");
        Assert.False(engine.NonfatalGoesOnChecking);

        engine.RestoreChecking(saved);
        foreach (var c in conditions)
            Assert.True(engine.IsChecked(c),
                $"{c} was not restored by POP ALL — GR14 restores the state taken at the end of imp-1");
        Assert.True(engine.NonfatalGoesOnChecking);
    }

    [Fact]   // A flag set to false before PUSH ALL stays false after POP ALL — POP restores, it does not enable.
    public void RestoreChecking_RestoresFalseFlagsAsFalse()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        engine.SetChecking(CheckedCondition.BoundRefMod, true);
        engine.SetChecking(CheckedCondition.ArgumentFunction, false);
        var saved = engine.PushAllCheckingOff();
        engine.RestoreChecking(saved);
        Assert.True(engine.IsChecked(CheckedCondition.BoundRefMod));
        Assert.False(engine.IsChecked(CheckedCondition.ArgumentFunction));
    }

    /// <summary>the AMBIENT STATEMENT CONTEXT has the flags' scope because it is part of the same value:
    /// a checking baseline (an activation, a USE procedure, a PERFORMed range) starts with no context, so a raise there
    /// answers §2023:15.32.3 RV1's spaces rather than the activating statement's name, and the restore brings the activating
    /// statement's context back. ISO §2023:15.32.3 RV2 (cite.py OK): "the name of the statement that caused the exception
    /// condition to be raised".</summary>
    [Fact]
    public void PushAllCheckingOff_ClearsTheStatementContext_AndRestoreBringsItBack()
    {
        var engine = new ExceptionEngine(new ModuleStack());
        engine.EnterStatement("CALL", "P; ; 8", ["EC-BOUND-SUBSCRIPT"]);
        var saved = engine.PushAllCheckingOff();
        engine.Set("EC-BOUND-SUBSCRIPT", fatal: false);
        Assert.Null(engine.Last.Statement);
        Assert.Null(engine.Last.Location);
        engine.RestoreChecking(saved);
        engine.Set("EC-BOUND-SUBSCRIPT", fatal: false);
        Assert.Equal("CALL", engine.Last.Statement);
        Assert.Equal("P; ; 8", engine.Last.Location);
    }
}
