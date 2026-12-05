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
/// <para><b>Re-arming (kb/Work PB6486).</b> An end the OS knows is not always an end the pending read reports: a Windows AF_UNIX receive was seen left
/// <c>STATUS_PENDING</c> for good while the socket polled readable with nothing available, its peer gone. So every read the pump issues is
/// <see cref="Rearm"/>-able: the waiting run unit cancels it, nothing was transferred by a read that did not complete, and the pump issues the same
/// read again, which a stream that has ended answers at once with its end. The pump's own read (<see cref="ReadWhenReadable"/>) polls the socket in slices of
/// <see cref="PollSliceMicroseconds"/> and reads what the poll reported, so it holds no receive pending: each poll asks the OS afresh, and an end is seen within one slice.</para>
/// </summary>
internal sealed class PeerLink
{
    /// <summary>How long one poll waits before the pump looks at its token again: the bound on how late the pump sees a re-arm or its own link's disposal (a poll is not
    /// woken by a close on every OS).</summary>
    private static readonly int PollSliceMicroseconds = (int)TimeSpan.FromMilliseconds(250).TotalMicroseconds;

    private readonly Socket _socket;
    private readonly NetworkStream _stream;
    private readonly Action<TransportEvent> _post;
    private readonly CancellationTokenSource _stop = new();
    private readonly Func<Stream, Memory<byte>, CancellationToken, ValueTask<int>>? _read;
    private readonly Func<Memory<byte>, int> _readSome;
    private CancellationTokenSource? _armed;          // the token of the read now pending, which Rearm cancels
    private int _ended;

    /// <summary>A link over the connected <paramref name="socket"/>; the pump starts with <see cref="StartPump"/>, after the transport has posted what must precede the first frame.
    /// <paramref name="read"/> is one read of the stream that replaces the pump's own (the transport's <see cref="SocketTransport.ReadStreamAsync"/>, a test's seam), or null.</summary>
    internal PeerLink(PeerLinkId id, Socket socket, Action<TransportEvent> post, Func<Stream, Memory<byte>, CancellationToken, ValueTask<int>>? read)
    {
        Id = id;
        _socket = socket;
        _stream = new NetworkStream(socket, ownsSocket: true);
        _post = post;
        _read = read;
        _readSome = ReadSome;
    }

    internal PeerLinkId Id { get; }

    /// <summary>Starts the read pump. Frames are posted in arrival order: the pump takes each frame before the next.</summary>
    internal void StartPump() => MessagingThreads.Start($"messaging link {Id.Value}", Pump);

    private void Pump()
    {
        try
        {
            while (McsFrame.Read(_readSome) is { } frame)
            {
                _post(new FrameReceived(Id, frame.Kind, frame.Payload));
            }
        }
        catch (Exception)
        {
            // Any fault ends the link: an abnormal end (IOException, SocketException, ObjectDisposedException, OperationCanceledException), an unreadable frame
            // (InvalidDataException) or a legal length that cannot be allocated (OutOfMemoryException). The LinkLost below is posted for every one.
        }
        if (Interlocked.Exchange(ref _ended, 1) == 0)
        {
            Dispose();
            _post(new LinkLost(Id));
        }
    }

    /// <summary>One read of the stream, issued again when <see cref="Rearm"/> cancelled it: a read that did not complete transferred nothing, so the same
    /// buffer is read again. Only <see cref="_stop"/> (the link's end) ends it with the cancellation.</summary>
    private int ReadSome(Memory<byte> buffer)
    {
        while (true)
        {
            var armed = CancellationTokenSource.CreateLinkedTokenSource(_stop.Token);
            Volatile.Write(ref _armed, armed);
            try
            {
                return _read is null ? ReadWhenReadable(buffer, armed.Token) : _read(_stream, buffer, armed.Token).AsTask().GetAwaiter().GetResult();
            }
            catch (OperationCanceledException) when (!_stop.IsCancellationRequested)
            {
                // Rearm cancelled this read: issue it again.
            }
            finally
            {
                Interlocked.CompareExchange(ref _armed, null, armed);
                armed.Dispose();
            }
        }
    }

    /// <summary>Waits for the socket to be readable in slices of <see cref="PollSliceMicroseconds"/>, then reads what is there (data, the end, or the reset that throws).</summary>
    private int ReadWhenReadable(Memory<byte> buffer, CancellationToken token)
    {
        while (!_socket.Poll(PollSliceMicroseconds, SelectMode.SelectRead)) token.ThrowIfCancellationRequested();
        token.ThrowIfCancellationRequested();
        return _stream.Read(buffer.Span);
    }

    /// <summary>Cancels the read now pending so the pump issues it again (the type's remarks, kb/Work PB6486); a link with no read pending, or one that has
    /// ended, is skipped. Called from the run unit's thread while a statement waits.</summary>
    internal void Rearm()
    {
        if (Volatile.Read(ref _ended) != 0) return;
        try { Volatile.Read(ref _armed)?.Cancel(); }
        catch (ObjectDisposedException) { /* that read completed and its pump disposed its token: there is nothing left to re-arm */ }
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
