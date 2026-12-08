// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Diagnostics;
using System.Net;
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ <see cref="IPeerTransport"/> OVER AF_UNIX STREAM SOCKETS AND THE SOCKET DIRECTORY (docs/rearchitecture/DESIGN-message-control.md §5.1, §5.4.1, §5.5, §9 S2b).
/// A run unit's endpoints are files under <c>&lt;S&gt;</c>: a server's listener <c>s/&lt;N&gt;/&lt;r&gt;</c> and a requestor's pending bell <c>p/&lt;N&gt;/&lt;r&gt;</c>.
/// <para><b>Publishing.</b> .NET's <c>Bind</c> and <c>Listen</c> are separate calls, and a connect that lands between them finds a socket that is not
/// listening (refused on Linux and Windows, witnessed by <c>PlatformAssumptionTests</c>). So a listener is bound at <c>t/&lt;r&gt;</c>, listens, and only then
/// has its file renamed to the final name with <see cref="File.Move(string, string)"/>, which the same class witnesses on each OS (the renamed
/// file reaches the listener; the old name finds none). A file under <c>s/</c> or <c>p/</c> therefore always belonged to a listening socket, and a connect to it
/// that is refused means its owner has ended: <b>the refusal rule</b> deletes the file (a file already gone is skipped).</para>
/// <para><b>Events.</b> Pumps and accept loops run on threads of their own (<see cref="MessagingThreads"/>, kb/Work PB6789: none waits on the thread pool) and only post <see cref="TransportEvent"/>s to a queue and call the wake action the
/// peer waits on; every member below runs on the run unit's thread, as <see cref="IPeerTransport"/> requires. A <see cref="LinkLost"/> is taken once, and
/// then the link's entry is dropped.</para>
/// <para><b>Ends.</b> <see cref="Dispose"/> is the run unit's normal end (links closed, listeners unpublished, their files deleted); <see cref="Abort"/> is a
/// kill (every socket dropped, the published files left behind for a later connect to refuse and delete).</para>
/// </summary>
internal sealed class SocketTransport : IPeerTransport
{
    /// <summary>How long a bell's connection may take to deliver its one <see cref="McsFrameKind.Ring"/> before it is dropped.</summary>
    private static readonly TimeSpan RingTimeout = TimeSpan.FromSeconds(5);

    /// <summary>How long an accept loop waits after an accept failure that is not its listener closing before it accepts again (resource exhaustion lasts a moment; an aborted handshake is over at once).</summary>
    private static readonly TimeSpan AcceptRetryDelay = TimeSpan.FromMilliseconds(50);

    private const int ListenBacklog = 128;

    /// <summary>How long one poll of an unfinished connect waits before the transport's end is looked at again.</summary>
    private static readonly TimeSpan ConnectSlice = TimeSpan.FromMilliseconds(50);

    private sealed class Listener(Socket socket, CancellationTokenSource stop, string path)
    {
        internal Socket Socket { get; } = socket;
        internal CancellationTokenSource Stop { get; } = stop;
        internal string Path { get; } = path;

        internal void Close()
        {
            Stop.Cancel();
            Socket.Dispose();
        }
    }

    private readonly McsSocketDirectory _directory;
    private readonly string _runId;
    private readonly Action _wake;
    private readonly ConcurrentQueue<TransportEvent> _events = new();
    private readonly ConcurrentDictionary<int, PeerLink> _links = new();
    private readonly Dictionary<PeerEndpoint, Listener> _listeners = [];
    private readonly object _linksGate = new();
    private int _nextLink;
    private bool _dead;
    private bool _linksClosed;

    /// <summary>A transport for the run unit <paramref name="runId"/> under <paramref name="directory"/>; <paramref name="wake"/> is called from a pump whenever an event is queued.</summary>
    internal SocketTransport(McsSocketDirectory directory, string runId, Action wake)
    {
        _directory = directory;
        _runId = runId;
        _wake = wake;
    }

    /// <summary>How long a connect may stay unfinished before it is an <see cref="IOException"/>; a test shortens it to fill a backlog and see the bound.</summary>
    internal TimeSpan ConnectBound { get; set; } = TimeSpan.FromSeconds(10);

    private long _connectsIssued;

    /// <summary>How many connect calls this transport has issued, each retry of an unfinished connect counted: a test reads it to see that a retry costs a slice, not a spin.</summary>
    internal long ConnectsIssued => Interlocked.Read(ref _connectsIssued);

    /// <summary>Called by <see cref="Publish"/> after the listener is bound and listening and before its file takes its final name: the window design 5.4.1
    /// closes. A test that enumerates, connects or rings here proves that no one sees a listener that is not yet listening.</summary>
    internal Action<PeerEndpoint>? BetweenListenAndRename { get; set; }

    /// <summary>The accept every listener's thread blocks on (the listener's close ends it); a test replaces it to fail an accept the way the OS does, or to deliver a socket after the
    /// transport has ended (kb/Work PB4920). The loop waits for the task's result, so the default is the synchronous accept, which needs no pool thread to complete (kb/Work PB6789).</summary>
    internal Func<Socket, CancellationToken, ValueTask<Socket>> AcceptSocketAsync { get; set; } = static (socket, _) => ValueTask.FromResult(socket.Accept());

    /// <summary>Where this transport's threads report an exception that is not a socket's end (<see cref="MessagingThreads"/>' fault rule, kb/Work PB6921): the process's
    /// standard error by default; a test replaces it to see the report.</summary>
    internal Action<string, Exception> Fault { get; set; } = MessagingThreads.ReportFault;

    /// <summary>Calls <see cref="Fault"/> as it stands when the fault happens, so a test that replaces it after a thread has started still sees that thread's report.</summary>
    private void ReportFault(string where, Exception fault) => Fault(where, fault);

    public void Publish(PeerEndpoint endpoint)
    {
        ThrowIfDead();
        if (endpoint.RunId != _runId) throw new ArgumentException("a transport publishes only its own run id", nameof(endpoint));
        if (_listeners.ContainsKey(endpoint)) throw new IOException($"{endpoint} is already published");
        string final = PathOf(endpoint), temp = Path.Combine(_directory.Path, "t", _runId);
        var bindAt = McsSocketDirectory.EndPointOf(temp);
        _ = McsSocketDirectory.EndPointOf(final);         // a listener renamed past the limit could bind, and no connect could ever reach it
        CreateDirectory(Path.GetDirectoryName(final)!);
        CreateDirectory(Path.GetDirectoryName(temp)!);
        var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        try
        {
            socket.Bind(bindAt);
            socket.Listen(ListenBacklog);
            BetweenListenAndRename?.Invoke(endpoint);
            File.Move(temp, final);
        }
        catch (Exception e) when (e is SocketException or UnauthorizedAccessException or IOException)
        {
            socket.Dispose();
            DeleteQuietly(temp);
            throw e as IOException ?? new IOException($"cannot publish {endpoint}: {e.Message}", e);
        }
        var listener = new Listener(socket, new CancellationTokenSource(), final);
        _listeners[endpoint] = listener;
        if (endpoint.Kind == PeerEndpointKind.Server) MessagingThreads.Start($"messaging accept s/{endpoint.Spelling}", () => AcceptServer(listener), ReportFault);
        else MessagingThreads.Start($"messaging accept p/{endpoint.Spelling}", () => AcceptBell(listener, endpoint.Spelling), ReportFault);
    }

    public void Unpublish(PeerEndpoint endpoint)
    {
        if (!_listeners.Remove(endpoint, out var listener)) return;
        listener.Close();
        DeleteQuietly(listener.Path);
    }

    public IReadOnlyList<string> EnumerateServers(string spelling)
    {
        ThrowIfDead();
        return EntriesUnder(PeerEndpointKind.Server, spelling);
    }

    public ConnectResult Connect(PeerEndpoint endpoint)
    {
        ThrowIfDead();
        var socket = ConnectTo(PathOf(endpoint));
        if (socket is null) return new ConnectResult(ConnectOutcome.Refused, default);
        var link = NewLink(socket) ?? throw new ObjectDisposedException(nameof(SocketTransport), "the run unit was killed or has ended");
        link.StartPump();
        return new ConnectResult(ConnectOutcome.Connected, link.Id);
    }

    public bool Write(PeerLinkId link, McsFrameKind kind, ReadOnlySpan<byte> payload)
    {
        ThrowIfDead();
        return _links.TryGetValue(link.Value, out var found) && found.Write(kind, payload);
    }

    public void Close(PeerLinkId link)
    {
        if (_links.TryRemove(link.Value, out var found)) found.Close();
    }

    public void RingBells(string spelling)
    {
        ThrowIfDead();
        byte[] ring = McsFrame.Encode(McsFrameKind.Ring, []);
        foreach (string runId in EntriesUnder(PeerEndpointKind.Bell, spelling))
        {
            if (runId == _runId) continue;                // this run unit's own bell: it is no one to wake
            try
            {
                using var socket = ConnectTo(PathOf(new PeerEndpoint(PeerEndpointKind.Bell, spelling, runId)));
                socket?.Send(ring);                       // refused = the bell's owner has ended, and the refusal rule deleted its file
            }
            catch (Exception e) when (e is IOException or SocketException or ObjectDisposedException)
            {
                // design 5.4.1: a ring decides nothing, and a lost one costs one enumeration
            }
        }
    }

    public bool TryTake(out TransportEvent transportEvent)
    {
        if (!_events.TryDequeue(out transportEvent!)) return false;
        if (transportEvent is LinkLost lost) _links.TryRemove(lost.Link.Value, out _);
        return true;
    }

    /// <summary>Connects to a notify socket another process listens on and closes it again (design 5.4.5: the server tells the requestor that started it that
    /// its listener is published). A notify socket that refuses is an <see cref="IOException"/>: the requestor that bound it is gone, or never listened.</summary>
    internal void Notify(string path)
    {
        ThrowIfDead();
        using var socket = ConnectTo(path) ?? throw new IOException($"the notify socket '{path}' refused the connection");
    }

    /// <summary>The kill: every socket is dropped as the OS drops a killed process's, nothing is unpublished, and the transport takes no further call.
    /// The listeners go first, so no accept starts a link after the links are dropped (kb/Work PB4920).</summary>
    internal void Abort()
    {
        if (_dead) return;
        _dead = true;
        foreach (var listener in _listeners.Values) listener.Close();     // the files stay: the next connect to one is refused and deletes it
        _listeners.Clear();
        foreach (var link in CloseLinkRegistry()) link.Abort();
        _events.Clear();
    }

    /// <summary>Normal end: listeners unpublished and their files deleted, then links closed. The listeners go first, so no accept starts a link after the links
    /// are closed (kb/Work PB4920). Nothing is left under the socket directory but other run units' files.</summary>
    public void Dispose()
    {
        if (_dead) return;
        _dead = true;
        foreach (var listener in _listeners.Values)
        {
            listener.Close();
            DeleteQuietly(listener.Path);
        }
        _listeners.Clear();
        foreach (var link in CloseLinkRegistry()) link.Close();
    }

    // ---------------------------------------------------------------- the socket directory

    private string PathOf(PeerEndpoint endpoint) =>
        Path.Combine(_directory.Path, endpoint.Kind == PeerEndpointKind.Server ? "s" : "p", endpoint.Spelling, endpoint.RunId);

    private IReadOnlyList<string> EntriesUnder(PeerEndpointKind kind, string spelling)
    {
        string directory = Path.GetDirectoryName(PathOf(new PeerEndpoint(kind, spelling, "x")))!;
        try
        {
            List<string> names = [];
            foreach (string entry in Directory.EnumerateFileSystemEntries(directory)) names.Add(Path.GetFileName(entry));
            names.Sort(StringComparer.Ordinal);
            return names;
        }
        catch (DirectoryNotFoundException)
        {
            return [];
        }
    }

    internal static void CreateDirectory(string path)
    {
        if (OperatingSystem.IsWindows()) Directory.CreateDirectory(path);
        else Directory.CreateDirectory(path, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
    }

    internal static void DeleteQuietly(string path)
    {
        try { File.Delete(path); }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { /* a file already gone is skipped (the refusal rule); one that cannot be deleted stays for the next refusal */ }
    }

    /// <summary>Connects to the socket file <paramref name="path"/>. Null when its owner has ended: a refused connect deletes the file and a file already gone is skipped
    /// (the refusal rule, design 5.4.1). Any other failure is an <see cref="IOException"/>, a path no AF_UNIX socket can hold among them (<see cref="McsSocketDirectory.EndPointOf"/>),
    /// and so is a connect still unfinished after <see cref="ConnectBound"/> (kb/Work PB6798: a listener that is stopped or hung leaves its backlog full, and a blocking connect would wait for ever).</summary>
    private Socket? ConnectTo(string path)
    {
        var endPoint = McsSocketDirectory.EndPointOf(path);
        var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        try
        {
            ConnectWithin(socket, endPoint, ConnectBound);
            socket.Blocking = true;
            return socket;
        }
        catch (SocketException e)
        {
            socket.Dispose();
            if (e.SocketErrorCode == SocketError.ConnectionRefused)
            {
                DeleteQuietly(path);
                return null;
            }
            if (!File.Exists(path)) return null;
            throw new IOException($"cannot connect to '{path}': {e.Message}", e);
        }
        catch (TimeoutException)
        {
            socket.Dispose();
            throw new IOException($"cannot connect to '{path}': the listener did not take the connection within {ConnectBound.TotalSeconds:0.###} s");
        }
        catch
        {
            socket.Dispose();
            throw;
        }
    }

    /// <summary>Connects without holding the thread for the listener's whole wait and without a pool thread (kb/Work PB6789, PB6798): the socket is non-blocking, an answer that
    /// the connect is unfinished is polled in <see cref="ConnectSlice"/>s, and the transport's end (<see cref="Abort"/>, <see cref="Dispose"/>) is seen between slices. A full
    /// backlog answers <see cref="SocketError.WouldBlock"/> (Linux) or <see cref="SocketError.NoBufferSpaceAvailable"/> (Windows), and a Windows connect answers WouldBlock even with
    /// room (kb/Work PB4739), so a poll that reports writable decides only after a zero-byte send finds the socket connected; the connect is issued again otherwise. A writable
    /// answer on a socket the send finds unconnected says nothing (Linux reports POLLOUT|POLLHUP at once on an AF_UNIX socket whose connect was refused for room), so the rest
    /// of the slice is waited out before the connect is issued again: every attempt costs at least one slice, never a busy spin (kb/Work PB6798 review R1-1).
    /// Throws <see cref="TimeoutException"/> when <paramref name="bound"/> passes.</summary>
    private void ConnectWithin(Socket socket, EndPoint endPoint, TimeSpan bound)
    {
        socket.Blocking = false;
        long deadline = Environment.TickCount64 + (long)bound.TotalMilliseconds;
        while (true)
        {
            bool pending;
            Interlocked.Increment(ref _connectsIssued);
            try
            {
                socket.Connect(endPoint);
                return;
            }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.IsConnected) { return; }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.WouldBlock or SocketError.InProgress or SocketError.AlreadyInProgress or SocketError.NoBufferSpaceAvailable)
            {
                pending = e.SocketErrorCode != SocketError.NoBufferSpaceAvailable;
            }
            long left = deadline - Environment.TickCount64;
            if (left <= 0) throw new TimeoutException();
            ThrowIfDead();
            int slice = (int)Math.Min(left, ConnectSlice.TotalMilliseconds);
            long sliceStart = Stopwatch.GetTimestamp();
            if (pending && socket.Poll(slice * 1000, SelectMode.SelectWrite))
            {
                if (socket.GetSocketOption(SocketOptionLevel.Socket, SocketOptionName.Error) is int error and not 0) throw new SocketException(error);
                try
                {
                    socket.Send(ReadOnlySpan<byte>.Empty, SocketFlags.None);          // a connected stream socket accepts zero bytes, an unconnected one throws
                    return;
                }
                catch (SocketException)
                {
                    // not connected: the connect was refused for room (Linux EAGAIN) and the writable answer carried nothing, so the slice's rest is waited out before it is issued again
                    int waited = (int)Stopwatch.GetElapsedTime(sliceStart).TotalMilliseconds;
                    if (waited < slice) Thread.Sleep(slice - waited);
                }
            }
            else if (!pending) Thread.Sleep(slice);              // the answer was immediate: no socket event will say when the backlog has room
        }
    }

    // ---------------------------------------------------------------- links, accept loops

    /// <summary>A link over <paramref name="socket"/>, registered; null, with <paramref name="socket"/> closed, once the transport has ended (an accept already past its
    /// await can arrive then, and nothing would dispose its link).</summary>
    private PeerLink? NewLink(Socket socket)
    {
        lock (_linksGate)
        {
            if (!_linksClosed)
            {
                var link = new PeerLink(new PeerLinkId(Interlocked.Increment(ref _nextLink)), socket, Post, ReportFault);
                _links[link.Id.Value] = link;
                return link;
            }
        }
        socket.Dispose();
        return null;
    }

    /// <summary>Refuses every later <see cref="NewLink"/> and returns the links to end.</summary>
    private PeerLink[] CloseLinkRegistry()
    {
        lock (_linksGate)
        {
            _linksClosed = true;
            var links = _links.Values.ToArray();
            _links.Clear();
            return links;
        }
    }

    private void Post(TransportEvent transportEvent)
    {
        _events.Enqueue(transportEvent);
        _wake();
    }

    /// <summary>A server's listener accepts for as long as it is published; each connection is a link, announced before its first frame can be.</summary>
    private void AcceptServer(Listener listener) => AcceptLoop(listener, accepted =>
    {
        if (NewLink(accepted) is not { } link) return;
        Post(new LinkAccepted(link.Id));
        link.StartPump();
    });

    /// <summary>A bell's listener: each connection carries one <see cref="McsFrameKind.Ring"/> and is then closed; anything else is dropped, so a stalled or malformed
    /// connection costs a thread's pending read, never the accept loop.</summary>
    private void AcceptBell(Listener listener, string spelling) =>
        AcceptLoop(listener, accepted => MessagingThreads.Start($"messaging bell p/{spelling}", () => ReadRing(accepted, spelling, listener.Stop.Token), ReportFault));

    /// <summary>The one accept loop, on its listener's own thread. It ends only when its listener is closed (<see cref="Listener.Stop"/> cancelled: Unpublish, Dispose or Abort, whatever exception the
    /// close surfaces as). Any other accept failure (resource exhaustion, a handshake the OS aborted) leaves a listener that is still published, so the loop waits
    /// <see cref="AcceptRetryDelay"/> and accepts again, rather than leave a requestor connecting to a socket nothing accepts from (kb/Work PB4920). A socket
    /// accepted once the listener is closed is closed at once, and one the loop cannot adopt is closed and the loop goes on (kb/Work PB6134). Every exception is caught,
    /// and one that is not a socket's end is reported as well (<see cref="MessagingThreads"/>' fault rule).</summary>
    private void AcceptLoop(Listener listener, Action<Socket> onAccepted)
    {
        var stop = listener.Stop.Token;
        while (!stop.IsCancellationRequested)
        {
            Socket accepted;
            try
            {
                accepted = AcceptSocketAsync(listener.Socket, stop).AsTask().GetAwaiter().GetResult();
            }
            catch (Exception e)
            {
                // Every fault, not a named few: this loop runs on a thread of its own, and an exception it does not catch aborts the whole process (the CLR's unhandled-exception
                // abort, 134 on Linux, kb/Work PB6887) however far the run unit has got. Only the listener's close ends it; a fault that is no socket's end is named (kb/Work PB6921).
                if (stop.IsCancellationRequested) return;
                if (!MessagingThreads.IsStreamEnd(e)) Fault($"messaging accept {listener.Path}", e);
                if (stop.WaitHandle.WaitOne(AcceptRetryDelay)) return;
                continue;
            }
            if (stop.IsCancellationRequested)
            {
                accepted.Dispose();
                return;
            }
            try
            {
                onAccepted(accepted);
            }
            catch (Exception e)
            {
                // A connection that cannot be adopted (a stream over a socket that is no longer connected is an IOException) is dropped alone. Leaving the loop here would leave
                // a published listener nothing accepts from: the OS still queues each later connect in the backlog, so its requestor would wait for a Hello for good (kb/Work PB6134).
                if (!MessagingThreads.IsStreamEnd(e)) Fault($"messaging adoption {listener.Path}", e);
                accepted.Dispose();
            }
        }
    }

    private void ReadRing(Socket accepted, string spelling, CancellationToken stopped)
    {
        // The stream is adopted inside the try, so a socket nothing can adopt (a stream over a socket that is not connected is an IOException) is a dropped
        // connection, not an unobserved fault that leaves the socket open (kb/Work PB6218); the socket is closed on every path. The listener's close closes it too, so a
        // ring read that is stalled ends with the transport instead of at its timeout.
        try
        {
            using var closeWithListener = stopped.Register(static state => ((Socket)state!).Dispose(), accepted);
            accepted.ReceiveTimeout = (int)RingTimeout.TotalMilliseconds;
            using var stream = new NetworkStream(accepted, ownsSocket: true);
            if (McsFrame.Read(stream) is { Kind: McsFrameKind.Ring }) Post(new BellRung(spelling));
        }
        catch (Exception e)
        {
            // a connection that does not ring is dropped, whatever the fault: this thread has no caller to catch it (kb/Work PB6887) (a read that outlives RingTimeout is an IOException);
            // a fault that is no socket's end is named as well (kb/Work PB6921)
            if (!MessagingThreads.IsStreamEnd(e)) Fault($"messaging bell p/{spelling}", e);
        }
        finally
        {
            accepted.Dispose();
        }
    }

    private void ThrowIfDead()
    {
        if (_dead) throw new ObjectDisposedException(nameof(SocketTransport), "the run unit was killed or has ended");
    }
}
