// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A STATEMENT THAT TREATS A PART OF A LONG ITEM COSTS THE PART. A loop that builds or reads a text part by part is an ordinary program, and it is quadratic when each execution copies
/// the item. A slice is "a subset of the data item" (ISO §2023:8.4.3.3.4 GR5), a STRING changes only the positions it writes (§2023:14.9.43.4 GR7) and a formal parameter occupies
/// "the same storage area as the argument" (§2023:14.2.3 GR8), so no rule makes such a statement touch the rest. A statement whose result the first characters decide, a MOVE to a short
/// receiver or a comparison, needs no more of <c>X(P:)</c> or of the item. Nor does an activation read an argument it
/// passes by reference.
/// <para>What is counted is the bytes one more execution of the statement allocates, at an item of <see cref="Short"/> positions and at one of eight times as many: the two are the same,
/// whatever the form of the item. Bytes are counted, not time, so the guard answers the same on a busy machine. Every cell is a program of its own, whose storage no other cell's
/// statements decide.</para>
/// </summary>
public sealed class PartwiseItemCostTests
{
    private const int Short = 4_000, Long = 8 * Short, Few = 20, Many = 420;

    /// <summary>What one execution may allocate more at the long item than at the short one: a few bytes of digits, never a copy, which is 28,000 characters longer.</summary>
    private const long Tolerance = 200;

    private const string SliceStore = "MOVE \"ab\" TO X(P:2)", StringAtPointer = "MOVE P TO Q STRING \"ab\" DELIMITED BY SIZE INTO X POINTER Q",
        SliceRead = "MOVE X(P:3) TO C3", Unstring = "MOVE P TO Q UNSTRING X DELIMITED BY \",\" INTO C3 POINTER Q", SliceArgument = "CALL \"SUBC\" USING X(P:3)",
        Addressed = "SET ADDRESS OF AT-X TO ADDRESS OF X(P:2) MOVE \"ab\" TO AT-X";

    /// <summary>The forms of X, each with the statements that touch a constant number of its positions. <c>@</c> is the length.</summary>
    private static readonly (string Form, string Data, string Linkage, string[] Statements)[] Cells =
    [
        ("alphanumeric", "01 X PIC X(@).", "", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument]),
        ("group with numbers", "01 X. 05 A PIC 9(5) VALUE 1. 05 B PIC S9(7) COMP-3 VALUE 2. 05 C PIC S9(9) COMP VALUE 3. 05 T PIC X(@).", "",
            [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, "ADD 1 TO A " + SliceStore]),
        ("external group with a number", "01 X EXTERNAL. 05 A PIC 9(5). 05 T PIC X(@).", "", [SliceStore, StringAtPointer, SliceRead, Unstring]),
        ("RENAMES THRU", "01 R. 05 A PIC X(9). 05 T PIC X(@). 05 B PIC 9(5) VALUE 1. 66 X RENAMES A THRU B.", "", [SliceStore, SliceRead, Unstring, SliceArgument]),
        ("occurs-depending group", "01 N PIC 9(5) VALUE @. 01 X. 05 A PIC 9(5) VALUE 1. 05 T PIC X OCCURS 1 TO @ DEPENDING ON N.", "", [SliceStore, SliceRead, Unstring]),
        ("dynamic length", "01 X PIC X DYNAMIC LENGTH.", "",
            [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, "MOVE FUNCTION LENGTH(X) TO Q", "SET SIZE OF X TO @ - 1 SET SIZE OF X TO @"]),
        ("dynamic length with a LIMIT", "01 X PIC X DYNAMIC LENGTH LIMIT @.", "",
            [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, "MOVE FUNCTION LENGTH(X) TO Q", "SET SIZE OF X TO @ - 1 SET SIZE OF X TO @"]),
        ("national dynamic length", "01 X PIC N DYNAMIC LENGTH LIMIT @.", "",
            ["MOVE N\"ab\" TO X(P:2)", "MOVE P TO Q STRING N\"ab\" DELIMITED BY SIZE INTO X POINTER Q", "MOVE X(P:3) TO N3", "MOVE FUNCTION LENGTH(X) TO Q"]),
        ("national", "01 X PIC N(@).", "", ["MOVE N\"ab\" TO X(P:2)", "MOVE P TO Q STRING N\"ab\" DELIMITED BY SIZE INTO X POINTER Q", "MOVE X(P:3) TO N3"]),
        ("bit", "01 X PIC 1(@) USAGE BIT.", "", ["MOVE B\"10\" TO X(P:2)", "MOVE X(P:3) TO B3"]),
        ("formal of fixed length", "01 W PIC X(@).", "01 X PIC X(@). 01 AT-X PIC X(2) BASED.", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, Addressed]),
        ("formal of any length", "01 W PIC X(@).", "01 X PIC X ANY LENGTH. 01 AT-X PIC X(2) BASED.", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, Addressed]),
        ("formal of dynamic length", "01 W PIC X DYNAMIC LENGTH LIMIT @.", "01 X PIC X DYNAMIC LENGTH LIMIT @.",
            [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument, "SET SIZE OF X TO @ - 1 SET SIZE OF X TO @"]),
        (ReturningItem + "alphanumeric", "01 W PIC X(@).", "01 X PIC X(@).", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument]),
        (ReturningItem + "national", "01 W PIC N(@).", "01 X PIC N(@).", ["MOVE N\"ab\" TO X(P:2)", "MOVE X(P:3) TO N3"]),
        (ReturningItem + "bit", "01 W PIC 1(@) USAGE BIT.", "01 X PIC 1(@) USAGE BIT.", ["MOVE B\"10\" TO X(P:2)", "MOVE X(P:3) TO B3"]),
        (ReturningItem + "group with a number", "01 W. 05 A PIC S9(7) COMP-3. 05 T PIC X(@).", "01 X. 05 A PIC S9(7) COMP-3 VALUE 2. 05 T PIC X(@).", [SliceStore, SliceRead]),
        (ReturningItem + "dynamic length", "01 W PIC X DYNAMIC LENGTH LIMIT @.", "01 X PIC X DYNAMIC LENGTH LIMIT @.",
            [SliceStore, StringAtPointer, SliceRead, Unstring, "SET SIZE OF X TO @ - 1 SET SIZE OF X TO @"]),
    ];

    /// <summary>The statements that need the first characters of the rest of an item, X(P:), or of the item, or only its length: they examine the characters where they stand, and an
    /// INSPECT that changes some of them stores those.</summary>
    private static readonly string[] Examinations =
    [
        "MOVE X(P:) TO C3", "MOVE X(P:) TO C3 C4", "MOVE X(P:) TO X(1:3) C4", "MOVE X(P:) TO E4", "MOVE X(P:) TO D4", "IF X(P:) = \"qq\" ADD 1 TO Q END-IF", "IF X(P:) = SPACES ADD 1 TO Q END-IF",
        "EVALUATE X(P:) WHEN \"q\" CONTINUE WHEN \"r\" THRU \"s\" ADD 1 TO Q END-EVALUATE", "IF X(P:) IS NUMERIC ADD 1 TO Q END-IF", "STRING X(P:) DELIMITED BY \",\" INTO C3",
        "UNSTRING X(P:) DELIMITED BY \",\" INTO C3 C4", "INSPECT X(P:) TALLYING Q FOR CHARACTERS BEFORE \",\"", "MOVE FUNCTION LENGTH(X(P:)) TO Q",
        "INSPECT X(P:) REPLACING FIRST \"b\" BY \"z\"", "INSPECT X(P:) REPLACING CHARACTERS BY \"*\" BEFORE \",\"", "INSPECT X(P:) CONVERTING \"ab\" TO \"xy\" BEFORE \",\"",
        "INSPECT X(P:) TALLYING Q FOR CHARACTERS BEFORE \",\" REPLACING LEADING \"a\" BY \"z\"", "INSPECT X(P:) REPLACING ALL \"q\" BY \"r\"",
        "MOVE X TO C3", "MOVE X TO C3 C4", "IF X = \"qq\" ADD 1 TO Q END-IF", "EVALUATE X WHEN \"q\" CONTINUE WHEN \"r\" THRU \"s\" ADD 1 TO Q END-EVALUATE",
        "STRING X DELIMITED BY \",\" INTO C3", "UNSTRING X DELIMITED BY \",\" INTO C3 C4", "INSPECT X TALLYING Q FOR CHARACTERS BEFORE \",\"",
    ];

    private static readonly string[] NationalExaminations = [.. Examinations.Where(static s => !s.Contains("NUMERIC", StringComparison.Ordinal) && !s.Contains("E4", StringComparison.Ordinal)
            && !s.Contains("ALL \"q\"", StringComparison.Ordinal))
        .Select(static s => System.Text.RegularExpressions.Regex.Replace(s, "\"[^\"]*\"", "N$0").Replace("C3", "N3", StringComparison.Ordinal).Replace("C4", "N4", StringComparison.Ordinal))];

    /// <summary>The forms of an item that <see cref="Examinations"/> examine: a string, a view of an area (a part of the item is stored too), a group, a formal parameter.</summary>
    private static readonly (string Form, string Data, string Linkage, string[] Statements)[] ExaminedCells =
    [
        ("alphanumeric", "01 X PIC X(@).", "", Examinations),
        ("alphanumeric in an area", "01 X PIC X(@).", "", [.. Examinations.Select(static s => "MOVE \"b\" TO X(P + 1:1) " + s)]),
        ("redefined", "01 X PIC X(@). 01 RX REDEFINES X. 05 A PIC X(9). 05 B PIC S9(5) COMP-3.", "", Examinations),
        ("group with numbers", "01 X. 05 A PIC 9(5) VALUE 1. 05 B PIC S9(7) COMP-3 VALUE 2. 05 C PIC S9(9) COMP VALUE 3. 05 T PIC X(@).", "", [.. Examinations.Where(static s => s.Contains("X(P:)", StringComparison.Ordinal) || s.StartsWith("UNSTRING", StringComparison.Ordinal))]),
        ("external", "01 X PIC X(@) EXTERNAL.", "", Examinations),
        ("occurs-depending group", "01 N PIC 9(5) VALUE @. 01 X. 05 A PIC 9(5) VALUE 1. 05 T PIC X OCCURS 1 TO @ DEPENDING ON N.", "", Examinations),
        ("occurs-depending group with numbers", "01 N PIC 9(5) VALUE @. 01 X. 05 A PIC 9(5) VALUE 1. 05 E OCCURS 1 TO @ DEPENDING ON N. 10 F PIC S9(3) COMP-3. 10 T PIC X(8).", "", Examinations),
        // an occurrence of a group is identified once and stands where it is (§2023:14.9.25.4 GR1, §2023:14.9.13.4 GR3)
        ("group in a table", "01 X. 05 E OCCURS 3. 10 F PIC S9(3) COMP-3. 10 T PIC X(@).", "",
            [.. new[] { "MOVE E(Q) TO C3 C4", "EVALUATE E(Q) WHEN \"q\" CONTINUE WHEN \"r\" THRU \"s\" ADD 1 TO D4 END-EVALUATE" }.Select(static s => "MOVE 2 TO Q MOVE E(Q)(1:2) TO C3 " + s)]),
        ("dynamic length", "01 X PIC X DYNAMIC LENGTH LIMIT @.", "", Examinations),
        ("national", "01 X PIC N(@).", "", NationalExaminations),
        ("national in an area", "01 X PIC N(@).", "", [.. NationalExaminations.Select(static s => "MOVE N\"b\" TO X(P + 1:1) " + s)]),
        ("formal of fixed length", "01 W PIC X(@).", "01 X PIC X(@).", Examinations),
        ("formal of any length", "01 W PIC X(@).", "01 X PIC X ANY LENGTH.", Examinations),
        ("formal of dynamic length", "01 W PIC X DYNAMIC LENGTH LIMIT @.", "01 X PIC X DYNAMIC LENGTH LIMIT @.", Examinations),
    ];

    /// <summary>The first words of a form whose X is the RETURNING item of the element that treats its parts, storage of that element's own until it returns.</summary>
    private const string ReturningItem = "RETURNING item, ";

    /// <summary>The arguments an activation passes by reference, each with its formal parameter and the store the activated element makes into a part of it: the activation costs the
    /// same whatever the length of the argument, and so does the element (§2023:14.2.3 GR8).</summary>
    private static readonly (string Form, string Data, string Argument, string Formal, string Store)[] Arguments =
    [
        ("alphanumeric", "01 X PIC X(@).", "X", "01 L PIC X(@).", "MOVE \"q\" TO L(3:1)"),
        ("national", "01 X PIC N(@).", "X", "01 L PIC N(@).", "MOVE N\"q\" TO L(3:1)"),
        ("bit", "01 X PIC 1(@) USAGE BIT.", "X", "01 L PIC 1(@) USAGE BIT.", "MOVE B\"0\" TO L(3:1)"),
        ("dynamic length", "01 X PIC X DYNAMIC LENGTH LIMIT @.", "X", "01 L PIC X DYNAMIC LENGTH LIMIT @.", "MOVE \"q\" TO L(3:1)"),
        ("dynamic length in a record", "01 G. 05 A PIC 9(5) VALUE 1. 05 X PIC X DYNAMIC LENGTH LIMIT @. 05 V PIC X(9).", "X", "01 L PIC X DYNAMIC LENGTH LIMIT @.", "MOVE \"q\" TO L(3:1)"),
        ("formal whose address is taken", "01 X PIC X(@).", "X", "01 L PIC X(@). 01 AT-L PIC X(2) BASED.", "SET ADDRESS OF AT-L TO ADDRESS OF L(3:2) MOVE \"qr\" TO AT-L"),
        ("group with a number", "01 X. 05 A PIC S9(7) COMP-3 VALUE 2. 05 T PIC X(@).", "X", "01 L. 05 A PIC S9(7) COMP-3. 05 T PIC X(@).", "MOVE \"q\" TO T OF L(3:1)"),
        ("leading positions of a group", "01 X. 05 A PIC S9(7) COMP-3 VALUE 2. 05 T PIC X(@). 05 V PIC X(9).", "X", "01 L. 05 A PIC S9(7) COMP-3. 05 T PIC X(@).", "MOVE \"q\" TO T OF L(3:1)"),
        ("part of a group", "01 X. 05 T PIC X(@). 05 V PIC X(9).", "X(FUNCTION MOD(I 5) + 3:@)", "01 L PIC X(@).", "MOVE \"q\" TO L(3:1)"),
    ];

    /// <summary>The ways of activating element <paramref name="n"/> with <paramref name="argument"/>, the element known when the program is compiled or found when it runs.</summary>
    private static string[] Activations(int n, string argument) =>
    [
        $"INVOKE LATE \"NEW\" RETURNING O INVOKE O \"M{n}\" USING {argument}",
        $"INVOKE LATE \"NEW\" RETURNING O SET U TO O INVOKE U \"M{n}\" USING {argument}",
        $"INVOKE LATE \"NEW\" RETURNING O SET U TO O MOVE \"M{n}\" TO NAME-OF INVOKE U NAME-OF USING {argument}",
        $"CALL \"SUB{n}\" USING {argument}",
        $"MOVE \"SUB{n}\" TO NAME-OF CALL NAME-OF USING {argument}",
        $"SET PP TO ADDRESS OF PROGRAM \"SUB{n}\" CALL PP USING {argument}",
        $"MOVE FUNCTION FUN{n}({argument}) TO C3",
        $"SET FP{n} TO ADDRESS OF FUNCTION FUN{n} MOVE FUNCTION FP{n}({argument}) TO C3",
    ];

    /// <summary>The cells of <see cref="Arguments"/>, one for each of <see cref="Activations"/>.</summary>
    private static readonly (string Form, string Data, string Linkage, string[] Statements)[] ActivationCells =
        [.. Arguments.Select(static (a, i) => (a.Form, a.Data + $" 01 FP{i} USAGE FUNCTION-POINTER TO FUN{i}.", "", Activations(i, a.Argument)))];

    private const string ActivationWork = "01 O USAGE OBJECT REFERENCE LATE. 01 U USAGE OBJECT REFERENCE. 01 NAME-OF PIC X(8). 01 PP USAGE PROGRAM-POINTER.";

    private static readonly string ActivationRepository = "CONFIGURATION SECTION.\nREPOSITORY.\n    CLASS BASE CLASS LATE"
        + string.Concat(Arguments.Select(static (_, i) => $"\n    FUNCTION FUN{i}")) + ".";

    /// <summary>The class and the functions the cells activate, which stand before the program.</summary>
    private static readonly string ActivatedClassAndFunctions =
        "IDENTIFICATION DIVISION.\nCLASS-ID. LATE INHERITS BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    CLASS BASE.\nIDENTIFICATION DIVISION.\nOBJECT.\nPROCEDURE DIVISION.\n"
        + string.Concat(Arguments.Select(static (a, i) =>
            $"IDENTIFICATION DIVISION.\nMETHOD-ID. M{i}.\nDATA DIVISION.\nLINKAGE SECTION.\n{a.Formal}\nPROCEDURE DIVISION USING L.\nM-P.\n    {a.Store}.\nEND METHOD M{i}.\n"))
        + "END OBJECT.\nEND CLASS LATE.\n"
        + string.Concat(Arguments.Select(static (a, i) =>
            $"IDENTIFICATION DIVISION.\nFUNCTION-ID. FUN{i}.\nDATA DIVISION.\nLINKAGE SECTION.\n{a.Formal}\n01 R PIC X(3).\nPROCEDURE DIVISION USING L RETURNING R.\nF-P.\n    MOVE \"xyz\" TO R.\nEND FUNCTION FUN{i}.\n"));

    /// <summary>The programs the cells call, which stand after the program.</summary>
    private static readonly string ActivatedPrograms = string.Concat(Arguments.Select(static (a, i) =>
        $"IDENTIFICATION DIVISION.\nPROGRAM-ID. SUB{i}.\nDATA DIVISION.\nLINKAGE SECTION.\n{a.Formal}\nPROCEDURE DIVISION USING L.\nS-P.\n    {a.Store}.\n    GOBACK.\nEND PROGRAM SUB{i}.\n"));

    /// <summary>The statement that fills <paramref name="item"/>, whose record is described by <paramref name="data"/>, to its whole length.</summary>
    private static string Fill(string item, string data)
    {
        bool Has(string text) => data.Contains(text, StringComparison.Ordinal);
        return Has("PIC N") ? $"MOVE ALL N\"ab,\" TO FN MOVE FN TO {item}"
            : Has("PIC 1") ? $"MOVE ALL B\"10\" TO {item}"
            : Has("DYNAMIC") ? $"MOVE ALL \"ab,\" TO FX MOVE FX TO {item}"
            : Has("05 T PIC X(") ? "MOVE ALL \"ab,\" TO T"
            : Has("05 T PIC X OCCURS") ? "MOVE ALL \"ab,\" TO X(6:)"
            : $"MOVE ALL \"ab,\" TO {item}";
    }

    /// <summary>The program of the <paramref name="cells"/> at one length: the cell to run and the number of executions are read from a file, and the item is filled once.</summary>
    private static string Source(string name, int length, (string Form, string Data, string Linkage, string[] Statements)[] cells, bool byContent = false, string work = "", string repository = "",
        string before = "", string after = "", bool methods = false)
    {
        var bodies = new StringBuilder();
        var calls = new StringBuilder();
        var programs = new StringBuilder();
        int cell = 0;
        foreach (var (form, data, linkage, statements) in cells)
            foreach (string statement in statements)
            {
                calls.Append(CultureInfo.InvariantCulture, $"    WHEN {++cell} CALL \"CELL{cell}\"\n");
                string all = "01 I PIC 9(9) COMP-5. 01 P PIC 9(9) COMP-5. 01 Q PIC 9(9) COMP-5. 01 C3 PIC X(3). 01 N3 PIC N(3). 01 B3 PIC 1(3). 01 C4 PIC X(4).\n01 N4 PIC N(4). 01 E4 PIC XBX(4). 01 D4 PIC 9(4). " + work;
                string loop = $"PERFORM VARYING I FROM 1 BY 1 UNTIL I > K\n      COMPUTE P = 100 + I * 9\n      {statement}\n    END-PERFORM.\n    GOBACK.";
                programs.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. CELL{cell}.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n");
                programs.Append(CultureInfo.InvariantCulture, $"01 FX PIC X(@). 01 FN PIC N(@).\n{data}\n");
                if (linkage.Length == 0) programs.Append(CultureInfo.InvariantCulture, $"{all}\nPROCEDURE DIVISION.\nCELL-P.\n    {Fill("X", data)}\n    {loop}\n");
                else
                {
                    bool returning = form.StartsWith(ReturningItem, StringComparison.Ordinal);
                    string passed = returning ? "RETURNING W" : byContent ? "USING BY CONTENT W" : "USING W", taken = returning ? "RETURNING X" : "USING X";
                    string fill = returning ? $"01 FX PIC X(@). 01 FN PIC N(@).\nLINKAGE SECTION.\n{linkage}" : $"LINKAGE SECTION.\n{linkage}", first = returning ? Fill("X", linkage) : "CONTINUE";
                    if (methods)
                    {
                        programs.Append(CultureInfo.InvariantCulture, $"01 O USAGE OBJECT REFERENCE BODIES.\nPROCEDURE DIVISION.\nCELL-P.\n    {(returning ? "CONTINUE" : Fill("W", data))}\n")
                            .Append(CultureInfo.InvariantCulture, $"    INVOKE BODIES \"NEW\" RETURNING O\n    INVOKE O \"SET-K\" USING K\n    INVOKE O \"BODY{cell}\" {passed}.\n    GOBACK.\n");
                        bodies.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nMETHOD-ID. BODY{cell}.\nDATA DIVISION.\nLOCAL-STORAGE SECTION.\n{all}\n{fill}\n")
                            .Append(CultureInfo.InvariantCulture, $"PROCEDURE DIVISION {taken}.\nBODY-P.\n    {first}\n    {loop}\nEND METHOD BODY{cell}.\n");
                    }
                    else
                        programs.Append(CultureInfo.InvariantCulture, $"PROCEDURE DIVISION.\nCELL-P.\n    {(returning ? "CONTINUE" : Fill("W", data))}\n    CALL \"BODY{cell}\" {passed}.\n    GOBACK.\n")
                            .Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. BODY{cell}.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{all}\n{fill}\n")
                            .Append(CultureInfo.InvariantCulture, $"PROCEDURE DIVISION {taken}.\nBODY-P.\n    {first}\n    {loop}\nEND PROGRAM BODY{cell}.\n");
                }
                programs.Append(CultureInfo.InvariantCulture, $"END PROGRAM CELL{cell}.\n");
            }
        if (methods)
        {
            repository = "CONFIGURATION SECTION.\nREPOSITORY.\n    CLASS BODIES.";
            before = "IDENTIFICATION DIVISION.\nCLASS-ID. BODIES INHERITS BASE.\nENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    CLASS BASE.\nIDENTIFICATION DIVISION.\nOBJECT.\n"
                + "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 K PIC 9(9) COMP-5.\nPROCEDURE DIVISION.\nIDENTIFICATION DIVISION.\nMETHOD-ID. SET-K.\nDATA DIVISION.\nLINKAGE SECTION.\n"
                + "01 N PIC 9(9) COMP-5.\nPROCEDURE DIVISION USING N.\nSET-P.\n    MOVE N TO K.\nEND METHOD SET-K.\n" + bodies + "END OBJECT.\nEND CLASS BODIES.\n";
        }
        return $"""
                   >>SOURCE FORMAT IS FREE
            {before}
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {name}.
            ENVIRONMENT DIVISION.
            {repository}
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "cell.dat" ORGANIZATION LINE SEQUENTIAL.
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 R. 05 CELL PIC 9(5). 05 EXECUTIONS PIC 9(5).
            WORKING-STORAGE SECTION.
            01 K PIC 9(9) COMP-5 GLOBAL.
            PROCEDURE DIVISION.
            MAIN-P.
                OPEN INPUT F READ F MOVE EXECUTIONS TO K
                EVALUATE CELL
            {calls}
                END-EVALUATE
                CLOSE F
                GOBACK.
            {programs}
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SUBC COMMON.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC X(3).
            PROCEDURE DIVISION USING L.
            SUB-P.
                MOVE "xyz" TO L.
                GOBACK.
            END PROGRAM SUBC.
            END PROGRAM {name}.
            {after}
            """.Replace("@", length.ToString(CultureInfo.InvariantCulture), StringComparison.Ordinal);
    }

    /// <summary>The host: each cell of each program, the bytes its additional executions allocate, one line a cell. A run before the measured ones makes what is made once.</summary>
    private static string Host(string[] programs, int cells) => $$"""
        using System;
        using System.IO;
        using System.Reflection;

        public static class PartwiseHost
        {
            public static int Main()
            {
                foreach (string name in new[] { {{string.Join(", ", programs.Select(static p => $"\"{p}\""))}} })
                {
                    var entry = Assembly.LoadFrom(Path.Combine(AppContext.BaseDirectory, name + ".dll")).EntryPoint!;
                    for (int cell = 1; cell <= {{cells}}; cell++)
                    {
                        Allocated(entry, cell, {{Few}});
                        long few = Allocated(entry, cell, {{Few}}), many = Allocated(entry, cell, {{Many}});
                        Console.WriteLine(name + " " + cell + " " + (many - few) / {{Many - Few}});
                    }
                }
                return 0;
            }

            private static long Allocated(MethodInfo entry, int cell, int times)
            {
                File.WriteAllText("cell.dat", cell.ToString("D5") + times.ToString("D5") + "\n");
                long before = GC.GetTotalAllocatedBytes(true);
                entry.Invoke(null, null);
                return GC.GetTotalAllocatedBytes(true) - before;
            }
        }
        """;

    /// <summary>A formal of the cells is the argument's storage area, or, <paramref name="byContent"/>, the record of an argument passed BY CONTENT (§2023:14.2.3 GR9), which is one
    /// copy for the activation.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void AStatementOnAPart_AllocatesTheSame_WhateverTheLengthOfTheItem(bool byContent) =>
        AllocatesTheSame(byContent ? "C" : "R", Cells, (name, length) => Source(name, length, Cells, byContent));

    /// <summary>The same of the formal and of the RETURNING item of a method (§2023:14.2.3 GR8 to GR10). A method calls no program of the program that invokes it, so the cells that call one
    /// are left out.</summary>
    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public void AStatementOnAPart_InAMethod_AllocatesTheSame_WhateverTheLengthOfTheItem(bool byContent) =>
        AllocatesTheSame(byContent ? "N" : "M", MethodCells, (name, length) => Source(name, length, MethodCells, byContent, methods: true));

    private static readonly (string Form, string Data, string Linkage, string[] Statements)[] MethodCells =
        [.. Cells.Where(static c => c.Linkage.Length > 0).Select(static c => c with { Statements = [.. c.Statements.Where(static s => s != SliceArgument)] })];

    [Fact]
    public void AStatementThatExaminesTheFirstCharacters_AllocatesTheSame_WhateverTheLengthOfTheItem() =>
        AllocatesTheSame("E", ExaminedCells, static (name, length) => Source(name, length, ExaminedCells));

    [Fact]
    public void AnActivation_AllocatesTheSame_WhateverTheLengthOfAnArgumentByReference() =>
        AllocatesTheSame("A", ActivationCells, static (name, length) =>
            Source(name, length, ActivationCells, work: ActivationWork, repository: ActivationRepository, before: ActivatedClassAndFunctions, after: ActivatedPrograms));

    private static void AllocatesTheSame(string suffix, (string Form, string Data, string Linkage, string[] Statements)[] cells, Func<string, int, string> source)
    {
        string[] programs = [$"PARTS{suffix}", $"PARTL{suffix}"];
        string[] names = [.. cells.SelectMany(static c => c.Statements.Select(s => $"{c.Form}: {s}"))];
        string dir = ScratchDirectory.Create("partcost");
        try
        {
            NonCobolElement.CompileCobol(dir, programs[0], source(programs[0], Short));
            NonCobolElement.CompileCobol(dir, programs[1], source(programs[1], Long));
            NonCobolElement.CompileCSharp(dir, "PARTHOST", Host(programs, names.Length), runtimeConfigOf: programs[0]);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "PARTHOST.dll"), dir);
            Assert.Equal((0, ""), (exit, stderr));
            long[] bytes = [.. stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(static l => long.Parse(l.Split(' ')[2], CultureInfo.InvariantCulture))];
            Assert.Equal(2 * names.Length, bytes.Length);
            string grown = string.Join("\n", names.Select((n, i) => (Name: n, Short: bytes[i], Long: bytes[names.Length + i])).Where(static c => c.Long - c.Short > Tolerance)
                .Select(static c => $"{c.Name}: {c.Short} bytes at {Short} positions, {c.Long} at {Long}"));
            Assert.True(grown.Length == 0, grown);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
