// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ THE IL PRINTER'S FRONTIER (kb/Work PB6834 P6, PB6939; <c>CilBackend.Print</c>). Each frontier witness (<see cref="CilRefusalWitnesses"/>) compiles under the C# back
/// end, so the source is valid. A witness with pending families (<see cref="CilWitnessProgram.Pending"/>) is refused by srm and cecil in the name of exactly those
/// families, and nothing is written (<see cref="CilWitness.AssertRefusedNaming"/>); a witness with none compiles under both and its run writes what the C# image of
/// the same tree writes. A family's conversion moves its witnesses across the frontier, and the test says which list to change.
/// </summary>
public sealed class CilRefusalTests
{
    /// <summary>The frontier witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilRefusalWitnesses.All.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void BothCilBackEnds_RefuseTheWitness_NamingExactlyItsPendingFamilies_OrRunItAsCSharpDoes(string name)
    {
        CilWitnessProgram witness = CilRefusalWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            CilCompilation csharp = compilations.Single(c => c.Backend == BackendId.CSharp);
            Assert.True(csharp.Result.Success, "the frontier witness must be a program the C# back end compiles: " + CilWitness.Describe(csharp));
            var expected = CilWitness.Run(csharp);
            foreach (CilCompilation c in compilations.Where(c => c.Backend != BackendId.CSharp))
            {
                if (witness.Pending.Count > 0)
                {
                    CilWitness.AssertRefusedNaming(witness, c, witness.Pending);
                    continue;
                }
                string who = CilWitness.Describe(c);
                Assert.True(c.Result.Success, $"{who}\nthe witness names no pending family, so the IL emitter must take it");
                var run = CilWitness.Run(c);
                Assert.True(expected.Stdout == run.Stdout, $"{who}: stdout\nexpected (csharp): {expected.Stdout}\nactual:            {run.Stdout}");
                Assert.True(expected.Stderr == run.Stderr, $"{who}: stderr\nexpected (csharp): {expected.Stderr}\nactual:            {run.Stderr}");
                Assert.True(expected.ExitCode == run.ExitCode, $"{who}: exit status {run.ExitCode}, csharp's {expected.ExitCode}");
            }
        });
    }
}
