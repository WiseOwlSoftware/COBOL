// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using Xunit;
using Fault = WiseOwl.Cobol.Tests.Unit.Store.MemoryPageMedium.Fault;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ THE BOUNDARY OF A RELATIVE OR INDEXED FILE IS THE FORMAT'S 2^32 PAGES AND THE HOST'S MAXIMUM FILE SIZE, AND A
/// STATEMENT THAT MEETS IT LEAVES THE FILE UNCHANGED (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.3 decision 6,
/// 2.2.1.9). §2023:9.1.13.5 GR4: <i>"I-O status = 24. An attempt is made to write outside the
/// externally-defined boundaries of a physical relative or indexed file. The implementor specifies the manner in which
/// these boundaries are defined."</i> The page layer answers <see cref="StoreStatus.Boundary"/> — never an escaping
/// exception, never '30' — from the space a changing statement asks for before its record is written (the format) and from a growth or a write the host refuses
/// because the file cannot grow further (<c>EFBIG</c>, <c>ERROR_FILE_TOO_LARGE</c>); a full medium is '30'. The file is then the previous statement's and
/// the same run unit's next statement that fits succeeds (§2023:9.1.14, <i>"the file is not affected"</i>).
/// </summary>
public sealed class PagedFileBoundaryTests
{
    /// <summary>A closed store of <paramref name="records"/> whose metas say the file has <paramref name="headroom"/> pages less than the format's 2^32, every one of them in use:
    /// nothing is on its free list, so each page a statement needs comes from the last ones the format has.</summary>
    private static MemoryPageMedium NearTheEnd(ulong headroom, params string[] records)
    {
        var medium = StoreKit.ClosedStore(records);
        medium.Open("host").Allocate((long)(PagedFile.FormatPages - headroom) * PageHeader.PageSize);   // a meta that counts more pages than the file has is not read
        for (uint p = 0; p < MetaPage.MetaPages; p++)
            if (MetaPage.Decode(medium.Snapshot(p), p) is { } meta)
                medium.Poke(p, (meta with { PageCount = PagedFile.FormatPages - headroom, FreeList = PagePointer.None, PendingList = PagePointer.None }).Encode(p));
        return medium;
    }

    /// <summary>A statement that needs a page the format does not have answers the boundary with NOTHING written, whatever verb it is; the records are the ones before it, for
    /// this run unit and for the next OPEN. Coherent and NO OTHER alike.</summary>
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void A_statement_that_would_pass_the_formats_2_32_pages_answers_the_boundary_and_writes_nothing(bool coherent)
    {
        var medium = NearTheEnd(headroom: 0, "1=one", "2=two");
        var (_, opened, a) = StoreKit.OpenAs(medium, "A", coherent: coherent);
        Assert.Equal(StoreStatus.Ok, opened);
        foreach (var statement in new Func<PagedFile, StoreStatus>[]
                 {
                     s => StoreKit.Put(s, 3, "three", blobPages: 2),
                     s => StoreKit.Put(s, 3, "three"),
                     s => StoreKit.Put(s, 1, "ONE"),
                     s => StoreKit.Delete(s, 2),
                 })
        {
            long mark = medium.LastSeq;
            Assert.Equal(StoreStatus.Boundary, statement(a!));
            Assert.Equal(mark, medium.LastSeq);
            Assert.Equal("1=one;2=two;", StoreKit.Show(a!));
        }
        Assert.Equal(StoreStatus.Ok, a!.Close());
        Assert.Equal("1=one;2=two;", StoreKit.Show(StoreKit.OpenAs(medium, "C", writable: false).Store!));
    }

    /// <summary>The host's refusal at the growth of the file and at the write of the record alike, for a WRITE, a REWRITE and a DELETE: a file that cannot grow further is
    /// the boundary, any other refusal (a full medium) is '30'. The records are as they were, and, the condition gone, the same run unit's next statement
    /// succeeds. (The connector answers the boundary by the
    /// statement: '24' with INVALID KEY at the WRITE and REWRITE, '30' with no invalid key condition at the DELETE —
    /// FileBoundaryTests, through the RELATIVE and INDEXED connectors.)</summary>
    [Fact]
    public void The_hosts_file_size_refusal_is_the_boundary_and_a_full_medium_is_30_with_the_file_unchanged()
    {
        foreach (var fault in new[] { Fault.SizeLimit, Fault.Refuse })
        {
            var expectedStatus = fault == Fault.SizeLimit ? StoreStatus.Boundary : StoreStatus.PermanentError;
            foreach (var statement in new Func<PagedFile, StoreStatus>[]
                     {
                         s => StoreKit.Put(s, 3, "three", blobPages: 40),  // a WRITE that grows the file
                         s => StoreKit.Put(s, 1, "ONE"),                   // a REWRITE
                         s => StoreKit.Delete(s, 2),                       // a DELETE
                     })
            {
                var (counted, _, probe) = StoreKit.OpenAs(StoreKit.ClosedStore("1=one", "2=two"), "A");
                int before = counted.Operations.Count;
                Assert.Equal(StoreStatus.Ok, statement(probe!));
                int operations = counted.Operations.Count - before;
                Assert.True(operations > 0);
                for (int n = 1; n <= operations; n++)
                {
                    var medium = StoreKit.ClosedStore("1=one", "2=two");
                    var (h, _, a) = StoreKit.OpenAs(medium, "A");
                    h.FaultAtOperation(n, fault);
                    var status = statement(a!);
                    h.Heal();
                    if (status == StoreStatus.Ok) continue;   // a refused step the statement can do without: a larger growth than it needs
                    Assert.Equal(expectedStatus, status);
                    Assert.Equal("1=one;2=two;", StoreKit.Show(a!));
                    Assert.Equal(StoreStatus.Ok, StoreKit.Put(a!, 4, "four"));
                    Assert.Equal(StoreStatus.Ok, a!.Close());
                    var (_, opened, c) = StoreKit.OpenAs(medium, "C");
                    Assert.Equal(StoreStatus.Ok, opened);
                    Assert.Equal("1=one;2=two;4=four;", StoreKit.Show(c!));
                    StoreKit.AssertNoNeededPageWritten(medium);
                }
            }
        }
    }

    /// <summary>The host's own words for "the file cannot grow further" — <c>ERROR_FILE_TOO_LARGE</c> (223, the HRESULT
    /// 0x800700DF, negative and so classified on every host) and <c>EFBIG</c> (27, a raw errno only where the host reports
    /// errnos) — are the keyed boundary; the full-medium codes the sequential boundary also reads (<c>ERROR_DISK_FULL</c>,
    /// <c>ENOSPC</c>, the quotas) are not: a keyed store on a full medium answers '30' (2.2.1.9).</summary>
    [Fact]
    public void The_file_size_limit_is_the_narrower_half_of_the_medium_boundary()
    {
        Assert.True(HostFaultClassifier.IsFileSizeLimit(new IOException("too large", unchecked((int)0x800700DF))));
        Assert.Equal(!OperatingSystem.IsWindows(), HostFaultClassifier.IsFileSizeLimit(new IOException("errno", 27)));
        int quota = OperatingSystem.IsLinux() ? 122 : 69;
        foreach (int hr in new[] { unchecked((int)0x80070027), unchecked((int)0x80070070), unchecked((int)0x8007050F), 28, quota })
            Assert.False(HostFaultClassifier.IsFileSizeLimit(new IOException("full", hr)), $"0x{hr:X8}");
        foreach (int hr in new[] { unchecked((int)0x800700DF), unchecked((int)0x80070070) })
            Assert.True(HostFaultClassifier.IsMediumBoundary(new IOException("boundary", hr)), $"0x{hr:X8}");
    }
}
