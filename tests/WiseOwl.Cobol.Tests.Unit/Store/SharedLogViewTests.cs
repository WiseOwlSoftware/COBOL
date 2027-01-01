// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.IO.MemoryMappedFiles;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>What a mapping of the statement log holds of the file it is of.</summary>
public sealed class SharedLogViewTests
{
    /// <summary>§2023:9.1.15 and §2023:9.1.16: the locks of a run unit end with it. A mapping can outlive the handle, in a killed process for as long as somebody reads what
    /// <c>/proc</c> says of it, so no lock asked for through the handle may last as long as the mapping does.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void ALockOfTheHandleEndsWithTheHandle_WhileAViewOfTheFileIsThere(bool writable)
    {
        if (!OfdRegionLocks.Available) return;   // on Windows a byte range ends with the handle, and no other host maps the log
        string path = FileHarness.Tmp("log-view");
        try
        {
            File.WriteAllBytes(path, new byte[8192]);
            var dead = LinuxHostHandle.Open(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite, FileOptions.None);
            Assert.Equal(RegionLockResult.Ok, OfdRegionLocks.Hold(dead, 100, exclusive: true, wait: false));
            using var view = SharedLogView.Of(dead, 4096, 4096, writable ? MemoryMappedFileAccess.ReadWrite : MemoryMappedFileAccess.Read);
            Assert.NotNull(view);
            using var next = LinuxHostHandle.Open(path, FileMode.Open, FileAccess.ReadWrite, FileShare.ReadWrite, FileOptions.None);
            Assert.Equal(RegionLockResult.Held, OfdRegionLocks.Hold(next, 100, exclusive: true, wait: false));

            dead.Dispose();

            Assert.Equal(RegionLockResult.Ok, OfdRegionLocks.Hold(next, 100, exclusive: true, wait: false));
            var read = new byte[8];
            RandomAccess.Write(next, "a record"u8, 4096);
            view.Read(0, read);
            Assert.Equal("a record"u8.ToArray(), read);   // the view is of the same file, and still there
        }
        finally { FileHarness.TryDelete(path); }
    }
}
