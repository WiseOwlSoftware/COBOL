// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.Json;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>The files of a program of the suite, accepted or refused, as a runner stages them (<see cref="SuiteSource"/>).</summary>
internal interface ISuiteProgram
{
    /// <summary>The test's id: the base name its source is staged under.</summary>
    string Id { get; }

    /// <summary>Its program, relative to the suite root.</summary>
    string Source { get; }

    /// <summary>The reference format its text begins in, <c>fixed</c> or <c>free</c>.</summary>
    string SourceFormat { get; }

    /// <summary>The files it declares, relative to the suite root.</summary>
    IReadOnlyList<string> Files { get; }

    /// <summary>Each declared file that holds a placeholder (design §3.3), and how it is read: <c>fixed</c>, <c>free</c> or <c>data</c>;
    /// null when none does.</summary>
    IReadOnlyDictionary<string, string>? PlaceholdersIn { get; }
}

/// <summary>One test of the conformance suite at one edition, as the generator's manifest states it
/// (<c>conformance-suite/harness/generate.py#entry_for</c>; DESIGN-conformance-suite.md §4, §5).</summary>
/// <param name="Id">The test's id: its file's base name.</param>
/// <param name="Clause">The clause folder it is filed under.</param>
/// <param name="Source">Its program, relative to the suite root.</param>
/// <param name="SourceFormat"><c>fixed</c> or <c>free</c>.</param>
/// <param name="Files">The files it declares (copybooks, data files), relative to the suite root.</param>
/// <param name="Requires">The Annex A.4 modules and A.3 elements it needs.</param>
/// <param name="Words">Its words that are none of the standard's at this edition (what a profile's extra reserved
/// words are checked against, ISO §2023:4.2.10).</param>
/// <param name="Expect"><c>accept</c> or <c>flag</c>.</param>
/// <param name="ImplementorDefined">An accepted test's Annex A.1 items whose value its output depends on.</param>
/// <param name="ExpectedOutput">An accepted test's expected output per A.1 value key (<c>""</c> when it has none).</param>
/// <param name="Lines">The lines of the program the test marks: a flagged test's, and those of the control of a
/// <c>directive</c> test; empty for a test that marks none.</param>
/// <param name="Control">A flagged test's control, the accepted twin without what is flagged; an accepted test has one when it is flagged
/// too (the kinds <c>directive</c>, <c>repository</c>, <c>obsolete</c> and <c>archaic</c>, design §3.2), and null otherwise.</param>
/// <param name="InSuite">Whether the per-edition suites carry it (the rest are Wise Owl's own tests).</param>
/// <param name="Options">A Wise Owl test's Wise Owl compile options (<c>conformance-suite/wiseowl/options/</c>), by
/// option: <c>sign-encoding</c>, <c>numeric-display</c>, <c>compat</c>, <c>permissive</c>, <c>flag-extensions</c>, <c>repository-update</c>, <c>repository-check</c>, <c>repository-definitions</c>, <c>listing</c>; for a portable test of several
/// compilations, what its own one asks of the external repository; empty for every other test.</param>
/// <param name="Build">The compilation steps of a multi-unit test in order: a Wise Owl test's <c>build</c> (its own source among them, where
/// the header puts it) or a portable test's <c>compilations</c> (its own source last, design §3.1); null for a test that is one compilation
/// (DESIGN-external-repository §17.1).</param>
/// <param name="Servers">A Wise Owl test's message servers in the header's order: the run units the runner starts, each serving its name, before
/// the test runs (DESIGN-message-control.md §0 Q9); null for a test that starts none.</param>
/// <param name="Stdin">An accepted test's declared standard input (the header's <c>stdin</c>, design §3.1): the file the program's run is
/// fed, relative to the suite root; null for a test whose input is closed (end of file).</param>
/// <param name="OutputFile">An accepted test's declared output file (the header's <c>output-file</c>, design §3.1), judged after the
/// process ends; null for a test that declares none.</param>
/// <param name="Warns">The code or text of the WARNING Wise Owl reports on this program at this edition, where it compiles it
/// (<c>wiseowl/diagnostics/</c>'s <c>warn-at</c>); null where it reports none to pin.</param>
/// <param name="Nonstandard">The nonstandard uses the program has on purpose at this edition, by the names the compiler's registers give them
/// (<c>wiseowl/nonstandard/</c>); null for a program of the standard alone.</param>
/// <param name="Environment">An accepted Wise Owl test's environment (the header's <c>environment</c>, design §3.1): each runtime variable and its value, set in the
/// program's process, and in that test's alone, before its run; null for a test that sets none.</param>
/// <param name="Failure">The recorded failure of Wise Owl on this test at this edition (<c>conformance-suite/measurements/wiseowl/</c>, the manifest's
/// <c>recorded-failure</c>, DESIGN-conformance-suite.md §5); null for a test Wise Owl passes. A runner judges the test as an expected failure of
/// that kind, and a test that binds every accepted program leaves out one whose <see cref="RecordedFailure.Translates"/> is false.</param>
/// <param name="Comparison">How the output of an accepted test is compared with its expected output (the manifest's <c>comparison</c>).</param>
/// <param name="Termination">How the run unit of an accepted test is to tell the operating system it ended (the header's
/// <c>termination</c>, design §3.2): <c>normal</c> or <c>error</c>; null for a test that says nothing of it, whose exit status is not
/// judged.</param>
/// <param name="PlaceholdersIn">See <see cref="ISuiteProgram.PlaceholdersIn"/>.</param>
/// <param name="LibraryLines">The lines of the site a test marks that stand in a library text, by the text's place beside the test (design §3.2):
/// the marked lines, and those of a COPY statement that brings a marked text in; null when the site is in the program alone.</param>
/// <param name="Unclosed">Whether a flagged test's violation is a construct that is never closed, which a compiler may report at any later line
/// of its text (design §3.2).</param>
/// <param name="DefaultLocales">The placeholders of the locales that are to be the <c>user</c> default and the <c>system</c> default of the
/// test's run (the header's <c>default-locales</c>, design §3.1); null for a test that does not ask.</param>
/// <param name="Flag">The kind of a flagged test's flag (design §3.2); null for a test that is not flagged.</param>
internal sealed record SuiteTest(
    string Id, string Clause, string Source, string SourceFormat, IReadOnlyList<string> Files,
    IReadOnlyList<string> Requires, IReadOnlyList<string> Words, string Expect, IReadOnlyList<int> ImplementorDefined,
    IReadOnlyDictionary<string, string> ExpectedOutput, IReadOnlyList<int> Lines, string? Control, bool InSuite,
    IReadOnlyDictionary<string, string> Options, IReadOnlyList<SuiteBuildStep>? Build, IReadOnlyList<SuiteServer>? Servers,
    string? Stdin = null, SuiteOutputFile? OutputFile = null, string? Warns = null,
    IReadOnlyDictionary<string, string>? Environment = null, RecordedFailure? Failure = null,
    OutputComparison Comparison = OutputComparison.Exact, string? Termination = null,
    IReadOnlyDictionary<string, string>? PlaceholdersIn = null, IReadOnlyDictionary<string, IReadOnlyList<int>>? LibraryLines = null,
    bool Unclosed = false, IReadOnlyDictionary<string, string>? DefaultLocales = null, string? Flag = null,
    IReadOnlyList<string>? Nonstandard = null) : ISuiteProgram
{
    /// <summary>The site the test marks (design §3.2), as <c>run.py</c>'s <c>site_of</c>: each line with its file, <c>""</c> for the test's source.</summary>
    internal IEnumerable<(string File, int Line)> Site =>
        Lines.Select(l => ("", l)).Concat((LibraryLines ?? new Dictionary<string, IReadOnlyList<int>>()).SelectMany(f => f.Value.Select(l => (f.Key, l))));

    /// <summary>The operation that shows a flagged test's flag, as <c>run.py</c>'s <c>mechanism</c>.</summary>
    internal string Mechanism => Expect == "flag" ? "flag" : Flag is "obsolete" or "archaic" ? "elements" : "compile";

    /// <summary>Whether Wise Owl translates this test's source: false only for a recorded failure in the translation. The population of every
    /// test that binds the accepted programs is the tests for which this holds.</summary>
    internal bool Translates => Failure?.Translates ?? true;
}

/// <summary>How a runner compares an accepted test's output with the expected one: the manifest's <c>comparison</c>, which
/// <c>conformance-suite/harness/requires.py#comparison</c> decides (DESIGN-conformance-suite.md §3.3).</summary>
internal enum OutputComparison
{
    /// <summary><c>exact</c>: the two normalized texts are equal.</summary>
    Exact,

    /// <summary><c>result-lines</c>: each line of the expected output is a whole run of printed characters between two controls
    /// of the terminal, in the order of the file.</summary>
    ResultLines,
}

/// <summary>A test's declared output file (<c>conformance-suite/harness/generate.py#entry_for</c>, the manifest's
/// <c>output-file</c>).</summary>
/// <param name="Name">The file the program leaves in its run directory.</param>
/// <param name="Expected">The file holding what it must contain, relative to the suite root.</param>
internal sealed record SuiteOutputFile(string Name, string Expected);

/// <summary>One compilation step of a multi-unit test (<c>conformance-suite/harness/generate.py#entry_for</c>, the manifest's
/// <c>build</c> or <c>compilations</c>).</summary>
/// <param name="File">The declared unit this step compiles, relative to the suite root; null for the step that compiles the
/// test's own source.</param>
/// <param name="Output">The output's base name (the assembly's file name without <c>.dll</c>); null for the test's own
/// source, whose output is the test's id.</param>
/// <param name="Options">The step's Wise Owl compile options (<c>wiseowl/options/</c>, keyed <c>&lt;id&gt;/&lt;file&gt;</c>), or what a
/// step of <c>compilations</c> asks of the two mechanisms of the external repository (§2023:8.13), as the adapter's <c>repository</c>
/// names them for the <c>cobol</c> command.</param>
internal sealed record SuiteBuildStep(string? File, string? Output, IReadOnlyDictionary<string, string> Options);

/// <summary>One message server of a test (<c>conformance-suite/harness/generate.py#entry_for</c>, the manifest's <c>servers</c>): a declared unit whose main
/// program the runner starts as a concurrent run unit serving <paramref name="Name"/>.</summary>
/// <param name="Name">The server name as the header writes it (compared as a server name is: trailing spaces removed, without regard to case).</param>
/// <param name="File">The declared unit, relative to the suite root.</param>
/// <param name="Output">The assembly's base name, the file's stem.</param>
/// <param name="Options">The unit's Wise Owl compile options (<c>wiseowl/options/</c>, keyed <c>&lt;id&gt;/&lt;file&gt;</c>).</param>
internal sealed record SuiteServer(string Name, string File, string Output, IReadOnlyDictionary<string, string> Options);

/// <summary>One of Wise Owl COBOL's refusals (<c>conformance-suite/wiseowl/diagnostics/</c>, carried into the
/// wiseowl manifest): the editions at which Wise Owl refuses the program, and the code or message substring it
/// reports. An entry that only warns is no refusal: the generator carries it as <see cref="SuiteTest.Warns"/> on the
/// test's own entry. <c>Build</c> is that of the test (<see cref="SuiteTest.Build"/>): what is refused is its own source, after the units
/// before it are compiled. <c>Beside</c> is the code or text of a WARNING the refusal comes with, one the compiler reports on no
/// source it accepts; null when the entry states none.</summary>
internal sealed record SuiteRefusal(
    string Id, string Source, string SourceFormat, IReadOnlyList<string> Files, IReadOnlyList<string> RefuseAt,
    string Expect, IReadOnlyDictionary<string, string> Options, IReadOnlyList<SuiteBuildStep>? Build = null,
    IReadOnlyDictionary<string, string>? PlaceholdersIn = null, string? Beside = null) : ISuiteProgram;

/// <summary>
/// ⛔ THE CONFORMANCE SUITE'S <c>wiseowl</c> MANIFEST, AS EVERY TEST PROJECT READS IT (DESIGN-conformance-suite.md §4,
/// §5): every test of both trees at each edition it names, and Wise Owl's refusals. The generator
/// is the ONE reader of the test headers (§10), so no test reads a header (which edition a test is accepted at, which
/// refusals a program carries) any other way.
/// <para><b>Whose generation.</b> The host generates the suite from the tree it runs, once per test process, by
/// <c>conformance-suite/harness/generate.py --out</c> into a directory of the process's own. A refused tree throws, with the
/// generator's refusals; a missing interpreter is a loud failure, never a skip (<see cref="PythonInstrument"/>).</para>
/// </summary>
internal static class SuiteManifest
{
    /// <summary><c>conformance-suite/</c>: the suite root every manifest path is relative to.</summary>
    internal static string Root { get; } = TestRepo.Suite();

    /// <summary>The generator, the one reader of the test headers: the program of the <c>conformance-suite</c> target.</summary>
    internal static string Generator { get; } = TestRepo.Suite("harness", "generate.py");


    private static readonly Lazy<string> s_generated =
        new(GenerateOnce, LazyThreadSafetyMode.ExecutionAndPublication);

    private static readonly Lazy<WiseOwlManifest> s_manifest =
        new(() => WiseOwlManifest.Parse(File.ReadAllText(Path.Combine(Generated, "wiseowl", "manifest.json"))),
            LazyThreadSafetyMode.ExecutionAndPublication);

    /// <summary>The generator's output for this test process: <c>wiseowl/manifest.json</c> and the per-edition suites
    /// (<c>&lt;edition&gt;/manifest.json</c>) that <c>run.py</c> runs, generated once and kept until the test host
    /// ends, which removes it (<see cref="ScratchDirectory"/>). Every test that reads the manifest or runs
    /// <c>run.py</c> over the suites, whatever its partition, shares the one generation (over a minute) instead of making
    /// its own.</summary>
    internal static string Generated => s_generated.Value;

    /// <summary>The wiseowl manifest: every test of both trees at each edition it names, and the refusals.</summary>
    internal static WiseOwlManifest Manifest => s_manifest.Value;

    /// <summary>The generator run once into a directory of this host's own; throws, with the generator's own output,
    /// when it refuses the tree.</summary>
    private static string GenerateOnce()
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Suite_");
        int tests = Directory.EnumerateFiles(Root, "*.cob", SearchOption.AllDirectories).Count();
        ProcessObservation r = PythonInstrument.Run(ObservationBudget.ForSources(tests, "generate.py over the suite's tests"),
            Generator, "--out", dir);
        if (r.ExitCode != 0)
            throw new InvalidOperationException(
                $"conformance-suite/harness/generate.py refused the suite (exit {r.ExitCode}), so no manifest exists "
                + $"to run:\n{r.Stdout}\n{r.Stderr}");
        return dir;
    }

    /// <summary>The theory rows of the suite's tests: <c>(edition, id)</c> for every test at every edition the
    /// wiseowl manifest names it. No sentinel row: a manifest that holds no test is a red, never a pass over
    /// nothing.</summary>
    internal static IEnumerable<object[]> Tests() =>
        Manifest.Editions.SelectMany(e => e.Value.Keys.Order(StringComparer.Ordinal).Select(id => new object[] { e.Key, id }));

    /// <summary>The theory rows of the refusals: <c>(id, edition)</c> for every edition each refusal names.</summary>
    internal static IEnumerable<object[]> Refusals() =>
        Manifest.Refusals.Values.OrderBy(r => r.Id, StringComparer.Ordinal)
            .SelectMany(r => r.RefuseAt.Select(e => new object[] { r.Id, e }));

}

/// <summary>The generator's <c>suites/wiseowl/manifest.json</c>: edition → id → test, and id → refusal.</summary>
internal sealed record WiseOwlManifest(
    IReadOnlyDictionary<string, IReadOnlyDictionary<string, SuiteTest>> Editions,
    IReadOnlyDictionary<string, SuiteRefusal> Refusals)
{
    /// <summary>Read the manifest's JSON. A field the generator always writes is read with
    /// <see cref="JsonElement.GetProperty(string)"/>, so a manifest of another shape throws rather than run a test
    /// with a default in its place.</summary>
    internal static WiseOwlManifest Parse(string json)
    {
        using var doc = JsonDocument.Parse(json);
        var editions = new Dictionary<string, IReadOnlyDictionary<string, SuiteTest>>(StringComparer.Ordinal);
        foreach (JsonProperty edition in doc.RootElement.GetProperty("editions").EnumerateObject())
        {
            var tests = new Dictionary<string, SuiteTest>(StringComparer.Ordinal);
            foreach (JsonElement t in edition.Value.EnumerateArray())
            {
                var test = Test(t);
                if (!tests.TryAdd(test.Id, test))
                    throw new InvalidOperationException($"the wiseowl manifest names {test.Id} twice at {edition.Name}");
            }
            editions[edition.Name] = tests;
        }

        var refusals = new Dictionary<string, SuiteRefusal>(StringComparer.Ordinal);
        foreach (JsonProperty r in doc.RootElement.GetProperty("diagnostics").EnumerateObject())
        {
            IReadOnlyList<SuiteBuildStep>? compilations = Compilations(r.Value);
            refusals[r.Name] = new SuiteRefusal(r.Name, r.Value.GetProperty("source").GetString()!,
                r.Value.GetProperty("source-format").GetString()!, Strings(r.Value.GetProperty("files")),
                Strings(r.Value.GetProperty("refuse-at")), r.Value.GetProperty("expect").GetString()!,
                compilations?[^1].Options ?? Map(r.Value.GetProperty("options")), Build(r.Value) ?? compilations, PlaceholdersIn(r.Value),
                r.Value.TryGetProperty("beside", out JsonElement beside) ? beside.GetString() : null);
        }
        return new WiseOwlManifest(editions, refusals);
    }

    private static SuiteTest Test(JsonElement t)
    {
        string expect = t.GetProperty("expect").GetString()!;
        bool accepted = expect switch
        {
            "accept" => true,
            "flag" => false,
            _ => throw new InvalidOperationException($"the wiseowl manifest's expect '{expect}' is neither accept nor flag"),
        };
        IReadOnlyList<SuiteBuildStep>? compilations = Compilations(t);
        return new SuiteTest(
            t.GetProperty("id").GetString()!, t.GetProperty("clause").GetString()!, t.GetProperty("source").GetString()!,
            t.GetProperty("source-format").GetString()!, Strings(t.GetProperty("files")), Strings(t.GetProperty("requires")),
            Strings(t.GetProperty("words")), expect,
            accepted ? [.. t.GetProperty("implementor-defined").EnumerateArray().Select(i => i.GetInt32())] : [],
            accepted
                ? t.GetProperty("expected-output").EnumerateObject().ToDictionary(o => o.Name, o => o.Value.GetString()!, StringComparer.Ordinal)
                : new Dictionary<string, string>(StringComparer.Ordinal),
            t.TryGetProperty("lines", out JsonElement lines) ? [.. lines.EnumerateArray().Select(l => l.GetInt32())] : [],
            accepted && !t.TryGetProperty("control", out _) ? null : t.GetProperty("control").GetString()!,
            t.GetProperty("in-suite").GetBoolean(), compilations?[^1].Options ?? Map(t.GetProperty("options")),
            Build(t) ?? compilations,
            t.TryGetProperty("servers", out JsonElement servers) ? [.. servers.EnumerateArray().Select(Server)] : null,
            t.TryGetProperty("stdin", out JsonElement stdin) ? stdin.GetString()! : null,
            t.TryGetProperty("output-file", out JsonElement outputFile)
                ? new SuiteOutputFile(outputFile.GetProperty("name").GetString()!, outputFile.GetProperty("expected").GetString()!)
                : null,
            t.TryGetProperty("warns", out JsonElement warns) ? warns.GetString()! : null,
            t.TryGetProperty("environment", out JsonElement environment) ? Map(environment) : null,
            t.TryGetProperty("recorded-failure", out JsonElement failure) ? RecordedFailure.Parse(failure) : null,
            accepted ? Comparison(t.GetProperty("comparison").GetString()!) : OutputComparison.Exact,
            t.TryGetProperty("termination", out JsonElement termination) ? termination.GetString()! : null,
            PlaceholdersIn(t),
            t.TryGetProperty("library-lines", out JsonElement library)
                ? library.EnumerateObject().ToDictionary(f => f.Name, f => (IReadOnlyList<int>)[.. f.Value.EnumerateArray().Select(l => l.GetInt32())], StringComparer.Ordinal)
                : null,
            t.TryGetProperty("unclosed", out JsonElement unclosed) && unclosed.GetBoolean(),
            t.TryGetProperty("default-locales", out JsonElement locales) ? Map(locales) : null,
            Nonstandard: t.TryGetProperty("nonstandard", out JsonElement nonstandard) ? Strings(nonstandard) : null);
    }

    private static IReadOnlyDictionary<string, string>? PlaceholdersIn(JsonElement test) =>
        test.TryGetProperty("placeholders-in", out JsonElement held) ? Map(held) : null;

    private static OutputComparison Comparison(string value) => value switch
    {
        "exact" => OutputComparison.Exact,
        "result-lines" => OutputComparison.ResultLines,
        _ => throw new InvalidOperationException($"the manifest's comparison '{value}' is neither exact nor result-lines"),
    };

    private static SuiteServer Server(JsonElement server) => new(
        server.GetProperty("name").GetString()!, server.GetProperty("file").GetString()!, server.GetProperty("output").GetString()!,
        Map(server.GetProperty("options")));

    private static SuiteBuildStep Step(JsonElement step) => new(
        step.GetProperty("file").GetString(), step.GetProperty("output").GetString(), Map(step.GetProperty("options")));

    /// <summary>The <c>build</c> of a Wise Owl test's entry, or null for one without.</summary>
    private static IReadOnlyList<SuiteBuildStep>? Build(JsonElement test) =>
        test.TryGetProperty("build", out JsonElement build) ? [.. build.EnumerateArray().Select(Step)] : null;

    /// <summary>The steps of a portable test's <c>compilations</c>, its own source last, or null for a test that is one compilation.</summary>
    private static IReadOnlyList<SuiteBuildStep>? Compilations(JsonElement test) =>
        test.TryGetProperty("compilations", out JsonElement several) ? [.. several.EnumerateArray().Select(Compilation)] : null;

    /// <summary>A step of a portable test's <c>compilations</c>: its output has the base name of its file, as <c>run.py</c> names it.</summary>
    private static SuiteBuildStep Compilation(JsonElement step)
    {
        string? file = step.GetProperty("file").GetString();
        string Asked(string mechanism) => step.GetProperty(mechanism).GetBoolean() ? "on" : "off";
        return new(file, file is null ? null : Path.GetFileNameWithoutExtension(file), new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["repository-update"] = Asked("update"),
            ["repository-check"] = Asked("check"),
        });
    }

    private static IReadOnlyDictionary<string, string> Map(JsonElement map) =>
        map.EnumerateObject().ToDictionary(o => o.Name, o => o.Value.GetString()!, StringComparer.Ordinal);

    private static IReadOnlyList<string> Strings(JsonElement array) => [.. array.EnumerateArray().Select(e => e.GetString()!)];
}
