// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A CONSTRUCT THE EDITION GATE REFUSES IS NOT ALSO JUDGED BY A REPETITION RULE (kb/Work PB6881).
/// <para><c>ChoiceIndicators.AtMostOnce</c> reads §2023:5.2.6.4's "any single alternative may be specified only once" and
/// ran beside the edition gate, so <c>PROGRAM-ID. P IS RECURSIVE RECURSIVE.</c> at <c>--std 85</c> drew the gate's
/// COBOL0885 AND a COBOL2104 about a phrase the edition does not have, citing a later standard. The reader now asks the
/// gate's own verdict (<c>ConstructRegistry.GateErrorCodeAt</c>) through the construct row every caller names. Each case
/// is compiled at an edition BELOW the construct's introduction (the gate's refusal is the one error, no COBOL2104) and
/// at 2023 (the real repetition still draws COBOL2104: the rule is kept, not removed).</para>
/// </summary>
public sealed class ChoiceIndicatorsEditionGateTests
{
    private const string Recursive = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PRC IS RECURSIVE RECURSIVE.
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    private const string GobackRaising = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PGB.
        PROCEDURE DIVISION.
        MAIN.
            GOBACK RAISING EXCEPTION EC-ALL RAISING EXCEPTION EC-ALL.
        """;

    private const string GobackStatus = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PGS.
        PROCEDURE DIVISION.
        MAIN.
            GOBACK WITH NORMAL STATUS WITH NORMAL STATUS.
        """;

    private const string ForAlphanumeric = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PFA.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        OBJECT-COMPUTER. X
            PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL
                FOR ALPHANUMERIC IS AL.
        SPECIAL-NAMES.
            ALPHABET AL IS NATIVE.
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    private const string Prefixed = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PPR.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            DYNAMIC LENGTH STRUCTURE DS1 PREFIXED SHORT PREFIXED SHORT.
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    private const string OptionsInitialize = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. POP.
        OPTIONS.
            INITIALIZE WORKING-STORAGE WORKING-STORAGE TO X"5A".
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    public static TheoryData<string, string, int, string> Cases => new()
    {
        { "RECURSIVE", Recursive, 85, "COBOL0885" },
        { "GOBACK RAISING", GobackRaising, 85, "COBOL0879" },
        { "GOBACK status", GobackStatus, 85, "COBOL0900" },
        { "FOR ALPHANUMERIC", ForAlphanumeric, 85, "COBOL0900" },
        { "PREFIXED", Prefixed, 2002, "COBOL0900" },
        { "OPTIONS INITIALIZE", OptionsInitialize, 2014, "COBOL0900" },
    };

    private static IReadOnlyList<string> ErrorsAt(string source, int edition)
    {
        string dir = ScratchDirectory.Create("choicegate");
        try
        {
            string path = Path.Combine(dir, "CHOICE.cob");
            File.WriteAllText(path, source);
            return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), CheckOnly: true,
                SourceFormat: TestSourceFormat.Inline), new RoslynBackend()).Errors;
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Below the introducing edition the gate's refusal is the construct's one report.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void ARepeatedConstructTheEditionRefuses_DrawsTheGatesErrorAlone(string construct, string source, int edition, string gateCode)
    {
        var errors = ErrorsAt(source, edition);
        Assert.True(errors.Any(e => e.Contains(gateCode, StringComparison.Ordinal)),
            $"{construct} at {edition}: the edition gate's {gateCode} is missing:\n" + string.Join("\n", errors));
        Assert.True(!errors.Any(e => e.Contains("COBOL2104", StringComparison.Ordinal)),
            $"{construct} at {edition}: COBOL2104 judges a construct the edition refuses:\n" + string.Join("\n", errors));
    }

    /// <summary>⛔ ONE CONSTRUCT, ONE REFUSAL (kb/Work PB6883): a phrase written twice is one construct the edition refuses, and the
    /// gate reports it once, not once per occurrence (GOBACK RAISING … RAISING drew COBOL0879 twice).</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void ARepeatedConstructTheEditionRefuses_IsRefusedExactlyOnce(string construct, string source, int edition, string gateCode)
    {
        var errors = ErrorsAt(source, edition);
        Assert.True(errors.Count(e => e.Contains(gateCode, StringComparison.Ordinal)) == 1,
            $"{construct} at {edition}: {gateCode} must be reported once:\n" + string.Join("\n", errors));
    }

    private const string ExitProgramRaising = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PEX.
        PROCEDURE DIVISION.
        MAIN.
            EXIT PROGRAM RAISING EXCEPTION EC-ALL.
        """;

    /// <summary>The diagnostic text at 85, for the construct the GOBACK and EXIT forms share: the edition that introduced it and
    /// the rule, once per statement, whether GOBACK writes the phrase once, twice or EXIT PROGRAM writes it.</summary>
    [Theory]
    [InlineData(GobackRaising, "GOBACK RAISING written twice")]
    [InlineData(ExitProgramRaising, "EXIT PROGRAM RAISING")]
    public void TheRaisingPhraseAt85_IsOneCobol0879NamingItsEdition(string source, string what)
    {
        var errors = ErrorsAt(source, 85).Where(e => e.Contains("COBOL0879", StringComparison.Ordinal)).ToList();
        Assert.True(errors.Count == 1, $"{what}: one COBOL0879 expected, got {errors.Count}:\n" + string.Join("\n", errors));
        Assert.Contains("the GOBACK / EXIT ... RAISING phrase requires COBOL-2002 (targeting COBOL-85)", errors[0], StringComparison.Ordinal);
    }

    private const string GroupUsageTwice = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PGU.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G GROUP-USAGE NATIONAL GROUP-USAGE NATIONAL.
           05 A PIC N.
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    private const string AnyLengthTwice = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PAL.
        DATA DIVISION.
        LINKAGE SECTION.
        01 B PIC X ANY LENGTH ANY LENGTH.
        PROCEDURE DIVISION USING B.
        MAIN.
            GOBACK.
        """;

    private const string GroupUsageInTwoEntries = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PG2.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G GROUP-USAGE NATIONAL.
           05 A PIC N.
        01 H GROUP-USAGE NATIONAL.
           05 C PIC N.
        PROCEDURE DIVISION.
        MAIN.
            STOP RUN.
        """;

    private const string MoveSubscripts = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PMS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T.
           05 E PIC 9 OCCURS 5.
        01 I PIC 9 VALUE 1.
        01 J PIC 9 VALUE 2.
        PROCEDURE DIVISION.
        MAIN.
            MOVE E (I * 1) TO E (J * 1).
            STOP RUN.
        """;

    /// <summary>⛔ TWO INDEPENDENT OCCURRENCES ARE TWO CONSTRUCTS (kb/Work PB6883 review R2-2): the arithmetic subscripts of a MOVE's
    /// sending and receiving operands are two sites, each refused where it stands, as on main; only a format phrase written twice is one.</summary>
    [Fact]
    public void TwoSubscriptsOfOneMoveAt85_AreTwoRefusals()
    {
        var all = ErrorsAt(MoveSubscripts, 85);
        var errors = all.Where(e => e.Contains("COBOL0900", StringComparison.Ordinal) && e.Contains("subscript", StringComparison.OrdinalIgnoreCase)).ToList();
        Assert.True(errors.Count == 2, "two COBOL0900 expected, one per subscript:\n" + string.Join("\n", all));
        Assert.NotEqual(errors[0], errors[1]);   // two positions
    }

    /// <summary>⛔ THE RULE IS THE ARM'S, NOT THE PHRASE'S (kb/Work PB6883 review R1-4, R2-2): every gate of the parse arm reports a
    /// construct once among the format phrases of one statement or entry, so a data description clause written twice in one entry (its clauses come in any
    /// order) draws one COBOL0900 at 85, with the text that names the edition, and two entries that each write it draw one each.</summary>
    [Theory]
    [InlineData(GroupUsageTwice, "requires COBOL-2002 (targeting COBOL-85) — the GROUP-USAGE clause (", 1)]
    [InlineData(AnyLengthTwice, "requires COBOL-2002 (targeting COBOL-85) — the ANY LENGTH clause (", 1)]
    [InlineData(GroupUsageInTwoEntries, "requires COBOL-2002 (targeting COBOL-85) — the GROUP-USAGE clause (", 2)]
    public void ADataDescriptionClauseAt85_IsOneCobol0900PerEntry(string source, string text, int expected)
    {
        var all = ErrorsAt(source, 85);
        var errors = all.Where(e => e.Contains("COBOL0900", StringComparison.Ordinal) && e.Contains(text, StringComparison.Ordinal)).ToList();
        Assert.True(errors.Count == expected, $"{expected} COBOL0900 naming the clause expected, got {errors.Count}:\n" + string.Join("\n", all));
    }

    /// <summary>The control: where the construct is in force, a real repetition still draws COBOL2104.</summary>
    [Theory]
    [MemberData(nameof(Cases))]
    public void ARepeatedConstructInForce_StillDrawsCobol2104(string construct, string source, int edition, string gateCode)
    {
        _ = gateCode;
        var errors = ErrorsAt(source, 2023);
        Assert.True(errors.Any(e => e.Contains("COBOL2104", StringComparison.Ordinal)),
            $"{construct} at 2023 (control for {edition}): COBOL2104 is missing:\n" + string.Join("\n", errors));
    }
}
