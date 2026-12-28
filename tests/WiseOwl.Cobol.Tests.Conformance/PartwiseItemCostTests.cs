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
/// "the same storage area as the argument" (§2023:14.2.3 GR8), so no rule makes such a statement touch the rest.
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
        SliceRead = "MOVE X(P:3) TO C3", Unstring = "MOVE P TO Q UNSTRING X DELIMITED BY \",\" INTO C3 POINTER Q", SliceArgument = "CALL \"SUBC\" USING X(P:3)";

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
        ("formal of fixed length", "01 W PIC X(@).", "01 X PIC X(@).", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument]),
        ("formal of any length", "01 W PIC X(@).", "01 X PIC X ANY LENGTH.", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument]),
        ("formal of dynamic length", "01 W PIC X DYNAMIC LENGTH LIMIT @.", "01 X PIC X DYNAMIC LENGTH LIMIT @.", [SliceStore, StringAtPointer, SliceRead, Unstring, SliceArgument]),
    ];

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

    /// <summary>The program of every cell at one length: the cell to run and the number of executions are read from a file, and the item is filled once.</summary>
    private static string Source(string name, int length, bool byContent)
    {
        var calls = new StringBuilder();
        var programs = new StringBuilder();
        int cell = 0;
        foreach (var (_, data, linkage, statements) in Cells)
            foreach (string statement in statements)
            {
                calls.Append(CultureInfo.InvariantCulture, $"    WHEN {++cell} CALL \"CELL{cell}\"\n");
                const string Work = "01 I PIC 9(9) COMP-5. 01 P PIC 9(9) COMP-5. 01 Q PIC 9(9) COMP-5. 01 C3 PIC X(3). 01 N3 PIC N(3). 01 B3 PIC 1(3).";
                string loop = $"PERFORM VARYING I FROM 1 BY 1 UNTIL I > K\n      COMPUTE P = 100 + I * 9\n      {statement}\n    END-PERFORM.\n    GOBACK.";
                programs.Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. CELL{cell}.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n");
                programs.Append(CultureInfo.InvariantCulture, $"01 FX PIC X(@). 01 FN PIC N(@).\n{data}\n");
                if (linkage.Length == 0) programs.Append(CultureInfo.InvariantCulture, $"{Work}\nPROCEDURE DIVISION.\nCELL-P.\n    {Fill("X", data)}\n    {loop}\n");
                else
                    programs.Append(CultureInfo.InvariantCulture, $"PROCEDURE DIVISION.\nCELL-P.\n    {Fill("W", data)}\n    CALL \"BODY{cell}\" USING {(byContent ? "BY CONTENT " : "")}W.\n    GOBACK.\n")
                        .Append(CultureInfo.InvariantCulture, $"IDENTIFICATION DIVISION.\nPROGRAM-ID. BODY{cell}.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n{Work}\nLINKAGE SECTION.\n{linkage}\n")
                        .Append(CultureInfo.InvariantCulture, $"PROCEDURE DIVISION USING X.\nBODY-P.\n    {loop}\nEND PROGRAM BODY{cell}.\n");
                programs.Append(CultureInfo.InvariantCulture, $"END PROGRAM CELL{cell}.\n");
            }
        return $"""
                   >>SOURCE FORMAT IS FREE
            IDENTIFICATION DIVISION.
            PROGRAM-ID. {name}.
            ENVIRONMENT DIVISION.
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
    public void AStatementOnAPart_AllocatesTheSame_WhateverTheLengthOfTheItem(bool byContent)
    {
        string suffix = byContent ? "C" : "R";
        string[] programs = [$"PARTS{suffix}", $"PARTL{suffix}"];
        string[] names = [.. Cells.SelectMany(static c => c.Statements.Select(s => $"{c.Form}: {s}"))];
        string dir = ScratchDirectory.Create("partcost");
        try
        {
            NonCobolElement.CompileCobol(dir, programs[0], Source(programs[0], Short, byContent));
            NonCobolElement.CompileCobol(dir, programs[1], Source(programs[1], Long, byContent));
            NonCobolElement.CompileCSharp(dir, "PARTHOST", Host(programs, names.Length), runtimeConfigOf: programs[0]);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "PARTHOST.dll"), dir);
            Assert.Equal((0, ""), (exit, stderr));
            long[] bytes = [.. stdout.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(static l => long.Parse(l.Split(' ')[2], CultureInfo.InvariantCulture))];
            Assert.Equal(2 * names.Length, bytes.Length);
            string grown = string.Join("\n", names.Select((n, i) => (Name: n, Short: bytes[i], Long: bytes[names.Length + i])).Where(static c => c.Long - c.Short > Tolerance)
                .Select(static c => $"{c.Name}: {c.Short} bytes at {Short} positions, {c.Long} at {Long}"));
            Assert.Equal("", grown);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
