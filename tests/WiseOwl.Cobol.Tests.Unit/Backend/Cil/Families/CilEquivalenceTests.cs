// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A PROGRAM THE CIL BACK ENDS ACCEPT RUNS AS THE C# BACK END'S DOES, AND AS THE SPEC SAYS (kb/Work PB6834 P6). Each
/// accepted witness (<see cref="CilWitnesses"/>) is compiled by csharp, srm and cecil through
/// <see cref="WiseOwl.Cobol.Compiler.CompilerDriver.Compile"/> and each assembly is run: every run's standard output,
/// standard error and exit status, and every file it names (<see cref="CilWitnessProgram.Files"/>), equal the values the witness computes from its cited rule, so the
/// three are equal to each other and to the standard.
/// </summary>
public sealed class CilEquivalenceTests
{
    /// <summary>The accepted witnesses, by name.</summary>
    public static TheoryData<string> Witnesses => [.. CilWitnesses.Admitted.Select(w => w.Name)];

    [Theory]
    [MemberData(nameof(Witnesses))]
    public void EveryBackEnd_CompilesAndRunsTheWitness_AsItsRuleSays(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations)
                Assert.True(c.Result.Success, CilWitness.Describe(c));
            var runs = compilations.Select(c => (c.Backend, Run: CilWitness.Run(c))).ToList();
            foreach (var (backend, run) in runs)
            {
                string who = $"{BackendNames.Of(backend)} on {witness}";
                Assert.True(witness.Expected == run.Stdout, $"{who}: stdout\nexpected: {witness.Expected}\nactual:   {run.Stdout}\nstderr: {run.Stderr}");
                Assert.True(witness.Stderr == run.Stderr, $"{who}: stderr\nexpected: {witness.Stderr}\nactual:   {run.Stderr}");
                Assert.True(witness.ExitCode == run.ExitCode, $"{who}: exit status {run.ExitCode}, expected {witness.ExitCode}");
            }
            foreach (CilCompilation c in compilations)
                foreach (var (file, expected) in witness.Files)
                {
                    string path = Path.Combine(c.Directory, file);
                    Assert.True(File.Exists(path), $"{BackendNames.Of(c.Backend)} on {witness}: the run wrote no {file}");
                    string actual = File.ReadAllText(path).Replace("\r\n", "\n");
                    Assert.True(expected == actual, $"{BackendNames.Of(c.Backend)} on {witness}: {file}\nexpected: {expected}\nactual:   {actual}");
                }
        });
    }

    /// <summary>The accepted witnesses that wait for a family's conversion, by name.</summary>
    public static TheoryData<string> WaitingWitnesses => [.. CilWitnesses.Waiting.Select(w => w.Name)];

    /// <summary>⛔ A WAITING WITNESS IS REFUSED IN THE NAME OF EXACTLY THE FAMILIES IT WAITS FOR (kb/Work PB6939; <see cref="CilWitness.AssertRefusedNaming"/>), and the C#
    /// back end runs it as its rule says. When a conversion admits it, this fails until its Pending list is emptied, so it rejoins <see cref="CilWitnesses.Admitted"/>.</summary>
    [Theory]
    [MemberData(nameof(WaitingWitnesses))]
    public void AWaitingWitness_IsRefusedNamingTheFamiliesItWaitsFor_AndRunsUnderCSharp(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.All, compilations =>
        {
            foreach (CilCompilation c in compilations)
            {
                if (c.Backend != BackendId.CSharp)
                {
                    CilWitness.AssertRefusedNaming(witness, c, witness.Pending);
                    continue;
                }
                Assert.True(c.Result.Success, CilWitness.Describe(c));
                var run = CilWitness.Run(c);
                Assert.True(witness.Expected == run.Stdout, $"csharp on {witness}: stdout\nexpected: {witness.Expected}\nactual:   {run.Stdout}");
            }
        });
    }

    /// <summary>The lowering is deterministic and writer-neutral, so srm's and cecil's images of a witness (assembly and
    /// portable PDB) decode to one <see cref="IlDecodedView"/>: the same tables, bodies, references and debug data.</summary>
    [Theory]
    [MemberData(nameof(Witnesses))]
    public void SrmAndCecil_WriteImagesThatDecodeToOneView(string name)
    {
        CilWitnessProgram witness = CilWitnesses.All.Single(w => w.Name == name);
        CilWitness.WithEach(witness, CilWitness.Cil, compilations =>
        {
            foreach (CilCompilation c in compilations) Assert.True(c.Result.Success, CilWitness.Describe(c));
            string[] views = [.. compilations.Select(c => IlDecodedView.Decode(File.ReadAllBytes(c.Dll), File.ReadAllBytes(c.Pdb)))];
            Assert.True(views[0] == views[1], $"{witness}: srm and cecil disagree\n{IlDecodedView.Difference(views[0], views[1])}");
        });
    }
}
