// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;
using Fault = WiseOwl.Cobol.Tests.Unit.FaultHostMedium.Fault;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The COMMIT of an OPEN OUTPUT, while others have the file open: until the COMMIT they read, rewrite and append to the content it replaces, and afterwards too when its run unit has died. The file has
/// the old content or the new (§2023:9.1.18.3, §2023:9.1.18.5), and whatever another program appended since the OPEN OUTPUT is there once (§2023:14.9.51.4 GR19: its WRITE was successful and its record
/// is no part of what the OPEN replaced).
/// </summary>
public sealed class ReplacedContentTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("worep").FullName;

    private string DataFile => Path.Combine(_directory, "DATA");

    private string Beside => SidecarLockFiles.LockDirectoryOf(DataFile);

    public void Dispose() => Directory.Delete(_directory, recursive: true);

    /// <summary>The records of a file, by its form: those that are whole, and "?" for one that is not.</summary>
    private static List<string> Records(RecordFormKind kind, byte[] bytes)
    {
        var records = new List<string>();
        for (int at = 0, length; at < bytes.Length; at += length)
        {
            int head = kind is RecordFormKind.Framed ? 4 : 0;
            var rest = bytes.AsSpan(at);
            length = kind switch
            {
                RecordFormKind.Framed => rest.Length < 4 ? int.MaxValue : 4 + BinaryPrimitives.ReadInt32LittleEndian(rest),
                RecordFormKind.Lines => rest.IndexOf((byte)'\n') is >= 0 and var end ? end + 1 : int.MaxValue,
                _ => 4,
            };
            if (length > rest.Length || length < head) return [.. records, "?"];
            records.Add(Encoding.Latin1.GetString(rest[head..length]).TrimEnd('\n'));
        }
        return records;
    }

    private List<string> Now(RecordFormKind kind) => Records(kind, File.ReadAllBytes(DataFile));

    /// <summary>Another program opens the file by another name, and so without an entry step, and adds a record: behind the last one, which it ends first where it is not whole.</summary>
    private void AnotherAdds(RecordFormKind kind, string record)
    {
        using var file = new FileStream(DataFile, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite | FileShare.Delete);
        if (kind is RecordFormKind.Fixed && file.Length % 4 != 0) file.SetLength((file.Length + 3) / 4 * 4);
        if (kind is RecordFormKind.Lines && file.Length > 0)
        {
            file.Position = file.Length - 1;
            if (file.ReadByte() != '\n') file.WriteByte((byte)'\n');
        }
        file.Position = file.Length;
        file.Write(OneFileRunUnit.Bytes(kind, record));
    }

    public static TheoryData<string, int, bool> Files()
    {
        var files = new TheoryData<string, int, bool>();
        foreach (var kind in new[] { RecordFormKind.Fixed, RecordFormKind.Lines, RecordFormKind.Framed })
            foreach (int records in new[] { 3, kind is RecordFormKind.Fixed ? 1022 : kind is RecordFormKind.Lines ? 817 : 511 })   // with the many the mark lies over the border of two blocks
                foreach (bool othersAdd in new[] { false, true }) files.Add(kind.ToString(), records, othersAdd);
        return files;
    }

    /// <summary>The border of two blocks is of a refused write, so one form is enough there.</summary>
    public static IEnumerable<object[]> FilesForTwoDeaths() => Files().Where(static f => f[1] is 3 || f[0] is nameof(RecordFormKind.Fixed));

    private static string[] Old(int records) => [.. Enumerable.Range(0, records).Select(static i => $"o{i:000}"[..4])];

    /// <summary>Whether it has come to that O001 was added.</summary>
    private bool _hasAnotherAdded;

    /// <summary>The run unit opens the file for output, another program adds O001 and rewrites both ends of the old content, and the run unit writes and commits.</summary>
    private CommitProgress Replace(FaultHostMedium medium, RecordFormKind kind, int records, bool othersAdd)
    {
        _hasAnotherAdded = false;
        var unit = new OneFileRunUnit(DataFile, medium, kind);
        try { unit.Replace(); }
        catch (IOException)
        {
            unit.Close();
            return CommitProgress.Refused;
        }
        if (othersAdd)
        {
            _hasAnotherAdded = true;
            medium.AnotherAppends(DataFile, OneFileRunUnit.Bytes(kind, "O001"));
            using var file = new FileStream(DataFile, FileMode.Open, FileAccess.Write, FileShare.ReadWrite | FileShare.Delete);
            byte[] rewritten = OneFileRunUnit.Bytes(kind, "RRRR");
            file.Write(rewritten);
            file.Position = (records - 1) * rewritten.Length;
            file.Write(rewritten);
        }
        var progress = unit.Commit("NEW1", "new2");
        unit.Close();
        return progress;
    }

    private static string[] New(bool othersAdd) => othersAdd ? ["O001", "NEW1", "new2"] : ["NEW1", "new2"];

    private void AssertHolds(RecordFormKind kind, int records, bool? isCommitted, bool hasLostPower, bool anotherCame, string at, bool canComeBetween = false)
    {
        var now = Now(kind);
        string all = string.Join(' ', now.Count > 20 ? [.. now[..3], "...", .. now[^8..]] : now);
        string[] added = anotherCame ? ["O002"] : [];
        if (now.Contains("NEW1"))
        {
            Assert.True(isCommitted is not false, $"{at}: the refused COMMIT is in the file: {all}");
            // One that comes between the cut and the new records finds an empty file.
            Assert.True(now.SequenceEqual([.. New(_hasAnotherAdded), .. added]) || now.SequenceEqual([.. added, .. New(_hasAnotherAdded)])
                || (canComeBetween && now.Count(static r => r == "O002") == 1 && now.Where(static r => r != "O002").SequenceEqual(New(_hasAnotherAdded))), $"{at}: {all}");
            return;
        }
        Assert.True(isCommitted is not true, $"{at}: the COMMIT is not in the file: {all}");
        Assert.True(now.Count >= records + added.Length && now[1..(records - 1)].SequenceEqual(Old(records)[1..^1]), $"{at}: the old content is not whole: {all}");
        if (anotherCame) Assert.True(now[^1] == "O002", $"{at}: the record added after the death is gone: {all}");
        if (_hasAnotherAdded && !hasLostPower) Assert.True(now[records] == "O001", $"{at}: the record added before it is gone: {all}");   // no program made it durable
        if (!hasLostPower) Assert.Equal(records + (_hasAnotherAdded ? 1 : 0) + added.Length, now.Count);
    }

    [Theory]
    [MemberData(nameof(Files))]
    public void A_commit_of_new_content_survives_a_death_at_any_operation(string form, int records, bool othersAdd)
    {
        var kind = Enum.Parse<RecordFormKind>(form);
        byte[] old = OneFileRunUnit.Bytes(kind, Old(records));
        int last = Operations(old, kind, records, othersAdd);
        var takes = FaultHostMedium.Sample(9 * 2 * last, 350);
        foreach (var (fault, seed) in Deaths())
            foreach (bool anotherComes in new[] { false, true })
                for (int n = 1; n <= last; n++)
                {
                    if (!takes()) continue;
                    string at = $"{fault} ({seed}) at {n} of {last}, another comes first: {anotherComes}";
                    var medium = Die(old, fault, seed, n, kind, records, othersAdd);
                    if (medium is null) continue;
                    bool hasLostPower = fault is not Fault.Die;
                    // Half a record at the end of a file whose records have their length before them keeps every program from adding another ('30'), and after a power failure so do zeros.
                    bool another = anotherComes && (kind is not RecordFormKind.Framed || (!hasLostPower && !Now(kind).Contains("?")));
                    if (another) AnotherAdds(kind, "O002");
                    Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
                    AssertHolds(kind, records, isCommitted: null, hasLostPower, another, at);
                    Assert.False(Directory.Exists(Beside), at);
                }
    }

    private static IEnumerable<(Fault Fault, int Seed)> Deaths() => [(Fault.Die, 0), (Fault.Power, 0), (Fault.PowerKeepingData, 0), .. Enumerable.Range(1, 6).Select(static s => (Fault.PowerKeepingSome, s))];

    private int Operations(byte[] old, RecordFormKind kind, int records, bool othersAdd)
    {
        File.WriteAllBytes(DataFile, old);
        var medium = new FaultHostMedium();
        Assert.Equal(CommitProgress.Committed, Replace(medium, kind, records, othersAdd));
        AssertHolds(kind, records, isCommitted: true, hasLostPower: false, anotherCame: false, "no fault");
        Assert.False(Directory.Exists(Beside));
        return medium.Operations;
    }

    /// <summary>The run unit dies at operation <paramref name="n"/>; null when it did not come to that.</summary>
    private FaultHostMedium? Die(byte[] old, Fault fault, int seed, int n, RecordFormKind kind, int records, bool othersAdd)
    {
        File.WriteAllBytes(DataFile, old);
        var medium = new FaultHostMedium(fault, n) { Seed = seed, On = new() };
        try
        {
            Replace(medium, kind, records, othersAdd);
            medium.Kill();
            return null;
        }
        catch (FaultHostMedium.Death) { return medium; }
    }

    /// <summary>The entry step dies too, and another program comes between the two.</summary>
    [Theory]
    [MemberData(nameof(FilesForTwoDeaths))]
    public void An_entry_step_that_dies_over_new_content_is_finished_by_the_next(string form, int records, bool othersAdd)
    {
        var kind = Enum.Parse<RecordFormKind>(form);
        byte[] old = OneFileRunUnit.Bytes(kind, Old(records));
        int last = Operations(old, kind, records, othersAdd);
        var takes = FaultHostMedium.Sample(9 * 9 * last * 20, 300);
        foreach (var (fault, seed) in Deaths())
            for (int n = 1; n <= last; n++)
                foreach (var (second, secondSeed) in Deaths())
                    for (int m = 1; ; m++)
                    {
                        if (!takes())
                        {
                            if (m > 40) break;
                            continue;
                        }
                        string at = $"{fault} ({seed}) at {n} of {last}, then {second} ({secondSeed}) at {m}";
                        if (Die(old, fault, seed, n, kind, records, othersAdd) is not { } medium) break;
                        bool canAdd = kind is not RecordFormKind.Framed || (fault is Fault.Die && second is Fault.Die);
                        var entering = new FaultHostMedium(second, m) { Seed = secondSeed, On = medium.On };
                        bool isDone = false;
                        try
                        {
                            Assert.Equal(PendingCommit.None, PendingCommits.Enter(entering, DataFile));
                            isDone = true;
                        }
                        catch (FaultHostMedium.Death) { }
                        entering.Kill();
                        bool another = canAdd && !Now(kind).Contains("?");
                        if (another) AnotherAdds(kind, "O002");
                        Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
                        // A power failure in the entry step can leave a part of the records that it was bringing, and the other program adds behind that part (in an undefined order, §2023:14.9.51.4 GR19).
                        AssertHolds(kind, records, isCommitted: null, fault is not Fault.Die || second is not Fault.Die, another, at, canComeBetween: another && second is not Fault.Die);
                        Assert.False(Directory.Exists(Beside), at);
                        if (isDone) break;
                    }
    }

    /// <summary>A record that another program added behind the old content, after the run unit died in its COMMIT, is to stand behind the new content. The program that sees to that loses the power anywhere, and
    /// the next one to add a record is one that knows the file by another name: that record is never in a place that the cut of the old content takes.</summary>
    [Fact]
    public void A_record_added_after_a_power_failure_is_not_cut_with_the_old_content()
    {
        bool isOver = false;
        for (int at = 1; !isOver; at++)
        {
            File.WriteAllBytes(DataFile, OneFileRunUnit.Bytes(RecordFormKind.Fixed, Old(3)));
            var medium = new FaultHostMedium { LosesPower = true, On = new(), BeforeOperation = static o => { if (o == "write DATA") throw new FaultHostMedium.Death(); } };
            Assert.Throws<FaultHostMedium.Death>(() => Replace(medium, RecordFormKind.Fixed, 3, othersAdd: false));
            medium.Kill();
            new FaultHostMedium { LosesPower = true, On = medium.On }.AnotherAppends(DataFile, OneFileRunUnit.Bytes(RecordFormKind.Fixed, "O001"));
            var next = new FaultHostMedium(Fault.Power, at) { On = medium.On };
            try
            {
                Assert.Equal(PendingCommit.None, PendingCommits.Enter(next, DataFile));
                isOver = !next.Fired;
            }
            catch (FaultHostMedium.Death) { }
            next.Kill();
            AnotherAdds(RecordFormKind.Fixed, "O002");
            Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
            var now = Now(RecordFormKind.Fixed);
            Assert.True(now.Count(static r => r == "O002") == 1 && now.Where(static r => r[0] != 'O').SequenceEqual(New(othersAdd: false)), $"the power failed at {at}: {string.Join(' ', now)}");
        }
    }

    /// <summary>The medium refuses one operation, or from one on for good, in the middle of a write too; then the run unit dies, and another program adds a record before anybody finishes.</summary>
    [Theory]
    [MemberData(nameof(Files))]
    public void A_refused_commit_of_new_content_is_complete_or_leaves_nothing(string form, int records, bool othersAdd)
    {
        var kind = Enum.Parse<RecordFormKind>(form);
        byte[] old = OneFileRunUnit.Bytes(kind, Old(records));
        int last = Operations(old, kind, records, othersAdd);
        foreach (var fault in new[] { Fault.Refuse, Fault.RefuseInPart })
            foreach (bool forGood in new[] { false, true })
                for (int n = 1; n <= last; n++)
                {
                    string at = $"{fault} at {n} of {last}{(forGood ? " and after it" : "")}";
                    File.WriteAllBytes(DataFile, old);
                    FaultHostMedium medium = null!;
                    medium = new FaultHostMedium(fault, n)
                    {
                        On = new(),
                        BeforeOperation = o =>
                        {
                            if (forGood && medium.Fired) throw new IOException("the test medium refuses everything");
                        },
                    };
                    var progress = Replace(medium, kind, records, othersAdd);
                    medium.Kill();
                    bool another = kind is not RecordFormKind.Framed || !Now(kind).Contains("?");
                    if (another) AnotherAdds(kind, "O002");
                    Assert.Equal(PendingCommit.None, PendingCommits.Enter(new FaultHostMedium { On = medium.On }, DataFile));
                    AssertHolds(kind, records, progress switch { CommitProgress.Committed => true, CommitProgress.Refused => false, _ => null }, hasLostPower: false, another, at);
                    Assert.False(Directory.Exists(Beside), at);
                }
    }

    /// <summary>One sync for the decision, then one for the mark behind the old content, one for the log's word of it, one for the cut, and that of the checkpoint; and before them one of the file,
    /// so that after a power failure nobody appends to a place that the cut takes.</summary>
    [Fact]
    public void A_commit_of_new_content_waits_for_no_more_syncs_than_this()
    {
        File.WriteAllText(DataFile, "aaaa");
        var medium = new FaultHostMedium();
        var unit = new OneFileRunUnit(DataFile, medium);
        Assert.Equal(CommitProgress.Committed, unit.Commit("bbbb"));
        int before = medium.Log.Count;
        unit.Replace();
        Assert.Equal(CommitProgress.Committed, unit.Commit("cccc"));
        Assert.Equal(["DATA", "log-", "DATA", "log-", "DATA", "DATA"],
            medium.Log.Skip(before).Where(static o => o.StartsWith("sync ", StringComparison.Ordinal)).Select(static o => o[5..Math.Min(o.Length, 9)]));
    }

    /// <summary>The records that a transaction rewrote were of content that the COMMIT of another run unit has replaced: its own COMMIT leaves the new content alone, though the same bytes stand at the
    /// place.</summary>
    [Fact]
    public void A_record_rewritten_in_content_that_another_commit_replaced_is_left_out()
    {
        File.WriteAllText(DataFile, "aaaabbbb");
        var medium = new FaultHostMedium();
        var (replaces, rewrites) = (new OneFileRunUnit(DataFile, medium), new OneFileRunUnit(DataFile, medium));
        replaces.Replace();
        rewrites.Begin().RewritesContentThatAnotherReplaces(TransactionId.Draw());
        rewrites.Begin().Log.Rewritten(4, 2, "bbbb"u8, "BBBB"u8);
        Assert.Equal(CommitProgress.Committed, replaces.Commit("cccc", "bbbb"));
        Assert.Equal(CommitProgress.Committed, rewrites.Commit("dddd"));
        Assert.Equal("ccccbbbbdddd", File.ReadAllText(DataFile));
        rewrites.Close();
        replaces.Close();
        Assert.False(Directory.Exists(Beside));
    }
}
