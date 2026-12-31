// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Buffers;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.IO.Sharing;

/// <summary>
/// The new content that a transaction gave a relative or indexed file goes over the file, which keeps its identity, its links and its rights. The new content is a paged store beside the log and
/// stays there until all of it is on the medium, so the copy can stop at any point and be made again.
/// <para>Pages 0 to 2, which say what is in the others, go last and after a sync: a file that has them, and the length, has all of it.</para>
/// </summary>
internal static class NewContentCommit
{
    private const int HeadBytes = 3 * PageHeader.PageSize;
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
        if (!IsIn(content.SafeFileHandle, length, file))
        {
            Copy(content.SafeFileHandle, HeadBytes, length, file);
            file.SetLength(length);
            file.Flush(flushToDisk: true);
            Copy(content.SafeFileHandle, 0, Math.Min(HeadBytes, length), file);
        }
        file.Flush(flushToDisk: true);
    }

    private static bool IsIn(SafeFileHandle content, long length, FileStream file)
    {
        if (file.Length != length) return false;
        int head = (int)Math.Min(HeadBytes, length);
        byte[] wanted = new byte[head], there = new byte[head];
        return ReadWhole(content, wanted, 0) && ReadWhole(file.SafeFileHandle, there, 0) && wanted.AsSpan().SequenceEqual(there);
    }

    private static void Copy(SafeFileHandle content, long from, long to, FileStream file)
    {
        byte[] buffer = ArrayPool<byte>.Shared.Rent(CopiedAtOnce);
        try
        {
            for (long at = from; at < to;)
            {
                int count = (int)Math.Min(CopiedAtOnce, to - at);
                if (!ReadWhole(content, buffer.AsSpan(0, count), at)) throw new EndOfStreamException("the new content of the file is shorter than it was");
                file.Position = at;
                file.Write(buffer, 0, count);
                at += count;
            }
        }
        finally { ArrayPool<byte>.Shared.Return(buffer); }
    }

    private static bool ReadWhole(SafeFileHandle file, Span<byte> into, long at)
    {
        while (!into.IsEmpty)
        {
            int read = RandomAccess.Read(file, into, at);
            if (read == 0) return false;
            into = into[read..];
            at += read;
        }
        return true;
    }
}
