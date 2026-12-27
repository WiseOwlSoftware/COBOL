// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Net;
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Runtime.Messaging;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ <see cref="SocketTransport"/> OVER REAL AF_UNIX SOCKETS (docs/rearchitecture/DESIGN-message-control.md §5.1, §5.4.1, §5.5, §9 S2b): each transport
/// stands for one run unit with its own run id under one socket directory of a fresh MCS identity. Nothing sleeps: a test waits on the signal the transport's pumps
/// raise, and the wait's limit only guards a hang. The protocol over these transports is <see cref="MessagingProtocolTests"/>' subject (over <see cref="InMemoryTransport"/>);
/// this class holds the medium to the same <see cref="IPeerTransport"/> contract, plus what only a socket has: the publication window, a kill, a refused connect.
/// </summary>
public sealed class SocketTransportTests : IDisposable
{
    /// <summary>Only ever the failure of a hang, and one harness unit: the transport's accept loops and pumps run on threads of their own, never the pool's, yet a fixed limit still measures the host
    /// (on a loaded host, cases that take a fraction of a second can take over a minute).</summary>
    private static readonly TimeSpan Guard = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);

    private readonly string _work = ScratchDirectory.Create("pb4742-");
    private readonly McsSocketDirectory _sockets;
    private readonly List<(SocketTransport Transport, ManualResetEventSlim Wake)> _made = [];

    /// <summary>Every fault the transports this test made reported (<see cref="SocketTransport.Fault"/>), in the order reported.</summary>
    private readonly ConcurrentQueue<(string Where, Exception Fault)> _faults = new();

    public SocketTransportTests()
    {
        string identity = McsDirectory.Resolve(_work).Identity;
        _sockets = McsSocketDirectory.Resolve(identity);
    }

    public void Dispose()
    {
        foreach (var (transport, wake) in _made)
        {
            transport.Dispose();
            wake.Dispose();
        }
        ScratchDirectory.Remove(_sockets.Path);
        ScratchDirectory.Remove(_work);
    }

    private (SocketTransport Transport, ManualResetEventSlim Wake, string RunId) Run(string? runId = null)
    {
        var wake = new ManualResetEventSlim(false);
        runId ??= McsSocketDirectory.NewRunId();
        var transport = Made(new SocketTransport(_sockets, runId, wake.Set), wake);
        return (transport, wake, runId);
    }

    /// <summary><paramref name="transport"/>, its faults recorded in <see cref="_faults"/> and disposed with the test.</summary>
    private SocketTransport Made(SocketTransport transport, ManualResetEventSlim wake)
    {
        transport.Fault = (where, fault) => _faults.Enqueue((where, fault));
        _made.Add((transport, wake));
        return transport;
    }

    /// <summary>The next event, waiting for a pump to post it; the failure of a hang, never a measurement.</summary>
    private static TransportEvent Next(SocketTransport transport, ManualResetEventSlim wake)
    {
        while (true)
        {
            wake.Reset();
            if (transport.TryTake(out var taken)) return taken;
            Assert.True(wake.Wait(Guard), "no event arrived");
        }
    }

    private static PeerEndpoint Server(string spelling, string runId) => new(PeerEndpointKind.Server, spelling, runId);

    private static PeerEndpoint Bell(string spelling, string runId) => new(PeerEndpointKind.Bell, spelling, runId);

    private string FileOf(string kind, string spelling, string runId) => Path.Combine(_sockets.Path, kind, spelling, runId);

    /// <summary>Every exception the fault rule sorts: a socket's end (quiet) or not (reported).</summary>
    public static TheoryData<Exception, bool> Caught => new()
    {
        { new IOException("reset"), false },
        { new SocketException((int)SocketError.ConnectionReset), false },
        { new ObjectDisposedException("stream"), false },
        { new OperationCanceledException(), false },
        { new InvalidDataException("frame"), false },
        { new InvalidCastException("fault"), true },
        { new OutOfMemoryException(), true },
        { new NotSupportedException(), true },
    };

    [Theory]
    [MemberData(nameof(Caught))]
    public void TheFaultRuleIsQuietOnASocketsEndAndNamesEverythingElse(Exception caught, bool reported)
    {
        // MessagingThreads.Sort is the one place every catch-all of the messaging runtime sorts what it caught (the pump's loop and its
        // drop of the stream, the accept and adoption arms, the bell read, each step of the messaging end), so this one table is the rule at every site.
        var faults = new List<(string Where, Exception Fault)>();
        MessagingThreads.Sort(caught, "a step", (where, fault) => faults.Add((where, fault)));
        if (reported) Assert.Equal(("a step", caught), Assert.Single(faults));
        else Assert.Empty(faults);
    }

    [Fact]
    public void ALinkDroppedWhileAnotherThreadWritesOrReadsItIsAnEndAndNeverAFault()
    {
        // The pump's thread drops a link while the run unit's thread writes on it, and the run unit closes one while the pump reads it. A write under
        // the drop answers false and a read ends quietly. The place in the call where the drop falls is the scheduler's, so the drop is made on many links.
        using var listener = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        var entry = new UnixDomainSocketEndPoint(Path.Combine(_sockets.Path, "drop"));
        listener.Bind(entry);
        listener.Listen();
        for (int round = 0; round < 400; round++)
        {
            var near = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
            near.Connect(entry);
            var written = new PeerLink(new PeerLinkId(1), near, _ => { }, (where, fault) => _faults.Enqueue((where, fault)));
            var read = new PeerLink(new PeerLinkId(2), listener.Accept(), _ => { }, (where, fault) => _faults.Enqueue((where, fault)));
            read.StartPump();
            using var writing = new ManualResetEventSlim(false);
            Exception? thrown = null;
            var writer = new Thread(() =>
            {
                try { while (written.Write(McsFrameKind.Offer, [1])) writing.Set(); }
                catch (Exception e) { thrown = e; writing.Set(); }
            }) { IsBackground = true };
            writer.Start();
            Assert.True(writing.Wait(Guard), "the writer never wrote");
            if (round % 2 == 0) { written.Abort(); read.Close(); }
            else { read.Close(); written.Abort(); }
            Assert.True(writer.Join(Guard), "the write never ended");
            Assert.Null(thrown);
        }
        Assert.Empty(_faults);
    }

    [Fact]
    public void APublishedListenerIsEnumeratedConnectedAndExchangesFramesBothWays()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("SRV", serverRun));
        Assert.True(File.Exists(FileOf("s", "SRV", serverRun)));
        Assert.Equal([serverRun], requestor.EnumerateServers("SRV"));

        var connected = requestor.Connect(Server("SRV", serverRun));
        Assert.Equal(ConnectOutcome.Connected, connected.Outcome);
        var accepted = Assert.IsType<LinkAccepted>(Next(server, serverWake));

        Assert.True(requestor.Write(connected.Link, McsFrameKind.Offer, [1, 2, 3]));
        var arrived = Assert.IsType<FrameReceived>(Next(server, serverWake));
        Assert.Equal(accepted.Link, arrived.Link);
        Assert.Equal(McsFrameKind.Offer, arrived.Kind);
        Assert.Equal(new byte[] { 1, 2, 3 }, arrived.Payload);

        Assert.True(server.Write(accepted.Link, McsFrameKind.Claim, []));
        var reply = Assert.IsType<FrameReceived>(Next(requestor, requestorWake));
        Assert.Equal(connected.Link, reply.Link);
        Assert.Equal(McsFrameKind.Claim, reply.Kind);
    }

    [Fact]
    public void FramesArriveInTheOrderTheyWereWrittenAndAWholeFrameIsOneEvent()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, _, _) = Run();
        server.Publish(Server("ORDER", serverRun));
        var link = requestor.Connect(Server("ORDER", serverRun)).Link;
        Next(server, serverWake);                          // LinkAccepted
        var big = new byte[300_000];
        big.AsSpan().Fill(7);
        Assert.True(requestor.Write(link, McsFrameKind.Offer, [1]));
        Assert.True(requestor.Write(link, McsFrameKind.Grant, big));
        Assert.True(requestor.Write(link, McsFrameKind.Withdraw, [2]));
        Assert.Equal(McsFrameKind.Offer, Assert.IsType<FrameReceived>(Next(server, serverWake)).Kind);
        var grant = Assert.IsType<FrameReceived>(Next(server, serverWake));
        Assert.Equal(McsFrameKind.Grant, grant.Kind);
        Assert.Equal(big, grant.Payload);
        Assert.Equal(McsFrameKind.Withdraw, Assert.IsType<FrameReceived>(Next(server, serverWake)).Kind);
    }

    [Fact]
    public void NoListenerIsVisibleUnderItsFinalNameBeforeItListens()
    {
        // design 5.4.1 "Publishing a listener": bound and listening at t/<r>, renamed into place after.
        var (server, _, serverRun) = Run();
        var (requestor, _, _) = Run();
        bool visibleInWindow = true;
        IReadOnlyList<string> enumeratedInWindow = ["x"];
        server.BetweenListenAndRename = endpoint =>
        {
            visibleInWindow = File.Exists(FileOf("s", endpoint.Spelling, endpoint.RunId));
            enumeratedInWindow = requestor.EnumerateServers(endpoint.Spelling);
        };
        server.Publish(Server("WINDOW", serverRun));
        Assert.False(visibleInWindow);
        Assert.Empty(enumeratedInWindow);
        Assert.Equal([serverRun], requestor.EnumerateServers("WINDOW"));
        Assert.False(File.Exists(Path.Combine(_sockets.Path, "t", serverRun)));     // the temporary name is gone
    }

    [Fact]
    public void PublishingAgainThrowsAndAFailedPublishLeavesNoTemporaryFile()
    {
        var (server, _, serverRun) = Run();
        server.Publish(Server("TWICE", serverRun));
        Assert.Throws<IOException>(() => server.Publish(Server("TWICE", serverRun)));
        Assert.Throws<ArgumentException>(() => server.Publish(Server("TWICE", "someoneelse")));
        Assert.Equal([serverRun], server.EnumerateServers("TWICE"));
    }

    [Fact]
    public void AKilledServersFileIsRefusedOnceAndDeletedByTheRefusal()
    {
        var (server, _, serverRun) = Run();
        var (requestor, _, _) = Run();
        server.Publish(Server("KILLED", serverRun));
        server.Abort();
        Assert.True(File.Exists(FileOf("s", "KILLED", serverRun)));                 // a kill leaves the file behind
        Assert.Equal([serverRun], requestor.EnumerateServers("KILLED"));

        var refused = requestor.Connect(Server("KILLED", serverRun));
        Assert.Equal(ConnectOutcome.Refused, refused.Outcome);
        Assert.False(File.Exists(FileOf("s", "KILLED", serverRun)));                 // the refusal rule deleted it
        Assert.Empty(requestor.EnumerateServers("KILLED"));
        Assert.Equal(ConnectOutcome.Refused, requestor.Connect(Server("KILLED", serverRun)).Outcome);   // a file already gone is skipped
    }

    [Fact]
    public void AConnectToAnEntryThatNeverExistedIsRefused()
    {
        var (requestor, _, _) = Run();
        Assert.Equal(ConnectOutcome.Refused, requestor.Connect(Server("NOBODY", "0000000000000000")).Outcome);
        Assert.Empty(requestor.EnumerateServers("NOBODY"));
    }

    [Fact]
    public void AKilledPartnerEndsTheOtherEndsLinkAndNothingElse()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("KILL", serverRun));
        var link = requestor.Connect(Server("KILL", serverRun)).Link;
        Next(server, serverWake);
        server.Abort();
        Assert.Equal(link, Assert.IsType<LinkLost>(Next(requestor, requestorWake)).Link);
        Assert.False(requestor.TryTake(out _));
        Assert.False(requestor.Write(link, McsFrameKind.Offer, [1]));                // a write to an ended link is false, not an exception
        Assert.Throws<ObjectDisposedException>(() => server.EnumerateServers("KILL")); // a killed transport takes no further call
    }

    /// <summary>The connection <paramref name="listener"/> accepts; one that never arrives is the failure of the guard, not a hang.</summary>
    internal static Socket Accepted(Socket listener) => listener.AcceptAsync().WaitAsync(Guard).GetAwaiter().GetResult();

    /// <summary>Holds every thread the pool has and as many as it would add for a while, the way a run unit's own blocking work (or a neighbouring test's) can:
    /// the transport's accepts and pumps must not wait on the pool. Setting the event releases them; it is never disposed, because a blocker
    /// that starts late still waits on it, and a set event holds no handle.</summary>
    internal static ManualResetEventSlim BlockEveryPoolThread()
    {
        var release = new ManualResetEventSlim();
        // child-budget-exempt: thread-pool blockers that starve the pool by construction, no child process.
        int blockers = Environment.ProcessorCount * 8 + 16;
        for (int i = 0; i < blockers; i++) ThreadPool.UnsafeQueueUserWorkItem(static state => ((ManualResetEventSlim)state!).Wait(), release, preferLocal: false);
        return release;
    }

    [Fact]
    public void AKilledPartnersEndReachesTheOtherEndWhileEveryThreadPoolThreadIsBlockedElsewhere()
    {
        // The end of a killed partner's link must never wait on a receive the OS can leave pending, nor on a pool thread to complete one.
        // The pump polls and reads only what the socket holds, on its own thread, so the end is posted with every pool thread held.
        var (server, serverWake, serverRun) = Run();
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("STARVE", serverRun));
        var link = requestor.Connect(Server("STARVE", serverRun)).Link;
        Assert.IsType<LinkAccepted>(Next(server, serverWake));
        var release = BlockEveryPoolThread();
        try
        {
            server.Abort();
            Assert.Equal(link, Assert.IsType<LinkLost>(Next(requestor, requestorWake)).Link);
        }
        finally
        {
            release.Set();
        }
    }

    [Fact]
    public void AFrameThatArrivesInPiecesIsOneWholeEvent()
    {
        // The pump reads at most what the socket holds, so a frame whose header and payload arrive in pieces is assembled across reads and posted whole.
        string path = FileOf("s", "RAW", "0123456789abcdef");
        SocketTransport.CreateDirectory(Path.GetDirectoryName(path)!);
        using var listener = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        listener.Bind(new UnixDomainSocketEndPoint(path));
        listener.Listen(1);
        var (requestor, requestorWake, _) = Run();
        var link = requestor.Connect(Server("RAW", "0123456789abcdef")).Link;
        using var raw = Accepted(listener);
        byte[] frame = McsFrame.Encode(McsFrameKind.Offer, [7, 8, 9]);
        raw.Send(frame.AsSpan(0, 3));
        raw.Send(frame.AsSpan(3, 3));
        raw.Send(frame.AsSpan(6));
        var arrived = Assert.IsType<FrameReceived>(Next(requestor, requestorWake));
        Assert.Equal(link, arrived.Link);
        Assert.Equal(McsFrameKind.Offer, arrived.Kind);
        Assert.Equal(new byte[] { 7, 8, 9 }, arrived.Payload);
    }

    [Fact]
    public void AGracefulCloseEndsTheOtherEndAndPostsNothingToTheCloser()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("CLOSE", serverRun));
        var link = requestor.Connect(Server("CLOSE", serverRun)).Link;
        var accepted = Assert.IsType<LinkAccepted>(Next(server, serverWake));
        Assert.True(requestor.Write(link, McsFrameKind.Offer, [9]));
        requestor.Close(link);
        requestor.Close(link);                                                        // closing an ended link is skipped
        Assert.Equal(McsFrameKind.Offer, Assert.IsType<FrameReceived>(Next(server, serverWake)).Kind);   // what was written before the close arrives
        Assert.Equal(accepted.Link, Assert.IsType<LinkLost>(Next(server, serverWake)).Link);
        Assert.False(requestor.TryTake(out _));
        Assert.False(requestor.Write(link, McsFrameKind.Offer, [9]));
    }

    [Fact]
    public void ALinkThatCarriesAMalformedFrameIsClosedAndLost()
    {
        var (server, serverWake, serverRun) = Run();
        server.Publish(Server("BAD", serverRun));
        using var raw = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        raw.Connect(new UnixDomainSocketEndPoint(FileOf("s", "BAD", serverRun)));
        var accepted = Assert.IsType<LinkAccepted>(Next(server, serverWake));
        raw.Send([0, 0, 0, 0, 200]);                                                  // a kind byte no build knows
        Assert.Equal(accepted.Link, Assert.IsType<LinkLost>(Next(server, serverWake)).Link);
        Assert.Empty(_faults);                                                        // a frame that does not decode is a link's end, not a fault
    }

    [Fact]
    public void ALinkWhoseAnnouncedLengthCannotBeAllocatedIsLostNotLeftWaiting()
    {
        var (server, serverWake, serverRun) = Run();
        server.Publish(Server("HUGE", serverRun));
        using var raw = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        raw.Connect(new UnixDomainSocketEndPoint(FileOf("s", "HUGE", serverRun)));
        var accepted = Assert.IsType<LinkAccepted>(Next(server, serverWake));
        raw.Send([0xF0, 0xFF, 0xFF, 0x7F, (byte)McsFrameKind.Offer]);                 // below the 2^31 guard, above Array.MaxLength: new byte[length] throws OutOfMemoryException
        Assert.Equal(accepted.Link, Assert.IsType<LinkLost>(Next(server, serverWake)).Link);
        // No socket's end: the pump names it before it posts the end.
        var (where, fault) = Assert.Single(_faults);
        Assert.Equal($"messaging link {accepted.Link.Value}", where);
        Assert.IsType<OutOfMemoryException>(fault);
    }

    [Fact]
    public void AnExceptionInALinksPumpThatIsNoSocketsEndIsReportedAndTheLinkStillEnds()
    {
        // the pump's catch-all does not discard an exception, since a fault there would then leave no trace. The
        // wake throwing from the second post on stands for any such fault: once in the pump's loop (its catch), once as the link's end is posted (the thread's own guard).
        var serverWake = new ManualResetEventSlim(false);                              // disposed with the transport (Made)
        int posts = 0;
        string serverRun = McsSocketDirectory.NewRunId();
        var server = Made(new SocketTransport(_sockets, serverRun, () =>
        {
            serverWake.Set();
            if (Interlocked.Increment(ref posts) >= 2) throw new InvalidCastException("a fault that is no socket's end");
        }), serverWake);
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("FAULT", serverRun));
        var connected = requestor.Connect(Server("FAULT", serverRun));
        var accepted = Assert.IsType<LinkAccepted>(Next(server, serverWake));
        Assert.True(requestor.Write(connected.Link, McsFrameKind.Offer, [1]));
        Assert.IsType<FrameReceived>(Next(server, serverWake));
        Assert.Equal(accepted.Link, Assert.IsType<LinkLost>(Next(server, serverWake)).Link);
        Assert.Equal(connected.Link, Assert.IsType<LinkLost>(Next(requestor, requestorWake)).Link);   // the faulted link is closed, so its peer sees the end
        Assert.True(SpinWait.SpinUntil(() => _faults.Count == 2, Guard), $"{_faults.Count} faults reported, expected 2");
        Assert.All(_faults, reported =>
        {
            Assert.Equal($"messaging link {accepted.Link.Value}", reported.Where);
            Assert.IsType<InvalidCastException>(reported.Fault);
        });
    }

    [Fact]
    public void DisposeClosesLinksUnpublishesAndDeletesTheFiles()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, requestorWake, _) = Run();
        server.Publish(Server("END", serverRun));
        server.Publish(Bell("END", serverRun));
        var link = requestor.Connect(Server("END", serverRun)).Link;
        Next(server, serverWake);
        server.Dispose();
        Assert.Equal(link, Assert.IsType<LinkLost>(Next(requestor, requestorWake)).Link);
        Assert.False(File.Exists(FileOf("s", "END", serverRun)));
        Assert.False(File.Exists(FileOf("p", "END", serverRun)));
        Assert.Empty(requestor.EnumerateServers("END"));
    }

    [Fact]
    public void UnpublishDeletesTheFileAndSkipsAnEndpointNotPublished()
    {
        var (server, _, serverRun) = Run();
        var endpoint = Server("UNPUB", serverRun);
        server.Unpublish(endpoint);                                                   // not published: skipped
        server.Publish(endpoint);
        server.Unpublish(endpoint);
        Assert.False(File.Exists(FileOf("s", "UNPUB", serverRun)));
        server.Publish(endpoint);                                                     // and it can be published again
        Assert.True(File.Exists(FileOf("s", "UNPUB", serverRun)));
    }

    /// <summary>An accept that fails with <paramref name="failure"/> once and then is <paramref name="accept"/>, the transport's own (which waits on no pool thread).</summary>
    private static Func<Socket, CancellationToken, ValueTask<Socket>> FailsOnce(SocketError failure, Action failed, Func<Socket, CancellationToken, ValueTask<Socket>> accept)
    {
        int calls = 0;
        return (socket, token) =>
        {
            if (Interlocked.Increment(ref calls) != 1) return accept(socket, token);
            failed();
            throw new SocketException((int)failure);
        };
    }

    [Fact]
    public void AnAcceptFailureThatIsNotTheListenerClosingLeavesTheServerAcceptingAndTheBellRinging()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, _, _) = Run();
        using var serverFailed = new ManualResetEventSlim(false);
        server.AcceptSocketAsync = FailsOnce(SocketError.TooManyOpenSockets, serverFailed.Set, server.AcceptSocketAsync);
        server.Publish(Server("FAIL", serverRun));
        Assert.True(serverFailed.Wait(Guard), "the accept never failed");
        Assert.Equal(ConnectOutcome.Connected, requestor.Connect(Server("FAIL", serverRun)).Outcome);
        Assert.IsType<LinkAccepted>(Next(server, serverWake));

        var (bell, bellWake, bellRun) = Run();
        using var bellFailed = new ManualResetEventSlim(false);
        bell.AcceptSocketAsync = FailsOnce(SocketError.ConnectionAborted, bellFailed.Set, bell.AcceptSocketAsync);
        bell.Publish(Bell("RINGS", bellRun));
        Assert.True(bellFailed.Wait(Guard), "the accept never failed");
        requestor.RingBells("RINGS");
        Assert.Equal("RINGS", Assert.IsType<BellRung>(Next(bell, bellWake)).Spelling);
        Assert.Empty(_faults);                                                        // an accept the OS fails is a socket's end, not a fault
    }

    [Fact]
    public void AnAcceptFailureOfAnyTypeLeavesTheServerAccepting()
    {
        // the accept loop caught a named few exception types; any other left its thread unhandled, and the CLR aborts the whole process for that (134 on Linux).
        var (server, serverWake, serverRun) = Run();
        var (requestor, _, _) = Run();
        using var failed = new ManualResetEventSlim(false);
        var accept = server.AcceptSocketAsync;
        int calls = 0;
        server.AcceptSocketAsync = (socket, token) =>
        {
            if (Interlocked.Increment(ref calls) != 1) return accept(socket, token);
            failed.Set();
            throw new NotSupportedException("an accept failure of a type the loop did not name");
        };
        server.Publish(Server("ANYFAIL", serverRun));
        Assert.True(failed.Wait(Guard), "the accept never failed");
        Assert.Equal(ConnectOutcome.Connected, requestor.Connect(Server("ANYFAIL", serverRun)).Outcome);
        Assert.IsType<LinkAccepted>(Next(server, serverWake));
        // caught, and named, since it is no socket's end.
        var (where, fault) = Assert.Single(_faults);
        Assert.StartsWith("messaging accept ", where);
        Assert.IsType<NotSupportedException>(fault);
    }

    /// <summary>An accept that delivers a socket nothing can adopt (it is not connected, so a stream over it is an <see cref="IOException"/>) once and then is
    /// <paramref name="accept"/>, the transport's own.</summary>
    private static Func<Socket, CancellationToken, ValueTask<Socket>> DeliversAnUnadoptableSocketOnce(Func<Socket, CancellationToken, ValueTask<Socket>> accept, Action delivered,
        Action<Socket>? deliveredSocket = null)
    {
        int calls = 0;
        return (socket, token) =>
        {
            if (Interlocked.Increment(ref calls) != 1) return accept(socket, token);
            var unadoptable = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
            deliveredSocket?.Invoke(unadoptable);
            delivered();
            return ValueTask.FromResult(unadoptable);
        };
    }

    /// <summary>A failure in the step after an accept closes that connection's socket, is reported, and leaves the loop accepting.</summary>
    [Fact]
    public void AConnectionWhoseAdoptionFailsIsClosedAndTheNextOneIsAccepted()
    {
        var wake = new ManualResetEventSlim(false);
        string run = McsSocketDirectory.NewRunId();
        int wakes = 0;
        var server = Made(new SocketTransport(_sockets, run, () =>
        {
            if (Interlocked.Increment(ref wakes) == 1) throw new NotSupportedException("the first wake fails");
            wake.Set();
        }), wake);
        var accepted = new System.Collections.Concurrent.ConcurrentQueue<Socket>();
        var accept = server.AcceptSocketAsync;
        server.AcceptSocketAsync = async (listener, stop) =>
        {
            var socket = await accept(listener, stop);
            accepted.Enqueue(socket);
            return socket;
        };
        server.Publish(Server("ADOPTF", run));
        Assert.Equal(ConnectOutcome.Connected, Run().Transport.Connect(Server("ADOPTF", run)).Outcome);
        Assert.Equal(ConnectOutcome.Connected, Run().Transport.Connect(Server("ADOPTF", run)).Outcome);
        Assert.IsType<LinkAccepted>(Next(server, wake));
        Assert.IsType<LinkAccepted>(Next(server, wake));
        Assert.True(accepted.TryPeek(out var first) && first.SafeHandle.IsClosed, "the socket of the failed adoption was not closed before the next accept");
        Assert.True(_faults.TryDequeue(out var fault));
        Assert.StartsWith("messaging adoption ", fault.Item1);
        Assert.IsType<NotSupportedException>(fault.Item2);
    }

    [Fact]
    public void AnAcceptedSocketThatCannotBeAdoptedIsClosedAndLeavesTheServerAcceptingAndTheBellRinging()
    {
        // an exception from the step after the accept ended the accept loop silently, so a requestor's connect still queued in the
        // backlog (the OS accepts it for a listening socket) was never answered and its SEND waited for the server's Hello for good.
        var (server, serverWake, serverRun) = Run();
        var (requestor, _, _) = Run();
        using var serverDelivered = new ManualResetEventSlim(false);
        server.AcceptSocketAsync = DeliversAnUnadoptableSocketOnce(server.AcceptSocketAsync, serverDelivered.Set);
        server.Publish(Server("ADOPT", serverRun));
        Assert.True(serverDelivered.Wait(Guard), "the accept never delivered");
        Assert.Equal(ConnectOutcome.Connected, requestor.Connect(Server("ADOPT", serverRun)).Outcome);
        Assert.IsType<LinkAccepted>(Next(server, serverWake));

        var (bell, bellWake, bellRun) = Run();
        using var bellDelivered = new ManualResetEventSlim(false);
        Socket? bellSocket = null;
        bell.AcceptSocketAsync = DeliversAnUnadoptableSocketOnce(bell.AcceptSocketAsync, bellDelivered.Set, socket => bellSocket = socket);
        bell.Publish(Bell("ADOPTS", bellRun));
        Assert.True(bellDelivered.Wait(Guard), "the accept never delivered");
        requestor.RingBells("ADOPTS");
        Assert.Equal("ADOPTS", Assert.IsType<BellRung>(Next(bell, bellWake)).Spelling);
        // on the bell arm the unadoptable socket faults ReadRingAsync, not the accept loop; it must be closed there (its handle released), not left to a finalizer.
        Assert.True(SpinWait.SpinUntil(() => bellSocket!.SafeHandle.IsClosed, Guard), "the unadoptable bell socket was never closed");
    }

    /// <summary>Fills <paramref name="endPoint"/>'s backlog with raw connects nothing accepts, until the OS answers that it is full.</summary>
    private static void FillBacklog(EndPoint endPoint, List<Socket> held)
    {
        for (int i = 0; i < 4096; i++)
        {
            var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
            held.Add(socket);
            socket.Blocking = false;
            try { socket.Connect(endPoint); }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.WouldBlock or SocketError.InProgress)
            {
                if (!socket.Poll(50_000, SelectMode.SelectWrite)) return;
                try { socket.Send(ReadOnlySpan<byte>.Empty, SocketFlags.None); }
                catch (SocketException) { return; }
            }
            catch (SocketException) { return; }
        }
        Assert.Fail("the backlog never filled");
    }

    /// <summary>An accept that never answers: the listener's backlog fills and stays full, as a stopped or hung server's does.</summary>
    private static Func<Socket, CancellationToken, ValueTask<Socket>> NeverAccepts(CancellationToken release) =>
        async (_, token) =>
        {
            using var both = CancellationTokenSource.CreateLinkedTokenSource(token, release);
            await Task.Delay(Timeout.Infinite, both.Token);
            throw new InvalidOperationException("unreachable");
        };

    [Fact]
    public void AConnectToAListenerWhoseBacklogIsFullThrowsWithinTheBoundInsteadOfHanging()
    {
        // the connect had no bound, so a listener that is stopped, suspended or hung (its backlog full, nothing accepting) held the requestor's thread for ever.
        var (server, _, serverRun) = Run();
        var (requestor, _, _) = Run();
        using var release = new CancellationTokenSource();
        server.AcceptSocketAsync = NeverAccepts(release.Token);
        server.Publish(Server("FULL", serverRun));
        var held = new List<Socket>();
        try
        {
            FillBacklog(McsSocketDirectory.EndPointOf(FileOf("s", "FULL", serverRun)), held);
            requestor.ConnectBound = TimeSpan.FromMilliseconds(400);
            var thrown = Assert.Throws<IOException>(() => requestor.Connect(Server("FULL", serverRun)));
            Assert.Contains("did not take the connection", thrown.Message);
            // Each retry costs at least one 50 ms slice, so a 400 ms bound issues about 8 connects. Linux answers a full AF_UNIX backlog EAGAIN
            // and then reports the unconnected socket writable at once, and a loop that spins (about 190 000 connects a second) until a writable answer that finds no
            // connection waits out its slice. The ceiling is twice the slice count: a slow host only lowers the count, so this is no time limit.
            Assert.InRange(requestor.ConnectsIssued, 1, 2 * (400 / 50) + 2);
        }
        finally
        {
            release.Cancel();
            foreach (var socket in held) socket.Dispose();
        }
    }

    [Fact]
    public async Task AConnectThatIsWaitingEndsWhenTheTransportIsAborted()
    {
        // the run unit's kill is seen between the connect's slices, not after its bound.
        var (server, _, serverRun) = Run();
        var (requestor, _, _) = Run();
        using var release = new CancellationTokenSource();
        server.AcceptSocketAsync = NeverAccepts(release.Token);
        server.Publish(Server("KILL", serverRun));
        var held = new List<Socket>();
        try
        {
            FillBacklog(McsSocketDirectory.EndPointOf(FileOf("s", "KILL", serverRun)), held);
            requestor.ConnectBound = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs * 4);
            using var started = new ManualResetEventSlim(false);
            var connecting = Task.Factory.StartNew(() => Record.Exception(() => { started.Set(); requestor.Connect(Server("KILL", serverRun)); }), TaskCreationOptions.LongRunning);   // a thread of its own: the connect under test must not wait on the pool
            Assert.True(started.Wait(Guard));
            var slicesPass = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs / 100);                                   // a few connect slices pass before the kill, so it lands inside the wait
            await Task.Delay(slicesPass);
            requestor.Abort();
            Assert.Same(connecting, await Task.WhenAny(connecting, Task.Delay(Guard)));
            Assert.IsType<ObjectDisposedException>(await connecting);
        }
        finally
        {
            release.Cancel();
            foreach (var socket in held) socket.Dispose();
        }
    }

    [Fact]
    public async Task AnAcceptThatArrivesAfterTheTransportEndedIsClosedAtOnceAndMakesNoLink()
    {
        string raw = Path.Combine(_sockets.Path, "t", "raw");
        Directory.CreateDirectory(Path.GetDirectoryName(raw)!);
        using var rawListener = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        rawListener.Bind(McsSocketDirectory.EndPointOf(raw));
        rawListener.Listen(1);
        using var client = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        await client.ConnectAsync(McsSocketDirectory.EndPointOf(raw));
        var late = await rawListener.AcceptAsync();                                   // the connection an accept had already won when the transport ended

        var (server, serverWake, serverRun) = Run();
        var entered = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        var release = new TaskCompletionSource(TaskCreationOptions.RunContinuationsAsynchronously);
        server.AcceptSocketAsync = async (_, _) =>
        {
            entered.TrySetResult();
            await release.Task;                                                       // past the await only once Dispose has ended the listener
            return late;
        };
        server.Publish(Server("LATE", serverRun));
        await entered.Task.WaitAsync(Guard);
        server.Dispose();
        release.SetResult();

        using var guard = new CancellationTokenSource(Guard);
        Assert.Equal(0, await client.ReceiveAsync(new byte[1], SocketFlags.None, guard.Token));   // end-of-stream: the accepted socket was closed
        Assert.False(server.TryTake(out _));                                          // no LinkAccepted for it
    }

    [Fact]
    public void ARingReachesEveryOtherRunUnitsBellAndOnlyThatSpellingsBells()
    {
        var (ringer, _, ringerRun) = Run();
        var (first, firstWake, firstRun) = Run();
        var (second, secondWake, secondRun) = Run();
        var (other, otherWake, otherRun) = Run();
        first.Publish(Bell("RING", firstRun));
        second.Publish(Bell("RING", secondRun));
        other.Publish(Bell("OTHER", otherRun));
        ringer.Publish(Bell("RING", ringerRun));
        ringer.RingBells("RING");
        Assert.Equal("RING", Assert.IsType<BellRung>(Next(first, firstWake)).Spelling);
        Assert.Equal("RING", Assert.IsType<BellRung>(Next(second, secondWake)).Spelling);
        Assert.False(ringer.TryTake(out _));                                          // a ringer does not wake its own bell
        ringer.RingBells("OTHER");
        Assert.Equal("OTHER", Assert.IsType<BellRung>(Next(other, otherWake)).Spelling);
        Assert.False(first.TryTake(out _));
    }

    [Fact]
    public void ADeadBellIsRefusedAndItsFileDeletedWhileTheLiveOnesStillRing()
    {
        var (ringer, _, _) = Run();
        var (live, liveWake, liveRun) = Run();
        var (dead, _, deadRun) = Run();
        live.Publish(Bell("DEADBELL", liveRun));
        dead.Publish(Bell("DEADBELL", deadRun));
        dead.Abort();
        ringer.RingBells("DEADBELL");
        Assert.IsType<BellRung>(Next(live, liveWake));
        Assert.False(File.Exists(FileOf("p", "DEADBELL", deadRun)));
        Assert.True(File.Exists(FileOf("p", "DEADBELL", liveRun)));
    }

    [Fact]
    public void ARingToNoBellsIsHarmless()
    {
        var (ringer, _, _) = Run();
        ringer.RingBells("NOBELLS");
    }

    [Fact]
    public void ABellConnectionThatDoesNotRingRingsNothing()
    {
        var (bell, bellWake, bellRun) = Run();
        var (ringer, _, _) = Run();
        bell.Publish(Bell("QUIET", bellRun));
        using (var raw = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified))
        {
            raw.Connect(new UnixDomainSocketEndPoint(FileOf("p", "QUIET", bellRun)));
            raw.Send(McsFrame.Encode(McsFrameKind.Offer, [1]));                       // a frame that is not a Ring
        }
        ringer.RingBells("QUIET");                                                    // a real ring after it still arrives
        Assert.IsType<BellRung>(Next(bell, bellWake));
        Assert.False(bell.TryTake(out _));
        Assert.Empty(_faults);
    }

    [Fact]
    public void ANotifyConnectsToTheListenerAndAClosedOneIsAnIoFailure()
    {
        string path = Path.Combine(_sockets.Path, "n-test");
        using var listener = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        listener.Bind(new UnixDomainSocketEndPoint(path));
        listener.Listen(1);
        var (notifier, _, _) = Run();
        notifier.Notify(path);
        using var accepted = Accepted(listener);                                      // the connection arrived
        listener.Dispose();
        File.Delete(path);
        Assert.Throws<IOException>(() => notifier.Notify(path));
    }

    [Fact]
    public void APathNoAfUnixSocketCanHoldIsAnIoFailureOnEveryPathAndLeavesNothingBehind()
    {
        var (transport, _, runId) = Run();
        string tooLong = new('n', McsSocketDirectory.MaxPathBytes);                   // too long under any <S>, whatever this host's temp path is
        int room = McsSocketDirectory.MaxPathBytes - System.Text.Encoding.UTF8.GetByteCount(_sockets.Path);

        Assert.Contains("AF_UNIX", Assert.Throws<IOException>(() => transport.Notify(Path.Combine(_sockets.Path, tooLong))).Message);
        Assert.Contains("AF_UNIX", Assert.Throws<IOException>(() => transport.Notify("")).Message);
        Assert.Contains("AF_UNIX", Assert.Throws<IOException>(() => transport.Notify("a\0b")).Message);
        Assert.Contains("AF_UNIX", Assert.Throws<IOException>(() => transport.Connect(Server(tooLong, runId))).Message);
        Assert.Contains("AF_UNIX", Assert.Throws<IOException>(() => transport.Publish(Server(tooLong, runId))).Message);
        Assert.False(Directory.Exists(Path.Combine(_sockets.Path, "s")));             // refused before anything was made
        Assert.False(Directory.Exists(Path.Combine(_sockets.Path, "t")));

        // At the limit the path reaches the socket: nobody listens there, so the answer is the refusal.
        Assert.Contains("refused", Assert.Throws<IOException>(() => transport.Notify(_sockets.Path + new string('n', room))).Message);

        // A ring decides nothing (design 5.4.1): an entry too long to reach under p/ costs that one ring.
        Directory.CreateDirectory(Path.Combine(_sockets.Path, "p", "RING"));
        File.WriteAllText(Path.Combine(_sockets.Path, "p", "RING", tooLong), "");
        transport.RingBells("RING");

        // The refusals left the transport whole.
        transport.Publish(Server("WHOLE", runId));
        Assert.True(File.Exists(FileOf("s", "WHOLE", runId)));
    }

    [Fact]
    public void ATransportUnderALongTempRootRefusesEveryPathAndCreatesNothing()
    {
        string longRoot = Path.Combine(_work, new string('t', McsSocketDirectory.MaxPathBytes)) + Path.DirectorySeparatorChar;     // a host whose temp path is long
        string runId = McsSocketDirectory.NewRunId();
        using var transport = new SocketTransport(McsSocketDirectory.Under(longRoot), runId, () => { });
        Assert.Throws<IOException>(() => transport.Publish(Server("SRV", runId)));
        Assert.Throws<IOException>(() => transport.Publish(Bell("SRV", runId)));
        Assert.Throws<IOException>(() => transport.Connect(Server("SRV", runId)));
        Assert.Empty(transport.EnumerateServers("SRV"));
        transport.RingBells("SRV");
        Assert.False(Directory.Exists(longRoot));
    }

    [Theory]
    [InlineData(new byte[] { })]                                         // the stream ends between frames: null, not an error
    [InlineData(new byte[] { 3, 0, 0, 0, 3, 1, 2, 3 })]                  // an Offer with three payload bytes
    [InlineData(new byte[] { 0, 0, 0, 0, 1 })]                           // a Ring
    [InlineData(new byte[] { 2, 0, 0 })]                                 // a header cut short
    [InlineData(new byte[] { 3, 0, 0, 0, 3, 1 })]                        // a payload cut short
    [InlineData(new byte[] { 0, 0, 0, 0, 200 })]                         // a kind no build knows
    [InlineData(new byte[] { 1, 0, 0, 0, 1, 9 })]                        // a Ring with a payload
    [InlineData(new byte[] { 0, 0, 0, 128, 3 })]                         // a length at the 2^31 guard
    public void TheReadThroughADelegateThatTakesOneByteAtATimeAnswersWhatTheStreamReadAnswers(byte[] bytes)
    {
        (McsFrameKind Kind, byte[] Payload)? sync = null, split = null;
        Exception? syncFailure = null, splitFailure = null;
        try { sync = McsFrame.Read(new MemoryStream(bytes)); }
        catch (InvalidDataException e) { syncFailure = e; }
        var stream = new MemoryStream(bytes);
        try { split = McsFrame.Read(buffer => stream.Read(buffer.Span[..Math.Min(1, buffer.Length)])); }
        catch (InvalidDataException e) { splitFailure = e; }
        Assert.Equal(syncFailure is null, splitFailure is null);
        Assert.Equal(sync?.Kind, split?.Kind);
        Assert.Equal(sync?.Payload, split?.Payload);
        if (syncFailure is not null) Assert.Equal(syncFailure.Message, splitFailure!.Message);
    }

    [Fact]
    public void ManyLinksOnOneListenerKeepTheirFramesApart()
    {
        var (server, serverWake, serverRun) = Run();
        var (requestor, _, _) = Run();
        server.Publish(Server("MANY", serverRun));
        var links = Enumerable.Range(0, 5).Select(_ => requestor.Connect(Server("MANY", serverRun)).Link).ToList();
        var accepted = Enumerable.Range(0, 5).Select(_ => Assert.IsType<LinkAccepted>(Next(server, serverWake)).Link).ToList();
        for (int i = 0; i < links.Count; i++) Assert.True(requestor.Write(links[i], McsFrameKind.Offer, [(byte)i]));
        var seen = new Dictionary<PeerLinkId, byte>();
        for (int i = 0; i < links.Count; i++)
        {
            var frame = Assert.IsType<FrameReceived>(Next(server, serverWake));
            seen[frame.Link] = frame.Payload[0];
        }
        Assert.Equal(links.Count, seen.Count);
        Assert.All(accepted, a => Assert.Contains(a, seen.Keys));
        Assert.Equal(Enumerable.Range(0, 5).Select(i => (byte)i).Order(), seen.Values.Order());
    }
}
