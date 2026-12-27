// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Communication;

/// <summary>
/// The wake-up of a RECEIVE that waits for data (§2002:A.2.5.3 GR5 b). A bell is only a hint: a ring says "ask the store again", and a ring that is lost, late, doubled or
/// spurious costs time and never changes an answer, because the store decides every outcome and every wait also ends at the backstop.
/// </summary>
internal interface IMessageBell : IDisposable
{
    /// <summary>The path at which another run unit rings this bell, which is listening when this returns; null when the host gives this run unit no bell. Asked again, it answers the same.</summary>
    string? Bind();

    /// <summary>Wait for a ring, at most <paramref name="limit"/> (<see cref="Timeout.InfiniteTimeSpan"/>: no limit). True when the bell was rung, false when the limit passed. A run unit
    /// without a bell waits out the limit.</summary>
    bool Wait(TimeSpan limit);

    /// <summary>Ring the bell at <paramref name="bellPath"/>, never waiting for its owner. False when nobody listens there, so the ring cannot be delivered.</summary>
    bool Ring(string bellPath);
}

/// <summary>
/// The bell of one run unit: a listening AF_UNIX stream socket at <c>bell/&lt;run id&gt;</c> in the socket directory of its MCS (<see cref="McsSocketDirectory"/>), bound at the first wait and
/// kept until the run unit ends. A ring is a connection. The listen backlog keeps a ring that comes before the wait does, so the next <see cref="Wait"/> returns at once.
/// </summary>
/// <param name="mcsDirectory">The MCS directory, from which the socket directory is resolved.</param>
/// <param name="runId">This run unit's run id.</param>
/// <param name="sockets">The socket directory of an MCS identity; null is <see cref="McsSocketDirectory.Resolve"/>.</param>
internal sealed class MessageBell(string mcsDirectory, string runId, Func<string, McsSocketDirectory>? sockets = null) : IMessageBell
{
    /// <summary>The folder of the bells in the socket directory.</summary>
    internal const string Folder = "bell";

    /// <summary>What a bell's entry adds to the socket directory's path: <c>bell/</c> and the 16 digits of a run id.</summary>
    internal const int EntryBytes = 21;

    /// <summary>The rings that wait in the socket while the run unit does something else. A full backlog loses nothing: one ring in it is enough to make the run unit ask again.</summary>
    private const int Backlog = 16;

    /// <summary>The longest single wait the socket's poll can express (its limit is a count of microseconds in 32 bits).</summary>
    private static readonly TimeSpan LongestPoll = TimeSpan.FromMinutes(30);

    /// <summary>How long a ring may take to enter a listener's backlog. The kernel completes a local connect without the listener's help, so this passes only on a host in trouble.</summary>
    private static readonly TimeSpan RingLimit = TimeSpan.FromSeconds(1);

    private Socket? _listener;
    private McsSocketDirectory? _directory;
    private string? _path;
    private bool _refused;

    public string? Bind()
    {
        if (_listener is not null || _refused) return _path;
        try
        {
            if (!Socket.OSSupportsUnixDomainSockets) throw new IOException("this host has no AF_UNIX sockets");
            _directory = (sockets ?? McsSocketDirectory.Resolve)(McsDirectory.Resolve(mcsDirectory).Identity);
            if (!_directory.Fits(EntryBytes)) throw new IOException($"the socket directory '{_directory.Path}' leaves no room for a bell");
            string path = Path.Combine(_directory.Path, Folder, runId);
            _listener = _directory.PublishIn(() => Listen(path), Folder);
            _path = path;
        }
        catch (Exception e) when (e is IOException or SocketException or UnauthorizedAccessException or PlatformNotSupportedException)
        {
            _refused = true;   // no bell: this run unit waits on the backstop alone, and answers correctly, later
        }
        return _path;
    }

    private static Socket Listen(string path)
    {
        var endPoint = McsSocketDirectory.EndPointOf(path);
        var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified);
        try
        {
            socket.Bind(endPoint);
            socket.Listen(Backlog);
            socket.Blocking = false;
            return socket;
        }
        catch
        {
            socket.Dispose();
            McsSocketDirectory.DeleteQuietly(path);
            throw;
        }
    }

    public bool Wait(TimeSpan limit)
    {
        long start = Stopwatch.GetTimestamp();
        while (true)
        {
            var left = limit == Timeout.InfiniteTimeSpan ? LongestPoll : limit - Stopwatch.GetElapsedTime(start);
            if (left <= TimeSpan.Zero) return false;
            if (left > LongestPoll) left = LongestPoll;
            if (_listener is not { } listener) Thread.Sleep(left);
            else if (listener.Poll(left, SelectMode.SelectRead)) return Answer(listener);
        }
    }

    /// <summary>Takes every pending ring and closes it unread, so a ringer that died after it connected holds nobody. A listener the host will not accept from is no bell any more:
    /// it is closed, so that a poll that keeps reporting it readable cannot make the RECEIVE ask without a pause.</summary>
    private bool Answer(Socket listener)
    {
        while (true)
        {
            try
            {
                listener.Accept().Dispose();
            }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.WouldBlock)
            {
                return true;
            }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.ConnectionAborted or SocketError.ConnectionReset or SocketError.Interrupted)
            {
                // that ringer is gone; the next one may not be
            }
            catch (SocketException)
            {
                Close();
                _refused = true;
                return true;
            }
        }
    }

    public bool Ring(string bellPath)
    {
        try
        {
            using var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified) { Blocking = false };
            try
            {
                socket.Connect(McsSocketDirectory.EndPointOf(bellPath));
            }
            catch (SocketException e) when (e.SocketErrorCode is SocketError.WouldBlock or SocketError.InProgress)
            {
                // Windows answers this whatever the listener is, and then completes or refuses the connect at once; Linux answers it for a full backlog, whose owner has rings to wake on already.
                Socket.Select(null, new List<Socket> { socket }, new List<Socket> { socket }, RingLimit);
                if (socket.GetSocketOption(SocketOptionLevel.Socket, SocketOptionName.Error) is int error and not 0) throw new SocketException(error);
            }
            socket.Send(McsFrame.Encode(McsFrameKind.Ring, []));
            return true;
        }
        catch (SocketException e)
        {
            return e.SocketErrorCode is not SocketError.ConnectionRefused && File.Exists(bellPath);
        }
        catch (IOException)
        {
            return false;   // a path no socket can have (EndPointOf): nobody listens there
        }
    }

    public void Dispose()
    {
        Close();
        _directory?.RetireEmptyFolders();
        _directory = null;
        _refused = false;
    }

    private void Close()
    {
        _listener?.Dispose();
        _listener = null;
        if (_path is not null) McsSocketDirectory.DeleteQuietly(_path);
        _path = null;
    }
}

/// <summary>
/// How long a RECEIVE that waits lets pass without a ring before it asks the store again: <c>WISEOWL_COBOL_MCS_BACKSTOP</c>. No outcome depends on it. It bounds what a lost ring costs.
/// </summary>
internal static class MessageBackstop
{
    /// <summary>The environment variable that sets the interval.</summary>
    internal const string Variable = "WISEOWL_COBOL_MCS_BACKSTOP";

    /// <summary>The interval of an unset variable, and of a run unit that has no bell and whose variable says <c>infinite</c>: nothing else could end its wait.</summary>
    internal static readonly TimeSpan Default = TimeSpan.FromSeconds(30);

    private const int LongestSeconds = 86_400;

    /// <summary>The interval this process's environment sets.</summary>
    internal static TimeSpan OfThisProcess() => Parse(Environment.GetEnvironmentVariable(Variable));

    /// <summary>The interval <paramref name="value"/> says: seconds from 1 to 86400, or <c>infinite</c>; unset or blank is <see cref="Default"/>; anything else stops the run.</summary>
    internal static TimeSpan Parse(string? value)
    {
        string text = value?.Trim() ?? "";
        if (text.Length == 0) return Default;
        if (text.Equals("infinite", StringComparison.OrdinalIgnoreCase)) return Timeout.InfiniteTimeSpan;   // not a COBOL word: an environment variable value
        return int.TryParse(text, NumberStyles.None, CultureInfo.InvariantCulture, out int seconds) && seconds is >= 1 and <= LongestSeconds
            ? TimeSpan.FromSeconds(seconds)
            : throw EnvironmentSetting.Unreadable(Variable, text, $"a number of seconds from 1 to {LongestSeconds}, or infinite", "wait 30 seconds");
    }
}
