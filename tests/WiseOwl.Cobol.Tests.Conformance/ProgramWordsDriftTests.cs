// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// "Does the program name something with this word?" is asked of a vendor's word in two stages: of the tokens, while the text is read (<c>ProgramWords</c>: TALLY, the options of a statement
/// at a screen position, the spellings and usages that stand for a keyword), and of the declarations, when a statement is bound (<c>Declarations.GivesMeaning</c>: RETURN-CODE, SORT-RETURN,
/// the device-names, the functions). The answer is one, for every type of user-defined word (ISO §2023:8.3.2.2) and in the scope of the source element that holds the statement: each program
/// below is compiled with a register of the first kind and with one of the second, and DISPLAY refers to the register (COBOL2894) in both or in neither.
/// </summary>
public sealed class ProgramWordsDriftTests
{
    private const string Header = "IDENTIFICATION DIVISION.\nPROGRAM-ID. PWDP.\n";
    private const string Data = "DATA DIVISION.\nWORKING-STORAGE SECTION.\n";
    private const string Statement = "PROCEDURE DIVISION.\nMAIN-P.\n    DISPLAY @.\n    STOP RUN.\n";

    private static string Configured(string paragraph, string data = "") =>
        Header + "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\n" + paragraph + (data.Length > 0 ? Data + data : "") + Statement;

    private static string WithFile(string select, string file) =>
        Header + "ENVIRONMENT DIVISION.\nINPUT-OUTPUT SECTION.\nFILE-CONTROL.\n    SELECT " + select + "\nDATA DIVISION.\n" + file + Statement;

    private static string Contained(string outer, string inner = "") =>
        "IDENTIFICATION DIVISION.\nPROGRAM-ID. PWDO.\n" + outer + "PROCEDURE DIVISION.\nMAIN-P.\n    CALL \"PWDP\".\n    STOP RUN.\n"
        + Header + inner + Statement + "END PROGRAM PWDP.\nEND PROGRAM PWDO.\n";

    /// <summary>The kind of declaration, the program with @ for the word, and whether the word is the program's own at the DISPLAY.</summary>
    public static TheoryData<string, string, bool> Programs => new()
    {
        { "nothing", Header + Statement, false },
        { "a data item", Header + Data + "01 @ PIC X.\n" + Statement, true },
        { "a subordinate item", Header + Data + "01 G.\n   05 @ PIC X.\n" + Statement, true },
        { "a condition-name", Header + Data + "01 G PIC X.\n   88 @ VALUE \"A\".\n" + Statement, true },
        { "a constant", Header + Data + "01 @ CONSTANT AS 1.\n" + Statement, true },
        { "a level-78 constant", Header + Data + "78 @ VALUE 1.\n" + Statement, true },
        { "an index", Header + Data + "01 G.\n   05 E PIC X OCCURS 3 INDEXED BY @.\n" + Statement, true },
        { "the second index of a list", Header + Data + "01 G.\n   05 E PIC X OCCURS 3 INDEXED BY IX, @.\n" + Statement, true },
        { "a renamed area", Header + Data + "01 G.\n   05 E PIC X.\n   05 F PIC X.\n   66 @ RENAMES E THRU F.\n" + Statement, true },
        { "a type", Header + Data + "01 @ TYPEDEF PIC X.\n" + Statement, true },
        { "a linkage item", Header + "DATA DIVISION.\nLINKAGE SECTION.\n01 @ PIC X.\n" + Statement, true },
        { "a local item", Header + "DATA DIVISION.\nLOCAL-STORAGE SECTION.\n01 @ PIC X.\n" + Statement, true },
        { "a screen", Header + "DATA DIVISION.\nSCREEN SECTION.\n01 @ VALUE \"A\" LINE 1.\n" + Statement, true },
        { "a file", WithFile("@ ASSIGN TO \"F\".", "FILE SECTION.\nFD @.\n01 R PIC X.\n"), true },
        { "a record", WithFile("F ASSIGN TO \"F\".", "FILE SECTION.\nFD F.\n01 @ PIC X.\n"), true },
        { "a report", WithFile("F ASSIGN TO \"F\".", "FILE SECTION.\nFD F REPORT IS @.\nREPORT SECTION.\nRD @.\n01 TYPE DETAIL LINE 1.\n   05 COLUMN 1 PIC X VALUE \"A\".\n"), true },
        { "a paragraph", Header + Statement + "@.\n    CONTINUE.\n", true },
        { "a section", Header + "PROCEDURE DIVISION.\nS-1 SECTION.\nMAIN-P.\n    DISPLAY @.\n    STOP RUN.\n@ SECTION.\nP-2.\n    CONTINUE.\n", true },
        { "a mnemonic-name", Configured("SPECIAL-NAMES.\n    CONSOLE IS @.\n"), true },
        { "an alphabet", Configured("SPECIAL-NAMES.\n    ALPHABET @ IS STANDARD-1.\n"), true },
        { "a class condition", Configured("SPECIAL-NAMES.\n    CLASS @ IS \"A\".\n"), true },
        { "a symbolic character", Configured("SPECIAL-NAMES.\n    SYMBOLIC CHARACTERS @ IS 66.\n"), true },
        { "a class", Configured("REPOSITORY.\n    CLASS @ AS \"X.Y\".\n"), true },
        { "a program prototype", Configured("REPOSITORY.\n    PROGRAM @ AS \"XY\".\n"), true },
        { "a function prototype", Configured("REPOSITORY.\n    FUNCTION @ AS \"XY\".\n"), true },
        { "the program's own name", Header.Replace("PWDP", "@") + Statement, true },
        { "a reference in the data division", Header + Data + "01 G.\n   05 E PIC X OCCURS 1 TO 3 DEPENDING ON N.\n01 N PIC 9.\n" + Statement, false },
        { "a global item of the program around", Contained(Data + "01 @ PIC X GLOBAL.\n"), true },
        { "an item of a global record of the program around", Contained(Data + "01 G GLOBAL.\n   05 @ PIC X.\n"), true },
        { "a mnemonic-name of the program around", Contained("ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nSPECIAL-NAMES.\n    CONSOLE IS @.\n"), true },
        { "an item of its own in a contained program", Contained("", Data + "01 @ PIC X.\n"), true },
        { "an item of another program", Header + Statement + "END PROGRAM PWDP.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. PWDQ.\n" + Data + "01 @ PIC X.\nPROCEDURE DIVISION.\nMAIN-P.\n    EXIT PROGRAM.\nEND PROGRAM PWDQ.\n", false },
        { "a paragraph of another program", Header + Statement + "END PROGRAM PWDP.\nIDENTIFICATION DIVISION.\nPROGRAM-ID. PWDQ.\nPROCEDURE DIVISION.\n@.\n    EXIT PROGRAM.\nEND PROGRAM PWDQ.\n", false },
    };

    [Theory]
    [MemberData(nameof(Programs))]
    public void TheTokensAndTheDeclarations_SayOfOneWordWhoseItIs(string kind, string program, bool own)
    {
        foreach (string register in new[] { "TALLY", "RETURN-CODE" })
        {
            string source = string.Concat(program.Replace("@", register).Split('\n').Where(static line => line.Length > 0).Select(static line => "       " + line + "\n"));
            var (_, errors, warnings) = EditionHarness.CompileFull(source, 2023, flagExtensions: true);
            int display = source[..source.IndexOf("DISPLAY", StringComparison.Ordinal)].Count(static c => c == (char)10) + 1;
            bool isRegister = warnings.Any(w => w.Code == "COBOL2894" && w.ToString().Contains(FormattableString.Invariant($"({display},"), StringComparison.Ordinal));
            Assert.True(isRegister != own, $"{kind}: {register} is {(isRegister ? "the register" : "the program's")}; errors: {string.Join(" | ", errors)}");
        }
    }
}
