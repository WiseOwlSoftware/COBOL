// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Security.Cryptography;
using System.Text.Json;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a build tool relies on in a command: no file is written over another, names of warnings that another version has do no harm,
/// and the build report and the listing say what happened.</summary>
public sealed class BuildCommandTests : IDisposable
{
    private readonly string _work = ScratchDirectory.Create("cobol-build-");

    public BuildCommandTests() => File.WriteAllLines(Path.Combine(_work, "a.cob"),
        [">>SOURCE FORMAT FREE", ">>POP TURN", ">>DISPLAY \"SAID\"", "identification division.", "program-id. a1.", "procedure division.", "continue."]);

    public void Dispose() => ScratchDirectory.Remove(_work);

    private ProcessObservation Cobol(params string[] arguments)
    {
        var psi = new ProcessStartInfo(TestRepo.CobolCommand) { WorkingDirectory = _work };
        foreach (string argument in arguments) psi.ArgumentList.Add(argument);
        return ProcessObserver.ObserveOrThrow(psi);
    }

    /// <summary>Every file the command names is one it reads or one it writes, the build report, a second source, a resource, the key and a copybook included, and
    /// no file is two of them: nothing is written then, the report neither, even where the compilation would end at once.</summary>
    [Theory]
    [InlineData(73, "(the build report) is the source file", "--build-report", "./a.cob")]
    [InlineData(73, "(the build report) is the source file", "b.dll", "-o", "app.dll", "--build-report", "b.dll")]
    [InlineData(73, "(the build report) is the source file", "gone.cob", "--build-report", "a.cob")]
    [InlineData(73, "(the assembly) is the source file", "b.dll", "-o", "b.dll")]
    [InlineData(73, "(the assembly) is the resource file", "--resource", "r=b.dll", "-o", "b.dll")]
    [InlineData(73, "(the build report) is the resource file", "--resource", "b.dll", "--build-report", "b.dll")]
    [InlineData(73, "(the build report) is the key file", "--key-file", "key.snk", "--build-report", "key.snk")]
    [InlineData(73, "(the build report) is the library text", "c.cob", "--build-report", "said.cpy")]
    [InlineData(73, "is also the path of", "-o", "app.dll", "--build-report", "app.dll")]
    [InlineData(73, "is also the path of", "--listing-output", "x", "--build-report", "x.lst")]
    [InlineData(1, "names no file", "--build-report", "")]
    [InlineData(1, "names a directory, not a file", "--build-report", ".")]
    [InlineData(73, "names a directory, not a file", "--listing-output", "./")]
    [InlineData(73, "names no file in a directory", "-o", "")]
    [InlineData(73, "names no file in a directory", "-o", "", "--reference", "b.dll")]
    public void AFileThatCannotBeWritten_IsRefusedBeforeAnythingIsWritten(int status, string why, params string[] arguments)
    {
        File.WriteAllLines(Path.Combine(_work, "b.dll"), [">>SOURCE FORMAT FREE", "identification division.", "program-id. b1.", "procedure division.", "continue."]);
        File.WriteAllLines(Path.Combine(_work, "c.cob"), [">>SOURCE FORMAT FREE", "identification division.", "program-id. c1.", "procedure division.", "copy said."]);
        File.WriteAllText(Path.Combine(_work, "said.cpy"), "continue.\n");
        using (var rsa = new RSACryptoServiceProvider(1024)) File.WriteAllBytes(Path.Combine(_work, "key.snk"), rsa.ExportCspBlob(includePrivateParameters: true));
        var before = Directory.GetFiles(_work).ToDictionary(f => f, File.ReadAllText);
        var refused = Cobol(["a.cob", .. arguments]);
        Assert.Equal((status, true), (refused.ExitCode, refused.Stderr.Contains(why, StringComparison.Ordinal)));
        Assert.Equal(before, Directory.GetFiles(_work).ToDictionary(f => f, File.ReadAllText));
    }

    /// <summary>An option that takes one value and is given two, or none, is an error of the command line that says so, whatever other rule reads the option.</summary>
    [Fact]
    public void AnOptionGivenTwice_IsAnErrorOfTheCommandLine()
    {
        foreach (var option in Program.BuildParser().Command.Options.Where(o => o.Arity is { MinimumNumberOfValues: 1, MaximumNumberOfValues: 1 }))
        {
            foreach (string[] arguments in (string[][])[[option.Name, "x", option.Name, "y"], [option.Name]])
            {
                var refused = Program.Parse(["a.cob", .. arguments]);
                Assert.Contains(refused.Errors, e => e.Message.Contains(option.Name, StringComparison.Ordinal)
                    && e.Message.Contains(arguments.Length == 1 ? "argument missing" : "expects a single argument but 2 were provided", StringComparison.Ordinal));
            }
        }
        var twice = Cobol("a.cob", "-o", "a.dll", "--output", "b.dll");
        Assert.Equal(1, twice.ExitCode);
        Assert.DoesNotContain("internal compiler error", twice.Stderr, StringComparison.Ordinal);
    }

    /// <summary>A text that is no number, or one too large, is an error of the command line.</summary>
    [Theory]
    [InlineData("")]
    [InlineData("abc")]
    [InlineData("1.5")]
    [InlineData("99999999999")]
    [InlineData("-1")]
    public void AListingPageThatIsNoNumber_IsAnErrorOfTheCommandLine(string text)
    {
        foreach (string option in new[] { "--listing-page-length", "--listing-page-width" })
            Assert.StartsWith(option + ": ", Assert.Single(Program.Parse(["a.cob", option, text]).Errors).Message, StringComparison.Ordinal);
    }

    /// <summary>Compilations that write one listing at the same time write it one after the other.</summary>
    [Fact]
    public async Task AListingThatAnotherCompilationWrites_IsWaitedFor()
    {
        string listing = Path.Combine(_work, "one.lst");
        await using (var held = new FileStream(listing, FileMode.Create, FileAccess.Write, FileShare.None))
        {
            var compiling = Task.Run(() => Cobol("a.cob", "-o", "app.dll", "--listing-output", "one"));
            // The assembly is written before the listing.
            Assert.True(SpinWait.SpinUntil(() => compiling.IsCompleted || File.Exists(Path.Combine(_work, "app.dll")), TimeSpan.FromMinutes(1)));
            await held.DisposeAsync();
            Assert.Equal(0, (await compiling).ExitCode);
        }
        Assert.Contains("a1", File.ReadAllText(listing), StringComparison.Ordinal);
    }

    /// <summary>An empty path, which a build tool's empty variable gives, names no file and no directory: the command says so.</summary>
    [Theory]
    [InlineData(66, "source file not found", "")]
    [InlineData(66, "there is no such file", "--key-file", "")]
    [InlineData(65, "COBOL5970", "--reference", "")]
    [InlineData(65, "COBOL5970", "--repository", "")]
    [InlineData(1, "neither part empty", "--resource", "")]
    [InlineData(73, "names no file", "-o", "")]
    public void AnEmptyPath_NamesNoFile(int status, string why, params string[] arguments)
    {
        var refused = Cobol(["a.cob", .. arguments]);
        Assert.Equal((status, true), (refused.ExitCode, refused.Stderr.Contains(why, StringComparison.Ordinal)));
    }

    /// <summary>A name with a question mark that is no warning's is a warning, which no option turns into an error; one that is a warning's works as
    /// without the mark.</summary>
    [Fact]
    public void ANameThatNeedNotBeThisCompilers_IsAWarning()
    {
        var unknown = Cobol("a.cob", "-o", "app.dll", "--suppress", "?COBOL2297", "--suppress", "?COBOL9999", "--warning-as-error", "all");
        Assert.Equal((0, "warning: no warning of this compiler is named COBOL9999"), (unknown.ExitCode, unknown.Stderr.Trim()));
        Assert.Equal(1, Cobol("a.cob", "-o", "app.dll", "--suppress", "COBOL9999").ExitCode);
    }

    /// <summary>A warning that is an error to the compilation is one to its listing and to its build report.</summary>
    [Fact]
    public void AWarningAsAnError_IsOneInTheListingToo()
    {
        Assert.Equal(65, Cobol("a.cob", "-o", "app.dll", "--warning-as-error", "all", "--listing-output", "list", "--build-report", "report.json").ExitCode);
        string listing = File.ReadAllText(Path.Combine(_work, "list.lst"));
        Assert.Contains("Errors: 1   Warnings: 0", listing, StringComparison.Ordinal);
        Assert.Contains("error COBOL2297", listing, StringComparison.Ordinal);
        using var report = JsonDocument.Parse(File.ReadAllText(Path.Combine(_work, "report.json")));
        Assert.Equal("error", report.RootElement.GetProperty("diagnostics")[0].GetProperty("severity").GetString());
    }

    /// <summary>The build report holds what a DISPLAY directive says, and the assemblies of a repository directory, read or not, but not the one the
    /// compilation wrote there.</summary>
    [Fact]
    public void TheBuildReport_HoldsTheMessagesAndTheRepository()
    {
        Directory.CreateDirectory(Path.Combine(_work, "repo"));
        File.WriteAllLines(Path.Combine(_work, "f.cob"), [">>SOURCE FORMAT FREE", "identification division.", "function-id. f1.", "data division.",
            "linkage section.", "01 r pic 9.", "procedure division returning r.", "move 7 to r.", "end function f1."]);
        File.WriteAllLines(Path.Combine(_work, "b.cob"), [">>SOURCE FORMAT FREE", ">>DISPLAY \"SAID\"", "identification division.", "program-id. b1.",
            "environment division.", "configuration section.", "repository.", "function f1.", "procedure division.", "display f1."]);
        Assert.Equal(0, Cobol("f.cob", "-o", "repo/f1.dll").ExitCode);
        Assert.Equal(0, Cobol("b.cob", "--repository", "repo", "-o", "repo/b.dll", "--build-report", "report.json").ExitCode);

        using var report = JsonDocument.Parse(File.ReadAllText(Path.Combine(_work, "report.json")));
        static string[] Texts(JsonElement list) => [.. list.EnumerateArray().Select(e => e.GetString()!)];
        Assert.Equal(["SAID"], Texts(report.RootElement.GetProperty("messages")));
        Assert.Contains(Path.Combine(_work, "repo", "f1.dll"), Texts(report.RootElement.GetProperty("filesRead")));
        Assert.DoesNotContain(Path.Combine(_work, "repo", "b.dll"), Texts(report.RootElement.GetProperty("filesRead")));
        // The assembly of the repository first, then the files written.
        var digests = report.RootElement.GetProperty("digests").EnumerateArray().Select(d => (Path: d.GetProperty("path").GetString()!, Digest: d.GetProperty("sha256").GetString())).ToList();
        Assert.Equal([Path.Combine(_work, "repo", "f1.dll"), .. Texts(report.RootElement.GetProperty("outputs"))], digests.Select(d => d.Path));
        Assert.All(digests, d => Assert.Equal(Convert.ToHexStringLower(SHA256.HashData(File.ReadAllBytes(d.Path))), d.Digest));
        var directory = Assert.Single(report.RootElement.GetProperty("directoriesRead").EnumerateArray());
        Assert.Equal(Path.Combine(_work, "repo"), directory.GetProperty("path").GetString());
        Assert.Contains(Path.Combine(_work, "repo", "f1.dll"), Texts(directory.GetProperty("files")));
    }
}
