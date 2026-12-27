// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The message of an object view whose object does not conform to the description (ISO §2023:8.4.3.5.4 GR2 to GR6) names the class of the object and the class or
/// interface of the AS phrase by the words the source declares. No name the compiler gives a generated type is in it.
/// </summary>
public sealed class ObjectViewMessageTests
{
    private const string Classes = """
        IDENTIFICATION DIVISION.
        INTERFACE-ID. Can-Swim.
        PROCEDURE DIVISION.
        END INTERFACE Can-Swim.
        IDENTIFICATION DIVISION.
        CLASS-ID. Dog-Kind INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS Dog-Kind.
        IDENTIFICATION DIVISION.
        CLASS-ID. Rock-Kind INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS Rock-Kind.
        IDENTIFICATION DIVISION.
        CLASS-ID. Last-Kind IS FINAL INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS Last-Kind.

        """;

    [Theory]
    [InlineData("Dog-Kind", "'DOG-KIND'")]
    [InlineData("Dog-Kind ONLY", "'DOG-KIND' ONLY")]
    [InlineData("FACTORY OF Dog-Kind", "'FACTORY OF DOG-KIND'")]
    [InlineData("FACTORY OF Dog-Kind ONLY", "'FACTORY OF DOG-KIND' ONLY")]
    [InlineData("Last-Kind", "'LAST-KIND'")]
    [InlineData("FACTORY OF Last-Kind", "'FACTORY OF LAST-KIND'")]
    [InlineData("Can-Swim", "'CAN-SWIM'")]
    public void TheMessage_NamesTheDeclaredWords(string view, string described)
    {
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            var (exit, _, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(Classes + $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. VIEWMSG.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS Dog-Kind CLASS Rock-Kind CLASS Last-Kind INTERFACE Can-Swim.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 R USAGE OBJECT REFERENCE Rock-Kind.
                01 U USAGE OBJECT REFERENCE.
                PROCEDURE DIVISION.
                    INVOKE Rock-Kind "NEW" RETURNING R
                    SET U TO R
                    IF U AS {view} = NULL DISPLAY "NULL" END-IF
                    STOP RUN.
                END PROGRAM VIEWMSG.
                """);
            Assert.NotEqual(0, exit);
            Assert.Contains("the object referenced is class 'ROCK-KIND'", stderr, StringComparison.OrdinalIgnoreCase);
            Assert.Contains($"the object-view's description ({described})", stderr, StringComparison.OrdinalIgnoreCase);
            Assert.DoesNotContain("__", stderr, StringComparison.Ordinal);
        }
    }
}
