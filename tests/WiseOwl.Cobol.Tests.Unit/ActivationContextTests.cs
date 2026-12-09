// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE FACTS THAT BELONG TO ONE ACTIVATION RIDE ON ITS FRAME (kb/Work PB6294). The running activation's selector, edition
/// answer and the two activator halves are one <see cref="ActivationContext"/> carried by the activation's
/// <see cref="ModuleStack"/> frame: a boundary pushes it with the frame, a method inherits what it does not install, and the
/// frame's pop hands back the activator's. These tests pin that record, and the drift test pins that no boundary writes an
/// activation fact by hand: only <c>ModuleStack</c> writes the running context, besides the one adjudicated site whose
/// activation has no frame yet (<c>ExternalStore.DescribeAtMethodActivation</c>, §2023:14.9.23.4 GR7d before GR7e).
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
        Assert.Equal(default, s.Running);
        var main = new ActivationContext(new Selector(), IsCobol85: true, 0, false);
        s.PushMain("MAIN", recursive: false, main);
        var callee = new ActivationContext(new Selector(), IsCobol85: false, ActivatorExternalMask: 0b0101, ActivatorApplyCommit: true);
        s.Push("SUB", "SUB", isNested: false, recursive: false, callee);
        Assert.Equal(callee, s.Running);
        s.Pop();
        Assert.Equal(main, s.Running);
        s.Pop();
        Assert.Equal(default(ActivationContext) with { IsCobol85 = true }, s.Running);   // the run unit's edition stays (PB6712)
    }

    [Fact]
    public void AFrameWithoutAContext_InheritsTheRunningOne_AndAnInstallTouchesOnlyItsOwnFrame()
    {
        var s = new ModuleStack();
        var invoker = new ActivationContext(new Selector(), IsCobol85: false, ActivatorExternalMask: 0b0010, ActivatorApplyCommit: true);
        s.PushMain("MAIN", recursive: false, invoker);
        s.Push("M", "C", isNested: false, recursive: true);   // a method's frame: the emitted prologue's push
        Assert.Equal(invoker, s.Running);
        var own = new Selector();
        s.InstallSelector(own);
        Assert.Same(own, s.Running.Selector);
        Assert.Equal(invoker with { Selector = own }, s.Running);
        s.Pop();
        Assert.Equal(invoker, s.Running);
    }

    [Fact]
    public void TheEngine_ReadsTheRunningActivationsFacts()
    {
        var s = new ModuleStack();
        var e = new ExceptionEngine(s);
        Assert.False(e.IsCobol85);
        s.PushMain("MAIN85", recursive: false, new ActivationContext(null, IsCobol85: true, 0, false));
        Assert.True(e.IsCobol85);
        s.Push("SUB23", "SUB23", isNested: false, recursive: false, new ActivationContext(null, IsCobol85: false, 0, false));
        Assert.False(e.IsCobol85);   // a CALLed element of another edition answers by its own text (kb/Work PB6019)
        s.Pop();
        Assert.True(e.IsCobol85);
    }

    /// <summary>kb/Work PB6712: the run unit's epilogue (the implicit CLOSE of every open file, §1985:VI.6.24.4 GR2) runs after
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
        s.PushMain("MAIN", recursive: false, new ActivationContext(null, IsCobol85: mainIsCobol85, 0, false));
        s.Push("SUB", "SUB", isNested: false, recursive: false, new ActivationContext(null, IsCobol85: !mainIsCobol85, 0, false));
        s.Pop();
        s.Pop();
        Assert.Equal(expected, e.EditionRule("§1985:VI.6.24.4 GR2", "ISO §2023:14.6.11 GR2"));
        Assert.Null(s.Running.Selector);
    }

    /// <summary>The writers of the running context in the runtime and the compiler: <c>ModuleStack</c> (its home) and the one
    /// adjudicated frameless site, each with the count of its writes.</summary>
    private static readonly Dictionary<string, int> Writers = new(StringComparer.Ordinal)
    {
        [Path.Combine("WiseOwl.Cobol.Runtime", "Control", "ExternalStore.cs")] = 2,
    };

    private static readonly Regex RunningWrite = new(@"\.Running\s*=[^=]", RegexOptions.Compiled);

    [Fact]
    public void NoBoundarySavesOrRestoresAnActivationFactByHand()
    {
        string src = TestRepo.Src();
        var found = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (string project in new[] { "WiseOwl.Cobol.Runtime", "WiseOwl.Cobol.Compiler", "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp" })
            foreach (string file in Directory.EnumerateFiles(Path.Combine(src, project), "*.cs", SearchOption.AllDirectories))
            {
                string rel = Path.GetRelativePath(src, file);
                if (rel.Contains(Path.DirectorySeparatorChar + "obj" + Path.DirectorySeparatorChar, StringComparison.Ordinal)
                    || rel.Contains(Path.DirectorySeparatorChar + "bin" + Path.DirectorySeparatorChar, StringComparison.Ordinal)
                    || rel == Path.Combine("WiseOwl.Cobol.Runtime", "Control", "ModuleStack.cs")) continue;
                int n = File.ReadAllLines(file).Where(l => !l.TrimStart().StartsWith("//", StringComparison.Ordinal))
                    .Sum(l => RunningWrite.Matches(l).Count);
                if (n > 0) found[rel] = n;
            }
        var unadjudicated = found.Where(kv => !Writers.TryGetValue(kv.Key, out int c) || c != kv.Value).ToList();
        Assert.True(unadjudicated.Count == 0,
            "the running activation's context is written outside ModuleStack — push it with the activation's frame (its pop restores "
            + "the activator's), or adjudicate a frameless site here with its reason (kb/Work PB6294):\n  "
            + string.Join("\n  ", unadjudicated.Select(kv => $"{kv.Key} ({kv.Value})")));
        Assert.True(found.ContainsKey(Writers.Keys.Single()), "the adjudicated site no longer writes the context — drop it here");
    }
}
