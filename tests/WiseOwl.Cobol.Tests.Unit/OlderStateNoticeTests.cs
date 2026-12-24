// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// AN OPEN THAT GIVES UP STATEMENTS SAYS SO (kb/Work PB9214). A run unit died before its CLOSE, page 2 names its last WRITE and a page of that WRITE does not verify: what
/// a power failure leaves of a write it interrupted. The OPEN adopts the last sync point (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.2) and is successful, and no I-O status
/// says that a WRITE answered '00' is gone, so standard error does, once for the file: the OPEN that can write makes the older state the file.
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class OlderStateNoticeTests
{
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void AnOpenAtTheLastSyncPoint_NamesTheFile_AndTheNextOneIsSilent(FileOrg org)
    {
        string host = FileHarness.Tmp($"older-{org}");
        try
        {
            FileHarness.SeedRecords(host, org, 2);
            StoreCoherenceTests.DieOverTheFile(host, org, writes: true, tearPage2: false);
            FileHarness.TearPagesCarrying(host, Encoding.Latin1.GetBytes(FileHarness.Rec(3, "CCCC")));

            string said = Reopen(host, org);
            Assert.StartsWith($"WiseOwl COBOL notice: the file '{host}' was not closed", said, StringComparison.Ordinal);
            Assert.Equal(1, said.Count(c => c == '\n'));
            Assert.Equal("", Reopen(host, org));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>A file whose run unit died with every page of its statements in the file has lost nothing, and nothing is said.</summary>
    [Theory]
    [InlineData(FileOrg.Relative)]
    [InlineData(FileOrg.Indexed)]
    public void AnOpenAfterADeathThatLostNothing_IsSilent(FileOrg org)
    {
        string host = FileHarness.Tmp($"whole-{org}");
        try
        {
            FileHarness.SeedRecords(host, org, 2);
            StoreCoherenceTests.DieOverTheFile(host, org, writes: true, tearPage2: false);
            Assert.Equal("", Reopen(host, org, records: 3));
        }
        finally { FileHarness.TryDelete(host); }
    }

    /// <summary>Open the file I-O in a run unit of its own, find <paramref name="records"/> records, and return what standard error got.</summary>
    private static string Reopen(string host, FileOrg org, int records = 2)
    {
        var errors = new StringWriter { NewLine = "\n" };
        TextWriter saved = Console.Error;
        Console.SetError(errors);
        try
        {
            var reg = new FileRegistry();
            FileHarness.Register(reg, "R", host, org);
            FileHarness.Open(reg, "R", FileOpenMode.IO);
            Assert.Equal("00", reg.Status("R"));
            for (int n = 1; n <= records; n++) Assert.Equal("00", FileHarness.ReadNext(reg, "R", out _));
            Assert.Equal("10", FileHarness.ReadNext(reg, "R", out _));
            reg.CloseAll();
        }
        finally { Console.SetError(saved); }
        return errors.ToString();
    }
}
