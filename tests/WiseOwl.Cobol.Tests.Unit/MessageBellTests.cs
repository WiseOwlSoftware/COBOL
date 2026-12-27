// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Net.Sockets;
using WiseOwl.Cobol.Runtime.Communication;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.MessageControlTests;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The wake-up of a RECEIVE that waits: "If the NO DATA phrase is not specified ... execution of the run unit is suspended until data is made available" (§2002:A.2.5.3 GR5 b). The first
/// half drives the wait through a scripted bell, which loses, doubles, delays and refuses rings and lets no time pass: a wait that nothing can end fails at once. The second half
/// is the socket bell of <see cref="MessageBell"/>.</summary>
public sealed class MessageBellTests : IDisposable
{
    private readonly string _root = ScratchDirectory.Create("WiseOwlCobol_Bell_");
    private readonly List<IDisposable> _open = [];
    private readonly Dictionary<string, ScriptedBell> _network = new(StringComparer.Ordinal);
    private readonly CdActivation _cd = new();

    public void Dispose()
    {
        foreach (var opened in _open) opened.Dispose();
        ScratchDirectory.Remove(_root);
    }

    private enum Delivery { Deliver, Double, Lose, Refuse }

    /// <summary>A bell whose rings the test decides. <see cref="AtWait"/> runs at the start of each wait, one script a wait.</summary>
    private sealed class ScriptedBell(Dictionary<string, ScriptedBell> network, string path, bool hosted) : IMessageBell
    {
        internal readonly Queue<Action> AtWait = new();
        internal readonly List<TimeSpan> Limits = [];
        internal readonly List<string> Rung = [];

        /// <summary>What becomes of the rings this run unit sends.</summary>
        internal Delivery Sends = Delivery.Deliver;

        private int _pending;

        public string? Bind()
        {
            if (hosted) network[path] = this;
            return hosted ? path : null;
        }

        public bool Wait(TimeSpan limit)
        {
            Limits.Add(limit);
            if (AtWait.TryDequeue(out var step)) step();
            if (_pending > 0)
            {
                _pending = 0;   // one wake takes every ring that came
                return true;
            }
            return limit == Timeout.InfiniteTimeSpan ? throw new InvalidOperationException("nothing can end this wait") : false;
        }

        public bool Ring(string bellPath)
        {
            Rung.Add(bellPath);
            if (Sends is Delivery.Refuse) return false;
            if (Sends is not Delivery.Lose && network.TryGetValue(bellPath, out var waiter)) waiter._pending += Sends is Delivery.Double ? 2 : 1;
            return true;
        }

        public void Dispose() => network.Remove(path);
    }

    private (MessageControlSession Session, ScriptedBell Bell) RunUnit(string runId, TimeSpan? backstop = null, bool hosted = true)
    {
        var bell = new ScriptedBell(_network, "bell of " + runId, hosted);
        var session = new MessageControlSession(MessageStore.OpenAt(_root, []), bell, backstop ?? Timeout.InfiniteTimeSpan, runId);
        _open.Add(session);
        return (session, bell);
    }

    private void Define(string definitions) => File.WriteAllText(Path.Combine(_root, "mcs.json"), definitions);

    private const string Queues = """
        {
          "queues": [ { "name": "Q", "subQueues": [ { "name": "S1" }, { "name": "S2" } ] }, { "name": "OTHER" } ],
          "sources": [ { "name": "SRC" } ],
          "destinations": [ { "name": "D1", "deliverTo": "Q/S1", "source": "SRC" }, { "name": "D2", "deliverTo": "Q/S2" }, { "name": "DO", "deliverTo": "OTHER" }, { "name": "DT", "deliverTo": "terminal:T1" } ],
          "terminals": [ { "name": "T1" } ]
        }
        """;

    private void Send(MessageControlSession sender, string destination, string text) =>
        Assert.Equal("00", OutputStatus(sender.Send(_cd, CommunicationFormat.Output, OutputArea(text.Length, destination), text, SendIndicator.EndOfMessage)));

    private CommunicationReceipt Receive(MessageControlSession receiver, string queue, bool noDataPhrase = false) =>
        receiver.Receive(_cd, CommunicationFormat.Input, InputArea(queue), false, "....", noDataPhrase);

    private List<McsWait> Waits() => [.. McsInspector.Rows(_root).Where(row => row.Key[0] == McsWait.Tag).Select(row => McsWait.Decode(row.Key, row.Value))];

    private McsMeta Meta() => McsMeta.Decode(McsInspector.Rows(_root).Single(row => row.Key is [(byte)'C']).Value);

    /// <summary>The store as another run unit finds it: its rows are the statement's own, the wait's end included.</summary>
    [Theory]
    [InlineData("Deliver")]
    [InlineData("Double")]
    public void AMessageSentWhileTheReceiverWaits_EndsTheWait(string delivery)
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        ringer.Sends = Enum.Parse<Delivery>(delivery);
        bell.AtWait.Enqueue(() =>
        {
            var row = Assert.Single(Waits());
            Assert.Equal((EndpointKind.Queue, "Q", "RECEIVER", "bell of RECEIVER"), (row.Kind, string.Join('/', row.Path), row.RunId, row.BellPath));
            Send(sender, "D1", "ABCD");
        });
        var receipt = Receive(receiver, "Q");
        Assert.True(receipt.DataAvailable);
        Assert.Equal("ABCD", receipt.Into);
        Assert.Equal(["bell of RECEIVER"], ringer.Rung);
        Assert.Empty(Waits());
        Assert.Equal((0UL, 0UL, 0UL), (Meta().BackstopFires, Meta().BackstopFinds, Meta().BellUnavailable));
    }

    /// <summary>A ring for a message another run unit took first: the receiver asks, finds nothing and waits again, and the next message ends the wait.</summary>
    [Fact]
    public void ARingWithNothingBehindIt_OnlyAsksAgain()
    {
        Define(Queues);
        var (sender, _) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        ulong first = 0;
        bell.AtWait.Enqueue(() =>
        {
            first = Assert.Single(Waits()).Stamp;
            Send(sender, "D1", "TAKE");
            Assert.Equal("TAKE", Receive(sender, "Q", noDataPhrase: true).Into);
        });
        bell.AtWait.Enqueue(() =>
        {
            Assert.True(Assert.Single(Waits()).Stamp > first, "an ask that finds nothing writes the row with a new stamp");
            Send(sender, "D2", "NEXT");
        });
        Assert.Equal("NEXT", Receive(receiver, "Q").Into);
        Assert.Equal(2, bell.Limits.Count);
    }

    /// <summary>A queue structure given by its first level holds the messages of every queue below it, so a waiter on a level is rung for a message below it, and for no other queue's.</summary>
    [Fact]
    public void AMessageForAnotherQueue_RingsNobody()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        bell.AtWait.Enqueue(() =>
        {
            Send(sender, "DO", "ELSE");
            Assert.Empty(ringer.Rung);
            Send(sender, "D2", "MINE");
        });
        Assert.Equal("MINE", Receive(receiver, "Q").Into);
        Assert.Single(ringer.Rung);
    }

    /// <summary>§2002:E.5.5.1: a message waits in the output queue until the path is enabled, so ENABLE makes the data available and rings.</summary>
    [Fact]
    public void AnEnableThatOpensThePath_Rings()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        string off = OutputArea(0, "D1");
        Assert.Equal("00", OutputStatus(sender.SetPath(_cd, CommunicationFormat.Output, CommunicationPath.Output, off, null, enable: false)));
        bell.AtWait.Enqueue(() =>
        {
            Assert.Equal("10", OutputStatus(sender.Send(_cd, CommunicationFormat.Output, OutputArea(4, "D1"), "HELD", SendIndicator.EndOfMessage)));
            Assert.Empty(ringer.Rung);
            Assert.Equal("00", OutputStatus(sender.SetPath(_cd, CommunicationFormat.Output, CommunicationPath.Output, off, null, enable: true)));
        });
        Assert.Equal("HELD", Receive(receiver, "Q").Into);
    }

    [Fact]
    public void AMessageForATerminal_RingsItsReceiver()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        bell.AtWait.Enqueue(() =>
        {
            Assert.Equal((EndpointKind.Terminal, "T1"), (Assert.Single(Waits()).Kind, Assert.Single(Waits()).Path[0]));
            Send(sender, "DT", "TERM");
        });
        Assert.Equal("TERM", receiver.Receive(new CdActivation(), CommunicationFormat.InputOutput, InOutArea("T1"), false, "....", noDataPhrase: false).Into);
        Assert.Equal(["bell of RECEIVER"], ringer.Rung);
        Assert.Empty(Waits());
    }

    /// <summary>A lost ring costs the wait until the backstop and no more: the ask it makes finds the message.</summary>
    [Fact]
    public void ALostRing_IsMadeUpForByTheBackstop()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER", backstop: TimeSpan.FromSeconds(30));
        ringer.Sends = Delivery.Lose;
        bell.AtWait.Enqueue(() => { });                        // the first interval passes with nothing sent
        bell.AtWait.Enqueue(() => Send(sender, "D1", "LOST"));
        Assert.Equal("LOST", Receive(receiver, "Q").Into);
        Assert.Equal([TimeSpan.FromSeconds(30), TimeSpan.FromSeconds(30)], bell.Limits);
        Assert.Equal((2UL, 1UL), (Meta().BackstopFires, Meta().BackstopFinds));
        Assert.Empty(Waits());
    }

    /// <summary>The scripted bell of these cases holds no clock: a lost ring with no backstop is the failure the cases above would show.</summary>
    [Fact]
    public void ALostRing_WithNoBackstop_IsSeenByTheseTests()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER");
        ringer.Sends = Delivery.Lose;
        bell.AtWait.Enqueue(() => Send(sender, "D1", "LOST"));
        Assert.Throws<InvalidOperationException>(() => Receive(receiver, "Q"));
    }

    /// <summary>A dead run unit's row goes in the statement after the ring that nobody took, or at the ringer's end when it makes no other.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ARingNobodyTakes_DropsTheDeadWaitersRow(bool nextStatement)
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        LeaveADeadWaiter("DEAD");
        ringer.Sends = Delivery.Refuse;
        Send(sender, "D1", "ONE ");
        Assert.Single(Waits());
        if (nextStatement) sender.AcceptMessageCount(InputArea("Q"));
        else sender.Dispose();
        Assert.Empty(Waits());
        Assert.Equal("ONE ", Receive(RunUnit("LATER").Session, "Q", noDataPhrase: true).Into);
    }

    /// <summary>The row of a run unit that died while it waited: a wait nothing ends, whose run unit is then not closed.</summary>
    private void LeaveADeadWaiter(string runId)
    {
        var bell = new ScriptedBell(_network, "bell of " + runId, hosted: true);
        var session = new MessageControlSession(MessageStore.OpenAt(_root, []), bell, Timeout.InfiniteTimeSpan, runId);
        Assert.Throws<InvalidOperationException>(() => Receive(session, "Q"));
        _open.Insert(0, session);   // its handle goes with the test; its row is what the test is about
        Assert.Equal(runId, Assert.Single(Waits()).RunId);
    }

    /// <summary>A refused ring says nothing about a waiter that has asked again since: its row carries a newer stamp and stays.</summary>
    [Fact]
    public void ARingNobodyTakes_KeepsTheRowOfAWaiterThatAskedAgain()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER", backstop: TimeSpan.FromSeconds(30));
        ringer.Sends = Delivery.Refuse;
        bell.AtWait.Enqueue(() =>
        {
            Send(sender, "D1", "GONE");                                                        // refused: the sender remembers the row at this stamp
            Assert.Equal("GONE", Receive(RunUnit("THIRD").Session, "Q", noDataPhrase: true).Into);   // so the receiver's next ask finds nothing
        });
        bell.AtWait.Enqueue(() =>
        {
            sender.AcceptMessageCount(InputArea("Q"));
            Assert.Equal("RECEIVER", Assert.Single(Waits()).RunId);
            ringer.Sends = Delivery.Deliver;
            Send(sender, "D1", "HERE");
        });
        Assert.Equal("HERE", Receive(receiver, "Q").Into);
    }

    /// <summary>A live waiter whose ring was refused loses its row, and its next ask writes it again: a later message rings it.</summary>
    [Fact]
    public void ALiveWaiterWhoseRowWasDropped_WritesItAgain()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER", backstop: TimeSpan.FromSeconds(30));
        ringer.Sends = Delivery.Refuse;
        bell.AtWait.Enqueue(() =>
        {
            Send(sender, "D1", "GONE");
            Assert.Equal("GONE", Receive(sender, "Q", noDataPhrase: true).Into);
            Assert.Empty(Waits());
        });
        bell.AtWait.Enqueue(() =>
        {
            Assert.Single(Waits());
            ringer.Sends = Delivery.Deliver;
            Send(sender, "D1", "HERE");
        });
        Assert.Equal("HERE", Receive(receiver, "Q").Into);
        Assert.Equal((1UL, 0UL), (Meta().BackstopFires, Meta().BackstopFinds));
    }

    /// <summary>A run unit without a bell writes no row, so nobody tries to ring it, and it asks again after 30 seconds even where the setting is infinite, because nothing else ends its wait.</summary>
    [Fact]
    public void ARunUnitWithoutABell_WaitsOnTheBackstopAlone()
    {
        Define(Queues);
        var (sender, ringer) = RunUnit("SENDER");
        var (receiver, bell) = RunUnit("RECEIVER", hosted: false);
        bell.AtWait.Enqueue(() => Assert.Empty(Waits()));
        bell.AtWait.Enqueue(() => Send(sender, "D1", "LATE"));
        Assert.Equal("LATE", Receive(receiver, "Q").Into);
        Assert.Empty(ringer.Rung);
        Assert.Equal([TimeSpan.FromSeconds(30), TimeSpan.FromSeconds(30)], bell.Limits);
        Assert.Equal(1UL, Meta().BellUnavailable);
    }

    /// <summary>A definition file that drops the queue drops its waiters' rows and rings them, and "One or more queues or subqueues unknown" (§2002:A.1.2.4 Table A.1, status 20) then answers
    /// the RECEIVE: control passes "as if data had been made available" (§2002:A.2.5.3 GR5 c).</summary>
    [Fact]
    public void AWaiterOnAQueueTheDefinitionsDrop_IsAnsweredThatItIsUnknown()
    {
        Define(Queues);
        var (receiver, bell) = RunUnit("RECEIVER");
        bell.AtWait.Enqueue(() =>
        {
            Define("""{ "queues": [ { "name": "OTHER" } ] }""");
            var (operatorRun, ringer) = RunUnit("RESEEDER");
            Assert.Equal("00", InputStatus(operatorRun.AcceptMessageCount(InputArea("OTHER"))));
            Assert.Equal(["bell of RECEIVER"], ringer.Rung);
            Assert.Empty(Waits());
        });
        var receipt = Receive(receiver, "Q");
        Assert.Equal("20", InputStatus(receipt.Area));
        Assert.True(receipt.DataAvailable);
        Assert.Equal("....", receipt.Into);
        Assert.Empty(Waits());
    }

    /// <summary>A RECEIVE with the NO DATA phrase never waits, so it leaves no row and changes nothing.</summary>
    [Fact]
    public void AReceiveWithNoData_WritesNoRow()
    {
        Define(Queues);
        var (receiver, bell) = RunUnit("RECEIVER");
        Assert.False(Receive(receiver, "Q", noDataPhrase: true).DataAvailable);
        Assert.Empty(bell.Limits);
        Assert.Empty(Waits());
    }

    [Theory]
    [InlineData(null, 30)]
    [InlineData("  ", 30)]
    [InlineData("1", 1)]
    [InlineData(" 86400 ", 86400)]
    [InlineData("Infinite", -1)]
    public void TheBackstopSetting_IsReadAsItIsDocumented(string? value, int seconds) =>
        Assert.Equal(seconds < 0 ? Timeout.InfiniteTimeSpan : TimeSpan.FromSeconds(seconds), MessageBackstop.Parse(value));

    [Theory]
    [InlineData("0")]
    [InlineData("-1")]
    [InlineData("86401")]
    [InlineData("1.5")]
    [InlineData("never")]
    public void ABackstopSettingThatCannotBeRead_StopsTheRun(string value) =>
        Assert.Contains("WISEOWL_COBOL_MCS_BACKSTOP='" + value + "'", Assert.Throws<CobolImplementorFatalException>(() => MessageBackstop.Parse(value)).Message, StringComparison.Ordinal);

    // ── The socket bell ────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The longest a step of a working bell may take before the test calls it a hang; no result depends on it.</summary>
    private static readonly TimeSpan Guard = TimeSpan.FromMilliseconds(ObservationBudget.UnitMs);

    private MessageBell Bell(McsSocketDirectory sockets)
    {
        var bell = new MessageBell(_root, McsSocketDirectory.NewRunId(), _ => sockets);
        _open.Add(bell);
        return bell;
    }

    private static McsSocketDirectory Sockets() => McsSocketDirectory.Resolve(McsSocketDirectory.NewRunId());

    [Fact]
    public void TheSocketBell_KeepsARingThatComesBeforeTheWait_AndOneWakeTakesThemAll()
    {
        var sockets = Sockets();
        MessageBell waiter = Bell(sockets), ringer = Bell(sockets);
        string path = waiter.Bind()!;
        Assert.Equal(path, waiter.Bind());
        Assert.Equal(Path.Combine(sockets.Path, "bell"), Path.GetDirectoryName(path));
        for (int i = 0; i < 3; i++) Assert.True(ringer.Ring(path));
        Assert.True(waiter.Wait(Guard));
        Assert.False(waiter.Wait(TimeSpan.FromMilliseconds(1)));
        Assert.True(ringer.Ring(path));
        Assert.True(waiter.Wait(Guard));
    }

    [Fact]
    public void TheSocketBell_EndsAWaitThatHasBegun()
    {
        var sockets = Sockets();
        MessageBell waiter = Bell(sockets), ringer = Bell(sockets);
        string path = waiter.Bind()!;
        bool woken = false;
        var waiting = new Thread(() => woken = waiter.Wait(Timeout.InfiniteTimeSpan)) { IsBackground = true };
        waiting.Start();
        while (waiting.ThreadState.HasFlag(System.Threading.ThreadState.Unstarted)) Thread.Yield();
        Assert.True(ringer.Ring(path));
        Assert.True(waiting.Join(Guard), "a ring did not end the wait");
        Assert.True(woken);
    }

    /// <summary>A run unit that does not take its rings is never waited for: its backlog fills, each further ring is still answered as delivered, and the first wait wakes.</summary>
    [Fact]
    public void ARingToAFullBacklog_CountsAsDelivered_AndTheOwnerStillWakes()
    {
        var sockets = Sockets();
        MessageBell waiter = Bell(sockets), ringer = Bell(sockets);
        string path = waiter.Bind()!;
        for (int i = 0; i < 64; i++) Assert.True(ringer.Ring(path), $"ring {i}");
        Assert.True(waiter.Wait(Guard));
    }

    /// <summary>What a killed run unit leaves is a file nobody listens at; the ring says so, and at once.</summary>
    [Fact]
    public void ARingToADeadRunUnit_IsNotDelivered()
    {
        var sockets = Sockets();
        MessageBell ringer = Bell(sockets);
        string bound = Path.Combine(sockets.Path, "bound"), dead = Path.Combine(sockets.Path, "dead");
        using (var socket = new Socket(AddressFamily.Unix, SocketType.Stream, ProtocolType.Unspecified))
        {
            socket.Bind(new UnixDomainSocketEndPoint(bound));
            socket.Listen(1);
            File.Move(bound, dead);   // .NET deletes the file a socket was bound at when the socket closes; a killed process deletes none
        }
        Assert.True(File.Exists(dead));
        Assert.False(ringer.Ring(dead));
        Assert.False(ringer.Ring(Path.Combine(sockets.Path, "never")));
        Assert.False(ringer.Ring(Path.Combine(sockets.Path, new string('x', 200))));
        File.Delete(dead);
        sockets.RetireEmptyFolders();
    }

    [Fact]
    public void AHostThatRefusesTheSocketDirectory_GivesNoBell()
    {
        using var bell = new MessageBell(_root, McsSocketDirectory.NewRunId(), _ => throw new McsSocketDirectoryRefusedException("refused"));
        Assert.Null(bell.Bind());
        Assert.False(bell.Wait(TimeSpan.FromMilliseconds(1)));
        using var tooLong = new MessageBell(_root, McsSocketDirectory.NewRunId(), _ => McsSocketDirectory.Under(Path.Combine(_root, new string('d', 120)) + Path.DirectorySeparatorChar));
        Assert.Null(tooLong.Bind());
    }

    /// <summary>The last bell of an MCS takes the socket directory with it, and leaves it while another run unit's entry is there.</summary>
    [Fact]
    public void TheLastBell_TakesTheSocketDirectoryAway()
    {
        var sockets = Sockets();
        MessageBell first = Bell(sockets), second = Bell(sockets);
        string kept = second.Bind()!;
        Assert.NotNull(first.Bind());
        first.Dispose();
        Assert.True(File.Exists(kept));
        second.Dispose();
        Assert.False(Directory.Exists(sockets.Path));
        Assert.NotNull(first.Bind());   // a bell that is bound again makes the directory again
        first.Dispose();
        Assert.False(Directory.Exists(sockets.Path));
    }
}
