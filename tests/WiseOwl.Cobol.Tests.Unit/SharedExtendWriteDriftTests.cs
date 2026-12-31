// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ TWO FILE CONNECTORS EXTENDING ONE SHARED PHYSICAL FILE KEEP BOTH RECORDS.
/// ISO §2023:14.9.51.4 GR19: <i>"If two or more file connectors for a sequential file add records by sharing the
/// physical file after opening it in extend mode, the added records follow the records present in the physical
/// file when it was opened, but are otherwise in an undefined order."</i> Only the relative ORDER of the two
/// connectors' records is undefined; that both are IN the file is not. GR12 makes the '00' a promise —
/// <i>"The successful execution of a WRITE statement releases a logical record to the operating
/// environment"</i> — and §2023:9.1.15 GR3 with §2023:14.9.27.4 Table 19 make the whole shape a Normal open.
///
/// <para><b>What goes wrong without it.</b> A sequential EXTEND writer that is a .NET <c>FileMode.Append</c>
/// handle seeks to the end ONCE, at open. Two connectors then anchor at the same offset, each
/// buffers its record, and the later flush writes straight over the earlier one — both WRITEs report '00'
/// and one record is simply not in the file. RELATIVE has the same defect one layer up when its extend write slot is
/// captured at OPEN into a private <c>_seqNext</c>: both connectors mint RRN 2 and the second store write
/// replaces the first record. INDEXED is right, and for the reason that names the fix — its release
/// identity is minted from the SHARED store at the moment of the write.</para>
///
/// <para>So the guard is the rule, not the reported arm: <b>the position and the identity of a released record
/// are read from the shared medium AT THE RELEASE, never from per-connector state captured at OPEN</b>. Every
/// organization × framing × sharing spelling that admits the extend mode is measured here, plus the exclusive
/// control.</para>
/// </summary>
public sealed class SharedExtendWriteDriftTests
{
    /// <summary>The sharing spelling under which TWO connectors can be open on one physical file at the same time
    /// and both write — reusing <see cref="SharedExtendOpenDriftTests.Spelling"/> so the two matrices cannot drift
    /// apart. Only the FILE-CONTROL ALL OTHER spelling appears: the OPEN-phrase spellings register their posture
    /// inside the OPEN call itself, which cannot express "open A, then open B, then write through each", and a
    /// connector with no SHARING clause is SHARING WITH NO OTHER in the extend mode, so
    /// Table 19 admits no second connector beside it.</summary>
    public static TheoryData<SharedExtendOpenDriftTests.Spelling> Spellings() =>
        new(SharedExtendOpenDriftTests.Spelling.AllOtherClause);

    public static TheoryData<SharedExtendOpenDriftTests.Framing, SharedExtendOpenDriftTests.Spelling>
        SequentialShapes()
    {
        var data = new TheoryData<SharedExtendOpenDriftTests.Framing, SharedExtendOpenDriftTests.Spelling>();
        foreach (var f in Enum.GetValues<SharedExtendOpenDriftTests.Framing>())
            data.Add(f, SharedExtendOpenDriftTests.Spelling.AllOtherClause);
        return data;
    }

    private static void Share(FileRegistry reg, string name, SharedExtendOpenDriftTests.Spelling spelling)
    {
        Assert.Equal(SharedExtendOpenDriftTests.Spelling.AllOtherClause, spelling);   // the only spelling two writers can share
        reg.Sharing.RegisterSharing(name, FileSharing.AllOther, FileLockMode.Manual, multiple: false);
    }

    private static void RegisterSequential(FileRegistry reg, string name, string host,
        SharedExtendOpenDriftTests.Framing framing) =>
        reg.Registration.Register(name, host, recordWidth: 4,
            lineSequential: framing == SharedExtendOpenDriftTests.Framing.LineSequential,
            optional: false,
            varyMin: framing == SharedExtendOpenDriftTests.Framing.VaryingRecordSequential ? 3 : -1,
            varyMax: framing == SharedExtendOpenDriftTests.Framing.VaryingRecordSequential ? 8 : -1);

    private static string Write(FileRegistry reg, string name, string image,
        FileRecordLock phrase = FileRecordLock.None) =>
        reg.WriteShared(name, TransferRecord.Undivided(image), -1, phrase, FileRetryKind.None, 0, page: null);

    // ── SEQUENTIAL: the record that must not be overwritten ───────────────────────────────────────────────────

    /// <summary>⛔ THE REGRESSION. Two participants open EXTEND over a one-record file and append one record
    /// each; the file then holds THREE records — the pre-existing one and both additions (§2023:14.9.51.4 GR19).
    /// Before the fix the file held two: the second connector's buffered record landed on the first's offset.
    /// <para>The record ORDER is asserted as well as the count, and the assertion message says why that is not
    /// over-specification: GR19 leaves the two connectors' relative order undefined, but GR12 releases each
    /// record at its own WRITE, so a runtime that honours GR12 has only one order available to it.</para>
    /// <para>The fixed-width framing is the CONTROL — its append offset is arithmetic and it lost a record
    /// exactly like the other two, which is what tells this matrix apart from the open-time matrix of
    /// <c>SharedExtendOpenDriftTests</c> (where fixed width is the arm that passes).</para></summary>
    [Theory]
    [MemberData(nameof(SequentialShapes))]
    public void TwoSharedExtendConnectors_KeepBothRecords_ForEverySequentialFraming(
        SharedExtendOpenDriftTests.Framing framing, SharedExtendOpenDriftTests.Spelling spelling)
    {
        string host = FileHarness.Tmp($"seq-{framing}-{spelling}");
        try
        {
            var reg = new FileRegistry();
            RegisterSequential(reg, "S", host, framing);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "SEED"));
            reg.Close("S");

            RegisterSequential(reg, "A", host, framing);
            RegisterSequential(reg, "B", host, framing);
            Share(reg, "A", spelling);
            Share(reg, "B", spelling);
            reg.OpenStatic("A", FileOpenMode.Extend);
            reg.OpenStatic("B", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, reg.Status("A"));
            Assert.Equal(FileStatusCode.Success, reg.Status("B"));
            Assert.Equal(FileStatusCode.Success, Write(reg, "A", "AAAA"));
            Assert.Equal(FileStatusCode.Success, Write(reg, "B", "BBBB"));
            reg.Close("A");
            reg.Close("B");

            Assert.Equal(new[] { "SEED", "AAAA", "BBBB" }, ReadBackSequential(host, framing));
        }
        finally { FileHarness.TryDelete(host); }
    }

    private static List<string> ReadBackSequential(string host, SharedExtendOpenDriftTests.Framing framing)
    {
        var reg = new FileRegistry();
        RegisterSequential(reg, "R", host, framing);
        reg.OpenStatic("R", FileOpenMode.Input);
        var got = new List<string>();
        while (reg.ReadShared("R", false, FileRecordLock.None, false, false, FileRetryKind.None, 0, out string rec)
               == FileStatusCode.Success)
            got.Add(rec);
        reg.Close("R");
        return got;
    }

    /// <summary>The §2023:9.1.16 IDENTITY of each released record, which is the other half of the same defect: a
    /// sequential record's lock identity is its ordinal in the physical file, and a connector that counts
    /// from its own OPEN-time base makes BOTH call their first appended record ordinal 2. §2023:9.1.16 —
    /// <i>"While locked by a given file connector, a record is not accessible to another file connector in the
    /// same or a different run unit"</i> — is written over that identity, so two connectors agreeing on the
    /// wrong number locks one record twice and leaves the other unlocked.
    /// <para>Measured through a sibling connector's view of the lock table, the only thing that can tell 2 from
    /// 3. Ordinal 1 is asserted NOT locked: it is the record that already existed.</para></summary>
    [Theory]
    [MemberData(nameof(SequentialShapes))]
    public void TwoSharedExtendConnectors_MintDistinctAscendingOrdinals(
        SharedExtendOpenDriftTests.Framing framing, SharedExtendOpenDriftTests.Spelling spelling)
    {
        string host = FileHarness.Tmp($"ord-{framing}-{spelling}");
        try
        {
            var reg = new FileRegistry();
            RegisterSequential(reg, "S", host, framing);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "SEED"));
            reg.Close("S");

            RegisterSequential(reg, "A", host, framing);
            RegisterSequential(reg, "B", host, framing);
            RegisterSequential(reg, "O", host, framing);   // the observer; never opened
            Share(reg, "A", spelling);
            Share(reg, "B", spelling);
            Share(reg, "O", spelling);
            reg.OpenStatic("A", FileOpenMode.Extend);
            reg.OpenStatic("B", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, Write(reg, "A", "AAAA", FileRecordLock.WithLock));
            Assert.Equal(FileStatusCode.Success, Write(reg, "B", "BBBB", FileRecordLock.WithLock));

            Assert.False(reg.IsLockedByOther("O", "1"),
                "Ordinal 1 is the record that already existed; a lock on it means a base of 0.");
            Assert.True(reg.IsLockedByOther("O", "2"),
                "§2023:14.9.51.4 GR19 — the first record appended through the shared file is the successor of the "
                + "one already present, so its ordinal is 2.");
            Assert.True(reg.IsLockedByOther("O", "3"),
                "The SECOND connector's record follows the FIRST connector's, so its ordinal is 3. Ordinal 2 "
                + "for both is the per-connector counter PB739 removed.");
            reg.Close("A");
            reg.Close("B");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The look for the end of the file and the write are one step to every other writer, in the stream itself: writes of different lengths through handles of their own land behind
    /// each other, whatever their callers hold.</summary>
    [Fact]
    public async Task WritesThroughSeveralHandlesLandBehindEachOther()
    {
        if (!OperatingSystem.IsWindows() && !OfdRegionLocks.Available) return;   // a host with no byte locks keeps the writers apart by the entry mutex alone
        const int Writers = 4, Times = 3000;
        string host = FileHarness.Tmp("at-the-end");
        try
        {
            File.WriteAllBytes(host, []);
            await Task.WhenAll(Enumerable.Range(0, Writers).Select(w => Task.Factory.StartNew(() =>
            {
                using var stream = HostFile.OpenConnectorWriteStream(host, FileMode.Append, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete);
                for (int i = 0; i < Times; i++) stream.Write(System.Text.Encoding.Latin1.GetBytes($"{(char)('A' + w)}{i:D5}{new string('x', i * 7 % 51)}\n"));
            }, TaskCreationOptions.LongRunning)));

            string[] written = File.ReadAllLines(host);
            for (int w = 0; w < Writers; w++)
                Assert.Equal(Enumerable.Range(0, Times).Select(i => $"{(char)('A' + w)}{i:D5}{new string('x', i * 7 % 51)}"), written.Where(line => line.Length > 0 && line[0] == 'A' + w));
            Assert.Equal(Writers * Times, written.Length);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The CONTROL: one connector, exclusive, two writes. §2023:14.9.51.4 GR19's antecedent is absent, so
    /// nothing about the append discipline may have changed for it — the two records are still consecutive and
    /// in order, over the plain <c>FileMode.Append</c> handle it keeps.</summary>
    [Theory]
    [MemberData(nameof(SequentialShapes))]
    public void ExclusiveExtend_StillAppendsInOrder(
        SharedExtendOpenDriftTests.Framing framing, SharedExtendOpenDriftTests.Spelling spelling)
    {
        _ = spelling;
        string host = FileHarness.Tmp($"excl-{framing}");
        try
        {
            var reg = new FileRegistry();
            RegisterSequential(reg, "S", host, framing);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "SEED"));
            reg.Close("S");
            reg.OpenStatic("S", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "CCCC"));
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "DDDD"));
            reg.Close("S");

            Assert.Equal(new[] { "SEED", "CCCC", "DDDD" }, ReadBackSequential(host, framing));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The THIRD write arm. A plain WRITE on a print or LINAGE file reroutes through
    /// <c>WriteAdvancing</c>, and that arm never minted a release ordinal at all — §2023:14.9.51.4 GR12 is an
    /// ALL-FILES rule, so a print file's records are released exactly like a data file's and carry the same
    /// §2023:9.1.16 identity. Measured on the connector rather than through the registry because the print-control
    /// entry point is <c>FileRegistry.WriteAdvancing</c>, which carries no locking phrase.</summary>
    [Fact]
    public void ThePrintControlWriteArmAlsoMintsTheReleaseOrdinal()
    {
        string host = FileHarness.Tmp("advancing");
        try
        {
            var shared = new PhysicalFileTable.State(new PhysicalFileTable());
            var c = new SequentialConnector(host, recordWidth: 4, lineSequential: false);
            // The registry's one writer, spelled by hand for this focused connector-level measurement: the
            // physical file's state goes to every connector and the flag is the §2023:9.1.16 record-locking posture
            // the mint reads through `SharedPhysical`.
            c.AssociatePhysical(shared, "F", locksRecords: true);
            Assert.Equal(FileStatusCode.Success, c.Open(FileOpenMode.Output));
            Assert.Equal("", c.LastWrittenRecordId);
            Assert.Equal(FileStatusCode.Success, c.WriteAdvancing("AAAA", 1, before: false, page: null));
            Assert.Equal("1", c.LastWrittenRecordId);
            Assert.Equal(FileStatusCode.Success, c.WriteAdvancing("BBBB", 1, before: false, page: null));
            Assert.Equal("2", c.LastWrittenRecordId);
            Assert.Equal(2, shared.ReleasedOrdinal);
            c.Close();
        }
        finally { FileHarness.TryDelete(host); }
    }

    // ── RELATIVE: the same defect one layer up ───────────────────────────────────────────────────────────────

    /// <summary>§2023:14.9.51.4 GR29a — <i>"If the open mode is extend, the first record released after the OPEN is
    /// assigned a record number that is one greater than the highest relative record number existing in the
    /// physical file … If the physical file is shared and the open mode is extend, the record numbers are not
    /// necessarily consecutive"</i>, and GR31: <i>"the relative key values returned are ascending, but not
    /// necessarily consecutive"</i>. Over a file holding RRN 1, connector A releases 2 and connector B — asked
    /// AFTER A's release — releases 3. Both records survive; before the fix both minted 2 and the store write
    /// replaced.</summary>
    [Theory]
    [MemberData(nameof(Spellings))]
    public void TwoSharedExtendConnectors_KeepBothRecords_ForTheRelativeOrganization(
        SharedExtendOpenDriftTests.Spelling spelling)
    {
        string host = FileHarness.Tmp($"rel-{spelling}");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.RegisterRelative("S", host, 4, optional: false, accessMode: 0, relativeKeyDigits: 4, -1, -1);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "SEED"));
            reg.Close("S");

            reg.Registration.RegisterRelative("A", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);
            reg.Registration.RegisterRelative("B", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);
            reg.Registration.RegisterRelative("O", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);   // the observer; never opened
            Share(reg, "A", spelling);
            Share(reg, "B", spelling);
            Share(reg, "O", spelling);
            reg.OpenStatic("A", FileOpenMode.Extend);
            reg.OpenStatic("B", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, Write(reg, "A", "AAAA", FileRecordLock.WithLock));
            Assert.Equal(FileStatusCode.Success, Write(reg, "B", "BBBB", FileRecordLock.WithLock));
            // A relative record's lock identity IS its RRN, so the lock table is the RRN each release took.
            Assert.False(reg.IsLockedByOther("O", "1"), "RRN 1 is the record that already existed.");
            Assert.True(reg.IsLockedByOther("O", "2"), "A's release is one greater than the highest existing.");
            Assert.True(reg.IsLockedByOther("O", "3"),
                "B's release is taken AFTER A's, so it is 3. Both minting 2 is the captured _seqNext PB739 removed.");
            reg.Close("A");
            reg.Close("B");

            var back = new FileRegistry();
            back.Registration.RegisterRelative("R", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);
            back.OpenStatic("R", FileOpenMode.Input);
            var got = new List<string>();
            while (back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string rec) == FileStatusCode.Success) got.Add(rec);
            back.Close("R");
            Assert.Equal(new[] { "SEED", "AAAA", "BBBB" }, got);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The release number is read from the file at the release, after ANY change — the removal of the
    /// maximum included (§2023:14.9.10.4 GR5: a DELETE through a sibling connector genuinely lowers the highest record
    /// number). §2023:14.9.51.4 GR29a: the first extend release is <i>"one greater than the highest relative record number
    /// existing in the physical file"</i>. The highest number is the tree's last key, so there is no
    /// high-water mark to leave stale — the append-handle defect, in a new place.</summary>
    [Fact]
    public void TheExtendReleaseIsOneAboveTheHighestRecordAfterEveryChange()
    {
        string host = FileHarness.Tmp("rel-highest");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.RegisterRelative("D", host, 4, optional: false, accessMode: FileAccessMode.Dynamic, relativeKeyDigits: 4, -1, -1);
            reg.OpenStatic("D", FileOpenMode.Output);
            foreach (long rrn in new long[] { 3, 1, 7 })
            {
                reg.SetRelativeKey("D", rrn);
                Assert.Equal(FileStatusCode.Success, Write(reg, "D", $"R{rrn:000}"));
            }
            reg.Close("D");
            reg.OpenStatic("D", FileOpenMode.IO);
            reg.SetRelativeKey("D", 7);
            Assert.Equal(FileStatusCode.Success, reg.DeleteShared("D", TransferRecord.Undivided(""), FileRetryKind.None, 0));
            reg.SetRelativeKey("D", 7);
            Assert.Equal(FileStatusCode.RecordNotFound, reg.DeleteShared("D", TransferRecord.Undivided(""), FileRetryKind.None, 0));   // §2023:14.9.10.4 GR4's invalid key
            reg.SetRelativeKey("D", 1);
            Assert.Equal(FileStatusCode.Success, reg.DeleteShared("D", TransferRecord.Undivided(""), FileRetryKind.None, 0));          // a non-maximum: the highest stays 3
            reg.Close("D");

            reg.Registration.RegisterRelative("E", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);
            reg.OpenStatic("E", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, Write(reg, "E", "XTND"));
            Assert.Equal(4, reg.RelativeSlot("E"));   // re-derived after the DELETE of 7, never left at 7
            reg.Close("E");
        }
        finally { FileHarness.TryDelete(host); }
    }

    // ── INDEXED: already right, and pinned so it stays right ─────────────────────────────────────────────────

    /// <summary>§2023:14.9.51.4 GR38 measures the extend high key <i>"when it was opened THROUGH THAT FILE
    /// CONNECTOR"</i> and then against <i>"the highest prime record key value written referencing this file
    /// connector"</i> — PER CONNECTOR, which is why B, opened when the file held only K002, may release K004
    /// after A has released K006 and still be successful. The store is shared, so both records are in the file
    /// and a sequential read returns them in key order.</summary>
    [Theory]
    [MemberData(nameof(Spellings))]
    public void TwoSharedExtendConnectors_KeepBothRecords_ForTheIndexedOrganization(
        SharedExtendOpenDriftTests.Spelling spelling)
    {
        string host = FileHarness.Tmp($"idx-{spelling}");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.RegisterIndexed("S", host, 7, optional: false, accessMode: 0, primeKey: [new(0, 4)], -1, -1);
            reg.OpenStatic("S", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, Write(reg, "S", "K002SSS"));
            reg.Close("S");

            reg.Registration.RegisterIndexed("A", host, 7, false, FileAccessMode.Sequential, [new(0, 4)], -1, -1);
            reg.Registration.RegisterIndexed("B", host, 7, false, FileAccessMode.Sequential, [new(0, 4)], -1, -1);
            Share(reg, "A", spelling);
            Share(reg, "B", spelling);
            reg.OpenStatic("A", FileOpenMode.Extend);
            reg.OpenStatic("B", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, Write(reg, "A", "K006AAA"));
            Assert.Equal(FileStatusCode.Success, Write(reg, "B", "K004BBB"));
            reg.Close("A");
            reg.Close("B");

            var back = new FileRegistry();
            back.Registration.RegisterIndexed("R", host, 7, false, FileAccessMode.Sequential, [new(0, 4)], -1, -1);
            back.OpenStatic("R", FileOpenMode.Input);
            var got = new List<string>();
            while (back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string rec) == FileStatusCode.Success) got.Add(rec);
            back.Close("R");
            Assert.Equal(new[] { "K002SSS", "K004BBB", "K006AAA" }, got);
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>And the runtime complement of the same fact: a shared append stream writes at the END as it
    /// stands at that moment, so a byte appended behind its back is not overwritten. Measured on the stream
    /// itself, without a connector, because that is the whole contract in one line.</summary>
    [Fact]
    public void TheSharedAppendStreamWritesAtTheEndAsItStandsNow()
    {
        string host = FileHarness.Tmp("append");
        try
        {
            File.WriteAllBytes(host, "AA"u8.ToArray());
            using (var s = HostFile.OpenConnectorWriteStream(host, FileMode.Append, FileAccess.Write, FileShare.ReadWrite))
            {
                s.Write("BB"u8);
                s.Flush();
                // Another connector appends behind this stream's back.
                using (var other = HostFile.OpenConnectorWriteStream(host, FileMode.Append, FileAccess.Write, FileShare.ReadWrite))
                {
                    other.Write("CC"u8);
                    other.Flush();
                }
                s.Write("DD"u8);
                s.Flush();
            }
            Assert.Equal("AABBCCDD", File.ReadAllText(host));
        }
        finally { FileHarness.TryDelete(host); }
    }
}
