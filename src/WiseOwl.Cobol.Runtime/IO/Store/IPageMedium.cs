// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.IO.Host;

namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The medium a keyed store's pages live on: read
/// page n, write page n, sync, and the length, over <see cref="PageHeader.PageSize"/>-byte pages. The production
/// medium is <see cref="HandlePageMedium"/> (positional I/O through the connector's own handle); the unit tests' medium
/// is an in-memory page array that logs every write and sync and can lose, keep, tear or age them, so every crash point
/// runs deterministically on every host.
/// <para>A host refusal is an <see cref="IOException"/> (or <see cref="UnauthorizedAccessException"/>): a full medium,
/// a quota, a revoked handle, a failed read or sync. <see cref="PagedFile"/> answers it as §2023:9.1.13.6 GR1's '30' at the
/// statement it refused; nothing else is caught, so a fault no medium can report is never mistaken for one. The one
/// refusal with another answer is a write the host refuses because the file cannot grow further: the medium reports it
/// as <see cref="MediumSizeLimitException"/>, and a changing statement it refuses answers the boundary ('24').</para></summary>
internal interface IPageMedium
{
    /// <summary>The medium's length in bytes. A store's file is always a whole number of pages; the file an
    /// <c>OPEN OUTPUT</c> creates over need not be (a format-5 whole store, any foreign file), and a refused creation
    /// gives it back exactly this length (§2023:14.9.27.4 GR25).</summary>
    long Length { get; }

    /// <summary>Read page <paramref name="page"/> into <paramref name="destination"/> (one page); every byte at or past
    /// <see cref="Length"/> reads as zero, so a page wholly past the end fails every checksum.</summary>
    void Read(uint page, Span<byte> destination);

    /// <summary>Write one page at <paramref name="page"/>, extending the medium when the page lies past its end. The
    /// write is handed to the operating environment: a process death keeps it, a power loss before the next
    /// <see cref="Sync"/> may not.</summary>
    void Write(uint page, ReadOnlySpan<byte> source);

    /// <summary>Write <paramref name="pages"/>, whole pages one after the other, from page <paramref name="first"/> on: a checkpoint's neighbours in one
    /// call of the host. What a refusal or a power loss leaves of them is any of them.</summary>
    void WriteRun(uint first, IReadOnlyList<byte[]> pages);

    /// <summary>Read the bytes at <paramref name="offset"/> into <paramref name="destination"/>: a stretch of the statement log. Bytes past
    /// <see cref="Length"/> read as zero.</summary>
    void ReadAt(long offset, Span<byte> destination);

    /// <summary>Write <paramref name="source"/> at <paramref name="offset"/>: a record of the statement log, where the log is not mapped.</summary>
    void WriteAt(long offset, ReadOnlySpan<byte> source);

    /// <summary>Make the medium <paramref name="length"/> bytes long, with room for every byte of it: a later write or a store through a view inside that length
    /// is never refused for want of room. The new bytes read as zero. Never shortens.</summary>
    void Allocate(long length);

    /// <summary>A view of <paramref name="length"/> bytes at <paramref name="offset"/> that the operating environment shares with every reader of the file: what
    /// is stored through it is in the file at once, for this process and any other, and survives the death of the process as a write does. Null where the medium
    /// has none (a file on another machine, or on a file system whose every write takes new room): the log is then read and written with calls. The bytes from
    /// <paramref name="storedFrom"/> on are going to be stored: where the file can share them with a copy of it, they are given room of their own first; where the medium
    /// is too full for that there is no view. Null for a view that is only looked through.</summary>
    ILogView? Map(long offset, int length, int? storedFrom);

    /// <summary>Make every write handed over so far durable (<c>FlushFileBuffers</c> / <c>fsync</c>). What was stored through a view goes with it: a view of this process
    /// once it was flushed (<see cref="ILogView.Flush"/>), and one of another process.</summary>
    void Sync();

    /// <summary>Begin what <see cref="Sync"/> does, for every write handed over so far, and do not wait: the task ends when the host has answered, with its refusal when it refused. The medium is read
    /// and written meanwhile. A medium that has its answer at once gives it at once. <paramref name="before"/> is done first, where the waiting is done, and is part of what is synced; what it throws is
    /// the answer.</summary>
    Task BeginSync(Action? before)
    {
        before?.Invoke();
        Sync();
        return Task.CompletedTask;
    }

    /// <summary>Make the name of a file that was created durable, where the operating environment keeps it apart from the file: without it a power loss can take a file whose
    /// bytes were synced.</summary>
    void SyncName() { }

    /// <summary>Set the medium's length to <paramref name="bytes"/>, the one truncation, <c>OPEN OUTPUT</c>'s: the
    /// created store's metas after its commit point (§2023:14.9.27.4 GR18), or a refused creation's previous length
    /// (GR25). The bytes cut off are gone: a later write past them leaves zeros in between.</summary>
    void SetLength(long bytes);
}

/// <summary>A shared view of a segment of the statement log (<see cref="IPageMedium.Map"/>). It must be given back before the handle it was made through is.</summary>
internal interface ILogView : IDisposable
{
    /// <summary>Store <paramref name="source"/> at <paramref name="at"/> bytes from the start of the view.</summary>
    void Write(int at, ReadOnlySpan<byte> source);

    /// <summary>Copy the bytes at <paramref name="at"/> into <paramref name="destination"/>.</summary>
    void Read(int at, Span<byte> destination);

    /// <summary>Hand what was stored to the file, so that the medium's next <see cref="IPageMedium.Sync"/> makes it durable. Does nothing where the sync
    /// of the file covers its views.</summary>
    void Flush();
}

/// <summary>The host refused a page write because the file has reached the largest size the host allows
/// (<c>EFBIG</c>, <c>ERROR_FILE_TOO_LARGE</c>, or <c>ERROR_INVALID_PARAMETER</c> past a volume's largest file: <see cref="HostFaultClassifier.IsFileSizeLimit"/>), the boundary of a relative or
/// indexed file (§9.1.13.5 item 4's '24'), which a full medium is
/// not. An <see cref="IOException"/>, so every refusal arm still sees it as a refusal.</summary>
internal sealed class MediumSizeLimitException(string message, Exception? inner = null) : IOException(message, inner);
