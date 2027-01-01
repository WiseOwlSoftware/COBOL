// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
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
    private static FileRegistry RunUnit(params string[] files) => RunUnit(static _ => false, recordWidth: 2, files);

    private static FileRegistry RunUnit(Predicate<int> isRelative, int recordWidth, string[] files)
    {
        var registry = new FileRegistry();
        for (int i = 0; i < files.Length; i++)
        {
            if (isRelative(i)) registry.Registration.RegisterRelative(Name(i), files[i], recordWidth, optional: false, FileAccessMode.Sequential, relativeKeyDigits: 0, varyMin: -1, varyMax: -1);
            else registry.Registration.Register(Name(i), files[i], recordWidth, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            registry.Sharing.RegisterSharing(Name(i), FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
            registry.Transactions.RegisterCommitControl(Name(i));
        }
        return registry;
    }

    private static string Name(int i) => $"F{i}";

    private static void OpenAll(FileRegistry registry, int files)
    {
        for (int i = 0; i < files; i++)
        {
            registry.OpenStatic(Name(i), FileOpenMode.Extend);
            Assert.Equal("00", registry.Status(Name(i)));
        }
    }

    private static void Write(FileRegistry registry, int file) =>
        Assert.Equal("00", registry.WriteShared(Name(file), TransferRecord.Undivided("ab"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));

    private static string[] Files(string directory, int count)
    {
        string[] files = [.. Enumerable.Range(0, count).Select(i => Path.Combine(directory, $"f{i}.dat"))];
        foreach (string file in files) File.WriteAllBytes(file, []);
        return files;
    }

    /// <summary>A second name for a directory: a junction on Windows, which needs no right, and a symbolic link elsewhere.</summary>
    private static void LinkDirectory(string name, string target)
    {
        if (!OperatingSystem.IsWindows())
        {
            Directory.CreateSymbolicLink(name, target);
            return;
        }
        using var made = Process.Start(new ProcessStartInfo("cmd.exe", ["/c", "mklink", "/J", name, target]) { UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true })!;
        made.WaitForExit();
        Assert.Equal(0, made.ExitCode);
    }

    private static void InADirectory(Action<string> test)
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

    /// <summary>A COMMIT asks for the end of the file and for its own section. It does not go through the sections of the COMMITs before it.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_commit_looks_at_no_section_of_an_earlier_one(bool rewrites) => InADirectory(directory =>
    {
        const int Commits = 200;
        string file = Files(directory, 1)[0];
        File.WriteAllText(file, new string('a', 2 * Commits));
        var registry = RunUnit(file);
        registry.OpenStatic(Name(0), rewrites ? FileOpenMode.IO : FileOpenMode.Extend);
        void Change()
        {
            if (!rewrites)
            {
                Write(registry, 0);
                return;
            }
            Assert.Equal("00", registry.ReadShared(Name(0), previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
            Assert.Equal("00", registry.RewriteShared(Name(0), TransferRecord.Undivided("cc"), -1, FileRecordLock.None, FileRetryKind.None, 0));
        }
        LogSections Sections() => registry.Transactions.Changes.Logs.Of(Path.GetFullPath(file), HostFile.IdentityAt(file), out _).Sections;
        long second = 0, before = 0;
        for (int i = 1; i <= Commits; i++)
        {
            Change();
            Assert.Null(registry.Transactions.Commit());
            Assert.Equal(i, Sections().Count);   // no checkpoint has come between
            long looked = Sections().LookedAt - before;
            before += looked;
            if (i == 2) second = looked;
            if (i > 2) Assert.Equal(second, looked);
        }
        registry.CloseAll();
        AssertNoLitter(file);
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
}
