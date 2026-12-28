// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

using WiseOwl.Cobol.Frontend.Diagnostics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What a program costs that contains many programs and describes many GLOBAL names (§2023:8.4.6.2.1 GR1 makes each a name of each contained program), and one whose programs stand one in the other: in
/// proportion to its text, whatever the kind of name, and not to the number of contained programs times the number of names or of containers. The measure is the bytes the bind and the lowering allocate, never
/// a time.</summary>
public sealed class ContainedProgramCostTests
{
    private const string Working = "WORKING-STORAGE SECTION.\n", Select = "ENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION.\nFILE-CONTROL.\n", Special = "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\n";
    private const string Procedure = "PROCEDURE DIVISION.\nMAIN-P.\n";

    private static string Each(int count, Func<int, string> text) => string.Concat(Enumerable.Range(0, count).Select(text));

    /// <summary>A program with <paramref name="environment"/> and <paramref name="data"/> that contains <paramref name="count"/> programs, the i-th with the text <paramref name="contained"/> gives after its
    /// identification division; <paramref name="before"/> are programs written before it.</summary>
    private static string Beside(int count, string environment, string data, Func<int, string> contained, string before = "", string procedure = Procedure + "  GOBACK.\n") =>
        $"{before}IDENTIFICATION DIVISION.\nPROGRAM-ID. OUTERMOST-P.\n{environment}{(data.Length == 0 ? "" : "DATA DIVISION.\n" + data)}{procedure}"
        + Each(count, i => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. N{i}.\n{contained(i)}END PROGRAM N{i}.\n") + "END PROGRAM OUTERMOST-P.\n";

    /// <summary><paramref name="count"/> programs, each the only one the program before it contains, that calls the next.</summary>
    private static string Nested(int count, Func<int, string> divisions, Func<int, string> statements) =>
        Each(count, i => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. N{i}.\n{divisions(i)}{Procedure}{statements(i)}{(i + 1 < count ? $"  CALL \"N{i + 1}\".\n" : "")}  GOBACK.\n")
        + string.Concat(Enumerable.Range(0, count).Reverse().Select(i => $"END PROGRAM N{i}.\n"));

    private static readonly Dictionary<string, Func<int, string>> Shapes = new()
    {
        ["items beside"] = n => Beside(n, "", Working + Each(n, i => $"01 G{i} GLOBAL.\n   05 M{i} PIC 9(4) VALUE 1.\n      88 C{i} VALUE 1.\n   05 T{i} OCCURS 3 INDEXED BY X{i} PIC X.\n"),
            i => $"{Procedure}  IF C{i} ADD 1 TO M{i}.\n  SET X{i} TO 2.\n  MOVE \"Q\" TO T{i} (X{i}).\n  STRING \"A\" DELIMITED BY SIZE INTO G{i}.\n  CALL \"S\" USING G{i}.\n"),
        ["constants beside"] = n => Beside(n, "", Working + Each(n, i => $"01 K{i} CONSTANT GLOBAL AS {i}.\n"), i => $"{Procedure}  DISPLAY K{i}.\n"),
        ["types beside"] = n => Beside(n, "", Working + Each(n, i => $"01 T{i} TYPEDEF GLOBAL.\n   05 TM{i} PIC 9(4).\n      88 TC{i} VALUE 1.\n"),
            i => $"DATA DIVISION.\n{Working}01 A TYPE T{i}.\n{Procedure}  MOVE 1 TO TM{i}.\n  IF TC{i} DISPLAY \"Y\".\n"),
        ["files beside"] = n => Beside(n, Select + Each(n, i => $"  SELECT F{i} ASSIGN TO \"f{i}\".\n"), "FILE SECTION.\n" + Each(n, i => $"FD F{i} GLOBAL.\n01 R{i} PIC X(4).\n"),
            i => $"{Procedure}  OPEN OUTPUT F{i}.\n  WRITE R{i}.\n"),
        ["record keys beside"] = n => Beside(n, Select + Each(n, i => $"  SELECT F{i} ASSIGN TO \"f{i}\" ORGANIZATION INDEXED ACCESS DYNAMIC RECORD KEY IS K{i} SOURCE IS A{i} B{i}.\n"),
            "FILE SECTION.\n" + Each(n, i => $"FD F{i} GLOBAL.\n01 R{i}.\n 05 A{i} PIC X(4).\n 05 B{i} PIC X(4).\n"), i => $"{Procedure}  START F{i} KEY IS EQUAL TO K{i}.\n"),
        ["reports beside"] = n => Beside(n, Select + Each(n, i => $"  SELECT F{i} ASSIGN TO \"f{i}\".\n"), "FILE SECTION.\n" + Each(n, i => $"FD F{i} GLOBAL REPORT IS RP{i}.\n") + "REPORT SECTION.\n"
            + Each(n, i => $"RD RP{i} GLOBAL.\n01 DT{i} TYPE DETAIL LINE PLUS 1.\n   05 COLUMN 1 PIC X VALUE \"A\".\n"), i => $"{Procedure}  INITIATE RP{i}.\n  GENERATE DT{i}.\n  TERMINATE RP{i}.\n"),
        ["screens beside"] = n => Beside(n, "", "SCREEN SECTION.\n" + Each(n, i => $"01 SC{i} GLOBAL.\n   05 SF{i} LINE 1 COLUMN 1 VALUE \"A\".\n"), i => $"{Procedure}  DISPLAY SC{i}.\n"),
        ["class-names beside"] = n => Beside(n, Special + "SPECIAL-NAMES.\n" + Each(n, i => $"  CLASS CL{i} IS \"A\" THRU \"C\"\n") + "  .\n", Working + "01 X GLOBAL PIC X.\n",
            i => $"{Procedure}  IF X IS CL{i} DISPLAY \"Y\".\n"),
        ["symbolic-characters beside"] = n => Beside(n, Special + "SPECIAL-NAMES.\n" + Each(n, i => $"  SYMBOLIC CHARACTERS SY{i} IS {i % 250 + 1}\n") + "  .\n", "", i => $"{Procedure}  DISPLAY SY{i}.\n"),
        ["program specifiers beside"] = n => Beside(n, Special + "REPOSITORY.\n" + Each(n, i => $"  PROGRAM E{i}\n") + "  .\n", "", i => $"{Procedure}  CALL E{i}.\n",
            Each(n, i => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. E{i}.\nEND PROGRAM E{i}.\n")),
        ["function specifiers beside"] = n => Beside(n, Special + "REPOSITORY.\n" + Each(n, i => $"  FUNCTION E{i}\n") + "  .\n", "", i => $"{Procedure}  DISPLAY E{i}.\n",
            Each(n, i => $"IDENTIFICATION DIVISION.\nFUNCTION-ID. E{i}.\nDATA DIVISION.\nLINKAGE SECTION.\n01 R PIC 9.\nPROCEDURE DIVISION RETURNING R.\nMAIN-P.\n  MOVE 1 TO R.\nEND FUNCTION E{i}.\n")),
        ["declaratives beside"] = n => Beside(n, Select + Each(n, i => $"  SELECT F{i} ASSIGN TO \"f{i}\".\n"), "FILE SECTION.\n" + Each(n, i => $"FD F{i} GLOBAL.\n01 R{i} PIC X(4).\n"),
            i => $"{Procedure}  OPEN INPUT F{i}.\n", procedure: "PROCEDURE DIVISION.\nDECLARATIVES.\n"
            + Each(n, i => $"U{i} SECTION.\n  USE GLOBAL AFTER ERROR PROCEDURE ON F{i}.\nV{i}.\n  DISPLAY \"U{i}\".\n") + "END DECLARATIVES.\nM SECTION.\nMAIN-P.\n  GOBACK.\n"),
        ["programs in one another"] = n => Nested(n, _ => "", _ => ""),
        ["items in one another"] = n => Nested(n, i => $"DATA DIVISION.\n{Working}01 G{i} GLOBAL PIC 9(4).\n", i => $"  MOVE 1 TO G{i / 2}.\n  CALL \"S\" USING G{i / 2}.\n"),
        ["one name in one another"] = n => Nested(n, _ => $"DATA DIVISION.\n{Working}01 G GLOBAL.\n   05 M PIC 9(4).\n", _ => "  MOVE 1 TO M.\n"),
        ["constants in one another"] = n => Nested(n, i => $"DATA DIVISION.\n{Working}01 K{i} CONSTANT GLOBAL AS {i}.\n", i => $"  DISPLAY K{i / 2}.\n"),
        ["types in one another"] = n => Nested(n, i => $"DATA DIVISION.\n{Working}01 T{i} TYPEDEF GLOBAL PIC 9(4).\n01 A TYPE T{i / 2}.\n", _ => "  MOVE 1 TO A.\n"),
        ["files in one another"] = n => Nested(n, i => $"{Select}  SELECT F{i} ASSIGN TO \"f{i}\".\nDATA DIVISION.\nFILE SECTION.\nFD F{i} GLOBAL.\n01 R{i} PIC X(4).\n", i => $"  OPEN OUTPUT F{i / 2}.\n  WRITE R{i / 2}.\n"),
        ["reports in one another"] = n => Nested(n, i => $"{Select}  SELECT F{i} ASSIGN TO \"f{i}\".\nDATA DIVISION.\nFILE SECTION.\nFD F{i} GLOBAL REPORT IS RP{i}.\nREPORT SECTION.\nRD RP{i} GLOBAL.\n"
            + $"01 DT{i} TYPE DETAIL LINE PLUS 1.\n   05 COLUMN 1 PIC X VALUE \"A\".\n", i => $"  INITIATE RP{i / 2}.\n  GENERATE DT{i / 2}.\n"),
        ["screens in one another"] = n => Nested(n, i => $"DATA DIVISION.\nSCREEN SECTION.\n01 SC{i} GLOBAL.\n   05 LINE 1 COLUMN 1 VALUE \"A\".\n", i => $"  DISPLAY SC{i / 2}.\n"),
        ["validated records in one another"] = n => Nested(n, i => $"DATA DIVISION.\n{Working}01 VR{i} GLOBAL PIC 9(4).\n01 VS{i} GLOBAL PIC X VALIDATE-STATUS \"E\" WHEN ERROR FOR VR{i}.\n",
            i => $"  VALIDATE VR{i}.\n  VALIDATE VR{i / 2}.\n"),
    };

    public static TheoryData<string> Names => [.. Shapes.Keys];

    private static long Allocated(string source) => DeepStack.Run(() =>   // the thread that every phase runs on
    {
        long before = GC.GetAllocatedBytesForCurrentThread();
        var group = RepositoryCodecTests.Bind(source, 2023);
        var module = WiseOwl.Cobol.Lowering.Lowerer.Unchecked(group, "CONTAINED");
        long bytes = GC.GetAllocatedBytesForCurrentThread() - before;
        Assert.NotNull(module);
        return bytes;
    });

    [Theory, MemberData(nameof(Names))]
    public void ManyContainedPrograms_CostWhatTheTextIs(string shape)
    {
        var program = Shapes[shape];
        Allocated(program(20));   // what is made once
        long few = Allocated(program(100)), many = Allocated(program(400));
        Assert.True(few > 1_000_000, $"{few} bytes: the work runs on another thread and nothing is measured");
        Assert.True(many < 5 * few, $"100 programs allocated {few:N0} bytes, and four times as many {many:N0}");
    }
}
