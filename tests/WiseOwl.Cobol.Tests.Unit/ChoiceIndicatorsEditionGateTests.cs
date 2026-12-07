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
