// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// An exception that crosses from one COMPILATION to another (kb/Work PB9154): every module here is compiled alone, so what the element of one module owes to
/// the element of another cannot be read from the group that is compiled. A conformance case is one compilation group and cannot show it.
/// <list type="bullet">
/// <item>§2014:14.6.12.1.4, the EXIT and GOBACK rule 3 (§2002:14.5.12.1.4, §2023:14.6.13.1.5): "Otherwise, if a PROPAGATE ON directive is in effect for the activating
/// runtime element, the exception is propagated as if a GOBACK statement with the RAISING LAST EXCEPTION phrase were specified in this activating runtime
/// element." Rule 4 follows it: with no PROPAGATE ON the statement "is as if EXCEPTION EC-OO-EXCEPTION were specified", a condition raised only where its checking is enabled.</item>
/// <item>§2023:13.18.22.4 GR6: "Within a run unit, if two or more source elements describe the same external data record, ... the records shall define the same number of bytes",
/// checked where the activating and the activated element enable it (§2023:14.8.4.1), whatever the element that described the record first enables.</item>
/// </list>
/// </summary>
public sealed class SeparatelyCompiledExceptionTests
{
    /// <summary>The class of the exception object.</summary>
    private const string ExceptionClass = """
        IDENTIFICATION DIVISION.
        CLASS-ID. P9154E INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS P9154E.
        """;

    /// <summary>The activated elements: each ends with an exception object in its RAISING phrase.</summary>
    private const string RaisingClass = """
        IDENTIFICATION DIVISION.
        CLASS-ID. P9154W INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE CLASS P9154E.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. BOOM.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R RAISING P9154E.
            MOVE 5 TO R
            INVOKE P9154E "NEW" RETURNING X
            EXIT METHOD RAISING X.
        END METHOD BOOM.
        METHOD-ID. MAKE.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        LINKAGE SECTION.
        01 R USAGE OBJECT REFERENCE P9154W.
        PROCEDURE DIVISION RETURNING R RAISING P9154E.
            INVOKE P9154W "NEW" RETURNING R
            INVOKE P9154E "NEW" RETURNING X
            EXIT METHOD RAISING X.
        END METHOD MAKE.
        METHOD-ID. GET PROPERTY PR.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R RAISING P9154E.
            MOVE 6 TO R
            INVOKE P9154E "NEW" RETURNING X
            EXIT METHOD RAISING X.
        END METHOD.
        METHOD-ID. SET PROPERTY PR.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION USING R RAISING P9154E.
            INVOKE P9154E "NEW" RETURNING X
            EXIT METHOD RAISING X.
        END METHOD.
        END FACTORY.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. OBJ.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        PROCEDURE DIVISION RAISING P9154E.
            INVOKE P9154E "NEW" RETURNING X
            EXIT METHOD RAISING X.
        END METHOD OBJ.
        END OBJECT.
        END CLASS P9154W.
        """;

    private const string RaisingFunction = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. P9154F.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9154E.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        LINKAGE SECTION.
        01 A PIC 9.
        01 R PIC 9.
        PROCEDURE DIVISION USING A RETURNING R RAISING P9154E.
            MOVE A TO R
            INVOKE P9154E "NEW" RETURNING X
            GOBACK RAISING X.
        END FUNCTION P9154F.
        """;

    private const string RaisingProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154Q.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9154E.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        01 X USAGE OBJECT REFERENCE P9154E.
        PROCEDURE DIVISION RAISING P9154E.
            INVOKE P9154E "NEW" RETURNING X
            GOBACK RAISING X.
        END PROGRAM P9154Q.
        """;

    /// <summary>The element between the one that raises and the main program: it writes no TURN directive and no USE statement.</summary>
    private static string Between(string statement, bool propagate = true, string raising = "RAISING P9154E", string name = "P9154P") => $"""
        {(propagate ? ">>PROPAGATE ON" : "")}
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {name}.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9154E CLASS P9154W FUNCTION P9154F PROPERTY PR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9 VALUE 0.
        01 NM PIC X(8) VALUE "P9154Q".
        01 O USAGE OBJECT REFERENCE P9154W.
        01 TB.
           05 TE PIC 9 OCCURS 3 VALUE 1.
        PROCEDURE DIVISION {raising}.
            DISPLAY "{name} STARTS".
            {statement}.
            DISPLAY "{name} GOES ON".
            GOBACK.
        END PROGRAM {name}.
        """;

    /// <summary>The main program, whose declarative is for the exception object.</summary>
    private const string MainForTheObject = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9154E.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER EXCEPTION OBJECT P9154E.
        D1-P.
            DISPLAY "DECLARATIVE FOR THE OBJECT".
        END DECLARATIVES.
        M1 SECTION.
        M-P.
            CALL "P9154P"
            DISPLAY "MAIN ENDS"
            STOP RUN.
        END PROGRAM P9154M.
        """;

    /// <summary>The main program, whose declarative is for EC-OO-EXCEPTION.</summary>
    private const string MainForTheName = """
        >>TURN EC-OO-EXCEPTION CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154M.
        PROCEDURE DIVISION.
        DECLARATIVES.
        D1 SECTION.
            USE AFTER EXCEPTION CONDITION EC-OO-EXCEPTION.
        D1-P.
            DISPLAY "DECLARATIVE FOR " FUNCTION EXCEPTION-STATUS
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        M1 SECTION.
        M-P.
            CALL "P9154P"
            DISPLAY "MAIN ENDS"
            STOP RUN.
        END PROGRAM P9154M.
        """;

    private static readonly (string, string)[] RaisingModules =
        [("P9154E", ExceptionClass), ("P9154W", RaisingClass), ("P9154F", RaisingFunction), ("P9154Q", RaisingProgram)];

    /// <summary>Compile each module alone, in order, into one directory, run the last and return what it displays.</summary>
    private static string RunModules(int edition, BackendId? backend, params (string Name, string Source)[] modules)
    {
        string dir = ScratchDirectory.Create("separate-exception");
        try
        {
            foreach (var (name, source) in modules)
            {
                string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
                var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
                    SourceFormat: InitialReferenceFormat.Free), backend);
                Assert.True(r.Success, name + ": " + string.Join("\n", r.Errors));
            }
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, modules[^1].Name + ".dll"), dir);
            Assert.True(exit == 0, stderr);
            return CutRunner.Normalize(stdout);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Lines(params string[] lines) => string.Join("\n", lines);

    /// <summary>Rule 3 for each kind of activation, on each back end and at each edition that has the directive: the element is left at the statement that activated, and
    /// the declarative of the element that activated it runs.</summary>
    [Theory]
    [InlineData(2002, BackendId.CSharp)]
    [InlineData(2002, BackendId.CilCecil)]
    [InlineData(2002, BackendId.CilSrm)]
    [InlineData(2014, BackendId.CSharp)]
    [InlineData(2014, BackendId.CilCecil)]
    [InlineData(2014, BackendId.CilSrm)]
    [InlineData(2023, BackendId.CSharp)]
    [InlineData(2023, BackendId.CilCecil)]
    [InlineData(2023, BackendId.CilSrm)]
    public void UnderPropagateOn_AnObjectOfAnotherModule_IsPropagated(int edition, BackendId backend) =>
        Assert.Equal(Lines("P9154P STARTS", "DECLARATIVE FOR THE OBJECT", "MAIN ENDS"),
            // COBOL-2023 has no EXIT METHOD statement: the method ends with GOBACK there
            RunModules(edition, backend, [.. RaisingModules.Select(m => edition < 2023 ? m : (m.Item1, m.Item2.Replace("EXIT METHOD", "GOBACK"))), ("P9154P", Between("INVOKE P9154W \"BOOM\" RETURNING N")), ("P9154M", MainForTheObject)]));

    /// <summary>The other activations rule 3 speaks of alike: whatever statement or operand activates the element of the other module.</summary>
    [Theory]
    [InlineData("CALL \"P9154Q\"")]
    [InlineData("CALL NM")]
    [InlineData("CALL NM ON EXCEPTION DISPLAY \"NOT CALLED\" NOT ON EXCEPTION DISPLAY \"CALLED\" END-CALL")]
    [InlineData("INVOKE P9154W \"NEW\" RETURNING O INVOKE O \"OBJ\"")]
    [InlineData("MOVE P9154W :: \"BOOM\" TO N")]
    [InlineData("SET O TO P9154W :: \"MAKE\"")]
    [InlineData("MOVE PR OF P9154W TO N")]
    [InlineData("MOVE 4 TO PR OF P9154W")]
    [InlineData("IF P9154F(1) = 1 DISPLAY \"TRUE\" ELSE DISPLAY \"FALSE\" END-IF")]
    [InlineData("PERFORM UNTIL P9154F(1) = 1 GOBACK END-PERFORM")]
    [InlineData("EVALUATE P9154F(1) WHEN 1 DISPLAY \"ONE\" WHEN OTHER DISPLAY \"OTHER\" END-EVALUATE")]
    [InlineData("COMPUTE N = P9154F(2) + 1 ON SIZE ERROR DISPLAY \"SIZE\" NOT ON SIZE ERROR DISPLAY \"NO SIZE\" END-COMPUTE")]
    [InlineData("MOVE TE(P9154F(2)) TO N")]
    [InlineData("PERFORM 2 TIMES CALL \"P9154Q\" DISPLAY \"IN THE LOOP\" END-PERFORM")]
    public void UnderPropagateOn_EveryActivation_Propagates(string statement) =>
        Assert.Equal(Lines("P9154P STARTS", "DECLARATIVE FOR THE OBJECT", "MAIN ENDS"),
            RunModules(2014, null, [.. RaisingModules, ("P9154P", Between(statement)), ("P9154M", MainForTheObject)]));

    /// <summary>Each element under PROPAGATE ON passes the object on, through several modules.</summary>
    [Fact]
    public void ThroughSeveralModules_TheObjectReachesTheDeclarative() =>
        Assert.Equal(Lines("P9154P STARTS", "P9154P2 STARTS", "P9154P3 STARTS", "DECLARATIVE FOR THE OBJECT", "MAIN ENDS"),
            RunModules(2014, null, [.. RaisingModules, ("P9154P3", Between("CALL \"P9154Q\"", name: "P9154P3")), ("P9154P2", Between("CALL \"P9154P3\"", name: "P9154P2")),
                ("P9154P", Between("CALL \"P9154P2\"")), ("P9154M", MainForTheObject)]));

    /// <summary>Rule 3's second sentence: "if no applicable class or interface is specified in the RAISING phrase of the procedure division header in the activating
    /// element, the RAISING phrase is EXCEPTION EC-OO-EXCEPTION, instead of LAST EXCEPTION".</summary>
    [Fact]
    public void UnderPropagateOn_WithNoApplicableClassInTheHeader_TheNameIsPropagated() =>
        Assert.Equal(Lines("P9154P STARTS", "DECLARATIVE FOR EC-OO-EXCEPTION", "MAIN ENDS"),
            RunModules(2014, null, [.. RaisingModules, ("P9154P", Between("CALL \"P9154Q\"", raising: "")), ("P9154M", MainForTheName)]));

    /// <summary>Rule 4: with no PROPAGATE ON the condition is EC-OO-EXCEPTION, whose checking the activating element does not enable, so it goes on and nothing
    /// reaches the main program.</summary>
    [Fact]
    public void WithoutPropagateOn_TheActivatingElementGoesOn() =>
        Assert.Equal(Lines("P9154P STARTS", "P9154P GOES ON", "MAIN ENDS"),
            RunModules(2014, null, [.. RaisingModules, ("P9154P", Between("CALL \"P9154Q\"", propagate: false)), ("P9154M", MainForTheObject)]));

    /// <summary>A method under PROPAGATE ON, the activating element of the class's own module.</summary>
    [Fact]
    public void AMethodUnderPropagateOn_PropagatesTheObject() =>
        Assert.Equal(Lines("METHOD STARTS", "DECLARATIVE FOR THE OBJECT", "MAIN ENDS"),
            RunModules(2014, null, [.. RaisingModules,
                ("P9154V", """
                    >>PROPAGATE ON
                    IDENTIFICATION DIVISION.
                    CLASS-ID. P9154V INHERITS BASE.
                    ENVIRONMENT DIVISION.
                    CONFIGURATION SECTION.
                    REPOSITORY.
                        CLASS BASE CLASS P9154E.
                    FACTORY.
                    PROCEDURE DIVISION.
                    METHOD-ID. GO1.
                    PROCEDURE DIVISION RAISING P9154E.
                        DISPLAY "METHOD STARTS"
                        CALL "P9154Q"
                        DISPLAY "METHOD GOES ON".
                    END METHOD GO1.
                    END FACTORY.
                    END CLASS P9154V.
                    """),
                ("P9154M", MainForTheObject.Replace("CLASS P9154E.\nPROC", "CLASS P9154E CLASS P9154V.\nPROC").Replace("CALL \"P9154P\"", "INVOKE P9154V \"GO1\""))]));

    /// <summary>The element of <c>P9154B</c>, or the object of its class, describes an external record of 10 bytes and enables no checking. The main program describes none.</summary>
    private const string UncheckedDescriber = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154B.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 P9154-SHR EXTERNAL PIC X(10).
        PROCEDURE DIVISION.
            MOVE "ABCDEFGHIJ" TO P9154-SHR
            DISPLAY "B " P9154-SHR
            GOBACK.
        END PROGRAM P9154B.
        """;

    private const string UncheckedDescribingClass = """
        IDENTIFICATION DIVISION.
        CLASS-ID. P9154C INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        FACTORY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 P9154-SHR EXTERNAL PIC X(10).
        PROCEDURE DIVISION.
        METHOD-ID. DESCRIBE.
        PROCEDURE DIVISION.
            MOVE "ABCDEFGHIJ" TO P9154-SHR
            DISPLAY "C " P9154-SHR.
        END METHOD DESCRIBE.
        END FACTORY.
        END CLASS P9154C.
        """;

    private static string CheckedDescriber(int bytes) => $"""
        >>TURN EC-EXTERNAL CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154D.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 P9154-SHR EXTERNAL PIC X({bytes}).
        PROCEDURE DIVISION.
            DISPLAY "D RUNS"
            GOBACK.
        END PROGRAM P9154D.
        """;

    private static string CheckingMain(string first) => $"""
        >>TURN EC-EXTERNAL CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9154M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9154C.
        PROCEDURE DIVISION.
            {first}
            {first}
            CALL "P9154D"
                ON EXCEPTION DISPLAY "D IS NOT CALLED " FUNCTION EXCEPTION-STATUS
            END-CALL
            STOP RUN.
        END PROGRAM P9154M.
        """;

    /// <summary>The record P9154D describes is compared with every description of it in the run unit, one of a module that enables no checking included.</summary>
    [Theory]
    [InlineData("CALL \"P9154B\"", "B ABCDEFGHIJ", 5, "D IS NOT CALLED EC-EXTERNAL-FORMAT-CONFLICT")]
    [InlineData("CALL \"P9154B\"", "B ABCDEFGHIJ", 10, "D RUNS")]
    [InlineData("INVOKE P9154C \"DESCRIBE\"", "C ABCDEFGHIJ", 5, "D IS NOT CALLED EC-EXTERNAL-FORMAT-CONFLICT")]
    [InlineData("INVOKE P9154C \"DESCRIBE\"", "C ABCDEFGHIJ", 10, "D RUNS")]
    public void AnExternalRecord_IsComparedWithTheDescriptionOfAnUncheckedModule(string activation, string displayed, int bytes, string outcome) =>
        Assert.Equal(Lines(displayed, displayed, outcome),
            RunModules(2023, null, ("P9154B", UncheckedDescriber), ("P9154C", UncheckedDescribingClass), ("P9154D", CheckedDescriber(bytes)), ("P9154M", CheckingMain(activation))));
}
