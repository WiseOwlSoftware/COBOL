// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A program or function definition without its end marker is one fault, reported at its name. ISO §2023:10.7.3 SR1: "An end marker shall be present in every source unit that contains, is
/// contained in, or precedes another source unit." The units after it are judged as what they are: a unit that no later marker ends does not contain them, for its marker would
/// stand after theirs, so a CONFIGURATION SECTION of theirs, or a name another program contains too, is right. A unit that says it contains them (GLOBAL in it, a CALL of one of
/// them AS NESTED; COMMON, ANY LENGTH or MODULE-NAME NESTED in one of them) does.
/// </summary>
public sealed class MissingProgramMarkerTests : WiseOwlCobolTestBase
{
    private const string Configuration = "ENVIRONMENT DIVISION.|CONFIGURATION SECTION.|SPECIAL-NAMES. DECIMAL-POINT IS COMMA.|";

    private static string Program(string id, string configuration = "", string data = "", string body = "DISPLAY \"P\".") =>
        $"IDENTIFICATION DIVISION.|PROGRAM-ID. {id}.|{configuration}{(data.Length == 0 ? "" : $"DATA DIVISION.|WORKING-STORAGE SECTION.|{data}|")}PROCEDURE DIVISION.|P1.|{body}|EXIT PROGRAM.|";

    private static string Function(string id) =>
        $"IDENTIFICATION DIVISION.|FUNCTION-ID. {id}.|DATA DIVISION.|LINKAGE SECTION.|01 R PIC 9.|PROCEDURE DIVISION RETURNING R.|MOVE 1 TO R.|GOBACK.|";

    private const string Global = "01 G PIC 9 GLOBAL.";

    /// <summary>Each shape: its text, the errors expected (the code and the text of its line), and what the first message says of the unit.</summary>
    private static readonly Dictionary<string, (int From, string Source, string[] Errors, string Says)> s_shapes = new()
    {
        ["a program before a program with a configuration section"] =
            (85, Program("A") + Program("B", Configuration) + "END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "precedes another source unit"),
        ["two programs before a third"] =
            (85, Program("A") + Program("B", Configuration) + Program("C1", Configuration) + "END PROGRAM C1.|", ["COBOL2793 PROGRAM-ID. A.", "COBOL2793 PROGRAM-ID. B."], "precedes another source unit"),
        ["the middle one of three"] =
            (85, Program("A") + "END PROGRAM A.|" + Program("B") + Program("C1", Configuration) + "END PROGRAM C1.|", ["COBOL2793 PROGRAM-ID. B."], "precedes another source unit"),
        ["each of two programs contains a program of one name"] =
            (85, Program("A") + Program("X") + "END PROGRAM X.|" + Program("B") + Program("X") + "END PROGRAM X.|END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "precedes another source unit"),
        ["a program whose GLOBAL item the next one uses"] =
            (85, Program("A", data: Global) + Program("B", body: "MOVE 1 TO G.") + "END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "contains another source unit"),
        ["a program before a COMMON program"] =
            (85, Program("A") + Program("B IS COMMON") + "END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "contains another source unit"),
        ["a program that calls the next one AS NESTED"] =
            (2002, Program("A", body: "CALL \"B\" AS NESTED.") + Program("B") + "END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "contains another source unit"),
        ["a program before one with an ANY LENGTH parameter"] =
            (2002, Program("A") + "IDENTIFICATION DIVISION.|PROGRAM-ID. B.|DATA DIVISION.|LINKAGE SECTION.|01 L PIC X ANY LENGTH.|PROCEDURE DIVISION USING L.|P1.|EXIT PROGRAM.|END PROGRAM B.|",
                ["COBOL2793 PROGRAM-ID. A."], "contains another source unit"),
        ["a program before one that asks for MODULE-NAME NESTED"] =
            (2023, Program("A") + Program("B", body: "DISPLAY FUNCTION MODULE-NAME (NESTED).") + "END PROGRAM B.|", ["COBOL2793 PROGRAM-ID. A."], "contains another source unit"),
        ["a program whose marker has a wrong word, before another"] =
            (85, Program("A") + "END PROGRM A.|" + Program("B") + "END PROGRAM B.|", ["COBOL5506 END PROGRM A."], "PROGRM"),
        ["a contained program whose marker has a wrong word"] =
            (85, Program("A") + Program("B") + "END CALL B.|END PROGRAM A.|", ["COBOL5506 END CALL B."], "CALL"),
        ["a contained program"] =
            (85, Program("A", data: Global) + Program("B", body: "MOVE 1 TO G.") + "END PROGRAM A.|", ["COBOL2793 PROGRAM-ID. B."], "is contained in another source unit"),
        ["a contained program before its sibling"] =
            (85, Program("A", data: Global) + Program("B", body: "MOVE 1 TO G.") + Program("C1 COMMON", body: "MOVE 2 TO G.") + "END PROGRAM C1.|END PROGRAM A.|", ["COBOL2793 PROGRAM-ID. B."], "is contained in another source unit"),
        ["a contained program, and a program after its container"] =
            (85, Program("A") + Program("B") + "END PROGRAM A.|" + Program("C1", Configuration) + "END PROGRAM C1.|", ["COBOL2793 PROGRAM-ID. B."], "is contained in another source unit"),
        ["a contained program that contains one"] =
            (85, Program("A") + Program("B", data: Global) + Program("C1", body: "MOVE 1 TO G.") + "END PROGRAM C1.|END PROGRAM A.|" + Program("D", Configuration) + "END PROGRAM D.|", ["COBOL2793 PROGRAM-ID. B."],
                "is contained in another source unit"),
        ["a function before a program"] =
            (2002, Function("FF") + Program("B", Configuration) + "END PROGRAM B.|", ["COBOL2274 IDENTIFICATION DIVISION."], "END FUNCTION"),
        ["a function between a program and a function"] =
            (2002, Program("A") + "END PROGRAM A.|" + Function("FF") + Function("FG") + "END FUNCTION FG.|" + Program("B", Configuration), ["COBOL2274 IDENTIFICATION DIVISION."], "END FUNCTION"),
    };

    public static TheoryData<string, int> Shapes()
    {
        var data = new TheoryData<string, int>();
        foreach (var (name, shape) in s_shapes)
            foreach (int edition in new[] { 85, 2002, 2014, 2023 })
                if (edition >= shape.From) data.Add(name, edition);
        return data;
    }

    [Theory]
    [MemberData(nameof(Shapes))]
    public void AMissingMarker_IsTheOneReport_AndTheUnitsAfterItAreJudgedAsWritten(string shape, int edition)
    {
        var (_, source, expected, says) = s_shapes[shape];
        string[] lines = source.Split('|');
        var errors = RecoverySources.Errors(string.Join('\n', lines), edition).ToList();
        Assert.Equal(expected, errors.Select(d => $"{d.Code} {lines[d.Location!.Value.Line]}"));
        Assert.Contains(says, errors[0].Message, StringComparison.Ordinal);
    }

    [Theory]
    [InlineData(85)]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void WithEveryMarkerWritten_TheProgramsRun(int edition)
    {
        string source = Program("A", data: Global, body: "CALL \"B\". CALL \"D\". DISPLAY G. STOP RUN.") + Program("B COMMON", body: "MOVE 7 TO G. CALL \"C1\".") + Program("C1", body: "DISPLAY \"IN B\".")
            + "END PROGRAM C1.|END PROGRAM B.|END PROGRAM A.|" + Program("D", Configuration, body: "DISPLAY \"AFTER A\".");
        var (ok, stdout, detail) = CompileAndRun(source.Replace('|', '\n'), edition);
        Assert.True(ok, detail);
        Assert.Equal("IN B\nAFTER A\n7", stdout.ReplaceLineEndings("\n"));
    }
}
