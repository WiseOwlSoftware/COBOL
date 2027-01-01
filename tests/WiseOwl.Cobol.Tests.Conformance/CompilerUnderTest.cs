// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Compiler;                                          // CompilerDriver (the greenfield compiler)
using WiseOwl.Cobol.Tests.Shared;                             // ProcessObserver — the ONE child-process observer

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>Process-run plumbing for <see cref="WiseOwlCobolCompiler"/> and the tests that run a compiled program
/// themselves.</summary>
internal static class CutRunner
{
    /// <summary>
    /// Canonicalize a compiled program's console output for comparison: the host's newline (CR LF on Windows, LF on
    /// Linux) becomes LF, each line loses its trailing spaces, and the trailing line ends go. Every other character
    /// is what the program printed and stays — a lone CR, a form feed, NEL, LS and PS are not line ends, so a program
    /// that printed one where the expected output holds a line end differs (<c>ReplaceLineEndings</c> is not used: it
    /// reads all of them as line ends). The committed differential goldens
    /// (<c>tests/differential/**/*.out</c>) and the conformance suite's expected outputs are compared on this basis;
    /// <c>conformance-suite/harness/run.py</c>'s <c>normalize()</c> is the same rule, both held to
    /// <c>conformance-suite/harness/normalization-fixture.json</c> (<see cref="OutputComparisonTests"/>). Wise Owl COBOL
    /// itself DISPLAYs the full field (ISO §2023:14.9.11.4 GR1); a case whose meaning depends on <i>internal</i>
    /// trailing spaces (e.g. <c>DISPLAY WS-X "]"</c>) is pinned to its spec-derived value, which keeps the spaces
    /// before the bracket. A NIST report is compared on its own basis, <see cref="NistRunner.Normalize"/>.
    /// </summary>
    public static string Normalize(string s)
    {
        var lines = s.Replace("\r\n", "\n").Split('\n').Select(line => line.TrimEnd(' '));
        return string.Join("\n", lines).TrimEnd('\n');
    }

    /// <summary>The locale every program the harness runs gets as its USER and SYSTEM default (<see cref="RunExit"/>):
    /// the root locale. The conformance suite's Wise Owl adapter sets the same pin for <c>run.py</c>
    /// (<c>ConformanceSuiteRunnerDriftTests</c> holds the two equal).</summary>
    internal const string LocalePin = "INVARIANT";

    /// <summary>The environment every program the harness runs gets: the USER and SYSTEM default locales pinned to <see cref="LocalePin"/> (<see cref="RunExit"/>), and the same
    /// for a message server a test starts before it (<see cref="RunningServers"/>).</summary>
    internal static IReadOnlyDictionary<string, string?> PinnedEnvironment { get; } = new Dictionary<string, string?>
    {
        [WiseOwl.Cobol.Runtime.Control.LocaleState.UserDefaultVariable] = LocalePin,
        [WiseOwl.Cobol.Runtime.Control.LocaleState.SystemDefaultVariable] = LocalePin,
    };

    /// <summary>The variable that names the asynchronous messaging facility's MCS directory (<c>WISEOWL_COBOL_MCS</c>), which <see cref="RunExit"/> sets to the run's own directory.</summary>
    internal const string McsDirectoryVariable = "WISEOWL_COBOL_MCS";

    /// <summary>EVERY change <see cref="RunExit"/> makes to the environment it inherits for a program run in <paramref name="workDir"/>
    /// (a null value removes the variable): the <see cref="PinnedEnvironment"/>, the MCS directory, and then <paramref name="env"/> (a test's own
    /// variables, which override a pin). The runner-drift replay holds <c>run.py</c>'s changes to its own inherited environment to exactly these
    /// (<see cref="RunnerReplay"/>), and the generator's <c>RUNNER_ENVIRONMENT</c>, the names a test's <c>environment</c> may not set, to the
    /// names of <see cref="ProgramPins(string, IReadOnlyDictionary{string, string?}?)"/> with no <paramref name="env"/>.</summary>
    internal static IReadOnlyDictionary<string, string?> ProgramPins(string workDir, IReadOnlyDictionary<string, string?>? env = null)
    {
        var pins = new Dictionary<string, string?>(PinnedEnvironment) { [McsDirectoryVariable] = workDir };
        if (env is not null)
            foreach (var (variable, value) in env) pins[variable] = value;
        return pins;
    }

    /// <summary>Run <c>dotnet &lt;dll&gt;</c> in <paramref name="workDir"/> and capture normalized stdout.
    /// <paramref name="stdinFile"/> (when given) is piped to the program's stdin — ACCEPT device input (ISO
    /// §2023:14.9.1 F1); stdin is always redirected and closed so an over-reading ACCEPT sees EOF, never the console.
    /// <paramref name="budget"/> is the run's work (<see cref="ObservationBudget"/>); null is one process, and a program that
    /// waits on its own clock by design states the wait (<see cref="ObservationBudget.OneProcessWaiting"/>).</summary>
    public static (bool ok, string stdout, string detail) Run(string dllPath, string workDir, string? stdinFile = null,
        IReadOnlyDictionary<string, string?>? env = null, ObservationBudget? budget = null)
    {
        var (code, stdout, detail) = RunExit(dllPath, workDir, stdinFile, env, budget);
        return (code == 0, stdout, detail);
    }

    /// <summary>Like <see cref="Run"/> but returns the NUMERIC process exit code (the run-unit termination status
    /// "passed to the operating system" — ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10), not just success. The exit-code
    /// tests assert the value; the golden harness only needs the <c>ok</c> bool.
    ///
    /// <para>⛔ A run that does not COMPLETE returns nothing (plan §11 A12). Returning <c>-1</c> plus the partial
    /// stdout captured so far would let callers compare it against a golden and report a contention timeout as a
    /// value mismatch. It raises <c>HarnessNonObservationException</c> via
    /// <see cref="ProcessObserver.ObserveOrThrow"/>, which retries once serially first; every caller inherits
    /// this from the dispatch.</para>
    /// <para>⛔ THE RETRY STARTS FROM THE FIRST ATTEMPT'S DIRECTORY STATE: <paramref name="workDir"/>
    /// is handed to the observer as the run directory, which restores it before the retry — a program killed at the
    /// budget has already created and rewritten files there, and IX216A's OPEN EXTEND of an absent OPTIONAL file
    /// answered 00 instead of 05 over the leftovers.</para></summary>
    public static (int exitCode, string stdout, string detail) RunExit(string dllPath, string workDir,
        string? stdinFile = null, IReadOnlyDictionary<string, string?>? env = null, ObservationBudget? budget = null)
    {
        var psi = new ProcessStartInfo("dotnet", $"\"{dllPath}\"") { WorkingDirectory = workDir };
        // ⚖ DETERMINISM (DESIGN-locale-facility §10 T-F): the run unit's USER and SYSTEM default locales are the
        // environment's (owner decision Q2 — WISEOWL_COBOL_USER_LOCALE / WISEOWL_COBOL_SYSTEM_LOCALE, else the host culture), so a
        // golden that collates under the default locale would pass on one author's machine and fail on a runner
        // with another regional setting. The harness pins BOTH to the root ("INVARIANT") for every program it
        // runs; a golden that needs a locale SETs it (SET LOCALE … TO locale-name) or names it (IS LOCALE name),
        // and a test that wants another default passes it in `env` (which overrides the pin). A NULL value REMOVES
        // the variable, so a test can reach the run unit's fallback when it is unset (docs/CONFORMANCE.md
        // DOC-A.1-118).
        // The asynchronous messaging facility's MCS directory is the test's own working directory (DESIGN-message-control.md §7.1; the Wise Owl adapter sets the same):
        // no two tests share a message control system.
        foreach (var (variable, value) in ProgramPins(workDir, env))
            if (value is null) psi.Environment.Remove(variable);
            else psi.Environment[variable] = value;
        // ACCEPT device input (ISO §2023:14.9.1 F1): pipe the NIST .dat to stdin (EOF when none) — guard-run-group.sh parity.
        var obs = ProcessObserver.ObserveOrThrow(psi, stdinFile is null ? null : File.ReadAllText(stdinFile), budget, runDirectory: workDir);
        return (obs.ExitCode, Normalize(obs.Stdout), Normalize(obs.Stderr));
    }

}

/// <summary>
/// The greenfield Wise Owl COBOL compiler under test: drives <see cref="CompilerDriver"/> (COBOL → typed-native C# →
/// Roslyn) into an isolated temp dir, then runs the produced assembly.
/// </summary>
/// <param name="dialectLevel">The targeted ISO edition. Each test names its own: the rule it tests is that edition's.</param>
/// <param name="format">The reference format the text is written in (<see cref="TestSourceFormat"/>; a witness of a 1985 row
/// passes <see cref="InitialReferenceFormat.Fixed"/>).</param>
/// <param name="acceptance">What is accepted beyond the edition: a test of a refusal a relaxed rule lifts passes <see cref="Acceptance.Strict"/>.</param>
public sealed class WiseOwlCobolCompiler(int dialectLevel, InitialReferenceFormat format = TestSourceFormat.Inline, Acceptance acceptance = Acceptance.Default)
{
    public (bool ok, string stdout, string detail) CompileAndRun(string source,
        IReadOnlyDictionary<string, string?>? env = null)
    {
        string dir = ScratchDirectory.Create("cn");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            string dll = Path.Combine(dir, "prog.dll");
            src = CompiledProgramCache.StageSource(src, source);

            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialectLevel, acceptance), dll, SourceFormat: format));
            if (!result.Success)
                return (false, "", $"[wiseowl-cobol compile] {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");

            return CutRunner.Run(dll, dir, null, env);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile and run <paramref name="source"/>, then return the RAW BYTES the program left in
    /// <paramref name="fileName"/> inside its run directory — the physical medium, before any line-ending or
    /// trailing-space normalization.
    ///
    /// <para>⛔ THIS IS THE ONLY WAY TO ASSERT A PHYSICAL FILE LAYOUT. <see cref="CompileAndRun"/> deletes the
    /// run directory in its <c>finally</c>, so every test written through it can observe a program only through
    /// stdout — and a rule about WHERE ON THE MEDIUM a record lands (ISO §2023:13.18.34.4 GR4/GR5 margins, §2023:14.9.51.4
    /// GR25 g)'s reposition-not-form-feed) is invisible there. A LINAGE margin that is evaluated and
    /// discarded leaves every test that reads LINAGE-COUNTER green, because none of them reads the file.</para></summary>
    /// <returns><c>bytes</c> is null when the program did not create the file.</returns>
    public (bool ok, string stdout, string detail, byte[]? bytes) CompileRunAndReadFile(string source, string fileName)
    {
        string dir = ScratchDirectory.Create("cn");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            string dll = Path.Combine(dir, "prog.dll");
            src = CompiledProgramCache.StageSource(src, source);

            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialectLevel, acceptance), dll, SourceFormat: format));
            if (!result.Success)
                return (false, "", $"[wiseowl-cobol compile] {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}", null);

            var (ok, stdout, detail) = CutRunner.Run(dll, dir);
            string produced = Path.Combine(dir, fileName);
            return (ok, stdout, detail, File.Exists(produced) ? File.ReadAllBytes(produced) : null);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile each of <paramref name="companions"/> into its OWN assembly beside
    /// <paramref name="source"/>, then compile and run <paramref name="source"/> — the SEPARATELY COMPILED
    /// module case, resolved at run time by <c>ProgramTable</c>'s sibling-module probe (§2023:8.4.6.3 rule 4).
    ///
    /// <para>This is not a convenience: some rules are only reachable ACROSS a compilation boundary and are
    /// untestable in a single group. §2023:14.9.18.4 GR1b is the case that forced it — an exception condition
    /// staged by <c>GOBACK … RAISING</c> is raised in the activator only if the ACTIVATOR enabled checking for
    /// it, and within one compilation group any <c>>>TURN</c> anywhere makes the whole group EC-active, so an
    /// unchecked-activator test cannot be written as one program.</para></summary>
    public (bool ok, string stdout, string detail) CompileAndRunWith(string source, params string[] companions)
    {
        string dir = ScratchDirectory.Create("cn");
        try
        {
            if (CompileCompanions(dir, companions) is { } failure) return (false, "", failure);

            string src = Path.Combine(dir, "prog.cob");
            string dll = Path.Combine(dir, "prog.dll");
            src = CompiledProgramCache.StageSource(src, source);
            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialectLevel, acceptance), dll, SourceFormat: format));
            if (!result.Success)
                return (false, "", $"[wiseowl-cobol compile] {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");

            return CutRunner.Run(dll, dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile each of <paramref name="companions"/> into its own assembly in <paramref name="dir"/>, named for its
    /// PROGRAM-ID; null when all compiled, else the harness failure text.</summary>
    private string? CompileCompanions(string dir, string[] companions)
    {
        foreach (string companion in companions)
        {
            // The assembly must be NAMED for its PROGRAM-ID: ProgramTable's sibling-module probe locates a
            // separately-compiled program by looking for <program-name>.dll beside the caller (§2023:8.4.6.3
            // rule 4). A generic "companion0.dll" compiles fine and is then never found at run time, which
            // surfaces as EC-PROGRAM-NOT-FOUND rather than as a harness error.
            var m = System.Text.RegularExpressions.Regex.Match(
                companion, @"PROGRAM-ID\.\s*([A-Za-z0-9][A-Za-z0-9-]*)", System.Text.RegularExpressions.RegexOptions.IgnoreCase);
            if (!m.Success) return "[harness] a companion module has no PROGRAM-ID to name its assembly after";
            string name = m.Groups[1].Value;
            string csrc = Path.Combine(dir, name + ".cob");
            csrc = CompiledProgramCache.StageSource(csrc, companion);
            var cr = CompiledProgramCache.Compile(new CompilerDriver.Options(
                csrc, EditionInfo.Of(dialectLevel, acceptance), Path.Combine(dir, name + ".dll"), SourceFormat: format));
            if (!cr.Success)
                return $"[wiseowl-cobol compile {name}] {cr.Status}: {string.Join("\n", cr.Diagnostics.Errors())}";
        }
        return null;
    }

    /// <summary>Compile+run and return the NUMERIC process exit code — the STOP RUN / GOBACK termination status
    /// "passed to the operating system" (ISO §2023:14.9.42.4 GR5 / §2023:14.9.18.4 GR10). A compile failure returns
    /// <c>(-1, "", detail)</c>.</summary>
    public (int exitCode, string stdout, string detail) CompileAndRunExit(string source, params string[] companions)
    {
        string dir = ScratchDirectory.Create("cn");
        try
        {
            if (CompileCompanions(dir, companions) is { } failure) return (-1, "", failure);

            string src = Path.Combine(dir, "prog.cob");
            string dll = Path.Combine(dir, "prog.dll");
            src = CompiledProgramCache.StageSource(src, source);

            var result = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(dialectLevel, acceptance), dll, SourceFormat: format));
            if (!result.Success)
                return (-1, "", $"[wiseowl-cobol compile] {result.Status}: {string.Join("\n", result.Diagnostics.Errors())}");

            return CutRunner.RunExit(dll, dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
