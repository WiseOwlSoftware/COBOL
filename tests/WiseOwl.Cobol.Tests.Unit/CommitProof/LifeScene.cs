// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.CommitProof;

/// <summary>What a run unit does to one file.</summary>
internal enum Deed
{
    /// <summary>OPEN EXTEND, or I-O for a relative or indexed file, a WRITE, and CLOSE. The file is OPTIONAL, so the OPEN creates one that is not there.</summary>
    Add,

    /// <summary>OPEN OUTPUT, a WRITE, and CLOSE.</summary>
    Replace,

    /// <summary>DELETE FILE.</summary>
    Delete,

    /// <summary>OPEN I-O, a REWRITE of the last record that the first transaction writes there, and CLOSE.</summary>
    Rewrite,
}

/// <summary>What a run unit does to the files, one after the other, and whether it ends that with COMMIT or with ROLLBACK.</summary>
internal sealed record Transaction(bool IsCommitted, params (int File, Deed Deed)[] Deeds)
{
    internal static Transaction Commits(params (int, Deed)[] deeds) => new(true, deeds);

    internal static Transaction RollsBack(params (int, Deed)[] deeds) => new(false, deeds);
}

/// <summary>A run unit of a scene.</summary>
/// <param name="Name">One letter.</param>
/// <param name="Transactions">What it does.</param>
/// <param name="MayDie">It is one that can be killed.</param>
/// <param name="IsCovered">An APPLY COMMIT clause names its files. Without one each of its deeds is there when it is answered, and is on the medium when the host likes.</param>
internal sealed record LifePlan(string Name, Transaction[] Transactions, bool MayDie = false, bool IsCovered = true);

/// <summary>Files that come, go and get new content, and the run units that do that.</summary>
/// <param name="Files">The organization of each file.</param>
/// <param name="Units">The run units, the one that goes first before the others.</param>
/// <param name="AreThere">The files are there before the first run unit begins, with one record each.</param>
/// <param name="LinkedFor">The names of the run units that reach each file by a symbolic link in another directory, and <see cref="LifeRun.Afterwards"/> when those who come afterwards do. The log is beside the link
/// (DESIGN-runtime-library.md 2.2.2.13), so a scene whose run units come by different names shows that limit.</param>
/// <param name="IsVarying">A sequential file has records of varying length, and a death in the middle of a WRITE leaves the part of it that is in the first of two blocks of the host's cache.</param>
/// <param name="IsOfAnotherForm">What is there as a relative or indexed file is a text, so an OPEN OUTPUT puts another file in its place.</param>
internal sealed record LifeScene(FileOrg[] Files, LifePlan[] Units, bool AreThere = true, string LinkedFor = "", bool IsVarying = false, bool IsOfAnotherForm = false);

/// <summary>
/// One run of such a scene, and the judgement of it. §2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3, §2023:9.1.18.5: a transaction whose COMMIT was answered is in all its files; one that was rolled back, or
/// whose run unit died before it, is in none; one whose COMMIT got no answer is in all or in none. So what is in each file at the end is what those transactions leave that are there, in an order
/// in which each comes behind those that had ended when it began.
/// </summary>
internal sealed class LifeRun
{
    private enum State { NotBegun, Begun, Undone, Unknown, Done }

    /// <summary>A transaction, or the one deed of a run unit that has no commit control.</summary>
    private sealed class Work(string name, (int File, Deed Deed)[] deeds, int record, bool isCovered)
    {
        internal string Name { get; } = name;

        internal (int File, Deed Deed)[] Deeds { get; } = deeds;

        internal int Record { get; } = record;

        internal bool IsCovered { get; } = isCovered;

        internal State State { get; set; }

        internal int Began { get; set; } = int.MaxValue;

        internal int Ended { get; set; } = int.MaxValue;
    }

    /// <summary>The name of the programs that look at the files when all is over.</summary>
    internal const string Afterwards = "Z";

    private const int Width = 8, Widest = 4000;

    private readonly LifeScene _scene;
    private readonly Schedule _schedule;
    private readonly string _directory = ScratchDirectory.Create("file-lives-");
    private readonly FaultHostMedium.Machine _machine = new();
    private readonly ScenePages _pages;
    private readonly string[] _paths;
    private readonly List<Work> _works = [];
    private readonly List<string> _wrong = [];
    private bool _isARollbackRefused;

    private LifeRun(LifeScene scene, Schedule schedule)
    {
        (_scene, _schedule, _pages, _paths) = (scene, schedule, new(_machine), ScenePages.Names(_directory, scene.Files.Length));
        foreach (var (plan, unit) in scene.Units.Select(static (p, i) => (p, i)))
        {
            int n = 10 * (unit + 1);
            foreach (var (of, at) in plan.Transactions.Select(static (t, i) => (t, i)))
                if (plan.IsCovered) _works.Add(new($"{plan.Name}{at + 1}", of.Deeds, ++n, isCovered: true));
                else
                    foreach (var deed in of.Deeds) _works.Add(new($"{plan.Name}{n % 10 + 1}", [deed], ++n, isCovered: false));
        }
    }

    internal static RunResult Of(LifeScene scene, Schedule schedule)
    {
        var run = new LifeRun(scene, schedule);
        try { return run.Run(); }
        finally { ScratchDirectory.Remove(run._directory); }
    }

    private static string Name(int file) => $"F{file}";

    private string LinkTo(int file) => Path.Combine(_directory, "links", Path.GetFileName(_paths[file]));

    /// <summary>The record that number <paramref name="n"/> is at first.</summary>
    private string TextOf(int file, int n) => Rec(n, _scene.IsVarying && _scene.Files[file] is FileOrg.Sequential ? "DONE" + new string((char)('a' + n % 26), 3000 + 13 * n) : "DONE");

    private static string Changed(string record) => record[..4] + "LATE" + record[8..];

    private RunResult Run()
    {
        var decisions = new Decisions(_schedule);
        var all = new Interleaving(decisions, _directory, _machine) { WhenThePowerFails = _pages.LosePower };
        Directory.CreateDirectory(Path.Combine(_directory, "links"));
        for (int file = 0; file < _scene.Files.Length; file++) File.CreateSymbolicLink(LinkTo(file), Path.Combine("..", Path.GetFileName(_paths[file])));
        if (_scene.AreThere) MakeTheContent();
        foreach (var plan in _scene.Units) Add(all, plan);
        all.Run();
        _wrong.AddRange(all.Failures);
        if (decisions.Missed is { } missed) _wrong.Add(missed);
        if (_wrong.Count == 0) Judge(all);
        return new(decisions, _wrong, all.Trace);
    }

    private void MakeTheContent()
    {
        ScenePages.MakeInOrder(_paths, areEndsInOrder: true);
        var medium = new FaultHostMedium { On = _machine };
        var registry = Registry(medium, isCovered: false, byLink: false);
        for (int file = 0; file < _scene.Files.Length; file++)
            if (IsAText(file)) File.WriteAllText(_paths[file], TextOf(file, 1));
            else if ((Open(registry, file, FileOpenMode.Output, actor: null), Write(registry, file, TextOf(file, 1))) is not ("00", "00") and var bad) throw new InvalidOperationException($"the seed: {bad}");
        registry.CloseAll();
        _pages.Sync();
        for (int file = 0; file < _scene.Files.Length; file++)
            using (var stream = medium.OpenAuxiliary(_paths[file], FileMode.Open, FileAccess.ReadWrite)) stream.Flush(flushToDisk: true);
        medium.SyncDirectory(_directory);
    }

    private bool IsAText(int file) => _scene.IsOfAnotherForm && _scene.Files[file] is not FileOrg.Sequential;

    private FileRegistry Registry(FaultHostMedium medium, bool isCovered, bool byLink)
    {
        var registry = new FileRegistry { Medium = medium };
        for (int file = 0; file < _scene.Files.Length; file++)
        {
            string path = byLink ? LinkTo(file) : _paths[file];
            if (_scene.IsVarying && _scene.Files[file] is FileOrg.Sequential)
            {
                registry.Registration.Register(Name(file), path, Widest, lineSequential: false, optional: true, varyMin: 1, varyMax: Widest, edition: 2023);
                registry.Sharing.RegisterSharing(Name(file), FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            }
            else Register(registry, Name(file), path, _scene.Files[file], optional: true, recordWidth: Width);
            if (isCovered) registry.Transactions.RegisterCommitControl(Name(file));
        }
        return registry;
    }

    private string Open(FileRegistry registry, int file, FileOpenMode mode, Interleaving.Actor? actor)
    {
        _pages.Open(registry, _scene.Files[file], Path.GetFullPath(registry.HostPathOf(Name(file))), actor, () => registry.OpenStatic(Name(file), mode));
        return registry.Status(Name(file));
    }

    private string Write(FileRegistry registry, int file, string record)
    {
        Position(registry, Name(file), _scene.Files[file], int.Parse(record.AsSpan(0, 4), System.Globalization.CultureInfo.InvariantCulture));
        return registry.WriteShared(Name(file), TransferRecord.Undivided(record), _scene.IsVarying && _scene.Files[file] is FileOrg.Sequential ? record.Length : -1, FileRecordLock.None,
            FileRetryKind.None, 0, page: null);
    }

    // ── What the run units do ─────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A statement of a run unit was not successful.</summary>
    private sealed class RefusedStatement(string what, string status) : Exception($"{what} answered {status}")
    {
        internal string Status { get; } = status;
    }

    private static void Require(string what, string status, params string[] good)
    {
        if (!good.Contains(status)) throw new RefusedStatement(what, status);
    }

    private void Add(Interleaving all, LifePlan plan)
    {
        var works = _works.Where(w => w.Name[0] == plan.Name[0]).ToList();
        FileRegistry registry = null!;
        all.Add(plan.Name, plan.MayDie, stopsAtReads: false, actor => registry = Registry(actor.Medium, plan.IsCovered, byLink: _scene.LinkedFor.Contains(plan.Name, StringComparison.Ordinal)), actor =>
        {
            foreach (var (work, at) in works.Select(static (w, i) => (w, i)))
                if (!Do(all, actor, registry, work, !plan.IsCovered || plan.Transactions[at].IsCommitted)) break;
            registry.CloseAll();
        });
    }

    /// <summary>Do one transaction. False when the run unit does nothing more.</summary>
    private bool Do(Interleaving all, Interleaving.Actor actor, FileRegistry registry, Work work, bool isCommitted)
    {
        (work.Began, work.State) = (all.Now, State.Begun);
        try
        {
            foreach (var (file, deed) in work.Deeds) Do(actor, registry, work, file, deed);
        }
        catch (RefusedStatement refused)
        {
            // What another one has open is not replaced or deleted, and a record that he has rolled back is not there.
            bool mayBe = actor.HasBeenRefused || all.HasRefused || (all.HasOthersThan(actor) && refused.Status is "61" or "62") || (refused.Status is "10" && !work.IsCovered);
            if (!mayBe) _wrong.Add($"{work.Name}: {refused.Message}");
            if (work.IsCovered) _isARollbackRefused |= registry.Transactions.Rollback() is not null;
            (work.State, work.Ended) = (work.IsCovered ? State.Undone : State.Unknown, all.Now);
            return false;
        }
        if (!work.IsCovered) work.State = State.Done;
        else if (!isCommitted)
        {
            string? owed = registry.Transactions.Rollback();
            if (owed is not null && !actor.HasBeenRefused) _wrong.Add($"ROLLBACK {work.Name} was refused for {owed} ({registry.Status(owed)})");
            _isARollbackRefused |= owed is not null;
            work.State = State.Undone;
        }
        else
        {
            work.State = State.Unknown;
            string? refused = registry.Transactions.Commit(out bool isDecided);
            if (refused is null || isDecided) work.State = State.Done;
            if (refused is not null)
            {
                if (!actor.HasBeenRefused) _wrong.Add($"COMMIT {work.Name} was refused for {refused} ({registry.Status(refused)})");
                bool isRolledBack = registry.Transactions.Rollback() is null;
                _isARollbackRefused |= !isRolledBack;
                if (isRolledBack && !isDecided) work.State = State.Undone;
                work.Ended = all.Now;
                return false;
            }
        }
        work.Ended = all.Now;
        return true;
    }

    private void Do(Interleaving.Actor actor, FileRegistry registry, Work work, int file, Deed deed)
    {
        var org = _scene.Files[file];
        if (deed is Deed.Delete)
        {
            string status = "";
            _pages.Open(registry, FileOrg.Sequential, _paths[file], actor, () => status = registry.DeleteFile(Name(file)));
            Require($"DELETE FILE {Name(file)}", status, "00", "05");
            return;
        }
        var mode = deed is Deed.Replace ? FileOpenMode.Output : deed is Deed.Add && org is FileOrg.Sequential ? FileOpenMode.Extend : FileOpenMode.IO;
        Require($"OPEN {mode} {Name(file)}", Open(registry, file, mode, actor), "00", "05");
        if (deed is Deed.Rewrite)
        {
            string wanted = TextOf(file, _works[0].Record), record = "";
            while (record != wanted) Require($"READ {Name(file)}", ReadNext(registry, Name(file), out record), "00");
            Position(registry, Name(file), org, _works[0].Record);
            Require($"REWRITE {Name(file)}", registry.RewriteShared(Name(file), TransferRecord.Undivided(Changed(record)), -1, FileRecordLock.None, FileRetryKind.None, 0), "00");
        }
        else Require($"WRITE {Name(file)}", Write(registry, file, TextOf(file, work.Record)), "00");
        registry.Close(Name(file));
        Require($"CLOSE {Name(file)}", registry.Status(Name(file)), "00");
    }

    // ── What is there afterwards ──────────────────────────────────────────────────────────────────────────────────

    private void Judge(Interleaving all)
    {
        int count = _scene.Files.Length, first = _schedule.Deviations.Sum(static d => d.At) % count;
        if (Found(first) is not { } found) return;
        foreach (var work in _works)
        {
            if (work.State is State.Begun) work.State = work.IsCovered ? State.Undone : State.Unknown;   // it died in it
            if (!work.IsCovered && work.State is State.Done && all.HasLostPower) work.State = State.Unknown;   // nobody promised more
        }
        var there = _works.Where(static w => w.State is State.Unknown or State.Done).ToArray();
        if (!CanBe(there, found, all))
            _wrong.Add($"no order of the transactions leaves that: {Shown(found)}, with {string.Join(" ", _works.Select(static w => $"{w.Name} {w.State}"))}");
        string[] left = [.. Directory.EnumerateFileSystemEntries(_directory, "*", SearchOption.AllDirectories).Select(p => Path.GetRelativePath(_directory, p))
            .Where(static n => !n.EndsWith(".dat", StringComparison.Ordinal) && n != "links")];
        if (left.Length > 0) _wrong.Add($"left beside the files: {string.Join(", ", left)}");
        if (_wrong.Count == 0 && Found((first + 1) % count) is { } again && Shown(again) != Shown(found)) _wrong.Add($"a second program finds something else than the first: {Shown(found)} // {Shown(again)}");
    }

    private static string Shown(List<string>?[] files) =>
        string.Join(" | ", files.Select(static f => f is null ? "no file" : f.Count == 0 ? "no record" : string.Join(' ', f.Select(static r => r[..Math.Min(8, r.Length)]))));

    /// <summary>Whether the transactions of <paramref name="there"/> leave <paramref name="found"/>, those that got no answer being each in all its files or in none. The run units lock a file or a record and
    /// not the whole of the files, so what two of them do at the same time can come in another order in each file.</summary>
    private bool CanBe(Work[] there, List<string>?[] found, Interleaving all)
    {
        Work[] unknown = [.. there.Where(static w => w.State is State.Unknown)];
        for (int chosen = 0; chosen < 1 << unknown.Length; chosen++)
        {
            Work[] done = [.. there.Where(w => w.State is State.Done || (chosen >> Array.IndexOf(unknown, w) & 1) != 0)];
            if (Enumerable.Range(0, found.Length).All(f => CanBe(f, [.. done.Select(w => (w, StepsOf(w, f)))], _scene.AreThere ? [TextOf(f, 1)] : null, found[f], MayStayEmpty(f, done, all)))) return true;
        }
        return false;
    }

    /// <summary>What a transaction does to one file, step by step. Others can add to a file between an OPEN OUTPUT of it and the WRITE.</summary>
    private static Deed?[] StepsOf(Work work, int file) =>
        [.. work.Deeds.Where(d => d.File == file).SelectMany(static d => d.Deed is Deed.Replace ? (Deed?[])[null, Deed.Add] : [d.Deed])];

    /// <summary>The file that a transaction created is there, empty, before the COMMIT, and the next program removes it by a note beside it (DESIGN-runtime-library.md 2.2.2.13): not when the run unit died at that
    /// note, not when the power failed, because nobody waits for the note to be on the medium, not when another run unit has the file open as the transaction ends, and not when the host refuses
    /// the ROLLBACK or the removal.</summary>
    private bool MayStayEmpty(int file, Work[] done, Interleaving all) =>
        (all.HasLostPower || _isARollbackRefused || _works.Exists(w => w.Name[0] != _works[0].Name[0] && w.Began < _works[0].Ended && w.Deeds.Any(d => d.File == file)) || all.Trace.Exists(static s => (s.Contains("made#", StringComparison.Ordinal) && (s.EndsWith("DEAD BEFORE IT", StringComparison.Ordinal) || s.EndsWith("REFUSED", StringComparison.Ordinal)))
            || (s.Contains(": delete f", StringComparison.Ordinal) && s.EndsWith("REFUSED", StringComparison.Ordinal))))
        && _works.Exists(w => w.State is not State.NotBegun && !done.Contains(w) && w.Deeds.Any(d => d.File == file && d.Deed is Deed.Add or Deed.Replace));

    /// <summary>Whether <paramref name="content"/> can become <paramref name="found"/> by the steps, those of each transaction in their order and after those of every one that had ended when it began. The one
    /// step that has no name is the OPEN OUTPUT.</summary>
    private bool CanBe(int file, (Work Work, Deed?[] Steps)[] left, List<string>? content, List<string>? found, bool mayStayEmpty)
    {
        if (left.All(static l => l.Steps.Length == 0))
            return content is null ? found is null || (mayStayEmpty && found.Count == 0) : found is not null && content.SequenceEqual(found);
        for (int i = 0; i < left.Length; i++)
        {
            var (work, steps) = left[i];
            if (steps.Length == 0 || left.Any(l => l.Steps.Length > 0 && l.Work.Ended <= work.Began && l.Work != work)) continue;
            (Work, Deed?[])[] rest = [.. left];
            rest[i] = (work, steps[1..]);
            if (TryDo(file, steps[0], TextOf(file, work.Record), content, out var then) && CanBe(file, rest, then, found, mayStayEmpty)) return true;
        }
        return false;
    }

    private bool TryDo(int file, Deed? step, string record, List<string>? content, out List<string>? then)
    {
        then = null;
        switch (step)
        {
            case null:
                then = [];
                break;
            case Deed.Delete:
                break;
            case Deed.Rewrite:
                if (content?.IndexOf(TextOf(file, _works[0].Record)) is not (>= 0 and var at)) return false;
                then = [.. content[..at], Changed(content[at]), .. content[(at + 1)..]];
                break;
            default:
                then = _scene.Files[file] is FileOrg.Sequential ? [.. content ?? [], record] : [.. (content ?? []).Append(record).Order(StringComparer.Ordinal)];
                break;
        }
        return true;
    }

    /// <summary>What a program finds that opens the files one after the other, <paramref name="first"/> first; null for a file that is not there.</summary>
    private List<string>?[]? Found(int first)
    {
        var found = new List<string>?[_scene.Files.Length];
        bool byLink = _scene.LinkedFor.Contains(Afterwards, StringComparison.Ordinal);
        for (int i = 0; i < found.Length; i++)
        {
            int file = (first + i) % found.Length;
            var registry = Registry(new FaultHostMedium { On = _machine }, isCovered: false, byLink);
            string status = Open(registry, file, FileOpenMode.Input, actor: null);
            if (IsAText(file) && status is not ("00" or "05") && File.ReadAllText(_paths[file]) == TextOf(file, 1))
            {
                found[file] = [TextOf(file, 1)];
                continue;
            }
            if (status == "05") continue;
            var records = found[file] = [];
            while (status == "00")
                if ((status = ReadNext(registry, Name(file), out string record, ignoringLock: true)) == "00") records.Add(record.TrimEnd());
            registry.CloseAll();
            if (status == "10") continue;
            _wrong.Add($"whoever comes afterwards: {Name(file)} answered {status} behind {records.Count} records");
            return null;
        }
        return found;
    }
}
