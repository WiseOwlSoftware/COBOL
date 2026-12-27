// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// The transfer of a numeric or numeric-edited screen item to its TO or USING item by an ACCEPT screen statement, "as though the following statement were executed:
/// COMPUTE receiving-field = FUNCTION NUMVAL (screen-item)", or NUMVAL-C (§2023:14.9.1.4 GR22 a, b; §2014:14.9.1.3 GR22; §2002:14.8.1.3 GR22): the size error of
/// that COMPUTE and the currency string of that NUMVAL-C. Compiled programs, run on each back end at each edition that has the module, as
/// <see cref="ScreenProgramTests"/> runs them.
/// </summary>
public sealed class ScreenTransferTests
{
    /// <summary>Each back end at each edition whose text has the screen module.</summary>
    public static TheoryData<string, int> BackEndsAndEditions
    {
        get
        {
            var data = new TheoryData<string, int>();
            foreach (string backend in CilWitness.All.Select(BackendNames.Of))
                foreach (int edition in (int[])[2002, 2014, 2023])
                    data.Add(backend, edition);
            return data;
        }
    }

    private static string Stem(string test, int edition) => $"{test}{edition % 100:00}";

    // ── The size error of the COMPUTE (§2023:14.7.5, §2014:14.7.4, §2002:14.6.4) ──────────────────────────────────────────────────────────────

    /// <summary>A field of five digits whose receiving item holds three, and a second field after it. The declarative records the condition and resumes after the
    /// ACCEPT.</summary>
    private const string Shorter = """
        01 N PIC 9(3) VALUE 7.
        01 AFTER-IT PIC X(3) VALUE "ooo".
        SCREEN SECTION.
        01 S1.
           05 LINE 1 COLUMN 1 PIC 9(5) TO N.
           05 LINE 2 COLUMN 1 PIC X(3) USING AFTER-IT.
        01 R1.
           05 LINE 5 COLUMN 1 PIC 9(3) FROM N.
           05 LINE 6 COLUMN 1 PIC X(3) FROM AFTER-IT.
           05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
           05 LINE 8 COLUMN 1 PIC X(3) FROM WHICH.
           05 LINE 9 COLUMN 1 PIC X(31) FROM EC-NAME.
        PROCEDURE DIVISION.

        """;

    private const string Declarative = """
        DECLARATIVES.
        D1 SECTION.
            USE AFTER EXCEPTION CONDITION EC-ALL.
        D1P.
            MOVE FUNCTION EXCEPTION-STATUS TO EC-NAME.
            RESUME NEXT STATEMENT.
        END DECLARATIVES.
        M1 SECTION.

        """;

    private const string AcceptWithBothPhrases = """
        P1.
            ACCEPT S1
                ON EXCEPTION MOVE "EXC" TO WHICH
                NOT ON EXCEPTION MOVE "NOT" TO WHICH
            END-ACCEPT.
            DISPLAY R1.
            GOBACK.
        """;

    /// <summary>"if the result of the arithmetic statement is a value further from zero than permitted for the associated resultant data item, the
    /// EC-SIZE-TRUNCATION exception condition is set to exist" (§2023:14.7.5): 12345 in an item of three digits, under checking. The receiving item keeps 7, the
    /// declarative for the condition runs and names it, and neither phrase of the ACCEPT runs: ON EXCEPTION is for an unsuccessful completion, a function key and an
    /// EC-SCREEN condition (§2023:14.9.1.4 GR25), and a statement a fatal condition interrupts has no successful completion (GR24). The field after it is
    /// transferred, and the CRT status is the enter key's (§2023:9.2.3), stored before the condition is raised (design rows U7 and U13).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task UnderChecking_AValueTheReceivingItemCannotHold_SetsTheSizeCondition_AndLeavesTheItem(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("TSC", edition),
            ">>TURN EC-SIZE-TRUNCATION CHECKING ON\n" + ScreenProgramTests.Head + Shorter + Declarative + AcceptWithBothPhrases, keys: "12345{Tab}XYZ{Enter}", edition);
        Assert.Equal("007", terminal.Last.Line(5));
        Assert.Equal("XYZ", terminal.Last.Line(6));
        Assert.Equal("0000", terminal.Last.Line(7));
        Assert.Equal("???", terminal.Last.Line(8));
        Assert.Equal("EC-SIZE-TRUNCATION", terminal.Last.Line(9));
    }

    /// <summary>The same keys without checking: the condition does not exist (§2023:14.6.13.1.1), the receiving item holds the low-order digits of the value, which
    /// is what a COMPUTE without the phrase stores then (docs/conformance/7/DOC-A.1-70.md), and the statement completes normally: NOT ON EXCEPTION (GR24).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task WithoutChecking_TheValueIsStoredAsAComputeStoresIt_AndTheStatementCompletes(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("TSP", edition),
            ScreenProgramTests.Head + Shorter + Declarative + AcceptWithBothPhrases, keys: "12345{Tab}XYZ{Enter}", edition);
        Assert.Equal("345", terminal.Last.Line(5));
        Assert.Equal("XYZ", terminal.Last.Line(6));
        Assert.Equal("0000", terminal.Last.Line(7));
        Assert.Equal("NOT", terminal.Last.Line(8));
        Assert.Equal("", terminal.Last.Line(9));
    }

    /// <summary>Checking of another condition is no checking of this one: the item is stored as without checking and nothing is raised.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task UnderCheckingOfAnotherCondition_TheValueIsStored_AndNothingIsRaised(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("TSO", edition),
            ">>TURN EC-DATA-INCOMPATIBLE EC-SCREEN CHECKING ON\n" + ScreenProgramTests.Head + Shorter + Declarative + AcceptWithBothPhrases, keys: "12345{Enter}", edition);
        Assert.Equal("345", terminal.Last.Line(5));
        Assert.Equal("NOT", terminal.Last.Line(8));
        Assert.Equal("", terminal.Last.Line(9));
    }

    /// <summary>With no procedure for the condition "processing proceeds as specified in 14.6.13.1.3, Fatal exception conditions" (§2023:14.7.5): the run unit ends
    /// abnormally and names the condition, with the ON EXCEPTION phrase written or not, since the rules of the ACCEPT do not give that phrase a size error
    /// (§2023:14.6.13.1.3 item 1).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task UnderChecking_WithNoProcedure_TheSizeConditionEndsTheRunUnit_WhateverThePhrases(string backend, int edition)
    {
        const string bare = """
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """;
        foreach ((string test, string procedure) in ((string, string)[])[("TFP", AcceptWithBothPhrases), ("TFB", bare)])
        {
            (ScriptedTerminal terminal, RunUnitEndedException? ended) = await ScreenProgramTests.RunToItsEnd(backend, Stem(test, edition),
                ">>TURN EC-SIZE CHECKING ON\n" + ScreenProgramTests.Head + Shorter + procedure, keys: "12345{Enter}", edition);
            Assert.NotNull(ended);
            Assert.True(ended.Abnormal, ended.Message);
            Assert.Contains("EC-SIZE-TRUNCATION", ended.Message, StringComparison.Ordinal);
            // R1 was never shown: the statement after the ACCEPT did not run.
            Assert.DoesNotContain("EXC", ScreenProgramTests.Shown(terminal, 8, 1, 3));
            Assert.DoesNotContain("NOT", ScreenProgramTests.Shown(terminal, 8, 1, 3));
        }
    }

    /// <summary>A function key ends the ACCEPT and the fields are transferred (§2023:14.9.1.4 GR22: "a terminator key or a user-defined or context-dependent function
    /// key"). Under checking the size condition is raised and the CRT status is the key's, 1003 (§2023:9.2.3; design row I9); without checking the key alone
    /// selects ON EXCEPTION (GR25).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task AFunctionKey_GivesItsCrtStatus_WithTheSizeConditionAndWithoutIt(string backend, int edition)
    {
        string program = ScreenProgramTests.Head + Shorter + Declarative + AcceptWithBothPhrases;
        ScriptedTerminal check = await ScreenProgramTests.Run(backend, Stem("TKC", edition), ">>TURN EC-SIZE CHECKING ON\n" + program, keys: "12345{F3}", edition);
        Assert.Equal("007", check.Last.Line(5));
        Assert.Equal("1003", check.Last.Line(7));
        Assert.Equal("???", check.Last.Line(8));
        Assert.Equal("EC-SIZE-TRUNCATION", check.Last.Line(9));

        ScriptedTerminal plain = await ScreenProgramTests.Run(backend, Stem("TKP", edition), program, keys: "12345{F3}", edition);
        Assert.Equal("345", plain.Last.Line(5));
        Assert.Equal("1003", plain.Last.Line(7));
        Assert.Equal("EXC", plain.Last.Line(8));
        Assert.Equal("", plain.Last.Line(9));
    }

    /// <summary>A size error in one field and inconsistent data that remains in another (§2023:14.9.1.4 GR21), both under checking. One condition is raised, the size
    /// condition, which no phrase of the ACCEPT takes (design row U7); the CRT status says the inconsistent data, 8001 (§2023:9.2.3). Neither receiving item is
    /// changed.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task ASizeErrorAndInconsistentData_RaiseTheSizeCondition_WithCrtStatus8001(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("TSI", edition), ">>TURN EC-SIZE EC-DATA-INCOMPATIBLE CHECKING ON\n" + ScreenProgramTests.Head + """
            01 N PIC 9(3) VALUE 7.
            01 M PIC 9(3) VALUE 8.
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9(5) TO N.
               05 LINE 2 COLUMN 1 PIC 9(3) TO M.
            01 R1.
               05 LINE 5 COLUMN 1 PIC 9(3) FROM N.
               05 LINE 6 COLUMN 1 PIC 9(3) FROM M.
               05 LINE 7 COLUMN 1 PIC X(4) FROM CRT-ST.
               05 LINE 8 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 9 COLUMN 1 PIC X(31) FROM EC-NAME.
            PROCEDURE DIVISION.

            """ + Declarative + AcceptWithBothPhrases, keys: "12345{Tab}1-", edition);
        Assert.Equal("007", terminal.Last.Line(5));
        Assert.Equal("008", terminal.Last.Line(6));
        Assert.Equal("8001", terminal.Last.Line(7));
        Assert.Equal("???", terminal.Last.Line(8));
        Assert.Equal("EC-SIZE-TRUNCATION", terminal.Last.Line(9));
    }

    /// <summary>A receiving item a COMPUTE does not take, here an alphanumeric one: the COMPUTE stores into the item of the screen item's own description and a
    /// MOVE takes that to the receiving item (design section 2.8). The field <c>9.9</c> holds three characters, so 999 can be keyed, and the item of that PICTURE
    /// holds 9.9 at most: under checking the size condition exists and the MOVE is not executed, so the receiving item keeps its content; a value that fits is
    /// moved; without checking the MOVE takes what the COMPUTE stored, the low-order digit (docs/conformance/7/DOC-A.1-70.md).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task AReceivingItemComputeDoesNotTake_IsMovedTo_OnlyWhenTheComputeHasNoSizeError(string backend, int edition)
    {
        string program = ScreenProgramTests.Head + """
            01 X PIC X(5) VALUE "KEEP".
            SCREEN SECTION.
            01 S1.
               05 LINE 1 COLUMN 1 PIC 9.9 TO X.
            01 R1.
               05 LINE 5 COLUMN 1 PIC X(5) FROM X.
               05 LINE 8 COLUMN 1 PIC X(3) FROM WHICH.
               05 LINE 9 COLUMN 1 PIC X(31) FROM EC-NAME.
            PROCEDURE DIVISION.

            """ + Declarative + AcceptWithBothPhrases;
        const string checking = ">>TURN EC-SIZE-TRUNCATION CHECKING ON\n";

        ScriptedTerminal error = await ScreenProgramTests.Run(backend, Stem("TME", edition), checking + program, keys: "999{Enter}", edition);
        Assert.Equal("KEEP", error.Last.Line(5));
        Assert.Equal("???", error.Last.Line(8));
        Assert.Equal("EC-SIZE-TRUNCATION", error.Last.Line(9));

        ScriptedTerminal fits = await ScreenProgramTests.Run(backend, Stem("TMF", edition), checking + program, keys: "1.5{Enter}", edition);
        Assert.Equal("1.5", fits.Last.Line(5));
        Assert.Equal("NOT", fits.Last.Line(8));
        Assert.Equal("", fits.Last.Line(9));

        ScriptedTerminal plain = await ScreenProgramTests.Run(backend, Stem("TMP", edition), program, keys: "999{Enter}", edition);
        Assert.Equal("9.0", plain.Last.Line(5));
        Assert.Equal("NOT", plain.Last.Line(8));
        Assert.Equal("", plain.Last.Line(9));
    }

    // ── The currency string of NUMVAL-C (§2023:15.68.3 AR3, AR4 a; §2023:12.3.7.4 GR13) ──────────────────────────────────────────────────────────

    /// <summary>A compilation unit with two currency strings, a numeric-edited item for each symbol, and one whose PICTURE has no currency symbol.</summary>
    private const string TwoCurrencies = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PROGID.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "F"
            CURRENCY SIGN IS "$".
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WHICH PIC X(3) VALUE "???".
        01 W4 PIC 9(5)V99 VALUE 1234.5.
        01 W5 PIC 9(5)V99 VALUE 22.75.
        01 W6 PIC 9(5)V99 VALUE 3.
        SCREEN SECTION.
        01 S1.
           05 LINE 1 COLUMN 1 PIC F99,999.99 USING W4.
           05 LINE 2 COLUMN 1 PIC $99,999.99 USING W5.
           05 LINE 3 COLUMN 1 PIC 99,999.99 USING W6.
        01 R1.
           05 LINE 5 COLUMN 1 PIC 9(5).99 FROM W4.
           05 LINE 6 COLUMN 1 PIC 9(5).99 FROM W5.
           05 LINE 7 COLUMN 1 PIC 9(5).99 FROM W6.
           05 LINE 8 COLUMN 1 PIC X(3) FROM WHICH.
        PROCEDURE DIVISION.
        P1.
            ACCEPT S1
                ON EXCEPTION MOVE "EXC" TO WHICH
                NOT ON EXCEPTION MOVE "NOT" TO WHICH
            END-ACCEPT.
            DISPLAY R1.
            GOBACK.
        """;

    /// <summary>"The CURRENCY SIGN clause is used to specify a currency string that is placed into numeric-edited data items when they are used as receiving items and
    /// de-edited from the data item" (§2023:12.3.7.4 GR13): each item shows the string of its own PICTURE symbol, and the transfer reads the number beside that
    /// string. A unit with two CURRENCY SIGN clauses is legal source (§2023:12.3.7.2), whose screen items the compiler transfers; the rule that a NUMVAL-C without
    /// argument-2 needs one currency string (§2023:15.68.3 AR3) is of a function-identifier the program writes.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task ANumericEditedField_IsReadWithTheCurrencyStringOfItsOwnPicture(string backend, int edition)
    {
        ScriptedTerminal keyed = await ScreenProgramTests.Run(backend, Stem("TCK", edition), TwoCurrencies,
            keys: "EUR00,005.25{Tab}$00,007.00{Tab}00,009.50{Enter}", edition);
        Assert.Contains("EUR01,234.50", ScreenProgramTests.Shown(keyed, 1, 1, 12));
        Assert.Contains("$00,022.75", ScreenProgramTests.Shown(keyed, 2, 1, 10));
        Assert.Equal("00005.25", keyed.Last.Line(5));
        Assert.Equal("00007.00", keyed.Last.Line(6));
        Assert.Equal("00009.50", keyed.Last.Line(7));
        Assert.Equal("NOT", keyed.Last.Line(8));

        // A field the operator does not change returns the value it was given (§2023:14.9.1.4 GR13, GR22).
        ScriptedTerminal untouched = await ScreenProgramTests.Run(backend, Stem("TCU", edition), TwoCurrencies, keys: "{Enter}", edition);
        Assert.Equal("01234.50", untouched.Last.Line(5));
        Assert.Equal("00022.75", untouched.Last.Line(6));
        Assert.Equal("00003.00", untouched.Last.Line(7));
        Assert.Equal("NOT", untouched.Last.Line(8));
    }

    /// <summary>The currency string of another symbol is no part of the item's number: "currency is a string of one or more characters matching character for
    /// character the currency string" (§2023:15.68.3 AR4 a), so the data is inconsistent with the PICTURE (§2023:14.9.1.4 GR20), the field is not transferred
    /// (GR21) and the completion is unsuccessful. An item whose PICTURE has no currency symbol admits no currency string in a unit that has two (design row
    /// U14).</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task ANumericEditedField_DoesNotAdmitTheCurrencyStringOfAnotherSymbol(string backend, int edition)
    {
        ScriptedTerminal other = await ScreenProgramTests.Run(backend, Stem("TCO", edition), TwoCurrencies, keys: "$   00005.25", edition);
        Assert.Equal("01234.50", other.Last.Line(5));
        Assert.Equal("EXC", other.Last.Line(8));

        ScriptedTerminal none = await ScreenProgramTests.Run(backend, Stem("TCN", edition), TwoCurrencies, keys: "{Tab}{Tab}$    9.50", edition);
        Assert.Equal("00003.00", none.Last.Line(7));
        Assert.Equal("EXC", none.Last.Line(8));
    }

    /// <summary>General rule 22 b writes NUMVAL-C without argument-2, where the currency is "the default currency sign if argument-2 is not specified"
    /// (§2023:15.68.3 AR4 a), the one currency string of the compilation unit (AR3). So in a unit with one currency string an item whose PICTURE has no currency
    /// symbol admits that string.</summary>
    [Theory]
    [MemberData(nameof(BackEndsAndEditions))]
    public async Task InAUnitWithOneCurrencyString_AFieldWithoutACurrencySymbolAdmitsThatString(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("TCD", edition), ScreenProgramTests.Head + """
            01 W6 PIC 9(5)V99 VALUE 3.
            SCREEN SECTION.
            01 S1.
               05 LINE 3 COLUMN 1 PIC 99,999.99 USING W6.
            01 R1.
               05 LINE 7 COLUMN 1 PIC 9(5).99 FROM W6.
               05 LINE 8 COLUMN 1 PIC X(4) FROM CRT-ST.
            PROCEDURE DIVISION.
            P1.
                ACCEPT S1.
                DISPLAY R1.
                GOBACK.
            """, keys: "$    9.50{Enter}", edition);
        Assert.Equal("00009.50", terminal.Last.Line(7));
        Assert.Equal("0000", terminal.Last.Line(8));
    }
}
