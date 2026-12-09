// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Mcs;

namespace WiseOwl.Cobol.Runtime.Messaging;

/// <summary>
/// ⛔ A RUN UNIT'S MESSAGING PEER: THE ONE EXECUTOR OF <see cref="MessagingProtocol"/>'S ACTIONS (docs/rearchitecture/DESIGN-message-control.md §5.4, §5.5, §5.6,
/// §9 S2b). It owns the protocol, the <see cref="SocketTransport"/> and the deadline timers of one <see cref="RunUnit"/> and runs every statement to its
/// completion on the run unit's thread: it starts the statement, then takes transport events (decoded, in the order they happened), the answers to its own
/// actions and then the deadlines that have passed, until the protocol completes the statement. The protocol stays single-threaded; the pumps behind the
/// transport only queue events and signal <see cref="_wake"/>.
/// <para><b>Lazy.</b> <see cref="RunUnit.Messaging"/> is a cheap shell: the socket directory, the transport and the protocol exist from the run unit's first
/// messaging statement, or from <see cref="StartServing"/> when the run unit serves a name (design 5.5). A directory the host refuses, a path too long for an
/// AF_UNIX socket or a notify socket that refuses is a start failure: every statement is then EC-MCS-IMP with the reason (§0 Q8, design 5.1), never an exception.</para>
/// <para><b>Answers.</b> An action's answer is queued in the order the actions were issued, and an action that fails answers with <see cref="ActionFailed"/> in
/// place of its own answer (design 5.4); a <see cref="Write"/> to a link that ended answers nothing, because the link's own <see cref="LinkEnded"/> follows.</para>
/// <para><b>Deadlines.</b> <see cref="ArmDeadline"/> arms a timer on <see cref="MessagingSettings.Time"/>, never on the run unit's clock. The timer only queues its
/// token, and the token is taken after every frame already held, so a reply that arrived before the deadline is delivered (design 5.4.4).</para>
/// </summary>
internal sealed class MessagingPeer
{
    private readonly Func<MessagingSettings> _settings;

    // Created by Start, so a run unit that never messages pays for none of them.
    private ManualResetEventSlim? _wake;
    private Queue<ProtocolEvent> _answers = null!;
    private ConcurrentQueue<int> _deadlines = null!;
    private Dictionary<int, ITimer> _timers = null!;
    private SocketTransport? _transport;
    private ServerActivation? _activation;
    private Func<string, ServerDefinition?> _definitions = static _ => null;
    private readonly CancellationTokenSource _stop = new();
    private MessagingProtocol? _protocol;
    private string? _failure;
    private bool _started, _ended;
    private StatementResult? _result;
    private readonly Func<string, McsSocketDirectory> _sockets;

    /// <summary>A peer whose settings are read when it starts: <paramref name="settings"/> is the run unit's, which a host may replace until the first statement.</summary>
    internal MessagingPeer(Func<MessagingSettings> settings) : this(settings, McsSocketDirectory.Resolve) { }

    /// <summary>A peer that resolves its socket directory with <paramref name="sockets"/>: how a test stands on a host whose temp path is long, whatever this host's is.</summary>
    internal MessagingPeer(Func<MessagingSettings> settings, Func<string, McsSocketDirectory> sockets)
    {
        _settings = settings;
        _sockets = sockets;
    }

    /// <summary>The run id <c>&lt;r&gt;</c> of this run unit, once it has started (null before, and when the start failed).</summary>
    internal string? RunId { get; private set; }

    /// <summary>Why the start failed, or null.</summary>
    internal string? StartFailure => _failure;

    /// <summary>Starts the peer if this run unit serves a name (design 5.5: "or when it begins if <c>MessagingSettings.ServedName</c> is set"). A run unit that serves none starts nothing.</summary>
    internal void StartServing()
    {
        if (_settings().ServedName is not null) Start();
    }

    // ---------------------------------------------------------------- statements

    /// <summary>SEND Format 1 (design 5.4.1).</summary>
    internal StatementResult Send(string server, MessageBody message) =>
        Run(protocol => protocol.BeginSend(server, message));

    /// <summary>SEND Format 2 (design 5.4.2).</summary>
    internal StatementResult SendResponse(MessageTag to, MessageBody message, string? raising) =>
        Run(protocol => protocol.BeginSendResponse(to, message, raising));

    /// <summary>RECEIVE (design 5.4.2, 5.4.3): blocks until the protocol completes it.</summary>
    internal StatementResult Receive(MessageTag from, int capacity, MessageWait wait) =>
        Run(protocol => protocol.BeginReceive(from, capacity, wait));

    /// <summary>The size an unbounded RECEIVE's area took (<see cref="MessagingProtocol.Received"/>): state only, on the run unit's thread, so no statement runs.</summary>
    internal void Received(MessageTag tag, int size) => _protocol?.Received(tag, size);

    /// <summary>The run unit ends (design 5.6): the protocol answers each active message and closes its links; then the transport unpublishes its files. Idempotent, and a peer that
    /// never started has nothing to end. It never throws, by construction (kb/Work PB6887): it runs last in the run unit's end (<see cref="RunUnit.Terminate"/>), after
    /// everything the program delivered, so an exception here would only turn the run unit's own termination status into the CLR's abort (134 on Linux) and lose the steps
    /// after it. Each step is <see cref="Ending"/>'s: a socket's end there is the normal end of a link already gone, and any other exception is reported on standard error,
    /// as <see cref="RunUnit.EndAtProcessExit"/> reports a close that fails when the process has no caller to hand it to, and the next step runs.</summary>
    internal void End(bool abnormal)
    {
        if (_ended) return;
        _ended = true;
        Ending("answering the active messages", () =>
        {
            if (_protocol is not null && _transport is not null)
            {
                Execute(_protocol.End(abnormal));
                _answers.Clear();
            }
        });
        Ending("cancelling the deadlines", CancelTimers);
        Ending("closing the transport", () => _transport?.Dispose());
        _wake?.Dispose();
        _stop.Dispose();
    }

    /// <summary>One step of <see cref="End"/>, under <see cref="MessagingThreads"/>' fault rule: a socket's end is quiet, any other exception goes to <see cref="Fault"/>, and neither leaves.</summary>
    private void Ending(string step, Action action)
    {
        try { action(); }
        catch (Exception e)
        {
            MessagingThreads.Sort(e, $"the run unit's messaging end ({step})", Fault);
        }
    }

    /// <summary>Where <see cref="End"/> reports a step's exception that is not a socket's end (<see cref="MessagingThreads"/>' fault rule, kb/Work PB6887): the process's
    /// standard error by default; a test replaces it to see the report, as it replaces <see cref="SocketTransport.Fault"/>.</summary>
    internal Action<string, Exception> Fault { get; set; } = MessagingThreads.ReportFault;

    /// <summary>The kill, for a test (design 7.2): every socket is dropped as the OS drops a killed process's and the published files are left behind. The peer takes no further statement.</summary>
    internal void Abort()
    {
        if (_ended) return;
        _ended = true;
        _stop.Cancel();                                  // a start in progress on the run unit's thread stops waiting for its server
        CancelTimers();
        _transport?.Abort();
        SignalWake();                                    // a statement blocked on another thread's kill stops waiting and sees the end
    }

    // ---------------------------------------------------------------- the loop

    private StatementResult Run(Func<MessagingProtocol, IReadOnlyList<ProtocolAction>> begin)
    {
        if (_ended) throw new ObjectDisposedException(nameof(MessagingPeer), "the run unit's messaging has ended");
        Start();
        if (_failure is not null) return StatementResult.Failed(ExceptionCatalog.McsImp, _failure);
        var protocol = _protocol!;
        _result = null;
        Pump(until: false);                              // what arrived between statements is known before this one begins
        Execute(begin(protocol));
        while (_result is null)
        {
            if (_ended) throw new ObjectDisposedException(nameof(MessagingPeer), "the run unit was killed");
            _wake!.Reset();                              // an event queued after this reset sets the wake again, so none is missed
            if (!Pump(until: true)) _wake.Wait();         // every event is posted by a pump that holds no read pending (PeerLink, kb/Work PB6800), so a link's end always wakes it
        }
        var result = _result;
        _result = null;
        CancelTimers();
        return result;
    }

    /// <summary>Takes everything that is ready, in order: the answers owed to earlier actions, then transport events, then deadlines. True when anything was taken.
    /// With <paramref name="until"/> the pass ends as soon as the current statement has completed.</summary>
    private bool Pump(bool until)
    {
        bool any = false;
        while (!(until && _result is not null))
        {
            ProtocolEvent next;
            if (_answers.TryDequeue(out var answer)) next = answer;
            else if (_transport!.TryTake(out var transportEvent)) next = Decode(transportEvent);
            else if (_deadlines.TryDequeue(out int token)) next = new DeadlinePassed(token);
            else break;
            any = true;
            Execute(_protocol!.Handle(next));
        }
        return any;
    }

    /// <summary>The protocol's view of a transport event; a frame that does not decode closes its link here and reaches the protocol as that link's end.</summary>
    private ProtocolEvent Decode(TransportEvent transportEvent) => Decode(transportEvent, _transport!);

    /// <summary>The one mapping from a <see cref="TransportEvent"/> to the <see cref="ProtocolEvent"/> the protocol sees, over any <see cref="IPeerTransport"/>.</summary>
    internal static ProtocolEvent Decode(TransportEvent transportEvent, IPeerTransport transport)
    {
        switch (transportEvent)
        {
            case FrameReceived f:
                try { return new FrameArrived(f.Link, PeerFrameCodec.Decode(f.Kind, f.Payload)); }
                catch (InvalidDataException)
                {
                    transport.Close(f.Link);                   // design 6: a reader that meets a frame it cannot read closes the link
                    return new LinkEnded(f.Link);
                }
            case LinkLost l: return new LinkEnded(l.Link);
            case LinkAccepted a: return new LinkOpened(a.Link);
            case BellRung: return new BellRang();
            default: throw new InvalidOperationException($"no protocol event for {transportEvent.GetType().Name}");
        }
    }

    /// <summary>Runs <paramref name="actions"/> in order on the transport. Each answer, or the <see cref="ActionFailed"/> that replaces it, is queued in that order.</summary>
    private void Execute(IReadOnlyList<ProtocolAction> actions)
    {
        var transport = _transport!;
        foreach (var action in actions)
        {
            try
            {
                switch (action)
                {
                    case Write w: transport.Write(w.Link, w.Frame.Kind, PeerFrameCodec.Encode(w.Frame)); break;
                    case CloseLink c: transport.Close(c.Link); break;
                    case Publish p: transport.Publish(p.Endpoint); break;
                    case Unpublish u: transport.Unpublish(u.Endpoint); break;
                    case Enumerate e: _answers.Enqueue(new Enumerated(transport.EnumerateServers(e.Spelling))); break;
                    case Connect c: _answers.Enqueue(new Connected(c.Endpoint, transport.Connect(c.Endpoint))); break;
                    case RingBells r: transport.RingBells(r.Spelling); break;
                    case ArmDeadline d: Arm(d); break;
                    case Activate a: _answers.Enqueue(StartServer(a)); break;
                    case Deliver d:
                        transport.Write(d.Ack.Link, d.Ack.Frame.Kind, PeerFrameCodec.Encode(d.Ack.Frame));   // a write that throws leaves the RECEIVE current: nothing was delivered
                        _result = d.Result;
                        break;
                    case Complete c: _result = c.Result; break;
                    default: throw new InvalidOperationException($"no executor for {action.GetType().Name}");
                }
            }
            catch (Exception e) when (e is IOException or System.Net.Sockets.SocketException or UnauthorizedAccessException)
            {
                _answers.Enqueue(new ActionFailed(action, e.Message));
            }
        }
    }

    /// <summary>design 5.4.5: starts the server the definition names. A definition that has gone, or a failure that is not the command's own end, is an <see cref="IOException"/>,
    /// which <see cref="Execute"/> answers as <see cref="ActionFailed"/> (EC-MCS-IMP).</summary>
    private ActivationEnded StartServer(Activate action)
    {
        var definition = _definitions(action.Name) ?? throw new IOException($"server '{action.Name}' has no definition");
        return _activation!.Run(action.Name, definition, _stop.Token);
    }

    private void Arm(ArmDeadline deadline)
    {
        // ⛔ THE INTERVAL IS CONTINUE'S (kb/Work PB4921): the RECEIVE's CONTINUE AFTER value has already been taken through CobolTiming.Interval, the one rule for
        // "the maximum meaningful value" the implementor specifies (§2023:14.9.9.4 GR1; one day, CobolTiming.MaxSeconds), so a wait is never longer than that - far
        // inside one timer's range (uint.MaxValue - 1 milliseconds), and one timer is the whole wait. A host that builds a MessageWait itself is held to the same rule.
        TimeSpan due = TimeSpan.FromSeconds(Math.Clamp(deadline.Seconds, 0, CobolTiming.MaxSeconds));
        int token = deadline.Token;
        _timers[token] = _settings().Time.CreateTimer(_ => { _deadlines.Enqueue(token); SignalWake(); }, null, due, Timeout.InfiniteTimeSpan);
    }

    private void SignalWake()
    {
        try { _wake?.Set(); }
        catch (ObjectDisposedException) { /* the run unit ended while a pump or a timer signalled */ }
    }

    private void CancelTimers()
    {
        if (_timers is null) return;
        foreach (var timer in _timers.Values) timer.Dispose();
        _timers.Clear();
        _deadlines.Clear();
    }

    // ---------------------------------------------------------------- start

    private void Start()
    {
        if (_started) return;
        _started = true;
        _wake = new ManualResetEventSlim(false);
        _answers = new Queue<ProtocolEvent>();
        _deadlines = new ConcurrentQueue<int>();
        _timers = [];
        var settings = _settings();
        try
        {
            var directory = McsDirectory.Resolve(settings.Directory);
            string identity = directory.Identity;
            var sockets = _sockets(identity);
            if (!sockets.Fits(McsSocketDirectory.LongestEntryBytes))
                throw new IOException($"the socket directory '{sockets.Path}' leaves no room for a socket entry: an AF_UNIX path holds at most {McsSocketDirectory.MaxPathBytes} bytes, and the longest entry adds {McsSocketDirectory.LongestEntryBytes}");
            string runId = McsSocketDirectory.NewRunId();
            _transport = new SocketTransport(sockets, runId, SignalWake);
            _definitions = settings.Definitions ?? ServerDefinitions.Read(directory.Path);   // an unusable mcs.json is an IOException: EC-MCS-IMP (§0 Q8)
            _activation = new ServerActivation(sockets, directory.Path, runId, _transport);
            _protocol = new MessagingProtocol(identity, runId, Environment.ProcessId, settings.ServedName, _definitions);
            RunId = runId;
            if (settings.ServedName is not null)
            {
                Execute(_protocol.Serve());                // publish the listener, then ring the pending bells (design 5.4.1)
                // design 5.4.5: the requestor that started this server learns its listener is published, so a Publish that failed tells it nothing (the first RECEIVE that needs a requestor says why, design 5.4)
                if (settings.NotifyPath is { } notify && !_answers.Any(answer => answer is ActionFailed { Action: Publish })) _transport.Notify(notify);
            }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or System.Net.Sockets.SocketException)
        {
            _failure = e.Message;
            _transport?.Dispose();
            _transport = null;
            _protocol = null;
        }
    }
}
