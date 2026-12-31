// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Another program puts another file in the place of the one an OPEN is at. <i>"The successful opening of a file establishes a file lock"</i> (§2023:9.1.15) on the file that is opened, so the OPEN
/// is one of the file that the path leads to in the end: it has that file's records and keeps others from it. What it does not open it does not change (§2023:14.9.27.4 GR25).
/// <para>The change is made exactly before and exactly after the request for the file lock, with no timing. Windows refuses to put a file in the place of one that is open, so there the change can be
/// refused, and the OPEN is then one of the first file.</para>
/// </summary>
public sealed class FileReplacedMeanwhileTests
{
    /// <summary>When the other program comes.</summary>
    public enum Point { BeforeTheLock, AfterTheLock }

    public static TheoryData<FileOrg, bool, FileSharing, FileOpenMode, Point> Cases()
    {
        var data = new TheoryData<FileOrg, bool, FileSharing, FileOpenMode, Point>();
        foreach (var org in new[] { FileOrg.Sequential, FileOrg.Relative, FileOrg.Indexed })
            foreach (bool covered in new[] { false, true })
                foreach (var sharing in new[] { FileSharing.NoOther, FileSharing.AllOther })
                    foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Extend, FileOpenMode.Output })
                        foreach (var point in Enum.GetValues<Point>())
                            data.Add(org, covered, sharing, mode, point);
        return data;
    }

    private static FileRegistry Declared(string host, FileOrg org, bool covered, FileSharing sharing, string name = "F", FileRegistry? into = null)
    {
        var reg = into ?? new FileRegistry();
        switch (org)
        {
            case FileOrg.Sequential:
                reg.Registration.Register(name, host, recordWidth: 8, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
                break;
            case FileOrg.Relative:
                reg.Registration.RegisterRelative(name, host, recordWidth: 8, optional: false, accessMode: FileAccessMode.Dynamic, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
                break;
            default:
                reg.Registration.RegisterIndexed(name, host, recordWidth: 8, optional: false, accessMode: FileAccessMode.Dynamic, primeKey: [new(0, 4)], varyMin: -1, varyMax: -1);
                break;
        }
        reg.Sharing.RegisterSharing(name, sharing, FileLockMode.Automatic, multiple: true);
        if (covered) reg.Transactions.RegisterCommitControl(name);
        return reg;
    }

    private static string Open(FileRegistry reg, FileOpenMode mode, string name = "F")
    {
        reg.OpenStatic(name, mode);
        return reg.Status(name);
    }

    private static string Write(FileRegistry reg, FileOrg org, string record, string name = "F")
    {
        if (org is FileOrg.Relative) reg.SetRelativeKey(name, 1);
        return reg.WriteShared(name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);
    }

    private static string Read(FileRegistry reg, out string record, string name = "F") =>
        reg.ReadShared(name, false, FileRecordLock.None, false, false, FileRetryKind.None, 0, out record);

    private static void Seed(string host, FileOrg org, string record)
    {
        var seed = Declared(host, org, covered: false, FileSharing.NoOther);
        Assert.Equal("00", Open(seed, FileOpenMode.Output));
        Assert.Equal("00", Write(seed, org, record));
        seed.CloseAll();
    }

    /// <summary>The records that another run unit finds.</summary>
    private static string Records(string host, FileOrg org)
    {
        var reader = Declared(host, org, covered: false, FileSharing.AllOther);
        Assert.Equal("00", Open(reader, FileOpenMode.Input));
        string all = "";
        while (Read(reader, out string record) == "00") all += record;
        reader.CloseAll();
        return all;
    }

    private static void In(Action<string, string> test)
    {
        string dir = ScratchDirectory.Create("frp-");
        try { test(Path.Combine(dir, "f.dat"), Path.Combine(dir, "other.dat")); }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Puts <paramref name="other"/> in the place of <paramref name="host"/>. False when the host refuses it, which only one with mandatory share modes may.</summary>
    private static bool Replaces(string host, string other)
    {
        try
        {
            File.Move(other, host, overwrite: true);
            return true;
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException && HostFile.ShareModesAreMandatory) { return false; }
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void An_open_is_one_of_the_file_that_the_path_leads_to_in_the_end(FileOrg org, bool covered, FileSharing sharing, FileOpenMode mode, Point point) => In((f, other) =>
    {
        Seed(f, org, "0001AAAA");
        Seed(other, org, "0001BBBB");
        bool isDone = false, isReplaced = false;
        void Change()
        {
            if (isDone) return;
            isDone = true;
            isReplaced = Replaces(f, other);
        }
        // A keyed file that the transaction gives new content is held by the transaction, with no column: its log begins between the look at the path and the handle.
        bool hasNoColumn = covered && mode is FileOpenMode.Output && org is not FileOrg.Sequential;
        var log = new ColumnRequestLog();
        if (point is Point.BeforeTheLock) log.Before = _ => Change();
        else log.After = _ => Change();
        using var scope = log.Install();
        var medium = new FaultHostMedium { BeforeOperation = op => { if (hasNoColumn && op.Contains(" log-", StringComparison.Ordinal)) Change(); } };
        var reg = Declared(f, org, covered, sharing, into: new FileRegistry { Medium = medium });
        Assert.Equal("00", Open(reg, mode));
        Assert.True(isDone);
        log.Before = log.After = null;
        string there = isReplaced ? "0001BBBB" : "0001AAAA";
        if (mode is FileOpenMode.Input or FileOpenMode.IO)
        {
            Assert.Equal("00", Read(reg, out string record));
            Assert.Equal(there, record);
        }
        // Table 19: an OPEN OUTPUT is unsuccessful beside every open connector, so the file lock is on the file at the path.
        Assert.Equal("61", Open(Declared(f, org, covered: false, FileSharing.AllOther), FileOpenMode.Output));
        reg.Close("F");
        if (covered) Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        Assert.Equal(mode is FileOpenMode.Output ? "" : there, Records(f, org));
    });

    /// <summary>The file that comes to the path is open in another run unit, whose records an OPEN OUTPUT must not take: it is '61' (§2023:9.1.13.9 GR1, Table 19).</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, Point.BeforeTheLock)]
    [InlineData(FileOrg.Sequential, Point.AfterTheLock)]
    [InlineData(FileOrg.Relative, Point.BeforeTheLock)]
    [InlineData(FileOrg.Relative, Point.AfterTheLock)]
    [InlineData(FileOrg.Indexed, Point.BeforeTheLock)]
    [InlineData(FileOrg.Indexed, Point.AfterTheLock)]
    public void An_open_output_takes_nothing_from_a_file_that_another_run_unit_has_open(FileOrg org, Point point) => In((f, other) =>
    {
        Seed(f, org, "0001AAAA");
        Seed(other, org, "0001BBBB");
        var user = Declared(other, org, covered: false, FileSharing.AllOther);
        Assert.Equal("00", Open(user, FileOpenMode.IO));
        bool isReplaced = false;
        var log = new ColumnRequestLog();
        void Change(int request) { if (request == 0) isReplaced = Replaces(f, other); }
        if (point is Point.BeforeTheLock) log.Before = Change;
        else log.After = Change;
        using (log.Install())
        {
            var reg = Declared(f, org, covered: false, FileSharing.AllOther);
            Assert.Equal(isReplaced || !HostFile.ShareModesAreMandatory ? "61" : "00", Open(reg, FileOpenMode.Output));
            reg.CloseAll();
        }
        Assert.Equal(!HostFile.ShareModesAreMandatory, isReplaced);
        Assert.Equal("00", Read(user, out string record));
        Assert.Equal("0001BBBB", record);
        user.CloseAll();
        Assert.Equal("0001BBBB", Records(isReplaced ? f : other, org));
    });

    /// <summary>A path that leads to another file at every attempt: a permanent error (§2023:9.1.13.6 GR1), and no file is changed.</summary>
    [Fact]
    public void An_open_whose_path_leads_elsewhere_every_time_is_unsuccessful() => In((f, other) =>
    {
        if (HostFile.ShareModesAreMandatory) return;   // no file takes the place of one that is open
        Seed(f, FileOrg.Sequential, "0001AAAA");
        int attempts = 0;
        var log = new ColumnRequestLog
        {
            After = _ =>
            {
                Seed(other, FileOrg.Sequential, $"000{++attempts}BBBB");
                Assert.True(Replaces(f, other));
            },
        };
        FileRegistry reg;
        using (log.Install())
        {
            // The seeding run units ask for locks of their own, which are not this OPEN's.
            var after = log.After;
            log.After = request => { log.After = null; after!(request); log.After = after; };
            reg = Declared(f, FileOrg.Sequential, covered: false, FileSharing.AllOther);
            Assert.Equal("30", Open(reg, FileOpenMode.Output));
        }
        Assert.Equal(3, attempts);
        Assert.Equal("0003BBBB", Records(f, FileOrg.Sequential));
        reg.CloseAll();
    });

    /// <summary>A COMMIT of a relative or indexed file is refused when its path leads to another file than the one that the transaction changed: that file has not one byte of the transaction, and
    /// a ROLLBACK can follow. The COMMIT is not told as successful with its records in a file that nobody can open.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, FileOpenMode.Output, true)]
    [InlineData(FileOrg.Relative, FileOpenMode.Output, false)]
    [InlineData(FileOrg.Relative, FileOpenMode.IO, true)]
    [InlineData(FileOrg.Relative, FileOpenMode.IO, false)]
    [InlineData(FileOrg.Indexed, FileOpenMode.Output, true)]
    [InlineData(FileOrg.Indexed, FileOpenMode.Output, false)]
    [InlineData(FileOrg.Indexed, FileOpenMode.IO, true)]
    [InlineData(FileOrg.Indexed, FileOpenMode.IO, false)]
    public void A_commit_is_refused_when_the_path_leads_to_another_file(FileOrg org, FileOpenMode mode, bool isClosed) => In((f, other) =>
    {
        Seed(f, org, "0001AAAA");
        Seed(other, org, "0001BBBB");
        var reg = Declared(f, org, covered: true, FileSharing.AllOther);
        Assert.Equal("00", Open(reg, mode));
        string record = mode is FileOpenMode.IO ? "0002CCCC" : "0001CCCC";
        if (org is FileOrg.Relative) reg.SetRelativeKey("F", mode is FileOpenMode.IO ? 2 : 1);
        Assert.Equal("00", reg.WriteShared("F", TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
        if (isClosed) reg.Close("F");
        bool isReplaced = Replaces(f, other);
        Assert.Equal(!HostFile.ShareModesAreMandatory, isReplaced);
        if (isReplaced) Assert.NotNull(reg.Transactions.Commit());
        else Assert.Null(reg.Transactions.Commit());
        if (isReplaced) Assert.Equal("0001BBBB", Records(f, org));
        if (isReplaced) _ = reg.Transactions.Rollback();
        reg.CloseAll();
        Assert.Equal(isReplaced ? "0001BBBB" : mode is FileOpenMode.IO ? "0001AAAA0002CCCC" : "0001CCCC", Records(f, org));
    });

    // ── A file lock that a CLOSE under commit control kept, and the run unit's other connectors ──

    public static TheoryData<FileOrg, FileOrg, FileSharing, FileOpenMode> KeptLocks()
    {
        var data = new TheoryData<FileOrg, FileOrg, FileSharing, FileOpenMode>();
        FileOrg[] all = [FileOrg.Sequential, FileOrg.Relative, FileOrg.Indexed];
        foreach (var first in all)
            foreach (var second in all)
                foreach (var sharing in new[] { FileSharing.NoOther, FileSharing.AllOther })
                    foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Extend, FileOpenMode.Output })
                        data.Add(first, second, sharing, mode);
        return data;
    }

    /// <summary>§2023:14.9.7.4 GR4: the file lock of a file that was closed under commit control is released by the COMMIT. Until then Table 19 has the closed connector's column for every other
    /// connector, whatever organization that one describes: '61'. Where the table has a normal open, a description of another organization than the content that the transaction gave the file is the
    /// conflict of §2023:14.9.27.4 GR10: '39'.</summary>
    [Theory]
    [MemberData(nameof(KeptLocks))]
    public void An_open_beside_a_file_closed_under_commit_control_is_table_19s(FileOrg first, FileOrg second, FileSharing sharing, FileOpenMode mode) => In((f, _) =>
    {
        Seed(f, first, "0001AAAA");
        var reg = Declared(f, first, covered: true, sharing);
        Declared(f, second, covered: true, sharing, "G", reg);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, first, "0001CCCC"));
        reg.Close("F");
        string expected = sharing is FileSharing.NoOther || mode is FileOpenMode.Output ? "61" : first == second ? "00" : "39";
        Assert.Equal(expected, Open(reg, mode, "G"));
        if (expected == "00") reg.Close("G");
        Assert.Null(reg.Transactions.Commit());
        Assert.Equal("00", Open(reg, FileOpenMode.Input));
        reg.Close("F");
        reg.CloseAll();
        Assert.Equal("0001CCCC", Records(f, first));
    });

    /// <summary>The same file lock when the closed connector's element was canceled and activated again: it stands against the run unit's other connectors, and not against the OPEN under the
    /// same name, which is the file "reopened" of §2023:14.9.7.4 GR4.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void The_lock_of_a_displaced_connector_is_in_the_way_of_others_only(FileOrg org) => In((f, _) =>
    {
        Seed(f, org, "0001AAAA");
        var reg = Declared(f, org, covered: true, FileSharing.AllOther);
        Declared(f, org, covered: true, FileSharing.AllOther, "G", reg);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, "0001CCCC"));
        reg.Close("F");
        Declared(f, org, covered: true, FileSharing.AllOther, into: reg);   // displaces the closed connector
        Assert.Equal("61", Open(reg, FileOpenMode.Output, "G"));
        Assert.Equal("00", Open(reg, FileOpenMode.IO));
        reg.Close("F");
        Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        Assert.Equal("0001CCCC", Records(f, org));
    });

    /// <summary>A file that another program removes between the association and the OPEN's look at the path is absent: the OPEN of an OPTIONAL file creates it and says so, '05' (§2023:9.1.13.2,
    /// §2023:14.9.27.4 GR17), although it is made again.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void An_optional_file_that_is_removed_after_the_association_is_created_with_05(bool covered) => In((f, _) =>
    {
        File.WriteAllText(f, "0001AAAA");
        var reg = new FileRegistry();
        reg.Registration.Register("F", f, recordWidth: 8, lineSequential: false, optional: true, varyMin: -1, varyMax: -1);
        if (covered) reg.Transactions.RegisterCommitControl("F");
        var c = reg.Require("F");
        int associations = 0;
        c.AssociatePhysical(reg.Physical.For(f, HostFile.IdentityAt(f)), "F", false);
        File.Delete(f);
        Assert.Equal("05", c.Open(FileOpenMode.Extend, () =>
        {
            associations++;
            c.AssociatePhysical(reg.Physical.For(f, HostFile.IdentityAt(f)), "F", false);
            return null;
        }));
        Assert.Equal(1, associations);
        reg.CloseAll();
    });
}
