// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ D3: EVERY MEMBER REFERENCE TO THE RUNTIME OR THE BASE LIBRARY IN THE ORACLE POPULATION'S ASSEMBLIES IS A CATALOGUE
/// ENTRY (kb/Work PB6850; plan PB-cecil-parity-plan-r2 §6). The census (<see cref="MemberReferenceCensus"/>) is what keeps the
/// generated <c>RuntimeMembers</c> catalogue from being a list somebody keeps: a new emitter that calls a runtime member the
/// runtime does not mark <c>[GeneratedCodeCallable]</c>, or a base-library member the manifest
/// (<c>src/WiseOwl.Cobol.Backend.Cil/Catalog/base-library.members.txt</c>) does not name, fails here with the line to add.
/// <para>This test compiles every <see cref="Stride"/>th case of the population in id order (a stride of 1 is the whole population;
/// the environment variable <c>WISEOWL_D3_STRIDE</c> sets it). The whole population runs through
/// <c>WiseOwl.Cobol.ArchOracle memberrefs --out FILE</c> (the oracle's verbs, <see cref="ArchOracle.Run"/>).</para>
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

        var missing = MemberReferenceCensus.Missing(sample, Environment.ProcessorCount, out int compiled);
        Assert.True(compiled > 0, $"none of the {sample.Length} sampled cases wrote an assembly");
        Assert.True(missing.Count == 0,
            $"{missing.Count} member references of {compiled} compiled assemblies are not in the catalogue. A runtime member: mark it "
            + "[GeneratedCodeCallable] in the runtime. A base-library member: add the line to src/WiseOwl.Cobol.Backend.Cil/Catalog/base-library.members.txt.\n"
            + string.Join("\n", missing.Select(m => $"{m.Key}    (first in {m.Value})")));
    }

    /// <summary>The catalogue's keys and the census's agree on a member both write: a key the catalogue holds is read back from
    /// a compiled assembly's own MemberRef in the same normalized text (the generator's text and the metadata reader's are one grammar).</summary>
    [Fact]
    public void TheCatalogueAndTheCensusWriteOneGrammar()
    {
        ArchOracle.OracleCase c = ArchOracle.Population().First(p => p.Id.StartsWith("suite/", StringComparison.Ordinal));
        var keys = new List<string>();
        ArchOracle.AssemblySink.Value = dll => keys.AddRange(MemberReferenceCensus.KeysOf(dll));
        try { c.Observe(); }
        finally { ArchOracle.AssemblySink.Value = null; }
        var catalogued = MemberReferenceCensus.Catalogued();
        Assert.NotEmpty(keys);
        Assert.Contains(keys, catalogued.Contains);
    }
}
