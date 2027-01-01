// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>Another file of a COMMIT over several: whether its transaction is in its own pages (a relative or indexed file) or in a log, its absolute path, and the identity of the directory it is
/// in.</summary>
internal sealed record CommitParticipant(bool IsStore, string Path, PhysicalFileIdentity? Directory)
{
    internal static CommitParticipant At(bool isStore, string path) => new(isStore, path, HostFile.IdentityAt(System.IO.Path.GetDirectoryName(path)!));
}

/// <summary>The file whose log decides a COMMIT over several: its absolute path, and the identity of the directory it is in. A volume that is not mounted shows an empty directory in its place, which
/// is another one, and so is not taken for a log that is not there.</summary>
internal sealed record FirstParticipant(string Path, PhysicalFileIdentity? Directory)
{
    /// <summary>The first participant whose physical file is at the absolute path <paramref name="path"/>.</summary>
    internal static FirstParticipant At(string path) => new(path, HostFile.IdentityAt(System.IO.Path.GetDirectoryName(path)!));
}

/// <summary>
/// One COMMIT in a log (<see cref="TransactionLogFormat.Unit.Section"/>): the changes it makes to the file, and what the units behind it say has been done about them.
/// <para>The section of another file than the COMMIT's first names that one (<see cref="First"/>), and counts only when the first one's log has a section of the same transaction.</para>
/// </summary>
/// <param name="id">The transaction.</param>
/// <param name="boot">The start of the machine that wrote it (<see cref="HostBoot"/>); null where the host does not tell.</param>
/// <param name="changes">The changes.</param>
internal sealed class LogSection(TransactionId id, Guid? boot, LoggedChanges changes)
{
    internal TransactionId Id { get; } = id;

    internal Guid? Boot { get; } = boot;

    internal LoggedChanges Changes { get; } = changes;

    /// <summary>What others appended to the file between the section before and this one, or null.</summary>
    internal LoggedOthers? Before { get; init; }

    /// <summary>The space for the appended records; null for a section without any.</summary>
    internal LoggedSpace? Space { get; set; }

    /// <summary>What goes behind the content of the file that the COMMIT replaces; null when it replaces none.</summary>
    internal OldContentMark? Mark { get; set; }

    /// <summary>The file whose log decides; null when this one does.</summary>
    internal FirstParticipant? First { get; init; }

    /// <summary>The other files of the COMMIT; of its first file only.</summary>
    internal IReadOnlyList<CommitParticipant> Others { get; init; } = [];

    /// <summary>The section stands for everything before it: a redo after a power failure has given records a new place (<see cref="PowerFailureRedo"/>), or everything is on the medium and only an
    /// answer is still needed (<see cref="LogKeeper.Checkpoint"/>).</summary>
    internal bool IsRedo => Id == RedoId;

    /// <summary>A WIRE VALUE: the transaction of such a section.</summary>
    internal static TransactionId RedoId => default;

    /// <summary>Records of others that were found behind the replaced content, in the order found. They follow the appended ones.</summary>
    internal List<LoggedOthers> Followers { get; } = [];

    /// <summary>This run unit has carried out the COMMIT in every relative or indexed file of <see cref="Others"/>, so nobody has to look there. In memory only.</summary>
    internal bool AreItsStoresSettled { get; set; }

    /// <summary>Those of <see cref="Others"/> that may still need the answer whether the COMMIT was decided.</summary>
    internal IEnumerable<CommitParticipant> UnsettledOthers => AreItsStoresSettled ? Others.Where(static o => !o.IsStore) : Others;

    /// <summary>What the units behind the section say.</summary>
    internal bool IsMarked { get; set; }
    internal bool IsCommitted { get; set; }
    internal bool IsNotCommitted { get; set; }
    internal bool IsApplied { get; set; }

    /// <summary>The COMMIT made, replaced or removed the file, so it is brought to the medium by itself and not by a later checkpoint.</summary>
    internal bool IsBroughtAtOnce => Changes.Created is not null || Mark is not null || Changes.Replaced is not null || Changes.Removed is not null;

    /// <summary>Whether records go into the file behind its last one.</summary>
    internal bool HasRecords => Changes.AppendedCount > 0 || Followers.Count > 0;

    /// <summary>The bytes of the records.</summary>
    internal long RecordsLength => Changes.AppendedLength + Followers.Sum(f => (long)f.Length);

    // ── The payload ───────────────────────────────────────────────────────────────────────────────────────────────

    [Flags]
    private enum Parts : ushort { None = 0, NewFile = 1, Removed = 2, Created = 4, Space = 8, Before = 16, LineEnd = 32, First = 64, Form = 128, Mark = 256, RemovedLink = 512 }

    /// <summary>The payload of the unit that closes the section of <paramref name="changes"/>, whose records and rewrites are in the units before it.</summary>
    internal static byte[] Encode(TransactionId id, Guid? boot, LoggedChanges changes, long beforeOffset, byte[] before, LoggedSpace? space, FirstParticipant? first,
        IReadOnlyList<CommitParticipant> others, OldContentMark? mark)
    {
        using var bytes = new MemoryStream();
        using var writer = new BinaryWriter(bytes, Encoding.UTF8);
        Span<byte> name = stackalloc byte[TransactionId.Bytes];
        id.WriteTo(name);
        writer.Write(name);
        writer.Write((boot ?? Guid.Empty).ToByteArray());
        writer.Write((ushort)((changes.NewFile is null ? 0 : Parts.NewFile) | (mark is null ? 0 : Parts.Mark) | (changes.Removed is null ? 0 : Parts.Removed) | (changes.Removed?.Link is null ? 0 : Parts.RemovedLink) | (changes.Created is null ? 0 : Parts.Created)
            | (space is null ? 0 : Parts.Space) | (before.Length == 0 ? 0 : Parts.Before) | (changes.LineEnd is null ? 0 : Parts.LineEnd) | (first is null ? 0 : Parts.First) | (changes.Form is null ? 0 : Parts.Form)));
        if (mark is not null)
        {
            writer.Write(mark.At);
            writer.Write(mark.Random);
        }
        if (changes.Removed is { } removed) WriteIdentity(writer, removed.Identity);
        if (changes.Removed?.Link is { } link)
        {
            writer.Write(link.Path);
            WriteIdentity(writer, link.Identity);
        }
        if (changes.NewFile is { } newFile)
        {
            writer.Write(newFile.Name);
            WriteIdentity(writer, newFile.Identity);
        }
        if (changes.Created is { } created) WriteIdentity(writer, created.Identity);
        if (space is not null) writer.Write(EncodeSpace(space));
        if (before.Length > 0)
        {
            writer.Write(beforeOffset);
            writer.Write(before.Length);
            writer.Write(before);
        }
        if (changes.LineEnd is { } rule)
        {
            byte[] payload = rule.ToPayload();
            writer.Write(payload.Length);
            writer.Write(payload);
        }
        if (changes.Form is { } form)
        {
            writer.Write((byte)form.Kind);
            writer.Write(form.Length);
            writer.Write(form.Smallest);
        }
        if (first is not null)
        {
            writer.Write(first.Path);
            WriteIdentity(writer, first.Directory);
        }
        writer.Write(others.Count);
        foreach (var other in others)
        {
            writer.Write(other.IsStore);
            writer.Write(other.Path);
            WriteIdentity(writer, other.Directory);
        }
        writer.Flush();
        return bytes.ToArray();
    }

    /// <summary>The section whose closing unit has <paramref name="payload"/>, which is in the log at <paramref name="at"/>; null for one that this version cannot read.
    /// <paramref name="changes"/> has the records and rewrites of the units before it, and gets the rest.</summary>
    internal static LogSection? Decode(byte[] payload, long at, LoggedChanges changes)
    {
        try
        {
            using var bytes = new MemoryStream(payload);
            using var reader = new BinaryReader(bytes, Encoding.UTF8);
            var id = TransactionId.ReadFrom(reader.ReadBytes(TransactionId.Bytes));
            var boot = new Guid(reader.ReadBytes(16));
            var parts = (Parts)reader.ReadUInt16();
            var mark = parts.HasFlag(Parts.Mark) ? new OldContentMark(reader.ReadInt64(), reader.ReadBytes(OldContentMark.RandomBytes)) : null;
            if (parts.HasFlag(Parts.Removed))
            {
                var identity = ReadIdentity(reader);
                changes.NoteRemoved(new(identity) { Link = parts.HasFlag(Parts.RemovedLink) ? new(reader.ReadString(), ReadIdentity(reader)) : null });
            }
            if (parts.HasFlag(Parts.NewFile)) changes.NoteNewFile(new(reader.ReadString(), ReadIdentity(reader)));
            if (parts.HasFlag(Parts.Created)) changes.NoteCreated(new(ReadIdentity(reader)));
            var space = parts.HasFlag(Parts.Space) ? ReadSpace(reader) : null;
            LoggedOthers? before = null;
            if (parts.HasFlag(Parts.Before))
            {
                long offset = reader.ReadInt64();
                int length = reader.ReadInt32();
                before = new(offset, at + bytes.Position, length);
                bytes.Position += length;
            }
            if (parts.HasFlag(Parts.LineEnd))
            {
                if (LineEndRule.FromPayload(reader.ReadBytes(reader.ReadInt32())) is not { } rule) return null;
                changes.NoteLineEnd(rule);
            }
            if (parts.HasFlag(Parts.Form)) changes.NoteForm(new((RecordFormKind)reader.ReadByte(), reader.ReadInt32()) { Smallest = reader.ReadInt32() });
            var first = parts.HasFlag(Parts.First) ? new FirstParticipant(reader.ReadString(), ReadIdentity(reader)) : null;
            var others = new CommitParticipant[reader.ReadInt32()];
            for (int i = 0; i < others.Length; i++) others[i] = new(reader.ReadBoolean(), reader.ReadString(), ReadIdentity(reader));
            return new(id, boot == Guid.Empty ? null : boot, changes) { Before = before, Space = space, Mark = mark, First = first, Others = others };
        }
        catch (Exception e) when (e is EndOfStreamException or ArgumentException or IOException or OverflowException) { return null; }
    }

    private static void WriteIdentity(BinaryWriter writer, PhysicalFileIdentity? identity)
    {
        Span<byte> bytes = stackalloc byte[TransactionLogFormat.IdentityBytes];
        TransactionLogFormat.WriteIdentity(bytes, identity);
        writer.Write(bytes);
    }

    private static PhysicalFileIdentity? ReadIdentity(BinaryReader reader) => TransactionLogFormat.ReadIdentity(reader.ReadBytes(TransactionLogFormat.IdentityBytes));

    /// <summary>A WIRE VALUE: offset (8), length (8), the random bytes (16), the length of the lead (4) and the lead.</summary>
    internal static byte[] EncodeSpace(LoggedSpace space)
    {
        using var bytes = new MemoryStream();
        using var writer = new BinaryWriter(bytes);
        writer.Write(space.Offset);
        writer.Write(space.Length);
        writer.Write(space.Random);
        writer.Write(space.Lead.Length);
        writer.Write(space.Lead);
        writer.Flush();
        return bytes.ToArray();
    }

    private static LoggedSpace ReadSpace(BinaryReader reader)
    {
        long offset = reader.ReadInt64(), length = reader.ReadInt64();
        byte[] random = reader.ReadBytes(LoggedSpace.RandomBytes);
        return new(offset, length, random, reader.ReadBytes(reader.ReadInt32()));
    }

    /// <summary>The space in the payload of a <see cref="TransactionLogFormat.Unit.Space"/>; null for one that is none.</summary>
    internal static LoggedSpace? DecodeSpace(byte[] payload)
    {
        try
        {
            using var reader = new BinaryReader(new MemoryStream(payload));
            var space = ReadSpace(reader);
            return space.Random.Length == LoggedSpace.RandomBytes ? space : null;
        }
        catch (Exception e) when (e is EndOfStreamException or ArgumentException) { return null; }
    }
}
