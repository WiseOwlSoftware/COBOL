// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;
using Fault = WiseOwl.Cobol.Tests.Unit.FaultHostMedium.Fault;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A COMMIT over plain files, refused and killed at every operation of the medium, with the power lost or not, and its entry step the same. What must hold: §2023:14.9.7.4 GR3, a COMMIT
/// applies all changes and applies them permanently; §2023:9.1.18.5, what was not committed when the run unit died is rolled back; §2023:9.1.18.1, the files of a transaction go together.
/// So after the entry step every file holds what it held before or every one what the COMMIT gives, each record once, and from the first operation at which a death leaves the COMMIT decided
/// every later one does.
/// </summary>
public sealed class RunUnitCommitTests
{
    /// <summary>What the transaction does to a file.</summary>
    public enum Change { Append, AppendLines, AppendOneByte, Rewrite, AppendAndRewrite, Replace, ReplaceByNothing, Create, Delete }

    public static TheoryData<Change[]> Transactions =>
    [
        [Change.Append], [Change.AppendLines], [Change.AppendOneByte], [Change.Rewrite], [Change.AppendAndRewrite], [Change.Replace], [Change.ReplaceByNothing], [Change.Create], [Change.Delete],
        [Change.Append, Change.Append], [Change.AppendAndRewrite, Change.Create], [Change.Replace, Change.Delete], [Change.Create, Change.Append, Change.Rewrite],
    ];

    private static readonly string Long = new('L', 60);

    private static string? Before(Change change) => change switch
    {
        Change.Create => null,
        Change.AppendLines => "line1\nopen",
        Change.AppendOneByte => "a\n",
        _ => "aaaabbbbcccc",
    };

    private static string? After(Change change) => change switch
    {
        Change.Append => "aaaabbbbccccdddd" + Long,
        Change.AppendLines => "line1\nopen\nline2\n",
        Change.AppendOneByte => "a\n\n",
        Change.Rewrite => "aaaaBBBBcccc",
        Change.AppendAndRewrite => "aaaaBBBBccccdddd" + Long,
        Change.Replace => "NEWnew",
        Change.ReplaceByNothing => "",
        Change.Create => "dddd",
        Change.Delete => null,
        _ => throw new ArgumentOutOfRangeException(nameof(change)),
    };

    private static byte[] Bytes(string text) => Encoding.Latin1.GetBytes(text);

    /// <summary>The files of one transaction and the run unit that has it.</summary>
    private sealed class World : IDisposable
    {
        private readonly string _directory = Directory.CreateTempSubdirectory("wocommit").FullName;
        private readonly Change[] _changes;
        private readonly RunUnitChanges _transaction;
        private long _order;

        internal World(Change[] changes, IHostMedium medium)
        {
            (_changes, Medium) = (changes, medium);
            _transaction = new(medium, () => ++_order);
            for (int i = 0; i < changes.Length; i++)
                if (Before(changes[i]) is { } before) File.WriteAllBytes(FilePath(i), Bytes(before));
        }

        internal IHostMedium Medium { get; }

        internal string FilePath(int i) => Path.Combine(_directory, $"FILE{i}");

        internal IReadOnlyList<CommitPart> Make()
        {
            var parts = new List<CommitPart>();
            for (int i = 0; i < _changes.Length; i++)
            {
                string path = FilePath(i);
                if (_changes[i] is Change.Create)
                {
                    _transaction.Begin(path, LoggedOrganization.Plain, null);
                    using (Medium.OpenAuxiliary(path, FileMode.CreateNew, FileAccess.ReadWrite)) { }
                }
                var file = _transaction.Begin(path, LoggedOrganization.Plain, HostFile.IdentityAt(path));
                Record(file.Log, _changes[i], path);
                parts.Add(new LoggedCommitPart(Medium, file, () => null, () => null, () => { }));
            }
            return parts;
        }

        private static void Record(TransactionLog log, Change change, string path)
        {
            switch (change)
            {
                case Change.Append: log.Appended("dddd"u8); log.Appended(Bytes(Long)); break;
                case Change.AppendLines: log.LineEnd(new([(byte)'\n'], FormFeedEnds: false)); log.Appended("line2\n"u8); break;
                case Change.AppendOneByte: log.LineEnd(new([(byte)'\n'], FormFeedEnds: false)); log.Appended("\n"u8); break;
                case Change.Rewrite: log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8); break;
                case Change.AppendAndRewrite: Record(log, Change.Rewrite, path); Record(log, Change.Append, path); break;
                case Change.Create: log.Created(HostFile.IdentityAt(path)); log.Send(); log.Appended("dddd"u8); break;
                case Change.Delete: log.Removed(HostFile.IdentityAt(path)); break;
                case Change.Replace or Change.ReplaceByNothing:
                    using (var old = File.OpenRead(path)) log.Replaced(new(LoggedOrganization.Plain, ContentSignature.Of(old), null));
                    if (change is Change.Replace) { log.Appended("NEW"u8); log.Appended("new"u8); }
                    break;
            }
        }

        /// <summary>The run unit goes on: its logs go when nothing is open.</summary>
        internal void End()
        {
            foreach (var file in _transaction.InOrder.ToList()) _transaction.End(file, isInUse: false);
        }

        internal string?[] Contents() => [.. _changes.Select((_, i) => File.Exists(FilePath(i)) ? Encoding.Latin1.GetString(File.ReadAllBytes(FilePath(i))) : null)];

        internal PendingCommit Enter(IHostMedium medium)
        {
            var worst = PendingCommit.None;
            for (int i = 0; i < _changes.Length; i++)
                if (PendingCommits.Enter(medium, FilePath(i)) is var found && found > worst) worst = found;
            return worst;
        }

        internal IEnumerable<string> Leftovers() => Directory.EnumerateDirectories(_directory).SelectMany(d => Directory.EnumerateFileSystemEntries(d).Prepend(d));

        public void Dispose() => Directory.Delete(_directory, recursive: true);
    }

    private static string?[] AllBefore(Change[] changes) => [.. changes.Select(Before)];

    private static string?[] AllAfter(Change[] changes) => [.. changes.Select(After)];

    private static int OperationsOf(Change[] changes, out int first)
    {
        var medium = new FaultHostMedium();
        using var w = new World(changes, medium);
        var parts = w.Make();
        first = medium.Operations + 1;
        Assert.Equal(CommitProgress.Committed, new RunUnitCommit(medium, parts).Run());
        int last = medium.Operations;
        w.End();
        Assert.Equal(AllAfter(changes), w.Contents());
        Assert.Empty(w.Leftovers());
        return last;
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_rollback_leaves_every_file_as_it_was(Change[] changes)
    {
        using var w = new World(changes, new FaultHostMedium());
        var parts = w.Make();
        RunUnitCommit.RollBack(parts, isPrepared: false);
        Assert.All(parts, p => Assert.True(p.IsFinished));
        w.End();
        Assert.Equal(AllBefore(changes), w.Contents());
        Assert.Empty(w.Leftovers());
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_commit_refused_at_any_operation_is_complete_or_leaves_nothing(Change[] changes)
    {
        int last = OperationsOf(changes, out int first);
        for (int n = first; n <= last; n++)
        {
            var medium = new FaultHostMedium(Fault.Refuse, n);
            using var w = new World(changes, medium);
            var parts = w.Make();
            var commit = new RunUnitCommit(medium, parts);
            string at = $"refused at {n}";
            var progress = commit.Run();
            at += $" ({medium.Log[^1]}): {progress}";
            if (progress is CommitProgress.Unknown or CommitProgress.Owed) progress = commit.Continue();
            if (progress is CommitProgress.Refused)
            {
                Assert.True(AllBefore(changes).SequenceEqual(WithoutCreated(changes, w.Contents())), $"{at}: {string.Join('|', w.Contents())}");
                RunUnitCommit.RollBack(parts, isPrepared: commit.UndecidedPath is not null);
                Assert.True(parts.All(p => p.IsFinished), at);
                if (commit.UndecidedPath is { } undecided) RunUnitCommit.ForgetTheDecision(medium, undecided);
            }
            else Assert.True(progress is CommitProgress.Committed, $"{at}, then {progress}");
            w.End();
            Assert.True((progress is CommitProgress.Refused ? AllBefore(changes) : AllAfter(changes)).SequenceEqual(w.Contents()), $"{at}: {string.Join('|', w.Contents())}");
            w.Enter(new FaultHostMedium());
            Assert.True(!w.Leftovers().Any(), $"{at}: {string.Join('|', w.Leftovers())}");
        }
    }

    /// <summary>The medium refuses every operation from one on until it recovers, and the power fails after the COMMIT has ended: what was told stands. A sync that was refused is not made good by
    /// the next one that succeeds.</summary>
    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_medium_that_refuses_for_a_while_loses_nothing_that_was_told(Change[] changes)
    {
        int last = OperationsOf(changes, out int first);
        for (int n = first; n <= last; n++)
            for (int refusals = 1; refusals <= 4; refusals += 3)
            {
                int operation = 0, left = refusals;
                var medium = new FaultHostMedium
                {
                    BeforeOperation = o =>
                    {
                        if (++operation >= n && left-- > 0) throw new IOException($"the test medium refuses {o}");
                    },
                };
                using var w = new World(changes, medium);
                var parts = w.Make();
                var commit = new RunUnitCommit(medium, parts);
                var progress = commit.Run();
                string at = $"{refusals} refused from {n}: {progress}";
                for (int again = 0; again < 4 && progress is CommitProgress.Unknown or CommitProgress.Owed; again++) progress = commit.Continue();
                Assert.True(progress is CommitProgress.Committed or CommitProgress.Refused, $"{at}, then {progress}");
                if (progress is CommitProgress.Refused) RunUnitCommit.RollBack(parts, isPrepared: commit.UndecidedPath is not null);
                medium.FailPower();
                Assert.True(w.Enter(new FaultHostMedium()) is PendingCommit.None, at);
                string?[] expected = progress is CommitProgress.Committed ? AllAfter(changes) : AllBefore(changes);
                Assert.True(expected.SequenceEqual(progress is CommitProgress.Committed ? w.Contents() : WithoutCreated(changes, w.Contents())), $"{at}: {string.Join('|', w.Contents())}");
            }
    }

    /// <summary>The file that the transaction created is there, empty, until the ROLLBACK.</summary>
    private static string?[] WithoutCreated(Change[] changes, string?[] contents) => [.. contents.Select((c, i) => changes[i] is Change.Create && c == "" ? null : c)];

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_run_unit_that_dies_in_its_commit_leaves_all_of_it_or_nothing(Change[] changes)
    {
        int last = OperationsOf(changes, out int first);
        foreach (var fault in new[] { Fault.Die, Fault.Power, Fault.PowerKeepingData })
        {
            bool wasDecided = false;
            for (int n = first; n <= last; n++)
            {
                using var w = Dead(changes, fault, n);
                AssertSettled(w, changes, ref wasDecided, $"{fault} at {n}", hasLostPower: fault is not Fault.Die);
            }
            Assert.True(wasDecided, $"{fault}");
        }
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void An_entry_step_that_dies_is_finished_by_the_next(Change[] changes)
    {
        int last = OperationsOf(changes, out int first);
        foreach (var fault in new[] { Fault.Die, Fault.Power })
            foreach (var second in new[] { Fault.Refuse, Fault.Die, Fault.Power })
            {
                bool wasDecided = false;
                for (int n = first; n <= last; n++)
                    for (int m = 1; ; m++)
                    {
                        using var w = Dead(changes, fault, n);
                        var medium = new FaultHostMedium(second, m);
                        string at = $"{fault} at {n}, then {second} at {m}";
                        using (medium.OwnColumnLocks())
                        {
                            try { w.Enter(medium); }
                            catch (FaultHostMedium.Death) { }
                        }
                        if (medium.Fired) at += $" ({medium.Log[m - 1]})";
                        medium.Kill();
                        AssertSettled(w, changes, ref wasDecided, at, hasLostPower: fault is Fault.Power || second is Fault.Power);
                        if (!medium.Fired) break;
                    }
            }
    }

    private static World Dead(Change[] changes, Fault fault, int n)
    {
        var medium = new FaultHostMedium(fault, n);
        var w = new World(changes, medium);
        var parts = w.Make();
        Assert.Throws<FaultHostMedium.Death>(() => new RunUnitCommit(medium, parts).Run());
        return w;
    }

    /// <summary>After a power failure the file that the transaction created can be there, empty, while the log that would take it back is not: the medium saved the one name and not the other,
    /// before any COMMIT could sync them.</summary>
    private static void AssertSettled(World w, Change[] changes, ref bool wasDecided, string at, bool hasLostPower)
    {
        Assert.True(w.Enter(new FaultHostMedium()) is PendingCommit.None, $"{at}: not settled");
        string?[] contents = w.Contents();
        bool isDecided = AllAfter(changes).SequenceEqual(contents);
        Assert.True(isDecided || AllBefore(changes).SequenceEqual(hasLostPower ? WithoutCreated(changes, contents) : contents), $"{at}: {string.Join('|', contents.Select(c => c ?? "-"))}");
        Assert.True(isDecided || !wasDecided, $"{at}: the decided COMMIT is gone");
        wasDecided = isDecided;
        Assert.True(!w.Leftovers().Any(), $"{at}: {string.Join('|', w.Leftovers())}");
    }

    /// <summary>Another program that has the file open appends the very records that the transaction appends, at each moment of a COMMIT whose run unit dies, and after the death. Its WRITE statements
    /// were successful, so its copy stays beside that of a decided COMMIT.</summary>
    [Fact]
    public void Equal_records_that_another_program_appends_are_not_taken_for_the_transactions()
    {
        Change[] changes = [Change.Append];
        string before = Before(Change.Append)!, records = "dddd" + Long;
        int last = OperationsOf(changes, out int first);
        for (int death = first; death <= last; death++)
            for (int moment = first; moment <= death + 1; moment++)
            {
                World? w = null;
                bool hasWritten = false;
                int operation = 0;
                var medium = new FaultHostMedium(Fault.Die, death)
                {
                    BeforeOperation = _ =>
                    {
                        if (++operation == moment) hasWritten = TryAppend(w!.FilePath(0), records);
                    },
                };
                using (w = new World(changes, medium))
                {
                    var parts = w.Make();
                    Assert.Throws<FaultHostMedium.Death>(() => new RunUnitCommit(medium, parts).Run());
                    if (!hasWritten) Assert.True(TryAppend(w.FilePath(0), records));
                    Assert.Equal(PendingCommit.None, w.Enter(new FaultHostMedium()));
                    string found = w.Contents()[0]!;
                    Assert.True(found == before + records || found == before + records + records, $"death at {death}, another's WRITE at {moment}: {found}");
                    if (death == last) Assert.Equal(before + records + records, found);
                }
            }
    }

    /// <summary>Append as a connector of another run unit does: the end of the file held, and only if it can be had now.</summary>
    private static bool TryAppend(string path, string records)
    {
        using var file = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete, bufferSize: 1);
        using var end = HostRegionLocks.OpenTheEnd(file, writable: true);
        if (end is not null && end.Hold(HostRegionLocks.AppendByte, exclusive: true, wait: false) != RegionLockResult.Ok) return false;
        file.Position = file.Length;
        file.Write(Bytes(records));
        end?.Release(HostRegionLocks.AppendByte);
        return true;
    }

    /// <summary>A record that another program rewrites after the death, before the entry step, keeps that program's value: its REWRITE came later.</summary>
    [Fact]
    public void A_record_that_was_rewritten_since_is_left()
    {
        Change[] changes = [Change.AppendAndRewrite];
        int last = OperationsOf(changes, out _);
        using var w = Dead(changes, Fault.Die, last);
        using (var other = new FileStream(w.FilePath(0), FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete))
        {
            other.Position = 4;
            other.Write("OTHR"u8);
            other.Position = 12;
            other.Write("othr"u8);
        }
        Assert.Equal(PendingCommit.None, w.Enter(new FaultHostMedium()));
        Assert.Equal("aaaaOTHRccccothr" + Long, w.Contents()[0]);
    }

    /// <summary>The syncs of a COMMIT, which a program waits for.</summary>
    [Theory]
    [InlineData(5, Change.Append)]
    [InlineData(4, Change.Rewrite)]
    [InlineData(6, Change.AppendAndRewrite)]
    public void The_second_commit_of_a_run_unit_syncs_no_more_than_this(int syncs, Change change)
    {
        var medium = new FaultHostMedium();
        using var w = new World([change], medium);
        var parts = w.Make();
        int before = medium.Log.Count;
        Assert.Equal(CommitProgress.Committed, new RunUnitCommit(medium, parts).Run());
        Assert.Equal(syncs, medium.Log.Skip(before).Count(o => o.StartsWith("sync ", StringComparison.Ordinal)));
        w.End();
    }
}
