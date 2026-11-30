// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.InteropServices;
using WiseOwl.Cobol.Runtime.Interop;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE PRODUCT DECLARES A NATIVE FUNCTION IN ONE HOME, <c>src/WiseOwl.Cobol.Runtime/Interop/</c>, SOURCE-GENERATED, AND STATES THE
/// LINUX PROCESS SHAPE THOSE BINDINGS ASSUME ONCE (kb/Work PB6542, PB6550). Before PB6542 five files each declared their own
/// runtime-marshalled <c>DllImport</c>s, <c>libc</c> <c>open</c> twice with two <c>O_RDONLY</c> constants, and two classes each wrote
/// the "Linux, 64-bit, X64 or Arm64" test; supporting another shape meant finding every copy. A binding outside the home, a
/// <c>DllImport</c> anywhere (runtime marshalling the trimmer cannot see, and no stated search path: CA5392, CA2101), or a second
/// statement of the shape is one more copy. The <c>struct flock</c> the <c>fcntl</c> binding passes is pinned at its native size:
/// the kernel writes the whole struct back, so a managed struct one field short lets it write past the argument (kb/Work PB6544).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class NativeBindingHomeDriftTests
{
    private const string Home = "src/WiseOwl.Cobol.Runtime/Interop/";

    private static readonly TreeScope ProductSources = new(Under: ["src/"], Kinds: [".cs"]);

    private static IEnumerable<(string File, string Text)> Sources() =>
        TrackedTree.Files(ProductSources).Select(file => (file, File.ReadAllText(TestRepo.Within("src/", file))));

    [Fact]
    public void EveryNativeBindingIsALibraryImportInTheInteropHome()
    {
        var sources = Sources().ToList();
        var declaring = sources.Where(s => s.Text.Contains("[LibraryImport(", StringComparison.Ordinal)).Select(s => s.File).ToList();
        // equal, not "none elsewhere": a detector that stopped finding the two holders would go red here
        Assert.Equal([Home + "Kernel32.cs", Home + "LibC.cs"], declaring.Order(StringComparer.Ordinal));
        Assert.Empty(sources.Where(s => s.Text.Contains("[DllImport(", StringComparison.Ordinal)).Select(s => s.File));
    }

    [Fact]
    public void TheLinuxProcessShapeIsStatedOnce()
    {
        var stating = Sources()
            .Where(s => s.Text.Contains("Architecture.X64 or Architecture.Arm64", StringComparison.Ordinal))
            .Select(s => s.File)
            .ToList();
        Assert.Equal([Home + "HostAbi.cs"], stating);
    }

    /// <summary>Linux 64-bit <c>struct flock</c>: <c>l_type</c> at 0, <c>l_whence</c> at 2, <c>l_start</c> at 8, <c>l_len</c> at 16,
    /// <c>l_pid</c> at 24, 32 bytes in all (glibc <c>bits/fcntl.h</c>, x86-64 and aarch64 alike).</summary>
    [Fact]
    public void TheFlockStructIsTheNativeSize()
    {
        Assert.Equal(32, Marshal.SizeOf<LibC.Flock>());
        Assert.Equal(0, (int)Marshal.OffsetOf<LibC.Flock>(nameof(LibC.Flock.Type)));
        Assert.Equal(2, (int)Marshal.OffsetOf<LibC.Flock>(nameof(LibC.Flock.Whence)));
        Assert.Equal(8, (int)Marshal.OffsetOf<LibC.Flock>(nameof(LibC.Flock.Start)));
        Assert.Equal(16, (int)Marshal.OffsetOf<LibC.Flock>(nameof(LibC.Flock.Length)));
    }
}
