// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Net.Sockets;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SERVER'S ACTIVATION OVER A STARVED THREAD POOL (kb/Work PB6793; docs/rearchitecture/DESIGN-message-control.md §5.4.5 and §5.5). The activation's waits (the notify
/// socket's accept and the command's end on the calling thread, its pipes on threads of their own) take no pool thread, so a run unit's blocking work that holds every pool thread delays the start by nothing; and a
/// requestor killed during the wait ends the wait, and the launched command is killed (DESIGN-message-control.md §5.4.5).
/// The started command is one small C# program, compiled once per class with Roslyn and run as <c>dotnet server.dll &lt;mode&gt;</c> (python's socket module has no AF_UNIX on
/// every host; a file-based <c>dotnet server.cs</c> builds through the SDK on every launch and leaves a build cache under the temporary directory): it connects to
/// <c>WISEOWL_COBOL_MCS_NOTIFY</c> (the server's notification), ends without it, or hangs.
/// </summary>
[Trait("Host", "ReFS")]
public sealed class ServerActivationTests(ServerActivationTests.ServerProgram server) : IClassFixture<ServerActivationTests.ServerProgram>, IDisposable
{
    private static readonly TimeSpan Guard = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);

    /// <summary>The started command, built once per class into a scratch directory of its own.</summary>
    public sealed class ServerProgram : IDisposable
    {
        private const string Source = """
            using System;
            using System.IO;
            using System.Net.Sockets;
            using System.Threading;

            internal static class Server
            {
                private static int Main(string[] args)
                {
                    switch (args[0])
                    {
                        case "serve":                       // notifies, then runs on until the requestor closes the notify connection
                            using (var connection = Notify())
                            {
                                Console.WriteLine("started");
                                connection.Receive(new byte[1]);
                            }
                            return 0;
                        case "notify-and-end":              // notifies and ends at once
                            Notify();
                            return 0;
                        case "end":                         // ends without notifying
                            return 3;
                        case "hang":                        // records its process id at args[1], never notifies, never ends
                            File.WriteAllText(args[1] + ".tmp", Environment.ProcessId.ToString());
                            File.Move(args[1] + ".tmp", args[1]);
                            Thread.Sleep(Timeout.Infinite);
                            return 0;
                        default:
                            return 64;
                    }
                }

                private static Socket Notify()
                {
                    var s = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
                    s.Connect(new UnixDomainSocketEndPoint(Environment.GetEnvironmentVariable("WISEOWL_COBOL_MCS_NOTIFY")!));
                    return s;
                }
            }
            """;

        private readonly string _root = ScratchDirectory.Create("pb6793-server-");

        /// <summary>The built program, launched as <c>dotnet &lt;Dll&gt; &lt;mode&gt;</c>.</summary>
        internal string Dll { get; }

        public ServerProgram()
        {
            Dll = Path.Combine(_root, "server.dll");
            var compilation = CSharpCompilation.Create("server", [CSharpSyntaxTree.ParseText(Source)],
                AssemblyPackager.ReferenceAssemblyPaths.Select(p => (MetadataReference)MetadataReference.CreateFromFile(p)),
                new CSharpCompilationOptions(OutputKind.ConsoleApplication, nullableContextOptions: NullableContextOptions.Enable));
            var emit = compilation.Emit(Dll);
            Assert.True(emit.Success, string.Join("\n", emit.Diagnostics));
            AssemblyPackager.Package(Dll, library: false);         // the runtimeconfig.json that makes it launchable by `dotnet`
        }

        public void Dispose() => ScratchDirectory.Remove(_root);
    }

    private readonly string _work = ScratchDirectory.Create("pb6793-");

    /// <summary>The process id file a <c>hang</c> server writes; read by <see cref="Dispose"/> to end a server the activation under test failed to kill.</summary>
    private string HungPidFile => Path.Combine(_work, "hung.pid");

    public void Dispose()
    {
        if (File.Exists(HungPidFile) && int.TryParse(File.ReadAllText(HungPidFile), out int pid))
        {
            try
            {
                using var hung = Process.GetProcessById(pid);
                hung.Kill(entireProcessTree: true);
            }
            catch (Exception e) when (e is ArgumentException or InvalidOperationException) { /* ended, as it should have */ }
        }
        ScratchDirectory.Remove(McsSocketDirectory.Resolve(McsDirectory.Resolve(_work).Identity).Path);
        ScratchDirectory.Remove(_work);
    }

    /// <summary>Launches the server program with <paramref name="arguments"/> as server SERVED while every pool thread is blocked elsewhere (the caller is on a thread of its own,
    /// never one of the pool's). <paramref name="stop"/> is the run unit's kill; none given, it is cancelled at the guard.</summary>
    private ActivationEnded LaunchWhilePoolIsStarved(string[] arguments, CancellationToken? stop = null)
    {
        var release = new ManualResetEventSlim();                       // never disposed: a blocker that starts late still waits on it, and a set event holds no handle
        // child-budget-exempt: thread-pool blockers that starve the pool by construction, no child process.
        int blockers = Environment.ProcessorCount * 8 + 16;
        for (int i = 0; i < blockers; i++) ThreadPool.UnsafeQueueUserWorkItem(static state => ((ManualResetEventSlim)state!).Wait(), release, preferLocal: false);
        try
        {
            var mcs = McsDirectory.Resolve(_work);
            var sockets = McsSocketDirectory.Resolve(mcs.Identity);
            using var guard = new CancellationTokenSource(Guard);
            var token = stop ?? guard.Token;
            return Task.Factory.StartNew(() =>
            {
                var ended = ServerActivation.Launch(sockets, mcs.Path, McsSocketDirectory.NewRunId(), McsServerName.Normalize("SERVED"), ["dotnet", server.Dll, .. arguments],
                    token, out var process, out var drained);
                drained.Wait(Guard);
                process?.Dispose();
                return ended;
            }, CancellationToken.None, TaskCreationOptions.LongRunning, TaskScheduler.Default).WaitAsync(Guard).GetAwaiter().GetResult();
        }
        finally
        {
            release.Set();
        }
    }

    [Fact]
    public void AServerThatConnectsToTheNotifySocketIsStartedWhileEveryThreadPoolThreadIsBlockedElsewhere()
    {
        var ended = LaunchWhilePoolIsStarved(["serve"]);
        Assert.True(ended.Succeeded, ended.Detail);
    }

    [Fact]
    public void ACommandThatEndsBeforeItsNotificationIsAFailedStartWithItsExitCodeWhileEveryThreadPoolThreadIsBlockedElsewhere()
    {
        var ended = LaunchWhilePoolIsStarved(["end"]);
        Assert.False(ended.Succeeded);
        Assert.Contains("exit code 3", ended.Detail);
    }

    [Fact]
    public void ACommandThatNotifiesAndEndsAtOnceStillCountsAsStarted()
    {
        var ended = LaunchWhilePoolIsStarved(["notify-and-end"]);
        Assert.True(ended.Succeeded, ended.Detail);
    }

    /// <summary>PB6828, the structural witness: the command's end is read before the backlog, so a connection queued before the end is seen is the notification whatever the observer's
    /// timing. Here the command "has ended" at the first look and the connection is queued first: it is taken, as no accept thread is there to be between its accept and its answer.</summary>
    [Fact]
    public void AConnectionQueuedBeforeTheCommandsEndIsSeenIsTheNotification()
    {
        using var listener = BindNotifySocket(out var endPoint);
        using var client = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        client.Connect(endPoint);
        using var notification = ServerActivation.AwaitNotification(listener, () => true, CancellationToken.None);
        Assert.NotNull(notification);
    }

    [Fact]
    public void ACommandThatEndsWithNothingQueuedIsNoNotification()
    {
        using var listener = BindNotifySocket(out _);
        Assert.Null(ServerActivation.AwaitNotification(listener, () => true, CancellationToken.None));
    }

    [Fact]
    public void TheKillEndsTheWaitForTheNotification()
    {
        using var listener = BindNotifySocket(out _);
        using var kill = new CancellationTokenSource();
        kill.Cancel();
        Assert.Throws<OperationCanceledException>(() => ServerActivation.AwaitNotification(listener, () => false, kill.Token));
    }

    private Socket BindNotifySocket(out UnixDomainSocketEndPoint endPoint)
    {
        var mcs = McsDirectory.Resolve(_work);
        var sockets = McsSocketDirectory.Resolve(mcs.Identity);
        string path = Path.Combine(sockets.Path, "n", McsSocketDirectory.NewRunId());
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        endPoint = McsSocketDirectory.EndPointOf(path);
        var listener = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        listener.Bind(endPoint);
        listener.Listen(1);
        return listener;
    }

    /// <summary>Design 5.4.5: a requestor killed while it waits for a server that never notifies ends the wait (an interrupted start, EC-MCS-IMP) and the launched command
    /// is killed. The kill arrives once the command is running (its process id file is in place), and the run unit's kill is the only cancellation: no guard cancels the
    /// wait, so a wait that ignores the kill fails at the guard instead of passing. The command is watched from a thread of its own: a <see cref="FileSystemWatcher"/> raises its
    /// events on the pool, which is starved for the whole wait.</summary>
    [Fact]
    public void KillingTheRequestorWhileItsServerHasNotNotifiedEndsTheWaitAndKillsTheLaunchedCommand()
    {
        using var kill = new CancellationTokenSource();
        using var testEnded = new CancellationTokenSource();
        var killer = new Thread(() =>
        {
            while (!File.Exists(HungPidFile) && !testEnded.IsCancellationRequested) Thread.Sleep(10);
            kill.Cancel();
        }) { IsBackground = true, Name = "pb6793 killer" };
        killer.Start();
        IOException interrupted;
        try
        {
            interrupted = Assert.Throws<IOException>(() => LaunchWhilePoolIsStarved(["hang", HungPidFile], kill.Token));
        }
        finally
        {
            testEnded.Cancel();
            killer.Join();
        }

        Assert.Contains("interrupted before its server was published", interrupted.Message);
        Assert.True(File.Exists(HungPidFile), "the kill came before the command ran: the test did not reach the wait it pins");
        int pid = int.Parse(File.ReadAllText(HungPidFile));
        try
        {
            using var launched = Process.GetProcessById(pid);
            Assert.True(launched.WaitForExit(Guard), $"the launched command (process {pid}) outlived the requestor's kill");
        }
        catch (ArgumentException) { /* already ended and reaped */ }
        File.Delete(HungPidFile);                                      // the command is seen ended: its pid is free to be reused, and Dispose kills only a pid the test failed to see end (PB6802)
    }
}
