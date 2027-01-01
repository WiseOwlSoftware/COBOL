// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// What the end of a transaction asks of the medium. It changes pages that the transaction changed before it, so the file does not grow with the number of changes that are undone or made permanent, and on
/// a medium that has no room for one page more the ROLLBACK (§2023:14.9.36.4 GR3), the COMMIT (§2023:14.9.7.4 GR3) and the rollback of a run unit that died (§2023:9.1.18.5) are done all the same.
/// </summary>
public sealed class FullMediumTransactionTests
{
    public enum Ending { Rollback, Commit, DeadOwner }

    /// <summary>What the transaction does to the records that are there.</summary>
    public enum Work { Writes, Rewrites, Deletes, Mixed }

    public static TheoryData<FileOrg, Work, Ending> Cases()
    {
        var cases = new TheoryData<FileOrg, Work, Ending>();
        foreach (var org in new[] { FileOrg.Relative, FileOrg.Indexed })
            foreach (var work in Enum.GetValues<Work>())
                foreach (var ending in Enum.GetValues<Ending>()) cases.Add(org, work, ending);
        return cases;
    }

    /// <summary>A medium with an end: the file gets no longer than <see cref="Limit"/> bytes. Nobody asks it after a power failure, so nobody waits for it.</summary>
    private sealed class Disk
    {
        public long Limit = long.MaxValue;

        /// <summary>Whether the log is mapped where the host does that. A store into the mapping asks for no room: the segment has it.</summary>
        public bool Maps = true;

        public IPageMedium Around(IPageMedium inner) => new Medium(this, inner);

        private void Ask(long end)
        {
            if (end > Limit) throw new IOException("no room on the medium");
        }

        private sealed class Medium(Disk disk, IPageMedium inner) : IPageMedium
        {
            public long Length => inner.Length;

            public void Read(uint page, Span<byte> destination) => inner.Read(page, destination);

            public void Write(uint page, ReadOnlySpan<byte> source)
            {
                disk.Ask((page + 1L) * PageHeader.PageSize);
                inner.Write(page, source);
            }

            public void WriteRun(uint first, IReadOnlyList<byte[]> pages)
            {
                disk.Ask((first + (long)pages.Count) * PageHeader.PageSize);
                inner.WriteRun(first, pages);
            }

            public void ReadAt(long offset, Span<byte> destination) => inner.ReadAt(offset, destination);

            public void WriteAt(long offset, ReadOnlySpan<byte> source)
            {
                disk.Ask(offset + source.Length);
                inner.WriteAt(offset, source);
            }

            public void Allocate(long length)
            {
                if (length > inner.Length) disk.Ask(length);
                inner.Allocate(length);
            }

            public ILogView? Map(long offset, int length, int? storedFrom) => disk.Maps ? inner.Map(offset, length, storedFrom) : null;

            public void Sync() { }

            public Task BeginSync(Action? before)
            {
                before?.Invoke();
                return Task.CompletedTask;
            }

            public void SyncName() => inner.SyncName();

            public void SetLength(long bytes) => inner.SetLength(bytes);
        }
    }

    /// <summary>How many records the file has, how many of them a transaction changes, and how long they are. The places of 65 long records are an extent, so a transaction that deletes them empties many.</summary>
    private const int Records = 4000, Changes = 3000, Width = 8, LongRecords = 1300, LongChanges = 1250, LongWidth = 1000;

    /// <summary>The records that are committed, by their keys: each has 4 characters behind it, the alternate key.</summary>
    private static SortedDictionary<int, string> Make(string path, FileOrg org, int width = Width)
    {
        var records = new SortedDictionary<int, string>();
        var reg = Opened(path, org, FileOpenMode.Output, sharing: null, width: width);
        int count = width == Width ? Records : LongRecords;
        for (int i = 0; i < count; i++)
        {
            int n = 1 + i * 7 % count;
            Assert.Contains(Write(reg, "F", org, 2 * n, records[2 * n] = Payload(n, 'a', width)), new[] { "00", "02" });
        }
        reg.CloseAll();
        return records;
    }

    private static string Payload(int n, char kind, int width) => $"{kind}{n * 31 % 1000:000}".PadRight(width - 4, kind);

    private static FileRegistry Opened(string path, FileOrg org, FileOpenMode mode, FileSharing? sharing, bool commits = false, int width = Width)
    {
        var reg = new FileRegistry();
        Register(reg, "F", path, org, sharing, alternateKey: org == FileOrg.Indexed, recordWidth: width);
        if (commits) reg.Transactions.RegisterCommitControl("F");
        reg.OpenStatic("F", mode);
        Assert.Equal("00", reg.Status("F"));
        return reg;
    }

    /// <summary>Statement <paramref name="i"/> of the transaction; its I-O status. <paramref name="records"/> follows what it did.</summary>
    private static string Do(FileRegistry reg, FileOrg org, Work work, int i, SortedDictionary<int, string> records, int width = Width)
    {
        int n = 1 + i * 11 % (width == Width ? Records : LongRecords);
        var kind = work is Work.Mixed ? (Work)(i % 3) : work;
        int number = kind is Work.Writes ? 2 * n + 1 : 2 * n;
        string? now = kind switch
        {
            Work.Writes => Payload(n, 'b', width),
            Work.Rewrites => Payload(n + i, 'c', width),
            _ => null,
        };
        string status = kind switch
        {
            Work.Writes => Write(reg, "F", org, number, now!),
            Work.Rewrites => Rewrite(reg, "F", org, number, now!),
            _ => Delete(reg, "F", org, number),
        };
        if (status is not ("00" or "02")) return status;
        if (now is null) records.Remove(number);
        else records[number] = now;
        return "00";
    }

    private static void AssertHolds(string path, FileOrg org, SortedDictionary<int, string> expected, int width = Width)
    {
        var reg = Opened(path, org, FileOpenMode.Input, FileSharing.AllOther, width: width);
        var found = new List<string>();
        while (ReadNext(reg, "F", out string image)[0] == '0') found.Add(image);
        Assert.Equal("10", reg.Status("F"));
        Assert.Equal(expected.Select(static r => $"{r.Key:0000}{r.Value}"), found);
        // No place is kept for records that no transaction holds any more.
        var store = StoreOf(reg).File!;
        if (org is FileOrg.Relative)
        {
            Assert.Equal(StoreStatus.Ok, store.Tree(TreeId.Prime).First(out var extent));
            for (; extent.HasCurrent; Assert.Equal(StoreStatus.Ok, extent.Next()))
            {
                Assert.Equal(StoreStatus.Ok, extent.ReadValue(out byte[] entry));
                Assert.True(new ExtentEntry(entry).Next(0) >= 0, "an extent has no record");
            }
        }
        // Every page is somebody's, and no page is two's.
        Assert.Equal(new FileInfo(path).Length / PageHeader.PageSize, store.Account().Count);
        reg.CloseAll();
    }

    private static KeyedStore StoreOf(FileRegistry reg) => ((KeyedConnector)reg.Connectors["F"]).TransactionStore!;

    /// <summary>End the transaction of <paramref name="reg"/>: null when that is done, else what was told.</summary>
    private static string? End(FileRegistry reg, string path, FileOrg org, Ending ending, int width = Width)
    {
        if (ending is Ending.Commit) return reg.Transactions.Commit();
        if (ending is Ending.Rollback) return reg.Transactions.Rollback();
        StoreOf(reg).ReleaseLivenessForWitness();   // as the death of the run unit does
        var next = new FileRegistry();
        Register(next, "F", path, org, FileSharing.AllOther, alternateKey: org == FileOrg.Indexed, recordWidth: width);
        next.OpenStatic("F", FileOpenMode.IO);
        string status = next.Status("F");
        if (status == "00") next.Close("F");
        next.CloseAll();
        return status == "00" ? null : status;
    }

    /// <summary>The pages the log may take for one more segment, in a file as long as these.</summary>
    private const int LogPages = 512;

    /// <summary>Beside the log the file is at most half longer than before the transaction ended: what the end changes is written once more at a checkpoint, and the pages it was on are free after the
    /// next.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void The_end_of_a_transaction_does_not_make_the_file_long(FileOrg org, Work work, Ending ending)
    {
        string directory = ScratchDirectory.Create("growth-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var before = Make(path, org);
            var after = new SortedDictionary<int, string>(before);
            var reg = Opened(path, org, FileOpenMode.IO, FileSharing.AllOther, commits: true);
            for (int i = 0; i < Changes; i++) Assert.Equal("00", Do(reg, org, work, i, after));
            long pages = new FileInfo(path).Length / PageHeader.PageSize;
            Assert.Null(End(reg, path, org, ending));
            long then = new FileInfo(path).Length / PageHeader.PageSize;
            Assert.True(then <= pages + pages / 2 + LogPages, $"{pages} pages, then {then}");
            if (ending is not Ending.DeadOwner) reg.CloseAll();
            AssertHolds(path, org, ending is Ending.Commit ? after : before);
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>The medium has no room from some statement on: the one that needs some is refused, and the transaction ends whole. The file may have a few pages more than it had at that statement, or none.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void A_full_medium_does_not_keep_a_transaction_from_ending(FileOrg org, Work work, Ending ending) => EndOnAFullMedium(org, work, ending, Width, [1, 150, 1700], Changes);

    /// <summary>The same with long records: a DELETE gives pages back, the before-images take them, and the ROLLBACK needs places for the records, which are neighbouring pages in a relative file.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void A_full_medium_does_not_keep_a_transaction_of_long_records_from_ending(FileOrg org, Work work, Ending ending) =>
        EndOnAFullMedium(org, work, ending, LongWidth, [1, 400, LongChanges - 1], LongChanges);

    /// <summary>A transaction takes long runs of records out, and new ones take their room until the medium has none. The ROLLBACK puts the first back before it takes the new ones out.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, Ending.Rollback)]
    [InlineData(FileOrg.Relative, Ending.Commit)]
    [InlineData(FileOrg.Relative, Ending.DeadOwner)]
    [InlineData(FileOrg.Indexed, Ending.Rollback)]
    [InlineData(FileOrg.Indexed, Ending.Commit)]
    [InlineData(FileOrg.Indexed, Ending.DeadOwner)]
    public void Records_whose_room_was_taken_come_back_on_a_full_medium(FileOrg org, Ending ending)
    {
        string directory = ScratchDirectory.Create("taken-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var before = Make(path, org, LongWidth);
            var after = new SortedDictionary<int, string>(before);
            var disk = new Disk();
            PageMediumObserver.Value = disk.Around;
            var reg = Opened(path, org, FileOpenMode.IO, FileSharing.AllOther, commits: true, LongWidth);
            for (int n = 1; n <= 700; n++)
            {
                Assert.Equal("00", Delete(reg, "F", org, 2 * n));
                after.Remove(2 * n);
            }
            disk.Limit = new FileInfo(path).Length;
            int taken = 0;
            for (string status = "00"; ; taken++)
            {
                int n = 2 * LongRecords + 1 + taken;
                string record = Payload(n, 'd', LongWidth);
                status = Write(reg, "F", org, n, record);
                if (status is not ("00" or "02")) break;
                after[n] = record;
            }
            Assert.True(taken > 50, $"{taken} records found room");
            Assert.Null(End(reg, path, org, ending, LongWidth));
            if (ending is not Ending.DeadOwner) reg.CloseAll();
            PageMediumObserver.Value = null;
            AssertHolds(path, org, ending is Ending.Commit ? after : before, LongWidth);
        }
        finally
        {
            PageMediumObserver.Value = null;
            ScratchDirectory.Remove(directory);
        }
    }

    private static void EndOnAFullMedium(FileOrg org, Work work, Ending ending, int width, int[] limits, int changes)
    {
        string directory = ScratchDirectory.Create("full-"), made = Path.Combine(directory, "M.dat");
        var refused = new List<string>();
        try
        {
            var before = Make(made, org, width);
            foreach (int at in limits)
                foreach (int more in new[] { 0, 17 })
                {
                    string path = Path.Combine(directory, $"F{at}-{more}.dat");
                    File.Copy(made, path);
                    var disk = new Disk();
                    PageMediumObserver.Value = disk.Around;
                    var after = new SortedDictionary<int, string>(before);
                    var reg = Opened(path, org, FileOpenMode.IO, FileSharing.AllOther, commits: true, width);
                    string status = "00";
                    int i = 0;
                    for (; i < changes && status == "00"; i++)
                    {
                        if (i == at) disk.Limit = new FileInfo(path).Length + more * PageHeader.PageSize;
                        status = Do(reg, org, work, i, after, width);
                    }
                    string? told = End(reg, path, org, ending, width);
                    if (told is not null) refused.Add($"limit at {at}+{more}, {status} at {i}: {told}");
                    else if (ending is not Ending.DeadOwner) reg.CloseAll();
                    PageMediumObserver.Value = null;
                    if (told is null) AssertHolds(path, org, ending is Ending.Commit ? after : before, width);
                }
            Assert.True(refused.Count == 0, string.Join(Environment.NewLine, refused));
        }
        finally
        {
            PageMediumObserver.Value = null;
            ScratchDirectory.Remove(directory);
        }
    }

    /// <summary>The medium takes nothing at all while the transaction is to end: the end is refused, and is done when there is room again. Until it is the file has every change of the transaction to undo
    /// or to keep.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, Ending.Rollback)]
    [InlineData(FileOrg.Relative, Ending.Commit)]
    [InlineData(FileOrg.Relative, Ending.DeadOwner)]
    [InlineData(FileOrg.Indexed, Ending.Rollback)]
    [InlineData(FileOrg.Indexed, Ending.Commit)]
    [InlineData(FileOrg.Indexed, Ending.DeadOwner)]
    public void A_transaction_whose_end_was_refused_ends_when_there_is_room_again(FileOrg org, Ending ending)
    {
        string directory = ScratchDirectory.Create("again-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var before = Make(path, org);
            var after = new SortedDictionary<int, string>(before);
            var disk = new Disk { Maps = false };
            PageMediumObserver.Value = disk.Around;
            var reg = Opened(path, org, FileOpenMode.IO, FileSharing.AllOther, commits: true);
            for (int i = 0; i < Changes; i++) Assert.Equal("00", Do(reg, org, Work.Mixed, i, after));
            disk.Limit = 0;
            Assert.NotNull(End(reg, path, org, ending));
            Assert.NotNull(End(reg, path, org, ending));
            disk.Limit = long.MaxValue;
            Assert.Null(End(reg, path, org, ending));
            if (ending is not Ending.DeadOwner) reg.CloseAll();
            PageMediumObserver.Value = null;
            AssertHolds(path, org, ending is Ending.Commit ? after : before);
        }
        finally
        {
            PageMediumObserver.Value = null;
            ScratchDirectory.Remove(directory);
        }
    }
}
