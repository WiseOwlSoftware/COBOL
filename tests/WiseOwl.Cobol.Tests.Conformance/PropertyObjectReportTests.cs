// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>A rule broken inside identifier-3 of an object property (§2023:8.4.3.1.2 Format 7) is reported once, where the property is a SET receiver or
/// a sender: identifier-3 is a part of the written reference, and every resolution of the statement asks about the same written word.
/// The property reference has reports of its own.</summary>
public sealed class PropertyObjectReportTests
{
    private const string Source = """
        IDENTIFICATION DIVISION.
        CLASS-ID. W48CLS INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 O-PROP PIC X VALUE "b" PROPERTY.
        01 NEXT-O USAGE OBJECT REFERENCE W48CLS PROPERTY.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS W48CLS.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. W48PRG.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS W48CLS
            PROPERTY O-PROP
            PROPERTY NEXT-O.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GT TYPEDEF STRONG.
           05 TB USAGE OBJECT REFERENCE W48CLS OCCURS 3 INDEXED BY IX.
        01 G TYPE GT.
        01 HT.
           05 HIT PIC X OCCURS 3 INDEXED BY HX.
        01 O USAGE OBJECT REFERENCE W48CLS.
        01 X PIC X.
        LINKAGE SECTION.
        01 LK USAGE OBJECT REFERENCE W48CLS.
        PROCEDURE DIVISION.
            {0}.
            STOP RUN.
        END PROGRAM W48PRG.

        """;

    /// <summary>LK is in no USING phrase, so no statement may reference it (§2023:13.7.3 SR4): COBOL2746. HX is another table's index-name (§2023:8.4.2.3.3 SR4): COBOL1961.
    /// The format of a property prints OF alone (§2023:8.4.3.9.2): COBOL0843.</summary>
    [Theory]
    [InlineData("SET NEXT-O OF LK TO O", "COBOL2746")]
    [InlineData("SET O TO NEXT-O OF LK", "COBOL2746")]
    [InlineData("MOVE X TO O-PROP OF LK", "COBOL2746")]
    [InlineData("SET NEXT-O OF TB OF G (HX) TO O", "COBOL1961")]
    [InlineData("SET NEXT-O IN LK TO O", "COBOL2746", "COBOL0843")]
    public void AFaultOfThePropertysObject_IsReportedOnce(string statement, params string[] codes)
    {
        var (ok, diagnostics) = EditionHarness.Compile(string.Format(Source, statement), 2023);
        Assert.False(ok);
        Assert.Equal(codes.Order(), diagnostics.SelectMany(static d => Regex.Matches(d, @"error (COBOL\d{4})").Select(static m => m.Groups[1].Value)).Order());
    }
}
