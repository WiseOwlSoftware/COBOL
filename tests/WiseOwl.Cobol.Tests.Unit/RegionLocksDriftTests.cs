// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ EVERY HOST OF THE REGION LOCKS KEEPS ONE CONTRACT, AND THE LOCK-FILE HOST IS HELD TO IT ON EVERY MACHINE. ISO §2023:9.1.16: <i>"While locked by a given file connector, a record is not accessible to another file
/// connector in the same or a different run unit"</i>, and §2023:9.1.13.8 GR1 answers I-O status 51 for it. The record locks
/// and the store mutex of a shared RELATIVE or INDEXED file are bytes of the map in <see cref="HostRegionLocks"/>, held
/// through a <see cref="RegionLocks"/> endpoint; a host without one would leave two run units sharing
/// a keyed file under <c>SHARING WITH ALL OTHER</c> both reading '00' for a record one held and losing each other's
/// updates, silently.
/// <para>The contract: an exclusive hold refuses every other holder and a shared one refuses an exclusive one; the
/// asker's question "does anyone ELSE hold it" is answered for another endpoint's holds; a released or disposed hold is
/// free; a waiting hold gets the byte when it is given back; and two exclusive requests at the same instant never both
/// win. The lock-file host (<see cref="SidecarRegionLocks"/>) is plain managed code over <see cref="FileShare"/>, so
/// these tests run it on EVERY machine and need no Mac; the host of the machine the test runs on is held to the same
/// contract beside it. The end-to-end scenarios (two <see cref="FileRegistry"/> instances, '51', RETRY, lost updates)
/// are <see cref="CrossRunUnitKeyedStoreDriftTests"/> and <see cref="CrossRunUnitSequentialLockDriftTests"/>, which run
/// on both hosts too.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class RegionLocksDriftTests
{
    private static readonly Regex RegionFileName = new(@"^r4[0-9a-f]{15}-[SX]-[0-9a-f]{32}$", RegexOptions.Compiled);

    private static IRegionLockHost HostOf(RegionHostKind kind) =>
        kind == RegionHostKind.LockFiles ? SidecarRegionLocks.Host : HostRegionLocks.HostOfThisProcess;

    public static TheoryData<RegionHostKind> Hosts() => new() { RegionHostKind.OfThisProcess, RegionHostKind.LockFiles };

    /// <summary>A private directory holding one physical file, so the lock directory beside it is this test's alone.</summary>
    private sealed class Site : IDisposable
    {
        private readonly RegionHostKind _kind;
        private readonly List<IDisposable> _owned = [];

        internal Site(RegionHostKind kind)
        {
            _kind = kind;
            Directory = ScratchDirectory.Create("pb2936-");
            File = Path.Combine(Directory, "data.dat");
            System.IO.File.WriteAllText(File, "SEED");
        }

        internal string Directory { get; }
        internal string File { get; }

        /// <summary>A second connector over the file: its own handle (open for write, as a store's is) and endpoint.</summary>
        internal RegionLocks Endpoint(bool writable = true) => Endpoint(out _, writable);

        /// <summary><see cref="Endpoint(bool)"/>, and the handle it is over (the Site closes it, after the endpoint).</summary>
        internal RegionLocks Endpoint(out Microsoft.Win32.SafeHandles.SafeFileHandle handle, bool writable = true)
        {
            var stream = HostStream.Open(File, FileMode.Open, writable ? FileAccess.ReadWrite : FileAccess.Read, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
            var regions = HostOf(_kind).Open(stream.SafeFileHandle, File, writable);
            _owned.Add(regions);
            _owned.Add(stream);
            handle = stream.SafeFileHandle;
            return regions;
        }

        public void Dispose()
        {
            for (int i = _owned.Count - 1; i >= 0; i--) _owned[i].Dispose();
            ScratchDirectory.Remove(Directory);
        }
    }

    private const long Byte1 = HostRegionLocks.StoreMutexByte;
    private const long Byte2 = HostRegionLocks.LockPresenceByte;

    [Theory]
    [MemberData(nameof(Hosts))]
    public void AnExclusiveHoldRefusesEveryOtherHolder_UntilItIsGivenBack(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint();
        var b = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, b.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, b.Hold(Byte1, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Held, b.HeldByAnother(Byte1));
        Assert.Equal(RegionLockResult.Ok, b.HeldByAnother(Byte2));   // another byte is free
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte2, exclusive: true, wait: false));

        a.Release(Byte1);
        a.Release(Byte1);   // idempotent
        Assert.Equal(RegionLockResult.Ok, b.HeldByAnother(Byte1));
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, a.HeldByAnother(Byte1));
    }

    [Theory]
    [MemberData(nameof(Hosts))]
    public void SharedHoldsCoexist_AndRefuseAnExclusiveOne_InBothOrders(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint();
        var b = site.Endpoint();
        var c = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Held, c.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, c.HeldByAnother(Byte1));   // a shared holder is a holder
        a.Release(Byte1);
        Assert.Equal(RegionLockResult.Held, c.Hold(Byte1, exclusive: true, wait: false));   // b still holds it
        b.Release(Byte1);
        Assert.Equal(RegionLockResult.Ok, c.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, a.Hold(Byte1, exclusive: false, wait: false));   // exclusive refuses shared
    }

    /// <summary>⛔ The CLOSE gives back everything the endpoint holds BY THE ENDPOINT'S DISPOSAL, on every host, and never
    /// leaves it to the handle's close: a successor is not refused for a lock the program had already given
    /// up, even while another copy of the handle lives — a <c>fork</c> in another thread holds one until its <c>exec</c>
    /// (<see cref="DescriptionCopy"/>; the Site closes the handles themselves only after the assertions). A byte held twice
    /// is held once (holds do not stack, so one disposal or one release gives it back on every host).</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void DisposingAnEndpointGivesBackEverythingItHolds(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint(out var aHandle);
        var b = site.Endpoint();
        using var forkCopy = kind == RegionHostKind.OfThisProcess ? DescriptionCopy.Of(aHandle) : null;
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));   // held already: Ok, and not stacked
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Held, b.HeldByAnother(Byte1));
        a.Dispose();
        a.Dispose();   // idempotent
        Assert.Equal(RegionLockResult.Ok, b.HeldByAnother(Byte1));
        Assert.Equal(RegionLockResult.Ok, b.HeldByAnother(Byte2));
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte2, exclusive: false, wait: false));   // a disposed endpoint holds nothing more
    }

    /// <summary>One release gives back a byte held twice, while another copy of the handle lives (the hold
    /// map that the disposal unlocks is the one a release edits; a Windows lock taken twice through one handle would
    /// otherwise stand after its release).</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void OneReleaseGivesBackAByteHeldTwice(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint(out var aHandle);
        var b = site.Endpoint();
        using var forkCopy = kind == RegionHostKind.OfThisProcess ? DescriptionCopy.Of(aHandle) : null;
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        a.Release(Byte2);
        Assert.Equal(RegionLockResult.Ok, b.HeldByAnother(Byte2));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: true, wait: false));   // shared -> exclusive
        Assert.Equal(RegionLockResult.Held, b.Hold(Byte2, exclusive: false, wait: false));
        a.Release(Byte2);
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte2, exclusive: true, wait: false));
    }

    /// <summary>A waiting hold gets the byte when the holder gives it back (the store mutex, §2023:14.7.9.3's statement
    /// boundary).</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void AWaitingHoldGetsTheByteWhenItIsGivenBack(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var a = site.Endpoint();
        var b = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        using var started = new ManualResetEventSlim();
        RegionLockResult waited = RegionLockResult.Unavailable;
        var waiter = new Thread(() =>
        {
            started.Set();
            waited = b.Hold(Byte1, exclusive: true, wait: true);
        });
        waiter.Start();
        started.Wait();
        a.Release(Byte1);
        waiter.Join();
        Assert.Equal(RegionLockResult.Ok, waited);
        Assert.Equal(RegionLockResult.Held, a.HeldByAnother(Byte1));
    }

    /// <summary>⛔ TWO RUN UNITS ASKING FOR ONE BYTE AT THE SAME INSTANT CANNOT BOTH HOLD IT: at most one is
    /// <see cref="RegionLockResult.Ok"/> (both may be refused, each having seen the other — a refused statement, not a
    /// violated lock).</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void TwoSimultaneousExclusiveHolds_NeverBothHold(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var endpoints = new[] { site.Endpoint(), site.Endpoint() };
        for (int round = 0; round < 100; round++)
        {
            using var barrier = new Barrier(2);
            var results = new RegionLockResult[2];
            var threads = Enumerable.Range(0, 2).Select(i => new Thread(() =>
            {
                barrier.SignalAndWait();
                results[i] = endpoints[i].Hold(Byte1, exclusive: true, wait: false);
            })).ToArray();
            foreach (var t in threads) t.Start();
            foreach (var t in threads) t.Join();
            Assert.False(results[0] == RegionLockResult.Ok && results[1] == RegionLockResult.Ok,
                $"Round {round}: both endpoints hold byte {Byte1:x} exclusively — §2023:9.1.16 'not accessible to another file connector'.");
            Assert.DoesNotContain(RegionLockResult.Unavailable, results);
            foreach (var endpoint in endpoints) endpoint.Release(Byte1);
        }
    }

    /// <summary>Two waiting requests that refused each other at the same instant are not a deadlock: jittered retries let
    /// one of them through, then the other.</summary>
    [Theory]
    [MemberData(nameof(Hosts))]
    public void TwoWaitingHoldsBothGetTheByteInTurn(RegionHostKind kind)
    {
        using var site = new Site(kind);
        var endpoints = new[] { site.Endpoint(), site.Endpoint() };
        for (int round = 0; round < 25; round++)
        {
            using var barrier = new Barrier(2);
            var results = new RegionLockResult[2];
            var threads = Enumerable.Range(0, 2).Select(i => new Thread(() =>
            {
                barrier.SignalAndWait();
                results[i] = endpoints[i].Hold(Byte1, exclusive: true, wait: true);
                if (results[i] == RegionLockResult.Ok) endpoints[i].Release(Byte1);
            })).ToArray();
            foreach (var t in threads) t.Start();
            foreach (var t in threads) t.Join();
            Assert.Equal([RegionLockResult.Ok, RegionLockResult.Ok], results);
        }
    }

    // ── The lock-file host's own facts ──────────────────────────────────────────────────────────────────────

    /// <summary>What a Unix lock-directory creation does with <c>EEXIST</c>: the closing-sibling race has
    /// TWO arms, a sibling's CLOSE removed the directory .NET's <c>mkdir</c> met (nothing at the name) and a sibling's next
    /// publication made it again after that CLOSE (a directory at the name), and both are answered as success, as .NET
    /// answers them on Windows; only a FILE at the name keeps the failure, and so does any other errno. The race itself
    /// lies between two calls inside .NET that no test can hold apart, so the decision is asked directly, of the four
    /// states the name can be in when .NET throws (the directory-again arm must not throw, and
    /// <see cref="TwoWaitingHoldsBothGetTheByteInTurn"/> cannot reach it).</summary>
    [Theory]
    [InlineData("nothing", 17, true)]
    [InlineData("directory", 17, true)]
    [InlineData("file", 17, false)]
    [InlineData("nothing", 13, false)]
    public void ALockDirectoryEexist_IsTheClosingSiblingRace_UnlessAFileHoldsTheName(string atTheName, int errno, bool race)
    {
        string parent = ScratchDirectory.Create("pb3313-");
        try
        {
            string name = Path.Combine(parent, "lockdir");
            if (atTheName == "directory") Directory.CreateDirectory(name);
            if (atTheName == "file") File.WriteAllText(name, "");
            Assert.Equal(race, HostFile.IsClosingSiblingRace(new IOException("mkdir", errno), name));
        }
        finally { ScratchDirectory.Remove(parent); }
    }

    /// <summary>⛔ A PUBLICATION THAT LOSES THE SAME RACE AGAIN WAITS FOR IT TO END INSTEAD OF RETRYING AT ONCE .
    /// On Linux a lock directory in the middle of its <c>rmdir</c> answers <c>stat</c> and an empty listing while
    /// every creation inside it is <c>ENOENT</c>, for as long as a preempted remover is off the CPU (measured up to 17 ms
    /// with 8 processes beside 24 CPU burners); eight immediate tries all fell inside that window and a waiting hold
    /// answered <see cref="RegionLockResult.Unavailable"/> once in about 500,000 rounds. The schedule is asked directly,
    /// because the window itself cannot be held open on demand: the first retry is immediate, no pause exceeds the
    /// 128 ms that a statement can bear, the pauses never shrink, and their ceilings sum to at least 25 times the
    /// longest window measured.</summary>
    [Fact]
    public void ARepeatedLostPublicationRaceIsPacedByTime_NotRetriedAtOnce()
    {
        Assert.Equal(0, SidecarLockFiles.RetryPauseCeiling(1));
        int total = 0, previous = 0;
        for (int retry = 1; retry < SidecarLockFiles.PublishAttempts; retry++)
        {
            int ceiling = SidecarLockFiles.RetryPauseCeiling(retry);
            Assert.InRange(ceiling, previous, 128);
            if (retry > 1) Assert.True(ceiling > 0, $"Retry {retry} would be immediate again.");
            total += ceiling;
            previous = ceiling;
        }
        Assert.True(total >= 25 * 17, $"The schedule sums to {total} ms, inside 25 times the longest removal window measured (17 ms).");
    }

    /// <summary>⛔ <see cref="SidecarLockFiles.Publish"/> FOLLOWS THAT SCHEDULE: a publication whose
    /// directory or pending file vanishes under it (here the naming step raises what a closing sibling's removal raises,
    /// the very exception Publish reads as a lost race) pauses before EVERY retry, in order, and publishes on the first
    /// try that holds. Without this the schedule test pins a pure function nothing calls: delete the pause or pass it a
    /// constant 0 and the retries are microseconds apart again.</summary>
    [Theory]
    [InlineData(1)]
    [InlineData(2)]
    [InlineData(5)]
    public void APublicationThatLosesItsRaceNTimesPausesBeforeEachRetry_AndThenPublishes(int lost)
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        var pauses = new List<int>();
        SidecarLockFiles.PauseObserver.Value = pauses.Add;
        try
        {
            int calls = 0;
            var result = SidecarLockFiles.Publish(lockDir, id =>
            {
                if (++calls <= lost) throw new DirectoryNotFoundException("lost to a closing sibling");
                return $"r{Byte1:x16}-X-{id:N}";
            }, out var holder);
            using var _ = holder;
            Assert.True(result == RegionLockResult.Ok && holder is not null, "A race lost fewer times than the attempts allow must still publish.");
            Assert.Equal(lost + 1, calls);
            Assert.Equal(Enumerable.Range(1, lost), pauses);
        }
        finally { SidecarLockFiles.PauseObserver.Value = null; }
    }

    /// <summary>The ABNORMAL end of the same rule: a race that never ends is given every retry the schedule allows, each
    /// paused for, and only then read as a host that cannot hold the lock (<c>null</c>, which the hold answers as
    /// <see cref="RegionLockResult.Unavailable"/>); the pending files it abandoned are not left behind.</summary>
    [Fact]
    public void ARaceThatNeverEnds_IsPausedForThroughEveryRetry_BeforePublishAnswersNull()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        var pauses = new List<int>();
        SidecarLockFiles.PauseObserver.Value = pauses.Add;
        try
        {
            int calls = 0;
            var result = SidecarLockFiles.Publish(lockDir, id => { calls++; throw new DirectoryNotFoundException("always lost"); }, out var holder);
            Assert.Equal(RegionLockResult.Held, result);   // every try lost its race: not a host that takes no lock
            Assert.Null(holder);
            Assert.Equal(SidecarLockFiles.PublishAttempts, calls);
            Assert.Equal(Enumerable.Range(1, SidecarLockFiles.PublishAttempts - 1), pauses);
            Assert.Empty(Directory.EnumerateFileSystemEntries(lockDir));
        }
        finally { SidecarLockFiles.PauseObserver.Value = null; }
    }

    /// <summary>⛔ PUBLICATION SURVIVES A SIBLING'S CLOSE THAT IS CAUGHT HALF WAY THROUGH REMOVING THE LOCK DIRECTORY:
    /// a sibling's CLOSE (<see cref="SidecarLockFiles.RetireDirectory"/>) removes the empty
    /// directory and its next publication makes it again, so a publication meets a directory that is gone, about to be, or
    /// MID-<c>rmdir</c>: on Linux, for as long as the remover is off the CPU, the name still answers <c>stat</c> while
    /// every creation inside it is <c>ENOENT</c>. Each publication must still end published: <c>null</c> is a host that
    /// cannot hold the lock, and the waiting hold that reads it answers <see cref="RegionLockResult.Unavailable"/> with
    /// the store mutex untaken. The window cannot be held open on demand, so this is the contract under the load that opens
    /// it (spinning threads beside the sibling leave a remover off the CPU mid-call), a repetition witness that holds
    /// the host to publishing and does not discriminate the fix (it passed 24 of 24 on the unpaced code). The fix itself is
    /// pinned by <see cref="APublicationThatLosesItsRaceNTimesPausesBeforeEachRetry_AndThenPublishes"/> (Publish pauses
    /// on the schedule) and <see cref="ARepeatedLostPublicationRaceIsPacedByTime_NotRetriedAtOnce"/> (the schedule),
    /// because a window of ONE publication in 500,000 is not one a test can wait for.</summary>
    [Fact]
    public void EveryPublicationSucceeds_BesideASiblingThatClosesAndReopensTheLockDirectory_OnAnOversubscribedHost()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        using var stop = new CancellationTokenSource();
        var threads = new List<Thread>();
        threads.Add(new Thread(() =>
        {
            while (!stop.IsCancellationRequested)
            {
                try { HostFile.CreateLockDirectory(lockDir); SidecarLockFiles.RetireDirectory(lockDir); }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
                Thread.Sleep(1);   // a CLOSE and the next OPEN, not a spin: the spinners below are what preempt it
            }
        }));
        // child-budget-exempt: in-process threads of a lock test, no child process.
        for (int i = 0; i < Environment.ProcessorCount; i++)
            threads.Add(new Thread(() => { while (!stop.IsCancellationRequested) Thread.SpinWait(100); }) { Priority = ThreadPriority.BelowNormal });
        foreach (var t in threads) t.Start();
        try
        {
            for (int i = 0; i < 100; i++)
            {
                var result = SidecarLockFiles.Publish(lockDir, id => $"r{Byte1:x16}-X-{id:N}", out var holder);
                using var _ = holder;
                Assert.True(result == RegionLockResult.Ok, $"Publication {i} gave up ({result}): the host was read as unable to hold a lock.");
            }
        }
        finally
        {
            stop.Cancel();
            foreach (var t in threads) t.Join();
        }
    }

    /// <summary>⛔ A TESTER THAT REAPS A PENDING FILE IS A RACE LOST, NOT A REFUSAL (SidecarLockFiles remarks): a tester that
    /// opens a pending file freely in the instant between its creation and its lock reads it as a dead holder's and
    /// deletes it, and the publisher publishes again. Here a tester sweeps the directory's pending files without pause
    /// while publications run; each must still end published, and the published file must be Live.</summary>
    [Fact]
    public void EveryPublicationSucceeds_BesideATesterThatReapsPendingFilesWithoutPause()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        HostFile.CreateLockDirectory(lockDir);
        Assert.Equal(RegionLockResult.Ok, SidecarLockFiles.Publish(lockDir, id => $"r{Byte2:x16}-S-{id:N}", out var keep));   // keeps the directory standing
        using var _keep = keep;
        using var stop = new CancellationTokenSource();
        var tester = new Thread(() =>
        {
            while (!stop.IsCancellationRequested)
            {
                try
                {
                    foreach (string path in Directory.EnumerateFileSystemEntries(lockDir, "pending-*"))
                        SidecarLockFiles.Observe(path);
                }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
            }
        });
        tester.Start();
        try
        {
            for (int i = 0; i < 400; i++)
            {
                var result = SidecarLockFiles.Publish(lockDir, id => $"r{Byte1:x16}-X-{id:N}", out var holder);
                using var _ = holder;
                Assert.True(result == RegionLockResult.Ok, $"Publication {i} gave up beside a reaping tester ({result}).");
                Assert.Equal(HostFile.LockFileState.Live, HostFile.ProbeLockFile(Path.Combine(lockDir, holder!.Name)));
            }
        }
        finally
        {
            stop.Cancel();
            tester.Join();
        }
    }

    /// <summary>A NAME THE HOST WILL NOT LET BE A LOCK DIRECTORY — a regular file at it — is the host refusing the lock,
    /// not a race to retry: the hold answers <see cref="RegionLockResult.Unavailable"/> at once, for the waiting and
    /// the non-waiting alike, never an exception out of a statement and never a wait through the retry schedule
    /// (<see cref="SidecarLockFiles.RetryPauseCeiling"/>).</summary>
    [Fact]
    public void AFileAtTheLockDirectoryName_IsUnavailableAtOnce_NotARetriedRace()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        System.IO.File.WriteAllText(SidecarLockFiles.LockDirectoryOf(site.File), "not a directory");
        var a = site.Endpoint();
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        // The refusal is the host's, raised where the directory is asked for, and never a lost race that publishes again.
        Assert.Throws<IOException>(() => HostFile.CreateLockDirectory(lockDir));
        Assert.Throws<IOException>(() => SidecarLockFiles.Publish(lockDir, id => $"r{Byte1:x16}-X-{id:N}", out _));
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: true));
    }

    /// <summary>⛔ A HOLD WHOSE EVERY PUBLICATION TRY LOST ITS RACE STILL SEES THE HOLDERS ALREADY THERE (the region
    /// twin of the column host's witness): a null from <c>Publish</c> covered both "this host takes no lock" and
    /// "every try collided", and the hold answered <see cref="RegionLockResult.Unavailable"/> for both, which a caller reads
    /// as a host with no such lock, so a record lock another run unit holds (§2023:9.1.16) was taken as if free. With a conflicting
    /// holder standing, the non-waiting hold is <see cref="RegionLockResult.Held"/> (a conflict); the waiting hold waits for it
    /// (here the holder lets go before the third round, and the hold is <see cref="RegionLockResult.Ok"/>, not Unavailable);
    /// shared beside shared conflicts with nothing, and a hold nothing is in the way of is Unavailable, as no host that
    /// cannot publish can hold it.</summary>
    [Fact]
    public void AHoldWhoseEveryPublicationTryLostItsRace_IsHeldByAConflictingHolder_AndWaitsForIt()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        var b = site.Endpoint();
        SidecarLockFiles.PauseObserver.Value = _ => { };
        try
        {
            Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
            SidecarLockFiles.RaceInjector.Value = _ => true;

            Assert.Equal(RegionLockResult.Held, b.Hold(Byte1, exclusive: true, wait: false));
            Assert.Equal(RegionLockResult.Held, b.Hold(Byte1, exclusive: false, wait: false));   // an exclusive holder refuses a shared one
            Assert.Equal(RegionLockResult.Unavailable, b.Hold(Byte2, exclusive: true, wait: false));   // nobody holds it: only the publication failed

            // The first round of publication loses every try; the holder lets go once it has (another thread, as another run
            // unit would), and the waiting hold then publishes and is granted instead of answering Unavailable.
            int rounds = 0;
            SidecarLockFiles.RaceInjector.Value = attempt =>
            {
                if (attempt == 0) Interlocked.Increment(ref rounds);
                return Volatile.Read(ref rounds) < 2;
            };
            var letGo = new Thread(() =>
            {
                SpinWait.SpinUntil(() => Volatile.Read(ref rounds) >= 1);
                a.Release(Byte1);
            });
            letGo.Start();
            Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: true));
            letGo.Join();
            Assert.Equal(2, rounds);   // lost every try once, waited for the holder, published on the next round

            // Shared beside shared conflicts with nothing: an exhausted publication of one is only Unavailable.
            b.Release(Byte1);
            SidecarLockFiles.RaceInjector.Value = null;
            Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: false, wait: false));
            SidecarLockFiles.RaceInjector.Value = _ => true;
            Assert.Equal(RegionLockResult.Unavailable, site.Endpoint().Hold(Byte1, exclusive: false, wait: false));   // a new endpoint: b keeps the file it released and need not publish
        }
        finally
        {
            SidecarLockFiles.RaceInjector.Value = null;
            SidecarLockFiles.PauseObserver.Value = null;
        }
    }

    /// <summary>⛔ A WAITING HOLD WHOSE HOLDER LET GO DURING THE LOST ROUND IS GRANTED, NOT UNAVAILABLE : the holder's removal of the last lock file is what loses the publication races, so the holder is gone by the
    /// time the hold looks. Driven in ONE thread, in the order that interleaving has: the first attempt of the first round
    /// is the instant the holder lets go (<c>RaceInjector</c> releases it there), every try of that round is lost, and the
    /// look after the round finds nothing in the way. A waiting hold publishes once more and is <see cref="RegionLockResult.Ok"/>;
    /// a non-waiting one has nobody to wait for and answers Unavailable as before.</summary>
    [Fact]
    public void AWaitingHoldWhoseHolderLetGoDuringTheLostRound_IsGrantedOnTheNextRound()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        var b = site.Endpoint();
        SidecarLockFiles.PauseObserver.Value = _ => { };
        try
        {
            Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
            int rounds = 0;
            SidecarLockFiles.RaceInjector.Value = attempt =>
            {
                if (attempt == 0 && Interlocked.Increment(ref rounds) == 1) a.Release(Byte1);   // the holder lets go as the round begins
                return rounds < 2;
            };
            Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: true));
            Assert.Equal(2, rounds);   // one lost round, then the round that published

            // Nothing in the way and nobody to let go: the wait is bounded (one extra round) and the answer is Unavailable.
            b.Release(Byte1);
            rounds = 0;
            SidecarLockFiles.RaceInjector.Value = _ => true;
            Assert.Equal(RegionLockResult.Unavailable, b.Hold(Byte2, exclusive: true, wait: true));
        }
        finally
        {
            SidecarLockFiles.RaceInjector.Value = null;
            SidecarLockFiles.PauseObserver.Value = null;
        }
    }

    /// <summary>⛔ THE EXTRA ROUND IS GRANTED TO EVERY LOST ROUND, NOT ONCE PER WAITING HOLD (the long-wait twin of
    /// the test above): a lost round beside a holder that has since left earns one more round, and a round that SAW a live
    /// holder is progress, so the lost round after the wait for it earns another. Driven in ONE thread in the order of a long
    /// wait: round 1 is lost as the first holder lets go (the look finds nothing in the way: the extra round); round 2 is lost
    /// as a second holder takes the byte (the look finds it: the hold waits); the second holder lets go as the wait pauses
    /// (<see cref="SidecarRegionLocks.BackoffObserver"/>); round 3 is lost with nothing in the way again and the hold takes the
    /// extra round it was owed, and publishes in round 4. A single extra round per hold would be spent in round 1 and the hold
    /// would answer <see cref="RegionLockResult.Unavailable"/> at round 3: the interleaving the extra round exists to absorb.</summary>
    [Fact]
    public void AWaitingHoldThatSawALiveHolderBetweenTwoLostRounds_IsOwedAnotherRound()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        var b = site.Endpoint();
        var c = site.Endpoint();
        SidecarLockFiles.PauseObserver.Value = _ => { };
        try
        {
            Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
            int rounds = 0, backoffs = 0;
            bool inside = false;
            RegionLockResult second = RegionLockResult.Unavailable;
            SidecarLockFiles.RaceInjector.Value = attempt =>
            {
                if (inside) return false;   // c's own publication (below) is not a round of b's, and wins
                if (attempt != 0) return rounds < 4;
                int round = Interlocked.Increment(ref rounds);
                if (round == 1) a.Release(Byte1);   // the first holder lets go as the first round begins
                if (round == 2)
                {
                    inside = true;
                    try { second = c.Hold(Byte1, exclusive: true, wait: false); }   // a second holder takes the byte as the second begins
                    finally { inside = false; }
                }
                return round < 4;
            };
            SidecarRegionLocks.BackoffObserver.Value = _ =>
            {
                backoffs++;
                c.Release(Byte1);   // the second holder lets go as the wait pauses for it
            };
            Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: true));
            Assert.Equal(RegionLockResult.Ok, second);
            Assert.Equal(4, rounds);   // lost, lost beside a live holder, lost, published
            Assert.Equal(1, backoffs);   // and the wait paused exactly once, for the live holder
        }
        finally
        {
            SidecarRegionLocks.BackoffObserver.Value = null;
            SidecarLockFiles.RaceInjector.Value = null;
            SidecarLockFiles.PauseObserver.Value = null;
        }
    }

    /// <summary>⛔ A HOLDER PUBLISHED IS HELD OR GIVEN BACK WHEN THE LOOK AFTER IT FAILS, the I-O failure path of the
    /// region lock (§2023:9.1.16: a record locked by one file connector is not accessible to another; a lock that nothing can release
    /// would hold it until the process ends). The look after the publication throws an <see cref="IOException"/>: the hold answers
    /// <see cref="RegionLockResult.Unavailable"/>, and the published file is NOT left locked and listed, so another endpoint takes
    /// the byte at once, with or without waiting. Before the fix the file stayed published, and the other endpoint answered Held.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void AHoldWhoseLookFailsAfterPublication_LeavesNoPublishedHolder(bool wait)
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        var b = site.Endpoint();
        SidecarRegionLocks.ListingObserver.Value = own => { if (own is not null) throw new IOException("listing failed mid-enumeration"); };
        try { Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte2, exclusive: true, wait)); }
        finally { SidecarRegionLocks.ListingObserver.Value = null; }
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte2, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Held, a.HeldByAnother(Byte2));   // b alone holds it
        Assert.Single(Directory.EnumerateFiles(Assert.Single(Directory.EnumerateDirectories(site.Directory))));
    }

    /// <summary>The names are a contract between run units (two runtime versions must find each other): a held byte is a
    /// file of the physical file's lock directory named <c>r</c>, the byte as 16 hex digits, the mode, and a GUID; the
    /// directory goes with its last file, the store mutex's at the endpoint's end.</summary>
    [Fact]
    public void TheLockFileIsNamedByTheWireContract_AndTheDirectoryGoesWithItsLastFile()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: false, wait: false));
        string lockDir = Assert.Single(Directory.EnumerateDirectories(site.Directory));
        Assert.Equal(SidecarLockFiles.LockDirectoryOf(site.File), lockDir);
        var names = Directory.EnumerateFiles(lockDir).Select(Path.GetFileName).Order().ToArray();
        Assert.Equal(2, names.Length);
        Assert.All(names, n => Assert.Matches(RegionFileName, n!));
        Assert.Equal($"r{Byte1:x16}-X-", names[0]![..20]);
        Assert.Equal($"r{Byte2:x16}-S-", names[1]![..20]);
        a.Release(Byte2);
        Assert.Single(Directory.EnumerateFiles(lockDir));
        a.Dispose();
        Assert.Empty(Directory.EnumerateDirectories(site.Directory));
    }

    /// <summary>The column host's files and the region host's files share one lock directory and never read as each
    /// other's: a column file is not a region holder, and a region file is not a column holder.</summary>
    [Fact]
    public void ColumnFilesAndRegionFilesShareADirectoryWithoutConfusion()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        Assert.Equal(RunUnitFileLock.Outcome.Held,
            RunUnitFileLock.Take(SidecarColumnLockHost.Instance, site.File, FileSharing.NoOther, FileOpenMode.IO, out var column));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        // The region file does not refuse a file lock (its name is no column), and the column file no region hold.
        Assert.Equal(RunUnitFileLock.Outcome.Refused,
            RunUnitFileLock.Take(SidecarColumnLockHost.Instance, site.File, FileSharing.AllOther, FileOpenMode.Input, out _));
        Assert.Equal(RegionLockResult.Ok, site.Endpoint().HeldByAnother(Byte2));
        a.Dispose();
        column!.Dispose();
        Assert.Empty(Directory.EnumerateDirectories(site.Directory));
    }

    /// <summary>A killed run unit holds nothing — the kernel dropped its lock with its descriptor — but its file is left
    /// behind: it refuses nobody and the next holder sweeps it.</summary>
    [Fact]
    public void AKilledHoldersLeftoverRefusesNobody_AndIsSwept()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        Directory.CreateDirectory(lockDir);
        string stale = Path.Combine(lockDir, $"r{Byte1:x16}-X-{Guid.NewGuid():N}");
        System.IO.File.WriteAllText(stale, "");
        var a = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, a.HeldByAnother(Byte1));
        Assert.False(System.IO.File.Exists(stale));
        System.IO.File.WriteAllText(stale, "");
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.False(System.IO.File.Exists(stale));
    }

    /// <summary>⛔ A HOLDER THIS PROCESS CANNOT OBSERVE IS A HOLDER: a non-waiting hold and the
    /// asker's question both answer <see cref="RegionLockResult.Held"/> and nothing is swept, and a WAITING hold, which
    /// cannot wait for a release it cannot see, is <see cref="RegionLockResult.Unavailable"/> rather than a hang. The
    /// entry is a directory named like a holder file, which no host lets a file open read.</summary>
    [Fact]
    public void AHolderThatCannotBeObserved_IsHeldForTheNonWaiting_AndUnavailableForTheWaiting()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        string unreadable = Path.Combine(lockDir, $"r{Byte1:x16}-X-{Guid.NewGuid():N}");
        Directory.CreateDirectory(unreadable);
        var a = site.Endpoint();
        Assert.Equal(RegionLockResult.Held, a.HeldByAnother(Byte1));
        Assert.Equal(RegionLockResult.Held, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: true));
        Assert.True(Directory.Exists(unreadable), "An entry the process cannot observe was swept.");
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte2, exclusive: true, wait: false));   // another byte is not affected
    }

    /// <summary>⛔ A LOCK DIRECTORY THIS USER MAY ENTER BUT NOT LIST HIDES EVERY HOLDER (the train 1056b review): the
    /// listing's "access denied" was read as a lock the host cannot hold, so a READ WITH LOCK got the record another run
    /// unit may hold, where §2023:9.1.13.8 GR1 answers '51'. It is unobservable as a whole: held for the non-waiting and the
    /// asker, unavailable for the waiting. Another endpoint really holds the byte, and only then is the directory's mode
    /// narrowed to write and search, so the holder is hidden and its file keeps the directory alive across the asker's
    /// own publications. Unix modes only; the test witnesses nothing as root.</summary>
    [Fact]
    public void ALockDirectoryThatCannotBeListed_IsHeldForTheNonWaiting_AndUnavailableForTheWaiting()
    {
        if (OperatingSystem.IsWindows()) return;
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        var a = site.Endpoint();
        var b = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte1, exclusive: true, wait: false));   // the holder a cannot see
        System.IO.File.SetUnixFileMode(lockDir, UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        try
        {
            try { _ = Directory.EnumerateFileSystemEntries(lockDir).ToList(); return; }   // root lists it: nothing to witness
            catch (UnauthorizedAccessException) { }

            Assert.Equal(RegionLockResult.Held, a.HeldByAnother(Byte1));
            Assert.Equal(RegionLockResult.Held, a.Hold(Byte1, exclusive: true, wait: false));
            Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: true));
        }
        finally
        {
            if (Directory.Exists(lockDir))
                System.IO.File.SetUnixFileMode(lockDir, UnixFileMode.UserRead | UnixFileMode.UserWrite | UnixFileMode.UserExecute);
        }
    }

    /// <summary>⛔ THE LOCK DIRECTORY NEVER PASSES THROUGH DELETE-PENDING UNDER ITS OWN NAME. Windows'
    /// RemoveDirectory sets the delete disposition and closes its handle, and for as long as ANY other handle on the
    /// directory is open (an indexer's, a scanner's, a deleter frozen between its two steps) the directory stays listed
    /// but every open inside it and every listing of it is "access denied", the very answer an unobservable holder gives.
    /// The last holder's CLOSE therefore renames the empty directory away before deleting it
    /// (<see cref="SidecarLockFiles.RetireDirectory"/>), as <see cref="SidecarLockFiles.Retire"/> does a lock file, so
    /// no name a publisher or tester enters is ever deleted in place and the next hold finds it free: a waiting hold
    /// answered <see cref="RegionLockResult.Unavailable"/> instead of waiting (measured 11 of 3,000 two-endpoint rounds
    /// under CPU load, each at <c>HostFile.OpenLockHolder</c>), and the store mutex it stood for was not taken (the
    /// lost-update shape). The race cannot be made to happen on demand, so the witness reads the ORDER the host
    /// reports (<see cref="DirectoryNameWatch"/>): the lock directory's name went by a rename, never by a deletion.</summary>
    [Fact]
    public void TheLastHoldersCloseRenamesTheLockDirectoryAwayRatherThanDeletingItInPlace()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        var a = site.Endpoint();
        var b = site.Endpoint();
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte2, exclusive: false, wait: false));
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        using var watch = new DirectoryNameWatch(site.Directory);
        b.Release(Byte2);               // the last holder's CLOSE
        watch.AssertRenamedAwayRatherThanDeletedInPlace(Path.GetFileName(lockDir));
        Assert.Equal(RegionLockResult.Ok, a.HeldByAnother(Byte1));
        Assert.Equal(RegionLockResult.Ok, a.Hold(Byte1, exclusive: true, wait: true));
        Assert.Equal(RegionLockResult.Ok, b.Hold(Byte2, exclusive: true, wait: true));
        Assert.Equal(RegionLockResult.Held, a.Hold(Byte2, exclusive: true, wait: false));
    }

    /// <summary>The store mutex is held once per statement for the life of an endpoint, so the lock-file host publishes its file once and keeps it, held by no one, between statements;
    /// a record's byte is retired when it is released, so the lock directory does not grow with the records a connector locks. The endpoint's end removes both.</summary>
    [Fact]
    public void TheLockFileHostKeepsTheStoreMutexFileBetweenStatementsAndNoRecordFile()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string lockDir = SidecarLockFiles.LockDirectoryOf(site.File);
        using var stream = HostStream.Open(site.File, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
        using var other = SidecarRegionLocks.Host.Open(stream.SafeFileHandle, site.File, writable: true);
        int publications = 0;
        using (var endpoint = SidecarRegionLocks.Host.Open(stream.SafeFileHandle, site.File, writable: true))
        {
            SidecarLockFiles.RaceInjector.Value = _ => { publications++; return false; };
            try
            {
                for (int statement = 0; statement < 10; statement++)
                {
                    Assert.Equal(RegionLockResult.Ok, HostRegionLocks.HoldStoreMutex(endpoint));
                    Assert.Equal(RegionLockResult.Held, other.HeldByAnother(HostRegionLocks.StoreMutexByte));
                    endpoint.Release(HostRegionLocks.StoreMutexByte);
                    Assert.Equal(RegionLockResult.Ok, other.HeldByAnother(HostRegionLocks.StoreMutexByte));
                }
                Assert.Equal(1, publications);
                string kept = Assert.Single(Directory.GetFileSystemEntries(lockDir));
                for (long record = 1; record <= 10; record++)
                {
                    long offset = HostRegionLocks.RecordLockByte("K" + record);
                    Assert.Equal(RegionLockResult.Ok, endpoint.Hold(offset, exclusive: true, wait: false));
                    endpoint.Release(offset);
                }
                Assert.Equal([kept], Directory.GetFileSystemEntries(lockDir));
            }
            finally { SidecarLockFiles.RaceInjector.Value = null; }
        }
        Assert.False(Directory.Exists(lockDir), "the endpoint's end removes its file and the lock directory");
    }

    /// <summary>A host that cannot put a lock beside the file — here a directory that is really a file — holds nothing
    /// and refuses nothing: <see cref="RegionLockResult.Unavailable"/>, never an exception out of a statement.</summary>
    [Fact]
    public void ADirectoryThatCannotHoldTheLockIsUnavailableNotAnException()
    {
        using var site = new Site(RegionHostKind.LockFiles);
        string inner = Path.Combine(site.File, "inner.dat");   // beside a path whose "directory" is a regular file
        using var stream = HostStream.Open(site.File, FileMode.Open, FileAccess.Read, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
        using var a = SidecarRegionLocks.Host.Open(stream.SafeFileHandle, inner, writable: true);
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: false));
        Assert.Equal(RegionLockResult.Unavailable, a.Hold(Byte1, exclusive: true, wait: true));
        // Nobody could have published a lock where no lock directory can exist, so nobody else holds the byte.
        Assert.Equal(RegionLockResult.Ok, a.HeldByAnother(Byte1));
    }

    /// <summary>The host of a process is chosen once, from facts of the process: the per-handle expression where it
    /// exists (Windows; Linux with open-file-description locks) and the lock files everywhere else.</summary>
    [Fact]
    public void TheHostOfTheProcessIsChosenFromTheProcessShape()
    {
        object expected = OperatingSystem.IsWindows() || OfdRegionLocks.Available
            ? HandleRegionLocks.Host : SidecarRegionLocks.Host;
        Assert.Same(expected, HostRegionLocks.HostOfThisProcess);
    }

    /// <summary>The witness seam scopes to the flow that asked for it and is given back.</summary>
    [Fact]
    public void ForcingAHostIsScopedToTheCallersFlow()
    {
        using var site = new Site(RegionHostKind.OfThisProcess);
        using var stream = HostStream.Open(site.File, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite, bufferSize: 1, FileOptions.None);
        using (HostRegionLocks.Forcing(SidecarRegionLocks.Host))
        {
            using var forced = HostRegionLocks.Open(stream.SafeFileHandle, site.File, writable: true);
            Assert.True(Assert.IsType<BoundedRecordLocks>(forced).HostIs<SidecarRegionLocks>());
        }
        using var back = HostRegionLocks.Open(stream.SafeFileHandle, site.File, writable: true);
        Assert.Equal(ReferenceEquals(HostRegionLocks.HostOfThisProcess, HandleRegionLocks.Host),
            back is HandleRegionLocks || back is BoundedRecordLocks bounded && bounded.HostIs<HandleRegionLocks>());
    }

    /// <summary>The bytes of records whose identities are consecutive numbers are consecutive, so a run unit that holds the lock of every record it read holds one range, which Linux
    /// keeps as one entry of the list it walks at every request: 20,000 records leave no more entries than there are counts of digits. Distinct identities have distinct bytes.</summary>
    [Fact]
    public void ConsecutiveRecords_AreLockedInConsecutiveBytes()
    {
        var bytes = Enumerable.Range(1, 20_000).Select(n => HostRegionLocks.RecordLockByte(n.ToString(System.Globalization.CultureInfo.InvariantCulture))).ToList();
        Assert.Equal(5, 1 + bytes.Zip(bytes.Skip(1)).Count(pair => pair.Second != pair.First + 1));   // 1-9, 10-99, 100-999, 1000-9999, 10000-20000
        var keys = Enumerable.Range(0, 20_000).Select(n => HostRegionLocks.RecordLockByte("CUST" + n.ToString("D9", System.Globalization.CultureInfo.InvariantCulture))).ToList();
        Assert.Equal(1, 1 + keys.Zip(keys.Skip(1)).Count(pair => pair.Second != pair.First + 1));
        string[] others = ["", "A", "B", "A1", "A01", "1A", "1", "01", "1 ", "0", "1000000", "2000000", "123456789012345678901"];
        Assert.Equal(others.Length, others.Select(HostRegionLocks.RecordLockByte).Distinct().Count());
        Assert.All(bytes.Concat(keys).Concat(others.Select(HostRegionLocks.RecordLockByte)), b => Assert.True(HostRegionLocks.IsRecordLockByte(b)));
    }
}
