// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// COBOL7282 names the source element that describes the external record. §2023:8.4.2.1 reaches every source
/// element of the run unit, and a user-defined function is one, so the message calls a function a function and a program a
/// program.
/// </summary>
public sealed class ExternalRecordNameKindWordTests
{
    private const string FunctionOwner = """
               IDENTIFICATION DIVISION.
               FUNCTION-ID. FEXT5557.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  EXR EXTERNAL PIC X.
               LINKAGE SECTION.
               01  RET PIC X.
               PROCEDURE DIVISION RETURNING RET.
                   MOVE "A" TO RET
                   GOBACK.
               END FUNCTION FEXT5557.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. MAIN5557.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  OTHER-EXT EXTERNAL.
                   05  EXR PIC X.
               PROCEDURE DIVISION.
                   STOP RUN.
               END PROGRAM MAIN5557.
        """;

    private const string ProgramOwner = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OWN5557.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  EXR EXTERNAL PIC X.
               PROCEDURE DIVISION.
                   STOP RUN.
               END PROGRAM OWN5557.
               IDENTIFICATION DIVISION.
               PROGRAM-ID. OTH5557.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  OTHER-EXT EXTERNAL.
                   05  EXR PIC X.
               PROCEDURE DIVISION.
                   STOP RUN.
               END PROGRAM OTH5557.
        """;

    private static Diagnostic Report(string name, string source)
    {
        string dir = ScratchDirectory.Create("extkind");
        try
        {
            string path = Path.Combine(dir, name + ".cob");
            File.WriteAllText(path, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(2023), CheckOnly: true,
                SourceFormat: InitialReferenceFormat.Fixed), new RoslynBackend());
            return Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL7282");
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void A_function_that_describes_the_record_is_named_a_function() =>
        Assert.Contains("described in function 'FEXT5557'", Report("FUNCOWN", FunctionOwner).Message);

    [Fact]
    public void A_program_that_describes_the_record_is_named_a_program() =>
        Assert.Contains("described in program 'OWN5557'", Report("PROGOWN", ProgramOwner).Message);
}
