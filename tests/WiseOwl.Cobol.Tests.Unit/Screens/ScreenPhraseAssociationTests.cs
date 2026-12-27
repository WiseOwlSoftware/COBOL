// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Screens;

/// <summary>
/// Which statement an exception phrase belongs to when it follows an ACCEPT or DISPLAY statement that stands in the phrase of
/// another statement: "Any phrase encountered is the next phrase of the most-recently preceding unterminated statement with which
/// that phrase may be syntactically associated" (§2023:14.5.3.3, §2014:14.5.2.2, §2002:14.4.2.2). Only the screen format of the
/// two statements prints the exception phrases (§2023:14.9.1.2 Format 3, §2023:14.9.11.2 Format 2), and it is the format whose
/// operand is a screen-name. Compiled programs, run on each back end at each edition that has the module.
/// </summary>
public sealed class ScreenPhraseAssociationTests
{
    private static string Stem(string test, int edition) => $"{test}{edition % 100:00}";

    private const string Head = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PROGID.
        DATA DIVISION.
        WORKING-STORAGE SECTION.

        """;

    /// <summary>Five CALL statements with an ON EXCEPTION phrase. PROGIDS is a contained program, so its CALL has no exception
    /// and the ON EXCEPTION phrase is not executed; no program PROGIDX exists, so that CALL executes the phrase.</summary>
    private const string InsideACall = Head + """
        01 W PIC X(4) VALUE "ABCD".
        01 R1 PIC X(5) VALUE "NONE".
        01 R2 PIC X(5) VALUE "NONE".
        01 R3 PIC X(5) VALUE "NONE".
        01 R4 PIC X(5) VALUE "NONE".
        01 R5 PIC X(5) VALUE "NONE".
        SCREEN SECTION.
        01 SG.
           05 SI LINE 1 COLUMN 1 PIC X(4) USING W.
        01 RS.
           05 LINE 5 COLUMN 1 PIC X(5) FROM R1.
           05 LINE 6 COLUMN 1 PIC X(5) FROM R2.
           05 LINE 7 COLUMN 1 PIC X(5) FROM R3.
           05 LINE 8 COLUMN 1 PIC X(5) FROM R4.
           05 LINE 9 COLUMN 1 PIC X(5) FROM R5.
        PROCEDURE DIVISION.
        P1.
            CALL "PROGIDS" ON EXCEPTION
                ACCEPT SG
                    NOT ON EXCEPTION MOVE "INNER" TO R1
                END-ACCEPT
            END-CALL
            CALL "PROGIDS" ON EXCEPTION
                DISPLAY SG
                    NOT ON EXCEPTION MOVE "INNER" TO R2
                END-DISPLAY
            END-CALL
            CALL "PROGIDS" ON EXCEPTION
                DISPLAY W
                NOT ON EXCEPTION MOVE "OUTER" TO R3
            END-CALL
            CALL "PROGIDX" ON EXCEPTION
                ACCEPT SI OF SG
                    NOT ON EXCEPTION MOVE "INNER" TO R4
                END-ACCEPT
            END-CALL
            CALL "PROGIDS" ON EXCEPTION
                ACCEPT SG
                    NOT ON EXCEPTION MOVE "INNER" TO R5
                END-ACCEPT
                NOT ON EXCEPTION MOVE "OUTER" TO R5
            END-CALL
            DISPLAY RS
            GOBACK.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PROGIDS.
        PROCEDURE DIVISION.
        S1.
            EXIT PROGRAM.
        END PROGRAM PROGIDS.
        END PROGRAM PROGID.
        """;

    /// <summary>The NOT ON EXCEPTION phrase after a screen ACCEPT or DISPLAY is that statement's, since its format prints the
    /// phrase: after a CALL without an exception neither the screen statement nor its phrase is executed (lines 5 and 6), and
    /// after a CALL with one the ACCEPT is executed and completes with the enter key, so its phrase is (line 8). The phrase after
    /// a DISPLAY of a data item is the CALL's, since the device format prints none (line 7). After END-ACCEPT the next NOT ON
    /// EXCEPTION is the CALL's (line 9).</summary>
    [Theory]
    [MemberData(nameof(ScreenTransferTests.BackEndsAndEditions), MemberType = typeof(ScreenTransferTests))]
    public async Task AnExceptionPhraseAfterAScreenStatement_IsThatStatements_AndAfterADeviceStatementTheCalls(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("PAC", edition), InsideACall, keys: "{Enter}", edition);
        Assert.Equal("NONE", terminal.Last.Line(5));
        Assert.Equal("NONE", terminal.Last.Line(6));
        Assert.Equal("OUTER", terminal.Last.Line(7));
        Assert.Equal("INNER", terminal.Last.Line(8));
        Assert.Equal("OUTER", terminal.Last.Line(9));
    }

    /// <summary>The screen-names a contained program can write are its own and those of a GLOBAL screen record of a program that
    /// contains it: "All data-names and screen-names subordinate to a global name are global names" (§2023:8.4.6.2.2). SG is
    /// GLOBAL in the outer program, so in the contained program the phrase after ACCEPT SG is the ACCEPT's (line 5). SX is a
    /// screen record of the outer program that is not GLOBAL and a data item of the contained program, so there DISPLAY SX is
    /// the device format and the phrase after it is the CALL's (line 6).</summary>
    [Theory]
    [MemberData(nameof(ScreenTransferTests.BackEndsAndEditions), MemberType = typeof(ScreenTransferTests))]
    public async Task InAContainedProgram_AGlobalScreenNameIsAScreenName_AndALocalDataItemOfAnotherRecordsNameIsNot(string backend, int edition)
    {
        ScriptedTerminal terminal = await ScreenProgramTests.Run(backend, Stem("PGL", edition), Head + """
            01 W PIC X(4) VALUE "ABCD".
            01 R1 PIC X(5) GLOBAL VALUE "NONE".
            01 R2 PIC X(5) GLOBAL VALUE "NONE".
            SCREEN SECTION.
            01 SG GLOBAL.
               05 SI LINE 1 COLUMN 1 PIC X(4) USING W.
            01 SX.
               05 LINE 2 COLUMN 1 VALUE "SX".
            01 RS.
               05 LINE 5 COLUMN 1 PIC X(5) FROM R1.
               05 LINE 6 COLUMN 1 PIC X(5) FROM R2.
            PROCEDURE DIVISION.
            P1.
                CALL "PROGIDS"
                DISPLAY RS
                GOBACK.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDS.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 SX PIC X(2) VALUE "sx".
            PROCEDURE DIVISION.
            S1.
                CALL "PROGIDX" ON EXCEPTION
                    ACCEPT SG
                        NOT ON EXCEPTION MOVE "INNER" TO R1
                    END-ACCEPT
                END-CALL
                CALL "PROGIDS2" ON EXCEPTION
                    DISPLAY SX
                    NOT ON EXCEPTION MOVE "OUTER" TO R2
                END-CALL
                EXIT PROGRAM.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PROGIDS2.
            PROCEDURE DIVISION.
            T1.
                EXIT PROGRAM.
            END PROGRAM PROGIDS2.
            END PROGRAM PROGIDS.
            END PROGRAM PROGID.
            """, keys: "{Enter}", edition);
        Assert.Equal("INNER", terminal.Last.Line(5));
        Assert.Equal("OUTER", terminal.Last.Line(6));
    }

    // ── What the compiler refuses ─────────────────────────────────────────────────────────────────────────────────────────────

    public static TheoryData<int> Editions => [2002, 2014, 2023];

    private static string Program(string statement) => Head + $"""
        01 W PIC X(4) VALUE "ABCD".
        SCREEN SECTION.
        01 SG.
           05 SI LINE 1 COLUMN 1 PIC X(4) USING W.
        PROCEDURE DIVISION.
        P1.
            {statement}
            GOBACK.
        """;

    private static IReadOnlyList<string> ParseErrors(string source, int edition)
    {
        string path = Path.Combine(Path.GetTempPath(), $"scrassoc_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diagnostics = new DiagnosticBag();
            new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(edition) }).Parse(path, diagnostics);
            return [.. diagnostics.Diagnostics.Where(d => d.IsError).Select(d => d.ToString())];
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>An ACCEPT or DISPLAY of a data item with no AT phrase is the device format, which prints no exception phrase,
    /// so the phrase after it is the phrase of no statement: one diagnostic, at the phrase, that says what the screen format
    /// has and this statement lacks.</summary>
    [Theory]
    [InlineData(2002, "DISPLAY W ON EXCEPTION CONTINUE END-DISPLAY", "DISPLAY ON EXCEPTION")]
    [InlineData(2014, "DISPLAY W ON EXCEPTION CONTINUE END-DISPLAY", "DISPLAY ON EXCEPTION")]
    [InlineData(2023, "DISPLAY W ON EXCEPTION CONTINUE END-DISPLAY", "DISPLAY ON EXCEPTION")]
    [InlineData(2002, "ACCEPT W NOT ON EXCEPTION CONTINUE END-ACCEPT", "ACCEPT NOT ON EXCEPTION")]
    [InlineData(2014, "ACCEPT W NOT ON EXCEPTION CONTINUE END-ACCEPT", "ACCEPT NOT ON EXCEPTION")]
    [InlineData(2023, "ACCEPT W NOT ON EXCEPTION CONTINUE END-ACCEPT", "ACCEPT NOT ON EXCEPTION")]
    public void AnExceptionPhraseAfterADeviceStatement_WithNoStatementToTakeIt_IsRefusedOnce(int edition, string statement, string named)
    {
        var errors = ParseErrors(Program(statement), edition);
        Assert.True(errors.Count == 1, string.Join("\n", errors));
        Assert.Contains(" COBOL2269:", errors[0], StringComparison.Ordinal);
        Assert.Contains(named + ": this", errors[0], StringComparison.Ordinal);
        Assert.Contains("neither a screen-name as its operand nor the AT / LINE / COLUMN phrase", errors[0], StringComparison.Ordinal);
    }

    /// <summary>The same statements of a screen-name, and of a data item with the AT phrase, parse: the first is the screen
    /// format by its operand, the second by the phrase only that format prints (the binder then asks for a screen-name).</summary>
    [Theory, MemberData(nameof(Editions))]
    public void AnExceptionPhraseAfterAScreenNameOrTheAtPhrase_Parses(int edition)
    {
        Assert.Empty(ParseErrors(Program("DISPLAY SG ON EXCEPTION CONTINUE END-DISPLAY"), edition));
        Assert.Empty(ParseErrors(Program("ACCEPT SI OF SG NOT ON EXCEPTION CONTINUE END-ACCEPT"), edition));
        Assert.Empty(ParseErrors(Program("ACCEPT W AT LINE 2 COLUMN 2 ON EXCEPTION CONTINUE END-ACCEPT"), edition));
    }
}
