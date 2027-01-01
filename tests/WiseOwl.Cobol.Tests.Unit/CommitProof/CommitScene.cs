// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>A run unit of a scene.</summary>
/// <param name="Name">One letter.</param>
/// <param name="Opens">The files it opens, in this order.</param>
/// <param name="Commits">The files that each of its COMMITs changes. Without one it reads each file from the first record to the last.</param>
/// <param name="MayDie">It is one that can be killed.</param>
/// <param name="IsOpenBefore">It has its files open before any other run unit begins.</param>
/// <param name="DiesDecided">It dies as soon as its first COMMIT is decided, when none of the files has it. All of them are sequential.</param>
internal sealed record UnitPlan(string Name, int[] Opens, int[][] Commits, bool MayDie = false, bool IsOpenBefore = false, bool DiesDecided = false)
{
    internal static UnitPlan Reads(string name, params int[] opens) => new(name, opens, []);
}

/// <summary>Files, and what some run units do to them. The files are in the order in which a COMMIT takes the locks of their logs, so the log of the first one of a COMMIT decides.</summary>
/// <param name="Files">The organization of each file.</param>
/// <param name="Units">The run units, the one that goes first before the others.</param>
/// <param name="Rewrites">Each COMMIT changes a record of its own that was there before; else it adds one.</param>
/// <param name="AreEndsInOrder">A COMMIT takes the ends of the files in the same order as the locks; else in the opposite one.</param>
/// <param name="StopsAtReads">A run unit is stopped before it reads, too.</param>
/// <param name="Fill">How many records each file has before the first.</param>
/// <param name="PerCommit">How many records of a file a COMMIT changes.</param>
/// <param name="IsSpoilt">Who only reads does what nobody may: where he asks the log of another file what was decided, he cuts off what stands behind its last whole unit.</param>
internal sealed record CommitScene(FileOrg[] Files, UnitPlan[] Units, bool Rewrites = false, bool AreEndsInOrder = true, bool StopsAtReads = false, int Fill = 0, int PerCommit = 1, bool IsSpoilt = false)
{
    internal static FileOrg[] Plain(int count) => [.. Enumerable.Repeat(FileOrg.Sequential, count)];
}

/// <summary>What came of one run.</summary>
/// <param name="Decisions">Its decisions.</param>
/// <param name="Wrong">What is wrong with it; empty when nothing is.</param>
/// <param name="Trace">The steps.</param>
internal sealed record RunResult(Decisions Decisions, IReadOnlyList<string> Wrong, IReadOnlyList<string> Trace);

/// <summary>
/// One run of a scene, and the judgement of it. §2023:14.9.7.4 GR3: a COMMIT that was answered is in all its files, whole, and stays there; §2023:9.1.18.5 and §2023:14.9.36.4 GR3: one whose run unit
/// died before the answer, or that was refused and rolled back, is in all of them or in none, and refused in none. Nobody else's COMMIT, OPEN, WRITE or CLOSE is refused for it, nobody waits for
/// ever, a program that opens a file finds every COMMIT that was answered before, and when the last one has gone nothing is left beside the files.
/// </summary>
internal sealed class CommitRun
{
    private enum Answer { None, Committed, RolledBack, Unknown }

    private sealed class Commit(UnitPlan unit, int[] files, int record, int records)
    {
        internal string Name { get; } = $"{unit.Name}{record % 10}";

        internal int[] Files { get; } = files;

        /// <summary>The numbers of its records, the same in each file.</summary>
        internal int[] Records { get; } = [.. Enumerable.Range(0, records).Select(i => record + (100 * i))];

        internal int Started { get; set; } = int.MaxValue;

        internal int Answered { get; set; } = int.MaxValue;

        internal Answer Answer { get; set; }
    }

    private const string Seed = "SEED", Changed = "DONE";

    private readonly CommitScene _scene;
    private readonly Schedule _schedule;
    private readonly string _directory = ScratchDirectory.Create("interleaved-");
    private readonly FaultHostMedium.Machine _machine = new();
    private readonly MemoryPageMedium?[] _pages;
    private readonly string[] _paths;
    private readonly List<Commit> _commits = [];
    private readonly List<string> _wrong = [];

    /// <summary>What the run units have read in plain files, where nobody sees a change before its COMMIT, and who and where. In a keyed file a READ with IGNORING LOCK, as it is here, may find a record
    /// that is rolled back afterwards (§2023:14.9.30.4 GR12, §2023:D.2.5).</summary>
    private readonly List<(string Who, int File, List<string> Records)> _read = [];

    /// <summary>The records that are in every file before the first run unit begins.</summary>
    private readonly int[] _there;

    private CommitRun(CommitScene scene, Schedule schedule)
    {
        (_scene, _schedule) = (scene, schedule);
        _pages = [.. scene.Files.Select(static f => f is FileOrg.Sequential ? null : new MemoryPageMedium())];
        _paths = NamesInOrder();
        foreach (var (plan, unit) in scene.Units.Select(static (p, i) => (p, i))) _commits.AddRange(plan.Commits.Select((files, c) => new Commit(plan, files, RecordOf(unit, c), scene.PerCommit)));
        _there = [.. Enumerable.Range(1000, scene.Fill).Append(1), .. scene.Rewrites ? _commits.SelectMany(static c => c.Records) : []];
    }

    internal static RunResult Of(CommitScene scene, Schedule schedule)
    {
        var run = new CommitRun(scene, schedule);
        try { return run.Run(); }
        finally { ScratchDirectory.Remove(run._directory); }
    }

    private static string Name(int file) => $"F{file}";

    private static int RecordOf(int unit, int commit) => (10 * (unit + 1)) + commit + 1;

    /// <summary>Make the files, so that the locks of their logs and their identities, which say in what order a COMMIT takes the two, are as the scene wants them.</summary>
    private string[] NamesInOrder()
    {
        string[] names = [.. Enumerable.Range(0, _scene.Files.Length).Select(i => Path.Combine(_directory, $"f{i}.dat")).OrderBy(static f => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(f)))];
        string[] made = [.. names.Select(static n => n + ".new")];
        foreach (string file in made) File.WriteAllBytes(file, []);
        made = [.. made.OrderBy(static f => HostFile.IdentityAt(f), Comparer<PhysicalFileIdentity?>.Create(PhysicalFileIdentity.Order))];
        for (int i = 0; i < names.Length; i++) File.Move(made[_scene.AreEndsInOrder ? i : names.Length - 1 - i], names[i]);
        return names;
    }

    private RunResult Run()
    {
        var decisions = new Decisions(_schedule);
        var all = new Interleaving(decisions, _directory, _machine)
        {
            WhenThePowerFails = survives =>
            {
                foreach (var pages in _pages) pages?.PowerLoss(_ => survives());
            },
        };
        MakeTheContent();
        for (int unit = 0; unit < _scene.Units.Length; unit++) Add(all, unit);
        all.Run();
        _wrong.AddRange(all.Failures);
        if (!decisions.IsSpent) _wrong.Add("the run did not repeat itself");
        if (_wrong.Count == 0) Judge();
        return new(decisions, _wrong, all.Trace);
    }

    private void MakeTheContent()
    {
        var registry = Registry(new FaultHostMedium { On = _machine }, isCovered: false);
        for (int file = 0; file < _scene.Files.Length; file++)
        {
            Open(registry, file, FileOpenMode.Output);
            foreach (int n in _there) Require(registry, file, "WRITE", Write(registry, Name(file), _scene.Files[file], n, Seed));
        }
        registry.CloseAll();
        for (int file = 0; file < _scene.Files.Length; file++)   // what was there is on the medium
            if (_pages[file] is { } pages) pages.Open("seed").Sync();
            else using (var stream = new FaultHostMedium { On = _machine }.OpenAuxiliary(_paths[file], FileMode.Open, FileAccess.ReadWrite)) stream.Flush(flushToDisk: true);
        new FaultHostMedium { On = _machine }.SyncDirectory(_directory);
    }

    private FileRegistry Registry(FaultHostMedium medium, bool isCovered)
    {
        var registry = new FileRegistry { Medium = medium };
        for (int file = 0; file < _scene.Files.Length; file++)
        {
            Register(registry, Name(file), _paths[file], _scene.Files[file]);
            if (isCovered) registry.Transactions.RegisterCommitControl(Name(file));
        }
        return registry;
    }

    private void Open(FileRegistry registry, int file, FileOpenMode mode, Func<IPageMedium, IPageMedium>? stepping = null)
    {
        IPageMedium Pages(int of) => _pages[of]!.Open(Guid.NewGuid().ToString("N")) is var pages && stepping is not null ? stepping(pages) : pages;
        PageMediumObserver.AtPath = path => Array.IndexOf(_paths, path) is >= 0 and var of && _pages[of] is not null ? Pages(of) : null;
        if (_pages[file] is not null) PageMediumObserver.Value = _ => Pages(file);
        try { registry.OpenStatic(Name(file), mode); }
        finally { PageMediumObserver.Value = null; }
        Require(registry, file, $"OPEN {mode}", registry.Status(Name(file)));
    }

    /// <summary>A statement of a run unit that nothing has happened to was not successful.</summary>
    private sealed class RefusedStatement(string statement, int file, string status) : Exception($"{statement} of file {file} answered {status}")
    {
        /// <summary>Who asks a log whose sync the host has refused to another run unit needs its lock, and does not wait for it: the OPEN answers '30', and the next one asks again
        /// (<see cref="CommitAnswers.Ask"/>). Nothing else that happens to another one is a reason to refuse anything.</summary>
        internal bool IsForARefusalOfAnother => status == "30" && statement.StartsWith("OPEN", StringComparison.Ordinal);
    }

    private void Require(FileRegistry registry, int file, string statement, string status)
    {
        if (status != "00") throw new RefusedStatement(statement, file, status);
    }

    private void Add(Interleaving all, int unit)
    {
        var plan = _scene.Units[unit];
        var commits = _commits.Where(c => c.Name[0] == plan.Name[0]).ToList();
        FileRegistry registry = null!;
        Func<IPageMedium, IPageMedium> stepping = null!;
        void OpenThem()
        {
            foreach (int file in plan.Opens)
                Open(registry, file, commits.Count == 0 ? FileOpenMode.Input : _scene.Rewrites || _scene.Files[file] is not FileOrg.Sequential ? FileOpenMode.IO : FileOpenMode.Extend, stepping);
        }

        all.Add(plan.Name, plan.MayDie, _scene.StopsAtReads, actor =>
        {
            stepping = pages => new SteppingPageMedium(pages, actor.Stop, () => actor.IsDead);
            registry = Registry(actor.Medium, isCovered: commits.Count > 0);
            if (plan.DiesDecided) actor.LogSyncsToLive = commits[0].Files.Length;   // one for each section, and the last of them decides
            if (_scene.IsSpoilt && commits.Count == 0) actor.BeforeItSyncs = CutTheTornEnd;
            if (plan.IsOpenBefore) OpenThem();
        }, actor =>
        {
            try
            {
                int began = all.Now;
                if (!plan.IsOpenBefore) OpenThem();
                foreach (var commit in commits) Do(all, actor, registry, commit);
                if (commits.Count == 0)
                    foreach (int file in plan.Opens) SeeThatNothingIsMissing(plan.Name, file, Contents(registry, file), began);
                registry.CloseAll();
            }
            catch (RefusedStatement refused) when (!actor.IsDead)
            {
                if (!actor.HasBeenRefused && !(all.HasRefused && refused.IsForARefusalOfAnother)) _wrong.Add($"{plan.Name}: {refused.Message}");
                registry.Transactions.Rollback();
                registry.CloseAll();
            }
        });
    }

    private void Do(Interleaving all, Interleaving.Actor actor, FileRegistry registry, Commit commit)
    {
        foreach (int file in commit.Files)
            foreach (int n in commit.Records) Change(registry, file, n);
        commit.Started = all.Now;
        string? refused = registry.Transactions.Commit(out bool isDecided);
        commit.Answer = refused is null || isDecided ? Answer.Committed : Answer.Unknown;
        commit.Answered = all.Now;
        if (refused is null) return;
        if (!actor.HasBeenRefused) _wrong.Add($"COMMIT {commit.Name} was refused for {refused} ({registry.Status(refused)}), {(isDecided ? "decided" : "not decided")}");
        if (registry.Transactions.Rollback() is null && !isDecided) commit.Answer = Answer.RolledBack;
    }

    private void Change(FileRegistry registry, int file, int n)
    {
        var org = _scene.Files[file];
        if (!_scene.Rewrites)
        {
            Require(registry, file, "WRITE", Write(registry, Name(file), org, n, Changed));
            return;
        }
        string record = "";
        while (org is FileOrg.Sequential && record != Rec(n, Seed)) Require(registry, file, "READ", ReadAndWait(out record));
        Require(registry, file, "REWRITE", Rewrite(registry, Name(file), org, n, Changed));

        // A transaction keeps the lock of every record that it has read (§2023:9.1.16), so who reads behind it waits for its end.
        string ReadAndWait(out string record) => registry.ReadShared(Name(file), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.Forever, 0, out record);
    }

    /// <summary>Everything behind the last whole unit of the log goes.</summary>
    private void CutTheTornEnd(string log)
    {
        if (!log.StartsWith(TransactionLogFormat.LogPrefix, StringComparison.Ordinal)) return;
        string path = Directory.GetFiles(_directory, log, SearchOption.AllDirectories).Single();
        using var view = TransactionLogView.LookAt(HostMedium.Production, path)!;
        using var file = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
        file.SetLength(view.Length);
    }

    /// <summary>The records of a file, in its order.</summary>
    private List<string> Contents(FileRegistry registry, int file)
    {
        var records = new List<string>();
        while (true)
        {
            string status = ReadNext(registry, Name(file), out string record, ignoringLock: true);
            if (status == "10") return records;
            Require(registry, file, "READ", status);
            records.Add(record);
        }
    }

    private static bool IsIn(Commit commit, List<string> records) => commit.Records.All(n => records.Contains(Rec(n, Changed)));

    private void SeeThatNothingIsMissing(string who, int file, List<string> records, int began)
    {
        if (_scene.Files[file] is FileOrg.Sequential) _read.Add((who, file, records));
        foreach (var commit in _commits)
            if (commit.Answer is Answer.Committed && commit.Answered <= began && commit.Files.Contains(file) && !IsIn(commit, records))
                _wrong.Add($"{who} opened file {file} after COMMIT {commit.Name} was answered, and did not find it: {string.Join(' ', records)}");
    }

    private void Judge()
    {
        int count = _scene.Files.Length, first = _schedule.Deviations.Sum(static d => d.At) % count;
        var found = Found(first);
        if (found is null) return;
        string shown = string.Join(" | ", found.Select(static f => string.Join(' ', f.Where(static r => r[0] != '1'))));
        foreach (var (records, file) in found.Select(static (r, i) => (r, i)))
        {
            string[] changed = [.. _commits.Where(c => c.Files.Contains(file)).SelectMany(static c => c.Records).Select(static n => Rec(n, Changed))], there = [.. _there.Select(static n => Rec(n, Seed))];
            if (records.Except(changed).Except(there).Any()) _wrong.Add($"file {file} has what nobody wrote: {shown}");
            if (records.Distinct().Count() != records.Count) _wrong.Add($"file {file} has something twice: {shown}");
            if (_scene.Rewrites ? records.Count != there.Length : there.Except(records).Any()) _wrong.Add($"file {file} has not every record that was there: {shown}");
        }
        foreach (var commit in _commits)
        {
            int there = commit.Files.Count(f => IsIn(commit, found[f]));
            if (commit.Files.Any(f => !IsIn(commit, found[f]) && commit.Records.Any(n => found[f].Contains(Rec(n, Changed))))) _wrong.Add($"a part of COMMIT {commit.Name} is in a file: {shown}");
            if (there != 0 && there != commit.Files.Length) _wrong.Add($"COMMIT {commit.Name} is in {there} of its {commit.Files.Length} files: {shown}");
            else if (commit.Answer is Answer.Committed && there == 0) _wrong.Add($"COMMIT {commit.Name} was answered and is in no file: {shown}");
            else if (there == 0 && _read.Find(r => commit.Files.Contains(r.File) && commit.Records.Any(n => r.Records.Contains(Rec(n, Changed)))) is { Who: { } who } seen)
                _wrong.Add($"{who} has read COMMIT {commit.Name} in file {seen.File}, and it is in no file: {shown}");
            else if (commit.Answer is Answer.RolledBack && there > 0) _wrong.Add($"COMMIT {commit.Name} was refused and rolled back, and is there: {shown}");
            if (_scene.Rewrites) continue;
            foreach (var later in _commits)
                foreach (int file in commit.Files.Intersect(later.Files).Where(f => _scene.Files[f] is FileOrg.Sequential))
                    if (commit.Answered <= later.Started && later != commit && found[file].IndexOf(Rec(later.Records[0], Changed)) is >= 0 and var at && at < found[file].IndexOf(Rec(commit.Records[^1], Changed)))
                        _wrong.Add($"COMMIT {later.Name} is before COMMIT {commit.Name} in file {file}, which had been answered: {shown}");
        }
        string[] left = [.. Directory.EnumerateFileSystemEntries(_directory, "*", SearchOption.AllDirectories).Select(p => Path.GetRelativePath(_directory, p)).Where(static n => !n.EndsWith(".dat", StringComparison.Ordinal))];
        if (left.Length > 0) _wrong.Add($"left beside the files: {string.Join(", ", left)}");
        if (_wrong.Count == 0 && Found((first + 1) % count) is { } again && again.Zip(found).Any(static p => !p.First.SequenceEqual(p.Second)))
            _wrong.Add($"a second program finds something else than the first: {shown} // {string.Join(" | ", again.Select(static f => string.Join(' ', f)))}");
    }

    /// <summary>What a program finds that opens the files one after the other, <paramref name="first"/> first.</summary>
    private List<string>[]? Found(int first)
    {
        var found = new List<string>[_scene.Files.Length];
        try
        {
            for (int i = 0; i < found.Length; i++)
            {
                int file = (first + i) % found.Length;
                var registry = Registry(new FaultHostMedium { On = _machine }, isCovered: false);
                Open(registry, file, FileOpenMode.IO);
                found[file] = Contents(registry, file);
                registry.CloseAll();
            }
            return found;
        }
        catch (RefusedStatement refused)
        {
            _wrong.Add($"whoever comes afterwards: {refused.Message}");
            return null;
        }
        finally { PageMediumObserver.AtPath = null; }
    }
}

/// <summary>The pages of a store, whose every write, sync and truncation is a step of a run unit. Nothing of a dead one reaches them.</summary>
internal sealed class SteppingPageMedium(IPageMedium inner, Action<string, bool> step, Func<bool> isDead) : IPageMedium
{
    private void Do(string what, Action operation)
    {
        step(what, true);
        if (!isDead()) operation();
    }

    public long Length => inner.Length;

    public void Read(uint page, Span<byte> destination) => inner.Read(page, destination);

    public void Write(uint page, ReadOnlySpan<byte> source)
    {
        step($"write page {page}", true);
        inner.Write(page, source);
    }

    public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

    public void ReadAt(long offset, Span<byte> destination) => PageWiseMedium.ReadAt(this, offset, destination);

    public void WriteAt(long offset, ReadOnlySpan<byte> source) => PageWiseMedium.WriteAt(this, offset, source);

    public void Allocate(long length)
    {
        if (length > inner.Length) Do("make room", () => inner.Allocate(length));
    }

    /// <summary>None: the log is written, so that every record of it is a step.</summary>
    public ILogView? Map(long offset, int length, int? storedFrom) => null;

    public void Sync() => Do("sync pages", inner.Sync);

    public void SyncName() => Do("sync name", inner.SyncName);

    public void SetLength(long bytes) => Do("setlength pages", () => inner.SetLength(bytes));
}
