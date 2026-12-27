// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The DECLARATIVE ACTIVATION RECORD (ISO §2023:14.6.13.1.2 GR1): a declarative does not complete
/// normally when "a RESUME … that is specified in this … program is executed, or a fatal exception occurs within the
/// scope of the declarative", the second condition at COBOL-2023 only (§2014:14.6.12.1.1 GR1, §2002:14.5.12.1.1 GR1). The emitted <c>__RunUse</c> opens a record with <c>EnterDeclarative</c>, asks
/// <c>DeclarativeNotNormal</c> when the range falls off its end, and closes it in a <c>finally</c>; the fatal raise
/// funnel (<c>Set(…, fatal: true)</c>) and an executed RESUME (<c>MarkDeclarativesNotNormal</c>) are the two marks. These drive the engine directly, because the golden
/// <c>conformance:cases/14.6.13.1.2-Normal-completion-of-a-declarative-procedure/pb1122_declarative_fatal_in_scope_merge</c> can only show the consumer's end of it.
/// </summary>
public sealed class DeclarativeActivationRecordTests
{
    private static readonly object OwnerA = new();
    private static readonly object OwnerB = new();

    /// <summary>The engine of a run unit whose running element is of <paramref name="edition"/>.</summary>
    private static ExceptionEngine Engine(int edition = 2023)
    {
        var activations = new ModuleStack();
        activations.PushMain("MAIN", recursive: false, new ActivationContext { Edition = edition });
        return new ExceptionEngine(activations);
    }

    [Fact]
    public void FatalRaiseWithinTheScope_MarksTheOpenDeclarative()
    {
        var e = Engine();
        int tok = e.Declaratives.EnterDeclarative(OwnerA);
        Assert.False(e.Declaratives.DeclarativeNotNormal(tok));
        e.Set("EC-BOUND-SUBSCRIPT", fatal: true);
        Assert.True(e.Declaratives.DeclarativeNotNormal(tok));
    }

    /// <summary>COBOL-2002 and COBOL-2014 list statements only (§2002:14.5.12.1.1 GR1, §2014:14.6.12.1.1 GR1): a declarative
    /// that survives a fatal exception completes normally, and one of whose program's RESUME statements was executed does not.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void BeforeCobol2023_AFatalRaiseDoesNotMark_AndAResumeDoes(int edition)
    {
        var e = Engine(edition);
        int tok = e.Declaratives.EnterDeclarative(OwnerA);
        e.Set("EC-SIZE-TRUNCATION", fatal: true);
        Assert.False(e.Declaratives.DeclarativeNotNormal(tok));
        e.Declaratives.MarkDeclarativesNotNormal(OwnerA);
        Assert.True(e.Declaratives.DeclarativeNotNormal(tok));
    }

    /// <summary>Each declarative is judged by its own element's edition: a fatal raised in a COBOL-2014 program CALLed by a
    /// COBOL-2023 program's declarative marks the caller's and not the called program's.</summary>
    [Fact]
    public void AMixedRunUnit_JudgesEachDeclarativeByItsOwnEdition()
    {
        var activations = new ModuleStack();
        activations.PushMain("MAIN", recursive: false, new ActivationContext { Edition = 2023 });
        var e = new ExceptionEngine(activations);
        int newer = e.Declaratives.EnterDeclarative(OwnerA);
        activations.Push("SUB", "SUB", isNested: false, recursive: false, new ActivationContext { Edition = 2014 });
        int older = e.Declaratives.EnterDeclarative(OwnerB);
        e.Set("EC-SIZE-TRUNCATION", fatal: true);
        Assert.True(e.Declaratives.DeclarativeNotNormal(newer));
        Assert.False(e.Declaratives.DeclarativeNotNormal(older));
    }

    [Fact]
    public void NonfatalRaise_DoesNotMark()
    {
        var e = Engine();
        int tok = e.Declaratives.EnterDeclarative(OwnerA);
        e.Set("EC-DATA-TRUNCATION", fatal: false);
        Assert.False(e.Declaratives.DeclarativeNotNormal(tok));
    }

    /// <summary>"Within the scope of the declarative" is dynamic: a fatal raised while a NESTED declarative runs is
    /// within the outer one's scope too, and it stays marked after the inner one leaves.</summary>
    [Fact]
    public void FatalRaisedInANestedDeclarative_MarksEveryOpenOne_AndSurvivesTheInnerLeaving()
    {
        var e = Engine();
        int outer = e.Declaratives.EnterDeclarative(OwnerA);
        int inner = e.Declaratives.EnterDeclarative(OwnerA);
        e.Set("EC-BOUND-SUBSCRIPT", fatal: true);
        Assert.True(e.Declaratives.DeclarativeNotNormal(inner));
        e.Declaratives.LeaveDeclarative(inner);
        Assert.True(e.Declaratives.DeclarativeNotNormal(outer));
        Assert.False(e.Declaratives.DeclarativeNotNormal(inner));   // a closed record answers false
    }

    /// <summary>The raise that SELECTS a declarative happens before it opens, so it must not mark its own record.</summary>
    [Fact]
    public void FatalRaisedBeforeTheDeclarativeOpens_DoesNotMarkIt()
    {
        var e = Engine();
        e.Set("EC-BOUND-SUBSCRIPT", fatal: true);
        int tok = e.Declaratives.EnterDeclarative(OwnerA);
        Assert.False(e.Declaratives.DeclarativeNotNormal(tok));
    }

    /// <summary>§2023:14.6.13.1.2 GR1's RESUME is one "specified in this … program": a RESUME that GR1 made a CONTINUE marks
    /// only the open declaratives of ITS program instance, never another program's in the call chain.</summary>
    [Fact]
    public void ResumeContinue_MarksOnlyItsOwnPrograms()
    {
        var e = Engine();
        int a = e.Declaratives.EnterDeclarative(OwnerA);
        int b = e.Declaratives.EnterDeclarative(OwnerB);
        e.Declaratives.MarkDeclarativesNotNormal(OwnerA);
        Assert.True(e.Declaratives.DeclarativeNotNormal(a));
        Assert.False(e.Declaratives.DeclarativeNotNormal(b));
    }

    /// <summary>The −1 token of an invoker that is not running a declarative (an exception-checking PERFORM's WHEN
    /// handler shares <c>__RunUse</c>) opens, marks and closes nothing.</summary>
    [Fact]
    public void ANonDeclarativeToken_IsInert()
    {
        var e = Engine();
        int tok = e.Declaratives.EnterDeclarative(OwnerA);
        e.Declaratives.LeaveDeclarative(-1);
        Assert.False(e.Declaratives.DeclarativeNotNormal(-1));
        e.Set("EC-BOUND-SUBSCRIPT", fatal: true);
        Assert.False(e.Declaratives.DeclarativeNotNormal(-1));
        Assert.True(e.Declaratives.DeclarativeNotNormal(tok));   // and it did not close the real record
    }

    [Fact]
    public void LeavingAnOuterRecord_ClosesAnyRecordAboveIt()
    {
        var e = Engine();
        int outer = e.Declaratives.EnterDeclarative(OwnerA);
        int inner = e.Declaratives.EnterDeclarative(OwnerA);
        e.Declaratives.LeaveDeclarative(outer);
        e.Set("EC-BOUND-SUBSCRIPT", fatal: true);
        Assert.False(e.Declaratives.DeclarativeNotNormal(inner));
        Assert.False(e.Declaratives.DeclarativeNotNormal(outer));
    }

    /// <summary>A rule keyed on NORMAL completion tells <c>NotNormal</c> from <c>Normal</c>; every other consumer
    /// lets the statement finish and treats a handled warning alike (§2023:14.9.49.4 GR13, GR7 b)/c), GR12 b)/c)).</summary>
    [Theory]
    [InlineData(DispatchResult.Normal, true)]
    [InlineData(DispatchResult.NotNormal, true)]
    [InlineData(DispatchResult.NoHandler, true)]
    [InlineData(DispatchResult.HandledNonfatal, false)]
    [InlineData(DispatchResult.ResumeNext, false)]
    [InlineData(5, false)]
    public void FinishesStatement_IsTrueUnlessAResumeRedirected(int result, bool finishes) =>
        Assert.Equal(finishes, DispatchResult.FinishesStatement(result));

    [Fact]
    public void ANotNormalHandler_OnASuccessfulStatement_IsAHandledWarning() =>
        Assert.Equal(DispatchResult.HandledNonfatal, DispatchResult.ForHandledWarning(DispatchResult.NotNormal));
}
