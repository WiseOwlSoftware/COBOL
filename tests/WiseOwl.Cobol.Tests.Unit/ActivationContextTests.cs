// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE FACTS THAT BELONG TO ONE ACTIVATION RIDE ON ITS FRAME. The running activation's selector, edition
/// answer and the two activator halves are one <see cref="ActivationContext"/> carried by the activation's
/// <see cref="ModuleStack"/> frame: a boundary pushes it with the frame, a method inherits what it does not install, and the
/// frame's pop hands back the activator's. These tests pin that record. Only <c>ModuleStack</c> writes the running context,
/// besides the one adjudicated site whose activation has no frame yet (<c>ExternalTable.DescribeAtMethodActivation</c>, §2023:14.9.23.4 GR7d before GR7e).
/// </summary>
public sealed class ActivationContextTests
{
    private sealed class Selector : INonfatalSelector
    {
        public int NonfatalDispatch(string ec) => DispatchResult.NoHandler;
    }

    [Fact]
    public void APushedContext_IsTheRunningOne_AndThePopRestoresTheActivators()
    {
        var s = new ModuleStack();
        Assert.Equal(default(ActivationContext) with { Edition = 2023 }, s.Running);   // a .NET host states no edition
        var main = new ActivationContext(new Selector(), Edition: 85, 0, false);
        s.PushMain("MAIN", recursive: false, main);
        var callee = new ActivationContext(new Selector(), Edition: 2023, ActivatorExternalMask: 0b0101, ActivatorApplyCommit: true);
        s.Push("SUB", "SUB", isNested: false, recursive: false, callee);
        Assert.Equal(callee, s.Running);
        s.Pop();
        Assert.Equal(main, s.Running);
        s.Pop();
        Assert.Equal(default(ActivationContext) with { Edition = 85 }, s.Running);   // the run unit's edition stays
    }

    [Fact]
    public void AFrameWithoutAContext_InheritsTheRunningOne_AndAnInstallTouchesOnlyItsOwnFrame()
    {
        var s = new ModuleStack();
        var invoker = new ActivationContext(new Selector(), Edition: 2023, ActivatorExternalMask: 0b0010, ActivatorApplyCommit: true);
        s.PushMain("MAIN", recursive: false, invoker);
        s.PushMethod("M", "C", 2014);   // the emitted prologue's push: the invoker's context, the method's own edition
        invoker = invoker with { Edition = 2014 };
        Assert.Equal(invoker, s.Running);
        var own = new Selector();
        s.InstallSelector(own);
        Assert.Same(own, s.Running.Selector);
        Assert.Equal(invoker with { Selector = own }, s.Running);
        s.Pop();
        Assert.Equal(invoker with { Edition = 2023 }, s.Running);
    }

    [Fact]
    public void TheEngine_ReadsTheRunningActivationsFacts()
    {
        var s = new ModuleStack();
        var e = new ExceptionEngine(s);
        Assert.False(e.IsCobol85);
        s.PushMain("MAIN85", recursive: false, new ActivationContext(null, Edition: 85, 0, false));
        Assert.True(e.IsCobol85);
        s.Push("SUB23", "SUB23", isNested: false, recursive: false, new ActivationContext(null, Edition: 2023, 0, false));
        Assert.False(e.IsCobol85);   // a CALLed element of another edition answers by its own text
        s.Pop();
        Assert.True(e.IsCobol85);
    }

    /// <summary>The run unit's epilogue (the implicit CLOSE of every open file, §1985:VI.6.24.4 GR2) runs after
    /// the main frame is popped, outside every activation, so the context there answers by the run unit's edition, its main
    /// program's: a COBOL-85 run unit cites its own rules to the end, and one whose main is of a later edition does not.</summary>
    [Theory]
    [InlineData(true, "§1985:VI.6.24.4 GR2")]
    [InlineData(false, "ISO §2023:14.6.11 GR2")]
    public void OutsideEveryActivation_TheRunUnitAnswersByItsMainsEdition(bool mainIsCobol85, string expected)
    {
        var s = new ModuleStack();
        var e = new ExceptionEngine(s);
        Assert.Equal("ISO §2023:14.6.11 GR2", e.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2"));   // before a main activates (a .NET host)
        s.PushMain("MAIN", recursive: false, new ActivationContext(null, Edition: mainIsCobol85 ? 85 : 2023, 0, false));
        s.Push("SUB", "SUB", isNested: false, recursive: false, new ActivationContext(null, Edition: mainIsCobol85 ? 2023 : 85, 0, false));
        s.Pop();
        s.Pop();
        Assert.Equal(expected, e.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2"));
        Assert.Null(s.Running.Selector);
    }
}
