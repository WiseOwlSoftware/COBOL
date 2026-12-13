// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// Keeps the child-process observer collapsed to ONE implementation across every test source (plan §11 A12;
/// DESIGN-test-build-ci.md §3.10): no test source runs a program under a private timeout, and every run of a compiled
/// program names its run directory. These sweeps read every C# source under <c>tests/</c>, so they run here (kb/Work
/// PB5230); the observer's own behaviour, proven rather than assumed, is Unit's <c>ProcessObservationDriftTests</c>.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ProcessObservationDriftTests
{
    /// <summary>The tell: a test source that both starts a process AND imposes its own bounded wait. Either
    /// half alone stays legal — a generator drift test that shells out to <c>pwsh</c> and waits is answering a
    /// different question than "what did the program under test print".</summary>
    private const string Launch = "Process.Start(";

    /// <summary>
    /// A BOUNDED wait is <c>WaitForExit(</c> with any argument; the argument-less <c>WaitForExit()</c> blocks
    /// until the child really exits and fabricates nothing, so it is not the defect.
    /// <para>⚠ The first draft of this test carried a hand-written list of numeric prefixes
    /// (<c>WaitForExit(1</c>, <c>WaitForExit(3</c>, …), which would have blessed <c>WaitForExit(45000)</c>
    /// silently — a hand-maintained list where a predicate belongs (CLAUDE.md rule 5). The regex IS the rule.</para>
    /// </summary>
    private static readonly System.Text.RegularExpressions.Regex BoundedWait =
        new(@"WaitForExit\s*\(\s*[^)\s]", System.Text.RegularExpressions.RegexOptions.Compiled);

    // The observer itself and this test (which must quote the needles). Each is named individually, so that a new exemption is
    // a deliberate edit here, not a silent inheritance.
    private static readonly string[] Exempt =
    [
        "ProcessObserver.cs", "ProcessObservationDriftTests.cs",
    ];

    /// <summary>The test sources this sweep reads: the COMMITTED C# under <c>tests/</c>, never a walk
    /// of the directory from the file system, which enters every running test host's <c>bin/</c> and <c>obj/</c>.</summary>
    private static readonly TreeScope TestSourceScope = new(Under: ["tests/"], Kinds: [".cs"]);

    private static IEnumerable<string> TestSources() =>
        TrackedTree.Files(TestSourceScope).Select(rel => TestRepo.At(rel.Split('/')))
            .Where(f => !Exempt.Contains(Path.GetFileName(f)));

    [Fact]
    public void NoTestSource_RunsAProgramUnderItsOwnTimeout()
    {
        var offenders = new List<string>();
        foreach (string file in TestSources())
        {
            string body = File.ReadAllText(file);
            if (!body.Contains(Launch, StringComparison.Ordinal)) continue;
            var wait = BoundedWait.Match(body);
            if (wait.Success)
                offenders.Add($"{Path.GetRelativePath(TestRepo.Root, file)}  ({Launch} … {wait.Value}…)");
        }

        Assert.True(offenders.Count == 0,
            $"{offenders.Count} test source(s) run a child process under a private timeout instead of "
            + $"WiseOwl.Cobol.Tests.Shared.ProcessObserver:{Environment.NewLine}"
            + string.Join(Environment.NewLine, offenders.Select(o => "    " + o))
            + $"{Environment.NewLine}A private timeout returns PARTIAL OUTPUT on expiry, which the caller then "
            + "compares against a golden — a contention timeout reported as a value mismatch (plan §11 A12). "
            + "Use ProcessObserver.ObserveOrThrow — see tests/_shared/ProcessObserver.cs.");
    }

    /// <summary>
    /// ⛔ THE ARM THAT KEEPS THE FIX TOTAL (CLAUDE.md rule 4's two-arm dispatch). The retry restores a directory only
    /// for a caller that NAMES it, so a test source that runs a compiled program (<c>new ProcessStartInfo("dotnet", …)</c>)
    /// and observes it without <c>runDirectory:</c> would leave the IX216A failure open for that one call site. Every
    /// <c>ObserveOrThrow</c> call in a file that launches <c>dotnet</c> names the run directory.
    /// </summary>
    [Fact]
    public void EveryRunOfACompiledProgram_NamesItsRunDirectory()
    {
        var offenders = new List<string>();
        foreach (string file in TestSources())
        {
            string body = File.ReadAllText(file);
            if (!RunsDotnet.IsMatch(body)) continue;
            foreach (System.Text.RegularExpressions.Match call in ObserveCall.Matches(body))
            {
                if (call.Value.Contains("runDirectory:", StringComparison.Ordinal)) continue;
                string? tool = ToolRun(body, call);
                if (tool is null)
                    offenders.Add($"{Path.GetRelativePath(TestRepo.Root, file)}:  {call.Value}");
                else if (tool.Length > 0)
                    offenders.Add($"{Path.GetRelativePath(TestRepo.Root, file)}:  {call.Value}  (marked as a tool run, but {tool})");
            }
        }
        Assert.True(offenders.Count == 0,
            "a compiled program is observed without naming its run directory, so a retry after a contention timeout runs "
            + "over the killed attempt's files and measures another input (kb/Work PB3388, IX216A):\n"
            + string.Join("\n", offenders));

        // The patterns catch the shapes they forbid and pass the one they require.
        Assert.Matches(RunsDotnet, "var psi = new ProcessStartInfo(\"dotnet\", $\"\\\"{dll}\\\"\") { WorkingDirectory = dir };");
        Assert.Matches(ObserveCall, "ProcessObserver.ObserveOrThrow(psi, stdin);");
        Assert.DoesNotContain("runDirectory:", ObserveCall.Match("ProcessObserver.ObserveOrThrow(psi, stdin);").Value, StringComparison.Ordinal);
        Assert.Contains("runDirectory:", ObserveCall.Match("ProcessObserver.ObserveOrThrow(psi, stdin, runDirectory: dir);").Value, StringComparison.Ordinal);
        // The tool mark is CHECKED, never taken on trust (kb/Work PB4950 round 10): the observed ProcessStartInfo's first argument must
        // be an SDK verb the source spells, not a compiled program's assembly.
        static string? Verdict(string source) => ToolRun(source, ObserveCall.Match(source));
        const string observed = "var run = ProcessObserver.ObserveOrThrow(psi);   " + ToolMark + " dotnet msbuild evaluating a project\n";
        Assert.Equal("", Verdict("var psi = new ProcessStartInfo(\"dotnet\") { WorkingDirectory = root };\n"
            + "foreach (string arg in (string[])[\"msbuild\", project, \"-nologo\"])\n    psi.ArgumentList.Add(arg);\n" + observed));
        Assert.Equal("", Verdict("var psi = new ProcessStartInfo(\"dotnet\");\npsi.ArgumentList.Add(\"build\");\n" + observed));
        Assert.Equal("", Verdict("var psi = new ProcessStartInfo(\"dotnet\", \"msbuild x.csproj\");\n" + observed));
        Assert.Equal("its first argument is \"\\\"{dll}\\\"\", not an SDK verb",
            Verdict("var psi = new ProcessStartInfo(\"dotnet\", $\"\\\"{dll}\\\"\");\n" + observed));
        Assert.Equal("its first argument is no literal the source spells (dll), so it cannot be checked",
            Verdict("var psi = new ProcessStartInfo(\"dotnet\");\npsi.ArgumentList.Add(dll);\n" + observed));
        Assert.Null(Verdict("var psi = new ProcessStartInfo(\"dotnet\");\npsi.ArgumentList.Add(\"msbuild\");\n"
            + "var run = ProcessObserver.ObserveOrThrow(psi);\n" + ToolMark + " on the next line, not this one\n"));
    }

    /// <summary>Whether a call runs a TOOL of the SDK (<c>dotnet msbuild</c> evaluating a project, which reads the repository and writes
    /// nothing): such a run has no run directory of its own to restore, as <see cref="ProcessObserver.ObserveOrThrow"/> says of git or
    /// python run in the repository. The call's line claims it with <c>// a tool, not a compiled program: &lt;what&gt;</c>, and the claim
    /// is CHECKED: the observed <c>ProcessStartInfo</c>'s first argument, as the source spells it (the constructor's second argument,
    /// the first <c>ArgumentList.Add</c>, or the first element of the array a <c>foreach</c> adds its arguments from), must be an SDK verb. Null:
    /// the call makes no claim. Empty: the claim holds. Otherwise: why the claim fails, which is an offence (a mark on a compiled
    /// program's launch, or a first argument the source does not spell).</summary>
    private static string? ToolRun(string body, System.Text.RegularExpressions.Match call)
    {
        int end = body.IndexOf('\n', call.Index + call.Length);
        if (!body[call.Index..(end < 0 ? body.Length : end)].Contains(ToolMark, StringComparison.Ordinal)) return null;
        string psi = System.Text.RegularExpressions.Regex.Match(call.Value, @"ObserveOrThrow\(\s*(\w+)").Groups[1].Value;
        var declarations = System.Text.RegularExpressions.Regex.Matches(body[..call.Index],
            @"\b" + psi + @"\s*=\s*new\s+ProcessStartInfo\(\s*""dotnet""\s*(?:,\s*(?<ctor>\$?@?""(?:[^""\\]|\\.)*""))?");
        if (declarations.Count == 0) return $"no ProcessStartInfo(\"dotnet\") named {psi} precedes it";
        string? first = FirstArgument(body, declarations[^1], psi, call.Index, out string unspelled);
        if (first is null) return $"its first argument is no literal the source spells ({unspelled}), so it cannot be checked";
        return SdkVerbs.Contains(first) ? "" : $"its first argument is \"{first}\", not an SDK verb";
    }

    /// <summary>THE FIRST ARGUMENT a <c>ProcessStartInfo</c> declaration gives its program, as the source spells it, read from
    /// <paramref name="declaration"/> up to <paramref name="until"/>: the constructor's second argument (its first word), else the
    /// first element of the array a <c>foreach</c> adds its arguments from or the first <c>ArgumentList.Add</c> of
    /// <paramref name="psi"/>, whichever comes first. Empty when it adds none; null when the first one is no literal, with
    /// <paramref name="unspelled"/> the expression it adds. The tool mark's check (<see cref="ToolRun"/>) and the build-starter sweep
    /// (<see cref="NoBuildInThePopulationDriftTests"/>) both read a launch's first argument here. The declaration's match names the
    /// constructor's second argument <c>ctor</c>.</summary>
    internal static string? FirstArgument(string body, System.Text.RegularExpressions.Match declaration, string psi, int until,
        out string unspelled)
    {
        unspelled = "";
        if (declaration.Groups["ctor"].Success)
            return declaration.Groups["ctor"].Value.TrimStart('$', '@')[1..^1].Split(' ')[0];
        string between = body[declaration.Index..until];
        var add = System.Text.RegularExpressions.Regex.Match(between, psi + @"\.ArgumentList\.Add\(\s*(?<arg>[^)]*)\)");
        var array = System.Text.RegularExpressions.Regex.Match(between,
            @"\bin\s*(?:\(string\[\]\)\s*\[|new\s*(?:string)?\[\]\s*\{)\s*""(?<verb>[^""]*)""");
        if (array.Success && (!add.Success || array.Index < add.Index)) return array.Groups["verb"].Value;
        if (!add.Success) return "";
        if (add.Groups["arg"].Value.StartsWith('"')) return add.Groups["arg"].Value.Trim('"');
        unspelled = add.Groups["arg"].Value;
        return null;
    }

    /// <summary>The <c>dotnet</c> verbs that run a tool of the SDK, never a program: a compiled program's launch names its assembly.</summary>
    private static readonly HashSet<string> SdkVerbs =
        ["msbuild", "build", "restore", "clean", "pack", "publish", "test", "sln", "nuget", "tool", "format", "workload", "list", "new"];

    private const string ToolMark = "// a tool, not a compiled program:";

    private static readonly System.Text.RegularExpressions.Regex RunsDotnet =
        new(@"new ProcessStartInfo\(\s*""dotnet""", System.Text.RegularExpressions.RegexOptions.Compiled);

    private static readonly System.Text.RegularExpressions.Regex ObserveCall =
        new(@"ObserveOrThrow\([^;]*\);", System.Text.RegularExpressions.RegexOptions.Compiled);
}
