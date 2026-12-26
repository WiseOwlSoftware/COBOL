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
/// A reference in error draws the report of its own error, and no other. §2023:4.2.2 has a compiler "indicate violations of the
/// general formats and the explicit syntax rules": a second report that states a violation the source does not have (an alphabet phrase
/// "with no THROUGH phrase" where the phrase is written, a property no object has where the object's subscripts are wrong) sends the user to
/// the wrong word. Each row states every diagnostic code the source is to draw.
/// </summary>
public sealed class ReferenceInErrorDiagnosticTests : WiseOwlCobolTestBase
{
    private const string Class = """
        IDENTIFICATION DIVISION.
        CLASS-ID. RIEC INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NEXT-O USAGE OBJECT REFERENCE RIEC PROPERTY.
        01 O-PROP PIC X VALUE "b" PROPERTY.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS RIEC.

        """;

    private static string Program(string conditionName, string statement) => Class + $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. RIEP.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            ALPHABET AL IS "z" "y" "x" "c" "b" "a".
        REPOSITORY.
            CLASS RIEC PROPERTY NEXT-O PROPERTY O-PROP.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 GT TYPEDEF STRONG.
           05 OG USAGE OBJECT REFERENCE RIEC.
           05 TB USAGE OBJECT REFERENCE RIEC OCCURS 3 INDEXED BY IX.
        01 G  TYPE GT.
        01 O USAGE OBJECT REFERENCE RIEC.
        01 X PIC X.
        01 D1.
           05 DUP PIC X.
        01 D2.
           05 DUP PIC X.
        01 V PIC X.
           88 K-OK VALUE "z" THRU "c" IN AL.
           {conditionName}
        PROCEDURE DIVISION.
            {statement}
            STOP RUN.
        END PROGRAM RIEP.
        """;

    /// <summary>The object of a property reference (§2023:8.4.3.9.3 SR2), of an INVOKE statement and of a SET statement.</summary>
    [Theory]
    [InlineData("SET NEXT-O OF TB OF G (1) TO O.")]
    [InlineData("SET NEXT-O OF TB OF G (1 2) TO O.", "COBOL2097")]      // §2023:8.4.2.3.3 SR3
    [InlineData("SET NEXT-O OF TB OF G TO O.", "COBOL2270")]            // §2023:8.4.2.3.3 SR5
    [InlineData("SET NEXT-O OF OG OF G (1) TO O.", "COBOL2096")]        // §2023:8.4.2.3.3 SR1
    [InlineData("MOVE O-PROP OF TB OF G (1 2) TO X.", "COBOL2097")]
    [InlineData("SET NEXT-O OF NEXT-O OF TB OF G (1 2) TO O.", "COBOL2097")]
    [InlineData("SET NEXT-O OF DUP TO O.", "COBOL1639")]                // §2023:8.4.2.2: not unique
    [InlineData("SET NEXT-O OF NOPE TO O.", "COBOL1639")]
    [InlineData("SET NEXT-O OF X TO O.", "COBOL0843")]                  // §2023:8.4.3.9.3 SR2: no object reference
    [InlineData("INVOKE TB OF G (1 2) \"M\".", "COBOL2097")]
    [InlineData("SET O TO TB OF G (1 2).", "COBOL2097")]
    [InlineData("EVALUATE \"c\" WHEN \"z\" THRU X (1:1) IN NOAL CONTINUE END-EVALUATE.", "COBOL1997")]   // §2023:14.9.13.3 SR3
    public void AnObjectWhoseReferenceIsInError(string statement, params string[] codes) => Draws(Program("", statement), codes);

    /// <summary>The alphabet phrase of a condition-name's VALUE clause (§2023:13.18.63.3 SR25), whose THROUGH phrase is there or is not.</summary>
    [Theory]
    [InlineData("88 K VALUE \"z\" THRU NOPE IN AL.", "COBOL1639")]
    [InlineData("88 K VALUE NOPE THRU \"c\" IN AL.", "COBOL1639")]
    [InlineData("88 K VALUE NOPE IN AL.", "COBOL1639", "COBOL2176")]
    [InlineData("88 K VALUE \"z\" IN AL.", "COBOL2176")]
    [InlineData("88 K VALUE \"z\" THRU \"c\" IN NOAL.", "COBOL1997")]
    public void AConditionNameWhoseRangeIsInError(string conditionName, params string[] codes) => Draws(Program(conditionName, "CONTINUE."), codes);

    private void Draws(string source, string[] codes)
    {
        string path = Path.Combine(TempDir, "rie.cob");
        File.WriteAllText(path, source);
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(TempDir, "rie.dll"),
                CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.Equal(codes, result.Diagnostics.Errors().Select(e => e.Code).Order(StringComparer.Ordinal));
        }
    }
}
