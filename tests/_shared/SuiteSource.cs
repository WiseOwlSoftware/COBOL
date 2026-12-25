// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Concurrent;
using System.Text;
using System.Text.Json;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// ⛔ THE ONE WAY A TEST READS A CONFORMANCE-SUITE PROGRAM. A portable test writes a placeholder where the standard leaves a name to
/// the implementor (DESIGN-conformance-suite.md §3.3), so the file as it stands is no program WiseOwl accepts: every reader
/// compiles the text the runner compiles, the file with the names of WiseOwl's adapter written over the placeholders
/// (<see cref="SuiteImplementorNames"/>). The file is read byte for byte (Latin-1), as <c>run.py</c>'s <c>stage</c> reads it, so
/// nothing else of it changes.
/// </summary>
internal static class SuiteSource
{
    private static readonly Lazy<IReadOnlyDictionary<string, string>> s_names = new(() =>
    {
        using var adapter = JsonDocument.Parse(File.ReadAllText(Path.Combine(SuiteManifest.Root, "adapters", "wiseowl.json")));
        return adapter.RootElement.GetProperty("implementor-names").EnumerateObject()
            .ToDictionary(n => n.Name, n => n.Value.GetString()!, StringComparer.Ordinal);
    });

    private static readonly ConcurrentDictionary<string, Lazy<string>> s_staged = new(StringComparer.Ordinal);

    /// <summary>The bytes a runner stages for the program <paramref name="source"/> (relative to the suite root), written in
    /// <paramref name="sourceFormat"/> (<c>fixed</c> or <c>free</c>).</summary>
    /// <exception cref="ArgumentException">The program cannot hold a name the adapter supplies.</exception>
    internal static byte[] Bytes(string source, string sourceFormat) =>
        Encoding.Latin1.GetBytes(SuiteImplementorNames.Substitute(
            Encoding.Latin1.GetString(File.ReadAllBytes(Path.Combine(SuiteManifest.Root, source))), sourceFormat, s_names.Value));

    /// <summary><see cref="Bytes"/> as text, decoded as <see cref="File.ReadAllText(string)"/> decodes a file.</summary>
    /// <exception cref="ArgumentException">The program cannot hold a name the adapter supplies.</exception>
    internal static string Text(string source, string sourceFormat)
    {
        using var reader = new StreamReader(new MemoryStream(Bytes(source, sourceFormat)), Encoding.UTF8, detectEncodingFromByteOrderMarks: true);
        return reader.ReadToEnd();
    }

    /// <summary>The program text of the test <paramref name="id"/>, in the reference format its header states.</summary>
    internal static string Text(string id) => Text(TestRepo.SuiteCase(id), FormatOf(id).ToString().ToLowerInvariant());

    /// <summary>The reference format the header of the test <paramref name="id"/> states: what compiles its text must be told
    /// it, for columns 1-6 of a fixed-form program may mark the line a rule is about (<c>&lt;&lt;</c>).</summary>
    internal static InitialReferenceFormat FormatOf(string id) => TestSourceFormat.OfSuiteCase(File.ReadAllText(TestRepo.SuiteCase(id)));

    /// <summary>A file that holds the program of <paramref name="test"/>, for a reader that takes a path.</summary>
    internal static string PathOf(SuiteTest test) => PathOf(test.Source, test.SourceFormat, test.Files);

    /// <summary>A file that holds the refused program of <paramref name="refusal"/>, for a reader that takes a path.</summary>
    internal static string PathOf(SuiteRefusal refusal) => PathOf(refusal.Source, refusal.SourceFormat, refusal.Files);

    /// <summary>The program's own file where no name is written over a placeholder of it; else a copy in a directory of this
    /// process's, with the files the test declares at their places beside it (its library).</summary>
    private static string PathOf(string source, string sourceFormat, IReadOnlyList<string> files) =>
        s_staged.GetOrAdd(source, _ => new(() =>
        {
            string original = Path.Combine(SuiteManifest.Root, source);
            byte[] bytes = Bytes(source, sourceFormat);
            if (bytes.AsSpan().SequenceEqual(File.ReadAllBytes(original)))
                return original;
            string directory = ScratchDirectory.Create("suite-source-");
            foreach (string declared in files)
            {
                string to = Path.Combine(directory, Path.GetRelativePath(Path.GetDirectoryName(source)!, declared));
                Directory.CreateDirectory(Path.GetDirectoryName(to)!);
                File.Copy(Path.Combine(SuiteManifest.Root, declared), to);
            }
            string staged = Path.Combine(directory, Path.GetFileName(source));
            File.WriteAllBytes(staged, bytes);
            return staged;
        })).Value;
}
