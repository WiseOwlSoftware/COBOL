// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>OPEN OUTPUT of a relative or indexed file under commit control while other run units use the file. Table 19 (§2023:14.9.27.4 GR4) admits them beside an OUTPUT with SHARING WITH ALL OTHER; until the
/// COMMIT they have the file as it was (§2023:9.1.18.1), and a ROLLBACK gives the file back as it was at the last COMMIT (§2023:14.9.36.4 GR3). What the others write meanwhile is theirs, whatever becomes of the
/// transaction.</summary>
public sealed class KeyedReplacementTests : CommitRollbackRuntimeHarness
{
    private static void On(FileOrg org, bool seeded, Action<string> body)
    {
        string host = Path.Combine(Path.GetTempPath(), $"replacement-{Guid.NewGuid():N}.dat");
        try
        {
            if (seeded) Seed(host, org);
            body(host);
        }
        finally
        {
            try { File.Delete(host); }
            catch (IOException) { }
        }
    }

    /// <summary>What a run unit reads of records 1 to 9 when the file has <paramref name="records"/>.</summary>
    private static string?[] Records(params (int Number, string Tail)[] records)
    {
        var all = new string?[10];
        foreach (var (number, tail) in records) all[number] = Rec(number, tail);
        return all;
    }

    private static FileRegistry Replacing(string host, FileOrg org) => Open(host, org, commit: true, FileOpenMode.Output);

    private static FileRegistry Other(string host, FileOrg org, bool commit = false) => Open(host, org, commit, name: "B");

    /// <summary>The run unit is gone as a killed one is: its liveness byte is free, and nothing of its transaction is settled.</summary>
    private static void Die(FileRegistry registry)
    {
        foreach (var connector in registry.Connectors.Values.OfType<KeyedConnector>()) connector.ReleaseLivenessForWitness();
    }

    /// <summary>A file with five records. The transaction gives it record 2 and 3; the other run unit adds 8, rewrites 3 and deletes 4. It sees the file as it was, with its own changes, until the transaction ends.
    /// After the COMMIT the file has what the transaction wrote, and 8; after the ROLLBACK, or the death of the run unit, it has the old records, with the other's changes.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, "commit")]
    [InlineData(FileOrg.Relative, "rollback")]
    [InlineData(FileOrg.Relative, "death")]
    [InlineData(FileOrg.Indexed, "commit")]
    [InlineData(FileOrg.Indexed, "rollback")]
    [InlineData(FileOrg.Indexed, "death")]
    public void What_another_run_unit_writes_beside_the_new_content_stays(FileOrg org, string ending) => On(org, seeded: true, host =>
    {
        var own = Replacing(host, org);
        var other = Other(host, org);
        Assert.Equal("00", Write(own, org, 2, "N002"));
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        Assert.Equal("00", Rewrite(other, org, 3, "B003", "B"));
        Assert.Equal("00", Write(own, org, 3, "N003"));
        Assert.Equal("00", Delete(other, org, 4, "B"));
        Assert.Equal("00", Read(other, org, 2, out string second, name: "B"));
        Assert.Equal(Rec(2, "A002"), second);
        Assert.Equal("00", Read(other, org, 3, out string third, name: "B"));
        Assert.Equal(Rec(3, "B003"), third);
        if (ending == "commit") Assert.Null(own.Transactions.Commit());
        else if (ending == "rollback") Assert.Null(own.Transactions.Rollback());
        else Die(own);
        var expected = ending == "commit" ? Records((2, "N002"), (3, "N003"), (8, "B008")) : Records((1, "A001"), (2, "A002"), (3, "B003"), (5, "A005"), (8, "B008"));
        for (int n = 1; n <= 9; n++)
        {
            string status = Read(other, org, n, out string record, name: "B");
            Assert.Equal(expected[n] is null ? "23" : "00", status);
            if (expected[n] is { } there) Assert.Equal(there, record);
        }
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(expected, Settled(host, org));
    });

    /// <summary>§2023:14.9.51.4 GR33 and GR42: a record number or prime key that is there is the invalid key condition '22', for a record of the transaction and for one of the other run unit alike, in both
    /// directions.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_key_that_is_in_the_new_content_is_a_duplicate_for_both(FileOrg org) => On(org, seeded: true, host =>
    {
        var own = Replacing(host, org);
        var other = Other(host, org);
        Assert.Equal("00", Write(own, org, 7, "N007"));
        Assert.Equal("22", Write(other, org, 7, "B007", "B"));
        Assert.Equal("23", Read(other, org, 7, out _, name: "B"));   // the record of the transaction is not in the file before the COMMIT
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        Assert.Equal("22", Write(own, org, 8, "N008"));
        Assert.Equal("22", Write(other, org, 1, "B001", "B"));
        Assert.Null(own.Transactions.Commit());
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(Records((7, "N007"), (8, "B008")), Settled(host, org));
    });

    /// <summary>§2023:14.9.51.4 GR29a: a record released in the extend mode has a number above <i>"the highest relative record number existing in the physical file"</i>. Beside an uncommitted OPEN OUTPUT the file
    /// has the records of both contents: the number is above those of either, so the WRITE is successful and the record has one number whether the transaction is committed or not.</summary>
    [Theory]
    [InlineData(7, true)]
    [InlineData(7, false)]
    [InlineData(2, true)]
    [InlineData(2, false)]
    public void An_extend_beside_the_new_content_takes_a_number_above_both(int written, bool commits) => On(FileOrg.Relative, seeded: true, host =>
    {
        var own = Replacing(host, FileOrg.Relative);
        Assert.Equal("00", Write(own, FileOrg.Relative, written, "N007"));
        var other = new FileRegistry();
        other.Registration.RegisterRelative("B", host, recordWidth: 8, optional: false, accessMode: FileAccessMode.Sequential, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
        other.Sharing.RegisterSharing("B", FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
        other.OpenStatic("B", FileOpenMode.Extend);
        Assert.Equal("00", other.Status("B"));
        int next = Math.Max(written, 5) + 1;
        Assert.Equal("00", other.WriteShared("B", TransferRecord.Undivided(Rec(next, "B000")), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        Assert.Null(commits ? own.Transactions.Commit() : own.Transactions.Rollback());
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(commits ? Records((written, "N007"), (next, "B000")) : Records((1, "A001"), (2, "A002"), (3, "A003"), (4, "A004"), (5, "A005"), (next, "B000")), Settled(host, FileOrg.Relative));
    });

    /// <summary>An alternate key without DUPLICATES is unique in the file, and after the COMMIT the file has the records of both.</summary>
    [Fact]
    public void An_alternate_key_that_is_in_the_new_content_is_a_duplicate_for_both() => On(FileOrg.Indexed, seeded: true, host =>
    {
        var own = Replacing(host, FileOrg.Indexed);
        var other = Other(host, FileOrg.Indexed);
        Assert.Equal("00", Write(own, FileOrg.Indexed, 7, "N007"));
        Assert.Equal("22", Write(other, FileOrg.Indexed, 8, "N007", "B"));
        Assert.Equal("00", Write(other, FileOrg.Indexed, 8, "B008", "B"));
        Assert.Equal("22", Write(own, FileOrg.Indexed, 9, "B008"));
        Assert.Equal("00", Write(own, FileOrg.Indexed, 9, "A001"));   // record 1 of the old file is not in the new content
        Assert.Null(own.Transactions.Commit());
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(Records((7, "N007"), (8, "B008"), (9, "A001")), Settled(host, FileOrg.Indexed));
    });

    /// <summary>The transaction opens its new content I-O and changes the record that the other run unit has added: from then on the transaction holds it, and the other's READ and REWRITE are '51' (§2023:9.1.16,
    /// DOC-A.1-152). The ROLLBACK gives the record back as the other wrote it.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, true)]
    [InlineData(FileOrg.Indexed, false)]
    public void A_record_of_another_run_unit_that_the_transaction_changes_is_held(FileOrg org, bool commits) => On(org, seeded: true, host =>
    {
        var own = Replacing(host, org);
        var other = Other(host, org);
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        own.Close("F");
        own.OpenStatic("F", FileOpenMode.IO);
        Assert.Equal("00", own.Status("F"));
        Assert.Equal("23", Read(own, org, 1, out _));
        Assert.Equal("00", Rewrite(own, org, 8, "N008"));
        Assert.Equal("51", Read(other, org, 8, out _, name: "B"));
        Assert.Equal("51", Rewrite(other, org, 8, "C008", "B"));
        Assert.Null(commits ? own.Transactions.Commit() : own.Transactions.Rollback());
        Assert.Equal("00", Read(other, org, 8, out string record, name: "B"));
        Assert.Equal(Rec(8, commits ? "N008" : "B008"), record);
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(commits ? Records((8, "N008")) : Records((1, "A001"), (2, "A002"), (3, "A003"), (4, "A004"), (5, "A005"), (8, "B008")), Settled(host, org));
    });

    /// <summary>The other run unit's own transaction goes across the COMMIT of the new content: what it added is its own to commit or to take back, and the old records that it changed are gone.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, true)]
    [InlineData(FileOrg.Indexed, false)]
    public void Another_transaction_goes_on_across_the_commit(FileOrg org, bool commits) => On(org, seeded: true, host =>
    {
        var own = Replacing(host, org);
        var other = Other(host, org, commit: true);
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        Assert.Equal("00", Rewrite(other, org, 1, "B001", "B"));
        Assert.Equal("00", Write(own, org, 2, "N002"));
        Assert.Null(own.Transactions.Commit());
        Assert.Equal("23", Read(other, org, 1, out _, name: "B"));
        Assert.Null(commits ? other.Transactions.Commit() : other.Transactions.Rollback());
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(commits ? Records((2, "N002"), (8, "B008")) : Records((2, "N002")), Settled(host, org));
    });

    /// <summary>A second OPEN OUTPUT in the transaction creates the file once more (§2023:14.9.27.4 GR18): what the transaction wrote after the first is gone.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_last_open_output_of_the_transaction_counts(FileOrg org) => On(org, seeded: true, host =>
    {
        var own = Replacing(host, org);
        Assert.Equal("00", Write(own, org, 6, "N006"));
        own.Close("F");
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("00", own.Status("F"));
        Assert.Equal("00", Write(own, org, 7, "N007"));
        Assert.Null(own.Transactions.Commit());
        own.CloseAll();
        Assert.Equal(Records((7, "N007")), Settled(host, org));
    });

    /// <summary>Nobody is beside the OPEN OUTPUT itself: another run unit that has the file open, or keeps it after its CLOSE until its COMMIT, refuses it with '61' (§2023:9.1.13.9 GR1), and the file is not affected
    /// (§2023:14.9.27.4 GR25).</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void An_open_output_beside_another_transaction_is_refused(FileOrg org) => On(org, seeded: true, host =>
    {
        var other = Other(host, org, commit: true);
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        var own = new FileRegistry();
        Declare(own, host, org, commit: true);
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("61", own.Status("F"));
        other.Close("B");
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("61", own.Status("F"));
        Assert.Null(other.Transactions.Commit());
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("00", own.Status("F"));
        Assert.Null(own.Transactions.Rollback());
        own.CloseAll();
        other.CloseAll();
        Assert.Equal(Records((1, "A001"), (2, "A002"), (3, "A003"), (4, "A004"), (5, "A005"), (8, "B008")), Settled(host, org));
    });

    /// <summary>A file that the OPEN OUTPUT of the transaction creates is gone after a ROLLBACK, unless another run unit has written a record to it, which stays; after the COMMIT it has the records of
    /// both.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true, false)]
    [InlineData(FileOrg.Relative, true, true)]
    [InlineData(FileOrg.Relative, false, false)]
    [InlineData(FileOrg.Relative, false, true)]
    [InlineData(FileOrg.Indexed, true, false)]
    [InlineData(FileOrg.Indexed, true, true)]
    [InlineData(FileOrg.Indexed, false, false)]
    [InlineData(FileOrg.Indexed, false, true)]
    public void A_file_that_the_transaction_creates(FileOrg org, bool commits, bool othersWrite) => On(org, seeded: false, host =>
    {
        var own = Replacing(host, org);
        Assert.Equal("00", Write(own, org, 2, "N002"));
        if (othersWrite)
        {
            var other = Other(host, org);
            Assert.Equal("51", Read(other, org, 2, out _, name: "B"));
            Assert.Equal("00", Write(other, org, 8, "B008", "B"));
            other.CloseAll();
        }
        Assert.Null(commits ? own.Transactions.Commit() : own.Transactions.Rollback());
        own.CloseAll();
        if (!commits && !othersWrite)
        {
            Assert.False(File.Exists(host));
            return;
        }
        Assert.Equal(!commits ? Records((8, "B008")) : othersWrite ? Records((2, "N002"), (8, "B008")) : Records((2, "N002")), Settled(host, org));
    });

    /// <summary>A DELETE FILE and an OPEN OUTPUT in one transaction: the COMMIT leaves the new file, the ROLLBACK the old one.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, true)]
    [InlineData(FileOrg.Indexed, false)]
    public void A_deleted_file_that_the_transaction_creates_again(FileOrg org, bool commits) => On(org, seeded: true, host =>
    {
        var own = new FileRegistry();
        Declare(own, host, org, commit: true);
        Assert.Equal("00", own.DeleteFile("F"));
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("00", own.Status("F"));
        Assert.Equal("00", Write(own, org, 2, "N002"));
        Assert.Null(commits ? own.Transactions.Commit() : own.Transactions.Rollback());
        own.CloseAll();
        Assert.Equal(commits ? Records((2, "N002")) : Seeded(), Settled(host, org));
    });

    // ── A file that the transaction created ──

    public static TheoryData<FileOrg, string, bool> Creations()
    {
        var all = new TheoryData<FileOrg, string, bool>();
        foreach (var org in KeyedOrgs)
            foreach (string ending in new[] { "commit", "rollback", "death" })
                foreach (bool isOneRunUnit in new[] { false, true })
                    if (!(isOneRunUnit && ending == "death")) all.Add(org, ending, isOneRunUnit);
        return all;
    }

    private static string? ReadNext(FileRegistry registry, string name, bool ignoringLock = false)
    {
        string status = registry.ReadShared(name, previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock, FileRetryKind.None, 0, out string record);
        return status == "00" ? record : status;
    }

    /// <summary>A file that the transaction creates has one content, whose records it holds as it holds one that it adds to any file: '51' for the READ of any other connector, of the run unit or of
    /// another, until the COMMIT (§2023:14.9.30.4 GR9, DOC-A.1-152), and there with IGNORING LOCK. What the other writes meanwhile stays, whatever becomes of the transaction.</summary>
    [Theory]
    [MemberData(nameof(Creations))]
    public void The_records_of_a_file_that_the_transaction_creates_are_held(FileOrg org, string ending, bool isOneRunUnit) => On(org, seeded: false, host =>
    {
        var own = Replacing(host, org);
        FileRegistry other;
        if (isOneRunUnit) Declare(other = own, host, org, commit: false, name: "B");
        else Declare(other = new(), host, org, commit: false, name: "B");
        Assert.Equal("00", Write(own, org, 2, "N002"));
        Assert.Equal("00", Write(own, org, 3, "N003"));
        if (isOneRunUnit)
        {
            own.Close("F");   // Table 19 has no other OPEN beside this run unit's own OUTPUT
            own.OpenStatic("F", FileOpenMode.IO);
        }
        other.OpenStatic("B", FileOpenMode.IO);
        Assert.Equal("00", other.Status("B"));
        Assert.Equal("51", ReadNext(other, "B"));
        Assert.Equal(Rec(2, "N002"), ReadNext(other, "B", ignoringLock: true));
        Assert.Equal("51", Read(other, org, 2, out _, name: "B"));
        Assert.Equal("00", Read(other, org, 3, out string held, ignoringLock: true, name: "B"));
        Assert.Equal(Rec(3, "N003"), held);
        Assert.Equal("23", Read(other, org, 4, out _, name: "B"));
        Assert.Equal("51", Rewrite(other, org, 2, "B002", "B"));
        Assert.Equal("51", Delete(other, org, 3, "B"));
        Assert.Equal("22", Write(other, org, 2, "B002", "B"));
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        Assert.Equal("00", Write(other, org, 9, "B009", "B"));
        Assert.Equal("00", Rewrite(other, org, 8, "C008", "B"));
        Assert.Equal("00", Delete(other, org, 9, "B"));
        Assert.Equal("00", Read(other, org, 8, out string theirs, name: "B"));
        Assert.Equal(Rec(8, "C008"), theirs);
        if (ending == "commit") Assert.Null(own.Transactions.Commit());
        else if (ending == "rollback") Assert.Null(own.Transactions.Rollback());
        else Die(own);
        var expected = ending == "commit" ? Records((2, "N002"), (3, "N003"), (8, "C008")) : Records((8, "C008"));
        for (int n = 1; n <= 9; n++)
        {
            string status = Read(other, org, n, out string record, name: "B");
            Assert.Equal(expected[n] is null ? "23" : "00", status);
            if (expected[n] is { } there) Assert.Equal(there, record);
        }
        other.CloseAll();
        own.CloseAll();
        Assert.Equal(expected, Settled(host, org));
    });

    /// <summary>A second OPEN OUTPUT in the transaction that created the file: still nobody has anything else to see.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_records_of_a_created_file_that_is_opened_output_again_are_held(FileOrg org) => On(org, seeded: false, host =>
    {
        var own = Replacing(host, org);
        Assert.Equal("00", Write(own, org, 2, "N002"));
        own.Close("F");
        own.OpenStatic("F", FileOpenMode.Output);
        Assert.Equal("00", Write(own, org, 3, "N003"));
        var other = Other(host, org);
        Assert.Equal("23", Read(other, org, 2, out _, name: "B"));
        Assert.Equal("51", Read(other, org, 3, out _, name: "B"));
        Assert.Null(own.Transactions.Commit());
        Assert.Equal("00", Read(other, org, 3, out _, name: "B"));
        other.CloseAll();
        own.CloseAll();
    });

    /// <summary>A READ with a RETRY phrase (§2023:14.9.30.4 GR9) waits for a record of a created file, and has it when the COMMIT comes meanwhile.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_read_that_waits_for_a_record_of_a_created_file_has_it_after_the_commit(FileOrg org) => On(org, seeded: false, host =>
    {
        var own = Replacing(host, org);
        Assert.Equal("00", Write(own, org, 2, "N002"));
        var other = Other(host, org);
        int pauses = 0;
        RetryDiscipline.PauseObserver.Value = _ =>
        {
            if (++pauses == 2) Assert.Null(own.Transactions.Commit());
        };
        try
        {
            Position(other, org, 2, "B");
            Assert.Equal("00", other.ReadKeyedShared("B", keyIndex: -1, TransferRecord.Undivided(Rec(2, "    ")), FileRecordLock.None, ignoringLock: false, FileRetryKind.Times, 5, out string record));
            Assert.Equal((Rec(2, "N002"), 2), (record, pauses));
        }
        finally { RetryDiscipline.PauseObserver.Value = null; }
        other.CloseAll();
        own.CloseAll();
    });

    // ── Other fixed attributes ──

    /// <summary>The same file with records of twelve characters, and for an indexed file with its keys at other places.</summary>
    private static void DeclareWider(FileRegistry registry, string host, FileOrg org, bool commit, string name)
    {
        if (org is FileOrg.Relative)
            registry.Registration.RegisterRelative(name, host, recordWidth: 12, optional: false, accessMode: FileAccessMode.Dynamic, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
        else
        {
            registry.Registration.RegisterIndexed(name, host, recordWidth: 12, optional: false, accessMode: FileAccessMode.Dynamic, primeKey: [new(4, 4)], varyMin: -1, varyMax: -1);
            registry.Registration.AddAlternateKey(name, [new(8, 4)], duplicates: false);
        }
        registry.Sharing.RegisterSharing(name, FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
        if (commit) registry.Transactions.RegisterCommitControl(name);
    }

    private static string StatusOfOpen(FileRegistry registry, string name, FileOpenMode mode)
    {
        registry.OpenStatic(name, mode);
        string status = registry.Status(name);
        if (registry.Connectors[name].Modes.IsOpen) registry.Close(name);
        return status;
    }

    /// <summary>§2023:14.9.27.4 GR18 lets OPEN OUTPUT give the file other fixed attributes. Before the transaction ends nobody else can use the file, whatever his description (GR10, '39'); the transaction itself opens it with
    /// the new one. After the COMMIT the file has the new attributes, after the ROLLBACK or the death of the run unit the old ones and its records.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, "commit")]
    [InlineData(FileOrg.Relative, "rollback")]
    [InlineData(FileOrg.Relative, "death")]
    [InlineData(FileOrg.Indexed, "commit")]
    [InlineData(FileOrg.Indexed, "rollback")]
    [InlineData(FileOrg.Indexed, "death")]
    public void New_content_with_other_attributes(FileOrg org, string ending) => On(org, seeded: true, host =>
    {
        var own = new FileRegistry();
        Declare(own, host, org, commit: true);
        DeclareWider(own, host, org, commit: true, "W");
        own.OpenStatic("W", FileOpenMode.Output);
        Assert.Equal("00", own.Status("W"));
        own.Close("W");
        Assert.Equal("39", StatusOfOpen(own, "F", FileOpenMode.IO));
        Assert.Equal("00", StatusOfOpen(own, "W", FileOpenMode.IO));
        var other = new FileRegistry();
        Declare(other, host, org, commit: false, name: "B");
        DeclareWider(other, host, org, commit: false, "V");
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO })
        {
            Assert.Equal("39", StatusOfOpen(other, "B", mode));
            Assert.Equal("39", StatusOfOpen(other, "V", mode));
        }
        if (ending == "commit") Assert.Null(own.Transactions.Commit());
        else if (ending == "rollback") Assert.Null(own.Transactions.Rollback());
        else Die(own);
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO })
        {
            Assert.Equal(ending == "commit" ? "00" : "39", StatusOfOpen(other, "V", mode));
            Assert.Equal(ending == "commit" ? "39" : "00", StatusOfOpen(other, "B", mode));
        }
        other.CloseAll();
        own.CloseAll();
        if (ending != "commit") Assert.Equal(Seeded(), Settled(host, org));
    });

    /// <summary>The COMMIT of a content with other attributes is one record of the file's statement log. Whoever opens the file beside the connector that is still open, when no meta page tells of it yet, finds the
    /// new attributes.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_attributes_are_the_new_ones_from_the_commit_on(FileOrg org) => On(org, seeded: true, host =>
    {
        var own = new FileRegistry();
        DeclareWider(own, host, org, commit: true, "W");
        own.OpenStatic("W", FileOpenMode.Output);
        Assert.Equal("00", own.Status("W"));
        Assert.Null(own.Transactions.Commit());
        var other = new FileRegistry();
        Declare(other, host, org, commit: false, name: "B");
        DeclareWider(other, host, org, commit: false, "V");
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO })
        {
            Assert.Equal("39", StatusOfOpen(other, "B", mode));
            Assert.Equal("00", StatusOfOpen(other, "V", mode));
        }
        own.CloseAll();
        other.CloseAll();
    });

    /// <summary>A run unit was killed and left changes of an indexed file in the log, whose keys the program that makes the file anew with others does not know. Its transaction goes on for as long as it likes all
    /// the same: the store makes its checkpoints, so the log does not grow with what is written. The ROLLBACK gives back the file with what the killed one did, for it has the changes still.</summary>
    [Theory]
    [InlineData("commit")]
    [InlineData("rollback")]
    public void New_content_over_what_a_killed_run_unit_left_has_its_checkpoints(string ending) => On(FileOrg.Indexed, seeded: true, host => On(FileOrg.Indexed, seeded: false, left =>
    {
        var killed = Other(host, FileOrg.Indexed);
        Assert.Equal("00", Write(killed, FileOrg.Indexed, 8, "B008", "B"));
        File.WriteAllBytes(left, CompilationInputs.ReadShared(host));
        killed.CloseAll();
        const int Width = 20_000;
        var own = new FileRegistry();
        own.Registration.RegisterIndexed("L", left, recordWidth: Width, optional: false, accessMode: FileAccessMode.Dynamic, primeKey: [new(4, 4)], varyMin: -1, varyMax: -1);
        own.Transactions.RegisterCommitControl("L");
        own.OpenStatic("L", FileOpenMode.Output);
        Assert.Equal("00", own.Status("L"));
        var store = ((KeyedConnector)own.Connectors["L"]).TransactionStore!;
        ulong atFirst = store.File!.Meta.Generation;
        for (int n = 1; n <= 1_000; n++)   // 20 MB, and a log of 4 MiB makes a checkpoint due
            Assert.Equal("00", own.WriteShared("L", TransferRecord.Undivided($"L   {n:0000}".PadRight(Width)), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        Assert.True(store.File.Meta.Generation > atFirst, "no checkpoint was made");
        Assert.Null(ending == "commit" ? own.Transactions.Commit() : own.Transactions.Rollback());
        own.CloseAll();
        if (ending == "rollback")
        {
            Assert.Equal(Records((1, "A001"), (2, "A002"), (3, "A003"), (4, "A004"), (5, "A005"), (8, "B008")), Settled(left, FileOrg.Indexed));
            return;
        }
        var after = new FileRegistry();
        Declare(after, left, FileOrg.Indexed, commit: false);
        Assert.Equal("39", StatusOfOpen(after, "F", FileOpenMode.Input));
    }));

    /// <summary>What the removal of a created file asks (<see cref="PagedFile.HasNoRecords"/>), of the file as a killed run unit leaves it: a record that only the statement log has is a record, one of the
    /// transaction's new content is none.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_record_that_only_the_log_has_keeps_a_created_file(FileOrg org) => On(org, seeded: false, host =>
    {
        bool HasNoRecords()
        {
            using var file = HostFile.OpenAuxiliary(host, FileMode.Open, FileAccess.Read);
            return PagedFile.HasNoRecords(new HandlePageMedium(file.SafeFileHandle));
        }
        var own = Replacing(host, org);
        Assert.Equal("00", Write(own, org, 2, "N002"));
        var other = Other(host, org);
        Assert.True(HasNoRecords());
        Assert.Equal("00", Write(other, org, 8, "B008", "B"));
        Assert.False(HasNoRecords());
        Assert.Null(own.Transactions.Commit());
        other.CloseAll();
        own.CloseAll();
    });

    /// <summary>§2023:9.1.18.5, §2023:14.9.36.4 GR3: a run unit dies in the OPEN OUTPUT that creates a file, when the file has room and no page yet. Nobody committed the file, so the next program finds none.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_file_whose_creation_died_before_its_first_page_is_removed(FileOrg org)
    {
        string directory = ScratchDirectory.Create("created-"), host = Path.Combine(directory, "F.dat");
        try
        {
            var medium = new FaultHostMedium();
            var own = new FileRegistry { Medium = medium };
            Declare(own, host, org, commit: true);
            PageMediumObserver.Value = inner =>
            {
                var dying = new DyingPageMedium(inner);
                return new RefusingPageMedium(dying, write: _ =>
                {
                    medium.Kill();
                    dying.DieAfter = 0;   // this page and all that come after it
                    return null;
                });
            };
            try { own.OpenStatic("F", FileOpenMode.Output); }
            catch (FaultHostMedium.Death) { }
            finally { PageMediumObserver.Value = null; }
            try { own.CloseAll(); }   // the handles of the dead process
            catch (FaultHostMedium.Death) { }
            var left = new FileInfo(host);
            Assert.True(left.Exists && left.Length > 0, "the run unit did not die between the room and the first page");

            var next = new FileRegistry();
            Declare(next, host, org, commit: false);
            Assert.Equal("35", StatusOfOpen(next, "F", FileOpenMode.Input));
            Assert.Empty(Directory.EnumerateFiles(directory));
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}
