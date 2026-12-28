// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE COST OF A LIST GROWS WITH ITS LENGTH, NOT WITH ITS SQUARE. The arguments of a function, the operands of a statement and the literals of a VALUE clause have no limit of number (an ellipsis,
/// §2023:5.2.7), so a pass that searches the list for each of its members, or hands the C# compiler a shape whose cost is the square of its size, turns a legal program into one that does not
/// compile in a useful time. The measures are counts, never a time: the bytes the compilation allocates, and the cases and lambdas one method holds.
/// </summary>
public sealed class LongListTests : WiseOwlCobolTestBase
{
    private static string List(string item, int count) => string.Concat(Enumerable.Repeat(item + "\n", count));

    private static string Each(int count, Func<int, string> item) => string.Concat(Enumerable.Range(0, count).Select(i => item(i) + "\n"));

    private static string Program(string data, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LONGLIST.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 S PIC X VALUE "A".
        01 I PIC S9(4) VALUE 1.
        01 R PIC S9(9) VALUE 0.
        01 W PIC X(9000).
        01 G.
           05 C PIC 99 VALUE 0.
           05 D PIC X(4) VALUE "0A0B".
        {data}
        PROCEDURE DIVISION.
        MAIN-P.
        {procedure}
            STOP RUN.

        """;

    /// <summary>A program whose <paramref name="list"/> has <paramref name="n"/> members.</summary>
    private static string Source(string list, int n) => list switch
    {
        "MAX" => Program("", $"COMPUTE R = FUNCTION MAX ({List("I", n)})."),
        "PRESENT-VALUE" => Program("", $"COMPUTE R = FUNCTION PRESENT-VALUE (0 {List("I", n)})."),
        "CONCAT" => Program("", $"MOVE FUNCTION CONCAT ({List("S", n)}) TO W."),
        "SUBSTITUTE" => Program("", $"MOVE FUNCTION SUBSTITUTE (S {Each(n, i => $"\"B{i}\" \"C\"")}) TO W."),
        "STRING" => Program("", $"STRING {List("S", n)} DELIMITED BY SIZE INTO W."),
        "UNSTRING" => Program("", $"UNSTRING W DELIMITED BY \",\" INTO {List("S", n)}."),
        "TALLYING" => Program("", $"INSPECT S TALLYING {List("R FOR ALL \"A\"", n)}."),
        "TALLYING in the counter's group" => Program("", $"INSPECT G TALLYING {List("C FOR ALL \"0\"", n)}."),
        "TALLYING by different counters" => Program(Each(n, i => $"01 X{i} PIC X.\n01 N{i} PIC 9."), $"INSPECT S TALLYING {Each(n, i => $"N{i} FOR ALL X{i}")}."),
        "DISPLAY" => Program("", $"DISPLAY {List("S", n)}."),
        "ADD" => Program("", $"ADD 1 TO {List("R", n)}."),
        "MOVE" => Program("", $"MOVE I TO {List("R", n)}."),
        "CALL" => Program("", $"CALL \"NONE\" USING {List("I", n)} ON EXCEPTION CONTINUE END-CALL."),
        "WHEN" => Program("", $"EVALUATE I {Each(n, i => $"WHEN {i + 2} DISPLAY \"X\"")} END-EVALUATE."),
        "GO TO" => Program("", $"GO TO {List("MAIN-P", n)} DEPENDING ON R."),
        "88" => Program($"01 K PIC 9(6) VALUE 7.\n   88 KN VALUES {Each(n, i => i.ToString(CultureInfo.InvariantCulture))}.", "IF KN CONTINUE END-IF."),
        "table VALUES" => Program($"01 TV.\n   05 TE PIC 9(6) OCCURS {n} VALUES {Each(n, i => i.ToString(CultureInfo.InvariantCulture))} FROM (1).", "DISPLAY TE (1)."),
        "USING of a program" => Callee("PROGRAM", "", n / 5),
        "USING of a function" => Callee("FUNCTION", " RETURNING L0", n / 5),
        _ => throw new ArgumentOutOfRangeException(nameof(list), list, "no such list"),
    };

    /// <summary>A program or function of <paramref name="n"/> formal parameters, whose .NET entry finds the ones that are given one variable. They are fewer than the members of the other lists,
    /// because the check of the tree, which only a test host makes, takes half a minute for 6,000.</summary>
    private static string Callee(string unit, string returning, int n) => $"""
        IDENTIFICATION DIVISION.
        {unit}-ID. CALLED.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L0 PIC S9(4).
        {Each(n, i => $"01 L{i + 1} PIC S9(4).")}
        PROCEDURE DIVISION USING {Each(n, i => $"L{i + 1}")}{returning}.
        MAIN-P.
            GOBACK.
        END {unit} CALLED.

        """;

    private CompilerDriver.Result Compile(string source, CodeGenBackend back)
    {
        string path = Path.Combine(TempDir, "longlist.cob");
        File.WriteAllText(path, source);
        // COBOL-2023 no longer has the continuation of a word in fixed form (§2023:E.2 item 1)
        int edition = source.StartsWith(FixedFormat, StringComparison.Ordinal) ? 2014 : 2023;
        var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(TempDir, "longlist.dll"), SourceFormat: InitialReferenceFormat.Free), back);
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        return result;
    }

    /// <summary>The bytes the compilation allocates on its thread, the one every phase of the srm back end runs on, without those of the check of the tree, which only a test host makes: its flow
    /// analysis holds a bit for each local of a method at each of its statements.</summary>
    private long Allocated(string source) => DeepStack.Run(() =>
    {
        long check = 0, before = GC.GetAllocatedBytesForCurrentThread();
        Compile(source, new SrmBackend
        {
            Lowered = module =>
            {
                long start = GC.GetAllocatedBytesForCurrentThread();
                EmitTreeChecker.Check(module);
                check = GC.GetAllocatedBytesForCurrentThread() - start;
            },
        });
        return GC.GetAllocatedBytesForCurrentThread() - before - 2 * check;   // the lowering's check and this one
    });

    /// <summary>Eight times the members allocate at most twelve times the bytes; a pass that costs the square of the length makes it 40 and more.</summary>
    [Theory]
    [InlineData("MAX")]
    [InlineData("PRESENT-VALUE")]
    [InlineData("CONCAT")]
    [InlineData("SUBSTITUTE")]
    [InlineData("STRING")]
    [InlineData("UNSTRING")]
    [InlineData("TALLYING")]
    [InlineData("TALLYING in the counter's group")]
    [InlineData("TALLYING by different counters")]
    [InlineData("DISPLAY")]
    [InlineData("ADD")]
    [InlineData("MOVE")]
    [InlineData("CALL")]
    [InlineData("WHEN")]
    [InlineData("GO TO")]
    [InlineData("88")]
    [InlineData("table VALUES")]
    [InlineData("USING of a program")]
    [InlineData("USING of a function")]
    public void TheCostOfAList_GrowsWithItsLength(string list)
    {
        Allocated(Source(list, 10));   // what a first compilation sets up once is no cost of a list
        long none = Allocated(Source(list, 10)), few = Allocated(Source(list, 750)) - none, many = Allocated(Source(list, 6_000)) - none;
        Assert.True(many < 12 * few, $"{list}: 750 members cost {few:N0} bytes and 6,000 cost {many:N0}");
    }

    private static string Nest(string open, string inner, string close, int n) => List(open, n) + inner + "\n" + List(close, n);

    /// <summary>A compilation group in which <paramref name="n"/> definitions, entries or clauses belong together, or in which <paramref name="n"/> constructs are nested.</summary>
    private static string Group(string shape, int n) => shape switch
    {
        "alternate record keys" => WithFile($"ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY K0 {Each(n, i => $"ALTERNATE RECORD KEY K{i + 1} DUPLICATES")}",
            $"FD F.\n01 REC.\n{Each(n + 1, i => $"   05 K{i} PIC X(4).")}", "", "OPEN OUTPUT F. CLOSE F."),
        "RENAMES of many parts" => Program($"01 RG.\n{Each(n + 1, i => $"   05 P{i} PIC X.")}{Each(n, i => $"   66 N{i} RENAMES P{i} THRU P{i + 1}.")}", "MOVE \"A\" TO P0."),
        "report entries" => WithFile("", "FD F REPORT IS RR.", $"REPORT SECTION.\nRD RR.\n01 DTL TYPE DETAIL.\n{Each(n, i => $"   02 LINE PLUS 1.\n      03 S{i} COLUMN 1 PIC 9(3) SOURCE I.")}",
            "OPEN OUTPUT F. INITIATE RR. GENERATE DTL. TERMINATE RR. CLOSE F."),
        "report items of one line" => WithFile("", "FD F REPORT IS RR.", $"REPORT SECTION.\nRD RR.\n01 DTL TYPE DETAIL LINE PLUS 1.\n{Each(n, i => $"   03 COLUMN {2 * i + 1} PIC 9 SOURCE I.")}",
            "OPEN OUTPUT F. INITIATE RR. GENERATE DTL. TERMINATE RR. CLOSE F."),
        "a parenthesis after a name" => Program("01 TB.\n   05 T PIC 9 OCCURS 9 VALUE 1.", $"COMPUTE R = FUNCTION MAX ({List("T (1) T (I + 1)", n)})."),
        "WHEN of two subjects" => Program("", $"EVALUATE I ALSO TRUE {Each(n, i => $"WHEN {i + 2} ALSO R = {i} DISPLAY \"X\"")} END-EVALUATE."),
        "conditions" => Program("", $"IF I = 1 {Each(n, i => $"AND R < {i + 1}")} DISPLAY \"X\"."),
        "one name in many groups" => Program(Each(n, i => $"01 G{i}.\n   05 V PIC 9."), Each(n, i => $"MOVE 1 TO V OF G{i}.")),
        "members of a bit group" => Program($"01 BG GROUP-USAGE BIT.\n{Each(n, i => $"   05 B{i} PIC 1(3).")}", "MOVE B\"1\" TO B0."),
        "keys of a table" => Program($"01 TK.\n   05 E OCCURS 5 ASCENDING KEY {Each(n, i => $"K{i}")} INDEXED BY IX.\n{Each(n, i => $"      10 K{i} PIC 9.")}",
            $"SEARCH ALL E WHEN K0 (IX) = 1 {Each(n - 1, i => $"AND K{i + 1} (IX) = 1")} CONTINUE END-SEARCH."),
        "programs in one program" => Contained(n, nested: false),
        "programs in programs" => Contained(n, nested: true),
        "a line of classes" => string.Concat(Enumerable.Range(0, n).Select(i => $"""
            IDENTIFICATION DIVISION.
            CLASS-ID. K{i} INHERITS {(i == 0 ? "BASE" : $"K{i - 1}")}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY. CLASS {(i == 0 ? "BASE" : $"K{i - 1}")}.
            END CLASS K{i}.

            """)),
        "nested subscripts" => Program("01 TB.\n   05 T PIC 9 OCCURS 9 VALUE 1.", $"MOVE {Nest("T (", "1", ")", n)} TO R."),
        "nested subscripts with checking" => Checked("nested subscripts", n),
        "nested functions with checking" => Checked("nested functions", n),
        "nested reference modifiers" => Program("", $"MOVE {Nest("W (FUNCTION LENGTH (", "S", ") : 1)", n)} TO S."),
        "nested functions" => Program("", $"COMPUTE R = {Nest("FUNCTION MAX (1", "I", ")", n)}."),
        "nested functions of constants" => Program("", $"COMPUTE R = {Nest("FUNCTION MOD (7 +", "2", "5)", n)}."),
        "nested parentheses" => Program("", $"COMPUTE R = {Nest("(1 +", "I", ")", n)}."),
        "nested conditions" => Program("", $"IF {Nest("(I = 1 AND", "R = 0", ")", n)} DISPLAY \"X\"."),
        "GLOBAL names of nested programs" => Contained(n, nested: true, i => $"DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 GL{i} PIC 9(3) GLOBAL VALUE 1.\n", i => $"    ADD 1 TO GL{i} GL{i / 2}.\n"),
        "nested varying PERFORMs" => Program("", $"{List("PERFORM VARYING I FROM 1 BY 1 UNTIL I > 1", n)}CONTINUE\n{List("END-PERFORM", n)}."),
        "nested inline invocations" => InstanceMethod + UsingTheClass($"MOVE {Nest("O :: \"M0\" (", "X", ")", n)} TO X."),
        "a line of interfaces" => string.Concat(Enumerable.Range(0, n).Select(i => $"""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. I{i}{(i == 0 ? "" : $" INHERITS I{i - 1}")}.
            {(i == 0 ? "" : $"ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY. INTERFACE I{i - 1}.")}
            PROCEDURE DIVISION.
            METHOD-ID. M{i}.
            PROCEDURE DIVISION.
            END METHOD M{i}.
            END INTERFACE I{i}.

            """)) + Class($" INTERFACE I{n - 1}", $" IMPLEMENTS I{n - 1}.", Each(n, i => $"METHOD-ID. M{i}.\nPROCEDURE DIVISION.\nP-1.\n    CONTINUE.\nEND METHOD M{i}.")) + UsingTheClass("INVOKE O \"M0\"."),
        "TURN directives over PERFORMs" => Program("", Each(n, i => $">>TURN EC-SIZE-OVERFLOW CHECKING O{(i % 2 == 0 ? "N" : "FF")}\nPERFORM 2 TIMES\nADD 1 TO R\nEND-PERFORM") + "."),
        "SOURCE FORMAT directives" => Program("", Each(n, _ => ">>SOURCE FORMAT FREE\nADD 1 TO R.")),
        "REPLACE statements" => Program("", Each(n, _ => "REPLACE ==RR== BY ==R==.\nADD 1 TO RR.\nREPLACE OFF.")),
        "REPLACE ALSO" => Program("", Each(n, i => $"REPLACE ALSO ==RR{i}== BY ==R==.\nADD 1 TO RR{i}.")),
        "redefinitions of one record" => Program($"01 RB PIC X(20) VALUE \"a\".\n{Each(n, i => $"01 RR{i} REDEFINES RB.\n   05 RA{i} PIC 9(4).")}", Each(n, i => $"MOVE 1 TO RA{i}.")),
        "symbolic characters" => $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. LONGLIST.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES. SYMBOLIC CHARACTERS {Each(n, i => $"SC{i}")} ARE {Each(n, i => $"{i % 200 + 1}")}.
            PROCEDURE DIVISION.
            MAIN-P.
                STOP RUN.

            """,
        "files of one DELETE FILE" => Files(n, i => $"SELECT F{i} ASSIGN TO \"longlist{i}\".", $"DELETE FILE {Each(n, i => $"F{i}")}."),
        "record keys of many files" => Files(n, i => $"SELECT F{i} ASSIGN TO \"longlist{i}\" ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY K{i}.", Each(n, i => $"START F{i} KEY > K{i}. DELETE F{i}.")),
        "literals continued over many lines" => FixedForm("PIC X(9)", "\"w\" TO CC", Each(20, _ => "           MOVE \"" + new string('y', 55) + "\n" + Each(n, _ => "      -    \"" + new string('z', 60)) + "      -    \"w\" TO CC")),
        "a word continued over many lines" => FixedForm("PIC 9", "1 TO C", Each(n, _ => "      -    C CC CC C") + "      -    C."),
        _ => throw new ArgumentOutOfRangeException(nameof(shape), shape, "no such shape"),
    };

    private static string Checked(string shape, int n) => ">>TURN EC-ALL CHECKING ON\n" + Group(shape, n);

    private static string WithFile(string clauses, string file, string report, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LONGLIST.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
            SELECT F ASSIGN TO "longlist.dat" {clauses}.
        DATA DIVISION.
        FILE SECTION.
        {file}
        WORKING-STORAGE SECTION.
        01 I PIC S9(4) VALUE 1.
        {report}
        PROCEDURE DIVISION.
        MAIN-P.
            {procedure}
            STOP RUN.

        """;

    private const string InstanceMethod = """
        IDENTIFICATION DIVISION.
        CLASS-ID. C1 INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS BASE.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. M0.
        DATA DIVISION.
        LINKAGE SECTION.
        01 A PIC 9(5).
        01 B PIC 9(5).
        PROCEDURE DIVISION USING A RETURNING B.
        P-1.
            COMPUTE B = A + 1.
        END METHOD M0.
        END OBJECT.
        END CLASS C1.

        """;

    private static string Class(string repository, string implements, string methods) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. C1 INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS BASE{repository}.
        OBJECT.{implements}
        PROCEDURE DIVISION.
        {methods}
        END OBJECT.
        END CLASS C1.

        """;

    private static string UsingTheClass(string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LONGLIST.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY. CLASS C1.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 X PIC 9(5) VALUE 1.
        01 O OBJECT REFERENCE C1.
        PROCEDURE DIVISION.
        MAIN-P.
            INVOKE C1 "NEW" RETURNING O.
            {procedure}
            STOP RUN.

        """;

    private static string Files(int n, Func<int, string> select, string procedure) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LONGLIST.
        ENVIRONMENT DIVISION.
        INPUT-OUTPUT SECTION.
        FILE-CONTROL.
        {Each(n, select)}
        DATA DIVISION.
        FILE SECTION.
        {Each(n, i => $"FD F{i}.\n01 REC{i}.\n   05 K{i} PIC X(4).")}
        PROCEDURE DIVISION.
        MAIN-P.
            {procedure}
            STOP RUN.

        """;

    private const string FixedFormat = ">>SOURCE FORMAT FIXED";

    /// <summary>A program in fixed form whose one MOVE begins with <paramref name="start"/> and goes on in <paramref name="continued"/>.</summary>
    private static string FixedForm(string picture, string start, string continued) => $"""
        {FixedFormat}
               IDENTIFICATION DIVISION.
               PROGRAM-ID. LONGLIST.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 CC {picture}.
               PROCEDURE DIVISION.
               MAIN-P.
                   MOVE {start}
        {continued}
                   STOP RUN.

        """;

    private static string Contained(int n, bool nested, Func<int, string>? data = null, Func<int, string>? statements = null)
    {
        string Opening(int i) => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. N{i}.\n{data?.Invoke(i)}PROCEDURE DIVISION.\nP-1.\n    DISPLAY \"N\".\n{statements?.Invoke(i)}{(nested && i + 1 < n ? $"    CALL \"N{i + 1}\".\n" : "")}    GOBACK.\n";
        string Closing(int i) => $"END PROGRAM N{i}.\n";
        return Program("", "CALL \"N0\".")
            + (nested ? Each(n, Opening) + Each(n, i => Closing(n - 1 - i)) : Each(n, i => Opening(i) + Closing(i)))
            + "END PROGRAM LONGLIST.\n";
    }

    /// <summary>What belongs together in a description or a compilation group, and what is nested, has no limit of number either below the limits of <see cref="SourceLimits"/>: a table built again for
    /// each question, a walk back over the entries before one, or an operand read again at each level round it is a square. Eight times the size allocates at most sixteen times the bytes (the text of a
    /// nest is indented); the square makes it 40 and more.</summary>
    [Theory]
    [InlineData("alternate record keys", 100)]
    [InlineData("RENAMES of many parts", 200)]
    [InlineData("report entries", 200)]
    [InlineData("report items of one line", 50)]
    [InlineData("a parenthesis after a name", 400)]
    [InlineData("WHEN of two subjects", 200)]
    [InlineData("conditions", 400)]
    [InlineData("one name in many groups", 200)]
    [InlineData("members of a bit group", 200)]
    [InlineData("keys of a table", 100)]
    [InlineData("programs in one program", 50)]
    [InlineData("programs in programs", 8)]
    [InlineData("a line of classes", 20)]
    [InlineData("nested subscripts", 50)]
    [InlineData("nested subscripts with checking", 50)]
    [InlineData("nested functions with checking", 50)]
    [InlineData("nested reference modifiers", 25)]
    [InlineData("nested functions", 50)]
    [InlineData("nested functions of constants", 50)]
    [InlineData("nested parentheses", 100)]
    [InlineData("nested conditions", 50)]
    [InlineData("GLOBAL names of nested programs", 10)]
    [InlineData("nested varying PERFORMs", 10)]
    [InlineData("nested inline invocations", 25)]
    [InlineData("a line of interfaces", 10)]
    [InlineData("TURN directives over PERFORMs", 100)]
    [InlineData("SOURCE FORMAT directives", 200)]
    [InlineData("REPLACE statements", 100)]
    [InlineData("REPLACE ALSO", 50)]
    [InlineData("redefinitions of one record", 100)]
    [InlineData("symbolic characters", 200)]
    [InlineData("files of one DELETE FILE", 20)]
    [InlineData("record keys of many files", 20)]
    [InlineData("literals continued over many lines", 15)]
    [InlineData("a word continued over many lines", 100)]
    public void TheCostOfAGroupOrANest_GrowsWithItsSize(string shape, int size)
    {
        Allocated(Group(shape, 2));
        long none = Allocated(Group(shape, 2)), few = Allocated(Group(shape, size)) - none, many = Allocated(Group(shape, 8 * size)) - none;
        Assert.True(many < 16 * few, $"{shape}: {size} cost {few:N0} bytes and {8 * size} cost {many:N0}");
    }

    /// <summary>The text of an expression holds the text of its operands, which the C# printer therefore joins once, at the statement, and not again at each level.</summary>
    [Theory]
    [InlineData("nested functions", 100)]
    [InlineData("nested parentheses", 100)]
    [InlineData("nested subscripts with checking", 50)]
    public void ANestedExpression_IsPrintedOnce(string shape, int size)
    {
        Printed(size);
        long few = Printed(size), many = Printed(8 * size);
        Assert.True(many < 16 * few, $"{shape}: {size} cost {few:N0} bytes and {8 * size} cost {many:N0}");

        long Printed(int n)
        {
            EmitModule? module = null;
            Compile(Group(shape, n), new SrmBackend { Lowered = lowered => module = lowered });
            return DeepStack.Run(() =>
            {
                long before = GC.GetAllocatedBytesForCurrentThread();
                CSharpPrinter.Print(module!);
                return GC.GetAllocatedBytesForCurrentThread() - before;
            });
        }
    }

    /// <summary>The C# compiler looks a type name up through every class round it, so the class of a contained program stands beside its container's and a nest is no deeper in C# than one program is.</summary>
    [Fact]
    public void TheClassOfAContainedProgram_StandsBesideItsContainers()
    {
        const int n = 30;
        EmitModule? module = null;
        Compile(Group("GLOBAL names of nested programs", n), new SrmBackend { Lowered = lowered => module = lowered });
        Assert.Equal(Enumerable.Range(0, n).Select(i => $"_PRG_N{i}"), module!.Declaration.Types.Select(t => t.Name).Where(name => name.StartsWith("_PRG_N", StringComparison.Ordinal)));
    }

    /// <summary>The operands of a STRING, UNSTRING or INSPECT statement are identified before it begins (§2023:14.9.22.4 GR6 says so of INSPECT), so each takes local variables of one method. A
    /// statement within the limit compiles, whatever its operands are; one past it is refused where the limit is passed, and is no failure of the back end.</summary>
    [Theory]
    [InlineData("STRING {0} DELIMITED BY SIZE INTO W.", "TB (I) (R:2)", 4)]
    [InlineData("STRING {0} DELIMITED BY SIZE INTO W.", "S", 1)]
    [InlineData("UNSTRING W DELIMITED BY \",\" INTO {0}.", "TB (I) (R:2)", 4)]
    [InlineData("UNSTRING W DELIMITED BY \",\" INTO {0}.", "TB (I) DELIMITER IN S COUNT IN R", 4)]
    [InlineData("INSPECT W REPLACING {0}.", "ALL TB (I) (1:1) BY S", 5)]
    [InlineData("INSPECT W TALLYING {0}.", "R FOR ALL TB (I)", 3)]
    public void TheOperandsOfOneStatement_AreRefusedPastTheLimit_AndCompileBelowIt(string statement, string operand, int names)
    {
        int most = SourceLimits.IdentifiedOperands / names;
        string Text(int n) => ">>TURN EC-ALL CHECKING ON\n" + Program("01 TT.\n   05 TB PIC X(4) OCCURS 9 VALUE \"A\".", string.Format(CultureInfo.InvariantCulture, statement, List(operand, n)));
        Compile(Text(most), new RoslynBackend());
        Compile(Text(most), new SrmBackend());
        File.WriteAllText(Path.Combine(TempDir, "past.cob"), Text(most + 1));
        var past = CompilerDriver.Compile(new CompilerDriver.Options(Path.Combine(TempDir, "past.cob"), EditionInfo.Of(2023), Path.Combine(TempDir, "past.dll"), SourceFormat: InitialReferenceFormat.Free), new SrmBackend());
        Assert.Equal("COBOL9743", Assert.Single(past.Diagnostics.Errors()).Code);
    }

    /// <summary>The C# compiler takes time that grows with the square of the cases of one switch, so every switch of the tree is within its bound and none loses a case.</summary>
    [Theory]
    [InlineData("GO TO")]
    [InlineData("table VALUES")]
    public void ASwitchOfManyCases_IsDivided(string list)
    {
        const int n = 6_000;
        EmitModule? module = null;
        Compile(Source(list, n), new SrmBackend { Lowered = lowered => module = lowered });
        var switches = EmitWalk.Find<Switch>(module!.Declaration);
        var expressions = EmitWalk.Find<SwitchExpr>(module.Declaration);
        Assert.All(switches, s => Assert.InRange(LongSwitch.Cases(s), 0, LongSwitch.Labels));
        Assert.All(expressions, s => Assert.InRange(s.Arms.Length, 0, LongSwitch.Arms));
        int[] cases = list == "GO TO" ? [.. switches.SelectMany(s => s.Sections).SelectMany(section => section.Values)]
            : [.. expressions.SelectMany(s => s.Arms).Select(arm => (int)((ConstantPattern)arm.Pattern).Value.Value!)];
        Assert.All(Enumerable.Range(list == "GO TO" ? 1 : 0, n - 1), value => Assert.Contains(value, cases.ToHashSet()));
    }

    /// <summary>The C# compiler takes time that grows with the square of the lambdas of one method, and an argument passed by reference has two.</summary>
    [Fact]
    public void TheLambdasOfALongArgumentList_StandInSeveralMethods()
    {
        EmitModule? module = null;
        Compile(Source("CALL", 4_000), new SrmBackend { Lowered = lowered => module = lowered });
        var lambdas = EmitWalk.Find<MethodDecl>(module!.Declaration).Select(method => EmitWalk.Find<Lambda>(method.Body).Count).ToList();
        Assert.True(lambdas.Sum() >= 8_000, $"{lambdas.Sum()} lambdas: the test shows nothing");
        Assert.InRange(lambdas.Max(), 1, 500);
    }

    public static TheoryData<string> BackEnds() => new("csharp", "srm", "cecil");

    private static CodeGenBackend BackEnd(string name) => name switch { "srm" => new SrmBackend(), "cecil" => new CecilBackend(), _ => new RoslynBackend() };

    /// <summary>GO TO … DEPENDING ON transfers to the procedure-name in the position the item holds, and nowhere for a value outside the list (§2023:14.9.17.4 GR2). The positions asked for stand on both
    /// sides of the places the switch is divided at.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public void EveryPositionOfALongGoTo_IsReached(string backEnd)
    {
        const int n = 1_500;
        int[] positions = [0, 1, 2, 511, 512, 513, 1_023, 1_024, 1_025, 1_499, 1_500, 1_501];
        string source = Program($"01 P PIC 9(5).\n01 Z PIC 9(5).\n01 A.\n   05 AE PIC 9(5) OCCURS {positions.Length} VALUES {string.Join(' ', positions)} FROM (1).\n01 X PIC 99.", $"""
                PERFORM ASK THRU ASK-END VARYING X FROM 1 BY 1 UNTIL X > {positions.Length}.
                STOP RUN.
            ASK.
                MOVE AE (X) TO P.
                MOVE 0 TO Z.
                GO TO {Each(n, i => $"Q{i % 7}")} DEPENDING ON P.
                DISPLAY P " NONE".
                GO TO ASK-END.
            {string.Concat(Enumerable.Range(0, 7).Select(q => $"Q{q}.\n    DISPLAY P \" Q{q}\".\n    GO TO ASK-END.\n"))}
            ASK-END.
                EXIT.
            LAST-P.
            """);
        var result = Compile(source, BackEnd(backEnd));
        string expected = string.Join('\n', positions.Select(p => $"{p:D5} {(p is 0 or > n ? "NONE" : "Q" + (p - 1) % 7)}"));
        var run = RunAssembly(result.OutputDll);
        Assert.Equal((true, expected, ""), (run.ok, run.stdout.ReplaceLineEndings("\n"), run.detail));
    }

    /// <summary>The n-th occurrence of a table takes the n-th literal of its VALUES (§2023:13.18.63.4 GR9), on both sides of the places its switch is divided at.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public void EveryOccurrenceOfALongTableValue_HasItsLiteral(string backEnd)
    {
        const int n = 700;
        string source = Program($"01 TV.\n   05 TE PIC 9(5) OCCURS {n + 3} VALUES {Each(n, i => (7 * i).ToString(CultureInfo.InvariantCulture))} FROM (1) 99999 FROM ({n + 1}) TO ({n + 3}).\n01 X PIC 9(5).", $"""
                PERFORM VARYING X FROM 1 BY 1 UNTIL X > {n}
                    IF TE (X) NOT = 7 * (X - 1) DISPLAY X " HOLDS " TE (X) END-IF
                END-PERFORM.
                DISPLAY TE (1) " " TE ({n}) " " TE ({n + 1}) " " TE ({n + 3}).
            """);
        var result = Compile(source, BackEnd(backEnd));
        Assert.Equal((true, $"00000 {7 * (n - 1):D5} 99999 99999", ""), RunAssembly(result.OutputDll));
    }

    /// <summary>A list longer than one block of arguments passes each argument at its place: by reference the called program stores into the item, an occurrence identified at the start of the CALL
    /// (§2023:14.9.4.4 GR3 a), and by content or value it stores into a copy (§2023:14.9.4.4 GR8, GR9).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public void ALongArgumentList_PassesEachArgumentAtItsPlace(string backEnd)
    {
        const int n = 70;
        string Mode(int i) => (i % 3) switch { 0 => "BY REFERENCE", 1 => "BY CONTENT", _ => "BY REFERENCE" };
        string Argument(int i) => (i % 3) switch { 0 => $"V{i}", 1 => $"V{i}", _ => "T (J)" };
        string source = Program($"01 J PIC 99 VALUE 5.\n01 TB.\n   05 T PIC 9(4) OCCURS 9 VALUE 0.\n{Each(n, i => $"01 V{i} PIC 9(4) VALUE {i}.")}", $"""
                CALL "CALLED" USING {Each(n, i => $"{Mode(i)} {Argument(i)}")} BY REFERENCE J.
                DISPLAY J " " T (5) " " T (6).
            {Each(n, i => $"    IF V{i} NOT = {(i % 3 == 0 ? 1000 + i : i)} DISPLAY \"V{i} \" V{i} END-IF.")}
            """)
            + "END PROGRAM LONGLIST.\n" + $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CALLED.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 E PIC 9(4).
            LINKAGE SECTION.
            {Each(n, i => $"01 A{i} PIC 9(4).")}
            01 K PIC 99.
            PROCEDURE DIVISION USING {Each(n, i => $"A{i}")} K.
            P-1.
                MOVE 6 TO K.
            {Each(n, i => i % 3 == 2 ? "    ADD 1 TO A" + i + "." : $"    IF A{i} NOT = {i} DISPLAY \"A{i} \" A{i} END-IF.\n    ADD 1000 TO A{i}.")}
                GOBACK.
            END PROGRAM CALLED.

            """;
        var result = Compile(source, BackEnd(backEnd));
        // every third argument is the one occurrence T (5), to which the called program adds 1 each time; J is 6 afterwards
        Assert.Equal((true, $"06 {Enumerable.Range(0, n).Count(i => i % 3 == 2):D4} 0000", ""), RunAssembly(result.OutputDll));
    }

    /// <summary>A counter in the inspected group is seen by the operands after it (docs/conformance D-INS1), however many there are. G begins as <c>000A0B</c>, so C takes 4 zeros and is 04; the
    /// second operand finds that 4 and makes it 05, the third that 5, the fourth that 6 and the fifth that 7, which leaves 08.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public void ACounterInTheInspectedGroup_IsSeenByTheNextOperand(string backEnd)
    {
        var result = Compile(Program("", "INSPECT G TALLYING C FOR ALL \"0\" C FOR ALL \"4\" C FOR ALL \"5\" C FOR ALL \"6\" C FOR ALL \"7\". DISPLAY C."), BackEnd(backEnd));
        Assert.Equal((true, "08", ""), RunAssembly(result.OutputDll));
    }
}
