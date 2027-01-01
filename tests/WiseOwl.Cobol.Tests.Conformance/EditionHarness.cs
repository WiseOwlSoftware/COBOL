// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE per-edition compile/diagnostic harness (VERSION_TEST_MATRIX_DESIGN.md Phase 1): compile a source text or a
/// NIST program AS a specific ISO edition (the four-compilers-in-one mission — <c>--std 85|2002|2014|2023</c>) and
/// inspect the outcome. Every edition-targeted test goes through here so the matrix, the continuity sweep, and the
/// (future) negative corpus share ONE compile path and ONE diagnostic-assertion idiom.
/// </summary>
public static class EditionHarness
{
    /// <summary>The supported ISO editions, in order.</summary>
    public static readonly int[] Editions = [85, 2002, 2014, 2023];

    /// <summary>Compile <paramref name="source"/> targeting <paramref name="edition"/> on either severity axis
    /// (P2.7): returns success plus BOTH channels — the failing errors and the non-failing warnings (permissive
    /// removals, 0903 flags). <paramref name="copybooks"/> (file name → library text), when given, is staged beside
    /// the program and that directory is named as a <c>--copy</c> search path, as a user names theirs (the default
    /// COBOL library never includes the source file's own directory — DOC-A.1-40). <paramref name="format"/>
    /// is the reference format the text is written in (<see cref="TestSourceFormat"/>: free form unless the test says fixed).
    /// <paramref name="suppress"/> is the command line's <c>--suppress</c> names;
    /// <paramref name="conformanceChecking"/> is its <c>--conformance-checking</c>.</summary>
    public static (bool Ok, IReadOnlyList<Diagnostic> Errors, IReadOnlyList<Diagnostic> Warnings) CompileFull(
        string source, int edition, bool permissive = false, IReadOnlyDictionary<string, string>? copybooks = null,
        bool flagExtensions = false, InitialReferenceFormat format = TestSourceFormat.Inline,
        IReadOnlyList<string>? suppress = null, bool conformanceChecking = true) =>
        CompileFull(source, EditionInfo.Of(edition, permissive), copybooks, flagExtensions, format, suppress, conformanceChecking);

    /// <summary><see cref="CompileFull(string, int, bool, IReadOnlyDictionary{string, string}?, bool, InitialReferenceFormat, IReadOnlyList{string}?, bool)"/> for
    /// an edition that says what is accepted beyond it: <see cref="Strict"/> where a test asks for the refusal of source that a relaxed rule accepts.</summary>
    public static (bool Ok, IReadOnlyList<Diagnostic> Errors, IReadOnlyList<Diagnostic> Warnings) CompileFull(
        string source, EditionInfo edition, IReadOnlyDictionary<string, string>? copybooks = null,
        bool flagExtensions = false, InitialReferenceFormat format = TestSourceFormat.Inline,
        IReadOnlyList<string>? suppress = null, bool conformanceChecking = true) =>
        CompileStaged(source, edition, copybooks, flagExtensions, static (_, r) => Outcome(r), format, suppress, conformanceChecking);

    /// <summary>The edition under <c>--strict</c>.</summary>
    public static EditionInfo Strict(int edition) => EditionInfo.Of(edition, Acceptance.Strict);

    /// <summary>
    /// THE staging-and-compile path every source-text compile of this harness takes: stage
    /// <paramref name="source"/> (and its copybooks) in a fresh directory, compile it at <paramref name="edition"/>,
    /// and hand the staging directory and the WHOLE driver result to <paramref name="observe"/> BEFORE the directory
    /// is removed — so a caller that needs more than the verdict (the architecture review's oracle reads the emitted
    /// <c>.g.cs</c>) observes the very compile the tests assert on, not a re-implementation of it.
    /// </summary>
    internal static T CompileStaged<T>(string source, EditionInfo edition,
        IReadOnlyDictionary<string, string>? copybooks, bool flagExtensions,
        Func<string, CompilerDriver.Result, T> observe, InitialReferenceFormat format = TestSourceFormat.Inline,
        IReadOnlyList<string>? suppress = null, bool conformanceChecking = true)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Ed_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            src = CompiledProgramCache.StageSource(src, source,   // copybooks staged WITH it
                copybooks?.ToDictionary(c => c.Key, c => Encoding.UTF8.GetBytes(c.Value), StringComparer.Ordinal));
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(
                src, edition, Path.Combine(dir, "prog.dll"),
                CopyPaths: copybooks is null ? null : [Path.GetDirectoryName(src)!], SourceFormat: format,
                FlagExtensions: flagExtensions, Suppress: suppress, ConformanceChecking: conformanceChecking));
            return observe(dir, r);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The harness's verdict of one compile: success, the failing errors (a failure that carries no error
    /// reports its status), and the non-failing warnings.</summary>
    private static (bool Ok, IReadOnlyList<Diagnostic> Errors, IReadOnlyList<Diagnostic> Warnings) Outcome(
        CompilerDriver.Result r) =>
        (r.Success, r.Success ? [] : [.. r.Diagnostics.Errors().DefaultIfEmpty(Diagnostic.OfTheHost($"status {r.Status}"))], r.Diagnostics.Warnings());

    /// <summary>Compile <paramref name="source"/> targeting <paramref name="edition"/> with no option; returns success
    /// and the errors (empty on success).</summary>
    public static (bool Ok, IReadOnlyList<Diagnostic> Diagnostics) Compile(string source, int edition,
        IReadOnlyDictionary<string, string>? copybooks = null, InitialReferenceFormat format = TestSourceFormat.Inline) =>
        Compile(source, EditionInfo.Of(edition), copybooks, format);

    /// <summary><see cref="Compile(string, int, IReadOnlyDictionary{string, string}?, InitialReferenceFormat)"/> for an edition that says what is accepted beyond it.</summary>
    public static (bool Ok, IReadOnlyList<Diagnostic> Diagnostics) Compile(string source, EditionInfo edition,
        IReadOnlyDictionary<string, string>? copybooks = null, InitialReferenceFormat format = TestSourceFormat.Inline)
    {
        var (ok, errors, _) = CompileFull(source, edition, copybooks: copybooks, format: format);
        return (ok, errors);
    }

    /// <summary>Compile a NIST CCVS program (X-card preprocessing applied) targeting <paramref name="edition"/>,
    /// optionally on the permissive axis (the INV-1 continuity legs at ≥2002 run permissive — the §10 #1
    /// migration posture — once removal gating exists).</summary>
    public static (bool Ok, IReadOnlyList<Diagnostic> Diagnostics) CompileNist(
        string testName, int edition, bool permissive = false, bool checkOnly = false) =>
        CompileNistObserved(testName, edition, permissive, checkOnly, static (_, r) =>
        {
            var (ok, errors, _) = Outcome(r);
            return (ok, errors);
        });

    /// <summary>The NIST arm of <see cref="CompileStaged{T}"/>: compile the CCVS program at
    /// <paramref name="edition"/> in a fresh output directory and hand that directory and the whole driver result to
    /// <paramref name="observe"/> before the directory is removed. <paramref name="checkOnly"/> = parse +
    /// edition-validate + bind (NO Roslyn backend) — the compile VERDICT is settled pre-backend, so the INV-1
    /// continuity sweep uses it (the ~29-min→&lt;1-min speedup, DEVLOG 627).</summary>
    internal static T CompileNistObserved<T>(string testName, int edition, bool permissive, bool checkOnly,
        Func<string, CompilerDriver.Result, T> observe)
    {
        var options = CorpusManifest.CompileOptions(testName, "", edition, permissive, checkOnly);
        if (!File.Exists(options.SourcePath))
            throw new FileNotFoundException($"NIST source not found: {options.SourcePath}", options.SourcePath);
        string dir = ScratchDirectory.Create("WiseOwlCobol_Ed_");
        try
        {
            return observe(dir, CompiledProgramCache.Compile(options with { OutputPath = Path.Combine(dir, testName + ".dll") }));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile <paramref name="source"/> at <paramref name="edition"/> AND run it, returning the program's
    /// stdout — the INV-3 behavior-variant path (does the SAME source produce different OUTPUT across editions?).
    /// Uses the shared <see cref="CutRunner"/> (the golden-runner's execution path).</summary>
    public static (bool Ok, string Stdout, string Detail) CompileAndRun(string source, int edition, bool permissive = false,
        InitialReferenceFormat format = TestSourceFormat.Inline)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Run_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            src = CompiledProgramCache.StageSource(src, source);
            string dll = Path.Combine(dir, "prog.dll");
            var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition, permissive), dll, SourceFormat: format));
            if (!r.Success) return (false, "", $"[compile] {r.Status}: {string.Join("\n", r.Diagnostics.Errors())}");
            return CutRunner.Run(dll, dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The diagnostics of compiling <paramref name="source"/> at <paramref name="edition"/> (empty when it
    /// compiles clean).</summary>
    public static IReadOnlyList<Diagnostic> GetDiagnostics(string source, int edition) => Compile(source, edition).Diagnostics;

    /// <inheritdoc cref="GetDiagnostics(string, int)"/>
    public static IReadOnlyList<Diagnostic> GetDiagnostics(string source, EditionInfo edition) => Compile(source, edition).Diagnostics;

    /// <summary>Assert some diagnostic contains <paramref name="expectedSubstring"/> (case-insensitive). The negative
    /// corpus asserts the QUALITY of a rejection this way — e.g. that a too-new construct's diagnostic names the
    /// required edition — per the matrix's reject cells. (Until the EditionValidator lands, grammar-gate rejections
    /// are generic parse errors; rows assert content only once their diagnostic is implemented.)</summary>
    public static void AssertHasDiagnostic(IEnumerable<Diagnostic> diagnostics, string expectedSubstring)
    {
        var all = diagnostics.ToList();
        Assert.True(all.Any(d => d.ToString().Contains(expectedSubstring, StringComparison.OrdinalIgnoreCase)),
            $"expected a diagnostic containing '{expectedSubstring}'; got:\n{string.Join("\n", all.Select(d => d.ToString()).DefaultIfEmpty("(none)"))}");
    }

    /// <summary>A diagnostic line whose producer named no construct: it has no <c>file(line,col): </c> prefix, or it is located at the
    /// first character of the text (<see cref="DiagnosticCursor.StartOfText"/>), where the binder's sink puts a report made with no cursor.
    /// No case of the suite has a construct there: each begins with its header comment. The report of that comment itself, a nonstandard use at 85
    /// (<see cref="ExtensionIds.CommentLineBeforeIdentificationHeader"/>), is at its place there. COBOL5434 and COBOL5435 are about the encoding
    /// of the file, and its first character is their place.</summary>
    private static readonly System.Text.RegularExpressions.Regex UnpositionedDiagnostic =
        new(@"^\s*(.*\(1,1\): )?(error|warning) (?!COBOL543[45]:)COBOL\d{4}:", System.Text.RegularExpressions.RegexOptions.Compiled);

    /// <summary>⛔ EVERY DIAGNOSTIC OF A REFUSED PROGRAM NAMES THE FILE AND LINE THE USER EDITS (the cursor rule). A diagnostic is positioned by the cursor a walker sets
    /// (<c>edition.At(context)</c>); a producer that runs outside every walker — a group-level pass, a post-build
    /// resolver — prints it at the start of the text unless it sets the cursor itself, and nothing else notices: the type that carries
    /// the diagnostic (<c>EditionDiagnostic</c>) cannot hold a location. This is the net that does: asked of every
    /// refusal of <c>conformance-suite/wiseowl/diagnostics.json</c> at every edition it names, so the next producer
    /// that forgets its position fails HERE, at the first program that exercises it.</summary>
    public static void AssertEveryDiagnosticPositioned(IEnumerable<Diagnostic> diagnostics, string subject)
    {
        var bare = diagnostics.Where(d => d.NonstandardUse != ExtensionIds.CommentLineBeforeIdentificationHeader && UnpositionedDiagnostic.IsMatch(d.ToString())).ToList();
        Assert.True(bare.Count == 0,
            $"{subject}: {bare.Count} diagnostic(s) name no construct's file(line,col) — the producer runs outside every cursor-"
            + "setting walker and shall position the sink itself (edition.At(context)):\n" + string.Join("\n", bare));
    }

    /// <summary>Assert NO diagnostic contains <paramref name="substring"/> (P2.7 — e.g. a permissive compile of
    /// a construct the edition still HAS must not carry its removal warning).</summary>
    public static void AssertNoDiagnostic(IEnumerable<Diagnostic> diagnostics, string substring)
    {
        var hit = diagnostics.FirstOrDefault(d => d.ToString().Contains(substring, StringComparison.OrdinalIgnoreCase));
        Assert.True(hit is null, $"expected NO diagnostic containing '{substring}' but found: {hit}");
    }
}
