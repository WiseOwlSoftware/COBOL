// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.IO.Compression;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Cli;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil;                     // IlUnstoredLocals (linked)

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE CONTENT-ADDRESSED COMPILED-PROGRAM CACHE of the Conformance runner
/// (<c>docs/rearchitecture/DESIGN-test-build-ci.md</c> §3.12). EVERY compilation this assembly performs goes through
/// <see cref="Compile"/> (<c>CompiledProgramCacheDriftTests</c> forbids a direct <c>CompilerDriver.Compile</c>
/// anywhere else in it), so a re-gate after a TEST-ONLY fix — a probe template, a stale test-ref, a pinned
/// expectation — reuses every compiled program instead of recompiling ~7,900 of them. A hit still RUNS the program:
/// runtime behaviour is what the cases check, and only the compile is skipped.
/// <para><b>Correctness never depends on the cache.</b> The key is everything the compiler's output depends on,
/// in three parts: (1) the COMPILER'S OWN BITS — a hash of every non-framework assembly in the compiler's reference
/// closure, plus the exact shared-framework build, the current culture and the working directory
/// (<see cref="ToolFingerprintOf"/>, over the selected back end's closure); (2) the selected back end and EVERY <see cref="CompilerDriver.Options"/> property, rendered by
/// reflection so a new option is keyed the day it is added (<see cref="PrimaryKey"/>); (3) the compilation's
/// AMBIENT inputs as the compiler itself recorded them (<see cref="CompilerDriver.Result.Inputs"/> — each file it
/// read with its content hash, each path it probed and the answer, each environment variable a directive read),
/// re-verified on every lookup. A compilation that read the CLOCK (WHEN-COMPILED) is never stored, and neither is a
/// backend failure. Any compiler or runtime change therefore misses everywhere.</para>
/// <para><b>Switch.</b> <c>WISEOWL_COBOL_COMPILE_CACHE=off</c> disables it; <c>=on</c> forces it on. Unset, it is ON —
/// except under CI (<c>CI</c> set), which runs COLD (an owner decision is pending). <c>WISEOWL_COBOL_COMPILE_CACHE_DIR</c> relocates the
/// store (default: <c>.cache/compiled-programs</c> under THIS worktree's root, git-ignored, so parallel worktrees
/// never share a store and a removed worktree takes its store with it); <c>WISEOWL_COBOL_COMPILE_CACHE_MAX_MB</c> caps it
/// (default 4096; least-recently-used entries are evicted once per test process).</para>
/// </summary>
internal static class CompiledProgramCache
{
    internal const string SwitchVariable = "WISEOWL_COBOL_COMPILE_CACHE";
    internal const string DirVariable = "WISEOWL_COBOL_COMPILE_CACHE_DIR";
    internal const string MaxMbVariable = "WISEOWL_COBOL_COMPILE_CACHE_MAX_MB";

    /// <summary>The back end a compile through the cache uses when the caller names none: the one the command line selects without <c>--backend</c> (kb/Work PB6855,
    /// <c>BackendSelection</c>): <c>WISEOWL_COBOL_BACKEND</c> when it is set, else auto. A value that names no back end fails the host loudly, as it fails the command line, so
    /// the in-process compile and the command <c>run.py</c> builds (RunnerReplay) read the one variable the same way.</summary>
    internal static BackendId DefaultBackend { get; } =
        BackendSelection.Resolve(null, out string? problem) ?? throw new InvalidOperationException(problem);

    /// <summary>Bumped whenever the entry layout or the key recipe changes — an old store then misses whole.</summary>
    private const int FormatVersion = 8;   // 2: an entry carries the compilation's own output; 3: whether the assembly is a library; 4: the diagnostics' records (DESIGN-listing.md section 6.3); 5: each record's edition flag (section 6.11); 6: each record's catalog descriptor, so a cache hit hands a test the record a compile does; 7: the runtime beside the program is recorded with no blob (it is deployed by the compiler's rule, never decoded); 8: the key line is the back end's composition, which names a composite's parts, its admission floor and the family statuses it reads (kb/Work PB6855)

    /// <summary>Whether this process uses the cache (see the class remarks).</summary>
    internal static bool Enabled { get; } =
        ResolveEnabled(Environment.GetEnvironmentVariable(SwitchVariable), Environment.GetEnvironmentVariable("CI"));

    /// <summary>A scope in which <see cref="Compile"/> compiles for real and takes nothing from the store:
    /// the architecture oracle's whole-text observations (<c>capture</c>, <c>parse</c> and the censuses) observe the COMPILER, and
    /// the emit tree and the IL a stored result lacks are part of them. The program differential's digests do not need them, and
    /// they observe a stored result as a fresh compile's (<see cref="ArchOracle.OracleCase.Digest"/>). Staging
    /// (<see cref="StageSource"/>) is unchanged: its directory is named by the staged content alone.</summary>
    internal static IDisposable Cold(bool emitTree = false)
    {
        bool outer = s_cold.Value, outerTree = s_emitTree.Value;
        s_cold.Value = true;
        s_emitTree.Value = emitTree;
        return new Restore(() => { s_cold.Value = outer; s_emitTree.Value = outerTree; });
    }

    private static readonly AsyncLocal<bool> s_cold = new();

    /// <summary>Whether a cold compile also asks the back end that prints C# (csharp, or auto, the default) for the emit tree file (<c>--emit-tree</c>, kb/Work PB6848), which the
    /// architecture oracle hashes as its TreeHash (kb/Work PB6856). Only a cold scope sets it, so nothing stored or replayed ever carries
    /// the file and the entry layout is unchanged.</summary>
    private static readonly AsyncLocal<bool> s_emitTree = new();

    /// <summary>Whether the enclosing <see cref="Cold"/> scope asked for the emit tree: the architecture oracle's whole observation, which
    /// also hashes the assembly's IL (<see cref="ArchOracle.Observe(string, CompilerDriver.Result)"/>). Outside it a compile is observed
    /// for its C#, diagnostics and program bytes alone.</summary>
    internal static bool AsksEmitTree => s_emitTree.Value;

    private sealed class Restore(Action undo) : IDisposable
    {
        public void Dispose() => undo();
    }

    /// <summary>Where <see cref="StageSource"/> stages a source and its companions when the store is on: each in a directory
    /// named by the hash of exactly that content (the source text, its name and every companion's bytes), so a file read
    /// there is the compile's own staged input and never an ambient one (<c>ArchOracle.Ambient</c>).</summary>
    internal static string StagedRoot => Path.Combine(Root, "src");

    /// <summary>The store's root directory.</summary>
    internal static string Root { get; } =
        Environment.GetEnvironmentVariable(DirVariable) is { Length: > 0 } dir
            ? Path.GetFullPath(dir)
            : TestRepo.At(".cache", "compiled-programs");

    /// <summary>The switch's decision table: an explicit <c>on</c>/<c>off</c> wins; unset means ON outside CI.</summary>
    internal static bool ResolveEnabled(string? switchValue, string? ci) =>
        switchValue?.Trim().ToLowerInvariant() switch
        {
            "off" or "0" or "false" or "no" => false,
            "on" or "1" or "true" or "yes" => true,
            _ => string.IsNullOrEmpty(ci),
        };

    private static int s_hits, s_misses, s_stored, s_uncacheable;
    private static long s_compileTicks;

    /// <summary>Compile through the cache: a verified hit materializes the stored outputs where the compiler would
    /// have written them and returns the stored result; anything else compiles for real (and stores what it may).
    /// Result-equivalent to <see cref="CompilerDriver.Compile"/> for every caller: a hit's <see cref="CompilerDriver.Result.Inputs"/>
    /// is the record the first compile made, which this lookup has just verified (<see cref="CompilationInputs.Replayed"/>).</summary>
    /// <para>The program is compiled by the back end <paramref name="backend"/> names (null: <see cref="DefaultBackend"/>; kb/Work PB6834), constructed as the
    /// command line constructs it (<see cref="Backends.Create"/>); the key carries it, so one source compiled by two back ends
    /// is two entries.</para>
    public static CompilerDriver.Result Compile(CompilerDriver.Options options, BackendId? backend = null)
    {
        if (!Enabled || s_cold.Value) return CompileCold(options, backend);
        EnsureMaintained();
        return CompileThrough(options, Root, backend).Result;
    }

    /// <summary>The cache proper, over an explicit store <paramref name="root"/> — <see cref="Compile"/> passes
    /// <see cref="Root"/>; the drift tests pass a private one, so they exercise the cache even where it is OFF.
    /// <c>Hit</c> says whether the result came from the store.</summary>
    internal static (CompilerDriver.Result Result, bool Hit) CompileThrough(CompilerDriver.Options options, string root,
        BackendId? backend = null)
    {
        if (!File.Exists(options.SourcePath)) return (CompileCold(options, backend), false);
        string key;
        try { key = PrimaryKey(options, backend); }
        catch (IOException) { return (CompileCold(options, backend), false); }

        if (TryHit(root, key, options) is { } hit)
        {
            Interlocked.Increment(ref s_hits);
            return (hit, true);
        }

        Interlocked.Increment(ref s_misses);
        long start = System.Diagnostics.Stopwatch.GetTimestamp();
        var result = CompileCold(options, backend);
        Interlocked.Add(ref s_compileTicks, System.Diagnostics.Stopwatch.GetTimestamp() - start);
        if (Cacheability(result, options, backend) is null) TryStore(root, key, options, result);
        else Interlocked.Increment(ref s_uncacheable);
        return (result, false);
    }

    /// <summary>The real compiler, never the cache — for a test that must observe a fresh compilation (the cache's
    /// own drift tests). ⛔ The ONLY direct <see cref="CompilerDriver.Compile"/> call in this assembly.</summary>
    public static CompilerDriver.Result CompileCold(CompilerDriver.Options options, BackendId? backend = null)
    {
        var unrecorded = new List<string>();
        return Recorded(CompileWith(options with { UnrecordedReferences = unrecorded }, backend), unrecorded, options);
    }

    /// <summary><paramref name="result"/>, when every name of a data item that a bound statement of <paramref name="options"/>'s program writes
    /// was recorded by its bind. The rules that list where a data item may be referenced explicitly (§2023:13.18.60.3 SR8-SR10) are asked of
    /// that record (<c>ExplicitReferenceRules</c>), so a binder that finds an item and records nothing lets the reference pass in silence. Asked
    /// of every compile this assembly makes, so a case that reaches such a binder fails, naming the reference (kb/Work PB9354).</summary>
    private static CompilerDriver.Result Recorded(CompilerDriver.Result result, List<string> unrecorded, CompilerDriver.Options options) =>
        unrecorded.Count == 0 ? result : throw new InvalidOperationException(
            $"the bind of {options.SourcePath} recorded nothing for {unrecorded.Count} written name(s) of a data item, so no rule of where "
            + "the item may be referenced was asked of them; the binder that identifies the name records it (ResolvedOperands): "
            + string.Join("; ", unrecorded.Take(10)));

    private static CompilerDriver.Result CompileWith(CompilerDriver.Options options, BackendId? backend)
    {
        BackendId chosen = backend ?? s_census.Value?.Backend ?? DefaultBackend;
        // The CIL census (kb/Work PB6861) states the C# printer it compiles with itself, so it can hear what the compile lowered (TreePrinterBackend.Lowered).
        if (chosen == BackendId.CSharp && s_census.Value?.Lowered is { } lowered)
            return CompilerDriver.Compile(options, new RoslynBackend { Lowered = lowered });
        // The emit tree (Cold(emitTree: true), the architecture oracle's TreeHash, kb/Work PB6856) is written by the back ends that lower through it: csharp, and
        // auto, which is the cache's default (kb/Work PB6855) and prints by C# from the same tree. An explicit IL back end has none to write.
        return Stored(CompilerDriver.Compile(options, Backends.Create(chosen, emitTree: s_emitTree.Value && chosen is BackendId.CSharp or BackendId.Auto)), chosen);
    }

    /// <summary><paramref name="result"/>, when the image an IL back end wrote for it reads no local it never stores (<see cref="IlUnstoredLocals"/>, kb/Work PB8590). A program that does computes with a
    /// zero or a null, so its case fails here, naming the method, whether or not its expected output shows the value.</summary>
    private static CompilerDriver.Result Stored(CompilerDriver.Result result, BackendId backend)
    {
        if (backend is BackendId.CilCecil or BackendId.CilSrm && result is { Success: true, OutputDll: { } image } && File.Exists(image) && IlUnstoredLocals.Find(File.ReadAllBytes(image)) is { Count: > 0 } found)
            throw new InvalidOperationException($"the {backend} image {image} reads {found.Count} local(s) it never stores: {string.Join("; ", found.Take(10))}");
        return result;
    }

    /// <summary>A scope in which every cold compile that names no back end uses <paramref name="backend"/> (kb/Work PB6861): the CIL census compiles one case under each writer, so the
    /// case's own compile (its option builders and harness) is reused as it is and only the back end changes. <paramref name="lowered"/>, for the C# back end, is told what each compile
    /// lowered. Meaningful only inside <see cref="Cold"/>: a stored result is no compile by the named back end.</summary>
    internal static IDisposable Census(BackendId backend, Action<WiseOwl.Cobol.Lowering.LoweredProgram>? lowered = null)
    {
        var outer = s_census.Value;
        s_census.Value = new CensusScope(backend, lowered);
        return new Restore(() => s_census.Value = outer);
    }

    private sealed record CensusScope(BackendId Backend, Action<WiseOwl.Cobol.Lowering.LoweredProgram>? Lowered);

    private static readonly AsyncLocal<CensusScope?> s_census = new();

    /// <summary>The assemblies <see cref="CompilerClosure"/> walks from: the compiler (the front end, the binder, the driver) and
    /// the back end <see cref="CompileCold"/> hands it for <paramref name="backend"/>. The compiler references no back end
    /// (each back end, with its toolchain, is an assembly of its own), so a walk from the compiler alone
    /// would leave the back end unkeyed, and a back-end change would replay programs it does not emit. Only the SELECTED back
    /// end is walked: a change to another back end does not reach this one's output, so it does not miss here.</summary>
    private static Assembly[] ClosureRoots(BackendId backend) =>
        [typeof(CompilerDriver).Assembly, .. Backends.Create(backend).ClosureAssemblies];

    /// <summary>Place an in-memory program at a path that is STABLE across runs, so its compilation can hit. A
    /// harness that writes its source into a fresh random directory gets a different <c>SourcePath</c> — a
    /// different key — every run; here the directory is named by the content, so the same text lands at the same
    /// path every time, alone in its directory (a COPY search of the source directory therefore finds nothing but
    /// what the key recorded). The file keeps <paramref name="plannedPath"/>'s NAME. When the cache is OFF the text is
    /// written to <paramref name="plannedPath"/> itself, exactly as the harness always did, so a cold run keeps the
    /// historical layout. Returns the path to compile.
    /// <para>⛔ <paramref name="companions"/> (a copybook set the program COPYs from its own directory) are staged
    /// WITH the program, into the directory the program AND its companions name: they are part of
    /// the compile's input, and writing them into a directory named by the program text alone made every case
    /// that compiles the same program a second writer of the same file — the version matrix compiles one construct
    /// at four editions in parallel, and the loser read a half-written copybook ("being used by another process").
    /// Every file is placed write-if-absent through a temporary file and an atomic move, so a concurrent stager of
    /// the identical content never sees a partial file.</para>
    /// <para>A companion is its BYTES, never re-encoded text: a library text stored in UTF-16 or UTF-32 is what a
    /// conformance test of the compiler's reading of it witnesses. Its name is a path relative to the
    /// program's directory, so a library folder beside the program (<c>COPY X OF LIB</c>, a library-name's directory
    /// under DOC-A.1-40) is staged as one.</para></summary>
    public static string StageSource(string plannedPath, string sourceText,
        IReadOnlyDictionary<string, byte[]>? companions = null)
    {
        var others = companions?.OrderBy(c => c.Key, StringComparer.Ordinal).ToList() ?? [];
        byte[] source = Encoding.UTF8.GetBytes(sourceText);
        if (!Enabled)
        {
            File.WriteAllBytes(plannedPath, source);
            foreach (var (name, bytes) in others) WriteCompanion(Path.Combine(Path.GetDirectoryName(plannedPath)!, name), bytes);
            return plannedPath;
        }

        string fileName = Path.GetFileName(plannedPath);
        var identity = new StringBuilder(fileName).Append('\0').Append(sourceText);
        foreach (var (name, bytes) in others) identity.Append('\0').Append(name).Append('\0').Append(Sha256Hex(bytes));

        string dir = Path.Combine(StagedRoot, Sha256Hex(Encoding.UTF8.GetBytes(identity.ToString()))[..32]);
        string path = Path.Combine(dir, fileName);
        Directory.CreateDirectory(dir);
        StageFile(path, source);
        foreach (var (name, bytes) in others) StageFile(Path.Combine(dir, name), bytes);
        try { Directory.SetLastWriteTimeUtc(dir, DateTime.UtcNow); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        return path;

        static void WriteCompanion(string target, byte[] bytes)
        {
            Directory.CreateDirectory(Path.GetDirectoryName(target)!);
            File.WriteAllBytes(target, bytes);
        }

        static void StageFile(string target, byte[] bytes)
        {
            if (File.Exists(target)) return;
            Directory.CreateDirectory(Path.GetDirectoryName(target)!);
            string tmp = target + "." + Guid.NewGuid().ToString("N") + ".tmp";
            File.WriteAllBytes(tmp, bytes);
            try { File.Move(tmp, target); }
            catch (IOException) { FileHarness.TryDelete(tmp); }   // a concurrent stager placed the identical file first
        }
    }

    // ───────────────────────────── the key ─────────────────────────────

    /// <summary>The COMPILER'S OWN BITS: a SHA-256 over every non-framework assembly in the compiler's reference
    /// closure (<see cref="CompilerClosure"/> — the compiler, the C# back end, the front end, the editions table, the runtime the
    /// generated program is compiled against and deployed with, Roslyn, ANTLR), the exact shared-framework build
    /// the compiler runs on (it is also the reference set Roslyn compiles against and the version the packaged
    /// runtimeconfig names), the current culture and the working directory. Computed once per process and back end
    /// (<paramref name="backend"/>, whose own closure is walked: <see cref="ClosureRoots"/>).</summary>
    internal static string ToolFingerprintOf(BackendId backend) => s_tool[backend].Value;

    private static readonly IReadOnlyDictionary<BackendId, Lazy<string>> s_tool = Enum.GetValues<BackendId>().ToDictionary(
        b => b, b => new Lazy<string>(() => FingerprintOf(ToolFiles(b)), LazyThreadSafetyMode.ExecutionAndPublication));

    /// <summary>The files <see cref="ToolFingerprintOf"/> hashes: every assembly of <see cref="CompilerClosure"/> and
    /// the runtime the compiler compiles every program against and deploys beside it
    /// (<see cref="AssemblyPackager.RuntimePath"/>). That file is not the runtime loaded into this process: it is the
    /// ReadyToRun image for this platform (kb/Work PB2528), built from the same sources in Release, so a change that
    /// reaches only the image (a crossgen or Release-only build setting) would otherwise replay a stale one.</summary>
    internal static IReadOnlyList<string> ToolFiles(BackendId? backend = null) =>
        [.. CompilerClosure(backend).Select(a => a.Location).Append(AssemblyPackager.RuntimePath)
            .Append(typeof(Backends).Assembly.Location)   // the host that composes the back end (kb/Work PB6855, F8): its own bits, never its references, which name every back end
            .Concat(AssemblyPackager.ReferenceAssemblyPaths)
            .Distinct(StringComparer.OrdinalIgnoreCase)];

    /// <summary>The tool fingerprint over an explicit assembly set (the drift test flips a byte in a copy).</summary>
    internal static string FingerprintOf(IEnumerable<string> assemblyFiles)
    {
        var sb = new StringBuilder();
        foreach (string file in assemblyFiles.Order(StringComparer.OrdinalIgnoreCase))
            sb.Append(Path.GetFileName(file)).Append(' ').Append(Sha256Hex(File.ReadAllBytes(file))).Append('\n');
        sb.Append("framework ").Append(RuntimeInformation.FrameworkDescription).Append(' ')
          .Append(RuntimeEnvironment.GetRuntimeDirectory()).Append('\n');
        sb.Append("culture ").Append(CultureInfo.CurrentCulture.Name).Append('\n');
        sb.Append("cwd ").Append(Environment.CurrentDirectory).Append('\n');
        return Sha256Hex(Encoding.UTF8.GetBytes(sb.ToString()));
    }

    /// <summary>The compiler's reference closure outside the shared framework: <c>WiseOwl.Cobol.Compiler</c>, the back end
    /// <paramref name="backend"/> names (<see cref="ClosureRoots"/>) and every assembly they transitively reference that is not a framework assembly. Anything the compiler can execute is
    /// in here — <c>CompilationInputsDriftTests</c> forbids it loading code by name (<c>Assembly.Load*</c>).</summary>
    internal static IReadOnlyList<Assembly> CompilerClosure(BackendId? backend = null)
    {
        string framework = Path.GetFullPath(RuntimeEnvironment.GetRuntimeDirectory());
        var seen = new Dictionary<string, Assembly>(StringComparer.OrdinalIgnoreCase);
        var queue = new Queue<Assembly>(ClosureRoots(backend ?? DefaultBackend));
        while (queue.Count > 0)
        {
            var asm = queue.Dequeue();
            if (asm.IsDynamic || string.IsNullOrEmpty(asm.Location)) continue;
            if (Path.GetFullPath(asm.Location).StartsWith(framework, StringComparison.OrdinalIgnoreCase)) continue;
            if (!seen.TryAdd(asm.GetName().Name!, asm)) continue;
            foreach (var reference in asm.GetReferencedAssemblies())
            {
                Assembly loaded;
                try { loaded = Assembly.Load(reference); }
                catch (FileNotFoundException) { continue; }   // an optional dependency never shipped — nothing to run
                queue.Enqueue(loaded);
            }
        }
        return [.. seen.Values];
    }

    /// <summary>Everything the compiler's output depends on that is known BEFORE compiling: the format, the tool,
    /// the back end that compiles it (<paramref name="backend"/>, kb/Work PB6834), every option (reflected — see
    /// <see cref="KeyValue"/>) and the source's content hash. The ambient inputs
    /// only the compiler can name (copybooks, probes, environment) are recorded in the entry and verified on hit.</summary>
    internal static string PrimaryKey(CompilerDriver.Options options, BackendId? backend = null) =>
        Sha256Hex(Encoding.UTF8.GetBytes(KeyText(options, backend)));

    /// <summary>The text <see cref="PrimaryKey"/> hashes, line by line (a drift test reads the lines it must hold).</summary>
    internal static string KeyText(CompilerDriver.Options options, BackendId? backend = null)
    {
        var sb = new StringBuilder();
        sb.Append("format ").Append(FormatVersion).Append('\n');
        sb.Append("backend ").Append(Backends.Create(backend ?? DefaultBackend).Composition).Append('\n');
        sb.Append("tool ").Append(ToolFingerprintOf(backend ?? DefaultBackend)).Append('\n');
        foreach (var property in OptionProperties)
            sb.Append(property.Name).Append(' ').Append(KeyValue(property.Name, property.GetValue(options))).Append('\n');
        sb.Append("source ").Append(Sha256Hex(CompilationInputs.ReadShared(options.SourcePath))).Append('\n');
        return sb.ToString();
    }

    /// <summary>Every public instance property of <see cref="CompilerDriver.Options"/>, in a stable order — the key
    /// covers an option the day it is added, with no list here to forget to extend.</summary>
    internal static IReadOnlyList<PropertyInfo> OptionProperties { get; } =
        [.. typeof(CompilerDriver.Options).GetProperties(BindingFlags.Public | BindingFlags.Instance)
            .Where(p => p.GetIndexParameters().Length == 0 && p.Name != "EqualityContract")
            .OrderBy(p => p.Name, StringComparer.Ordinal)];

    /// <summary>One option's rendering in the key. <c>OutputPath</c> contributes only its FILE NAME (the assembly
    /// name): the output DIRECTORY does not reach the output — <c>CompiledProgramCacheDriftTests</c> compiles the
    /// same program into two directories and compares every byte — and keying it would make every harness's random
    /// run directory a miss. <c>SourcePath</c> is keyed in FULL: it reaches diagnostics and the COPY search. A
    /// property of a type with no rendering here THROWS, so a new kind of option cannot silently drop out.</summary>
    internal static string KeyValue(string name, object? value) => (name, value) switch
    {
        ("OutputPath", string path) => "name:" + Path.GetFileName(path),
        ("SourcePath", string path) => "path:" + Path.GetFullPath(path),
        (_, null) => "null",
        (_, string s) => "s:" + s,
        (_, bool or int or long or Enum) => value.GetType().Name + ":" + Convert.ToString(value, CultureInfo.InvariantCulture),
        (_, WiseOwl.Cobol.Editions.EditionInfo edition) => string.Create(CultureInfo.InvariantCulture,
            $"edition:{edition.Year}\u001f{edition.Permissive}"),
        (_, IEnumerable<string> list) => "[" + string.Join("\u001f", list) + "]",
        (_, WiseOwl.Cobol.Listing.ListingRequest listing) => string.Create(CultureInfo.InvariantCulture,
            $"listing:{listing.OutputBase ?? "null"}\u001f{listing.PageLength}\u001f{listing.PageWidth}"),
        _ => throw new NotSupportedException(
            $"CompilerDriver.Options.{name} is a {value.GetType()}, which the compiled-program cache key has no "
            + "rendering for — add one to CompiledProgramCache.KeyValue (kb/Work PB985) before the option ships."),
    };

    // ───────────────────────────── cacheability ─────────────────────────────

    /// <summary>Why <paramref name="result"/> must NOT be stored, or null when it may be.</summary>
    internal static string? Cacheability(CompilerDriver.Result result, CompilerDriver.Options options, BackendId? backend = null)
    {
        if (result.Status is not (CompilerDriver.Outcome.Success or CompilerDriver.Outcome.FrontendError
                or CompilerDriver.Outcome.BindError))
            return $"outcome {result.Status} is not cached";
        if (result.Inputs.ReadsCompilationTime)
            return "the compilation read the clock (WHEN-COMPILED) — its output is a function of WHEN it ran";
        if (result.Inputs.ReadsRepository)
            return "the compilation consulted the external repository — its output is a function of which assemblies a "
                + "directory listing found, which no recorded input replays (kb/Work PB2103)";
        string outDir = options.OutputDirectory()!;
        foreach (string file in result.OutputFiles)
            if (!string.Equals(Path.GetDirectoryName(Path.GetFullPath(file)), outDir, StringComparison.OrdinalIgnoreCase))
                return $"output {file} is outside the output directory";
        if (result.Success && !options.CheckOnly && ForeignReference(options.OutputDll(), backend) is { } foreign)
            return $"the program references {foreign}, an assembly outside the keyed compiler closure";
        return null;
    }

    /// <summary>The first assembly the produced program references that the key does NOT cover, or null. Roslyn
    /// compiles the program against every trusted-platform assembly of the test host — which includes the TEST
    /// assemblies, whose bits are deliberately not keyed (a test-only fix must hit). Binding to one of them would be
    /// the only way they could shape the output, and it would show up here as an assembly reference.</summary>
    internal static string? ForeignReference(string dllPath, BackendId? backend = null)
    {
        var allowed = s_closureNames[backend ?? DefaultBackend].Value;
        string framework = RuntimeEnvironment.GetRuntimeDirectory();
        using var stream = File.OpenRead(dllPath);
        using var pe = new PEReader(stream);
        var md = pe.GetMetadataReader();
        foreach (var handle in md.AssemblyReferences)
        {
            string name = md.GetString(md.GetAssemblyReference(handle).Name);
            if (allowed.Contains(name) || File.Exists(Path.Combine(framework, name + ".dll"))) continue;
            return name;
        }
        return null;
    }

    private static readonly IReadOnlyDictionary<BackendId, Lazy<HashSet<string>>> s_closureNames = Enum.GetValues<BackendId>().ToDictionary(
        b => b, b => new Lazy<HashSet<string>>(
            () => new HashSet<string>(CompilerClosure(b).Select(a => a.GetName().Name!), StringComparer.OrdinalIgnoreCase),
            LazyThreadSafetyMode.ExecutionAndPublication));


    // ───────────────────────────── the store ─────────────────────────────

    /// <summary>A stored compilation. <paramref name="CompileOutput"/> is what the compilation itself transferred
    /// (the DISPLAY directive's lines, ISO §2023:7.3.12.4 GR1): part of the result, so a hit replays it. <paramref name="Library"/>
    /// is the result's <see cref="CompilerDriver.Result.Library"/>; <paramref name="Diagnostics"/> its
    /// <see cref="CompilerDriver.Result.Diagnostics"/>.</summary>
    private sealed record Entry(int Format, string Status, List<string> Errors, List<string> Warnings,
        string? GeneratedSource, List<StoredFile> Files, List<ReadInput> Reads, List<InputProbe> Probes,
        List<EnvironmentRead> Environment, List<Frontend.Diagnostics.CompileOutputLine> CompileOutput, bool Library,
        List<StoredDiagnostic> Diagnostics);

    /// <summary>One <see cref="Frontend.Diagnostics.Diagnostic"/> as stored. A location's resultant line and frame
    /// (<see cref="Frontend.Common.SourceLocation.Frame"/>) are not: a frame names a line map of the process that compiled, and only a
    /// listing reads them, whose compilation reads the clock and is never stored (<see cref="Cacheability"/>). Its edition flag
    /// (<see cref="Frontend.Diagnostics.Diagnostic.Flag"/>) is, and so is its descriptor
    /// (<see cref="Frontend.Diagnostics.Diagnostic.Descriptor"/>), by its id: a cache hit that dropped it would hand a test a record with
    /// no descriptor, so <c>WarningSuppressionTests.TheTurnWarning_IsReportedWithoutTheOption</c> would pass on a fresh compile and
    /// fail on every later one.</summary>
    private sealed record StoredDiagnostic(string Code, Editions.Diagnostics.DiagnosticSeverity Severity, string Message,
        string? File, int Position, int Line, int Column, int SpanStart, int SpanLength, Editions.EditionFlag? Flag, string? DescriptorId)
    {
        /// <summary>The catalog descriptors by their stable id (<see cref="Editions.Diagnostics.DiagnosticDescriptor.Id"/>): several descriptors
        /// share a code, so a stored record names its descriptor by id and a cache hit resolves it here.</summary>
        private static readonly Dictionary<string, Editions.Diagnostics.DiagnosticDescriptor> s_descriptors =
            Editions.Diagnostics.DiagnosticCatalog.All.ToDictionary(d => d.Id, StringComparer.Ordinal);

        public static StoredDiagnostic Of(Frontend.Diagnostics.Diagnostic d) => new(d.Code, d.Severity, d.Message,
            d.Location?.FileName, d.Location?.Position ?? 0, d.Location?.Line ?? 0, d.Location?.Column ?? 0, d.Span.Start, d.Span.Length,
            d.Flag, d.Descriptor?.Id);

        public Frontend.Diagnostics.Diagnostic ToDiagnostic() => new(Code, Severity, Message,
            File is null ? null : new Frontend.Common.SourceLocation(File, Position, Line, Column),
            new Frontend.Common.TextSpan(SpanStart, SpanLength))
        { Flag = Flag, Descriptor = DescriptorId is null ? null : s_descriptors[DescriptorId] };
    }

    /// <summary>One output file of an entry. <paramref name="Blob"/> is null for the runtime beside the program: a hit deploys it by
    /// the compiler's own rule (<see cref="AssemblyPackager.DeployRuntime"/>), so a stored copy would be a blob no hit ever reads.</summary>
    private sealed record StoredFile(string Name, string? Blob);

    private static bool IsRuntime(string fileName) =>
        string.Equals(fileName, Path.GetFileName(AssemblyPackager.RuntimePath), StringComparison.OrdinalIgnoreCase);   // not a COBOL word: a file name

    private sealed record ReadInput(string Path, string Sha256);

    private static string EntryPath(string root, string key) => Path.Combine(root, "entries", key[..2], key + ".json");

    private static string BlobPath(string root, string sha) => Path.Combine(root, "blobs", sha[..2], sha);

    private static CompilerDriver.Result? TryHit(string root, string key, CompilerDriver.Options options)
    {
        string path = EntryPath(root, key);
        Entry? entry;
        try
        {
            if (!File.Exists(path)) return null;
            entry = JsonSerializer.Deserialize<Entry>(File.ReadAllText(path));
        }
        catch (Exception e) when (e is IOException or JsonException or UnauthorizedAccessException) { return null; }
        if (entry is null || entry.Format != FormatVersion) return null;

        try
        {
            // Re-verify every ambient input the compiler recorded: a copybook edited, a shadowing copybook that
            // appeared earlier in the search order, a directive's environment variable that changed — each a miss.
            foreach (var read in entry.Reads)
                if (!File.Exists(read.Path) || Sha256Hex(CompilationInputs.ReadShared(read.Path)) != read.Sha256) return null;
            foreach (var probe in entry.Probes)
                if ((probe.IsDirectory ? Directory.Exists(probe.Path) : File.Exists(probe.Path)) != probe.Exists) return null;
            foreach (var env in entry.Environment)
                if (System.Environment.GetEnvironmentVariable(env.Name) != env.Value) return null;

            string outDir = options.OutputDirectory()!;
            // --repository-check compares the group with the PREVIOUS BUILD at the output path (DESIGN-external-repository
            // §2023:9.2 (a)), and a compilation that read one is never stored (CompilationInputs.ReadsRepository). A stored entry
            // therefore replays only where a cold compile would find nothing to report: no previous build, or one that IS this
            // entry's output byte for byte.
            string previous = options.OutputDll();
            if (options.RepositoryCheck && File.Exists(previous)
                && entry.Files.Find(f => string.Equals(f.Name, Path.GetFileName(previous), StringComparison.OrdinalIgnoreCase)) is var dll
                && (dll is null || Sha256Hex(File.ReadAllBytes(previous)) != dll.Blob))
                return null;
            // It compares the group with the entries of the output directory too, the search space's place when none is named
            // (§9.2 (b)), and one that answered is a repository read, so a stored entry found none. Whether another assembly there
            // answers now is the compiler's question: the presence of any is a miss.
            if (options.RepositoryCheck && RepositoryLocator.Entries(outDir, excluding: previous).Count > 0) return null;
            var written = new List<string>();
            if (entry.Files.Count > 0) Directory.CreateDirectory(outDir);
            foreach (var file in entry.Files)
            {
                string dest = Path.Combine(outDir, file.Name);
                // The runtime beside the program (stored with no blob) is deployed by the compiler's own rule (left alone when
                // it already is this runtime, else a copy renamed over it), never written in place: the key holds the
                // runtime's bytes (CompilerClosure + RuntimePath), so the deployed image IS the one the compile deployed, and
                // writing a deployed file in place could rewrite the compiler's own image
                // through a shared link.
                if (file.Blob is null)
                {
                    if (AssemblyPackager.DeployRuntime(options.OutputDll()) is { } runtime) written.Add(runtime);
                    continue;
                }
                using (var blob = File.OpenRead(BlobPath(root, file.Blob)))
                using (var inflate = new BrotliStream(blob, CompressionMode.Decompress))
                using (var output = File.Create(dest))
                {
                    // BrotliStream reports a blob it cannot decode (torn, or a decoder that could not allocate on a host
                    // out of commit) as InvalidOperationException, never InvalidDataException; either is
                    // a miss, never a crash of the case that asked. A blob that does not decode is removed, so the real
                    // compile's store (write-if-absent) writes it again instead of every later hit missing on it.
                    try { inflate.CopyTo(output); }
                    catch (InvalidOperationException e)
                    {
                        blob.Dispose();
                        FileHarness.TryDelete(BlobPath(root, file.Blob));
                        throw new InvalidDataException($"cache blob {file.Blob} does not decode", e);
                    }
                }
                written.Add(dest);
            }
            try { File.SetLastWriteTimeUtc(path, DateTime.UtcNow); } catch (IOException) { }   // the LRU clock

            var status = Enum.Parse<CompilerDriver.Outcome>(entry.Status);
            bool produced = status == CompilerDriver.Outcome.Success && !options.CheckOnly;
            return new CompilerDriver.Result(status, produced ? options.OutputDll() : "",
                entry.GeneratedSource is { } cs ? Path.Combine(outDir, cs) : null, entry.Errors, entry.Warnings)
            {
                OutputFiles = written,
                CompileOutput = entry.CompileOutput,
                Library = entry.Library,
                Diagnostics = [.. entry.Diagnostics.Select(d => d.ToDiagnostic())],
                Inputs = CompilationInputs.Replayed(entry.Reads.Select(r => r.Path), entry.Probes, entry.Environment),
            };
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or InvalidDataException)
        {
            return null;   // an evicted blob, a torn entry: compile for real (it overwrites anything half-written)
        }
    }

    private static void TryStore(string root, string key, CompilerDriver.Options options, CompilerDriver.Result result)
    {
        try
        {
            var files = new List<StoredFile>();
            foreach (string file in result.OutputFiles)
            {
                if (IsRuntime(Path.GetFileName(file)))
                {
                    files.Add(new StoredFile(Path.GetFileName(file), Blob: null));   // deployed on a hit, never decoded
                    continue;
                }
                byte[] bytes = File.ReadAllBytes(file);
                string sha = Sha256Hex(bytes);
                string blob = BlobPath(root, sha);
                if (!File.Exists(blob))
                {
                    Directory.CreateDirectory(Path.GetDirectoryName(blob)!);
                    string tmp = blob + "." + Guid.NewGuid().ToString("N") + ".tmp";
                    using (var output = File.Create(tmp))
                    using (var deflate = new BrotliStream(output, CompressionLevel.Fastest))
                        deflate.Write(bytes);
                    try { File.Move(tmp, blob); }
                    catch (IOException) { FileHarness.TryDelete(tmp); }   // a concurrent writer stored the same content
                }
                files.Add(new StoredFile(Path.GetFileName(file), sha));
            }

            var entry = new Entry(FormatVersion, result.Status.ToString(), [.. result.Errors], [.. result.Warnings],
                result.GeneratedSourcePath is { } cs ? Path.GetFileName(cs) : null, files,
                [.. result.Inputs.FilesRead.Distinct(StringComparer.OrdinalIgnoreCase)
                    .Select(p => new ReadInput(p, Sha256Hex(CompilationInputs.ReadShared(p))))],
                [.. result.Inputs.Probes.Distinct()],
                [.. result.Inputs.EnvironmentReads.Distinct()],
                [.. result.CompileOutput], result.Library, [.. result.Diagnostics.Select(StoredDiagnostic.Of)]);
            string path = EntryPath(root, key);
            Directory.CreateDirectory(Path.GetDirectoryName(path)!);
            string tmpEntry = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
            File.WriteAllText(tmpEntry, JsonSerializer.Serialize(entry));
            try { File.Move(tmpEntry, path, overwrite: true); Interlocked.Increment(ref s_stored); }
            catch (IOException) { FileHarness.TryDelete(tmpEntry); }
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { /* a store is best-effort */ }
    }

    // ───────────────────────────── maintenance ─────────────────────────────

    private static readonly Lazy<bool> s_maintained = new(Maintain, LazyThreadSafetyMode.ExecutionAndPublication);

    private static void EnsureMaintained() => _ = s_maintained.Value;

    /// <summary>Once per test process: enforce the size cap (evict the least-recently-used half of the entries,
    /// then every blob no surviving entry names), drop staged sources untouched for a week, and register the
    /// hit/miss tally for the end of the run. Serialized across processes by an exclusive lock file; a process that
    /// cannot take it leaves the maintenance to the one that did.</summary>
    private static bool Maintain()
    {
        AppDomain.CurrentDomain.ProcessExit += (_, _) => WriteStats();
        try
        {
            Directory.CreateDirectory(Root);
            using var gate = new FileStream(Path.Combine(Root, "maintain.lock"), FileMode.OpenOrCreate,
                FileAccess.ReadWrite, FileShare.None);
            long cap = (long.TryParse(Environment.GetEnvironmentVariable(MaxMbVariable), out long mb) && mb > 0 ? mb : 4096)
                       * 1024 * 1024;
            var blobsDir = new DirectoryInfo(Path.Combine(Root, "blobs"));
            var blobs = blobsDir.Exists ? blobsDir.EnumerateFiles("*", SearchOption.AllDirectories).ToList() : [];
            if (blobs.Sum(f => f.Length) > cap)
            {
                var entriesDir = new DirectoryInfo(Path.Combine(Root, "entries"));
                var entries = entriesDir.EnumerateFiles("*.json", SearchOption.AllDirectories)
                    .OrderBy(f => f.LastWriteTimeUtc).ToList();
                foreach (var stale in entries.Take(entries.Count / 2)) FileHarness.TryDelete(stale.FullName);
                var live = new HashSet<string>(StringComparer.Ordinal);
                foreach (var survivor in entries.Skip(entries.Count / 2))
                {
                    try
                    {
                        if (JsonSerializer.Deserialize<Entry>(File.ReadAllText(survivor.FullName)) is { } e)
                            live.UnionWith(e.Files.Select(f => f.Blob).OfType<string>());
                    }
                    catch (Exception ex) when (ex is IOException or JsonException) { }
                }
                // A blob younger than ten minutes may belong to an entry a concurrent writer has not published yet.
                foreach (var blob in blobs)
                    if (!live.Contains(blob.Name) && blob.LastWriteTimeUtc < DateTime.UtcNow.AddMinutes(-10))
                        FileHarness.TryDelete(blob.FullName);
            }
            var staged = new DirectoryInfo(StagedRoot);
            if (staged.Exists)
                foreach (var dir in staged.EnumerateDirectories().Where(d => d.LastWriteTimeUtc < DateTime.UtcNow.AddDays(-7)))
                    ScratchDirectory.Remove(dir.FullName);
        }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException) { /* another process maintains */ }
        return true;
    }

    /// <summary>Append this process's tally to <c>stats.log</c> — the measurement the cache's stats obligation reads.</summary>
    private static void WriteStats()
    {
        try
        {
            File.AppendAllText(Path.Combine(Root, "stats.log"), string.Create(CultureInfo.InvariantCulture,
                $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} pid={Environment.ProcessId} hits={s_hits} misses={s_misses} "
                + $"stored={s_stored} uncacheable={s_uncacheable} "
                + $"miss-compile-s={s_compileTicks / (double)System.Diagnostics.Stopwatch.Frequency:F1}\n"));
        }
        catch (IOException) { }
    }

    internal static string Sha256Hex(byte[] bytes) => Convert.ToHexStringLower(SHA256.HashData(bytes));
}
