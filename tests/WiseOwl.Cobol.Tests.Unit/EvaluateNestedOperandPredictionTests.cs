// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ NESTED FUNCTION CALLS IN AN EVALUATE OPERAND PARSE IN WORK LINEAR IN THE NESTING. Legal source
/// <c>EVALUATE FUNCTION ABS(FUNCTION ABS(FUNCTION ABS(FUNCTION ABS(N)))) WHEN 1 …</c> never finished: the EVALUATE
/// subject's adaptive prediction looks through the whole operand, and ANTLR's SLL conflict test
/// (<c>PredictionMode.HasSLLConflictTerminatingPrediction</c>) copied the predicated configurations WITHOUT a merge
/// cache, re-merging every shared prediction-context subgraph once per path. The fix is in the ANTLR runtime itself, the
/// fork's build in <c>nuget-feed/</c> (README there); this test is what holds a later runtime pin to it.
/// <para>⛔ The witness is ALLOCATION, never the clock: the bytes the compiling thread allocates while
/// it checks the program, at depths 1, 2 and 3, after one discarded warm-up compile. Lookahead depth, ATN transitions and
/// the configuration count stay linear even under the defect (ANTLR merges configurations per state); what multiplied
/// was the prediction contexts the merges built, and every one is an allocation, on the thread a compile runs on
/// (<see cref="DeepStack"/>). The parser's DFA cache is shared by every parse in the process, so what a level costs depends
/// on what other tests parsed before: the first level costs 52 MB in a fresh process, and each level after it between 14 KB and
/// 1 MB. The bound is therefore three times the level before, and never less than 10 MB: the defective 4.13.2 took
/// 2,335 MB for the third level.</para>
/// </summary>
public sealed class EvaluateNestedOperandPredictionTests
{
    /// <summary>More than any level costs where the parser has parsed a level before it.</summary>
    private const long WarmParserBytes = 10_000_000;

    [Fact]
    public void NestedFunctionCallsInAnEvaluateSubject_PredictionWorkIsLinearInDepth()
    {
        CheckAllocation(1);   // warm-up, discarded: the first compile in a process allocates its one-time state
        long one = CheckAllocation(1), two = CheckAllocation(2), three = CheckAllocation(3);
        long first = two - one, second = three - two;
        Assert.True(second <= Math.Max(3 * first, WarmParserBytes),
            $"checking the EVALUATE with 1, 2 and 3 nested calls allocated {one:N0}, {two:N0} and {three:N0} bytes: the "
            + $"third level cost {second:N0} against {first:N0} for the second — prediction multiplies per level, the "
            + "ANTLR merge-cache defect of kb/Work PB3504 is back (is the Antlr4.Runtime.Standard pin the fork's build?)");
    }

    [Theory]
    [InlineData("EVALUATE {0} WHEN 1 CONTINUE END-EVALUATE")]
    [InlineData("EVALUATE N WHEN {0} CONTINUE END-EVALUATE")]
    [InlineData("EVALUATE TRUE WHEN {0} = 1 CONTINUE END-EVALUATE")]
    [InlineData("EVALUATE N WHEN {0} THRU 9 CONTINUE END-EVALUATE")]
    public void SixNestedFunctionCallsInAnEvaluateOperand_Compile(string statement)
        => Assert.True(Check(statement, 6).Success, "a legal EVALUATE with six nested FUNCTION calls must compile");

    private static long CheckAllocation(int depth) => DeepStack.Run(() =>   // the thread a compile runs on
    {
        long before = GC.GetAllocatedBytesForCurrentThread();
        var result = Check("EVALUATE {0} WHEN 1 CONTINUE END-EVALUATE", depth);
        long allocated = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.True(result.Success, $"depth {depth}: {string.Join("; ", result.Diagnostics.Errors())}");
        return allocated;
    });

    private static CompilerDriver.Result Check(string statement, int depth)
    {
        string operand = "N";
        for (int i = 0; i < depth; i++) operand = $"FUNCTION ABS({operand})";
        string source = "IDENTIFICATION DIVISION.\nPROGRAM-ID. PB3504U.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            + "01 N PIC S9(8).\nPROCEDURE DIVISION.\nMAIN-PARA.\n" + string.Format(statement, operand) + "\nSTOP RUN.\n";
        string dir = ScratchDirectory.Create("WiseOwlCobol_PB3504_");
        try
        {
            string src = Path.Combine(dir, "pb3504u.cob");
            File.WriteAllText(src, source);
            return CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(2014), Path.Combine(dir, "pb3504u.dll"), CheckOnly: true, SourceFormat: InitialReferenceFormat.Free), new RoslynBackend());
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
