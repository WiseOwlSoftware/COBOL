// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Screens;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// Compiled programs with a SCREEN SECTION, run in this process on each back end with the run unit's terminal a <see cref="ScriptedTerminal"/>
/// (docs/rearchitecture/DESIGN-screen-facility.md section 6.1): the binder and the lowering end to end. A program shows what it holds after its ACCEPT by a
/// DISPLAY of a second screen record whose items are FROM its data items, so every expected value is read from a presented screen and none from the console.
/// A program ends by GOBACK unless its test says otherwise.
/// </summary>
public sealed class ScreenProgramTests
{
    public static TheoryData<string> BackEnds => [.. CilWitness.All.Select(BackendNames.Of)];

    /// <summary>Compile <paramref name="source"/> (its PROGRAM-ID written <c>PROGID</c>) on <paramref name="backend"/>, call the program as a run unit whose operator
    /// presses <paramref name="keys"/>, and return the terminal with every screen it was asked to present. The run unit ends by the program's GOBACK.</summary>
    internal static async Task<ScriptedTerminal> Run(string backend, string stem, string source, string keys = "", int edition = 2023, int lines = 24, int columns = 80)
    {
        (ScriptedTerminal terminal, RunUnitEndedException? ended) = await RunToItsEnd(backend, stem, source, keys, edition, lines, columns);
        Assert.True(ended is null, ended?.Message);
        return terminal;
    }

    /// <summary>As <see cref="Run"/>, for a program that may end its run unit: the terminal, and how the run unit ended when the program did not return.</summary>
    internal static async Task<(ScriptedTerminal Terminal, RunUnitEndedException? Ended)> RunToItsEnd(string backend, string stem, string source, string keys = "",
        int edition = 2023, int lines = 24, int columns = 80)
    {
        // A name of its own per test and back end: the image is loaded into this process, where an assembly name loads once.
        string id = stem + backend.ToUpperInvariant()[..3];
        string dir = ScratchDirectory.Create($"screen-{stem}-{backend}-");
        try
        {
            string path = Path.Combine(dir, id + ".cob"), dll = Path.Combine(dir, id + ".dll");
            File.WriteAllText(path, source.Replace("PROGID", id, StringComparison.Ordinal));
            CompilerDriver.Result result = CompilerDriver.Compile(
                new CompilerDriver.Options(path, EditionInfo.Of(edition), dll, SourceFormat: TestSourceFormat.Inline),
                CilWitness.Create(CilWitness.All.Single(b => BackendNames.Of(b) == backend)));
            Assert.True(result.Success, $"{backend}: {result.Status}: {string.Join(" | ", result.Diagnostics.Errors())}");
            Action call = ScratchDirectory.LoadAssembly(dll).GetTypes()
                .Single(t => t.IsPublic && t.Name == id && t.GetMethod("Call", Type.EmptyTypes) is not null).GetMethod("Call", Type.EmptyTypes)!.CreateDelegate<Action>();
            var terminal = new ScriptedTerminal(lines, columns, keys);
            // A flow of its own, so the run unit the entry activates in is this test's alone.
            RunUnitEndedException? ended = await Task.Run(() =>
            {
                try
                {
                    RunUnit.Run(unit =>
                    {
                        unit.Terminal = terminal;
                        call();
                    });
                    return null;
                }
                catch (RunUnitEndedException end) { return end; }
            });
            return (terminal, ended);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>What the positions of one field held on each screen the terminal was asked to present, without repeats.</summary>
    internal static IEnumerable<string> Shown(ScriptedTerminal terminal, int line, int column, int length) =>
        terminal.Presented.Select(screen => screen.Text(line, column, length)).Distinct();

    /// <summary>The head of a program whose SPECIAL-NAMES paragraph names the CRT status item and whose working-storage holds it.</summary>
    internal const string Head = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PROGID.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            CRT STATUS IS CRT-ST.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 CRT-ST PIC X(4) VALUE "????".
        01 WHICH PIC X(3) VALUE "???".
        01 EC-NAME PIC X(31) VALUE SPACES.

        """;

    /// <summary>DISPLAY of a screen record of literals: each VALUE literal is moved to its item and shown where the LINE and COLUMN clauses put it, counted from
    /// the start of the record, which is line 1 and column 1 with no AT phrase (§2023:14.9.11.4 GR13, GR14; §2023:13.18.35.4 GR11; §2023:13.18.14.4 GR14).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task ADisplayOfAValueScreen_ShowsEachLiteralAtItsLineAndColumn(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SVAL", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 LINE 2 COLUMN 5 VALUE "HELLO".
               05 LINE 3 COLUMN 1 VALUE "WORLD".
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1.
                GOBACK.
            """);
        Assert.Equal("", terminal.Last.Line(1));
        Assert.Equal("    HELLO", terminal.Last.Line(2));
        Assert.Equal("WORLD", terminal.Last.Line(3));
    }

    /// <summary>The identifiers of FOREGROUND-COLOR and BACKGROUND-COLOR are table elements whose subscripts are evaluated as each DISPLAY executes: the content of the element
    /// they name then is the color number (§2023:13.18.23.4 GR2; §2023:13.18.4.4 GR2).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AColorNamedByAnEvaluatedSubscript_IsThatOfTheElementTheSubscriptNamesThen(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SCOLSUB", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CT.
               05 C PIC 9 OCCURS 4.
            01 IT.
               05 I PIC 9 OCCURS 2 VALUE 1.
            SCREEN SECTION.
            01 S1.
               05 LINE 2 COLUMN 1 VALUE "A" FOREGROUND-COLOR C(I(2)) BACKGROUND-COLOR C(FUNCTION MAX(I(1) I(2)) + 1).
            PROCEDURE DIVISION.
            P1.
                MOVE "3461" TO CT.
                DISPLAY S1.
                MOVE 3 TO I(2).
                DISPLAY S1.
                GOBACK.
            """);
        Assert.Equal([(3, 4), (6, 1)], terminal.Presented.Select(screen => screen[2, 1]).Where(cell => cell.Character == 'A').Select(cell => (cell.Foreground, cell.Background)).Distinct());
    }

    /// <summary>ACCEPT of an alphanumeric USING item: the field first shows the item's value (§2023:14.9.1.4 GR13), the operator's characters are moved to the
    /// item at the terminator (GR22), and the CRT status of a normal termination is 0000 (§2023:9.2.3).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAccept_MovesAnAlphanumericFieldToItsUsingItem(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SALN", Head + """
            01 NAME PIC X(5) VALUE "ABCDE".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(5) USING NAME.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(5) FROM NAME.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "VWXYZ{Enter}");
        Assert.Contains("ABCDE", Shown(terminal, 1, 1, 5));
        Assert.Equal("VWXYZ", terminal.Last.Text(5, 1, 5));
        Assert.Equal("0000", terminal.Last.Text(6, 1, 4));
    }

    /// <summary>ACCEPT of a signed numeric USING item with decimal places. The transfer is <c>COMPUTE receiving-field = FUNCTION NUMVAL (screen-item)</c>
    /// (§2023:14.9.1.4 GR22) over the field's characters, so <c>-07.25</c> keyed over the field gives -7.25; and a field the operator does not change gives back
    /// the value the item had, -12.50 (design section 2.8). The field has six positions: five digits and the separate sign.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAccept_StoresTheNumberNumvalReadsInASignedNumericField(string backend)
    {
        const string program = """
            01 AMT PIC S9(3)V99 VALUE -12.5.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC S9(3)V99 SIGN LEADING SEPARATE USING AMT.
            01 R1.
               05 LINE 5 COLUMN 1 PIC -9(3).99 FROM AMT.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """;
        ScriptedTerminal keyed = await Run(backend, "SNUK", Head + program, keys: "-07.25{Enter}");
        Assert.Contains("-12.50", Shown(keyed, 1, 1, 6));
        Assert.Equal("-007.25", keyed.Last.Text(5, 1, 7));
        Assert.Equal("0000", keyed.Last.Text(6, 1, 4));

        ScriptedTerminal untouched = await Run(backend, "SNUU", Head + program, keys: "{Enter}");
        Assert.Equal("-012.50", untouched.Last.Text(5, 1, 7));
    }

    /// <summary>ACCEPT of a numeric-edited USING item: the field shows the edited characters of the MOVE (§2023:14.9.1.4 GR13) and the transfer is NUMVAL-C of
    /// what the operator leaves (GR22).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAccept_StoresTheNumberNumvalCReadsInANumericEditedField(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SNED", Head + """
            01 PRICE PIC 9(3)V99 VALUE 12.5.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC ZZ9.99 USING PRICE.
            01 R1.
               05 LINE 5 COLUMN 1 PIC 9(3).99 FROM PRICE.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "345.67{Enter}");
        Assert.Contains(" 12.50", Shown(terminal, 1, 1, 6));
        Assert.Equal("345.67", terminal.Last.Text(5, 1, 6));
    }

    /// <summary>§2023:13.18.26.3 GR3 c: the FULL clause of a numeric-edited item is satisfied when "either the value shall be zero, or there shall be no
    /// digit position in which zero suppression has taken effect". PIC ZZ9 has three digit positions and the item shows 12 in two of them, so the
    /// enter key is refused (one audio tone, design row I3); the operator then keys 512, which fills them, and the enter key ends the statement.
    /// A compiler that gives the layout no count of the PICTURE's digit positions takes the first enter key and leaves 12.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AFullNumber_RefusesTheEnterKeyWhileADigitPositionShowsNoDigit(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SFUL", Head + """
            01 QTY PIC 9(3) VALUE 12.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC ZZ9 FULL USING QTY.
            01 R1.
               05 LINE 5 COLUMN 1 PIC 9(3) FROM QTY.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "{Enter}512{Enter}");
        Assert.Contains(" 12", Shown(terminal, 1, 1, 3));
        Assert.Equal("512", terminal.Last.Text(5, 1, 3));
        Assert.Equal(1, terminal.Bells);
    }

    /// <summary>ACCEPT of a national USING item: one character position of the item is one column (design row I11), and the transfer is a MOVE
    /// (§2023:14.9.1.4 GR22).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAccept_MovesANationalFieldToItsUsingItem(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SNAT", Head + """
            01 NAT PIC N(3) VALUE N"ABC".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC N(3) USING NAT.
            01 R1.
               05 LINE 5 COLUMN 1 PIC N(3) FROM NAT.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "XYZ{Enter}");
        Assert.Contains("ABC", Shown(terminal, 1, 1, 3));
        Assert.Equal("XYZ", terminal.Last.Text(5, 1, 3));
    }

    /// <summary>A screen table: each occurrence is a field placed by the entry's own clauses (§2023:13.18.38.4 GR6), here one line below the item before it, and
    /// "the data values for corresponding table elements are moved from the data table element to the screen table element or from the screen table element to
    /// the data table element" (GR5). The USING identifier is written without subscripts (§2023:13.18.25.3 SR3).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAcceptOfAScreenTable_TransfersEachOccurrenceToItsTableElement(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "STBL", Head + """
            01 TBL.
               05 E PIC X(2) OCCURS 3 TIMES.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 VALUE "T:".
               05 ROW LINE PLUS 1 COLUMN 3 PIC X(2) OCCURS 3 TIMES USING E.
            01 R1.
               05 LINE 10 COLUMN 1 PIC X(6) FROM TBL.
            PROCEDURE DIVISION.
            P1.
                MOVE "AA" TO E (1).
                MOVE "BB" TO E (2).
                MOVE "CC" TO E (3).
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "11{Tab}22{Tab}33{Enter}");
        Assert.Contains(terminal.Presented, screen => screen.Text(2, 3, 2) == "AA" && screen.Text(3, 3, 2) == "BB" && screen.Text(4, 3, 2) == "CC");
        Assert.Equal("112233", terminal.Last.Text(10, 1, 6));
    }

    /// <summary>Each written OCCURS clause of a screen table is a dimension, OCCURS 1 TIMES too: "The value of integer-2 represents the fixed number of occurrences
    /// of the subject of the entry", and "the data values for corresponding table elements are moved from the data table element to the screen table element or
    /// from the screen table element to the data table element" (§2023:13.18.38.4 GR4, GR5). A table of one by three occurrences and one of three by one are USING
    /// data tables of the same shapes. With neither LINE nor COLUMN an item follows the one before it on its line (§2023:13.18.14.4 GR17), so the first table is
    /// A, B, C on line 1; each occurrence of the second is one line down (§2023:13.18.38.4 GR6) in column 1 (§2023:13.18.14.4 GR16). Each of the six fields
    /// receives one key, and each key reaches the element that corresponds to its field.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AScreenTableWithADimensionOfOneOccurrence_TransfersEachOccurrenceToItsTableElement(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SOC1", Head + """
            01 T-AREA VALUE "ABC".
               03 T1 OCCURS 1.
                  05 T PIC X OCCURS 3.
            01 U-AREA VALUE "XYZ".
               03 U1 OCCURS 3.
                  05 U PIC X OCCURS 1.
            SCREEN SECTION.
            01 S1.
               03 G1 OCCURS 1.
                  05 G2 OCCURS 3.
                     07 F PIC X USING T.
               03 H1 LINE PLUS 1 OCCURS 3.
                  05 H2 OCCURS 1.
                     07 K PIC X USING U.
            01 R1.
               05 LINE 10 COLUMN 1 PIC X(3) FROM T-AREA.
               05 LINE 10 COLUMN 5 PIC X(3) FROM U-AREA.
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "a{Tab}b{Tab}c{Tab}x{Tab}y{Tab}z{Enter}");
        PresentedScreen shown = terminal.Presented[0];
        Assert.Equal(["ABC", "X", "Y", "Z"], [shown.Line(1), shown.Line(2), shown.Line(3), shown.Line(4)]);
        Assert.Equal("abc xyz", terminal.Last.Line(10));
    }

    /// <summary>AUTO "causes the cursor to be automatically moved to the next input field" when the last character of its field is keyed, and on a field with no
    /// next field "successful completion with normal termination of the ACCEPT statement results" (§2023:13.18.3.3 GR5, GR5): four characters and no terminator
    /// fill both fields and end the statement with CRT status 0000.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task Auto_MovesToTheNextField_AndEndsTheAcceptAfterTheLastOne(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SAUT", Head + """
            01 A PIC X(2) VALUE SPACES.
            01 B PIC X(2) VALUE SPACES.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(2) AUTO USING A.
               05 LINE 2 COLUMN 1 PIC X(2) AUTO USING B.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(2) FROM A.
               05 LINE 5 COLUMN 4 PIC X(2) FROM B.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "1234");
        Assert.Equal("12 34", terminal.Last.Text(5, 1, 5));
        Assert.Equal("0000", terminal.Last.Text(6, 1, 4));
    }

    /// <summary>A function key ends the ACCEPT with CRT status 1xxx (§2023:9.2.3; F3 is 1003, design row I9) and the ON EXCEPTION phrase is taken: the statement
    /// "is terminated by a function key stroke" (§2023:14.9.1.4 GR25 a). The enter key is a normal termination, which takes NOT ON EXCEPTION (GR24). The CRT
    /// status is stored before either phrase runs, so each phrase copies it.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AFunctionKey_SetsTheCrtStatus_AndTakesOnException(string backend)
    {
        const string program = """
            01 SEEN PIC X(4) VALUE SPACES.
            01 A PIC X(2) VALUE SPACES.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(2) USING A.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
               05 LINE 7 COLUMN 1 PIC X(4) FROM SEEN.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION
                        MOVE "ON " TO WHICH
                        MOVE CRT-ST TO SEEN
                    NOT ON EXCEPTION
                        MOVE "NOT" TO WHICH
                        MOVE CRT-ST TO SEEN
                END-ACCEPT.
                DISPLAY R1.
                GOBACK.
            """;
        ScriptedTerminal key = await Run(backend, "SFKY", Head + program, keys: "{F3}");
        Assert.Equal("ON ", key.Last.Text(5, 1, 3));
        Assert.Equal("1003", key.Last.Text(6, 1, 4));
        Assert.Equal("1003", key.Last.Text(7, 1, 4));

        ScriptedTerminal enter = await Run(backend, "SFKE", Head + program, keys: "{Enter}");
        Assert.Equal("NOT", enter.Last.Text(5, 1, 3));
        Assert.Equal("0000", enter.Last.Text(6, 1, 4));
        Assert.Equal("0000", enter.Last.Text(7, 1, 4));
    }

    /// <summary>The cursor locator: "the initial cursor position is that represented by the value of the cursor locator at the beginning of the execution of the
    /// ACCEPT screen statement" (§2023:14.9.1.4 GR18 b), here line 2, column 1, the second field, so the keyed character goes there; and the item "shall be updated
    /// to give the line and column position of the cursor when the ACCEPT terminates" (GR23), one column to the right of the keyed character.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheCursorLocator_PlacesTheCursor_AndReceivesItsPosition(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SCUR", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                CURSOR IS CUR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CUR PIC 9(6) VALUE 002001.
            01 A PIC X(3) VALUE "AAA".
            01 B PIC X(3) VALUE "BBB".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(3) USING A.
               05 LINE 2 COLUMN 1 PIC X(3) USING B.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM A.
               05 LINE 5 COLUMN 5 PIC X(3) FROM B.
               05 LINE 6 COLUMN 1 PIC 9(6) FROM CUR.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "Z{Enter}");
        Assert.Equal("AAA ZBB", terminal.Last.Text(5, 1, 7));
        Assert.Equal("002002", terminal.Last.Text(6, 1, 6));
    }

    /// <summary>A screen item on a line the terminal does not have. Under checking EC-SCREEN-LINE-NUMBER exists, "the execution of the DISPLAY statement is considered unsuccessful"
    /// (§2023:14.9.11.4 GR19) and ON EXCEPTION is taken (GR18 a), after the other item was shown. With no TURN directive the condition is not raised
    /// (§2023:14.6.13.1.1: "it is raised only if checking for that exception condition is enabled"), so the statement is successful and takes NOT ON EXCEPTION
    /// (GR17); the item does not participate either way (§2023:13.18.35.4 GR14).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnItemBelowTheLastLine_IsAnExceptionOfDisplayOnlyUnderChecking(string backend)
    {
        const string program = """
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 VALUE "TOP".
               05 LINE 30 COLUMN 1 VALUE "LOW".
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(31) FROM EC-NAME.
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1
                    ON EXCEPTION MOVE "ON " TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-DISPLAY.
                MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
                DISPLAY R1.
                GOBACK.
            """;
        ScriptedTerminal check = await Run(backend, "SLNC", ">>TURN EC-SCREEN-LINE-NUMBER CHECKING ON\n" + Head + program);
        Assert.Equal("TOP", check.Last.Line(1));
        Assert.Equal("ON", check.Last.Line(5));
        Assert.Equal("EC-SCREEN-LINE-NUMBER", check.Last.Line(6));

        ScriptedTerminal plain = await Run(backend, "SLNP", Head + program);
        Assert.Equal("TOP", plain.Last.Line(1));
        Assert.Equal("NOT", plain.Last.Line(5));
        Assert.Equal("", plain.Last.Line(6));
    }

    /// <summary>Inconsistent data that remains in a numeric field when the input ends (design row I3): "the fields with inconsistent data are not transferred"
    /// and the ACCEPT "results in an unsuccessful completion" (§2023:14.9.1.4 GR21), CRT status 8001 (§2023:9.2.3), so ON EXCEPTION is taken whatever checking
    /// says (GR25 a); EC-DATA-INCOMPATIBLE exists only under checking (§2023:14.6.13.1.1). <c>1-7</c> is no argument of NUMVAL (§2023:15.67.3 AR1).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task InconsistentDataThatRemains_IsNotTransferred_AndIsAConditionOnlyUnderChecking(string backend)
    {
        const string program = """
            01 N PIC 9(3) VALUE 7.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(3) USING N.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(31) FROM EC-NAME.
               05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
               05 LINE 8 COLUMN 1 PIC 9(3) FROM N.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "ON " TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
                DISPLAY R1.
                GOBACK.
            """;
        ScriptedTerminal check = await Run(backend, "SDIC", ">>TURN EC-DATA-INCOMPATIBLE CHECKING ON\n" + Head + program, keys: "1-");
        Assert.Equal("ON", check.Last.Line(5));
        Assert.Equal("EC-DATA-INCOMPATIBLE", check.Last.Line(6));
        Assert.Equal("8001", check.Last.Line(7));
        Assert.Equal("007", check.Last.Line(8));

        ScriptedTerminal plain = await Run(backend, "SDIP", Head + program, keys: "1-");
        Assert.Equal("ON", plain.Last.Line(5));
        Assert.Equal("", plain.Last.Line(6));
        Assert.Equal("8001", plain.Last.Line(7));
        Assert.Equal("007", plain.Last.Line(8));
    }

    /// <summary>A GLOBAL screen record named in a contained program (§2023:13.18.27.4 GR2): the statement of the contained program displays the record of the
    /// program that declares it, whose item is FROM a GLOBAL data item the contained program has just changed.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AContainedProgram_DisplaysAGlobalScreenRecordOfItsContainer(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SGLB", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 MSG PIC X(5) GLOBAL VALUE "OUTER".
            SCREEN SECTION.
            01 S1 GLOBAL.
               05 LINE 2 COLUMN 1 PIC X(5) FROM MSG.
            PROCEDURE DIVISION.
            P1.
                CALL "INNER".
                GOBACK.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. INNER.
            PROCEDURE DIVISION.
            P1.
                MOVE "INNER" TO MSG.
                DISPLAY S1.
                EXIT PROGRAM.
            END PROGRAM INNER.
            END PROGRAM PROGID.
            """);
        Assert.Equal("INNER", terminal.Last.Line(2));
    }

    /// <summary>A SCREEN SECTION in the factory of a class: a method's DISPLAY shows the factory's screen record, whose item is FROM factory data.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AMethod_DisplaysAScreenRecordOfItsFactory(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SCLS", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCRCLS.
            PROCEDURE DIVISION.
            P1.
                INVOKE SCRCLS "SHOW".
                GOBACK.
            END PROGRAM PROGID.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCRCLS.
            FACTORY.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 MSG PIC X(5) VALUE "CLASS".
            SCREEN SECTION.
            01 S1.
               05 LINE 3 COLUMN 2 PIC X(5) FROM MSG.
            PROCEDURE DIVISION.
            METHOD-ID. SHOW.
            PROCEDURE DIVISION.
                DISPLAY S1.
            END METHOD SHOW.
            END FACTORY.
            END CLASS SCRCLS.
            """);
        Assert.Equal(" CLASS", terminal.Last.Line(3));
    }

    /// <summary>SET screen-name ATTRIBUTE: the attribute is on for the item from the statement on (§2023:14.9.39.4 GR11), so the next DISPLAY shows the item
    /// highlighted, and the item the statement does not name is shown as its entry describes it.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task SetAttribute_TurnsAnAttributeOfAScreenItemOn(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SATR", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            SCREEN SECTION.
            01 S1.
               05 FLD LINE 1 COLUMN 1 VALUE "X".
               05 OTH LINE 1 COLUMN 3 VALUE "Y".
            PROCEDURE DIVISION.
            P1.
                SET FLD ATTRIBUTE HIGHLIGHT ON.
                DISPLAY S1.
                GOBACK.
            """);
        Assert.Equal(ScreenAttributes.Highlight, terminal.Last[1, 1].Attributes);
        Assert.Equal(ScreenAttributes.None, terminal.Last[1, 3].Attributes);
        Assert.Equal("X Y", terminal.Last.Line(1));
    }

    /// <summary>The AT phrase: "The LINE and COLUMN phrases give the position on the terminal display screen at which the screen record associated with screen-name-1 is
    /// to start", and "Each subordinate elementary screen item is located relative to the start of the containing screen record" (§2023:14.9.11.4 GR14). The record
    /// starts at line 3, column 10, so its item at line 2, column 3 is shown at line 4, column 12. The operands are data items.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheAtPhrase_PlacesTheScreenRecord(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SATP", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 L PIC 9(2) VALUE 3.
            01 C PIC 9(2) VALUE 10.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 VALUE "AB".
               05 LINE 2 COLUMN 3 VALUE "CD".
            PROCEDURE DIVISION.
            P1.
                DISPLAY S1 AT LINE L COLUMN C.
                GOBACK.
            """);
        Assert.Equal("", terminal.Last.Line(1));
        Assert.Equal("         AB", terminal.Last.Line(3));
        Assert.Equal("           CD", terminal.Last.Line(4));
    }

    /// <summary>A DISPLAY that is unsuccessful and has no ON EXCEPTION phrase: "If there is no applicable WHEN phrase and there is an applicable USE declarative, control
    /// is transferred to the declarative", and afterwards "to the end of the DISPLAY statement and the NOT ON EXCEPTION phrase, if specified, is ignored"
    /// (§2023:14.9.11.4 GR18 b). The statement after the DISPLAY runs.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnUnsuccessfulDisplayWithoutOnException_RunsTheDeclarative_AndIgnoresNotOnException(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SUSE", ">>TURN EC-SCREEN-LINE-NUMBER CHECKING ON\n" + Head + """
            01 USED PIC X(3) VALUE "NO ".
            01 AFTER-IT PIC X(3) VALUE "NO ".
            SCREEN SECTION.
            01 S1.
               05 LINE 30 COLUMN 1 VALUE "LOW".
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(3) FROM USED.
               05 LINE 7 COLUMN 1 PIC X(3) FROM AFTER-IT.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION CONDITION EC-SCREEN-LINE-NUMBER.
            D1P.
                MOVE "YES" TO USED.
            END DECLARATIVES.
            M1 SECTION.
            P1.
                DISPLAY S1
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-DISPLAY.
                MOVE "YES" TO AFTER-IT.
                DISPLAY R1.
                GOBACK.
            """);
        Assert.Equal("???", terminal.Last.Line(5));
        Assert.Equal("YES", terminal.Last.Line(6));
        Assert.Equal("YES", terminal.Last.Line(7));
    }

    /// <summary>Inconsistent data that remains, with no ON EXCEPTION phrase and no exception processing procedure. Under checking EC-DATA-INCOMPATIBLE exists and
    /// "execution continues as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.9.1.4 GR25 c 1): the run unit ends abnormally and names the condition.
    /// Without checking the condition does not exist, so "control is transferred to the end of the ACCEPT statement and the NOT ON EXCEPTION phrase, if specified, is
    /// ignored" (GR25 c 2): the program goes on with CRT status 8001 (§2023:9.2.3).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task InconsistentDataWithNoHandler_IsFatalUnderChecking_AndGoesOnWithoutIt(string backend)
    {
        const string program = """
            01 N PIC 9(3) VALUE 7.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(3) USING N.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                DISPLAY R1.
                GOBACK.
            """;
        (ScriptedTerminal fatal, RunUnitEndedException? ended) = await RunToItsEnd(backend, "SFAT", ">>TURN EC-DATA-INCOMPATIBLE CHECKING ON\n" + Head + program, keys: "1-");
        Assert.NotNull(ended);
        Assert.True(ended.Abnormal, ended.Message);
        Assert.Contains("EC-DATA-INCOMPATIBLE", ended.Message, StringComparison.Ordinal);
        Assert.DoesNotContain("8001", Shown(fatal, 7, 1, 4));

        ScriptedTerminal plain = await Run(backend, "SFAP", Head + program, keys: "1-");
        Assert.Equal("???", plain.Last.Line(5));
        Assert.Equal("8001", plain.Last.Line(7));
    }

    /// <summary>An ACCEPT whose input ends before a terminator key has CRT status 9001 and, under checking, EC-SCREEN-IMP (docs/conformance, DOC-A.1-41 and
    /// DOC-A.1-100). The condition is nonfatal: with no ON EXCEPTION phrase and no exception processing procedure, "If the EC-DATA-INCOMPATIBLE exception condition
    /// does not exist, control is transferred to the end of the ACCEPT statement and the NOT ON EXCEPTION phrase, if specified, is ignored" (§2023:14.9.1.4
    /// GR25 c 2). The program goes on: EXCEPTION-STATUS names the condition, the CRT status item holds 9001, and neither phrase ran.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnAcceptWhoseInputEnds_SetsEcScreenImp_AndGoesOnWhenNothingTakesIt(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SIMP", ">>TURN EC-SCREEN-IMP CHECKING ON\n" + Head + """
            01 A PIC X(2) VALUE "AB".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(2) USING A.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(31) FROM EC-NAME.
               05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
                DISPLAY R1.
                GOBACK.
            """);
        Assert.Equal("???", terminal.Last.Line(5));
        Assert.Equal("EC-SCREEN-IMP", terminal.Last.Line(6));
        Assert.Equal("9001", terminal.Last.Line(7));
    }

    /// <summary>EC-SCREEN-IMP with an exception processing procedure and no ON EXCEPTION phrase: "control is transferred to that declarative. If control is returned
    /// from the declarative, control is transferred to the end of the ACCEPT statement" (§2023:14.9.1.4 GR25 b 2). The condition is nonfatal, so control is
    /// returned: the statement after the ACCEPT runs, and the NOT ON EXCEPTION phrase, which follows only a successful completion (GR24), does not. With the ON EXCEPTION phrase, the phrase takes the condition and the procedure does not
    /// run (GR25 a).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task EcScreenImp_RunsTheDeclarativeAndGoesOn_OrTakesOnException(string backend)
    {
        const string data = """
            01 USED PIC X(3) VALUE "NO ".
            01 AFTER-IT PIC X(3) VALUE "NO ".
            01 A PIC X(2) VALUE "AB".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(2) USING A.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(3) FROM USED.
               05 LINE 7 COLUMN 1 PIC X(3) FROM AFTER-IT.
               05 LINE 8 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION CONDITION EC-SCREEN-IMP.
            D1P.
                MOVE "YES" TO USED.
            END DECLARATIVES.
            M1 SECTION.
            P1.

            """;
        const string end = """
                MOVE "YES" TO AFTER-IT.
                DISPLAY R1.
                GOBACK.
            """;
        ScriptedTerminal procedure = await Run(backend, "SIMD", ">>TURN EC-SCREEN-IMP CHECKING ON\n" + Head + data + """
                ACCEPT S1
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.

            """ + end);
        Assert.Equal(["???", "YES", "YES", "9001"], [procedure.Last.Line(5), procedure.Last.Line(6), procedure.Last.Line(7), procedure.Last.Line(8)]);

        ScriptedTerminal phrase = await Run(backend, "SIMX", ">>TURN EC-SCREEN-IMP CHECKING ON\n" + Head + data + """
                ACCEPT S1
                    ON EXCEPTION MOVE "EXC" TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.

            """ + end);
        Assert.Equal(["EXC", "NO", "YES", "9001"], [phrase.Last.Line(5), phrase.Last.Line(6), phrase.Last.Line(7), phrase.Last.Line(8)]);
    }

    /// <summary>The cursor locator as a group of two three-digit items: "The first three characters represent a three-digit number giving the line number" and
    /// "The second three characters represent a three-digit number giving the column number" (§2023:9.2.5). It places the cursor in the second field
    /// (§2023:14.9.1.4 GR18 b) and receives the position the cursor has when the enter key ends the statement (GR23).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheCursorLocator_MayBeAGroupOfLineAndColumn(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SCUG", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                CURSOR IS CUR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CUR.
               05 CUR-LINE PIC 9(3) VALUE 2.
               05 CUR-COL PIC 9(3) VALUE 2.
            01 A PIC X(3) VALUE "AAA".
            01 B PIC X(3) VALUE "BBB".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(3) USING A.
               05 LINE 2 COLUMN 1 PIC X(3) USING B.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM A.
               05 LINE 5 COLUMN 5 PIC X(3) FROM B.
               05 LINE 6 COLUMN 1 PIC 9(3) FROM CUR-LINE.
               05 LINE 6 COLUMN 5 PIC 9(3) FROM CUR-COL.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "Z{Enter}");
        Assert.Equal("AAA BZB", terminal.Last.Text(5, 1, 7));
        Assert.Equal("002 003", terminal.Last.Text(6, 1, 7));
    }

    /// <summary>The phrases of ACCEPT in COBOL 2002 and 2014, whose rules are those of 2023: a function key ends the statement with CRT status 1xxx and takes ON
    /// EXCEPTION (§2002:14.8.1.3 GR25, §2014:14.9.1.3 GR25), the enter key takes NOT ON EXCEPTION with 0000 (§2002:14.8.1.3 GR24, §2014:14.9.1.3 GR24).</summary>
    [Theory]
    [InlineData("csharp", 2002)]
    [InlineData("srm", 2002)]
    [InlineData("cecil", 2002)]
    [InlineData("csharp", 2014)]
    [InlineData("srm", 2014)]
    [InlineData("cecil", 2014)]
    public async Task ThePhrasesOfAccept_AreSelectedAlikeInTheEarlierEditions(string backend, int edition)
    {
        const string program = """
            01 A PIC X(2) VALUE SPACES.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC X(2) USING A.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "ON " TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                DISPLAY R1.
                GOBACK.
            """;
        string year = edition == 2002 ? "A" : "B";
        ScriptedTerminal key = await Run(backend, "SE" + year + "K", Head + program, keys: "{F12}", edition: edition);
        Assert.Equal("ON", key.Last.Line(5));
        Assert.Equal("1012", key.Last.Line(6));

        ScriptedTerminal enter = await Run(backend, "SE" + year + "E", Head + program, keys: "{Enter}", edition: edition);
        Assert.Equal("NOT", enter.Last.Line(5));
        Assert.Equal("0000", enter.Last.Line(6));
    }

    /// <summary>A numeric-edited field the operator does not change. Its positions show the edited characters of the MOVE (§2023:14.9.1.4 GR13), here with check
    /// protection, which are no argument of NUMVAL-C; the field stands for the whole device form of its value (design row I4), so the transfer of GR22 gives the
    /// receiving item the value the item had, the statement ends normally and NOT ON EXCEPTION is taken (GR24).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnUnchangedNumericEditedField_ReturnsTheValueItShows(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SUNC", Head + """
            01 PRICE PIC 9(3)V99 VALUE 12.5.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC **9.99 USING PRICE.
            01 R1.
               05 LINE 5 COLUMN 1 PIC 9(3).99 FROM PRICE.
               05 LINE 6 COLUMN 1 PIC X(4) FROM CRT-ST.
               05 LINE 7 COLUMN 1 PIC X(3) FROM WHICH.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "ON " TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                DISPLAY R1.
                GOBACK.
            """, keys: "{Enter}");
        Assert.Contains("*12.50", Shown(terminal, 1, 1, 6));
        Assert.Equal("012.50", terminal.Last.Text(5, 1, 6));
        Assert.Equal("0000", terminal.Last.Text(6, 1, 4));
        Assert.Equal("NOT", terminal.Last.Text(7, 1, 3));
    }

    /// <summary>Items with TO and no FROM, USING or VALUE clause: "the initial value is as if a MOVE statement were executed with the screen item as the receiving
    /// field", the sending item alphanumeric SPACES for an alphanumeric item and ZEROS for a numeric and a numeric-edited one (§2023:14.9.1.4 GR13). The fields show
    /// spaces, <c>000</c> and the edited zero, and with no key but the terminator each receiving item gets that initial value (GR22).</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task AnItemWithNoSource_StartsAsTheMoveOfItsFigurativeConstant(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SINI", Head + """
            01 A PIC X(3) VALUE "QQQ".
            01 N PIC 9(3) VALUE 7.
            01 P PIC 9(3)V99 VALUE 1.5.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 VALUE "[".
               05 LINE 1 COLUMN 2 PIC X(3) TO A.
               05 LINE 1 COLUMN 5 VALUE "]".
               05 LINE 2 COLUMN 1 PIC 9(3) TO N.
               05 LINE 3 COLUMN 1 PIC ZZ9.99 TO P.
            01 R1.
               05 LINE 5 COLUMN 1 VALUE "[".
               05 LINE 5 COLUMN 2 PIC X(3) FROM A.
               05 LINE 5 COLUMN 5 VALUE "]".
               05 LINE 6 COLUMN 1 PIC 9(3) FROM N.
               05 LINE 7 COLUMN 1 PIC 9(3).99 FROM P.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "{Enter}");
        Assert.Contains("[   ]", Shown(terminal, 1, 1, 5));
        Assert.Contains("000", Shown(terminal, 2, 1, 3));
        Assert.Contains("  0.00", Shown(terminal, 3, 1, 6));
        Assert.Equal("[   ]", terminal.Last.Text(5, 1, 5));
        Assert.Equal("000", terminal.Last.Text(6, 1, 3));
        Assert.Equal("000.00", terminal.Last.Text(7, 1, 6));
    }

    /// <summary>A numeric screen item whose TO item is alphanumeric, which §2023:13.18.56.3 SR1 allows: the field's characters are read by NUMVAL into the screen
    /// item (§2023:14.9.1.4 GR22 a) and the screen item is moved to the receiving item, a numeric integer to an alphanumeric item, aligned at the left and filled
    /// with spaces. <c> 42</c> keyed in the field gives the item <c>042</c>.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task ANumericItem_IsTransferredToAnAlphanumericItemThroughTheScreenItem(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SN2A", Head + """
            01 ALPHA PIC X(5) VALUE "QQQQQ".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(3) TO ALPHA.
            01 R1.
               05 LINE 5 COLUMN 1 VALUE "[".
               05 LINE 5 COLUMN 2 PIC X(5) FROM ALPHA.
               05 LINE 5 COLUMN 7 VALUE "]".
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: " 42{Enter}");
        Assert.Equal("[042  ]", terminal.Last.Text(5, 1, 7));
    }

    /// <summary>Two conditions in one ACCEPT with no ON EXCEPTION phrase and no procedure: an item on a line the terminal does not have
    /// (EC-SCREEN-LINE-NUMBER, §2023:13.18.35.4 GR14, nonfatal) and inconsistent data that remains. "If the EC-DATA-INCOMPATIBLE exception condition exists,
    /// execution continues as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.9.1.4 GR25 c 1): the run unit ends abnormally by that condition,
    /// though the other was detected first.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task InconsistentDataIsFatal_ThoughANonfatalScreenConditionWasDetectedFirst(string backend)
    {
        (_, RunUnitEndedException? ended) = await RunToItsEnd(backend, "STWO", ">>TURN EC-SCREEN-LINE-NUMBER EC-DATA-INCOMPATIBLE CHECKING ON\n" + Head + """
            01 N PIC 9(3) VALUE 7.
            SCREEN SECTION.
            01 S1.
               05 LINE 30 COLUMN 1 VALUE "LOW".
               05 LINE 1 COLUMN 1 PIC 9(3) USING N.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                GOBACK.
            """, keys: "1-");
        Assert.NotNull(ended);
        Assert.True(ended.Abnormal, ended.Message);
        Assert.Contains("EC-DATA-INCOMPATIBLE", ended.Message, StringComparison.Ordinal);
    }

    /// <summary>A numeric field is transferred "as though the following statement were executed: COMPUTE receiving-field = FUNCTION NUMVAL (screen-item)"
    /// (§2023:14.9.1.4 GR22 a; b with NUMVAL-C for a numeric-edited item), so a value that does not fit the receiving item is that statement's size error: "if the
    /// result of the arithmetic statement is a value further from zero than permitted for the associated resultant data item, the EC-SIZE-TRUNCATION exception
    /// condition is set to exist" "and processing proceeds as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.7.5). Under checking, with no
    /// procedure for the condition, the run unit ends abnormally by it. The ON EXCEPTION phrase of the ACCEPT does not take it: the phrase is for an unsuccessful
    /// completion, a function key and the EC-SCREEN conditions (GR25). Without checking the condition is not raised (§2023:14.6.13.1.1), and the receiving item
    /// holds what the same COMPUTE written in the program stores.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task ASizeErrorOfAFieldsTransfer_IsFatalUnderChecking_AndIsTheComputesResultWithoutIt(string backend)
    {
        const string program = """
            01 N PIC 9(3) VALUE 7.
            01 E PIC 9(3) VALUE 8.
            01 M PIC 9(3) VALUE 9.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(5) TO N.
               05 LINE 2 COLUMN 1 PIC ZZZZ9 TO E.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC 9(3) FROM N.
               05 LINE 6 COLUMN 5 PIC 9(3) FROM E.
               05 LINE 6 COLUMN 9 PIC 9(3) FROM M.
               05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "EXC" TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                COMPUTE M = FUNCTION NUMVAL("12345").
                DISPLAY R1.
                GOBACK.
            """;
        foreach ((string stem, string keys) in new[] { ("SSZN", "12345{Enter}"), ("SSZE", "{Tab}12345{Enter}") })
        {
            (ScriptedTerminal fatal, RunUnitEndedException? ended) =
                await RunToItsEnd(backend, stem, ">>TURN EC-SIZE-TRUNCATION CHECKING ON\n" + Head + program, keys: keys);
            Assert.NotNull(ended);
            Assert.True(ended.Abnormal, ended.Message);
            Assert.Contains("EC-SIZE-TRUNCATION", ended.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("EXC", Shown(fatal, 5, 1, 3));
            Assert.DoesNotContain("NOT", Shown(fatal, 5, 1, 3));
        }

        ScriptedTerminal plain = await Run(backend, "SSZP", Head + program, keys: "12345{Tab}12345{Enter}");
        Assert.Equal("NOT", plain.Last.Line(5));
        Assert.Equal(plain.Last.Text(6, 9, 3), plain.Last.Text(6, 1, 3));
        Assert.Equal(plain.Last.Text(6, 9, 3), plain.Last.Text(6, 5, 3));
        Assert.Equal("0000", plain.Last.Line(7));
    }

    /// <summary>The size error of a field's transfer with an exception processing procedure: "If checking for the exception condition is enabled and there is an
    /// applicable USE statement in the source unit that specifies the exception-name associated with the exception condition or an exception-name of a higher level
    /// in the same hierarchy, the associated declarative is executed" (§2023:14.6.13.1.3 item 5). The procedure sees EC-SIZE-TRUNCATION and the CRT status of the
    /// key that ended the statement, which is stored before any phrase or procedure runs (§2023:14.9.1.4 GR23), and resumes at the next statement. The receiving
    /// item is unchanged, the field after it is transferred (design section 4.3 step 5), and neither phrase of the ACCEPT ran: the statement was interrupted, and
    /// the phrases do not take the condition.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task ASizeErrorOfAFieldsTransfer_RunsItsProcedure_LeavesTheItemUnchanged_AndRunsNoPhrase(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SSZD", ">>TURN EC-ALL CHECKING ON\n" + Head + """
            01 SEEN-ST PIC X(4) VALUE "----".
            01 N PIC 9(3) VALUE 7.
            01 T PIC X(2) VALUE "ab".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(5) TO N.
               05 LINE 2 COLUMN 1 PIC X(2) USING T.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 6 COLUMN 1 PIC 9(3) FROM N.
               05 LINE 6 COLUMN 5 PIC X(2) FROM T.
               05 LINE 7 COLUMN 1 PIC X(31) FROM EC-NAME.
               05 LINE 8 COLUMN 1 PIC X(4) FROM SEEN-ST.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION CONDITION EC-SIZE.
            D1P.
                MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
                MOVE CRT-ST TO SEEN-ST.
                RESUME AT NEXT STATEMENT.
            END DECLARATIVES.
            M1 SECTION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "EXC" TO WHICH
                    NOT ON EXCEPTION MOVE "NOT" TO WHICH
                END-ACCEPT.
                DISPLAY R1.
                GOBACK.
            """, keys: "12345{Tab}xy{Enter}");
        Assert.Equal("???", terminal.Last.Line(5));
        Assert.Equal("007 xy", terminal.Last.Line(6));
        Assert.Equal("EC-SIZE-TRUNCATION", terminal.Last.Line(7));
        Assert.Equal("0000", terminal.Last.Line(8));
    }

    /// <summary>A size error and inconsistent data in one ACCEPT whose input ends, both checked, with an ON EXCEPTION phrase. The phrase takes the unsuccessful
    /// completion (§2023:14.9.1.4 GR25 a) and does not take the size error, which "proceeds as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.7.5):
    /// the statement raises the size error (design row U7), so the run unit ends abnormally by it and the phrase does not hide it.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task ASizeErrorIsRaised_ThoughInconsistentDataRemainsInAnotherField(string backend)
    {
        (_, RunUnitEndedException? ended) = await RunToItsEnd(backend, "SSZ2", ">>TURN EC-SIZE-TRUNCATION EC-DATA-INCOMPATIBLE CHECKING ON\n" + Head + """
            01 N PIC 9(3) VALUE 7.
            01 K PIC 9(3) VALUE 8.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(5) TO N.
               05 LINE 2 COLUMN 1 PIC 9(3) USING K.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1
                    ON EXCEPTION MOVE "EXC" TO WHICH
                END-ACCEPT.
                GOBACK.
            """, keys: "12345{Tab}1-");
        Assert.NotNull(ended);
        Assert.True(ended.Abnormal, ended.Message);
        Assert.Contains("EC-SIZE-TRUNCATION", ended.Message, StringComparison.Ordinal);
    }

    /// <summary>Each back end at each edition that has the screen section.</summary>
    public static TheoryData<string, int> BackEndsAndEditions
    {
        get
        {
            var data = new TheoryData<string, int>();
            foreach (string backend in CilWitness.All.Select(BackendNames.Of))
                foreach (int edition in new[] { 2002, 2014, 2023 })
                    data.Add(backend, edition);
            return data;
        }
    }

    /// <summary>The attributes of each screen the terminal was asked to present, at one position.</summary>
    private static ScreenAttributes[] AttributesAt(ScriptedTerminal terminal, int line, int column) =>
        [.. terminal.Presented.Select(screen => screen[line, column].Attributes)];

    /// <summary>The attributes of a screen item of a recursive program are static: "screen item attributes in a source element that is not an initial program are
    /// treated as static items", and "For static items that are not object data, there is one copy in a run unit" (§2023:8.6.4). The first activation shows the item,
    /// turns REVERSE-VIDEO on and calls the program again; the second activation, active at the same time, shows the item with "The latest settings of the
    /// attributes" (§2023:14.9.39.4 GR11). After CANCEL the program's static data is in the initial state, in which "The attributes of screen items are set as
    /// specified in the screen description entry" (§2023:14.6.2.3.2), and so is the count in working storage beside them: the next first activation shows the
    /// item with no attribute and the count 1.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task TheAttributesOfARecursiveProgram_AreOneCopyForEveryActivation_AndInitialAfterCancel(string backend, int edition)
    {
        ScriptedTerminal terminal = await Run(backend, "SREC" + edition, """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            PROCEDURE DIVISION.
            P1.
                CALL "PROGIDR".
                CANCEL "PROGIDR".
                CALL "PROGIDR".
                GOBACK.
            END PROGRAM PROGID.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDR IS RECURSIVE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CNT PIC 9 VALUE 0.
            SCREEN SECTION.
            01 S1.
               05 FLD LINE 1 COLUMN 1 VALUE "X".
               05 LINE 1 COLUMN 3 PIC 9 FROM CNT.
            PROCEDURE DIVISION.
            P1.
                ADD 1 TO CNT.
                DISPLAY S1.
                IF CNT = 1
                    SET FLD ATTRIBUTE REVERSE-VIDEO ON
                    CALL "PROGIDR"
                END-IF.
                EXIT PROGRAM.
            END PROGRAM PROGIDR.
            """, edition: edition);
        Assert.Equal(["X 1", "X 2", "X 1", "X 2"], terminal.Presented.Select(screen => screen.Line(1)));
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.ReverseVideo, ScreenAttributes.None, ScreenAttributes.ReverseVideo], AttributesAt(terminal, 1, 1));
    }

    /// <summary>The attributes of a screen item of a function are static as its working storage is (§2023:8.6.4; §2023:13.5.4 GR1 names the function), and static
    /// data is placed in the initial state "The first time the function, method, or program in which it is described is activated in a run unit"
    /// (§2023:14.6.2.3.2). The function shows its item and then turns UNDERLINE on: its first activation shows the item as its entry describes it, the second
    /// with the latest setting (§2023:14.9.39.4 GR11) and the count 2.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task TheAttributesOfAFunction_AreLastUsedAtItsNextActivation(string backend, int edition)
    {
        ScriptedTerminal terminal = await Run(backend, "SFUN" + edition, """
            IDENTIFICATION DIVISION.
            FUNCTION-ID. PROGIDF.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CNT PIC 9 VALUE 0.
            LINKAGE SECTION.
            01 R PIC 9.
            SCREEN SECTION.
            01 S1.
               05 FLD LINE 1 COLUMN 1 VALUE "X".
               05 LINE 1 COLUMN 3 PIC 9 FROM CNT.
            PROCEDURE DIVISION RETURNING R.
            P1.
                ADD 1 TO CNT.
                DISPLAY S1.
                SET FLD ATTRIBUTE UNDERLINE ON.
                MOVE CNT TO R.
                GOBACK.
            END FUNCTION PROGIDF.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                FUNCTION PROGIDF.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 N PIC 9.
            PROCEDURE DIVISION.
            P1.
                COMPUTE N = PROGIDF.
                COMPUTE N = PROGIDF.
                GOBACK.
            END PROGRAM PROGID.
            """, edition: edition);
        Assert.Equal(["X 1", "X 2"], terminal.Presented.Select(screen => screen.Line(1)));
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.Underline], AttributesAt(terminal, 1, 1));
    }

    /// <summary>Static data is placed in the initial state "The first time the program in which it is described is activated after the execution of an activating
    /// statement referencing a program that possesses the initial attribute and directly or indirectly contains the program" (§2023:14.6.2.3.2, case 2), and in
    /// the initial state "The attributes of screen items are set as specified in the screen description entry". The program contained in an initial program
    /// keeps its REVERSE-VIDEO setting between its two activations within one activation of the container, and starts without it at the next activation of the
    /// container, as its count does. (A recursive program is not contained in an initial one, §2023:11.10.3 SR6.)</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheAttributesOfAProgramInAnInitialProgram_AreInitialAtEachActivationOfTheContainer(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SICP", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            PROCEDURE DIVISION.
            P1.
                CALL "PROGIDI".
                CALL "PROGIDI".
                GOBACK.
            END PROGRAM PROGID.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDI IS INITIAL.
            PROCEDURE DIVISION.
            P1.
                CALL "PROGIDR".
                CALL "PROGIDR".
                EXIT PROGRAM.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDR.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CNT PIC 9 VALUE 0.
            SCREEN SECTION.
            01 S1.
               05 FLD LINE 1 COLUMN 1 VALUE "X".
               05 LINE 1 COLUMN 3 PIC 9 FROM CNT.
            PROCEDURE DIVISION.
            P1.
                ADD 1 TO CNT.
                DISPLAY S1.
                SET FLD ATTRIBUTE REVERSE-VIDEO ON.
                EXIT PROGRAM.
            END PROGRAM PROGIDR.
            END PROGRAM PROGIDI.
            """);
        Assert.Equal(["X 1", "X 2", "X 1", "X 2"], terminal.Presented.Select(screen => screen.Line(1)));
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.ReverseVideo, ScreenAttributes.None, ScreenAttributes.ReverseVideo], AttributesAt(terminal, 1, 1));
    }

    /// <summary>A GLOBAL screen record of a recursive program is one record for the program and the programs it contains (§2023:13.18.27.4 GR2), and its attributes
    /// are one copy in the run unit (§2023:8.6.4): the attribute the contained program turns on during the first activation of its container is on when the
    /// second activation of the container shows the record.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheAttributesOfAGlobalRecordOfARecursiveProgram_AreTheOnesItsContainedProgramSet(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SGRC", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID IS RECURSIVE.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 CNT PIC 9 VALUE 0.
            SCREEN SECTION.
            01 S1 GLOBAL.
               05 FLD LINE 1 COLUMN 1 VALUE "X".
               05 LINE 1 COLUMN 3 PIC 9 FROM CNT.
            PROCEDURE DIVISION.
            P1.
                ADD 1 TO CNT.
                DISPLAY S1.
                IF CNT = 1
                    CALL "PROGIDN"
                    CALL "PROGID"
                END-IF.
                GOBACK.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDN.
            PROCEDURE DIVISION.
            P1.
                SET FLD ATTRIBUTE BLINK ON.
                EXIT PROGRAM.
            END PROGRAM PROGIDN.
            END PROGRAM PROGID.
            """);
        Assert.Equal(["X 1", "X 2"], terminal.Presented.Select(screen => screen.Line(1)));
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.Blink], AttributesAt(terminal, 1, 1));
    }

    /// <summary>The attributes of the screen items of a factory and of an instance are object data: "In the factory object of a given class, there is one copy of
    /// each static item" and "In each instance object of a given class, there is one copy of each static item" (§2023:8.6.4), and a new object has them as the
    /// entries describe them (§2023:14.6.2.4). The factory's UNDERLINE is on at the next invocation of its method. The first object's HIGHLIGHT is on when that
    /// object shows its record again, and the second object, created after it was set, shows its own record without it.</summary>
    [Theory]
    [MemberData(nameof(BackEnds))]
    public async Task TheAttributesOfAFactoryAndOfEachObject_AreTheirOwn(string backend)
    {
        ScriptedTerminal terminal = await Run(backend, "SOBJ", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGID.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PROGIDC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O1 USAGE OBJECT REFERENCE PROGIDC.
            01 O2 USAGE OBJECT REFERENCE PROGIDC.
            PROCEDURE DIVISION.
            P1.
                INVOKE PROGIDC "FSHOW".
                INVOKE PROGIDC "FSHOW".
                INVOKE PROGIDC "NEW" RETURNING O1.
                INVOKE O1 "SHOW".
                INVOKE PROGIDC "NEW" RETURNING O2.
                INVOKE O2 "SHOW".
                INVOKE O1 "SHOW".
                GOBACK.
            END PROGRAM PROGID.
            IDENTIFICATION DIVISION.
            CLASS-ID. PROGIDC INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            FACTORY.
            DATA DIVISION.
            SCREEN SECTION.
            01 FS.
               05 FF LINE 1 COLUMN 1 VALUE "F".
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. FSHOW.
            PROCEDURE DIVISION.
            P1.
                DISPLAY FS.
                SET FF ATTRIBUTE UNDERLINE ON.
            END METHOD FSHOW.
            END FACTORY.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            SCREEN SECTION.
            01 OS.
               05 OFLD LINE 2 COLUMN 1 VALUE "O".
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. SHOW.
            PROCEDURE DIVISION.
            P1.
                DISPLAY OS.
                SET OFLD ATTRIBUTE HIGHLIGHT ON.
            END METHOD SHOW.
            END OBJECT.
            END CLASS PROGIDC.
            """);
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.Underline], AttributesAt(terminal, 1, 1)[..2]);
        Assert.Equal([ScreenAttributes.None, ScreenAttributes.None, ScreenAttributes.Highlight], AttributesAt(terminal, 2, 1)[2..]);
    }
}
