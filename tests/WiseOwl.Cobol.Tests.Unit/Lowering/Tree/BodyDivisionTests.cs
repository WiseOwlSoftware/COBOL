// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Globalization;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Text.RegularExpressions;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>A body too large for one method (<see cref="BodyDivision"/>, docs/CONTROL_FLOW_DESIGN.md D21): every transfer of control keeps its meaning when the statements it leaves and the
/// ones it reaches stand in different methods, on the three back ends, and no body of a large program is past the bound. The size is held by that structural bound, never by a time.</summary>
public sealed class BodyDivisionTests
{
    // ── control flow across the parts ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A program and the lines it displays, which are derived from the rules of the statements it names.</summary>
    private sealed record Transfers(int Edition, InitialReferenceFormat Format, string Source, string[] Displays);

    /// <summary>GO TO, GO TO DEPENDING ON whose selector names no procedure of the list, PERFORM ranges left and re-entered by GO TO, EXIT PERFORM, EXIT PERFORM CYCLE, EXIT PARAGRAPH and EXIT SECTION, and STOP RUN inside nested ranges.</summary>
    private static readonly Transfers Flow = new(2023, InitialReferenceFormat.Free, """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DIVFLOW.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 I PIC 9(3) VALUE 0.
        01 J PIC 9(3) VALUE 0.
        01 N PIC 9(3) VALUE 0.
        01 S PIC 9(5) VALUE 0.
        PROCEDURE DIVISION.
        FLOW SECTION.
        F-1.
            DISPLAY "F-1".
            ADD 1 TO N.
            IF N = 2 GO TO F-4 END-IF.
            GO TO F-3.
        F-2.
            DISPLAY "F-2 NEVER".
        F-3.
            DISPLAY "F-3".
            GO TO F-1.
        F-4.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
                GO TO F-9 F-9 DEPENDING ON J
                DISPLAY "DEPENDING " I
            END-PERFORM.
            MOVE 2 TO J.
            GO TO F-2 F-5 F-2 DEPENDING ON J.
            DISPLAY "F-4 NEVER".
        F-5.
            PERFORM R-1 THRU R-3.
            DISPLAY "AFTER R".
            PERFORM R-3 2 TIMES.
            PERFORM X-SECT.
            DISPLAY "AFTER X".
        F-6.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
                IF I = 2
                    DISPLAY "CYCLE"
                    EXIT PERFORM CYCLE
                END-IF
                IF I = 4
                    DISPLAY "LEAVE"
                    EXIT PERFORM
                END-IF
                PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                    IF J = 2 EXIT PERFORM CYCLE END-IF
                    ADD J TO S
                    DISPLAY "I " I " J " J " S " S
                END-PERFORM
            END-PERFORM.
            DISPLAY "I " I " S " S.
        F-7.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
                DISPLAY "F-7 " I
                IF I = 2 EXIT PARAGRAPH END-IF
            END-PERFORM.
            DISPLAY "F-7 NEVER".
        F-8.
            DISPLAY "F-8".
            PERFORM E-1 THRU E-2.
            DISPLAY "F-8 NEVER".
        F-9.
            DISPLAY "F-9 NEVER".
        RANGES SECTION.
        R-1.
            DISPLAY "R-1".
            GO TO R-9.
        R-2.
            DISPLAY "R-2".
        R-3.
            DISPLAY "R-3".
        R-4.
            DISPLAY "R-4 NEVER".
        R-9.
            DISPLAY "R-9".
            GO TO R-2.
        X-SECT SECTION.
        X-1.
            DISPLAY "X-1".
            PERFORM 3 TIMES
                DISPLAY "X-1 LOOP"
                EXIT SECTION
            END-PERFORM.
            DISPLAY "X-1 NEVER".
        X-2.
            DISPLAY "X-2 NEVER".
        ENDING SECTION.
        E-1.
            DISPLAY "E-1".
            PERFORM E-2.
            DISPLAY "E-1 NEVER".
        E-2.
            DISPLAY "E-2".
            STOP RUN.
        END PROGRAM DIVFLOW.

        """,
        [
            "F-1", "F-3", "F-1", "DEPENDING 001", "DEPENDING 002", "DEPENDING 003", "DEPENDING 004", "R-1", "R-9", "R-2", "R-3", "AFTER R", "R-3",
            "R-3", "X-1", "X-1 LOOP", "AFTER X", "I 001 J 001 S 00001", "I 001 J 003 S 00004", "CYCLE", "I 003 J 001 S 00005", "I 003 J 003 S 00008",
            "LEAVE", "I 004 S 00008", "F-7 001", "F-7 002", "F-8", "E-1", "E-2",
        ]);

    /// <summary>RESUME AT NEXT STATEMENT and RESUME AT a procedure-name out of a declarative, a declarative that completes after a nonfatal condition, a PERFORM with WHEN and FINALLY, and the GOBACK of a contained program inside a range it performs, on its first and its second activation.</summary>
    private static readonly Transfers Exceptions = new(2023, InitialReferenceFormat.Free, """
        >>TURN EC-BOUND-SUBSCRIPT EC-SIZE EC-USER-ONE CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DIVEC.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 I PIC 9(3) VALUE 0.
        01 N PIC 9(3) VALUE 0.
        01 G.
           05 E PIC 9(3) OCCURS 3 VALUE 7.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D-B SECTION.
            USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
        D-B1.
            ADD 1 TO N.
            DISPLAY "BOUND " N.
            IF N = 1 GO TO D-B2 END-IF.
            DISPLAY "TO P-3".
            RESUME AT P-3.
        D-B2.
            DISPLAY "NEXT".
            RESUME AT NEXT STATEMENT.
        D-U SECTION.
            USE AFTER EXCEPTION CONDITION EC-USER-ONE.
        D-U1.
            DISPLAY "USER".
        END DECLARATIVES.
        WORK SECTION.
        P-1.
            MOVE 4 TO I.
            DISPLAY "ONE".
            MOVE E(I) TO N.
            DISPLAY "TWO " N.
            PERFORM P-5.
            DISPLAY "P-1 NEVER".
        P-2.
            DISPLAY "P-2 NEVER".
        P-3.
            DISPLAY "THREE".
            RAISE EXCEPTION EC-USER-ONE.
            DISPLAY "FOUR".
            PERFORM
                DISPLAY "FIVE"
                RAISE EXCEPTION EC-USER-TWO
                DISPLAY "SIX"
              WHEN EC-USER-TWO
                DISPLAY "WHEN"
              FINALLY
                DISPLAY "FINALLY"
            END-PERFORM.
            CALL "DIVSUB".
            DISPLAY "BACK".
            CALL "DIVSUB".
        P-4.
            DISPLAY "LAST".
            GOBACK.
        P-5.
            DISPLAY "P-5".
            PERFORM VARYING I FROM 2 BY 1 UNTIL I > 9
                DISPLAY "E " E(I)
            END-PERFORM.
            DISPLAY "P-5 NEVER".
        PROGRAM-ID. DIVSUB.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 K PIC 9 VALUE 0.
        PROCEDURE DIVISION.
        S-1.
            ADD 1 TO K.
            DISPLAY "SUB " K.
            PERFORM S-3.
            DISPLAY "S-1 END".
        S-2.
            PERFORM S-3.
            DISPLAY "S-2 NEVER".
        S-3.
            IF K = 1
                DISPLAY "S-3"
                ADD 1 TO K
            ELSE
                DISPLAY "GOBACK"
                GOBACK
            END-IF.
        S-4.
            DISPLAY "S-4 NEVER".
        END PROGRAM DIVSUB.
        END PROGRAM DIVEC.

        """,
        [
            "ONE", "BOUND 001", "NEXT", "TWO 001", "P-5", "E 007", "E 007", "BOUND 002", "TO P-3", "THREE", "USER", "FOUR", "FIVE", "WHEN", "SIX",
            "FINALLY", "SUB 1", "S-3", "S-1 END", "GOBACK", "BACK", "SUB 3", "GOBACK", "LAST",
        ]);

    /// <summary>The 1985 forms: ALTER, NEXT SENTENCE, a USE AFTER ERROR procedure that performs and jumps among its own paragraphs, and a debugging section at each start of the paragraph it names.</summary>
    private static readonly Transfers Obsolete = new(85, InitialReferenceFormat.Fixed, """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. DIV85.
               ENVIRONMENT DIVISION.
               CONFIGURATION SECTION.
               SOURCE-COMPUTER. HOST WITH DEBUGGING MODE.
               INPUT-OUTPUT SECTION.
               FILE-CONTROL.
                   SELECT ABSENT-FILE ASSIGN TO "ABSENT.DAT"
                       FILE STATUS IS FS.
               DATA DIVISION.
               FILE SECTION.
               FD  ABSENT-FILE.
               01  AREC PIC X(10).
               WORKING-STORAGE SECTION.
               01  FS PIC XX VALUE SPACES.
               01  N PIC 9 VALUE 0.
               PROCEDURE DIVISION.
               DECLARATIVES.
               DB SECTION.
                   USE FOR DEBUGGING ON P-2.
               DB-1.
                   DISPLAY "DEBUG " DEBUG-NAME.
               IOE SECTION.
                   USE AFTER STANDARD ERROR PROCEDURE ON ABSENT-FILE.
               IOE-1.
                   DISPLAY "STATUS " FS.
                   PERFORM IOE-3.
               IOE-2.
                   DISPLAY "IOE-2".
                   GO TO IOE-4.
               IOE-3.
                   DISPLAY "IOE-3".
               IOE-4.
                   DISPLAY "IOE-4".
               END DECLARATIVES.
               MAIN SECTION.
               P-1.
                   DISPLAY "P-1".
                   OPEN INPUT ABSENT-FILE.
                   DISPLAY "OPENED".
                   ALTER P-3 TO PROCEED TO P-5.
                   IF N = 0
                       IF FS = "00"
                           DISPLAY "FS NEVER"
                       ELSE
                           NEXT SENTENCE
                   ELSE
                       DISPLAY "ELSE NEVER".
                   DISPLAY "SENTENCE TWO".
                   IF N = 0 NEXT SENTENCE ELSE DISPLAY "ELSE NEVER".
               P-2.
                   DISPLAY "P-2".
                   ADD 1 TO N.
                   IF N = 1 GO TO P-2.
               P-3.
                   GO TO P-4.
               P-4.
                   DISPLAY "P-4 NEVER".
               P-5.
                   DISPLAY "P-5".
                   STOP RUN.

        """,
        [
            "P-1", "STATUS 35", "IOE-3", "IOE-2", "IOE-4", "OPENED", "SENTENCE TWO", "DEBUG P-2", "P-2", "DEBUG P-2", "P-2", "P-5",
        ]);

    /// <summary>A method's own dispatcher, a local function that holds the method's data: ranges, GO TO, a declarative that completes and one that resumes at a paragraph, and the GOBACK inside a performed paragraph.</summary>
    private static readonly Transfers Method = new(2023, InitialReferenceFormat.Free, """
        >>TURN EC-BOUND-SUBSCRIPT EC-USER-ONE CHECKING ON
        IDENTIFICATION DIVISION.
        CLASS-ID. DIVCLS.
        IDENTIFICATION DIVISION.
        FACTORY.
        PROCEDURE DIVISION.
        IDENTIFICATION DIVISION.
        METHOD-ID. WALK.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 I PIC 9(3) VALUE 0.
        01 T PIC 9(5) VALUE 0.
        LINKAGE SECTION.
        01 LIMIT-N PIC 9(3).
        01 ANSWER PIC 9(5).
        PROCEDURE DIVISION USING LIMIT-N RETURNING ANSWER.
        DECLARATIVES.
        MD SECTION.
            USE AFTER EXCEPTION CONDITION EC-USER-ONE.
        MD-1.
            DISPLAY "MD-1 " T.
            ADD 100 TO T.
            IF T > 200 RESUME AT M-5 END-IF.
            DISPLAY "MD-1 END".
        END DECLARATIVES.
        MM SECTION.
        M-1.
            DISPLAY "M-1 " LIMIT-N.
            PERFORM M-3 THRU M-4 LIMIT-N TIMES.
            DISPLAY "T " T.
            GO TO M-2.
        M-3.
            ADD 1 TO I.
            IF I = 2 GO TO M-4 END-IF.
            DISPLAY "M-3 " I.
            ADD I TO T.
        M-4.
            DISPLAY "M-4 " I.
        M-9.
            DISPLAY "M-9 NEVER".
        M-2.
            RAISE EXCEPTION EC-USER-ONE.
            DISPLAY "M-2 " T.
            PERFORM VARYING I FROM 1 BY 1 UNTIL I > 9
                RAISE EXCEPTION EC-USER-ONE
                DISPLAY "M-2 NEVER"
            END-PERFORM.
        M-5.
            DISPLAY "M-5 " I.
            PERFORM M-6.
            DISPLAY "M-5 NEVER".
        M-6.
            MOVE T TO ANSWER.
            IF T > 0
                DISPLAY "LEAVE"
                GOBACK
            END-IF.
            DISPLAY "M-6 NEVER".
        END METHOD WALK.
        END FACTORY.
        END CLASS DIVCLS.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. DIVOO.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS DIVCLS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 L PIC 9(3) VALUE 3.
        01 R PIC 9(5) VALUE 0.
        PROCEDURE DIVISION.
        A-1.
            INVOKE DIVCLS "WALK" USING L RETURNING R.
            DISPLAY "R " R.
            GOBACK.
        END PROGRAM DIVOO.

        """,
        [
            "M-1 003", "M-3 001", "M-4 001", "M-4 002", "M-3 003", "M-4 003", "T 00004", "MD-1 00004", "MD-1 END", "M-2 00104", "MD-1 00104",
            "M-5 001", "LEAVE", "R 00204",
        ]);

    private static Transfers Named(string name) => name switch
    {
        nameof(Flow) => Flow,
        nameof(Exceptions) => Exceptions,
        nameof(Obsolete) => Obsolete,
        nameof(Method) => Method,
        _ => throw new ArgumentOutOfRangeException(nameof(name), name, "no such program"),
    };

    /// <summary>The bounds: 1, under which every run that is worth a part is one; and 200, under which a part holds several statements and parts call parts.</summary>
    public static TheoryData<string, string, int> Divided()
    {
        var data = new TheoryData<string, string, int>();
        foreach (string program in (string[])[nameof(Flow), nameof(Exceptions), nameof(Obsolete), nameof(Method)])
            foreach (string backEnd in (string[])["csharp", "srm", "cecil"])
                foreach (int bound in (int[])[1, 200])
                    data.Add(program, backEnd, bound);
        return data;
    }

    [Theory]
    [MemberData(nameof(Divided))]
    public void ATransferOfControl_KeepsItsMeaning_AcrossTheParts(string program, string backEnd, int bound)
    {
        Transfers t = Named(program);
        EmitModule? printed = null;
        void Lowered(EmitModule lowered) => printed = lowered;
        CodeGenBackend back = backEnd switch
        {
            "srm" => new SrmBackend { BodyBound = bound, Lowered = Lowered },
            "cecil" => new CecilBackend { BodyBound = bound, Lowered = Lowered },
            _ => new RoslynBackend { BodyBound = bound, Lowered = Lowered },
        };
        WithCompiled(t.Source, t.Edition, t.Format, back, dll =>
        {
            Assert.True(Parts(printed!).Count > 2, $"{Parts(printed!).Count} parts: the program does not run divided");
            string directory = Path.GetDirectoryName(dll)!;
            var run = new ProcessStartInfo("dotnet") { WorkingDirectory = directory };
            run.ArgumentList.Add(dll);
            ProcessObservation observed = ProcessObserver.ObserveOrThrow(run, runDirectory: directory);
            Assert.Equal("", observed.Stderr);
            Assert.Equal(t.Displays, observed.Stdout.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n').Select(line => line.TrimEnd()));
            Assert.Equal(0, observed.ExitCode);
        });
    }

    // ── the statement of moved code ──────────────────────────────────────────────────────────────────────────

    /// <summary>A failure in code that a part holds is one of the statement it was moved out of: the statement in the body that fails, and the PERFORM or the EVALUATE itself where its test, its step or its
    /// selection fails after the statements inside it.</summary>
    [Theory]
    [InlineData("PERFORM WITH TEST AFTER UNTIL A(I:1) = \"z\"", "", "END-PERFORM", 10)]
    [InlineData("PERFORM UNTIL A(I:1) = \"z\"", "", "END-PERFORM", 10)]
    [InlineData("PERFORM VARYING N FROM 1 BY 1 UNTIL A(I:1) = \"z\"", "", "END-PERFORM", 10)]
    [InlineData("PERFORM VARYING N FROM 1 BY FUNCTION LENGTH(A(I:1)) UNTIL N = 9999", "", "END-PERFORM", 10)]
    [InlineData("PERFORM 9 TIMES", "MOVE A(I:1) TO B", "END-PERFORM", 18)]
    [InlineData("PERFORM 9 TIMES", "IF A(I:1) = \"z\" MOVE 3 TO N END-IF", "END-PERFORM", 18)]
    [InlineData("PERFORM 9 TIMES EVALUATE TRUE WHEN N = 99999", "WHEN A(I:1) = \"z\"", "CONTINUE END-EVALUATE ADD 1 TO I END-PERFORM", 10)]
    public void AFailure_InAPart_NamesTheStatementItsCodeIsOf(string open, string last, string close, int line)
    {
        string body = string.Concat(Enumerable.Range(1, 3).Select(i => $"ADD {i} TO N\nIF N > 9 MOVE A TO B ELSE STRING A \"x\" DELIMITED BY SIZE INTO B END-IF\n"));
        string source = "IDENTIFICATION DIVISION.\nPROGRAM-ID. FAILS.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n01 N PIC 9(5) VALUE 0.\n01 I PIC 9(3) VALUE 1.\n"
            + $"01 A PIC X(5) VALUE \"abcde\". 01 B PIC X(9).\nPROCEDURE DIVISION.\nP-1.\n{open}\nADD 1 TO I\n{body}{last}\nMOVE 3 TO N\n{close}.\nSTOP RUN.\n";
        foreach (int bound in (int[])[1, 40, 100, int.MaxValue])
            foreach (CodeGenBackend back in (CodeGenBackend[])[new RoslynBackend { BodyBound = bound }, new SrmBackend { BodyBound = bound }, new CecilBackend { BodyBound = bound }])
                WithCompiled(source, 2023, InitialReferenceFormat.Free, back, dll =>
                {
                    string directory = Path.GetDirectoryName(dll)!;
                    var run = new ProcessStartInfo("dotnet") { WorkingDirectory = directory };
                    run.ArgumentList.Add(dll);
                    ProcessObservation observed = ProcessObserver.ObserveOrThrow(run, runDirectory: directory);
                    Assert.NotEqual(0, observed.ExitCode);
                    Match named = Regex.Match(observed.Stderr, @"divided\.cob\((\d+),");
                    Assert.True(named.Success && named.Groups[1].Value == line.ToString(CultureInfo.InvariantCulture), $"{back.GetType().Name}, bound {bound}: line {line} is not named in {observed.Stderr}");
                });
    }

    // ── the size ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private const int Statements = 700;

    /// <summary>A large procedure division under enabled checking, whose statements stand in the shape of the name: several times the bound.</summary>
    private static string Large(string shape)
    {
        const string statement = "MOVE E(I) TO E(J)";
        string many = string.Concat(Enumerable.Repeat(statement + "\n", Statements));
        IEnumerable<int> each = Enumerable.Range(0, Statements);
        return shape switch
        {
            "paragraphs" => string.Concat(each.Select(i => $"P-{i}.\n{statement}.\nIF I = {i} GO TO P-{i * 7 % Statements} END-IF.\n")),
            "one paragraph" => "P-0.\n" + many.Replace("\n", ".\n", StringComparison.Ordinal),
            "one sentence" => $"P-0.\n{many}.\n",
            "one IF" => $"P-0.\nIF I = 1\n{many}ELSE\n{many}END-IF.\n",
            "one EVALUATE" => $"P-0.\nEVALUATE I\n{string.Concat(each.Chunk(50).Select(ten => $"WHEN {ten[0]}\n{string.Concat(ten.Select(_ => statement + "\n"))}"))}END-EVALUATE.\n",
            "one inline PERFORM" => $"P-0.\nPERFORM VARYING I FROM 1 BY 1 UNTIL I > 3\nIF J = 2 EXIT PERFORM END-IF\n{many}END-PERFORM.\n",
            _ => throw new ArgumentOutOfRangeException(nameof(shape), shape, "no such shape"),
        };
    }

    private const string Data = "01 I PIC 9(4) VALUE 1.\n01 J PIC 9(4) VALUE 2.\n01 G.\n   05 E PIC 9(4) OCCURS 5 VALUE 3.\n";
    private const string Turn = ">>TURN EC-BOUND-SUBSCRIPT EC-SIZE EC-OVERFLOW CHECKING ON\n";

    private static string AsProgram(string procedure) =>
        $"{Turn}IDENTIFICATION DIVISION.\nPROGRAM-ID. BIGBODY.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{Data}PROCEDURE DIVISION.\n{procedure}STOP RUN.\nEND PROGRAM BIGBODY.\n";

    private static string AsMethod(string procedure) =>
        $"{Turn}IDENTIFICATION DIVISION.\nCLASS-ID. BIGCLS.\nIDENTIFICATION DIVISION.\nFACTORY.\nPROCEDURE DIVISION.\nIDENTIFICATION DIVISION.\nMETHOD-ID. BIGBODY.\nDATA DIVISION.\n"
        + $"LOCAL-STORAGE SECTION.\n{Data}PROCEDURE DIVISION.\n{procedure}GOBACK.\nEND METHOD BIGBODY.\nEND FACTORY.\nEND CLASS BIGCLS.\n";

    public static TheoryData<string, bool> Shapes()
    {
        var data = new TheoryData<string, bool>();
        foreach (string shape in (string[])["paragraphs", "one paragraph", "one sentence", "one IF", "one EVALUATE", "one inline PERFORM"])
            foreach (bool method in (bool[])[false, true])
                data.Add(shape, method);
        return data;
    }

    [Theory]
    [MemberData(nameof(Shapes))]
    public void NoBody_OfALargeProcedureDivision_IsPastTheBound(string shape, bool method)
    {
        string procedure = Large(shape);
        EmitModule module = Module(method ? AsMethod(procedure) : AsProgram(procedure), BodyDivision.DefaultBound);
        Assert.NotEmpty(Parts(module));
        var bodies = Bodies(module).ToList();
        Assert.All(bodies, body => Assert.True(BodyDivision.WeightOf(body.Body) <= BodyDivision.DefaultBound, $"{body.Name} weighs {BodyDivision.WeightOf(body.Body)}"));
        // the parts are of the size of the bound, not a crowd of small ones
        int whole = bodies.Sum(body => BodyDivision.WeightOf(body.Body));
        Assert.True(Parts(module).Count <= 8 * (whole / BodyDivision.DefaultBound + 1), $"{Parts(module).Count} parts for a weight of {whole}");
    }

    /// <summary>The JIT's time to replace a running method grows with more than the square of its exception clauses, so a loop of twelve checked statements, a small body by every other
    /// measure, is divided too, and no method of it holds more than 32.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void NoBody_OfALoopOfCheckedStatements_HoldsManyExceptionClauses(bool method)
    {
        string procedure = $"P-0.\nPERFORM 3 TIMES\n{string.Concat(Enumerable.Repeat("IF I > J ADD 1 TO E(I) END-IF\n", 12))}END-PERFORM.\n";
        EmitModule whole = Module(method ? AsMethod(procedure) : AsProgram(procedure), int.MaxValue);
        EmitModule module = Module(method ? AsMethod(procedure) : AsProgram(procedure), BodyDivision.DefaultBound);
        Assert.True(Bodies(whole).Max(body => Clauses(body.Body)) > 32, "the undivided loop is within the limit: the test shows nothing");
        Assert.All(Bodies(module), body => Assert.True(Clauses(body.Body) <= 32, $"{body.Name} holds {Clauses(body.Body)} exception clauses"));
    }

    /// <summary>The catch and finally clauses of <paramref name="body"/>, without those of the local functions in it, which are methods of their own.</summary>
    private static int Clauses(Block body)
    {
        int clauses = 0;
        EmitWalk.Walk(body, node =>
        {
            clauses += node switch { CatchClause => 1, Try { Finally: not null } => 1, _ => 0 };
            return node is not LocalFunctionDecl;
        });
        return clauses;
    }

    /// <summary>The C# compiler walks the scopes from each local and label out to the method, so a nest is divided by its depth, though its nodes are within the bound.</summary>
    [Theory]
    [InlineData("PERFORM 1 TIMES", "END-PERFORM")]
    [InlineData("IF I NOT = J", "END-IF")]
    public void ADeepNest_IsDividedByItsDepth(string open, string close)
    {
        const int depth = 600;
        string source = AsProgram($"P-0.\n{string.Concat(Enumerable.Repeat(open + "\n", depth))}ADD 1 TO I\n{string.Concat(Enumerable.Repeat(close + "\n", depth))}.\n").Replace(Turn, "", StringComparison.Ordinal);
        Assert.True(Deepest(int.MaxValue) >= depth, "the undivided nest is not deep: the test shows nothing");
        int divided = Deepest(BodyDivision.DefaultBound);
        Assert.True(divided < 300, $"a body nests {divided} levels");

        int Deepest(int bound) => DeepStack.Run(() => Bodies(Module(source, bound)).Max(body => Levels(body.Body)));

        static int Levels(Block body)
        {
            int inner = 0;
            EmitWalk.Walk(body, node =>
            {
                if (node is not Block block || ReferenceEquals(block, body)) return true;
                inner = Math.Max(inner, Levels(block));
                return false;
            });
            return inner + 1;
        }
    }

    private static string Paragraphs(int count) => string.Concat(Enumerable.Range(0, count).Select(i => $"P-{i}.\nADD 1 TO I.\n"));

    /// <summary>A dispatch switch with more sections than the bound has nodes: each part takes as many sections as the bound holds, not one for each.</summary>
    [Fact]
    public void ASwitch_OfMoreSectionsThanTheBound_IsDivided()
    {
        const int bound = 300;
        EmitModule module = Module(AsProgram(Paragraphs(4 * bound)).Replace(Turn, "", StringComparison.Ordinal), bound);
        Assert.All(Bodies(module).Where(body => body.Name.StartsWith("__Dispatch", StringComparison.Ordinal)),
            body => Assert.True(BodyDivision.WeightOf(body.Body) <= bound, $"{body.Name} weighs {BodyDivision.WeightOf(body.Body)}"));
        Assert.True(Parts(module).Count < bound, $"{Parts(module).Count} parts for {4 * bound} paragraphs");
    }

    /// <summary>Roslyn's time and memory for a switch grow with the square of its labels, so a divided dispatcher names the paragraphs of a part by their range (DESIGN D1): no switch of the C#
    /// has a label for each of the program's paragraphs, and each paragraph is the case of exactly one label of the dispatcher.</summary>
    [Fact]
    public void TheCSharpOfADividedDispatcher_HasALabelForEachPart_NotForEachParagraph()
    {
        const int paragraphs = 1_000;
        string text = "";
        WithCompiled(AsProgram(Paragraphs(paragraphs)).Replace(Turn, "", StringComparison.Ordinal), 2023, InitialReferenceFormat.Free, new RoslynBackend { BodyBound = 300 },
            dll => text = File.ReadAllText(Path.ChangeExtension(dll, ".g.cs")));
        var switches = CSharpSyntaxTree.ParseText(text).GetRoot().DescendantNodes().OfType<SwitchStatementSyntax>().ToList();
        Assert.All(switches, s => Assert.True(s.Sections.Sum(section => section.Labels.Count) < 100, $"a switch has {s.Sections.Sum(section => section.Labels.Count)} labels"));
        var dispatcher = switches.First(s => s.Expression.ToString() == "__pc");
        var named = new List<int>();
        foreach (var label in dispatcher.Sections.SelectMany(section => section.Labels))
            if (Regex.Match(label.ToString(), @"^case >= (\d+) and <= (\d+):$") is { Success: true } range)
                named.AddRange(Enumerable.Range(int.Parse(range.Groups[1].Value), int.Parse(range.Groups[2].Value) - int.Parse(range.Groups[1].Value) + 1));
            else if (Regex.Match(label.ToString(), @"^case (\d+):$") is { Success: true } one) named.Add(int.Parse(one.Groups[1].Value));
        Assert.Equal(Enumerable.Range(0, paragraphs), named.Order().Take(paragraphs));
        Assert.Equal(named.Count, named.Distinct().Count());
    }

    [Fact]
    public void ABodyWithinTheBound_IsLeftAsItWasBuilt()
    {
        EmitModule module = Module(Flow.Source, int.MaxValue);
        int heaviest = Bodies(module).Max(body => BodyDivision.WeightOf(body.Body));
        Assert.Same(module, BodyDivision.Divide(module, heaviest));
        Assert.Empty(Parts(module));
        Assert.NotEmpty(Parts(BodyDivision.Divide(module, heaviest / 2)));
    }

    /// <summary>A type initializer runs the initializer of each numeric profile of a program, some for every statement: the CIL back ends give them the same temporaries, so their number does not grow
    /// with the program (a method body holds at most 65,534, ECMA-335 II.23.2.6).</summary>
    [Theory]
    [InlineData("srm")]
    [InlineData("cecil")]
    public void ATypeInitializer_HoldsNoTemporaryPerInitializer(string backEnd)
    {
        CodeGenBackend back = backEnd == "srm" ? new SrmBackend() : new CecilBackend();
        string calls = string.Concat(Enumerable.Repeat("MOVE TR(1) TO A B.\n", Statements));
        string source = "IDENTIFICATION DIVISION.\nFUNCTION-ID. TR.\nDATA DIVISION.\nLINKAGE SECTION.\n01 X PIC 9(4).\n01 R PIC 9(4).\nPROCEDURE DIVISION USING X RETURNING R.\nCOMPUTE R = X.\nGOBACK.\n"
            + "END FUNCTION TR.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. PROFILES.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\nFUNCTION TR.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n"
            + $"01 A PIC 9(4).\n01 B PIC 9(4).\nPROCEDURE DIVISION.\n{calls}STOP RUN.\nEND PROGRAM PROFILES.\n";
        WithCompiled(source, 2023, InitialReferenceFormat.Free, back, dll =>
        {
            using var pe = new PEReader(new MemoryStream(File.ReadAllBytes(dll)));
            MetadataReader md = pe.GetMetadataReader();
            var initializers = md.MethodDefinitions.Select(md.GetMethodDefinition).Where(m => md.GetString(m.Name) == ".cctor").Select(m => pe.GetMethodBody(m.RelativeVirtualAddress)).ToList();
            Assert.Contains(initializers, body => body.GetILBytes()!.Length > 10 * Statements);
            Assert.All(initializers, body => Assert.True(LocalCount(md, body) < 20, $"{LocalCount(md, body)} locals"));
        });
    }

    private static int LocalCount(MetadataReader md, MethodBodyBlock body)
    {
        if (body.LocalSignature.IsNil) return 0;
        BlobReader signature = md.GetBlobReader(md.GetStandaloneSignature(body.LocalSignature).Signature);
        signature.ReadSignatureHeader();
        return signature.ReadCompressedInteger();
    }

    // ── helpers ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    private static void WithCompiled(string source, int edition, InitialReferenceFormat format, CodeGenBackend back, Action<string> use)
    {
        string directory = ScratchDirectory.Create("bodydivision-");
        try
        {
            string path = Path.Combine(directory, "divided.cob"), dll = Path.Combine(directory, "divided.dll");
            File.WriteAllText(path, source);
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), dll, SourceFormat: format), back);
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            use(dll);
        }
        finally { ScratchDirectory.Remove(directory); }
    }

    /// <summary>The module of <paramref name="source"/>, lowered under <paramref name="bound"/>.</summary>
    private static EmitModule Module(string source, int bound)
    {
        EmitModule? lowered = null;
        WithCompiled(source, 2023, InitialReferenceFormat.Free, new SrmBackend { BodyBound = bound, Lowered = module => lowered = module }, _ => { });
        return lowered!;
    }

    /// <summary>Every body a back end makes a method of statements from: the methods', and the local functions' in them.</summary>
    private static IEnumerable<(string Name, Block Body)> Bodies(EmitModule module) => module.Declaration.Types.SelectMany(Methods)
        .SelectMany(m => (IEnumerable<(string, Block)>)[(m.Name, m.Body), .. EmitWalk.Find<LocalFunctionDecl>(m.Body).Select(f => (f.Function.Name, f.Body))]);

    private static IEnumerable<MethodDecl> Methods(TypeDecl type) => type.Methods.Concat(type.Members.OfType<TypeDecl>().SelectMany(Methods));

    /// <summary>The names of the parts: a host's name, two underscores and a number.</summary>
    private static List<string> Parts(EmitModule module) => [.. Bodies(module).Select(body => body.Name).Where(name => Regex.IsMatch(name, @"[^_]__\d+$"))];
}
