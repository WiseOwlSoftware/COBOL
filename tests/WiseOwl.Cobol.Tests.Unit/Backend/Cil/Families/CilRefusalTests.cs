// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// The IL emitter refuses no construct (<c>CilBackend.Print</c>): each construct witness (<see cref="CilRefusalWitnesses"/>) compiles under srm and cecil, and its run writes what the
/// C# image of the same tree writes.
/// </summary>
public sealed class CilRefusalTests
{
    /// <summary>The construct witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilRefusalWitnesses.All.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void BothCilBackEnds_TakeTheWitness_AndRunItAsCSharpDoes(string name)
    {
        CilWitnessProgram witness = CilRefusalWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            CilCompilation csharp = compilations.Single(c => c.Backend == BackendId.CSharp);
            Assert.True(csharp.Result.Success, "the witness must be a program the C# back end compiles: " + CilWitness.Describe(csharp));
            var expected = CilWitness.Run(csharp);
            foreach (CilCompilation c in compilations.Where(c => c.Backend != BackendId.CSharp))
            {
                string who = CilWitness.Describe(c);
                Assert.True(c.Result.Success, $"{who}\nthe IL emitter must take every construct");
                var run = CilWitness.Run(c);
                Assert.True(expected.Stdout == run.Stdout, $"{who}: stdout\nexpected (csharp): {expected.Stdout}\nactual:            {run.Stdout}");
                Assert.True(expected.Stderr == run.Stderr, $"{who}: stderr\nexpected (csharp): {expected.Stderr}\nactual:            {run.Stderr}");
                Assert.True(expected.ExitCode == run.ExitCode, $"{who}: exit status {run.ExitCode}, csharp's {expected.ExitCode}");
            }
        });
    }
}
