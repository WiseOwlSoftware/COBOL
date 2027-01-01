// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>What is asked of a store, or done to it, where no statement is: another run unit is at work between the question and what follows from its answer, and what the store does not have is not
/// taken for something that was done.</summary>
public sealed class WithoutTheMutexTests
{
    private static FileRegistry Registered(string host, FileOrg org, bool commits = false, int width = 8, FaultHostMedium? medium = null)
    {
        var reg = medium is null ? new FileRegistry() : new FileRegistry { Medium = medium };
        Register(reg, "F", host, org, FileSharing.AllOther, optional: true, recordWidth: width);
        if (commits) reg.Transactions.RegisterCommitControl("F");
        return reg;
    }

    private static FileRegistry Opened(string host, FileOrg org, FileOpenMode mode, bool commits = false, int width = 8, FaultHostMedium? medium = null)
    {
        var reg = Registered(host, org, commits, width, medium);
        reg.OpenStatic("F", mode);
        Assert.True(reg.Status("F") is "00" or "05", $"OPEN {mode}: {reg.Status("F")}");
        return reg;
    }

    private static string? ReadAgain(string host, FileOrg org, int n, int width = 8)
    {
        var reg = Opened(host, org, FileOpenMode.Input, width: width);
        string status = Read(reg, "F", org, n, out string record);
        reg.CloseAll();
        return status == "00" ? record : status;
    }

    /// <summary>A transaction that another run unit has rolled back, because its liveness byte was free for a moment, is not committed: the COMMIT says so, over one file or several, and after the ROLLBACK every file is as
    /// it was (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3).</summary>
    [Theory]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_transaction_that_is_not_there_any_more_was_not_committed(FileOrg org, bool isOneOfSeveral)
    {
        string directory = ScratchDirectory.Create("gone-"), first = Path.Combine(directory, "F.dat"), second = Path.Combine(directory, "G.dat");
        try
        {
            foreach (string path in new[] { first, second })
            {
                var made = Opened(path, org, FileOpenMode.Output);
                Assert.Equal("00", Write(made, "F", org, 1, "AAAA"));
                made.CloseAll();
            }
            var reg = Registered(first, org, commits: true);
            reg.OpenStatic("F", FileOpenMode.IO);
            if (isOneOfSeveral)
            {
                Register(reg, "G", second, org, FileSharing.AllOther);
                reg.Transactions.RegisterCommitControl("G");
                reg.OpenStatic("G", FileOpenMode.IO);
                Assert.Equal("00", reg.Status("G"));
            }
            Assert.Null(reg.Transactions.Commit());
            Assert.Equal("00", Rewrite(reg, "F", org, 1, "BBBB"));
            if (isOneOfSeveral) Assert.Equal("00", Rewrite(reg, "G", org, 1, "BBBB"));
            ((KeyedConnector)reg.Connectors["F"]).ReleaseLivenessForWitness();
            var other = Opened(first, org, FileOpenMode.IO);   // the OPEN rolls back what nobody seems to own
            other.CloseAll();
            Assert.NotNull(reg.Transactions.Commit());
            Assert.Null(reg.Transactions.Rollback());
            reg.CloseAll();
            Assert.Equal(Rec(1, "AAAA"), ReadAgain(first, org, 1));
            Assert.Equal(Rec(1, "AAAA"), ReadAgain(second, org, 1));
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>A COMMIT has given the file another record length, and only the log says so. A program with that length opens the file while another one writes so much that the log comes back to its first
    /// segments: the OPEN is successful at whatever read of the store the other one comes in between.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void Who_opens_a_file_with_its_new_attributes_is_not_refused_while_others_write(FileOrg org)
    {
        string directory = ScratchDirectory.Create("asked-"), path = Path.Combine(directory, "F.dat");
        try
        {
            bool cameBetween = true;
            for (int at = 1; cameBetween; at++)
            {
                File.Delete(path);
                var made = Opened(path, org, FileOpenMode.Output);
                Assert.Equal("00", Write(made, "F", org, 1, "AAAA"));
                made.CloseAll();
                var giving = Opened(path, org, FileOpenMode.Output, commits: true, width: 20);
                Assert.Equal("00", Write(giving, "F", org, 1, new string('B', 16)));
                giving.Close("F");   // its checkpoint comes before the COMMIT
                Assert.Null(giving.Transactions.Commit());
                giving.CloseAll();
                int reads = 0;
                cameBetween = false;
                Task? others = null;
                PageMediumObserver.AtPath = asked => new Asked(asked, () =>
                {
                    if (++reads != at) return;
                    cameBetween = true;
                    using (ExecutionContext.SuppressFlow()) others = Task.Run(() => WriteMuch(path, org));
                    others.Wait(TimeSpan.FromSeconds(1));   // they wait for the mutex, or are done
                });
                string status;
                var reg = Registered(path, org, width: 20);
                try
                {
                    reg.OpenStatic("F", FileOpenMode.Input);
                    status = reg.Status("F");
                }
                finally { PageMediumObserver.AtPath = null; }
                Assert.True(status == "00", $"read {at}: {status}");
                reg.CloseAll();
                others?.Wait();
                Assert.Equal(Rec(1, new string('B', 16)), ReadAgain(path, org, 1, width: 20));
                Assert.True(cameBetween || at > 1, "the store was not asked");
            }
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    private static void WriteMuch(string path, FileOrg org)
    {
        for (int i = 0; i < 6; i++)
        {
            var reg = Opened(path, org, FileOpenMode.IO, width: 20);
            for (int n = 2; n < 600; n++)
                Assert.Equal("00", i == 0 ? Write(reg, "F", org, n, new string('C', 16)) : Rewrite(reg, "F", org, n, new string((char)('C' + i), 16)));
            reg.CloseAll();
        }
    }

    /// <summary>The pages of the file, with something to do before each read.</summary>
    private sealed class Asked(string path, Action beforeRead) : IPageMedium
    {
        public long Length => new FileInfo(path).Length;

        public void Read(uint page, Span<byte> into) => ReadAt((long)page * into.Length, into);

        public void ReadAt(long offset, Span<byte> into)
        {
            beforeRead();
            using var file = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite);
            into[RandomAccess.Read(file.SafeFileHandle, into, offset)..].Clear();
        }

        public ILogView? Map(long offset, int length, int? storedFrom) => null;

        public void Write(uint page, ReadOnlySpan<byte> bytes) => throw Writes;

        public void WriteAt(long offset, ReadOnlySpan<byte> bytes) => throw Writes;

        public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => throw Writes;

        public void Allocate(long length) => throw Writes;

        public void SetLength(long length) => throw Writes;

        public void Sync() => throw Writes;

        private static InvalidOperationException Writes => new("a question writes nothing");
    }

    /// <summary>The ROLLBACK takes back the file that the transaction created. Another program comes at any operation of it, opens the file, adds a record and closes it: the record is there afterwards, or the
    /// program was told that it has none.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential)]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void A_record_that_another_program_adds_is_not_removed_with_the_created_file(FileOrg org)
    {
        string directory = ScratchDirectory.Create("created-"), path = Path.Combine(directory, "F.dat");
        try
        {
            bool came = true;
            for (int at = 1; came; at++)
            {
                File.Delete(path);
                came = false;
                int operations = 0;
                bool hasAdded = false;
                var medium = new FaultHostMedium();
                var reg = Opened(path, org, FileOpenMode.Output, commits: true, medium: medium);
                medium.WhenOperated = _ =>
                {
                    if (++operations != at) return;
                    came = true;
                    hasAdded = Adds(path, org);
                };
                _ = reg.Transactions.Rollback();
                medium.WhenOperated = null;
                reg.CloseAll();
                if (hasAdded) Assert.Equal(Rec(7, "MINE"), org is FileOrg.Sequential ? First(path) : ReadAgain(path, org, org is FileOrg.Relative ? 1 : 7));
            }
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    private static string First(string path)
    {
        Assert.True(File.Exists(path), "the file is gone");
        return File.ReadAllText(path);
    }

    private static bool Adds(string path, FileOrg org)
    {
        var reg = new FileRegistry();
        Register(reg, "F", path, org, FileSharing.AllOther, optional: true, access: FileAccessMode.Sequential);
        reg.OpenStatic("F", FileOpenMode.Extend);
        bool added = reg.Status("F") is "00" or "05" && Write(reg, "F", org, 7, "MINE") == "00";
        reg.CloseAll();
        return added;
    }
}
