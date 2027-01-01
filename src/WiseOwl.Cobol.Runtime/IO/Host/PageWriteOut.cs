// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.MemoryMappedFiles;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using Microsoft.Win32.SafeHandles;
using WiseOwl.Cobol.Runtime.Interop;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>
/// What was written to a file since its last sync, so that the next one takes less time. The host's sync hands pages that lie here and there in the file to the device on one thread. 12,000 of them took
/// <c>FlushFileBuffers</c> 230 ms on NTFS and 810 ms on ReFS, and 100 and 220 ms when several threads had written them out before it; 4,000 took <c>fdatasync</c> 24 ms on ext4, and 17.
/// <para>It promises nothing. The sync follows and finds little to do, and its answer alone says that the bytes are durable. A page the device refuses here is a refusal of the sync all the
/// same: on Linux the sync reports it, and nothing says that Windows would ask the device for it again.</para>
/// <para>On Windows it goes through a view of the file, so there it is for a file held alone on a disk <see cref="HostSpace.WritesThroughMapping"/> knows: nobody can shorten a file with a view on it.</para>
/// </summary>
internal sealed class PageWriteOut
{
    /// <summary>What <c>FlushViewOfFile</c> answers now and then while the host itself writes the same pages out. They are still to be written, and the sync writes them.</summary>
    private const int ERROR_LOCK_VIOLATION = 33;

    /// <summary>With fewer stretches than this the threads take longer than they save.</summary>
    private const int WorthThreads = 64;

    /// <summary>As many calls at once. More were faster on ReFS and slower on NTFS.</summary>
    private const int Threads = 8;

    /// <summary>More stretches than this are not remembered (1 MiB of memory): the sync finds the rest itself.</summary>
    private const int MostStretches = 1 << 16;

    private readonly Lock _gate = new();

    /// <summary>A seam for tests: the error of the host for the n-th stretch that is written out through a view, 0 for none.</summary>
    internal Func<int, int>? RefusalOf { get; set; }

    /// <summary>What was written since the last <see cref="Run"/>, and the list the run before had.</summary>
    private List<(long At, long Bytes)> _written = [], _spare = [];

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
        List<(long At, long Bytes)> written;
        lock (_gate) (written, _written, _spare) = (_written, _spare, []);
        if (written.Count >= WorthThreads)
            if (OperatingSystem.IsWindows()) ThroughView(file, written);
            else if (HostAbi.IsLinux64) ByStretches(file, written);
        written.Clear();
        lock (_gate) _spare = written;
    }

    /// <summary>How many stretches one call of <c>sync_file_range</c> begins to write.</summary>
    private const int StretchesPerCall = 256;

    /// <summary>A call begins to write what is changed between two places, and finds that itself. A file system that has no such call says so, and the sync does all of it.</summary>
    private static void ByStretches(SafeFileHandle file, List<(long At, long Bytes)> written)
    {
        written.Sort(static (x, y) => x.At.CompareTo(y.At));
        bool added = false;
        try
        {
            file.DangerousAddRef(ref added);
            int fd = (int)file.DangerousGetHandle();
            OnThreads((written.Count + StretchesPerCall - 1) / StretchesPerCall, i =>
            {
                var (from, last) = (written[i * StretchesPerCall].At, written[Math.Min(written.Count, (i + 1) * StretchesPerCall) - 1]);
                _ = LibC.SyncFileRange(fd, from, last.At + last.Bytes - from, LibC.SYNC_FILE_RANGE_WRITE);
                return true;
            });
        }
        finally { if (added) file.DangerousRelease(); }
    }

    /// <summary>Do <paramref name="part"/> for each of <paramref name="parts"/> parts until one answers false. On threads of their own: each waits for the device nearly all the time, and the
    /// program's own work can need every thread of the pool.</summary>
    private static void OnThreads(int parts, Func<int, bool> part)
    {
        int next = -1, stopped = 0;
        void Work()
        {
            for (int i; Volatile.Read(ref stopped) == 0 && (i = Interlocked.Increment(ref next)) < parts;)
                if (!part(i)) Volatile.Write(ref stopped, 1);
        }
        var others = new Thread[Math.Min(Threads, parts) - 1];
        for (int i = 0; i < others.Length; i++) (others[i] = new Thread(Work, 128 << 10) { IsBackground = true, Name = "sync" }).Start();
        Work();
        foreach (var other in others) other.Join();
    }

    [SupportedOSPlatform("windows")]
    private void ThroughView(SafeFileHandle file, List<(long At, long Bytes)> written)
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
            int refused = 0;
            OnThreads(written.Count, i =>
            {
                int error = RefusalOf?.Invoke(i) ?? 0;
                if (error == 0 && !Kernel32.FlushViewOfFile(start + (nint)(written[i].At - from), (nuint)written[i].Bytes)) error = Marshal.GetLastPInvokeError();
                if (error is 0 or ERROR_LOCK_VIOLATION) return true;
                Interlocked.CompareExchange(ref refused, error, 0);
                return false;
            });
            if (refused != 0) throw new IOException(Marshal.GetPInvokeErrorMessage(refused), unchecked((int)0x80070000) | refused);
        }
        finally { bytes.Dispose(); }   // the handle, not the accessor, which would flush all of the view once more
    }
}
