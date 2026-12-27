// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Security.Cryptography;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// No file a compilation writes is one it reads, and no two files it writes are one (<c>CompilationFiles</c>). A compilation that would do either is
/// refused before it writes, and every file is as it was: the user's own text is never replaced by an output.
/// </summary>
public sealed class OutputOverInputTests : WiseOwlCobolTestBase
{
    private const string Hello = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OVERIN.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   DISPLAY "OVER".
                   STOP RUN.
        """;

    private string Folder(string name)
    {
        string folder = Path.Combine(TempDir, "overin-" + name);
        Directory.CreateDirectory(folder);
        return folder;
    }

    private static string Write(string path, string text)
    {
        File.WriteAllText(path, text);
        return path;
    }

    private static Dictionary<string, string> Contents(string folder) =>
        Directory.EnumerateFiles(folder, "*", SearchOption.AllDirectories).ToDictionary(f => f, f => Convert.ToHexString(SHA256.HashData(File.ReadAllBytes(f))));

    /// <summary>Compiles, and expects the refusal: one error that says <paramref name="message"/>, no output, and the folder as it was.</summary>
    private static void Refused(string folder, CompilerDriver.Options options, params string[] message)
    {
        var before = Contents(folder);
        var result = CompilerDriver.Compile(options with { SourceFormat = TestSourceFormat.Inline }, new RoslynBackend());
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        string error = Assert.Single(result.Diagnostics.Errors()).ToString();
        foreach (string part in message.Append("nothing was written")) Assert.Contains(part, error, StringComparison.Ordinal);
        Assert.Empty(result.OutputFiles);
        Assert.Equal(before, Contents(folder));
    }

    /// <summary>Every file the C# back end and the listing write, as the name of the source.</summary>
    [Theory]
    [InlineData("a.dll", null, null, "the assembly")]
    [InlineData("a.exe", "a.exe", null, "the assembly")]
    [InlineData("a.pdb", null, null, "")]
    [InlineData("a.g.cs", "a.dll", null, "")]
    [InlineData("a.runtimeconfig.json", "a.dll", null, "")]
    [InlineData("a.lst", "a.dll", "", "the listing")]
    [InlineData("b.lst", "a.dll", "b", "the listing")]
    [InlineData("WiseOwl.Cobol.Runtime.dll", "a.dll", null, "")]
    public void AnOutputThatIsTheSource_IsRefused(string source, string? output, string? listing, string what)
    {
        string folder = Folder("src-" + source + "-" + output);
        string path = Write(Path.Combine(folder, source), Hello);
        Refused(folder, new CompilerDriver.Options(path, EditionInfo.Latest, output is null ? null : Path.Combine(folder, output),
            Listing: listing is null ? null : new ListingRequest(OutputBase: listing.Length == 0 ? null : Path.Combine(folder, listing))),
            what, "is the source file", path);
    }

    /// <summary>The same file by another path: through the folder above, in other letters where the file system folds them, through a link in its folder and
    /// as a link to it.</summary>
    [Fact]
    public void AnotherPathOfTheSource_IsTheSource()
    {
        string folder = Folder("paths");
        string sub = Path.Combine(folder, "sub");
        Directory.CreateDirectory(sub);
        string source = Write(Path.Combine(folder, "a.dll"), Hello);
        var outputs = new List<string> { Path.Combine(sub, "..", "a.dll"), Path.Combine(folder, ".", "a.dll") };
        if (File.Exists(Path.Combine(folder, "A.DLL"))) outputs.Add(Path.Combine(folder, "A.DLL"));   // a file system that folds case
        try
        {
            File.CreateSymbolicLink(Path.Combine(folder, "link.dll"), source);
            outputs.Add(Path.Combine(folder, "link.dll"));
            Directory.CreateSymbolicLink(Path.Combine(folder, "again"), folder);
            outputs.Add(Path.Combine(folder, "again", "a.dll"));
        }
        catch (IOException) when (OperatingSystem.IsWindows()) { }   // a user without the right to make a link
        foreach (string output in outputs)
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, output, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
            Assert.Contains($"output path '{output}' (the assembly) is the source file", Assert.Single(result.Diagnostics.Errors()).ToString(), StringComparison.Ordinal);
            Assert.Equal(Hello, File.ReadAllText(source));
        }
    }

    /// <summary>Two paths of one file have one key where the host gives a file no identity too: each link is followed.</summary>
    [Fact]
    public void LinksAreFollowed_WhereTheHostGivesNoIdentity()
    {
        string folder = Path.GetFullPath(Folder("links"));
        string file = Write(Path.Combine(folder, "a.cob"), "x");
        Assert.Equal(file, FilePlace.LinksFollowed(file));
        Assert.Equal(Path.Combine(folder, "absent", "b.cob"), FilePlace.LinksFollowed(Path.Combine(folder, "absent", "b.cob")));
        try { File.CreateSymbolicLink(Path.Combine(folder, "l.cob"), file); }
        catch (IOException) when (OperatingSystem.IsWindows()) { return; }   // a user without the right to make a link
        Assert.Equal(file, FilePlace.LinksFollowed(Path.Combine(folder, "l.cob")));
    }

    /// <summary>A library text is known when the source has been read, which is before anything is written.</summary>
    [Theory]
    [InlineData("a.dll", null)]
    [InlineData("a.g.cs", null)]
    [InlineData("a.lst", "a")]
    public void AnOutputThatIsALibraryText_IsRefused(string text, string? listing)
    {
        string folder = Folder("copy-" + text);
        string source = Write(Path.Combine(folder, "m.cob"), Hello.Replace("DISPLAY \"OVER\".", $"COPY \"{text}\".", StringComparison.Ordinal));
        Write(Path.Combine(folder, text), "           DISPLAY \"OVER\".\n");
        Refused(folder, new CompilerDriver.Options(source, EditionInfo.Latest, Path.Combine(folder, "a.dll"), CopyPaths: [folder],
            Listing: listing is null ? null : new ListingRequest(OutputBase: Path.Combine(folder, listing))), "is the library text", text);
    }

    [Fact]
    public void AnOutputThatIsAReferencedAssembly_IsRefused()
    {
        string folder = Folder("ref");
        string source = Write(Path.Combine(folder, "m.cob"), Hello);
        string reference = Path.Combine(folder, "lib.dll");
        File.Copy(typeof(OutputOverInputTests).Assembly.Location, reference);
        Refused(folder, new CompilerDriver.Options(source, EditionInfo.Latest, reference, ReferencePaths: [reference]), "is the referenced assembly");
    }

    /// <summary>The assembly of the external repository that a definition the source names was read from.</summary>
    [Fact]
    public void AnOutputThatIsTheRepositoryAssembly_IsRefused()
    {
        string folder = Folder("repo");
        string function = Write(Path.Combine(folder, "f.cob"), """
                   IDENTIFICATION DIVISION.
                   FUNCTION-ID. ONEMORE.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 N PIC 9(4).
                   01 R PIC 9(4).
                   PROCEDURE DIVISION USING N RETURNING R.
                       COMPUTE R = N + 1.
                       GOBACK.
                   END FUNCTION ONEMORE.
            """);
        string library = Path.Combine(folder, "ONEMORE.dll");
        var made = CompilerDriver.Compile(new CompilerDriver.Options(function, EditionInfo.Latest, library, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(made.Success, string.Join("\n", made.Diagnostics.Errors()));
        string client = Write(Path.Combine(folder, "m.cob"), """
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. OVERCLI.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       FUNCTION ONEMORE.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 N PIC 9(4) VALUE 1.
                   PROCEDURE DIVISION.
                       DISPLAY ONEMORE(N).
                       STOP RUN.
            """);
        string link = Path.Combine(TempDir, "overin-repo-link");   // the repository's directory by another path: the output's own path is not searched
        try { Directory.CreateSymbolicLink(link, folder); }
        catch (IOException) when (OperatingSystem.IsWindows()) { return; }   // a user without the right to make a link
        Refused(folder, new CompilerDriver.Options(client, EditionInfo.Latest, library, RepositoryPaths: [link]), "is the assembly of the external repository");
    }

    /// <summary>Two outputs at one path: the later would replace the earlier.</summary>
    [Fact]
    public void AnOutputThatIsAnotherOutput_IsRefused()
    {
        string folder = Folder("two");
        string source = Write(Path.Combine(folder, "m.cob"), Hello);
        Refused(folder, new CompilerDriver.Options(source, EditionInfo.Latest, Path.Combine(folder, "WiseOwl.Cobol.Runtime.dll")), "is also the path of", "give the outputs different paths");
    }

    /// <summary>An assembly of another name cannot be started, called or found in a repository, so it is refused before the source is compiled.</summary>
    [Theory]
    [InlineData("noext")]
    [InlineData("a.prog")]
    [InlineData("a.pdb")]
    [InlineData("a.g.cs")]
    public void AnAssemblyThatIsNoDllOrExe_IsRefused(string output)
    {
        string folder = Folder("ext-" + output);
        string source = Write(Path.Combine(folder, "m.cob"), Hello);
        string path = Path.Combine(folder, output);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, path, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.Equal(CompilerDriver.Outcome.OutputNotWritable, result.Status);
        string error = Assert.Single(result.Diagnostics.Errors()).ToString();
        Assert.Contains("ends in .dll (or .exe)", error, StringComparison.Ordinal);
        Assert.Contains($"-o {path}.dll", error, StringComparison.Ordinal);
        Assert.Equal([source], Directory.GetFiles(folder));
    }

    /// <summary>Every file a back end writes is one it names before (<see cref="CodeGenBackend.FilesOf"/>): a file it did not name could replace an input.</summary>
    [Theory]
    [InlineData("csharp")]
    [InlineData("cecil")]
    [InlineData("srm")]
    public void EveryFileABackEndWrites_IsOneItNamed(string id)
    {
        CodeGenBackend backend = Enum.GetValues<BackendId>().Select(b => Backends.Create(b)).Single(b => BackendNames.Of(b.Id) == id);
        string folder = Folder("named-" + id);
        string source = Write(Path.Combine(folder, "m.cob"), Hello);
        string output = Path.Combine(folder, "out", "m.dll");
        var result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Latest, output, SourceFormat: TestSourceFormat.Inline), backend);
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        var named = backend.FilesOf(output).Select(f => Path.GetFullPath(f.Path)).ToHashSet(StringComparer.OrdinalIgnoreCase);
        string[] written = [.. Directory.GetFiles(Path.Combine(folder, "out")).Select(Path.GetFullPath)];
        Assert.Contains(output, written);
        Assert.DoesNotContain(written, f => !named.Contains(f));
    }
}
