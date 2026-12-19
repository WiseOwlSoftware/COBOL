// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A message states the source and the rule as they are at the edition in force: it cites that edition's own rule, in
/// that edition's terms, and names what the source wrote (kb/Work PB7377, PB7388). Each row compiles one program at one
/// edition and asks that the code's message carries the edition's citation or wording and not the other edition's.
/// </summary>
public sealed class EditionMessageTextTests
{
    private const string PicturePrecedence = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  COUNT-OUT       PIC 9ZZ.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY COUNT-OUT
           STOP RUN.
""";

    private const string HexGrouping = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXODD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CODE-VALUE      PIC XX VALUE X"414".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY CODE-VALUE
           STOP RUN.
""";

    private const string GoToTwoNames = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2172.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           GO TO PART-ONE PART-TWO.
       PART-ONE.
           DISPLAY "PART ONE"
           STOP RUN.
       PART-TWO.
           DISPLAY "PART TWO"
           STOP RUN.
""";

    private const string UsageTwice = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M2158.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REPLY-TAG       USAGE MESSAGE-TAG USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY "X"
           STOP RUN.
""";

    private const string ConfigurationParagraphMisspelled = """
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGBAD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTERX. ANY-MACHINE.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           STOP RUN.
""";

    public static TheoryData<string, int, string, string, string> Rows => new()
    {
        // COBOL1935: the precedence of the picture symbols is §1985:VI.5.9.6's chart at 85, §2002:13.16.38.5 Table 11 at
        // 2002, §2014:13.18.40.5 Table 11 at 2014, §2023:13.18.40.6 at 2023.
        { nameof(PicturePrecedence), 85, "COBOL1935", "§1985:VI.5.9.6", "§2023" },
        { nameof(PicturePrecedence), 2002, "COBOL1935", "§2002:13.16.38.2 SR2", "§2023" },
        { nameof(PicturePrecedence), 2014, "COBOL1935", "§2014:13.18.40.2 SR2", "§2023" },
        { nameof(PicturePrecedence), 2023, "COBOL1935", "§2023:13.18.40", "§2014" },
        // COBOL1635: a hexadecimal alphanumeric literal is written in pairs of digits, §2002:8.3.1.2.1.2 SR6 and
        // §2014:8.3.1.2.1.2 SR6 (§2023:8.3.3.2.3 SR6).
        { nameof(HexGrouping), 2002, "COBOL1635", "§2002:8.3.1.2.1.2 SR6", "§2023" },
        { nameof(HexGrouping), 2014, "COBOL1635", "§2014:8.3.1.2.1.2 SR6", "§2023" },
        { nameof(HexGrouping), 2023, "COBOL1635", "§2023:8.3.3.2.3 SR6", "§2014" },
        // COBOL2172: §1985:VI.6.15.2 Format 1 is GO TO [ procedure-name-1 ], a bracketed name; from 2002 the name is
        // unbracketed (§2002:14.8.16.1).
        { nameof(GoToTwoNames), 85, "COBOL2172", "at most one procedure-name", "unbracketed" },
        { nameof(GoToTwoNames), 2002, "COBOL2172", "§2002:14.8.16.1", "§2023" },
        { nameof(GoToTwoNames), 2023, "COBOL2172", "one unbracketed procedure-name", "at most one procedure-name" },
        // COBOL2423: the entry writes the USAGE clause twice, once as each spelling; the message names both.
        { nameof(UsageTwice), 2023, "COBOL2423", "('USAGE MESSAGE-TAG', 'USAGE INDEX')", "'USAGE MESSAGE-TAG' is written" },
        // COBOL1971: the configuration section's paragraphs are §2002:12.2.1's and §2014:12.3.1's general format.
        { nameof(ConfigurationParagraphMisspelled), 2002, "COBOL1971", "§2002:12.2.1", "§2023" },
        { nameof(ConfigurationParagraphMisspelled), 2014, "COBOL1971", "§2014:12.3.1", "§2023" },
    };

    private static readonly Dictionary<string, string> Sources = new()
    {
        [nameof(PicturePrecedence)] = PicturePrecedence,
        [nameof(HexGrouping)] = HexGrouping,
        [nameof(GoToTwoNames)] = GoToTwoNames,
        [nameof(UsageTwice)] = UsageTwice,
        [nameof(ConfigurationParagraphMisspelled)] = ConfigurationParagraphMisspelled,
    };

    [Theory]
    [MemberData(nameof(Rows))]
    public void TheMessage_SpeaksTheEditionInForce(string program, int edition, string code, string carries, string lacks)
    {
        var drawn = Compile(Sources[program], edition).Where(d => d.Contains($" {code}:", StringComparison.Ordinal)).ToList();
        Assert.True(drawn.Count > 0, $"{program} at --std {edition} did not draw {code}");
        foreach (var message in drawn)
        {
            Assert.Contains(carries, message, StringComparison.Ordinal);
            Assert.DoesNotContain(lacks, message, StringComparison.Ordinal);
        }
    }

    private static IReadOnlyList<string> Compile(string source, int edition)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_EditionText_");
        try
        {
            string src = Path.Combine(dir, "prog.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "prog.dll"), CheckOnly: true), new RoslynBackend());
            return [.. r.Errors, .. r.Warnings];
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
