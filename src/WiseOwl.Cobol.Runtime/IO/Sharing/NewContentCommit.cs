// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers;
using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The new content that a transaction gave a relative or indexed file goes over the file, which keeps its identity, its links and its rights. The new content is a paged store beside the log and
/// stays there until all of it is on the medium, so a copy that stopped at any point is made again from the start. Nothing in the file can tell a whole copy from a part of one: two stores with
/// different records can have the same first pages and the same length.
/// </summary>
internal static class NewContentCommit
{
    private const int CopiedAtOnce = 1024 * 1024;

    /// <summary>Have the medium acknowledge the new content at <paramref name="path"/>, before the COMMIT is decided. <paramref name="handle"/>: one of the run unit's on it that writes, or
    /// null.</summary>
    internal static void Sync(IHostMedium medium, string path, FileStream? handle)
    {
        var file = handle ?? medium.OpenAuxiliary(path, FileMode.Open, FileAccess.ReadWrite);
        try { file.Flush(flushToDisk: true); }
        finally { if (handle is null) file.Dispose(); }
        medium.SyncDirectory(Path.GetDirectoryName(path)!);
    }

    /// <summary>Bring the new content at <paramref name="path"/> into <paramref name="file"/>, which nobody else has open, and have the medium acknowledge it.</summary>
    internal static void Apply(IHostMedium medium, string path, FileStream file)
    {
        using var content = medium.OpenAuxiliary(path, FileMode.Open, FileAccess.Read);
        long length = content.Length;
        byte[] buffer = ArrayPool<byte>.Shared.Rent(CopiedAtOnce);
        try
        {
            file.Position = 0;
            for (long at = 0; at < length;)
            {
                int count = RandomAccess.Read(content.SafeFileHandle, buffer.AsSpan(0, CopiedAtOnce), at);
                if (count == 0) throw new EndOfStreamException("the new content of the file is shorter than it was");
                file.Write(buffer, 0, count);
                at += count;
            }
        }
        finally { ArrayPool<byte>.Shared.Return(buffer); }
        file.SetLength(length);
        file.Flush(flushToDisk: true);
    }
}
