// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE repo-root locator for every test project — one rule, one place.
/// </summary>
/// <remarks>
/// <para>
/// Before this type there were SIXTEEN private <c>RepoRoot()</c> walkers across five test projects, answering the
/// same question with FIVE different sentinels: <c>WiseOwl.Cobol.sln</c>, <c>tests/version-matrix</c>,
/// <c>tests/nist</c>, <c>src/WiseOwl.Cobol.Compiler</c> and <c>PROMPT.md</c>. Every one of those is a PROXY for "the
/// repo root", and each proxy is a separate way for the answer to drift: move or rename any one of them and only
/// the tests keyed on that proxy break, silently and locally. That is the duplication anti-pattern the DA wave
/// recorded as <c>feedback_one_rule_one_place</c> — a single construct failing usually means one rule was written
/// down in more than one place, and the extraction IS the fix.
/// </para>
/// <para>
/// This file is not owned by any one test project: <c>tests/Directory.Build.props</c> links it into every project
/// under <c>tests/</c>, so a NEW test project gets <see cref="Root"/> with no wiring at all.
/// <c>TestRepoDriftTests</c> keeps it collapsed — it fails if any test source grows a private walker again.
/// </para>
/// </remarks>
internal static class TestRepo
{
    /// <summary>
    /// The repository root, located once per test assembly.
    /// </summary>
    /// <remarks>
    /// The marker is <c>WiseOwl.Cobol.sln</c> — the one file that genuinely defines the root rather than merely
    /// living at it — CORROBORATED by the co-presence of <c>src/</c> and <c>tests/</c>. The corroboration is not
    /// ceremony: a lone <c>.sln</c> can be copied anywhere (a build drop, a packaging staging directory), and a
    /// walker that accepted it would resolve to a tree with no sources in it, then fail with a file-not-found
    /// raised far away from the cause.
    /// </remarks>
    public static string Root { get; } = Locate();

    /// <summary>An absolute path under the repo root, from root-relative segments.</summary>
    public static string At(params string[] segments) => Path.Combine([Root, .. segments]);

    /// <summary>The absolute path of <paramref name="repoRelative"/>, a <c>/</c>-separated path a test COMPUTED (a
    /// tracked file a <c>TreeScope</c> listed, an entry of its own array), DECLARED to lie under
    /// <paramref name="directory"/>, a literal ending in <c>/</c>. The BUILD TARGETS audit (<c>scripts/buildgraph.py</c>)
    /// reads that directory as what the call reads, and this throws when the path lies anywhere else, so the
    /// declaration the audit judges cannot drift from what the test opens (kb/Work PB5230).</summary>
    public static string Within(string directory, string repoRelative) =>
        directory.EndsWith('/') && repoRelative.StartsWith(directory, StringComparison.Ordinal)
            && !repoRelative.Split('/').Contains("..")
            ? At(repoRelative.Split('/'))
            : throw new ArgumentException(
                $"'{repoRelative}' does not lie under '{directory}', the directory the call declares it reads",
                nameof(repoRelative));

    /// <summary><c>src/</c> — the product projects and the build's own Roslyn components.</summary>
    public static string Src(params string[] segments) => At(["src", .. segments]);

    /// <summary>⛔ THE REPORT SECTION'S BINDER, AS SOURCES (DESIGN-architecture-review.md §8.3 (12)): its driver,
    /// <c>Binding/ReportSectionBinder.cs</c>, first, then every file of its parts' folder, <c>Binding/ReportSection/</c>, in
    /// ordinal order, as absolute paths. A test that reads the report section reads it here, so a step of the decomposition that
    /// moves a member into a part edits a test only where it names a member or a type, never to follow a path.</summary>
    public static IReadOnlyList<string> ReportSectionSources() =>
    [
        Src("WiseOwl.Cobol.Compiler", "Binding", "ReportSectionBinder.cs"),
        .. Directory.GetFiles(Src("WiseOwl.Cobol.Compiler", "Binding", "ReportSection"), "*.cs").Order(StringComparer.Ordinal),
    ];

    /// <summary>The text of <see cref="ReportSectionSources"/>, the files joined by a line break in that order: what a test that
    /// asks whether the report section's binder says something reads.</summary>
    public static string ReportSectionText() => string.Join("\n", ReportSectionSources().Select(File.ReadAllText));

    /// <summary>
    /// The build configuration (<c>Debug</c> | <c>Release</c>) and target framework this test assembly was
    /// built for, read from its own output path.
    /// </summary>
    /// <remarks>
    /// A test that drives a SIBLING project's binary — the <c>cobol</c> driver, say — must run the binary
    /// built in the SAME configuration, or a Release CI leg silently tests a stale Debug build. Hard-coding
    /// "Debug" is the bug; re-deriving the answer per test file is the duplication <see cref="TestRepo"/>
    /// exists to prevent, and <c>TestRepoDriftTests</c> fails any test source that climbs from
    /// <c>AppContext.BaseDirectory</c> on its own. So the derivation lives HERE, once.
    /// </remarks>
    public static string Configuration { get; } = new DirectoryInfo(AppContext.BaseDirectory).Parent!.Name;

    /// <inheritdoc cref="Configuration"/>
    public static string TargetFramework { get; } = new DirectoryInfo(AppContext.BaseDirectory).Name;

    /// <summary>A path inside a <c>src/</c> project's build output for THIS configuration and framework —
    /// <c>SrcBin("WiseOwl.Cobol.Cli", "cobol.exe")</c>.</summary>
    public static string SrcBin(string project, params string[] segments) =>
        Src([project, "bin", Configuration, TargetFramework, .. segments]);

    /// <summary>The built <c>cobol</c> command (the CLI's application host, <c>cobol.exe</c> on Windows) of THIS
    /// configuration and framework: the one place a test that drives the command as a process finds it (a path no test spells for itself). A test project that runs it references
    /// <c>WiseOwl.Cobol.Cli</c>, so building the test builds the command; the caller asserts it exists.</summary>
    public static string CobolCommand { get; } = SrcBin("WiseOwl.Cobol.Cli", OperatingSystem.IsWindows() ? "cobol.exe" : "cobol");

    /// <summary><c>tests/</c> — the corpora, the goldens and the test projects.</summary>
    public static string Tests(params string[] segments) => At(["tests", .. segments]);

    /// <summary><c>docs/</c> — the plan, the design SSOTs and the published references.</summary>
    public static string Docs(params string[] segments) => At(["docs", .. segments]);

    /// <summary><c>scripts/</c> — the generators and gates.</summary>
    public static string Scripts(params string[] segments) => At(["scripts", .. segments]);

    /// <summary><c>specs/</c> — the public ISO transcription (<c>ISO_COBOL_2023.md</c>).</summary>
    public static string Specs(params string[] segments) => At(["specs", .. segments]);

    /// <summary><c>tests/version-matrix/</c> — constructs, reserved words, the traceability inventory.</summary>
    public static string VersionMatrix(params string[] segments) => Tests(["version-matrix", .. segments]);

    /// <summary>The directory of the version-matrix construct catalogue: one JSON file per construct,
    /// <c>tests/version-matrix/constructs/&lt;id&gt;.json</c> (kb/Work PB5110; scripts/spec/construct_store.py).</summary>
    public static string ConstructsDir => VersionMatrix("constructs");

    /// <summary>Every construct of the catalogue, one row per file in ordinal file-name order (the order
    /// <c>scripts/gen-constructs.ps1</c> and <c>construct_store.py</c> read). The one reader: a test that wants the
    /// catalogue asks here, never a path.</summary>
    public static IReadOnlyList<System.Text.Json.JsonElement> ConstructRows() => s_constructRows.Value;

    private static readonly Lazy<IReadOnlyList<System.Text.Json.JsonElement>> s_constructRows = new(() =>
    {
        var files = Directory.GetFiles(ConstructsDir, "*.json");
        Array.Sort(files, (a, b) => string.CompareOrdinal(Path.GetFileName(a), Path.GetFileName(b)));
        var rows = new List<System.Text.Json.JsonElement>(files.Length);
        foreach (string file in files)
        {
            using var doc = System.Text.Json.JsonDocument.Parse(File.ReadAllText(file));
            rows.Add(doc.RootElement.Clone());
        }
        return rows;
    });

    /// <summary><c>tests/nist/</c> — the NIST CCVS corpus, its manifest and its goldens.</summary>
    public static string Nist(params string[] segments) => Tests(["nist", .. segments]);

    /// <summary><c>conformance-suite/</c> — the conformance suite (docs/rearchitecture/DESIGN-conformance-suite.md):
    /// its two trees of tests, the generator and the harness.</summary>
    public static string Suite(params string[] segments) => At(["conformance-suite", .. segments]);

    /// <summary>The program of the conformance-suite test <paramref name="id"/>, wherever its case file files it
    /// (<c>conformance-suite/cases/&lt;clause&gt;/&lt;file&gt;.cob</c> or <c>wiseowl/cases/…</c>; a case file holds
    /// several tests, DESIGN-conformance-suite.md §3): the test as a case file of its own (the file block, the test's block and its program), written once to a directory of its own under
    /// the system's temporary directory with the files its block declares, as the generator writes a test that runs
    /// alone. An id is unique across both trees and names no clause, so a test that moves to another clause or file keeps
    /// every reader that names it. An unknown id throws.</summary>
    public static string SuiteCase(string id) =>
        s_suiteCases.Value.TryGetValue(id, out SuiteCaseSource? source)
            ? source.Materialize()
            : throw new FileNotFoundException($"no conformance-suite test is named {id}", id);

    /// <summary>The case file of the conformance-suite test <paramref name="id"/>.</summary>
    public static string SuiteCaseFile(string id) =>
        s_suiteCases.Value.TryGetValue(id, out SuiteCaseSource? source)
            ? source.File
            : throw new FileNotFoundException($"no conformance-suite test is named {id}", id);

    private static readonly Lazy<IReadOnlyDictionary<string, SuiteCaseSource>> s_suiteCases = new(() =>
    {
        var found = new Dictionary<string, SuiteCaseSource>(StringComparer.Ordinal);
        foreach (string file in new[] { Suite("cases"), Suite("wiseowl", "cases") }
                     .Where(Directory.Exists)
                     .SelectMany(tree => Directory.EnumerateDirectories(tree))
                     .SelectMany(folder => Directory.EnumerateFiles(folder, "*.cob"))
                     .Order(StringComparer.Ordinal))
        {
            foreach (SuiteCaseSource source in SuiteCaseSource.Of(file))
            {
                found[source.Id] = source;
            }
        }

        return found;
    });

    /// <summary>One test of a case file: its id, its program text (the lines after its block, to the next test's block)
    /// and the files its block declares.</summary>
    private sealed class SuiteCaseSource
    {
        private readonly string _text;
        private readonly string[] _declared;
        private string? _path;

        private SuiteCaseSource(string id, string file, string text, string[] declared)
        {
            Id = id;
            File = file;
            _text = text;
            _declared = declared;
        }

        public string Id { get; }

        public string File { get; }

        public static IEnumerable<SuiteCaseSource> Of(string file)
        {
            string[] lines = System.IO.File.ReadAllText(file).Split('\n');
            int n = 0;
            int first = Array.FindIndex(lines, l => IsBlockOpen(l, "test"));
            if (first < 0)
            {
                yield break;
            }

            while (n < lines.Length)
            {
                if (!IsBlockOpen(lines[n], "test"))
                {
                    n++;
                    continue;
                }

                int open = n++;
                string id = "";
                var block = new List<string>();
                while (n < lines.Length && !IsBlockClose(lines[n]))
                {
                    block.Add(lines[n++]);
                }

                n++;
                int end = n;
                while (end < lines.Length && !IsBlockOpen(lines[end], "test"))
                {
                    end++;
                }

                string fields = string.Join(' ', block.Select(l => l.TrimStart().StartsWith("*>", StringComparison.Ordinal)
                    ? l.TrimStart()[2..].Trim() : l.Trim()));
                var idMatch = System.Text.RegularExpressions.Regex.Match(fields, @"(?:^|\s)id:\s*(\S+)");
                if (idMatch.Success)
                {
                    id = idMatch.Groups[1].Value;
                }

                var filesMatch = System.Text.RegularExpressions.Regex.Match(fields, @"files:\s*\[([^\]]*)\]");
                string[] declared = filesMatch.Success
                    ? filesMatch.Groups[1].Value.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
                    : [];
                // The text a test is read as: the file block and the test's own block, then its program (a case file of one test).
                yield return new SuiteCaseSource(id, file, string.Join('\n', [.. lines[..first], .. lines[open..end]]), declared);
            }
        }

        public string Materialize()
        {
            if (_path is not null)
            {
                return _path;
            }

            string directory = Path.Combine(Path.GetTempPath(), "wiseowl-suite-cases", Convert.ToHexString(
                System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(File)))[..12]);
            Directory.CreateDirectory(directory);
            string path = Path.Combine(directory, Id + ".cob");
            Place(path, temporary => System.IO.File.WriteAllText(temporary, _text));
            foreach (string name in _declared)
            {
                string target = Path.Combine(directory, name);
                Directory.CreateDirectory(Path.GetDirectoryName(target)!);
                string from = Path.Combine(Path.GetDirectoryName(File)!, name);
                Place(target, temporary => System.IO.File.Copy(from, temporary, overwrite: true));
            }

            return _path = path;
        }

        /// <summary>Writes <paramref name="path"/> through a file of its own that is then moved over it, so a test host that
        /// materializes the same test at the same time (another test project of the gate) never reads a half-written file.</summary>
        private static void Place(string path, Action<string> write)
        {
            string temporary = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
            write(temporary);
            System.IO.File.Move(temporary, path, overwrite: true);
        }

        private static bool IsBlockOpen(string line, string kind)
        {
            string t = line.TrimStart();
            return t.StartsWith("*>--- " + kind, StringComparison.Ordinal) && t.TrimEnd().Length == ("*>--- " + kind).Length;
        }

        private static bool IsBlockClose(string line) => line.TrimEnd() is { } t && t.TrimStart() == "*>---";
    }

    private static string Locate()
    {
        for (var d = new DirectoryInfo(AppContext.BaseDirectory); d is not null; d = d.Parent)
        {
            if (File.Exists(Path.Combine(d.FullName, "WiseOwl.Cobol.sln"))
                && Directory.Exists(Path.Combine(d.FullName, "src"))
                && Directory.Exists(Path.Combine(d.FullName, "tests")))
            {
                return d.FullName;
            }
        }

        throw new InvalidOperationException(
            $"repo root not found above '{AppContext.BaseDirectory}' — looked for a directory holding "
            + "WiseOwl.Cobol.sln alongside src/ and tests/.");
    }
}
