// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The names and the units of a transaction log. A run unit keeps the changes that its transactions make to one physical file F in one log, <c>log-&lt;32 hex digits&gt;</c> in the
/// directory beside F (<see cref="SidecarLockFiles.LockDirectoryOf"/>), and F gets none of them before the COMMIT is decided (§2023:9.1.18). These are wire values: two versions of the
/// runtime read each other's logs.
/// <para>The log is a sequence of units (<see cref="ChainedUnits"/>) in SECTIONS, one for each transaction, each begun by a <see cref="Unit.Header"/> and over with a
/// <see cref="Unit.Finished"/>. Only the last section says anything.</para>
/// </summary>
internal static class TransactionLogFormat
{
    /// <summary>What every name of a log begins with.</summary>
    internal const string LogPrefix = "log-";

    internal const string NewContentPrefix = "new-";
    internal const string DecisionPrefix = "decide-";

    internal static ReadOnlySpan<byte> Magic => "WOLT"u8;
    internal const ushort Version = 1;

    /// <summary>The bytes of a physical file's identity: its kind (1), the volume (8) and the file's number on it (16), and its birth (8).</summary>
    internal const int IdentityBytes = 1 + 8 + 16 + 8;

    /// <summary>The kinds of the units.</summary>
    internal enum Unit : byte
    {
        /// <summary>A new transaction begins, and everything before is over: magic (4), <see cref="Version"/> (2), transaction id (16), organization of the connector that began it (1),
        /// identity of F at the first change (<see cref="IdentityBytes"/>), and the path the program gave, in UTF-8, for messages only.</summary>
        Header = (byte)'H',

        /// <summary>F did not exist, and an OPEN created it empty: its identity.</summary>
        Created = (byte)'N',

        /// <summary>The content is replaced: the organization of the new content (1), the signature of F before it (<see cref="ContentSignature"/>), and for a relative or indexed file the
        /// name of the new content in UTF-8. Every change of the content before it is void, and so is a <see cref="Removed"/>.</summary>
        Replaced = (byte)'T',

        /// <summary>One record that goes behind the last one of F: its bytes as they go into the file, framing and line end included.</summary>
        Append = (byte)'A',

        /// <summary>A record the transaction appended is rewritten: its number among the appended ones, from 0 (8), and its bytes, all of them.</summary>
        AppendAgain = (byte)'E',

        /// <summary>What ends the line F ends in before the first appended record follows it (<see cref="LineEndRule"/>).</summary>
        LineEnd = (byte)'L',

        /// <summary>A rewrite in place: offset (8), the record's number in F from 1 (8), length (4), the bytes F holds there, the bytes that replace them. It voids every earlier one whose bytes it overlaps.</summary>
        Rewrite = (byte)'W',

        /// <summary>F is removed: its identity. Every change of the content before it is void.</summary>
        Removed = (byte)'D',

        /// <summary>The transaction asked to commit: the number of units before it in its section (8), and the absolute path of the decide file in UTF-8, which is empty when this log
        /// decides alone.</summary>
        Asked = (byte)'P',

        /// <summary>Where the space for the appended records is, or will be: offset (8), length (8), 16 random bytes, and what goes into it before the first record (0 to 2 bytes). The last
        /// one counts, and a <see cref="SpaceDurable"/> or <see cref="SpaceGivenBack"/> before it does not count for it.</summary>
        Space = (byte)'S',

        /// <summary>The space is durable. No payload.</summary>
        SpaceDurable = (byte)'X',

        /// <summary>The space is given back; written before the file is cut. No payload.</summary>
        SpaceGivenBack = (byte)'V',

        /// <summary>Records of others that were found behind the replaced content: the offset they had there (8), and their bytes. They follow the appended records.</summary>
        Others = (byte)'O',

        /// <summary>The transaction is over here, committed or rolled back: nothing is done for this section again. No payload.</summary>
        Finished = (byte)'Z',
    }

    /// <summary>The name of a new log.</summary>
    internal static string DrawLogName() => LogPrefix + Guid.NewGuid().ToString("N");

    /// <summary>The name of the paged store that a relative or indexed file will consist of when transaction <paramref name="id"/>, which replaced its content, is committed.</summary>
    internal static string NewContentName(TransactionId id) => NewContentPrefix + id;

    /// <summary>The name of the decide file of a transaction over more than one file.</summary>
    internal static string DecisionName(TransactionId id) => DecisionPrefix + id;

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
