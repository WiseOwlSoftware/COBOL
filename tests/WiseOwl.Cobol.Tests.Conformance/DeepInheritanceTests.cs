// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// A long derivation in which every class overrides one method. An INVOKE on an object of the last class runs that class's method (ISO §2023:9.3.5),
/// through a typed and through a universal object reference, and a method only the first class has is reached from the last.
/// The number of levels is one at which work that doubles with each level does not come to an end.
/// </summary>
public sealed class DeepInheritanceTests
{
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnOverrideAtEveryLevel_RunsTheMethodOfTheObjectsClass(int edition)
    {
        const int levels = 40;
        var source = new StringBuilder();
        for (int i = 0; i < levels; i++)
        {
            string parent = i == 0 ? "BASE" : $"K{i - 1}";
            source.Append($"""
                IDENTIFICATION DIVISION.
                CLASS-ID. K{i} INHERITS {parent}.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS {parent}.
                OBJECT.
                PROCEDURE DIVISION.
                {(i == 0 ? "METHOD-ID. FIRST-ONLY.\nPROCEDURE DIVISION.\n    DISPLAY \"FIRST\".\nEND METHOD FIRST-ONLY.\n" : "")}METHOD-ID. WHO{(i == 0 ? "" : " OVERRIDE")}.
                PROCEDURE DIVISION.
                    DISPLAY "LEVEL {i}".
                END METHOD WHO.
                END OBJECT.
                END CLASS K{i}.

                """);
        }
        source.Append($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DEEPINH.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS K0 CLASS K{levels - 1}.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE K0.
            01 U USAGE OBJECT REFERENCE.
            PROCEDURE DIVISION.
                INVOKE K{levels - 1} "NEW" RETURNING O
                SET U TO O
                INVOKE O "WHO"
                INVOKE U "WHO"
                INVOKE O "FIRST-ONLY"
                STOP RUN.
            END PROGRAM DEEPINH.
            """);
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source.ToString());
        Assert.Equal((0, ""), (exit, stderr));
        Assert.Equal($"LEVEL {levels - 1}\nLEVEL {levels - 1}\nFIRST", stdout.ReplaceLineEndings("\n").TrimEnd());
    }
}
