// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// A CLOSE under commit control keeps the handle and the locks of a relative or indexed file until the COMMIT or ROLLBACK (§2023:14.9.7.4 GR4), and the run unit goes on with the file before that: it opens
/// it again in any mode, or removes it, and makes it anew. Whichever handle the transaction ends with, the file is open to the program afterwards as it was told, and no record that it writes is lost.
/// <para>Expected: §2023:14.9.7.4 GR3, the COMMIT applies the changes; §2023:14.9.36.4 GR3, the ROLLBACK restores the state at the last COMMIT; the NOTE under §2023:14.9.10.4 GR15, a removal too.</para>
/// </summary>
public sealed class KeptHandleTests
{
    public enum Then { Output, IO, Input, Remove, RemoveAndMakeAnew, OutputTwice, InputThenOutput }

    public static TheoryData<FileOrg, FileSharing?, Then, bool> Cases()
    {
        var cases = new TheoryData<FileOrg, FileSharing?, Then, bool>();
        foreach (var org in new[] { FileOrg.Relative, FileOrg.Indexed })
            foreach (var sharing in new FileSharing?[] { null, FileSharing.NoOther, FileSharing.ReadOnly, FileSharing.AllOther })
                foreach (var then in Enum.GetValues<Then>())
                    foreach (bool commits in new[] { true, false }) cases.Add(org, sharing, then, commits);
        return cases;
    }

    [Theory]
    [MemberData(nameof(Cases))]
    public void What_is_written_after_the_transaction_is_in_the_file(FileOrg org, FileSharing? sharing, Then then, bool commits)
    {
        string directory = ScratchDirectory.Create("kept-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var first = new FileRegistry();
            Register(first, "F", path, org, sharing: null);
            first.OpenStatic("F", FileOpenMode.Output);
            for (int n = 1; n <= 2; n++) Assert.Equal("00", Write(first, "F", org, n, "AAAA"));
            first.CloseAll();

            var reg = new FileRegistry();
            Register(reg, "F", path, org, sharing);
            reg.Transactions.RegisterCommitControl("F");
            var expected = new SortedDictionary<int, string> { [1] = "AAAA", [2] = "AAAA" };
            Open(FileOpenMode.IO);
            Assert.Equal("00", Rewrite(reg, "F", org, 1, "BBBB"));
            expected[1] = "BBBB";
            Close();
            switch (then)
            {
                case Then.Output: MakeAnew(3); break;
                case Then.IO: Open(FileOpenMode.IO); Add(3); break;
                case Then.Input: Open(FileOpenMode.Input); Assert.Equal("00", Read(reg, "F", org, 1, out string image)); Assert.Equal("0001BBBB", image); break;
                case Then.Remove: Remove(); break;
                case Then.RemoveAndMakeAnew: Remove(); MakeAnew(3); break;
                case Then.OutputTwice: MakeAnew(3); Close(); MakeAnew(4); break;
                case Then.InputThenOutput: Open(FileOpenMode.Input); Close(); MakeAnew(3); break;
            }
            if (commits) Assert.Null(reg.Transactions.Commit());
            else
            {
                Assert.Null(reg.Transactions.Rollback());
                expected = new() { [1] = "AAAA", [2] = "AAAA" };
            }
            bool isOpen = commits && then is not Then.Remove;   // a ROLLBACK closes what was not open at the last COMMIT (§2023:14.9.36.4 GR3)
            if (isOpen && then is not Then.Input) Add(5);
            if (isOpen) Close();
            Assert.Null(reg.Transactions.Commit());
            Open(then is Then.Remove && commits ? FileOpenMode.Output : FileOpenMode.IO);
            Add(6);
            Assert.Null(reg.Transactions.Commit());
            Add(7);
            reg.Transactions.EndTransactions(abnormal: false);
            reg.CloseAll();

            var next = new FileRegistry();
            Register(next, "F", path, org, sharing: null);
            next.OpenStatic("F", FileOpenMode.Input);
            Assert.Equal("00", next.Status("F"));
            var found = Enumerable.Range(1, 9).Select(n => Read(next, "F", org, n, out string image) == "00" ? image : null).Where(static r => r is not null);
            Assert.Equal(string.Join(' ', expected.Select(static r => $"{r.Key:0000}{r.Value}")), string.Join(' ', found));
            next.CloseAll();

            void Open(FileOpenMode mode)
            {
                reg.OpenStatic("F", mode);
                Assert.Equal("00", reg.Status("F"));
            }

            void Close()
            {
                reg.Close("F");
                Assert.Equal("00", reg.Status("F"));
            }

            void Add(int n)
            {
                Assert.Equal("00", Write(reg, "F", org, n, "CCCC"));
                expected[n] = "CCCC";
            }

            void Remove()
            {
                Assert.Equal("00", reg.DeleteFile("F"));
                expected.Clear();
            }

            void MakeAnew(int n)
            {
                Open(FileOpenMode.Output);
                expected.Clear();
                Add(n);
            }
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    public static TheoryData<FileOrg, FileSharing?, bool> Sharings()
    {
        var cases = new TheoryData<FileOrg, FileSharing?, bool>();
        foreach (var org in new[] { FileOrg.Relative, FileOrg.Indexed })
            foreach (var sharing in new FileSharing?[] { null, FileSharing.NoOther, FileSharing.ReadOnly, FileSharing.AllOther })
                foreach (bool commits in new[] { true, false }) cases.Add(org, sharing, commits);
        return cases;
    }

    /// <summary>The kept lock stands against another SELECT of the same file until the transaction ends (§2023:9.1.15, §2023:14.9.7.4 GR4): an OPEN is answered by Table 19, a DELETE FILE by the sharing
    /// conflict of §2023:14.9.10.4 GR15, and neither takes anything from the transaction.</summary>
    [Theory]
    [MemberData(nameof(Sharings))]
    public void Another_select_meets_the_kept_lock_until_the_transaction_ends(FileOrg org, FileSharing? sharing, bool commits)
    {
        string directory = ScratchDirectory.Create("kept-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var reg = new FileRegistry();
            foreach (string select in new[] { "F", "G" }) Register(reg, select, path, org, sharing);
            reg.OpenStatic("F", FileOpenMode.Output);
            Assert.Equal("00", Write(reg, "F", org, 1, "AAAA"));
            reg.Close("F");
            foreach (string select in new[] { "F", "G" }) reg.Transactions.RegisterCommitControl(select);

            reg.OpenStatic("F", FileOpenMode.IO);
            Assert.Equal("00", Rewrite(reg, "F", org, 1, "BBBB"));
            reg.Close("F");
            Assert.Equal("00", reg.Status("F"));

            bool admits = sharing is FileSharing.AllOther;   // the one sharing under which an I-O open admits another open of the same sharing
            Assert.Equal("61", StatusOfOpen(FileOpenMode.Output));
            foreach (var mode in new[] { FileOpenMode.IO, FileOpenMode.Input })
            {
                Assert.Equal(admits ? "00" : "61", StatusOfOpen(mode));
                if (admits) reg.Close("G");
            }
            Assert.Equal("62", reg.DeleteFile("G"));

            Assert.Null(commits ? reg.Transactions.Commit() : reg.Transactions.Rollback());
            Assert.Equal("00", StatusOfOpen(FileOpenMode.IO));
            Assert.Equal("00", Read(reg, "G", org, 1, out string image));
            Assert.Equal(commits ? "0001BBBB" : "0001AAAA", image);
            reg.Close("G");
            Assert.Null(reg.Transactions.Commit());
            Assert.Equal("00", reg.DeleteFile("G"));
            Assert.Null(reg.Transactions.Commit());
            Assert.False(File.Exists(path));
            reg.CloseAll();

            string StatusOfOpen(FileOpenMode mode)
            {
                reg.OpenStatic("G", mode);
                return reg.Status("G");
            }
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>An OPEN that another connector of the run unit refuses leaves the closed connector what its CLOSE kept (§2023:14.9.27.4 GR25), also when the OPEN has asked the host with the kept handle
    /// out of the way: the COMMIT or ROLLBACK that follows ends the transaction in the file, and a program outside meets the file lock until then.</summary>
    [Theory]
    [MemberData(nameof(Refusals))]
    public void An_open_that_is_refused_leaves_what_the_close_kept(FileOrg org, FileOpenMode other, bool commits)
    {
        string directory = ScratchDirectory.Create("kept-"), path = Path.Combine(directory, "F.dat");
        try
        {
            var reg = new FileRegistry();
            foreach (string select in new[] { "F", "G" }) Register(reg, select, path, org, FileSharing.AllOther);
            reg.OpenStatic("F", FileOpenMode.Output);
            Assert.Equal("00", Write(reg, "F", org, 1, "AAAA"));
            reg.Close("F");
            reg.Transactions.RegisterCommitControl("F");
            reg.OpenStatic("F", FileOpenMode.IO);
            Assert.Equal("00", Rewrite(reg, "F", org, 1, "BBBB"));
            reg.Close("F");
            reg.OpenStatic("G", other);
            Assert.Equal("00", reg.Status("G"));

            for (int again = 0; again < 2; again++)
            {
                reg.OpenStatic("F", FileOpenMode.Output);
                Assert.Equal("61", reg.Status("F"));
            }
            reg.Close("G");
            var outside = new FileRegistry();
            Register(outside, "F", path, org, FileSharing.AllOther);
            outside.OpenStatic("F", FileOpenMode.Output);
            Assert.Equal("61", outside.Status("F"));

            Assert.Null(commits ? reg.Transactions.Commit() : reg.Transactions.Rollback());
            outside.OpenStatic("F", FileOpenMode.IO);
            Assert.Equal("00", outside.Status("F"));
            Assert.Equal("00", Read(outside, "F", org, 1, out string image));
            Assert.Equal(commits ? "0001BBBB" : "0001AAAA", image);
            outside.CloseAll();
            reg.OpenStatic("F", FileOpenMode.Output);
            Assert.Equal("00", reg.Status("F"));
            Assert.Equal("00", Write(reg, "F", org, 2, "CCCC"));
            Assert.Null(reg.Transactions.Commit());
            Assert.Equal("00", Write(reg, "F", org, 3, "CCCC"));
            Assert.Null(reg.Transactions.Commit());
            reg.CloseAll();
            outside.OpenStatic("F", FileOpenMode.Input);
            Assert.Equal(["23", "00", "00"], Enumerable.Range(1, 3).Select(n => Read(outside, "F", org, n, out _)));
            outside.CloseAll();
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    public static TheoryData<FileOrg, FileOpenMode, bool> Refusals()
    {
        var cases = new TheoryData<FileOrg, FileOpenMode, bool>();
        foreach (var org in new[] { FileOrg.Relative, FileOrg.Indexed })
            foreach (var other in new[] { FileOpenMode.IO, FileOpenMode.Input })
                foreach (bool commits in new[] { true, false }) cases.Add(org, other, commits);
        return cases;
    }
}
