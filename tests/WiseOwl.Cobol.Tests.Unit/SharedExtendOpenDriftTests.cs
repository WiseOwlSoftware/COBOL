// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN <c>OPEN</c> HAS ONLY I-O STATUSES AS OUTCOMES — never an escaping exception.
/// ISO §2023:14.9.27.4 GR1 makes every OPEN <i>"cause the value of the I-O status associated with file-name-1 to be
/// updated to one of the values in 9.1.13"</i>, §2023:14.9.27.4 GR25 makes an unsuccessful one leave <i>"the file … not
/// affected"</i>, and §2023:9.1.13.6 GR1 gives the residual host failure its value ('30'). §2023:9.1.15 says which
/// opens are ALLOWED — <i>"the sharing with all other mode allows concurrent access to a physical file through
/// other file connectors specifying input, I-O, or extend mode"</i> — and it puts the gate on the FILE
/// CONNECTORS and §2023:14.9.27.4 Table 19, not on the operating environment's handle.
///
/// <para><b>What goes wrong without it.</b> A sharing-active <c>OPEN EXTEND</c> that opens its append writer and THEN
/// measures the file's existing record count from a SECOND handle on the same path (<c>File.ReadLines</c> for the
/// line-sequential framing, a three-argument <c>FileStream</c> for the varying one, both requesting
/// <see cref="FileShare.Read"/>, which does not admit the Write access the connector already holds) is refused by the
/// host; because the measurement runs from <c>OpenStatement.Attempt</c> — AFTER
/// <c>FileConnector.Open</c> has returned, outside its try — the refusal leaves the run unit as an unhandled
/// <c>IOException</c> whose message names "another process" that is the program itself. The fixed-width
/// framing measures <c>FileInfo.Length</c>, takes no handle, and passes: one dispatch, three arms, one of them
/// tested.</para>
///
/// <para>So the guard is the WHOLE MATRIX, not the reported arm: every organization × framing a shared
/// <c>OPEN EXTEND</c> can take, in every spelling that makes a connector a §2023:9.1.15 participant. A shape added
/// later — a fourth framing, a fourth organization — fails here the day it is registered rather than the day a
/// user writes <c>SHARING</c> on it.</para>
/// </summary>
public sealed class SharedExtendOpenDriftTests
{
    /// <summary>How a connector comes to be opened under §2023:9.1.15 sharing. The first two carry a LOCK MODE clause,
    /// so they are record-locking participants (<c>ConnectorShare.RecordLocksSetUnder</c>, which is what
    /// <c>FileConnector.SharedPhysical</c> — the gate the EXTEND write-base seeding reads — is derived from); the
    /// third has none, sets no record locks (§2023:12.4.5.9.4 GR1b.1) and is a non-participant
    /// (<c>RecordLockingParticipationDriftTests</c>), so only its OPEN and append are asserted.
    /// (The OS share mode is NOT derived from it: that is the §2023:9.1.15 file lock, and
    /// <c>FileLockPosture</c> takes it from the arbitrated sharing MODE and the admitted connector set.)</summary>
    public enum Spelling
    {
        /// <summary>SHARING WITH ALL OTHER + LOCK MODE IS MANUAL (§2023:14.9.27.3 SR8 requires the LOCK MODE clause
        /// for the ALL spelling, which is why the corpus under-covers this band).</summary>
        AllOtherClause,

        /// <summary>A LOCK MODE clause and NO SHARING clause, with the sharing mode given by the OPEN
        /// statement's SHARING WITH ALL OTHER phrase (§2023:14.9.27.4 GR23: the phrase overrides the file control
        /// entry; the LOCK MODE clause is what §2023:14.9.27.3 SR8 requires beside an ALL phrase). The file control
        /// entry registers a null sharing mode; on its own a LOCK MODE clause is not a sharing
        /// specification, so without the phrase the connector would be NO OTHER while open for output, I-O or
        /// extend and its record locks would be ignored (§2023:9.1.15 GR1).</summary>
        LockModeAndAllOtherPhrase,

        /// <summary>No file-control clause at all; the OPEN statement itself carries the SHARING phrase
        /// (§2023:14.9.27 — <c>FileRegistry.OpenShared</c>, which registers no posture). The phrase is READ
        /// ONLY rather than ALL because §2023:14.9.27.3 SR8 admits the ALL spelling only when <i>"the LOCK MODE
        /// clause … is specified in the file control entry"</i>, which this spelling by construction has not
        /// got — an ALL phrase here would be non-conforming source, and a guard built on non-conforming source
        /// measures nothing.</summary>
        OpenPhrase,
    }

    public static TheoryData<Spelling> Spellings() =>
        new(Spelling.AllOtherClause, Spelling.LockModeAndAllOtherPhrase, Spelling.OpenPhrase);

    /// <summary>Make <paramref name="name"/> a sharing participant in <paramref name="spelling"/>'s way, then
    /// OPEN it in <paramref name="mode"/>. Returns the resulting I-O status.</summary>
    private static string ShareAndOpen(FileRegistry reg, string name, Spelling spelling, FileOpenMode mode)
    {
        switch (spelling)
        {
            case Spelling.AllOtherClause:
                reg.Sharing.RegisterSharing(name, FileSharing.AllOther, FileLockMode.Manual, multiple: false);
                break;
            case Spelling.LockModeAndAllOtherPhrase:
                reg.Sharing.RegisterSharing(name, null, FileLockMode.Manual, false);
                reg.OpenShared(name, mode, hasSharingOverride: true, FileSharing.AllOther,
                    FileRetryKind.None, 0, tape: OpenTapePhrase.None, reg.HostPathOf(name), assignDynamic: false, page: null);
                return reg.Status(name);
            case Spelling.OpenPhrase:
                // No SELECT clause: the phrase on the OPEN is what makes it a participant. READ ONLY, not ALL
                // — §2023:14.9.27.3 SR8, see the enum member.
                reg.OpenShared(name, mode, hasSharingOverride: true, FileSharing.ReadOnly,
                    FileRetryKind.None, 0, tape: OpenTapePhrase.None, reg.HostPathOf(name), assignDynamic: false, page: null);
                return reg.Status(name);
        }
        reg.OpenStatic(name, mode);
        return reg.Status(name);
    }

    // ── Sequential organization: the three framings §2023:9.1.7.2's two file types give it ────────────────────────

    /// <summary>The framings a sequential connector can carry on disk. Named, not booleans, so a fourth one
    /// cannot be added without landing in this matrix.</summary>
    public enum Framing
    {
        /// <summary>LINE SEQUENTIAL — newline-delimited records. The arm whose second handle the host refuses.</summary>
        LineSequential,

        /// <summary>Record sequential, FIXED width — uniform blocks. The arm that always passed, kept as the
        /// control that proves the matrix is measuring the difference and not the harness.</summary>
        FixedRecordSequential,

        /// <summary>Record sequential, RECORD IS VARYING — length-prefixed frames (§2023:13.18.43.4 GR2). The
        /// second arm with that second handle: it crashes through <c>RecordFraming.ReadStore</c> for the identical reason.</summary>
        VaryingRecordSequential,
    }

    public static TheoryData<Framing, Spelling> SequentialShapes()
    {
        var data = new TheoryData<Framing, Spelling>();
        foreach (var f in Enum.GetValues<Framing>())
            foreach (var s in Enum.GetValues<Spelling>())
                data.Add(f, s);
        return data;
    }

    /// <summary>The subset of <see cref="SequentialShapes"/> whose connector carries a LOCK MODE clause, so
    /// §2023:12.4.5.9.4 GR3 gives the clause its effects, so record locking is in effect and the write ordinal has an observable
    /// (<see cref="SharedExtend_WriteOrdinalContinuesTheExistingRecords"/> says why).</summary>
    public static TheoryData<Framing, Spelling> LockBearingSequentialShapes()
    {
        var data = new TheoryData<Framing, Spelling>();
        foreach (var f in Enum.GetValues<Framing>())
            foreach (var s in new[] { Spelling.AllOtherClause, Spelling.LockModeAndAllOtherPhrase })
                data.Add(f, s);
        return data;
    }

    private static void RegisterSequential(FileRegistry reg, string name, string host, Framing framing) =>
        reg.Registration.Register(name, host, recordWidth: 4, lineSequential: framing == Framing.LineSequential,
            optional: false,
            varyMin: framing == Framing.VaryingRecordSequential ? 3 : -1,
            varyMax: framing == Framing.VaryingRecordSequential ? 8 : -1);

    /// <summary>⛔ THE REGRESSION. Every (framing × sharing spelling) opens EXTEND over a seeded file, appends,
    /// and reads both records back — no exception, a success-family status at every step (§2023:9.1.13.2), and the
    /// appended record following the existing one (§2023:14.9.51.4 GR18: <i>"the first record written after the
    /// execution of the OPEN statement with the EXTEND phrase is the successor of the last record in the
    /// physical file"</i>).</summary>
    [Theory]
    [MemberData(nameof(SequentialShapes))]
    public void SharedExtend_OpensAndAppends_ForEverySequentialFraming(Framing framing, Spelling spelling)
    {
        string host = FileHarness.Tmp($"seq-{framing}-{spelling}");
        try
        {
            var reg = new FileRegistry();
            RegisterSequential(reg, "F", host, framing);
            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("AAAA"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            // The statement whose measurement handle the host refuses.
            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Extend));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("BBBB"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            var back = new FileRegistry();
            RegisterSequential(back, "R", host, framing);
            back.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal(FileStatusCode.Success,
                back.ReadShared("R", false, FileRecordLock.None, false, false, FileRetryKind.None, 0, out string a));
            Assert.Equal(FileStatusCode.Success,
                back.ReadShared("R", false, FileRecordLock.None, false, false, FileRetryKind.None, 0, out string b));
            Assert.Equal("AAAA", a);
            Assert.Equal("BBBB", b);
            back.Close("R");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The VALUE the seeding exists for, not merely its survival: §2023:9.1.16 makes a sequential record's
    /// lock identity its ordinal in the physical file, and §2023:14.9.51.4 GR19 fixes the base at <i>"the records
    /// present in the physical file when it was opened"</i>. One record exists, so the record the EXTEND session
    /// writes WITH LOCK is ordinal <b>2</b> — measured through a sibling connector's view of the lock table, the
    /// only thing that can tell 2 from 1.
    /// <para>A green here with a broken seed is impossible in the direction that matters: a base of 0 would lock
    /// ordinal 1, which the assertions below reject explicitly rather than by omission.</para>
    /// <para>⛔ ONLY THE TWO LOCK-MODE-BEARING SPELLINGS APPEAR, and the omission is a fact about the standard
    /// rather than a convenience: §2023:12.4.5.9.4 GR1b.2 makes a connector with no LOCK MODE clause take the implementor
    /// default, which for Wise Owl COBOL is no record locking, so a <see cref="Spelling.OpenPhrase"/> connector sets
    /// no lock and its write ordinal has no observable at all. Asserting over it would assert the absence of a
    /// lock that the standard never asked for. Its OPEN and its append are still covered, by
    /// <see cref="SharedExtend_OpensAndAppends_ForEverySequentialFraming"/>.</para></summary>
    [Theory]
    [MemberData(nameof(LockBearingSequentialShapes))]
    public void SharedExtend_WriteOrdinalContinuesTheExistingRecords(Framing framing, Spelling spelling)
    {
        string host = FileHarness.Tmp($"ord-{framing}-{spelling}");
        try
        {
            var reg = new FileRegistry();
            RegisterSequential(reg, "W", host, framing);
            RegisterSequential(reg, "O", host, framing);   // the sibling that OBSERVES the lock; never opened
            reg.Sharing.RegisterSharing("O", FileSharing.AllOther, FileLockMode.Manual, multiple: false);

            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "W", spelling, FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("W", TransferRecord.Undivided("AAAA"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("W");

            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "W", spelling, FileOpenMode.Extend));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("W", TransferRecord.Undivided("BBBB"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));
            Assert.True(reg.IsLockedByOther("O", "2"),
                "§2023:14.9.51.4 GR19 — the record appended by a shared EXTEND is the successor of the records "
                + "present when the file was opened, so its ordinal is 2. The write-ordinal base was not seeded.");
            Assert.False(reg.IsLockedByOther("O", "1"),
                "Ordinal 1 is the record that already existed; locking it means the base was 0.");
            reg.Close("W");
        }
        finally { FileHarness.TryDelete(host); }
    }

    // ── The keyed organizations: no write-ordinal base, but the same OPEN contract ───────────────────────────

    /// <summary>RELATIVE and INDEXED reach the same shared <c>OPEN EXTEND</c> (§2023:14.9.27.3 SR2 admits it for any
    /// organization at sequential access; Table 20 lists WRITE under the extend column for all three). They keep
    /// their records in the keyed store engine's paged store, whose pages travel only through the connector's own
    /// handle. Its whole-file load and persist, the old store's, were the other two share-mode-assuming
    /// opens in the subsystem (an implicit <see cref="FileShare.Read"/> and an implicit <see cref="FileShare.None"/>, the
    /// stricter form of the same defect) and are gone with the whole-store model. They belong here all
    /// the same: the matrix has to fail when a LATER change makes a keyed store overlap a held handle, not only when the
    /// reported arm regresses.</summary>
    [Theory]
    [MemberData(nameof(Spellings))]
    public void SharedExtend_OpensAndAppends_ForTheRelativeOrganization(Spelling spelling)
    {
        string host = FileHarness.Tmp($"rel-{spelling}");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.RegisterRelative("F", host, 4, optional: false, accessMode: 0, relativeKeyDigits: 4, -1, -1);
            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("AAAA"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Extend));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("BBBB"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            var back = new FileRegistry();
            back.Registration.RegisterRelative("R", host, 4, false, FileAccessMode.Sequential, 4, -1, -1);
            back.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal(FileStatusCode.Success, back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string a));
            Assert.Equal(FileStatusCode.Success, back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string b));
            Assert.Equal("AAAA", a);
            Assert.Equal("BBBB", b);
            back.Close("R");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <inheritdoc cref="SharedExtend_OpensAndAppends_ForTheRelativeOrganization"/>
    [Theory]
    [MemberData(nameof(Spellings))]
    public void SharedExtend_OpensAndAppends_ForTheIndexedOrganization(Spelling spelling)
    {
        string host = FileHarness.Tmp($"idx-{spelling}");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.RegisterIndexed("F", host, 7, optional: false, accessMode: 0, primeKey: [new(0, 4)], -1, -1);
            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Output));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("K002AAA"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            // §2023:14.9.51.4 GR38 — under extend the first released record's prime key must exceed the highest key
            // present, so K006 is the conforming append over K002.
            Assert.Equal(FileStatusCode.Success, ShareAndOpen(reg, "F", spelling, FileOpenMode.Extend));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("F", TransferRecord.Undivided("K006BBB"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            reg.Close("F");

            var back = new FileRegistry();
            back.Registration.RegisterIndexed("R", host, 7, false, FileAccessMode.Sequential, [new(0, 4)], -1, -1);
            back.OpenStatic("R", FileOpenMode.Input);
            Assert.Equal(FileStatusCode.Success, back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string a));
            Assert.Equal(FileStatusCode.Success, back.ReadShared("R", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string b));
            Assert.Equal("K002AAA", a);
            Assert.Equal("K006BBB", b);
            back.Close("R");
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>The runtime half of the same invariant, measured rather than read off the source: a connector
    /// whose SELECT declares neither clause seeds no write base, and one that declares a clause seeds it —
    /// <b>on the very first OPEN after the registration</b>, which is the ordering the fact above pins in the
    /// text. (The OS share posture is a different question and is measured by
    /// <c>FileLockPostureDriftTests</c>.)</summary>
    [Fact]
    public void ParticipationTakesEffectOnTheFirstOpenAfterRegistration()
    {
        string host = FileHarness.Tmp("posture");
        try
        {
            var reg = new FileRegistry();
            reg.Registration.Register("P", host, 4, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
            reg.OpenStatic("P", FileOpenMode.Output);
            Assert.Equal(FileStatusCode.Success, reg.Status("P"));
            reg.Close("P");

            // The clause arrives, then the very next OPEN must already carry the posture: a shared EXTEND seeds
            // its base, so a WITH LOCK write locks ordinal 1 over the empty file this connector just created.
            reg.Sharing.RegisterSharing("P", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.Registration.Register("Q", host, 4, false, false, -1, -1);
            reg.Sharing.RegisterSharing("Q", FileSharing.AllOther, FileLockMode.Manual, multiple: false);
            reg.OpenStatic("P", FileOpenMode.Extend);
            Assert.Equal(FileStatusCode.Success, reg.Status("P"));
            Assert.Equal(FileStatusCode.Success,
                reg.WriteShared("P", TransferRecord.Undivided("AAAA"), -1, FileRecordLock.WithLock, FileRetryKind.None, 0, page: null));
            Assert.True(reg.IsLockedByOther("Q", "1"),
                "The connector was a §2023:9.1.15 participant before this OPEN, so the OPEN had to seed its write "
                + "base; an unseeded base (−1) leaves LastWrittenRecordId empty and nothing is locked.");
            reg.Close("P");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
