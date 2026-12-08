// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ ONE CONNECTED AF_UNIX STREAM AND ITS READ PUMP (docs/rearchitecture/DESIGN-message-control.md §5.5). The pump is a loop on a thread of its own
/// (<see cref="MessagingThreads"/>, kb/Work PB6789: it never waits on the thread pool); it posts each whole <see cref="McsFrame"/> as a <see cref="FrameReceived"/> and, when the stream ends, exactly one
/// <see cref="LinkLost"/>: end-of-stream (<c>Socket.Receive</c> "returns zero ... because the peer socket performed a graceful shutdown"), any
/// <see cref="SocketException"/> or <see cref="IOException"/> (a killed process's sockets are reset, which PlatformAssumptionTests witnesses on each OS), or a
/// frame that does not decode (<see cref="InvalidDataException"/>; the link is closed, as design 6 has a reader that meets a frame it cannot read). Nothing is
/// posted for an end this side asked for (<see cref="Close"/>, <see cref="Abort"/>), as <see cref="InMemoryTransport"/> posts nothing to the closer.
/// The pump touches no protocol state: it only posts to the transport's event queue.
/// <para><b>No read is ever left pending (kb/Work PB6486, PB6800).</b> An end the OS knows is not always an end a pending receive reports: a Windows AF_UNIX
/// receive was seen left <c>STATUS_PENDING</c> for good while the socket polled readable with nothing available, its peer gone. So the pump issues no receive
/// that can wait: it polls the socket in slices of <see cref="PollSliceMicroseconds"/> (<see cref="ReadWhenReadable"/>), and once the poll reports it readable it
/// reads at most the bytes the socket holds (<see cref="Socket.Available"/>), which completes at once; readable with nothing held is the stream's end. Each poll
/// asks the OS afresh, so a link's end is seen within one slice, on the pump's own thread, whatever the thread pool is doing.</para>
/// </summary>
internal sealed class PeerLink
{
    /// <summary>How long one poll waits before the pump looks at its token again: the bound on how late the pump sees its own link's disposal (a poll is not
    /// woken by a close on every OS).</summary>
    private static readonly int PollSliceMicroseconds = (int)TimeSpan.FromMilliseconds(250).TotalMicroseconds;

    private readonly Socket _socket;
    private readonly NetworkStream _stream;
    private readonly Action<TransportEvent> _post;
    private readonly Action<string, Exception> _fault;
    private readonly CancellationTokenSource _stop = new();
    private readonly Func<Memory<byte>, int> _readSome;
    private int _ended;

    /// <summary>A link over the connected <paramref name="socket"/>; the pump starts with <see cref="StartPump"/>, after the transport has posted what must precede the first frame.
    /// <paramref name="fault"/> is told of every exception that is not a stream's end (<see cref="MessagingThreads"/>' fault rule).</summary>
    internal PeerLink(PeerLinkId id, Socket socket, Action<TransportEvent> post, Action<string, Exception> fault)
    {
        Id = id;
        _socket = socket;
        _stream = new NetworkStream(socket, ownsSocket: true);
        _post = post;
        _fault = fault;
        _readSome = ReadWhenReadable;
    }

    internal PeerLinkId Id { get; }

    /// <summary>Starts the read pump. Frames are posted in arrival order: the pump takes each frame before the next.</summary>
    internal void StartPump() => MessagingThreads.Start(PumpName, Pump, _fault);

    private string PumpName => $"messaging link {Id.Value}";

    private void Pump()
    {
        try
        {
            while (McsFrame.Read(_readSome) is { } frame)
            {
                _post(new FrameReceived(Id, frame.Kind, frame.Payload));
            }
        }
        catch (Exception e)
        {
            // Every exception ends the link, and the LinkLost below is posted for every one. A stream's end (an abnormal end, this side's close, an unreadable frame) is quiet;
            // anything else, a legal length that cannot be allocated (OutOfMemoryException) among them, is reported too, so it names itself (MessagingThreads' fault rule, kb/Work PB6921).
            MessagingThreads.Sort(e, PumpName, _fault);
        }
        if (Interlocked.Exchange(ref _ended, 1) == 0)
        {
            // The pump's thread has no caller: a stream that throws as it is dropped must still post the end, and nothing here may leave the thread (kb/Work PB6887).
            try { Dispose(); }
            catch (Exception e)
            {
                // The link is over either way; the LinkLost below is the protocol's one report of it. A stream that throws a socket's end as it is dropped is that
                // end and stays quiet, anything else is reported (MessagingThreads' fault rule).
                MessagingThreads.Sort(e, PumpName, _fault);
            }
            _post(new LinkLost(Id));
        }
    }

    /// <summary>One read of the stream that never waits on a receive (the type's remarks): polls in slices of <see cref="PollSliceMicroseconds"/> until the socket is
    /// readable, then takes at most what it holds, or answers zero, the end, when it holds nothing. A reset throws, as the poll or the read surfaces it. The link's end
    /// (<see cref="_stop"/>) ends it with the cancellation.</summary>
    private int ReadWhenReadable(Memory<byte> buffer)
    {
        var stop = _stop.Token;
        while (!_socket.Poll(PollSliceMicroseconds, SelectMode.SelectRead)) stop.ThrowIfCancellationRequested();
        stop.ThrowIfCancellationRequested();
        int held = _socket.Available;
        return held == 0 ? 0 : _stream.Read(buffer.Span[..Math.Min(held, buffer.Length)]);
    }

    /// <summary>One whole frame as one write; false when the link has ended (its <see cref="LinkLost"/> follows or has been delivered). Called from the run unit's thread only.</summary>
    internal bool Write(McsFrameKind kind, ReadOnlySpan<byte> payload)
    {
        if (Volatile.Read(ref _ended) != 0) return false;
        try
        {
            McsFrame.Write(_stream, kind, payload);
            return true;
        }
        catch (Exception e) when (e is IOException or SocketException or ObjectDisposedException)
        {
            return false;                  // the pump reads the same failure and posts the LinkLost
        }
    }

    /// <summary>Closes the stream gracefully (the other end reads end-of-stream) and posts nothing; an already ended link is skipped.</summary>
    internal void Close()
    {
        if (Interlocked.Exchange(ref _ended, 1) != 0) return;
        try { _socket.Shutdown(SocketShutdown.Both); }
        catch (Exception e) when (e is SocketException or ObjectDisposedException) { /* the peer is already gone: the close below is all that is left */ }
        Dispose();
    }

    /// <summary>The kill: the stream is dropped with no shutdown handshake and nothing is posted.</summary>
    internal void Abort()
    {
        Interlocked.Exchange(ref _ended, 1);
        Dispose();
    }

    private void Dispose()
    {
        _stop.Cancel();
        _stream.Dispose();
    }
}
