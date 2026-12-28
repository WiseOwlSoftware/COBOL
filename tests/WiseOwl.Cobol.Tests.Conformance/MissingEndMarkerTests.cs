// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>ISO §2023:10.7.3 SR1 (§2014:10.7.2, §2002:10.6.2): "An end marker shall be present in every source unit that contains, is contained in, or precedes another source
/// unit." One compilation group that has every kind of definition, with the end markers a case names left out: each place where markers are missing gives one message that names
/// them, and nothing else is reported of the text around it.</summary>
public sealed class MissingEndMarkerTests
{
    private const string Interface = """
        IDENTIFICATION DIVISION.
        INTERFACE-ID. MEMI.
        PROCEDURE DIVISION.
        METHOD-ID. IA.
        PROCEDURE DIVISION.
        END METHOD IA.
        METHOD-ID. IB.
        PROCEDURE DIVISION.
        END METHOD IB.
        END INTERFACE MEMI.

        """;

    private const string Class = """
        IDENTIFICATION DIVISION.
        CLASS-ID. MEMC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. FA.
        PROCEDURE DIVISION.
            DISPLAY "FA".
        END METHOD FA.
        IDENTIFICATION DIVISION.
        METHOD-ID. FB.
        PROCEDURE DIVISION.
            DISPLAY "FB".
        END METHOD FB.
        END FACTORY.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. OA.
        PROCEDURE DIVISION.
            DISPLAY "OA".
        END METHOD OA.
        END OBJECT.
        END CLASS MEMC.

        """;

    private const string Function = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. MEMF.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC 9.
        PROCEDURE DIVISION RETURNING R.
        P.
            MOVE 1 TO R.
        END FUNCTION MEMF.

        """;

    private const string Program = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MEMP.
        PROCEDURE DIVISION.
        P.
            DISPLAY "P".
        END PROGRAM MEMP.

        """;

    /// <summary>Each case: the units of the group, the markers left out, and each message expected, as the line it stands on (from 1) and the words it begins with.</summary>
    public static TheoryData<string, string[], string[]> Cases => new()
    {
        { Class + Program, ["END METHOD FA."], ["12 END METHOD FA is missing before METHOD-ID FB:"] },
        { Class + Program, ["END METHOD FB."], ["17 END METHOD FB is missing before END FACTORY:"] },
        { Class + Program, ["END FACTORY."], ["18 END FACTORY is missing before OBJECT:"] },
        { Class + Program, ["END METHOD FB.", "END FACTORY."], ["17 END METHOD FB and END FACTORY are missing before OBJECT:"] },
        { Class + Program, ["END METHOD OA.", "END OBJECT."], ["24 END METHOD OA and END OBJECT are missing before END CLASS:"] },
        { Class + Program, ["END METHOD FA.", "END OBJECT."], ["12 END METHOD FA is missing before METHOD-ID FB:", "24 END OBJECT is missing before END CLASS:"] },
        { Class + Program, ["END CLASS MEMC."], ["26 END CLASS MEMC is missing before PROGRAM-ID MEMP:"] },
        { Class + Function, ["END CLASS MEMC."], ["26 END CLASS MEMC is missing before FUNCTION-ID MEMF:"] },
        { Class + Interface, ["END CLASS MEMC."], ["26 END CLASS MEMC is missing before INTERFACE-ID MEMI:"] },
        { Interface + Class, ["END INTERFACE MEMI."], ["10 END INTERFACE MEMI is missing before CLASS-ID MEMC:"] },
        { Interface + Program, ["END METHOD IA."], ["6 END METHOD IA is missing before METHOD-ID IB:"] },
        { Program + Class, ["END OBJECT.", "END CLASS MEMC."], ["31 END OBJECT and END CLASS MEMC are missing before the end of the source text:"] },
        // The function definition's own rule, and no other of the units the parse then gives it.
        { Function + Program, ["END FUNCTION MEMF."], ["1 FUNCTION-ID 'MEMF': the end marker is required"] },
        { Function + Function.Replace("MEMF", "MEMG") + Program, ["END FUNCTION MEMF."], ["1 FUNCTION-ID 'MEMF': the end marker is required"] },
        { Program + Function, ["END PROGRAM MEMP."], ["2 PROGRAM-ID 'MEMP' contains another source unit, so its end marker END PROGRAM MEMP shall be present"] },
    };

    [Theory]
    [MemberData(nameof(Cases))]
    public void EachPlaceGivesTheOneMessage(string group, string[] leftOut, string[] expected)
    {
        foreach (int edition in new[] { 2002, 2014, 2023 }) Check(Without(group, leftOut), edition, expected);
    }

    /// <summary>The text after the missing marker is read as it is written: a fault in it is reported too.</summary>
    [Fact]
    public void AFaultAfterTheMissingMarkerIsReported() =>
        Check(Without(Class + Program, ["END METHOD FA.", "END CLASS MEMC."]).Replace("DISPLAY \"P\"", "MOVE TO X"), 2023,
            ["12 END METHOD FA is missing before METHOD-ID FB:", "25 END CLASS MEMC is missing before PROGRAM-ID MEMP:", "29 cannot parse construct near 'TO'."]);

    /// <summary>A class definition alone in its text is neither of what the rule names, and the general format asks for its marker.</summary>
    [Fact]
    public void TheLastDefinitionOfTheTextIsAskedByItsFormat()
    {
        const string source = "IDENTIFICATION DIVISION.\nCLASS-ID. MEMC.\n";
        Check(source, 2023, ["END CLASS MEMC is missing before the end of the source text: the general format"], lines: false);
        Assert.Contains("10.6.1", Assert.Single(EditionHarness.CompileFull(source, 2023).Errors).Message);
    }

    /// <summary>The group with every marker compiles, and a program that is the last unit and contains none needs none.</summary>
    [Fact]
    public void TheGroupWithItsMarkersIsAccepted()
    {
        foreach (string group in new[] { Interface + Class + Function + Program, Without(Interface + Class + Function + Program, ["END PROGRAM MEMP."]) })
            Assert.Empty(EditionHarness.CompileFull(group, 2023).Errors);
    }

    /// <summary>METHOD is no reserved word of COBOL 2023 (§2023:8.9), so a program can declare it. END METHOD is the marker in that text too.</summary>
    [Fact]
    public void AnEndMethodMarkerIsReadWhereMethodIsADataName()
    {
        string program = Program.Replace("PROCEDURE DIVISION.", "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 METHOD PIC X.\nPROCEDURE DIVISION.");
        Assert.Empty(EditionHarness.CompileFull(program + Class, 2023).Errors);
        Check(Without(program + Class, ["END METHOD FA."]), 2023, ["END METHOD FA is missing before METHOD-ID FB:"], lines: false);
    }

    private static string Without(string group, string[] leftOut)
    {
        foreach (string marker in leftOut)
        {
            Assert.Contains(marker + "\n", group);
            group = group.Replace(marker + "\n", "");
        }
        return group;
    }

    private static void Check(string source, int edition, string[] expected, bool lines = true)
    {
        var errors = EditionHarness.CompileFull(source, edition).Errors;
        Assert.True(errors.Count == expected.Length, $"--std {edition}: " + string.Join("\n", errors));
        foreach (var (error, wanted) in errors.OrderBy(static e => e.Location!.Value.Line).Zip(expected))
            Assert.StartsWith(wanted, lines ? $"{error.Location!.Value.Line + 1} {error.Message}" : error.Message);
    }
}
