// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>OPEN OUTPUT of a relative or indexed file under commit control where the path has a file of another kind. §2023:14.9.27.4 GR18: <i>"the successful execution of the OPEN statement creates the
/// file. After the creation of the file, the file contains no records."</i> That does not ask what the path had, so it is successful as the same OPEN without an APPLY COMMIT clause is. What the transaction does is done by its COMMIT (§2023:14.9.7.4 GR3), and undone by a
/// ROLLBACK (§2023:14.9.36.4 GR3) or the death of the run unit: then the path has the file that it had.</summary>
public sealed class FileOfAnotherKindReplacedTests : CommitRollbackRuntimeHarness
{
    private const string Plain = "one\ntwo\n";

    public enum Ending { Commit, Rollback, Death }

    /// <summary>A file with <see cref="Plain"/> in a directory of its own, which has nothing else afterwards.</summary>
    private static void In(Action<string> body)
    {
        string directory = ScratchDirectory.Create("fak-");
        try
        {
            string host = Path.Combine(directory, "F.dat");
            File.WriteAllText(host, Plain);
            body(host);
            Assert.Equal(["F.dat"], Directory.EnumerateFileSystemEntries(directory).Select(p => Path.GetFileName(p)));
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    private static FileRegistry Declared(string host, FileOrg org, FaultHostMedium? medium = null)
    {
        var reg = medium is null ? new FileRegistry() : new FileRegistry { Medium = medium };
        Declare(reg, host, org, commit: true);
        return reg;
    }

    private static string Open(FileRegistry reg, FileOpenMode mode, string name = "F")
    {
        reg.OpenStatic(name, mode);
        return reg.Status(name);
    }

    private static void DeclarePlain(FileRegistry reg, string host, string name, bool commit)
    {
        reg.Registration.Register(name, host, recordWidth: 8, lineSequential: true, optional: false, varyMin: -1, varyMax: -1);
        if (commit) reg.Transactions.RegisterCommitControl(name);
    }

    private static string StatusForAnother(string host, FileOrg org, FileOpenMode mode)
    {
        var other = new FileRegistry();
        if (org is FileOrg.Sequential) DeclarePlain(other, host, "B", commit: false);
        else Declare(other, host, org, commit: false, name: "B");
        string status = Open(other, mode, "B");
        other.CloseAll();
        return status;
    }

    private static void End(FileRegistry reg, Ending ending, FaultHostMedium medium)
    {
        if (ending is Ending.Commit) Assert.Null(reg.Transactions.Commit());
        else if (ending is Ending.Rollback) Assert.Null(reg.Transactions.Rollback());
        else medium.Kill();
        try { reg.CloseAll(); }
        catch (FaultHostMedium.Death) { }
    }

    /// <summary>The next program finds what the transaction has left.</summary>
    private static void AssertFound(string host, FileOrg org, Ending ending, params (int Number, string Tail)[] records)
    {
        if (ending is Ending.Commit)
        {
            var expected = new string?[10];
            foreach (var (number, tail) in records) expected[number] = Rec(number, tail);
            Assert.Equal(expected, Contents(host, org));
            return;
        }
        Assert.Equal("00", StatusForAnother(host, FileOrg.Sequential, FileOpenMode.Input));
        Assert.Equal(Plain, File.ReadAllText(host));
    }

    public static TheoryData<FileOrg, Ending, bool, bool> Endings()
    {
        var all = new TheoryData<FileOrg, Ending, bool, bool>();
        foreach (var org in KeyedOrgs)
            foreach (var ending in Enum.GetValues<Ending>())
                foreach (bool deletes in new[] { false, true })
                    foreach (bool closes in new[] { false, true }) all.Add(org, ending, deletes, closes);
        return all;
    }

    /// <summary>The transaction reads what it has written, in this OPEN and in the next. Every other program meets a file that the transaction holds: '61' (§2023:9.1.13.9 GR1).</summary>
    [Theory]
    [MemberData(nameof(Endings))]
    public void The_new_file_is_there_with_the_commit_and_not_before(FileOrg org, Ending ending, bool deletesFirst, bool closes) => In(host =>
    {
        var medium = new FaultHostMedium();
        var reg = Declared(host, org, medium);
        if (deletesFirst) Assert.Equal("00", reg.DeleteFile("F"));
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Output })
            foreach (var other in new[] { FileOrg.Sequential, org }) Assert.Equal("61", StatusForAnother(host, other, mode));
        reg.Close("F");
        Assert.Equal("00", reg.Status("F"));
        Assert.Equal("00", Open(reg, FileOpenMode.IO));
        Assert.Equal("00", Read(reg, org, 2, out string record));
        Assert.Equal(Rec(2, "N002"), record);
        Assert.Equal("00", Write(reg, org, 3, "N003"));
        if (closes) reg.Close("F");
        End(reg, ending, medium);
        AssertFound(host, org, ending, (2, "N002"), (3, "N003"));
    });

    /// <summary>The connector stays open over the COMMIT, and its next transactions are those of any file.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void The_connector_goes_on_with_the_file_after_the_commit(FileOrg org) => In(host =>
    {
        var reg = Declared(host, org);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 1, "N001"));
        Assert.Null(reg.Transactions.Commit());
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        Assert.Null(reg.Transactions.Commit());
        Assert.Equal("00", Write(reg, org, 3, "N003"));
        Assert.Null(reg.Transactions.Rollback());
        reg.CloseAll();
        AssertFound(host, org, Ending.Commit, (1, "N001"), (2, "N002"));
    });

    /// <summary>After the ROLLBACK the path has the old file, which a transaction can replace again.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_transaction_after_a_rollback_replaces_the_file_again(FileOrg org) => In(host =>
    {
        var reg = Declared(host, org);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 1, "N001"));
        Assert.Null(reg.Transactions.Rollback());
        Assert.Equal(Plain, File.ReadAllText(host));
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        AssertFound(host, org, Ending.Commit, (2, "N002"));
    });

    /// <summary>OPEN OUTPUT once more in the transaction: the file has what was written since.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_second_open_output_begins_again(FileOrg org) => In(host =>
    {
        var reg = Declared(host, org);
        foreach (int number in new[] { 1, 2 })
        {
            Assert.Equal("00", Open(reg, FileOpenMode.Output));
            Assert.Equal("00", Write(reg, org, number, $"N00{number}"));
            reg.Close("F");
        }
        Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        AssertFound(host, org, Ending.Commit, (2, "N002"));
    });

    /// <summary>A DELETE FILE deletes what the path has for the transaction, which is the new file ('00'); then it has none ('35' for an OPEN, '05' for a DELETE FILE, §2023:14.9.10.4 GR14), until an OPEN
    /// OUTPUT makes another.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, Ending.Commit)]
    [InlineData(FileOrg.Relative, Ending.Rollback)]
    [InlineData(FileOrg.Relative, Ending.Death)]
    [InlineData(FileOrg.Indexed, Ending.Commit)]
    [InlineData(FileOrg.Indexed, Ending.Rollback)]
    [InlineData(FileOrg.Indexed, Ending.Death)]
    public void The_new_file_can_be_deleted_and_made_again(FileOrg org, Ending ending) => In(host =>
    {
        var medium = new FaultHostMedium();
        var reg = Declared(host, org, medium);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 1, "N001"));
        reg.Close("F");
        Assert.Equal("00", reg.DeleteFile("F"));
        Assert.Equal("35", Open(reg, FileOpenMode.Input));
        Assert.Equal("05", reg.DeleteFile("F"));
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        End(reg, ending, medium);
        AssertFound(host, org, ending, (2, "N002"));
    });

    /// <summary>The COMMIT of a transaction that replaced the file and then deleted what it made removes the file.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_deletion_of_the_new_file_is_the_deletion_of_the_file(FileOrg org)
    {
        string directory = ScratchDirectory.Create("fak-");
        try
        {
            string host = Path.Combine(directory, "F.dat");
            File.WriteAllText(host, Plain);
            var reg = Declared(host, org);
            Assert.Equal("00", Open(reg, FileOpenMode.Output));
            reg.Close("F");
            Assert.Equal("00", reg.DeleteFile("F"));
            Assert.Null(reg.Transactions.Commit());
            reg.CloseAll();
            Assert.Empty(Directory.EnumerateFileSystemEntries(directory));
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>A file with a store whose pages are damaged is replaced like any other.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, Ending.Commit)]
    [InlineData(FileOrg.Relative, Ending.Rollback)]
    [InlineData(FileOrg.Indexed, Ending.Commit)]
    [InlineData(FileOrg.Indexed, Ending.Rollback)]
    public void A_damaged_store_is_replaced(FileOrg org, Ending ending) => In(host =>
    {
        File.Delete(host);
        Seed(host, org);
        byte[] bytes = File.ReadAllBytes(host);
        for (int at = 0; at < 8192; at++)
            if (at % 4096 >= 64) bytes[at] ^= 0x5A;   // both meta pages, behind what says whose they are
        File.WriteAllBytes(host, bytes);
        Assert.Equal("30", StatusForAnother(host, org, FileOpenMode.IO));
        var reg = Declared(host, org);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        End(reg, ending, new());
        if (ending is Ending.Commit) AssertFound(host, org, ending, (2, "N002"));
        else Assert.Equal(bytes, File.ReadAllBytes(host));
    });

    /// <summary>§2023:14.9.27.4 GR25: an unsuccessful OPEN leaves the file as it was, here one that another program has open ('61'), and the transaction can go on without it.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void An_open_that_another_program_refuses_leaves_the_file(FileOrg org) => In(host =>
    {
        var other = new FileRegistry();
        DeclarePlain(other, host, "B", commit: false);
        Assert.Equal("00", Open(other, FileOpenMode.Input, "B"));
        var reg = Declared(host, org);
        Assert.Equal("61", Open(reg, FileOpenMode.Output));
        other.CloseAll();
        Assert.Equal(Plain, File.ReadAllText(host));
        Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        Assert.Equal(Plain, File.ReadAllText(host));
    });

    /// <summary>§2023:14.9.27.4 GR3: '37' for a file that this process may not replace.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_file_that_cannot_be_written_is_37(FileOrg org) => In(host =>
    {
        if (Environment.IsPrivilegedProcess && !OperatingSystem.IsWindows()) return;   // a user no file mode stops
        File.SetAttributes(host, FileAttributes.ReadOnly);
        try
        {
            var reg = Declared(host, org);
            Assert.Equal("37", Open(reg, FileOpenMode.Output));
            Assert.Null(reg.Transactions.Commit());
            reg.CloseAll();
            Assert.Equal(Plain, File.ReadAllText(host));
        }
        finally { File.SetAttributes(host, FileAttributes.Normal); }
    });

    /// <summary>A sequential connector of the same transaction meets the relative or indexed file: an OPEN that would write it is the conflict of §2023:14.9.27.4 GR10, '39'. One that
    /// reads validates nothing, and the file is held: '61' (§2023:9.1.13.9 GR1).</summary>
    [Theory]
    [InlineData(FileOrg.Relative, FileOpenMode.IO, "39")]
    [InlineData(FileOrg.Relative, FileOpenMode.Extend, "39")]
    [InlineData(FileOrg.Relative, FileOpenMode.Input, "61")]
    [InlineData(FileOrg.Indexed, FileOpenMode.IO, "39")]
    [InlineData(FileOrg.Indexed, FileOpenMode.Extend, "39")]
    [InlineData(FileOrg.Indexed, FileOpenMode.Input, "61")]
    public void A_sequential_open_of_the_new_file_is_a_conflict(FileOrg org, FileOpenMode mode, string expected) => In(host =>
    {
        var reg = Declared(host, org);
        DeclarePlain(reg, host, "S", commit: true);
        reg.Sharing.RegisterSharing("S", FileSharing.AllOther, LockModeRequiredBy(FileSharing.AllOther), multiple: false);
        Assert.Equal("00", Open(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, org, 2, "N002"));
        reg.Close("F");
        Assert.Equal(expected, Open(reg, mode, "S"));
        Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        AssertFound(host, org, Ending.Commit, (2, "N002"));
    });

    /// <summary>The run unit died when its COMMIT was decided, and another program has put a file of its own at the path before the next one came: that file stays, and what the COMMIT made is kept.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_file_of_another_program_at_the_path_stays(FileOrg org)
    {
        string directory = ScratchDirectory.Create("fak-");
        try
        {
            string host = Path.Combine(directory, "F.dat");
            File.WriteAllText(host, Plain);
            var medium = new FaultHostMedium
            {
                BeforeOperation = static op => { if (op.StartsWith("move ", StringComparison.Ordinal)) throw new FaultHostMedium.Death(); },
            };
            var reg = Declared(host, org, medium);
            Assert.Equal("00", Open(reg, FileOpenMode.Output));
            Assert.Equal("00", Write(reg, org, 2, "N002"));
            Assert.Throws<FaultHostMedium.Death>(() => reg.Transactions.Commit());
            End(reg, Ending.Death, medium);
            string theirs = Path.Combine(directory, "theirs");
            File.WriteAllText(theirs, "theirs\n");
            File.Move(theirs, host, overwrite: true);
            Assert.Equal("00", StatusForAnother(host, FileOrg.Sequential, FileOpenMode.Input));
            Assert.Equal("theirs\n", File.ReadAllText(host));
            string kept = Assert.Single(Directory.EnumerateFiles(directory, "orphan-*", SearchOption.AllDirectories));
            string elsewhere = Path.Combine(directory, "G.dat");
            File.Move(kept, elsewhere);
            AssertFound(elsewhere, org, Ending.Commit, (2, "N002"));
        }
        finally { ScratchDirectory.Remove(directory); }
    }
}
