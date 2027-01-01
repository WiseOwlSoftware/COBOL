// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Reflection;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>What a deviation from the plain course of a run costs, and what a search may spend on one run.</summary>
/// <param name="Switches">A run unit that could go on is stopped, and another one goes on.</param>
/// <param name="Deaths">A run unit is killed.</param>
/// <param name="Refusals">The host refuses an operation.</param>
/// <param name="PowerFailures">The power fails.</param>
/// <param name="Survivors">A part of what was not synced is on the medium though the rest is not, or the other way round; or that changes from one part on.</param>
internal readonly record struct Budget(int Switches = 0, int Deaths = 0, int Refusals = 0, int PowerFailures = 0, int Survivors = 0)
{
    internal Budget Plus(Budget b) => new(Switches + b.Switches, Deaths + b.Deaths, Refusals + b.Refusals, PowerFailures + b.PowerFailures, Survivors + b.Survivors);

    internal bool Covers(Budget b) =>
        b.Switches <= Switches && b.Deaths <= Deaths && b.Refusals <= Refusals && b.PowerFailures <= PowerFailures && b.Survivors <= Survivors;
}

/// <summary>
/// A run, as the decisions that were not the plain ones. It can be run again. A search tells them by their numbers. A test that keeps one tells them by their names, which a change of the runtime
/// leaves as they are as long as the step itself is there: <c>D: sync log#0 [2] -> refused</c> is the second time that D was about to sync the first log.
/// </summary>
internal sealed record Schedule((int At, int Option)[] Deviations, (string At, string Option)[] Named)
{
    internal static readonly Schedule Plain = new([], []);

    internal Schedule With(int at, int option) => new([.. Deviations, (at, option)], []);

    /// <inheritdoc/>
    public override string ToString() => Deviations.Length == 0 ? "plain" : string.Join(' ', Deviations.Select(static d => $"{d.At}:{d.Option}"));

    internal static Schedule Parse(string text) =>
        text == "plain" ? Plain
        : text.Contains("->", StringComparison.Ordinal) ? new([], [.. text.Split("; ").Select(static d => d.Split(" -> ")).Select(static d => (d[0], d[1]))])
        : new([.. text.Split(' ').Select(static d => d.Split(':')).Select(static d => (int.Parse(d[0]), int.Parse(d[1])))], []);
}

/// <summary>The decisions of one run, in the order in which they are asked for. What the schedule does not say is the plain course: option 0, which costs nothing.</summary>
internal sealed class Decisions(Schedule schedule)
{
    private int _next;
    private readonly Dictionary<string, int> _times = [];
    private readonly List<string> _deviations = [];

    /// <summary>What each decision of the run could have been, by its costs, and a number for all that the run had done before it.</summary>
    internal List<(Budget[] Costs, int Before)> Made { get; } = [];

    /// <summary>Gives the number for what the run has done so far.</summary>
    internal Func<int> Before { get; set; } = static () => 0;

    /// <summary>The deviations by their names.</summary>
    internal string Names => string.Join("; ", _deviations);

    /// <summary>Decide what happens at <paramref name="at"/>, the name of this decision.</summary>
    internal int Of(string at, params (string Name, Budget Cost)[] options)
    {
        _times[at] = _times.GetValueOrDefault(at) + 1;
        string name = $"{at} [{_times[at]}]";
        int taken = 0;
        if (_next < schedule.Named.Length && schedule.Named[_next].At == name)
        {
            taken = Array.FindIndex(options, o => o.Name == schedule.Named[_next].Option);
            if (taken < 0) throw new InvalidOperationException($"at '{name}' there is no '{schedule.Named[_next].Option}', only {string.Join(", ", options.Select(static o => o.Name))}");
            _next++;
        }
        else if (_next < schedule.Deviations.Length && schedule.Deviations[_next].At == Made.Count) taken = schedule.Deviations[_next++].Option;
        if (taken >= options.Length) throw new InvalidOperationException($"decision {Made.Count} has {options.Length} options and the schedule takes number {taken}: the run did not repeat itself");
        if (taken > 0) _deviations.Add($"{name} -> {options[taken].Name}");
        Made.Add(([.. options.Select(static o => o.Cost)], Before()));
        return taken;
    }

    /// <summary>What the run did not come to of the schedule; null when it made every deviation. A power failure that finds fewer parts unsynced than the schedule names has nothing to decide for the rest.</summary>
    internal string? Missed =>
        _next < schedule.Named.Length && !schedule.Named[_next..].All(static d => d.At.StartsWith("a part [", StringComparison.Ordinal)) ? $"the run did not come to '{schedule.Named[_next].At}': look for the schedule anew"
        : _next < schedule.Deviations.Length ? "the run did not repeat itself" : null;
}

/// <summary>
/// Several run units that go on one at a time, each up to its next step at the host: a write (and the middle of one), a sync, a cut, a file that is opened to be written, renamed or deleted, a lock that
/// is taken or given back. Who goes on is a decision, and so is that a run unit dies, that the host refuses the step, and that the power fails. What a run unit does between two steps it does alone, so
/// a run with the same decisions is the same run.
/// <para>A run unit that waits (<see cref="SidecarLockFiles.PauseObserver"/>) goes on only after another one has given something back. When all wait, real time passes, because one of them may give up
/// (<see cref="LogLocks"/>); when that helps nobody within <see cref="Patience"/>, they wait for ever.</para>
/// </summary>
internal sealed class Interleaving(Decisions decisions, string directory, FaultHostMedium.Machine machine)
{
    private static readonly TimeSpan Patience = TimeSpan.FromSeconds(5);

    /// <summary>More steps than any run has: a run unit that does not come to an end.</summary>
    private const int MostSteps = 20_000;

    private readonly List<Actor> _actors = [];
    private readonly SemaphoreSlim _stopped = new(0);
    private readonly Dictionary<string, string> _aliases = [];
    private int _releases;
    /// <summary>The power has failed.</summary>
    internal bool HasLostPower { get; private set; }

    /// <summary>The host has refused one of them something.</summary>
    internal bool HasRefused { get; private set; }

    /// <summary>Whether another run unit than <paramref name="one"/> has not come to its end.</summary>
    internal bool HasOthersThan(Actor one) => _actors.Exists(a => a != one && a.IsAlive);

    private int _done;

    /// <summary>The steps of all run units so far: the time of a run.</summary>
    internal int Now { get; private set; }

    /// <summary>The steps, and whose they were.</summary>
    internal List<string> Trace { get; } = [];

    /// <summary>What went wrong with the run units themselves: a wait for ever, or an exception that is no answer of a statement.</summary>
    internal List<string> Failures { get; } = [];

    /// <summary>Run when the power fails, after the last run unit has gone: what is not on the run units' host medium loses what was not synced.</summary>
    internal Action<Func<bool>>? WhenThePowerFails { get; set; }

    private enum Order { Go, Refuse, Die }

    private enum State { Ready, Waiting, Ended, Dead }

    /// <summary>A run unit, on a thread and a host medium of its own.</summary>
    internal sealed class Actor
    {
        private readonly Interleaving _all;
        private readonly SemaphoreSlim _go = new(0);
        private readonly Thread _thread;
        private Order _order;
        private State _state;
        private int _seenReleases;
        private bool _hasBegun, _cannotDie;
        private readonly bool _mayDie;

        /// <summary>The files of whose refused syncs this run unit's process knows. <see cref="DoubtfulSyncs"/> is one for all of them here, and each has only its own in it while it goes on.</summary>
        private string[] _doubtful = [];

        private readonly List<(RegionLocks Locks, SafeFileHandle Handle)> _handles = [];

        internal Actor(Interleaving all, string name, bool mayDie, bool stopsAtReads, FaultHostMedium.Machine machine, Action<Actor> before, Action<Actor> program)
        {
            (_all, Name, _mayDie) = (all, name, mayDie);
            Medium = new()
            {
                On = machine,
                BeforeOperation = op =>
                {
                    Stop(op, canBeRefused: true);
                    if (op.StartsWith("sync ", StringComparison.Ordinal)) BeforeItSyncs?.Invoke(op["sync ".Length..]);
                },
                InAWrite = (op, canDie) =>
                {
                    _cannotDie = !canDie;
                    try { Stop((canDie ? "the second block of " : "the middle of ") + op, canBeRefused: false); }
                    finally { _cannotDie = false; }
                },
                BeforeARead = stopsAtReads ? op => Stop(op, canBeRefused: false) : null,
            };
            _thread = new(() => Run(before, program)) { IsBackground = true, Name = name };
        }

        internal string Name { get; }

        internal bool MayDie => _mayDie && IsAlive && !_cannotDie;

        internal FaultHostMedium Medium { get; }

        internal bool IsDead { get; private set; }

        /// <summary>The step it has stopped before.</summary>
        internal string Next { get; private set; } = "starts";

        /// <summary>How many times it syncs a log before it dies, whatever the decisions are.</summary>
        internal int LogSyncsToLive { get; set; } = int.MaxValue;

        internal bool IsToDie => IsAlive && LogSyncsToLive == 0;

        /// <summary>What a spoilt run unit does before it syncs the file of this name.</summary>
        internal Action<string>? BeforeItSyncs { get; set; }

        /// <summary>The lock it asked for last.</summary>
        internal string Asks { get; set; } = "";

        internal bool CanBeRefused { get; private set; }

        /// <summary>The host has refused it something.</summary>
        internal bool HasBeenRefused { get; set; }

        internal bool IsAlive => _state is State.Ready or State.Waiting;

        internal bool IsWaiting => _state is State.Waiting;

        internal bool CanGoOn => _state is State.Ready || (IsWaiting && _seenReleases < _all._releases);

        internal void Begin()
        {
            _thread.Start();
            _all.AwaitTheStop(this);
        }

        private void Run(Action<Actor> before, Action<Actor> program)
        {
            SidecarLockFiles.PauseObserver.Value = _ => Wait("waits");
            RetryDiscipline.PauseObserver.Value = _ => Wait("waits to try again");
            try
            {
                using var locks = HostRegionLocks.Forcing(new Locks(this, HostRegionLocks.HostOfThisProcess));
                using var columns = Medium.OwnColumnLocks();
                before(this);
                _hasBegun = true;
                Stop("starts", canBeRefused: false);
                program(this);
            }
            catch (Exception) when (IsDead) { }   // its death, or what its handles answer after that
            catch (Exception e) { _all.Failures.Add($"{Name} ended with {e}"); }
            _state = IsDead ? State.Dead : State.Ended;
            _all._releases++;
            _all._stopped.Release();
        }

        /// <summary>It is about to do <paramref name="step"/>.</summary>
        internal void Stop(string step, bool canBeRefused)
        {
            if (!_hasBegun) return;
            if (IsDead) throw new FaultHostMedium.Death();
            (Next, CanBeRefused, _state) = (step, canBeRefused, State.Ready);
            HandOver();
            if (step.Split(' ')[0] is "delete" or "retire" or "move") _all._releases++;
            if (step.StartsWith("sync log-", StringComparison.Ordinal)) LogSyncsToLive--;
        }

        private void Wait(string what)
        {
            if (IsDead) throw new FaultHostMedium.Death();
            (Next, CanBeRefused, _seenReleases, _state) = (what, false, _all._releases, State.Waiting);
            HandOver();
        }

        private void HandOver()
        {
            _all._stopped.Release();
            _go.Wait();
            switch (_order)
            {
                case Order.Refuse: throw new IOException($"the host refuses '{Next}'");
                case Order.Die:
                    IsDead = true;
                    Medium.Kill();
                    foreach (var (locks, handle) in _handles)   // those that it did not open through the medium
                    {
                        if (!handle.IsClosed) locks.Dispose();
                        handle.Dispose();
                    }
                    _all._releases++;
                    throw new FaultHostMedium.Death();
            }
        }

        internal void Go() => Obey(Order.Go);

        internal void Refuse() => Obey(Order.Refuse);

        internal void Die() => Obey(Order.Die);

        private void Obey(Order order)
        {
            _order = order;
            foreach (string key in _doubtful) Remember(key);
            _go.Release();
            _all.AwaitTheStop(this);
            if (!_all.HasRefused) return;
            _doubtful = [.. _all.KeysOfTheFiles().Where(DoubtfulSyncs.Has)];
            foreach (string key in _doubtful) DoubtfulSyncs.Forget(key);
        }

        /// <summary>It locks bytes of a file through <paramref name="handle"/>, and a death takes both.</summary>
        internal RegionLocks Has(RegionLocks locks, SafeFileHandle handle)
        {
            _handles.Add((locks, handle));
            return locks;
        }

        internal void HasGivenBack() => _all._releases++;

        internal string NameOf(string path) => _all.Alias(Path.GetFileName(path));
    }

    private static readonly HashSet<string> DoubtfulHere = (HashSet<string>)typeof(DoubtfulSyncs).GetField("Refused", BindingFlags.NonPublic | BindingFlags.Static)!.GetValue(null)!;

    private static void Remember(string key)
    {
        lock (DoubtfulHere) DoubtfulHere.Add(key);
    }

    private string[] KeysOfTheFiles() => [.. Directory.EnumerateFiles(directory, "*", SearchOption.AllDirectories).Select(static f => DoubtfulSyncs.KeyOf(HostFile.IdentityAt(f), f))];

    /// <summary>A name that is the same in every run for a file whose own is not.</summary>
    private string Alias(string operation)
    {
        int at = operation.LastIndexOf(' ') + 1;
        string name = operation[at..];
        if (name.Length < 20) return operation;
        if (!_aliases.TryGetValue(name, out string? alias))
        {
            string kind = name.Split('-')[0];
            _aliases[name] = alias = $"{kind}#{_aliases.Values.Count(a => a.StartsWith(kind, StringComparison.Ordinal))}";
        }
        return operation[..at] + alias;
    }

    /// <summary>A run unit that does <paramref name="before"/> before any other one begins, and then <paramref name="program"/>, step by step.</summary>
    internal void Add(string name, bool mayDie, bool stopsAtReads, Action<Actor> before, Action<Actor> program) => _actors.Add(new(this, name, mayDie, stopsAtReads, machine, before, program));

    private void AwaitTheStop(Actor actor)
    {
        if (!_stopped.Wait(TimeSpan.FromMinutes(2))) throw new TimeoutException($"{actor.Name} did not come back from '{actor.Next}' (after {string.Join("; ", Trace.TakeLast(10))})");
    }

    /// <summary>Run all of them to their ends. The first one goes first, until it ends, waits or is stopped.</summary>
    internal void Run()
    {
        decisions.Before = () => _done;
        foreach (var actor in _actors) actor.Begin();
        var current = _actors[0];
        while (_actors.Exists(static a => a.IsAlive))
        {
            if (Now > MostSteps)
            {
                Failures.Add("the run units do not come to an end");
                break;
            }
            if (!_actors.Exists(static a => a.CanGoOn))
            {
                if (!LetTimePass()) break;
                continue;
            }
            if (_actors.Find(static a => a.IsToDie) is { } doomed)
            {
                Do(doomed, static a => a.Die(), " DEAD BEFORE IT");
                continue;
            }
            bool goesOn = current.CanGoOn;
            if (!goesOn) current = _actors.Find(static a => a.CanGoOn)!;
            List<(string Name, Budget Cost, Action Do)> options = [("goes on", default, () => Do(current, static a => a.Go(), ""))];
            foreach (var other in _actors)
                if (other != current && other.CanGoOn) options.Add(($"{other.Name} goes on", new(Switches: goesOn ? 1 : 0), () => Do(current = other, static a => a.Go(), "")));
            if (current.CanBeRefused)
                options.Add(("refused", new(Refusals: 1), () =>
                {
                    HasRefused = current.HasBeenRefused = true;
                    Do(current, static a => a.Refuse(), " REFUSED");
                }));
            foreach (var one in _actors)
                if (one.MayDie) options.Add(($"{one.Name} dies", new(Deaths: 1), () => Do(one, static a => a.Die(), " DEAD BEFORE IT")));
            options.Add(("the power fails", new(PowerFailures: 1), FailThePower));
            options[decisions.Of($"{current.Name}: {Alias(current.Next)}", [.. options.Select(static o => (o.Name, o.Cost))])].Do();
        }
        if (!HasLostPower && Failures.Count == 0 && decisions.Of("the end", ("nothing", default), ("the power fails", new(PowerFailures: 1))) == 1) FailThePower();
        KillThemAll();
    }

    private void KillThemAll()
    {
        foreach (var actor in _actors)
            if (actor.IsAlive) actor.Die();
    }

    private void Do(Actor actor, Action<Actor> act, string note)
    {
        Now++;
        string step = $"{actor.Name}: {Alias(actor.Next)}{note}";
        Trace.Add(step);
        _done = HashCode.Combine(_done, step);
        act(actor);
    }

    /// <summary>Everybody waits. Each tries again and again while real time passes, until one of them gives something back. False when nobody does.</summary>
    private bool LetTimePass()
    {
        long started = Environment.TickCount64;
        int before = _releases;
        for (int round = 0; Environment.TickCount64 - started < Patience.TotalMilliseconds; round++)
        {
            if (round > 0) Thread.Sleep(5);   // at first somebody may only have paused before he tries again
            foreach (var actor in _actors)
            {
                if (!actor.IsAlive) continue;
                do actor.Go();
                while (_releases == before && actor.IsAlive && !actor.IsWaiting);
                if (_releases == before) continue;
                Trace.Add($"{actor.Name}: has waited in vain, and goes on");
                return true;
            }
        }
        Failures.Add($"they wait for ever: {string.Join(", ", _actors.Where(static a => a.IsAlive).Select(a => $"{a.Name} for {a.Asks}"))}");
        return false;
    }

    /// <summary>The medium has nothing of what was not synced, or all of it; and from that it may differ in single parts, or from one part on.</summary>
    private void FailThePower()
    {
        HasLostPower = true;
        Trace.Add("THE POWER FAILS");
        KillThemAll();
        bool usually = decisions.Of("what was not synced", ("is lost", default), ("is there", default)) == 1;
        bool Survives() => decisions.Of("a part", ("as the others", default), ("not as the others", new(Survivors: 1)), ("from here on not as before", new(Survivors: 1))) switch
        {
            0 => usually,
            1 => !usually,
            _ => usually = !usually,
        };
        _actors[0].Medium.FailPower(Survives);
        WhenThePowerFails?.Invoke(Survives);
    }

    /// <summary>The locks of the host, which a run unit takes one step at a time.</summary>
    private sealed class Locks(Actor actor, IRegionLockHost inner) : IRegionLockHost
    {
        public HoldCost HoldCost => inner.HoldCost;

        public RegionLocks Open(SafeFileHandle handle, string hostPath, bool writable) => new Endpoint(actor, actor.Has(inner.Open(handle, hostPath, writable), handle), writable, actor.NameOf(hostPath));
    }

    private sealed class Endpoint(Actor actor, RegionLocks inner, bool writable, string file) : RegionLocks(writable)
    {
        private readonly HashSet<long> _held = [];

        internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

        private static string NameOf(long offset) =>
            offset switch
        {
            HostRegionLocks.AppendByte => "the end",
            HostRegionLocks.LogLockByte => "the lock",
            _ => offset - HostRegionLocks.LogLineByte(1) + 1 is > 0 and <= HostRegionLocks.LastPlaceInTheLogLine and var place ? $"place {place}" : $"{offset:x}",
        };

        /// <summary>The places in the line but the next one are taken and given back in one step with what comes before, unless another one stands there.</summary>
        private void StopBefore(string what, long offset)
        {
            if (offset - HostRegionLocks.LogLineByte(1) is <= 0 or >= HostRegionLocks.LastPlaceInTheLogLine) actor.Stop($"{what} {NameOf(offset)} of {file}", canBeRefused: false);
        }

        internal override RegionLockResult Hold(long offset, bool exclusive, bool wait)
        {
            actor.Asks = $"{NameOf(offset)} of {file}";
            if (!_held.Contains(offset)) StopBefore("lock", offset);
            while (true)
            {
                var answer = inner.Hold(offset, exclusive, wait: false);
                if (answer is RegionLockResult.Ok) _held.Add(offset);
                if (answer is not RegionLockResult.Held || !wait) return answer;
                SidecarLockFiles.PauseObserver.Value!(1);
            }
        }

        internal override RegionLockResult HeldByAnother(long offset) => inner.HeldByAnother(offset);

        internal override void Release(long offset)
        {
            if (_held.Remove(offset) && !actor.IsDead) StopBefore("unlock", offset);
            if (!actor.IsDead) inner.Release(offset);
            actor.HasGivenBack();
        }

        public override void Dispose()
        {
            bool had = _held.Count > 0;
            _held.Clear();
            if (had && !actor.IsDead) actor.Stop($"unlock all of {file}", canBeRefused: false);
            if (!actor.IsDead) inner.Dispose();
            actor.HasGivenBack();
        }
    }
}
