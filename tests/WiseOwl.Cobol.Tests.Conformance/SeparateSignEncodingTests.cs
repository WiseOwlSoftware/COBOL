// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A RUN UNIT OF MODULES COMPILED WITH TWO <c>--sign-encoding</c> OPTIONS (<see cref="ModuleRepresentation"/>; DESIGN-external-repository §15.4). ISO
/// §2023:13.18.52.4 GR4 leaves the representation of a sign that is not SEPARATE to the implementor, and the elements of a run unit share storage: an argument
/// passed by reference and its formal parameter, an external item, a group that carries its subordinate items as characters. So two modules that each hold such
/// a sign and write it differently are refused, at the REPOSITORY entry when the compiler reads one and at the module's registration always, and never read each
/// other's -12 as another number. A module that holds no such sign runs with either.
/// </summary>
public sealed class SeparateSignEncodingTests
{
    private const string Main = "P9175C";

    private static CompilerDriver.Result TryCompile(string dir, string name, string source, SignEncoding encoding, BackendId? backend = null) =>
        CompiledProgramCache.Compile(new CompilerDriver.Options(CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source),
            EditionInfo.Of(2023), Path.Combine(dir, name + ".dll"), SignEncoding: encoding, SourceFormat: InitialReferenceFormat.Free), backend);

    private static void Compile(string dir, string name, string source, SignEncoding encoding, BackendId? backend = null)
    {
        var r = TryCompile(dir, name, source, encoding, backend);
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
    }

    private static (int Exit, string Out, string Err) Run(string dir)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, Main + ".dll"), dir);
        return (exit, stdout.ReplaceLineEndings("\n").TrimEnd('\n'), stderr);
    }

    private static void In(string name, Action<string> test)
    {
        string dir = ScratchDirectory.Create("sign-" + name);
        try { test(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Program(string name, string environment, string data, string header, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {name}.
        {environment}
        DATA DIVISION.
        {data}
        PROCEDURE DIVISION{header}.
        {procedure}
        END PROGRAM {name}.
        """;

    /// <summary>The CALL and what the program displays after it: <paramref name="using"/> its USING phrase, <paramref name="shown"/> the last DISPLAY's operand.</summary>
    private static string CallS(string @using, string shown) => $"""
            DISPLAY "START".
            CALL "P9175S" {@using}
                ON EXCEPTION DISPLAY "REFUSED"
                NOT ON EXCEPTION DISPLAY "CALLED"
            END-CALL.
            DISPLAY {shown}.
            STOP RUN.
        """;

    private static string Caller(string description) =>
        Program(Main, "", $"WORKING-STORAGE SECTION.\n01 W {description} VALUE -12.", "", CallS("USING W", "W"));

    private static string Called(string description) =>
        Program("P9175S", "", $"LINKAGE SECTION.\n01 A {description}.", " USING A", "    DISPLAY A.\n    MOVE -34 TO A.\n    GOBACK.");

    // ---- CALL ------------------------------------------------------------------------------------------------------------

    [Theory]   // the argument keeps its value: the program is never activated (§2023:14.9.4.4 GR3b)
    [InlineData(BackendId.CSharp, SignEncoding.Ibm, SignEncoding.Ascii)]
    [InlineData(BackendId.CSharp, SignEncoding.Ascii, SignEncoding.Ibm)]
    [InlineData(BackendId.CilSrm, SignEncoding.Ibm, SignEncoding.Ascii)]
    [InlineData(BackendId.CilSrm, SignEncoding.Ascii, SignEncoding.Ibm)]
    [InlineData(BackendId.CilCecil, SignEncoding.Ibm, SignEncoding.Ascii)]
    [InlineData(BackendId.CilCecil, SignEncoding.Ascii, SignEncoding.Ibm)]
    public void ACallOfAProgramOfTheOtherEncoding_IsRefused(BackendId backend, SignEncoding caller, SignEncoding called) => In("call", dir =>
    {
        Compile(dir, "P9175S", Called("PIC S9(3)"), called, backend);
        Compile(dir, Main, Caller("PIC S9(3)"), caller, backend);
        Assert.Equal((0, "START\nREFUSED\n-012", ""), Run(dir));
    });

    [Theory]
    [InlineData(BackendId.CSharp, SignEncoding.Ibm)]
    [InlineData(BackendId.CSharp, SignEncoding.Ascii)]
    [InlineData(BackendId.CilSrm, SignEncoding.Ibm)]
    [InlineData(BackendId.CilSrm, SignEncoding.Ascii)]
    [InlineData(BackendId.CilCecil, SignEncoding.Ibm)]
    [InlineData(BackendId.CilCecil, SignEncoding.Ascii)]
    public void ACallOfAProgramOfTheSameEncoding_PassesTheValueBothWays(BackendId backend, SignEncoding both) => In("same", dir =>
    {
        Compile(dir, "P9175S", Called("PIC S9(3)"), both, backend);
        Compile(dir, Main, Caller("PIC S9(3)"), both, backend);
        Assert.Equal((0, "START\n-012\nCALLED\n-034", ""), Run(dir));
    });

    [Fact]
    public void WithNoOnExceptionPhrase_TheRunUnitEnds_AndTheMessageNamesBothOptions() => In("message", dir =>
    {
        Compile(dir, "P9175S", Called("PIC S9(3)"), SignEncoding.Ascii);
        Compile(dir, Main, Program(Main, "", "WORKING-STORAGE SECTION.\n01 W PIC S9(3) VALUE -12.", "", "    CALL \"P9175S\" USING W.\n    DISPLAY W.\n    STOP RUN."), SignEncoding.Ibm);
        var (exit, stdout, stderr) = Run(dir);
        Assert.NotEqual(0, exit);
        Assert.Equal("", stdout);
        Assert.Contains("--sign-encoding ascii", stderr, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ibm", stderr, StringComparison.Ordinal);
        Assert.Contains("Cobol.P9175S.__CobolModule", stderr, StringComparison.Ordinal);
    });

    [Theory]   // each holds an operational sign that is not SEPARATE, however it is described
    [InlineData("PIC S9(3) SIGN LEADING")]
    [InlineData("PIC S9(3) SIGN TRAILING")]
    [InlineData("PIC S99V9")]
    [InlineData("PIC S9(3) USAGE NATIONAL")]
    public void EveryDescriptionWithASharedSignPosition_IsRefused(string description) => In("forms", dir =>
    {
        Compile(dir, "P9175S", Called(description), SignEncoding.Ascii);
        Compile(dir, Main, Caller(description), SignEncoding.Ibm);
        var (exit, stdout, _) = Run(dir);
        Assert.Equal(0, exit);
        Assert.StartsWith("START\nREFUSED\n", stdout, StringComparison.Ordinal);
    });

    [Theory]   // no sign shares a position with a digit, so the option changes nothing and both modules mean the same characters
    [InlineData("PIC S9(3) SIGN TRAILING SEPARATE", "012-", "034-")]
    [InlineData("PIC S9(3) SIGN LEADING SEPARATE", "-012", "-034")]
    [InlineData("PIC S9(3) USAGE BINARY", "-012", "-034")]
    [InlineData("PIC S9(3) USAGE PACKED-DECIMAL", "-012", "-034")]
    [InlineData("PIC S9(3) USAGE COMP-5", "-00012", "-00034")]
    public void ADescriptionTheOptionDoesNotChange_RunsWithEither(string description, string passed, string received) => In("neutral", dir =>
    {
        Compile(dir, "P9175S", Called(description), SignEncoding.Ascii);
        Compile(dir, Main, Caller(description), SignEncoding.Ibm);
        Assert.Equal((0, $"START\n{passed}\nCALLED\n{received}", ""), Run(dir));
    });

    [Fact]   // one module holds signed DISPLAY items and the other none: whichever it was compiled with, no item is read by two conventions
    public void AModuleThatHoldsNoSuchItem_RunsWithEither() => In("one-sided", dir =>
    {
        Compile(dir, "P9175S", Program("P9175S", "", "WORKING-STORAGE SECTION.\n01 S PIC S9(3) VALUE -5.\nLINKAGE SECTION.\n01 A PIC X(3).", " USING A",
            "    DISPLAY S \" \" A.\n    GOBACK."), SignEncoding.Ascii);
        Compile(dir, Main, Program(Main, "", "WORKING-STORAGE SECTION.\n01 W PIC X(3) VALUE \"ABC\".", "", CallS("USING W", "W")), SignEncoding.Ibm);
        Assert.Equal((0, "START\n-005 ABC\nCALLED\nABC", ""), Run(dir));
    });

    [Fact]   // a literal argument (§2023:14.9.4.2 Format 2) is a record of the calling module, which describes no item of its kind: the registration refuses the pair
    public void ALiteralArgumentHoldsASign() => In("literal", dir =>
    {
        Compile(dir, "P9175S", Called("PIC S9(2)"), SignEncoding.Ascii);
        Compile(dir, Main, Program(Main, "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    PROGRAM P9175S.", "WORKING-STORAGE SECTION.\n01 W PIC X VALUE \"W\".", "",
            CallS("USING BY CONTENT -12", "W").Replace("CALL \"P9175S\"", "CALL P9175S", StringComparison.Ordinal)), SignEncoding.Ibm);
        Assert.Equal((0, "START\nREFUSED\nW", ""), Run(dir));
    });

    // ---- storage that crosses with no argument ---------------------------------------------------------------------------

    [Fact]
    public void AnExternalItemIsNeverReadByTwoConventions() => In("external", dir =>
    {
        const string External = "WORKING-STORAGE SECTION.\n01 W PIC S9(3) EXTERNAL.";
        Compile(dir, "P9175S", Program("P9175S", "", External, "", "    DISPLAY W.\n    GOBACK."), SignEncoding.Ascii);
        Compile(dir, Main, Program(Main, "", External, "", "    MOVE -12 TO W.\n" + CallS("", "W")), SignEncoding.Ibm);
        Assert.Equal((0, "START\nREFUSED\n-012", ""), Run(dir));
    });

    [Theory]   // the calling program writes the record and the called one would read it, through two connectors or the external one
    [InlineData("")]
    [InlineData(" EXTERNAL")]
    public void AFileOfTheRunUnitIsNeverReadByTwoConventions(string external) => In("file", dir =>
    {
        const string Environment = "ENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION.\nFILE-CONTROL.\n    SELECT F ASSIGN TO \"p9175.dat\".";
        string data = $"FILE SECTION.\nFD F{external}.\n01 W PIC S9(3).";
        string reader = Program("P9175S", Environment, data, "", "    OPEN INPUT F. READ F. DISPLAY W. CLOSE F.\n    GOBACK.");
        string writer = Program(Main, Environment, data, "", "    OPEN OUTPUT F. MOVE -12 TO W. WRITE W. CLOSE F.\n" + CallS("", "\"END\""));
        Compile(dir, "P9175S", reader, SignEncoding.Ascii);
        Compile(dir, Main, writer, SignEncoding.Ibm);
        Assert.Equal((0, "START\nREFUSED\nEND", ""), Run(dir));
        Compile(dir, "P9175S", reader, SignEncoding.Ibm);
        Assert.Equal((0, "START\n-012\nCALLED\nEND", ""), Run(dir));
    });

    [Fact]   // a group argument is passed as characters, with no description of the item that holds the sign
    public void AGroupCarriesTheSignAsCharacters() => In("group", dir =>
    {
        Compile(dir, "P9175S", Program("P9175S", "", "LINKAGE SECTION.\n01 A.\n   05 N PIC S9(3).", " USING A", "    DISPLAY N.\n    GOBACK."), SignEncoding.Ascii);
        Compile(dir, Main, Program(Main, "", "WORKING-STORAGE SECTION.\n01 W.\n   05 N PIC S9(3) VALUE -12.", "", CallS("USING W", "N")), SignEncoding.Ibm);
        Assert.Equal((0, "START\nREFUSED\n-012", ""), Run(dir));
    });

    // ---- classes, functions and the external repository ------------------------------------------------------------------

    /// <summary>A class whose factory has a property and a method of the items <paramref name="description"/> describes.</summary>
    private static string ClassK(string description) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. K INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        FACTORY.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 LEVEL-NO PIC S9(3) VALUE -7 PROPERTY.
        PROCEDURE DIVISION.
        METHOD-ID. NEGATED.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A {description}.
        01 R {description}.
        PROCEDURE DIVISION USING A RETURNING R.
            DISPLAY A.
            COMPUTE R = 0 - A.
            MOVE -34 TO A.
        END METHOD NEGATED.
        END FACTORY.
        END CLASS K.
        """;

    private const string Shared = "PIC S9(3)";

    /// <summary>A program with the items W, of value 12, and R; its REPOSITORY entries begin on line 6.</summary>
    private static string ClientOf(string repository, string item, string procedure) => Program(Main,
        $"ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    {repository}.", $"WORKING-STORAGE SECTION.\n01 W {item} VALUE 12.\n01 R {item} VALUE 0.", "", procedure);

    private static readonly string ClientOfK = ClientOf("CLASS K PROPERTY LEVEL-NO", Shared, """
            DISPLAY "START".
            INVOKE K "NEGATED" USING W RETURNING R.
            DISPLAY R " " W.
            MOVE LEVEL-NO OF K TO R.
            DISPLAY R.
            MOVE -8 TO LEVEL-NO OF K.
            MOVE LEVEL-NO OF K TO R.
            DISPLAY R.
            STOP RUN.
        """);

    [Theory]
    [InlineData(BackendId.CSharp, SignEncoding.Ascii)]
    [InlineData(BackendId.CilSrm, SignEncoding.Ascii)]
    [InlineData(BackendId.CilCecil, SignEncoding.Ascii)]
    [InlineData(BackendId.CSharp, SignEncoding.Ibm)]
    public void AnInvocationAndAPropertyOfTheSameEncoding_CarryTheValues(BackendId backend, SignEncoding both) => In("class", dir =>
    {
        Compile(dir, "P9175K", ClassK(Shared), both, backend);
        Compile(dir, Main, ClientOfK, both, backend);
        Assert.Equal((0, "START\n+012\n-012 -034\n-007\n-008", ""), Run(dir));
    });

    [Theory]   // the class was compiled again with the other option after the program that names it: the program ends before its first statement
    [InlineData(BackendId.CSharp)]
    [InlineData(BackendId.CilSrm)]
    [InlineData(BackendId.CilCecil)]
    public void AClassCompiledAgainWithTheOtherOption_IsRefusedBeforeTheProgramBegins(BackendId backend) => In("recompiled", dir =>
    {
        Compile(dir, "P9175K", ClassK(Shared), SignEncoding.Ibm, backend);
        Compile(dir, Main, ClientOfK, SignEncoding.Ibm, backend);
        Compile(dir, "P9175K", ClassK(Shared), SignEncoding.Ascii, backend);
        var (exit, stdout, stderr) = Run(dir);
        Assert.NotEqual(0, exit);
        Assert.Equal("", stdout);
        Assert.Contains("--sign-encoding ascii", stderr, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ibm", stderr, StringComparison.Ordinal);
    });

    private static void AssertRefusedAt(CompilerDriver.Result r, int line, string names)
    {
        Assert.False(r.Success);
        var finding = Assert.Single(r.Diagnostics, d => d.Code == "COBOL9742");
        Assert.Equal(line, finding.Location?.Line + 1);
        Assert.Contains(names, finding.Message, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ascii", finding.Message, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ibm", finding.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void ARepositoryEntryOfAClassOfTheOtherEncoding_IsRefusedWhereItIsWritten() => In("entry", dir =>
    {
        Compile(dir, "P9175K", ClassK(Shared), SignEncoding.Ascii);
        AssertRefusedAt(TryCompile(dir, Main, ClientOfK, SignEncoding.Ibm), 6, "the class \"K\"");
    });

    private const string FunctionF = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. P9175F.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC S9(3).
        01 R PIC S9(3).
        PROCEDURE DIVISION USING A RETURNING R.
            COMPUTE R = 0 - A.
            GOBACK.
        END FUNCTION P9175F.
        """;

    [Fact]
    public void AFunctionEntry_IsRefusedForTheOtherEncodingAlone() => In("function", dir =>
    {
        string client = ClientOf("FUNCTION P9175F", Shared, "    MOVE P9175F (W) TO R.\n    DISPLAY R.\n    STOP RUN.");
        Compile(dir, "P9175F", FunctionF, SignEncoding.Ascii);
        AssertRefusedAt(TryCompile(dir, Main, client, SignEncoding.Ibm), 6, "the function \"P9175F\"");
        Compile(dir, Main, client, SignEncoding.Ascii);
        Assert.Equal((0, "-012", ""), Run(dir));
    });

    [Fact]
    public void AProgramEntry_IsRefusedWhereItIsWritten() => In("program", dir =>
    {
        Compile(dir, "P9175S", Called(Shared), SignEncoding.Ascii);
        AssertRefusedAt(TryCompile(dir, Main, ClientOf("PROGRAM P9175S", Shared, "    CALL P9175S USING W.\n    STOP RUN."), SignEncoding.Ibm), 6, "the program \"P9175S\"");
    });

    [Fact]   // a prototype describes a program and is no module of the run unit: the program that runs is of the caller's own encoding
    public void APrototypesModuleStatesNothingOfTheProgramItDescribes() => In("prototype", dir =>
    {
        Compile(dir, "P9175P", Program("P9175S PROTOTYPE", "", "LINKAGE SECTION.\n01 A PIC S9(3).", " USING A", "")
            .Replace("END PROGRAM P9175S PROTOTYPE.", "END PROGRAM P9175S.", StringComparison.Ordinal), SignEncoding.Ascii);
        Compile(dir, Main, ClientOf("PROGRAM P9175S", Shared, "    CALL P9175S USING W.\n    DISPLAY W.\n    STOP RUN."), SignEncoding.Ibm);
        Compile(dir, "P9175S", Called(Shared), SignEncoding.Ibm);
        Assert.Equal((0, "+012\n-034", ""), Run(dir));
    });

    [Fact]   // the program holds no signed item of usage display and the class it uses does: one convention reads the class's items
    public void AClientThatHoldsNoSuchItem_UsesAClassOfEitherEncoding() => In("client", dir =>
    {
        Compile(dir, "P9175K", ClassK("PIC S9(3) COMP"), SignEncoding.Ascii);
        Compile(dir, Main, ClientOf("CLASS K", "PIC S9(3) COMP", "    INVOKE K \"NEGATED\" USING W RETURNING R.\n    DISPLAY R \" \" W.\n    STOP RUN."), SignEncoding.Ibm);
        Assert.Equal((0, "+012\n-012 -034", ""), Run(dir));
    });

    [Fact]   // the program names a class of a module that holds no sign, whose superclass is in a module of the other encoding
    public void AModuleReachedThroughAnotherModule_IsRefused() => In("transitive", dir =>
    {
        const string Middle = """
            IDENTIFICATION DIVISION.
            CLASS-ID. MID INHERITS FROM K.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K.
            END CLASS MID.
            """;
        string client = ClientOf("CLASS MID", Shared, "    DISPLAY \"START\".\n    INVOKE MID \"NEGATED\" USING W RETURNING R.\n    DISPLAY R.\n    STOP RUN.");
        Compile(dir, "P9175K", ClassK(Shared), SignEncoding.Ibm);
        Compile(dir, "P9175M", Middle, SignEncoding.Ibm);
        Compile(dir, Main, client, SignEncoding.Ibm);
        Assert.Equal((0, "START\n+012\n-012", ""), Run(dir));
        Compile(dir, "P9175K", ClassK(Shared), SignEncoding.Ascii);
        var (exit, stdout, stderr) = Run(dir);
        Assert.NotEqual(0, exit);
        Assert.Equal("", stdout);
        Assert.Contains("--sign-encoding ascii", stderr, StringComparison.Ordinal);
        AssertRefusedAt(TryCompile(dir, Main, client, SignEncoding.Ibm), 6, "the class \"K\"");
    });

    [Fact]   // §2023:12.3.8.4 GR5: the expansion is compiled under the state its parameterized class was published with
    public void AnExpansionOfAClassPublishedWithTheOtherEncoding_IsRefusedAtItsEntry() => In("expansion", dir =>
    {
        const string Parameterized = """
            IDENTIFICATION DIVISION.
            CLASS-ID. BOX INHERITS FROM BASE USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE CLASS T.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. SHOW.
            DATA DIVISION.
            LINKAGE SECTION.
            01 A PIC S9(3).
            PROCEDURE DIVISION USING A.
                DISPLAY A.
            END METHOD SHOW.
            END FACTORY.
            END CLASS BOX.
            """;
        string client = ClientOf("CLASS BASE CLASS BOX\n    CLASS BOXB EXPANDS BOX USING BASE", Shared, "    INVOKE BOXB \"SHOW\" USING W.\n    STOP RUN.");
        Compile(dir, "P9175B", Parameterized, SignEncoding.Ascii);
        AssertRefusedAt(TryCompile(dir, Main, client, SignEncoding.Ibm), 7, "BOX");
        Compile(dir, Main, client, SignEncoding.Ascii);
        Assert.Equal((0, "+012", ""), Run(dir));
    });
}
