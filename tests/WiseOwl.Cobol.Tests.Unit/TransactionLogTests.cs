// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The log of a plain file as the next program finds it: torn, of another version, of a file that is somewhere else now, or after a refused sync. A COMMIT that has its whole section is brought into the
/// file (§2023:9.1.18.3), and one that has not leaves nothing (§2023:9.1.18.5).
/// </summary>
public sealed class TransactionLogTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("wolog").FullName;

    private string DataFile => Path.Combine(_directory, "DATA");

    private string Beside => SidecarLockFiles.LockDirectoryOf(DataFile);

    public void Dispose() => Directory.Delete(_directory, recursive: true);

    private string Contents(string? path = null)
    {
        using var file = new StreamReader(new FileStream(path ?? DataFile, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete), Encoding.Latin1);
        return file.ReadToEnd();
    }

    private IEnumerable<string> NamesBeside(string prefix) =>
        Directory.Exists(Beside) ? Directory.EnumerateFiles(Beside).Select(p => Path.GetFileName(p)!).Where(n => n.StartsWith(prefix, StringComparison.Ordinal)) : [];

    /// <summary>A run unit commits <c>dddd</c> and <c>eeee</c> to a file of three records and dies before a byte of them is in the file. Its log then.</summary>
    private string DieAfterTheDecision(string records = "aaaabbbbcccc")
    {
        File.WriteAllText(DataFile, records, Encoding.Latin1);
        var medium = new FaultHostMedium { WhenOperated = static o => { if (o == "write DATA") throw new FaultHostMedium.Death(); } };
        Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit("dddd", "eeee"));
        medium.Kill();
        Assert.Equal(records, Contents());
        return Path.Combine(Beside, Assert.Single(NamesBeside("log-")));
    }

    [Fact]
    public void A_log_that_ends_in_any_byte_has_the_whole_commit_or_nothing()
    {
        byte[] whole = File.ReadAllBytes(DieAfterTheDecision());
        string log = Path.Combine(Beside, Assert.Single(NamesBeside("log-")));
        var identity = HostFile.IdentityAt(DataFile);
        for (int length = 0; length <= whole.Length; length++)
        {
            Directory.CreateDirectory(Beside);
            File.WriteAllBytes(log, whole[..length]);
            using (var data = new FileStream(DataFile, FileMode.Open, FileAccess.Write)) data.SetLength(12);
            Assert.Equal(identity, HostFile.IdentityAt(DataFile));
            Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
            Assert.Equal(length == whole.Length ? "aaaabbbbccccddddeeee" : "aaaabbbbcccc", Contents());
            Assert.False(Directory.Exists(Beside));
        }
    }

    [Fact]
    public void A_log_of_another_version_is_left_and_the_file_cannot_be_used()
    {
        string log = DieAfterTheDecision();
        byte[] bytes = File.ReadAllBytes(log), unit = new byte[ChainedUnits.Overhead + 1];
        uint check = BitConverter.ToUInt32(bytes, bytes.Length - ChainedUnits.CheckBytes);
        ChainedUnits.Encode(unit, (byte)'!', ref check, [1]);
        File.WriteAllBytes(log, [.. bytes, .. unit]);
        Assert.Equal(PendingCommit.CannotBeFinished, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.Equal("aaaabbbbcccc", Contents());
        Assert.Equal(bytes.Length + unit.Length, new FileInfo(log).Length);
    }

    /// <summary>The name by which the COMMIT knew the file is gone, and the file is there by another (a hard link, or a new name): a COMMIT that was decided is not set aside while its file can be
    /// found.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_commit_goes_into_its_file_by_another_name(bool isAnotherFileAtThePath)
    {
        DieAfterTheDecision();
        string elsewhere = Path.Combine(_directory, "LINK");
        File.Move(DataFile, elsewhere);
        if (isAnotherFileAtThePath) File.WriteAllText(DataFile, "NEWS");
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.Equal("aaaabbbbccccddddeeee", Contents(elsewhere));
        Assert.Equal(isAnotherFileAtThePath ? "NEWS" : null, File.Exists(DataFile) ? Contents() : null);
        Assert.False(Directory.Exists(Beside));
    }

    /// <summary>The file is gone and another one is at its path: that one is left as it is, and what the COMMIT had is kept for the user.</summary>
    [Fact]
    public void A_commit_whose_file_is_gone_is_kept_beside_the_new_one()
    {
        DieAfterTheDecision();
        File.Delete(DataFile);
        File.WriteAllText(DataFile, "NEWS");
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.Equal("NEWS", Contents());
        Assert.Empty(NamesBeside("log-"));
        Assert.Contains("eeee", Contents(Path.Combine(Beside, Assert.Single(NamesBeside("orphan-")))));
    }

    /// <summary>A tool cuts the file after a COMMIT, and the run unit goes on: neither its next COMMIT nor the redo after a power failure brings back what the tool took away.</summary>
    [Fact]
    public void What_a_tool_cut_off_after_a_commit_does_not_come_back()
    {
        File.WriteAllText(DataFile, "aaaabbbbcccc");
        var a = new OneFileRunUnit(DataFile, new FaultHostMedium { LosesPower = true, On = new() });
        Assert.Equal(CommitProgress.Committed, a.Commit("dddd"));
        using (var tool = new FileStream(DataFile, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete)) tool.SetLength(8);
        Assert.Equal(CommitProgress.Committed, a.Commit("eeee"));
        Assert.Equal("aaaabbbbeeee", Contents());
        a.Medium.FailPower();
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = a.Medium.On }, DataFile));
        Assert.Equal("aaaabbbbeeee", Contents());
    }

    /// <summary>The host refuses the sync of the log in one run unit's COMMIT, and forgets what it had not written. Another run unit commits then, and the power fails: whatever was answered is there.</summary>
    [Fact]
    public void After_a_refused_sync_another_run_unit_writes_again_what_the_medium_may_lack()
    {
        File.WriteAllText(DataFile, "aaaabbbbcccc");
        bool refuses = false;
        var medium = new FaultHostMedium
        {
            LosesPower = true,
            On = new(),
            BeforeOperation = o =>
            {
                if (refuses && o == "sync DATA") throw new IOException("the test medium refuses a sync");
            },
        };
        var (a, b) = (new OneFileRunUnit(DataFile, medium), new OneFileRunUnit(DataFile, medium));
        Assert.Equal(CommitProgress.Committed, a.Commit("dddd"));
        Assert.Equal(CommitProgress.Committed, b.Commit("eeee"));
        refuses = true;
        Assert.Equal(CommitProgress.Refused, a.Commit(log => log.Rewritten(0, 1, "aaaa"u8, "AAAA"u8)));   // the sync of the file, before a record is rewritten in it
        refuses = false;
        Assert.Equal(CommitProgress.Committed, b.Commit(log => log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8)));
        a.Close();
        b.Close();
        medium.FailPower();
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
        Assert.Equal("aaaaBBBBccccddddeeee", Contents());
    }

    /// <summary>A log that has become long begins anew in the middle of the run unit's work, and what it held is on the medium.</summary>
    [Fact]
    public void A_long_log_begins_anew()
    {
        File.WriteAllText(DataFile, "aaaa");
        var a = new OneFileRunUnit(DataFile, new FaultHostMedium { LosesPower = true, On = new() });
        string record = new('x', 4 * 1024 * 1024);
        long longest = 0;
        for (int i = 0; i < 6; i++)
        {
            Assert.Equal(CommitProgress.Committed, a.Commit(record));
            longest = Math.Max(longest, new FileInfo(Path.Combine(Beside, Assert.Single(NamesBeside("log-")))).Length);
        }
        Assert.InRange(longest, 16 * 1024 * 1024, 22 * 1024 * 1024);
        Assert.InRange(new FileInfo(Path.Combine(Beside, Assert.Single(NamesBeside("log-")))).Length, 1, 9 * 1024 * 1024);
        a.Medium.FailPower();
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = a.Medium.On }, DataFile));
        Assert.Equal(4 + (6L * record.Length), new FileInfo(DataFile).Length);
    }

    /// <summary>Where another machine keeps the files, nobody here learns that it was started again, so each COMMIT brings the file itself to the medium.</summary>
    [Fact]
    public void On_a_volume_of_another_machine_each_commit_is_in_the_file_when_it_ends()
    {
        File.WriteAllText(DataFile, "aaaa");
        var a = new OneFileRunUnit(DataFile, new FaultHostMedium { LosesPower = true, On = new(), IsOnAnotherMachine = true });
        Assert.Equal(CommitProgress.Committed, a.Commit("bbbb"));
        int before = a.Medium.Log.Count;
        Assert.Equal(CommitProgress.Committed, a.Commit("cccc"));
        Assert.Equal(2, a.Medium.Log.Skip(before).Count(static o => o.StartsWith("sync ", StringComparison.Ordinal)));
        a.Medium.FailPower();
        Assert.Equal("aaaabbbbcccc", Contents());
    }

    /// <summary>The run unit has every record in the file and dies before the log says so. Another program, which was open since before, rewrites the last of them, to binary zeros: whoever finishes the
    /// COMMIT leaves that (§2023:14.9.35.4 GR4: the REWRITE was successful).</summary>
    [Fact]
    public void A_record_that_another_program_cleared_after_the_commit_stays_cleared()
    {
        File.WriteAllText(DataFile, "aaaa");
        bool isApplied = false;
        var medium = new FaultHostMedium
        {
            WhenOperated = o =>
            {
                if (o == "write DATA") isApplied = true;
                else if (isApplied && o.StartsWith("write log-", StringComparison.Ordinal) && Contents() == "aaaaddddeeee") throw new FaultHostMedium.Death();
            },
        };
        Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit("dddd", "eeee"));
        medium.Kill();
        using (var other = new FileStream(DataFile, FileMode.Open, FileAccess.Write))
        {
            other.Position = 8;
            other.Write(new byte[4]);
        }
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.Equal("aaaadddd\0\0\0\0", Contents());
    }

    /// <summary>The disk is full: the COMMIT gives its place at the end of the file back and is owed. The power fails, and another program adds a record there that is equal to the first of the COMMIT's. It
    /// is that program's: the file gets both.</summary>
    [Fact]
    public void An_equal_record_at_a_place_that_was_given_back_is_not_taken_for_the_commits()
    {
        File.WriteAllText(DataFile, "aaaa");
        int writes = 0;
        var medium = new FaultHostMedium
        {
            LosesPower = true,
            On = new(),
            BeforeOperation = o =>
            {
                if (o == "write DATA" && ++writes % 2 == 0) throw new IOException("the test medium has no room for the records");
            },
        };
        Assert.Equal(CommitProgress.Owed, new OneFileRunUnit(DataFile, medium).Commit("dddd", new string('e', 40)));
        Assert.Equal("aaaa", Contents());
        medium.FailPower();
        File.AppendAllText(DataFile, "dddd");
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
        Assert.Equal("aaaadddddddd" + new string('e', 40), Contents());
    }

    /// <summary>The same for a record that the COMMIT rewrote: a later REWRITE of another program stays (§2023:14.9.35.4 GR4).</summary>
    [Fact]
    public void A_record_that_another_program_rewrote_after_the_commit_stays_as_it_is()
    {
        File.WriteAllText(DataFile, "aaaabbbb");
        var medium = new FaultHostMedium
        {
            WhenOperated = o =>
            {
                if (o.StartsWith("write log-", StringComparison.Ordinal) && Contents() == "aaaaBBBBdddd") throw new FaultHostMedium.Death();
            },
        };
        Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit(log => log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8), "dddd"));
        medium.Kill();
        using (var other = new FileStream(DataFile, FileMode.Open, FileAccess.Write))
        {
            other.Position = 4;
            other.Write("ZZZZ"u8);
        }
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.Equal("aaaaZZZZdddd", Contents());
    }

    /// <summary>Another program added a record between two COMMITs, and the power fails. The place of the second COMMIT's record is behind that record, which the medium may lack: it comes back from the log,
    /// and no reader finds a record there that nobody wrote.</summary>
    [Theory]
    [InlineData(nameof(RecordFormKind.Fixed))]
    [InlineData(nameof(RecordFormKind.Lines))]
    [InlineData(nameof(RecordFormKind.Framed))]
    public void A_record_of_another_program_before_a_commit_comes_back_with_it(string form)
    {
        var kind = Enum.Parse<RecordFormKind>(form);
        File.WriteAllBytes(DataFile, OneFileRunUnit.Bytes(kind, "aaaa"));
        var a = new OneFileRunUnit(DataFile, new FaultHostMedium { LosesPower = true, On = new() }, kind);
        Assert.Equal(CommitProgress.Committed, a.Commit("dddd"));
        a.Medium.AnotherAppends(DataFile, OneFileRunUnit.Bytes(kind, "oooo"));
        Assert.Equal(CommitProgress.Committed, a.Commit("eeee"));
        a.Medium.FailPower();
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = a.Medium.On }, DataFile));
        Assert.Equal(OneFileRunUnit.Bytes(kind, "aaaa", "dddd", "oooo", "eeee"), File.ReadAllBytes(DataFile));
    }

    /// <summary>After a power failure the file is as long as the COMMIT made it and has zeros where its records belong, and a program that knows the file by another name writes its own record over the
    /// first. The COMMIT's records go behind that one, and what is left of their old place goes.</summary>
    [Fact]
    public void What_is_left_of_the_place_of_records_that_move_is_cut()
    {
        File.WriteAllText(DataFile, "aaaa");
        var medium = new FaultHostMedium { LosesPower = true, On = new(), WhenOperated = static o => { if (o == "write DATA") throw new FaultHostMedium.Death(); } };
        Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit("dddd", "eeee", "ffff"));
        medium.FailPower();
        using (var file = new FileStream(DataFile, FileMode.Open, FileAccess.Write))
        {
            file.Position = 4;
            file.Write("ZZZZ\0\0\0\0\0\0\0\0"u8);
        }
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
        Assert.Equal("aaaaZZZZddddeeeeffff", Contents());
    }

    /// <summary>After a power failure a record of the COMMIT is missing in its place, and behind it stands another program's, so that the COMMIT's later records move. The power fails a second time,
    /// anywhere in what the next program does about that: the record that was completed in its place is there as the moved ones are (§2023:9.1.18.3).</summary>
    [Fact]
    public void A_record_that_was_completed_survives_a_power_failure_while_others_move()
    {
        bool isOver = false;
        for (int at = 1; !isOver; at++)
        {
            File.WriteAllText(DataFile, "aaaa");
            var medium = new FaultHostMedium { LosesPower = true, On = new(), WhenOperated = static o => { if (o == "write DATA") throw new FaultHostMedium.Death(); } };
            Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit("dddd", "eeee", "ffff"));
            medium.FailPower();
            File.WriteAllText(DataFile, "aaaa\0\0\0\0ZZZZ");
            medium.Synced(DataFile, File.ReadAllBytes(DataFile));
            var next = new FaultHostMedium(FaultHostMedium.Fault.Power, at) { On = medium.On };
            try
            {
                Assert.Equal(PendingCommit.None, PendingCommits.Enter(next, DataFile));
                isOver = !next.Fired;
            }
            catch (FaultHostMedium.Death) { }
            next.Kill();
            Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
            Assert.True(Contents() == "aaaaddddZZZZeeeeffff", $"the power failed at {at}: {Contents()}");
        }
    }

    /// <summary>A run unit is killed before the sync that decides its COMMIT, and the next program finds the COMMIT in the operating system's memory only. The power fails anywhere in what that program does:
    /// the file has the whole COMMIT or nothing of it (§2023:9.1.18.3).</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_commit_that_only_memory_has_is_on_the_medium_before_the_file_changes(bool rewrites)
    {
        string after = rewrites ? "AAAABBBB" : "aaaabbbbddddeeee";
        string[] records = rewrites ? [] : ["dddd", "eeee"];
        Action<ChangeBuffer> change = log =>
        {
            if (!rewrites) return;
            log.Rewritten(0, 1, "aaaa"u8, "AAAA"u8);
            log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8);
        };
        bool isOver = false;
        for (int at = 1; !isOver; at++)
        {
            File.WriteAllText(DataFile, "aaaabbbb");
            var medium = new FaultHostMedium
            {
                LosesPower = true,
                On = new(),
                BeforeOperation = o => { if (o.StartsWith("sync log-", StringComparison.Ordinal)) throw new FaultHostMedium.Death(); },
            };
            Assert.Throws<FaultHostMedium.Death>(() => new OneFileRunUnit(DataFile, medium).Commit(change, records));
            medium.Kill();
            var next = new FaultHostMedium(FaultHostMedium.Fault.PowerKeepingData, at) { On = medium.On };
            try
            {
                Assert.Equal(PendingCommit.None, PendingCommits.Enter(next, DataFile));
                isOver = !next.Fired;
            }
            catch (FaultHostMedium.Death) { }
            next.Kill();
            Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
            Assert.True(Contents() == "aaaabbbb" || Contents() == after, $"the power failed at {at}: {Contents()}");
            Assert.False(Directory.Exists(Beside));
        }
        Assert.Equal(after, Contents());
    }

    /// <summary>The host refuses the note that the place for the records is made, and by then a program that knows the file by another name has read the first of them, binary zeros, and rewritten it. That
    /// REWRITE was successful, so its record stays (§2023:14.9.35.4 GR4): the place is not given back.</summary>
    [Fact]
    public void A_place_that_another_program_has_written_in_is_not_given_back()
    {
        File.WriteAllText(DataFile, "aaaa");
        bool isMade = false;
        var medium = new FaultHostMedium
        {
            WhenOperated = o => isMade |= o == "write DATA",
            BeforeOperation = o =>
            {
                if (!isMade || Contents().Length != 24 || !o.StartsWith("write log-", StringComparison.Ordinal) || Contents().Contains("ZZZZ", StringComparison.Ordinal)) return;
                using (var other = new FileStream(DataFile, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete))
                {
                    other.Position = 4;
                    other.Write("ZZZZ"u8);
                }
                throw new IOException("the test medium refuses the note");
            },
        };
        Assert.Equal(CommitProgress.Committed, new OneFileRunUnit(DataFile, medium).Commit("dddd", "eeee", "ffff", "gggg", "hhhh"));
        Assert.Equal("aaaaZZZZeeeeffffgggghhhh", Contents());
    }

    /// <summary>A place was given back and the sync of that is refused. Another program has added a longer line there, which the medium may have lost with the refused sync. Nobody writes a piece of that line
    /// again: after a power failure it is whole, or nothing but binary zeros is left of it.</summary>
    [Fact]
    public void A_piece_of_another_programs_record_is_not_written_again()
    {
        File.WriteAllText(DataFile, "aaaa\n");
        int writes = 0, syncs = 0;
        FaultHostMedium medium = null!;
        medium = new FaultHostMedium
        {
            LosesPower = true,
            On = new(),
            BeforeOperation = o =>
            {
                if (o == "write DATA" && ++writes == 2) throw new IOException("the test medium has no room for the record");
                if (writes != 2 || o != "sync DATA" || ++syncs != 1) return;
                medium.AnotherAppends(DataFile, "oooooo\n"u8.ToArray());
                throw new IOException("the test medium refuses a sync");
            },
        };
        var unit = new OneFileRunUnit(DataFile, medium, RecordFormKind.Lines);
        Assert.Equal(CommitProgress.Committed, unit.Commit("dd"));
        Assert.InRange(syncs, 1, int.MaxValue);
        Assert.Equal("aaaa\noooooo\ndd\n", Contents());
        medium.FailPower();
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
        Assert.True(Contents() is "aaaa\noooooo\ndd\n" or "aaaa\n\0\0\0\0\0\0\0dd\n", Contents().Replace('\0', '_'));
    }

    /// <summary>A run unit that died while it removed a name leaves it under another (Windows): the next program takes it away.</summary>
    [Fact]
    public void A_removal_that_was_not_finished_is_finished()
    {
        File.WriteAllText(DataFile, "aaaa");
        Directory.CreateDirectory(Beside);
        File.WriteAllText(Path.Combine(Beside, $"gone-{Guid.NewGuid():N}"), "");
        Assert.Equal(PendingCommit.None, PendingCommits.Enter(HostMedium.Production, DataFile));
        Assert.False(Directory.Exists(Beside));
    }
}
