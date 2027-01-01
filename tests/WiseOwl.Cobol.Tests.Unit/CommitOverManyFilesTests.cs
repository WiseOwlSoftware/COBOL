// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A COMMIT in a run unit with many files, many COMMITs, or several names for one directory: no two COMMITs wait for each other (§2023:14.9.7.4 GR3 is then carried out by both), and what one costs
/// depends on the files that it changes, not on those that are open or on the COMMITs before it.
/// </summary>
public sealed class CommitOverManyFilesTests : SequentialCommitControlHarness
{
    /// <summary>A run unit with a file connector under commit control for each of the files.</summary>
    internal static FileRegistry RunUnit(params string[] files) => RunUnit(static _ => false, recordWidth: 2, files);

    internal static FileRegistry RunUnit(Predicate<int> isRelative, int recordWidth, string[] files, FaultHostMedium? medium = null)
    {
        var registry = medium is null ? new FileRegistry() : new FileRegistry { Medium = medium };
        for (int i = 0; i < files.Length; i++)
        {
            if (isRelative(i)) registry.Registration.RegisterRelative(Name(i), files[i], recordWidth, optional: false, FileAccessMode.Sequential, relativeKeyDigits: 0, varyMin: -1, varyMax: -1);
            else registry.Registration.Register(Name(i), files[i], recordWidth, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            registry.Sharing.RegisterSharing(Name(i), FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
            registry.Transactions.RegisterCommitControl(Name(i));
        }
        return registry;
    }

    internal static string Name(int i) => $"F{i}";

    internal static void OpenAll(FileRegistry registry, int files)
    {
        for (int i = 0; i < files; i++)
        {
            registry.OpenStatic(Name(i), FileOpenMode.Extend);
            Assert.Equal("00", registry.Status(Name(i)));
        }
    }

    internal static void Write(FileRegistry registry, int file) =>
        Assert.Equal("00", registry.WriteShared(Name(file), TransferRecord.Undivided("ab"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));

    internal static string[] Files(string directory, int count)
    {
        string[] files = [.. Enumerable.Range(0, count).Select(i => Path.Combine(directory, $"f{i}.dat"))];
        foreach (string file in files) File.WriteAllBytes(file, []);
        return files;
    }

    internal static void InADirectory(Action<string> test)
    {
        string directory = ScratchDirectory.Create("many-");
        try { test(directory); }
        finally { ScratchDirectory.Remove(directory); }
    }

    [Fact]
    public void A_lock_has_the_same_place_by_every_name_of_its_directory() => InADirectory(directory =>
    {
        string first = Directory.CreateDirectory(Path.Combine(directory, "first")).FullName, second = Directory.CreateDirectory(Path.Combine(directory, "second")).FullName;
        LinkDirectory(Path.Combine(directory, "z"), first);
        LinkDirectory(Path.Combine(directory, "a"), second);
        LogLockPlace Of(string beside) => LogLockPlace.Of(SidecarLockFiles.LockDirectoryOf(Path.Combine(directory, beside, "f.dat")));
        Assert.Equal(Of("first"), Of("z"));
        Assert.Equal(Of("second"), Of("a"));
        Assert.Equal(Math.Sign(Of("first").CompareTo(Of("second"))), Math.Sign(Of("z").CompareTo(Of("a"))));
        Assert.NotEqual(0, Of("first").CompareTo(Of("second")));
    });

    [Fact]
    public void A_lock_that_comes_before_one_that_is_held_is_not_waited_for_long() => InADirectory(directory =>
    {
        string[] places = [.. Files(directory, 2).Select(SidecarLockFiles.LockDirectoryOf).OrderBy(LogLockPlace.Of)];
        using var theirs = new LogLocks(HostMedium.Production);
        using var ours = new LogLocks(HostMedium.Production);
        Assert.True(theirs.Take(places[0], makes: true));
        Assert.True(ours.Take(places[1], makes: true));
        Assert.Throws<LogLockTimeoutException>(() => ours.Take(places[0], makes: true));   // not after the minute that a lock in its order is waited for: the run would stand still
        Assert.True(ours.Take(places[1], makes: true));
    });

    /// <summary>The last user of a lock directory is removing it. On Unix its name then still leads to it while the host makes nothing in it, and says that there is no such FILE. A COMMIT makes the
    /// directory again, however often that happens, and an OPEN that only asks what is there finds nothing.</summary>
    [Fact]
    public void A_lock_directory_in_the_middle_of_its_removal_is_one_that_is_not_there() => InADirectory(directory =>
    {
        string place = SidecarLockFiles.LockDirectoryOf(Files(directory, 1)[0]);
        Directory.CreateDirectory(place);
        int left = 0;
        var medium = new FaultHostMedium { BeforeOperation = operation => { if (left-- > 0) throw new FileNotFoundException(operation); } };
        left = 1;
        Assert.Null(LogLock.Hold(medium, place, makes: false, TimeSpan.FromMinutes(1)));
        left = 20;
        using (var held = LogLock.Hold(medium, place, makes: true, TimeSpan.FromMinutes(1))) Assert.NotNull(held);
        left = 1;
        using var log = medium.CreateHeldFile(place, "log-of-a-test");
        Assert.True(File.Exists(log.Name));
    });

    /// <summary>Programs that COMMIT without a pause take turns. Each of those that wait here is stopped in a pause, so it asks for nothing while the others go on: however often the holder gives the
    /// lock back and asks for it again, and whoever comes new, nobody gets it before the one that came first.</summary>
    [Fact]
    public void Who_waits_for_a_lock_is_overtaken_by_nobody() => InADirectory(directory =>
    {
        const int Waiting = 4;
        string place = SidecarLockFiles.LockDirectoryOf(Files(directory, 1)[0]);
        var order = new List<int>();
        var mayGoOn = new ManualResetEventSlim[Waiting];
        var hasGone = new ManualResetEventSlim[Waiting];
        var threads = new Thread[Waiting];
        int overtaken = 0;
        var held = Hold(TimeSpan.FromMinutes(1));
        for (int i = 0; i < Waiting; i++)
        {
            int number = i;
            using var waits = new ManualResetEventSlim();
            (mayGoOn[i], hasGone[i]) = (new(), new());
            threads[i] = new(() =>
            {
                SidecarLockFiles.PauseObserver.Value = retry =>
                {
                    if (retry < 2) return;   // the first pause of each place: it goes as far as it can
                    waits.Set();
                    mayGoOn[number].Wait();
                    Thread.Sleep(1);
                };
                using var mine = Hold(TimeSpan.FromMinutes(1));
                lock (order) order.Add(number);
                hasGone[number].Set();
            });
            threads[i].Start();
            waits.Wait();
            for (int again = 0; again < 10; again++)
            {
                held?.Dispose();
                held = TryHold();
                if (held is not null) overtaken++;
            }
        }
        held?.Dispose();
        for (int i = Waiting - 1; i >= 0; i--)   // the last one asks first
        {
            mayGoOn[i].Set();
            if (i > 0) Assert.False(hasGone[i].Wait(50));
        }
        foreach (var thread in threads) thread.Join();
        Assert.Equal(0, overtaken);
        Assert.Equal(Enumerable.Range(0, Waiting), order);

        LogLock Hold(TimeSpan longest) => LogLock.Hold(HostMedium.Production, place, makes: true, longest)!;

        LogLock? TryHold()
        {
            try { return Hold(TimeSpan.Zero); }
            catch (LogLockTimeoutException) { return null; }
        }
    });

    /// <summary>Two run units commit to the same two files, which each names through links whose order is the other way round. With an order of the names each held what the other one waited for. Of
    /// relative files alone the COMMIT has a log beside the first of them.</summary>
    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, true)]
    public void Commits_through_different_names_of_the_directories_do_not_wait_for_each_other(bool firstIsRelative, bool secondIsRelative) => InADirectory(directory =>
    {
        const int Commits = 40;
        string one = Directory.CreateDirectory(Path.Combine(directory, "one")).FullName, two = Directory.CreateDirectory(Path.Combine(directory, "two")).FullName;
        foreach (var (name, target) in new[] { ("1x", one), ("2y", two), ("1y", two), ("2x", one) }) LinkDirectory(Path.Combine(directory, name), target);
        bool[] isRelative = [firstIsRelative, secondIsRelative];
        string[] real = [Path.Combine(one, "f.dat"), Path.Combine(two, "f.dat")];
        var maker = RunUnit(i => isRelative[i], recordWidth: 2, real);
        for (int i = 0; i < 2; i++) maker.OpenStatic(Name(i), FileOpenMode.Output);
        Assert.Null(maker.Transactions.Commit());
        maker.CloseAll();
        string?[] refused = new string?[2];
        void Work(int number, string[] names)
        {
            var registry = RunUnit(i => isRelative[i], recordWidth: 2, [.. names.Select(n => Path.Combine(directory, n, "f.dat"))]);
            OpenAll(registry, 2);
            for (int i = 0; i < Commits && refused[number] is null; i++)
            {
                Write(registry, 0);
                Write(registry, 1);
                refused[number] = registry.Transactions.Commit();
            }
            registry.CloseAll();
        }
        Parallel.Invoke(() => Work(0, ["1x", "2y"]), () => Work(1, ["2x", "1y"]));
        Assert.All(refused, Assert.Null);
        var reader = RunUnit(i => isRelative[i], recordWidth: 2, real);
        for (int i = 0; i < 2; i++)
        {
            reader.OpenStatic(Name(i), FileOpenMode.Input);
            int records = 0;
            while (reader.ReadShared(Name(i), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _) == "00") records++;
            Assert.Equal(2 * Commits, records);
        }
        reader.CloseAll();
    });

    /// <summary>A run unit keeps nothing of the COMMITs that are over, however many are in the log: of one file, and of several, where the log names the others and answers them.</summary>
    [Theory]
    [InlineData(1, false)]
    [InlineData(1, true)]
    [InlineData(3, false)]
    public void A_run_unit_keeps_no_section_of_an_earlier_commit(int files, bool rewrites) => InADirectory(directory =>
    {
        const int Commits = 200;
        string[] paths = Files(directory, files);
        foreach (string path in paths) File.WriteAllText(path, new string('a', 2 * Commits));
        var registry = RunUnit(paths);
        for (int i = 0; i < files; i++) registry.OpenStatic(Name(i), rewrites ? FileOpenMode.IO : FileOpenMode.Extend);
        var sections = new List<WeakReference>();
        for (int commit = 1; commit <= Commits; commit++)
        {
            for (int i = 0; i < files; i++) Change(i);
            Assert.Null(registry.Transactions.Commit());
            foreach (string path in paths) Assert.Equal(commit, Note(path));   // no checkpoint has come between
        }
        GC.Collect();
        GC.WaitForPendingFinalizers();
        GC.Collect();
        Assert.InRange(sections.Count(static s => s.IsAlive), 0, 2 * files);   // the last one, and the last one that has added records
        Assert.Equal(files - 1, paths.SelectMany(p => Of(p).Others).Distinct().Count());
        registry.CloseAll();
        foreach (string path in paths) AssertNoLitter(path);

        void Change(int file)
        {
            if (!rewrites)
            {
                Write(registry, file);
                return;
            }
            Assert.Equal("00", registry.ReadShared(Name(file), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
            Assert.Equal("00", registry.RewriteShared(Name(file), TransferRecord.Undivided("cc"), -1, FileRecordLock.None, FileRetryKind.None, 0));
        }

        [MethodImpl(MethodImplOptions.NoInlining)]
        int Note(string path)
        {
            sections.Add(new(Of(path).Last));
            return Of(path).Count;
        }

        LogSections Of(string path) => registry.Transactions.Changes.Logs.Of(Path.GetFullPath(path), HostFile.IdentityAt(path), new LogLocks(HostMedium.Production), out _).Sections;
    });

    /// <summary>The COMMIT of one file beside 300 that are only open allocates what it does beside three, though each has been in a COMMIT before.</summary>
    [Fact]
    public void A_commit_costs_no_more_beside_many_open_files()
    {
        long few = BytesOfACommit(beside: 3), many = BytesOfACommit(beside: 300);
        Assert.True(many <= few + 1024, $"{many:N0} bytes beside 300 open files, {few:N0} beside 3");

        static long BytesOfACommit(int beside)
        {
            long least = long.MaxValue;
            InADirectory(directory =>
            {
                var registry = RunUnit(Files(directory, beside + 1));
                OpenAll(registry, beside + 1);
                for (int i = 0; i <= beside; i++) Write(registry, i);
                Assert.Null(registry.Transactions.Commit());
                for (int i = 0; i < 10; i++)
                {
                    Write(registry, 0);
                    long before = GC.GetAllocatedBytesForCurrentThread();
                    Assert.Null(registry.Transactions.Commit());
                    least = Math.Min(least, GC.GetAllocatedBytesForCurrentThread() - before);
                }
                registry.CloseAll();
            });
            return least;
        }
    }

    /// <summary>Another program's refused OPEN has looked beside the file while a transaction that replaces its content had its notes there. The ROLLBACK leaves nothing behind.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_rollback_leaves_no_directory_after_another_program_has_looked(bool wasOpen) => InADirectory(directory =>
    {
        string file = Files(directory, 1)[0];
        File.WriteAllText(file, "aabb");
        var ours = RunUnit(file);
        if (wasOpen)
        {
            OpenAll(ours, 1);
            Assert.Null(ours.Transactions.Commit());
            ours.Close(Name(0));
        }
        ours.OpenStatic(Name(0), FileOpenMode.Output);
        Assert.Equal("00", ours.Status(Name(0)));
        Assert.Equal("61", new Unit(file, covered: false, sharing: FileSharing.NoOther).Open(FileOpenMode.Input));
        Assert.Null(ours.Transactions.Rollback());
        ours.CloseAll();
        Assert.Equal("aabb", File.ReadAllText(file));
        Assert.False(Directory.Exists(SidecarLockFiles.LockDirectoryOf(file)));
    });

    /// <summary>A READ beside the COMMITs of another program gives a long record as it was before one or as it is after it, also when it asks for no lock (§2023:14.9.30.4 GR12).</summary>
    [Fact]
    public void A_long_record_is_never_read_in_part_before_and_in_part_after_a_commit() => InADirectory(directory =>
    {
        const int Width = 200_000;
        string file = Files(directory, 1)[0];
        File.WriteAllText(file, new string('a', Width));
        bool isOver = false;
        void Write()
        {
            for (int i = 0; !Volatile.Read(ref isOver); i++)
            {
                var writer = RunUnit(static _ => false, Width, [file]);
                writer.OpenStatic(Name(0), FileOpenMode.IO);
                if (writer.ReadShared(Name(0), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _) == "00")
                    _ = writer.RewriteShared(Name(0), TransferRecord.Undivided(new string((char)('a' + i % 26), Width)), -1, FileRecordLock.None, FileRetryKind.None, 0);
                Assert.Null(writer.Transactions.Commit());
                writer.CloseAll();
            }
        }
        void Read()
        {
            try
            {
                var seen = new HashSet<char>();
                for (int i = 0; i < 400; i++)
                {
                    var reader = new FileRegistry();
                    reader.Registration.Register(Name(0), file, Width, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
                    reader.Sharing.RegisterSharing(Name(0), FileSharing.AllOther, FileLockMode.Manual, multiple: false);
                    reader.OpenStatic(Name(0), FileOpenMode.Input);
                    Assert.Equal("00", reader.Status(Name(0)));
                    Assert.Equal("00", reader.ReadShared(Name(0), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: true, FileRetryKind.None, 0, out string record));
                    Assert.Equal(Width, record.Length);
                    Assert.True(record.AsSpan().IndexOfAnyExcept(record[0]) < 0, $"READ {i}: a record of '{record[0]}' and '{record[^1]}'");
                    seen.Add(record[0]);
                    reader.CloseAll();
                }
                Assert.True(seen.Count > 3, "no COMMIT came between the READs");
            }
            finally { Volatile.Write(ref isOver, true); }
        }
        Parallel.Invoke(Write, Read);
    });

    /// <summary>A program dies at each step of a COMMIT, and another one adds a record. The COMMIT is whole or not there. By the same name its record stands first, because the other one finishes it
    /// before it adds. By a hard link the other one does not find the log, so its own can come first (DESIGN-runtime-library 2.2.2.13); both are there, once.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_record_added_after_a_death_in_a_commit_stands_behind_it(bool byAHardLink)
    {
        var found = new HashSet<string>();
        bool hasFired = true;
        for (int step = 1; hasFired; step++)
            InADirectory(directory =>
            {
                string file = Files(directory, 1)[0], other = byAHardLink ? Path.Combine(directory, "other.dat") : file;
                File.WriteAllText(file, "zz");
                if (byAHardLink) HardLink.Create(other, file);
                var medium = new FaultHostMedium(FaultHostMedium.Fault.Die, step);
                var dies = RunUnit(static _ => false, recordWidth: 2, [file], medium);
                try
                {
                    dies.OpenStatic(Name(0), FileOpenMode.Extend);
                    Write(dies, 0);
                    dies.Transactions.Commit();
                }
                catch (FaultHostMedium.Death) { }
                hasFired = medium.Fired;
                medium.Kill();
                var adds = RunUnit(other);
                OpenAll(adds, 1);
                Assert.Equal("00", adds.WriteShared(Name(0), TransferRecord.Undivided("cd"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
                Assert.Null(adds.Transactions.Commit());
                adds.CloseAll();
                var reads = RunUnit(file);
                reads.OpenStatic(Name(0), FileOpenMode.Input);
                reads.CloseAll();
                found.Add(File.ReadAllText(file));
            });
        Assert.Subset(new HashSet<string>(byAHardLink ? ["zzcd", "zzabcd", "zzcdab"] : ["zzcd", "zzabcd"]), found);
        Assert.Contains("zzabcd", found);
        Assert.Contains("zzcd", found);
    }
}
