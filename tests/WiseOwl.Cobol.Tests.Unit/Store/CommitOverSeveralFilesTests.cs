// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// One COMMIT over several files, sequential, relative and indexed: the changes of all or of none (kb/Work PB3454), whatever happens inside it. The medium refuses one of the files at any
/// operation, or from it on; the run unit dies at any operation, with the power lost or not, and so does the next one, which finishes the COMMIT. Everything goes through the statements, so the
/// test says nothing about how the COMMIT does it.
/// <para>What is expected: §2023:14.9.7.4 GR3, a COMMIT that ended applies the changes; §2023:9.1.18.5, a run unit that died without one leaves none of them; §2023:9.1.13.6 GR1, a refusal is
/// '30' on a file; §2023:14.6.13.1.3 GR8, the ROLLBACK that follows it.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class CommitOverSeveralFilesTests
{
    /// <summary>What the transaction does with a file: record 2 is rewritten and record 3 added (<see cref="Scene.HasCommitted"/> says when record 1 is); or the file is created, gets new content,
    /// or gets a record and is deleted; or a plain file gets a relative or indexed one in its place.</summary>
    private enum Change { RewriteAndAdd, Create, Replace, Delete, PutInPlace }

    private sealed record SceneFile(string Name, FileOrg Org, Change Change = Change.RewriteAndAdd)
    {
        internal bool IsStore => Org is not FileOrg.Sequential;

        internal SceneFile AtFirst => Change is Change.PutInPlace ? this with { Org = FileOrg.Sequential } : this;

        internal bool IsOpen => Change is Change.RewriteAndAdd;
    }

    /// <param name="HasCommitted">Record 1 was rewritten in an earlier COMMIT of the run unit, so that the files' logs are in use, and not in the same.</param>
    /// <param name="Files">The files, all in one transaction.</param>
    private sealed record Scene(bool HasCommitted, params SceneFile[] Files)
    {
        internal string[] Before => [.. Files.Select(f => f.Change is Change.Create ? Absent : HasCommitted && f.IsOpen ? "0001CCCC 0002AAAA" : "0001AAAA 0002AAAA")];

        internal string[] After => [.. Files.Select(static f => f.Change switch { Change.RewriteAndAdd => "0001CCCC 0002BBBB 0003BBBB", Change.Delete => Absent, _ => "0001BBBB" })];
    }

    private const string Absent = "absent";

    private static readonly SceneFile P = new("P", FileOrg.Sequential), Q = new("Q", FileOrg.Sequential), R = new("R", FileOrg.Relative), I = new("I", FileOrg.Indexed);

    private static readonly Dictionary<string, Scene> Scenes = new()
    {
        ["one of each"] = new(false, P, R, I),
        ["one of each, again"] = new(true, P, R, I),
        ["no plain file"] = new(false, R, I),
        ["no plain file, again"] = new(true, R, I),
        ["two plain files, again"] = new(true, P, Q),
        ["created, replaced, deleted"] = new(false, P with { Change = Change.Create }, I, Q with { Change = Change.Replace }, new("D", FileOrg.Sequential, Change.Delete)),
        ["created stores"] = new(false, R with { Change = Change.Create }, I with { Change = Change.Create }),
        ["another in its place"] = new(false, I with { Change = Change.PutInPlace }),
        ["others in their places"] = new(false, P, R with { Change = Change.PutInPlace }, I, new("J", FileOrg.Indexed, Change.PutInPlace)),
    };

    /// <summary>What an operation is on that is not on a store: the plain files, and what a transaction has beside any file.</summary>
    private const int Host = -1;

    /// <summary>The files of a scene, and what a run unit did to them when it died.</summary>
    private sealed class World : IDisposable
    {
        private readonly string _directory = ScratchDirectory.Create("cosf-");
        private readonly MemoryPageMedium[] _pages;

        internal Scene Scene { get; }

        internal World(Scene scene)
        {
            Scene = scene;
            _pages = [.. scene.Files.Select(static _ => new MemoryPageMedium())];
            PageMediumObserver.AtPath = path =>
                Array.FindIndex(scene.Files, f => f.IsStore && path == Path.GetFullPath(Path.Combine(_directory, f.Name + ".dat"))) is >= 0 and var file ? (Current ?? throw new InvalidOperationException()).PagesOf(file) : null;
            int[] there = [.. Enumerable.Range(0, scene.Files.Length).Where(i => scene.Files[i].Change is not Change.Create)];
            var seed = new RunUnit(this, covered: false, new FaultHostMedium(), FileOpenMode.Output, there, areAsAtFirst: true);
            foreach (int file in there)
                for (int n = 1; n <= 2; n++) Assert.Equal("00", Write(seed.Reg, scene.Files[file].Name, scene.Files[file].AtFirst.Org, n, "AAAA"));
            seed.Reg.CloseAll();
        }

        /// <summary>The run unit that executes now: what it does to a store that it has not opened is an operation of it too.</summary>
        internal RunUnit? Current { get; set; }

        internal string PathOf(int file) => Path.Combine(_directory, Scene.Files[file].Name + ".dat");

        internal IPageMedium Pages(int file, string unit) => _pages[file].Open(unit);

        /// <summary>The run unit that has changed the files, before its COMMIT.</summary>
        internal RunUnit Changed(FaultHostMedium medium)
        {
            var unit = new RunUnit(this, covered: true, medium, FileOpenMode.IO, [.. Enumerable.Range(0, Scene.Files.Length).Where(i => Scene.Files[i].IsOpen)]);
            unit.ChangeTheFiles();
            return unit;
        }

        internal void LosePower(FaultHostMedium medium)
        {
            medium.FailPower();
            foreach (var pages in _pages) pages.PowerLoss();
        }

        /// <summary>What another program finds, which opens the files one after the other, <paramref name="first"/> first.</summary>
        internal string[] Found(int first)
        {
            int count = Scene.Files.Length;
            var found = new string[count];
            for (int i = 0; i < count; i++)
            {
                int file = (first + i) % count;
                var next = new RunUnit(this, covered: false, new FaultHostMedium(), FileOpenMode.IO, [file]);
                bool isOther = next.Reg.Status(Scene.Files[file].Name) == "39";
                found[file] = isOther ? "" : next.Contents(file);
                next.Reg.CloseAll();
                if (!isOther) continue;
                next = new RunUnit(this, covered: false, new FaultHostMedium(), FileOpenMode.IO, [file], areAsAtFirst: true);
                found[file] = next.Contents(file);
                next.Reg.CloseAll();
            }
            return found;
        }

        /// <summary>What a transaction leaves beside the files.</summary>
        internal IEnumerable<string> Leftovers() =>
            Directory.EnumerateFileSystemEntries(_directory, "*", SearchOption.AllDirectories).Select(p => Path.GetFileName(p)!).Where(n => !n.EndsWith(".dat", StringComparison.Ordinal));

        public void Dispose()
        {
            PageMediumObserver.AtPath = null;
            ScratchDirectory.Remove(_directory);
        }
    }

    /// <summary>A run unit with files of the scene open. Every operation of any medium goes through <see cref="AtOperation"/> with the file it is for, <see cref="Host"/> for all but the stores.</summary>
    private sealed class RunUnit
    {
        private readonly List<DyingPageMedium> _pages = [];
        private readonly World _world;
        private readonly SceneFile[] _files;

        internal FileRegistry Reg { get; }

        internal Action<int, string>? AtOperation { get; set; }

        /// <summary>The operations of its OPENs.</summary>
        internal int Operations { get; private set; }

        /// <summary>It died while it opened the files.</summary>
        internal bool IsDead { get; private set; }

        /// <summary>It opens some files, and dies at operation <paramref name="diesAt"/> of that: no medium takes anything from there on. (It is refused there and not stopped, because a stopped OPEN
        /// leaves handles that a real death closes.)</summary>
        internal RunUnit(World world, bool covered, FaultHostMedium medium, FileOpenMode mode, int[] opens, int diesAt = int.MaxValue, bool areAsAtFirst = false)
        {
            (_world, world.Current) = (world, this);
            _files = areAsAtFirst ? [.. world.Scene.Files.Select(static f => f.AtFirst)] : world.Scene.Files;
            AtOperation = (_, op) =>
            {
                if (Operations++ < diesAt) return;
                IsDead = true;
                throw new IOException($"the run unit is dead at {op}");
            };
            medium.WhenOperated = op => AtOperation?.Invoke(Host, op);
            Reg = new() { Medium = medium };
            for (int file = 0; file < Files.Length; file++)
            {
                Register(Reg, Files[file].Name, world.PathOf(file), Files[file].Org, sharing: null);
                if (covered) Reg.Transactions.RegisterCommitControl(Files[file].Name);
            }
            foreach (int file in opens)
                if (!IsDead) OpenFile(file, mode);
            AtOperation = null;
        }

        private SceneFile[] Files => _files;

        private void OpenFile(int file, FileOpenMode mode)
        {
            if (Files[file].IsStore) PageMediumObserver.Value = _ => PagesOf(file);
            try { Reg.OpenStatic(Files[file].Name, mode); }
            finally { PageMediumObserver.Value = null; }
            string status = Reg.Status(Files[file].Name);
            Assert.True(IsDead || status == "00" || (status == "35" && !File.Exists(_world.PathOf(file))) || (status == "39" && Files[file].Change is Change.PutInPlace), $"{mode} of {Files[file].Name}: {status}");
        }

        internal IPageMedium PagesOf(int file)
        {
            var pages = new DyingPageMedium(_world.Pages(file, Guid.NewGuid().ToString("N")));
            _pages.Add(pages);
            return new RefusingPageMedium(pages, write: p => Asked(file, $"W{p}"), sync: () => Asked(file, "S"), truncate: () => Asked(file, "L"));
        }

        private Exception? Asked(int file, string op)
        {
            try { AtOperation?.Invoke(file, op); }
            catch (IOException e) { return e; }
            return null;
        }

        internal void ChangeTheFiles()
        {
            RewriteInTheOpenFiles(1, "CCCC");
            if (_world.Scene.HasCommitted) Assert.Null(Reg.Transactions.Commit());
            RewriteInTheOpenFiles(2, "BBBB");
            for (int file = 0; file < Files.Length; file++)
            {
                var (name, org, change) = Files[file];
                if (change is Change.Delete)
                {
                    OpenFile(file, FileOpenMode.Extend);
                    Assert.Equal("00", Write(Reg, name, org, 3, "BBBB"));
                    Reg.Close(name);
                    Assert.Equal("00", Reg.DeleteFile(name));
                    continue;
                }
                if (change is not Change.RewriteAndAdd) OpenFile(file, FileOpenMode.Output);
                else if (!Files[file].IsStore)
                {
                    Reg.Close(name);
                    OpenFile(file, FileOpenMode.Extend);
                }
                Assert.Equal("00", Write(Reg, name, org, change is Change.RewriteAndAdd ? 3 : 1, "BBBB"));
            }
        }

        private void RewriteInTheOpenFiles(int record, string to)
        {
            foreach (var file in Files.Where(static f => f.IsOpen))
            {
                if (!file.IsStore) Assert.Equal("00", ReadNext(Reg, file.Name, out _));
                Assert.Equal("00", Rewrite(Reg, file.Name, file.Org, record, to));
            }
        }

        internal string Contents(int file)
        {
            var (name, org, _) = Files[file];
            if (Reg.Status(name) == "35") return Absent;
            if (Files[file].IsStore) return string.Join(' ', Enumerable.Range(1, 5).Select(n => Read(Reg, name, org, n, out string image) == "00" ? image : null).Where(static r => r is not null));
            var all = new List<string>();
            while (ReadNext(Reg, name, out string record) == "00") all.Add(record);
            Assert.Equal("10", Reg.Status(name));
            return string.Join(' ', all);
        }

        /// <summary>Nothing it does from now on reaches a medium, and its handles go with their locks.</summary>
        internal void Die(FaultHostMedium medium)
        {
            AtOperation = null;
            foreach (var pages in _pages) pages.DieAfter = pages.Writes;
            medium.Kill();
            try { Reg.CloseAll(); }
            catch (FaultHostMedium.Death) { }
        }
    }

    private static List<(int File, string Op)> OperationsOfTheCommit(Scene scene)
    {
        using var w = new World(scene);
        var a = w.Changed(new FaultHostMedium());
        var ops = new List<(int, string)>();
        a.AtOperation = (file, op) => ops.Add((file, op));
        Assert.Null(a.Reg.Transactions.Commit());
        a.AtOperation = null;
        a.Reg.CloseAll();
        Assert.Equal(scene.After, w.Found(0));
        Assert.Empty(w.Leftovers());
        return ops;
    }

    /// <summary>What was found, for the comparison with what was there before: after a power failure the file that the transaction created can be there, empty, while the note that would take it back
    /// is not, because the medium saved the one name and not the other.</summary>
    private static IEnumerable<string> Undecided(Scene scene, string[] found, bool lostPower) =>
        found.Select((f, i) => lostPower && scene.Files[i].Change is Change.Create && f.Length == 0 ? Absent : f);

    private static string NameOf(Scene scene, int file) => file == Host ? "the host's medium" : scene.Files[file].Name;

    private static Action<int, string> DeathAt(int at)
    {
        int seen = 0;
        return (_, _) =>
        {
            if (seen++ >= at) throw new FaultHostMedium.Death();
        };
    }

    /// <summary>The COMMIT up to its operation number <paramref name="at"/>, where the run unit dies.</summary>
    private static void DieInTheCommit(World w, int at, bool losesPower)
    {
        var medium = new FaultHostMedium { LosesPower = losesPower };
        var a = w.Changed(medium);
        a.AtOperation = DeathAt(at);
        Assert.Throws<FaultHostMedium.Death>(() => a.Reg.Transactions.Commit());
        a.Die(medium);
        if (losesPower) w.LosePower(medium);
    }

    public static TheoryData<string, bool, int> Deaths()
    {
        var cases = new TheoryData<string, bool, int>();
        foreach (var (name, scene) in Scenes)
            foreach (bool losesPower in new[] { false, true })
                for (int first = 0; first < scene.Files.Length; first++) cases.Add(name, losesPower, first);
        return cases;
    }

    [Theory]
    [MemberData(nameof(Deaths))]
    public void A_run_unit_that_dies_at_any_operation_leaves_all_of_it_or_none(string name, bool losesPower, int foundFirst)
    {
        var scene = Scenes[name];
        var ops = OperationsOfTheCommit(scene);
        bool wasDecided = false;
        for (int at = 0; at < ops.Count; at++)
        {
            using var w = new World(scene);
            DieInTheCommit(w, at, losesPower);
            string where = $"dead at {at} of {ops.Count} ({NameOf(scene, ops[at].File)} {ops[at].Op})";
            string[] found = w.Found(foundFirst);
            bool isDecided = found.SequenceEqual(scene.After);
            Assert.True(isDecided || Undecided(scene, found, losesPower).SequenceEqual(scene.Before), $"{where}: {string.Join(" | ", found)}");
            Assert.True(isDecided || !wasDecided, $"{where}: an earlier death left the COMMIT decided");
            Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
            wasDecided = isDecided;
        }
        Assert.True(wasDecided, "a death at the last operation leaves the COMMIT decided");
    }

    /// <summary>The next run unit opens the files, which finishes the COMMIT, and dies in it too.</summary>
    [Theory]
    [InlineData("one of each", false, false)]
    [InlineData("one of each", true, false)]
    [InlineData("one of each", true, true)]
    [InlineData("no plain file, again", true, true)]
    [InlineData("two plain files, again", true, true)]
    [InlineData("created, replaced, deleted", false, false)]
    [InlineData("created, replaced, deleted", true, true)]
    [InlineData("created stores", false, false)]
    [InlineData("created stores", true, true)]
    [InlineData("another in its place", false, false)]
    [InlineData("another in its place", true, true)]
    [InlineData("others in their places", false, false)]
    [InlineData("others in their places", true, true)]
    public void A_second_death_changes_nothing_of_what_was_decided(string name, bool losesPower, bool losesPowerAgain)
    {
        var scene = Scenes[name];
        int count = OperationsOfTheCommit(scene).Count, decision = 0;
        for (; !IsDecidedAfterADeathAt(decision); decision++) Assert.True(decision < count);
        foreach (int at in new[] { decision - 1, decision, decision + 1, (decision + count) / 2, count - 1 }.Where(n => n >= 0 && n < count).Distinct())
        {
            string[] expected = at < decision ? scene.Before : scene.After;
            for (int again = 0, last = int.MaxValue; again <= last; again++)
            {
                using var w = new World(scene);
                DieInTheCommit(w, at, losesPower);
                var medium = new FaultHostMedium { LosesPower = losesPowerAgain };
                var next = new RunUnit(w, covered: false, medium, FileOpenMode.IO, [.. Enumerable.Range(0, scene.Files.Length)], again);
                if (!next.IsDead) last = again;
                next.Die(medium);
                if (losesPowerAgain) w.LosePower(medium);
                string where = $"dead at {at} of {count}, and again at {again}";
                string[] found = w.Found(at % scene.Files.Length);
                Assert.True((at < decision ? Undecided(scene, found, losesPower || losesPowerAgain) : found).SequenceEqual(expected), $"{where}: {string.Join(" | ", found)}");
                Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
            }
        }

        bool IsDecidedAfterADeathAt(int at)
        {
            using var w = new World(scene);
            DieInTheCommit(w, at, losesPower);
            return w.Found(0).SequenceEqual(scene.After);
        }
    }

    /// <summary>The COMMIT has answered, and its run unit dies before it does anything more. The next one dies at every operation of the OPENs that find the COMMIT, and the one after it at every
    /// operation of its own: the changes are <i>"permanently"</i> applied (§2023:14.9.7.4 GR3), to every file of the COMMIT. Of the pairs a sample is run, all of them in a whole sweep.</summary>
    [Theory]
    [InlineData("one of each", false, false)]
    [InlineData("one of each, again", true, false)]
    [InlineData("one of each, again", true, true)]
    [InlineData("no plain file", false, false)]
    [InlineData("no plain file, again", true, true)]
    [InlineData("two plain files, again", true, true)]
    [InlineData("created, replaced, deleted", false, false)]
    [InlineData("created, replaced, deleted", true, true)]
    [InlineData("created stores", false, false)]
    [InlineData("created stores", true, true)]
    [InlineData("another in its place", false, false)]
    [InlineData("another in its place", true, true)]
    [InlineData("others in their places", false, false)]
    [InlineData("others in their places", true, true)]
    public void A_commit_that_was_answered_survives_a_death_in_the_next_open_and_in_the_one_after(string name, bool losesPower, bool losesPowerAgain)
    {
        var scene = Scenes[name];
        int[] all = [.. Enumerable.Range(0, scene.Files.Length)];
        int count = OperationsOfTheOpens();
        Assert.True(count > 3, "the next OPENs have something to do");
        var takes = FaultHostMedium.Sample((count + 1) * (count + 1), 60);
        for (int second = 0; second <= count; second++)
            for (int third = 0; third <= count; third++)
            {
                if (!takes()) continue;
                using var w = new World(scene);
                CommitAndDie(w);
                Assert.True(DiesInTheOpens(w, second) || second == count);
                DiesInTheOpens(w, third);
                string where = $"dead in the next OPENs at {second} and in those after at {third}";
                string[] found = w.Found((second + third) % scene.Files.Length);
                Assert.True(found.SequenceEqual(scene.After), $"{where}: {string.Join(" | ", found)}");
                Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
            }

        int OperationsOfTheOpens()
        {
            using var w = new World(scene);
            CommitAndDie(w);
            var next = new RunUnit(w, covered: false, new FaultHostMedium(), FileOpenMode.IO, all);
            next.Reg.CloseAll();
            return next.Operations;
        }

        void CommitAndDie(World w)
        {
            var medium = new FaultHostMedium { LosesPower = losesPower };
            var a = w.Changed(medium);
            Assert.Null(a.Reg.Transactions.Commit());
            a.Die(medium);
            if (losesPower) w.LosePower(medium);
        }

        bool DiesInTheOpens(World w, int at)
        {
            var medium = new FaultHostMedium { LosesPower = losesPowerAgain };
            var next = new RunUnit(w, covered: false, medium, FileOpenMode.IO, all, at);
            next.Die(medium);
            if (losesPowerAgain) w.LosePower(medium);
            return next.IsDead;
        }
    }

    public enum Refusal { Once, UntilTheCommitEnds, UntilTheRollbackEnds }

    public static TheoryData<string, int, Refusal> Refusals()
    {
        var cases = new TheoryData<string, int, Refusal>();
        foreach (var (name, scene) in Scenes)
            foreach (int refused in Enumerable.Range(0, scene.Files.Length).Where(i => scene.Files[i].IsStore).Prepend(Host))
                foreach (var refusal in Enum.GetValues<Refusal>()) cases.Add(name, refused, refusal);
        return cases;
    }

    /// <summary>File <paramref name="refused"/> refuses one operation, or every one from there on until the COMMIT has answered or until the ROLLBACK after it has.</summary>
    [Theory]
    [MemberData(nameof(Refusals))]
    public void A_file_that_refuses_at_any_operation_stops_all_of_it_or_none(string name, int refused, Refusal refusal)
    {
        var scene = Scenes[name];
        int count = OperationsOfTheCommit(scene).Count(o => o.File == refused);
        Assert.True(count > 0);
        for (int at = 0; at < count; at++)
        {
            using var w = new World(scene);
            var a = w.Changed(new FaultHostMedium());
            int seen = 0;
            string first = "";
            a.AtOperation = (file, op) =>
            {
                if (file != refused || seen++ < at) return;
                if (first.Length == 0) first = op;
                else if (refusal is Refusal.Once) return;
                throw new IOException($"the test medium refuses {op}");
            };
            string? told = a.Reg.Transactions.Commit(out bool isDecided);
            string where = $"{NameOf(scene, refused)} refuses at {at} of {count} ({first}), told {told ?? "success"}, {(isDecided ? "decided" : "not decided")}";
            if (refusal is not Refusal.UntilTheRollbackEnds) a.AtOperation = null;
            if (told is null) Assert.True(isDecided, where);
            else
            {
                Assert.True(a.Reg.Status(told) == "30", $"{where}: {a.Reg.Status(told)}");
                if (refused != Host) Assert.True(told == scene.Files[refused].Name, where);   // the host's medium has the decision too, which is no file's own
                _ = a.Reg.Transactions.Rollback();
            }
            a.AtOperation = null;
            a.Reg.Transactions.EndTransactions(abnormal: told is not null);
            a.Reg.CloseAll();
            string[] found = w.Found(Math.Max(refused, 0));
            Assert.True(found.SequenceEqual(isDecided ? scene.After : scene.Before), $"{where}: {string.Join(" | ", found)}");
            Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
        }
    }

    /// <summary>The syncs of one COMMIT (the table of the design, with what a file's first COMMIT needs). Each plain file has one, of its log, and that of the first is the decision; where there is
    /// no plain file, the log beside the first store has the decision. A log that is new needs its file synced, and two directories. A store has two for the preparation and two for its own COMMIT
    /// behind the decision. New content has its file synced before the COMMIT, at the mark and at the cut, with the log between them; it, a creation and a deletion are brought to the file at once,
    /// which is one sync of the file and one of its log. A file that takes the place of another has its own COMMIT before the decision, and behind it the two directories between which it moves.</summary>
    [Theory]
    [InlineData("two plain files, again", 2, 0, 0, 0)]
    [InlineData("one of each, again", 1, 0, 0, 4)]
    [InlineData("one of each", 1, 1, 2, 4)]
    [InlineData("no plain file, again", 1, 0, 0, 4)]
    [InlineData("no plain file", 1, 0, 2, 4)]
    [InlineData("created, replaced, deleted", 3 + 1 + 3, 2 + 2 + 2, (3 * 2) + 2, 2)]
    [InlineData("another in its place", 1, 0, 2 + 2, 1)]
    public void A_commit_waits_for_no_more_syncs_than_this(string name, int ofLogs, int ofFiles, int ofDirectories, int ofStores)
    {
        var ops = OperationsOfTheCommit(Scenes[name]);
        int OfTheHost(string kind) => ops.Count(o => o.File == Host && o.Op.StartsWith(kind, StringComparison.Ordinal));
        int logs = OfTheHost("sync log-");
        Assert.Equal((ofLogs, ofFiles, ofDirectories, ofStores), (logs, OfTheHost("sync ") - logs, OfTheHost("syncdir "), ops.Count(static o => o.Op == "S")));
    }
}
