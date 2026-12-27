// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Mcs;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The examples of the user manual's hand-written pages (<c>tests/doc-facts/manual-examples.json</c>, which
/// <c>scripts/docchecks/manual.py</c> extracts) and the one way to compile and run them.</summary>
internal static class ManualExamples
{
    private static readonly Lazy<JsonElement> Extract = new(() => DocFacts.Load("manual-examples.json"));

    /// <summary>What an operator types into a program whose page shows its output after input, by section.</summary>
    private static readonly Dictionary<string, string> Typed = new() { ["user-guide/screens.md#a-first-screen"] = "SMITH\n" };

    internal static IEnumerable<object[]> SectionNames() =>
        Extract.Value.GetProperty("sections").EnumerateArray().Select(s => new object[] { s.GetProperty("section").GetString()! });

    internal static JsonElement Section(string name) =>
        Extract.Value.GetProperty("sections").EnumerateArray().Single(s => s.GetProperty("section").GetString() == name);

    internal static IEnumerable<(string Section, string Text)> Fragments() =>
        Extract.Value.GetProperty("fragments").EnumerateArray().Select(f => (f.GetProperty("section").GetString()!, f.GetProperty("text").GetString()!));

    internal static string Fragment(string section) => Fragments().Single(f => f.Section == section).Text;

    internal static IEnumerable<string> Commands() =>
        Extract.Value.GetProperty("commands").EnumerateArray().Select(c => c.GetProperty("command").GetString()!);

    /// <summary>Run <paramref name="body"/> in a directory of its own, and remove it with the socket directory a message control system
    /// in it had.</summary>
    internal static void InDirectory(Action<string> body)
    {
        string dir = ScratchDirectory.Create("man");
        try { body(dir); }
        finally
        {
            if (File.Exists(Path.Combine(dir, "mcs.json")))
                ScratchDirectory.Remove(McsSocketDirectory.Resolve(McsDirectory.Resolve(dir).Identity).Path);
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>Hold a section to what its page shows, after the sections it continues.</summary>
    internal static void Verify(JsonElement section) => InDirectory(dir => Verify(section, dir, []));

    /// <summary>Compile a section's programs in the order the page prints them, then hold each to what the page shows of it.
    /// <paramref name="modules"/> are the COBOL programs in <paramref name="dir"/> that a host may call.</summary>
    private static void Verify(JsonElement section, string dir, List<string> modules)
    {
        if (section.TryGetProperty("after", out var earlier)) Verify(Section(earlier.GetString()!), dir, modules);
        string name = section.GetProperty("section").GetString()!;
        foreach (var file in section.GetProperty("files").EnumerateArray())
        {
            string path = Path.Combine(dir, file.GetProperty("file").GetString()!);
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            File.WriteAllText(path, file.GetProperty("text").GetString());
        }
        var programs = section.GetProperty("programs").EnumerateArray().ToList();
        foreach (var program in programs.Where(IsCobol))
        {
            string file = program.GetProperty("file").GetString()!;
            var result = Compile(dir, program);
            var findings = Findings(result);
            string[] expected = program.TryGetProperty("expect", out var e) ? [.. e.EnumerateArray().Select(c => c.GetString()!).Order(StringComparer.Ordinal)] : [];
            Assert.True(findings.Select(d => d.Code).Distinct().Order(StringComparer.Ordinal).SequenceEqual(expected),
                $"{name}: {file} must draw [{string.Join(", ", expected)}] and reports: {string.Join("\n", findings)}");
            Assert.True(result.Success == findings.All(d => d.Severity != DiagnosticSeverity.Error), $"{name}: {file}: {result.Status}");
            if (program.TryGetProperty("messages", out var messages)) AssertMessages(name, messages.GetString()!, dir, result);
            if (result.Success) modules.Add(Path.GetFileNameWithoutExtension(file));
        }
        foreach (var program in programs.Where(p => p.TryGetProperty("stdout", out _) || p.TryGetProperty("stderr", out _)))
        {
            string file = program.GetProperty("file").GetString()!, stem = Path.GetFileNameWithoutExtension(file);
            var (exit, stdout, stderr) = IsCobol(program)
                ? CutRunner.RunExit(Path.Combine(dir, stem + ".dll"), dir, StandardInput(dir, name))
                : RunHost(dir, stem, program.GetProperty("source").GetString()!, modules);
            int status = program.TryGetProperty("exit", out var x) ? x.GetInt32() : 0;
            Assert.True(exit == status, $"{name}: {file} ends with {exit} and its page says {status}: {stderr}");
            if (program.TryGetProperty("stdout", out var output)) Assert.Equal(CutRunner.Normalize(output.GetString()!), stdout);
            if (program.TryGetProperty("stderr", out var error)) Assert.Equal(CutRunner.Normalize(error.GetString()!), stderr);
            if (program.TryGetProperty("writes", out var written))
                foreach (var left in written.EnumerateArray())
                    Assert.Equal(CutRunner.Normalize(left.GetProperty("text").GetString()!),
                        CutRunner.Normalize(File.ReadAllText(Path.Combine(dir, left.GetProperty("file").GetString()!))));
        }
    }

    /// <summary>A COBOL program states its edition; the other programs are C# hosts.</summary>
    private static bool IsCobol(JsonElement program) => program.TryGetProperty("edition", out _);

    internal static CompilerDriver.Result Compile(string dir, JsonElement program) =>
        Compile(dir, program.GetProperty("file").GetString()!, program.GetProperty("source").GetString()!,
            program.GetProperty("edition").GetInt32(), program.GetProperty("format").GetString()!);

    /// <summary>Compile one program beside the others. The directories of the section's copybooks are its COPY libraries.</summary>
    internal static CompilerDriver.Result Compile(string dir, string file, string source, int edition, string format) =>
        CompiledProgramCache.Compile(new CompilerDriver.Options(CompiledProgramCache.StageSource(Path.Combine(dir, file), source), EditionInfo.Of(edition),
            Path.Combine(dir, Path.GetFileNameWithoutExtension(file) + ".dll"),
            CopyPaths: [.. Directory.EnumerateFiles(dir, "*.cpy", SearchOption.AllDirectories).Select(p => Path.GetDirectoryName(p)!).Distinct()],
            SourceFormat: format == "free" ? InitialReferenceFormat.Free : InitialReferenceFormat.Fixed));

    /// <summary>Compile a C# host against the COBOL <paramref name="modules"/> in <paramref name="dir"/> and run it.</summary>
    internal static (int Exit, string Stdout, string Stderr) RunHost(string dir, string name, string source, IReadOnlyList<string> modules)
    {
        // A host takes its runtime configuration from a COBOL main program, and the section's programs may all be called ones.
        NonCobolElement.CompileCobol(dir, "mainprog", "IDENTIFICATION DIVISION.\nPROGRAM-ID. MAINPROG.\nPROCEDURE DIVISION.\n    GOBACK.\n");
        NonCobolElement.CompileCSharp(dir, name, source, "mainprog", [.. modules]);
        return CutRunner.RunExit(Path.Combine(dir, name + ".dll"), dir);
    }

    /// <summary>The messages of a compilation are, line for line, the ones the page prints. A page may end a message early with <c>...</c>.</summary>
    internal static void AssertMessages(string section, string printed, string dir, CompilerDriver.Result result)
    {
        string[] shown = printed.TrimEnd('\n').Split('\n');
        string[] actual = [.. DiagnosticHelp.Annotate(Findings(result)).Select(line => "  " + line.Replace(dir + Path.DirectorySeparatorChar, "", StringComparison.Ordinal))];
        Assert.True(shown.Length == actual.Length, $"{section}: the page prints {shown.Length} messages and the compiler {actual.Length}");
        foreach (var (page, compiler) in shown.Zip(actual))
            if (page.EndsWith("...", StringComparison.Ordinal)) Assert.StartsWith(page[..^3].TrimEnd(), compiler, StringComparison.Ordinal);
            else Assert.Equal(page, compiler);
    }

    /// <summary>The errors and warnings a compilation reports; an <see cref="DiagnosticSeverity.Info"/> record is a compiler stage's note.</summary>
    private static List<Diagnostic> Findings(CompilerDriver.Result result) => [.. result.Diagnostics.Where(d => d.Severity != DiagnosticSeverity.Info)];

    private static string? StandardInput(string dir, string section)
    {
        if (!Typed.TryGetValue(section, out string? keys)) return null;
        string path = Path.Combine(dir, "typed.txt");
        File.WriteAllText(path, keys);
        return path;
    }
}
