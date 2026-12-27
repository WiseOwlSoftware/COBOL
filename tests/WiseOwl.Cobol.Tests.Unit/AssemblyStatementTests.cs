// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Security.Cryptography;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What an assembly states of itself and carries (<c>--assembly-attribute</c>, <c>--resource</c>): the same from every back end.</summary>
public sealed class AssemblyStatementTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("cobol-statement-");

    public void Dispose() => ScratchDirectory.Remove(_work);

    private ProcessObservation Cobol(params string[] arguments)
    {
        var psi = new ProcessStartInfo(TestRepo.CobolCommand) { WorkingDirectory = _work };
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return ProcessObserver.ObserveOrThrow(psi);
    }

    private void Program() => File.WriteAllLines(Path.Combine(_work, "a.cob"),
        [">>SOURCE FORMAT FREE", "identification division.", "program-id. a1.", "procedure division.", "display \"RAN\"."]);

    /// <summary>Every attribute the option names, a text with quotation marks and line ends among the values, a repeated metadata key's prefix, and two
    /// files: the assembly holds them as ECMA-335 has them, its version in the Assembly row and in no attribute, and runs.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void TheAssembly_HoldsWhatTheCommandStates(string backend)
    {
        Program();
        byte[] content = [0, 1, 2, 255, 10];
        File.WriteAllBytes(Path.Combine(_work, "data.bin"), content);
        File.WriteAllText(Path.Combine(_work, "empty.txt"), "");
        File.WriteAllText(Path.Combine(_work, "args.rsp"), $"""
            # what a build states
            a.cob --backend {backend} -o out/app.dll --run
            --assembly-attribute Version=1.2.3
            --assembly-attribute FileVersion=4.5.6.7
            "--assembly-attribute" "InformationalVersion=1.2.3-beta+abc"
            --assembly-attribute "Company=The ""Owl"" Co"
            --assembly-attribute Product=P --assembly-attribute Title=T --assembly-attribute "Description=one
            two" --assembly-attribute "Copyright=© O" --assembly-attribute Trademark=TM --assembly-attribute configuration=Debug
            --assembly-attribute NeutralLanguage=en-US --assembly-attribute TargetFramework=.NETCoreApp,Version=v11.0
            --assembly-attribute TargetPlatform=Windows10.0 --assembly-attribute SupportedOSPlatform=Windows
            --assembly-attribute Metadata:Url=http://x?a=b --assembly-attribute Metadata:Other=
            --resource data.bin --resource My.Name=empty.txt
            """.ReplaceLineEndings("\n"));

        var run = Cobol("@args.rsp");

        Assert.Equal((0, "", "RAN"), (run.ExitCode, run.Stderr, run.Stdout.TrimEnd()));
        using var pe = new PEReader(File.OpenRead(Path.Combine(_work, "out", "app.dll")));
        var md = pe.GetMetadataReader();
        Assert.Equal(new Version(1, 2, 3, 0), md.GetAssemblyDefinition().Version);
        Assert.Equal(
        [
            "AssemblyCompanyAttribute(The \"Owl\" Co)", "AssemblyConfigurationAttribute(Debug)", "AssemblyCopyrightAttribute(© O)",
            "AssemblyDescriptionAttribute(one\ntwo)", "AssemblyFileVersionAttribute(4.5.6.7)", "AssemblyInformationalVersionAttribute(1.2.3-beta+abc)",
            "AssemblyMetadataAttribute(Other,)", "AssemblyMetadataAttribute(Url,http://x?a=b)", "AssemblyProductAttribute(P)", "AssemblyTitleAttribute(T)",
            "AssemblyTrademarkAttribute(TM)", "NeutralResourcesLanguageAttribute(en-US)", "SupportedOSPlatformAttribute(Windows)",
            "TargetFrameworkAttribute(.NETCoreApp,Version=v11.0)", "TargetPlatformAttribute(Windows10.0)",
        ], Attributes(md).Order(StringComparer.Ordinal));
        Assert.Equal([("My.Name", ""), ("data.bin", Convert.ToHexString(content))], Resources(pe, md).OrderBy(r => r.Name, StringComparer.Ordinal));
    }

    /// <summary>The version resource Windows shows holds, byte for byte, what the C# compiler writes from the same attributes in a C# source.</summary>
    [Theory]
    [InlineData("csharp", "1.2.3.4", "9.8.7", "1.2.3-beta.4+abc", "Company", "Product", "Title", "Description", "Copyright", "Trademark")]
    [InlineData("cecil", "1.0.0.0", "1.0.0.0", "1.0.0", "Company")]
    [InlineData("srm", "65534.1.0.2", "70000.1.x", "x", "Title", "Copyright")]
    public void TheVersionResource_IsTheOneTheCSharpCompilerWrites(string backend, string version, string fileVersion, string informational, params string[] named)
    {
        Program();
        (string Name, string Value)[] stated = [("Version", version), ("FileVersion", fileVersion), ("InformationalVersion", informational), .. named.Select(n => (n, $"the {n} é"))];

        Assert.Equal(0, Cobol([.. stated.SelectMany(s => new[] { "--assembly-attribute", $"{s.Name}={s.Value}" }), "a.cob", "--library", "--backend", backend, "-o", "app.dll"]).ExitCode);

        using var pe = new PEReader(File.OpenRead(Path.Combine(_work, "app.dll")));
        var directory = pe.PEHeaders.PEHeader!.ResourceTableDirectory;
        var section = pe.GetSectionData(directory.RelativeVirtualAddress).GetReader(0, directory.Size);
        section.Offset = 72;   // past the three directories: the data's address and size
        int address = section.ReadInt32(), size = section.ReadInt32();
        Assert.Equal(Expected(stated), pe.GetSectionData(address).GetReader(0, size).ReadBytes(size));
        if (!OperatingSystem.IsWindows()) return;
        var shown = FileVersionInfo.GetVersionInfo(Path.Combine(_work, "app.dll"));
        Assert.Equal((fileVersion, informational, "app.dll"), (shown.FileVersion, shown.ProductVersion, shown.OriginalFilename));
    }

    /// <summary>An assembly whose command states nothing has version 0.0.0.0 and no version resource.</summary>
    [Fact]
    public void AnAssemblyThatStatesNothing_HasNoVersion()
    {
        Program();
        Assert.Equal(0, Cobol("a.cob", "-o", "app.dll").ExitCode);

        using var pe = new PEReader(File.OpenRead(Path.Combine(_work, "app.dll")));
        Assert.Equal(new Version(0, 0, 0, 0), pe.GetMetadataReader().GetAssemblyDefinition().Version);
        Assert.Equal(0, pe.PEHeaders.PEHeader!.ResourceTableDirectory.Size);
        Assert.Empty(Attributes(pe.GetMetadataReader()));
    }

    [Theory]
    [InlineData("--assembly-attribute", "Version=1.2.*", "one to four numbers")]
    [InlineData("--assembly-attribute", "Version=1.65535", "one to four numbers")]
    [InlineData("--assembly-attribute", "Version=1.2.3.4.5", "one to four numbers")]
    [InlineData("--assembly-attribute", "Maker=X", "no assembly attribute is named 'Maker'")]
    [InlineData("--assembly-attribute", "Company", "is not NAME=VALUE")]
    [InlineData("--resource", "X=", "neither part empty")]
    public void AStatementThatSaysNothing_IsRefused(string option, string value, string why)
    {
        var refused = Cobol("a.cob", option, value);
        Assert.Equal(1, refused.ExitCode);
        Assert.Contains(why, refused.Stderr, StringComparison.Ordinal);
    }

    [Fact]
    public void ANameGivenTwice_AndAFileThatIsNotThere_AreRefused()
    {
        Program();
        Assert.Contains("Company is given twice", Cobol("a.cob", "--assembly-attribute", "Company=A", "--assembly-attribute", "company=B").Stderr, StringComparison.Ordinal);
        Assert.Contains("two resources are named 'a.cob'", Cobol("a.cob", "--resource", "a.cob", "--resource", "a.cob=x").Stderr, StringComparison.Ordinal);
        var missing = Cobol("a.cob", "--resource", "gone.bin", "-o", "app.dll");
        Assert.Equal(66, missing.ExitCode);
        Assert.Contains("resource file not found: gone.bin", missing.Stderr, StringComparison.Ordinal);
    }

    /// <summary>A key as <c>sn -k</c> writes it, made for the test, in the file <c>key.snk</c>.</summary>
    private void Key()
    {
        using var rsa = new RSACryptoServiceProvider(2048);
        File.WriteAllBytes(Path.Combine(_work, "key.snk"), rsa.ExportCspBlob(includePrivateParameters: true));
    }

    /// <summary>The assembly's strong name is the key's, and its signature is one an independent reading of the format accepts, which accepts
    /// what the C# compiler signs too.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void AnAssemblyWithAKey_IsSigned(string backend)
    {
        Program();
        Key();

        var run = Cobol("a.cob", "--key-file", "key.snk", "--assembly-attribute", "Version=1.2", "--backend", backend, "-o", "app.dll", "--run");

        Assert.Equal((0, "", "RAN"), (run.ExitCode, run.Stderr, run.Stdout.TrimEnd()));
        var reference = CSharpCompilation.Create("other", [CSharpSyntaxTree.ParseText("public class C { }")],
            AssemblyPackager.ReferenceAssemblyPaths.Select(p => MetadataReference.CreateFromFile(p)),
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, cryptoKeyFile: Path.Combine(_work, "key.snk"), strongNameProvider: new DesktopStrongNameProvider()));
        Assert.True(reference.Emit(Path.Combine(_work, "other.dll")).Success);
        var wanted = Signature("other.dll");
        Assert.Equal((true, true), (wanted.Flagged, wanted.Valid));
        var found = Signature("app.dll");
        Assert.Equal((true, true, wanted.PublicKey), (found.Flagged, found.Valid, found.PublicKey));
    }

    /// <summary>A public signature states the key and claims a signature it does not have; a delayed one claims none. Both leave room for it.</summary>
    [Theory]
    [InlineData("csharp", "--public-sign", true)]
    [InlineData("cecil", "--public-sign", true)]
    [InlineData("srm", "--public-sign", true)]
    [InlineData("csharp", "--delay-sign", false)]
    [InlineData("cecil", "--delay-sign", false)]
    [InlineData("srm", "--delay-sign", false)]
    public void AnAssemblyThatIsNotSignedNow_StatesTheKey(string backend, string option, bool flagged)
    {
        Program();
        Key();

        Assert.Equal(0, Cobol("a.cob", "--key-file", "key.snk", option, "--backend", backend, "-o", "app.dll").ExitCode);

        var found = Signature("app.dll");
        Assert.Equal((flagged, false, 256, 288), (found.Flagged, found.Valid, found.Room, found.PublicKey.Length / 2));
    }

    [Theory]
    [InlineData(66, "there is no such file", "--key-file", "gone.snk")]
    [InlineData(66, "holds no strong-name key pair", "--key-file", "a.cob")]
    [InlineData(1, "needs --key-file", "--public-sign")]
    [InlineData(1, "give one of them", "--key-file", "k.snk", "--public-sign", "--delay-sign")]
    public void AKeyThatSignsNothing_IsRefused(int status, string why, params string[] arguments)
    {
        Program();
        var refused = Cobol(["a.cob", "-o", "app.dll", .. arguments]);
        Assert.Equal(status, refused.ExitCode);
        Assert.Contains(why, refused.Stderr, StringComparison.Ordinal);
        Assert.False(File.Exists(Path.Combine(_work, "app.dll")));
    }

    /// <summary>A file that is no key, whole or cut short, and a key too short for a strong name are refused alike by every back end.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void AFileThatIsNoKeyOfAStrongName_IsRefusedByEveryBackEnd(string backend)
    {
        Program();
        using var good = new RSACryptoServiceProvider(1024);
#pragma warning disable CA5385   // the key too short is the case
        using var small = new RSACryptoServiceProvider(512);
#pragma warning restore CA5385
        foreach (var (name, content, why) in ((string, byte[], string)[])[
            ("empty.snk", [], "holds no strong-name key pair"),
            ("cut.snk", good.ExportCspBlob(includePrivateParameters: true)[..300], "holds no strong-name key pair"),
            ("small.snk", small.ExportCspBlob(includePrivateParameters: true), "has 512 bits")])
        {
            File.WriteAllBytes(Path.Combine(_work, name), content);
            foreach (string[] how in (string[][])[[], ["--public-sign"], ["--delay-sign"]])
            {
                var refused = Cobol(["a.cob", "-o", "app.dll", "--backend", backend, "--key-file", name, .. how]);
                Assert.Equal(66, refused.ExitCode);
                Assert.Contains(why, refused.Stderr, StringComparison.Ordinal);
            }
        }
        Assert.False(File.Exists(Path.Combine(_work, "app.dll")));
    }

    /// <summary>What the file says of its strong name: the flag, whether the signature is the key's, the room for it and the public key. The signature is over
    /// the headers without their padding and every section without the signature, with the checksum and the certificate's place read as zero.</summary>
    private (bool Flagged, bool Valid, int Room, string PublicKey) Signature(string file)
    {
        byte[] image = File.ReadAllBytes(Path.Combine(_work, file));
        using var pe = new PEReader(new MemoryStream(image));
        byte[] key = pe.GetMetadataReader().GetBlobBytes(pe.GetMetadataReader().GetAssemblyDefinition().PublicKey);
        var cor = pe.PEHeaders.CorHeader!;
        Assert.True(pe.PEHeaders.TryGetDirectoryOffset(cor.StrongNameSignatureDirectory, out int at));
        int room = cor.StrongNameSignatureDirectory.Size, optional = pe.PEHeaders.PEHeaderStartOffset;
        byte[] signature = image[at..(at + room)];
        Array.Reverse(signature);
        byte[] read = [.. image];
        Array.Clear(read, optional + 64, 4);
        Array.Clear(read, optional + (pe.PEHeaders.PEHeader!.Magic == PEMagic.PE32Plus ? 112 : 96) + 4 * 8, 8);
        int headers = optional + pe.PEHeaders.CoffHeader.SizeOfOptionalHeader + 40 * pe.PEHeaders.SectionHeaders.Length, sections = pe.PEHeaders.PEHeader.SizeOfHeaders;
        using var rsa = new RSACryptoServiceProvider();
        rsa.ImportCspBlob(key[12..]);
#pragma warning disable CA5350   // the format's hash
        bool valid = rsa.VerifyData((byte[])[.. read[..headers], .. read[sections..at], .. read[(at + room)..]], signature, HashAlgorithmName.SHA1, RSASignaturePadding.Pkcs1);
#pragma warning restore CA5350
        return ((cor.Flags & CorFlags.StrongNameSigned) != 0, valid, room, Convert.ToHexString(key));
    }

    /// <summary>The words of a response file: white space separates them outside quotation marks, a mark written twice inside them is one of the word.</summary>
    [Fact]
    public void AResponseFile_HoldsAnyText()
    {
        string[] Words(string text) => [.. ResponseFile.Words(text).Select(w => w.Text)];
        Assert.Equal(["a", "b c", "d\"e", "", "f\ng", "#h", "C:\\x y\\"], Words("a \"b c\"\r\n# a \"comment\n  # another\n\"d\"\"e\" \"\" \"f\ng\" #h \"C:\\x y\\\"\n"));
        Assert.Equal([], Words(" \n"));
        Assert.Equal(1, Cobol("@gone.rsp").ExitCode);
        Assert.Contains("gone.rsp", Assert.Single(WiseOwl.Cobol.Cli.Program.Parse(["@gone.rsp"]).Errors).Message, StringComparison.Ordinal);
    }

    /// <summary>A word of a response file that begins with @ names a further file, but for one written with a quotation mark, which is what it says;
    /// a file that names itself is refused.</summary>
    [Fact]
    public void AWordOfAResponseFile_NamesAFile_UnlessItIsQuoted()
    {
        Directory.CreateDirectory(Path.Combine(_work, "@books"));
        File.WriteAllText(Path.Combine(_work, "@books", "said.cpy"), "display \"FROM BOOKS\".\n");
        File.WriteAllLines(Path.Combine(_work, "copies.cob"), [">>SOURCE FORMAT FREE", "identification division.", "program-id. copies1.", "procedure division.", "copy said."]);
        File.WriteAllText(Path.Combine(_work, "outer.rsp"), "copies.cob @inner.rsp --run");
        File.WriteAllText(Path.Combine(_work, "inner.rsp"), "--copy \"@books\"");
        File.WriteAllText(Path.Combine(_work, "circle.rsp"), "copies.cob @circle.rsp");

        var run = Cobol("@outer.rsp");
        Assert.Equal((0, "FROM BOOKS"), (run.ExitCode, run.Stdout.Trim()));
        var circle = Cobol("@circle.rsp");
        Assert.Equal(1, circle.ExitCode);
        Assert.Contains("'circle.rsp' names itself", circle.Stderr, StringComparison.Ordinal);
    }

    /// <summary>The attributes the assembly has of the namespaces the option's names stand for, as <c>Type(argument,argument)</c>.</summary>
    private static IEnumerable<string> Attributes(MetadataReader md)
    {
        foreach (var attribute in md.GetAssemblyDefinition().GetCustomAttributes().Select(md.GetCustomAttribute))
        {
            if (attribute.Constructor.Kind != HandleKind.MemberReference) continue;
            var constructor = md.GetMemberReference((MemberReferenceHandle)attribute.Constructor);
            var type = md.GetTypeReference((TypeReferenceHandle)constructor.Parent);
            if (md.GetString(type.Namespace) is not ("System.Reflection" or "System.Resources" or "System.Runtime.Versioning")) continue;
            var signature = md.GetBlobReader(constructor.Signature);
            signature.ReadSignatureHeader();
            var value = md.GetBlobReader(attribute.Value);
            Assert.Equal(1, value.ReadUInt16());   // ECMA-335 II.23.3: the prolog
            yield return $"{md.GetString(type.Name)}({string.Join(",", Enumerable.Range(0, signature.ReadCompressedInteger()).Select(_ => value.ReadSerializedString()).ToList())})";
        }
    }

    private static IEnumerable<(string Name, string Content)> Resources(PEReader pe, MetadataReader md)
    {
        var data = pe.GetSectionData(pe.PEHeaders.CorHeader!.ResourcesDirectory.RelativeVirtualAddress);
        foreach (var resource in md.ManifestResources.Select(md.GetManifestResource))
        {
            var reader = data.GetReader();
            reader.Offset = (int)resource.Offset;
            Assert.Equal(System.Reflection.ManifestResourceAttributes.Public, resource.Attributes);
            yield return (md.GetString(resource.Name), Convert.ToHexString(reader.ReadBytes(reader.ReadInt32())));
        }
    }

    /// <summary>The version data in the C# compiler's own resource stream: an empty entry of 32 bytes, then the entry's size, its header's size, the header and the data.</summary>
    private static byte[] Expected((string Name, string Value)[] stated)
    {
        string source = string.Concat(stated.Select(s => $"[assembly: System.Reflection.Assembly{s.Name}({SymbolDisplay.FormatLiteral(s.Value, quote: true)})]\n"));
        var compilation = CSharpCompilation.Create("app", [CSharpSyntaxTree.ParseText(source)],
            AssemblyPackager.ReferenceAssemblyPaths.Select(p => MetadataReference.CreateFromFile(p)),
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary, moduleName: "app.dll"));
        using var stream = compilation.CreateDefaultWin32Resources(versionResource: true, noManifest: true, manifestContents: null, iconInIcoFormat: null);
        using var reader = new BinaryReader(stream);
        stream.Position = 32;
        int size = reader.ReadInt32(), header = reader.ReadInt32();
        stream.Position = 32 + header;
        return reader.ReadBytes(size);
    }
}
