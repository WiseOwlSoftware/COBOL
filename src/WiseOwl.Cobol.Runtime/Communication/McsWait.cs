// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Text;

namespace WiseOwl.Cobol.Runtime.Communication;

/// <summary>
/// A <c>Waits</c> row: the run unit <paramref name="RunId"/> waits in a RECEIVE for data in a queue structure or a terminal (§2002:A.2.5.3 GR5 b). This record is the one
/// codec of the row. Its key is the tag <c>W</c>, then <c>Q</c> and the queue's path or <c>T</c> and the terminal's name, 0x00 and the run id, so the rows of one queue or terminal
/// are one range. Its value is the stamp, 8 bytes big-endian, and the bell's path in UTF-8.
/// </summary>
/// <param name="Kind">What is waited on: <see cref="EndpointKind.Queue"/> or <see cref="EndpointKind.Terminal"/>.</param>
/// <param name="Path">The queue's level names, or the terminal's name alone.</param>
/// <param name="RunId">The waiter's run id.</param>
/// <param name="Stamp">A serial drawn when the row was written: a later ask of the same waiter has another.</param>
/// <param name="BellPath">The waiter's bell, at the path the waiter bound.</param>
internal sealed record McsWait(EndpointKind Kind, string[] Path, string RunId, ulong Stamp, string BellPath)
{
    /// <summary>The first byte of every row's key.</summary>
    internal const byte Tag = (byte)'W';

    private const byte OwnerEnd = 0x00, PathEnd = 0x01;

    /// <summary>The keys of every row on the queue or terminal at <paramref name="path"/> start with this. The 0x00 ends the path, so the rows of the queues below it are not among them.</summary>
    internal static byte[] KeyPrefix(EndpointKind kind, string[] path) => [Tag, (byte)kind, .. McsTables.EndpointBody(kind, path), OwnerEnd];

    /// <summary>The key of the row of the run unit <paramref name="runId"/> on the queue or terminal at <paramref name="path"/>.</summary>
    internal static byte[] KeyOf(EndpointKind kind, string[] path, string runId) => [.. KeyPrefix(kind, path), .. Encoding.UTF8.GetBytes(runId)];

    /// <summary>The row's value.</summary>
    internal byte[] EncodeValue()
    {
        var value = new byte[sizeof(ulong) + Encoding.UTF8.GetByteCount(BellPath)];
        BinaryPrimitives.WriteUInt64BigEndian(value, Stamp);
        Encoding.UTF8.GetBytes(BellPath, value.AsSpan(sizeof(ulong)));
        return value;
    }

    /// <summary>The row that <paramref name="key"/> and <paramref name="value"/> hold.</summary>
    /// <exception cref="McsRefusalException">They are not a row this MCS writes.</exception>
    internal static McsWait Decode(byte[] key, byte[] value)
    {
        int end = key.Length > 2 ? Array.IndexOf(key, OwnerEnd, 2) : -1;
        if (end < 0 || (EndpointKind)key[1] is not (EndpointKind.Queue or EndpointKind.Terminal) || value.Length < sizeof(ulong))
            throw new McsRefusalException("a Waits row is not one this MCS writes");
        var kind = (EndpointKind)key[1];
        string body = Encoding.UTF8.GetString(key, 2, end - 2);
        return new McsWait(kind, kind is EndpointKind.Queue ? body.Split((char)PathEnd, StringSplitOptions.RemoveEmptyEntries) : [body],
            Encoding.UTF8.GetString(key, end + 1, key.Length - end - 1), BinaryPrimitives.ReadUInt64BigEndian(value), Encoding.UTF8.GetString(value, sizeof(ulong), value.Length - sizeof(ulong)));
    }
}
