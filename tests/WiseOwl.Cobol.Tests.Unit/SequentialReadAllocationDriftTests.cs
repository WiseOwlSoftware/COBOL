// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A SEQUENTIAL READ ALLOCATES THE RECORD IT DELIVERS AND NOTHING RECORD-SIZED BESIDE IT (kb/Work PB6530;
/// DESIGN-architecture-review §5.4: a hot path allocates no per-call buffer a reused one can replace).
/// <para>The record image is a string, so one record-sized allocation per READ is the floor. Before PB6530 a READ of a
/// fixed-width record also built the blank record area up front, read into a fresh <c>char[]</c> and copied that into the
/// string: about four record-sized allocations (SEQHOT measured 679 B per I/O statement for an 80-byte record). The bound
/// below is two record strings, so any one of those scratch buffers coming back fails it, while the allocator's own
/// rounding does not. A varying frame and a line read through the same reused buffers (<c>FrameChars</c>, the line
/// builder) and are held to the same bound.</para>
/// </summary>
public sealed class SequentialReadAllocationDriftTests
{
    private const int Width = 80;
    private const int Records = 1200;
    private const int Measured = 1000;

    /// <summary>The bytes one string of <see cref="Width"/> characters takes on the heap (header, length, characters,
    /// terminator), so the bound is stated in record strings rather than in a runtime's object layout.</summary>
    private static readonly long RecordString = MeasureOneString();

    private static long MeasureOneString()
    {
        var chars = new char[Width];
        long before = GC.GetAllocatedBytesForCurrentThread();
        _ = new string(chars);
        return GC.GetAllocatedBytesForCurrentThread() - before;
    }

    [Theory]
    [InlineData(false, false)]   // fixed-width record sequential
    [InlineData(false, true)]    // RECORD VARYING, length-framed
    [InlineData(true, false)]    // line sequential
    public void ARead_AllocatesAtMostTwoRecordStrings(bool lineSequential, bool varying)
    {
        string host = FileHarness.Tmp(lineSequential ? "lseqalloc" : varying ? "vseqalloc" : "seqalloc");
        try
        {
            var c = varying
                ? new SequentialConnector(host, Width, lineSequential, varyMin: 1, varyMax: Width)
                : new SequentialConnector(host, Width, lineSequential);
            Assert.Equal("00", c.Open(FileOpenMode.Output));
            string record = new string('R', Width - 1) + "Z";
            for (int i = 0; i < Records; i++) Assert.Equal("00", c.Write(record, -1, null));
            Assert.Equal("00", c.Close());

            Assert.Equal("00", c.Open(FileOpenMode.Input));
            for (int i = 0; i < Records - Measured; i++) Assert.True(c.Read(previous: false, out _));   // warm: buffers sized
            long before = GC.GetAllocatedBytesForCurrentThread();
            for (int i = 0; i < Measured; i++) c.Read(previous: false, out _);
            long perRead = (GC.GetAllocatedBytesForCurrentThread() - before) / Measured;
            Assert.False(c.Read(previous: false, out _));   // every record was read
            Assert.Equal("00", c.Close());
            Assert.True(perRead <= 2 * RecordString,
                $"a READ allocated {perRead} B; the bound is two {Width}-character record strings ({2 * RecordString} B)");
        }
        finally { FileHarness.TryDelete(host); }
    }
}
