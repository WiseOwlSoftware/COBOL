// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// What a plain file is while a transaction on it stands: to the run unit whose transaction it is, the file with its changes (§2023:14.9.30.4 GR21, the next existing record, of which the ones it
/// wrote are the last: §2023:14.9.51.4 GR17); to everybody else, the file as the last COMMIT left it (§2023:9.1.18.3: a COMMIT is what makes changes permanent).
/// </summary>
[Trait("Host", "ReFS")]
public sealed class TransactionViewTests
{
    public enum Form { Fixed, Varying, Line, Relative }

    /// <summary>A run unit with connectors on one physical file, each of which admits every other (SHARING WITH ALL OTHER).</summary>
    private sealed class RunUnit(string host, Form form)
    {
        private readonly FileRegistry _files = new();

        internal RunUnit With(string name, FileOpenMode? mode, bool covered = true, bool optional = false, string opens = "00")
        {
            if (form is Form.Relative)
                _files.Registration.RegisterRelative(name, host, recordWidth: 4, optional, FileAccessMode.Sequential, relativeKeyDigits: 4, varyMin: -1, varyMax: -1, edition: 2023);
            else
                _files.Registration.Register(name, host, recordWidth: 4, lineSequential: form is Form.Line, optional: optional,
                varyMin: form is Form.Varying ? 1 : -1, varyMax: form is Form.Varying ? 4 : -1, edition: 2023);
            _files.Sharing.RegisterSharing(name, FileSharing.AllOther, FileHarness.LockModeRequiredBy(FileSharing.AllOther), multiple: false);
            if (covered) _files.Transactions.RegisterCommitControl(name);
            if (mode is { } opening) Assert.Equal(opens, Open(name, opening));
            return this;
        }

        internal string Write(string name, string record) =>
            _files.WriteShared(name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null);

        internal string Rewrite(string name, string record) =>
            _files.RewriteShared(name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0);

        internal string Read(string name, out string record, bool previous = false, bool ignoringLock = false)
        {
            string status = _files.ReadShared(name, previous, FileRecordLock.None, advancingOnLock: false, ignoringLock, FileRetryKind.None, 0, out record);
            record = record.TrimEnd();
            return status;
        }

        /// <summary>The records from here to the end.</summary>
        internal string Rest(string name, bool ignoringLock = false)
        {
            var records = new List<string>();
            string status;
            while ((status = Read(name, out string record, ignoringLock: ignoringLock)) == "00") records.Add(record);
            Assert.Equal("10", status);
            return string.Join(' ', records);
        }

        /// <summary>All the records, read by the connector that has the locks on them: closed and opened again.</summary>
        internal string Again(string name, bool isOpen = true)
        {
            if (isOpen) Assert.Equal("00", Close(name));
            _files.OpenStatic(name, FileOpenMode.Input);
            Assert.Equal("00", _files.Status(name));
            return Rest(name);
        }

        internal string Delete(string name) => _files.DeleteFile(name);

        internal void Commit() => Assert.Null(_files.Transactions.Commit());

        internal void Rollback() => Assert.Null(_files.Transactions.Rollback());

        internal string Open(string name, FileOpenMode mode)
        {
            _files.OpenStatic(name, mode);
            return _files.Status(name);
        }

        internal string Close(string name)
        {
            _files.Close(name);
            return _files.Status(name);
        }
    }

    private static byte[] Bytes(Form form, params string[] records)
    {
        var bytes = new List<byte>();
        foreach (string record in records)
        {
            if (form is Form.Varying)
            {
                byte[] head = new byte[4];
                BinaryPrimitives.WriteInt32LittleEndian(head, record.Length);
                bytes.AddRange(head);
            }
            bytes.AddRange(Encoding.Latin1.GetBytes(form is Form.Line ? record + Environment.NewLine : record));
        }
        return [.. bytes];
    }

    private static byte[] Content(string host)
    {
        using var file = new FileStream(host, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
        byte[] bytes = new byte[file.Length];
        file.ReadExactly(bytes);
        return bytes;
    }

    private static void OnAFile(byte[]? content, Action<string> body)
    {
        string directory = ScratchDirectory.Create("view-");
        try
        {
            string host = Path.Combine(directory, "f.dat");
            if (content is not null) File.WriteAllBytes(host, content);
            body(host);
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void The_run_unit_reads_what_it_wrote_behind_the_records_of_the_file_and_nobody_else_does(Form form)
    {
        byte[] before = Bytes(form, "AAAA", "BBBB");
        OnAFile(before, host =>
        {
            var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("R", FileOpenMode.Input).With("PLAIN", FileOpenMode.Input, covered: false);
            var other = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
            Assert.Equal("00", own.Write("W", "CCCC"));
            Assert.Equal("00", own.Write("W", "DDDD"));
            Assert.Equal(before, Content(host));
            Assert.Equal("AAAA BBBB", own.Rest("PLAIN"));
            Assert.Equal("AAAA BBBB", other.Rest("R"));
            Assert.Equal("AAAA BBBB CCCC DDDD", own.Rest("R"));
            // §2023:9.1.16: each READ under commit control locked its record, to every other connector and until the COMMIT.
            Assert.Equal("51", new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false).Read("R", out _));
        });
    }

    /// <summary>§2023:14.9.30.4 GR21: the previous record of the file as the run unit has it.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    public void Read_previous_goes_back_from_the_added_records_into_the_file(Form form) => OnAFile(Bytes(form, "AAAA", "BBBB"), host =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("R", FileOpenMode.Input);
        Assert.Equal("00", own.Write("W", "CCCC"));
        Assert.Equal("00", own.Write("W", "DDDD"));
        for (int i = 0; i < 4; i++) Assert.Equal("00", own.Read("R", out _));
        foreach (string expected in new[] { "CCCC", "BBBB", "AAAA" })
        {
            Assert.Equal("00", own.Read("R", out string record, previous: true));
            Assert.Equal(expected, record);
        }
        Assert.Equal("10", own.Read("R", out _, previous: true));
    });

    /// <summary>§2023:14.9.51.4 GR19: records of another connector have no defined order beside these. A reader that has not come to the end of the file finds them in it; to one that has, no record
    /// that it has read or will read changes its place.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void Records_that_others_add_meanwhile_move_nothing_under_a_reader(Form form) => OnAFile(Bytes(form, "AAAA"), host =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("R", FileOpenMode.Input);
        var other = new RunUnit(host, form).With("W", FileOpenMode.Extend, covered: false);
        Assert.Equal("00", own.Write("W", "MINE"));
        Assert.Equal("00", own.Write("W", "TOO "));
        Assert.Equal("00", own.Read("R", out string first));
        Assert.Equal("00", own.Read("R", out string second));
        Assert.Equal("00", other.Write("W", "THEM"));
        Assert.Equal("AAAA MINE TOO", $"{first} {second} {own.Rest("R")}");
        Assert.Equal(Bytes(form, "AAAA", "THEM"), Content(host));
    });

    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_reader_that_comes_later_finds_the_records_of_others_in_the_file(Form form) => OnAFile(Bytes(form, "AAAA"), host =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("R", FileOpenMode.Input);
        var other = new RunUnit(host, form).With("W", FileOpenMode.Extend, covered: false);
        Assert.Equal("00", own.Write("W", "MINE"));
        Assert.Equal("00", other.Write("W", "THEM"));
        Assert.Equal("00", own.Write("W", "TOO "));
        Assert.Equal("AAAA THEM MINE TOO", own.Rest("R"));
    });

    /// <summary>§2023:14.9.35.4 GR4 releases the record; the other run units get it with the COMMIT. Until then it is locked (§2023:9.1.16), and a READ IGNORING LOCK gives the record that the file has.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_rewritten_record_is_the_run_units_and_locked_to_everybody_else(Form form)
    {
        byte[] before = Bytes(form, "AAAA", "BBBB", "CCCC");
        OnAFile(before, host =>
        {
            var own = new RunUnit(host, form).With("U", FileOpenMode.IO);
            var other = new RunUnit(host, form).With("U", FileOpenMode.IO, covered: false).With("PEEK", FileOpenMode.Input, covered: false);
            Assert.Equal("00", own.Read("U", out _));
            Assert.Equal("00", own.Read("U", out _));
            Assert.Equal("00", own.Rewrite("U", "bbbb"));
            Assert.Equal("00", own.Read("U", out _));
            Assert.Equal(before, Content(host));
            Assert.Equal("AAAA bbbb CCCC", own.Again("U"));
            Assert.Equal("51", other.Read("U", out _));                                       // record 1: its READ under commit control locked it
            Assert.Equal("AAAA BBBB CCCC", other.Rest("PEEK", ignoringLock: true));
        });
    }

    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_record_the_run_unit_added_can_be_rewritten(Form form)
    {
        byte[] before = Bytes(form, "AAAA");
        OnAFile(before, host =>
        {
            var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("U", FileOpenMode.IO);
            foreach (string record in new[] { "BBBB", "CCCC", "DDDD" }) Assert.Equal("00", own.Write("W", record));
            for (int i = 0; i < 3; i++) Assert.Equal("00", own.Read("U", out _));
            Assert.Equal("00", own.Rewrite("U", "cccc"));
            Assert.Equal("DDDD", own.Rest("U"));
            Assert.Equal("AAAA BBBB cccc DDDD", own.Again("U"));
            Assert.Equal(before, Content(host));
        });
    }

    /// <summary>§2023:9.1.7.2: the characters after the last delimiter are a record, and the record added is its successor (§2023:14.9.51.4 GR18).</summary>
    [Fact]
    public void A_record_added_behind_an_undelimited_line_is_a_record_of_its_own() => OnAFile("AAAA\nBB"u8.ToArray(), host =>
    {
        var own = new RunUnit(host, Form.Line).With("R", FileOpenMode.Input).With("W", FileOpenMode.Extend);
        Assert.Equal("00", own.Read("R", out _));
        Assert.Equal("00", own.Read("R", out string last));   // read to the end of the file before the record is there
        Assert.Equal("BB", last);
        Assert.Equal("00", own.Write("W", "CCCC"));
        Assert.Equal("CCCC", own.Rest("R"));
        Assert.Equal("AAAA BB CCCC", own.Again("R"));
        Assert.Equal("AAAA\nBB"u8.ToArray(), Content(host));
    });

    /// <summary>The same outside commit control, where the WRITE of another connector ends the line that a reader has read.</summary>
    [Fact]
    public void The_delimiter_that_comes_behind_a_line_already_read_is_no_record() => OnAFile("AAAA\nBB"u8.ToArray(), host =>
    {
        var own = new RunUnit(host, Form.Line).With("R", FileOpenMode.Input, covered: false).With("W", FileOpenMode.Extend, covered: false);
        Assert.Equal("00", own.Read("R", out _));
        Assert.Equal("00", own.Read("R", out _));
        Assert.Equal("00", own.Write("W", "CCCC"));
        Assert.Equal("CCCC", own.Rest("R"));
    });

    /// <summary>§2023:14.9.27.4 GR18: the OPEN creates the file, empty; its records come with the COMMIT, and the run unit reads them before.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_file_the_transaction_created_is_empty_until_the_commit(Form form) => OnAFile(null, host =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend, optional: true, opens: "05");
        Assert.Equal("00", own.Write("W", "AAAA"));
        Assert.Equal("00", own.Write("W", "BBBB"));
        Assert.Empty(Content(host));
        own.With("R", FileOpenMode.Input);
        Assert.Equal("AAAA BBBB", own.Rest("R"));
    });

    /// <summary>§2023:14.9.27.4 GR18: the file has no record after an OPEN OUTPUT, for the run unit. The bytes it had stay until the COMMIT, so a run unit that dies has lost none.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void Open_output_replaces_the_content_for_the_run_unit_and_leaves_the_file(Form form)
    {
        byte[] before = Bytes(form, "AAAA", "BBBB");
        OnAFile(before, host =>
        {
            var own = new RunUnit(host, form).With("W", FileOpenMode.Output);
            Assert.Equal("00", own.Write("W", "NEW1"));
            Assert.Equal("00", own.Close("W"));
            own.With("X", FileOpenMode.Extend);
            Assert.Equal("00", own.Write("X", "NEW2"));
            own.With("R", FileOpenMode.Input);
            Assert.Equal("NEW1 NEW2", own.Rest("R"));
            Assert.Equal(before, Content(host));
        });
    }

    // ── DELETE FILE ──

    /// <summary>A file with the records AAAA and BBBB.</summary>
    private static void OnAFileOfTwo(Form form, Action<string, byte[]> body) => OnAFile(form is Form.Relative ? null : Bytes(form, "AAAA", "BBBB"), host =>
    {
        if (form is Form.Relative)
        {
            var maker = new RunUnit(host, form).With("M", FileOpenMode.Output, covered: false);
            foreach (string record in new[] { "AAAA", "BBBB" }) Assert.Equal("00", maker.Write("M", record));
            Assert.Equal("00", maker.Close("M"));
        }
        body(host, File.ReadAllBytes(host));
    });

    /// <summary>§2023:14.9.10.4 GR15's NOTE: the locking persists, and a rollback restores the file; so it is there, and nobody else gets it, until the COMMIT. To the run unit it is not present
    /// (§2023:9.1.13.6 GR5's '35', GR14's '05').</summary>
    [Theory]
    [InlineData(Form.Fixed, true)]
    [InlineData(Form.Fixed, false)]
    [InlineData(Form.Varying, true)]
    [InlineData(Form.Line, true)]
    [InlineData(Form.Relative, true)]
    [InlineData(Form.Relative, false)]
    public void A_deleted_file_is_gone_for_the_run_unit_and_held_from_everybody_else(Form form, bool wasOpen) => OnAFileOfTwo(form, (host, _) =>
    {
        var own = new RunUnit(host, form).With("F", mode: null).With("PLAIN", mode: null, covered: false);
        if (wasOpen)
        {
            Assert.Equal("00", own.Open("F", FileOpenMode.Input));
            Assert.Equal("00", own.Close("F"));
        }
        Assert.Equal("00", own.Delete("F"));
        Assert.True(File.Exists(host));
        Assert.Equal("05", own.Delete("F"));
        Assert.Equal("35", own.Open("F", FileOpenMode.Input));
        Assert.Equal("61", own.Open("PLAIN", FileOpenMode.Input));
        new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false, opens: "61");
        new RunUnit(host, form).With("W", FileOpenMode.Extend, covered: false, opens: "61");
    });

    /// <summary>GR15: <i>"The file is not deleted, and may be accessed"</i>.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void A_file_another_run_unit_has_open_is_not_deleted(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var other = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
        var own = new RunUnit(host, form).With("F", FileOpenMode.Input);
        Assert.Equal("00", own.Close("F"));
        Assert.Equal("62", own.Delete("F"));
        Assert.Equal("AAAA BBBB", other.Rest("R"));
        Assert.Equal("AAAA BBBB", own.Again("F", isOpen: false));
    });

    /// <summary>GR16: the statement that has no authority to delete the file is the one that is unsuccessful, not the COMMIT.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Relative)]
    public void A_file_that_may_not_be_deleted_is_refused_by_the_statement(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        if (!OperatingSystem.IsWindows() && Environment.IsPrivilegedProcess) return;   // the superuser may delete it
        var own = new RunUnit(host, form).With("F", FileOpenMode.Input);
        Assert.Equal("00", own.Close("F"));
        using (Refusing(host)) Assert.Equal("37", own.Delete("F"));
        Assert.Equal("AAAA BBBB", own.Again("F", isOpen: false));
    });

    private static Restored Refusing(string host)
    {
        if (OperatingSystem.IsWindows())
        {
            File.SetAttributes(host, FileAttributes.ReadOnly);
            return new(() => File.SetAttributes(host, FileAttributes.Normal));
        }
        string directory = Path.GetDirectoryName(host)!;
        var mode = File.GetUnixFileMode(directory);
        File.SetUnixFileMode(directory, UnixFileMode.UserRead | UnixFileMode.UserExecute);
        return new(() => { if (!OperatingSystem.IsWindows()) File.SetUnixFileMode(directory, mode); });
    }

    private sealed class Restored(Action restore) : IDisposable
    {
        public void Dispose() => restore();
    }

    /// <summary>§2023:14.9.27.4 GR17, GR18: the file is not present, so the OPEN creates it; what it had before is not in it.</summary>
    [Theory]
    [InlineData(Form.Fixed, FileOpenMode.Output)]
    [InlineData(Form.Varying, FileOpenMode.Output)]
    [InlineData(Form.Line, FileOpenMode.Output)]
    [InlineData(Form.Fixed, FileOpenMode.Extend)]
    [InlineData(Form.Line, FileOpenMode.Extend)]
    public void A_file_created_where_one_was_deleted_has_only_the_new_records(Form form, FileOpenMode mode) => OnAFileOfTwo(form, (host, before) =>
    {
        var own = new RunUnit(host, form).With("F", FileOpenMode.Input, optional: true);
        Assert.Equal("00", own.Close("F"));
        Assert.Equal("00", own.Delete("F"));
        Assert.Equal(mode is FileOpenMode.Output ? "00" : "05", own.Open("F", mode));
        Assert.Equal("00", own.Write("F", "NEW1"));
        Assert.Equal("NEW1", own.Again("F"));
        Assert.Equal(before, Content(host));
    });

    // ── COMMIT and ROLLBACK, and what the statements do after them ──

    /// <summary>§2023:14.9.7.4 GR3 makes the new content permanent and closes nothing: the connector goes on in the file. For a relative file that is another store than the one it wrote to
    /// before.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void An_output_file_is_written_on_after_each_commit(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Output);
        Assert.Equal("00", own.Write("W", "NEW1"));
        own.Commit();
        var other = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
        Assert.Equal("NEW1", other.Rest("R"));
        Assert.Equal("00", other.Close("R"));
        Assert.Equal("00", own.Write("W", "NEW2"));
        own.Commit();
        Assert.Equal("00", own.Write("W", "LOST"));
        own.Rollback();
        Assert.Equal("00", own.Write("W", "NEW3"));
        Assert.Equal("00", own.Close("W"));
        own.Commit();
        Assert.Equal("NEW1 NEW2 NEW3", other.Again("R", isOpen: false));
    });

    /// <summary>§2023:14.9.36.4 GR3: the file has the records it had, and the connector, which was not open at the last COMMIT, is closed.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void A_rollback_drops_the_new_content_and_closes_the_connector(Form form) => OnAFileOfTwo(form, (host, before) =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Output);
        Assert.Equal("00", own.Write("W", "NEW1"));
        own.Rollback();
        Assert.Equal("48", own.Write("W", "NEW2"));
        if (form is not Form.Relative) Assert.Equal(before, Content(host));   // a relative file's own statement log tells of the transaction and its end; its records are asked for next
        Assert.Equal("AAAA BBBB", own.Again("W", isOpen: false));
    });

    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void A_deleted_file_is_absent_after_the_commit_and_whole_after_the_rollback(Form form) => OnAFileOfTwo(form, (host, before) =>
    {
        var own = new RunUnit(host, form).With("F", FileOpenMode.Input);
        Assert.Equal("00", own.Close("F"));
        Assert.Equal("00", own.Delete("F"));
        own.Rollback();
        Assert.Equal(before, Content(host));
        Assert.Equal("AAAA BBBB", own.Again("F", isOpen: false));
        Assert.Equal("00", own.Close("F"));
        Assert.Equal("00", own.Delete("F"));
        own.Commit();
        Assert.False(File.Exists(host));
        Assert.Equal("35", own.Open("F", FileOpenMode.Input));
        Assert.Empty(Directory.GetFileSystemEntries(Path.GetDirectoryName(host)!));
    });

    /// <summary>A COMMIT is not among the statements that change the file position indicator (§2023:9.1.11). The reader stands in the records that waited for the COMMIT, which come into the file
    /// behind the ones that another run unit added meanwhile, and its next record is the one behind the last it read.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_reader_goes_on_behind_its_last_record_after_the_commit(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend).With("R", FileOpenMode.Input);
        foreach (string record in new[] { "NEW1", "NEW2", "NEW3" }) Assert.Equal("00", own.Write("W", record));
        foreach (string expected in new[] { "AAAA", "BBBB", "NEW1", "NEW2" })
        {
            Assert.Equal("00", own.Read("R", out string record));
            Assert.Equal(expected, record);
        }
        var other = new RunUnit(host, form).With("O", FileOpenMode.Extend, covered: false);
        Assert.Equal("00", other.Write("O", "OTHR"));
        own.Commit();
        Assert.Equal(Bytes(form, "AAAA", "BBBB", "OTHR", "NEW1", "NEW2", "NEW3"), Content(host));
        Assert.Equal("00", own.Write("W", "NEW4"));
        Assert.Equal("NEW3 NEW4", own.Rest("R"));
    });

    /// <summary>§2023:14.9.36.4 GR3: a connector that was open at the last COMMIT stays open, and the records the ROLLBACK took back are not there for it.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    public void A_writer_that_was_open_at_the_commit_adds_behind_the_committed_records_after_a_rollback(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Extend);
        Assert.Equal("00", own.Write("W", "NEW1"));
        own.Commit();
        Assert.Equal("00", own.Write("W", "LOST"));
        own.Rollback();
        Assert.Equal("00", own.Write("W", "NEW2"));
        own.Commit();
        Assert.Equal(Bytes(form, "AAAA", "BBBB", "NEW1", "NEW2"), Content(host));
    });

    // ── A connector that stands in the content that another run unit's COMMIT replaces ──

    /// <summary>What an OPEN OUTPUT under commit control leaves beside the file until the COMMIT. Returns the note's path, and the note by which others know that its run unit lives.</summary>
    private static (string Path, TransactionNote Living) NewContentWaits(string host)
    {
        var id = TransactionId.Draw();
        var living = TransactionNote.Create(HostMedium.Production, host, id);
        string note = ReplacementNote.PathOf(SidecarLockFiles.LockDirectoryOf(host), id);
        ReplacementNote.Create(HostMedium.Production, note);
        return (note, living);
    }

    /// <summary>What the COMMIT then does: it cuts the file, writes the new records and tells the note, with <see cref="HostRegionLocks.AppendByte"/> held; and the note goes.</summary>
    private static void Replace(string host, (string Path, TransactionNote Living) note, byte[] content)
    {
        using var file = new FileStream(host, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
        using var end = HostRegionLocks.OpenTheEnd(file, writable: true);
        if (end is not null) Assert.Equal(RegionLockResult.Ok, HostRegionLocks.HoldTheEnd(end, () => end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false)));
        file.SetLength(0);
        file.Write(content);
        file.Flush();
        ReplacementNote.Tell(HostMedium.Production, note.Path);
        end?.Release(HostRegionLocks.AppendByte);
        HostMedium.Production.RetireName(note.Path);
        Assert.False(File.Exists(note.Path));
        note.Living.Remove();
    }

    /// <summary>A ROLLBACK takes the note away and the content stays: the reader goes on in it.</summary>
    [Theory]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Fixed)]
    public void A_reader_goes_on_in_the_content_that_a_rollback_kept(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var note = NewContentWaits(host);
        var reader = new RunUnit(host, form).With("R", FileOpenMode.IO, covered: false);
        Assert.Equal("00", reader.Read("R", out string _));
        HostMedium.Production.RetireName(note.Path);
        Assert.Equal("00", reader.Rewrite("R", "XXXX"));
        Assert.Equal("BBBB", reader.Rest("R"));
        Assert.Equal(Bytes(form, "XXXX", "BBBB"), Content(host));
    });

    /// <summary>§2023:9.1.11: the file position indicator of a sequential file is the number of the current record, and no COMMIT changes it. §2023:14.9.30.4 GR21: a sequential READ makes the
    /// first existing record available whose number is greater. The records of the new content have other lengths, so the byte where the connector stood is inside one of them.</summary>
    [Theory]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Fixed)]
    public void A_reader_goes_on_with_the_next_record_number_of_the_new_content(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var note = NewContentWaits(host);
        var reader = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
        Assert.Equal("00", reader.Read("R", out string first));
        Assert.Equal("AAAA", first);
        string[] records = form is Form.Fixed ? ["NEW1", "NEW2", "NEW3"] : ["N1", "N", "NEW3"];
        Replace(host, note, Bytes(form, records));
        Assert.Equal($"{records[1]} {records[2]}", reader.Rest("R"));
        Assert.Equal("46", reader.Read("R", out string _));   // §2023:9.1.13.7 GR6 b): the READ before was unsuccessful
    });

    /// <summary>The new content has no record of a greater number: the at end condition (§2023:14.9.30.4 GR24).</summary>
    [Theory]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Fixed)]
    public void A_reader_behind_the_last_record_number_of_the_new_content_is_at_end(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var note = NewContentWaits(host);
        var reader = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
        Assert.Equal("00", reader.Read("R", out string _));
        Replace(host, note, Bytes(form, "NEW1"));
        Assert.Equal("10", reader.Read("R", out string _));
    });

    /// <summary>§2023:14.9.35.4 GR5: a REWRITE replaces the record that the last READ made available. That went with the old content, as every REWRITE went that came before the COMMIT: this one is
    /// successful like them, and the record that stands there now is not touched.</summary>
    [Theory]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Fixed)]
    public void A_rewrite_of_a_record_whose_content_was_replaced_changes_nothing(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var note = NewContentWaits(host);
        var updater = new RunUnit(host, form).With("U", FileOpenMode.IO, covered: false);
        Assert.Equal("00", updater.Read("U", out string _));
        byte[] content = Bytes(form, "NEW1", "NEW2");
        Replace(host, note, content);
        Assert.Equal("00", updater.Rewrite("U", "XXXX"));
        Assert.Equal(content, Content(host));
        Assert.Equal("NEW2", updater.Rest("U"));   // the file position indicator is still the record number of the READ
    });

    /// <summary>§2023:14.9.27.4 GR4, Table 19: beside a file open for OUTPUT under SHARING WITH ALL OTHER, an OPEN under the same for INPUT, I-O or EXTEND is a normal open, whatever the
    /// organization, and §2023:9.1.13.9 GR1 has no '61' for it.</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void Another_run_unit_opens_the_file_beside_an_output_that_waits_for_its_commit(Form form) => OnAFileOfTwo(form, (host, _) =>
    {
        var own = new RunUnit(host, form).With("W", FileOpenMode.Output);
        Assert.Equal("00", own.Write("W", "NEW1"));
        var other = new RunUnit(host, form).With("R", FileOpenMode.Input, covered: false);
        Assert.Equal("AAAA BBBB", other.Rest("R"));
        Assert.Equal("00", other.Close("R"));
        Assert.Equal("00", other.Open("R", FileOpenMode.IO));
        Assert.Equal("00", other.Close("R"));
        own.Commit();
        Assert.Equal("NEW1", other.Again("R", isOpen: false));
    });

    /// <summary>After a DELETE FILE of the transaction the file is not there for the run unit, whatever records it had changed before: an OPEN INPUT of an OPTIONAL file is '05' (§2023:9.1.13.2 GR4), and
    /// the first READ is at end (§2023:14.9.30.4 GR21).</summary>
    [Theory]
    [InlineData(Form.Fixed)]
    [InlineData(Form.Varying)]
    [InlineData(Form.Line)]
    [InlineData(Form.Relative)]
    public void An_optional_file_that_the_transaction_deleted_is_opened_as_absent(Form form) => OnAFileOfTwo(form, (host, before) =>
    {
        var own = new RunUnit(host, form).With("F", FileOpenMode.IO, optional: true);
        Assert.Equal("00", own.Read("F", out string _));
        Assert.Equal("00", own.Rewrite("F", "XXXX"));
        Assert.Equal("00", own.Close("F"));
        Assert.Equal("00", own.Delete("F"));
        Assert.Equal("05", own.Open("F", FileOpenMode.Input));
        Assert.Equal("10", own.Read("F", out string _));
        Assert.Equal("00", own.Close("F"));
        own.Rollback();
        Assert.Equal("AAAA BBBB", own.Again("F", isOpen: false));
    });
}
