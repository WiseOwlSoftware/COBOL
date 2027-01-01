// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>A file of no bytes is a file with no records (§2023:14.9.27.4 GR13). A program that opened it INPUT and shares it reads what another one writes into it meanwhile, as it does in every other file: "the first existing
/// record in the physical file" (§2023:14.9.30.4 GR21) is asked of the file as it is at the READ.</summary>
public sealed class EmptyFileReaderTests
{
    private static FileRegistry Opened(string path, FileOrg org, FileOpenMode mode, bool commits, bool alternateKey = false)
    {
        var reg = new FileRegistry();
        Register(reg, "F", path, org, FileSharing.AllOther, alternateKey: alternateKey);
        if (commits) reg.Transactions.RegisterCommitControl("F");
        reg.OpenStatic("F", mode);
        Assert.Equal("00", reg.Status("F"));
        return reg;
    }

    [Theory]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_reader_of_a_file_of_no_bytes_reads_what_another_program_writes_into_it(FileOrg org, bool commits)
    {
        string path = Tmp("nobytes");
        try
        {
            File.WriteAllBytes(path, []);
            var reader = Opened(path, org, FileOpenMode.Input, commits);
            Assert.Equal("23", Read(reader, "F", org, 1, out _));
            var writer = Opened(path, org, FileOpenMode.IO, commits);
            Assert.Equal("23", Read(reader, "F", org, 1, out _));   // the file has a store now, and no record
            Assert.Equal("00", Write(writer, "F", org, 1, "one."));
            Assert.Equal("00", Write(writer, "F", org, 2, "two."));
            if (commits) Assert.Null(writer.Transactions.Commit());
            Assert.Equal("00", Read(reader, "F", org, 1, out string image));
            Assert.Equal(Rec(1, "one."), image);
            Assert.Equal("00", ReadNext(reader, "F", out image));
            Assert.Equal(Rec(2, "two."), image);
            Assert.Equal("10", ReadNext(reader, "F", out _));
            reader.CloseAll();
            writer.CloseAll();
        }
        finally { TryDelete(path); }
    }

    /// <summary>The file another program made there has other keys than the reader describes: its records are not the reader's (§2023:9.1.13.6 GR1).</summary>
    [Fact]
    public void A_reader_of_a_file_of_no_bytes_does_not_read_a_file_with_other_attributes()
    {
        string path = Tmp("nobytes");
        try
        {
            File.WriteAllBytes(path, []);
            var reader = Opened(path, FileOrg.Indexed, FileOpenMode.Input, commits: false);
            var writer = Opened(path, FileOrg.Indexed, FileOpenMode.IO, commits: false, alternateKey: true);
            Assert.Equal("00", Write(writer, "F", FileOrg.Indexed, 1, "one."));
            Assert.Equal("30", Read(reader, "F", FileOrg.Indexed, 1, out _));
            reader.CloseAll();
            writer.CloseAll();
        }
        finally { TryDelete(path); }
    }
}
