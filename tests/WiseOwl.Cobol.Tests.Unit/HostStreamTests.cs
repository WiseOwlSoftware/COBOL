// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// What the host refuses of an open file is an <see cref="IOException"/> with the host's code, whatever type .NET gives it, because the I-O status of the statement is read from it
/// (§2023:9.1.13.6 GR3; §2023:9.1.13.5 GR4). A length no volume has is the refusal every host gives: .NET raises it as an <see cref="ArgumentOutOfRangeException"/>.
/// </summary>
public sealed class HostStreamTests
{
    [Fact]
    public void ALengthTheHostRefuses_IsTheMediumsBoundary_InAStreamAndInAPageMedium()
    {
        string dir = ScratchDirectory.Create("hoststream");
        try
        {
            string path = Path.Combine(dir, "f.dat");
            using (var plain = new FileStream(path, FileMode.Create, FileAccess.ReadWrite))
                if (Record.Exception(() => plain.SetLength(long.MaxValue)) is not ArgumentOutOfRangeException) return;   // a volume that takes the length refuses nothing
            using var stream = HostStream.Open(path, FileMode.Create, FileAccess.ReadWrite, FileShare.ReadWrite, 0, FileOptions.None);
            Assert.True(HostFaultClassifier.IsMediumBoundary(Assert.Throws<IOException>(() => stream.SetLength(long.MaxValue))));
            Assert.True(HostFaultClassifier.IsMediumBoundary(Assert.Throws<IOException>(() => new HandlePageMedium(stream.SafeFileHandle).SetLength(long.MaxValue))));
            Assert.Equal(0, stream.Length);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A stream is closed as often as its owners like, and says so when it is used afterwards.</summary>
    [Fact]
    public void AStreamClosedTwice_IsClosed()
    {
        string dir = ScratchDirectory.Create("hoststream");
        try
        {
            var stream = HostStream.Open(Path.Combine(dir, "f"), FileMode.Create, FileAccess.ReadWrite, FileShare.None, 4096, FileOptions.None);
            stream.Write("abc"u8);
            stream.Dispose();
            stream.Dispose();
            Assert.Throws<ObjectDisposedException>(() => stream.Length);
            Assert.Equal("abc", File.ReadAllText(Path.Combine(dir, "f")));   // the bytes the stream still held were written
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    public static TheoryData<FileMode, FileAccess, string> EveryOpen()
    {
        var data = new TheoryData<FileMode, FileAccess, string>();
        foreach (var mode in Enum.GetValues<FileMode>())
            foreach (var access in Enum.GetValues<FileAccess>())
            {
                if (mode is FileMode.Append && access != FileAccess.Write) continue;
                if (mode is FileMode.Create or FileMode.CreateNew or FileMode.Truncate && access == FileAccess.Read) continue;   // no combination .NET takes
                foreach (string at in new[] { "present", "absent", "no-directory", "directory", "excluded", "shared" }) data.Add(mode, access, at);
            }
        return data;
    }

    /// <summary>A stream the runtime opens is the one <see cref="FileStream"/>'s own constructor gives: the same refusal, by type and host code, for a file that is
    /// absent, is a directory or is held by another handle, and otherwise the same length and position. The OPEN's I-O status is read from them (§2023:9.1.13.6).</summary>
    [Theory]
    [MemberData(nameof(EveryOpen))]
    public void AnOpen_AnswersAsDotNetsOwnDoes(FileMode mode, FileAccess access, string at)
    {
        string dir = ScratchDirectory.Create("hoststream");
        try
        {
            Assert.Equal(Outcome(Path.Combine(dir, "a"), p => new FileStream(p, mode, access, FileShare.ReadWrite, 1, FileOptions.None)),
                Outcome(Path.Combine(dir, "b"), p => HostStream.Open(p, mode, access, FileShare.ReadWrite, 1, FileOptions.None)));
        }
        finally { ScratchDirectory.Remove(dir); }

        string Outcome(string path, Func<string, FileStream> open)
        {
            FileStream? other = null;
            switch (at)
            {
                case "directory": Directory.CreateDirectory(path); break;
                case "no-directory": path = Path.Combine(path, "f"); break;
                case "present" or "excluded" or "shared": File.WriteAllText(path, "12345"); break;
            }
            if (at is "excluded" or "shared")
                other = new FileStream(path, FileMode.Open, FileAccess.ReadWrite, at == "excluded" ? FileShare.None : FileShare.ReadWrite);
            try
            {
                using var stream = open(path);
                Assert.Equal(path, stream.Name);
                return $"length {stream.Length} at {stream.Position}, reads {stream.CanRead}, writes {stream.CanWrite}";
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return $"{e.GetType().Name} {e.HResult:X8}"; }
            finally
            {
                other?.Dispose();
            }
        }
    }

    /// <summary>Two handles meet each other's share mode, and neither meets the bytes a run unit locks for itself, in the temporary directory and in the
    /// directory of this assembly: under WSL the second is a Windows drive, whose file system carries a <c>flock</c> as a lock on every byte of the file.
    /// The third case takes the share mode as it is taken there on any Linux file system.
    /// A connector's own locks must not refuse its own OPEN (§2023:9.1.13.9 GR1 speaks of another file connector).</summary>
    [Theory]
    [InlineData(false, false)]
    [InlineData(true, false)]
    [InlineData(false, true)]
    public void AShareMode_ExcludesHandles_AndNeverTheRunUnitsOwnLocks(bool besideTheAssembly, bool byRange)
    {
        using var forced = byRange ? LinuxHostHandle.ForcingRangeLocks() : null;
        string dir = besideTheAssembly ? Path.Combine(AppContext.BaseDirectory, "hoststream-" + Guid.NewGuid().ToString("N")) : ScratchDirectory.Create("hoststream");
        Directory.CreateDirectory(dir);
        try
        {
            string path = Path.Combine(dir, "f.dat");
            File.WriteAllText(path, "12345");
            Assert.False(HostFile.IsHeldByAnother(path));
            foreach (var share in new[] { FileShare.None, FileShare.Read, FileShare.ReadWrite })
            {
                using (var held = Open(share))
                {
                    Assert.Equal(share == FileShare.None || share == FileShare.Read && HostFile.ShareModesAreMandatory, Refused(FileShare.ReadWrite));   // a Unix share mode does not tell readers from writers
                    Assert.True(Refused(FileShare.None));
                    Assert.True(HostFile.IsHeldByAnother(path));
                    using var region = HostRegionLocks.Open(held.SafeFileHandle, path, writable: true);
                    Assert.Equal(RegionLockResult.Ok, region.Hold(HostRegionLocks.StoreMutexByte, exclusive: true, wait: false));
                    if (share == FileShare.ReadWrite) Assert.False(Refused(FileShare.ReadWrite));   // a lock on a byte of the map refuses no handle
                }
                Assert.False(HostFile.IsHeldByAnother(path));   // the CLOSE gave the share mode back
            }
        }
        finally { ScratchDirectory.Remove(dir); }

        FileStream Open(FileShare share) =>
            HostStream.Open(Path.Combine(dir, "f.dat"), FileMode.Open, FileAccess.ReadWrite, share, 1, FileOptions.None);

        bool Refused(FileShare share)
        {
            try
            {
                Open(share).Dispose();
                return false;
            }
            catch (IOException e) when (HostFaultClassifier.IsSharingRefusal(e)) { return true; }
        }
    }

    /// <summary>In the directory of this assembly, for every organization: OPEN OUTPUT, EXTEND, I-O and INPUT of a file nothing else holds are successful
    /// (§2023:9.1.13.2 GR1), and what was written is there.</summary>
    [Theory]
    [InlineData(FileOrg.Sequential, false)]
    [InlineData(FileOrg.Relative, false)]
    [InlineData(FileOrg.Indexed, false)]
    [InlineData(FileOrg.Sequential, true)]
    [InlineData(FileOrg.Relative, true)]
    [InlineData(FileOrg.Indexed, true)]
    public void EveryOpenMode_SucceedsBesideTheAssembly(FileOrg org, bool byRange)
    {
        using var forced = byRange ? LinuxHostHandle.ForcingRangeLocks() : null;
        string dir = Path.Combine(AppContext.BaseDirectory, "hoststream-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(dir);
        try
        {
            string path = Path.Combine(dir, "f.dat");
            FileHarness.Seed(path, org, ["SEED"]);
            foreach (var mode in new[] { FileOpenMode.Output, FileOpenMode.Extend, FileOpenMode.IO, FileOpenMode.Input })
            {
                var reg = new FileRegistry();
                FileHarness.Register(reg, "F", path, org, sharing: null, access: FileHarness.AccessFor(mode));
                FileHarness.Open(reg, "F", mode);
                Assert.Equal("00", reg.Status("F"));
                reg.Close("F");
                Assert.Equal("00", reg.Status("F"));
            }
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
