// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE COMPILER READS A FILE OF ITS OWN DEPLOYMENT ONLY WHEN IT IS A WHOLE ASSEMBLY (AssemblyPackager.WholeAssembly;
/// DESIGN-test-build-ci §3.16). A build stopped while it writes the ReadyToRun runtime leaves it torn, newer than its inputs, in
/// every output that copies it; handed to Roslyn as the runtime reference, it compiles every program to an error on every
/// runtime name, none naming the file. So the runtime and each framework reference assembly are refused, with one message that
/// names the file, what is wrong with it, how a file comes to be so and what replaces it. Each torn shape below is made from the
/// compiler's own runtime image: empty, cut short anywhere (in its headers, in a section, by its last byte), and whole in length
/// with its metadata never written, which its length cannot tell from the real image.
/// </summary>
public sealed class CompilerDeploymentTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("deployment-");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private static byte[] Image => File.ReadAllBytes(AssemblyPackager.RuntimePath);

    private string Torn(byte[] bytes)
    {
        string path = Path.Combine(_dir, AssemblyPackager.RuntimeFileName);
        File.WriteAllBytes(path, bytes);
        return path;
    }

    [Fact]
    public void TheCompilersOwnRuntimeAndEveryReferenceAssembly_AreWhole()
    {
        Assert.Null(AssemblyPackager.WhyNotWhole(AssemblyPackager.RuntimePath));
        Assert.NotEmpty(AssemblyPackager.ReferenceAssemblyPaths);
        Assert.All(AssemblyPackager.ReferenceAssemblyPaths, p => Assert.Null(AssemblyPackager.WhyNotWhole(p)));
    }

    /// <summary>The shape a build stopped before crossgen wrote a byte leaves: the runtime at 0 bytes.</summary>
    [Fact]
    public void AnEmptyRuntime_IsRefused_WithOneMessageThatNamesTheFileTheCauseAndTheRemedy()
    {
        string path = Torn([]);

        var e = Assert.Throws<CompilerDeploymentException>(() => AssemblyPackager.WholeAssembly(path, "runtime"));

        Assert.StartsWith($"The Wise Owl COBOL compiler's runtime {path} is not a whole assembly: the file is 0 bytes.", e.Message);
        Assert.Contains("stopped while it wrote the file", e.Message);
        Assert.Contains("Build the compiler again", e.Message);
    }

    [Theory]
    [InlineData(1)]
    [InlineData(64)]       // inside the DOS header
    [InlineData(300)]      // inside the PE headers
    [InlineData(4096)]     // inside the first section
    [InlineData(-4096)]    // inside the last section
    [InlineData(-1)]       // short by its last byte
    public void ARuntimeCutShort_IsRefused(int length)
    {
        byte[] image = Image;
        string path = Torn(image[..(length > 0 ? length : image.Length + length)]);

        string? fault = AssemblyPackager.WhyNotWhole(path);

        Assert.NotNull(fault);
        Assert.Throws<CompilerDeploymentException>(() => AssemblyPackager.WholeAssembly(path, "runtime"));
    }

    /// <summary>A copy stopped part way can leave the file at its whole length with bytes never written: here the metadata, which
    /// the image's length and its PE headers cannot tell from the real one.</summary>
    [Fact]
    public void ARuntimeOfFullLengthWhoseMetadataWasNeverWritten_IsRefused()
    {
        byte[] image = Image;
        using (var pe = new PEReader(new MemoryStream(image)))
            Array.Clear(image, pe.PEHeaders.MetadataStartOffset, pe.PEHeaders.MetadataSize);
        string path = Torn(image);

        Assert.Equal(File.ReadAllBytes(AssemblyPackager.RuntimePath).Length, new FileInfo(path).Length);
        Assert.Contains("is not a readable PE image", AssemblyPackager.WhyNotWhole(path));
    }

    [Fact]
    public void AMissingFileAndAFileThatIsNoAssembly_AreRefused()
    {
        Assert.Equal("the file does not exist", AssemblyPackager.WhyNotWhole(Path.Combine(_dir, "absent.dll")));
        Assert.NotNull(AssemblyPackager.WhyNotWhole(Torn("not an assembly"u8.ToArray())));
    }

    [Fact]
    public void TheWholeImage_IsAccepted_AsItsOwnPath()
    {
        string path = Torn(Image);
        Assert.Equal(path, AssemblyPackager.WholeAssembly(path, "runtime"));
    }
}
