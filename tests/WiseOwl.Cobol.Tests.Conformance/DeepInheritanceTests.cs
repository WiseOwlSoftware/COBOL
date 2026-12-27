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

    /// <summary>The same for interfaces: at every level two interfaces inherit from the one below and one inherits from both, so the last inherits from the first
    /// along two to the power of the number of levels paths. It has the first's method once (§2023:9.3.10), and an object of a class that
    /// implements the last is one of the first.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void TwoInterfacesOfOneBase_AtEveryLevel_AreOneInheritance(int edition)
    {
        const int levels = 40;
        var source = new StringBuilder("""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. K0.
            PROCEDURE DIVISION.
            METHOD-ID. WHO.
            PROCEDURE DIVISION.
            END METHOD WHO.
            END INTERFACE K0.

            """);
        void Interface(string name, params string[] parents) => source.Append($"""
            IDENTIFICATION DIVISION.
            INTERFACE-ID. {name} INHERITS FROM {string.Join(' ', parents)}.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                {string.Join(' ', parents.Select(p => $"INTERFACE {p}"))}.
            PROCEDURE DIVISION.
            END INTERFACE {name}.

            """);
        for (int i = 1; i <= levels; i++)
        {
            Interface($"A{i}", $"K{i - 1}");
            Interface($"B{i}", $"K{i - 1}");
            Interface($"K{i}", $"A{i}", $"B{i}");
        }
        source.Append($"""
            IDENTIFICATION DIVISION.
            CLASS-ID. C INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE K{levels}.
            OBJECT. IMPLEMENTS K{levels}.
            PROCEDURE DIVISION.
            METHOD-ID. WHO.
            PROCEDURE DIVISION.
                DISPLAY "WHO OF C".
            END METHOD WHO.
            END OBJECT.
            END CLASS C.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DEEPINT.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS C INTERFACE K0.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE C.
            01 I USAGE OBJECT REFERENCE K0.
            PROCEDURE DIVISION.
                INVOKE C "NEW" RETURNING O
                SET I TO O
                INVOKE I "WHO"
                STOP RUN.
            END PROGRAM DEEPINT.
            """);
        var (exit, stdout, stderr) = new WiseOwlCobolCompiler(edition).CompileAndRunExit(source.ToString());
        Assert.Equal((0, ""), (exit, stderr));
        Assert.Equal("WHO OF C", stdout.Trim());
    }
}
