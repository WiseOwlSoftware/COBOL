// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The names and the units of a transaction log. A physical file F under commit control has one log, in the directory beside F (<see cref="SidecarLockFiles.LockDirectoryOf"/>), which every run
/// unit that commits changes to F writes to, one after the other (<see cref="LogLock"/>). Nothing is written to it before a COMMIT (§2023:9.1.18). These are wire values: two versions of the runtime
/// read each other's logs.
/// <para>The log is a sequence of units (<see cref="ChainedUnits"/>): a <see cref="Unit.Header"/>, then SECTIONS, one for each COMMIT. A section is the changes, in <see cref="Unit.Records"/>
/// and <see cref="Unit.Rewrites"/>, and the <see cref="Unit.Section"/> that closes it: without that one the changes before it say nothing. The units behind a section say what has been done
/// about it.</para>
/// </summary>
internal static class TransactionLogFormat
{
    /// <summary>What every name of a log begins with; the identity of the physical file follows.</summary>
    internal const string LogPrefix = "log-";

    /// <summary>The paged store that a relative or indexed file will consist of when the transaction that replaced its content is committed.</summary>
    internal const string NewContentPrefix = "new-";

    /// <summary>The note of a transaction that created F, or gives it new content: held while the transaction is open (<see cref="TransactionNote"/>).</summary>
    internal const string NotePrefix = "made-";

    /// <summary>The changes of an open transaction that are too many for memory: held while it is open (<see cref="ChangeBuffer"/>).</summary>
    internal const string SpillPrefix = "spill-";

    /// <summary>A log whose changes nobody can bring in, kept for the user: nobody reads it again.</summary>
    internal const string OrphanPrefix = "orphan-";

    internal static ReadOnlySpan<byte> Magic => "WOLT"u8;
    internal const ushort Version = 2;

    /// <summary>The bytes of a physical file's identity: its kind (1), the volume (8) and the file's number on it (16), and its birth (8).</summary>
    internal const int IdentityBytes = 1 + 8 + 16 + 8;

    /// <summary>The kinds of the units.</summary>
    internal enum Unit : byte
    {
        /// <summary>The first unit: magic (4), <see cref="Version"/> (2), a random name of this log (16), identity of F (<see cref="IdentityBytes"/>), how many of F's first bytes were on the medium
        /// then (8), and 8 bytes that are zero.</summary>
        Header = (byte)'G',

        /// <summary>Records that go behind the last one of F: how many (4), the length of each (4), and their bytes as they go into the file, framing and line end included.</summary>
        Records = (byte)'A',

        /// <summary>Rewrites in place: how many (4), and for each its offset (8), the record's number in F from 1 (8), the length (4), the bytes F holds there, and the bytes that replace
        /// them.</summary>
        Rewrites = (byte)'W',

        /// <summary>The changes before it are one COMMIT's (<see cref="LogSection"/>). Once the medium has this unit, the COMMIT is decided, unless the section names a first participant.</summary>
        Section = (byte)'Z',

        /// <summary>The space for the appended records has a new place (<see cref="LoggedSpace"/>). The last one counts, and a <see cref="SpaceMade"/> or <see cref="SpaceGivenBack"/> before it does
        /// not count for it.</summary>
        Space = (byte)'S',

        /// <summary>The space was made. No payload. The last of this and <see cref="SpaceGivenBack"/> counts.</summary>
        SpaceMade = (byte)'X',

        /// <summary>The space is given back; written before the file is cut. No payload.</summary>
        SpaceGivenBack = (byte)'V',

        /// <summary>The space was given back and the medium has the cut: nothing that stands at its places from now on is of this log. No payload.</summary>
        SpaceIsGone = (byte)'v',

        /// <summary>The host has refused a sync of F or of this log, so that the medium may lack what was written since the last <see cref="Checkpoint"/> though a later sync is answered: whoever syncs
        /// either writes it again first. No payload.</summary>
        SyncRefused = (byte)'?',

        /// <summary>Records of others that were found behind the replaced content: the place (8) that the mark of the old content gets instead, and the bytes. They follow the appended records. The space
        /// and <see cref="OldContentMarked"/> before this count no more.</summary>
        Others = (byte)'O',

        /// <summary>The medium has the mark behind the replaced content (<see cref="OldContentMark"/>). From here on a file in which it does not stand has been cut. No payload.</summary>
        OldContentMarked = (byte)'m',

        /// <summary>The first participant's log says that the COMMIT was decided. No payload.</summary>
        Committed = (byte)'C',

        /// <summary>The COMMIT was not decided: the section counts for nothing. No payload.</summary>
        NotCommitted = (byte)'U',

        /// <summary>Everything of the section has been written to F. No payload.</summary>
        Applied = (byte)'Y',

        /// <summary>The medium has everything before, in F and in every other file of those COMMITs, and nothing of it is ever done again: the length of F then (8).</summary>
        Checkpoint = (byte)'K',
    }

    /// <summary>The name of the log of the file with <paramref name="identity"/>. It holds the identity because another file can come to the path while a run unit has this one open.</summary>
    internal static string LogName(PhysicalFileIdentity? identity) =>
        identity is { } known ? $"{LogPrefix}{known.Volume:x}.{known.File:x}.{known.Birth:x}" : LogPrefix + "unknown";

    /// <summary>The name of the paged store that a relative or indexed file will consist of when transaction <paramref name="id"/>, which replaced its content, is committed.</summary>
    internal static string NewContentName(TransactionId id) => NewContentPrefix + id;

    /// <summary>The name of the note of transaction <paramref name="id"/>.</summary>
    internal static string NoteName(TransactionId id) => NotePrefix + id;

    private const byte NoIdentity = 0, PosixIdentity = 1, WindowsIdentity = 2;

    private static byte IdentityKindOfThisHost => OperatingSystem.IsWindows() ? WindowsIdentity : PosixIdentity;

    internal static void WriteIdentity(Span<byte> into, PhysicalFileIdentity? identity)
    {
        into[..IdentityBytes].Clear();
        if (identity is not { } known) return;
        into[0] = IdentityKindOfThisHost;
        BinaryPrimitives.WriteUInt64LittleEndian(into[1..], known.Volume);
        BinaryPrimitives.WriteUInt128LittleEndian(into[9..], known.File);
        BinaryPrimitives.WriteInt64LittleEndian(into[25..], known.Birth);
    }

    /// <summary>Null when there is none, or one in another host's terms.</summary>
    internal static PhysicalFileIdentity? ReadIdentity(ReadOnlySpan<byte> from) =>
        from[0] is NoIdentity || from[0] != IdentityKindOfThisHost ? null
            : new(BinaryPrimitives.ReadUInt64LittleEndian(from[1..]), BinaryPrimitives.ReadUInt128LittleEndian(from[9..]), BinaryPrimitives.ReadInt64LittleEndian(from[25..]));
}

/// <summary>A WIRE VALUE: the organization of a file whose content a transaction replaced, which says where the new content is: in the log's own appended records, or in a paged store
/// beside it (<see cref="TransactionLogFormat.NewContentName"/>).</summary>
internal enum LoggedOrganization : byte
{
    /// <summary>A plain file: sequential, line sequential, print.</summary>
    Plain = 0,

    /// <summary>A relative or indexed file.</summary>
    Keyed = 1,
}
