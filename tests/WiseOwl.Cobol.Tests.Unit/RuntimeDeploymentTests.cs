// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.CodeGen;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE RUNTIME DEPLOYED BESIDE A COMPILED PROGRAM IS WRITTEN ONLY WHEN IT MUST BE (kb/Work PB6825). Every compile deployed the compiler's 5.8 MB runtime image
/// beside its output; a directory that already holds this runtime is now left as it is, a missing or different one is replaced by a hard link of the compiler's image
/// (a copy where the volume has no hard links), and the result is in every case the compiler's own bytes, so the program runs against the runtime it was compiled against.
/// "This runtime" is the same length and module version id (AssemblyPackager.IsDeployed), so a test of "left alone" is a deployed file that differs from the image in
/// a byte outside the metadata: a deployment that rewrote it would have restored the byte.
/// </summary>
public sealed class RuntimeDeploymentTests : IDisposable
{
    private readonly string _dir = Path.Combine(Path.GetTempPath(), "pb6825_" + Guid.NewGuid().ToString("N")[..8]);

    public RuntimeDeploymentTests() => Directory.CreateDirectory(_dir);

    public void Dispose() => Directory.Delete(_dir, recursive: true);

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

    [Fact]
    public void A_runtime_of_another_length_is_replaced_by_the_compilers_runtime()
    {
        byte[] image = File.ReadAllBytes(AssemblyPackager.RuntimePath);
        File.WriteAllBytes(Deployed, image[..^16]);   // same module version id in the metadata it still carries, not this image
        Deploy(_dir);
        Assert.Equal(image, File.ReadAllBytes(Deployed));
    }
}
