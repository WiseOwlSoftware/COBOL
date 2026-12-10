// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE ORACLE'S POPULATION IS THE SUITES' POPULATION (docs/rearchitecture/
/// DESIGN-architecture-review.md §4): every <c>[PartitionedRowSource]</c> of this assembly is enrolled in
/// <see cref="ArchOracle.Sources"/>, every row it yields is an oracle case (only the empty-manifest sentinel is not),
/// two rows of one source are never one case, and an observation carries no machine-specific path or clock reading —
/// so a new golden, a new partitioned population or a non-portable capture cannot escape the oracle a restructuring
/// wave compares against.
/// </summary>
/// <remarks>The drift is pinned on the ENUMERATOR, never on a recorded capture: nothing is committed.
/// A capture is a pure function of its commit, so <c>scripts/arch/compare_oracle.py</c> compares a change with the
/// capture of its own base commit, made on demand; a committed baseline could describe only the tree it was recorded
/// on, never the tree GitHub's merge queue builds a pull request into.</remarks>
public sealed class ArchOracleDriftTests
{
    /// <summary>The partitioned theory families' row sources, from the partition audit's own census.</summary>
    [Fact]
    public void EveryPartitionedRowSource_IsEnrolledInTheOracle()
    {
        var audit = TestPartitionAudit.Audit(typeof(ArchOracle).Assembly);
        Assert.NotEmpty(audit.Families);
        var declared = audit.Families
            .SelectMany(f => f.RowSources.Select(m => $"{f.BaseDefinition.Name}.{m}"))
            .Order(StringComparer.Ordinal).ToList();
        var enrolled = ArchOracle.Sources.Select(s => $"{s.Family.Name}.{s.Member}").Order(StringComparer.Ordinal).ToList();
        var missing = declared.Except(enrolled).ToList();
        var stale = enrolled.Except(declared).ToList();
        Assert.True(missing.Count == 0 && stale.Count == 0,
            "the oracle's sources must be exactly the assembly's partitioned row sources.\n"
            + $"  not enrolled (add to ArchOracle.Sources with the compile its theory performs): {string.Join(", ", missing)}\n"
            + $"  enrolled but no longer a row source: {string.Join(", ", stale)}");
    }

    /// <summary>Count and identity: every non-sentinel row of every source is a case, one row is one case, and the
    /// population is exactly the union of the sources' cases, once each.</summary>
    [Fact]
    public void ThePopulation_IsTheSourcesRows_CaseForCase()
    {
        var union = new HashSet<string>(StringComparer.Ordinal);
        var problems = new List<string>();
        foreach (var source in ArchOracle.Sources)
        {
            var rowIds = new Dictionary<string, string>(StringComparer.Ordinal);
            int rows = 0;
            foreach (object[] row in source.Rows())
            {
                string display = string.Join(", ", row);
                var cases = source.ToCases(row).ToList();
                if (cases.Count == 0)
                {
                    if (row[0] is not ("shell" or "sentinel"))
                        problems.Add($"{source.Member}: row ({display}) yields no oracle case");
                    continue;
                }

                rows++;
                union.UnionWith(cases.Select(c => c.Id));
                // A row's own case is its last (a NIST row yields its chain predecessors first).
                if (!rowIds.TryAdd(cases[^1].Id, display))
                    problems.Add($"{source.Member}: rows ({rowIds[cases[^1].Id]}) and ({display}) are one case {cases[^1].Id}");
            }

            if (rows == 0) problems.Add($"{source.Member}: yields no rows at all — the oracle would assert nothing for it");
        }

        var population = ArchOracle.Population().Select(c => c.Id).ToList();
        Assert.Equal(population.Count, population.Distinct(StringComparer.Ordinal).Count());
        Assert.True(problems.Count == 0, string.Join("\n", problems));
        Assert.True(union.SetEquals(population),
            $"population and the sources' cases differ: {string.Join(", ", union.Except(population).Concat(population.Except(union)).Take(10))}");
    }

    /// <summary>An observation is the same on every machine and every run: no absolute repository or temporary path
    /// survives it, and a compilation that reads the compile clock is masked. Exercised on the three shapes that carry
    /// one — a run-time source position (EXCEPTION-LOCATION), a default-library search that names the working
    /// directory (CBL3620), and WHEN-COMPILED.</summary>
    [Fact]
    public void AnObservation_IsPortable_AndRepeatable()
    {
        var population = ArchOracle.Population().ToDictionary(c => c.Id, StringComparer.Ordinal);
        string Positive(string text) => population.Keys.First(id => id.Split('/') is ["suite", var edition, var test]
            && File.ReadAllText(Path.Combine(SuiteManifest.Root, SuiteManifest.Manifest.Editions[edition][test].Source))
                .Contains(text));
        string missingLibrary = population.Keys.First(id => id.StartsWith("refusal/", StringComparison.Ordinal)
            && SuiteManifest.Manifest.Refusals[id["refusal/".Length..].Split('@')[0]].Expect.Contains("CBL3620"));

        string[] machineSpecific = [TestRepo.Root, Path.GetTempPath()];
        foreach (string id in new[] { Positive("EXCEPTION-LOCATION"), Positive("WHEN-COMPILED"), missingLibrary })
        {
            var first = population[id].Observe();
            var second = population[id].Observe();
            Assert.Equal(first, second);
            foreach (string text in new[] { first.Diagnostics, first.CSharp ?? "" })
            {
                foreach (string path in machineSpecific)
                {
                    string trimmed = Path.TrimEndingDirectorySeparator(path);
                    Assert.False(text.Contains(trimmed, StringComparison.OrdinalIgnoreCase)
                                 || text.Contains(trimmed.Replace(@"\", @"\\"), StringComparison.OrdinalIgnoreCase),
                        $"{id}: the observation carries the machine path {trimmed}");
                }
            }
        }
    }

    /// <summary>THE PROGRAM DIGEST the differential carries a case on (scripts/gate_differential.py), over
    /// fresh compiles (never the cache): one program compiled in two directories is one digest, two programs are two; a
    /// compile that read the clock (FUNCTION WHEN-COMPILED) is named <see cref="ArchOracle.ClockProgram"/>, and one that
    /// read the environment (a <c>&gt;&gt;DEFINE … AS PARAMETER</c>, §2023:7.3.11.4 GR4) <see cref="ArchOracle.AmbientProgram"/>,
    /// so neither is ever carried; a compile's absent probes outside its directory are recorded, portably.</summary>
    [Fact]
    public void TheProgramDigest_NamesTheProgram_AndRefusesAnAmbientCompile()
    {
        static string Program(string id, string data, string body) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. " + id + ".\n" + data
            + "       PROCEDURE DIVISION.\n" + body + "           STOP RUN.\n";
        const string ws = "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 WS-A PIC X(5) VALUE \"PLAIN\".\n";
        string plain = Program("PB4333A", ws, "           DISPLAY WS-A.\n");
        string other = Program("PB4333A", ws, "           DISPLAY WS-A WS-A.\n");
        string clock = Program("PB4333C", "", "           DISPLAY FUNCTION WHEN-COMPILED.\n");
        string ambient = "       >>DEFINE PB4333-NO-SUCH-VARIABLE AS PARAMETER\n" + Program("PB4333E", "", "           DISPLAY \"E\".\n");
        string copies = Program("PB4333K", "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       COPY PB4333ABSENT.\n", "           DISPLAY \"K\".\n");
        var dirs = new List<string>();
        ArchOracle.Observation Observe(string source)
        {
            string dir = ScratchDirectory.Create("pb4333-");
            dirs.Add(dir);
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompiledProgramCache.CompileCold(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, "prog.dll")));
            return ArchOracle.Observe(dir, r);
        }

        try
        {
            var first = Observe(plain);
            var again = Observe(plain);
            Assert.Matches("^[0-9a-f]{64}$", first.Program!);
            Assert.Equal(first.Program, again.Program);
            Assert.NotEqual(first.Program, Observe(other).Program);
            Assert.Equal(ArchOracle.ClockProgram, Observe(clock).Program);
            Assert.Equal(ArchOracle.AmbientProgram, Observe(ambient).Program);
            // A COPY of a text-name neither the scratch nor the working directory holds: the working directory's absent
            // probe is recorded, portably, so a library text appearing there later refuses the carry.
            var copied = Observe(copies);
            Assert.Contains(copied.Absent ?? [], p => p.Contains("PB4333ABSENT", StringComparison.OrdinalIgnoreCase)
                && (p.StartsWith("<repo>/", StringComparison.Ordinal) || Path.IsPathRooted(p)));
            // Every absent probe is portable: none spells this machine's repository root.
            Assert.All([.. first.Absent ?? [], .. copied.Absent ?? []], p => Assert.DoesNotContain(TestRepo.Root, p, StringComparison.OrdinalIgnoreCase));
        }
        finally
        {
            foreach (string d in dirs) ScratchDirectory.Remove(d);
        }
    }

    /// <summary>THE TREE HASH AND THE ROSLYN-IL HASH FOLLOW THE PROGRAM (kb/Work PB6856; plan r2 W1-10). Both come from the one cold compile
    /// the observation makes: the same source twice is the same pair of 64-hex hashes; a program with another statement has another tree and
    /// another IL; a program that reads the compile clock has a real IL hash with its WHEN-COMPILED stamp masked, the same for two compiles at
    /// two times and another for another statement (never a placeholder <c>--presentation</c> would accept a C# change on);
    /// a refused program has no IL; and a comment line ahead of the source moves every line directive of the generated C# (so its text
    /// and its hash change) while the IL, which has no line numbers, is the hash it was: the proof
    /// <c>compare_oracle.py --presentation</c> accepts a presentation change on.</summary>
    [Fact]
    public void TheTreeAndIlHashes_FollowTheProgram_AndAPresentationChangeLeavesTheIlAlone()
    {
        static string Program(string id, string data, string body) =>
            "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. " + id + ".\n" + data
            + "       PROCEDURE DIVISION.\n" + body + "           STOP RUN.\n";
        const string ws = "       DATA DIVISION.\n       WORKING-STORAGE SECTION.\n       01 WS-A PIC X(5) VALUE \"PLAIN\".\n";
        string plain = Program("PB6856A", ws, "           DISPLAY WS-A.\n");
        string other = Program("PB6856A", ws, "           DISPLAY WS-A WS-A.\n");
        string shifted = "      * a comment line that moves every later line\n" + plain;
        string clock = Program("PB6856C", "", "           DISPLAY FUNCTION WHEN-COMPILED.\n");
        string clockOther = Program("PB6856C", "", "           DISPLAY FUNCTION WHEN-COMPILED.\n           DISPLAY \"X\".\n");
        string refused = Program("PB6856R", "", "           DISPLAY NO-SUCH-ITEM.\n");
        var dirs = new List<string>();
        ArchOracle.Observation Observe(string source)
        {
            string dir = ScratchDirectory.Create("pb6856-");
            dirs.Add(dir);
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            using var cold = CompiledProgramCache.Cold(emitTree: true);
            var r = CompiledProgramCache.CompileCold(new CompilerDriver.Options(src, EditionInfo.Of(2023), Path.Combine(dir, "prog.dll")));
            return ArchOracle.Observe(dir, r);
        }

        try
        {
            var first = Observe(plain);
            Assert.Matches("^[0-9a-f]{64}$", first.TreeHash!);
            Assert.Matches("^[0-9a-f]{64}$", first.IlHash!);
            var again = Observe(plain);
            Assert.Equal((first.TreeHash, first.IlHash), (again.TreeHash, again.IlHash));
            var changed = Observe(other);
            Assert.NotEqual(first.TreeHash, changed.TreeHash);
            Assert.NotEqual(first.IlHash, changed.IlHash);
            var clocked = Observe(clock);
            Assert.Matches("^[0-9a-f]{64}$", clocked.IlHash!);
            Assert.Equal(clocked.IlHash, Observe(clock).IlHash);   // a second compile, at another time
            Assert.NotEqual(clocked.IlHash, Observe(clockOther).IlHash);
            Assert.Null(Observe(refused).IlHash);
            var moved = Observe(shifted);
            Assert.NotEqual(first.CSharp, moved.CSharp);
            Assert.Equal(first.IlHash, moved.IlHash);
        }
        finally
        {
            foreach (string d in dirs) ScratchDirectory.Remove(d);
        }
    }

    /// <summary>AN OBSERVATION IS THE SAME COLD OR WARM (kb/Work PB5862, PB6989): the oracle observes a compile through the same path a
    /// case does (the source staged beside the store's own, the compile made by the store), twice, of a program no store has seen.
    /// The first compile MISSes and stores; the second HITs, and its result carries the inputs the first recorded
    /// (<see cref="WiseOwl.Cobol.Frontend.Common.CompilationInputs.Replayed"/>), so a digest taken from the hit is the digest of the compile it replays:
    /// the program differential's capture takes it through the store (<see cref="ArchOracle.OracleCase.Digest"/>) and compiles each
    /// program once for the host and the capture together. A compile for real, with the oracle's whole observation (the emit tree, the IL),
    /// makes the digest's C#, diagnostics and program.</summary>
    [Fact]
    public void AnObservation_IsTheSame_WhetherTheStoreIsColdOrWarm()
    {
        string unique = Guid.NewGuid().ToString("N")[..12].ToUpperInvariant();
        string source = "       IDENTIFICATION DIVISION.\n       PROGRAM-ID. PB5862.\n       PROCEDURE DIVISION.\n"
            + "           DISPLAY \"" + unique + "\".\n           STOP RUN.\n";
        string staged = Path.Combine(CompiledProgramCache.StagedRoot, "pb6989-" + unique, "pb5862.cob");
        Directory.CreateDirectory(Path.GetDirectoryName(staged)!);
        File.WriteAllText(staged, source);
        string root = Path.Combine(Path.GetDirectoryName(staged)!, "store");
        bool? hit = null;
        var oracle = new ArchOracle.OracleCase("pb5862/" + unique, "pb5862", () => ArchOracle.InScratch(dir =>
        {
            var (result, wasHit) = CompiledProgramCache.CompileThrough(
                new CompilerDriver.Options(staged, EditionInfo.Of(2023), Path.Combine(dir, "pb5862.dll")), root);
            hit = wasHit;
            return result;
        }));
        try
        {
            var cold = oracle.Digest();
            Assert.False(hit);
            var warm = oracle.Digest();
            Assert.True(hit);
            Assert.Equal(cold, warm);
            Assert.Matches("^[0-9a-f]{64}$", cold.Program!);
            ArchOracle.Observation real;
            using (CompiledProgramCache.Cold(emitTree: true))
                real = ArchOracle.InScratch(dir => CompiledProgramCache.CompileCold(
                    new CompilerDriver.Options(staged, EditionInfo.Of(2023), Path.Combine(dir, "pb5862.dll"))));
            Assert.NotNull(real.IlHash);
            Assert.Null(cold.IlHash);
            Assert.Equal((cold.CSharp, cold.Diagnostics, cold.Program, string.Join('|', cold.Absent ?? [])),
                (real.CSharp, real.Diagnostics, real.Program, string.Join('|', real.Absent ?? [])));
        }
        finally { ScratchDirectory.Remove(Path.GetDirectoryName(staged)!); }
    }
}
