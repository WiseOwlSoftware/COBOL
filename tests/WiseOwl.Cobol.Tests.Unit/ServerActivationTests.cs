// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.ComponentModel;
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
                        case "hang":                        // records its process id at args[1], says so, never notifies, never ends
                            File.WriteAllText(args[1] + ".tmp", Environment.ProcessId.ToString());
                            File.Move(args[1] + ".tmp", args[1], overwrite: true);   // a start retried by LiveProcess writes it again
                            Console.WriteLine("hanging");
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

    /// <summary>The process id file a <c>hang</c> server writes once it runs.</summary>
    private string HungPidFile => Path.Combine(_work, "hung.pid");

    /// <summary>The <c>hang</c> server the kill test launched, while the test has not seen it end: <see cref="Dispose"/> ends it if the activation under test failed to.</summary>
    private ProcessIdentity? _hung;

    /// <summary>⛔ A PROCESS NAMED BY ITS ID AND ITS START TIME (kb/Work PB6802): a process id alone names whatever process holds it now, and both Windows and Linux reuse ids,
    /// so a test that kills by an id it read earlier kills another session's process (with its whole tree) once its own has ended. The start time is read by this test host while
    /// the process is known to run, and compared by this same host (on Linux <see cref="Process.StartTime"/> is derived per host from its boot time), so it is equal exactly when
    /// the id still names that process.</summary>
    internal readonly record struct ProcessIdentity(int Id, DateTime StartTime)
    {
        /// <summary>The identity of the process <paramref name="id"/>, read while the caller knows it runs.</summary>
        internal static ProcessIdentity Of(int id)
        {
            using var process = Process.GetProcessById(id);
            return new ProcessIdentity(id, process.StartTime);
        }

        /// <summary>The identity of the process <paramref name="id"/>, or null when no process holds the id
        /// (<see cref="ArgumentException"/>) or it ended while its start time was read (<see cref="InvalidOperationException"/>).
        /// The killer thread reads it: an exception there is unhandled and ends the test host (PB6828 review R2-1).</summary>
        internal static ProcessIdentity? TryOf(int id)
        {
            try { return Of(id); }
            catch (ArgumentException) { return null; }
            catch (InvalidOperationException) { return null; }
        }

        /// <summary>The process this identity names, or null when it has ended (its id free, or held by a process started since).</summary>
        internal Process? OpenIfRunning()
        {
            Process process;
            try { process = Process.GetProcessById(Id); }
            catch (ArgumentException) { return null; }                 // no process holds the id
            try
            {
                if (process.StartTime == StartTime) return process;
            }
            catch (Exception e) when (e is InvalidOperationException or Win32Exception) { /* it ended while it was read */ }
            process.Dispose();
            return null;
        }
    }

    public void Dispose()
    {
        if (_hung is { } hung)
        {
            using var running = hung.OpenIfRunning();
            try { running?.Kill(entireProcessTree: true); }
            catch (Exception e) when (e is InvalidOperationException or Win32Exception) { /* ended, as it should have */ }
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

    /// <summary>PB6828, the structural witness of the order: the command's end is read FIRST and the backlog SECOND, so a connection made before the end is seen is the notification.
    /// The witness forces the losing order: the server connects inside the first look at its end, which reports ended, so the connection exists from the instant the end is read and
    /// was absent from any backlog read before it. A wait that reads the backlog first and the end second (the order design 5.4.5 forbids) finds an empty backlog, then the end, and
    /// answers no notification: it fails here every time, and the wait as designed passes every time.</summary>
    [Fact]
    public void AConnectionMadeAsTheCommandsEndIsReadIsTheNotification()
    {
        using var listener = BindNotifySocket(out var endPoint);
        using var client = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        int looks = 0;
        using var notification = ServerActivation.AwaitNotification(listener, () =>
        {
            if (looks++ == 0) client.Connect(endPoint);                 // the server notifies and ends in the instant its end is read
            return true;
        }, CancellationToken.None);
        Assert.NotNull(notification);
        Assert.Equal(1, looks);                                         // the end was read once, and the connection taken after it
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
            int? id = null;
            while ((id = HungPid()) is null && !testEnded.IsCancellationRequested) Thread.Sleep(10);
            if (id is int pid) _hung = ProcessIdentity.TryOf(pid);     // it runs until the kill below; null if it is already gone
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
        Assert.True(_hung is not null, "the command's identity was not read (the kill came before it ran, or it had already ended): the test did not reach the wait it pins");
        using (var launched = _hung.Value.OpenIfRunning())
            Assert.True(launched is null || launched.WaitForExit(Guard), $"the launched command (process {_hung.Value.Id}) outlived the requestor's kill");
        _hung = null;                                                   // seen ended: Dispose has nothing of the test's to kill (PB6802)
    }

    /// <summary>The hang server's process id once its file holds one (written whole by a rename, read while that rename may hold it), else null.</summary>
    private int? HungPid()
    {
        try { return File.Exists(HungPidFile) && int.TryParse(File.ReadAllText(HungPidFile), out int id) ? id : null; }
        catch (IOException) { return null; }
    }

    /// <summary>PB6828 review R2-1: the killer thread's read of an identity never throws. No process holds the id <see cref="int.MaxValue"/> (Windows ids are multiples of
    /// four, Linux's are below pid_max), so <see cref="ProcessIdentity.TryOf"/> is null where <see cref="ProcessIdentity.Of"/> throws.</summary>
    [Fact]
    public void AnIdentityNoProcessHoldsIsNoneAndNeverThrows()
    {
        Assert.Throws<ArgumentException>(() => ProcessIdentity.Of(int.MaxValue));
        Assert.Null(ProcessIdentity.TryOf(int.MaxValue));
    }

    /// <summary>PB6802: an identity names its process only while that process runs. A process recorded with another start time (its id since given to a process started later)
    /// is not opened, so nothing is killed through it; the same id with its own start time is opened.</summary>
    [Fact]
    public void AProcessIdentityWhoseStartTimeDiffersNamesNoProcess()
    {
        var start = new ProcessStartInfo("dotnet");
        foreach (string argument in new[] { server.Dll, "hang", HungPidFile }) start.ArgumentList.Add(argument);
        using var hang = LiveProcess.StartExpecting(start, out string? said);   // disposed: killed with its tree and reaped
        Assert.Equal("hanging", said);
        var identity = ProcessIdentity.Of(hang.Id);

        using (var reused = (identity with { StartTime = identity.StartTime.AddTicks(1) }).OpenIfRunning())
            Assert.Null(reused);
        Assert.False(hang.HasExited);
        using (var same = identity.OpenIfRunning())
            Assert.Equal(hang.Id, Assert.IsType<Process>(same).Id);
    }
}
