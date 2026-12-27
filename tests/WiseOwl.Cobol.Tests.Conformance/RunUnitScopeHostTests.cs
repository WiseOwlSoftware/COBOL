// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// RUN-UNIT STATE IS SCOPED TO THE RUN UNIT when a host runs a compiled program TWICE in one .NET
/// process (docs/CONFORMANCE.md DOC-A.1-167 / DOC-A.1-168). Each execution of the program's generated <c>Main</c>
/// is a run unit of its own: the driver's first statement begins it (<c>RunUnit.Begin()</c> →
/// <c>RunUnit.Begin()</c>), and the second run unit must inherit nothing from the first.
/// <para>The rules, each through <c>cite.py --check</c>:</para>
/// <list type="bullet">
/// <item>§2023:14.6.1 — "A run unit is an independent entity that may be executed without communicating with, or being
/// coordinated with, any other run unit" — with §2023:12.3.7.4 GR4) "The implementor defines the scope (program, run unit,
/// etc.) of each external switch", which this implementation defines as the RUN UNIT (NOTE 1's case; SwitchStore).
/// So SET SW1 TO ON in run unit 1 is not visible to run unit 2, whose switch starts from its external setting:
/// none, i.e. OFF.</item>
/// <item>§2023:9.3.14.2 — "A factory object is created before it is first referenced by a run unit" and "deleted after
/// it is last referenced by a run unit" (so run unit 2 references a NEW factory object, whose factory data is
/// again its VALUE-initialized state), which is also what §2023:14.6.11 GR4 "All instance objects are destroyed" needs
/// of every object reachable from factory data.</item>
/// </list>
/// <para>Expected output, derived: each run unit prints "SW1 OFF" (no external setting, and the previous run
/// unit's SET does not reach it) and "COUNT 1" (its own factory's CNT, VALUE 0, bumped once). Before the fix the
/// second printed "SW1 ON" and "COUNT 2": the switch store lived on the SAME ambient RunUnit object, which the
/// driver only partly reset, and the factory object was a process-lifetime static.</para>
/// <para>A standalone executable is one run unit per process, so the corpus cannot see this: the activator here is
/// a real C# host compiled with Roslyn and run as its own process, exactly as an embedding host would be.</para>
/// </summary>
public sealed class RunUnitScopeHostTests
{
    private const string Program = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RUSCOPE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            SWITCH-1 IS SW1 ON STATUS IS SW1-ON OFF STATUS IS SW1-OFF.
        REPOSITORY.
            CLASS RUSCNT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9.
        PROCEDURE DIVISION.
        P1.
            IF SW1-ON
                DISPLAY "SW1 ON"
            ELSE
                DISPLAY "SW1 OFF"
            END-IF
            SET SW1 TO ON
            INVOKE RUSCNT "BUMP" RETURNING N
            DISPLAY "COUNT " N
            GOBACK.
        END PROGRAM RUSCOPE.

        IDENTIFICATION DIVISION.
        CLASS-ID. RUSCNT.
        IDENTIFICATION DIVISION.
        FACTORY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 CNT PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        METHOD-ID. BUMP.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R.
            ADD 1 TO CNT
            MOVE CNT TO R.
        END METHOD BUMP.
        END FACTORY.
        IDENTIFICATION DIVISION.
        OBJECT.
        END OBJECT.
        END CLASS RUSCNT.
        """;

    /// <summary>The host: run the compiled <paramref name="program"/>'s entry point twice in ONE process.</summary>
    private static string Host(string program) => $$"""
        using System;
        using System.IO;
        using System.Reflection;

        public static class RuScopeHost
        {
            public static int Main()
            {
                var asm = Assembly.LoadFrom(Path.Combine(AppContext.BaseDirectory, "{{program}}.dll"));
                for (int run = 1; run <= 2; run++)
                {
                    Console.WriteLine("RUN " + run);
                    asm.EntryPoint!.Invoke(null, null);
                }
                return 0;
            }
        }
        """;

    /// <summary>Compile <paramref name="source"/> as <paramref name="program"/> at <paramref name="dialect"/>, run it
    /// twice in one host process, and return the host's stdout (asserting a clean exit).</summary>
    private static string RunTwice(string program, string source, int dialect)
    {
        string dir = ScratchDirectory.Create("ruscope");
        try
        {
            NonCobolElement.CompileCobol(dir, program, source, dialect);
            NonCobolElement.CompileCSharp(dir, "RUSCOPEHOST", Host(program), runtimeConfigOf: program);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "RUSCOPEHOST.dll"), dir);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
            return stdout;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The rules are the same at each edition that has classes: §2002:14.5.1 and §2014:14.6.1 p1 call the run
    /// unit an independent entity in the words of §2023:14.6.1.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASecondRunUnitInOneProcess_InheritsNoSwitchAndNoFactoryData(int edition) =>
        Assert.Equal(
            "RUN 1\n" +
            "SW1 OFF\n" +
            "COUNT 1\n" +
            "RUN 2\n" +
            "SW1 OFF\n" +
            "COUNT 1", RunTwice("RUSCOPE", Program, edition));

    /// <summary>A recursive program with an item of each form static storage has, a program it contains that shares them by GLOBAL and has an item of its own, and a
    /// function. HSTAT shows its items after its N-th activation; an activation at K = 2 activates itself once more, so that a second activation is active at the same time.</summary>
    private const string StaticItems = """
               IDENTIFICATION DIVISION.
               FUNCTION-ID. HSTATF.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CALLS PIC 9 VALUE 0.
               LINKAGE SECTION.
               01  R PIC 9.
               PROCEDURE DIVISION RETURNING R.
               P1.
                   ADD 1 TO CALLS
                   MOVE CALLS TO R
                   GOBACK.
               END FUNCTION HSTATF.

               IDENTIFICATION DIVISION.
               PROGRAM-ID. HSTAT IS RECURSIVE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   FUNCTION HSTATF.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT SF ASSIGN USING FN FILE STATUS IS FS.
               DATA DIVISION.
               FILE SECTION.
               FD  SF.
               01  S-REC PIC X(4).
               WORKING-STORAGE SECTION.
               01  FN  PIC X(12).
               01  FS  PIC XX VALUE "--".
               01  N   PIC 9 VALUE 0 GLOBAL.
               01  G GLOBAL.
                   05  A PIC 99 COMP VALUE 5.
               01  T.
                   05  E PIC 9 OCCURS 9 TIMES INDEXED BY IX VALUE 0.
               01  X1  PIC 9(2) VALUE 40.
               01  X2 REDEFINES X1 PIC X(2).
               01  BI  PIC X BASED.
               01  AI.
                   05  AN PIC 9 VALUE 0.
               01  AP  USAGE POINTER.
               01  F   PIC 9.
               LINKAGE SECTION.
               01  U   PIC X.
               01  K   PIC 9.
               01  AV BASED.
                   05  AVN PIC 9.
               PROCEDURE DIVISION USING U K.
               P1.
                   IF N = 0
                       STRING U ".hstat" DELIMITED BY SIZE INTO FN
                       OPEN OUTPUT SF
                       ALLOCATE BI
                       MOVE U TO BI
                       SET AP TO ADDRESS OF AI
                   ELSE
                       SET IX UP BY 1
                   END-IF
                   ADD 1 TO N
                   CALL "HSTATC"
                   ADD 1 TO E (IX)
                   ADD 1 TO X1
                   SET ADDRESS OF AV TO AP
                   ADD 1 TO AVN
                   MOVE HSTATF TO F
                   MOVE U TO S-REC
                   WRITE S-REC
                   DISPLAY U " N" N " A" A " T" T " X" X2 " B" BI
                       " P" AN " F" F " S" FS
                   IF K = 2
                       SUBTRACT 1 FROM K
                       CALL "HSTAT" USING U K
                   END-IF
                   GOBACK.

               IDENTIFICATION DIVISION.
               PROGRAM-ID. HSTATC.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  C PIC 9 VALUE 0.
               PROCEDURE DIVISION.
               P1.
                   ADD 1 TO C
                   ADD C TO A
                   DISPLAY "C" C " OF N" N.
               END PROGRAM HSTATC.
               END PROGRAM HSTAT.
        """;

    /// <summary>The host: run units L and R, each on a thread of its own, activate HSTAT in turn; R ends while L is active; L activates it again, cancels it and activates it
    /// once more; then a third run unit starts when both have ended.</summary>
    private const string StaticItemsHost = """
        using System;
        using System.Threading;
        using WiseOwl.Cobol.Runtime.Control;

        public static class HStatHost
        {
            private static void Go(string unit, long k) => Cobol.HSTAT.HSTAT.Call(ref unit, ref k);

            public static int Main()
            {
                using var left = new SemaphoreSlim(0);
                using var right = new SemaphoreSlim(0);
                var other = new Thread(() =>
                {
                    RunUnit.Run(_ =>
                    {
                        right.Wait();
                        Go("R", 1);
                        left.Release();
                        right.Wait();
                        Go("R", 1);
                    });
                    left.Release();
                });
                other.Start();
                RunUnit.Run(_ =>
                {
                    Go("L", 2);
                    right.Release();
                    left.Wait();
                    Go("L", 1);
                    right.Release();
                    left.Wait();
                    Console.WriteLine("R ENDED");
                    Go("L", 1);
                    Cobol.HSTAT.HSTAT.Cancel();
                    Console.WriteLine("L CANCELED");
                    Go("L", 1);
                });
                other.Join();
                Console.WriteLine("L ENDED");
                RunUnit.Run(_ => Go("Z", 1));
                return 0;
            }
        }
        """;

    /// <summary>§2023:8.6.4: "For static items that are not object data, there is one copy in a run unit." The working-storage of a recursive program, of a program it contains and
    /// of a function is static data (§2023:13.5.4 GR1), so each of two run units that are active at the same time counts its own activations from the initial state
    /// (§2023:14.6.2.3.2 1), "The first time the function, method, or program in which it is described is activated in a run unit"), whatever the other does, and the end of one
    /// changes nothing in the other. Within a run unit the last-used state is kept (§2023:14.6.2.3.3), also by an activation inside an activation. A CANCEL places the program
    /// and what it contains in the initial state (§2023:14.9.5.4 GR3 and GR4) and not the function. A is 5 plus the counts of HSTATC so far: 6, 8, 11, 15.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TwoRunUnitsActiveTogether_EachHaveTheirOwnStaticItems(int edition) =>
        Assert.Equal(
            "C1 OF N1\n" +
            "L N1 A06 T100000000 X41 BL P1 F1 S00\n" +
            "C2 OF N2\n" +
            "L N2 A08 T110000000 X42 BL P2 F2 S00\n" +
            "C1 OF N1\n" +
            "R N1 A06 T100000000 X41 BR P1 F1 S00\n" +
            "C3 OF N3\n" +
            "L N3 A11 T111000000 X43 BL P3 F3 S00\n" +
            "C2 OF N2\n" +
            "R N2 A08 T110000000 X42 BR P2 F2 S00\n" +
            "R ENDED\n" +
            "C4 OF N4\n" +
            "L N4 A15 T111100000 X44 BL P4 F4 S00\n" +
            "L CANCELED\n" +
            "C1 OF N1\n" +
            "L N1 A06 T100000000 X41 BL P1 F5 S00\n" +
            "L ENDED\n" +
            "C1 OF N1\n" +
            "Z N1 A06 T100000000 X41 BZ P1 F1 S00", RunUnderHost("HSTAT", StaticItems, edition, "HSTATHOST", StaticItemsHost));

    /// <summary>A program that uses each kind of state a run unit owns: an external switch, an external record, the RANDOM sequence, the locale, an indexed file, a sort file,
    /// allocated storage, factory data and static items. It returns the number of the last rule that does not hold, else 0.
    /// The SPECIAL-NAMES paragraph has its clauses in the order of the edition's general format: the switch first at 2002, the locales first from 2014 on.</summary>
    private static string EachKindOfState(int edition) => $$"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. HMANY.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SPECIAL-NAMES.
                   {{(edition == 2002 ? Switch : Locales)}}
                   {{(edition == 2002 ? Locales : Switch)}}.
               REPOSITORY.
                   CLASS HMANYC.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT WF ASSIGN USING WNAME ORGANIZATION INDEXED
                     ACCESS DYNAMIC RECORD KEY WK FILE STATUS FS.
                   SELECT SRT ASSIGN "SRT".
               DATA DIVISION.
               FILE SECTION.
               FD  WF.
               01  WR.
                   05 WK PIC X(4).
                   05 WV PIC 9(8).
               SD  SRT.
               01  SR.
                   05 SK PIC 9(4).
                   05 SV PIC 9(8).
               WORKING-STORAGE SECTION.
               01  WNAME PIC X(40).
               01  FS PIC XX.
               01  I PIC 9(4).
               01  K PIC 9(4).
               01  N PIC 9(4).
               01  EOF PIC 9.
               01  CALLS PIC 9 VALUE 0.
               01  EXT-A PIC 9(4) EXTERNAL.
               01  R1 PIC 9V9(9).
               01  R2 PIC 9V9(9).
               01  R3 PIC 9V9(9).
               01  D1 PIC X(24).
               01  D2 PIC X(24).
               01  P USAGE POINTER.
               01  AREA-1 PIC 9(4) BASED.
               LINKAGE SECTION.
               01  ID1 PIC 9(4).
               01  RES PIC 9(2).
               PROCEDURE DIVISION USING ID1 RETURNING RES.
               P1.
                   MOVE 0 TO RES.
                   ADD 1 TO CALLS.
                   IF CALLS NOT = 1 MOVE 1 TO RES.
                   IF SW1-ON MOVE 2 TO RES.
                   SET SW1 TO ON.
                   MOVE ID1 TO EXT-A.
                   IF FUNCTION MOD (ID1, 2) = 0
                       SET LOCALE LC_ALL TO LDE
                   ELSE
                       SET LOCALE LC_ALL TO LEN
                   END-IF.
                   MOVE FUNCTION LOCALE-DATE ("20260203") TO D1.
                   COMPUTE R1 = FUNCTION RANDOM (ID1).
                   ALLOCATE AREA-1 RETURNING P.
                   MOVE ID1 TO AREA-1.
                   STRING "hmany" ID1 ".dat" DELIMITED BY SIZE INTO WNAME.
                   OPEN OUTPUT WF.
                   PERFORM VARYING I FROM 1 BY 1 UNTIL I > 40
                       COMPUTE K = FUNCTION MOD (I * 7, 41)
                       MOVE K TO WK
                       COMPUTE WV = ID1 * 1000 + K
                       WRITE WR
                       IF FS NOT = "00" MOVE 3 TO RES END-IF
                   END-PERFORM.
                   CLOSE WF.
                   OPEN INPUT WF.
                   MOVE "0005" TO WK.
                   READ WF KEY IS WK.
                   IF FS NOT = "00" OR WV NOT = ID1 * 1000 + 5
                       MOVE 4 TO RES.
                   CLOSE WF.
                   SORT SRT ON ASCENDING KEY SK
                     INPUT PROCEDURE INP OUTPUT PROCEDURE OUTP.
                   COMPUTE R2 = FUNCTION RANDOM.
                   COMPUTE R3 = FUNCTION RANDOM (ID1).
                   IF R3 NOT = R1 MOVE 7 TO RES.
                   COMPUTE R3 = FUNCTION RANDOM.
                   IF R3 NOT = R2 MOVE 8 TO RES.
                   MOVE FUNCTION LOCALE-DATE ("20260203") TO D2.
                   IF D2 NOT = D1 MOVE 9 TO RES.
                   IF EXT-A NOT = ID1 MOVE 10 TO RES.
                   IF AREA-1 NOT = ID1 MOVE 11 TO RES.
                   INVOKE HMANYC "BUMP" RETURNING N.
                   IF N NOT = 1 MOVE 12 TO RES.
                   GOBACK.
               INP.
                   PERFORM VARYING I FROM 50 BY -1 UNTIL I = 0
                       MOVE I TO SK
                       COMPUTE SV = ID1 * 1000 + I
                       RELEASE SR
                   END-PERFORM.
               OUTP.
                   MOVE 0 TO EOF.
                   MOVE 0 TO I.
                   PERFORM UNTIL EOF = 1
                       RETURN SRT
                         AT END MOVE 1 TO EOF
                         NOT AT END
                           ADD 1 TO I
                           IF SK NOT = I OR SV NOT = ID1 * 1000 + I
                               MOVE 5 TO RES
                           END-IF
                       END-RETURN
                   END-PERFORM.
                   IF I NOT = 50 MOVE 6 TO RES.
               END PROGRAM HMANY.

               IDENTIFICATION DIVISION.
               CLASS-ID. HMANYC.
               IDENTIFICATION DIVISION.
               FACTORY.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  CNT PIC 9(4) VALUE 0.
               PROCEDURE DIVISION.
               METHOD-ID. BUMP.
               DATA DIVISION.
               LINKAGE SECTION.
               01  R PIC 9(4).
               PROCEDURE DIVISION RETURNING R.
                   ADD 1 TO CNT.
                   MOVE CNT TO R.
               END METHOD BUMP.
               END FACTORY.
               IDENTIFICATION DIVISION.
               OBJECT.
               END OBJECT.
               END CLASS HMANYC.
        """;

    private const string Locales = """LOCALE LDE IS "de-DE" LOCALE LEN IS "en-US" """;
    private const string Switch = "SWITCH-1 IS SW1 ON STATUS IS SW1-ON";

    /// <summary>The host: 24 run units, each on a thread of its own, start together, so that the first use of the program and of the runtime is concurrent too.</summary>
    private const string EachKindOfStateHost = """
        using System;
        using System.Threading;
        using WiseOwl.Cobol.Runtime.Control;

        public static class HManyHost
        {
            public static int Main()
            {
                const int Units = 24;
                var results = new string[Units];
                using var start = new Barrier(Units);
                var threads = new Thread[Units];
                for (int u = 0; u < Units; u++)
                {
                    int unit = u;
                    threads[u] = new Thread(() =>
                    {
                        start.SignalAndWait();
                        try
                        {
                            RunUnit.Run(_ =>
                            {
                                long id = unit + 1;
                                results[unit] = Cobol.HMANY.HMANY.Call(ref id).ToString();
                            });
                        }
                        catch (Exception e) { results[unit] = e.ToString(); }
                    });
                    threads[u].Start();
                }
                foreach (var thread in threads) thread.Join();
                Console.WriteLine(string.Join(" ", results));
                return 0;
            }
        }
        """;

    /// <summary>§2023:14.6.1: a run unit is "an independent entity that may be executed without communicating with, or being coordinated with, any other run unit", so 24 run
    /// units active together each find what they alone made: their static items in the initial state (1, §2023:14.6.2.3.2), the external switch off (2, §2023:12.3.7.4 GR4), their
    /// file and its records (3 and 4), the records they released in the order of the key (5 and 6), the RANDOM sequence of their own seed (7 and 8, §2023:15.75.4 RV2), the locale
    /// they set (9, §2023:14.6.6), their copy of the external record (10, §2023:8.6.7), the storage they allocated (11) and their own factory object (12, §2023:9.3.14.2). Each returns 0.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ManyRunUnitsActiveTogether_ShareNoStateOfARunUnit(int edition) =>
        Assert.Equal(string.Join(" ", Enumerable.Repeat("0", 24)), RunUnderHost("HMANY", EachKindOfState(edition), edition, "HMANYHOST", EachKindOfStateHost));

    /// <summary>Compile <paramref name="source"/> as the module <paramref name="program"/> and the C# <paramref name="host"/> over it, run the host, and return its standard output
    /// (asserting a clean exit).</summary>
    private static string RunUnderHost(string program, string source, int edition, string hostName, string host)
    {
        string dir = ScratchDirectory.Create("ruhost");
        try
        {
            NonCobolElement.CompileCobol(dir, program, source, edition, InitialReferenceFormat.Fixed);
            NonCobolElement.CompileCSharp(dir, hostName, host, program, program);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, hostName + ".dll"), dir);
            Assert.Equal("", stderr);
            Assert.Equal(0, exit);
            return stdout;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>An initial program whose contained initial program opens a file, its FILE STATUS item the container's, and is then ended by a CALL that finds no program.</summary>
    private const string EndedByAFailure = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. HINIT IS INITIAL.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  FS PIC XX VALUE "--" GLOBAL.
               PROCEDURE DIVISION.
               P1.
                   DISPLAY "AT ENTRY " FS
                   CALL "HINITC"
                   GOBACK.

               IDENTIFICATION DIVISION.
               PROGRAM-ID. HINITC IS INITIAL.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT QF ASSIGN TO "hinit.dat" FILE STATUS IS FS.
               DATA DIVISION.
               FILE SECTION.
               FD  QF.
               01  Q-REC PIC X(4).
               PROCEDURE DIVISION.
               P1.
                   OPEN OUTPUT QF
                   DISPLAY "OPENED " FS
                   CALL "HINITNONE"
                   GOBACK.
               END PROGRAM HINITC.
               END PROGRAM HINIT.
        """;

    /// <summary>The host: one run unit activates the program twice and goes on after each failure.</summary>
    private const string EndedByAFailureHost = """
        using System;
        using WiseOwl.Cobol.Runtime.Control;

        public static class HInitHost
        {
            public static int Main()
            {
                RunUnit.Run(_ =>
                {
                    for (int i = 0; i < 2; i++)
                        try { Cobol.HINIT.HINIT.Call(); }
                        catch (CobolCallException e) { Console.WriteLine(e.EcName); }
                });
                return 0;
            }
        }
        """;

    /// <summary>§2023:14.6.2.3.2: "Automatic data and initial data is placed in the initial state every time the function, method, or program in which it is described is activated."
    /// The first activation ended by a failure, so its contained program's file is still open when the second starts and is closed then (§2023:14.6.2.3.2 action 3): the CLOSE
    /// stores its status, but not into the data of the activation that starts, whose FS is the "--" of its VALUE clause. The OPEN of the same file is successful again.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnInitialProgramAfterAFailedActivation_StartsInItsInitialState(int edition) =>
        Assert.Equal(
            "AT ENTRY --\n" +
            "OPENED 00\n" +
            "EC-PROGRAM-NOT-FOUND\n" +
            "AT ENTRY --\n" +
            "OPENED 00\n" +
            "EC-PROGRAM-NOT-FOUND", RunUnderHost("HINIT", EndedByAFailure, edition, "HINITHOST", EndedByAFailureHost));

    /// <summary>A recursive program, so its working storage is static and still refers to what it holds when the program has returned:
    /// only the end of the run unit lets the storage go. One activation per kind: an ALLOCATE with no FREE, an instance object, a
    /// dynamic-capacity table and a dynamic-length item, each of 40,000,000 characters.</summary>
    private const string Holder = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. HTERM IS RECURSIVE.
              *> §2014:14.6.10 GR2, GR3, GR5: what normal run unit termination
              *> releases. A recursive program's working-storage is static, so
              *> the items below still refer to the storage when the program
              *> has returned; only the end of the run unit lets it go. Called
              *> by HTERMHOST.cs, once per kind of storage.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS HTERMC.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  P  USAGE POINTER.
               01  O  USAGE OBJECT REFERENCE HTERMC.
               01  G.
                   05  T PIC X(1000) OCCURS DYNAMIC CAPACITY IN C
                         FROM 1 TO 40000.
               01  L  PIC X DYNAMIC LENGTH.
               LOCAL-STORAGE SECTION.
               01  W.
                   05  WE PIC X(1000) OCCURS 40000 TIMES VALUE "W".
               LINKAGE SECTION.
               01  K  PIC 9.
               PROCEDURE DIVISION USING K.
               P1.
                   EVALUATE K
                       WHEN 1
                           ALLOCATE 40000000 CHARACTERS INITIALIZED
                               RETURNING P
                       WHEN 2
                           INVOKE HTERMC "NEW" RETURNING O
                       WHEN 3
                           MOVE "X" TO T (40000)
                       WHEN 4
                           MOVE W TO L
                   END-EVALUATE
                   GOBACK.
               END PROGRAM HTERM.

               IDENTIFICATION DIVISION.
               CLASS-ID. HTERMC INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE.
               IDENTIFICATION DIVISION.
               OBJECT.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  B.
                   05  BE PIC X(1000) OCCURS 40000 TIMES.
               PROCEDURE DIVISION.
               END OBJECT.
               END CLASS HTERMC.
        """;

    /// <summary>A program that reads the collating order of the current locale, switches to the system default and reads it again,
    /// and ends with the system default current.</summary>
    private const string LocaleLeaver = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. HLOCEND.
              *> §2014:14.6.10 GR4 with the determination DOC-A.1-168
              *> (§2014:A.1 item 149): the locale is reset at the end. The
              *> program ends with the system default current; a second run unit
              *> of the same process starts in the user default again.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               OBJECT-COMPUTER. GENERIC-BOX
                   PROGRAM COLLATING SEQUENCE IS LOC.
               SPECIAL-NAMES.
                   ALPHABET LOC IS LOCALE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01  NT PIC X(2) VALUE "ñu".
               01  NZ PIC X(2) VALUE "nz".
               PROCEDURE DIVISION.
               P1.
                   PERFORM SHOW-ORDER
                   SET LOCALE LC_ALL TO SYSTEM-DEFAULT
                   PERFORM SHOW-ORDER
                   GOBACK.
               SHOW-ORDER.
                   IF NT < NZ
                       DISPLAY "N-TILDE-FIRST"
                   ELSE
                       DISPLAY "NZ-FIRST"
                   END-IF.
               END PROGRAM HLOCEND.
        """;

    /// <summary>The host: each kind of storage in a run unit of its own, the managed heap measured while the run unit is active (the
    /// control: without it RELEASED proves nothing) and after its end; then the locale program twice, in two run units.</summary>
    private const string TerminationHost = """
        using System;
        using System.Globalization;
        using System.Runtime.CompilerServices;
        using WiseOwl.Cobol.Runtime.Control;

        // §2014:14.6.10 GR2 to GR5. Each kind of storage in a run unit of its own: after the program has returned and the run unit is
        // still active the 40,000,000 characters must be held (the control: without it RELEASED proves nothing); after the end they must not be.
        public static class HTermHost
        {
            private static readonly string[] Kinds = { "", "ALLOCATE", "OBJECT", "DYNAMIC TABLE", "DYNAMIC LENGTH" };

            private static long Live()
            {
                for (int i = 0; i < 3; i++) { GC.Collect(); GC.WaitForPendingFinalizers(); }
                return GC.GetTotalMemory(true);
            }

            [MethodImpl(MethodImplOptions.NoInlining)]
            private static bool HeldDuring(long kind, long before)
            {
                bool held = false;
                RunUnit.Run(_ => { Activate(kind); held = Live() - before > 20_000_000; });
                return held;
            }

            [MethodImpl(MethodImplOptions.NoInlining)]
            private static void Activate(long kind) => Cobol.HTERM.HTERM.Call(ref kind);

            public static int Main()
            {
                for (long kind = 1; kind <= 4; kind++)
                {
                    long before = Live();
                    bool during = HeldDuring(kind, before);
                    bool after = Live() - before > 20_000_000;
                    Console.WriteLine($"{Kinds[kind]}: {(during ? "HELD" : "NOT HELD")}, THEN {(after ? "KEPT" : "RELEASED")}");
                }
                CultureInfo culture = CultureInfo.CurrentCulture;
                for (int run = 1; run <= 2; run++)
                    RunUnit.Run(_ => Cobol.HLOCEND.HLOCEND.Call());
                Console.WriteLine("HOST CULTURE " + (culture.Equals(CultureInfo.CurrentCulture) ? "UNCHANGED" : "CHANGED"));
                return 0;
            }
        }
        """;

    /// <summary>What a normal run unit termination releases (§2014:14.6.10): GR2, "Any storage obtained with an ALLOCATE statement and not
    /// yet released by a FREE statement is released"; GR3, "All instance objects are destroyed"; GR5, the resources of "dynamic-capacity tables
    /// or dynamic-length elementary items are freed"; and GR4 with the determination docs/CONFORMANCE.md DOC-A.1-168, the locale is reset:
    /// the second run unit starts in the user default again (es-ES, where "nz" precedes "ñu"; the system default de-DE has the other
    /// order). The host's own culture is not changed. §2014:14.6.11 p1 asks the same operations of an abnormal end, as far as they are
    /// possible.</summary>
    [Fact]
    public void NormalTermination_ReleasesTheRunUnitsStorage_AndResetsItsLocale()
    {
        string dir = ScratchDirectory.Create("ruterm");
        try
        {
            NonCobolElement.CompileCobol(dir, "HTERM", Holder, 2014, InitialReferenceFormat.Fixed);
            NonCobolElement.CompileCobol(dir, "HLOCEND", LocaleLeaver, 2014, InitialReferenceFormat.Fixed);
            NonCobolElement.CompileCSharp(dir, "HTERMHOST", TerminationHost, "HTERM", "HTERM", "HLOCEND");
            var env = new Dictionary<string, string?>
            {
                [WiseOwl.Cobol.Runtime.Control.LocaleState.UserDefaultVariable] = "es-ES",
                [WiseOwl.Cobol.Runtime.Control.LocaleState.SystemDefaultVariable] = "de-DE",
            };
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "HTERMHOST.dll"), dir, env: env);
            Assert.Equal(
                "ALLOCATE: HELD, THEN RELEASED\n" +
                "OBJECT: HELD, THEN RELEASED\n" +
                "DYNAMIC TABLE: HELD, THEN RELEASED\n" +
                "DYNAMIC LENGTH: HELD, THEN RELEASED\n" +
                "NZ-FIRST\n" +
                "N-TILDE-FIRST\n" +
                "NZ-FIRST\n" +
                "N-TILDE-FIRST\n" +
                "HOST CULTURE UNCHANGED", stdout);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>An object's method opens a file of the object; the program then drops the only reference to the object. Entered twice in
    /// one run unit: K 1 creates, opens and drops, K 2 opens the same physical file through the program's own connector.</summary>
    private const string InstanceFile = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. HOBJF.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS HOBJFC.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT HF ASSIGN TO "hobjf.dat" FILE STATUS IS PS.
               DATA DIVISION.
               FILE SECTION.
               FD  HF.
               01  P-REC PIC X(4).
               WORKING-STORAGE SECTION.
               01  PS PIC XX.
               01  O  USAGE OBJECT REFERENCE HOBJFC.
               LINKAGE SECTION.
               01  K  PIC 9.
               PROCEDURE DIVISION USING K.
               P1.
                   IF K = 1
                       INVOKE HOBJFC "NEW" RETURNING O
                       INVOKE O "OPEN-IT"
                       OPEN OUTPUT HF
                       DISPLAY "REACHABLE " PS
                       SET O TO NULL
                   ELSE
                       OPEN OUTPUT HF
                       DISPLAY "COLLECTED " PS
                       CLOSE HF
                   END-IF
                   GOBACK.
               END PROGRAM HOBJF.

               IDENTIFICATION DIVISION.
               CLASS-ID. HOBJFC INHERITS FROM BASE.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               REPOSITORY.
                   CLASS BASE.
               IDENTIFICATION DIVISION.
               OBJECT.
               ENVIRONMENT DIVISION.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT BF ASSIGN TO "hobjf.dat" FILE STATUS IS BS.
               DATA DIVISION.
               FILE SECTION.
               FD  BF.
               01  O-REC PIC X(4).
               WORKING-STORAGE SECTION.
               01  BS PIC XX.
               PROCEDURE DIVISION.
               METHOD-ID. OPEN-IT.
               PROCEDURE DIVISION.
               P1.
                   OPEN OUTPUT BF
                   DISPLAY "OBJECT " BS.
               END METHOD OPEN-IT.
               END OBJECT.
               END CLASS HOBJFC.
        """;

    /// <summary>The host: one run unit that enters the program, has the .NET garbage collector run, and enters it again.</summary>
    private const string InstanceFileHost = """
        using System;
        using System.Runtime.CompilerServices;
        using WiseOwl.Cobol.Runtime.Control;

        public static class HObjFHost
        {
            [MethodImpl(MethodImplOptions.NoInlining)]
            private static void Activate(long kind) => Cobol.HOBJF.HOBJF.Call(ref kind);

            public static int Main()
            {
                RunUnit.Run(_ =>
                {
                    Activate(1);
                    for (int i = 0; i < 3; i++) { GC.Collect(); GC.WaitForPendingFinalizers(); }
                    Activate(2);
                });
                return 0;
            }
        }
        """;

    /// <summary>An instance object is destroyed "when it is determined that the object cannot take part in the continued execution of the run
    /// unit" (§2002:9.3.14.2, §2014:9.3.14.2, §2023:9.3.14.3), and the timing and the algorithm are the implementor's: the .NET garbage
    /// collector's (docs/CONFORMANCE.md DOC-A.1-113, 2002-DOC-B.1-88). The object's file is open while the program refers to the object, so
    /// the program's own OPEN of the same physical file is 61; once the collector has run with no reference left, the object's connector is
    /// closed in that run unit and the OPEN is 00.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnObjectWithNoReferenceLeft_IsDestroyedByTheCollector_AndItsFileIsClosed(int edition)
    {
        string dir = ScratchDirectory.Create("ruobjf");
        try
        {
            NonCobolElement.CompileCobol(dir, "HOBJF", InstanceFile, edition, InitialReferenceFormat.Fixed);
            NonCobolElement.CompileCSharp(dir, "HOBJFHOST", InstanceFileHost, "HOBJF", "HOBJF");
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "HOBJFHOST.dll"), dir);
            Assert.Equal("OBJECT 00\nREACHABLE 61\nCOLLECTED 00", stdout);
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
