// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.MemoryMappedFiles;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// What was written to a file since its last sync, so that the next one takes less time on Windows. <c>FlushFileBuffers</c> writes pages that lie here and there in the file nearly one after the other,
/// whatever the device could do at once: 12,000 of them took 230 ms on NTFS and 810 ms on ReFS, and 100 and 220 ms when several threads had written them out before it.
/// <para>It promises nothing. <c>FlushFileBuffers</c> follows and finds little to do, and its answer alone says that the bytes are durable. A page the device refuses here is a refusal of the sync all the
/// same: nothing says that the host would ask the device for it again.</para>
/// <para>It goes through a view of the file, so it is for a file held alone on a disk <see cref="HostSpace.WritesThroughMapping"/> knows: nobody can shorten a file with a view on it.</para>
/// </summary>
internal sealed class PageWriteOut
{
    /// <summary>What <c>FlushViewOfFile</c> answers now and then while the host itself writes the same pages out. They are still to be written, and the sync writes them.</summary>
    private const int ERROR_LOCK_VIOLATION = 33;

    /// <summary>With fewer stretches than this the threads take longer than they save.</summary>
    private const int WorthThreads = 64;

    /// <summary>As many pages on their way at once. More were faster on ReFS and slower on NTFS.</summary>
    private const int Threads = 8;

    /// <summary>More stretches than this are not remembered (1 MiB of memory): the sync finds the rest itself.</summary>
    private const int MostStretches = 1 << 16;

    private readonly Lock _gate = new();
    private List<(long At, long Bytes)> _written = [];

    /// <summary><paramref name="bytes"/> bytes were written at <paramref name="at"/>.</summary>
    public void Wrote(long at, int bytes)
    {
        lock (_gate)
        {
            if (_written.Count > 0 && _written[^1] is var last && last.At + last.Bytes == at) _written[^1] = (last.At, last.Bytes + bytes);
            else if (_written.Count < MostStretches) _written.Add((at, bytes));
        }
    }

    /// <summary>Write out what was written to <paramref name="file"/> since the last call. The caller syncs the file next.</summary>
    /// <exception cref="IOException">The device refused a page.</exception>
    public void Run(SafeFileHandle file)
    {
        if (!OperatingSystem.IsWindows()) return;
        List<(long At, long Bytes)> written;
        lock (_gate) (written, _written) = (_written, []);
        if (written.Count >= WorthThreads) OnThreads(file, written);
    }

    [SupportedOSPlatform("windows")]
    private static void OnThreads(SafeFileHandle file, List<(long At, long Bytes)> written)
    {
        long from = written.Min(static w => w.At), to = written.Max(static w => w.At + w.Bytes);
        MemoryMappedViewAccessor view;
        try
        {
            using var mapping = MemoryMappedFile.CreateFromFile(file, null, 0, MemoryMappedFileAccess.ReadWrite, HandleInheritability.None, leaveOpen: true);
            view = mapping.CreateViewAccessor(from, to - from, MemoryMappedFileAccess.ReadWrite);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or ArgumentException or OutOfMemoryException) { return; }   // no view of it: the sync does all of it
        var bytes = view.SafeMemoryMappedViewHandle;
        try
        {
            nint start = bytes.DangerousGetHandle() + (nint)view.PointerOffset;
            int next = -1, refused = 0;
            void Work()
            {
                for (int i; Volatile.Read(ref refused) == 0 && (i = Interlocked.Increment(ref next)) < written.Count;)
                    if (!Kernel32.FlushViewOfFile(start + (nint)(written[i].At - from), (nuint)written[i].Bytes) && Marshal.GetLastPInvokeError() is var error and not ERROR_LOCK_VIOLATION)
                        Interlocked.CompareExchange(ref refused, error, 0);
            }
            // Threads of their own: each waits for the device nearly all the time, and the program's own work can need every thread of the pool.
            var others = new Thread[Threads - 1];
            for (int i = 0; i < others.Length; i++) (others[i] = new Thread(Work, 128 << 10) { IsBackground = true, Name = "sync" }).Start();
            Work();
            foreach (var other in others) other.Join();
            if (refused != 0) throw new IOException(Marshal.GetPInvokeErrorMessage(refused), unchecked((int)0x80070000) | refused);
        }
        finally { bytes.Dispose(); }   // the handle, not the accessor, which would flush all of the view once more
    }
}
