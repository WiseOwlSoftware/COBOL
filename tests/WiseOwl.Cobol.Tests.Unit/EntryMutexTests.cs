// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The entry mutex of a file (<see cref="EntryMutex"/>, docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.3): what it excludes, how its lock file is made and taken
/// away while others use it, and what an input-output statement asks of the host for it. Every case of the endpoint runs with the byte-range lock of the host
/// and, on Linux, with the whole-file lock that a host without open-file-description locks has.
/// <para>The cost is held by structure: after a connector's first statement, no WRITE, READ or REWRITE makes, renames or removes a name beside the file, lists its
/// lock directory or opens the lock file. No case measures time.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class EntryMutexTests : SequentialCommitControlHarness
{
    private static string DirectoryOf(string f) => SidecarLockFiles.LockDirectoryOf(f);

    private static string FenceOf(string f) => Path.Combine(DirectoryOf(f), EntryMutex.FenceName);

    private static string LockFileOf(string f) => Path.Combine(FenceOf(f), EntryMutex.FileName);

    /// <summary>Run <paramref name="body"/> on a path of its own, with the host's lock or, <paramref name="wholeFile"/>, with <see cref="WholeFileLock"/>.</summary>
    private static void OnAFile(bool wholeFile, Action<string> body)
    {
        if (wholeFile && OperatingSystem.IsWindows()) return;   // Windows has no other lock than the byte range
        string dir = ScratchDirectory.Create("emx-");
        using var forced = wholeFile ? HostRegionLocks.Forcing(SidecarRegionLocks.Host) : null;
        try { body(Path.Combine(dir, "f.dat")); }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <inheritdoc cref="OnAFile(bool, Action{string})"/>
    private static async Task OnAFile(bool wholeFile, Func<string, Task> body)
    {
        if (wholeFile && OperatingSystem.IsWindows()) return;
        string dir = ScratchDirectory.Create("emx-");
        using var forced = wholeFile ? HostRegionLocks.Forcing(SidecarRegionLocks.Host) : null;
        try { await body(Path.Combine(dir, "f.dat")); }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static void Granted(EntryMutex mutex, bool exclusive) => Assert.Equal(RegionLockResult.Ok, mutex.Hold(exclusive, wait: false));

    private static void Refused(EntryMutex mutex, bool exclusive) => Assert.Equal(RegionLockResult.Held, mutex.Hold(exclusive, wait: false));

    // ── What the mutex excludes ─────────────────────────────────────────────────────────────────────────────────────

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void An_exclusive_hold_excludes_every_other_and_shared_holds_exclude_only_an_exclusive_one(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        using EntryMutex a = EntryMutex.For(f), b = EntryMutex.For(f), c = EntryMutex.For(f);
        Granted(a, exclusive: true);
        Refused(b, exclusive: true);
        Refused(b, exclusive: false);
        a.Release();
        Granted(b, exclusive: false);
        Granted(c, exclusive: false);
        Refused(a, exclusive: true);
        b.Release();
        Refused(a, exclusive: true);
        c.Release();
        Granted(a, exclusive: true);
        a.Release();
        a.Release();   // not held: nothing happens
        Granted(b, exclusive: true);
    });

    /// <summary>A change that waits is let in before a retrieval that comes after it, so retrievals in number do not keep it out.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task A_waiting_change_is_let_in_before_a_later_retrieval(bool wholeFile) => await OnAFile(wholeFile, async f =>
    {
        using EntryMutex first = EntryMutex.For(f), change = EntryMutex.For(f), later = EntryMutex.For(f);
        Granted(later, exclusive: false);
        Granted(first, exclusive: false);
        later.Release();
        var order = new List<string>();
        var changing = Task.Run(() =>
        {
            Assert.Equal(RegionLockResult.Ok, change.Hold(exclusive: true));
            lock (order) order.Add("change");
            change.Release();
        });
        SpinWait.SpinUntil(() => later.AChangeIsWaiting() || changing.IsCompleted);
        Assert.False(changing.IsCompleted);
        var reading = Task.Run(() =>
        {
            Assert.Equal(RegionLockResult.Ok, later.Hold(exclusive: false));
            lock (order) order.Add("retrieval");
        });
        first.Release();
        await Task.WhenAll(changing, reading);
        Assert.Equal(["change", "retrieval"], order);
    });

    /// <summary>An endpoint that holds the mutex shared and asks for it exclusively waits for the others and not for itself: a settle that finds the caller's shared
    /// hold can therefore not wait for ever.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_shared_hold_becomes_an_exclusive_one_without_waiting_for_itself(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        using EntryMutex a = EntryMutex.For(f), b = EntryMutex.For(f);
        Granted(a, exclusive: false);
        Granted(a, exclusive: true);
        Refused(b, exclusive: false);
        a.Release();
        Granted(b, exclusive: false);
        Granted(a, exclusive: false);
        Refused(a, exclusive: true);
        b.Release();
        Granted(a, exclusive: true);
    });

    // ── Races that are lost, and a host without the lock ────────────────────────────────────────────────────────────

    /// <summary>A race that is lost to a closing endpoint says nothing about the host, so the next tries are paced and one of them has the lock. Tries that are all lost, to nobody
    /// that was seen, end: the lock is not to be had here. The hold after that believes it sooner, and has the lock when the cause is gone.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Races_that_are_lost_in_a_row_end_with_the_lock_or_with_the_finding_that_there_is_none(bool wait) => OnAFile(wholeFile: false, f =>
    {
        int pauses = 0, lost = EntryMutex.LostTries - 1;
        SidecarLockFiles.PauseObserver.Value = _ => pauses++;
        try
        {
            using EntryMutex mutex = EntryMutex.For(f);
            mutex.LosesTheRace = attempt => attempt < lost;
            Assert.Equal(RegionLockResult.Ok, mutex.Hold(exclusive: true, wait));
            Assert.Equal(lost, pauses);
            using EntryMutex none = EntryMutex.For(f);
            none.LosesTheRace = _ => true;
            pauses = 0;
            Assert.Equal(RegionLockResult.Unavailable, none.Hold(exclusive: true, wait));
            Assert.Equal(lost, pauses);
            pauses = 0;
            Assert.Equal(RegionLockResult.Unavailable, none.Hold(exclusive: true, wait));
            Assert.InRange(pauses, 1, lost / 2);
            mutex.Release();
            none.LosesTheRace = null;
            Assert.Equal(RegionLockResult.Ok, none.Hold(exclusive: true, wait));
        }
        finally { SidecarLockFiles.PauseObserver.Value = null; }
    });

    /// <summary>Other endpoints take the file away again and again while this one waits for its lock. Each wait is another's progress and no sign of a host without the lock, so there is no
    /// number of them after which the statement would go on without the mutex.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Tries_that_wait_for_another_endpoint_are_not_counted_as_lost(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        if (OperatingSystem.IsWindows()) return;   // it removes no file that is open
        int left = 2 * EntryMutex.LostTries;
        var threads = new List<Thread>();
        using EntryMutex late = EntryMutex.For(f);
        SidecarLockFiles.PauseObserver.Value = _ => Thread.Yield();
        try
        {
            late.Observer = moment =>
            {
                if (moment != EntryMutex.Moment.Opened || left-- <= 0) return;
                var holder = EntryMutex.For(f);
                Granted(holder, exclusive: true);
                var taking = new Thread(() =>
                {
                    Thread.Sleep(5);   // the endpoint asks for the lock meanwhile; one that comes later has lost a try, and the next wait forgives it
                    File.Delete(LockFileOf(f));
                    holder.DropAsADeathDoes();
                });
                threads.Add(taking);
                taking.Start();
            };
            Assert.Equal(RegionLockResult.Ok, late.Hold(exclusive: true));
            Assert.True(left <= 0);
        }
        finally
        {
            SidecarLockFiles.PauseObserver.Value = null;
            threads.ForEach(thread => thread.Join());
        }
    });

    /// <summary>What stands at the name of the lock file and never becomes a lock: a link to nowhere, a pipe, a file that another program shares with nobody. No statement waits
    /// for it. A connector outside commit control goes on without the mutex, the byte at the end of the file keeps its records apart from others', and a transaction does
    /// not begin.</summary>
    [Theory]
    [InlineData("link")]
    [InlineData("pipe")]
    [InlineData("alone")]
    [InlineData("readers")]
    public void A_name_that_never_becomes_a_lock_is_not_waited_for(string kind) => OnAFile(wholeFile: false, f =>
    {
        bool isWindowsKind = kind is "alone" or "readers";
        if (OperatingSystem.IsWindows() != isWindowsKind || !isWindowsKind && !OfdRegionLocks.Available) return;
        File.WriteAllText(f, "C1");
        Directory.CreateDirectory(FenceOf(f));
        FileStream? program = null;
        if (kind == "link") File.CreateSymbolicLink(LockFileOf(f), "/nowhere/at-all");
        else if (kind == "pipe")
        {
            using var make = System.Diagnostics.Process.Start("mkfifo", LockFileOf(f));
            make.WaitForExit();
            Assert.Equal(0, make.ExitCode);
        }
        else program = new FileStream(LockFileOf(f), FileMode.Create, FileAccess.ReadWrite, kind == "alone" ? FileShare.None : FileShare.Read);
        SidecarLockFiles.PauseObserver.Value = _ => Thread.Yield();
        try
        {
            foreach (int edition in new[] { 85, 2023 })
            {
                var u = new Unit(f, covered: false, sharing: edition == 85 ? null : FileSharing.AllOther, edition: edition);
                Ok(u.Open(FileOpenMode.Extend));
                Ok(u.Write("X1"));
                Ok(u.Close());
                Ok(u.Open(FileOpenMode.Input));
                Ok(u.Read(out string first));
                Assert.Equal("C1", first);
                Ok(u.Close());
            }
            Assert.Equal("C1X1X1", ContentOf(f));
            var t = new Unit(f, covered: true, sharing: FileSharing.AllOther);
            string opened = t.Open(FileOpenMode.Extend);
            Assert.Equal("30", opened == "00" ? t.Write("T1") : opened);
            Assert.Equal("C1X1X1", ContentOf(f));
        }
        finally
        {
            SidecarLockFiles.PauseObserver.Value = null;
            program?.Dispose();
        }
    });

    private static string ContentOf(string f)
    {
        using var reader = new StreamReader(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete));
        return reader.ReadToEnd();
    }

    /// <summary>A directory in which the host makes no name, and says of the new name that it leads nowhere, as <c>/proc/self</c> does: no lock can be had there, and
    /// an endpoint that waits is told so at its first try. It is no lost race, which is tried again.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_directory_the_host_makes_no_name_in_has_no_lock_and_nothing_to_wait_for(bool exclusive)
    {
        if (!OperatingSystem.IsLinux()) return;   // no other host has such a directory
        using var mutex = EntryMutex.For("/proc/self/mem");
        mutex.LosesTheRace = attempt => attempt == 0 ? false : throw new InvalidOperationException("tried again");
        Assert.Equal(RegionLockResult.Unavailable, mutex.Hold(exclusive, wait: true));
    }

    /// <summary>An endpoint opens the lock file; before it asks for the lock the last other endpoint takes the file away, and a third makes a new one and holds it. The first
    /// finds that the name leads to another file, whatever the host tells about the names of an open file: the lock it meets under the name is the third's, and not
    /// its own. So one endpoint holds the mutex and not two.</summary>
    [Theory]
    [InlineData(false, false)]
    [InlineData(false, true)]
    [InlineData(true, false)]
    [InlineData(true, true)]
    public void An_endpoint_whose_file_was_taken_away_does_not_take_another_ones_lock_for_its_own(bool wholeFile, bool hostCountsNames) => OnAFile(wholeFile, f =>
    {
        EntryMutex.DoesNotCountNames.Value = !hostCountsNames;
        try
        {
            var closing = EntryMutex.For(f);
            Granted(closing, exclusive: true);
            closing.Release();
            using EntryMutex late = EntryMutex.For(f), next = EntryMutex.For(f);
            late.Observer = moment =>
            {
                if (moment != EntryMutex.Moment.Opened || next.IsHeld) return;
                closing.Dispose();
                Granted(next, exclusive: true);
            };
            Refused(late, exclusive: true);
            late.Observer = null;
            next.Release();
            Granted(late, exclusive: true);
            Refused(next, exclusive: true);
        }
        finally { EntryMutex.DoesNotCountNames.Value = false; }
    });

    /// <summary>A host that does not tell which file a handle is on leaves an endpoint unable to know whether a lock it meets under the name is its own. It then does not hold
    /// the mutex, so two never do. A host that lets no name be taken from an open file needs no telling.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void On_a_host_that_does_not_tell_one_file_from_another_no_two_endpoints_hold_the_mutex(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        EntryMutex.DoesNotTellFiles.Value = EntryMutex.DoesNotCountNames.Value = true;
        try
        {
            var closing = EntryMutex.For(f);
            bool holds = HostFile.ShareModesAreMandatory;
            Assert.Equal(holds ? RegionLockResult.Ok : RegionLockResult.Unavailable, closing.Hold(exclusive: true, wait: false));
            closing.Release();
            using EntryMutex late = EntryMutex.For(f), next = EntryMutex.For(f);
            bool taken = false;
            late.Observer = moment =>
            {
                if (moment != EntryMutex.Moment.Opened || taken) return;
                taken = true;
                closing.Dispose();
                next.Hold(exclusive: true, wait: false);
            };
            late.Hold(exclusive: true, wait: false);
            Assert.True(taken);
            Assert.False(late.IsHeld && next.IsHeld);
        }
        finally { EntryMutex.DoesNotTellFiles.Value = EntryMutex.DoesNotCountNames.Value = false; }
    });

    /// <summary>What a program meets there: no transaction can begin, so an OPEN under commit control that may change the file is refused with the permanent error and changes nothing, and
    /// a connector outside commit control goes on.</summary>
    [Fact]
    public void On_a_host_that_does_not_tell_one_file_from_another_no_transaction_begins() => OnAFile(wholeFile: false, f =>
    {
        if (HostFile.ShareModesAreMandatory) return;
        File.WriteAllText(f, "C1", Encoding.Latin1);
        EntryMutex.DoesNotTellFiles.Value = true;
        try
        {
            var covered = new Unit(f, covered: true, sharing: FileSharing.AllOther);
            Assert.Equal("30", covered.Open(FileOpenMode.Extend));
            var plain = new Unit(f, covered: false, sharing: FileSharing.AllOther);
            Ok(plain.Open(FileOpenMode.Extend));
            Ok(plain.Write("X1"));
            Ok(plain.Close());
            Assert.Equal("C1X1", File.ReadAllText(f, Encoding.Latin1));
        }
        finally { EntryMutex.DoesNotTellFiles.Value = false; }
    });

    /// <summary>Endpoints that come and go in number, each the last at some moment, on a host that does not tell how many names an open file has.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Endpoints_that_open_and_close_all_the_time_exclude_each_other_where_no_names_are_counted(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        const int Threads = 4, Times = 400;
        EntryMutex.DoesNotCountNames.Value = true;
        int count = 0;
        try
        {
            Task.WaitAll([.. Enumerable.Range(0, Threads).Select(_ => Task.Factory.StartNew(() =>
            {
                for (int i = 0; i < Times; i++)
                {
                    using var mutex = EntryMutex.For(f);
                    Assert.Equal(RegionLockResult.Ok, mutex.Hold(exclusive: true));
                    int read = Volatile.Read(ref count);
                    Thread.Yield();
                    Volatile.Write(ref count, read + 1);
                }
            }, TaskCreationOptions.LongRunning))]);
        }
        finally { EntryMutex.DoesNotCountNames.Value = false; }
        Assert.Equal(Threads * Times, count);
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    // ── Transactions ────────────────────────────────────────────────────────────────────────────────────────────────

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_transaction_that_begins_makes_every_endpoint_list_the_directory_again(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        using EntryMutex owner = EntryMutex.For(f), other = EntryMutex.For(f);
        Granted(other, exclusive: false);
        Assert.False(other.NoTransactionSince());   // nothing is known yet
        other.NoteNoTransaction();
        Assert.True(other.NoTransactionSince());
        other.Release();
        Assert.True(other.NoTransactionSince());
        Granted(owner, exclusive: true);
        owner.AnnounceTransaction();
        Assert.False(other.NoTransactionSince());
        other.NoteNoTransaction();                  // outside a hold: the transaction's files may not be there yet
        Assert.False(other.NoTransactionSince());
        owner.Release();
        Granted(other, exclusive: true);
        Assert.False(other.NoTransactionSince());
        other.NoteNoTransaction();
        other.Release();
        Assert.True(other.NoTransactionSince());
    });

    [Fact]
    public void A_transaction_is_announced_only_under_the_exclusive_hold() => OnAFile(wholeFile: false, f =>
    {
        using var mutex = EntryMutex.For(f);
        Assert.Throws<InvalidOperationException>(mutex.AnnounceTransaction);
        Granted(mutex, exclusive: false);
        Assert.Throws<InvalidOperationException>(mutex.AnnounceTransaction);
    });

    // ── Unsent records ──────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Several endpoints hold the byte of unsent records at a time, outside a hold of the mutex too, and it says nothing against a hold; the last one to give it back
    /// ends it, by its death as well.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Unsent_records_are_seen_from_another_endpoint_until_the_last_are_sent(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        using EntryMutex asks = EntryMutex.For(f), one = EntryMutex.For(f);
        var two = EntryMutex.For(f);
        foreach (var mutex in new[] { one, two })
        {
            Granted(mutex, exclusive: false);
            Assert.True(mutex.HoldUnsent());
            mutex.Release();
        }
        Assert.Equal(RegionLockResult.Held, Elsewhere());
        one.ReleaseUnsent();
        Assert.Equal(RegionLockResult.Held, Elsewhere());
        two.DropAsADeathDoes();
        Assert.Equal(RegionLockResult.Ok, Elsewhere());
        Granted(one, exclusive: true);
        Assert.True(one.HoldUnsent());
        one.Release();
        Assert.Equal(RegionLockResult.Held, Elsewhere());

        RegionLockResult Elsewhere()
        {
            Granted(asks, exclusive: true);
            try { return asks.UnsentElsewhere(); }
            finally { asks.Release(); }
        }
    });

    [Fact]
    public void Unsent_records_come_to_wait_and_are_asked_about_under_the_mutex_alone() => OnAFile(wholeFile: false, f =>
    {
        using var mutex = EntryMutex.For(f);
        Assert.Throws<InvalidOperationException>(() => mutex.HoldUnsent());
        Granted(mutex, exclusive: false);
        Assert.Throws<InvalidOperationException>(() => mutex.UnsentElsewhere());
    });

    /// <summary>An endpoint that closes while another has unsent records leaves the lock file, whose lock they hold, where it is.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_closing_endpoint_leaves_the_lock_file_to_one_with_unsent_records(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        var has = EntryMutex.For(f);
        Granted(has, exclusive: false);
        Assert.True(has.HoldUnsent());
        has.Release();
        var closing = EntryMutex.For(f);
        Granted(closing, exclusive: true);
        closing.Dispose();
        using (var asks = EntryMutex.For(f))
        {
            Granted(asks, exclusive: true);
            Assert.Equal(RegionLockResult.Held, asks.UnsentElsewhere());
        }
        has.Dispose();
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    // ── The life of the lock file ───────────────────────────────────────────────────────────────────────────────────

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void The_last_endpoint_to_close_takes_the_lock_directory_away_and_an_earlier_one_never_breaks_the_exclusion(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        EntryMutex a = EntryMutex.For(f), b = EntryMutex.For(f);
        Granted(a, exclusive: false);
        Granted(b, exclusive: false);
        a.Release();
        a.Dispose();
        using (var c = EntryMutex.For(f))
        {
            Refused(c, exclusive: true);   // b holds it still
            Assert.Equal(1, b.Joins);
            b.Release();
            Granted(c, exclusive: true);
            Refused(b, exclusive: true);
        }
        Granted(b, exclusive: true);
        using (var d = EntryMutex.For(f)) Refused(d, exclusive: false);
        b.Dispose();
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    /// <summary>Endpoints that come and go while others hold the mutex: at no moment do two hold it exclusively, and the last leaves nothing.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void Endpoints_that_come_and_go_never_hold_two_files_at_once(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        int inside = 0, met = 0, turns = 0;
        Parallel.For(0, 6, new ParallelOptions { MaxDegreeOfParallelism = 6 }, i =>
        {
            var random = new Random(i);
            using var kept = i % 2 == 0 ? EntryMutex.For(f) : null;
            for (int n = 0; n < 60; n++)
            {
                var mutex = kept ?? EntryMutex.For(f);
                if (mutex.Hold(exclusive: true) == RegionLockResult.Ok)
                {
                    if (Interlocked.Increment(ref inside) != 1) Interlocked.Increment(ref met);
                    if (random.Next(3) == 0) Thread.Yield();
                    Interlocked.Decrement(ref inside);
                    Interlocked.Increment(ref turns);
                    mutex.Release();
                }
                if (kept is null) mutex.Dispose();
            }
        });
        Assert.Equal((0, 360), (met, turns));
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    /// <summary>An operator or a clean-up removes the lock directory under an endpoint (a host with mandatory share modes refuses it): the next hold is on the file
    /// that stands then.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_lock_directory_removed_under_an_endpoint_is_made_again(bool wholeFile) => OnAFile(wholeFile, f =>
    {
        using EntryMutex a = EntryMutex.For(f), b = EntryMutex.For(f);
        Granted(a, exclusive: true);
        a.NoteNoTransaction();
        a.Release();
        if (HostFile.ShareModesAreMandatory)
        {
            Assert.ThrowsAny<Exception>(() => File.Delete(LockFileOf(f)));
            return;
        }
        Directory.Delete(DirectoryOf(f), recursive: true);
        Assert.False(a.NoTransactionSince());   // what was known of the directory is known no more
        Granted(b, exclusive: true);
        Refused(a, exclusive: true);
        b.Release();
        Granted(a, exclusive: true);
        Refused(b, exclusive: true);
    });

    /// <summary>What a killed run unit leaves is used by the next endpoint and goes with it, whether it died between two statements or while it was
    /// taking the file away.</summary>
    [Theory]
    [InlineData(false, 0)]
    [InlineData(true, 0)]
    [InlineData(false, 5)]
    [InlineData(true, 5)]
    public void The_lock_file_of_a_killed_run_unit_serves_the_next_and_goes_with_it(bool wholeFile, int length) => OnAFile(wholeFile, f =>
    {
        var killed = EntryMutex.For(f);
        Granted(killed, exclusive: true);
        killed.DropAsADeathDoes();
        Assert.True(File.Exists(LockFileOf(f)));
        if (length != 0) File.WriteAllBytes(LockFileOf(f), new byte[length]);
        var next = EntryMutex.For(f);
        Granted(next, exclusive: true);
        next.NoteNoTransaction();
        Assert.True(next.NoTransactionSince());
        using (var other = EntryMutex.For(f)) Refused(other, exclusive: true);
        next.Dispose();
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    [Fact]
    public void An_open_takes_away_the_lock_file_a_killed_run_unit_left() => OnAFile(wholeFile: false, f =>
    {
        File.WriteAllText(f, "C1", Encoding.Latin1);
        var killed = EntryMutex.For(f);
        Granted(killed, exclusive: true);
        killed.DropAsADeathDoes();
        var u = new Unit(f, covered: false);
        Ok(u.Open(FileOpenMode.Input));
        Assert.False(Directory.Exists(DirectoryOf(f)));
        Ok(u.Close());
    });

    /// <summary>What a process that was killed while it took names away left: on Windows a name is changed before it is deleted, and a death in between leaves the changed
    /// one. The next run unit that opens the file takes it away, so an earlier runtime is not refused any longer.</summary>
    [Fact]
    public void An_open_takes_away_the_names_a_run_unit_killed_during_a_removal_left() => OnAFile(wholeFile: false, f =>
    {
        if (!OperatingSystem.IsWindows()) return;   // no other host changes a name first
        File.WriteAllText(f, "C1", Encoding.Latin1);
        Directory.CreateDirectory(FenceOf(f));
        File.WriteAllBytes(Path.Combine(FenceOf(f), $"gone-{Guid.NewGuid():N}"), new byte[3]);
        Directory.CreateDirectory(Path.Combine(DirectoryOf(f), $".wolk-gone-{Guid.NewGuid():N}"));
        var u = new Unit(f, covered: false);
        Ok(u.Open(FileOpenMode.Input));
        Assert.False(Directory.Exists(DirectoryOf(f)));
        Ok(u.Close());
    });

    // ── The runtime of previews 1 and 2 ─────────────────────────────────────────────────────────────────────────────

    /// <summary>Previews 1 and 2 look for the names <c>txn-*</c> and probe each with <c>.live</c> as a transaction's holder. The directory the lock file is in answers
    /// as a holder that cannot be observed, which they treat as a transaction that holds the whole file.</summary>
    [Fact]
    public void An_earlier_runtime_finds_a_transaction_it_cannot_observe_while_an_endpoint_stands() => OnAFile(wholeFile: false, f =>
    {
        using (var mutex = EntryMutex.For(f))
        {
            Granted(mutex, exclusive: false);
            mutex.Release();
            string name = Path.GetFileName(Assert.Single(Directory.GetFileSystemEntries(DirectoryOf(f), "txn-*.live"))!);
            Assert.Equal("txn-0.live", name);
            Assert.Equal(HostFile.LockFileState.Unobservable, HostFile.ProbeLockFile(Path.Combine(DirectoryOf(f), name)));
        }
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    /// <summary>A statement of an earlier runtime that holds its form of the mutex when the first endpoint comes is waited for.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task A_statement_of_an_earlier_runtime_under_way_is_waited_for(bool wholeFile) => await OnAFile(wholeFile, async f =>
    {
        using var older = SidecarRegionLocks.ForPath(f);
        Assert.Equal(RegionLockResult.Ok, older.Hold(HostRegionLocks.EntryMutexByte, exclusive: true, wait: true));
        using var mutex = EntryMutex.For(f);
        bool released = false, grantedAfter = false;
        var asking = Task.Run(() =>
        {
            Assert.Equal(RegionLockResult.Ok, mutex.Hold(exclusive: true));
            grantedAfter = Volatile.Read(ref released);
        });
        SpinWait.SpinUntil(() => File.Exists(LockFileOf(f)) || asking.IsCompleted);
        Volatile.Write(ref released, true);
        older.Release(HostRegionLocks.EntryMutexByte);
        await asking;
        Assert.True(grantedAfter);
    });

    /// <summary>The lock file of an earlier runtime on Windows: both its bytes locked, it holds the mutex; the first alone, it is alive and holds nothing; neither, its
    /// process is gone.</summary>
    [Fact]
    public void An_earlier_runtimes_lock_file_on_Windows_reads_live_idle_and_dead() => OnAFile(wholeFile: false, f =>
    {
        if (!OperatingSystem.IsWindows()) return;
        Directory.CreateDirectory(DirectoryOf(f));
        string path = Path.Combine(DirectoryOf(f), $"r{HostRegionLocks.EntryMutexByte:x16}-X-{Guid.NewGuid():N}");
        using (var holder = new FileStream(path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete))
        {
            holder.Lock(0, 1);
            holder.Lock(1, 1);
            Assert.Equal(HostFile.LockFileState.Live, HostFile.ProbeLockFile(path));
            holder.Unlock(1, 1);
            Assert.Equal(HostFile.LockFileState.Idle, HostFile.ProbeLockFile(path));
            using var mutex = EntryMutex.For(f);
            Granted(mutex, exclusive: true);
        }
        Assert.Equal(HostFile.LockFileState.Dead, SidecarLockFiles.Observe(path));
        Assert.False(File.Exists(path));
    });

    // ── What a statement asks of the host ───────────────────────────────────────────────────────────────────────────

    public static TheoryData<FileOrg, bool, FileSharing?, int> EveryOrganization()
    {
        var rows = new TheoryData<FileOrg, bool, FileSharing?, int>();
        foreach (var (org, lines) in new[] { (FileOrg.Sequential, false), (FileOrg.Sequential, true), (FileOrg.Relative, false), (FileOrg.Indexed, false) })
        {
            rows.Add(org, lines, null, 85);
            rows.Add(org, lines, null, 2023);
            rows.Add(org, lines, FileSharing.AllOther, 2023);
        }
        return rows;
    }

    /// <summary>A file that nobody else uses, of every organization, at COBOL-85's one sharing mode, at the default of the current edition and under SHARING WITH ALL
    /// OTHER: after the first statement of a connector no WRITE, READ or REWRITE makes, renames or removes a name beside the file, lists the lock
    /// directory or opens the lock file again.</summary>
    [Theory]
    [MemberData(nameof(EveryOrganization))]
    public void A_statement_on_a_file_nobody_shares_asks_for_no_name_no_listing_and_no_open(FileOrg org, bool lines, FileSharing? sharing, int edition)
    {
        const int Records = 200;
        string dir = ScratchDirectory.Create("emq-");
        try
        {
            string f = Path.Combine(dir, "f.dat");
            var medium = new FaultHostMedium();
            var reg = new FileRegistry { Medium = medium };
            switch (org)
            {
                case FileOrg.Relative: reg.Registration.RegisterRelative("F", f, 8, false, FileAccessMode.Sequential, 4, -1, -1, edition: edition); break;
                case FileOrg.Indexed: reg.Registration.RegisterIndexed("F", f, 8, false, FileAccessMode.Sequential, [new(0, 8)], -1, -1, edition: edition); break;
                default: reg.Registration.Register("F", f, 8, lines, false, -1, -1, edition: edition); break;
            }
            if (sharing is { } s) reg.Sharing.RegisterSharing("F", s, LockModeRequiredBy(s), multiple: false);

            string Write(int i) => reg.WriteShared("F", TransferRecord.Undivided($"{i:D8}"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
            string Read(out string image) => reg.ReadShared("F", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out image);

            reg.OpenStatic("F", FileOpenMode.Output);
            Assert.Equal("00", reg.Status("F"));
            Assert.Equal("00", Write(0));
            AsksNothing(() => { for (int i = 1; i < Records; i++) Assert.Equal("00", Write(i)); });
            reg.Close("F");

            reg.OpenStatic("F", FileOpenMode.IO);
            Assert.Equal("00", reg.Status("F"));
            Assert.Equal("00", Read(out _));
            Assert.Equal("00", Rewrite(0));
            AsksNothing(() =>
            {
                for (int i = 1; i < Records; i++)
                {
                    Assert.Equal("00", Read(out string image));
                    Assert.Equal($"{i:D8}", image.TrimEnd());
                    if (i % 4 == 0) Assert.Equal("00", Rewrite(i));
                }
                Assert.Equal("10", Read(out _));
            });
            reg.Close("F");
            Assert.False(Directory.Exists(DirectoryOf(f)));

            string Rewrite(int i) => reg.RewriteShared("F", TransferRecord.Undivided($"{i:D8}"), -1, FileRecordLock.None, FileRetryKind.None, 0);

            void AsksNothing(Action statements)
            {
                int listings = medium.Listings, joins = medium.MutexJoins;
                Assert.Empty(NamesChangedBy(dir, statements));
                Assert.Equal((listings, joins), (medium.Listings, medium.MutexJoins));
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A READ asks the host once whether another run unit holds a record lock on the file, in every organization, and a WRITE does not ask.</summary>
    [Theory]
    [MemberData(nameof(EveryOrganization))]
    public void A_read_asks_once_whether_another_run_unit_holds_record_locks(FileOrg org, bool lines, FileSharing? sharing, int edition) => OnAFile(wholeFile: false, f =>
    {
        const int Records = 40;
        var host = new CountingHost();
        using var forced = HostRegionLocks.Forcing(host);
        var reg = new FileRegistry();
        switch (org)
        {
            case FileOrg.Relative: reg.Registration.RegisterRelative("F", f, 8, false, FileAccessMode.Sequential, 4, -1, -1, edition: edition); break;
            case FileOrg.Indexed: reg.Registration.RegisterIndexed("F", f, 8, false, FileAccessMode.Sequential, [new(0, 8)], -1, -1, edition: edition); break;
            default: reg.Registration.Register("F", f, 8, lines, false, -1, -1, edition: edition); break;
        }
        if (sharing is { } s) reg.Sharing.RegisterSharing("F", s, LockModeRequiredBy(s), multiple: false);
        reg.OpenStatic("F", FileOpenMode.Output);
        for (int i = 0; i < Records; i++)
            Assert.Equal("00", reg.WriteShared("F", TransferRecord.Undivided($"{i:D8}"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        reg.Close("F");
        Assert.Equal(0, host.Questions);
        reg.OpenStatic("F", FileOpenMode.Input);
        for (int i = 0; i < Records; i++)
        {
            Assert.Equal("00", reg.ReadShared("F", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
            Assert.Equal(i + 1, host.Questions);
        }
        reg.Close("F");
    });

    /// <summary>The host of this process, which counts the questions about <see cref="HostRegionLocks.LockPresenceByte"/>.</summary>
    private sealed class CountingHost : IRegionLockHost
    {
        internal int Questions { get; private set; }

        public HoldCost HoldCost => HoldCost.Independent;   // the endpoint is the counting one, with nothing around it

        public RegionLocks Open(Microsoft.Win32.SafeHandles.SafeFileHandle handle, string hostPath, bool writable) =>
            new Endpoint(this, HostRegionLocks.HostOfThisProcess.Open(handle, hostPath, writable));

        private sealed class Endpoint(CountingHost host, RegionLocks inner) : RegionLocks(inner.Writable)
        {
            internal override bool ExclusiveNeedsWritableHandle => inner.ExclusiveNeedsWritableHandle;

            internal override RegionLockResult Hold(long offset, bool exclusive, bool wait) => inner.Hold(offset, exclusive, wait);

            internal override RegionLockResult HeldByAnother(long offset)
            {
                if (offset == HostRegionLocks.LockPresenceByte) host.Questions++;
                return inner.HeldByAnother(offset);
            }

            internal override void Release(long offset) => inner.Release(offset);

            public override void Dispose() => inner.Dispose();
        }
    }

    /// <summary>The names made, renamed or removed under <paramref name="directory"/> while <paramref name="statements"/> run, as the operating environment reports them. A last
    /// name made after them marks the end of the report, which is in order.</summary>
    private static List<string> NamesChangedBy(string directory, Action statements)
    {
        const string Last = "last.name";
        var seen = new List<string>();
        using var end = new ManualResetEventSlim();
        using var watcher = new FileSystemWatcher(directory) { IncludeSubdirectories = true, NotifyFilter = NotifyFilters.FileName | NotifyFilters.DirectoryName };
        void See(object _, FileSystemEventArgs e)
        {
            if (Path.GetFileName(e.Name) == Last) end.Set();
            else lock (seen) seen.Add($"{e.ChangeType} {e.Name}");
        }
        watcher.Created += See;
        watcher.Deleted += See;
        watcher.Renamed += See;
        watcher.EnableRaisingEvents = true;
        statements();
        File.WriteAllBytes(Path.Combine(directory, Last), []);
        end.Wait();
        watcher.EnableRaisingEvents = false;
        File.Delete(Path.Combine(directory, Last));
        lock (seen) return [.. seen];
    }

    /// <summary>The exception path: the medium refuses the record's bytes, the statement ends unsuccessfully, and the mutex is not held any more.</summary>
    [Fact]
    public void A_write_the_medium_refuses_gives_the_entry_mutex_back() => OnAFile(wholeFile: false, f =>
    {
        File.WriteAllText(f, "C1", Encoding.Latin1);
        bool refuse = false;
        var medium = new FaultHostMedium
        {
            BeforeOperation = op =>
            {
                if (refuse && op == "write f.dat") throw new IOException("the test medium refused the record's bytes");
            },
        };
        var u = new Unit(f, covered: false, medium, sharing: FileSharing.AllOther);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        refuse = true;
        Assert.NotEqual("00", u.Write("X2"));
        refuse = false;
        using (var other = EntryMutex.For(f)) Granted(other, exclusive: true);
        u.Reg.CloseAll();   // the permanent error (9.1.13.1) ends the connector's statements; the run unit's end closes it
        Assert.False(Directory.Exists(DirectoryOf(f)));
    });

    /// <summary>A handle open on the lock file that admits neither a rename nor a removal, as a scanner or an indexer holds it, is in nobody's way.</summary>
    [Fact]
    public void A_handle_of_a_scanner_on_the_lock_file_never_stands_in_the_writers_way() => OnAFile(wholeFile: false, f =>
    {
        File.WriteAllText(f, "C1", Encoding.Latin1);
        var u = new Unit(f, covered: false, new FaultHostMedium(), sharing: FileSharing.AllOther);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        using (new FileStream(LockFileOf(f), FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
        {
            for (int i = 0; i < 10; i++) Ok(u.Write("X2"));
            Ok(u.Close());
        }
        using (var next = EntryMutex.For(f)) Granted(next, exclusive: true);
        Assert.False(Directory.Exists(DirectoryOf(f)));
        Assert.Equal("C1X1" + string.Concat(Enumerable.Repeat("X2", 10)), File.ReadAllText(f, Encoding.Latin1));
    });

    // ── Records that are in the connector's input-output areas ──────────────────────────────────────────────────────

    /// <summary>A COBOL-85 WRITE that leaves its record in the connector's areas is refused all the same while another run unit's transaction holds the end of the
    /// file (§2023:9.1.13.8 GR1, '51'), and goes on when the transaction has ended.</summary>
    [Fact]
    public void A_write_that_fills_the_areas_meets_a_transaction_that_began_since_the_last_one() => OnAFile(wholeFile: false, f =>
    {
        File.WriteAllText(f, "C1", Encoding.Latin1);
        var u = new Unit(f, covered: false, new FaultHostMedium(), edition: 85);
        Ok(u.Open(FileOpenMode.Extend));
        Ok(u.Write("X1"));
        Ok(u.Write("X2"));
        var t = new Unit(f, covered: true, new FaultHostMedium(), sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.IO));
        Ok(t.Read(out _));
        Ok(t.Rewrite("T1"));
        Assert.Equal("51", u.Write("X3"));
        OkCommit(t);
        Ok(u.Write("X4"));
        Ok(u.Close());
        Ok(t.Close());
        OkCommit(t);   // gives back what the CLOSE of a file under commit control keeps
        Assert.Equal("T1X1X2X4", File.ReadAllText(f, Encoding.Latin1));
    });

    /// <summary>A COBOL-85 READ takes its records from the connector's areas while no transaction has begun. A record that a transaction appends is held by it
    /// ('51'), and one that the areas hold is not delivered after the ROLLBACK that took it back (§2023:14.9.36.4 GR3).</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_read_from_the_areas_meets_a_transaction_and_never_delivers_what_it_took_back(bool commits) => OnAFile(wholeFile: false, f =>
    {
        File.WriteAllText(f, "C1C2C3", Encoding.Latin1);
        var u = new Unit(f, covered: false, new FaultHostMedium(), edition: 85);
        Ok(u.Open(FileOpenMode.Input));
        Ok(u.Read(out string image));
        Assert.Equal("C1", image);
        var t = new Unit(f, covered: true, new FaultHostMedium(), sharing: FileSharing.AllOther);
        Ok(t.Open(FileOpenMode.Extend));
        Ok(t.Write("T4"));
        Ok(u.Read(out image));        // nobody's; the areas are filled again beside the transaction, with its record in them
        Assert.Equal("C2", image);
        if (commits)
        {
            Ok(u.Read(out image));
            Assert.Equal("C3", image);
            Assert.Equal("51", u.Read(out _));
            OkCommit(t);
            Ok(u.Read(out image));
            Assert.Equal("T4", image);
        }
        else
        {
            OkRollback(t);
            Ok(u.Read(out image));
            Assert.Equal("C3", image);
        }
        Assert.Equal("10", u.Read(out _));
        Ok(u.Close());
        if (!commits) return;   // the ROLLBACK closed the file, which was opened since the last COMMIT
        Ok(t.Close());
        OkCommit(t);
    });
}
