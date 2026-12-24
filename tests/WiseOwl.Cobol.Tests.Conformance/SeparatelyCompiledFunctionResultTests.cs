// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The numeric result of a function that is compiled alone, as the element that refers to the function reads it (kb/Work PB9207). §2023:14.6.5 returns the content of the
/// RETURNING item, whatever it is, and the activating module knows only the item's description:
/// <list type="bullet">
/// <item>content that is no number fails the NUMERIC class condition (§2023:8.8.4.4.4 GR3 n) and is incompatible data in an arithmetic expression (§2023:14.6.13.2 GR2);</item>
/// <item>a negative zero keeps its sign: §2023:14.9.25.4 GR6d.2.a, "the sign of the numeric value shall be represented in the receiving operand" (§2014:14.9.24.3 GR6d.2.a,
/// §2002:14.8.24.3 GR4b.1);</item>
/// <item>a number is that number.</item>
/// </list>
/// </summary>
public sealed class SeparatelyCompiledFunctionResultTests
{
    /// <summary>The function gives the characters <paramref name="incompatible"/> for 1, a zero moved from an item that holds "-000" for 2, and 12 for 3.</summary>
    private static string Function(string description, string storage, string incompatible) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. P9207F.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NZ PIC S9(3) SIGN LEADING SEPARATE.
        01 NZX REDEFINES NZ PIC X(4).
        LINKAGE SECTION.
        01 A PIC 9.
        01 R PIC {description}.
        01 RX REDEFINES R PIC {storage}.
        PROCEDURE DIVISION USING A RETURNING R.
            MOVE "-000" TO NZX.
            EVALUATE A
              WHEN 1 MOVE {incompatible} TO RX
              WHEN 2 MOVE NZ TO R
              WHEN OTHER MOVE 12 TO R
            END-EVALUATE.
            GOBACK.
        END FUNCTION P9207F.
        """;

    private const string Data = """
        01 K PIC 9.
        01 N PIC S9(5) SIGN LEADING SEPARATE.
        01 W PIC S9(3) SIGN LEADING SEPARATE.
        """;

    private const string Statements = """
        DECLARATIVES.
        D SECTION.
            USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
        D1.
            DISPLAY "RAISED".
            RESUME AT NEXT STATEMENT.
        END DECLARATIVES.
        S SECTION.
        S1.
            PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
              IF P9207F(K) IS NUMERIC DISPLAY "NUMERIC" ELSE DISPLAY "NOT NUMERIC" END-IF
              EVALUATE P9207F(K) WHEN NUMERIC DISPLAY "NUMERIC" WHEN OTHER DISPLAY "OTHER" END-EVALUATE
            END-PERFORM.
            MOVE 1 TO K.
            COMPUTE N = P9207F(K) + 1.
            MOVE 2 TO K.
            MOVE P9207F(K) TO W.
            DISPLAY W.
            IF P9207F(K) = 0 DISPLAY "ZERO" END-IF.
            MOVE 3 TO K.
            COMPUTE N = P9207F(K) * 2 + P9207F(K).
            DISPLAY N.
            MOVE P9207F(K) TO W.
            DISPLAY W.
            GOBACK.
        """;

    private const string Program = $"""
        >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9207M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION P9207F.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        {Data}
        PROCEDURE DIVISION.
        {Statements}
        END PROGRAM P9207M.
        """;

    private const string Class = $"""
        >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
        IDENTIFICATION DIVISION.
        CLASS-ID. P9207C INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE FUNCTION P9207F.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. GO1.
        DATA DIVISION.
        LOCAL-STORAGE SECTION.
        {Data}
        PROCEDURE DIVISION.
        {Statements}
        END METHOD GO1.
        END FACTORY.
        END CLASS P9207C.
        """;

    private const string ClassMain = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9207M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P9207C.
        PROCEDURE DIVISION.
            INVOKE P9207C "GO1".
            STOP RUN.
        END PROGRAM P9207M.
        """;

    private static string Expected(string zero) =>
        string.Join("\n", "NOT NUMERIC", "OTHER", "NUMERIC", "NUMERIC", "NUMERIC", "NUMERIC", "RAISED", zero, "ZERO", "+00036", "+012");

    /// <summary>Each form of storage whose content a value does not tell. An unsigned item holds no sign, so its zero is the positive one.</summary>
    [Theory]
    [InlineData("9(3)", "X(3)", "\"1X3\"", "+000")]
    [InlineData("S9(3)", "X(3)", "\"1X3\"", "-000")]
    [InlineData("S9(3) SIGN LEADING SEPARATE", "X(4)", "\"+1X3\"", "-000")]
    [InlineData("S9(3) PACKED-DECIMAL", "X(2)", "X\"1F3F\"", "-000")]
    [InlineData("9(3) USAGE NATIONAL", "N(3)", "N\"1X3\"", "+000")]
    [InlineData("S9(31)", "X(31)", "ALL \"Z\"", "-000")]
    public void TheContentOfTheReturningItem_IsWhatTheOtherModuleReads(string description, string storage, string incompatible, string zero) =>
        Assert.Equal(Expected(zero), SeparateModules.Run(2014, null, ("P9207F", Function(description, storage, incompatible)), ("P9207M", Program)));

    [Theory]
    [InlineData(2002, BackendId.CSharp)]
    [InlineData(2002, BackendId.CilCecil)]
    [InlineData(2002, BackendId.CilSrm)]
    [InlineData(2023, BackendId.CSharp)]
    [InlineData(2023, BackendId.CilCecil)]
    [InlineData(2023, BackendId.CilSrm)]
    public void InAProgramAndInAMethod_AtEachEditionAndOnEachBackEnd(int edition, BackendId backend)
    {
        var function = ("P9207F", Function("S9(3)", "X(3)", "\"1X3\""));
        Assert.Equal(Expected("-000"), SeparateModules.Run(edition, backend, function, ("P9207M", Program)));
        Assert.Equal(Expected("-000"), SeparateModules.Run(edition, backend, function, ("P9207C", Class), ("P9207M", ClassMain)));
    }

    /// <summary>A function whose returning item is only ever a number: its characters are those of its description (the sign of -12 is the overpunch K of
    /// the last digit, docs/conformance DOC-A.1-215's zoned form).</summary>
    [Fact]
    public void ANumber_HasTheCharactersOfItsDescription() =>
        Assert.Equal("NEG\n-012\n01K", SeparateModules.Run(2014, null, ("P9207N", """
            IDENTIFICATION DIVISION.
            FUNCTION-ID. P9207N.
            DATA DIVISION.
            LINKAGE SECTION.
            01 A PIC 9(2).
            01 R PIC S9(3).
            PROCEDURE DIVISION USING A RETURNING R.
                COMPUTE R = - A.
                GOBACK.
            END FUNCTION P9207N.
            """), ("P9207M", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P9207M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                FUNCTION P9207N.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 K PIC 9(2) VALUE 12.
            01 T. 05 TN PIC S9(3).
            01 W PIC S9(3) SIGN LEADING SEPARATE.
            PROCEDURE DIVISION.
                IF P9207N(K) IS NEGATIVE DISPLAY "NEG" ELSE DISPLAY "NOT NEG" END-IF.
                MOVE P9207N(K) TO W.
                DISPLAY W.
                MOVE P9207N(K) TO TN.
                DISPLAY T.
                STOP RUN.
            END PROGRAM P9207M.
            """)));
}
