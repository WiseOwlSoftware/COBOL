// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The protocol between run units under APPLY COMMIT (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.10) on a relative and an indexed file: what a run unit that opens
/// a second file connector on its file may do to the transactions of the others, and to its own. Each run unit is a registry. The expected values are those of §2023:14.9.7.4 GR3
/// (<i>"The execution of the COMMIT statement permanently applies any changes made to the files"</i>), §2023:9.1.18.5 (only the changes of a run unit that ended abnormally are rolled
/// back) and §2023:9.1.16.</summary>
[Trait("Host", "ReFS")]
public sealed class RunUnitProtocolKeyedTests : CommitRollbackRuntimeHarness
{
    /// <summary>Rule 1: another run unit's committed changes stand when a run unit that already holds the file opens it again, by a second connector or by a re-OPEN.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void An_open_of_a_file_the_run_unit_holds_leaves_the_changes_others_committed(FileOrg org, bool reopen)
    {
        string host = Tmp($"rup-stale-{org}-{reopen}");
        try
        {
            Seed(host, org);
            var a = Open(host, org, commit: true);
            var b = Open(host, org, commit: true);
            Assert.Equal("00", Rewrite(b, org, 2, "B002"));
            Assert.Equal("00", Read(a, org, 1, out _));      // a's store knows b's transaction as a live one
            Assert.Null(b.Transactions.Commit());
            Assert.Equal("00", Write(b, org, 6, "B006"));    // the pages the first transaction gave back are used again
            Assert.Null(b.Transactions.Commit());
            if (reopen)
            {
                a.Close("F");
                a.OpenStatic("F", FileOpenMode.IO);
                Assert.Equal("00", a.Status("F"));
            }
            else
            {
                Declare(a, host, org, commit: false, name: "G");
                a.OpenStatic("G", FileOpenMode.IO);
                Assert.Equal("00", a.Status("G"));
            }
            Assert.Equal("00", Read(a, org, 2, out var two));
            Assert.Equal(Rec(2, "B002"), two);
            Assert.Null(a.Transactions.Commit());
            a.CloseAll();
            b.CloseAll();
            var expected = Seeded();
            expected[2] = Rec(2, "B002");
            expected[6] = Rec(6, "B006");
            Assert.Equal(expected, Settled(host, org));
        }
        finally { TryDelete(host); }
    }

    /// <summary>Rule 3: the CLOSE of a connector no APPLY COMMIT clause names ends nothing of the run unit's transaction, so another run unit's OPEN finds its owner alive.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_connector_opened_and_closed_beside_a_transaction_leaves_its_owner_alive(FileOrg org)
    {
        string host = Tmp($"rup-live-{org}");
        try
        {
            Seed(host, org);
            var a = Open(host, org, commit: true);
            Assert.Equal("00", Rewrite(a, org, 2, "B002"));
            Declare(a, host, org, commit: false, name: "G");
            a.OpenStatic("G", FileOpenMode.IO);
            Assert.Equal("00", a.Status("G"));
            a.Close("G");
            Assert.Equal("00", a.Status("G"));
            var b = Open(host, org, commit: true);
            Assert.Equal("51", Read(b, org, 2, out _));
            Assert.Null(a.Transactions.Commit());
            Assert.Equal("00", Read(b, org, 2, out var two));
            Assert.Equal(Rec(2, "B002"), two);
            a.CloseAll();
            b.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>§2023:14.9.30.4 GR22: a READ with ADVANCING ON LOCK passes over a record another transaction holds, as over a locked one.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_read_advancing_on_lock_passes_over_a_record_a_transaction_holds(FileOrg org)
    {
        string host = Tmp($"rup-adv-{org}");
        try
        {
            Seed(host, org, records: 3);
            var a = Open(host, org, commit: true);
            Assert.Equal("00", Rewrite(a, org, 1, "B001"));
            var b = Open(host, org, commit: true);
            Assert.Equal("51", b.ReadShared("F", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
            Assert.Equal("00", b.ReadShared("F", previous: false, FileRecordLock.None, advancingOnLock: true, ignoringLock: false, FileRetryKind.None, 0, out var next));
            Assert.Equal(Rec(2, "A002"), next);
            a.CloseAll();
            b.CloseAll();
        }
        finally { TryDelete(host); }
    }
}

/// <summary>Rule 4 of the same protocol on a sequential file: a record a transaction rewrote is held until its COMMIT or ROLLBACK, whatever the framing of the file and whatever
/// gave up the lock of the READ before (§2023:14.9.7.4 GR3: a COMMIT releases it).</summary>
[Trait("Host", "ReFS")]
public sealed class RunUnitProtocolSequentialTests : SequentialCommitControlHarness
{
    private static FileRegistry Open(string f, string form, FileOpenMode mode, bool covered = true)
    {
        var reg = new FileRegistry();
        reg.Registration.Register("F", f, recordWidth: 4, lineSequential: form == "line", optional: false, varyMin: form == "varying" ? 2 : -1, varyMax: form == "varying" ? 4 : -1);
        reg.Sharing.RegisterSharing("F", FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
        if (covered) reg.Transactions.RegisterCommitControl("F");
        reg.OpenStatic("F", mode);
        Assert.Equal("00", reg.Status("F"));
        return reg;
    }

    private static string Read(FileRegistry reg, out string image, bool previous = false, bool advancing = false, bool ignoring = false) =>
        reg.ReadShared("F", previous, FileRecordLock.None, advancing, ignoring, FileRetryKind.None, 0, out image);

    private static string Rewrite(FileRegistry reg, string record) =>
        reg.RewriteShared("F", TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0);

    /// <summary>The second record rewritten after a COMMIT is refused with '51' to a forward and to a backward READ of another run unit, passed over by ADVANCING ON LOCK; IGNORING LOCK
    /// delivers what the last COMMIT left, and after the ROLLBACK every READ finds what was there before.</summary>
    [Theory]
    [InlineData("fixed")]
    [InlineData("varying")]
    [InlineData("line")]
    [InlineData("line with a mark")]
    public void A_record_rewritten_after_a_commit_is_held_until_the_rollback(string form)
    {
        string dir = ScratchDirectory.Create("rup-");
        string f = Path.Combine(dir, "f.dat");
        bool mark = form.EndsWith("mark", StringComparison.Ordinal);
        if (mark) form = "line";
        try
        {
            if (mark) File.WriteAllBytes(f, [0xEF, 0xBB, 0xBF, .. "r1xx\nr2xx\nr3xx\n"u8]);
            else
            {
                var maker = Open(f, form, FileOpenMode.Output);
                foreach (string r in new[] { "r1xx", "r2xx", "r3xx" })
                    Assert.Equal("00", maker.WriteShared("F", TransferRecord.Undivided(r), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
                maker.CloseAll();
            }
            int target = mark ? 1 : 2;
            var a = Open(f, form, FileOpenMode.IO);
            for (int i = 0; i < target; i++) Assert.Equal("00", Read(a, out _));
            Assert.Null(a.Transactions.Commit());
            Assert.Equal("00", Rewrite(a, "zzzz"));

            var b = Open(f, form, FileOpenMode.IO);
            for (int i = 1; i < target; i++) Assert.Equal("00", Read(b, out _));
            Assert.Equal("51", Read(b, out _));
            Assert.Equal("51", Read(b, out _));                             // the file position indicator is unchanged (§2023:14.9.30.4 GR10)
            var peek = Open(f, form, FileOpenMode.Input, covered: false);   // §2023:14.9.30.3 SR5: no IGNORING LOCK under an APPLY COMMIT clause
            string ignored = "";
            for (int i = 1; i <= target; i++) Assert.Equal("00", Read(peek, out ignored, ignoring: true));
            Assert.Equal($"r{target}xx", ignored);                          // the file has the change when the COMMIT comes (§2023:9.1.18.3)
            peek.CloseAll();
            Assert.Equal("00", Read(b, out var last, advancing: true));
            Assert.Equal($"r{target + 1}xx", last);
            Assert.Null(b.Transactions.Commit());
            bool backward = form != "line";                                 // §2023:14.9.30.3 SR7: a line sequential file has no PREVIOUS
            if (backward) Assert.Equal("51", Read(b, out _, previous: true));
            var c = Open(f, form, FileOpenMode.Input);
            for (int i = 1; i < target; i++) Assert.Equal("00", Read(c, out _));
            Assert.Equal("00", Read(c, out var passed, advancing: true));
            Assert.Equal($"r{target + 1}xx", passed);
            Assert.Null(c.Transactions.Commit());                           // gives back the locks of its READs

            Assert.Null(a.Transactions.Rollback());
            var d = backward ? b : Open(f, form, FileOpenMode.IO);
            for (int i = 1; i < target && !backward; i++) Assert.Equal("00", Read(d, out _));
            Assert.Equal("00", Read(d, out var restored, previous: backward));
            Assert.Equal($"r{target}xx", restored);
            d.CloseAll();
            a.CloseAll();
            if (!backward) b.CloseAll();
            c.CloseAll();
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
