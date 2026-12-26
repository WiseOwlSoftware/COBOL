// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// A diagnostic states the rule the program breaks, and no neighbouring rule: an ordinal past its character set, an alphabet-name no
/// clause declares, and a reserved word written as an operand.
/// </summary>
public sealed class BrokenRuleDiagnosticTests
{
    private static List<string> ErrorsOf(string specialNames, string fileClauses, string statement, int edition)
    {
        string program = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. ONEFAULT.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   SPECIAL-NAMES.
                       {specialNames}.
                   INPUT-OUTPUT SECTION.
                   FILE-CONTROL.
                       SELECT F ASSIGN TO "f.dat".
                   DATA DIVISION.
                   FILE SECTION.
                   FD F {fileClauses}.
                   01 R PIC X(8).
                   WORKING-STORAGE SECTION.
                   01 W PIC X(8) VALUE "$12.50".
                   PROCEDURE DIVISION.
                   MAIN-PARA.
                       {statement}
                       STOP RUN.
            """;
        string dir = ScratchDirectory.Create("brokenrule");
        try
        {
            string src = Path.Combine(dir, "p.cob");
            File.WriteAllText(src, program);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(
                src, EditionInfo.Of(edition), Path.Combine(dir, "p.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            return [.. r.Diagnostics.Errors().Select(e => e.ToString()!)];
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string Money = "CURRENCY SIGN IS \"$\"";

    /// <summary>§2023:12.3.7.3 SR16 e2: "the ordinal position specified by integer-1 shall exist in the native alphanumeric character
    /// set". The ordinal's range is that rule's, so an ordinal of eleven digits breaks it and no other, as one of six does.</summary>
    [Theory]
    [InlineData("12345678901", 85)]
    [InlineData("12345678901", 2002)]
    [InlineData("12345678901", 2014)]
    [InlineData("12345678901", 2023)]
    [InlineData("100000", 2023)]
    public void SymbolicOrdinalPastTheCharacterSet_IsOneDiagnostic(string ordinal, int edition)
    {
        string error = Assert.Single(ErrorsOf($"SYMBOLIC CHARACTERS S1 IS {ordinal}", "", "DISPLAY W", edition));
        Assert.Contains($"COBOL1670: SYMBOLIC CHARACTERS S1 IS {ordinal}: the ordinal position does not exist", error);
    }

    /// <summary>§2023:8.4.2.1: "In order to use a resource, a statement shall contain a reference that uniquely identifies that resource."
    /// An alphabet-name no ALPHABET clause declares breaks that rule wherever a coded character set is named, and none of the rules
    /// about an alphabet's class or its LOCALE phrase.</summary>
    [Theory]
    [InlineData("SYMBOLIC CHARACTERS S1 IS 66 IN NOALPHA", "", "SYMBOLIC CHARACTERS IN NOALPHA", 2002, "§2002:8.4.1; §2002:12.2.6")]
    [InlineData("CLASS VOWEL IS 66 IN NOALPHA", "", "CLASS VOWEL IN NOALPHA", 2014, "§2014:8.4.1; §2014:12.3.6")]
    [InlineData("CLASS VOWEL IS 66 IN NOALPHA", "", "CLASS VOWEL IN NOALPHA", 2023, "§2023:8.4.2.1; §2023:12.3.7")]
    [InlineData(Money, "CODE-SET IS NOALPHA", "CODE-SET NOALPHA", 85, "§1985:III.2; §1985:VI.4.5.4 GR4")]
    [InlineData(Money, "CODE-SET IS NOALPHA", "CODE-SET NOALPHA", 2023, "§2023:8.4.2.1; §2023:12.3.7")]
    [InlineData(Money, "CODE-SET FOR NATIONAL IS NOALPHA", "CODE-SET NOALPHA", 2023, "§2023:8.4.2.1; §2023:12.3.7")]
    public void UndeclaredAlphabetName_BreaksTheReferenceRuleAlone(string specialNames, string fileClauses, string site, int edition, string rule)
    {
        string error = Assert.Single(ErrorsOf(specialNames, fileClauses, "DISPLAY W", edition));
        Assert.Contains($"COBOL5985: {site}: 'NOALPHA' is not an alphabet-name declared by a SPECIAL-NAMES ALPHABET clause (", error);
        Assert.Contains(rule + ")", error);
    }

    /// <summary>§2023:8.3.2.4.1: "Reserved words shall not be used as system-names or user-defined words." A reserved word a function's
    /// general format prints is a use of the word only at the argument position the format prints it in: TEST-NUMVAL-C prints ANYCASE and
    /// LOCALE after argument-1 (§2023:15.94.2), FIND-STRING prints ANYCASE after argument-2 (§2023:15.37.2), and MAX and a subscript print
    /// neither. Everywhere else the word is a name, and the fault is that it is reserved.</summary>
    [Theory]
    [InlineData("FUNCTION TEST-NUMVAL-C(ANYCASE)", "ANYCASE", 2002)]
    [InlineData("FUNCTION TEST-NUMVAL-C(ANYCASE)", "ANYCASE", 2014)]
    [InlineData("FUNCTION TEST-NUMVAL-C(ANYCASE)", "ANYCASE", 2023)]
    [InlineData("FUNCTION TEST-NUMVAL-C(LOCALE)", "LOCALE", 2023)]
    [InlineData("FUNCTION FIND-STRING(W ANYCASE)", "ANYCASE", 2023)]
    [InlineData("FUNCTION MAX(W ANYCASE)", "ANYCASE", 2023)]
    [InlineData("FUNCTION UPPER-CASE(NESTED)", "NESTED", 2023)]
    public void ReservedWordAsAFunctionOperand_IsReportedAsReserved(string function, string word, int edition) =>
        Assert.Contains(ErrorsOf(Money, "", $"DISPLAY {function}", edition), e => e.Contains($"COBOL0901: '{word}'", StringComparison.Ordinal));

    /// <summary>The same words where the formats print them are no names, and the reserved-word rule has nothing to say.</summary>
    [Theory]
    [InlineData("FUNCTION TEST-NUMVAL-C(W ANYCASE)", 2002)]
    [InlineData("FUNCTION TEST-NUMVAL-C(W \"$\" ANYCASE)", 2023)]
    [InlineData("FUNCTION FIND-STRING(W \"12\" ANYCASE)", 2023)]
    [InlineData("FUNCTION FIND-STRING(W \"12\" LAST ANYCASE)", 2023)]
    [InlineData("FUNCTION SUBSTITUTE(W ANYCASE \"a\" \"b\" ANYCASE \"c\" \"d\")", 2023)]
    [InlineData("FUNCTION MODULE-NAME(CURRENT)", 2023)]
    public void ReservedWordWhereTheFormatPrintsIt_IsAccepted(string function, int edition) =>
        Assert.Empty(ErrorsOf(Money, "", $"DISPLAY {function}", edition));
}
