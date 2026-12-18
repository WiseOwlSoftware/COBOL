// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>
/// ⛔ A DEBUGGER STOPS AT A COBOL STATEMENT AND EVALUATES A COBOL ITEM BY NAME, IN EVERY BACK END'S IMAGE (kb/Work PB7250). The program runs under the CLR's debugging
/// engine (<see cref="ManagedDebugger"/>), a breakpoint at the source line of a statement stops it before the statement runs, and the items the statements before it
/// changed are read there by their names, as fields of the program's object. The C# back end's image is the control; srm's and cecil's must stop at the same statement in
/// the same method and show the same values.
/// <para>The witness is cil2 (<see cref="CilWitnesses.Cil2"/>), stopped at DISPLAY B A. The values are its rules': MOVE 5 TO A makes A +5 and MOVE A TO B makes B 5
/// (§2023:14.9.25.4 GR6d2a, GR6d2b); ADD A 3 TO B adds 5 + 3 = 8 to B, 13 (§2023:14.9.2.4 GR1); ADD 1 TO A B makes A 6 and B 14. The typed-native carrier of an
/// integer item holds its value: A is 6 and B is 14.</para>
/// </summary>
public sealed class CilDebuggerTests
{
    /// <summary>The three back ends, by name.</summary>
    public static TheoryData<string> BackEnds => [.. CilWitness.All.Select(BackendNames.Of)];

    [Theory]
    [MemberData(nameof(BackEnds))]
    public void ADebugger_StopsAtAStatement_AndEvaluatesItemsByName(string backend)
    {
        BackendId id = CilWitness.All.Single(b => BackendNames.Of(b) == backend);
        CilWitnessProgram witness = CilWitnesses.Cil2;
        int line = Array.FindIndex(witness.Source.Split('\n'), l => l.Trim() == "DISPLAY B A.") + 1;
        Assert.True(line > 0, "the witness has no DISPLAY B A. line");
        CilCompilation compilation = CilWitness.Compile(witness, id);
        try
        {
            Assert.True(compilation.Result.Success, CilWitness.Describe(compilation));
            DebugStop stop = ManagedDebugger.RunToLine(compilation.Dll, witness.SourceFile, line, ["A", "B"]);
            Assert.Equal("Cobol.cil2._PRG_CIL2::__Dispatch", stop.Method);
            Assert.Equal(stop.BreakpointOffset, stop.IlOffset);
            Assert.Equal(1, stop.Hits);
            Assert.Equal(6L, stop.Fields["A"]);
            Assert.Equal(14L, stop.Fields["B"]);
        }
        finally
        {
            ScratchDirectory.Remove(compilation.Directory);
        }
    }
}
