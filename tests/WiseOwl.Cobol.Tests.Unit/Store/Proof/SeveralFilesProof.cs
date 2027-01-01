// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// One program after another COMMITs over the same files, a sequential one and some relative and indexed ones, on one disk that is full for most of the time; each is killed at a random operation or
/// refused one, and now and then the power fails. What one leaves the next one finds: the logs that could not be shortened, and the files as large as they can be. So a file comes into states that one
/// fault on a file in order does not show.
/// <para>A transaction adds a record with the next number to every file, changes the one before and removes an old one from the relative and indexed files. What must hold, by §2023:14.9.7.4 GR3,
/// §2023:9.1.18.1 and §2023:9.1.18.5: every file is as after the same number of COMMITs, and that is the number of those that were answered, or one more when the last one got no answer. On the full
/// disk a file may refuse to be opened ('30'); when there is room again it may not.</para>
/// </summary>
internal sealed class SeveralFilesProof : IDisposable
{
    /// <summary>As many of the last records a relative or indexed file has.</summary>
    private const int Kept = 20;

    private const int Width = 300;

    private sealed record ProofFile(string Name, FileOrg Org, string Path, MemoryPageMedium Pages);

    private readonly Random _random;
    private readonly string _directory = ScratchDirectory.Create("several-");
    private readonly ProofFile[] _files;
    private readonly FaultHostMedium.Machine _machine = new();
    private readonly bool _maps;
    private readonly StringBuilder _told = new();

    /// <summary>What all files together can have on the disk.</summary>
    private long _room = long.MaxValue;

    private FaultHostMedium _host = new();

    /// <summary>The operation at which the run unit of now dies, and whether it is dead: no medium takes anything from it then.</summary>
    private int _diesIn;
    private bool _isDead;

    /// <summary>The COMMITs that were answered, and those that may be in the files.</summary>
    private int _answered, _possible;

    private SeveralFilesProof(int seed)
    {
        _random = new Random(seed);
        _maps = seed % 2 == 0;
        string[] names = (seed % 3) switch { 0 => ["I", "R"], 1 => ["S", "I", "R"], _ => ["R", "S", "Q", "I"] };
        _files = [.. names.Select(name => new ProofFile(name, name switch { "S" => FileOrg.Sequential, "I" => FileOrg.Indexed, _ => FileOrg.Relative }, Path.Combine(_directory, name + ".dat"), new()))];
    }

    /// <summary>The run units that were killed, those that were refused something, and the OPENs that the full disk refused.</summary>
    public int Kills { get; private set; }

    public int Refusals { get; private set; }

    public int RefusedOpens { get; private set; }

    public string Told => _told.ToString();

    /// <summary>Let <paramref name="programs"/> programs run one after the other. Answers what went wrong, or null.</summary>
    public static string? Run(int seed, int programs, out SeveralFilesProof proof)
    {
        using var made = proof = new SeveralFilesProof(seed);
        string? wrong;
        PageMediumObserver.AtPath = path => Array.Find(made._files, f => f.Path == path) is { } file ? made.PagesOf(file) : null;
        PageMediumObserver.Memory = new(16);
        try { wrong = made.RunAll(programs); }
        catch (Exception e) when (e is not OutOfMemoryException) { wrong = e.ToString(); }
        finally { (PageMediumObserver.AtPath, PageMediumObserver.Memory) = (null, null); }
        return wrong is null ? null : $"seed {seed}: {wrong}\n{made._told}";
    }

    public void Dispose() => ScratchDirectory.Remove(_directory);

    private string? RunAll(int programs)
    {
        var first = NewRunUnit(covered: false);
        foreach (var file in _files)
        {
            if (Open(first, file, FileOpenMode.Output) is not "00" and var status) return $"OPEN OUTPUT of {file.Name}: {status}";
            first.Close(file.Name);
        }
        first.CloseAll();
        _host.SyncDirectory(_directory);   // the files are there before the first fault
        for (int i = 1; i <= programs; i++)
        {
            bool wasFull = _room != long.MaxValue;
            if (!wasFull && i > 1 || _random.Next(8) == 0) _room = wasFull ? long.MaxValue : Used() + _random.Next(0, 30) * PageHeader.PageSize;
            _told.AppendLine($"  -- program {i}, {(_room == long.MaxValue ? "room" : $"{(_room - Used()) / PageHeader.PageSize} pages left")}, {_answered} to {_possible} COMMITs");
            if (Program() is { } wrong) return $"program {i}: {wrong}";
            if (Look() is { } other) return $"after program {i}: {other}";
        }
        return null;
    }

    private long Used()
    {
        long used = 0;
        foreach (string path in Directory.EnumerateFiles(_directory, "*", SearchOption.AllDirectories)) used += new FileInfo(path).Length;
        return used + _files.Sum(static f => f.Pages.Length);
    }

    private FileRegistry NewRunUnit(bool covered, int diesIn = int.MaxValue)
    {
        (_isDead, _diesIn) = (false, diesIn);
        _host = new FaultHostMedium { On = _machine };
        _host.WhenOperated = operation =>
        {
            if (!Goes()) throw new FaultHostMedium.Death();
            if (operation.StartsWith("write", StringComparison.Ordinal)) NeedsRoom(1);
        };
        var unit = new FileRegistry { Medium = _host };
        foreach (var file in _files)
        {
            FileHarness.Register(unit, file.Name, file.Path, file.Org, recordWidth: Width);
            if (covered) unit.Transactions.RegisterCommitControl(file.Name);
        }
        return unit;
    }

    /// <summary>One operation of any medium: whether the run unit is alive behind it.</summary>
    private bool Goes()
    {
        if (!_isDead && _diesIn-- <= 0) _isDead = true;
        return !_isDead;
    }

    private void NeedsRoom(long more)
    {
        if (_room != long.MaxValue && Used() + more > _room) throw new IOException("simulated full disk");
    }

    private FatedMedium PagesOf(ProofFile file)
    {
        var handle = file.Pages.Open(Guid.NewGuid().ToString("N"));
        handle.Maps = _maps;
        return new FatedMedium(handle, this);
    }

    private string Open(FileRegistry unit, ProofFile file, FileOpenMode mode)
    {
        if (file.Org is not FileOrg.Sequential) PageMediumObserver.Value = _ => PagesOf(file);
        try { unit.OpenStatic(file.Name, mode); }
        finally { PageMediumObserver.Value = null; }
        return unit.Status(file.Name);
    }

    private static string Text(int number, bool changed) => $"{(changed ? "changed" : "new")} {number}".PadRight(Width - 4, (char)('a' + number % 26));

    /// <summary>A program that COMMITs until it is refused something, killed, or has done enough.</summary>
    private string? Program()
    {
        if (_answered != _possible) return null;   // nobody could read the files, so nobody knows the next number
        int next = _answered + 1, last = next + _random.Next(1, 60);
        var unit = NewRunUnit(covered: true, _random.Next(6) == 0 ? int.MaxValue : _random.Next(1, _random.Next(2) == 0 ? 60 : 600));
        bool isInOrder = false;
        try
        {
            foreach (var file in _files)
                if (Open(unit, file, file.Org is FileOrg.Sequential ? FileOpenMode.Extend : FileOpenMode.IO) is not "00" and var status)
                {
                    RefusedOpens++;
                    return Refused(status, $"OPEN of {file.Name}");
                }
            if (unit.Transactions.Commit() is { } notOpened) return Refused(unit.Status(notOpened), "COMMIT of the OPENs");   // a ROLLBACK closes what was opened since (§2023:14.9.36.4 GR3)
            for (; next <= last && !_isDead; next++)
            {
                bool isTakenBack = _random.Next(7) == 0;
                foreach (var file in _files)
                    foreach (var (what, status) in Change(unit, file, next))
                        if (status != "00") return Refused(status, $"{what} {file.Name} {next}");
                if (isTakenBack)
                {
                    if (unit.Transactions.Rollback() is { } notTakenBack) return Refused(unit.Status(notTakenBack), $"ROLLBACK {next}");
                    next--;
                    continue;
                }
                _possible = next;
                string? refused = unit.Transactions.Commit();
                if (_isDead) break;
                if (refused is not null)
                {
                    string? wrong = Refused(unit.Status(refused), $"COMMIT {next}");
                    _ = unit.Transactions.Rollback();
                    return wrong;
                }
                _answered = next;
            }
            isInOrder = true;
            return null;
        }
        catch (Exception) when (_isDead) { return null; }
        finally { End(unit, isInOrder); }
    }

    private static IEnumerable<(string What, string Status)> Change(FileRegistry unit, ProofFile file, int number)
    {
        yield return ("WRITE", FileHarness.Write(unit, file.Name, file.Org, number, Text(number, changed: false)));
        if (file.Org is FileOrg.Sequential) yield break;
        if (number > 1) yield return ("REWRITE", FileHarness.Rewrite(unit, file.Name, file.Org, number - 1, Text(number - 1, changed: true)));
        if (number > Kept) yield return ("DELETE", FileHarness.Delete(unit, file.Name, file.Org, number - Kept));
    }

    /// <summary>What is wrong with a refusal: nothing when the disk is full, and nothing when the run unit is dead, which nobody hears.</summary>
    private string? Refused(string status, string what)
    {
        _told.AppendLine($"    {what}: {(_isDead ? "death" : status)}");
        if (_isDead) return null;
        Refusals++;
        return _room != long.MaxValue && status[0] == '3' ? null : $"{what} was answered {status}";
    }

    /// <summary>The run unit ends, or its death is carried out, and sometimes the power goes with it.</summary>
    private void End(FileRegistry unit, bool isInOrder)
    {
        if (!_isDead && isInOrder && _random.Next(2) == 0)
        {
            try { unit.CloseAll(); }
            catch (Exception) when (_isDead) { }
            if (!_isDead) return;
        }
        Kills++;
        _isDead = true;
        bool losesPower = _random.Next(3) == 0;
        _told.AppendLine($"    dies{(losesPower ? " with the power" : "")}, {_answered} COMMITs answered, {_possible} possible");
        if (losesPower) _host.FailPower();
        else _host.Kill();
        try { unit.CloseAll(); }
        catch (FaultHostMedium.Death) { }
        foreach (var file in _files) file.Pages.ViewsAreGone();
        if (!losesPower) return;
        double kept = _random.Next(3) * 0.5;
        foreach (var file in _files) file.Pages.PowerLoss(_ => _random.NextDouble() < kept);
    }

    /// <summary>What another program finds: on the full disk first, and when that refuses it, on one with room.</summary>
    private string? Look()
    {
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
        var unit = NewRunUnit(covered: false);
        var counts = new List<(string Name, int Count)>();
        try
        {
            foreach (var file in _files)
            {
                string status = Open(unit, file, file.Org is FileOrg.Sequential ? FileOpenMode.Input : mode);
                var records = new List<string>();
                while (status == "00")
                    if ((status = FileHarness.ReadNext(unit, file.Name, out string record)) == "00") records.Add(record);
                if (status != "10")
                {
                    if (status[0] != '3') return $"{mode} of {file.Name} was answered {status}";
                    refused ??= $"{mode} of {file.Name} was answered {status}";
                    continue;
                }
                int count = records.Count == 0 ? 0 : int.Parse(records[^1].AsSpan(0, 4), System.Globalization.CultureInfo.InvariantCulture);
                if (!records.SequenceEqual(After(file, count))) return $"{file.Name} has records that no number of COMMITs gives: {string.Join(' ', records.Select(static r => r[..14]))}";
                counts.Add((file.Name, count));
            }
        }
        finally { unit.CloseAll(); }
        string all = string.Join(", ", counts.Select(static c => $"{c.Name} {c.Count}"));
        if (counts.Count == 0) return null;
        int found = counts[0].Count;
        if (counts.Any(c => c.Count != found)) return $"the files are not of one COMMIT: {all}";
        if (found < _answered || found > _possible) return $"{all} COMMITs, and {_answered} were answered of {_possible}";
        if (refused is null) _answered = _possible = found;
        return null;
    }

    /// <summary>The records of <paramref name="file"/> after <paramref name="count"/> COMMITs.</summary>
    private static IEnumerable<string> After(ProofFile file, int count)
    {
        bool isSequential = file.Org is FileOrg.Sequential;
        for (int n = isSequential ? 1 : Math.Max(1, count - Kept + 1); n <= count; n++) yield return $"{n:D4}{Text(n, changed: !isSequential && n < count)}";
    }

    /// <summary>The pages of a store on the one disk, of a run unit that can be dead: it is told nothing of that, and nothing it does reaches the medium.</summary>
    private sealed class FatedMedium(MemoryPageMedium.Handle handle, SeveralFilesProof disk) : IPageMedium
    {
        public long Length => handle.Length;

        public void Read(uint page, Span<byte> destination) => handle.Read(page, destination);

        public void ReadAt(long offset, Span<byte> destination) => handle.ReadAt(offset, destination);

        public void Write(uint page, ReadOnlySpan<byte> source)
        {
            if (disk.Goes()) handle.Write(page, source);
        }

        public void WriteRun(uint first, IReadOnlyList<byte[]> pages) => PageWiseMedium.WriteRun(this, first, pages);

        public void WriteAt(long offset, ReadOnlySpan<byte> source)
        {
            if (disk.Goes()) handle.WriteAt(offset, source);
        }

        public void Allocate(long length)
        {
            if (!disk.Goes()) return;
            if (length > Length) disk.NeedsRoom(length - Length);
            handle.Allocate(length);
        }

        public ILogView? Map(long offset, int length, int? storedFrom) => handle.Map(offset, length, storedFrom) is { } view ? new FatedView(view, disk) : null;

        public void Sync()
        {
            if (disk.Goes()) handle.Sync();
        }

        public void SetLength(long bytes)
        {
            if (disk.Goes()) handle.SetLength(bytes);
        }
    }

    private sealed class FatedView(ILogView view, SeveralFilesProof disk) : ILogView
    {
        public void Write(int at, ReadOnlySpan<byte> source)
        {
            if (disk.Goes()) view.Write(at, source);
        }

        public void Read(int at, Span<byte> destination) => view.Read(at, destination);

        public void Flush()
        {
            if (disk.Goes()) view.Flush();
        }

        public void Dispose() => view.Dispose();
    }
}
