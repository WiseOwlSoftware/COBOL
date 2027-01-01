// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Store;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A FILE WHOSE NAME IS A SYMBOLIC LINK TO A FILE THAT DOES NOT EXIST. The physical file is the one at the end of the link, and it is
/// not present: OPEN INPUT, I-O and EXTEND are '35' (§2023:9.1.13.6 GR5) and '05' for an OPTIONAL file (§2023:14.9.27.4, Table 18), and an OPEN that
/// creates the file creates that one and leaves the link. DELETE FILE of it is the successful '05' of an absent file (§2023:14.9.10.4 GR14).
/// </summary>
public sealed class LinkedFileCreationTests
{
    /// <summary>A link in a directory of its own to a target that is absent; <paramref name="chain"/> puts a second link between them.</summary>
    private static (string Dir, string Link, string Target) Dangling(bool chain)
    {
        string dir = ScratchDirectory.Create("dangling-");
        Directory.CreateDirectory(Path.Combine(dir, "sub"));
        string link = Path.Combine(dir, "link.dat");
        if (chain)
        {
            File.CreateSymbolicLink(Path.Combine(dir, "sub", "next.dat"), "target.dat");   // relative to its own directory
            File.CreateSymbolicLink(link, Path.Combine("sub", "next.dat"));
        }
        else File.CreateSymbolicLink(link, Path.Combine("sub", "target.dat"));
        return (dir, link, Path.Combine(dir, "sub", "target.dat"));
    }

    private static FileRegistry Registry(string host, FileOrg org, bool optional, FileOpenMode mode)
    {
        var reg = new FileRegistry();
        FileHarness.Register(reg, "F", host, org, optional: optional, access: FileHarness.AccessFor(mode));
        return reg;
    }

    private static string Open(FileRegistry reg, FileOpenMode mode)
    {
        reg.OpenStatic("F", mode);
        return reg.Status("F");
    }

    public static TheoryData<FileOrg, bool> Files()
    {
        var data = new TheoryData<FileOrg, bool>();
        foreach (var org in Enum.GetValues<FileOrg>())
            foreach (bool chain in new[] { false, true }) data.Add(org, chain);
        return data;
    }

    [Theory]
    [MemberData(nameof(Files))]
    public void OpenOutput_CreatesTheFileTheLinkNames(FileOrg org, bool chain)
    {
        var (dir, link, target) = Dangling(chain);
        try
        {
            foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Extend })
                Assert.Equal("35", Open(Registry(link, org, optional: false, mode), mode));
            Assert.False(File.Exists(target));

            var reg = Registry(link, org, optional: false, FileOpenMode.Output);
            Assert.Equal("00", Open(reg, FileOpenMode.Output));
            Assert.Equal("00", FileHarness.Write(reg, "F", org, 1, "ONE"));
            reg.Close("F");
            Assert.Equal("00", reg.Status("F"));
            Assert.True(new FileInfo(target).Length > 0);
            Assert.NotNull(new FileInfo(link).LinkTarget);

            Assert.Equal("00", Open(reg, FileOpenMode.Input));
            Assert.Equal("00", FileHarness.ReadNext(reg, "F", out string record));
            Assert.Equal("0001ONE", record.TrimEnd());
            reg.CloseAll();
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [MemberData(nameof(Files))]
    public void AnOptionalFile_IsAbsentForInput_AndCreatedByIoAndExtend(FileOrg org, bool chain)
    {
        foreach (var mode in new[] { FileOpenMode.Input, FileOpenMode.IO, FileOpenMode.Extend })
        {
            var (dir, link, target) = Dangling(chain);
            try
            {
                var reg = Registry(link, org, optional: true, mode);
                Assert.Equal("05", Open(reg, mode));
                reg.Close("F");
                Assert.Equal("00", reg.Status("F"));
                Assert.Equal(mode is not FileOpenMode.Input, File.Exists(target));
                Assert.NotNull(new FileInfo(link).LinkTarget);
            }
            finally { ScratchDirectory.Remove(dir); }
        }
    }

    /// <summary>A link into a directory that does not exist cannot be created there, and links in a circle name nothing: the OPEN OUTPUT is
    /// the permanent error, not a file in the link's place.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void ALinkThatCanNameNoFile_IsUnsuccessful_AndStays(bool circle)
    {
        string dir = ScratchDirectory.Create("dangling-");
        try
        {
            string link = Path.Combine(dir, "link.dat");
            File.CreateSymbolicLink(link, circle ? link : Path.Combine(dir, "none", "target.dat"));
            foreach (var org in Enum.GetValues<FileOrg>())
            {
                Assert.Equal("30", Open(Registry(link, org, optional: false, FileOpenMode.Output), FileOpenMode.Output));
                Assert.NotNull(new FileInfo(link).LinkTarget);
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A connector whose OPEN found an optional file absent is associated with no file (§2023:14.9.27.4 GR4), so it refuses nobody: another connector makes the file, by the same path or through
    /// another path to its directory, and has the answer of a file that was absent.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, false)]
    [InlineData(FileOrg.Sequential, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Indexed, true)]
    public void A_connector_without_a_file_keeps_nobody_from_making_it_by_another_path(FileOrg org, bool isAnotherPath)
    {
        string dir = ScratchDirectory.Create("twopaths-"), own = Path.Combine(dir, "own"), other = Path.Combine(dir, "other");
        try
        {
            Directory.CreateDirectory(own);
            Directory.CreateSymbolicLink(other, own);
            var reg = new FileRegistry();
            FileHarness.Register(reg, "F", Path.Combine(own, "F.dat"), org, sharing: null, optional: true);
            FileHarness.Register(reg, "G", Path.Combine(isAnotherPath ? other : own, "F.dat"), org, sharing: null, optional: true);
            Assert.Equal("05", Open(reg, FileOpenMode.Input));
            reg.OpenStatic("G", FileOpenMode.IO);
            Assert.Equal("05", reg.Status("G"));
            reg.CloseAll();
        }
        finally
        {
            Directory.Delete(other);
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>A file that an OPEN OUTPUT of a transaction makes through the link and that is not to stay goes, whether the OPEN itself is unsuccessful (§2023:14.9.27.4 GR25) or a ROLLBACK takes it back
    /// (§2023:14.9.36.4 GR3). The link stays.</summary>
    [Theory]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, true)]
    [InlineData(FileOrg.Indexed, false)]
    public void WhatATransactionMadeThroughTheLinkGoes_AndTheLinkStays(FileOrg org, bool isRefused)
    {
        var (dir, link, target) = Dangling(chain: false);
        try
        {
            var reg = new FileRegistry();
            FileHarness.Register(reg, "F", link, org, sharing: FileSharing.AllOther, access: FileHarness.AccessFor(FileOpenMode.Output));
            reg.Transactions.RegisterCommitControl("F");
            if (isRefused) PageMediumObserver.Value = static inner => new RefusingPageMedium(inner, write: static _ => new IOException("the medium refuses it"));
            Assert.Equal(isRefused ? "30" : "00", Open(reg, FileOpenMode.Output));
            PageMediumObserver.Value = null;
            if (!isRefused) Assert.Null(reg.Transactions.Rollback());
            Assert.NotNull(new FileInfo(link).LinkTarget);
            Assert.False(File.Exists(target));
            reg.CloseAll();
        }
        finally
        {
            PageMediumObserver.Value = null;
            ScratchDirectory.Remove(dir);
        }
    }
}
