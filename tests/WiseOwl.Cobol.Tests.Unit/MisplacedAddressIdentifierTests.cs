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
/// An address-identifier written where the grammar takes no operand of class pointer is refused for its class (COBOL9590, kb/Work PB8154),
/// not as "a reserved word … used as a user-defined word": ADDRESS is the keyword of the identifier's own format (§2023:8.4.3.11.2). The word
/// used as a name keeps the message of the reserved word.
/// </summary>
public sealed class MisplacedAddressIdentifierTests : WiseOwlCobolTestBase
{
    [Theory]
    [InlineData(2002, "COMPUTE N = ADDRESS OF X", "a data-address-identifier", "§2002:13.16.58.2 SR8")]
    [InlineData(2014, "COMPUTE N = 1 + ADDRESS OF X", "a data-address-identifier", "§2014:13.18.60.2 SR9")]
    [InlineData(2023, "COMPUTE N = ADDRESS X", "a data-address-identifier", "§2023:13.18.60.3 SR9")]
    [InlineData(2014, "COMPUTE N = ADDRESS OF PROGRAM \"Q\"", "a program-address-identifier", "§2014:13.18.60.2 SR8")]
    [InlineData(2014, "COMPUTE N = ADDRESS OF FUNCTION Q", "a function-address-identifier", "class pointer")]
    [InlineData(2014, "SET P UP BY ADDRESS OF X", "a data-address-identifier", "§2014:8.8.1")]
    public void AMisplacedAddressIdentifier_IsRefusedForItsClass(int year, string statement, string what, string why)
    {
        var error = Assert.Single(Compile(Program(statement), year).Diagnostics.Errors());
        Assert.Equal("COBOL9590", error.Code);
        Assert.Contains(what, error.ToString(), StringComparison.Ordinal);
        Assert.Contains(why, error.ToString(), StringComparison.Ordinal);
    }

    /// <summary>An operand that is an identifier-1 of its statement takes any identifier, an address-identifier included; the statement's own
    /// rule then says what class or category the item shall have, and that rule is the one the message names.</summary>
    [Theory]
    [InlineData("GO TO MAIN-PARA DEPENDING ON ADDRESS OF X", "COBOL2324", "§2023:14.9.17.3 SR1")]
    [InlineData("SEND TO \"S\" FROM ADDRESS OF X", "COBOL6266", "§2023:14.9.38.3 SR3")]
    public void AnAddressIdentifierAsTheStatementsIdentifier_IsRefusedByTheStatementsOwnRule(string statement, string code, string why)
        => Assert.Contains(Compile(Program(statement), 2023).Diagnostics.Errors(),
            e => e.Code == code && e.ToString().Contains(why, StringComparison.Ordinal));

    [Fact]
    public void TheWordWrittenAsAName_IsStillAReservedWord()
        => Assert.Contains("COBOL0901", string.Join("\n", Compile(Program("COMPUTE N = ADDRESS"), 2023).Diagnostics.Errors()), StringComparison.Ordinal);

    private static string Program(string statement) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MISADDR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 X PIC X(4) VALUE "abcd".
        01 N PIC 9(4) VALUE 1.
        01 P USAGE POINTER.
        PROCEDURE DIVISION.
        MAIN-PARA.
            {statement}.
            STOP RUN.

        """;

    private CompilerDriver.Result Compile(string source, int year)
    {
        string path = Path.Combine(TempDir, "probe.cob");
        File.WriteAllText(path, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(year), Path.Combine(TempDir, "probe.dll"),
            CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
    }
}
