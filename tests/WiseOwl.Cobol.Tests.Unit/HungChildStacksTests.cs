// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A HUNG CHILD'S STACKS ARE CAPTURED BEFORE THE KILL. The observer's timeout arm must not record only the
/// child's processor time and the host's load and then kill it: a child blocked in a wait would end every sighting with no
/// sign of the wait. <see cref="HungChildStacks"/> writes every managed thread's stack of every process of the child's tree
/// to a file beside the observation log; these tests plant a child that blocks on a lock the test holds, and assert the
/// captured stack names the member that waits, that an orphaned grandchild's is captured with its root's, that a capture
/// that fails says so, and that the observer's timeout carries the line that names the file.
/// </summary>
public sealed class HungChildStacksTests(HungChildStacksTests.BlockedChild child) : IClassFixture<HungChildStacksTests.BlockedChild>
{
    /// <summary>The planted child, built once per class. <c>wait &lt;lock name&gt;</c> blocks in <c>Child.WaitOnHeldLock</c> on a
    /// named lock the test holds, and says so once it is about to wait. <c>orphan &lt;lock name&gt;</c> starts a <c>spawn</c>,
    /// which starts a <c>wait</c> and exits at once, saying its id; once the <c>spawn</c> has exited the <c>orphan</c> says so
    /// and blocks in <c>Child.LeavesAnOrphan</c> on the same lock, its grandchild orphaned. The planted program's own starts
    /// run inside the tree. On Linux a <c>wait</c> lets any process of its user read it (<c>PR_SET_PTRACER</c>): Yama's ptrace
    /// scope 1 lets a process read only its own descendants, and an orphan the kernel has given to another parent is no
    /// longer the test host's.</summary>
    public sealed class BlockedChild : IDisposable
    {
        private const string Source = """
            using System;
            using System.Diagnostics;
            using System.Runtime.InteropServices;
            using System.Threading;

            internal static class Child
            {
                private const int SetPtracer = 0x59616d61;      // PR_SET_PTRACER
                private const nint AnyPtracer = -1;             // PR_SET_PTRACER_ANY

                private static int Main(string[] args)
                {
                    switch (args[0])
                    {
                        case "wait": WaitOnHeldLock(args[1]); break;
                        case "spawn": StartsAGrandchild(args[1]); break;
                        case "orphan": LeavesAnOrphan(args[1]); break;
                        default: return 2;
                    }
                    return 0;
                }

                private static void WaitOnHeldLock(string name)
                {
                    if (OperatingSystem.IsLinux()) prctl(SetPtracer, AnyPtracer, 0, 0, 0);
                    using var held = new Mutex(false, name);
                    Console.WriteLine("waiting");
                    held.WaitOne();
                }

                private static void StartsAGrandchild(string name)
                {
                    using var grandchild = Process.Start(Self("wait", name))!;
                    Console.WriteLine("GRANDCHILD " + grandchild.Id);
                }

                private static void LeavesAnOrphan(string name)
                {
                    using (var spawn = Process.Start(Self("spawn", name))!) spawn.WaitForExit();
                    Console.WriteLine("ORPHANED");
                    using var held = new Mutex(false, name);
                    held.WaitOne();
                }

                private static ProcessStartInfo Self(string mode, string name)
                {
                    var psi = new ProcessStartInfo(Environment.ProcessPath!) { UseShellExecute = false };
                    psi.ArgumentList.Add(typeof(Child).Assembly.Location);
                    psi.ArgumentList.Add(mode);
                    psi.ArgumentList.Add(name);
                    return psi;
                }

                [DllImport("libc", SetLastError = true)]
                private static extern int prctl(int option, nint arg2, nint arg3, nint arg4, nint arg5);
            }
            """;

        private readonly string _root = ScratchDirectory.Create("pb6964-child-");

        /// <summary>The built program, launched as <c>dotnet &lt;Dll&gt; &lt;mode&gt; &lt;lock name&gt;</c>.</summary>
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

    /// <summary>The planted child in <paramref name="mode"/> (<c>wait</c>, <c>orphan</c>), on the lock <paramref name="lockName"/>.</summary>
    private ProcessStartInfo Start(string mode, string lockName)
    {
        var psi = new ProcessStartInfo("dotnet");
        psi.ArgumentList.Add(child.Dll);
        psi.ArgumentList.Add(mode);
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
        using var blocked = LiveProcess.StartExpecting(Start("wait", lockName), out string? said);
        Assert.Equal("waiting", said);

        string line = HungChildStacks.Capture(blocked.Tree.Live(), budgetMs: Timeout.Infinite);

        Assert.StartsWith("stacks: ", line, StringComparison.Ordinal);
        string file = line["stacks: ".Length..line.IndexOf(" (", StringComparison.Ordinal)];
        Assert.True(File.Exists(file), $"the line names a file that does not exist: {line}");
        string text = File.ReadAllText(file);
        Assert.Contains($"PROCESS {blocked.Id}", text, StringComparison.Ordinal);
        Assert.Contains("Child.WaitOnHeldLock", text, StringComparison.Ordinal);
        Assert.Contains("WaitHandle.WaitOne", text, StringComparison.Ordinal);
        File.Delete(file);
    }

    /// <summary>
    /// ⛔ THE STACKS CAPTURED ARE THE TREE'S, AN ORPHANED GRANDCHILD'S AMONG THEM. The planted root starts a child that starts
    /// a grandchild and exits, so the grandchild blocks on the held lock with no parent in the tree, as a <c>cobol</c> left
    /// running by a killed <c>cmd.exe</c> does. A walk of parent ids from the root reaches it through no live process (its
    /// parent is gone, and on Linux the kernel has given it to another), so a capture by that walk reads the root alone and
    /// names nothing of the wait that holds the tree open: the child-no-output class of section 1 of
    /// DESIGN-landing-pipeline.md, whose sightings name only the process that was started. The tree's members
    /// (<see cref="ChildTree.Live"/>, what the observer hands the capture) hold the orphan, and its block names the member it
    /// waits in.
    /// </summary>
    [Fact]
    public void ACapture_ReadsEveryProcessOfTheTree_AnOrphanedGrandchildAmongThem()
    {
        string lockName = LockName();
        using var held = new Mutex(true, lockName);
        using var root = LiveProcess.Start(Start("orphan", lockName));
        var said = new List<string> { root.ExpectLine(), root.ExpectLine(), root.ExpectLine() };
        Assert.Contains("waiting", said);
        Assert.Contains("ORPHANED", said);
        string announced = Assert.Single(said, s => s.StartsWith("GRANDCHILD ", StringComparison.Ordinal));
        int grandchild = int.Parse(announced["GRANDCHILD ".Length..], CultureInfo.InvariantCulture);

        string line = HungChildStacks.Capture(root.Tree.Live(), budgetMs: Timeout.Infinite);

        string file = line["stacks: ".Length..line.IndexOf(" (", StringComparison.Ordinal)];
        string text = File.ReadAllText(file);
        Assert.Contains("Child.LeavesAnOrphan", Block(text, root.Id), StringComparison.Ordinal);
        Assert.Contains("Child.WaitOnHeldLock", Block(text, grandchild), StringComparison.Ordinal);
        File.Delete(file);
    }

    /// <summary>The block of process <paramref name="id"/> in a stack file: its <c>PROCESS</c> line and its threads, up to the
    /// next process's; empty when the file has none.</summary>
    private static string Block(string text, int id)
    {
        string head = $"PROCESS {id.ToString(CultureInfo.InvariantCulture)} ";
        int start = text.StartsWith(head, StringComparison.Ordinal) ? 0
            : text.IndexOf("\n" + head, StringComparison.Ordinal) is int line and >= 0 ? line + 1 : -1;
        if (start < 0) return "";
        int next = text.IndexOf("\nPROCESS ", start, StringComparison.Ordinal);
        return next < 0 ? text[start..] : text[start..next];
    }

    /// <summary>A tree with no live process left has nothing to read, and the line says so.</summary>
    [Fact]
    public void ACaptureOfATreeWithNoLiveProcess_SaysSo() =>
        Assert.Equal("stacks: none (no process of the tree was alive to read)", HungChildStacks.Capture([]));

    /// <summary>A capture that cannot read a process says so in its line and in the file, and never throws: the timeout it
    /// serves is reported either way.</summary>
    [Fact]
    public void ACaptureThatFails_SaysSo_AndDoesNotThrow()
    {
        string line = HungChildStacks.Capture([new TreeMember(Environment.ProcessId, "testhost")],
            id => throw new InvalidOperationException($"no access to {id}"));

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

        var obs = ProcessObserver.Observe(Start("wait", lockName), null, budget);
        obs.Survivor?.Dispose();                            // a survivor is the retry's to wait for, and this test runs no retry

        Assert.True(obs.Outcome is ProcessOutcome.TimedOut or ProcessOutcome.SurvivedKill, $"{obs.Outcome}: {obs.Detail}");
        Assert.Contains("stacks: ", obs.Detail, StringComparison.Ordinal);
        Assert.Contains("hung-stacks-", obs.Detail, StringComparison.Ordinal);
    }
}
