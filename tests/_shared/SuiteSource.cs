// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Text;
using System.Text.Json;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE WAY A TEST READS A CONFORMANCE-SUITE PROGRAM. A portable test writes a placeholder where the standard leaves a name to
/// the implementor (DESIGN-conformance-suite.md §3.3), so the file as it stands is no program Wise Owl accepts: every reader
/// compiles the text the runner compiles, the file with the names of Wise Owl's adapter written over the placeholders
/// (<see cref="SuiteImplementorNames"/>). The file is read byte for byte (Latin-1), as <c>run.py</c>'s <c>stage</c> reads it, so
/// nothing else of it changes. A file the test declares is read the same way where the manifest says that it holds a placeholder
/// (<see cref="ISuiteProgram.PlaceholdersIn"/>), and as it stands otherwise.
/// </summary>
internal static class SuiteSource
{
    private static readonly Lazy<(IReadOnlyDictionary<string, string> Names, IReadOnlyList<(string Default, string Variable, string Value)> Locales)> s_adapter = new(() =>
    {
        using var adapter = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "adapters", "wiseowl.json")));
        return (adapter.RootElement.GetProperty("implementor-names").EnumerateObject()
                .ToDictionary(n => n.Name, n => n.Value.GetString()!, StringComparer.Ordinal),
            [.. adapter.RootElement.GetProperty("default-locales").EnumerateObject()
                .SelectMany(d => d.Value.EnumerateObject().Select(v => (d.Name, v.Name, v.Value.GetString()!)))]);
    });

    private static readonly ConcurrentDictionary<string, Lazy<string>> s_staged = new(StringComparer.Ordinal);

    /// <summary>The bytes a runner stages for <paramref name="path"/>, the source of <paramref name="program"/> or a file it declares, as
    /// <c>run.py</c>'s <c>content</c>.</summary>
    /// <exception cref="ArgumentException">The file cannot hold a name the adapter supplies.</exception>
    internal static byte[] Bytes(ISuiteProgram program, string path) => Bytes(path,
        path == program.Source ? program.SourceFormat : program.PlaceholdersIn?.GetValueOrDefault(path));

    private static byte[] Bytes(string path, string? form)
    {
        byte[] bytes = File.ReadAllBytes(Path.Combine(SuiteManifest.Root, path));
        return form is null ? bytes
            : Encoding.Latin1.GetBytes(SuiteImplementorNames.Substitute(Encoding.Latin1.GetString(bytes), form, s_adapter.Value.Names));
    }

    /// <summary><see cref="Bytes(ISuiteProgram, string)"/> as text, decoded as <see cref="File.ReadAllText(string)"/> decodes a file.</summary>
    /// <exception cref="ArgumentException">The file cannot hold a name the adapter supplies.</exception>
    internal static string Text(ISuiteProgram program, string path) => Decoded(Bytes(program, path));

    private static string Decoded(byte[] bytes)
    {
        using var reader = new StreamReader(new MemoryStream(bytes), Encoding.UTF8, detectEncodingFromByteOrderMarks: true);
        return reader.ReadToEnd();
    }

    /// <summary>The variables of the environment of <paramref name="test"/>'s run: those its header sets (<c>environment</c>) and, for one that
    /// asks for its default locales, the adapter's (<c>default-locales</c>, design §3.1), as <c>run.py</c> sets them.</summary>
    internal static Dictionary<string, string?> RunEnvironment(SuiteTest test)
    {
        var variables = (test.Environment ?? new Dictionary<string, string>()).ToDictionary(v => v.Key, v => (string?)v.Value, StringComparer.Ordinal);
        if (test.DefaultLocales is { } asked)
            foreach (var (which, variable, value) in s_adapter.Value.Locales)
                variables[variable] = value.Replace("{locale}", s_adapter.Value.Names[asked[which]][1..^1], StringComparison.Ordinal);
        return variables;
    }

    /// <summary>The program text of the test <paramref name="id"/>, in the reference format its header states.</summary>
    internal static string Text(string id) => Decoded(Bytes(TestRepo.SuiteCase(id), FormatOf(id).ToString().ToLowerInvariant()));

    /// <summary>The reference format the header of the test <paramref name="id"/> states: what compiles its text must be told
    /// it, for columns 1-6 of a fixed-form program may mark the line a rule is about (<c>&lt;&lt;</c>).</summary>
    internal static InitialReferenceFormat FormatOf(string id) => TestSourceFormat.OfSuiteCase(File.ReadAllText(TestRepo.SuiteCase(id)));

    /// <summary>A file that holds the program of <paramref name="program"/>, for a reader that takes a path: its own file where no name is
    /// written over a placeholder of it or of a file it declares; else a copy in a directory of this process's, with the declared files at
    /// their places beside it (its library).</summary>
    internal static string PathOf(ISuiteProgram program) =>
        s_staged.GetOrAdd(program.Source, _ => new(() =>
        {
            string original = Path.Combine(SuiteManifest.Root, program.Source);
            byte[] bytes = Bytes(program, program.Source);
            if (program.PlaceholdersIn is null && bytes.AsSpan().SequenceEqual(File.ReadAllBytes(original)))
                return original;
            string directory = ScratchDirectory.Create("suite-source-");
            foreach (string declared in program.Files)
            {
                string to = Path.Combine(directory, Path.GetRelativePath(Path.GetDirectoryName(program.Source)!, declared));
                Directory.CreateDirectory(Path.GetDirectoryName(to)!);
                File.WriteAllBytes(to, Bytes(program, declared));
            }
            string staged = Path.Combine(directory, Path.GetFileName(program.Source));
            File.WriteAllBytes(staged, bytes);
            return staged;
        })).Value;
}
