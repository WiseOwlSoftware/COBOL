// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ISO §2014:12.4.4.13.2 GR1, the RESERVE clause's integer-1 input-output areas, as a host program sees them: an
/// exclusive sequential writer releases records to the file as its areas fill (an area is 4,096 bytes and one is the
/// default, docs/CONFORMANCE.md DOC-A.1-164), so the file's size before CLOSE follows the number of areas. A COBOL
/// program cannot observe it.
/// </summary>
public sealed class ReserveAreaFileSizeTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("WiseOwlCobol_RSV_");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    /// <summary>100 records of 64 characters, 6,400 bytes: with one area the first 4,096 are in the file before CLOSE,
    /// with two areas none is.</summary>
    [Theory]
    [InlineData(null, 4096L)]
    [InlineData(1, 4096L)]
    [InlineData(2, 0L)]
    public void SequentialWriter_ReleasesRecordsAsItsAreasFill(int? areas, long beforeClose)
    {
        string path = Path.Combine(_dir, "w.dat");
        var reg = new FileRegistry();
        reg.Registration.Register("W", path, 64, false, false, -1, -1, edition: 2014);
        reg.Sharing.RegisterSharing("W", FileSharing.NoOther, FileLockMode.None, false);
        if (areas is { } n) reg.Registration.RegisterReserve("W", n);
        reg.Open("W", FileOpenMode.Output, path, false, null);
        string record = new('R', 64);
        for (int i = 0; i < 100; i++) reg.Write("W", record, 64, null);

        Assert.Equal(beforeClose, new FileInfo(path).Length);
        reg.Close("W");
        Assert.Equal(6400L, new FileInfo(path).Length);
    }
}
