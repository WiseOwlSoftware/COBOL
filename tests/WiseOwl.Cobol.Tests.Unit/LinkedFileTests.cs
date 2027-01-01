// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;
using Fault = WiseOwl.Cobol.Tests.Unit.FaultHostMedium.Fault;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A file that programs come to through a symbolic link, or through a link to its directory. The connector is associated with the file that the name leads to at the OPEN (§2023:12.4.5.3 GR3), and that is
/// one file by every name: one file lock (§2023:9.1.15), one COMMIT (§2023:14.9.7.4 GR3), one content. An OPEN OUTPUT creates that file anew (§2023:14.9.27.4 GR18) and a DELETE FILE removes the name.
/// </summary>
public sealed class LinkedFileTests
{
    private const string Name = "F";

    /// <summary>How the program comes to the file.</summary>
    public enum By { Link, Chain, DirectoryLink }

    private sealed record Place(string Target, string Link, By By)
    {
        /// <summary>The link that the name or its directory is.</summary>
        internal string TheLink => By is By.DirectoryLink ? Path.GetDirectoryName(Link)! : Link;

        internal bool IsLinkThere => new FileInfo(TheLink).LinkTarget is not null;
    }

    /// <summary>A file, or its directory alone, and a name for it in another directory.</summary>
    private static void In(By by, Action<Place> body)
    {
        string dir = ScratchDirectory.Create("linked-");
        string other = Path.Combine(dir, "other");
        try
        {
            Directory.CreateDirectory(Path.Combine(dir, "own"));
            string target = Path.Combine(dir, "own", "target.dat"), link = Path.Combine(other, "link.dat");
            if (by is By.DirectoryLink)
            {
                Directory.CreateSymbolicLink(other, "own");
                link = Path.Combine(other, "target.dat");
            }
            else
            {
                Directory.CreateDirectory(other);
                string first = Path.Combine("..", "own", "target.dat");
                if (by is By.Chain)
                {
                    File.CreateSymbolicLink(Path.Combine(dir, "next.dat"), Path.Combine("own", "target.dat"));
                    first = Path.Combine(dir, "next.dat");
                }
                File.CreateSymbolicLink(link, first);
            }
            body(new(target, link, by));
            Assert.Equal([], Directory.EnumerateFileSystemEntries(dir, ".w*", new EnumerationOptions { RecurseSubdirectories = true, AttributesToSkip = 0 }));   // no lock or log stays
        }
        finally
        {
            if (by is By.DirectoryLink) Directory.Delete(other);
            ScratchDirectory.Remove(dir);
        }
    }

    private static FileRegistry Unit(string host, FileOrg org, bool isCovered, string name = Name, FileRegistry? into = null, bool optional = false)
    {
        var reg = into ?? new FileRegistry();
        Register(reg, name, host, org, optional: optional, access: AccessFor(org is FileOrg.Sequential ? FileOpenMode.Extend : FileOpenMode.IO));
        if (isCovered) reg.Transactions.RegisterCommitControl(name);
        return reg;
    }

    private static string OpenAs(FileRegistry reg, FileOpenMode mode, string name = Name)
    {
        reg.OpenStatic(name, mode);
        return reg.Status(name);
    }

    /// <summary>The records that a program finds by <paramref name="host"/>, or the status of its OPEN.</summary>
    private static string Found(string host, FileOrg org)
    {
        var reader = new FileRegistry();
        Register(reader, "R", host, org);
        string status = OpenAs(reader, FileOpenMode.Input, "R");
        if (status == "00")
        {
            var records = new List<string>();
            while ((status = ReadNext(reader, "R", out string record)) == "00") records.Add(record[4..].TrimEnd());
            Assert.Equal("10", status);
            status = string.Join(' ', records);
        }
        reader.CloseAll();
        return status;
    }

    private static FileOpenMode Adds(FileOrg org) => org is FileOrg.Sequential ? FileOpenMode.Extend : FileOpenMode.IO;

    public static TheoryData<FileOrg, By, bool, bool> Contents()
    {
        var all = new TheoryData<FileOrg, By, bool, bool>();
        foreach (var org in Enum.GetValues<FileOrg>())
            foreach (var by in Enum.GetValues<By>())
                foreach (bool isCovered in new[] { false, true })
                    foreach (bool isOfAnotherKind in new[] { false, true }) all.Add(org, by, isCovered, isOfAnotherKind);
        return all;
    }

    /// <summary>The link stays and leads to the new content, also where the file held something else than such a file.</summary>
    [Theory]
    [MemberData(nameof(Contents))]
    public void An_open_output_gives_the_file_that_the_link_names_new_content(FileOrg org, By by, bool isCovered, bool isOfAnotherKind) => In(by, place =>
    {
        if (isOfAnotherKind) File.WriteAllText(place.Target, "a text\n");
        else Seed(place.Target, org, ["old1", "old2"]);
        var reg = Unit(place.Link, org, isCovered);
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, Name, org, 1, "new1"));
        if (isCovered) Assert.Null(reg.Transactions.Commit());
        reg.CloseAll();
        Assert.Equal("new1", Found(place.Target, org));
        Assert.Equal("new1", Found(place.Link, org));
        Assert.True(place.IsLinkThere);
        Assert.Null(new FileInfo(place.Target).LinkTarget);
    });

    public static TheoryData<FileOrg, By> OrgsBy()
    {
        var all = new TheoryData<FileOrg, By>();
        foreach (var org in Enum.GetValues<FileOrg>())
            foreach (var by in Enum.GetValues<By>()) all.Add(org, by);
        return all;
    }

    /// <summary>A link that leads to another file since the last OPEN: this OPEN is of that file, and what the transaction did to the first one is committed there.</summary>
    [Theory]
    [MemberData(nameof(OrgsBy))]
    public void Each_open_follows_the_link_as_it_is_then(FileOrg org, By by)
    {
        foreach (bool isCovered in new[] { false, true })
            In(by, place =>
            {
                string second = Directory.CreateDirectory(Path.Combine(Path.GetDirectoryName(place.Target)!, "..", "second")).FullName;
                string other = Path.Combine(second, "target.dat");
                Seed(place.Target, org, ["one1"]);
                Seed(other, org, ["two1"]);
                var reg = Unit(place.Link, org, isCovered);
                foreach (bool isSecond in new[] { false, true })
                {
                    if (isSecond)
                    {
                        if (by is By.DirectoryLink) Directory.Delete(place.TheLink);
                        else File.Delete(place.TheLink);
                        if (by is By.DirectoryLink) Directory.CreateSymbolicLink(place.TheLink, second);
                        else File.CreateSymbolicLink(place.TheLink, other);
                    }
                    Assert.Equal("00", OpenAs(reg, Adds(org)));
                    Assert.Equal("00", Write(reg, Name, org, 2, isSecond ? "two2" : "one2"));
                    reg.Close(Name);
                    Assert.Equal("00", reg.Status(Name));
                }
                if (isCovered) Assert.Null(reg.Transactions.Commit());
                reg.CloseAll();
                Assert.Equal("one1 one2", Found(place.Target, org));
                Assert.Equal("two1 two2", Found(other, org));
            });
    }

    /// <summary>Links that lead in a circle, of the file or of its directory: the host cannot open such a path, and nobody walks for ever. '30' (§2023:9.1.13.6 GR1), and the links stay.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential)]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void Links_in_a_circle_are_a_permanent_error_for_every_statement(FileOrg org)
    {
        string dir = ScratchDirectory.Create("circle-");
        string one = Path.Combine(dir, "one"), two = Path.Combine(dir, "two");
        try
        {
            File.CreateSymbolicLink(Path.Combine(dir, "a.dat"), "b.dat");
            File.CreateSymbolicLink(Path.Combine(dir, "b.dat"), "a.dat");
            Directory.CreateSymbolicLink(one, two);
            Directory.CreateSymbolicLink(two, one);
            foreach (string host in new[] { Path.Combine(dir, "a.dat"), Path.Combine(one, "f.dat") })
                foreach (bool isCovered in new[] { false, true })
                {
                    foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Output, FileOpenMode.Extend })
                    {
                        var reg = new FileRegistry();
                        Register(reg, Name, host, org, access: AccessFor(mode));
                        if (isCovered) reg.Transactions.RegisterCommitControl(Name);
                        Assert.Equal("30", OpenAs(reg, mode));
                        reg.CloseAll();
                    }
                    Assert.Equal("30", Unit(host, org, isCovered).DeleteFile(Name));
                }
            Assert.Equal(["a.dat", "b.dat", "one", "two"], Directory.EnumerateFileSystemEntries(dir).Select(Path.GetFileName).Order(StringComparer.Ordinal));
        }
        finally
        {
            foreach (string link in new[] { one, two })
                if (OperatingSystem.IsWindows()) Directory.Delete(link);
                else File.Delete(link);
            ScratchDirectory.Remove(dir);
        }
    }

    // ── One file by both names ───────────────────────────────────────────────────────────────────────────────────

    /// <summary>A program that has the file by the link keeps another one from it that comes by the file's own name, and the other way round: '61' (§2023:9.1.13.9 GR1).</summary>
    [Theory]
    [MemberData(nameof(OrgsBy))]
    public void A_file_lock_holds_by_every_name(FileOrg org, By by) => In(by, place =>
    {
        Seed(place.Target, org, ["one1"]);
        foreach (bool isLinkFirst in new[] { true, false })
        {
            var (mine, yours) = isLinkFirst ? (place.Link, place.Target) : (place.Target, place.Link);
            var holds = new FileRegistry();
            Register(holds, Name, mine, org, sharing: FileSharing.NoOther, lockMode: LockModeRequiredBy(FileSharing.NoOther));
            Assert.Equal("00", OpenAs(holds, FileOpenMode.Input));
            Assert.Equal("61", Found(yours, org));
            // In one run unit the table of the open files answers.
            Unit(yours, org, isCovered: false, name: "G", into: holds);
            Assert.Equal("61", OpenAs(holds, FileOpenMode.Input, "G"));
            Assert.Equal("62", holds.DeleteFile("G"));
            holds.CloseAll();
        }
        Assert.Equal("one1", Found(place.Target, org));
        Assert.True(place.IsLinkThere);
    });

    /// <summary>A program by the one name dies at every operation of its COMMIT, and the next one comes by the other name. It finds all of the COMMIT or nothing of it, and all when it was told. (A
    /// relative or indexed file has its transaction in itself, whatever it is called.)</summary>
    [Theory]
    [InlineData(By.Link)]
    [InlineData(By.Chain)]
    [InlineData(By.DirectoryLink)]
    public void What_a_dead_program_left_is_ended_by_whoever_comes_by_another_name(By by)
    {
        const FileOrg org = FileOrg.Sequential;
        foreach (bool isLinkFirst in new[] { true, false })
            Sweep(by, place => Seed(place.Target, org, ["one1"]), (place, dies) =>
            {
                Unit(isLinkFirst ? place.Link : place.Target, org, isCovered: true, into: dies);
                Assert.Equal("00", OpenAs(dies, Adds(org)));
                Assert.Equal("00", Write(dies, Name, org, 2, "one2"));
                Assert.Equal("00", Write(dies, Name, org, 3, "one3"));
            }, (place, isDecided) =>
            {
                string found = Found(isLinkFirst ? place.Target : place.Link, org);
                Assert.True(found == "one1 one2 one3" || (!isDecided && found == "one1"), found);
                Assert.Equal(found, Found(isLinkFirst ? place.Link : place.Target, org));
            });
    }

    /// <summary>The same with a program that has the file open by its own name all the while, and adds a record after the death.</summary>
    [Theory]
    [InlineData(By.Link)]
    [InlineData(By.DirectoryLink)]
    public void A_living_program_by_the_other_name_goes_on_behind_what_the_dead_one_left(By by)
    {
        const FileOrg org = FileOrg.Sequential;
        FileRegistry? lives = null;
        Sweep(by, place => Seed(place.Target, org, ["one1"]), (place, dies) =>
        {
            lives = Unit(place.Target, org, isCovered: true);
            Assert.Equal("00", OpenAs(lives, FileOpenMode.Extend));
            Unit(place.Link, org, isCovered: true, into: dies);
            Assert.Equal("00", OpenAs(dies, FileOpenMode.Extend));
            Assert.Equal("00", Write(dies, Name, org, 2, "one2"));
            Assert.Equal("00", Write(dies, Name, org, 3, "one3"));
        }, (place, isDecided) =>
        {
            Assert.Equal("00", Write(lives!, Name, org, 4, "liv4"));
            Assert.Null(lives!.Transactions.Commit());
            lives.CloseAll();
            string found = Found(place.Link, org);
            Assert.True(found == "one1 one2 one3 liv4" || (!isDecided && found == "one1 liv4"), found);
        }, Fault.Die);
    }

    /// <summary>The same for a COMMIT that makes the file, through a link that leads to none: the file is there whole, or it is not there and the link is.</summary>
    [Theory]
    [MemberData(nameof(OrgsBy))]
    public void A_file_that_a_dead_program_made_through_a_link_is_whole_or_not_there(FileOrg org, By by) =>
        Sweep(by, static _ => { }, (place, dies) =>
        {
            Unit(place.Link, org, isCovered: true, into: dies);
            Assert.Equal("00", OpenAs(dies, FileOpenMode.Output));
            Assert.Equal("00", Write(dies, Name, org, 1, "one1"));
        }, (place, isDecided) =>
        {
            string found = Found(place.Target, org);
            Assert.True(found == "one1" || (!isDecided && found is "35" or ""), found);
            Assert.Equal(found, Found(place.Link, org));
            Assert.True(place.IsLinkThere);
        });

    /// <summary>Run a transaction to its COMMIT again and again, and let the run unit die, or the power fail, at each of its operations.</summary>
    /// <param name="by">How the program comes to the file.</param>
    /// <param name="prepare">Makes what is there before.</param>
    /// <param name="act">The transaction up to its COMMIT.</param>
    /// <param name="check">Looks at what is left, told whether the COMMIT was successful.</param>
    /// <param name="faults">The faults; none given: all three.</param>
    private static void Sweep(By by, Action<Place> prepare, Action<Place, FileRegistry> act, Action<Place, bool> check, params Fault[] faults)
    {
        foreach (var fault in faults is [] ? [Fault.Die, Fault.Power, Fault.PowerKeepingData] : faults)
        {
            int operations = 1;
            for (int at = 1; at <= operations; at++)
                In(by, place =>
                {
                    prepare(place);
                    var medium = new FaultHostMedium(fault, at);
                    bool isTold = false;
                    FileRegistry? dies = null;
                    try
                    {
                        act(place, dies = new FileRegistry { Medium = medium });
                        isTold = dies.Transactions.Commit() is null;
                    }
                    catch (FaultHostMedium.Death) { }
                    try { dies!.CloseAll(); }   // of a dead run unit the handles only
                    catch (FaultHostMedium.Death) { }
                    operations = medium.Fired ? at + 1 : at;
                    check(place, isTold);
                });
            Assert.True(operations > 2, "the sweep has met no operation");
        }
    }

    // ── DELETE FILE ──────────────────────────────────────────────────────────────────────────────────────────────

    public static TheoryData<FileOrg, By, bool> Deletions()
    {
        var all = new TheoryData<FileOrg, By, bool>();
        foreach (var org in Enum.GetValues<FileOrg>())
            foreach (var by in Enum.GetValues<By>())
                foreach (bool isCovered in new[] { false, true }) all.Add(org, by, isCovered);
        return all;
    }

    /// <summary>The name goes: a symbolic link, and the file that it led to stays; through a link to the directory the name is the file's own. Under commit control it goes with the COMMIT, and a ROLLBACK
    /// leaves it (§2023:14.9.10.4 GR15, NOTE).</summary>
    [Theory]
    [MemberData(nameof(Deletions))]
    public void A_delete_file_removes_the_name(FileOrg org, By by, bool isCovered) => In(by, place =>
    {
        Seed(place.Target, org, ["one1"]);
        var reg = Unit(place.Link, org, isCovered);
        if (isCovered)
        {
            Assert.Equal("00", reg.DeleteFile(Name));
            Assert.Null(reg.Transactions.Rollback());
            Assert.Equal("one1", Found(place.Link, org));
        }
        Assert.Equal("00", reg.DeleteFile(Name));
        Assert.Equal("05", reg.DeleteFile(Name));
        Assert.Equal("35", OpenAs(reg, FileOpenMode.Input));
        if (isCovered)
        {
            Assert.Equal("61", Found(place.Target, org));
            Assert.Equal("61", Found(place.Link, org));
            Assert.Null(reg.Transactions.Commit());
        }
        reg.CloseAll();
        Assert.Equal("35", Found(place.Link, org));
        Assert.Equal(by is By.DirectoryLink ? "35" : "one1", Found(place.Target, org));
        Assert.Equal(by is By.DirectoryLink, place.IsLinkThere);
        Assert.Equal(by is By.DirectoryLink, !File.Exists(place.Target));
    });

    /// <summary>Until the COMMIT that removes the link the transaction holds the file, also against its own connector by another name, and a RETRY does not wait for what only the run unit itself can
    /// release (§2023:14.7.9.3 GR3).</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, false)]
    [InlineData(FileOrg.Sequential, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_file_whose_link_the_transaction_removes_is_held_until_the_commit(FileOrg org, bool isOtherCovered) => In(By.Link, place =>
    {
        Seed(place.Target, org, ["one1"]);
        var reg = Unit(place.Link, org, isCovered: true);
        Unit(place.Target, org, isOtherCovered, name: "G", into: reg);
        Assert.Equal("00", reg.DeleteFile(Name));
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.Output })
        {
            if (org is not FileOrg.Sequential && mode is FileOpenMode.Output) continue;   // declared with another access mode
            reg.OpenShared("G", mode, hasSharingOverride: false, default, FileRetryKind.Forever, 0, OpenTapePhrase.None, place.Target, assignDynamic: false, page: null);
            Assert.Equal("61", reg.Status("G"));
        }
        Assert.Equal("62", reg.DeleteFile("G", FileRetryKind.Forever, 0));
        Assert.Null(reg.Transactions.Commit());
        Assert.False(place.IsLinkThere);
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Input, "G"));
        reg.CloseAll();
        Assert.Equal("one1", Found(place.Target, org));
    });

    /// <summary>The same by a hard link, whose path has nothing to do with the one that the transaction removes: the host keeps every other handle off, and nobody waits for that.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, false)]
    [InlineData(FileOrg.Sequential, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_retry_does_not_wait_for_a_file_that_the_transaction_removes_by_its_other_name(FileOrg org, bool isOtherCovered) => In(By.Link, place =>
    {
        Seed(place.Target, org, ["one1"]);
        string second = Path.Combine(Path.GetDirectoryName(place.Target)!, "second.dat");
        HardLink.Create(second, place.Target);
        var reg = Unit(place.Target, org, isCovered: true);
        Unit(second, org, isOtherCovered, name: "G", into: reg);
        Assert.Equal("00", reg.DeleteFile(Name));
        reg.OpenShared("G", FileOpenMode.Input, hasSharingOverride: false, default, FileRetryKind.Forever, 0, OpenTapePhrase.None, second, assignDynamic: false, page: null);
        Assert.Equal("61", reg.Status("G"));
        Assert.Equal("62", reg.DeleteFile("G", FileRetryKind.Forever, 0));
        Assert.Null(reg.Transactions.Commit());
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Input, "G"));
        reg.CloseAll();
        Assert.Equal("one1", Found(second, org));
    });

    /// <summary>To remove a file and make it again in one transaction is to give it new content, by a link too: the link stays.</summary>
    [Theory]
    [MemberData(nameof(Contents))]
    public void A_file_that_is_deleted_and_made_again_in_a_transaction_has_new_content(FileOrg org, By by, bool isCommitted, bool isOfAnotherKind) => In(by, place =>
    {
        const string Text = "a text\n";
        if (isOfAnotherKind) File.WriteAllText(place.Target, Text);
        else Seed(place.Target, org, ["old1", "old2"]);
        var reg = Unit(place.Link, org, isCovered: true);
        Assert.Equal("00", reg.DeleteFile(Name));
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, Name, org, 1, "new1"));
        Assert.Null(isCommitted ? reg.Transactions.Commit() : reg.Transactions.Rollback());
        reg.CloseAll();
        Assert.True(place.IsLinkThere);
        if (!isCommitted && isOfAnotherKind) Assert.Equal(Text, File.ReadAllText(place.Target));
        else Assert.Equal(isCommitted ? "new1" : "old1 old2", Found(place.Link, org));
    });

    /// <summary>After that OPEN the transaction removes the name again, by which the file goes back to what the last COMMIT left.</summary>
    [Theory]
    [MemberData(nameof(Contents))]
    public void A_link_that_is_deleted_after_new_content_leaves_the_file_as_it_was(FileOrg org, By by, bool isCommitted, bool isOfAnotherKind) => In(by, place =>
    {
        const string Text = "a text\n";
        if (isOfAnotherKind) File.WriteAllText(place.Target, Text);
        else Seed(place.Target, org, ["old1", "old2"]);
        var reg = Unit(place.Link, org, isCovered: true);
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, Name, org, 1, "new1"));
        reg.Close(Name);
        Assert.Equal("00", reg.DeleteFile(Name));
        Assert.Null(isCommitted ? reg.Transactions.Commit() : reg.Transactions.Rollback());
        reg.CloseAll();
        Assert.Equal(!isCommitted || by is By.DirectoryLink, place.IsLinkThere);
        if (isCommitted && by is By.DirectoryLink) Assert.False(File.Exists(place.Target));
        else if (isOfAnotherKind) Assert.Equal(Text, File.ReadAllText(place.Target));
        else Assert.Equal("old1 old2", Found(place.Target, org));
    });

    /// <summary>A file that the transaction made through a link and removed by it was never there for anybody: the COMMIT leaves neither, and the ROLLBACK the link (§2023:14.9.36.4 GR3).</summary>
    [Theory]
    [MemberData(nameof(Deletions))]
    public void A_file_that_is_made_and_deleted_through_the_link_is_not_there(FileOrg org, By by, bool isCommitted) => In(by, place =>
    {
        var reg = Unit(place.Link, org, isCovered: true);
        Assert.Equal("00", OpenAs(reg, FileOpenMode.Output));
        Assert.Equal("00", Write(reg, Name, org, 1, "one1"));
        reg.Close(Name);
        Assert.Equal("00", reg.DeleteFile(Name));
        Assert.Null(isCommitted ? reg.Transactions.Commit() : reg.Transactions.Rollback());
        reg.CloseAll();
        Assert.False(File.Exists(place.Target));
        Assert.Equal(!isCommitted || by is By.DirectoryLink, place.IsLinkThere);
    });

    /// <summary>The COMMIT of a DELETE FILE dies at each of its operations, and the next program comes by the file's own name or by the link. The file that the link led to is never touched; the link is
    /// gone when the COMMIT was told, and a program that comes by it finds it there or gone, and never goes on with a name that it has itself seen go.</summary>
    [Theory]
    [MemberData(nameof(OrgsBy))]
    public void A_removal_that_a_dead_program_left_removes_the_name_only(FileOrg org, By by)
    {
        foreach (bool comesByTheLink in new[] { false, true })
            Sweep(by, place => Seed(place.Target, org, ["one1"]), (place, dies) =>
            {
                Unit(place.Link, org, isCovered: true, into: dies);
                Assert.Equal("00", dies.DeleteFile(Name));
            }, (place, isDecided) =>
            {
                string byTheLink = comesByTheLink ? Found(place.Link, org) : "", byItsName = Found(place.Target, org);
                if (!comesByTheLink) byTheLink = Found(place.Link, org);
                Assert.True(byTheLink == "35" || (!isDecided && byTheLink == "one1"), byTheLink);
                Assert.Equal(by is By.DirectoryLink ? byTheLink : "one1", byItsName);
                if (by is not By.DirectoryLink) Assert.Equal(byTheLink == "one1", place.IsLinkThere);
            });
    }
}
