// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Random programs over sequential files under APPLY COMMIT, each statement compared with a small reference that says what the standard does: the status, the record a READ gives, the bytes of the
/// file after every COMMIT and ROLLBACK, and whether another run unit is kept out. One connector, two on one file, and one on each of two files.
/// <para>The reference: a COMMIT makes the run unit's view of the files the committed one (§2023:14.9.7.4 GR3), a ROLLBACK gives it back with the open state of each connector (§2023:14.9.36.4 GR3),
/// nobody sees a change in the file before the COMMIT, and a file lock stands from the OPEN to the COMMIT or ROLLBACK that follows the CLOSE (§2023:14.9.6.4 GR9, §2023:14.9.7.4 GR4).</para>
/// </summary>
public sealed class CommitControlWalkTests : SequentialCommitControlHarness
{
    /// <summary>A file as the reference has it: its records, or null when there is none.</summary>
    private sealed class ModelFile(string path)
    {
        internal readonly string Path = path;
        internal List<string>? Committed, Now;

        /// <summary>Which connector has read or rewritten which record of <see cref="Now"/> since the COMMIT: it is his until the next one or the ROLLBACK (§2023:9.1.16).</summary>
        internal readonly Dictionary<int, string> Locked = [];

        internal bool IsLockedAgainst(ModelConnector c, int at) => Locked.TryGetValue(at, out string? by) && by != c.Name;

        /// <summary>A DELETE FILE since the last COMMIT removes the committed file: nobody else has it until then.</summary>
        internal bool IsRemoved => Committed is not null && Now is null;
    }

    private sealed record ModelOpen(FileOpenMode Mode, int Position, bool IsAbsent, bool IsAtEnd);

    private sealed class ModelConnector(string name, ModelFile file, FileSharing sharing)
    {
        internal readonly string Name = name;
        internal readonly ModelFile File = file;
        internal readonly FileSharing Sharing = sharing;
        internal ModelOpen? Open, AtTheCommit;

        /// <summary>The OPEN that the connector is open by stood at the last COMMIT.</summary>
        internal bool IsOpenSinceBefore;

        /// <summary>Closed since the last COMMIT or ROLLBACK, with the file lock that its OPEN had.</summary>
        internal bool KeepsTheFile;

        /// <summary>The record that the last input-output statement on the connector gave, when that was a successful READ (§2023:9.1.13.7: '43' without one).</summary>
        internal int? JustRead;

        /// <summary>A ROLLBACK went by since the position was set: where there is nothing to read, both '10' and '46' say so.</summary>
        internal bool EndIsUncertain;

        internal bool HasTheFile => KeepsTheFile || Open is { IsAbsent: false };
    }

    private sealed class Walk
    {
        private readonly Random _random;
        private readonly bool _line, _optional;
        private readonly FileRegistry _registry;
        private readonly List<ModelFile> _files = [];
        private readonly List<ModelConnector> _connectors = [];
        private readonly List<string> _said = [];
        private int _next;

        /// <param name="directory">The directory of the files.</param>
        /// <param name="otherPath">The path by which every second connector of a file finds the directory.</param>
        /// <param name="seed">The number of the walk.</param>
        /// <param name="files">How many files there are.</param>
        /// <param name="connectorsOnAFile">How many connectors each file has.</param>
        internal Walk(string directory, string otherPath, int seed, int files, int connectorsOnAFile)
        {
            _random = new(seed);
            _line = _random.Next(3) == 0;
            _optional = connectorsOnAFile == 1 && _random.Next(2) == 0;
            _registry = _random.Next(4) == 0 ? new() : new() { Medium = new FaultHostMedium() };
            for (int i = 0; i < files; i++)
            {
                var file = new ModelFile(System.IO.Path.Combine(directory, $"f{i}.dat"));
                _files.Add(file);
                if (_random.Next(4) > 0)
                {
                    file.Committed = [.. Enumerable.Range(0, _random.Next(4)).Select(_ => NewRecord())];
                    File.WriteAllBytes(file.Path, Bytes(string.Concat(file.Committed), _line)!);
                    file.Now = [.. file.Committed];
                }
                for (int c = 0; c < connectorsOnAFile; c++)
                {
                    var sharing = connectorsOnAFile > 1 ? FileSharing.AllOther : _random.Next(3) switch { 0 => FileSharing.NoOther, 1 => FileSharing.ReadOnly, _ => FileSharing.AllOther };
                    var connector = new ModelConnector($"{(char)('F' + _connectors.Count)}", file, sharing);
                    _connectors.Add(connector);
                    _registry.Registration.Register(connector.Name, c % 2 == 0 ? file.Path : System.IO.Path.Combine(otherPath, $"f{i}.dat"), recordWidth: 2, lineSequential: _line, optional: _optional, varyMin: -1, varyMax: -1, edition: 2023);
                    _registry.Sharing.RegisterSharing(connector.Name, sharing, LockModeRequiredBy(sharing), multiple: false);
                    _registry.Transactions.RegisterCommitControl(connector.Name);
                }
            }
        }

        private string NewRecord()
        {
            int n = _next++;
            return $"{(char)('A' + n / 26 % 26)}{(char)('a' + n % 26)}";
        }

        internal void Run(int statements)
        {
            try
            {
                for (int i = 0; i < statements; i++) Step();
                bool abnormal = _random.Next(3) == 0;
                _said.Add(abnormal ? "ends abnormally" : "ends");
                Assert.Null(_registry.Transactions.EndTransactions(abnormal));
                _registry.CloseAll();
                foreach (var file in _files)
                {
                    if (!abnormal) file.Committed = file.Now;
                    AssertTheFileIsAsCommitted(file);
                    AssertNoLitter(file.Path);
                }
            }
            catch (Exception e) when (e is not OperationCanceledException)
            {
                throw new InvalidOperationException($"{(_line ? "lines" : "records")}{(_optional ? ", OPTIONAL" : "")}, {string.Join(" ", _connectors.Select(c => $"{c.Name}:{c.Sharing}"))}: {string.Join("; ", _said)}", e);
            }
        }

        private void Step()
        {
            var c = _connectors[_random.Next(_connectors.Count)];
            switch (_random.Next(20))
            {
                case < 5: Open(c, (FileOpenMode[])[FileOpenMode.Input, FileOpenMode.Output, FileOpenMode.Extend, FileOpenMode.IO]); break;
                case < 8: Close(c); break;
                case < 9: DeleteFile(c); break;
                case < 11: Commit(); break;
                case < 12: Rollback(); break;
                case < 15: Read(c); break;
                case < 18: Write(c); break;
                case < 19: Rewrite(c); break;
                default: AnotherRunUnitAsks(c.File); break;
            }
            foreach (var file in _files) AssertTheFileIsAsCommitted(file);
        }

        /// <summary>No change is in the file before the COMMIT. A file that an OPEN has created is there, without a record. While the run unit has the file for itself alone, nobody can look.</summary>
        private void AssertTheFileIsAsCommitted(ModelFile file)
        {
            string there;
            try
            {
                using var stream = new FileStream(file.Path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
                byte[] bytes = new byte[stream.Length];
                stream.ReadExactly(bytes);
                there = Show(bytes);
            }
            catch (FileNotFoundException) { there = Show(null); }
            catch (IOException) when (_connectors.Any(c => ReferenceEquals(c.File, file) && c.HasTheFile) || file.IsRemoved || file.Committed is null) { return; }
            if (file.Committed is null && there is "") return;
            Assert.Equal(Show(file.Committed is { } records ? Bytes(string.Concat(records), _line) : null), there);
        }

        private void Said(string statement, string expected, string actual)
        {
            _said.Add($"{statement} {actual}");
            Assert.Equal(expected, actual);
        }

        private IEnumerable<ModelConnector> OthersOn(ModelConnector c) => _connectors.Where(o => !ReferenceEquals(o, c) && ReferenceEquals(o.File, c.File));

        private void Open(ModelConnector c, FileOpenMode[] modes)
        {
            var mode = modes[_random.Next(modes.Length)];
            bool isThere = c.File.Now is not null;
            string expected =
                c.Open is not null ? "41"
                : mode is FileOpenMode.Output && OthersOn(c).Any(static o => o.HasTheFile) ? "61"   // Table 19: OUTPUT beside any other
                : mode is FileOpenMode.Output || isThere ? "00"
                : _optional ? "05" : "35";
            _registry.OpenStatic(c.Name, mode);
            Said($"OPEN {mode} {c.Name}", expected, _registry.Status(c.Name));
            c.JustRead = null;
            if (expected is not ("00" or "05")) return;
            bool isAbsent = !isThere && mode is FileOpenMode.Input;
            if (mode is FileOpenMode.Output || (!isThere && !isAbsent))
            {
                c.File.Now = [];
                c.File.Locked.Clear();
            }
            (c.Open, c.JustRead, c.EndIsUncertain, c.KeepsTheFile) = (new(mode, 0, isAbsent, false), null, false, false);
        }

        private void Close(ModelConnector c)
        {
            _registry.Close(c.Name);
            Said($"CLOSE {c.Name}", c.Open is null ? "42" : "00", _registry.Status(c.Name));
            if (c.Open is null) return;
            (c.KeepsTheFile, c.IsOpenSinceBefore, c.Open, c.JustRead) = (!c.Open.IsAbsent, false, null, null);
        }

        private void DeleteFile(ModelConnector c)
        {
            string expected = c.Open is not null ? "41" : OthersOn(c).Any(static o => o.HasTheFile) ? "62" : c.File.Now is null ? "05" : "00";
            Said($"DELETE FILE {c.Name}", expected, _registry.DeleteFile(c.Name));
            c.JustRead = null;
            if (expected is not "00") return;
            (c.File.Now, c.KeepsTheFile) = (null, false);
            c.File.Locked.Clear();
        }

        private void Commit()
        {
            _said.Add("COMMIT");
            Assert.Null(_registry.Transactions.Commit());
            foreach (var file in _files)
            {
                file.Committed = file.Now is { } now ? [.. now] : null;
                file.Locked.Clear();
            }
            foreach (var c in _connectors) (c.AtTheCommit, c.IsOpenSinceBefore, c.KeepsTheFile) = (c.Open, c.Open is not null, false);
        }

        private void Rollback()
        {
            _said.Add("ROLLBACK");
            Assert.Null(_registry.Transactions.Rollback());
            foreach (var file in _files)
            {
                file.Now = file.Committed is { } records ? [.. records] : null;
                file.Locked.Clear();
            }
            foreach (var c in _connectors)
            {
                // A connector that has been open since the COMMIT stands where it was, or at the end of the records that are left.
                if (c is { Open: { } open, IsOpenSinceBefore: true })
                    c.Open = open with { Position = Math.Min(open.Position, c.File.Now?.Count ?? 0) };
                else c.Open = c.AtTheCommit;
                c.IsOpenSinceBefore = c.Open is not null;
                (c.KeepsTheFile, c.JustRead, c.EndIsUncertain) = (false, null, true);
            }
        }

        private void Read(ModelConnector c)
        {
            string actual = _registry.ReadShared(c.Name, previous: false, FileRecordLock.None, advancingOnLock: false, ignoringLock: false, FileRetryKind.None, 0, out string image);
            if (c.Open is not { Mode: FileOpenMode.Input or FileOpenMode.IO } open)
            {
                Said($"READ {c.Name}", "47", actual);
                return;
            }
            bool isOne = !open.IsAbsent && !open.IsAtEnd && open.Position < c.File.Now!.Count;
            bool isLocked = isOne && c.File.IsLockedAgainst(c, open.Position);
            string expected = isLocked ? "51" : isOne ? "00" : open.IsAtEnd ? "46" : "10";
            if (!isOne && c.EndIsUncertain && actual is "10" or "46") expected = actual;
            Said($"READ {c.Name}", expected, actual);
            c.JustRead = isOne && !isLocked ? open.Position : null;
            if (isLocked) return;
            if (isOne) c.File.Locked[open.Position] = c.Name;
            if (isOne) Assert.Equal(c.File.Now![open.Position], image);
            c.Open = isOne ? open with { Position = open.Position + 1 } : open with { IsAtEnd = true };
        }

        private void Write(ModelConnector c)
        {
            string record = NewRecord();
            string expected = c.Open is { Mode: FileOpenMode.Output or FileOpenMode.Extend } ? "00" : "48";
            Said($"WRITE {c.Name} {record}", expected, _registry.WriteShared(c.Name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            c.JustRead = null;
            if (expected is "00") c.File.Now!.Add(record);   // a WRITE sets no lock under automatic locking (§2023:14.9.51.4 GR11)
        }

        private void Rewrite(ModelConnector c)
        {
            if (c.Open is { Mode: FileOpenMode.IO } && c.JustRead is null) Read(c);
            if (c.Open is { Mode: FileOpenMode.IO } && c.JustRead is null) return;
            int at = c.JustRead ?? -1;
            string record = NewRecord();
            string expected = c.Open is not { Mode: FileOpenMode.IO } ? "49" : c.File.IsLockedAgainst(c, at) ? "51" : "00";
            Said($"REWRITE {c.Name} {record}", expected, _registry.RewriteShared(c.Name, TransferRecord.Undivided(record), -1, FileRecordLock.None, FileRetryKind.None, 0));
            c.JustRead = null;
            if (expected is not "00") return;
            (c.File.Now![at], c.File.Locked[at]) = (record, c.Name);
        }

        /// <summary>An OPEN by another run unit that lets nobody else have the file is refused while this one has it, and changes nothing when it is not.</summary>
        private void AnotherRunUnitAsks(ModelFile file)
        {
            bool isHeld = file.IsRemoved || _connectors.Any(c => ReferenceEquals(c.File, file) && c.HasTheFile);
            var other = new Unit(file.Path, covered: false, sharing: FileSharing.NoOther, line: _line);
            string actual = other.Open(FileOpenMode.Extend);
            other.Close();
            if (file is { Committed: null, Now: null } && actual is "35" or "61") return;
            Said("another run unit's OPEN", isHeld ? "61" : file.Committed is null ? "35" : "00", actual);
        }
    }

    [Theory]
    [InlineData(1, 1, false)]
    [InlineData(1, 2, false)]
    [InlineData(1, 2, true)]
    [InlineData(2, 1, false)]
    public void Random_statements_do_what_the_reference_says(int files, int connectorsOnAFile, bool byTwoPaths)
    {
        string root = ScratchDirectory.Create("walk-"), links = ScratchDirectory.Create("walk-by-"), other = byTwoPaths ? Path.Combine(links, "other") : root;
        if (byTwoPaths) LinkDirectory(other, root);
        try
        {
            for (int seed = 0; seed < 250; seed++)
            {
                string directory = Directory.CreateDirectory(Path.Combine(root, $"{seed}")).FullName;
                try { new Walk(directory, Path.Combine(other, $"{seed}"), seed, files, connectorsOnAFile).Run(statements: 45); }
                catch (InvalidOperationException e) { throw new InvalidOperationException($"seed {seed}: {e.Message}\n{e.InnerException!.Message}", e.InnerException); }
            }
        }
        finally
        {
            ScratchDirectory.Remove(links);
            ScratchDirectory.Remove(root);
        }
    }
}
