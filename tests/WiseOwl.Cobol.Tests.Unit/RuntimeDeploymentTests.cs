// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE RUNTIME DEPLOYED BESIDE A COMPILED PROGRAM IS WRITTEN ONLY WHEN IT MUST BE (kb/Work PB6825). Every compile deployed the compiler's 5.8 MB runtime image
/// beside its output; a directory that already holds this runtime is now left as it is, a missing or different one is replaced by a copy of the compiler's image
/// (never a hard link, review pb6823-perf R1-2), and the result is in every case the compiler's own bytes, so the program runs against the runtime it was compiled against.
/// "This runtime" is the same length and module version id (AssemblyPackager.IsDeployed), so a test of "left alone" is a deployed file that differs from the image in
/// a byte outside the metadata: a deployment that rewrote it would have restored the byte.
/// </summary>
public sealed class RuntimeDeploymentTests : IDisposable
{
    private readonly string _dir = ScratchDirectory.Create("pb6825");

    public void Dispose() => ScratchDirectory.Remove(_dir);

    private string Deployed => Path.Combine(_dir, AssemblyPackager.RuntimeFileName);

    private static void Deploy(string directory) => AssemblyPackager.Package(Path.Combine(directory, "p.dll"), library: true);

    [Fact]
    public void An_empty_directory_receives_the_compilers_own_runtime_bytes()
    {
        Deploy(_dir);
        Assert.Equal(File.ReadAllBytes(AssemblyPackager.RuntimePath), File.ReadAllBytes(Deployed));
    }

    [Fact]
    public void A_runtime_already_deployed_is_left_as_it_is()
    {
        File.Copy(AssemblyPackager.RuntimePath, Deployed);
        using (var f = new FileStream(Deployed, FileMode.Open, FileAccess.Write))
        {
            f.Seek(-1, SeekOrigin.End);
            f.WriteByte((byte)(File.ReadAllBytes(AssemblyPackager.RuntimePath)[^1] ^ 0xFF));   // outside the metadata: same length, same module version id
        }
        byte[] before = File.ReadAllBytes(Deployed);

        Deploy(_dir);

        Assert.Equal(before, File.ReadAllBytes(Deployed));
    }

    [Fact]
    public void A_different_file_of_that_name_is_replaced_by_the_compilers_runtime()
    {
        File.WriteAllText(Deployed, "not an assembly");
        Deploy(_dir);
        Assert.Equal(File.ReadAllBytes(AssemblyPackager.RuntimePath), File.ReadAllBytes(Deployed));
    }

    /// <summary>A file of the runtime's length that is no assembly has no build (<c>RepositoryIndex.BuildOf</c> answers null), so it
    /// is never taken for the runtime: it is replaced.</summary>
    [Fact]
    public void A_file_of_the_runtimes_length_that_is_no_assembly_is_replaced_by_the_compilers_runtime()
    {
        byte[] image = File.ReadAllBytes(AssemblyPackager.RuntimePath);
        File.WriteAllBytes(Deployed, new byte[image.Length]);
        Deploy(_dir);
        Assert.Equal(image, File.ReadAllBytes(Deployed));
    }

    [Fact]
    public void A_runtime_of_another_length_is_replaced_by_the_compilers_runtime()
    {
        byte[] image = File.ReadAllBytes(AssemblyPackager.RuntimePath);
        File.WriteAllBytes(Deployed, image[..^16]);   // same module version id in the metadata it still carries, not this image
        Deploy(_dir);
        Assert.Equal(image, File.ReadAllBytes(Deployed));
    }

    /// <summary>The deployed runtime is a file of its own: a writer that opens it in place (a build tool copying over it, a cache
    /// materializing it with <c>File.Create</c>) changes it and nothing else. Through a hard link the same write truncated the
    /// compiler's own image (review pb6823-perf R1-2).</summary>
    [Fact]
    public void Writing_the_deployed_runtime_in_place_leaves_the_compilers_image_unchanged()
    {
        byte[] image = File.ReadAllBytes(AssemblyPackager.RuntimePath);
        Deploy(_dir);
        using (var f = File.Create(Deployed))   // truncates in place: the very open the cache's hit path made
            f.WriteByte(0x5A);

        Assert.Equal(image, File.ReadAllBytes(AssemblyPackager.RuntimePath));

        Deploy(_dir);   // a later compile into the same directory restores the runtime
        Assert.Equal(image, File.ReadAllBytes(Deployed));
    }
}
