// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ALLOCATE OF A BASED ITEM WITHOUT THE STORAGE FOR IT, through a compiled program. §2014:14.9.3.3 GR5 has the words of §2002:14.8.3.3 GR5 and
/// §2023:14.9.3.4 GR5: "If the specified amount of storage is not available for allocation: a) if the RETURNING phrase is specified, the data
/// item referenced by data-name-2 is set to the predefined address NULL, b) if data-name-1 is specified, the address of the based data item
/// referenced by data-name-1 is set to the predefined address NULL, c) the EC-STORAGE-NOT-AVAIL exception condition is set to exist."
/// The based group has 120,000,000 character positions, within the largest item the compiler accepts, and the program runs under a managed
/// heap limited to 128 MB (the .NET runtime's own setting, <c>DOTNET_GCHeapHardLimit</c>), which cannot hold it whatever the machine's
/// memory. Each address is that of an existing item before the statement, so a NULL is the statement's. The same program without the limit
/// obtains the storage (GR4).
/// </summary>
public sealed class AllocateStorageNotAvailableTests
{
    private const string HeapLimit = "0x8000000";
    private const string NotAvailable = "DECL EC-STORAGE-NOT-AVAIL\nP NULL\nB NULL\nDECL EC-STORAGE-NOT-AVAIL\nB ALONE NULL";
    private const string NotAvailableUnchecked = "P NULL\nB NULL\nB ALONE NULL";
    private const string Available = "P SET\nB SET\nB ALONE SET";

    private static string Program(bool checking) => $"""
        {(checking ? ">>TURN EC-STORAGE-NOT-AVAIL CHECKING ON\n" : "")}IDENTIFICATION DIVISION.
        PROGRAM-ID. ALGR5.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W PIC X VALUE "A".
        01 P USAGE POINTER.
        01 B BASED.
           05 T OCCURS 4000.
              10 E PIC X(30000).
        PROCEDURE DIVISION.
        DECLARATIVES.
        H SECTION.
            USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-AVAIL.
        H-P.
            DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        MAIN SECTION.
        MAIN-P.
            SET P TO ADDRESS OF W.
            SET ADDRESS OF B TO ADDRESS OF W.
            ALLOCATE B RETURNING P.
            IF P = NULL DISPLAY "P NULL" ELSE DISPLAY "P SET".
            IF ADDRESS OF B = NULL DISPLAY "B NULL" ELSE DISPLAY "B SET".
            SET ADDRESS OF B TO ADDRESS OF W.
            ALLOCATE B.
            IF ADDRESS OF B = NULL DISPLAY "B ALONE NULL" ELSE DISPLAY "B ALONE SET".
            STOP RUN.
        END PROGRAM ALGR5.
        """;

    [Theory]
    [InlineData(2002, true, HeapLimit, NotAvailable)]             // GR5 a, b and c, with and without RETURNING; the run goes on after each
    [InlineData(2002, false, HeapLimit, NotAvailableUnchecked)]   // checking not enabled: the addresses are NULL and no declarative runs
    [InlineData(2002, true, null, Available)]                     // the control: with the storage available GR4 applies
    [InlineData(2014, true, HeapLimit, NotAvailable)]
    [InlineData(2014, false, HeapLimit, NotAvailableUnchecked)]
    [InlineData(2014, true, null, Available)]
    [InlineData(2023, true, HeapLimit, NotAvailable)]
    [InlineData(2023, false, HeapLimit, NotAvailableUnchecked)]
    [InlineData(2023, true, null, Available)]
    public void Allocate_WithoutTheStorage_SetsEveryAddressToNull_AndRaisesEcStorageNotAvail(
        int edition, bool checking, string? heapLimit, string expected)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun(Program(checking),
            new Dictionary<string, string?> { ["DOTNET_GCHeapHardLimit"] = heapLimit });
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout);
    }
}
