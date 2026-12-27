// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A COHERENT STATEMENT'S ENTRY HAS ONLY I-O STATUSES AS OUTCOMES — never an escaping exception.
/// For both keyed organizations the entry is the keyed store engine's read of page 2
/// (docs/rearchitecture/DESIGN-runtime-library.md §2.2.1.7): a page 2 that does not validate
/// under a live store is answered '30' by a writer, which cannot know what another run unit completed. ISO §2023:9.1.13.6 GR1:
/// <i>"A permanent error exists and no further information is available"</i> is I-O status '30'. A keyed connector whose
/// file another run unit may write (every sharing mode but <c>SHARING WITH NO OTHER</c>) reads page 2 at the start of a
/// statement (<c>KeyedConnector.BeginStatement</c>), and a page 2 torn under it is not an escaping exception's
/// shape: the refusal is a permanent error (§2023:9.1.13.1: <i>"The permanent error condition remains in effect for all
/// subsequent input-output operations on the file"</i>), so the statement runs its ordinary permanent-error replay —
/// position invalidation for READ and START included — and touches no record; a CLOSE ends the condition. A page write
/// or a sync the host refuses is the statement's (or the CLOSE's) own '30' in both organizations, never deferred.
/// </summary>
public sealed class KeyedStoreReloadFailureDriftTests
{
    public enum Verb { ReadNext, ReadRandom, Write, Rewrite, Delete, StartFirstLast, StartKey, PlainReadNext, PlainWrite }

    /// <summary>Make the next coherent entry of a writer unable to read the file: page 2 torn (its checksum fails,
    /// docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.6 R3) — the keyed store engine's one entry read, for both
    /// organizations.</summary>
    private static void MakeTheEntryUnreadable(string host)
    {
        using var page2 = File.OpenHandle(host, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete);
        var torn = new byte[WiseOwl.Cobol.Runtime.IO.Store.PageHeader.PageSize];
        Array.Fill(torn, (byte)0xAB);
        RandomAccess.Write(page2, torn, 2L * torn.Length);
    }

    private static string Run(FileRegistry reg, Verb verb, FileOrg org, out string image)
    {
        image = "";
        if (org == FileOrg.Relative && verb is not Verb.StartFirstLast) reg.SetRelativeKey("A", 2);
        switch (verb)
        {
            case Verb.ReadNext:
                return reg.ReadShared("A", previous: false, FileRecordLock.None, advancingOnLock: false,
                    ignoringLock: false, FileRetryKind.None, 0, out image);
            case Verb.ReadRandom:
                return reg.ReadKeyedShared("A", keyIndex: -1, TransferRecord.Undivided(Rec(2, "    ")), FileRecordLock.None,
                    ignoringLock: false, FileRetryKind.None, 0, out image);
            case Verb.Write:
                return reg.WriteShared("A", TransferRecord.Undivided(Rec(9, "ZZZZ")), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
            case Verb.Rewrite:
                return reg.RewriteShared("A", TransferRecord.Undivided(Rec(2, "ZZZZ")), -1, FileRecordLock.None, FileRetryKind.None, 0);
            case Verb.Delete:
                return reg.DeleteShared("A", TransferRecord.Undivided(Rec(2, "    ")), FileRetryKind.None, 0);
            case Verb.StartFirstLast:
                return reg.StartFirstLast("A", last: false);
            case Verb.StartKey:
                return org == FileOrg.Relative
                    ? reg.StartRelative("A", ">=", 2)
                    : reg.StartIndexed("A", keyIndex: -1, ">=", TransferRecord.Undivided(Rec(2, "    ")), StartKeyLength.OfWidth(4));
            case Verb.PlainReadNext:
                return reg.ReadShared("A", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out image);
            case Verb.PlainWrite:
                return reg.WriteShared("A", TransferRecord.Undivided(Rec(9, "ZZZZ")), -1, FileRecordLock.None, FileRetryKind.None, 0, null);
            default:
                throw new ArgumentOutOfRangeException(nameof(verb));
        }
    }

    public static TheoryData<FileOrg, Verb, RegionHostKind> Cases()
    {
        var data = new TheoryData<FileOrg, Verb, RegionHostKind>();
        foreach (var org in FileHarness.KeyedOrgs)
            foreach (var verb in Enum.GetValues<Verb>())
                data.Add(org, verb, RegionHostKind.OfThisProcess);
        // The lock-file host carries the store mutex differently; one verb per organization is enough to cross it.
        foreach (var org in FileHarness.KeyedOrgs)
            data.Add(org, Verb.ReadNext, RegionHostKind.LockFiles);
        return data;
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void AStoreReloadTheFileNoLongerAllows_IsAPermanentError30_NotAnEscapingException(
        FileOrg org, Verb verb, RegionHostKind regionHost)
    {
        using var forced = RegionHostSeam.Use(regionHost);
        string host = Tmp($"{org}-{verb}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            var a = new FileRegistry();
            var b = new FileRegistry();
            Register(a, "A", host, org);
            Register(b, "B", host, org);
            a.OpenStatic("A", FileOpenMode.IO);
            b.OpenStatic("B", FileOpenMode.IO);
            Assert.Equal("00", a.Status("A"));
            Assert.Equal("00", b.Status("B"));

            // Another run unit moves the file's generation, then the file becomes one the entry cannot read.
            Assert.Equal("00", Write(b, "B", org, 3, "CCCC"));
            MakeTheEntryUnreadable(host);

            string status = Run(a, verb, org, out string image);
            Assert.Equal("30", status);
            Assert.Equal("30", a.Status("A"));
            Assert.Equal("", image.Trim());   // no record was delivered (the content is undefined, §2023:14.9.30.4 GR18)

            // §2023:9.1.13.1 — the condition remains in effect for every later statement, and the statement is not retried
            // into success by the stale store.
            Assert.Equal("30", Run(a, Verb.ReadNext, org, out image));
            Assert.Equal("", image.Trim());   // no record was delivered (the content is undefined, §2023:14.9.30.4 GR18)

            // A CLOSE ends the condition (docs/CONFORMANCE.md DOC-A.1-105) and a connector that changed nothing writes
            // nothing back over the other run unit's file.
            a.Close("A");
            Assert.Equal("00", a.Status("A"));
            b.Close("B");
        }
        finally { TryDelete(host); }
    }

    /// <summary>The RETRY wait leaves the store mutex and re-enters it (<c>KeyedConnector.WaitOutsideStatement</c>), and
    /// the re-entry reloads like any statement's entry: a reload it cannot make is the same permanent error, not an
    /// exception out of the wait.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void ARetryWaitsReentryThatCannotReload_IsAPermanentError30(FileOrg org)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = Tmp($"retry-{org}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            var a = new FileRegistry();
            var b = new FileRegistry();
            Register(a, "A", host, org);
            Register(b, "B", host, org);
            a.OpenStatic("A", FileOpenMode.IO);
            b.OpenStatic("B", FileOpenMode.IO);
            if (org == FileOrg.Relative) a.SetRelativeKey("A", 1);
            Assert.Equal("00", a.ReadKeyedShared("A", -1, TransferRecord.Undivided(Rec(1, "    ")), FileRecordLock.WithLock,
                ignoringLock: false, FileRetryKind.None, 0, out _));

            RetryDiscipline.PauseObserver.Value = _ =>
            {
                Assert.Equal("00", Write(a, "A", org, 3, "CCCC"));   // moves the generation
                MakeTheEntryUnreadable(host);
                a.Unlock("A", records: true);                          // the conflict is over
            };
            try
            {
                if (org == FileOrg.Relative) b.SetRelativeKey("B", 1);
                Assert.Equal("30", b.ReadKeyedShared("B", -1, TransferRecord.Undivided(Rec(1, "    ")), FileRecordLock.WithLock,
                    ignoringLock: false, FileRetryKind.Times, 3, out string image));
                Assert.Equal("", image.Trim());   // no record was delivered (the content is undefined, §2023:14.9.30.4 GR18)
                Assert.Equal("30", b.Status("B"));
            }
            finally { RetryDiscipline.PauseObserver.Value = null; }
            b.Close("B");
            a.Close("A");
        }
        finally { TryDelete(host); }
    }

    private static void AssertFileHoldsThreeRecords(string host, FileOrg org) => AssertFileHoldsRecords(host, org, 3);

    private static void AssertFileHoldsRecords(string host, FileOrg org, int count)
    {
        var check = new FileRegistry();
        Register(check, "C", host, org, sharing: null);
        check.OpenStatic("C", FileOpenMode.Input);
        Assert.Equal("00", check.Status("C"));
        for (int n = 1; n <= count; n++)
        {
            if (org == FileOrg.Relative) check.SetRelativeKey("C", n);
            Assert.Equal("00", check.ReadKeyedShared("C", -1, TransferRecord.Undivided(Rec(n, "    ")), FileRecordLock.None, ignoringLock: false,
                FileRetryKind.None, 0, out string image));
            Assert.StartsWith(Rec(n, ""), image);
        }
        check.Close("C");
    }

    /// <summary>The sharing modes a refused page write or sync is answered under: <c>ALL OTHER</c>, <c>READ ONLY</c>
    /// (a READ ONLY writer is coherent, §2023:9.1.15 GR2) admits another run unit's INPUT reader beside it, and
    /// its WRITE releases the record to the file at the statement, §2023:14.9.51.4 GR12) and the clause-less
    /// <c>NO OTHER</c> default (null).</summary>
    private static readonly FileSharing?[] Sharings = [FileSharing.AllOther, FileSharing.ReadOnly, null];

    public static TheoryData<FileOrg, Verb, FileSharing?> RefusedStatements()
    {
        var data = new TheoryData<FileOrg, Verb, FileSharing?>();
        foreach (var org in FileHarness.KeyedOrgs)
            foreach (var verb in new[] { Verb.PlainWrite, Verb.Rewrite, Verb.Delete })
                foreach (var sharing in Sharings)
                    data.Add(org, verb, sharing);
        return data;
    }

    public static TheoryData<FileOrg, FileSharing?> RefusedCloses()
    {
        var data = new TheoryData<FileOrg, FileSharing?>();
        foreach (var org in FileHarness.KeyedOrgs)
            foreach (var sharing in Sharings)
                data.Add(org, sharing);
        return data;
    }

    /// <summary>⛔ THE ENGINE WRITES AT EVERY STATEMENT, SO A WRITE THE HOST REFUSES IS THE STATEMENT'S '30', WHATEVER ITS
    /// SHARING MODE (docs/rearchitecture/DESIGN-runtime-library.md sections 2.2.1.3 (decision 6) and 2.2.1.9): §2023:9.1.13.6 GR1's
    /// permanent error at the WRITE, REWRITE or DELETE that met it, never deferred to a CLOSE, and in effect until the
    /// CLOSE (§2023:9.1.13.1). The file is as the previous statement left it: the next OPEN reads the seeded records
    /// unchanged. A refused SYNC at the CLOSE's promotion is the CLOSE's '30', and the records the statements wrote
    /// survive it (page 2 already named them).</summary>
    [Theory]
    [MemberData(nameof(RefusedStatements))]
    public void APageWriteTheHostRefuses_Is30_AtTheStatement(FileOrg org, Verb verb, FileSharing? sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = Tmp($"engine-write-{org}-{verb}-{sharing}");
        bool refusing = false;
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(
                inner, write: _ => refusing ? new IOException("refused by the host") : null);
            var a = new FileRegistry();
            Register(a, "A", host, org, sharing);
            a.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal("00", a.Status("A"));
            refusing = true;
            Assert.Equal("30", verb == Verb.PlainWrite ? Write(a, "A", org, 9, "ZZZZ") : Run(a, verb, org, out _));
            refusing = false;
            Assert.Equal("30", Run(a, Verb.ReadNext, org, out string image));   // §2023:9.1.13.1: still in effect
            Assert.Equal("", image.Trim());
            a.Close("A");
            Assert.Equal("00", a.Status("A"));   // the CLOSE ends it (DOC-A.1-105)
        }
        finally
        {
            WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = null;
            TryDelete(host);
        }
    }

    [Theory]
    [MemberData(nameof(RefusedCloses))]
    public void ACloseWhosePromotionTheHostRefuses_Is30_AndKeepsTheRecords(FileOrg org, FileSharing? sharing)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = Tmp($"engine-close-{org}-{sharing}");
        bool refusing = false;
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(
                inner, sync: () => refusing ? new IOException("refused by the host") : null);
            var a = new FileRegistry();
            Register(a, "A", host, org, sharing);
            a.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal("00", Write(a, "A", org, 3, "CCCC"));
            refusing = true;
            a.Close("A");
            Assert.Equal("30", a.Status("A"));
        }
        finally { WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = null; }
        try { AssertFileHoldsThreeRecords(host, org); }
        finally { TryDelete(host); }
    }

    public static TheoryData<FileOrg, FileSharing?, bool> RefusedUnchangedCloses()
    {
        var data = new TheoryData<FileOrg, FileSharing?, bool>();
        foreach (var org in FileHarness.KeyedOrgs)
            foreach (var sharing in Sharings)
                foreach (bool afterARead in new[] { false, true })
                    data.Add(org, sharing, afterARead);
        return data;
    }

    /// <summary>⛔ A CLOSE THAT OWES NO PROMOTION STILL SYNCS, AND A SYNC THE HOST REFUSES IS THE CLOSE'S '30', NEVER '00'
    /// (docs/rearchitecture/DESIGN-runtime-library.md section 2.2.1.7): a connector that changed
    /// nothing since its OPEN's fence (it did nothing, or it only READ) writes no page at its CLOSE, but §2023:9.1.13.6 GR1's
    /// permanent error ("A permanent error exists and no further information is available concerning the input-output
    /// operation") is the refused sync's status, and the program must not believe the file durable when the host refused.
    /// The records the file held are untouched, and the connector is closed either way.</summary>
    [Theory]
    [MemberData(nameof(RefusedUnchangedCloses))]
    public void ACloseOfAConnectorThatChangedNothingWhoseSyncTheHostRefuses_Is30_AndKeepsTheRecords(
        FileOrg org, FileSharing? sharing, bool afterARead)
    {
        using var forced = RegionHostSeam.Use(RegionHostKind.OfThisProcess);
        string host = Tmp($"engine-close-unchanged-{org}-{sharing}-{afterARead}");
        bool refusing = false;
        int writes = 0;   // every medium the connector opens counts here (a CLOSE may re-adopt through a new one)
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = inner => new WiseOwl.Cobol.Tests.Unit.Store.RefusingPageMedium(
                inner, write: _ => { writes++; return null; }, sync: () => refusing ? new IOException("refused by the host") : null);
            var a = new FileRegistry();
            Register(a, "A", host, org, sharing);
            a.OpenStatic("A", FileOpenMode.IO);
            Assert.Equal("00", a.Status("A"));
            if (afterARead)
            {
                Assert.Equal("00", Run(a, Verb.ReadNext, org, out string image));
                Assert.StartsWith(Rec(1, ""), image);
            }
            refusing = true;
            int writesBefore = writes;
            a.Close("A");
            Assert.Equal("30", a.Status("A"));
            Assert.Equal(writesBefore, writes);   // the CLOSE owed no promotion: it wrote no page
        }
        finally { WiseOwl.Cobol.Runtime.IO.Store.PageMediumObserver.Value = null; }
        try { AssertFileHoldsRecords(host, org, 2); }
        finally { TryDelete(host); }
    }
}
