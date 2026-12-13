// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A HUNG CHILD'S STACKS ARE CAPTURED BEFORE THE KILL. The observer's timeout arm must not record only the
/// child's processor time and the host's load and then kill it: a child blocked in a wait would end every sighting with no
/// sign of the wait. <see cref="HungChildStacks"/> writes every managed thread's stack of the child and its descendants
/// to a file beside the observation log; these tests plant a child that blocks on a lock the test holds, and assert the
/// captured stack names the member that waits, that a capture that fails says so, and that the observer's timeout carries
/// the line that names the file.
/// </summary>
public sealed class HungChildStacksTests(HungChildStacksTests.BlockedChild child) : IClassFixture<HungChildStacksTests.BlockedChild>
{
    /// <summary>The planted child, built once per class: <c>wait &lt;lock name&gt;</c> blocks in <c>Child.WaitOnHeldLock</c> on a
    /// named lock the test holds, and says so once it is about to wait.</summary>
    public sealed class BlockedChild : IDisposable
    {
        private const string Source = """
            using System;
            using System.Threading;

            internal static class Child
            {
                private static int Main(string[] args)
                {
                    WaitOnHeldLock(args[0]);
                    return 0;
                }

                private static void WaitOnHeldLock(string name)
                {
                    using var held = new Mutex(false, name);
                    Console.WriteLine("waiting");
                    held.WaitOne();
                }
            }
            """;

        private readonly string _root = ScratchDirectory.Create("pb6964-child-");

        /// <summary>The built program, launched as <c>dotnet &lt;Dll&gt; &lt;lock name&gt;</c>.</summary>
        internal string Dll { get; }

        public BlockedChild()
        {
            Dll = Path.Combine(_root, "child.dll");
            var compilation = CSharpCompilation.Create("child", [CSharpSyntaxTree.ParseText(Source)],
                AssemblyPackager.ReferenceAssemblyPaths.Select(p => (MetadataReference)MetadataReference.CreateFromFile(p)),
                new CSharpCompilationOptions(OutputKind.ConsoleApplication, nullableContextOptions: NullableContextOptions.Enable));
            var emit = compilation.Emit(Dll);
            Assert.True(emit.Success, string.Join("\n", emit.Diagnostics));
            AssemblyPackager.Package(Dll, library: false);
        }

        public void Dispose() => ScratchDirectory.Remove(_root);
    }

    /// <summary>The unit this test chooses: short, so the child costs one budget; the assertion is on the detail, never the time.</summary>
    private const int UnitMs = 3_000;

    /// <summary>A lock name of the test's own, in the global namespace: the child leads a session of its own on Linux
    /// (<see cref="ChildTree"/>), and .NET scopes a name without the <c>Global\</c> prefix to the session there, so the child
    /// would wait on a lock nobody holds.</summary>
    private static string LockName() => @"Global\wiseowl-pb6964-" + Guid.NewGuid().ToString("N");

    private ProcessStartInfo Start(string lockName)
    {
        var psi = new ProcessStartInfo("dotnet");
        psi.ArgumentList.Add(child.Dll);
        psi.ArgumentList.Add(lockName);
        return psi;
    }

    /// <summary>The stack of a child blocked on a held lock names the member that waits and the wait it makes. The child
    /// is the live process of the test, started by <see cref="LiveProcess"/> (disposed: killed with its tree and reaped).</summary>
    [Fact]
    public void ACapturedStack_NamesTheLockWaitOfABlockedChild()
    {
        string lockName = LockName();
        using var held = new Mutex(true, lockName);
        using var blocked = LiveProcess.StartExpecting(Start(lockName), out string? said);
        Assert.Equal("waiting", said);

        string line = HungChildStacks.Capture(blocked.Id, budgetMs: Timeout.Infinite);

        Assert.StartsWith("stacks: ", line, StringComparison.Ordinal);
        string file = line["stacks: ".Length..line.IndexOf(" (", StringComparison.Ordinal)];
        Assert.True(File.Exists(file), $"the line names a file that does not exist: {line}");
        string text = File.ReadAllText(file);
        Assert.Contains($"PROCESS {blocked.Id}", text, StringComparison.Ordinal);
        Assert.Contains("Child.WaitOnHeldLock", text, StringComparison.Ordinal);
        Assert.Contains("WaitHandle.WaitOne", text, StringComparison.Ordinal);
        File.Delete(file);
    }

    /// <summary>A capture that cannot read a process says so in its line and in the file, and never throws: the timeout it
    /// serves is reported either way.</summary>
    [Fact]
    public void ACaptureThatFails_SaysSo_AndDoesNotThrow()
    {
        string line = HungChildStacks.Capture(Environment.ProcessId, id => throw new InvalidOperationException($"no access to {id}"));

        Assert.Contains($"process {Environment.ProcessId} not read: InvalidOperationException: no access to {Environment.ProcessId}",
            line, StringComparison.Ordinal);
        string file = line["stacks: ".Length..line.IndexOf(" (", StringComparison.Ordinal)];
        Assert.Contains("InvalidOperationException", File.ReadAllText(file), StringComparison.Ordinal);
        File.Delete(file);
    }

    /// <summary>A thread's frames are cut at <see cref="HungChildStacks.MaxFileChars"/> in the file, so a deep or hostile stack
    /// cannot fill a disk.</summary>
    [Fact]
    public void TheStackFile_IsBoundedInSize()
    {
        var frames = Enumerable.Range(0, 20_000).Select(i => new string('x', 100) + i).ToList();
        string text = HungChildStacks.Render([new ProcessStacks(1, [new ThreadStack(2, frames)], null)], finished: true);
        Assert.True(text.Length < HungChildStacks.MaxFileChars + 100, text.Length.ToString());
        Assert.Contains("cut at the file's size limit", text, StringComparison.Ordinal);
    }

    /// <summary>The observer's timeout carries the capture: a child that outlives its budget is observed as killed, and its
    /// detail (which the observation log and the non-observation message print) names the stack file.</summary>
    [Fact]
    public void ATimeoutOfAManagedChild_NamesItsStackFile()
    {
        string lockName = LockName();
        using var held = new Mutex(true, lockName);
        var budget = ObservationBudget.For(UnitMs, children: 0, parallel: 1, "a blocked child");

        var obs = ProcessObserver.Observe(Start(lockName), null, budget);

        Assert.True(obs.Outcome is ProcessOutcome.TimedOut or ProcessOutcome.SurvivedKill, $"{obs.Outcome}: {obs.Detail}");
        Assert.Contains("stacks: ", obs.Detail, StringComparison.Ordinal);
        Assert.Contains("hung-stacks-", obs.Detail, StringComparison.Ordinal);
    }
}
