// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE ARCHITECTURE REVIEW'S BEHAVIOR-NEUTRALITY ORACLE (docs/rearchitecture/
/// DESIGN-architecture-review.md §4 items 1 and 2). A refactor can change what the compiler emits through
/// registration order, static initialization or a shared cache while every test stays green; this records, for
/// every compile this assembly's partitioned theory families perform (the conformance suite, NIST, the version
/// matrix and the optional-word subset sweep), the emitted C# and the diagnostic stream, so a restructuring wave can prove case by case that it changed
/// neither.
/// <para><b>The population is the suites' own.</b> Every case is enumerated from a <see cref="RowSource"/> — the
/// <c>[PartitionedRowSource]</c> member a partitioned theory family consumes — and compiled through the SAME option
/// builders and harness paths the theories call (<see cref="ConformanceSuiteRunner.AcceptOptions"/>,
/// <see cref="ConformanceSuiteRunner.FlagOptions"/>, <see cref="ConformanceSuiteRunner.RefusalOptions"/>,
/// <see cref="CorpusManifest.CompileOptions(string, string)"/>,
/// <see cref="EditionHarness.CompileStaged{T}"/>, <see cref="EditionHarness.CompileNistObserved{T}"/>). A test
/// added to the suite is therefore captured with no edit here, and <c>ArchOracleDriftTests</c> holds every row
/// source of this assembly enrolled, so a new population cannot escape either.</para>
/// <para><b>An observation is portable.</b> The repository root and the per-compile scratch directory are written
/// as <c>&lt;repo&gt;</c> and <c>&lt;scratch&gt;</c> with forward slashes, line endings are LF, and the
/// WHEN-COMPILED stamp of a compilation that reads the compile clock is masked, so the same commit captures the
/// same hashes on Windows and on Linux.</para>
/// <para>The capture runs OUTSIDE xunit, through <c>tests/WiseOwl.Cobol.ArchOracle</c> (driven by
/// <c>scripts/arch/capture_oracle.py</c>), with the compiled-program cache switched off: the oracle observes the
/// compiler, never a stored result.</para>
/// </summary>
public static class ArchOracle
{
    /// <summary>What one case observed: the emitted C# (null when the backend never ran) and the canonical
    /// diagnostic stream — outcome, compile-time output, errors and warnings, in the order the driver produced them
    /// (the order is observed, not sorted: a refactor that reorders two diagnostics is a difference to explain); and
    /// the SHA-256 of the emitted PROGRAM BYTES (null when no assembly was written): the assembly and the runtime
    /// configuration beside it, exactly as the backend wrote them, which is what a test runs. Roslyn
    /// emits deterministically and no output path enters the bytes, so one program is one digest in any directory; a
    /// program that read the compile clock (WHEN-COMPILED) bakes the time into its bytes and is named
    /// <see cref="ClockProgram"/> instead. <c>TreeHash</c> is the SHA-256 of the emit tree's canonical dump (<c>EmitTreeDump</c>, the
    /// <c>--emit-tree</c> file the cold compile asked for; kb/Work PB6856; null when no tree was lowered) and <c>IlHash</c> that of the
    /// assembly's <see cref="IlDecodedView"/> without its PDB (null when no assembly was written): what a presentation-only change to the
    /// C# text leaves unchanged, so <c>compare_oracle.py --presentation</c> can prove it neutral. Both are derived from the one compile. <c>Families</c> is the
    /// comma-separated, ordinal-sorted set of <c>EmitFamily</c> names that built a node of the case's tree (the <c>.families.txt</c> beside it; null when none was
    /// written): not an equality observation of the tree, the family a moved tree must belong to for <c>compare_oracle.py --conversion --families</c>.</summary>
    internal sealed record Observation(string? CSharp, string Diagnostics, string? Program = null,
        IReadOnlyList<string>? Absent = null, string? TreeHash = null, string? IlHash = null, string? Families = null)
    {
        /// <summary>Value equality over the absent probes too (a record compares a list by reference).</summary>
        public bool Equals(Observation? other) => other is not null && CSharp == other.CSharp
            && Diagnostics == other.Diagnostics && Program == other.Program && TreeHash == other.TreeHash && IlHash == other.IlHash && Families == other.Families
            && (Absent ?? []).SequenceEqual(other.Absent ?? [], StringComparer.Ordinal);

        public override int GetHashCode() => HashCode.Combine(CSharp, Diagnostics, Program, TreeHash, IlHash, Families);
    }

    /// <summary>One compile configuration the suites perform, by its stable identity.</summary>
    /// <param name="Id">The case identity, e.g. <c>suite/2023/pb803_sign_encoding_ascii</c>,
    /// <c>matrix/goback-raising@2014+permissive</c>, <c>negative/pb1234_x</c>.</param>
    /// <param name="Population">The suite and edition it is counted under, e.g. <c>suite/2023</c>.</param>
    /// <param name="Observe">Compile the case and observe it.</param>
    internal sealed record OracleCase(string Id, string Population, Func<Observation> Compile)
    {
        /// <summary>Compile the case and observe it, ALWAYS for real: never a result from the
        /// compiled-program store, whose hit carries no recorded inputs, so an observation never depends on whether
        /// another test host has warmed the store.</summary>
        public Observation Observe()
        {
            using var cold = CompiledProgramCache.Cold(emitTree: true);
            return Compile();
        }

        /// <summary>The observation the program differential keys a case on (scripts/gate_differential.py): the C#, the diagnostics and the
        /// program bytes, without the emit tree and the IL the architecture review compares. The compile goes THROUGH the compiled-program
        /// store, the one compile of a program (kb/Work PB6989): a hit is observed as the compile it replays, its inputs and files as
        /// the compile recorded them, so this observation is the one <see cref="Observe"/> makes of the C#, the diagnostics and the program.</summary>
        public Observation Digest() => Compile();
    }

    /// <summary>One enrolled row source: a partitioned theory family's unpartitioned row member, and how one of its
    /// rows becomes oracle cases (none for the family's empty-manifest sentinel row).</summary>
    /// <param name="Family">The generic theory family declaring the row member.</param>
    /// <param name="Member">The <c>[PartitionedRowSource]</c> member's name.</param>
    /// <param name="Rows">The member itself.</param>
    /// <param name="ToCases">Row → the cases the family's theory compiles for it.</param>
    internal sealed record RowSource(
        Type Family, string Member, Func<IEnumerable<object[]>> Rows, Func<object[], IEnumerable<OracleCase>> ToCases);

    /// <summary>Every enrolled row source — exactly the assembly's <c>[PartitionedRowSource]</c> members
    /// (<c>ArchOracleDriftTests</c>) — each with the compile its theory performs for a row.</summary>
    internal static IReadOnlyList<RowSource> Sources { get; } =
    [
        new(typeof(ConformanceSuiteTestsBase<>), nameof(ConformanceSuiteTestsBase<Slot0>.AllTests),
            ConformanceSuiteTestsBase<Slot0>.AllTests, SuiteTestCase),
        new(typeof(ConformanceSuiteTestsBase<>), nameof(ConformanceSuiteTestsBase<Slot0>.AllRefusals),
            ConformanceSuiteTestsBase<Slot0>.AllRefusals, SuiteRefusalCase),
        // The runner-drift comparison's rows are the suite's in-suite tests, a subset of the rows above:
        // the same cases by identity, counted once.
        new(typeof(BothRunnersVerdictDriftTestsBase<>), nameof(BothRunnersVerdictDriftTestsBase<Slot0>.AllTests),
            BothRunnersVerdictDriftTestsBase<Slot0>.AllTests, SuiteTestCase),
        new(typeof(NistDifferentialTestsBase<>), nameof(NistDifferentialTestsBase<Slot0>.AllGreenPrograms),
            NistDifferentialTestsBase<Slot0>.AllGreenPrograms, NistGolden),
        new(typeof(VersionMatrixTestsBase<>), nameof(VersionMatrixTestsBase<Slot0>.AllMatrix),
            VersionMatrixTestsBase<Slot0>.AllMatrix, row => MatrixCell(row, permissive: false)),
        new(typeof(VersionMatrixTestsBase<>), nameof(VersionMatrixTestsBase<Slot0>.AllIntroducedMatrix),
            VersionMatrixTestsBase<Slot0>.AllIntroducedMatrix, row => MatrixCell(row, permissive: true)),
        new(typeof(VersionMatrixTestsBase<>), nameof(VersionMatrixTestsBase<Slot0>.AllRemovedMatrix),
            VersionMatrixTestsBase<Slot0>.AllRemovedMatrix, row => MatrixCell(row, permissive: true)),
        // The obsolete theory compiles strict at its row's edition — the very compile the strict matrix cell is, so
        // its cases coincide with AllMatrix's by identity and are counted once.
        new(typeof(VersionMatrixTestsBase<>), nameof(VersionMatrixTestsBase<Slot0>.AllObsoleteMatrix),
            VersionMatrixTestsBase<Slot0>.AllObsoleteMatrix, row => MatrixCell(row, permissive: false)),
        new(typeof(VersionMatrixTestsBase<>), nameof(VersionMatrixTestsBase<Slot0>.AllContinuityCells),
            VersionMatrixTestsBase<Slot0>.AllContinuityCells, ContinuityCell),
        // Partitioned: one subset spelling of a format's optional words per row,
        // one case per spelling. Its templates live in the drift-test file; one is derived from a corpus golden.
        new(typeof(OptionalWordSubsetDriftTestsBase<>), nameof(OptionalWordSubsetDriftTestsBase<Slot0>.AllCases),
            OptionalWordSubsetDriftTestsBase<Slot0>.AllCases, OptionalWordSpelling),
    ];

    /// <summary>The whole population: every enrolled source's cases, one per identity, in ordinal id order. An id
    /// names its compile completely (suite, program or construct, edition, severity axis), so two sources yielding
    /// one id — the strict matrix and obsolete cells, a chain predecessor that is also a green row — yield one
    /// compile, and it is captured once.</summary>
    internal static IReadOnlyList<OracleCase> Population()
    {
        var byId = new Dictionary<string, OracleCase>(StringComparer.Ordinal);
        foreach (var source in Sources)
        {
            foreach (object[] row in source.Rows())
            {
                foreach (var c in source.ToCases(row))
                {
                    byId.TryAdd(c.Id, c);
                }
            }
        }

        return [.. byId.Values.OrderBy(c => c.Id, StringComparer.Ordinal)];
    }

    // ── the row → case mappings: each compiles exactly what its theory compiles ─────────────────────────────────

    /// <summary>A conformance-suite test at one edition: its accept compile, or a flagged test's flag compile (its
    /// control is a test of its own).</summary>
    private static IEnumerable<OracleCase> SuiteTestCase(object[] row)
    {
        var (edition, id) = ((string)row[0], (string)row[1]);
        SuiteTest test = SuiteManifest.Manifest.Editions[edition][id];
        yield return new($"suite/{edition}/{id}", $"suite/{edition}", () => InScratch(dir => CompiledProgramCache.Compile(
            test.Expect == "accept" ? ConformanceSuiteRunner.AcceptOptions(test, edition, dir)
                : ConformanceSuiteRunner.FlagOptions(test, edition, dir))));
    }

    /// <summary>One of WiseOwl's refusals (<c>wiseowl/diagnostics/</c>) at one edition.</summary>
    private static IEnumerable<OracleCase> SuiteRefusalCase(object[] row)
    {
        var (id, edition) = ((string)row[0], (string)row[1]);
        SuiteRefusal refusal = SuiteManifest.Manifest.Refusals[id];
        yield return new($"refusal/{id}@{edition}", "refusal", () => InScratch(dir =>
            CompiledProgramCache.Compile(ConformanceSuiteRunner.RefusalOptions(refusal, edition, dir))));
    }

    /// <summary>A green∪divergent NIST program at the golden run's edition, and the chain predecessors its golden run
    /// compiles first (a predecessor is its own case, compiled by the same options).</summary>
    private static IEnumerable<OracleCase> NistGolden(object[] row)
    {
        string name = (string)row[0];
        IEnumerable<string> programs = CorpusManifest.Chains.TryGetValue(name, out var preds) ? [.. preds, name] : [name];
        foreach (string p in programs)
        {
            yield return new($"nist/{p}", $"nist/{CorpusManifest.GoldenRunEdition}", () => InScratch(dir =>
                CompiledProgramCache.Compile(CorpusManifest.CompileOptions(p, Path.Combine(dir, p + ".dll")))));
        }
    }

    /// <summary>An INV-1 continuity cell: the program checked permissive, then strict, at the row's edition.</summary>
    private static IEnumerable<OracleCase> ContinuityCell(object[] row)
    {
        var (name, edition) = ((string)row[0], (int)row[1]);
        yield return new($"nist-continuity/{name}@{edition}", $"nist-continuity/{edition}", () => Fold(
            from permissive in new[] { true, false }
            select (permissive ? "permissive" : "strict",
                EditionHarness.CompileNistObserved(name, edition, permissive, checkOnly: true, Observe))));
    }

    /// <summary>One spelling of an optional-word format (the sweep's row is one subset of a format's optional words),
    /// compiled as the drift theory compiles it, named by the format and the spelling's PROGRAM-ID.</summary>
    private static IEnumerable<OracleCase> OptionalWordSpelling(object[] row)
    {
        var (name, mask) = ((string)row[0], (int)row[1]);
        int edition = OptionalWordSubsetDriftTestsBase<Slot0>.EditionOf(name);
        var spelling = OptionalWordSubsetDriftTestsBase<Slot0>.SpellingOf(name, mask);
        yield return new($"optword/{name}/{spelling.Unit}", $"optword/{edition}", () => InScratch(dir =>
            OptionalWordSubsetDriftTestsBase<Slot0>.Compile(dir, spelling, edition)));
    }

    private static IEnumerable<OracleCase> MatrixCell(object[] row, bool permissive)
    {
        var (id, edition) = ((string)row[0], (int)row[1]);
        var c = VersionMatrixCatalogue.ById[id];
        yield return new($"matrix/{id}@{edition}{(permissive ? "+permissive" : "")}",
            $"matrix/{edition}{(permissive ? "+permissive" : "")}",
            () => EditionHarness.CompileStaged(c.Source, edition, permissive, c.Copybooks, flagExtensions: false, Observe, c.SourceFormat));
    }

    // ── observation ─────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Compile in a fresh scratch directory (the corpus runner's and the golden run's shape: the source stays
    /// where it is, the outputs go to scratch) and observe it before the directory is removed.</summary>
    internal static Observation InScratch(Func<string, CompilerDriver.Result> compile)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Oracle_");
        try
        {
            return Observe(dir, compile(dir));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Several compiles of one case (a negative fixture's reject-at editions; a continuity cell's two
    /// axes), each section headed by its label.</summary>
    private static Observation Fold(IEnumerable<(string Label, Observation Observation)> parts)
    {
        var diagnostics = new StringBuilder();
        var csharp = new StringBuilder();
        var program = new StringBuilder();
        var trees = new StringBuilder();
        var il = new StringBuilder();
        bool anyCSharp = false, anyProgram = false, anyClock = false, anyAmbient = false, anyTree = false, anyIl = false;
        var absent = new SortedSet<string>(StringComparer.Ordinal);
        SortedSet<string>? families = null;
        foreach (var (label, o) in parts)
        {
            anyClock |= o.Program == ClockProgram;
            anyAmbient |= o.Program == AmbientProgram;
            absent.UnionWith(o.Absent ?? []);
            if (o.Families is not null) (families ??= new SortedSet<string>(StringComparer.Ordinal)).UnionWith(o.Families.Split(',', StringSplitOptions.RemoveEmptyEntries));
            diagnostics.Append("== ").Append(label).Append('\n').Append(o.Diagnostics);
            if (o.Program is not null)
            {
                anyProgram = true;
                program.Append("== ").Append(label).Append('\n').Append(o.Program).Append('\n');
            }
            if (o.TreeHash is not null)
            {
                anyTree = true;
                trees.Append("== ").Append(label).Append('\n').Append(o.TreeHash).Append('\n');
            }

            if (o.IlHash is not null)
            {
                anyIl = true;
                il.Append("== ").Append(label).Append('\n').Append(o.IlHash).Append('\n');
            }

            if (o.CSharp is null) continue;
            anyCSharp = true;
            csharp.Append("== ").Append(label).Append('\n').Append(o.CSharp);
        }

        return new(anyCSharp ? csharp.ToString() : null, diagnostics.ToString(),
            anyClock ? ClockProgram : anyAmbient ? AmbientProgram : anyProgram ? Sha256(program.ToString()) : null, [.. absent],
            anyTree ? Sha256(trees.ToString()) : null, anyIl ? Sha256(il.ToString()) : null, families is null ? null : string.Join(',', families));
    }

    /// <summary>Told the path of each assembly an observed compile wrote, before its scratch directory is removed (kb/Work PB6850:
    /// the member-reference census of drift test D3 reads the population's assemblies through it). Unset, nothing is told.</summary>
    internal static readonly AsyncLocal<Action<string>?> AssemblySink = new();

    /// <summary>Told each observed compile's scratch directory and driver result, before the directory is removed (kb/Work PB6861: the CIL census reads the image, the PDB and runs the
    /// program there). A case that compiles several times (a negative fixture's reject-at editions, a continuity cell's two axes) tells it once per compile, in order. Unset, nothing is told.</summary>
    internal static readonly AsyncLocal<Action<string, CompilerDriver.Result>?> ResultSink = new();

    /// <summary>The canonical observation of one driver result whose outputs went to <paramref name="scratch"/>. The IL hash is made only
    /// inside the oracle's own scope (<see cref="CompiledProgramCache.AsksEmitTree"/>): decoding every assembly's IL costs about a tenth
    /// of a compile, which the program differential's digests never read.</summary>
    internal static Observation Observe(string scratch, CompilerDriver.Result r)
    {
        if (r.Success && !string.IsNullOrEmpty(r.OutputDll) && File.Exists(r.OutputDll)) AssemblySink.Value?.Invoke(r.OutputDll);
        ResultSink.Value?.Invoke(scratch, r);
        var diagnostics = new StringBuilder();
        diagnostics.Append("outcome=").Append(r.Status).Append('\n');
        foreach (var line in r.CompileOutput)
            diagnostics.Append("output[").Append(line.Stream).Append("]: ").Append(line.Text).Append('\n');
        foreach (string e in r.Errors)
            diagnostics.Append("error: ").Append(e).Append('\n');
        foreach (string w in r.Warnings)
            diagnostics.Append("warning: ").Append(w).Append('\n');
        if (r.Inputs.ReadsCompilationTime)
            diagnostics.Append("reads-compilation-time\n");

        // A driver that names a .g.cs it did not write is a capture failure, never "no C#": the read throws.
        string? csharp = r.GeneratedCsPath is { } path ? File.ReadAllText(path) : null;
        // ISO §2023:15.99.3 RV2: WHEN-COMPILED's "returned value is the date and time of compilation" — the one output a
        // correct compiler changes run to run. Masked only in a compilation that recorded reading the clock ('s input record).
        if (csharp is not null && r.Inputs.ReadsCompilationTime)
            csharp = WhenCompiledStamp.Replace(csharp, "<when-compiled>");
        // A compilation that read the clock bakes the time into its bytes, so they are no digest of the program: it is
        // named ClockProgram, repeatably, and the differential never carries it.
        return new(csharp is null ? null : Portable(csharp, scratch), Portable(diagnostics.ToString(), scratch),
            r.Inputs.ReadsCompilationTime && r.Success ? ClockProgram : Ambient(r, scratch) ? AmbientProgram : ProgramDigest(r),
            AbsentOutside(r, scratch), TreeHash(r, scratch), CompiledProgramCache.AsksEmitTree ? RoslynIlHash(r, scratch) : null, FamiliesUsed(r));
    }

    /// <summary>The families that built a node of the tree (kb/Work PB6871): the lines of the <c>.families.txt</c> the cold compile wrote beside the tree, ordinal-sorted
    /// and comma-joined; <c>(none)</c> when the tree holds no node, null when the compile wrote no such file.</summary>
    private static string? FamiliesUsed(CompilerDriver.Result r)
    {
        string? file = r.OutputFiles.FirstOrDefault(f => f.EndsWith(".families.txt", StringComparison.Ordinal));
        if (file is null) return null;
        string[] names = [.. File.ReadAllLines(file).Where(l => l.Length > 0).Order(StringComparer.Ordinal)];
        return names.Length == 0 ? "(none)" : string.Join(',', names);
    }

    /// <summary>THE EMIT TREE'S HASH (kb/Work PB6856): SHA-256 of the <c>.tree.txt</c> the cold compile wrote beside the assembly
    /// (<c>RoslynBackend.TreeFile</c>: the checker's verdict, then <c>EmitTreeDump</c>), portable and with the WHEN-COMPILED stamp
    /// masked as the C# text's is. Null when the compile wrote none (the back end never lowered, or a back end that does not lower through the
    /// tree).</summary>
    private static string? TreeHash(CompilerDriver.Result r, string scratch)
    {
        string? file = r.OutputFiles.FirstOrDefault(f => f.EndsWith(".tree.txt", StringComparison.Ordinal));
        if (file is null) return null;
        string text = File.ReadAllText(file);
        if (r.Inputs.ReadsCompilationTime) text = WhenCompiledStamp.Replace(text, "<when-compiled>");
        return Sha256(Portable(text, scratch));
    }

    /// <summary>THE ROSLYN-IL HASH (kb/Work PB6856; plan r2 section 2): SHA-256 of <see cref="IlDecodedView"/> of the assembly the compile wrote,
    /// WITHOUT its PDB (the sequence points follow the C# text's layout, which a presentation change moves) and without the MVID (the view never
    /// renders it), portable as the C# text is (a string constant may name the scratch directory). Two C# texts that compile to one hash differ in
    /// presentation only. A compilation that read the compile clock has its WHEN-COMPILED stamp masked in the decoded view, as the C# text's
    /// and the tree's are: the stamp is a string constant (the view quotes it as its <c>ldstr</c> operand), so the rest of the IL is still
    /// compared, and <c>compare_oracle.py --presentation</c> never accepts a C# change on a placeholder. Null when no assembly
    /// was written, which <c>--presentation</c> treats as no proof.</summary>
    private static string? RoslynIlHash(CompilerDriver.Result r, string scratch)
    {
        if (!r.Success || string.IsNullOrEmpty(r.OutputDll) || !File.Exists(r.OutputDll)) return null;
        string view = IlDecodedView.Decode(File.ReadAllBytes(r.OutputDll), pdb: null);
        if (r.Inputs.ReadsCompilationTime) view = WhenCompiledStamp.Replace(view, "<when-compiled>");
        return Sha256(Portable(view, scratch));
    }

    /// <summary>THE COMPILE'S AMBIENT INPUTS, read from the one record of them, <see cref="Frontend.Common.CompilationInputs"/> (the record
    /// the compiled-program cache keys and replays on): true when the compile consulted the environment
    /// (a <c>&gt;&gt;DEFINE … PARAMETER</c>, §2023:7.3.11.4 GR4), the external repository, or the CONTENT of a file
    /// outside its own scratch directory, or found anything a probe asked there (a library text the working directory
    /// held). Such a compile is a function of more than its case's own inputs and the compiler, so its program has no
    /// digest the differential can carry: it is named <see cref="AmbientProgram"/>.</summary>
    internal static bool Ambient(CompilerDriver.Result r, string scratch)
    {
        // The compile's own places: its scratch directory, and the store's staging directory, where a source and its
        // companions sit in a directory named by their content alone (CompiledProgramCache.StagedRoot).
        string[] own = [.. new[] { scratch, CompiledProgramCache.StagedRoot }
            .Select(d => Path.TrimEndingDirectorySeparator(Path.GetFullPath(d)) + Path.DirectorySeparatorChar)];
        bool Inside(string path) => own.Any(o => Path.GetFullPath(path).StartsWith(o, StringComparison.OrdinalIgnoreCase));
        return r.Inputs.EnvironmentReads.Count > 0 || r.Inputs.ReadsRepository
            || r.Inputs.FilesRead.Any(f => !Inside(f)) || r.Inputs.Probes.Any(p => p.Exists && !Inside(p.Path));
    }

    /// <summary>The paths outside its scratch directory a compile probed and did NOT find (the working directory's
    /// library first: the default COBOL library is implementor-defined, §2023:7.2.3.4 GR3, and CopyProcessor searches the working directory first), portable: a file appearing there later changes what the
    /// same compile resolves, so the differential refuses a digest whose absent probe now exists (as the cache's replay
    /// does). Sorted, distinct; empty when none.</summary>
    internal static IReadOnlyList<string> AbsentOutside(CompilerDriver.Result r, string scratch)
    {
        string[] own = [.. new[] { scratch, CompiledProgramCache.StagedRoot }
            .Select(d => Path.TrimEndingDirectorySeparator(Path.GetFullPath(d)) + Path.DirectorySeparatorChar)];
        return [.. r.Inputs.Probes.Where(p => !p.Exists && !own.Any(o => Path.GetFullPath(p.Path).StartsWith(o, StringComparison.OrdinalIgnoreCase)))
            .Select(p => Portable(Path.GetFullPath(p.Path), scratch)).Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal)];
    }

    /// <summary>The program "digest" of a compile that read an ambient input (<see cref="Ambient"/>): never carried.</summary>
    internal const string AmbientProgram = "ambient";

    /// <summary>The program "digest" of a compilation that read the compile clock (WHEN-COMPILED): its bytes differ every
    /// compile, so it has none, and scripts/gate_differential.py runs every case that names it.</summary>
    internal const string ClockProgram = "clock";

    /// <summary>THE EMITTED PROGRAM'S BYTES as one digest: the assembly the driver wrote and the runtime
    /// configuration the packager wrote beside it (<c>AssemblyPackager.Package</c>; a library has none). The runtime copy
    /// beside them is not hashed: it is the runtime's build output, an input the differential compares whole. Null when
    /// no assembly was written (a refusal).</summary>
    private static string? ProgramDigest(CompilerDriver.Result r)
    {
        if (!r.Success || string.IsNullOrEmpty(r.OutputDll) || !File.Exists(r.OutputDll)) return null;
        using var hash = IncrementalHash.CreateHash(HashAlgorithmName.SHA256);
        string config = Path.ChangeExtension(r.OutputDll, ".runtimeconfig.json");
        foreach (var (label, path) in new[] { ("assembly", r.OutputDll), ("runtimeconfig", config) })
        {
            hash.AppendData(Encoding.UTF8.GetBytes(label + "\0"));
            if (File.Exists(path)) hash.AppendData(File.ReadAllBytes(path));
            hash.AppendData("\0"u8);
        }

        return Convert.ToHexStringLower(hash.GetHashAndReset());
    }

    /// <summary>One path segment as it appears in a diagnostic or a C# literal: anything up to a separator,
    /// whitespace, a quote, or the punctuation that ends a path there (<c>prog.cob(11,1):</c>).</summary>
    private const string PathSegment = @"[^\s""'(),;:<>|\\/]*";

    /// <summary>The 21-character WHEN-COMPILED layout (YYYYMMDDhhmmsshh followed by the signed UTC offset).</summary>
    private static readonly Regex WhenCompiledStamp = new(@"\d{16}[+-]\d{4}", RegexOptions.CultureInvariant);

    /// <summary>LF line endings, and the scratch directory and the repository root written as <c>&lt;scratch&gt;</c>
    /// and <c>&lt;repo&gt;</c> with forward-slash separators — in each spelling a path takes in a diagnostic or in
    /// emitted C# (native separators, a C# string literal's doubled backslashes, forward slashes).</summary>
    internal static string Portable(string text, string scratch)
    {
        text = text.Replace("\r\n", "\n");
        foreach (var (root, token) in new[] { (scratch, "<scratch>"), (TestRepo.Root, "<repo>") })
        {
            string trimmed = Path.TrimEndingDirectorySeparator(Path.GetFullPath(root));
            foreach (string separator in new[] { @"\\", @"\", "/" })
            {
                // The root itself (a default-library search names the bare working directory) or the root and the
                // segments under it; never a prefix of a longer sibling name.
                string spelled = trimmed.Replace(@"\", separator).Replace("/", separator);
                var pattern = new Regex(
                    Regex.Escape(spelled) + "(?<rest>(?:" + Regex.Escape(separator) + PathSegment + ")*)(?!" + PathSegment[..^1] + ")",
                    RegexOptions.CultureInvariant);
                text = pattern.Replace(text, m => token + m.Groups["rest"].Value.Replace(separator, "/"));
            }
        }

        return text;
    }

    // ── the capture entry (tests/WiseOwl.Cobol.ArchOracle) ──────────────────────────────────────────────────────────

    /// <summary>
    /// <c>capture --out DIR [--jobs N]</c> compiles every case and writes, under DIR, each case's emitted C#
    /// (<c>&lt;id&gt;.g.cs</c>) and diagnostic stream (<c>&lt;id&gt;.diag.txt</c>), <c>cases.tsv</c> — one line
    /// per case, ordinal order: id, population, SHA-256 of the C# (<c>-</c> when none), SHA-256 of the diagnostics, the TreeHash, the
    /// RoslynIlHash (<c>-</c> when none; kb/Work PB6856) and the families of the tree (kb/Work PB6871).
    /// <c>digests --out FILE [--only IDS] [--jobs N]</c> compiles every case (or only those the file IDS names, one id a line) and writes FILE alone, one line per case: id, population,
    /// the C# digest, the diagnostics digest and the PROGRAM digest (<c>-</c> when none, <c>clock</c> for a compilation
    /// that read the compile clock, <c>ambient</c> for one that read another ambient input; <c>!</c> for each when the case
    /// threw), and the paths outside its scratch directory it probed and did not find (<c>|</c>-separated), the program
    /// differential's input (scripts/gate_differential.py).
    /// <c>parse --out DIR [--only IDS] [--jobs N]</c> compiles every case (or only those IDS names) under the token-stream and parse-tree observer
    /// (<see cref="ParseReadings"/>; DESIGN-architecture-review.md §4.2) and writes, under DIR, each case's
    /// token streams (<c>&lt;id&gt;.tokens.txt.gz</c>) and parse-tree shapes (<c>&lt;id&gt;.trees.txt.gz</c>), gzipped (the
    /// NIST programs' streams are large), and <c>cases.tsv</c>: id, population, SHA-256 of the tokens text, SHA-256 of the
    /// trees text (each of the uncompressed text).
    /// <c>memberrefs --out FILE [--only IDS] [--jobs N]</c> is drift test D3's whole-population census
    /// (<see cref="MemberReferenceCensus.Run"/>; the nightly's <c>member-census</c> job runs it).
    /// <c>cil-census --out FILE [--only IDS] [--writers LIST] [--sample N] [--shard K/N] [--no-run] [--jobs N]</c> is the CIL census (kb/Work PB6861, <see cref="Census.CilCensus"/>): one JSON line
    /// per case, for <c>scripts/arch/cil_census.py</c>; the nightly's <c>cil-census</c> job runs it.
    /// <c>list</c> prints the population (id TAB population) without compiling. Exit 0 on success; 2 on a usage
    /// error; 3 when the compiled-program cache is on (the oracle must observe the compiler); 4 when a case threw; 5 when
    /// <c>memberrefs</c> finds a member reference the generated catalogue lacks.
    /// </summary>
    public static int Run(string[] args, TextWriter stdout, TextWriter stderr)
    {
        string? verb = args.Length > 0 ? args[0] : null;
        string? outDir = null, only = null, writers = null;
        int sample = 1, shard = 0, shards = 1;
        bool run = true;
        // child-budget-exempt: the oracle compiles in-process on its own threads (a CLI, started by hand or by arch/*.py), no child process.
        int jobs = Environment.ProcessorCount;
        for (int i = 1; i < args.Length; i++)
        {
            switch (args[i])
            {
                case "--out" when i + 1 < args.Length: outDir = args[++i]; break;
                case "--only" when i + 1 < args.Length && verb is "digests" or "parse" or "memberrefs" or "cil-census": only = args[++i]; break;
                case "--writers" when i + 1 < args.Length && verb is "cil-census": writers = args[++i]; break;
                case "--sample" when i + 1 < args.Length && verb is "cil-census" && int.TryParse(args[i + 1], out int n) && n > 0: sample = n; i++; break;
                case "--no-run" when verb is "cil-census": run = false; break;
                case "--shard" when i + 1 < args.Length && verb is "cil-census" && TryShard(args[i + 1], out shard, out shards): i++; break;
                // child-budget-exempt: the oracle's own thread count, see `jobs` above.
                case "--jobs" when i + 1 < args.Length && int.TryParse(args[i + 1], out int j) && j > 0: jobs = j; i++; break;
                default: return Usage(stderr, $"unrecognized argument '{args[i]}'");
            }
        }

        if (verb == "list")
        {
            foreach (var c in Population())
                stdout.WriteLine($"{c.Id}\t{c.Population}");
            return 0;
        }

        if (verb is not ("capture" or "parse" or "digests" or "memberrefs" or "cil-census") || outDir is null)
            return Usage(stderr, "expected 'list', 'capture --out DIR', 'parse --out DIR', 'digests --out FILE', 'memberrefs --out FILE' or 'cil-census --out FILE'");
        // Every verb but `digests` observes the compiler itself, which a stored result is not.
        if (CompiledProgramCache.Enabled && verb != "digests")
        {
            stderr.WriteLine($"error: the compiled-program cache is on; run with {CompiledProgramCache.SwitchVariable}=off");
            return 3;
        }

        IReadOnlyList<OracleCase> cases = Population();
        if (only is not null)
        {
            // Only the cases the file names (one id per line): the differential compiles what it has no digest of.
            var wanted = File.ReadAllLines(only).Where(l => l.Length > 0).ToHashSet(StringComparer.Ordinal);
            cases = [.. cases.Where(c => wanted.Contains(c.Id))];
        }

        if (verb == "cil-census")
        {
            // THE CIL CENSUS (kb/Work PB6861; Census/CilCensus.cs): every kept case compiled by each writer. --sample N keeps every Nth case of the id order; --shard K/N keeps the
            // cases whose position in it is K modulo N, so the N shards partition the population (the nightly's legs).
            if (sample > 1) cases = [.. cases.Where((_, i) => i % sample == 0)];
            if (shards > 1) cases = [.. cases.Where((_, i) => i % shards == shard)];
            var options = new Census.CensusOptions { Run = run, Writers = writers is null ? ["csharp", "cecil", "srm"] : [.. writers.Split(',')] };
            return Census.CilCensus.Run(cases, jobs, options, outDir, stdout);
        }

        if (verb == "memberrefs")
            return MemberReferenceCensus.Run(cases, jobs, MemberReferenceCensus.Catalogued(), outDir, stdout);

        var lines = new string[cases.Count];
        var failures = new System.Collections.Concurrent.ConcurrentBag<string>();
        if (verb == "digests")
        {
            // THE PROGRAM DIFFERENTIAL'S CAPTURE (scripts/gate_differential.py): the digests alone, no
            // per-case file. A case that throws is written with `!` digests and is never carried: the gate runs it.
            Parallel.For(0, cases.Count, new ParallelOptions { MaxDegreeOfParallelism = jobs }, i =>
            {
                var c = cases[i];
                Observation o;
                try { o = c.Digest(); }
                catch (Exception) { lines[i] = $"{c.Id}\t{c.Population}\t!\t!\t!\t"; return; }
                lines[i] = $"{c.Id}\t{c.Population}\t{(o.CSharp is null ? "-" : Sha256(o.CSharp))}\t{Sha256(o.Diagnostics)}\t{o.Program ?? "-"}"
                    + $"\t{string.Join("|", o.Absent ?? [])}";
            });
            Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(outDir))!);
            File.WriteAllText(outDir, lines.Length == 0 ? "" : string.Join("\n", lines) + "\n");
            stdout.WriteLine($"digests of {cases.Count} cases written to {outDir}");
            return 0;
        }

        Parallel.For(0, cases.Count, new ParallelOptions { MaxDegreeOfParallelism = jobs }, i =>
        {
            var c = cases[i];
            string stem = Path.Combine(outDir, c.Id.Replace('/', Path.DirectorySeparatorChar));
            if (verb == "parse")
            {
                ParseReadings.Observation p;
                try { p = ParseReadings.Observe(() => c.Observe()); }
                catch (Exception ex) { failures.Add($"{c.Id}: {ex.GetType().Name}: {ex.Message}"); return; }
                Directory.CreateDirectory(Path.GetDirectoryName(stem)!);
                WriteGzip(stem + ".tokens.txt.gz", p.Tokens);
                WriteGzip(stem + ".trees.txt.gz", p.Trees);
                lines[i] = $"{c.Id}\t{c.Population}\t{Sha256(p.Tokens)}\t{Sha256(p.Trees)}";
                return;
            }

            Observation o;
            try { o = c.Observe(); }
            catch (Exception ex) { failures.Add($"{c.Id}: {ex.GetType().Name}: {ex.Message}"); return; }
            Directory.CreateDirectory(Path.GetDirectoryName(stem)!);
            File.WriteAllText(stem + ".diag.txt", o.Diagnostics);
            if (o.CSharp is not null) File.WriteAllText(stem + ".g.cs", o.CSharp);
            lines[i] = $"{c.Id}\t{c.Population}\t{(o.CSharp is null ? "-" : Sha256(o.CSharp))}\t{Sha256(o.Diagnostics)}\t{o.TreeHash ?? "-"}\t{o.IlHash ?? "-"}\t{o.Families ?? "-"}";
        });

        if (!failures.IsEmpty)
        {
            foreach (string f in failures.Order(StringComparer.Ordinal))
                stderr.WriteLine($"error: {f}");
            return 4;
        }

        File.WriteAllText(Path.Combine(outDir, "cases.tsv"), string.Join("\n", lines) + "\n");
        stdout.WriteLine($"captured {cases.Count} cases into {outDir}");
        return 0;
    }

    /// <summary>Whether <paramref name="text"/> is <c>K/N</c> with 0 &lt;= K &lt; N.</summary>
    private static bool TryShard(string text, out int shard, out int shards)
    {
        shard = 0;
        shards = 1;
        string[] parts = text.Split('/');
        return parts.Length == 2 && int.TryParse(parts[0], out shard) && int.TryParse(parts[1], out shards) && shards > 0 && shard >= 0 && shard < shards;
    }

    private static int Usage(TextWriter stderr, string message)
    {
        stderr.WriteLine($"error: {message}");
        stderr.WriteLine("usage: WiseOwl.Cobol.ArchOracle list | capture --out DIR [--jobs N] | parse --out DIR [--only IDS] [--jobs N] | digests --out FILE [--only IDS] [--jobs N] | memberrefs --out FILE [--only IDS] [--jobs N] | cil-census --out FILE [--only IDS] [--writers csharp,cecil,srm] [--sample N] [--shard K/N] [--no-run] [--jobs N]");
        return 2;
    }

    /// <summary>The UTF-8 text gzipped into <paramref name="path"/>.</summary>
    private static void WriteGzip(string path, string text)
    {
        using var file = File.Create(path);
        using var gzip = new System.IO.Compression.GZipStream(file, System.IO.Compression.CompressionLevel.Fastest);
        gzip.Write(Encoding.UTF8.GetBytes(text));
    }

    /// <summary>Lower-case hex SHA-256 of the UTF-8 text.</summary>
    internal static string Sha256(string text) =>
        Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(text)));
}
