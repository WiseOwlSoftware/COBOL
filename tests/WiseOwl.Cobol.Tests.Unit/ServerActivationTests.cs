// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SERVER'S ACTIVATION OVER A STARVED THREAD POOL (kb/Work PB6793; docs/rearchitecture/DESIGN-message-control.md §5.4.5 and §5.5). The activation's waits (the notify
/// socket's accept, the command's end, its pipes) run on threads of their own, so a run unit's blocking work that holds every pool thread delays the start by nothing.
/// The started command is a file-based <c>dotnet</c> program (python's socket module has no AF_UNIX on every host): it connects to <c>WISEOWL_COBOL_MCS_NOTIFY</c> (the server's notification) or ends without it.
/// </summary>
[Trait("Host", "ReFS")]
public sealed class ServerActivationTests : IDisposable
{
    private static readonly TimeSpan Guard = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);

    private const string Notify = """
        using System.Net.Sockets;
        var s = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        s.Connect(new UnixDomainSocketEndPoint(Environment.GetEnvironmentVariable("WISEOWL_COBOL_MCS_NOTIFY")!));
        Console.WriteLine("started");
        """;

    private readonly string _work = ScratchDirectory.Create("pb6793-");

    public void Dispose()
    {
        ScratchDirectory.Remove(McsSocketDirectory.Resolve(McsDirectory.Resolve(_work).Identity).Path);
        ScratchDirectory.Remove(_work);
    }

    /// <summary>Launches the program <paramref name="source"/> as server SERVED while every pool thread is blocked elsewhere (the caller is on a thread of its own, never one of the pool's).</summary>
    private ActivationEnded LaunchWhilePoolIsStarved(string source)
    {
        string program = Path.Combine(_work, "server.cs");
        File.WriteAllText(program, source);
        var release = new ManualResetEventSlim();                       // never disposed: a blocker that starts late still waits on it, and a set event holds no handle
        int blockers = Environment.ProcessorCount * 8 + 16;
        for (int i = 0; i < blockers; i++) ThreadPool.UnsafeQueueUserWorkItem(static state => ((ManualResetEventSlim)state!).Wait(), release, preferLocal: false);
        try
        {
            var mcs = McsDirectory.Resolve(_work);
            var sockets = McsSocketDirectory.Resolve(mcs.Identity);
            using var stop = new CancellationTokenSource(Guard);
            return Task.Factory.StartNew(() =>
            {
                var ended = ServerActivation.Launch(sockets, mcs.Path, McsSocketDirectory.NewRunId(), McsServerName.Normalize("SERVED"), ["dotnet", program], stop.Token, out var process, out var drained);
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
        var ended = LaunchWhilePoolIsStarved(Notify);
        Assert.True(ended.Succeeded, ended.Detail);
    }

    [Fact]
    public void ACommandThatEndsBeforeItsNotificationIsAFailedStartWithItsExitCodeWhileEveryThreadPoolThreadIsBlockedElsewhere()
    {
        var ended = LaunchWhilePoolIsStarved("return 3;");
        Assert.False(ended.Succeeded);
        Assert.Contains("exit code 3", ended.Detail);
    }

    [Fact]
    public void ACommandThatNotifiesAndEndsAtOnceStillCountsAsStarted()
    {
        var ended = LaunchWhilePoolIsStarved(Notify + "\nreturn 0;");
        Assert.True(ended.Succeeded, ended.Detail);
    }
}
