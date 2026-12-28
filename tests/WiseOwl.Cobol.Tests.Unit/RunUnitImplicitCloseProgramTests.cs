// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// THE IMPLICIT CLOSE OF A COMPILED PROGRAM'S RUN UNIT WHEN THE HOST REFUSES IT. §2014:14.6.10 GR1: "An implicit CLOSE statement without
/// any phrases is executed for each file that is in the open mode. These implicit close statements shall be executed for all open files in the run
/// unit, even when an error occurs during the execution of one or more of the CLOSE statements. Any declaratives associated with these files are not
/// executed." The last sentence shows only where an implicit CLOSE fails, and no program can make one fail on every host, so the
/// run unit's medium here refuses every write to one of its files, as a full device does (<see cref="FaultHostMedium"/>). The runtime half, over
/// a registry with no program, is <see cref="RunUnitImplicitCloseDriftTests"/>.
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class RunUnitImplicitCloseProgramTests
{
    private delegate void Entry(ref string file, ref string close);

    /// <summary>Three files in the open mode, each with one record its CLOSE releases: A, F (whose writes the medium refuses) and Z, so a file is
    /// closed after F whichever way the run unit walks them. K = "C" closes F with the statement; otherwise STOP RUN finds the three open.</summary>
    private static string Program(string id) => CilWitnesses.Fixed($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {id}.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT A ASSIGN USING NA FILE STATUS IS SA.
            SELECT F ASSIGN USING NF FILE STATUS IS SF.
            SELECT Z ASSIGN USING NZ FILE STATUS IS SZ.
        DATA DIVISION.
        FILE SECTION.
        FD A.
        01 A-REC PIC X(8).
        FD F.
        01 F-REC PIC X(8).
        FD Z.
        01 Z-REC PIC X(8).
        WORKING-STORAGE SECTION.
        01 SA PIC XX.
        01 SF PIC XX.
        01 SZ PIC XX.
        01 NA PIC X(240).
        01 NF PIC X(240).
        01 NZ PIC X(240).
        LINKAGE SECTION.
        01 LG PIC X(200).
        01 K PIC X.
        PROCEDURE DIVISION USING LG K.
        DECLARATIVES.
        D SECTION.
            USE AFTER STANDARD ERROR PROCEDURE ON F.
        D1.
            DISPLAY "DECLARATIVE " SF.
        END DECLARATIVES.
        M SECTION.
        M1.
            STRING FUNCTION TRIM(LG) ".a" DELIMITED BY SIZE INTO NA.
            STRING FUNCTION TRIM(LG) ".f" DELIMITED BY SIZE INTO NF.
            STRING FUNCTION TRIM(LG) ".z" DELIMITED BY SIZE INTO NZ.
            OPEN OUTPUT A F Z.
            DISPLAY "OPEN " SA " " SF " " SZ.
            WRITE A-REC FROM "RECORD-A".
            WRITE F-REC FROM "RECORD-F".
            WRITE Z-REC FROM "RECORD-Z".
            DISPLAY "WRITE " SA " " SF " " SZ.
            IF K = "C"
                CLOSE F
                DISPLAY "CLOSE " SF
            END-IF.
            DISPLAY "STOP".
            STOP RUN.
        """);

    public static TheoryData<string> BackEnds => [.. CilWitness.All.Select(BackendNames.Of)];

    /// <summary>The control first: the medium's refusal makes the CLOSE statement unsuccessful with '30' (§2014:9.1.12.5) and the file's
    /// declarative runs. With the file left open the implicit CLOSE meets the same refusal, and nothing but the program's own lines is
    /// displayed. In both, A and Z are closed: each holds its record and the next run unit opens it for exclusive use; and STOP RUN is a normal
    /// termination. The CLOSE statement told the program; the implicit CLOSE has no one to tell, so it names the file on standard error and the
    /// termination status is the error one (docs/CONFORMANCE.md DOC-A.1-164).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AFailingImplicitCloseOfA2014Program_ExecutesNoDeclarative_AndEveryOtherFileIsClosed(string backend)
    {
        string dir = ScratchDirectory.Create($"implicit-close-{backend}-");
        try
        {
            // A name of its own per back end: the image is loaded into this process, where an assembly name loads once.
            string id = "ICL" + backend.ToUpperInvariant()[..3];
            string source = Path.Combine(dir, id + ".cob"), dll = Path.Combine(dir, id + ".dll");
            File.WriteAllText(source, Program(id));
            CompilerDriver.Result result = CompilerDriver.Compile(new CompilerDriver.Options(source, EditionInfo.Of(2014), dll,
                SourceFormat: InitialReferenceFormat.Fixed), CilWitness.Create(CilWitness.All.Single(b => BackendNames.Of(b) == backend)));
            Assert.True(result.Success, $"{backend}: {result.Status}: {string.Join(" | ", result.Diagnostics.Errors())}");
            Entry entry = ScratchDirectory.LoadAssembly(dll).GetTypes()
                .Single(t => t.IsPublic && t.Name == id && t.GetMethod("Call") is not null).GetMethod("Call")!.CreateDelegate<Entry>();

            Assert.Equal("OPEN 00 00 00\nWRITE 00 00 00\nDECLARATIVE 30\nCLOSE 30\nSTOP\n", await RunOnARefusingMedium(entry, dir, "C"));
            Assert.Equal("OPEN 00 00 00\nWRITE 00 00 00\nSTOP\n", await RunOnARefusingMedium(entry, dir, "N"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Run <paramref name="entry"/> as a run unit whose medium refuses every write to the file <c>.f</c>, check what the run unit left, and
    /// return what it displayed.</summary>
    private static async Task<string> RunOnARefusingMedium(Entry entry, string dir, string close)
    {
        string files = Path.Combine(dir, "close-" + close);
        int refused = 0;
        var medium = new FaultHostMedium
        {
            BeforeOperation = operation =>
            {
                if (!operation.StartsWith("write ", StringComparison.Ordinal) || !operation.EndsWith(".f", StringComparison.Ordinal)) return;
                refused++;
                throw new IOException("the test medium has no space left for this file");
            },
        };
        var output = new StringWriter { NewLine = "\n" };
        var errors = new StringWriter();
        TextWriter saved = Console.Out, savedErrors = Console.Error;
        Console.SetOut(output);
        Console.SetError(errors);
        try
        {
            // A flow of its own, so the run unit is this test's alone.
            await Task.Run(() =>
            {
                var ended = Assert.Throws<RunUnitEndedException>(() => RunUnit.Run(runUnit =>
                {
                    Medium.SetValue(runUnit.Files, medium);
                    string name = files.PadRight(200);
                    entry(ref name, ref close);
                }));
                Assert.False(ended.Abnormal, ended.Message);
                Assert.Equal(close == "C" ? 0 : 1, ended.ExitStatus);
            });
        }
        finally
        {
            Console.SetOut(saved);
            Console.SetError(savedErrors);
        }

        if (close == "C") Assert.Equal("", errors.ToString());
        else Assert.Matches($@"^Wise Owl COBOL: the implicit CLOSE of file F \('{System.Text.RegularExpressions.Regex.Escape(files + ".f")}'\) failed with I-O status 30: [^\n]*\n$",
            errors.ToString().ReplaceLineEndings("\n"));

        Assert.True(refused > 0, "the medium refused nothing, so no CLOSE of F failed and the run shows nothing");
        Assert.Equal("RECORD-A", RecordOf(files + ".a"));
        Assert.Equal("RECORD-Z", RecordOf(files + ".z"));
        return output.ToString().Replace("\r\n", "\n");
    }

    /// <summary>The medium a run unit's files are written through is chosen when its registry is made (<c>init</c>), and the run unit makes its own.</summary>
    private static readonly PropertyInfo Medium =
        typeof(FileRegistry).GetProperty(nameof(FileRegistry.Medium), BindingFlags.Instance | BindingFlags.NonPublic)!;

    /// <summary>The one record of <paramref name="host"/>, read by another run unit that opens the file for exclusive use.</summary>
    private static string RecordOf(string host)
    {
        var next = new FileRegistry();
        FileHarness.Register(next, "N", host, FileOrg.Sequential, FileSharing.NoOther, FileLockMode.None, edition: 2014);
        FileHarness.Open(next, "N", FileOpenMode.IO);
        Assert.Equal("00", next.Status("N"));
        Assert.Equal("00", FileHarness.ReadNext(next, "N", out string record));
        Assert.Equal("10", FileHarness.ReadNext(next, "N", out _));
        next.CloseAll();
        return record;
    }
}
