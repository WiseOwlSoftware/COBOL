// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;
using Fault = WiseOwl.Cobol.Tests.Unit.FaultHostMedium.Fault;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// One COMMIT after the other on a file that other programs append to meanwhile: the log keeps them all until the file is closed, and only the log is made durable. What must hold after a death at any
/// operation: every COMMIT that was answered is in the file (§2023:14.9.7.4 GR3, <i>"permanently applies any changes"</i>), the one in progress is there whole or not at all (§2023:9.1.18.5), each
/// record once, and no record of another program is damaged. A program outside every transaction was promised nothing about a power failure, so what it wrote since the last COMMIT may be gone then.
/// </summary>
public sealed class SharedLogTests
{
    private const int Commits = 4, RecordsEach = 70;

    private static byte[] Bytes(string text) => Encoding.Latin1.GetBytes(text);

    /// <summary>A file of records of four bytes and the run unit that commits to it.</summary>
    private sealed class World : IDisposable
    {
        private readonly string _directory = Directory.CreateTempSubdirectory("wolog").FullName;
        private readonly FaultHostMedium _medium;
        private readonly bool _isShared;
        private RunUnitChanges _transaction;
        private bool _isOpen = true;

        internal World(FaultHostMedium medium, bool isShared)
        {
            (_medium, _isShared) = (medium, isShared);
            _transaction = NewRunUnit(medium);
            File.WriteAllBytes(FilePath, Bytes("aaaabbbbcccc"));
        }

        internal FaultHostMedium.Machine? Machine => _medium.On;

        private RunUnitChanges NewRunUnit(IHostMedium medium)
        {
            long order = 0;
            _isOpen = true;
            return new(medium, () => ++order) { IsInUse = _ => _isOpen };
        }

        internal string FilePath => Path.Combine(_directory, "FILE");

        /// <summary>COMMIT number <paramref name="number"/>: a record of the old ones, one that the COMMIT before added and one of the first COMMIT's are rewritten, and more are added.</summary>
        internal void Commit(int number, FaultHostMedium? medium = null)
        {
            var file = _transaction.Begin(FilePath, HostFile.IdentityAt(FilePath));
            file.AdmitsAnotherWriter = _isShared;
            file.Log.Form(new(RecordFormKind.Fixed, 4));
            string now = Contents();
            RewriteRecord(file.Log, now, 1, $"R{number:000}");
            if (now.IndexOf($"{number - 1}000", StringComparison.Ordinal) is > 0 and var earlier) RewriteRecord(file.Log, now, earlier / 4, $"{number - 1}00R");
            for (int i = 0; i < RecordsEach; i++) file.Log.Appended(Bytes($"{number}{i:000}"));
            var part = new LoggedCommitPart(medium ?? _medium, file, () => null, () => null, () => { });
            Assert.Equal(CommitProgress.Committed, new RunUnitCommit(medium ?? _medium, _transaction.Logs, _transaction.Id, [part]).Run());
            _transaction.End(file);
            _transaction.NextTransaction();
        }

        private static void RewriteRecord(ChangeBuffer log, string now, int record, string to) => log.Rewritten(4 * record, record + 1, Bytes(now.Substring(4 * record, 4)), Bytes(to));

        internal void Close()
        {
            _isOpen = false;
            _transaction.LeaveTheClosed();
        }

        internal string Contents() => Encoding.Latin1.GetString(File.ReadAllBytes(FilePath));

        /// <summary>Another program adds a record, which nothing makes durable.</summary>
        internal void AnotherAppends(int number) => _medium.AnotherAppends(FilePath, Bytes($"O{number:000}"));

        /// <summary>Another program adds a record after the death. The file may end in a part of one, which it fills up first.</summary>
        internal void AnotherComes()
        {
            using var file = new FileStream(FilePath, FileMode.Append, FileAccess.Write);
            file.Write(new byte[(int)((4 - (file.Position % 4)) % 4)]);
            file.Write("OOOO"u8);
        }

        internal PendingCommit Enter(IHostMedium medium) => PendingCommits.Enter(medium, FilePath);

        /// <summary>The next program opens the file, commits to it and closes it.</summary>
        internal void GoOn(int number)
        {
            var medium = new FaultHostMedium { On = Machine };
            _transaction = NewRunUnit(medium);
            Commit(number, medium);
            Close();
        }

        internal IEnumerable<string> Leftovers() => Directory.EnumerateDirectories(_directory).SelectMany(d => Directory.EnumerateFileSystemEntries(d).Prepend(d));

        public void Dispose() => Directory.Delete(_directory, recursive: true);
    }

    /// <summary>Run the COMMITs, with a record of another program before each and after the last. Returns how many were answered before the death.</summary>
    private static int Run(World w, bool othersWrite)
    {
        int answered = 0;
        try
        {
            for (int number = 1; number <= Commits; number++)
            {
                if (othersWrite) w.AnotherAppends(number);
                w.Commit(number);
                answered = number;
            }
            if (othersWrite) w.AnotherAppends(Commits + 1);
            w.Close();
        }
        catch (FaultHostMedium.Death) { }
        return answered;
    }

    /// <summary>The first <paramref name="answered"/> COMMITs are in the file, the next one whole or not at all, and nothing else is but whole records of the other program and room that it lost.</summary>
    private static int AssertHolds(World w, int answered, bool othersWrite, string at)
    {
        string found = w.Contents();
        string Shown() => $"{at}: {string.Join(' ', found.Chunk(4).Select(c => new string(c).Replace('\0', '_')).Where(static r => !char.IsDigit(r[0]) || r.EndsWith("000", StringComparison.Ordinal) || r.EndsWith('R')))} ({found.Length})";
        Assert.True(found.Length % 4 == 0, Shown());
        string[] records = [.. found.Chunk(4).Select(static c => new string(c))];
        int committed = records.Contains($"{answered + 1}001") ? answered + 1 : answered;
        Assert.True(records[0] == "aaaa" && records[2] == "cccc" && records[1] == (committed == 0 ? "bbbb" : $"R{committed:000}"), Shown());
        string[] expected = [.. Enumerable.Range(1, committed).SelectMany(n => Enumerable.Range(0, RecordsEach).Select(i => i == 0 && n < committed ? $"{n}00R" : $"{n}{i:000}"))];
        Assert.True(expected.SequenceEqual(records.Skip(3).Where(static r => char.IsDigit(r[0]))), Shown());
        string[] rest = [.. records.Skip(3).Where(static r => !char.IsDigit(r[0]))];
        Assert.True(rest.All(r => othersWrite && (r == "\0\0\0\0" || r[0] == 'O')) && rest.Where(static r => r[0] == 'O').Distinct().Count() == rest.Count(static r => r[0] == 'O'), Shown());
        return committed;
    }

    private static int OperationsOf(bool isShared, bool othersWrite, out int[] ends)
    {
        var medium = new FaultHostMedium();
        using var w = new World(medium, isShared);
        var after = new List<int>();
        for (int number = 1; number <= Commits; number++)
        {
            if (othersWrite) w.AnotherAppends(number);
            w.Commit(number);
            after.Add(medium.Operations);
        }
        if (othersWrite) w.AnotherAppends(Commits + 1);
        w.Close();
        Assert.Equal(Commits, AssertHolds(w, Commits, othersWrite, "no death"));
        Assert.Empty(w.Leftovers());
        ends = [.. after];
        return medium.Operations;
    }

    [Theory]
    [InlineData(false, false, false)]
    [InlineData(true, false, false)]
    [InlineData(true, true, false)]
    [InlineData(true, true, true)]
    public void Every_answered_commit_survives_a_death_at_any_operation(bool isShared, bool othersWrite, bool anotherComesFirst)
    {
        int last = OperationsOf(isShared, othersWrite, out _);
        foreach (var (fault, seed) in Deaths)
            for (int n = 1; n <= last; n++)
            {
                using var w = new World(new FaultHostMedium(fault, n) { Seed = seed, On = new() }, isShared);
                int answered = Run(w, othersWrite);
                string at = $"{fault} ({seed}) at {n} of {last}, {answered} answered";
                if (anotherComesFirst) w.AnotherComes();   // by another name of the file, so that it does not finish what is left
                Assert.True(w.Enter(new FaultHostMedium { On = w.Machine }) is PendingCommit.None, at);
                int committed = AssertHolds(w, answered, othersWrite, at);
                Assert.True(!anotherComesFirst || w.Contents().Contains("OOOO", StringComparison.Ordinal), at + ": the record that another program added after the death is gone");
                Assert.True(!w.Leftovers().Any(), $"{at}: {string.Join('|', w.Leftovers())}");
                if (n % 5 != 0) continue;
                w.GoOn(committed + 1);
                AssertHolds(w, committed + 1, othersWrite, at + ", and one more");
                Assert.Empty(w.Leftovers());
            }
    }

    private static readonly (Fault Fault, int Seed)[] Deaths = [(Fault.Die, 0), (Fault.Power, 0), (Fault.PowerKeepingData, 0), .. Enumerable.Range(1, 6).Select(static s => (Fault.PowerKeepingSome, s))];

    /// <summary>The program that finishes the COMMITs after the first death dies too, at every operation.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void A_second_death_in_the_entry_step_takes_nothing(bool othersWrite)
    {
        int last = OperationsOf(true, othersWrite, out int[] ends);
        foreach (int n in new[] { ends[1] - 1, ends[2] - 2, ends[2], ends[3] - 1, ends[3] })
            foreach (var fault in new[] { Fault.Die, Fault.Power, Fault.PowerKeepingSome })
                foreach (var second in new[] { Fault.Refuse, Fault.Die, Fault.Power, Fault.PowerKeepingSome })
                    foreach (int m in FaultHostMedium.SomeOf(OperationsOfTheEntryStep(fault, n, othersWrite)))
                    {
                        using var w = new World(new FaultHostMedium(fault, n) { Seed = n, On = new() }, isShared: true);
                        int answered = Run(w, othersWrite);
                        var medium = new FaultHostMedium(second, m) { Seed = m, On = w.Machine };
                        try { w.Enter(medium); }
                        catch (FaultHostMedium.Death) { }
                        string at = $"{fault} at {n} of {last}, then {second} at {m}" + (medium.Fired ? $" ({medium.Log[m - 1]})" : "");
                        medium.Kill();
                        Assert.True(w.Enter(new FaultHostMedium { On = w.Machine }) is PendingCommit.None, at);
                        AssertHolds(w, answered, othersWrite, at);
                        Assert.True(!w.Leftovers().Any(), $"{at}: {string.Join('|', w.Leftovers())}");
                    }
    }

    private static int OperationsOfTheEntryStep(Fault fault, int n, bool othersWrite)
    {
        using var w = new World(new FaultHostMedium(fault, n) { Seed = n, On = new() }, isShared: true);
        Run(w, othersWrite);
        var medium = new FaultHostMedium { On = w.Machine };
        w.Enter(medium);
        return medium.Operations;
    }

    /// <summary>The syncs of files and of directories that a program waits for (the table of the design): the first COMMIT on a file, each later one, and the CLOSE. A shared file whose records are
    /// rewritten costs one more, for what others wrote there. Every COMMIT here rewrites records.</summary>
    [Theory]
    [InlineData(false, 2, 1, 2)]
    [InlineData(true, 2, 2, 2)]
    public void A_commit_waits_for_no_more_syncs_than_this(bool isShared, int first, int later, int close)
    {
        var medium = new FaultHostMedium();
        using var w = new World(medium, isShared);
        int SyncsOf(Action step)
        {
            int before = medium.Log.Count;
            step();
            return medium.Log.Skip(before).Count(static o => o.StartsWith("sync ", StringComparison.Ordinal));
        }
        Assert.Equal(first, SyncsOf(() => w.Commit(1)));
        Assert.Equal(2, medium.Log.Count(static o => o.StartsWith("syncdir ", StringComparison.Ordinal)));
        for (int number = 2; number <= Commits; number++) Assert.Equal(later, SyncsOf(() => w.Commit(number)));
        Assert.Equal(close, SyncsOf(w.Close));
        Assert.Equal(2, medium.Log.Count(static o => o.StartsWith("syncdir ", StringComparison.Ordinal)));
    }
}
