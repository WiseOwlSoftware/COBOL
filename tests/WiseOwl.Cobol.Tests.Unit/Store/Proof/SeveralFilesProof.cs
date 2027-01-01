// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// Programs COMMIT over the same files, a sequential one and some relative and indexed ones, on one disk that is full for most of the time; each is killed at a random operation or refused one, and now
/// and then the power fails. In some scenarios one program works at a time, in others up to three, statement by statement in turn: one that comes back finds the files in use, and transactions in them
/// that nobody has decided. What one leaves the next one finds: the logs that could not be shortened, and the files as large as they can be. So a file comes into states that one fault on a file in
/// order does not show.
/// <para>A transaction adds the writer's record with the next number to every file, changes the one before and removes an old one from the relative and indexed files. What must hold, by
/// §2023:14.9.7.4 GR3, §2023:9.1.18.1 and §2023:9.1.18.5: a writer's records in every file are as after the same number of its COMMITs, and that is the number of those that were answered, or one more when
/// the last one got no answer. On the full disk a file may refuse to be opened ('30'); when there is room again it may not.</para>
/// </summary>
internal sealed class SeveralFilesProof : IDisposable
{
    /// <summary>As many of a writer's last records a relative or indexed file has.</summary>
    private const int Kept = 20;

    private const int Width = 300;

    /// <summary>The largest key that <see cref="FileHarness"/> can write.</summary>
    private const int LargestKey = 9999;

    private sealed record ProofFile(string Name, FileOrg Org, string Path, MemoryPageMedium Pages);

    /// <summary>One program that is run again and again. Its run unit of now is one process: it dies as a whole, and the others live on.</summary>
    private sealed class Writer(int index)
    {
        public int Index => index;

        /// <summary>The COMMITs that were answered, and those that may be in the files.</summary>
        public int Answered { get; set; }

        public int Possible { get; set; }

        public FileRegistry Unit { get; set; } = new();

        public FaultHostMedium Host { get; set; } = new();

        /// <summary>The operation at which the run unit of now dies, and whether it is dead: no medium takes anything from it then.</summary>
        public int DiesIn { get; set; } = int.MaxValue;

        public bool IsDead { get; set; }

        /// <summary>One operation of any medium: whether the run unit is alive behind it.</summary>
        public bool Goes()
        {
            if (!IsDead && DiesIn-- <= 0) IsDead = true;
            return !IsDead;
        }
    }

    private readonly Random _random;
    private readonly string _directory = ScratchDirectory.Create("several-");
    private readonly ProofFile[] _files;
    private readonly Writer[] _writers;
    private readonly FaultHostMedium.Machine _machine = new();
    private readonly bool _maps;
    private readonly StringBuilder _told = new();

    /// <summary>The one whose statement it is.</summary>
    private Writer _now;

    /// <summary>What all files together can have on the disk.</summary>
    private long _room = long.MaxValue;

    private bool _powerFails;

    private SeveralFilesProof(int seed)
    {
        _random = new Random(seed);
        _maps = seed % 2 == 0;
        string[] names = (seed % 3) switch { 0 => ["I", "R"], 1 => ["S", "I", "R"], _ => ["R", "S", "Q", "I"] };
        _files = [.. names.Select(name => new ProofFile(name, name switch { "S" => FileOrg.Sequential, "I" => FileOrg.Indexed, _ => FileOrg.Relative }, Path.Combine(_directory, name + ".dat"), new()))];
        _writers = [.. Enumerable.Range(0, 1 + seed / 6 % 3).Select(static i => new Writer(i))];
        _now = _writers[0];
    }

    /// <summary>The run units that were killed, those that were refused something, and the OPENs that the full disk refused.</summary>
    public int Kills { get; private set; }

    public int Refusals { get; private set; }

    public int RefusedOpens { get; private set; }

    public string Told => _told.ToString();

    /// <summary>Let the writers run <paramref name="rounds"/> times, and look at the files after each. Answers what went wrong, or null.</summary>
    public static string? Run(int seed, int rounds, out SeveralFilesProof proof)
    {
        using var made = proof = new SeveralFilesProof(seed);
        string? wrong;
        PageMediumObserver.AtPath = path => Array.Find(made._files, f => f.Path == path) is { } file ? made.PagesOf(file) : null;
        PageMediumObserver.Memory = new(16);
        try { wrong = made.RunAll(rounds); }
        catch (Exception e) when (e is not OutOfMemoryException) { wrong = e.ToString(); }
        finally { (PageMediumObserver.AtPath, PageMediumObserver.Memory) = (null, null); }
        return wrong is null ? null : $"seed {seed}: {wrong}\n{made._told}";
    }

    public void Dispose() => ScratchDirectory.Remove(_directory);

    private string? RunAll(int rounds)
    {
        Start(_now, covered: false, int.MaxValue);
        foreach (var file in _files)
        {
            if (Open(_now, file, FileOpenMode.Output) is not "00" and var status) return $"OPEN OUTPUT of {file.Name}: {status}";
            _now.Unit.Close(file.Name);
        }
        _now.Unit.CloseAll();
        _now.Host.SyncDirectory(_directory);   // the files are there before the first fault
        for (int i = 1; i <= rounds; i++)
        {
            bool wasFull = _room != long.MaxValue;
            if (!wasFull && i > 1 || _random.Next(8) == 0) _room = wasFull ? long.MaxValue : Used() + _random.Next(0, 30) * PageHeader.PageSize;
            _told.AppendLine($"  -- round {i}, {(_room == long.MaxValue ? "room" : $"{(_room - Used()) / PageHeader.PageSize} pages left")}");
            if (Round() is { } wrong) return $"round {i}: {wrong}";
            if (Look() is { } other) return $"after round {i}: {other}";
        }
        return null;
    }

    private long Used()
    {
        long used = 0;
        foreach (string path in Directory.EnumerateFiles(_directory, "*", SearchOption.AllDirectories)) used += new FileInfo(path).Length;
        return used + _files.Sum(static f => f.Pages.Length);
    }

    /// <summary>A new run unit of <paramref name="writer"/>.</summary>
    private void Start(Writer writer, bool covered, int diesIn)
    {
        (writer.IsDead, writer.DiesIn) = (false, diesIn);
        writer.Host = new FaultHostMedium { On = _machine };
        writer.Host.WhenOperated = operation =>
        {
            if (!writer.Goes()) throw new FaultHostMedium.Death();
            if (operation.StartsWith("write", StringComparison.Ordinal)) NeedsRoom(1);
        };
        writer.Unit = new FileRegistry { Medium = writer.Host };
        foreach (var file in _files)
        {
            FileHarness.Register(writer.Unit, file.Name, file.Path, file.Org, recordWidth: Width);
            if (covered) writer.Unit.Transactions.RegisterCommitControl(file.Name);
        }
    }

    private void NeedsRoom(long more)
    {
        if (_room != long.MaxValue && Used() + more > _room) throw new IOException("simulated full disk");
    }

    private FatedMedium PagesOf(ProofFile file)
    {
        var handle = file.Pages.Open(Guid.NewGuid().ToString("N"));
        handle.Maps = _maps;
        return new FatedMedium(handle, file.Pages, _now, this);
    }

    private string Open(Writer writer, ProofFile file, FileOpenMode mode)
    {
        if (file.Org is not FileOrg.Sequential) PageMediumObserver.Value = _ => PagesOf(file);
        try { writer.Unit.OpenStatic(file.Name, mode); }
        finally { PageMediumObserver.Value = null; }
        return writer.Unit.Status(file.Name);
    }

    private int KeyOf(int writer, int number) => (number - 1) * _writers.Length + writer + 1;

    private static string Text(int writer, int number, bool changed) =>
        $"{writer}{(changed ? "changed" : "new")} {number}".PadRight(Width - 4, (char)('a' + number % 26));

    /// <summary>The writers work in turn, statement by statement, until each has ended or died as often as it may, or the power fails.</summary>
    private string? Round()
    {
        _powerFails = false;
        var lives = _writers.Select(w => (Writer: w, Left: _writers.Length == 1 ? 1 : _random.Next(1, 4), Life: (IEnumerator<string?>?)null)).ToList();
        while (!_powerFails && lives.Count > 0)
        {
            int at = _random.Next(lives.Count);
            var (writer, left, life) = lives[at];
            _now = writer;
            if (life is null)
            {
                if (left == 0)
                {
                    lives.RemoveAt(at);
                    continue;
                }
                lives[at] = (writer, left - 1, life = Life(writer));
            }
            if (!life.MoveNext()) lives[at] = lives[at] with { Life = null };
            else if (life.Current is { } wrong) return $"writer {writer.Index}: {wrong}";
        }
        if (!_powerFails) return null;
        foreach (var (writer, _, life) in lives)
            if (life is not null) Die(writer);
        _now.Host.FailPower();
        double kept = _random.Next(3) * 0.5;
        foreach (var file in _files)
        {
            file.Pages.ViewsAreGone();
            file.Pages.PowerLoss(_ => _random.NextDouble() < kept);
        }
        return null;
    }

    /// <summary>The status a statement of <paramref name="writer"/> gets; null when it died in it, which nobody hears.</summary>
    private static string? Do(Writer writer, Func<string> statement)
    {
        try
        {
            string status = statement();
            return writer.IsDead ? null : status;
        }
        catch (Exception) when (writer.IsDead) { return null; }
    }

    /// <summary>One run unit: it COMMITs until it is refused something, killed, or has done enough. Answers null after each statement, or what was wrong with it.</summary>
    private IEnumerator<string?> Life(Writer writer)
    {
        Start(writer, covered: true, _random.Next(6) == 0 ? int.MaxValue : _random.Next(1, _random.Next(2) == 0 ? 60 : 600));
        string? status = "00";
        foreach (var (what, statement) in Statements(writer))
        {
            status = Do(writer, statement);
            if (status is "00")
            {
                yield return null;
                continue;
            }
            _told.AppendLine($"    {writer.Index} {what}: {status ?? "death"}");
            if (status is null) break;
            Refusals++;
            if (what.StartsWith("OPEN", StringComparison.Ordinal)) RefusedOpens++;
            if (_room == long.MaxValue || status[0] != '3') yield return $"{what} was answered {status}";
            if (what.StartsWith("COMMIT", StringComparison.Ordinal)) _ = Do(writer, () => writer.Unit.Transactions.Rollback() ?? "00");
            break;
        }
        End(writer, isInOrder: status is "00");
    }

    /// <summary>What <paramref name="writer"/> does, a statement at a time; the next is asked for when the one before was answered '00'.</summary>
    private IEnumerable<(string What, Func<string> Statement)> Statements(Writer writer)
    {
        var unit = writer.Unit;
        string Commit() => unit.Transactions.Commit() is { } refused ? unit.Status(refused) : "00";
        foreach (var file in _files)
            yield return ($"OPEN of {file.Name}", () => Open(writer, file, file.Org is FileOrg.Sequential ? FileOpenMode.Extend : FileOpenMode.IO));
        yield return ("COMMIT of the OPENs", Commit);   // a ROLLBACK closes what was opened since (§2023:14.9.36.4 GR3)
        int found = -1;
        foreach (var file in _files.Where(static f => f.Org is not FileOrg.Sequential))
            yield return ($"READ of {file.Name}", () =>
            {
                string status = LastOf(writer, file, out int last);
                if (status != "00") return status;
                if (found >= 0 && found != last) return $"{last} COMMITs, and another file has {found}";
                found = last;
                return last < writer.Answered || last > writer.Possible ? $"{last} COMMITs, and {writer.Answered} were answered of {writer.Possible}" : "00";
            });
        writer.Answered = writer.Possible = found;
        int end = Math.Min(found + _random.Next(2, 61), LargestKey / _writers.Length);
        for (int next = found + 1; next < end;)
        {
            bool isTakenBack = _random.Next(7) == 0;
            int number = next;
            foreach (var file in _files)
            {
                yield return ($"WRITE {file.Name} {number}", () => FileHarness.Write(unit, file.Name, file.Org, KeyOf(writer.Index, number), Text(writer.Index, number, changed: false)));
                if (file.Org is FileOrg.Sequential) continue;
                if (number > 1) yield return ($"REWRITE {file.Name} {number}", () => FileHarness.Rewrite(unit, file.Name, file.Org, KeyOf(writer.Index, number - 1), Text(writer.Index, number - 1, changed: true)));
                if (number > Kept) yield return ($"DELETE {file.Name} {number}", () => FileHarness.Delete(unit, file.Name, file.Org, KeyOf(writer.Index, number - Kept)));
            }
            if (isTakenBack)
            {
                yield return ($"ROLLBACK {number}", () => unit.Transactions.Rollback() is { } refused ? unit.Status(refused) : "00");
                continue;
            }
            writer.Possible = number;
            yield return ($"COMMIT {number}", Commit);
            writer.Answered = number;
            next++;
        }
    }

    /// <summary>The last number <paramref name="writer"/> has in <paramref name="file"/>, looked for among those that can be the last and the one before them.</summary>
    private string LastOf(Writer writer, ProofFile file, out int last)
    {
        for (last = writer.Possible; last > 0 && last >= writer.Answered - 1; last--)
        {
            string status = FileHarness.Read(writer.Unit, file.Name, file.Org, KeyOf(writer.Index, last), out _, ignoringLock: true);
            if (status != "23") return status;
        }
        return "00";
    }

    /// <summary>The run unit ends, or its death is carried out, and sometimes the power goes with it.</summary>
    private void End(Writer writer, bool isInOrder)
    {
        if (!writer.IsDead && isInOrder && _random.Next(2) == 0)
        {
            try { writer.Unit.CloseAll(); }
            catch (Exception) when (writer.IsDead) { }
            if (!writer.IsDead) return;
        }
        _powerFails = _random.Next(3 * _writers.Length) == 0;
        Die(writer);
        _told.AppendLine($"    {writer.Index} dies{(_powerFails ? " with the power" : "")}, {writer.Answered} COMMITs answered, {writer.Possible} possible");
    }

    private void Die(Writer writer)
    {
        Kills++;
        writer.IsDead = true;
        writer.Host.Kill();
        // The connectors give back what only the process of the test has of them.
        try { writer.Unit.CloseAll(); }
        catch (FaultHostMedium.Death) { }
    }

    /// <summary>What another program finds: on the full disk first, and when that refuses it, on one with room.</summary>
    private string? Look()
    {
        foreach (var file in _files) file.Pages.ViewsAreGone();
        if (Find(out string? refused) is { } wrong) return wrong;
        if (refused is null) return null;
        _told.AppendLine($"    on the full disk: {refused}");
        if (_room == long.MaxValue) return refused;
        if (_random.Next(3) > 0) return null;   // the disk stays full, and the next program tries
        _room = long.MaxValue;
        return Find(out refused) ?? refused;
    }

    /// <summary>Read the files with a program that only reads, or one that could write. Answers what is wrong; <paramref name="refused"/>: a file could not be read.</summary>
    private string? Find(out string? refused)
    {
        refused = null;
        var mode = _random.Next(2) == 0 ? FileOpenMode.Input : FileOpenMode.IO;
        int[]? found = null;
        _now = _writers[0];
        Start(_now, covered: false, int.MaxValue);
        try
        {
            foreach (var file in _files)
            {
                string status = Open(_now, file, file.Org is FileOrg.Sequential ? FileOpenMode.Input : mode);
                var records = new List<string>();
                while (status == "00")
                    if ((status = FileHarness.ReadNext(_now.Unit, file.Name, out string record)) == "00") records.Add(record);
                if (status != "10")
                {
                    if (status[0] != '3') return $"{mode} of {file.Name} was answered {status}";
                    refused ??= $"{mode} of {file.Name} was answered {status}";
                    continue;
                }
                int[] counts = [.. _writers.Select(w => CountOf(w.Index, records))];
                if (!IsAfter(file, records, counts)) return $"{file.Name} has records that no number of COMMITs gives: {string.Join(' ', records.Select(static r => r[..15]))}";
                if (found is not null && !found.SequenceEqual(counts)) return $"the files are not of one COMMIT: {file.Name} has {string.Join(' ', counts)}, the one before {string.Join(' ', found)}";
                found = counts;
            }
        }
        finally { _now.Unit.CloseAll(); }
        if (found is null) return null;
        foreach (var writer in _writers)
        {
            int count = found[writer.Index];
            if (count < writer.Answered || count > writer.Possible) return $"{count} COMMITs of writer {writer.Index}, and {writer.Answered} were answered of {writer.Possible}";
            if (refused is null) writer.Answered = writer.Possible = count;
        }
        return null;
    }

    /// <summary>The number of the last of <paramref name="records"/> that is <paramref name="writer"/>'s.</summary>
    private int CountOf(int writer, List<string> records) =>
        records.FindLast(r => r[4] == '0' + writer) is { } last ? (int.Parse(last.AsSpan(0, 4), System.Globalization.CultureInfo.InvariantCulture) - 1) / _writers.Length + 1 : 0;

    /// <summary>Whether <paramref name="records"/> are those of <paramref name="file"/> after <paramref name="counts"/> COMMITs of each writer: a sequential file has each writer's in their order, the
    /// others have all in the order of the keys.</summary>
    private bool IsAfter(ProofFile file, List<string> records, int[] counts)
    {
        bool isSequential = file.Org is FileOrg.Sequential;
        var after = _writers.Select(w => After(w.Index, counts[w.Index], isSequential).ToList()).ToList();
        if (!isSequential) return records.SequenceEqual(after.SelectMany(static r => r).Order(StringComparer.Ordinal));
        return records.Count == after.Sum(static r => r.Count) && _writers.All(w => records.Where(r => r[4] == '0' + w.Index).SequenceEqual(after[w.Index]));
    }

    private IEnumerable<string> After(int writer, int count, bool isSequential)
    {
        for (int n = isSequential ? 1 : Math.Max(1, count - Kept + 1); n <= count; n++) yield return $"{KeyOf(writer, n):D4}{Text(writer, n, changed: !isSequential && n < count)}";
    }

    /// <summary>The pages of a store on the one disk, of a run unit that can be dead: it is told nothing of that, and nothing it does reaches the medium.</summary>
    private sealed class FatedMedium(MemoryPageMedium.Handle handle, MemoryPageMedium pages, Writer writer, SeveralFilesProof disk) : IPageMedium
    {
        public long Length => handle.Length;

        public void Read(uint page, Span<byte> destination) => handle.Read(page, destination);

        public void ReadAt(long offset, Span<byte> destination) => handle.ReadAt(offset, destination);

        public void Write(uint page, ReadOnlySpan<byte> source)
        {
            if (writer.Goes()) handle.Write(page, source);
        }

        public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

        public void WriteAt(long offset, ReadOnlySpan<byte> source)
        {
            if (writer.Goes()) handle.WriteAt(offset, source);
        }

        public void Allocate(long length)
        {
            if (!writer.Goes()) return;
            if (length > Length) disk.NeedsRoom(length - Length);
            handle.Allocate(length);
        }

        public ILogView? Map(long offset, int length, int? storedFrom) => handle.Map(offset, length, storedFrom) is { } view ? new FatedView(view, writer) : null;

        public void Sync()
        {
            if (!writer.Goes()) return;
            if (disk._writers.Length > 1) pages.ViewsAreGone();   // only Linux has views of a file that others may have open, and there a sync covers everybody's
            handle.Sync();
        }

        public void SetLength(long bytes)
        {
            if (writer.Goes()) handle.SetLength(bytes);
        }
    }

    private sealed class FatedView(ILogView view, Writer writer) : ILogView
    {
        public void Write(int at, ReadOnlySpan<byte> source)
        {
            if (writer.Goes()) view.Write(at, source);
        }

        public void Read(int at, Span<byte> destination) => view.Read(at, destination);

        public void Flush()
        {
            if (writer.Goes()) view.Flush();
        }

        public void Dispose() => view.Dispose();
    }
}
