// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// One COMMIT over a sequential, a relative and an indexed file: the changes of all three or of none (kb/Work PB3454), whatever happens inside it. The medium refuses one of the files from
/// any operation on; the run unit dies at any operation, with the power lost or not. Everything goes through the statements, so the test says nothing about how the COMMIT does it.
/// <para>What is expected: §2023:14.9.7.4 GR3, a COMMIT that ended applies the changes; §2023:9.1.18.5, a run unit that died without one leaves none of them; §2023:9.1.13.6 GR1, a refusal is
/// '30' on a file; §2023:14.6.13.1.3 GR8, the ROLLBACK that follows it.</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class CommitOverSeveralFilesTests
{
    private const int Plain = 0, Relative = 1, Indexed = 2;

    private static readonly string[] Names = ["P", "R", "I"];
    private static readonly FileOrg[] Orgs = [FileOrg.Sequential, FileOrg.Relative, FileOrg.Indexed];

    private static string Rec4(int n, string tail) => $"{n:0000}{tail}";

    private static readonly string[] Before = ["0001AAAA0002AAAA", "0001AAAA 0002AAAA", "0001AAAA 0002AAAA"];
    private static readonly string[] After = ["0001BBBB0002AAAA0003BBBB", "0001BBBB 0002AAAA 0003BBBB", "0001BBBB 0002AAAA 0003BBBB"];

    /// <summary>The three files, and what a run unit did to them when it died.</summary>
    private sealed class World : IDisposable
    {
        private readonly string _directory = ScratchDirectory.Create("cosf-");
        private readonly MemoryPageMedium[] _pages = [new(), new(), new()];

        internal string Host(int file) => Path.Combine(_directory, Names[file] + ".dat");

        internal World()
        {
            PageMediumObserver.AtPath = path => Array.FindIndex(Names, n => path == Path.GetFullPath(Path.Combine(_directory, n + ".dat"))) is > Plain and var file ? Pages(file, Guid.NewGuid().ToString("N")) : null;
            var seed = new RunUnit(this, covered: false, new FaultHostMedium(), FileOpenMode.Output);
            foreach (int file in new[] { Plain, Relative, Indexed })
                for (int n = 1; n <= 2; n++) Assert.Equal("00", Write(seed.Reg, Names[file], Orgs[file], n, "AAAA"));
            seed.Reg.CloseAll();
        }

        internal IPageMedium Pages(int file, string unit) => _pages[file].Open(unit);

        internal void LosePower(FaultHostMedium medium)
        {
            medium.FailPower();
            foreach (var pages in _pages) pages.PowerLoss();
        }

        /// <summary>What another program finds, which opens the files one after the other, <paramref name="first"/> first.</summary>
        internal string[] Found(int first)
        {
            var found = new string[3];
            for (int i = 0; i < 3; i++)
            {
                int file = (first + i) % 3;
                var next = new RunUnit(this, covered: false, new FaultHostMedium(), FileOpenMode.IO, only: file);
                found[file] = next.Contents(file);
                next.Reg.CloseAll();
            }
            return found;
        }

        /// <summary>What a transaction leaves beside the files.</summary>
        internal IEnumerable<string> Leftovers() =>
            Directory.EnumerateFileSystemEntries(_directory, "*", SearchOption.AllDirectories).Select(p => Path.GetFileName(p)!).Where(n => !n.EndsWith(".dat", StringComparison.Ordinal));

        public void Dispose()
        {
            PageMediumObserver.AtPath = null;
            ScratchDirectory.Remove(_directory);
        }
    }

    /// <summary>A run unit with the three files open. Every operation of any medium goes through <see cref="AtOperation"/> with the file it is for: the files that a transaction has beside them
    /// count as the sequential file's.</summary>
    private sealed class RunUnit
    {
        private readonly List<DyingPageMedium> _pages = [];

        internal FileRegistry Reg { get; }

        internal Action<int, string>? AtOperation { get; set; }

        internal RunUnit(World world, bool covered, FaultHostMedium medium, FileOpenMode mode, int? only = null)
        {
            medium.WhenOperated = op => AtOperation?.Invoke(Plain, op);
            Reg = new() { Medium = medium };
            foreach (int file in only is { } one ? [one] : new[] { Plain, Relative, Indexed })
            {
                string name = Names[file], host = world.Host(file);
                switch (file)
                {
                    case Plain:
                        Reg.Registration.Register(name, host, recordWidth: 8, lineSequential: false, optional: false, varyMin: -1, varyMax: -1);
                        break;
                    case Relative:
                        Reg.Registration.RegisterRelative(name, host, recordWidth: 8, optional: false, accessMode: FileAccessMode.Dynamic, relativeKeyDigits: 4, varyMin: -1, varyMax: -1);
                        break;
                    default:
                        Reg.Registration.RegisterIndexed(name, host, recordWidth: 8, optional: false, accessMode: FileAccessMode.Dynamic, primeKey: [new(0, 4)], varyMin: -1, varyMax: -1);
                        break;
                }
                if (covered) Reg.Transactions.RegisterCommitControl(name);
                if (file is not Plain)
                    PageMediumObserver.Value = _ =>
                    {
                        var pages = new DyingPageMedium(world.Pages(file, Guid.NewGuid().ToString("N")));
                        _pages.Add(pages);
                        return new RefusingPageMedium(pages, write: p => Asked(file, $"W{p}"), sync: () => Asked(file, "S"));
                    };
                try { Reg.OpenStatic(name, mode); }
                finally { PageMediumObserver.Value = null; }
                Assert.Equal("00", Reg.Status(name));
            }
        }

        private Exception? Asked(int file, string op)
        {
            try { AtOperation?.Invoke(file, op); }
            catch (IOException e) { return e; }
            return null;
        }

        /// <summary>Record 1 rewritten and record 3 added, in every file.</summary>
        internal void Change()
        {
            Assert.Equal("00", Reg.ReadShared("P", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out _));
            Assert.Equal("00", Reg.RewriteShared("P", TransferRecord.Undivided(Rec4(1, "BBBB")), -1, FileRecordLock.None, FileRetryKind.None, 0));
            Reg.Close("P");
            Reg.OpenStatic("P", FileOpenMode.Extend);
            Assert.Equal("00", Reg.Status("P"));
            Assert.Equal("00", Write(Reg, "P", FileOrg.Sequential, 3, "BBBB"));
            foreach (int file in new[] { Relative, Indexed })
            {
                Assert.Equal("00", Rewrite(Reg, Names[file], Orgs[file], 1, "BBBB"));
                Assert.Equal("00", Write(Reg, Names[file], Orgs[file], 3, "BBBB"));
            }
        }

        internal string Contents(int file)
        {
            if (file is Plain)
            {
                var all = new StringBuilder();
                string status;
                while ((status = Reg.ReadShared("P", previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string record)) == "00") all.Append(record);
                Assert.Equal("10", status);
                return all.ToString();
            }
            return string.Join(' ', Enumerable.Range(1, 5).Select(n => Read(Reg, Names[file], Orgs[file], n, out string image) == "00" ? image : null).Where(r => r is not null));
        }

        /// <summary>Nothing it does from now on reaches a medium, and its handles go with their locks.</summary>
        internal void Die(FaultHostMedium medium)
        {
            AtOperation = null;
            foreach (var pages in _pages) pages.DieAfter = pages.Writes;
            medium.Kill();
            try { Reg.CloseAll(); }
            catch (FaultHostMedium.Death) { }
        }
    }

    private static List<(int File, string Op)> OperationsOfTheCommit()
    {
        using var w = new World();
        var a = new RunUnit(w, covered: true, new FaultHostMedium(), FileOpenMode.IO);
        a.Change();
        var ops = new List<(int, string)>();
        a.AtOperation = (file, op) => ops.Add((file, op));
        Assert.Null(a.Reg.Transactions.Commit());
        a.AtOperation = null;
        a.Reg.CloseAll();
        Assert.Equal(After, w.Found(Plain));
        Assert.Empty(w.Leftovers());
        return ops;
    }

    [Theory]
    [InlineData(false, Plain)]
    [InlineData(false, Relative)]
    [InlineData(false, Indexed)]
    [InlineData(true, Plain)]
    [InlineData(true, Relative)]
    [InlineData(true, Indexed)]
    public void A_run_unit_that_dies_at_any_operation_leaves_all_of_it_or_none(bool losesPower, int foundFirst)
    {
        var ops = OperationsOfTheCommit();
        bool wasDecided = false;
        for (int at = 0; at < ops.Count; at++)
        {
            using var w = new World();
            var medium = new FaultHostMedium { LosesPower = losesPower };
            var a = new RunUnit(w, covered: true, medium, FileOpenMode.IO);
            a.Change();
            int seen = 0;
            bool isDead = false;
            a.AtOperation = (_, _) =>
            {
                if (seen++ < at && !isDead) return;
                isDead = true;
                throw new FaultHostMedium.Death();
            };
            Assert.Throws<FaultHostMedium.Death>(() => a.Reg.Transactions.Commit());
            a.Die(medium);
            if (losesPower) w.LosePower(medium);
            string where = $"dead at {at} of {ops.Count} ({Names[ops[at].File]} {ops[at].Op})";
            string[] found = w.Found(foundFirst);
            bool isDecided = found.SequenceEqual(After);
            Assert.True(isDecided || found.SequenceEqual(Before), $"{where}: {string.Join(" | ", found)}");
            Assert.True(isDecided || !wasDecided, $"{where}: an earlier death left the COMMIT decided");
            Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
            wasDecided = isDecided;
        }
        Assert.True(wasDecided, "a death at the last operation leaves the COMMIT decided");
    }

    /// <summary>File <paramref name="refused"/> refuses every operation from one on, until the COMMIT has answered or until the ROLLBACK after it has.</summary>
    [Theory]
    [InlineData(Plain, false)]
    [InlineData(Plain, true)]
    [InlineData(Relative, false)]
    [InlineData(Relative, true)]
    [InlineData(Indexed, false)]
    [InlineData(Indexed, true)]
    public void A_file_that_refuses_from_any_operation_on_stops_all_of_it_or_none(int refused, bool refusesTheRollback)
    {
        int count = OperationsOfTheCommit().Count(o => o.File == refused);
        Assert.True(count > 0);
        for (int at = 0; at < count; at++)
        {
            using var w = new World();
            var a = new RunUnit(w, covered: true, new FaultHostMedium(), FileOpenMode.IO);
            a.Change();
            int seen = 0;
            string first = "";
            a.AtOperation = (file, op) =>
            {
                if (file != refused || seen++ < at) return;
                if (first.Length == 0) first = op;
                throw new IOException($"the test medium refuses {op}");
            };
            string? told = a.Reg.Transactions.Commit(out bool isDecided);
            string where = $"{Names[refused]} refuses from {at} of {count} ({first}) on, told {told ?? "success"}, {(isDecided ? "decided" : "not decided")}";
            if (!refusesTheRollback) a.AtOperation = null;
            if (told is null) Assert.True(isDecided, where);
            else
            {
                Assert.True(a.Reg.Status(told) == "30", $"{where}: {a.Reg.Status(told)}");
                if (refused is not Plain) Assert.True(told == Names[refused], where);   // the sequential file's medium has the decision too, which is no file's own
                _ = a.Reg.Transactions.Rollback();
            }
            a.AtOperation = null;
            a.Reg.Transactions.EndTransactions(abnormal: told is not null);
            a.Reg.CloseAll();
            string[] found = w.Found(refused);
            Assert.True(found.SequenceEqual(isDecided ? After : Before), $"{where}: {string.Join(" | ", found)}");
            Assert.True(!w.Leftovers().Any(), $"{where}: {string.Join(", ", w.Leftovers())}");
        }
    }
}
