// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>What happens to the run unit or its medium while a scenario runs.</summary>
internal enum FaultKind
{
    /// <summary>The run unit dies at or just after an operation of the medium; the medium keeps what it was given.</summary>
    Death,

    /// <summary>The run unit dies and the medium loses any part of what was written since the last sync.</summary>
    PowerFailure,

    /// <summary>The host refuses one write or one growth of the file.</summary>
    RefusedWrite,

    /// <summary>The host refuses one sync.</summary>
    RefusedSync,

    /// <summary>The medium has no room for one page more, until somebody makes room.</summary>
    FullMedium,

    /// <summary>The medium has no room for one page more, and then the power fails.</summary>
    PowerFailureWhenFull,
}

/// <summary>
/// One scenario over the fault medium: faults meet its statements at random operations, again and again, and after each the file is opened by a new run unit
/// (which can die at it too) and has to be what the reference says it can be:
/// <list type="bullet">
/// <item>after a death: every statement that was answered is there, and the one that was not is there whole or not at all;</item>
/// <item>after a power failure: the file is as after some statement, and not before the last sync that was answered;</item>
/// <item>after a death in the recovery: the file is what the recovery had made of it without that death;</item>
/// <item>after a refusal: the statement that was told '30' (or '24', '34') is there whole or not at all, and everything before it is there;</item>
/// <item>under commit control, all of this is said of the last COMMIT, and what a COMMIT has answered no power failure takes back.</item>
/// </list>
/// In half of the scenarios the host takes its time over a sync that a checkpoint between statements began: some statements later it answers, and with a refusal
/// where that is the fault; the statement that is told of it is then not the one that began it.
/// Then the scenario goes on from that state, each answer compared with the reference's, so that a file that only looks right does not pass.
/// </summary>
internal sealed class FaultProof
{
    private readonly ScenarioGenerator _generator;
    private readonly Scenario _scenario;
    private readonly FaultKind _kind;
    private readonly Random _random;
    private readonly MemoryPageMedium _pages = new();
    private readonly ReferenceSide _reference;
    private readonly EngineSide _engine;
    private readonly int _audit;
    private readonly StringBuilder _told = new();

    /// <summary>The committed states of the file after each statement since the oldest a power failure can bring back; the last is the state now.</summary>
    private readonly List<ReferenceRecord[]> _states = [];

    private readonly bool _lying;
    private ProofMedium? _medium;

    /// <summary>The pages of the store's cache: so few that some changes make a checkpoint, and the changes that a store lets wait for one are four times as many.</summary>
    private const int CachePages = 8;

    /// <summary>The syncs the store waited for: each promises something. One that a checkpoint between statements begins promises nothing.</summary>
    private int _syncs;

    /// <summary>Whether a death is one of the power.</summary>
    private bool LosesPower => _kind is FaultKind.PowerFailure or FaultKind.PowerFailureWhenFull;

    /// <summary>Whether the host lets a sync wait that the store does not wait for.</summary>
    private bool Late => _scenario.Seed / 2 % 2 == 0;

    private FaultProof(ScenarioGenerator generator, FaultKind kind, string host, bool lying)
    {
        var scenario = generator.Scenario;
        _generator = generator;
        _lying = lying;
        _scenario = scenario;
        _kind = kind;
        _random = new Random(scenario.Seed * 31 + (int)kind);
        _audit = scenario.Connectors.Length - 1;
        _reference = generator.Reference;
        _engine = new EngineSide(scenario, host, (_, _) => _medium ??= NewMedium(), CachePages);
    }

    /// <summary>The faults that met an operation, and the times an OPEN after a fault was itself the victim of one.</summary>
    public int Faults { get; private set; }

    public int FaultsInRecovery { get; private set; }

    /// <summary>The statements and the faults so far.</summary>
    public string Told => _told.ToString();

    /// <summary>Run the scenario of <paramref name="seed"/> with faults of one kind. Answers what went wrong, or null. A medium that is
    /// <paramref name="lying"/> answers every sync and makes none: no store can keep its word over it, so the proof has to notice.</summary>
    public static string? Run(int seed, ScenarioKind scenarioKind, FaultKind kind, int steps, out FaultProof proof, bool lying = false)
    {
        var generator = new ScenarioGenerator(seed, scenarioKind);
        var scenario = generator.Scenario;
        string host = FileHarness.Tmp($"proof-fault-{seed}");
        proof = new FaultProof(generator, kind, host, lying);
        string? wrong;
        try { wrong = proof.RunAll(steps); }
        catch (Exception e) when (e is not OutOfMemoryException) { wrong = e.ToString(); }
        try { proof.Bury(); }
        catch (Exception e) when (e is not OutOfMemoryException) { wrong ??= $"the last CLOSE: {e}"; }
        finally { FileHarness.TryDelete(host); }
        return wrong is null ? null : $"seed {seed}, {scenarioKind}, {kind}: {wrong}\n{Describe(scenario)}{proof._told}";
    }

    private static string Describe(Scenario s) => $"  {(s.Shape.Indexed ? $"indexed file, {s.Shape.Keys.Length} keys" : "relative file")}, records of {s.Shape.Minimum} to {s.Shape.Maximum} bytes, {s.Connectors[0]}\n";

    private ProofMedium NewMedium() => NewMedium(_pages);

    private ProofMedium NewMedium(MemoryPageMedium pages)
    {
        var handle = pages.Open($"life {Faults}.{FaultsInRecovery}");
        handle.Maps = _scenario.Seed % 2 == 0;
        return new ProofMedium(handle, () => { _syncs++; return !_lying; });
    }

    private string? RunAll(int steps)
    {
        // the file is there before the first fault: what a death leaves of a file's creation is not a question about its records
        foreach (var step in (Step[])[new(Verb.Open, _audit, FileOpenMode.Output), new(Verb.Close, _audit)])
            if (_reference.Run(step) != _engine.Run(step)) return "the file cannot be created";
        _states.Add([.. _reference.Committed]);
        int next = _random.Next(1, 12);   // the statement before which the next fault is prepared
        for (int i = 1; i <= steps; i++)
        {
            var step = _generator.Next();
            if (Replaces(step) || !_reference.Judges(step)) continue;
            if (_medium is { Armed: false } medium && i >= next)
            {
                medium.Arm(_kind, _random);
                _told.AppendLine($"    -- {_kind} is on its way");
            }
            if (Execute(step) is { } wrong) return wrong;
            // A run unit waits for the checkpoint of a shared file after the statement has its answer: the next one says that it was refused.
            if (_medium is { Fired: true } met && Store is { IsLost: true }) met.OweTheRefusal();
            if (_medium is { Armed: true, Fired: false } or { Owed: true }) continue;
            _medium?.Heal();
            if (i >= next) next = i + _random.Next(1, 12);
            // Each page has one owner, or a later checkpoint writes over one that is in use.
            if (Store is { IsLost: false } store) store.Account();
        }
        return null;
    }

    /// <summary>An OPEN OUTPUT of the file under commit control is journaled beside the file and not on its medium.</summary>
    private bool Replaces(Step step) => step.Verb is Verb.Open && step.Mode is FileOpenMode.Output && _scenario.Connectors[step.Connector].CommitControlled;

    /// <summary>One statement on both sides, and what a fault made of it. The answer is what is wrong.</summary>
    private string? Execute(Step step)
    {
        int syncs = _syncs;
        bool ofRecord = step.Verb is not (Verb.Open or Verb.Close or Verb.Commit or Verb.Rollback);
        if (!ofRecord || _random.Next(6) == 0 || Changed > 2 * CachePages) AnswerSync();
        if (_medium is not null) _medium.Holds = Late && ofRecord;
        var got = _engine.Run(step);
        if (_medium is not null) _medium.Holds = false;
        bool died = _medium is { Dead: true };
        var expected = _reference.Run(step);
        _told.AppendLine($"    {step.Show(_scenario.Shape)} -> {(died ? "death" : got.ToString())}{(got == expected ? "" : $"   (reference {expected})")}");
        _states.Add([.. _reference.Committed]);

        if (LosesPower && !died && _medium is { Fired: false, Armed: true } && _random.Next(8) == 0) died = true;   // between two statements
        if (!died && got == expected)
        {
            // what a sync was asked for stands: the state before the statement that asked, and of a COMMIT its own
            if (_syncs > syncs) _states.RemoveRange(0, step.Verb is Verb.Commit ? _states.Count - 1 : _states.Count - 2);
            return null;
        }
        if (!died && !(_medium is { Fired: true } or { HadNoRoom: true } && Refused(step, got))) return $"{step.Show(_scenario.Shape)} answered {got}, the reference {expected}";

        Faults++;
        bool powerFailure = died && LosesPower;
        if (died)
        {
            Bury();
            if (powerFailure) FailPower();
        }
        else
        {
            AnswerSync();
            if (_kind is FaultKind.FullMedium && !_scenario.Connectors[0].CommitControlled)
            {
                _engine.Run(new Step(Verb.Close, step.Connector));
                if (Contents(FileOpenMode.Input) is var (whileFull, refusedWhileFull) && (refusedWhileFull ?? Unknown(whileFull!, 2)) is { } lost) return $"on the full medium: {lost}";
            }
            _medium!.Heal();
            if (_scenario.Connectors[0].CommitControlled) _engine.Run(new Step(Verb.Rollback, step.Connector));
            _engine.Run(new Step(Verb.Close, step.Connector));
            if (_scenario.Connectors[0].CommitControlled) _engine.Run(new Step(Verb.Commit, step.Connector));
            if (_random.Next(2) == 0) Bury();   // else the run unit that was refused goes on
        }
        return Recover(powerFailure);
    }

    /// <summary>The host answers the sync that it let wait; the statements that wait for it come after.</summary>
    private void AnswerSync()
    {
        if (_medium is not { Held: true } waiting) return;
        waiting.AnswerSync();
        _told.AppendLine($"    -- the host answers a sync{(waiting.Owed ? ": refused" : "")}");
    }

    private PagedFile? Store => _engine.Unit(_scenario.RunUnits[0]).PagedStoreOf(EngineSide.NameOf(0));

    /// <summary>The pages that wait for the next checkpoint.</summary>
    private int Changed => Store?.Dirty ?? 0;

    /// <summary>Whether an answer says that the host refused something.</summary>
    private static bool Refused(Step step, Answer got) => step.Verb is Verb.Commit or Verb.Rollback ? got.Status.Length > 0 : got.Status[0] == '3' || got.Status == "24";

    /// <summary>What a run unit that dies no more finds in the file as it is now, on a copy of it.</summary>
    private (string[][]? ByKey, string? Refused) FoundInACopy()
    {
        _medium = NewMedium(MemoryPageMedium.Holding(_pages.Contents()));
        var found = Contents(FileOpenMode.IO);
        Bury();
        return found;
    }

    /// <summary>The next run unit opens the file, and it is one of the states it can be. Whether the last statement is there is decided when its run unit is dead: a death in the recovery
    /// after it changes nothing of that.</summary>
    private string? Recover(bool powerFailure)
    {
        string[][]? decided = null;
        while (_random.Next(2) == 0)
        {
            Bury();
            if (decided is null && FoundInACopy() is var (found, refusedFirst) && (decided = found) is null) return refusedFirst;
            _medium = NewMedium();
            _medium.Arm(FaultKind.Death, _random);
            _engine.Run(new Step(Verb.Open, _audit, FileOpenMode.IO));
            _engine.Run(new Step(Verb.Close, _audit));
            if (!_medium.Dead) break;
            FaultsInRecovery++;
            Bury();
            if (powerFailure) FailPower();
        }
        _medium?.Heal();
        if (Contents(FileOpenMode.IO) is var (contents, refused) && refused is not null) return refused;
        if (decided is not null && !decided.Zip(contents!).All(static each => each.First.AsSpan().SequenceEqual(each.Second)))
            return $"a death in the recovery changed what the recovery finds: {decided[0].Length} records by the prime key before it, {contents![0].Length} after, or others";
        int possible = powerFailure ? _states.Count : 2;
        if (Unknown(contents!, possible) is { } wrong) return wrong;

        int now = _states.FindLastIndex(s => Same(contents!, s));
        _told.AppendLine($"    -- {_kind}: the file is as after {_states.Count - 1 - now} statement(s) less");
        _states.RemoveRange(now + 1, _states.Count - now - 1);
        _reference.Restart(_states[now]);
        return null;
    }

    private void FailPower()
    {
        double kept = _random.Next(4) * 0.33;
        _pages.PowerLoss(_ => _random.NextDouble() < kept);
    }

    /// <summary>The run unit is gone; its medium takes nothing from it any more, and its handles are closed as the host closes them.</summary>
    private void Bury()
    {
        _medium?.Die();
        _engine.Forget();
        _pages.ViewsAreGone();
        _medium = null;
    }

    /// <summary>The file by every key, forwards; that it is the same backwards is asked too.</summary>
    private (string[][]? ByKey, string? Refused) Contents(FileOpenMode mode)
    {
        string opened = _engine.Run(new Step(Verb.Open, _audit, mode)).Status;
        if (opened != "00") return (null, $"the file cannot be opened: '{opened}'");
        try { return Read(_engine, _scenario.Shape, _audit); }
        finally { _engine.Run(new Step(Verb.Close, _audit)); }
    }

    /// <summary>Every record by every key of a file that is open for <paramref name="connector"/>: the images, in a relative file with their numbers.</summary>
    public static (string[][]? ByKey, string? Refused) Read(EngineSide engine, ReferenceShape shape, int connector)
    {
        var byKey = new string[Math.Max(1, shape.Keys.Length)][];
        for (int key = 0; key < byKey.Length; key++)
        {
            List<string>[] ways = [[], []];
            for (int way = 0; way < 2; way++)
            {
                if (engine.Run(KeyedComparison.ToTheEdge(shape, connector, key, back: way == 1)) is { Status: not ("00" or "23") and var start }) return (null, $"START by key {key}: '{start}'");
                while (engine.Run(new Step(way == 1 ? Verb.ReadPrevious : Verb.ReadNext, connector)) is var read && read.Status is not ("10" or "46"))
                {
                    if (read.Status[0] != '0') return (null, $"READ by key {key}: '{read.Status}'");
                    ways[way].Add(shape.Indexed ? read.Record! : $"{read.Number}:{read.Record}");
                }
            }
            ways[1].Reverse();
            if (!ways[0].SequenceEqual(ways[1])) return (null, $"by key {key} the file has {ways[0].Count} records forwards and {ways[1].Count} backwards, or in another order");
            byKey[key] = [.. ways[0]];
        }
        return (byKey, null);
    }

    private bool Same(string[][] contents, ReferenceRecord[] state)
    {
        for (int key = 0; key < contents.Length; key++)
            if (!contents[key].AsSpan().SequenceEqual(_reference.File.InOrder(state, key))) return false;
        return true;
    }

    /// <summary>What is wrong when the contents are none of the last <paramref name="possible"/> states.</summary>
    private string? Unknown(string[][] contents, int possible)
    {
        if (_states.TakeLast(possible).Any(s => Same(contents, s))) return null;
        int older = _states.FindLastIndex(s => Same(contents, s));
        string file = older >= 0 ? $"as after {_states.Count - 1 - older} statements less" : $"as after no statement ({contents[0].Length} records by the prime key; "
            + $"{string.Join(", ", _states.TakeLast(possible).Select(s => _reference.File.InOrder(s, 0).Length))} expected)";
        return $"the file is {file}, and only the last {possible} states are possible";
    }
}

/// <summary>A run unit's medium in the fault proof: the fault medium's handle, which can be full. A death is that the medium takes nothing from the run unit from
/// that operation on: what a dead process does no more and what a living one does in vain are the same to the file, and a run unit that lives on can close its
/// handles.</summary>
/// <param name="handle">The handle.</param>
/// <param name="syncs">Asked at every sync; answers whether it is passed on.</param>
internal sealed class ProofMedium(MemoryPageMedium.Handle handle, Func<bool> syncs) : IPageMedium
{
    private long _room = long.MaxValue;
    private bool _refuseSync;

    /// <summary>Whether a fault waits for its operation or has met it.</summary>
    public bool Armed { get; private set; }

    /// <summary>Whether the fault has met its operation.</summary>
    public bool Fired { get; private set; }

    /// <summary>Whether the medium was asked for more room than it has. The store can do without, so no statement has to say so.</summary>
    public bool HadNoRoom { get; private set; }

    /// <summary>Let a fault meet one of the next operations.</summary>
    public void Arm(FaultKind kind, Random random)
    {
        Armed = true;
        Fired = false;
        _refuseSync = kind is FaultKind.RefusedSync;
        int at = random.Next(1, random.Next(2) == 0 ? 4 : 20);   // soon, or in the middle of a checkpoint
        var how = random.Next(2) == 0 ? MemoryPageMedium.Fault.Death : MemoryPageMedium.Fault.DeathAfter;
        switch (kind)
        {
            case FaultKind.Death or FaultKind.PowerFailure when handle.Maps && random.Next(3) == 0: handle.FaultAtStore(random.Next(1, 6), how); break;
            case FaultKind.Death or FaultKind.PowerFailure: handle.FaultAtOperation(at, how); break;
            case FaultKind.RefusedWrite: handle.FaultAtWrite(at, MemoryPageMedium.Fault.Refuse); break;
            case FaultKind.RefusedSync: handle.FaultAtSync(random.Next(1, 3), MemoryPageMedium.Fault.Refuse); break;
            case FaultKind.FullMedium: _room = handle.Length; break;
            case FaultKind.PowerFailureWhenFull:
                _room = handle.Length;
                handle.FaultAtOperation(random.Next(1, 60), how);
                break;
            default: throw new ArgumentOutOfRangeException(nameof(kind));
        }
    }

    public void Heal()
    {
        handle.Heal();
        (_room, Armed, Owed, HadNoRoom) = (long.MaxValue, false, false, false);
    }

    /// <summary>Whether a sync that the store begins and does not wait for is answered only by <see cref="AnswerSync"/>.</summary>
    public bool Holds { get; set; }

    /// <summary>Whether such a sync has no answer yet.</summary>
    public bool Held { get; private set; }

    /// <summary>Whether it was refused, and no statement has said so yet.</summary>
    public bool Owed { get; private set; }

    /// <summary>The store met the refusal, and no statement has said so yet.</summary>
    public void OweTheRefusal() => Owed = true;

    /// <summary>The host answers the sync, with a refusal where that is the fault that waits.</summary>
    public void AnswerSync()
    {
        bool refused = _refuseSync && Armed && !Fired;
        if (refused) Fired = Owed = true;
        Held = false;
        bool fired = Fired;
        handle.Answer(refused);
        Owed |= Fired && !fired && !Dead;   // what is written before the sync can be refused too
    }

    public Task BeginSync(Action? before)
    {
        if (Dead) return Task.CompletedTask;
        if (!Holds)
        {
            before?.Invoke();
            Do(handle.Sync);
            return Task.CompletedTask;
        }
        Held = true;
        handle.HoldSyncs = true;
        try { return handle.BeginSync(before); }
        finally { handle.HoldSyncs = false; }
    }

    /// <summary>Whether the run unit is dead.</summary>
    public bool Dead { get; private set; }

    public void Die()
    {
        Dead = true;
        if (!Held) return;
        Held = false;
        handle.Answer(refused: true);   // nobody waits for it any more, and nothing became durable by it
    }

    public long Length => handle.Length;

    public void Read(uint page, Span<byte> destination) => handle.Medium.Snapshot(page).CopyTo(destination);

    public void ReadAt(long offset, Span<byte> destination) => PageWiseMedium.ReadAt(this, offset, destination);

    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        if (Dead) return;
        NeedsRoom((page + 1L) * PageHeader.PageSize);
        var bytes = source.ToArray();
        Do(() => handle.Write(page, bytes));
    }

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

    public void WriteAt(long offset, ReadOnlySpan<byte> source)
    {
        if (Dead) return;
        NeedsRoom(offset + source.Length);
        var bytes = source.ToArray();
        Do(() => handle.WriteAt(offset, bytes));
    }

    public void Allocate(long length)
    {
        if (Dead) return;
        NeedsRoom(length);
        Do(() => handle.Allocate(length));
    }

    public ILogView? Map(long offset, int length, int? storedFrom) => Dead || handle.Map(offset, length, storedFrom) is not { } view ? null : new View(this, view);

    public void Sync() => Do(() =>
    {
        if (syncs()) handle.Sync();
    });

    public void SetLength(long bytes) => Do(() => handle.SetLength(bytes));

    private void NeedsRoom(long end)
    {
        if (end <= _room) return;
        AnswerBeforeRefusing();
        HadNoRoom = true;
        throw new IOException("simulated full medium");
    }

    private void Do(Action operation)
    {
        if (Dead) return;
        try { operation(); }
        catch (SimulatedDeath)
        {
            Fired = true;
            Die();
        }
        catch (IOException)
        {
            Fired = true;
            AnswerBeforeRefusing();
            throw;
        }
    }

    /// <summary>A statement that finds no room, or whose log cannot go on in another segment, waits for the checkpoint on its way and tries again, and the proof has one thread.</summary>
    private void AnswerBeforeRefusing()
    {
        if (Held) AnswerSync();
    }

    private sealed class View(ProofMedium medium, ILogView view) : ILogView
    {
        public void Write(int at, ReadOnlySpan<byte> source)
        {
            var bytes = source.ToArray();
            medium.Do(() => view.Write(at, bytes));
        }

        public void Read(int at, Span<byte> destination) => view.Read(at, destination);

        public void Flush() => medium.Do(view.Flush);

        public void Dispose() => view.Dispose();
    }
}
