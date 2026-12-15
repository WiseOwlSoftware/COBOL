// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Text.Json;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.RepoDrift;

/// <summary>
/// Keeps the child-process observer collapsed to ONE implementation across every test source (plan §11 A12;
/// DESIGN-test-build-ci.md §3.10; DESIGN-landing-pipeline.md §3.3): every child a test starts is started by the one
/// launcher, <see cref="ChildTree"/>, through the two instruments (or adopted by it, a pseudoconsole's child), and every run
/// of a compiled program names its run directory. These sweeps read every C# source under <c>tests/</c>, so they run here (kb/Work PB5230); the observer's own
/// behaviour and the launcher's witnesses, proven rather than assumed, are Unit's <c>ProcessObservationDriftTests</c>. The
/// launcher's tree shares its Linux mark with the scripts' process job, and that contract, which reads
/// <c>scripts/process_job.py</c>, is held here too (<see cref="TheTreesMark_IsTheProcessJobsMark"/>).
/// </summary>
[Trait("Sweep", "tree")]
public sealed class ProcessObservationDriftTests
{
    /// <summary>This sweep's own source, which quotes the calls it forbids.</summary>
    private const string ThisSource = "tests/WiseOwl.Cobol.Tests.RepoDrift/ProcessObservationDriftTests.cs";

    /// <summary>A start of a process: by the runtime (<c>Process</c>'s and <c>SafeProcessHandle</c>'s starts and runs, the
    /// start-arguments callbacks, and a <c>Process</c> made to be started: one constructed by its type's name, qualified or
    /// not, or given a <c>StartInfo</c>, as a target-typed <c>new()</c> is), or by the operating system's own call, called or
    /// bound in the source (<c>CreateProcess*</c>, <c>posix_spawn</c>, <c>fork</c>, <c>exec*</c>).</summary>
    private static readonly System.Text.RegularExpressions.Regex ProcessStart = new(
        @"\b(?:Process|SafeProcessHandle|WindowsProcessStartArguments|UnixProcessStartArguments)\s*\.\s*(?:Start|Run|RunAndCaptureText|StartAndForget)\s*\("
        + @"|\bnew\s+(?:System\s*\.\s*Diagnostics\s*\.\s*)?Process\b|\bStartInfo\s*="
        + @"|\b(?:CreateProcess\w*|posix_spawnp?|v?fork|exec[lv]p?e?)\s*\("
        + @"|EntryPoint\s*=\s*""(?:CreateProcess\w*|posix_spawnp?|v?fork|exec[lv]p?e?)""",
        System.Text.RegularExpressions.RegexOptions.NonBacktracking);

    /// <summary>A start of a tree by the launcher, or its adoption of a child another start made suspended.</summary>
    private static readonly System.Text.RegularExpressions.Regex TreeStart =
        new(@"\bChildTree\s*\.\s*(?:Start|Adopt)\s*\(", System.Text.RegularExpressions.RegexOptions.NonBacktracking);

    /// <summary>The test sources that may start a process, each for its reason. A new one is a deliberate edit here, and a
    /// named one that starts none is a red (a stale name blesses the next start silently).</summary>
    private static readonly Dictionary<string, string> MayStartAProcess = new(StringComparer.Ordinal)
    {
        ["tests/_shared/ChildTree.cs"] = "the launcher itself",
        ["tests/WiseOwl.Cobol.Tests.Conformance/WindowsPseudoConsole.cs"] =
            "a pseudoconsole's child: only CreateProcessW gives it PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE; it starts suspended, and ChildTree.Adopt makes it a tree before it runs",
        ["tests/WiseOwl.Cobol.Tests.Unit/HungChildStacksTests.cs"] =
            "its planted program, compiled from text, starts the child and the grandchild a capture must read, inside the tree",
        ["tests/WiseOwl.Cobol.Tests.Unit/Store/CommitRollbackRuntimeTests.cs"] =
            "the store's fork churn: the runtime's own start, which inherits every inheritable handle, is the hazard the store's handles are tested against",
        ["tests/WiseOwl.Cobol.Tests.RepoDrift/CompileWorkerDriftTests.cs"] = "its sweep's cases quote process starts as text",
    };

    /// <summary>The test sources that may start a tree: the two instruments, the pseudoconsole runner (which adopts its
    /// child), and the launcher's witnesses.</summary>
    private static readonly Dictionary<string, string> MayStartATree = new(StringComparer.Ordinal)
    {
        ["tests/_shared/ProcessObserver.cs"] = "the observer of a child that runs to its end",
        ["tests/_shared/LiveProcess.cs"] = "the live child a test talks to",
        ["tests/WiseOwl.Cobol.Tests.Conformance/WindowsPseudoConsole.cs"] = "the pseudoconsole's child, adopted while suspended",
        ["tests/WiseOwl.Cobol.Tests.Unit/ProcessObservationDriftTests.cs"] = "the launcher's witnesses",
    };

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

    /// <summary>
    /// ⛔ NO CHILD IS STARTED OUTSIDE THE LAUNCHER. Every committed C# source under <c>tests/</c> (<see cref="TrackedTree"/>)
    /// is read for a start of a process, by the runtime or by the operating system's own call (<see cref="ProcessStart"/>), and
    /// a start of a tree (<see cref="TreeStart"/>). A process starts only in <c>ChildTree.Start</c>, the launcher, and in
    /// <c>WindowsPseudoConsole</c>, whose child <c>ChildTree.Adopt</c> makes a tree before it runs; a tree starts only in the
    /// two instruments (<c>ProcessObserver</c>, <c>LiveProcess</c>), the pseudoconsole runner and the launcher's witnesses. A
    /// child started any other way is
    /// in no tree: its processor time is not the observation's, a kill of it leaves its descendants running and holding its
    /// files, and a wait on it returns while they still write; a private wait on it hands a caller partial output, which a
    /// golden then reports as a value mismatch (plan §11 A12).
    /// </summary>
    [Fact]
    public void NoTestSource_StartsAChildOutsideTheLauncher()
    {
        var offenders = new List<string>();
        foreach (string source in TrackedTree.Files(TestSourceScope).Where(s => s != ThisSource))
        {
            string body = File.ReadAllText(TestRepo.At(source.Split('/')));
            if (!MayStartAProcess.ContainsKey(source) && ProcessStart.Match(body) is { Success: true } process)
                offenders.Add($"{source}  ({process.Value}…: a process started outside the launcher, ChildTree.Start)");
            if (!MayStartATree.ContainsKey(source) && TreeStart.Match(body) is { Success: true } tree)
                offenders.Add($"{source}  ({tree.Value}…: a tree started outside ProcessObserver and LiveProcess)");
        }
        Assert.True(offenders.Count == 0,
            $"{offenders.Count} test source(s) start a child outside the one launcher:{Environment.NewLine}"
            + string.Join(Environment.NewLine, offenders.Select(o => "    " + o))
            + $"{Environment.NewLine}Observe a child that runs to its end with ProcessObserver.ObserveOrThrow, and talk to a live one "
            + "through LiveProcess; both start it as the root of a tree of its own (tests/_shared/ChildTree.cs).");

        foreach (var (source, why) in MayStartAProcess)
            Assert.True(ProcessStart.IsMatch(File.ReadAllText(TestRepo.At(source.Split('/')))),
                $"{source} is named as a source that may start a process ({why}) and starts none: remove the name");
        foreach (var (source, why) in MayStartATree)
            Assert.True(TreeStart.IsMatch(File.ReadAllText(TestRepo.At(source.Split('/')))),
                $"{source} is named as a source that may start a tree ({why}) and starts none: remove the name");

        // The patterns catch the shapes they forbid and pass the instruments' own calls.
        Assert.Matches(ProcessStart, "using var p = Process.Start(psi)!;");
        Assert.Matches(ProcessStart, "using var child = System.Diagnostics.Process.Start(new ProcessStartInfo(\"cmd.exe\"));");
        Assert.Matches(ProcessStart, "var p = new Process { StartInfo = psi };");
        Assert.Matches(ProcessStart, "Process p = new() { StartInfo = psi }; p.Start();");
        Assert.Matches(ProcessStart, "new System.Diagnostics.Process { StartInfo = psi }.Start();");
        Assert.Matches(ProcessStart, "using var p = new System.Diagnostics.Process(); p.StartInfo = psi;");
        Assert.DoesNotMatch(ProcessStart, "var psi = new ProcessStartInfo(\"dotnet\");");
        Assert.DoesNotMatch(ProcessStart, "return new ProcessObservation(ProcessOutcome.Completed, 0, \"\", \"\", \"\");");
        Assert.Matches(ProcessStart, "using var handle = SafeProcessHandle.Start(psi);");
        Assert.Matches(ProcessStart, "var text = Process.RunAndCaptureText(psi);");
        Assert.Matches(ProcessStart, "if (!CreateProcessW(null, commandLine, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, dir, ref si, out pi))");
        Assert.Matches(ProcessStart, "private static extern int posix_spawnp(out int pid, string file, IntPtr actions, IntPtr attributes, string[] argv, string[] envp);");
        Assert.Matches(ProcessStart, "[DllImport(\"libc\", EntryPoint = \"fork\")] private static extern int Spawn();");
        Assert.DoesNotMatch(ProcessStart, "the store's fork churn, against the store's handles");
        Assert.DoesNotMatch(ProcessStart, "using var live = LiveProcess.Start(psi);");
        Assert.DoesNotMatch(ProcessStart, "var run = ProcessObserver.ObserveOrThrow(psi);");
        Assert.Matches(TreeStart, "using var tree = ChildTree.Start(psi);");
        Assert.Matches(TreeStart, "tree = ChildTree.Adopt(process.dwProcessId, resume);");
    }

    /// <summary>
    /// ⛔ THE TREE'S MARK IS THE PROCESS JOB'S MARK (<see cref="JobMark"/>; DESIGN-landing-pipeline.md §3.3). On Linux a test
    /// host's child tree and the scripts' process job (<c>scripts/process_job.py</c>) each hold every process whose environment
    /// names one of their jobs, so a process job inside a test's tree and a test's tree inside a process job are each in the
    /// other's only while both write and read one variable, with one shape of id and of value. Each part of that contract is
    /// one function on each side, and this holds each pair equal on the same inputs: the variable's name; the id each formats
    /// for an owner and a count; the owner each reads from an id of that format and from ids of other shapes (a sign, a space,
    /// a digit that is not ASCII); the ids each parses from a value; and the value each makes for a job started under a mark
    /// and under none.
    /// </summary>
    [Fact]
    public void TheTreesMark_IsTheProcessJobsMark()
    {
        Assert.Equal("4242.987654321.7", JobMark.Id(4242, 987654321, 7));   // <pid>.<start>.<n>, as both sides state it
        long[][] owners = [[4242, 987654321, 7], [1, 0, 1]];
        string[] ids = [JobMark.Id(4242, 987654321, 7), "1.2", "1.2.3.4", "a.2.3", "1.b.3", "", ".2.3", "1..3", "-1.2.3",
            " 1.2.3", "0042.0099.x", "١.2.3", "².2.3"];
        string[] values = ["11.22.1:33.44.2", "a::b:", "", ":", "x"];
        string?[][] marks = [["11.22.1:33.44.2", JobMark.Id(4242, 987654321, 7)], [null, "5.6.7"], ["", "5.6.7"], ["a::b", "c"]];
        string asked = JsonSerializer.Serialize(new { owners, ids, values, marks });
        ProcessObservation python = PythonInstrument.Run(ObservationBudget.OneProcess, "-c", MarkProbe,
            TestRepo.Scripts("process_job.py"), asked);
        Assert.True(python.ExitCode == 0, $"scripts/process_job.py's mark could not be read:\n{python.Stdout}\n{python.Stderr}");
        using var said = JsonDocument.Parse(python.Stdout);
        JsonElement theirs = said.RootElement;

        var differences = new List<string>();
        void Compare(string what, string ours, string scripts)
        {
            if (ours != scripts) differences.Add($"  {what}: ChildTree's {ours}, process_job.py's {scripts}");
        }
        static string Shown(IEnumerable<string?> items) => "[" + string.Join(", ", items.Select(i => $"'{i}'")) + "]";
        static string Owned((int Pid, long Start)? owner) => owner is { } o ? $"({o.Pid}, {o.Start})" : "none";

        Compare("the variable", JobMark.Variable, theirs.GetProperty("variable").GetString()!);
        string[] formatted = [.. theirs.GetProperty("ids").EnumerateArray().Select(e => e.GetString()!)];
        string[] read = [.. theirs.GetProperty("owners").EnumerateArray()
            .Select(e => e.ValueKind == JsonValueKind.Null ? "none" : $"({e[0].GetInt32()}, {e[1].GetInt64()})")];
        string[][] parsed = [.. theirs.GetProperty("parsed").EnumerateArray()
            .Select(e => e.EnumerateArray().Select(j => j.GetString()!).ToArray())];
        string[] made = [.. theirs.GetProperty("marks").EnumerateArray().Select(e => e.GetString()!)];
        Assert.Equal((owners.Length, ids.Length, values.Length, marks.Length),
            (formatted.Length, read.Length, parsed.Length, made.Length));
        for (int i = 0; i < owners.Length; i++)
            Compare($"the id of job {owners[i][2]} of process {owners[i][0]} started at {owners[i][1]}",
                JobMark.Id((int)owners[i][0], owners[i][1], owners[i][2]), formatted[i]);
        for (int i = 0; i < ids.Length; i++) Compare($"the owner of '{ids[i]}'", Owned(JobMark.Owner(ids[i])), read[i]);
        for (int i = 0; i < values.Length; i++)
            Compare($"the ids of '{values[i]}'", Shown(JobMark.Parse(values[i])), Shown(parsed[i]));
        for (int i = 0; i < marks.Length; i++)
            Compare($"the mark of job '{marks[i][1]}' started under {(marks[i][0] is null ? "no mark" : $"'{marks[i][0]}'")}",
                JobMark.Value(marks[i][0], marks[i][1]!), made[i]);
        Assert.True(differences.Count == 0,
            "the test hosts' tree (tests/_shared/ChildTree.cs, JobMark) and the scripts' process job (scripts/process_job.py) "
            + $"disagree on the mark they share, so on Linux neither holds the other's jobs:\n{string.Join("\n", differences)}");
    }

    /// <summary>The process job's side of <see cref="TheTreesMark_IsTheProcessJobsMark"/>: its first argument is
    /// <c>scripts/process_job.py</c>, its second the inputs as JSON, and it prints what each of the mark's functions makes of
    /// them, as JSON.</summary>
    private const string MarkProbe = """
        import json, os, sys
        sys.path.insert(0, os.path.dirname(sys.argv[1]))
        import process_job as p
        asked = json.loads(sys.argv[2])
        print(json.dumps({
            "variable": p.JOBS_ENV,
            "ids": [p.format_job_id(*owner) for owner in asked["owners"]],
            "owners": [p.job_owner(job) for job in asked["ids"]],
            "parsed": [p.parse_jobs(value) for value in asked["values"]],
            "marks": [p.mark_value({} if inherited is None else {p.JOBS_ENV: inherited}, own)
                      for inherited, own in asked["marks"]],
        }))
        """;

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
