// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a program costs that contains many programs and describes many GLOBAL items (§2023:8.4.6.2.1 GR1 makes each a name of each contained program): in proportion to its text, and not to the
/// number of contained programs times the number of items. The measure is the bytes the bind allocates, never a time.</summary>
public sealed class ContainedProgramCostTests
{
    /// <summary>A program with <paramref name="count"/> GLOBAL records and as many contained programs, each of which names a data item, a condition-name and an index-name of one record.</summary>
    private static string Program(int count)
    {
        var text = new StringBuilder("IDENTIFICATION DIVISION.\nPROGRAM-ID. OUTERMOST-P.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n");
        for (int i = 0; i < count; i++)
            text.Append(CultureInfo.InvariantCulture, $"01 G{i} GLOBAL.\n   05 M{i} PIC 9(4) VALUE 1.\n      88 C{i} VALUE 1.\n   05 T{i} OCCURS 3 INDEXED BY X{i} PIC X.\n");
        text.Append("PROCEDURE DIVISION.\nMAIN-P.\n    GOBACK.\n");
        for (int i = 0; i < count; i++)
            text.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. N{i}.\nPROCEDURE DIVISION.\nNEXT-P.\n    IF C{i} ADD 1 TO M{i}.\n")
                .Append(CultureInfo.InvariantCulture, $"    SET X{i} TO 2.\n    MOVE \"Q\" TO T{i} (X{i}).\n    GOBACK.\nEND PROGRAM N{i}.\n");
        return text.Append("END PROGRAM OUTERMOST-P.\n").ToString();
    }

    private static long Allocated(string source)
    {
        long before = GC.GetAllocatedBytesForCurrentThread();
        var group = RepositoryCodecTests.Bind(source, 2023);
        long bytes = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.NotEmpty(group.Units);
        return bytes;
    }

    [Fact]
    public void ContainedProgramsBesideManyGlobalItems_CostWhatTheTextIs()
    {
        Allocated(Program(20));   // what is made once
        long few = Allocated(Program(100)), many = Allocated(Program(400));
        Assert.True(few > 1_000_000, $"{few} bytes: the bind runs on another thread and nothing is measured");
        Assert.True(many < 6 * few, $"100 programs and 100 records allocated {few:N0} bytes, and four times as many {many:N0}");
    }
}
