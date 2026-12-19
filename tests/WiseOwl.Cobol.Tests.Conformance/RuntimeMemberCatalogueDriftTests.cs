// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ D3: EVERY MEMBER REFERENCE TO THE RUNTIME OR THE BASE LIBRARY IN THE ORACLE POPULATION'S ASSEMBLIES IS A CATALOGUE
/// ENTRY (kb/Work PB6850; plan PB-cecil-parity-plan-r2 §6). The census (<see cref="MemberReferenceCensus"/>) is what keeps the
/// generated <c>RuntimeMembers</c> catalogue from being a list somebody keeps: a new emitter that calls a runtime member the
/// runtime does not mark <c>[GeneratedCodeCallable]</c>, or a base-library member the manifest
/// (<c>src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt</c>) does not name, fails here with the line to add.
/// <para>This test compiles every <see cref="Stride"/>th case of the population in id order (a stride of 1 is the whole population;
/// the environment variable <c>WISEOWL_D3_STRIDE</c> sets it). The whole population runs every night through
/// <c>WiseOwl.Cobol.ArchOracle memberrefs --out FILE</c> (<see cref="MemberReferenceCensus.Run"/>, the nightly's <c>member-census</c>
/// job), which exits 5 on any miss; <see cref="TheCensus_FailsOnAPlantedMiss"/> holds that exit.</para>
/// </summary>
public sealed class RuntimeMemberCatalogueDriftTests
{
    private const int DefaultStride = 60;

    private static int Stride =>
        int.TryParse(Environment.GetEnvironmentVariable("WISEOWL_D3_STRIDE"), out int stride) && stride > 0 ? stride : DefaultStride;

    /// <summary>The population's sampled assemblies reference nothing the catalogue lacks.</summary>
    [Fact]
    public void EveryMemberReferenceOfTheSampledPopulation_IsACatalogueEntry()
    {
        IReadOnlyList<ArchOracle.OracleCase> population = ArchOracle.Population();
        ArchOracle.OracleCase[] sample = [.. population.Where((_, i) => i % Stride == 0)];
        Assert.NotEmpty(sample);

        // child-budget-exempt: the census compiles in-process on its own threads (MemberReferenceCensus.Missing), no child process.
        var missing = MemberReferenceCensus.Missing(sample, Environment.ProcessorCount, MemberReferenceCensus.Catalogued(), out int compiled);
        Assert.True(compiled > 0, $"none of the {sample.Length} sampled cases wrote an assembly");
        Assert.True(missing.Count == 0,
            $"{missing.Count} member references of {compiled} compiled assemblies are not in the catalogue. A runtime member: mark it "
            + "[GeneratedCodeCallable] in the runtime. A base-library member: add the line to src/WiseOwl.Cobol.Lowering/Tree/base-library.members.txt.\n"
            + string.Join("\n", missing.Select(m => $"{m.Key}    (first in {m.Value})")));
    }

    /// <summary>The whole-population census fails loudly: with one key a compiled case's assembly holds taken out of the catalogue, it
    /// exits 5 and names that key; with the catalogue whole, it exits 0 and writes an empty file.</summary>
    [Fact]
    public void TheCensus_FailsOnAPlantedMiss()
    {
        ArchOracle.OracleCase c = ArchOracle.Population().First(p => p.Id.StartsWith("suite/", StringComparison.Ordinal));
        var keys = new List<string>();
        ArchOracle.AssemblySink.Value = dlls => keys.AddRange(MemberReferenceCensus.KeysOf(dlls));
        try { c.Observe(); }
        finally { ArchOracle.AssemblySink.Value = null; }
        var catalogued = MemberReferenceCensus.Catalogued();
        string planted = keys.First(catalogued.Contains);

        string dir = ScratchDirectory.Create("d3census");
        try
        {
            string whole = Path.Combine(dir, "whole.tsv"), short_ = Path.Combine(dir, "planted.tsv");
            Assert.Equal(0, MemberReferenceCensus.Run([c], 1, catalogued, whole, TextWriter.Null));
            Assert.Equal("", File.ReadAllText(whole));
            var said = new StringWriter();
            Assert.Equal(5, MemberReferenceCensus.Run([c], 1, catalogued.Remove(planted), short_, said));
            Assert.Equal(planted + "\t" + c.Id + "\n", File.ReadAllText(short_));
            Assert.Contains("missing: " + planted, said.ToString(), StringComparison.Ordinal);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A program whose REPOSITORY expands a parameterized interface (§2002:9.3.13; <c>INTERFACE I-INT EXPANDS I-GEN USING
    /// BASE</c>) is written as two assemblies, the program's and the expansion's (DESIGN-external-repository §10.5): the census reads
    /// both, and the program's call of SHOW through the expansion's interface is a reference to the user's own code, which the
    /// catalogue of the runtime and the base library does not hold and is not asked for.</summary>
    [Fact]
    public void TheCensus_ReadsAnExpansionAssemblyAndLeavesOutReferencesIntoIt()
    {
        ArchOracle.OracleCase c = ArchOracle.Population().Single(p => p.Id == "suite/2002/2002-GR-9_3_13-p1");
        var told = new List<IReadOnlyList<string>>();
        var keys = new List<string>();
        ArchOracle.AssemblySink.Value = dlls => { told.Add([.. dlls.Select(Path.GetFileName)!]); keys.AddRange(MemberReferenceCensus.KeysOf(dlls)); };
        try { c.Observe(); }
        finally { ArchOracle.AssemblySink.Value = null; }

        Assert.Contains(told, dlls => dlls.Contains("I-INT.dll") && dlls.Count == 2);
        Assert.DoesNotContain(keys, k => k.Contains("[I-INT]", StringComparison.Ordinal));
        string dir = ScratchDirectory.Create("d3census");
        try { Assert.Equal(0, MemberReferenceCensus.Run([c], 1, MemberReferenceCensus.Catalogued(), Path.Combine(dir, "missing.tsv"), TextWriter.Null)); }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The catalogue's keys and the census's agree on a member both write: a key the catalogue holds is read back from
    /// a compiled assembly's own MemberRef in the same normalized text (the generator's text and the metadata reader's are one grammar).</summary>
    [Fact]
    public void TheCatalogueAndTheCensusWriteOneGrammar()
    {
        ArchOracle.OracleCase c = ArchOracle.Population().First(p => p.Id.StartsWith("suite/", StringComparison.Ordinal));
        var keys = new List<string>();
        ArchOracle.AssemblySink.Value = dlls => keys.AddRange(MemberReferenceCensus.KeysOf(dlls));
        try { c.Observe(); }
        finally { ArchOracle.AssemblySink.Value = null; }
        var catalogued = MemberReferenceCensus.Catalogued();
        Assert.NotEmpty(keys);
        Assert.Contains(keys, catalogued.Contains);
    }
}
