// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// THE NEW METHOD WITHOUT THE STORAGE FOR ITS OBJECT, through a compiled COBOL-2002 and COBOL-2014 program. §2014:16.2.1.1 GR2
/// has the words of §2002:16.1.1.1 GR2: "If resources needed to create a new object
/// are not available, the returned object reference is set to NULL, and the EC-OO-RESOURCE exception condition is set to exist and is propagated
/// back to the runtime element that invoked the New method." The object's data is 100,000,000 characters, and the program runs under a managed heap limited
/// to 128 MB (the .NET runtime's own setting, <c>DOTNET_GCHeapHardLimit</c>), which cannot hold it whatever the machine's memory. The same
/// program without the limit creates the object.
/// </summary>
public sealed class StandardClassNewResourceTests
{
    private static string Program(bool checking) => $"""
        {(checking ? ">>TURN EC-OO-RESOURCE CHECKING ON\n" : "")}IDENTIFICATION DIVISION.
        CLASS-ID. NRBIG INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 BIG PIC X(100000000).
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS NRBIG.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. NRMAIN.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS NRBIG.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O USAGE OBJECT REFERENCE NRBIG.
        01 EC-NAME PIC X(20).
        PROCEDURE DIVISION.
        DECLARATIVES.
        D SECTION.
            USE AFTER EXCEPTION CONDITION EC-OO-RESOURCE.
        D1.
            MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
            DISPLAY "DECL " EC-NAME.
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        MAIN SECTION.
        M1.
            INVOKE NRBIG "New" RETURNING O.
            IF O = NULL DISPLAY "NULL" ELSE DISPLAY "CREATED".
            STOP RUN.
        END PROGRAM NRMAIN.
        """;

    [Theory]
    [InlineData(2002, true, "0x8000000", "DECL EC-OO-RESOURCE\nNULL")]   // the condition reaches the invoking program's declarative
    [InlineData(2002, false, "0x8000000", "NULL")]                       // checking not enabled: nothing is raised (§2002:14.5.12.1), and the reference is NULL
    [InlineData(2002, true, null, "CREATED")]                            // the control: with the storage available neither happens
    [InlineData(2014, true, "0x8000000", "DECL EC-OO-RESOURCE\nNULL")]   // the condition reaches the invoking program's declarative
    [InlineData(2014, false, "0x8000000", "NULL")]                       // checking not enabled: nothing is raised (§2002:14.5.12.1), and the reference is NULL
    [InlineData(2014, true, null, "CREATED")]                            // the control: with the storage available neither happens
    public void New_WithoutTheStorageForTheObject_ReturnsNull_AndRaisesEcOoResourceInTheInvoker(
        int edition, bool checking, string? heapLimit, string expected)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun(Program(checking),
            new Dictionary<string, string?> { ["DOTNET_GCHeapHardLimit"] = heapLimit });
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout);
    }
}
