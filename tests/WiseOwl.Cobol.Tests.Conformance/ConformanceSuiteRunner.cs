// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>A test's verdict and why (<see cref="ConformanceSuiteRunner"/>); <paramref name="Kind"/> is how a FAIL or NO VERDICT fails, which a test
/// with a recorded Wise Owl failure is held to (<see cref="RecordedFailureJudgement"/>); <see cref="FailureKind.None"/> for a PASS or NOT APPLICABLE.</summary>
internal readonly record struct SuiteResult(string Verdict, string Reason, FailureKind Kind = FailureKind.None);

/// <summary>
/// ⛔ THE IN-PROCESS RUNNER OF THE CONFORMANCE SUITE (DESIGN-conformance-suite.md §5, §13 S1c): one
/// test at one edition, judged exactly as <c>conformance-suite/harness/run.py</c> judges it through the Wise Owl
/// adapter, but compiled by <see cref="CompilerDriver"/> in this process (through <see cref="CompiledProgramCache"/>,
/// so a re-gate recompiles nothing it already compiled) instead of by one <c>cobol</c> process per test.
/// </summary>
/// <remarks>
/// <para><b>The verdicts (§5)</b>, spelled as <c>harness/config.py</c> spells them:</para>
/// <list type="bullet">
///   <item><b>PASS</b>: an accepted test compiled, ran, and its standard output, normalized
///     (<see cref="CutRunner.Normalize"/>), equals its expected output for the profile's Annex A.1 values; a flagged
///     test's control compiled and, with the warning mechanism invoked (<c>--flag-extensions</c>, the adapter's
///     <c>flag</c>; ISO §2023:4.2.2), a diagnostic was reported at its marked line that its control does not draw at its own; a test
///     flagged where it is accepted (design §3.2) is both: accepted, and the compile of <see cref="SuiteTest.Mechanism"/> reports that diagnostic.</item>
///   <item><b>FAIL</b>: the output differs, or the run unit's exit status does not indicate the termination the test declares; an accepted test did not translate; a flagged test's control compiled
///     but no diagnostic was reported at the marked line. Whether a flagged program also translates is not judged,
///     and neither is the exit status of a test that declares no termination.</item>
///   <item><b>NOT APPLICABLE</b>: the profile lacks the edition, a module or element the test requires, or the test
///     uses a word the profile reserves beyond the standard (ISO §2023:4.2.10); or the flagged test's control did not
///     compile.</item>
///   <item><b>NO VERDICT</b>: the compiler threw (in-process, an exception is the crash the adapter's crash exit
///     codes name), the program never finished (<see cref="HarnessNonObservationException"/>: a run past the one
///     harness budget is a non-observation, never a value), or the harness could not run the test.</item>
/// </list>
/// <para><b>Each test runs in a fresh working directory</b> holding a byte copy of each declared file, with stdin
/// closed (or fed the file its header's <c>stdin</c> declares, design §3.1) and the default locales pinned (<see cref="CutRunner.RunExit"/>; the Wise Owl adapter pins the same for
/// <c>run.py</c>); the program is compiled from a directory of its own holding its source
/// and declared files, named as its copy library (<c>run.py</c> compiles in the working directory, which the
/// <c>cobol</c> command searches first, DOC-A.1-40), and a flagged test's control compiles in a directory inside the
/// test's. The working directory is removed afterwards.</para>
/// <para><b>A multi-unit test</b> (its header's <c>build</c> or <c>compilations</c>, DESIGN-external-repository §17.1) compiles its steps in the
/// order the manifest lists them into that one working directory, which is the run unit's application directory: each
/// declared unit to <c>&lt;output&gt;.dll</c> with its step's Wise Owl options, and the test's own source AT ITS PLACE in the
/// list, so a step after it compiles beside, and may overwrite the output of, the program already built (the stale
/// caller: the callee rebuilt after its caller). The run follows the last step.</para>
/// <para><b>A test that declares an output file</b> (its header's <c>output-file</c>, design §3.1) is also judged on that file in its
/// working directory once the run has ended (<see cref="OutputFileVerdict"/>), after its standard output matched.</para>
/// <para><b>A test that names servers</b> (its header's <c>servers</c>, DESIGN-message-control.md §0 Q9) has each server's unit compiled like a build step and started as a
/// concurrent run unit serving its name, in the same working directory (the test's MCS directory), before the test runs; <see cref="RunningServers"/> ends them with the test.</para>
/// </remarks>
internal static partial class ConformanceSuiteRunner
{
    internal const string Pass = "PASS";
    internal const string Fail = "FAIL";
    internal const string NotApplicable = "NOT APPLICABLE";
    internal const string NoVerdict = "NO VERDICT";

    /// <summary>The verdict of <paramref name="test"/> at <paramref name="edition"/>.</summary>
    internal static SuiteResult Judge(string edition, SuiteTest test) => JudgeObserved(edition, test).Result;

    /// <summary>The verdict of <paramref name="test"/> at <paramref name="edition"/> with what the runner observed on the way: each compile
    /// and the run, as the adapter's operations (<see cref="SuiteObservation"/>), which the runner-drift comparison replays to
    /// <c>run.py</c>. A manifest test is judged through <see cref="JudgedSuite.Of"/>, once per host.</summary>
    internal static JudgedTest JudgeObserved(string edition, SuiteTest test)
    {
        var seen = new SuiteObservation();
        return new(JudgeRecording(edition, test, seen), seen);
    }

    private static SuiteResult JudgeRecording(string edition, SuiteTest test, SuiteObservation seen)
    {
        if (WhyNotApplicable(edition, test) is { } why) return new(NotApplicable, why);
        string work = ScratchDirectory.Create("suite");
        try
        {
            return test.Expect == "accept" ? Accept(edition, test, work, seen) : Flagged(edition, test, work, seen);
        }
        catch (HarnessNonObservationException e)
        {
            return new(NoVerdict, $"the program did not finish, so nothing was observed: {e.Message}", FailureKind.Hang);
        }
        catch (Exception e) when (e is SuiteHarnessException or IOException or UnauthorizedAccessException)
        {
            return new(NoVerdict, $"the harness could not run it: {e.Message}");
        }
        finally { ScratchDirectory.Remove(work); }
    }

    /// <summary>Compile a refused program (<c>wiseowl/diagnostics/</c>) at <paramref name="edition"/> as the suite
    /// compiles it (the ordinary compile, its declared files beside it), and return the compiler's result.</summary>
    internal static CompilerDriver.Result CompileRefusal(SuiteRefusal refusal, string edition)
    {
        string work = ScratchDirectory.Create("refuse");
        try
        {
            foreach (SuiteBuildStep step in (refusal.Build ?? []).TakeWhile(s => s.File is not null))
            {
                var (unit, unitCrash) = Compile(UnitOptions(refusal, step.File!, step.Output!, step.Options, edition, work),
                    null, "", "");
                if (unit is not { Success: true })
                    throw new SuiteHarnessException($"the unit {step.File} of {refusal.Id} did not translate at {edition}: {unitCrash ?? FirstLines(unit!.Diagnostics.Errors())}");
            }
            var (result, crash) = Compile(RefusalOptions(refusal, edition, work), null, "", "");
            return result ?? throw new SuiteHarnessException($"the compiler crashed on {refusal.Id} at {edition}: {crash}");
        }
        finally { ScratchDirectory.Remove(work); }
    }

    private static string? WhyNotApplicable(string edition, SuiteTest test)
    {
        SuiteProfile profile = ConformanceSuite.Profile;
        if (!profile.Editions.Contains(edition))
            return $"the {ConformanceSuite.Compiler} profile does not support {edition}";
        string[] missing = [.. test.Requires.Where(r => !profile.Claims.Contains(r))];
        if (missing.Length > 0)
            return $"it requires {string.Join(", ", missing)}, which the profile does not claim";
        string[] reserved = profile.ExtraReservedWords.TryGetValue(edition, out var extra)
            ? [.. test.Words.Where(extra.Contains).Distinct().Order(StringComparer.Ordinal)]
            : [];
        return reserved.Length > 0
            ? $"it uses {string.Join(", ", reserved)}, which the compiler reserves beyond the standard (ISO 4.2.10)"
            : null;
    }

    /// <summary>The ordinary compile of an accepted test at <paramref name="edition"/>, its source and declared files
    /// staged in <paramref name="work"/> (the one compile <see cref="Judge"/> and <see cref="ArchOracle"/> make).</summary>
    internal static CompilerDriver.Options AcceptOptions(SuiteTest test, string edition, string work) =>
        Options(Stage(test, work), Path.Combine(work, test.Id + ".dll"), edition,
            test.SourceFormat, strict: false, test.Options);

    /// <summary>A flagged test's compile at <paramref name="edition"/> with the warning mechanism invoked (<c>--strict</c>: each nonstandard use is an
    /// error), staged in <paramref name="work"/> (its control compiles as an accepted test, in a directory inside it).</summary>
    internal static CompilerDriver.Options FlagOptions(SuiteTest test, string edition, string work) =>
        Options(Stage(test, work), Path.Combine(work, test.Id + ".dll"), edition,
            test.SourceFormat, strict: true, test.Options);

    /// <summary>The compile of one declared unit (<paramref name="file"/>) of <paramref name="program"/>, a test of several: the unit
    /// staged beside the declared files, its assembly <c>&lt;output&gt;.dll</c> in
    /// <paramref name="work"/>, compiled as the test is at <paramref name="edition"/> with the step's own Wise Owl options.</summary>
    private static CompilerDriver.Options UnitOptions(ISuiteProgram program, string file, string output,
        IReadOnlyDictionary<string, string> unitOptions, string edition, string work)
    {
        string compileDir = Path.Combine(work, "compile");
        var companions = program.Files.ToDictionary(f => PlaceOf(program, f), f => Named(program, f, p => SuiteSource.Bytes(program, p)), StringComparer.Ordinal);
        Directory.CreateDirectory(compileDir);
        string staged = CompiledProgramCache.StageSource(Path.Combine(compileDir, Path.GetFileName(file)),
            Named(program, file, p => SuiteSource.Text(program, p)), companions);
        return Options(staged, Path.Combine(work, output + ".dll"), edition, program.SourceFormat, strict: false, unitOptions);
    }

    /// <summary>The compile of a refused program at <paramref name="edition"/> under <c>--strict</c>, staged in
    /// <paramref name="work"/> (the one compile <see cref="CompileRefusal"/> and <see cref="ArchOracle"/> make).</summary>
    internal static CompilerDriver.Options RefusalOptions(SuiteRefusal refusal, string edition, string work) =>
        Options(Stage(refusal, work), Path.Combine(work, refusal.Id + ".dll"), edition,
            refusal.SourceFormat, strict: true, refusal.Options);

    private static SuiteResult Accept(string edition, SuiteTest test, string work, SuiteObservation seen)
    {
        CompilerDriver.Options options = AcceptOptions(test, edition, work);
        string dll = options.OutputPath!;
        // A test that is flagged where it is accepted (design §3.2): its control is judged first, as every flagged test's.
        IReadOnlySet<DiagnosticKind> unflagged = NoKinds;
        if (test.Control is not null && ControlVerdict(edition, test, work, seen, out unflagged) is { } settled) return settled;
        var uses = new SortedSet<string>(StringComparer.Ordinal);
        if (Units(test, OwnStep, edition, work, seen, uses) is { } unbuilt) return unbuilt;
        var (own, ownCrash) = Compile(options, seen, "compile", test.Id);
        if (own is null) return new(NoVerdict, $"the compiler crashed on it: {ownCrash}", FailureKind.Abend);
        if (!own.Success) return new(Fail, $"it did not translate ({own.Status}): {FirstLines(own.Diagnostics.Errors())}", FailureKind.RefusedLegal);
        if (test.Control is not null)
        {
            var (shown, shownCrash) = test.Mechanism == "compile" ? (own, "") : Compile(options, seen, test.Mechanism, test.Id);
            if (shown is null) return new(NoVerdict, $"the compiler crashed on it: {shownCrash}", FailureKind.Abend);
            if (NotFlagged(test, Diagnostics(shown, test), unflagged) is { } silent) return silent;
        }
        if (WarnsVerdict(own, test, sited: test.Control is not null) is { } unwarned)
            return unwarned;
        uses.UnionWith(own.NonstandardUses());
        if (Units(test, LaterSteps, edition, work, seen, uses) is { } unbuiltLater) return unbuiltLater;
        foreach (SuiteServer server in test.Servers ?? [])
        {
            var (result, crash) = Compile(UnitOptions(test, server.File, server.Output, server.Options, edition, work), null, "", "");
            if (result is null) return new(NoVerdict, $"the compiler crashed on server {server.Name}, {Path.GetFileName(server.File)}: {crash}", FailureKind.Abend);
            if (!result.Success) return new(Fail, $"server {server.Name}, {Path.GetFileName(server.File)}, did not translate ({result.Status}): {FirstLines(result.Diagnostics.Errors())}", FailureKind.RefusedLegal);
            uses.UnionWith(result.NonstandardUses());
        }
        if (NonstandardVerdict(edition, test.Nonstandard, uses) is { } nonstandard) return nonstandard;

        // The servers run beside the test and end with it (DESIGN-message-control.md §0 Q9); the exit status is judged where the test declares its termination.
        using var servers = RunningServers.Start(test.Servers ?? [], work);
        // The test's declared environment (its header's `environment` and `default-locales`, design §3.1) is set in the program's process alone, so no other test and no compile sees it.
        // The test's declared standard input is fed to the run (its header's `stdin`, design §3.1); with none, input is closed.
        int exit;
        string stdout;
        string? stdin = test.Stdin is null ? null : Path.Combine(SuiteManifest.Root, test.Stdin);
        if (test.Stdin is not null && test.PlaceholdersIn?.ContainsKey(test.Stdin) == true)
            File.WriteAllBytes(stdin = Path.Combine(work, "compile", Path.GetFileName(test.Stdin)), Named(test, test.Stdin, p => SuiteSource.Bytes(test, p)));
        try
        {
            (exit, stdout, _) = CutRunner.RunExit(dll, work, stdin, SuiteSource.RunEnvironment(test));
        }
        catch (HarnessNonObservationException)
        {
            seen.Hung(test.Id, "run", null);
            throw;
        }
        string? declared = test.OutputFile is null ? null : Path.Combine(work, test.OutputFile.Name);
        seen.Ran(test.Id, exit, stdout, declared is not null && File.Exists(declared) ? new(test.OutputFile!.Name, File.ReadAllBytes(declared)) : null);
        string key = string.Join(".", test.ImplementorDefined.Order().Select(item =>
            ConformanceSuite.Profile.ImplementorDefined.TryGetValue(item, out string? value)
                ? $"{item}={value}"
                : throw new SuiteHarnessException($"the profile states no value of Annex A.1 item {item}")));
        if (!test.ExpectedOutput.TryGetValue(key, out string? expectedPath))
            throw new SuiteHarnessException($"the manifest has no expected output for {(key.Length == 0 ? "no A.1 value" : key)}");
        string expected = CutRunner.Normalize(File.ReadAllText(Path.Combine(SuiteManifest.Root, expectedPath)));
        if (Difference(expected, stdout, expectedPath, test.Comparison) is { } why) return new(Fail, why, FailureKind.OutputDiffers);
        if (test.Termination is { } termination && ConformanceSuite.Terminated(exit) is var indicated && indicated != termination)
            return new(Fail, $"the termination is indicated as {indicated ?? "neither normal nor error"}, not {termination}; the program ended with exit {exit}",
                FailureKind.OutputDiffers);
        return test.OutputFile is null ? new(Pass, "") : OutputFileVerdict(test.OutputFile, work);
    }

    /// <summary>The verdict on a test's declared output file (its header's <c>output-file</c>, design §3.1), judged once the process has
    /// ended, as <c>run.py</c>'s <c>output_file</c> judges it: the file the program left in <paramref name="work"/> equals the
    /// expected content beside the test, on the normalization of the standard output. Three failures, each naming the file:
    /// the expected content is absent, the program left no file, the file differs. Both files are read as bytes and decoded
    /// as UTF-8 without a byte-order-mark rule, as <c>run.py</c> reads them.</summary>
    internal static SuiteResult OutputFileVerdict(SuiteOutputFile declared, string work)
    {
        string expectedFile = Path.Combine(SuiteManifest.Root, declared.Expected);
        string written = Path.Combine(work, declared.Name);
        if (!File.Exists(expectedFile))
            return new(Fail, $"the declared output file {declared.Name} cannot be judged: its expected content {declared.Expected} is absent", FailureKind.OutputDiffers);
        if (!File.Exists(written))
            return new(Fail, $"the program left no output file {declared.Name} in its run directory (expected: {declared.Expected})", FailureKind.OutputDiffers);
        var utf8 = new System.Text.UTF8Encoding(false);
        string expected = CutRunner.Normalize(utf8.GetString(File.ReadAllBytes(expectedFile)));
        string actual = CutRunner.Normalize(utf8.GetString(File.ReadAllBytes(written)));
        return Difference(expected, actual, declared.Expected, what: $"the output file {declared.Name}") is { } why
            ? new(Fail, why, FailureKind.OutputDiffers) : new(Pass, "");
    }

    /// <summary>The steps of a multi-unit test that <see cref="Units"/> compiles: those before the test's own source, or those after it.</summary>
    private const bool OwnStep = true, LaterSteps = false;

    /// <summary>Compile the units of a multi-unit test that come before its own source (<see cref="OwnStep"/>) or after it
    /// (<see cref="LaterSteps"/>), in order, each into <paramref name="work"/>; the verdict one of them settles, or null, as <c>run.py</c>'s
    /// <c>units</c>. Each compile of a portable test's unit is recorded as that of <c>&lt;test id&gt;/&lt;file&gt;</c>, and
    /// <paramref name="uses"/> receives its nonstandard uses.</summary>
    private static SuiteResult? Units(SuiteTest test, bool before, string edition, string work, SuiteObservation seen, ISet<string>? uses = null)
    {
        IEnumerable<SuiteBuildStep> steps = test.Build ?? [];
        foreach (SuiteBuildStep step in before ? steps.TakeWhile(s => s.File is not null) : steps.SkipWhile(s => s.File is not null).Skip(1))
        {
            string unit = Path.GetFileName(step.File!);
            var (result, crash) = Compile(UnitOptions(test, step.File!, step.Output!, step.Options, edition, work), seen, "compile", $"{test.Id}/{unit}");
            if (result is null) return new(NoVerdict, $"the compiler crashed on its unit {unit}: {crash}", FailureKind.Abend);
            if (!result.Success) return new(Fail, $"its unit {unit} did not translate ({result.Status}): {FirstLines(result.Diagnostics.Errors())}", FailureKind.RefusedLegal);
            uses?.UnionWith(result.NonstandardUses());
        }
        return null;
    }

    private static SuiteResult Flagged(string edition, SuiteTest test, string work, SuiteObservation seen)
    {
        CompilerDriver.Options flagOptions = FlagOptions(test, edition, work);
        if ((ControlVerdict(edition, test, work, seen, out IReadOnlySet<DiagnosticKind> unflagged) ?? Units(test, OwnStep, edition, work, seen)) is { } settled) return settled;
        var (flagged, flagCrash) = Compile(flagOptions, seen, test.Mechanism, test.Id);
        if (flagged is null) return new(NoVerdict, $"the compiler crashed: {flagCrash}", FailureKind.Abend);
        return NotFlagged(test, Diagnostics(flagged, test), unflagged) ?? WarnsVerdict(flagged, test, sited: true) ?? new(Pass, "");
    }

    /// <summary>What the control of a flagged test says of the test (design §3.2), as <c>run.py</c>'s <c>control_of</c>: the verdict it settles,
    /// or null when the test is to be judged; <paramref name="unflagged"/> is the kinds of the diagnostics the control draws at the place
    /// it marks (to the end of its text for a test of an unclosed construct), under the mechanism the test is judged by.</summary>
    private static SuiteResult? ControlVerdict(string edition, SuiteTest test, string work, SuiteObservation seen, out IReadOnlySet<DiagnosticKind> unflagged)
    {
        if (test.Control is null || !SuiteManifest.Manifest.Editions[edition].TryGetValue(test.Control, out SuiteTest? control))
            throw new SuiteHarnessException($"its control {test.Control} is not a test of the {edition} manifest");
        unflagged = NoKinds;
        string controlWork = Path.Combine(work, "control");
        CompilerDriver.Options options = AcceptOptions(control, edition, controlWork);
        if (Units(control, OwnStep, edition, controlWork, seen) is { } unbuilt)
            return unbuilt with { Verdict = unbuilt.Verdict == NoVerdict ? NoVerdict : NotApplicable, Reason = $"on its control {control.Id}: {unbuilt.Reason}" };
        var (compiled, crash) = Compile(options, seen, "compile", control.Id);
        if (compiled is null) return new(NoVerdict, $"the compiler, on its control {control.Id}, crashed: {crash}", FailureKind.Abend);
        if (!compiled.Success)
            return new(NotApplicable, $"its control {control.Id} did not compile ({compiled.Status}), so the compiler "
                + "lacks what the test needs (§2023:3.2)");
        if (!control.Site.Any()) return null;
        if (test.Mechanism != "compile")
        {
            // Wise Owl's warnings of obsolete and archaic elements are on in every compile, so its `elements` is its ordinary compile.
            CompilerDriver.Options shown = test.Expect == "flag" ? FlagOptions(control, edition, controlWork) : options;
            (compiled, crash) = Compile(shown, seen, test.Mechanism, control.Id);
            if (compiled is null) return new(NoVerdict, $"the compiler, on its control {control.Id}, crashed: {crash}", FailureKind.Abend);
        }
        unflagged = KindsAt(control.Site, Diagnostics(compiled, control), test.Unclosed);
        return null;
    }

    /// <summary>What tells two diagnostics apart, for no judgement reads a message: the severity and the code the adapter's pattern reads.</summary>
    internal readonly record struct DiagnosticKind(string Severity, string Code);

    /// <summary>One diagnostic at a line of the test: of its source (<paramref name="File"/> is empty), or of the declared file at that place
    /// beside it.</summary>
    internal readonly record struct Diagnostic(int Line, DiagnosticKind Kind, string File = "")
    {
        /// <summary>The line as a verdict names it, as <c>run.py</c>'s <c>place</c>.</summary>
        internal string Place => PlaceName(File, Line);
    }

    private static string PlaceName(string file, int line) => file.Length == 0 ? $"{line}" : $"{file}:{line}";

    /// <summary>The kinds of diagnostics at a place that draws none.</summary>
    internal static readonly IReadOnlySet<DiagnosticKind> NoKinds = new HashSet<DiagnosticKind>();

    /// <summary>The kinds of the diagnostics <paramref name="reported"/> at one of the lines of <paramref name="site"/>, or,
    /// <paramref name="toEnd"/>, at one of them or a later line of its file, as <c>run.py</c>'s <c>kinds_at</c>.</summary>
    internal static IReadOnlySet<DiagnosticKind> KindsAt(IEnumerable<(string File, int Line)> site, IEnumerable<Diagnostic> reported, bool toEnd = false)
    {
        var places = site.ToHashSet();
        var first = places.GroupBy(p => p.File, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.Min(p => p.Line), StringComparer.Ordinal);
        return reported.Where(d => places.Contains((d.File, d.Line)) || (toEnd && first.TryGetValue(d.File, out int from) && d.Line > from))
            .Select(d => d.Kind).ToHashSet();
    }

    /// <summary>The failure of a flagged test whose compile <paramref name="reported"/> those diagnostics, or null, as <c>run.py</c>'s
    /// <c>not_flagged</c>: at no marked line does the compiler report one of a kind its control does not draw where it marks
    /// (<paramref name="unflagged"/>), however many of each. A construct that is never closed may be reported at any later line too.</summary>
    internal static SuiteResult? NotFlagged(SuiteTest test, IReadOnlyList<Diagnostic> reported, IReadOnlySet<DiagnosticKind> unflagged)
    {
        if (KindsAt(test.Site, reported, test.Unclosed).Except(unflagged).Any()) return null;
        string where = reported.Count > 0 ? $"diagnostics at line(s) {string.Join(", ", reported.Select(d => d.Place).Distinct())}" : "no diagnostic reported";
        string beyond = unflagged.Count > 0 ? $" of a kind its control {test.Control} does not draw there" : "";
        return new(Fail, $"no diagnostic at the marked line {SiteName(test)}{(test.Unclosed ? " or after it" : "")}{beyond} ({where})", FailureKind.AcceptedMustReject);
    }

    private static string SiteName(SuiteTest test) => string.Join(" or ", test.Site.Select(p => PlaceName(p.File, p.Line)));

    /// <summary>The nonstandard use every test has at COBOL-85, whose text has no comment line before the Identification Division header: the
    /// block that describes the test stands there.</summary>
    private const string CaseHeader = ExtensionIds.CommentLineBeforeIdentificationHeader;

    /// <summary>The verdict on the nonstandard <paramref name="uses"/> of a test's program at <paramref name="edition"/>, what <c>--strict</c> would refuse of
    /// it: null when they are the ones its expectation names (<c>wiseowl/nonstandard/</c>). So the one compile without an option also shows that a program of the
    /// standard is accepted under <c>--strict</c>, and a use on purpose is named, never exempt.</summary>
    internal static SuiteResult? NonstandardVerdict(string edition, IReadOnlyList<string>? named, IEnumerable<string> uses)
    {
        var expected = (named ?? []).ToHashSet(StringComparer.Ordinal);
        if (edition == "85") expected.Add(CaseHeader);
        string[] unnamed = [.. uses.Except(expected)], undrawn = [.. expected.Except(uses)];
        return unnamed.Length > 0 ? new(Fail, $"--strict would refuse it for {string.Join(", ", unnamed)}, which its expectation does not name", FailureKind.RefusedLegal)
            : undrawn.Length > 0 ? new(Fail, $"its expectation names the nonstandard use {string.Join(", ", undrawn)}, which the compiler does not find in it", FailureKind.AcceptedMustReject)
            : null;
    }

    /// <summary>The verdict on a test's Wise Owl warning pin (<c>wiseowl/diagnostics/</c>'s <c>warn-at</c>): null when the
    /// test pins none or the compile of the program REPORTED it as a warning (at a line of the test's site when it is
    /// <paramref name="sited"/>), otherwise the failure. The program must have compiled, or in a flagged test's strict compile drawn no
    /// error but for its nonstandard uses: a warning pins what
    /// Wise Owl accepts and reports, never a refusal (that is <c>refuse-at</c>).</summary>
    private static SuiteResult? WarnsVerdict(CompilerDriver.Result result, SuiteTest test, bool sited)
    {
        if (test.Warns is not { } warns) return null;
        if (!result.Success && result.Diagnostics.Errors().Any(e => e.NonstandardUse is null))
            return new(Fail, $"Wise Owl must compile it with the warning {warns}; it ended {result.Status}: {FirstLines(result.Diagnostics.Errors())}");
        string[] warnings = [.. result.Diagnostics.Warnings().SelectMany(w => w.ToString().ReplaceLineEndings("\n").Split('\n'))];
        bool reported = warnings.Any(w => w.Contains(warns, StringComparison.OrdinalIgnoreCase)
            && (!sited || (ReadDiagnostic(w, test) is { } d && test.Site.Contains((d.File, d.Line)))));
        return reported ? null
            : new(Fail, $"Wise Owl reports no warning {warns}{(sited ? $" at line {SiteName(test)}" : "")}: {FirstLines(result.Diagnostics.Warnings())}");
    }

    /// <summary>Put a test's declared files in <paramref name="work"/> (byte copies, for its run) and its source with
    /// them in a compile directory of its own, through <see cref="CompiledProgramCache.StageSource"/> so the same test
    /// compiles from the same path every run; returns the source path to compile. The compile directory is the
    /// program's copy library. A declared file keeps its place beside the test: a Wise Owl test's library folder
    /// (<c>&lt;library&gt;/&lt;file&gt;</c>) is staged as that folder, and every file as its bytes (a library text in
    /// UTF-16 is what a test of reading one witnesses). The source, and a declared file that holds one, is staged with every placeholder
    /// of its program text replaced by the adapter's name (<see cref="SuiteSource"/>, DESIGN-conformance-suite.md §3.3),
    /// as <c>run.py</c>'s <c>stage</c> stages it.</summary>
    private static string Stage(ISuiteProgram program, string work)
    {
        Directory.CreateDirectory(work);
        string sourceName = program.Id + ".cob";
        var companions = new Dictionary<string, byte[]>(StringComparer.Ordinal);
        foreach (string declared in program.Files)
        {
            string name = PlaceOf(program, declared);
            if (name == sourceName)
                throw new SuiteHarnessException($"its declared file {declared} has the name the harness gives its source");
            byte[] bytes = Named(program, declared, p => SuiteSource.Bytes(program, p));
            string to = Path.Combine(work, name);
            Directory.CreateDirectory(Path.GetDirectoryName(to)!);
            File.WriteAllBytes(to, bytes);
            companions[name] = bytes;
        }
        string compileDir = Path.Combine(work, "compile");
        Directory.CreateDirectory(compileDir);
        return CompiledProgramCache.StageSource(Path.Combine(compileDir, sourceName),
            Named(program, program.Source, p => SuiteSource.Text(program, p)), companions);
    }

    /// <summary>Where a declared file lies in the working directory: at its place beside the test's source, as <c>run.py</c>'s <c>staged</c>.</summary>
    private static string PlaceOf(ISuiteProgram program, string declared) =>
        Path.GetRelativePath(Path.GetDirectoryName(program.Source)!, declared).Replace('\\', '/');

    /// <summary>What <paramref name="read"/> gives of a file of <paramref name="program"/> with the adapter's names written over its placeholders; one
    /// that cannot hold them is a harness problem.</summary>
    private static T Named<T>(ISuiteProgram program, string path, Func<string, T> read)
    {
        try
        {
            return read(path);
        }
        catch (ArgumentException e)
        {
            throw new SuiteHarnessException($"its {(path == program.Source ? "source" : $"declared file {path}")} cannot hold the adapter's implementor-names: {e.Message}");
        }
    }

    /// <summary>The compile of <paramref name="source"/> the adapter's <c>compile</c> (or, with <paramref name="strict"/>,
    /// its <c>flag</c>: the warning mechanism of §2023:4.2.2 and §2023:4.2.10 invoked) makes: the edition, the test's reference format, the
    /// source's own directory as the copy library, and a Wise Owl test's Wise Owl compile options. A test whose options say what is accepted or
    /// flagged is compiled as they say.</summary>
    private static CompilerDriver.Options Options(string source, string dll, string edition, string sourceFormat,
        bool strict, IReadOnlyDictionary<string, string> wiseOwlOptions)
    {
        if (!ClosedSetOption<InitialReferenceFormat>.TryParse(sourceFormat, out InitialReferenceFormat format))
            throw new SuiteHarnessException($"source-format '{sourceFormat}' is not one of fixed, free");
        // No listing, though the command writes one by default where the edition requires it (§1985:IV.7.1): a listing's heading reads the
        // compile clock, and a compilation that reads the clock is never stored (CompiledProgramCache.Cacheability), so the default listing
        // would make every 85 compile of every gate cold, and no verdict reads it. The runner-drift replay has the COMMAND make each such
        // compile instead (RunnerReplay.CommandCompiles), so the listing path is still compiled and judged for every test.
        var acceptance = strict && !AcceptanceOptions.Any(wiseOwlOptions.ContainsKey) ? Acceptance.Strict : Acceptance.Default;
        return WithWiseOwlOptions(new CompilerDriver.Options(source, EditionInfo.Of(int.Parse(edition, CultureInfo.InvariantCulture), acceptance), dll, CopyPaths: [Path.GetDirectoryName(source)!],
            SourceFormat: format), wiseOwlOptions);
    }

    /// <summary>Compile through the cache. A thrown exception is the compiler's crash, returned as text with its stack,
    /// so the NO VERDICT it becomes names where the compiler failed. With <paramref name="seen"/>, the compile is recorded as
    /// the adapter's <paramref name="operation"/> on the source of test <paramref name="id"/> (what the command prints and exits with),
    /// whichever way it ended.</summary>
    private static (CompilerDriver.Result? Result, string? Crash) Compile(CompilerDriver.Options options, SuiteObservation? seen,
        string operation, string id)
    {
        CompilerDriver.Result result;
        try { result = CompiledProgramCache.Compile(options); }
        catch (HarnessNonObservationException)
        {
            seen?.Hung(id, operation, options);
            throw;
        }
        catch (Exception e) when (e is not OutOfMemoryException)
        {
            seen?.Crashed(id, operation, options, e);
            return (null, e.ToString());
        }
        seen?.Compiled(id, operation, options, result);
        // The compiler's report of its own fault (the C# it generated does not build, exit 70) is a crash, as the adapter has it
        // (wiseowl.json `crash-exit-codes`, DESIGN-conformance-suite §5): NO VERDICT, never FAIL.
        return result.Status == CompilerDriver.Outcome.BackendError ? (null, FirstLines(result.Diagnostics.Errors())) : (result, null);
    }

    /// <summary>The Wise Owl compile options that say what is made of a nonstandard use.</summary>
    private static readonly string[] AcceptanceOptions = ["compat", "permissive", "flag-extensions"];

    /// <summary>A Wise Owl test's Wise Owl compile options (<c>wiseowl/options/</c>, which the generator validates),
    /// applied as the <c>cobol</c> command's <c>--sign-encoding</c>, <c>--numeric-display</c>, <c>--permissive</c>, <c>--compat</c>, <c>--flag-extensions</c>, <c>--repository-update</c>, <c>--repository-check</c>, <c>--repository-definitions</c>, <c>--conformance-checking</c>, <c>--listing</c> and (a build step's alone) <c>--std</c>
    /// apply them.</summary>
    private static CompilerDriver.Options WithWiseOwlOptions(CompilerDriver.Options options,
        IReadOnlyDictionary<string, string> wiseOwlOptions)
    {
        foreach (var (key, value) in wiseOwlOptions)
        {
            options = key switch
            {
                "sign-encoding" => ClosedSetOption<WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding>.TryParse(value, out var encoding)
                    ? options with { SignEncoding = encoding }
                    : throw new SuiteHarnessException($"sign-encoding '{value}' is not one of "
                        + string.Join(", ", ClosedSetOption<WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding>.Spellings)),
                "numeric-display" => ClosedSetOption<WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm>.TryParse(value, out var form)
                    ? options with { NumericDisplay = form }
                    : throw new SuiteHarnessException($"numeric-display '{value}' is not one of "
                        + string.Join(", ", ClosedSetOption<WiseOwl.Cobol.Compiler.Binding.Model.NumericDisplayForm>.Spellings)),
                "compat" => ClosedSetOption<CompatibilityMode>.TryParse(value, out var mode)
                    ? options with { Edition = EditionInfo.Of(options.Edition.Year, options.Edition.Acceptance, mode) }
                    : throw new SuiteHarnessException($"compat '{value}' is not one of " + string.Join(", ", ClosedSetOption<CompatibilityMode>.Spellings)),
                "permissive" => value == "on" ? options with { Edition = EditionInfo.Of(options.Edition.Year, Acceptance.Permissive, options.Edition.Compatibility) } : options,
                "flag-extensions" => options with { FlagExtensions = value == "on" },
                "repository-update" => options with { RepositoryUpdate = value == "on" },
                "repository-check" => options with { RepositoryCheck = value == "on" },
                "repository-definitions" => options with { RepositoryDefinitions = value == "on" },
                "conformance-checking" => options with { ConformanceChecking = value == "on" },
                // the text listing at its default destination, the assembly's path without its extension: <id>.lst in the run
                // directory, where the program may read it (kb/Work PB5926)
                "listing" => options with { Listing = value == "on" ? new WiseOwl.Cobol.Listing.ListingRequest() : null },
                "std" => options with { Edition = EditionInfo.Of(int.Parse(value, CultureInfo.InvariantCulture), options.Edition.Acceptance, options.Edition.Compatibility) },   // a build step's own edition (generate.py STEP_EDITION_OPTION)
                _ => throw new SuiteHarnessException($"'{key}' is not a Wise Owl compile option"),
            };
        }
        return options;
    }

    /// <summary>Each diagnostic the compile reported at a line of <paramref name="program"/>, its source or a file it declares, by line, read from
    /// what the <c>cobol</c> command prints (its compile-time output, its warnings and its errors) with the adapter's pattern.</summary>
    private static Diagnostic[] Diagnostics(CompilerDriver.Result result, ISuiteProgram program)
    {
        IEnumerable<string> printed = result.CompileOutput.Select(c => c.Text).Concat(result.Diagnostics.Warnings().Concat(result.Diagnostics.Errors()).Select(d => d.ToString()))
            .SelectMany(text => text.ReplaceLineEndings("\n").Split('\n'));
        return [.. printed.Select(l => ReadDiagnostic(l, program)).OfType<Diagnostic>().OrderBy(d => d.Line)
            .ThenBy(d => d.Kind.Severity, StringComparer.Ordinal).ThenBy(d => d.Kind.Code, StringComparer.Ordinal).ThenBy(d => d.File, StringComparer.Ordinal)];
    }

    /// <summary>The diagnostic at a line of <paramref name="program"/> that one printed line reports, read with the adapter's pattern;
    /// null for a line that is no diagnostic or one of another file.</summary>
    internal static Diagnostic? ReadDiagnostic(string printed, ISuiteProgram program)
    {
        var m = ConformanceSuite.Diagnostic.Match(printed);
        if (!m.Success) return null;
        var file = m.Groups["file"];
        if ((file.Success ? FileOf(file.Value, program) : "") is not { } named) return null;
        return new Diagnostic(int.Parse(m.Groups["line"].Value, CultureInfo.InvariantCulture),
            new DiagnosticKind(m.Groups["severity"].Value, m.Groups["code"].Value), named);   // empty for a group the pattern does not have
    }

    /// <summary>The file of <paramref name="program"/> a diagnostic names, as <c>run.py</c>'s <c>file_of</c>: empty for its source, a declared file by
    /// its place beside it, null for another. The longest place the reported path ends in is meant.</summary>
    private static string? FileOf(string reported, ISuiteProgram program)
    {
        static string[] Parts(string path) => path.Replace('\\', '/').Split('/', StringSplitOptions.RemoveEmptyEntries);
        string[] written = Parts(reported.Trim());
        string source = program.Id + ".cob";
        string? named = program.Files.Select(f => PlaceOf(program, f)).Prepend(source)
            .Where(p => Parts(p) is var parts && written.TakeLast(parts.Length).SequenceEqual(parts, StringComparer.OrdinalIgnoreCase))
            .MaxBy(p => Parts(p).Length);
        return named == source ? "" : named;
    }

    private static string FirstLines(IReadOnlyList<Frontend.Diagnostics.Diagnostic> diagnostics)
    {
        string joined = string.Join(" | ", diagnostics.SelectMany(d => d.ToString().Split('\n')).Select(l => l.Trim()).Where(l => l.Length > 0).Take(3));
        return joined.Length == 0 ? "no output" : joined[..Math.Min(joined.Length, 400)];
    }

    /// <summary>What ends a run of printed characters on a terminal: a control sequence (ISO/IEC 6429) or a control character.</summary>
    [GeneratedRegex(@"\x1b\[[0-?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)|\x1b[ -/]*[0-~]|[\x00-\x1f\x7f]")]
    private static partial Regex TerminalControl();

    /// <summary>How a normalized output fails the expected one, or null where it holds: the one comparison of the runner, the same as
    /// <c>run.py</c>'s <c>difference()</c>, both held to <c>conformance-suite/harness/normalization-fixture.json</c>
    /// (<see cref="OutputComparisonTests"/>). <see cref="OutputComparison.Exact"/>: the two texts are equal.
    /// <see cref="OutputComparison.ResultLines"/>: each line of the expected output that is not blank is found, in the order of the
    /// file, as a whole run of printed characters between two controls of the terminal, the spaces at its two ends apart.</summary>
    internal static string? Difference(string expected, string actual, string expectedPath,
        OutputComparison comparison = OutputComparison.Exact, string what = "the output")
    {
        string[] want = expected.Split('\n'), got = actual.Split('\n');
        if (comparison == OutputComparison.ResultLines)
        {
            string[] runs = [.. TerminalControl().Split(actual).Select(run => run.Trim(' '))];
            int next = 0;
            bool judged = false;
            for (int i = 0; i < want.Length; i++)
            {
                string line = want[i].Trim(' ');
                if (line.Length == 0) continue;
                judged = true;
                int at = Array.IndexOf(runs, line, next);
                if (at < 0) return $"{what} does not hold line {i + 1} of {expectedPath} in its place: '{Clip(want[i])}'";
                next = at + 1;
            }
            return judged ? null : $"{expectedPath} holds no result line, so {what} cannot be judged";
        }
        for (int i = 0; i < Math.Max(want.Length, got.Length); i++)
        {
            string w = i < want.Length ? want[i] : "<end of output>";
            string g = i < got.Length ? got[i] : "<end of output>";
            if (w != g)
                return $"{what} differs from {expectedPath} at line {i + 1}: expected '{Clip(w)}', got '{Clip(g)}'";
        }
        return null;

        static string Clip(string s) => s.Length <= 160 ? s : s[..160];
    }
}

/// <summary>The harness could not run a test (a manifest or file problem): its verdict is NO VERDICT.</summary>
internal sealed class SuiteHarnessException(string message) : Exception(message);
