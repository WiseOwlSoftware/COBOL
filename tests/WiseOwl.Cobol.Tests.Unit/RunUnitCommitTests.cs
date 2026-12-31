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
    public enum Change { Append, AppendOverABorder, AppendLines, AppendOneByte, Rewrite, AppendAndRewrite, Replace, ReplaceByNothing, Create, Delete }

    public static TheoryData<Change[]> Transactions =>
    [
        [Change.Append], [Change.AppendOverABorder], [Change.AppendLines], [Change.AppendOneByte], [Change.Rewrite], [Change.AppendAndRewrite], [Change.Replace], [Change.ReplaceByNothing], [Change.Create], [Change.Delete],
        [Change.Append, Change.Append], [Change.AppendAndRewrite, Change.Create], [Change.Replace, Change.Delete], [Change.Create, Change.Append, Change.Rewrite],
    ];

    /// <summary>Records of four bytes, more than one block of the medium.</summary>
    private static readonly string[] Many = [.. Enumerable.Range(1000, 150).Select(static n => $"{n}")];

    private static readonly string Long = string.Concat(Many);

    /// <summary>With it the last bytes of the appended records, which mark their space, lie across the border of two blocks of the operating system.</summary>
    private static readonly string Full = new('b', 4100 - 4 - Long.Length);

    private static string? Before(Change change) => change switch
    {
        Change.Create => null,
        Change.AppendLines => "line1\nopen",
        Change.AppendOneByte => "a\n",
        Change.AppendOverABorder => Full,
        _ => "aaaabbbbcccc",
    };

    private static string? After(Change change) => change switch
    {
        Change.Append => "aaaabbbbccccdddd" + Long,
        Change.AppendOverABorder => Full + "dddd" + Long,
        Change.AppendLines => "line1\nopen\nline2\n",
        Change.AppendOneByte => "a\n\n",
        Change.Rewrite => "aaaaBBBBcccc",
        Change.AppendAndRewrite => "aaaaBBBBccccdddd" + Long,
        Change.Replace => "NEW1new2",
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
        private bool _isOpen = true;
        private long _order;

        internal FaultHostMedium.Machine? Machine => (Medium as FaultHostMedium)?.On;

        internal World(Change[] changes, IHostMedium medium)
        {
            (_changes, Medium) = (changes, medium);
            _transaction = new(medium, () => ++_order) { IsInUse = _ => _isOpen };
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
                    using (_transaction.Create(path, LoggedOrganization.Plain, () => Medium.OpenAuxiliary(path, FileMode.CreateNew, FileAccess.ReadWrite))) { }
                var file = _transaction.Begin(path, HostFile.IdentityAt(path));
                file.AdmitsAnotherWriter = true;
                Record(file.Log, _changes[i], path);
                parts.Add(new LoggedCommitPart(Medium, file, () => null, () => null, () => { }));
            }
            return parts;
        }

        internal RunUnitCommit Commit(IReadOnlyList<CommitPart> parts) => new(Medium, _transaction.Logs, _transaction.Id, parts);

        private static void Record(ChangeBuffer log, Change change, string path)
        {
            if (change is not Change.Delete) log.Form(change is Change.AppendLines or Change.AppendOneByte ? new(RecordFormKind.Lines, 0) : new(RecordFormKind.Fixed, 4));
            switch (change)
            {
                case Change.Append or Change.AppendOverABorder:
                    log.Appended("dddd"u8);
                    foreach (string record in Many) log.Appended(Bytes(record));
                    break;
                case Change.AppendLines: log.LineEnd(new([(byte)'\n'], FormFeedEnds: false)); log.Appended("line2\n"u8); break;
                case Change.AppendOneByte: log.LineEnd(new([(byte)'\n'], FormFeedEnds: false)); log.Appended("\n"u8); break;
                case Change.Rewrite: log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8); break;
                case Change.AppendAndRewrite: Record(log, Change.Rewrite, path); Record(log, Change.Append, path); break;
                case Change.Create: log.Appended("dddd"u8); break;
                case Change.Delete: log.Removed(HostFile.IdentityAt(path)); break;
                case Change.Replace or Change.ReplaceByNothing:
                    using (var old = File.OpenRead(path)) log.Replaced(new(LoggedOrganization.Plain, ContentSignature.Of(old), null));
                    if (change is Change.Replace) { log.Appended("NEW1"u8); log.Appended("new2"u8); }
                    break;
            }
        }

        /// <summary>The transaction is over, and then the run unit closes its files.</summary>
        internal void End()
        {
            foreach (var file in _transaction.InOrder.ToList()) _transaction.End(file);
            _isOpen = false;
            _transaction.LeaveTheClosed();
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

    private static string Shown(string?[] contents) => string.Join('|', contents.Select(c => c is null ? "-" : (c.Length > 200 ? $"{c[..100]}...{c[^60..]} ({c.Length})" : c).Replace('\0', '_')));

    /// <summary>The operations of the COMMIT: from <paramref name="first"/> to the answer, and of the CLOSE after it.</summary>
    private static (int Commit, int Close) OperationsOf(Change[] changes, out int first)
    {
        var medium = new FaultHostMedium();
        using var w = new World(changes, medium);
        var parts = w.Make();
        first = medium.Operations + 1;
        Assert.Equal(CommitProgress.Committed, w.Commit(parts).Run());
        int last = medium.Operations;
        w.End();
        Assert.Equal(AllAfter(changes), w.Contents());
        Assert.Empty(w.Leftovers());
        return (last, medium.Operations);
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_rollback_leaves_every_file_as_it_was(Change[] changes)
    {
        using var w = new World(changes, new FaultHostMedium());
        var parts = w.Make();
        RunUnitCommit.RollBack(parts);
        Assert.All(parts, p => Assert.True(p.IsFinished));
        w.End();
        Assert.Equal(AllBefore(changes), w.Contents());
        Assert.Empty(w.Leftovers());
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_commit_refused_at_any_operation_is_complete_or_leaves_nothing(Change[] changes)
    {
        int last = OperationsOf(changes, out int first).Close;
        for (int number = 2 * first; number <= (2 * last) + 1; number++)
        {
            var (fault, n) = (number % 2 == 0 ? Fault.Refuse : Fault.RefuseInPart, number / 2);
            var medium = new FaultHostMedium(fault, n);
            using var w = new World(changes, medium);
            var parts = w.Make();
            var commit = w.Commit(parts);
            string at = $"{fault} at {n}";
            var progress = commit.Run();
            at += $" ({medium.Log[^1]}): {progress}";
            if (progress is CommitProgress.Unknown or CommitProgress.Owed) progress = commit.Continue();
            if (progress is CommitProgress.Refused)
            {
                Assert.True(AllBefore(changes).SequenceEqual(WithoutCreated(changes, w.Contents())), $"{at}: {Shown(w.Contents())}");
                RunUnitCommit.RollBack(parts);
                Assert.True(parts.All(p => p.IsFinished), at);
            }
            else Assert.True(progress is CommitProgress.Committed, $"{at}, then {progress}");
            w.End();
            at += $", at last {medium.Log[n - 1]}";
            Assert.True((progress is CommitProgress.Refused ? AllBefore(changes) : AllAfter(changes)).SequenceEqual(w.Contents()), $"{at}: {Shown(w.Contents())}");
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
        int last = OperationsOf(changes, out int first).Commit;
        for (int n = first; n <= last; n++)
            for (int refusals = 1; refusals <= 4; refusals += 3)
            {
                int operation = 0, left = refusals;
                var medium = new FaultHostMedium
                {
                    LosesPower = true,
                    On = new(),
                    BeforeOperation = o =>
                    {
                        if (++operation >= n && left-- > 0) throw new IOException($"the test medium refuses {o}");
                    },
                };
                using var w = new World(changes, medium);
                var parts = w.Make();
                var commit = w.Commit(parts);
                var progress = commit.Run();
                string at = $"{refusals} refused from {n}: {progress}";
                for (int again = 0; again < 4 && progress is CommitProgress.Unknown or CommitProgress.Owed; again++) progress = commit.Continue();
                Assert.True(progress is CommitProgress.Committed or CommitProgress.Refused, $"{at}, then {progress}");
                if (progress is CommitProgress.Refused) RunUnitCommit.RollBack(parts);
                medium.FailPower();
                Assert.True(w.Enter(new FaultHostMedium { On = w.Machine }) is PendingCommit.None, at);
                string?[] expected = progress is CommitProgress.Committed ? AllAfter(changes) : AllBefore(changes);
                Assert.True(expected.SequenceEqual(progress is CommitProgress.Committed ? w.Contents() : WithoutCreated(changes, w.Contents())), $"{at}: {Shown(w.Contents())}");
            }
    }

    /// <summary>The file that the transaction created is there, empty, until the ROLLBACK.</summary>
    private static string?[] WithoutCreated(Change[] changes, string?[] contents) => [.. contents.Select((c, i) => changes[i] is Change.Create && c == "" ? null : c)];

    /// <summary>The ways to die, and for a loss of power that keeps some of what was written, which.</summary>
    private static readonly (Fault Fault, int Seed)[] Deaths = [(Fault.Die, 0), (Fault.Power, 0), (Fault.PowerKeepingData, 0), .. Enumerable.Range(1, 5).Select(static s => (Fault.PowerKeepingSome, s))];

    [Theory]
    [MemberData(nameof(Transactions))]
    public void A_run_unit_that_dies_in_its_commit_leaves_all_of_it_or_nothing(Change[] changes)
    {
        var (last, close) = OperationsOf(changes, out int first);
        foreach (var (fault, seed) in Deaths)
        {
            bool wasDecided = false;
            for (int n = first; n <= close; n++)
            {
                using var w = Dead(changes, fault, n, seed);
                if (n > last) wasDecided = true;
                AssertSettled(w, changes, ref wasDecided, $"{fault} ({seed}) at {n} of {last}", fault);
            }
            Assert.True(wasDecided, $"{fault}");
        }
    }

    [Theory]
    [MemberData(nameof(Transactions))]
    public void An_entry_step_that_dies_is_finished_by_the_next(Change[] changes)
    {
        var (last, _) = OperationsOf(changes, out int first);
        var isTaken = FaultHostMedium.Sample(3 * 5 * 24 * (last - first + 1), wanted: 1000);
        foreach (var fault in new[] { Fault.Die, Fault.Power, Fault.PowerKeepingSome })
            foreach (var second in new[] { Fault.Refuse, Fault.RefuseInPart, Fault.Die, Fault.Power, Fault.PowerKeepingSome })
            {
                bool wasDecided = false;
                for (int n = first; n <= last; n++)
                    foreach (int m in FaultHostMedium.SomeOf(OperationsOfTheEntryStep(changes, fault, n)))
                    {
                        if (!isTaken()) continue;
                        using var w = Dead(changes, fault, n, seed: n);
                        var medium = new FaultHostMedium(second, m) { Seed = m, On = w.Machine };
                        string at = $"{fault} at {n}, then {second} at {m}";
                        using (medium.OwnColumnLocks())
                        {
                            try { w.Enter(medium); }
                            catch (FaultHostMedium.Death) { }
                        }
                        if (medium.Fired) at += $" ({medium.Log[m - 1]})";
                        medium.Kill();
                        AssertSettled(w, changes, ref wasDecided, at, fault, second);
                    }
            }
    }

    private static int OperationsOfTheEntryStep(Change[] changes, Fault fault, int n)
    {
        using var w = Dead(changes, fault, n, seed: n);
        var medium = new FaultHostMedium { On = w.Machine };
        w.Enter(medium);
        return medium.Operations;
    }

    private static World Dead(Change[] changes, Fault fault, int n, int seed)
    {
        var medium = new FaultHostMedium(fault, n) { Seed = seed, On = new() };
        var w = new World(changes, medium);
        var parts = w.Make();
        Assert.Throws<FaultHostMedium.Death>(() =>
        {
            w.Commit(parts).Run();
            w.End();
        });
        return w;
    }

    /// <summary>After a power failure the file that the transaction created can be there, empty, while the note that would take it back is not: the medium saved the one name and not the other,
    /// before any COMMIT could sync them.</summary>
    private static void AssertSettled(World w, Change[] changes, ref bool wasDecided, string at, params Fault[] faults)
    {
        bool hasLostPower = faults.Any(f => f is Fault.Power or Fault.PowerKeepingData or Fault.PowerKeepingSome);
        Assert.True(w.Enter(new FaultHostMedium { On = w.Machine }) is PendingCommit.None, $"{at}: not settled");
        string?[] contents = w.Contents();
        bool isDecided = AllAfter(changes).SequenceEqual(contents);
        Assert.True(isDecided || AllBefore(changes).SequenceEqual(hasLostPower ? WithoutCreated(changes, contents) : contents), $"{at}: {Shown(contents)}");
        Assert.True(isDecided || !wasDecided || faults[0] is Fault.PowerKeepingSome, $"{at}: the decided COMMIT is gone");
        wasDecided |= isDecided && faults[0] is not Fault.PowerKeepingSome;
        Assert.True(!w.Leftovers().Any(), $"{at}: {string.Join('|', w.Leftovers())}");
        if (faults[0] is Fault.PowerKeepingSome && isDecided) wasDecided = true;
    }

    /// <summary>Another program that has the file open appends the very records that the transaction appends, at each moment of a COMMIT whose run unit dies, and after the death. Its WRITE statements
    /// were successful, so its copy stays beside that of a decided COMMIT.</summary>
    [Fact]
    public void Equal_records_that_another_program_appends_are_not_taken_for_the_transactions()
    {
        Change[] changes = [Change.Append];
        string before = Before(Change.Append)!, records = "dddd" + Long;
        int last = OperationsOf(changes, out int first).Commit;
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
                    Assert.Throws<FaultHostMedium.Death>(() => w.Commit(parts).Run());
                    if (!hasWritten) Assert.True(TryAppend(w.FilePath(0), records));
                    Assert.Equal(PendingCommit.None, w.Enter(new FaultHostMedium()));
                    string found = w.Contents()[0]!;
                    Assert.True(found == before + records || found == before + records + records, $"death at {death}, another's WRITE at {moment}: {Shown([found])}");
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
        int last = OperationsOf(changes, out _).Commit;
        using var w = Dead(changes, Fault.Die, last, seed: 0);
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
}
