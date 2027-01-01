// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values.Text;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The runtime's two MEDIUM boundaries, pinned where a COBOL golden cannot reach them.
/// <list type="bullet">
/// <item>The externally-defined boundaries of ISO §2023:9.1.13.5 GR4 ('24', a relative or indexed file — Annex A.1
/// item 107: the host's maximum file size and the keyed store engine's 2^32 pages, met at the statement whose pages the
/// host refuses to grow the file for) and §2023:9.1.13.6 GR3 ('34', a sequential file — Annex A.1 item 108, the host
/// medium's capacity, <see cref="HostFaultClassifier.IsMediumBoundary(IOException)"/>).</item>
/// <item>The file coded character set of Annex A.1 item 31 (owner decision kb/Work R47): ISO/IEC 8859-1, with a
/// strict encoding so an unrepresentable character can never become a silent <c>?</c>.</item>
/// </list>
/// </summary>
public sealed class FileBoundaryTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_FBT_");

    public void Dispose()
    {
        ScratchDirectory.Remove(_dir);
    }

    private string Host(string name) => Path.Combine(_dir, name);

    /// <summary>Do <paramref name="statement"/> for one number after the other, from <paramref name="first"/> on, until the host's refusal to make the file longer meets one: a statement finds the
    /// pages its checkpoint will write before it is done, and there may be some. Its number, and what it <paramref name="answered"/>.</summary>
    private static int UntilRefused(Func<int, string> statement, int first, int step, out string answered)
    {
        for (int n = first; ; n += step)
        {
            Assert.InRange(n, first, 200_000);
            if ((answered = statement(n)) != FileStatusCode.Success) return n;
        }
    }

    private static string Four(int n) => n.ToString("0000", System.Globalization.CultureInfo.InvariantCulture);

    private static readonly char Euro = (char)0x20AC;
    private static readonly char EAcute = (char)0x00E9;

    // ── §2023:9.1.13.6 GR3 / item 1: the host's write refusal ────────────────────────────────────────────────

    /// <summary>The host's medium-exhaustion refusals are the sequential boundary ('34'); every other write
    /// failure is §2023:9.1.13.6 GR1's '30'. The Windows HRESULTs are negative and can never be a Unix errno, so
    /// they classify on every host; the raw errnos classify only where the host reports errnos.</summary>
    [Fact]
    public void WriteFailure_MediumExhaustionIs34_AnyOtherFailureIs30()
    {
        foreach (int hr in new[] { unchecked((int)0x80070027), unchecked((int)0x80070070), unchecked((int)0x800700DF), unchecked((int)0x8007050F) })
            Assert.Equal(FileStatusCode.PermanentBoundary, HostFaultStatus.WriteStatus(new IOException("full", hr)));
        string unixExpected = OperatingSystem.IsWindows() ? FileStatusCode.PermanentError : FileStatusCode.PermanentBoundary;
        int quota = OperatingSystem.IsLinux() ? 122 : 69;
        foreach (int errno in new[] { 27, 28, quota })
            Assert.Equal(unixExpected, HostFaultStatus.WriteStatus(new IOException("errno", errno)));
        Assert.Equal(FileStatusCode.PermanentError, HostFaultStatus.WriteStatus(new IOException("io", unchecked((int)0x80131620))));
        Assert.Equal(FileStatusCode.PermanentError, HostFaultStatus.WriteStatus(new IOException("sharing", unchecked((int)0x80070020))));
    }

    /// <summary>§2023:14.9.51.4 GR20 end to end, on the one host medium that is full by construction: Linux's
    /// <c>/dev/full</c> refuses every write with ENOSPC. The writer buffers, so the refusal surfaces on the WRITE
    /// whose record fills the buffer — that WRITE is '34', never an escaping IOException. A host without the device
    /// reports the test as skipped (<see cref="FullMediumFactAttribute"/>).</summary>
    [FullMediumFact]
    public void SequentialWrite_OnAFullMedium_Is34_AtTheWrite()
    {
        var c = new SequentialConnector(FullMedium.Path, recordWidth: 512, lineSequential: false);
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        string record = new('X', 512);
        string status = FileStatusCode.Success;
        int writes = 0;
        while (status == FileStatusCode.Success && writes < 100_000)
        {
            status = c.Write(record, -1, page: null);
            writes++;
        }
        Assert.Equal(FileStatusCode.PermanentBoundary, status);
        c.Close();   // its own final flush is refused too: §2023:9.1.13.6 GR1's '30' through Close's catch
    }

    /// <summary>The same rule on Windows, at the largest file of an NTFS volume, which refuses the write with ERROR_INVALID_PARAMETER: the WRITE is '34' when the file has the largest size
    /// already, and when the refused bytes begin below it and end past it. The file has the records that were answered '00' and no part of the refused one.</summary>
    [LargestFileTheory]
    [InlineData(false, 0)]
    [InlineData(false, 1)]
    [InlineData(true, 0)]
    [InlineData(true, 1)]   // one record fits, and part of the next
    public void SequentialWrite_PastTheLargestFileOfTheVolume_Is34(bool lineSequential, int fitting)
    {
        // The fixed-length file holds a whole number of records (an OPEN EXTEND after a fraction is '39'). The zeros of the line sequential one
        // end in no line delimiter, so the first line added is preceded by one (§2023:9.1.7.2).
        const int width = 500;
        int below = fitting * width + (lineSequential ? 100 * fitting : (int)(LargestFile.Bytes % width));
        using var file = new LargestFile(below);
        var c = new SequentialConnector(file.Path, recordWidth: width, lineSequential);
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Extend));
        for (int i = 0; i < fitting; i++) Assert.Equal(FileStatusCode.Success, c.Write(new string('X', width), -1, page: null));
        Assert.Equal(FileStatusCode.PermanentBoundary, c.Write(new string('X', width), -1, page: null));
        c.Close();
        Assert.Equal(LargestFile.Bytes - below + fitting * (width + (lineSequential ? 2 * Environment.NewLine.Length : 0)), new FileInfo(file.Path).Length);
    }

    /// <summary>A page of a relative or indexed file that would lie past the largest file of the volume is the medium's size limit (§2023:9.1.13.5 GR4), and the last page below it is written.
    /// The same Windows code for another reason, a buffer an unbuffered handle does not take, is no size limit.</summary>
    [LargestFileFact]
    public void KeyedPage_PastTheLargestFileOfTheVolume_IsTheSizeLimit_AndTheSameCodeElsewhereIsNot()
    {
        const int invalidParameter = unchecked((int)0x80070057);
        const uint past = (uint)(LargestFile.Bytes / PageHeader.PageSize);
        using var file = new LargestFile(below: PageHeader.PageSize);
        using (var handle = File.OpenHandle(file.Path, FileMode.Open, FileAccess.ReadWrite, FileShare.None))
        {
            var medium = new HandlePageMedium(handle);
            medium.Write(past - 1, new byte[PageHeader.PageSize]);
            var refused = Assert.Throws<MediumSizeLimitException>(() => medium.Write(past, new byte[PageHeader.PageSize]));
            Assert.Equal(invalidParameter, refused.InnerException!.HResult);
        }
        string small = Host("unbuffered.dat");
        const FileOptions noBuffering = (FileOptions)0x20000000;   // FILE_FLAG_NO_BUFFERING: the buffer's address is a multiple of the sector size
        using (var handle = File.OpenHandle(small, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.None, noBuffering))
        {
            byte[] buffer = GC.AllocateArray<byte>(3 * PageHeader.PageSize, pinned: true);
            int odd = (int)(PageHeader.PageSize - System.Runtime.InteropServices.Marshal.UnsafeAddrOfPinnedArrayElement(buffer, 0) % PageHeader.PageSize) + 1;
            var other = Assert.Throws<IOException>(() => new HandlePageMedium(handle).Write(5, buffer.AsSpan(odd, PageHeader.PageSize)));
            Assert.Equal(invalidParameter, other.HResult);
            Assert.Equal(FileStatusCode.PermanentError, HostFaultStatus.WriteStatus(other, new RefusedWrite(handle, 6 * PageHeader.PageSize)));
        }
    }

    /// <summary>A WRITE of a relative and of an indexed file whose page the volume refuses for its size is '24' (§2023:9.1.13.5 GR4; §2014:9.1.12.4 GR4), the record is not written, and the connector goes
    /// on. The refusal is the volume's own, of a write past its largest file, given to the statement in the place of the one its page would have had.</summary>
    [LargestFileTheory]
    [InlineData(2014, false)]
    [InlineData(2014, true)]
    [InlineData(2023, false)]
    [InlineData(2023, true)]
    public void KeyedWrite_PastTheLargestFileOfTheVolume_Is24(int edition, bool indexed)
    {
        using var largest = new LargestFile();
        using var handle = File.OpenHandle(largest.Path, FileMode.Open, FileAccess.ReadWrite, FileShare.None);
        var atTheLimit = new HandlePageMedium(handle);
        string host = Host($"largest-{indexed}.dat");
        bool refusing = false;
        List<string> expected = [];
        PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(inner,
            grow: () => refusing ? Record.Exception(() => atTheLimit.Allocate(LargestFile.Bytes + PageHeader.PageSize)) : null);
        try
        {
            KeyedConnector c = indexed
                ? new IndexedConnector(host, 4, FileAccessMode.Dynamic, [new(0, 4)]) { Edition = edition }
                : new RelativeConnector(host, 4, FileAccessMode.Random, 4) { Edition = edition };
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success, Write(1));
            refusing = true;
            int refused = UntilRefused(Write, first: 2, step: 1, out string answered);
            Assert.Equal("24", answered);
            refusing = false;
            Assert.Equal(FileStatusCode.Success, Write(refused + 1));
            expected = [.. Enumerable.Range(1, refused + 1).Where(n => n != refused).Select(n => $"{n}={Four(n)}")];
            Assert.Equal(FileStatusCode.Success, c.Close());

            string Write(int number)
            {
                if (c is not RelativeConnector relative) return ((IndexedConnector)c).Write(Four(number));
                relative.SetPendingKey(number);
                return relative.Write(Four(number));
            }
        }
        finally { PageMediumObserver.Value = null; }
        if (!indexed) Assert.Equal(expected, Records(host));
    }

    /// <summary>The largest file by file system and cluster size, as measured (<see cref="WindowsFileSizeLimit"/>); a file system that is not known gives no answer.</summary>
    [Fact]
    public void TheLargestFileOfAWindowsVolume_FollowsFromItsFileSystemAndClusterSize()
    {
        Assert.Equal(LargestFile.Bytes, WindowsFileSizeLimit.Of("NTFS", 4096));
        Assert.Equal((1L << 48) - 65_536, WindowsFileSizeLimit.Of("NTFS", 65_536));
        Assert.Equal(18_014_398_509_481_984, WindowsFileSizeLimit.Of("ReFS", 4096));
        Assert.Null(WindowsFileSizeLimit.Of("FAT32", 4096));
        // without the write that was refused, the code says nothing of a size
        Assert.False(HostFaultClassifier.IsFileSizeLimit(new IOException("parameter", unchecked((int)0x80070057))));
        Assert.Equal(FileStatusCode.PermanentError, HostFaultStatus.WriteStatus(new IOException("parameter", unchecked((int)0x80070057))));
    }

    /// <summary>§2023:9.1.13.6 GR1 on the READ side: a host failure while a sequential READ or
    /// START FIRST/LAST reads the medium is the permanent error '30' — never an escaping IOException — and the
    /// unsuccessful READ leaves no valid file position, so the next sequential READ is '46' (§2023:14.9.30.4 GR18,
    /// §2023:9.1.13.7 GR6). The failure is produced by the host itself, measured per host: Linux refuses a read of
    /// <c>/proc/self/mem</c> at address 0 with EIO, and Windows refuses a read of a byte range another handle has
    /// LOCKED. A host offering neither must be neither of them, so the test cannot pass on a CI host by not
    /// running.</summary>
    [Fact]
    public void SequentialRead_HostFailure_Is30_AndRemainsInEffect()
    {
        FileStream? locker = null;
        string path;
        if (OperatingSystem.IsLinux() && File.Exists("/proc/self/mem")) path = "/proc/self/mem";
        else if (OperatingSystem.IsWindows())
        {
            path = Host("locked.dat");
            File.WriteAllBytes(path, Encoding.Latin1.GetBytes(new string('A', 64)));
        }
        else
        {
            Assert.False(OperatingSystem.IsLinux() || OperatingSystem.IsWindows(), "the host failure was not exercised");
            return;
        }
        var c = new SequentialConnector(path, recordWidth: 16, lineSequential: false);
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Input));
        try
        {
            if (OperatingSystem.IsWindows())
            {
                locker = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
                locker.Lock(0, 64);
            }
            Assert.False(c.Read(previous: false, out _));
            Assert.Equal(FileStatusCode.PermanentError, c.Status);
            // §2023:9.1.13.1: the '30' is a permanent error and REMAINS IN EFFECT for every later
            // statement, so the next READ answers it again — not GR21's '46', which would say the previous READ
            // merely left no valid position. (The failed READ still invalidated the position, §2023:14.9.30.4 GR18; it is
            // moot until a CLOSE ends the condition, DOC-A.1-105, and the next OPEN repositions.)
            Assert.False(c.Read(previous: false, out _));
            Assert.Equal(FileStatusCode.PermanentError, c.Status);
            Assert.Equal(FileStatusCode.PermanentError, c.StartFirstLast(last: false));
        }
        finally
        {
            locker?.Dispose();   // releases the region lock with the handle
            c.Close();
        }
    }

    // ── §2023:9.1.13.5 GR4: the store's capacity ───────────────────────────────────────────────────────────

    /// <summary>⛔ AN INDEXED RECORD IS n + 1 ENTRIES, ITS ORDINALS IN ITS FRAME AND IN ITS COMPOSITE KEYS
    /// (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4). Read back from the file's own pages
    /// (the committed meta through a fresh adoption, the trees by a walk): the prime tree holds each record's frame under
    /// its prime key's channel bytes, carrying one release ordinal per key the meta page records — a WRITE stamps one
    /// fresh ordinal into every slot (§2023:14.9.51.4 GR40), a REWRITE re-stamps only the key it changed (§2023:14.9.35.4 GR24) —
    /// and the alternate tree holds (the key's bytes, the record's ordinal under it) → its prime key, in that order, so a
    /// tree's order IS its duplicate order. A record whose alternate key equals its SUPPRESS WHEN value has no alternate
    /// entry (§2023:12.4.5.6.4 GR6).</summary>
    [Fact]
    public void IndexedRecord_IsNPlusOneEntries_TheOrdinalsInItsFrameAndInItsCompositeKeys()
    {
        string host = Host("ix-entries.dat");
        var c = new IndexedConnector(host, 8, FileAccessMode.Dynamic, [new(0, 4)]);
        c.AddAlternateKey([new(4, 4)], duplicates: true, suppress: "ZZZZ");
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        Assert.Equal(FileStatusCode.Success, c.Write("K002DDDD"));
        Assert.Equal(FileStatusCode.DuplicateAlternateKey, c.Write("K001DDDD"));   // '02': a permitted duplicate
        Assert.Equal(FileStatusCode.Success, c.Write("K003ZZZZ"));                 // suppressed: no alternate entry
        Assert.Equal(FileStatusCode.Success, c.Close());
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.IO));
        Assert.Equal(FileStatusCode.Success, c.Rewrite("K002EEEE"));               // GR24 b): last among its new duplicates
        Assert.Equal(FileStatusCode.Success, c.Close());

        using var handle = File.OpenHandle(host, FileMode.Open, FileAccess.Read, FileShare.Read);
        var medium = new WiseOwl.Cobol.Runtime.IO.Store.HandlePageMedium(handle);
        Assert.Equal(WiseOwl.Cobol.Runtime.IO.Store.StoreStatus.Ok,
            WiseOwl.Cobol.Runtime.IO.Store.PagedFile.Open(medium, writable: false, coherent: false,
                new StoreOrders(KeyOrders.Ordinal, [new CompositeKeyOrder(KeyOrders.Ordinal)], HoldingsKeyOrder.RecordNumbers), out var file));
        var meta = file!.Meta;
        Assert.Equal(2, meta.Kind.RequireAttributes().Keys.Count);
        Assert.Single(meta.AlternateRoots);
        var prime = Entries(file.Tree(TreeId.Prime))
            .Select(e => (Key: Encoding.Latin1.GetString(e.Key), Frame: RecordFraming.DecodeFrame(e.Value, 2, null)!.Value))
            .ToList();
        Assert.Equal(["K001", "K002", "K003"], prime.Select(p => p.Key));
        Assert.Equal(["K001DDDD", "K002EEEE", "K003ZZZZ"], prime.Select(p => p.Frame.Image));
        // The release mint is the file's: 0, 1, 2 for the three WRITEs, 3 for the REWRITE's re-stamp of key 1 alone.
        Assert.Equal([1L, 1L], prime[0].Frame.Ordinals!);
        Assert.Equal([0L, 3L], prime[1].Frame.Ordinals!);
        Assert.Equal([2L, 2L], prime[2].Frame.Ordinals!);
        var alternate = Entries(file.Tree(TreeId.Alternate(0)))
            .Select(e => (IndexedStore.Split(e.Key), Encoding.Latin1.GetString(e.Value)))
            .Select(e => $"{Encoding.Latin1.GetString(e.Item1.KeyPart)}#{e.Item1.Ordinal}->{e.Item2}")
            .ToList();
        Assert.Equal(["DDDD#1->K001", "EEEE#3->K002"], alternate);

        static List<(byte[] Key, byte[] Value)> Entries(WiseOwl.Cobol.Runtime.IO.Store.BTree tree)
        {
            var all = new List<(byte[], byte[])>();
            Assert.Equal(WiseOwl.Cobol.Runtime.IO.Store.StoreStatus.Ok, tree.First(out var cursor));
            while (cursor.HasCurrent)
            {
                Assert.Equal(WiseOwl.Cobol.Runtime.IO.Store.StoreStatus.Ok, cursor.ReadValue(out var value));
                all.Add((cursor.Key, value));
                Assert.Equal(WiseOwl.Cobol.Runtime.IO.Store.StoreStatus.Ok, cursor.Next());
            }
            return all;
        }
    }

    /// <summary>The host's two refusals at an INDEXED statement (2.2.1.9; the record's n + 1 entries are one statement): a
    /// page write the host refuses because the file cannot GROW past its maximum size is '24' — §2023:14.9.51.4 GR42d,
    /// <i>"When the record that is to be released to the operating environment would reside outside the externally
    /// defined boundaries of the physical file"</i> — and a write refused because the medium is FULL is '30' (§2023:9.1.13.6
    /// item 1), in effect until the CLOSE (§2023:9.1.13.1). Neither releases the record under any key: the next OPEN reads the
    /// earlier records by the prime key and by the alternate key alike. COBOL-2014 gives the same two values: '24' is
    /// §2014:9.1.12.4 GR4 and '30' is §2014:9.1.12.5 GR1.</summary>
    [Theory]
    [InlineData(2014, true)]
    [InlineData(2014, false)]
    [InlineData(2023, true)]
    [InlineData(2023, false)]
    public void IndexedWrite_TheHostsRefusalIsAtTheStatement_24ForTooLarge_30ForFull(int edition, bool tooLarge)
    {
        string host = Host($"ix-refuse-{tooLarge}.dat");
        int hresult = tooLarge
            ? OperatingSystem.IsWindows() ? unchecked((int)0x800700DF) : 27     // ERROR_FILE_TOO_LARGE / EFBIG
            : OperatingSystem.IsWindows() ? unchecked((int)0x80070070) : 28;    // ERROR_DISK_FULL / ENOSPC
        int refused = 0;
        bool refusing = false;
        PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(inner,
            grow: () => refusing ? HandlePageMedium.Refusal(new IOException("refused by the host", hresult)) : null);
        try
        {
            var c = Indexed(host, edition);
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success, c.Write("K001AAAA"));
            refusing = true;
            refused = UntilRefused(n => c.Write(Four(n) + Four(n)), first: 1, step: 1, out string answered);
            Assert.Equal(tooLarge ? "24" : "30", answered);
            Assert.Equal(tooLarge ? "24" : "30", c.Status);
            refusing = false;
            // '24' is the invalid key condition and the connector goes on; '30' is a permanent error in effect.
            Assert.Equal(tooLarge ? FileStatusCode.Success : FileStatusCode.PermanentError, c.Write("K003CCCC"));
            Assert.Equal(FileStatusCode.Success, c.Close());
        }
        finally { PageMediumObserver.Value = null; }
        var r = Indexed(host, edition);
        Assert.Equal(FileStatusCode.Success, r.Open(FileOpenMode.Input));
        Assert.Equal(FileStatusCode.RecordNotFound, r.ReadRandom(0, "    " + Four(refused), out _));   // not released under key 1
        Assert.Equal(FileStatusCode.RecordNotFound, r.ReadRandom(-1, Four(refused) + "    ", out _));   // nor under the prime key
        Assert.Equal(tooLarge ? FileStatusCode.Success : FileStatusCode.RecordNotFound, r.ReadRandom(0, "    CCCC", out _));
        Assert.Equal(FileStatusCode.Success, r.ReadRandom(-1, "K001    ", out string first));
        Assert.Equal("K001AAAA", first);
        Assert.Equal(FileStatusCode.Success, r.Close());

        static IndexedConnector Indexed(string host, int edition)
        {
            var c = new IndexedConnector(host, 8, FileAccessMode.Dynamic, [new(0, 4)]) { Edition = edition };
            c.AddAlternateKey([new(4, 4)], duplicates: false);
            return c;
        }
    }

    /// <summary>⛔ THE BOUNDARY OF A RELATIVE FILE IS THE HOST'S (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.9,
    /// docs/CONFORMANCE.md DOC-A.1-107). The record number's own range is §2023:14.9.51.4 GR29b's: a key
    /// below 1 or above 2 147 483 647 is '34', and a key anywhere inside it is one leaf entry of the tree — the record at
    /// the highest permitted number and one in the billions answer '00' and cost a page each, where the whole store
    /// answered '24' for every key past 536 870 887 (its image's capacity). A WRITE whose pages the host refuses to GROW
    /// the file for (<c>ERROR_FILE_TOO_LARGE</c>, <c>EFBIG</c>) is outside the externally defined boundaries — GR33 b)'s
    /// '24', the invalid key condition — and a medium with no ROOM answers §2023:9.1.13.6 GR1's '30' at that statement;
    /// both leave the file as the previous statement left it, so the next OPEN reads exactly the records written
    /// before. The key range's '34' holds from 2014, the first text with GR29 b)'s sentence (§2014:14.9.47.3 GR26b).
    /// </summary>
    [Theory]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RelativeWrite_BoundaryIsTheHosts_AndTheKeyRangeIs34(int edition)
    {
        string host = Host($"rel-{edition}.dat");
        var c = new RelativeConnector(host, 4, FileAccessMode.Random, 18) { Edition = edition };
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        foreach (long key in new long[] { 536_870_888, RelativeConnector.HighestRelativeRecordNumber, 5 })
        {
            c.SetPendingKey(key);
            Assert.Equal(FileStatusCode.Success, c.Write("K" + (key % 1000).ToString("000", System.Globalization.CultureInfo.InvariantCulture)));
        }
        c.SetPendingKey(5);
        Assert.Equal(FileStatusCode.DuplicateKey, c.Write("ABCD"));                 // '22' GR33 a), the file unchanged
        // The permanent errors LAST: under Annex A.1 item 105 a '3x' stays in effect until the CLOSE, which runs
        // normally and ends it.
        c.SetPendingKey(RelativeConnector.HighestRelativeRecordNumber + 1);
        Assert.Equal(FileStatusCode.PermanentBoundary, c.Write("ABCD"));
        c.SetPendingKey(0);
        Assert.Equal(FileStatusCode.PermanentBoundary, c.Write("ABCD"));
        Assert.Equal(FileStatusCode.Success, c.Close());
        // An extent of 16 pages for each of the three, and a handful of bookkeeping pages: the key's size costs nothing.
        Assert.True(new FileInfo(host).Length <= (3 * 16 + 18) * WiseOwl.Cobol.Runtime.IO.Store.PageHeader.PageSize, $"{new FileInfo(host).Length} bytes");
        Assert.Equal(["5=K005", "536870888=K888", "2147483647=K647"], Records(host));
    }

    /// <summary>A WRITE in sequential access releases the number behind the highest one in the file, so the number comes from no relative key, and GR29 b)'s '34' is not its status. Above the highest
    /// number permitted it is an attempt <i>"to write outside the externally-defined boundaries of a physical relative or indexed file"</i> (§2023:9.1.13.5 GR4, §2023:14.9.51.4 GR33 b)): '24' at every
    /// edition, nothing is released, and the next WRITE meets the same.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RelativeWrite_InSequentialAccess_EndsAtTheHighestNumber(int edition)
    {
        string host = Host($"rel-extend-{edition}.dat");
        var c = new RelativeConnector(host, 4, FileAccessMode.Random, 18) { Edition = edition };
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        c.SetPendingKey(RelativeConnector.HighestRelativeRecordNumber - 1);
        Assert.Equal(FileStatusCode.Success, c.Write("K646"));
        Assert.Equal(FileStatusCode.Success, c.Close());
        foreach (int digits in new[] { 18, 0 })   // with a RELATIVE KEY item, and without
        {
            c = new RelativeConnector(host, 4, FileAccessMode.Sequential, digits) { Edition = edition };
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Extend));
            if (digits > 0) Assert.Equal(FileStatusCode.Success, c.Write("K647"));
            Assert.Equal(FileStatusCode.BoundaryViolation, c.Write("K648"));
            Assert.Equal(FileStatusCode.BoundaryViolation, c.Write("K648"));
            Assert.Equal(FileStatusCode.Success, c.Close());
        }
        Assert.Equal(["2147483646=K646", "2147483647=K647"], Records(host));
    }

    /// <summary>⛔ THE KEY RANGE'S STATUS IS THE EDITION'S. §2023:14.9.51.4 GR29b answers '34' for a key
    /// below 1 or above the highest permitted number, and so does the 2014 text (§2014:14.9.47.3 GR26b); the 2002 text
    /// (§2002:14.8.47.3 GR29b) and §1985:VIII.1.3.4 GRL2.3c
    /// know only the write beyond the externally defined boundaries, '24', the invalid key condition. Below 2014 the attempt
    /// is therefore no permanent error: the next statement on the file runs, and nothing is released.</summary>
    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    public void RelativeWrite_KeyOutOfRange_BelowTheFirstEditionWithGR29b_Is24(int edition)
    {
        string host = Host($"range-{edition}.dat");
        var c = new RelativeConnector(host, 4, FileAccessMode.Random, 18) { Edition = edition };
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        c.SetPendingKey(RelativeConnector.HighestRelativeRecordNumber + 1);
        Assert.Equal(FileStatusCode.BoundaryViolation, c.Write("ABCD"));
        c.SetPendingKey(0);
        Assert.Equal(FileStatusCode.BoundaryViolation, c.Write("ABCD"));
        c.SetPendingKey(7);                                                          // no permanent error in effect
        Assert.Equal(FileStatusCode.Success, c.Write("SEVN"));
        Assert.Equal(FileStatusCode.Success, c.Close());
        Assert.Equal(["7=SEVN"], Records(host));
    }

    /// <summary>The host's two refusals, each at the statement that meets it (2.2.1.9): a page write the host refuses
    /// because the file cannot GROW past its maximum size is '24' — <i>"An attempt is made to write outside the
    /// externally-defined boundaries of a physical relative or indexed file"</i>, §2023:9.1.13.5 GR4 — and a write the host refuses
    /// because the medium is FULL is '30' (§2023:9.1.13.6 GR1), which stays in effect until the CLOSE (§2023:9.1.13.1). Neither
    /// releases the record, and the next OPEN reads the records the earlier statements wrote, byte for byte. COBOL-2014
    /// gives the same two values: '24' is §2014:9.1.12.4 GR4 and '30' is §2014:9.1.12.5 GR1.</summary>
    [Theory]
    [InlineData(2014, true, false)]
    [InlineData(2014, false, false)]
    [InlineData(2014, true, true)]
    [InlineData(2014, false, true)]
    [InlineData(2023, true, false)]
    [InlineData(2023, false, false)]
    [InlineData(2023, true, true)]
    [InlineData(2023, false, true)]
    public void RelativeWrite_TheHostsRefusalIsAtTheStatement_24ForTooLarge_30ForFull(int edition, bool tooLarge, bool rewrite)
    {
        string host = Host($"refuse-{tooLarge}-{rewrite}.dat");
        int hresult = tooLarge
            ? OperatingSystem.IsWindows() ? unchecked((int)0x800700DF) : 27     // ERROR_FILE_TOO_LARGE / EFBIG
            : OperatingSystem.IsWindows() ? unchecked((int)0x80070070) : 28;    // ERROR_DISK_FULL / ENOSPC
        const int Held = 500;
        int written = 0, refusedAt = 0;
        bool refusing = false;
        // The host refuses to GROW the file, as a full medium and a file at its maximum
        // size both do; the pages already in the file are written as ever.
        PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(inner,
            grow: () => refusing ? HandlePageMedium.Refusal(new IOException("refused by the host", hresult)) : null);
        try
        {
            var c = new RelativeConnector(host, 4, FileAccessMode.Random, 4) { Edition = edition };
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            string Change(int n)
            {
                c.SetPendingKey(rewrite ? (n - 1) % Held + 1 : n);
                return rewrite ? c.Rewrite("BBBB") : c.Write(Four(n));
            }
            for (written = 1; written < (rewrite ? Held + 1 : 1); written++)
            {
                c.SetPendingKey(written);
                Assert.Equal(FileStatusCode.Success, c.Write(Four(written)));
            }
            if (rewrite)
            {
                Assert.Equal(FileStatusCode.Success, c.Close());
                Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.IO));
            }
            refusing = true;
            // A WRITE needs growth for its extent. A REWRITE has its place, and needs growth when the log is full; refused, the record is not written or rewritten and the file is
            // unchanged (2.2.1.9).
            refusedAt = UntilRefused(Change, first: 1, step: 1, out string answered);
            Assert.Equal(tooLarge ? "24" : "30", answered);
            Assert.Equal(tooLarge ? "24" : "30", c.Status);
            refusing = false;
            c.SetPendingKey(9_500);
            // '24' is the invalid key condition and the connector goes on; '30' is a permanent error in effect.
            Assert.Equal(tooLarge ? FileStatusCode.Success : FileStatusCode.PermanentError, c.Write("CCCC"));
            Assert.Equal(FileStatusCode.Success, c.Close());
        }
        finally { PageMediumObserver.Value = null; }
        var expected = Enumerable.Range(1, rewrite ? written - 1 : refusedAt - 1).Select(n => $"{n}={(rewrite && n < refusedAt ? "BBBB" : Four(n))}").ToList();
        if (tooLarge) expected.Add("9500=CCCC");
        Assert.Equal(expected, Records(host));
    }

    /// <summary>⛔ THE BOUNDARY'S '24' IS A RECORD WRITE'S ALONE. §2023:9.1.13.5 GR4's
    /// invalid key condition is <i>"An attempt is made to write outside the externally-defined boundaries of a physical
    /// relative or indexed file"</i>, and §2023:14.9.10.4 gives DELETE no boundary condition, so a DELETE whose copy-on-write
    /// pages the host refuses to grow the file for (<c>ERROR_FILE_TOO_LARGE</c>, <c>EFBIG</c>) is §2023:9.1.13.6 GR1's '30'
    /// (<i>"A permanent error exists and no further information is available concerning the input-output operation"</i>),
    /// never '24' with the INVALID KEY branch taken; so is an OPEN OUTPUT whose creation the host refuses to grow the file
    /// for. Both leave the file as it was: the DELETE's record is still there at the next OPEN.</summary>
    [Fact]
    public void RelativeDeleteAndCreate_AtTheHostsBoundary_Are30_NeverTheInvalidKey()
    {
        string host = Host("refuse-delete.dat");
        int tooLarge = OperatingSystem.IsWindows() ? unchecked((int)0x800700DF) : 27;   // ERROR_FILE_TOO_LARGE / EFBIG
        bool refusing = false;
        int refused = 0, kept = 0;
        PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(inner,
            grow: () =>
            {
                if (!refusing) return null;
                refused++;
                return HandlePageMedium.Refusal(new IOException("refused by the host", tooLarge));
            });
        try
        {
            var c = new RelativeConnector(host, 4, FileAccessMode.Random, 4);
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            for (int n = 1; n <= 9_000; n++)
            {
                c.SetPendingKey(n);
                Assert.Equal(FileStatusCode.Success, c.Write(Four(n)));
            }
            Assert.Equal(FileStatusCode.Success, c.Close());
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.IO));   // §2023:14.9.10.4 GR1: DELETE needs the I-O mode
            refusing = true;
            // A DELETE needs growth when the log is full. REWRITEs fill it, up to the one that is refused, which releases no record; what it left a few DELETEs take.
            _ = UntilRefused(n =>
            {
                c.SetPendingKey(9_000);
                return c.Rewrite(Four(9_000));
            }, first: 1, step: 1, out string full);
            Assert.Equal(FileStatusCode.BoundaryViolation, full);
            kept = UntilRefused(n =>
            {
                c.SetPendingKey(n);
                return c.Delete();
            }, first: 1, step: 1, out string answered);
            Assert.Equal(FileStatusCode.PermanentError, answered);
            Assert.True(refused > 0, "the DELETE grew the file, and the host refused it");
            refusing = false;
            Assert.Equal(FileStatusCode.PermanentError, c.Delete());   // §2023:9.1.13.1: the permanent error stays in effect
            Assert.Equal(FileStatusCode.Success, c.Close());

            string created = Host("refuse-create.dat");
            var o = new RelativeConnector(created, 4, FileAccessMode.Random, 4);
            refusing = true;
            refused = 0;
            Assert.Equal(FileStatusCode.PermanentError, o.Open(FileOpenMode.Output));
            Assert.True(refused > 0, "the creation grew the file, and the host refused it");
            refusing = false;
        }
        finally { PageMediumObserver.Value = null; }
        Assert.Equal(Enumerable.Range(1, 9_000).Where(n => n >= kept).Select(n => $"{n}={Four(n)}"), Records(host));
    }

    /// <summary>⛔ THE INDEXED SIBLING OF THE RELATIVE CASE ABOVE: the boundary's
    /// '24' is a record WRITE's or REWRITE's alone in an indexed file too (<c>KeyedConnector.RecordWriteFailed</c>, the one
    /// mapping both organizations share). A DELETE whose copy-on-write pages — the prime entry's leaf and the alternate
    /// entry's — the host refuses (<c>ERROR_FILE_TOO_LARGE</c>, <c>EFBIG</c>) is §2023:9.1.13.6 GR1's
    /// '30', never §2023:9.1.13.5 GR4's '24' with the INVALID KEY branch taken (§2023:14.9.10.4 gives DELETE the invalid key
    /// condition only for a record the file does not contain), and the permanent error stays in effect (§2023:9.1.13.1); an
    /// OPEN OUTPUT whose creation the host refuses to grow the file for is '30' as well. The file is unchanged by both:
    /// the record the DELETE named is still there under the prime key AND the alternate key at the next OPEN.</summary>
    [Fact]
    public void IndexedDeleteAndCreate_AtTheHostsBoundary_Are30_NeverTheInvalidKey()
    {
        string host = Host("ix-refuse-delete.dat");
        int tooLarge = OperatingSystem.IsWindows() ? unchecked((int)0x800700DF) : 27;   // ERROR_FILE_TOO_LARGE / EFBIG
        bool refusing = false;
        int refused = 0, kept = 0;
        Exception? Refuse()
        {
            if (!refusing) return null;
            refused++;
            return HandlePageMedium.Refusal(new IOException("refused by the host", tooLarge));
        }
        // A DELETE gives pages back, and where the file cannot grow the next one takes those: only a host that refuses them as well refuses a DELETE.
        PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(inner, write: _ => Refuse(), grow: Refuse);
        try
        {
            var c = Indexed(host);
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            for (int n = 1; n <= 9_000; n++) Assert.Equal(FileStatusCode.Success, c.Write(Four(n) + Four(n)));
            Assert.Equal(FileStatusCode.Success, c.Close());
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.IO));   // §2023:14.9.10.4 GR1: DELETE needs the I-O mode
            refusing = true;
            kept = UntilRefused(n => c.Delete(Four(n) + "    "), first: 1, step: 1, out string answered);
            Assert.Equal(FileStatusCode.PermanentError, answered);
            Assert.True(refused > 0, "the DELETE needed pages, and the host refused them");
            refusing = false;
            Assert.Equal(FileStatusCode.PermanentError, c.Delete(Four(kept + 1) + "    "));   // §2023:9.1.13.1: the permanent error stays in effect
            Assert.Equal(FileStatusCode.Success, c.Close());

            var o = Indexed(Host("ix-refuse-create.dat"));
            refusing = true;
            refused = 0;
            Assert.Equal(FileStatusCode.PermanentError, o.Open(FileOpenMode.Output));
            Assert.True(refused > 0, "the creation grew the file, and the host refused it");
            refusing = false;
        }
        finally { PageMediumObserver.Value = null; }
        var r = Indexed(host);
        Assert.Equal(FileStatusCode.Success, r.Open(FileOpenMode.Input));
        Assert.Equal(FileStatusCode.Success, r.ReadRandom(-1, Four(kept) + "    ", out string byPrime));
        Assert.Equal(Four(kept) + Four(kept), byPrime);
        Assert.Equal(FileStatusCode.Success, r.ReadRandom(0, "    " + Four(kept), out string byAlternate));
        Assert.Equal(Four(kept) + Four(kept), byAlternate);
        Assert.Equal(FileStatusCode.Success, r.ReadRandom(-1, Four(kept + 1) + "    ", out _));
        Assert.Equal(FileStatusCode.Success, r.Close());

        static IndexedConnector Indexed(string host)
        {
            var c = new IndexedConnector(host, 8, FileAccessMode.Dynamic, [new(0, 4)]);
            c.AddAlternateKey([new(4, 4)], duplicates: false);
            return c;
        }
    }

    /// <summary>Every record of the relative file at <paramref name="host"/> as "rrn=image", read by a fresh connector
    /// (the next OPEN).</summary>
    private static List<string> Records(string host)
    {
        var r = new RelativeConnector(host, 4, FileAccessMode.Sequential, 18);
        Assert.Equal(FileStatusCode.Success, r.Open(FileOpenMode.Input));
        var all = new List<string>();
        while (r.ReadNext(out string image) == FileStatusCode.Success) all.Add($"{r.LastSlot}={image}");
        Assert.Equal(FileStatusCode.Success, r.Close());
        return all;
    }

    // ── Annex A.1 item 31: the file coded character set ──────────────────────────────────────────────────

    /// <summary>U+0000–U+00FF have a byte image and nothing above does; the strict encoding round-trips all 256
    /// and REFUSES the rest instead of writing '?'.</summary>
    [Fact]
    public void FileCharacterSet_IsLatin1_AndRefusesRatherThanReplaces()
    {
        Assert.False(FileCharacterSet.HasCharacterWithoutByteImage("A" + EAcute + (char)0xFF));
        Assert.True(FileCharacterSet.HasCharacterWithoutByteImage("A" + Euro));
        Assert.True(FileCharacterSet.HasCharacterWithoutByteImage(((char)0x100).ToString()));
        Assert.True(FileCharacterSet.HasCharacterWithoutByteImage(((char)0xFFFE).ToString()));
        var all = new string(Enumerable.Range(0, 256).Select(i => (char)i).ToArray());
        byte[] bytes = FileCharacterSet.Medium.GetBytes(all);
        Assert.Equal(Enumerable.Range(0, 256).Select(i => (byte)i), bytes);
        Assert.Equal(all, FileCharacterSet.Medium.GetString(bytes));
        Assert.Throws<EncoderFallbackException>(() => FileCharacterSet.Medium.GetBytes("A" + Euro));
    }

    /// <summary>The REWRITE arms of the keyed organizations ask the same refusal as their WRITEs ('91'), and the
    /// record in the store is left as it was (§2023:14.9.35.4: an unsuccessful REWRITE replaces nothing).</summary>
    [Fact]
    public void KeyedRewrite_OfARecordWithoutAByteImage_Is91_AndReplacesNothing()
    {
        var r = new RelativeConnector(Host("rw.dat"), 4, FileAccessMode.Random, 4);
        Assert.Equal(FileStatusCode.Success, r.Open(FileOpenMode.Output));
        r.SetPendingKey(1);
        Assert.Equal(FileStatusCode.Success, r.Write("ABCD"));
        Assert.Equal(FileStatusCode.Success, r.Close());
        Assert.Equal(FileStatusCode.Success, r.Open(FileOpenMode.IO));
        r.SetPendingKey(1);
        Assert.Equal(FileStatusCode.CharacterWithoutByteImage, r.Rewrite("A" + Euro + "CD"));
        Assert.Equal(FileStatusCode.Success, r.ReadRandom(out string rel));
        Assert.Equal("ABCD", rel);
        Assert.Equal(FileStatusCode.Success, r.Close());

        var ix = new IndexedConnector(Host("ix.dat"), 8, FileAccessMode.Random, [new(0, 4)]);
        Assert.Equal(FileStatusCode.Success, ix.Open(FileOpenMode.Output));
        Assert.Equal(FileStatusCode.Success, ix.Write("K001DATA"));
        Assert.Equal(FileStatusCode.Success, ix.Close());
        Assert.Equal(FileStatusCode.Success, ix.Open(FileOpenMode.IO));
        Assert.Equal(FileStatusCode.CharacterWithoutByteImage, ix.Rewrite("K001D" + Euro + "TA"));
        Assert.Equal(FileStatusCode.Success, ix.ReadRandom(-1, "K001    ", out string idx));
        Assert.Equal("K001DATA", idx);
        Assert.Equal(FileStatusCode.Success, ix.Close());
    }

    /// <summary>The '91' test asks what the WRITE TRANSFERS: a varying record's area positions past its length
    /// never reach the medium, so a character there refuses nothing (§2023:13.18.43.4 GR13 — the record is written at
    /// its length).</summary>
    [Fact]
    public void SequentialWrite_TestsOnlyTheTransferredLength_OfAVaryingRecord()
    {
        var c = new SequentialConnector(Host("v.dat"), recordWidth: 6, lineSequential: false, varyMin: 1, varyMax: 6);
        Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
        Assert.Equal(FileStatusCode.Success, c.Write("ABC" + Euro + "EF", 3, page: null));
        Assert.Equal(FileStatusCode.CharacterWithoutByteImage, c.Write("ABC" + Euro + "EF", 4, page: null));
        Assert.Equal(FileStatusCode.Success, c.Close());
    }

    /// <summary>§2023:12.4.5.7.4 GR1 — "Each collating sequence is a fixed file attribute" — over the WHOLE native
    /// repertoire: two sequences that order every Latin-1 character identically but U+0100 / U+0101
    /// differently are different attributes, and the fingerprint says so (it hashed only U+0000–U+00FF before).</summary>
    [Fact]
    public void CollatingFingerprint_SeesADifferenceAboveLatin1()
    {
        var ab = new AlphanumericCollation([0x100, 0x101], [0, 1], [0x100, 0x101], 2);
        var ba = new AlphanumericCollation([0x100, 0x101], [1, 0], [0x101, 0x100], 2);
        for (int c = 0; c <= 0xFF; c++) Assert.Equal(ab.Weight((char)c), ba.Weight((char)c));
        Assert.NotEqual(FixedFileAttributes.Fingerprint(ab), FixedFileAttributes.Fingerprint(ba));
        Assert.Equal(FixedFileAttributes.Fingerprint(ab),
            FixedFileAttributes.Fingerprint(new AlphanumericCollation([0x100, 0x101], [0, 1], [0x100, 0x101], 2)));
    }

    /// <summary>With no CODE-SET a line sequential file is UTF-8 text, so its character set is every
    /// Unicode scalar value from U+0020 in BOTH record-area classes: U+20AC, a surrogate PAIR and HIGH-VALUE (U+FFFF)
    /// are members; a C0 control and an unpaired surrogate (including a non-UTF-8 byte's U+DC80–U+DCFF escape) are
    /// not. A national area's characters reach it as UTF-16BE byte pairs.</summary>
    [Fact]
    public void LineSequentialCharacterSet_IsTheUtf8ScalarValues_FromSpace()
    {
        Assert.False(LineSequentialCharacterSet.HasCharacterOutside("A" + EAcute + Euro + "\uFFFF", national: false, codeSet: null));
        Assert.False(LineSequentialCharacterSet.HasCharacterOutside("A\uD83D\uDE00", national: false, codeSet: null));   // one pair
        Assert.True(LineSequentialCharacterSet.HasCharacterOutside("A\uD83D", national: false, codeSet: null));          // unpaired
        Assert.True(LineSequentialCharacterSet.HasCharacterOutside("A\uDCE9", national: false, codeSet: null));          // byte escape
        Assert.True(LineSequentialCharacterSet.HasCharacterOutside("A\t", national: false, codeSet: null));
        // N"€" as its UTF-16BE bytes: 0x20 0xAC.
        Assert.False(LineSequentialCharacterSet.HasCharacterOutside(new string([(char)0x20, (char)0xAC]), national: true, codeSet: null));
        Assert.True(LineSequentialCharacterSet.HasCharacterOutside(new string([(char)0x00, (char)0x0A]), national: true, codeSet: null));
    }

    /// <summary>The UTF-8 line codec: every member round-trips through the byte channel as its UTF-8
    /// bytes; a byte that is not UTF-8 decodes to its U+DC80–U+DCFF escape (so the record keeps the byte and the READ
    /// reports '09'); a national area travels as its characters, not its pair bytes.</summary>
    [Fact]
    public void LineSequentialEncoding_IsUtf8_WithAByteEscape()
    {
        string text = "h" + EAcute + Euro + "\uFFFF\uD83D\uDE00";
        string channel = LineSequentialEncoding.ToChannel(text, nationalArea: false);
        Assert.Equal(System.Text.Encoding.UTF8.GetBytes(text), channel.Select(c => (byte)c).ToArray());
        Assert.Equal(text, LineSequentialEncoding.FromChannel(channel, nationalArea: false));
        Assert.Equal("caf\uDCE9", LineSequentialEncoding.FromChannel("caf\u00E9", nationalArea: false));   // Latin-1 é
        Assert.Equal("\uDCE2\uDC82", LineSequentialEncoding.FromChannel("\u00E2\u0082", nationalArea: false));   // torn €
        string pairs = NationalImage.Bytes(Euro + "A");
        Assert.Equal("\u00E2\u0082\u00ACA", LineSequentialEncoding.ToChannel(pairs, nationalArea: true));
        Assert.Equal(pairs, LineSequentialEncoding.FromChannel("\u00E2\u0082\u00ACA", nationalArea: true));
        Assert.Throws<InvalidOperationException>(() => LineSequentialEncoding.ToChannel("A\uD83D", nationalArea: false));
    }

    /// <summary><see cref="LineSequentialEncoding.ChannelLength"/> is <c>ToChannel</c>'s length where an
    /// image exists, and TOTAL: a lone surrogate (no UTF-8 form, so no image) counts at the fewest bytes any image
    /// could take, one, which is what lets REWRITE's GR17 b) size rule run before d)'s character-set rule.</summary>
    [Fact]
    public void LineSequentialEncoding_ChannelLength_IsToChannelsLength_AndTotal()
    {
        string text = "h" + EAcute + Euro + "￿😀";
        Assert.Equal(LineSequentialEncoding.ToChannel(text, nationalArea: false).Length,
            LineSequentialEncoding.ChannelLength(text, nationalArea: false));
        string pairs = NationalImage.Bytes(Euro + "A");
        Assert.Equal(LineSequentialEncoding.ToChannel(pairs, nationalArea: true).Length,
            LineSequentialEncoding.ChannelLength(pairs, nationalArea: true));
        Assert.Equal(2, LineSequentialEncoding.ChannelLength("A\uD83D", nationalArea: false));       // lone high surrogate: 1 byte
        Assert.Equal(5, LineSequentialEncoding.ChannelLength("\uDCE9😀", nationalArea: false));   // 1 + a 4-byte pair
        Assert.Equal(0, LineSequentialEncoding.ChannelLength("", nationalArea: false));
    }

    /// <summary>⛔ THE STORAGE-BYTE LAW (design D29): byte 0xFF is HIGH-VALUE (U+FFFF), every other byte
    /// b is U+00bb, and a character's byte is its low byte — so U+00FF and U+FFFF share 0xFF, and the fixed-record
    /// channel writes HIGH-VALUE as 0xFF and reads 0xFF back as HIGH-VALUE.</summary>
    [Fact]
    public void StorageByteLaw_HighValueIsTheByteFF_OnTheChannelToo()
    {
        Assert.Equal('\uFFFF', NativeCollatingSequence.HighValue);
        Assert.Equal('\uFFFF', StorageByte.ToChar(0xFF));
        Assert.Equal('\u00FE', StorageByte.ToChar(0xFE));
        Assert.Equal((byte)0xFF, StorageByte.ToByte('\uFFFF'));
        Assert.Equal((byte)0xFF, StorageByte.ToByte('\u00FF'));
        Assert.True(StorageByte.HasByte('\uFFFF'));
        Assert.False(StorageByte.HasByte('\u0100'));
        Assert.False(StorageByte.HasByte('\uFFFE'));
        Assert.Equal("A\u00FF", FileCharacterSet.ToChannel("A\uFFFF", codeSet: null));
        Assert.Equal("A\uFFFF", FileCharacterSet.FromChannel("A\u00FF", codeSet: null));
        Assert.False(FileCharacterSet.HasCharacterWithoutByteImage("A\uFFFF"));
    }
}
