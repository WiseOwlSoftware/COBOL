// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// AN INSTANCE OBJECT THE RUN UNIT CAN NO LONGER USE IS DESTROYED WHILE THE RUN UNIT GOES ON. §2014:9.3.14.2 p2 (§2002:9.3.14.2 p2 in the same
/// words): "An instance object is destroyed either when it is determined that the object cannot take part in the continued execution of the run unit,
/// or when the run unit terminates, whichever occurs first." The timing and the algorithm are the implementor's, the .NET garbage collector's
/// (docs/CONFORMANCE.md DOC-A.1-113), so the witness is storage: 600 objects of 4,000,000 characters each, one after another, in a managed heap
/// limited to 512 MB (the .NET runtime's own setting, <c>DOTNET_GCHeapHardLimit</c>), which cannot hold them together whatever the machine's memory.
/// The termination half is <see cref="RunUnitScopeHostTests.NormalTermination_ReleasesTheRunUnitsStorage_AndResetsItsLocale"/>.
/// </summary>
public sealed class InstanceObjectDestructionTests
{
    private const int HeapLimitBytes = 0x20000000;

    /// <summary>The program: each object is created and then filled, so its storage is really taken. <paramref name="keep"/> keeps every object
    /// reachable in a table; without it each object is unreachable once the next one takes its place in the reference.</summary>
    private static string Program(bool keep) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. OBIG INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 V PIC X(4000000).
        PROCEDURE DIVISION.
        METHOD-ID. FILL1.
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC 9(6).
        PROCEDURE DIVISION USING N.
            MOVE N TO V.
        END METHOD FILL1.
        END OBJECT.
        END CLASS OBIG.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. OMAIN.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS OBIG.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TT TYPEDEF STRONG.
           05 O USAGE OBJECT REFERENCE OBIG OCCURS 600.
        01 T TYPE TT.
        01 I PIC 9(6).
        01 S PIC 9(6) VALUE 1.
        PROCEDURE DIVISION.
        M1.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 600
                {(keep ? "MOVE I TO S" : "CONTINUE")}
                INVOKE OBIG "NEW" RETURNING O (S)
                INVOKE O (S) "FILL1" USING I
                IF FUNCTION MOD (I, 100) = 0 DISPLAY "FILLED " I END-IF
            END-PERFORM.
            DISPLAY "DONE".
            STOP RUN.
        END PROGRAM OMAIN.
        """;

    /// <summary>With one reference the 600 objects run to the end under the limit, which they could not if a quarter of them were kept until the
    /// run unit terminates. The control, the same program with every object kept reachable, runs out of storage under the same limit: the limit
    /// does hold the program, and an object that can still take part is not destroyed.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnUnreachableObjectsStorage_ServesTheNextObjects_AndAReachableObjectsDoesNot(int edition)
    {
        var limit = new Dictionary<string, string?> { ["DOTNET_GCHeapHardLimit"] = $"0x{HeapLimitBytes:X}" };

        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun(Program(keep: false), limit);
        Assert.True(ok, detail);
        Assert.Equal("FILLED 000100\nFILLED 000200\nFILLED 000300\nFILLED 000400\nFILLED 000500\nFILLED 000600\nDONE", stdout);

        var (kept, _, keptDetail) = new WiseOwlCobolCompiler(edition).CompileAndRun(Program(keep: true), limit);
        Assert.False(kept, "the 600 reachable objects fitted the limited heap, so the limit shows nothing");
        Assert.Contains(nameof(OutOfMemoryException), keptDetail, StringComparison.Ordinal);
    }
}
