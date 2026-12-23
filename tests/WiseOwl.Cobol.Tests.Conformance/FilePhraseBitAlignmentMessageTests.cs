// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>COBOL7353 names the statement it refuses (kb/Work PB8139). The rule about a bit item in the FROM phrase of a WRITE or REWRITE with
/// the FILE phrase is each statement's own (§2023:14.9.51.3 SR9 and §2023:14.9.35.3 SR7, with their 2002 and 2014 twins), and neither
/// statement passes an item by reference.</summary>
public sealed class FilePhraseBitAlignmentMessageTests
{
    [Theory]
    [InlineData(2002, "WRITE", "§2002:14.8.47.2 SR9", "14.8.33.2")]
    [InlineData(2014, "WRITE", "§2014:14.9.47.2 SR9", "14.9.33.2")]
    [InlineData(2023, "WRITE", "§2023:14.9.51.3 SR9", "14.9.35.3")]
    [InlineData(2002, "REWRITE", "§2002:14.8.33.2 SR7", "14.8.47.2")]
    [InlineData(2014, "REWRITE", "§2014:14.9.33.2 SR6", "14.9.47.2")]
    [InlineData(2023, "REWRITE", "§2023:14.9.35.3 SR7", "14.9.51.3")]
    public void AMisalignedBitOperand_IsRefusedInTheWordsAndByTheClauseOfItsStatement(int edition, string statement, string clause, string otherClause)
    {
        string source = $"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PB8139.
            ENVIRONMENT DIVISION.
            INPUT-OUTPUT SECTION.
            FILE-CONTROL.
                SELECT F ASSIGN TO "PB8139.DAT" ORGANIZATION IS SEQUENTIAL.
            DATA DIVISION.
            FILE SECTION.
            FD F.
            01 R PIC X.
            WORKING-STORAGE SECTION.
            01 BT.
               05 B1 PIC 1(3) BIT.
               05 B2 PIC 1(8) BIT.
            PROCEDURE DIVISION.
            MAIN.
                OPEN I-O F.
                {statement} FILE F FROM B2.
                CLOSE F.
                STOP RUN.
            """;
        var (compiled, _, refusal) = new WiseOwlCobolCompiler(edition).CompileAndRun(source);
        Assert.False(compiled);
        Assert.Contains("COBOL7353", refusal, StringComparison.Ordinal);
        Assert.Contains($"a bit item in the FROM phrase of a {statement} statement with the FILE phrase shall be aligned on a byte boundary",
            refusal, StringComparison.Ordinal);
        Assert.Contains(clause, refusal, StringComparison.Ordinal);
        Assert.DoesNotContain(otherClause, refusal, StringComparison.Ordinal);
        Assert.DoesNotContain("passed by reference", refusal, StringComparison.Ordinal);
    }
}
