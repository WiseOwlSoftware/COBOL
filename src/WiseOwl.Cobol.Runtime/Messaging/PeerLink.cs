// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ ONE CONNECTED AF_UNIX STREAM AND ITS READ PUMP (docs/rearchitecture/DESIGN-message-control.md §5.5). The pump is an awaited loop on the thread pool, so a link
/// whose peer is silent holds no thread; it posts each whole <see cref="McsFrame"/> as a <see cref="FrameReceived"/> and, when the stream ends, exactly one
/// <see cref="LinkLost"/>: end-of-stream (<c>Socket.Receive</c> "returns zero ... because the peer socket performed a graceful shutdown"), any
/// <see cref="SocketException"/> or <see cref="IOException"/> (a killed process's sockets are reset, which PlatformAssumptionTests witnesses on each OS), or a
/// frame that does not decode (<see cref="InvalidDataException"/>; the link is closed, as design 6 has a reader that meets a frame it cannot read). Nothing is
/// posted for an end this side asked for (<see cref="Close"/>, <see cref="Abort"/>), as <see cref="InMemoryTransport"/> posts nothing to the closer.
/// The pump touches no protocol state: it only posts to the transport's event queue.
/// <para><b>Re-arming (kb/Work PB6486).</b> An end the OS knows is not always an end the pending read reports: a Windows AF_UNIX receive was seen left
/// <c>STATUS_PENDING</c> for good while the socket polled readable with nothing available, its peer gone. So every read the pump issues is
/// <see cref="Rearm"/>-able: the waiting run unit cancels it, nothing was transferred by a read that did not complete, and the pump issues the same
/// read again, which a stream that has ended answers at once with its end.</para>
/// </summary>
internal sealed class PeerLink
{
    private readonly Socket _socket;
    private readonly NetworkStream _stream;
    private readonly Action<TransportEvent> _post;
    private readonly CancellationTokenSource _stop = new();
    private readonly Func<Stream, Memory<byte>, CancellationToken, ValueTask<int>> _read;
    private readonly Func<Memory<byte>, ValueTask<int>> _readSome;
    private CancellationTokenSource? _armed;          // the token of the read now pending, which Rearm cancels
    private int _ended;

    /// <summary>A link over the connected <paramref name="socket"/>; the pump starts with <see cref="StartPump"/>, after the transport has posted what must precede the first frame.
    /// <paramref name="read"/> is one read of the stream (the transport's <see cref="SocketTransport.ReadStreamAsync"/>).</summary>
    internal PeerLink(PeerLinkId id, Socket socket, Action<TransportEvent> post, Func<Stream, Memory<byte>, CancellationToken, ValueTask<int>> read)
    {
        Id = id;
        _socket = socket;
        _stream = new NetworkStream(socket, ownsSocket: true);
        _post = post;
        _read = read;
        _readSome = ReadSomeAsync;
    }

    internal PeerLinkId Id { get; }

    /// <summary>Starts the read pump. Frames are posted in arrival order: the pump awaits each read before the next.</summary>
    internal void StartPump() => _ = Task.Run(PumpAsync);

    private async Task PumpAsync()
    {
        try
        {
            while (await McsFrame.ReadAsync(_readSome).ConfigureAwait(false) is { } frame)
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
    private async ValueTask<int> ReadSomeAsync(Memory<byte> buffer)
    {
        while (true)
        {
            var armed = CancellationTokenSource.CreateLinkedTokenSource(_stop.Token);
            Volatile.Write(ref _armed, armed);
            try
            {
                return await _read(_stream, buffer, armed.Token).ConfigureAwait(false);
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
