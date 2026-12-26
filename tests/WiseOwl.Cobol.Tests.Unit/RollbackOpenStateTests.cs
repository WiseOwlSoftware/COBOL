// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>⛔ WHETHER A FILE IS OPEN IS PART OF WHAT A ROLLBACK RESTORES (§2023:14.9.36.4 GR3, <i>"restored to the state they were in at
/// the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had previously been executed. This
/// includes the setting of all file and record locks on those files"</i>; §2023:9.1.15; DESIGN-runtime-library.md 2.2.2.7), for the rows
/// that take another run unit, a file removed outside the run unit or an element of an earlier edition, which no single program
/// makes. What one program shows is the conformance suite's (<c>pb7903_*</c>).</summary>
[Trait("Host", "ReFS")]
public sealed class RollbackOpenStateTests
{
    public static TheoryData<FileOrg> Orgs() => [.. Enum.GetValues<FileOrg>()];

    private static FileRegistry Covered(string host, FileOrg org)
    {
        var reg = new FileRegistry();
        Register(reg, "F", host, org, FileSharing.AllOther);
        reg.Transactions.RegisterCommitControl("F");
        return reg;
    }

    /// <summary>The status of another run unit's NO OTHER OPEN INPUT of the file, closed at once: '61' while this run unit holds the file
    /// open or its file lock (§2023:9.1.13.9 GR1).</summary>
    private static string AnotherRunUnitsOpen(string host, FileOrg org)
    {
        var other = new FileRegistry();
        Register(other, "O", host, org, FileSharing.NoOther);
        Open(other, "O", FileOpenMode.Input);
        string status = other.Status("O");
        other.CloseAll();
        return status;
    }

    /// <summary>The file lock against another run unit: released by the ROLLBACK for a file opened since the COMMIT, set again by the
    /// ROLLBACK for one closed since.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_file_lock_against_another_run_unit_is_as_at_the_commit(FileOrg org)
    {
        string host = Tmp($"pb7903-lock-{org}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            var a = Covered(host, org);
            Open(a, "F", FileOpenMode.Input);
            Assert.Equal("61", AnotherRunUnitsOpen(host, org));
            Assert.Null(a.Transactions.Rollback());
            Assert.Null(a.OpenModeIfOpen("F"));
            Assert.Equal("00", AnotherRunUnitsOpen(host, org));
            Open(a, "F", FileOpenMode.Input);
            Assert.Null(a.Transactions.Commit());
            a.Close("F");
            Assert.Null(a.Transactions.Rollback());
            Assert.Equal(FileOpenMode.Input, a.OpenModeIfOpen("F"));
            Assert.Equal("61", AnotherRunUnitsOpen(host, org));
            a.CloseAll();
            Assert.Equal("00", AnotherRunUnitsOpen(host, org));
        }
        finally { TryDelete(host); }
    }

    /// <summary>⛔ A FILE THAT CANNOT BE OPENED AGAIN (docs/conformance/5/A.4.3.md). F was open INPUT at the COMMIT and closed after it, and
    /// what the CLOSE kept is given up. Another run unit holds the file (<paramref name="removed"/> false: '61', §2023:9.1.13.9 GR1) or
    /// moved it away ('35', §2023:9.1.13.6 GR5) when the ROLLBACK comes: F stays closed, its I-O status is that OPEN's, its name is
    /// returned for the statement's exception processing, whose USE procedure for the INPUT mode applies until the statement ends
    /// (§2023:14.9.49.4 GR6b, "in the process of being opened in the input mode"), and G is restored all the same. The next ROLLBACK
    /// opens F.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, false)]
    [InlineData(FileOrg.Sequential, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_file_that_cannot_be_opened_again_stays_closed_and_is_told_by_that_opens_status(FileOrg org, bool removed)
    {
        string first = Tmp($"pb7903-first-{org}"), second = Tmp($"pb7903-second-{org}"), aside = first + ".aside";
        int declared = 1 << (int)FileOpenMode.Input;
        try
        {
            Seed(first, org, ["AAAA"]);
            Seed(second, org, ["BBBB"]);
            var a = Covered(first, org);
            Register(a, "G", second, org, FileSharing.AllOther);
            a.Transactions.RegisterCommitControl("G");
            Open(a, "F", FileOpenMode.Input);
            Open(a, "G", FileOpenMode.Input);
            Assert.Null(a.Transactions.Commit());
            a.Close("F");
            a.Close("G");
            List<Exception>? failures = null;
            a.Transactions.ReleaseAllKept(ref failures);
            Assert.Null(failures);
            FileRegistry? holder = null;
            if (removed) File.Move(first, aside);
            else
            {
                holder = new FileRegistry();
                Register(holder, "O", first, org, FileSharing.NoOther);
                Open(holder, "O", FileOpenMode.Input);
                Assert.Equal("00", holder.Status("O"));
            }

            Assert.Equal("F", a.Transactions.Rollback());
            Assert.Equal(removed ? "35" : "61", a.Status("F"));
            Assert.Null(a.OpenModeIfOpen("F"));
            Assert.Equal((int)FileOpenMode.Input, a.UseModeOf("F", declared));
            a.EndModeScope("F");
            Assert.Equal(-1, a.UseModeOf("F", declared));
            Assert.Equal(FileOpenMode.Input, a.OpenModeIfOpen("G"));

            holder?.CloseAll();
            if (removed) File.Move(aside, first);
            Assert.Null(a.Transactions.Rollback());
            Assert.Equal(FileOpenMode.Input, a.OpenModeIfOpen("F"));
            Assert.Equal("00", ReadNext(a, "F", out string image));
            Assert.Equal(Rec(1, "AAAA"), image);
            a.CloseAll();
        }
        finally
        {
            foreach (string host in new[] { first, second, aside }) TryDelete(host);
        }
    }

    /// <summary>A CLOSE WITH LOCK since the COMMIT, which only an element compiled for an earlier edition executes, is undone with its
    /// lock: the file is open again, and an OPEN after its next CLOSE is not '38' (§2014:14.9.26.3 GR24).</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_close_with_lock_since_the_commit_is_undone(FileOrg org)
    {
        string host = Tmp($"pb7903-close-lock-{org}");
        try
        {
            Seed(host, org, ["AAAA"]);
            var a = Covered(host, org);
            Open(a, "F", FileOpenMode.Input);
            Assert.Null(a.Transactions.Commit());
            a.CloseWithLock("F");
            Assert.Equal("00", a.Status("F"));
            Assert.Null(a.Transactions.Rollback());
            Assert.Equal("00", ReadNext(a, "F", out string image));
            Assert.Equal(Rec(1, "AAAA"), image);
            a.Close("F");
            Open(a, "F", FileOpenMode.Input);
            Assert.Equal("00", a.Status("F"));
            a.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>A ROLLBACK's CLOSE and OPEN are no statement of the program: the connector's I-O status stays the last statement's
    /// (§2023:9.1.13), and a REWRITE of the sequential access mode is '43' until a new READ (§2023:9.1.13.7 GR3), the last statement on the
    /// file being the program's CLOSE.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void The_status_stays_the_last_statements_and_a_rewrite_needs_a_new_read(FileOrg org)
    {
        string host = Tmp($"pb7903-status-{org}");
        try
        {
            Seed(host, org, ["AAAA", "BBBB"]);
            var a = new FileRegistry();
            Register(a, "F", host, org, FileSharing.AllOther, access: FileAccessMode.Sequential);
            a.Transactions.RegisterCommitControl("F");
            Open(a, "F", FileOpenMode.IO);
            Assert.Equal("00", ReadNext(a, "F", out _));
            Assert.Null(a.Transactions.Commit());
            Assert.Equal("00", ReadNext(a, "F", out _));
            Assert.Equal("10", ReadNext(a, "F", out _));
            a.Close("F");
            a.Close("F");
            Assert.Equal("42", a.Status("F"));
            Assert.Null(a.Transactions.Rollback());
            Assert.Equal("42", a.Status("F"));
            Assert.Equal(FileOpenMode.IO, a.OpenModeIfOpen("F"));
            Assert.Equal("43", Rewrite(a, "F", org, 1, "CCCC"));
            Assert.Equal("00", ReadNext(a, "F", out string image));   // the COMMIT's position: record 1 had been read
            Assert.Equal(Rec(2, "BBBB"), image);
            a.CloseAll();
        }
        finally { TryDelete(host); }
    }

    /// <summary>An OPTIONAL file that was not present at its OPEN INPUT before the COMMIT ('05') is open on no file again after the CLOSE and
    /// the ROLLBACK: the first READ is the at end condition (§2023:14.9.30.4 GR21), and the file is not created.</summary>
    [Fact]
    public void An_optional_file_open_on_no_file_is_open_on_no_file_again()
    {
        string host = Tmp("pb7903-optional");
        var a = new FileRegistry();
        a.Registration.Register("F", host, recordWidth: 8, lineSequential: false, optional: true, varyMin: -1, varyMax: -1);
        a.Transactions.RegisterCommitControl("F");
        a.Open("F", FileOpenMode.Input, assign: "", assignDynamic: false, page: null);
        Assert.Equal("05", a.Status("F"));
        Assert.Null(a.Transactions.Commit());
        a.Close("F");
        Assert.Null(a.Transactions.Rollback());
        Assert.Equal(FileOpenMode.Input, a.OpenModeIfOpen("F"));
        Assert.Equal("10", ReadNext(a, "F", out _));
        a.CloseAll();
        Assert.False(File.Exists(host));
    }
}
