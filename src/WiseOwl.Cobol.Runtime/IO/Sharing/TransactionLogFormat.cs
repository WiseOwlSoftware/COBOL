// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers.Binary;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The names and the bytes of a transaction's log. A run unit's transaction keeps the changes it makes to one physical file F in one log,
/// <c>txn-&lt;tid&gt;.log</c> in the directory beside F (<see cref="SidecarLockFiles.LockDirectoryOf"/>), and F gets none of them before the COMMIT is decided
/// (§2023:9.1.18). These are wire values: two versions of the runtime read each other's logs.
/// <para>Little-endian. A log is a sequence of UNITS, each <c>kind (1) | length (4) | payload | CRC-32C of the three (4)</c>. A unit that is short, or whose checksum fails, ends the
/// log: it and everything after it do not count. The kinds are <see cref="Unit"/>'s; the first unit is the header.</para>
/// </summary>
internal static class TransactionLogFormat
{
    /// <summary>What every name of a transaction's log begins with.</summary>
    internal const string LogPrefix = "txn-";

    /// <summary>What every name of a transaction's log ends in.</summary>
    internal const string LogSuffix = ".log";

    private const string NewContentPrefix = "new-";
    private const string DecisionPrefix = "decide-";

    internal static ReadOnlySpan<byte> Magic => "WOLT"u8;
    internal const ushort Version = 1;

    /// <summary>The bytes a unit has around its payload.</summary>
    internal const int UnitHeadBytes = 5, ChecksumBytes = 4, UnitOverhead = UnitHeadBytes + ChecksumBytes;

    /// <summary>The bytes of a physical file's identity: its kind, the volume and the file's number on it.</summary>
    internal const int IdentityBytes = 1 + 8 + 16;

    /// <summary>The kinds of the units.</summary>
    internal enum Unit : byte
    {
        /// <summary>The header: magic (4), <see cref="Version"/> (2), transaction id (16), organization of the connector that began it (1), identity of F at the first change
        /// (<see cref="IdentityBytes"/>), and the path the program gave, in UTF-8, for messages only.</summary>
        Header = (byte)'H',

        /// <summary>F did not exist, and an OPEN created it empty: its identity.</summary>
        Created = (byte)'N',

        /// <summary>The content is replaced: the organization of the new content (1), then the signature of F before it (<see cref="ContentSignature"/>). Every change of the content
        /// before it is void, and so is a <see cref="Removed"/>.</summary>
        Replaced = (byte)'T',

        /// <summary>One record that goes behind the last one of F: its bytes as they go into the file, framing and line end included.</summary>
        Append = (byte)'A',

        /// <summary>A record the transaction appended is rewritten: its number among the appended ones, from 0 (8), and its bytes, all of them.</summary>
        AppendAgain = (byte)'E',

        /// <summary>What ends the line F ends in before the first appended record follows it (<see cref="LineEndRule"/>).</summary>
        LineEnd = (byte)'L',

        /// <summary>A rewrite in place: offset (8), length (4), the bytes F holds there, the bytes that replace them. It voids every earlier one whose bytes it overlaps.</summary>
        Rewrite = (byte)'W',

        /// <summary>F is removed: its identity. Every change of the content before it is void.</summary>
        Removed = (byte)'D',

        /// <summary>The transaction asked to commit: the number of units before (8), the SHA-256 of all bytes before (32), and the absolute path of the decision file in UTF-8, which
        /// is empty when this log decides alone. The last unit.</summary>
        Asked = (byte)'P',
    }

    /// <summary>The name of the log of transaction <paramref name="id"/>.</summary>
    internal static string LogName(TransactionId id) => LogPrefix + id + LogSuffix;

    /// <summary>The name of the paged store that a relative or indexed file will consist of when transaction <paramref name="id"/>, which replaced its content, is committed.</summary>
    internal static string NewContentName(TransactionId id) => NewContentPrefix + id;

    /// <summary>The name of the decision of a transaction over more than one file.</summary>
    internal static string DecisionName(TransactionId id) => DecisionPrefix + id;

    /// <summary>The transaction whose log <paramref name="name"/> is; null for any other name.</summary>
    internal static TransactionId? OfLogName(string name) =>
        name.StartsWith(LogPrefix, StringComparison.Ordinal) && name.EndsWith(LogSuffix, StringComparison.Ordinal) && name.Length > LogPrefix.Length + LogSuffix.Length
            && TransactionId.TryParse(name.AsSpan(LogPrefix.Length, name.Length - LogPrefix.Length - LogSuffix.Length), out var id) ? id : null;

    private const byte NoIdentity = 0, PosixIdentity = 1, WindowsIdentity = 2;

    private static byte IdentityKindOfThisHost => OperatingSystem.IsWindows() ? WindowsIdentity : PosixIdentity;

    internal static void WriteIdentity(Span<byte> into, PhysicalFileIdentity? identity)
    {
        into[..IdentityBytes].Clear();
        if (identity is not { } known) return;
        into[0] = IdentityKindOfThisHost;
        BinaryPrimitives.WriteUInt64LittleEndian(into[1..], known.Volume);
        BinaryPrimitives.WriteUInt128LittleEndian(into[9..], known.File);
    }

    /// <summary>Null when the log has none, or has one in another host's terms.</summary>
    internal static PhysicalFileIdentity? ReadIdentity(ReadOnlySpan<byte> from) =>
        from[0] is NoIdentity || from[0] != IdentityKindOfThisHost ? null
            : new(BinaryPrimitives.ReadUInt64LittleEndian(from[1..]), BinaryPrimitives.ReadUInt128LittleEndian(from[9..]));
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
