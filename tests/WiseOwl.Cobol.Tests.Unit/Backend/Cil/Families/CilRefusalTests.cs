// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A PROGRAM THE CIL LOWERING DOES NOT COMPILE IS REFUSED BY NAME, AND NOTHING IS WRITTEN (kb/Work PB6834 P6;
/// <c>CilBackend.Emit</c>). Each refusal witness (<see cref="CilRefusalWitnesses"/>) compiles under the C# back end, so the
/// source is valid; under srm and under cecil the outcome is <see cref="CompilerDriver.Outcome.BackendRefused"/>, its
/// diagnostics are exactly the CIL0001 refusals the witness states (family and shape, in order, no other error), and the
/// compilation's directory holds no assembly and no PDB.
/// </summary>
public sealed class CilRefusalTests
{
    /// <summary>The refusal witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilRefusalWitnesses.All.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void BothCilBackEnds_RefuseTheWitness_ByExactlyItsRefusals_AndWriteNothing(string name)
    {
        CilWitnessProgram witness = CilRefusalWitnesses.All.Single(w => w.Name == name);
        Assert.NotEmpty(witness.Refusals);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            CilCompilation csharp = compilations.Single(c => c.Backend == BackendId.CSharp);
            Assert.True(csharp.Result.Success, "the refusal witness must be a program the C# back end compiles: " + CilWitness.Describe(csharp));
            foreach (CilCompilation c in compilations.Where(c => c.Backend != BackendId.CSharp))
            {
                string who = CilWitness.Describe(c);
                Assert.True(c.Result.Status == CompilerDriver.Outcome.BackendRefused, who);
                string[] expected = [.. witness.Refusals.Select(r => new CilRefusal(r.Family, r.Shape, null).ToDiagnostic(c.Backend).Message)];
                string[] actual = [.. c.Result.Diagnostics.Where(d => d.Severity == DiagnosticSeverity.Error)
                    .Select(d => d.Code == CilRefusal.Code ? d.Message : $"{d.Code}: {d.Message}")];
                Assert.True(expected.SequenceEqual(actual),
                    $"{who}\nexpected:\n  {string.Join("\n  ", expected)}\nactual:\n  {string.Join("\n  ", actual)}");
                // Nothing of the witness's own is written (a repository module the witness reads was published before it).
                Assert.False(File.Exists(c.Dll), $"{who}: the refused compilation wrote {c.Dll}");
                Assert.False(File.Exists(c.Pdb), $"{who}: the refused compilation wrote {c.Pdb}");
                if (witness.Repository is null)
                {
                    Assert.Empty(Directory.EnumerateFiles(c.Directory, "*.dll"));
                    Assert.Empty(Directory.EnumerateFiles(c.Directory, "*.pdb"));
                }
            }
        });
    }
}
