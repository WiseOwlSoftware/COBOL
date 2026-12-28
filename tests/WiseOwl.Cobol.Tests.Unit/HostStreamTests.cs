// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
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
            using var stream = new HostStream(path, FileMode.Create, FileAccess.ReadWrite, FileShare.ReadWrite, 0, FileOptions.None);
            Assert.True(HostFaultClassifier.IsMediumBoundary(Assert.Throws<IOException>(() => stream.SetLength(long.MaxValue))));
            Assert.True(HostFaultClassifier.IsMediumBoundary(Assert.Throws<IOException>(() => new HandlePageMedium(stream.SafeFileHandle).SetLength(long.MaxValue))));
            Assert.Equal(0, stream.Length);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
