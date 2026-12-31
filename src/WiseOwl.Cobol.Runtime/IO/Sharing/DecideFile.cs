// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>One file of a COMMIT over several: whether its transaction is in its own pages (a relative or indexed file) or in a log, its identity, and its absolute path.</summary>
internal sealed record CommitParticipant(bool IsStore, PhysicalFileIdentity? Identity, string Path);

/// <summary>What a decide file says: its transaction and files, whether it was decided, and which of the files need it no more.</summary>
internal sealed record DecideFileContent(TransactionId Id, IReadOnlyList<CommitParticipant> Participants, bool IsDecided, IReadOnlySet<int> Settled);

/// <summary>
/// The file that decides a COMMIT over several files (§2023:9.1.18.1: <i>"the changes to the records in those files are interdependent for that unit of work"</i>): once its unit <c>C</c> is on
/// the medium, every file of the COMMIT is committed; before, none is. It lies in the lock directory of the COMMIT's first file and is there, synced, before any file names it, so whoever finds
/// one of them after the run unit has died reads the answer here, whichever it is (<see cref="Look"/>). Its absence is no answer: a volume that is not mounted looks like an empty directory.
/// <para>Its units (<see cref="ChainedUnits"/>): <c>U</c>, the first: magic <c>WOLD</c>, version (2), transaction id (16), number of files (4), and for each file its kind (1: 0 a log, 1 a
/// store), its identity, the length of its path (4) and the path in UTF-8. <c>C</c>, no payload: committed. <c>s</c>, a file's number (4): that file needs this one no more, whatever became of the
/// COMMIT, and the medium holds it so.</para>
/// <para>The run unit that makes it holds it exclusively until the COMMIT is over, as it holds a log. Whoever acts for a dead one holds it for the time of a look or of a note.</para>
/// </summary>
internal sealed class DecideFile : IDisposable
{
    private const ushort Version = 1;
    private const byte FilesUnit = (byte)'U', CommittedUnit = (byte)'C', SettledUnit = (byte)'s';

    private static ReadOnlySpan<byte> Magic => "WOLD"u8;

    private readonly IHostMedium _medium;
    private readonly FileStream _file;
    private readonly HashSet<int> _settled = [];
    private long _end, _undecidedEnd;
    private uint _check, _undecidedCheck;

    private DecideFile(IHostMedium medium, string path, FileStream file, TransactionId id, IReadOnlyList<CommitParticipant> participants) =>
        (_medium, Path, _file, Id, Participants) = (medium, path, file, id, participants);

    internal string Path { get; }

    internal TransactionId Id { get; }

    internal IReadOnlyList<CommitParticipant> Participants { get; }

    // ── The run unit's own COMMIT ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>Make the decide file of transaction <paramref name="id"/> over <paramref name="participants"/>, undecided and durable with its name and its directory's. Throws
    /// <see cref="IOException"/> or <see cref="UnauthorizedAccessException"/> where the host refuses; nothing names the file yet, so what is left of it is nobody's.</summary>
    internal static DecideFile Create(IHostMedium medium, TransactionId id, IReadOnlyList<CommitParticipant> participants)
    {
        string directory = SidecarLockFiles.LockDirectoryOf(participants[0].Path), name = TransactionLogFormat.DecisionName(id);
        var made = new DecideFile(medium, System.IO.Path.Combine(directory, name), medium.CreateTransactionLog(directory, name), id, participants);
        try
        {
            made.Append(FilesUnit, EncodeFiles(id, participants));
            made._file.Flush(flushToDisk: true);
            medium.SyncDirectory(directory);
            medium.SyncDirectory(System.IO.Path.GetDirectoryName(directory)!);
            (made._undecidedEnd, made._undecidedCheck) = (made._end, made._check);
            return made;
        }
        catch
        {
            made.Remove();
            throw;
        }
    }

    /// <summary>Decide the COMMIT. Its return is the decision. Throws <see cref="IOException"/> where the host refuses the write or its sync; the caller then takes the decision back
    /// (<see cref="Withdraw"/>).</summary>
    internal void Decide()
    {
        Append(CommittedUnit, default);
        _file.Flush(flushToDisk: true);
    }

    /// <summary>Take back a decision whose write or sync was refused. Throws <see cref="IOException"/> where the host refuses that too: whether the COMMIT is decided is then known to nobody.</summary>
    internal void Withdraw()
    {
        _file.SetLength(_undecidedEnd);
        _file.Flush(flushToDisk: true);
        (_end, _check) = (_undecidedEnd, _undecidedCheck);
    }

    /// <summary>File <paramref name="index"/> needs the decision no more, and the medium holds it so. Not synced: a lost note is written again.</summary>
    internal void NoteSettled(int index)
    {
        if (!_settled.Add(index)) return;
        Span<byte> number = stackalloc byte[sizeof(int)];
        BinaryPrimitives.WriteInt32LittleEndian(number, index);
        Append(SettledUnit, number);
    }

    /// <summary>Whether every file needs it no more.</summary>
    internal bool IsDone => _settled.Count == Participants.Count;

    /// <summary>The COMMIT is over: close and remove the file, and the directory when nothing else is in it. A name the host does not give up is the next entry step's.</summary>
    internal void Remove()
    {
        _medium.RetireName(Path);
        _file.Dispose();
        _medium.RetireDirectory(System.IO.Path.GetDirectoryName(Path)!);
    }

    public void Dispose() => _file.Dispose();

    private void Append(byte kind, ReadOnlySpan<byte> payload)
    {
        byte[] unit = new byte[ChainedUnits.Overhead + payload.Length];
        uint check = _check;
        ChainedUnits.Encode(unit, kind, ref check, payload);
        _file.Position = _end;
        _file.Write(unit);
        (_end, _check) = (_end + unit.Length, check);
    }

    private static byte[] EncodeFiles(TransactionId id, IReadOnlyList<CommitParticipant> participants)
    {
        using var bytes = new MemoryStream();
        using var writer = new BinaryWriter(bytes);
        Span<byte> fixedPart = stackalloc byte[Math.Max(TransactionId.Bytes, TransactionLogFormat.IdentityBytes)];
        writer.Write(Magic);
        writer.Write(Version);
        id.WriteTo(fixedPart);
        writer.Write(fixedPart[..TransactionId.Bytes]);
        writer.Write(participants.Count);
        foreach (var participant in participants)
        {
            byte[] path = Encoding.UTF8.GetBytes(participant.Path);
            writer.Write(participant.IsStore ? (byte)1 : (byte)0);
            TransactionLogFormat.WriteIdentity(fixedPart, participant.Identity);
            writer.Write(fixedPart[..TransactionLogFormat.IdentityBytes]);
            writer.Write(path.Length);
            writer.Write(path);
        }
        return bytes.ToArray();
    }

    // ── A dead run unit's COMMIT ──────────────────────────────────────────────────────────────────────────────────

    /// <summary>Take over the decide file at <paramref name="path"/>, whose run unit is dead or dying: null when another process holds it past a bounded wait
    /// (<paramref name="isPatient"/>), when this process may not write it, or when it is not whole (<paramref name="isWhole"/> false: it was never finished, so nothing names it). Throws
    /// <see cref="IOException"/> when the host does not give it, or it is another version's.</summary>
    private static DecideFile? Take(IHostMedium medium, string path, bool isPatient, out DecideFileContent? content, out bool isWhole)
    {
        (content, isWhole) = (null, true);
        FileStream? file = null;
        for (int attempt = 0; file is null; attempt++)
        {
            SidecarLockFiles.PauseBeforeRetry(attempt);
            var state = medium.TakeTransactionLog(path, out file);
            if (state is HostFile.LockFileState.Dead) break;
            if (state is not HostFile.LockFileState.Live) throw new IOException($"'{path}' is not to be had: {state}");
            if (!isPatient || attempt >= SidecarLockFiles.PublishAttempts) return null;
        }
        DecideFile? taken = null;
        try
        {
            if (!file!.CanWrite) return null;
            var read = new Reader();
            var (end, check) = ChainedUnits.Read(file, 0, 0, read.Take);
            if (read.IsUnknown) throw new IOException($"'{path}' is another version's");
            if (read.Files is not { } files)
            {
                isWhole = false;
                return null;
            }
            content = new(files.Id, files.Participants, read.IsDecided, read.Settled);
            taken = new(medium, path, file, files.Id, files.Participants) { _end = end, _check = check };
            taken._settled.UnionWith(read.Settled);
            return taken;
        }
        finally { if (taken is null) file!.Dispose(); }
    }

    /// <summary>What the decide file at <paramref name="decidePath"/> says. The caller knows the COMMIT's run unit to be dead. An answer that cannot be had is told on standard error, once for each
    /// decide file. One that says "committed" is made durable first, for the run unit may have died before its sync: a power failure must not take back what was acted on.</summary>
    internal static CommitDecision Look(IHostMedium medium, string decidePath)
    {
        try
        {
            using var file = Take(medium, decidePath, isPatient: true, out var content, out _);
            if (content is not null)
            {
                if (content.IsDecided) file!._file.Flush(flushToDisk: true);
                return content.IsDecided ? CommitDecision.Committed : CommitDecision.NotCommitted;
            }
        }
        catch (Exception e) when (IsRefusal(e)) { }
        LostRecords.ReportUndecidable(decidePath);
        return CommitDecision.Unknown;
    }

    /// <summary>The file at <paramref name="hostPath"/> needs the decision of the decide file at <paramref name="decidePath"/> no more, and the medium holds it so: note it, and remove the decide
    /// file with the last note. One that cannot be had is left to the entry step of the file it lies beside (<see cref="Sweep"/>).</summary>
    internal static void NoteSettled(IHostMedium medium, string decidePath, string hostPath) =>
        NoteSettled(medium, decidePath, files => files.TakeWhile(f => !HostFile.PhysicalFileComparer.Equals(f.Path, hostPath)).Count());

    /// <summary>The same for the file that is number <see cref="PreparedCommit.Index"/> of <paramref name="commit"/>.</summary>
    internal static void NoteSettled(IHostMedium medium, PreparedCommit commit) => NoteSettled(medium, commit.DecidePath, _ => commit.Index);

    private static void NoteSettled(IHostMedium medium, string decidePath, Func<IReadOnlyList<CommitParticipant>, int> which)
    {
        try
        {
            using var file = Take(medium, decidePath, isPatient: true, out _, out _);
            if (file is null) return;
            int index = which(file.Participants);
            if (index < file.Participants.Count) file.NoteSettled(index);
            if (file.IsDone) file.Remove();
        }
        catch (Exception e) when (IsRefusal(e)) { }
    }

    /// <summary>The decide file at <paramref name="path"/>, found by the entry step of the file it lies beside: when its run unit is dead, note every file that turns out to need it no more though
    /// nobody noted it, and remove it when all do. One that was never whole is removed: nothing names it. <paramref name="mayNeed"/> asks about one file and answers true when it cannot
    /// tell.</summary>
    internal static void Sweep(IHostMedium medium, string path, Func<CommitParticipant, TransactionId, bool> mayNeed)
    {
        try
        {
            using var file = Take(medium, path, isPatient: false, out var content, out bool isWhole);
            if (!isWhole) medium.RetireName(path);
            if (file is null) return;
            for (int i = 0; i < content!.Participants.Count; i++)
                if (!content.Settled.Contains(i) && !mayNeed(content.Participants[i], content.Id)) file.NoteSettled(i);
            if (file.IsDone) file.Remove();
        }
        catch (Exception e) when (IsRefusal(e)) { }
    }

    private sealed class Reader
    {
        internal (TransactionId Id, IReadOnlyList<CommitParticipant> Participants)? Files { get; private set; }

        internal bool IsDecided { get; private set; }

        internal HashSet<int> Settled { get; } = [];

        internal bool IsUnknown { get; private set; }

        internal void Take(ChainedUnits.Found unit, ReadOnlySpan<byte> payload)
        {
            if (Files is null != (unit.Kind == FilesUnit)) IsUnknown = true;
            else if (unit.Kind == FilesUnit) Files = Decode(payload);
            else if (unit.Kind == CommittedUnit) IsDecided = true;
            else if (unit.Kind == SettledUnit) Settled.Add(BinaryPrimitives.ReadInt32LittleEndian(payload));
            else IsUnknown = true;
        }

        private (TransactionId Id, IReadOnlyList<CommitParticipant> Participants)? Decode(ReadOnlySpan<byte> from)
        {
            if (!from.StartsWith(Magic) || BinaryPrimitives.ReadUInt16LittleEndian(from[Magic.Length..]) != Version)
            {
                IsUnknown = true;
                return null;
            }
            from = from[(Magic.Length + sizeof(ushort))..];
            var id = TransactionId.ReadFrom(from);
            from = from[TransactionId.Bytes..];
            var participants = new CommitParticipant[BinaryPrimitives.ReadInt32LittleEndian(from)];
            from = from[sizeof(int)..];
            for (int i = 0; i < participants.Length; i++)
            {
                bool isStore = from[0] != 0;
                var identity = TransactionLogFormat.ReadIdentity(from[1..]);
                from = from[(1 + TransactionLogFormat.IdentityBytes)..];
                int length = BinaryPrimitives.ReadInt32LittleEndian(from);
                participants[i] = new(isStore, identity, Encoding.UTF8.GetString(from.Slice(sizeof(int), length)));
                from = from[(sizeof(int) + length)..];
            }
            return (id, participants);
        }
    }

    private static bool IsRefusal(Exception e) => e is IOException or UnauthorizedAccessException;
}
