// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The witnesses for two Annex A.1 locale determinations, each pinned through an observable that
/// cannot drift with CLDR's date or number formats: the COLLATION ORDER of "ñu" and "nz" under
/// <c>ALPHABET … IS LOCALE</c> with no locale-name, which §2023:12.3.7.4 GR7e (cite.py OK) defines "by the locale that is
/// current". Spanish has sorted ñ as a letter of its own after n in every CLDR release, so "nz" precedes "ñu"; German,
/// and the root collation, treat ñ as n with a secondary (accent) difference, so the primary letters u and z decide and
/// "ñu" precedes "nz".
/// <list type="bullet">
/// <item><b>DOC-A.1-118</b> — "Locale specification (how user and system defaults defined; at least one user and one
/// system default)" (cite.py OK §2023:A.1 118)). §2023:8.2.1 (cite.py OK): "The implementor shall specify the manner in which
/// the user default locale is defined and shall provide at least one user default locale for use in computing
/// environments that do not provide a user default locale", and the same of the system default. DETERMINATION: the user
/// default is <c>WISEOWL_COBOL_USER_LOCALE</c> when it is set, else the process culture, else the root; the system default is
/// <c>WISEOWL_COBOL_SYSTEM_LOCALE</c>, else the host's installed UI culture, else the root; a variable's value is a locale name
/// in the item-119 notation (trimmed; <c>C</c> names the root). The current locale starts as the user default
/// (§2023:14.6.6 GR1, cite.py OK), and <c>SET LOCALE LC_ALL TO SYSTEM-DEFAULT</c> / <c>USER-DEFAULT</c> switch it
/// (§2023:14.9.39.4).</item>
/// <item><b>DOC-A.1-120</b> — "Locale switch (whether a switch by a non-COBOL runtime module is recognized by COBOL)"
/// (cite.py OK §2023:A.1 120)). §2023:8.2.1 (cite.py OK): "It is implementor-defined whether, and for which locale categories, a
/// switch of current locale by a non-COBOL runtime module is utilized by COBOL." DETERMINATION: no, for every category:
/// the run unit reads the process culture once, when it starts, and a later change of <c>CultureInfo.CurrentCulture</c>
/// by the .NET host is not utilized, not even by <c>SET LOCALE … TO USER-DEFAULT</c>, whose user default is the one the
/// run unit started with. §2023:8.2.1 (cite.py OK) says a default switched by a non-COBOL module "is not utilized by COBOL unless a SET
/// statement is executed to make it the current runtime locale": the SET is necessary, and whether the switch is recognized at all is the
/// implementor's to specify (§2023:14.6.6 GR1; of the user-default locale by name, §2023:D.14.3.2.3 and §2002:E.13.2.1.2; all cite.py OK).
/// The next run unit starts from the culture in effect then.</item>
/// </list>
/// </summary>
public sealed class DefaultLocaleDeterminationTests
{
    private const string Program = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. A118LOC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        OBJECT-COMPUTER. GENERIC-BOX
            PROGRAM COLLATING SEQUENCE IS LOC.
        SPECIAL-NAMES.
            ALPHABET LOC IS LOCALE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NT PIC X(2) VALUE "ñu".
        01 NZ PIC X(2) VALUE "nz".
        01 TAG PIC X(7).
        PROCEDURE DIVISION.
        MAIN.
            MOVE "CURRENT" TO TAG
            PERFORM SHOW-ORDER
            SET LOCALE LC_ALL TO SYSTEM-DEFAULT
            MOVE "SYSTEM" TO TAG
            PERFORM SHOW-ORDER
            SET LOCALE LC_ALL TO USER-DEFAULT
            MOVE "USER" TO TAG
            PERFORM SHOW-ORDER
            GOBACK.
        SHOW-ORDER.
            IF NT < NZ
                DISPLAY TAG " N-TILDE-FIRST"
            ELSE
                DISPLAY TAG " NZ-FIRST"
            END-IF.
        END PROGRAM A118LOC.
        """;

    private const string SpanishFirst = "CURRENT NZ-FIRST\nSYSTEM  N-TILDE-FIRST\nUSER    NZ-FIRST";
    private const string SpanishSystem = "CURRENT N-TILDE-FIRST\nSYSTEM  NZ-FIRST\nUSER    N-TILDE-FIRST";
    private const string RootThroughout = "CURRENT N-TILDE-FIRST\nSYSTEM  N-TILDE-FIRST\nUSER    N-TILDE-FIRST";

    private static readonly string UserVariable = WiseOwl.Cobol.Runtime.Control.LocaleState.UserDefaultVariable;
    private static readonly string SystemVariable = WiseOwl.Cobol.Runtime.Control.LocaleState.SystemDefaultVariable;

    /// <summary>Each environment at each edition: §2002:8.2 asks for the same two defaults (docs/CONFORMANCE.md 2002-DOC-B.1-91), and
    /// so does COBOL-2014 (§2014:A.1 item 107, 2014-DOC-A.1-107).</summary>
    public static TheoryData<int, string, string?, string?, string?, string> Environments => new()
    {
        // Each default from its own variable, and the two kept apart: swapping the variables swaps the orders.
        { 2002, "user es, system de", "es-ES", "de-DE", null, SpanishFirst },
        { 2014, "user es, system de", "es-ES", "de-DE", null, SpanishFirst },
        { 2023, "user es, system de", "es-ES", "de-DE", null, SpanishFirst },
        { 2002, "user de, system es", "de-DE", "es-ES", null, SpanishSystem },
        { 2014, "user de, system es", "de-DE", "es-ES", null, SpanishSystem },
        { 2023, "user de, system es", "de-DE", "es-ES", null, SpanishSystem },
        // The value is trimmed and read in the item-119 notation: C is the root; a POSIX spelling names its locale.
        { 2002, "user C, system POSIX spelling", "C", " es_ES.UTF-8 ", null, SpanishSystem },
        { 2014, "user C, system POSIX spelling", "C", " es_ES.UTF-8 ", null, SpanishSystem },
        { 2023, "user C, system POSIX spelling", "C", " es_ES.UTF-8 ", null, SpanishSystem },
        // Neither variable set, in an environment with no culture data: both defaults still exist, as the root.
        { 2002, "no variables, invariant globalization", null, null, "1", RootThroughout },
        { 2014, "no variables, invariant globalization", null, null, "1", RootThroughout },
        { 2023, "no variables, invariant globalization", null, null, "1", RootThroughout },
    };

    [Theory]
    [MemberData(nameof(Environments))]
    public void TheUserAndSystemDefaults_AreDefinedByTheirEnvironmentVariables(
        int edition, string environment, string? user, string? system, string? invariantGlobalization, string expected)
    {
        string dir = ScratchDirectory.Create("a118loc");
        try
        {
            NonCobolElement.CompileCobol(dir, "A118LOC", Program, edition);
            var env = new Dictionary<string, string?>
            {
                [UserVariable] = user,
                [SystemVariable] = system,
                ["DOTNET_SYSTEM_GLOBALIZATION_INVARIANT"] = invariantGlobalization,
            };
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "A118LOC.dll"), dir, env: env);
            Assert.True(expected == stdout, $"{environment}: expected\n{expected}\nbut got\n{stdout}");
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    private const string CategoriesProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. A118CAT.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        OBJECT-COMPUTER. GENERIC-BOX
            PROGRAM COLLATING SEQUENCE IS LOC.
        SPECIAL-NAMES.
            ALPHABET LOC IS LOCALE
            LOCALE L-ES IS "es-ES"
            LOCALE L-US IS "en-US".
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NT PIC X(2) VALUE "ñu".
        01 NZ PIC X(2) VALUE "nz".
        01 D PIC X(8) VALUE "20021221".
        01 M PIC $ZZ9.99 LOCALE SIZE 20.
        01 M-ES PIC $ZZ9.99 LOCALE L-ES SIZE 20.
        01 M-US PIC $ZZ9.99 LOCALE L-US SIZE 20.
        PROCEDURE DIVISION.
        MAIN-P.
            IF NT < NZ DISPLAY "COLLATE US" ELSE DISPLAY "COLLATE ES".
            IF FUNCTION LOCALE-DATE(D) = FUNCTION LOCALE-DATE(D, L-ES) DISPLAY "TIME ES".
            IF FUNCTION LOCALE-DATE(D) = FUNCTION LOCALE-DATE(D, L-US) DISPLAY "TIME US".
            MOVE 12.5 TO M M-ES M-US.
            IF M = M-ES DISPLAY "MONETARY ES".
            IF M = M-US DISPLAY "MONETARY US".
            STOP RUN.
        """;

    /// <summary>§2002:14.5.6 GR1: "At run unit activation, the user default locale becomes the current locale for the run unit for all
    /// locale categories" (§2014:14.6.6 GR1, the same words). A program of either edition that sets no locale is run with the user and the system default different, and then with the two exchanged.
    /// Three categories are read here, LC_CTYPE in the next test, through what the clause says uses the current one: LC_COLLATE through the alphabet that names no locale (GR4),
    /// LC_MONETARY through a LOCALE phrase with no locale-name (GR6) and LC_TIME through LOCALE-DATE with no locale argument (GR8). The last two are
    /// compared with the same operation given each locale by name, so no CLDR format is written here.</summary>
    [Theory]
    [InlineData(2002, "es-ES", "en-US", "COLLATE ES\nTIME ES\nMONETARY ES")]
    [InlineData(2002, "en-US", "es-ES", "COLLATE US\nTIME US\nMONETARY US")]
    [InlineData(2014, "es-ES", "en-US", "COLLATE ES\nTIME ES\nMONETARY ES")]
    [InlineData(2014, "en-US", "es-ES", "COLLATE US\nTIME US\nMONETARY US")]
    public void ARunUnit_StartsInTheUserDefaultLocale_ForEveryCategoryRead(int edition, string user, string system, string expected)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun(CategoriesProgram,
            new Dictionary<string, string?> { [UserVariable] = user, [SystemVariable] = system });
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout);
    }

    private const string ClassificationProgram = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. A118CTY.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        OBJECT-COMPUTER. GENERIC-BOX
            CHARACTER CLASSIFICATION IS LOCALE.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC X(1) VALUE "i".
        PROCEDURE DIVISION.
        MAIN-P.
            IF FUNCTION UPPER-CASE(A) = "I" DISPLAY "CTYPE US" ELSE DISPLAY "CTYPE TR".
            STOP RUN.
        """;

    /// <summary>§2002:14.5.6 GR1 for LC_CTYPE: CHARACTER CLASSIFICATION IS LOCALE takes the classification of the current locale
    /// (§2002:12.2.5.3 GR5b), and UPPER-CASE its uppercase letters (§2002:15.78.3 RV2). The uppercase of "i" is "I" in English and the
    /// dotted capital in Turkish, so the answer shows which of the two defaults the run unit started in. COBOL-2014 starts the run unit
    /// in the same locale (§2014:14.6.6 GR1).</summary>
    [Theory]
    [InlineData(2002, "tr-TR", "en-US", "CTYPE TR")]
    [InlineData(2002, "en-US", "tr-TR", "CTYPE US")]
    [InlineData(2014, "tr-TR", "en-US", "CTYPE TR")]
    [InlineData(2014, "en-US", "tr-TR", "CTYPE US")]
    public void ARunUnit_StartsInTheUserDefaultLocale_ForCharacterClassification(int edition, string user, string system, string expected)
    {
        var (ok, stdout, detail) = new WiseOwlCobolCompiler(edition).CompileAndRun(ClassificationProgram,
            new Dictionary<string, string?> { [UserVariable] = user, [SystemVariable] = system });
        Assert.True(ok, detail);
        Assert.Equal(expected, stdout);
    }

    /// <summary>The non-COBOL element: a .NET host that sets the process culture, begins a run unit
    /// (<c>RunUnit.Run</c>, which reads the locale from the process at that moment, A.1 item 167), switches the culture
    /// while the run unit is active, calls the program again through its generated host entry, and finally begins a
    /// second run unit.</summary>
    private const string Host = """
        using System;
        using System.Globalization;
        using WiseOwl.Cobol.Runtime.Control;

        public static class A120Host
        {
            public static int Main()
            {
                CultureInfo.CurrentCulture = new CultureInfo("es-ES");
                RunUnit.Run(_ =>
                {
                    Console.WriteLine("RUN UNIT 1, CULTURE es-ES");
                    Cobol.A118LOC.A118LOC.Call();
                    CultureInfo.CurrentCulture = new CultureInfo("de-DE");
                    Console.WriteLine("RUN UNIT 1, HOST SWITCHED TO de-DE");
                    Cobol.A118LOC.A118LOC.Call();
                });
                RunUnit.Run(_ =>
                {
                    Console.WriteLine("RUN UNIT 2, CULTURE de-DE");
                    Cobol.A118LOC.A118LOC.Call();
                });
                return 0;
            }
        }
        """;

    /// <summary>One determination for every edition that has locales (§2014:14.6.10 GR4 for the reset, §2014:A.1 item 109 for the
    /// switch): §2002:8.2 on the switch (2002-DOC-B.1-93), and §2002:14.5.10 GR5, "the implementor specifies whether the locale is
    /// reset to the locale in effect when the run unit was activated" (2002-DOC-B.1-135, DOC-A.1-168): a run unit's locale ends with it.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AHostCultureSwitchDuringARunUnit_IsNotUtilized_ButTheNextRunUnitStartsFromIt(int edition)
    {
        string dir = ScratchDirectory.Create("a120host");
        try
        {
            NonCobolElement.CompileCobol(dir, "A118LOC", Program, edition);
            NonCobolElement.CompileCSharp(dir, "A120HOST", Host, "A118LOC", "A118LOC");
            // The defaults must come from the process culture, so neither variable may be set; the system default is
            // then the host's installed UI culture, which this test does not control, so the expected SYSTEM lines are
            // not asserted — the first and third lines of each block are.
            var env = new Dictionary<string, string?> { [UserVariable] = null, [SystemVariable] = null };
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "A120HOST.dll"), dir, env: env);
            var lines = stdout.Split('\n');
            Assert.True(lines.Length == 12, stdout);
            Assert.Equal(
                "RUN UNIT 1, CULTURE es-ES|CURRENT NZ-FIRST|USER    NZ-FIRST|" +
                "RUN UNIT 1, HOST SWITCHED TO de-DE|CURRENT NZ-FIRST|USER    NZ-FIRST|" +
                "RUN UNIT 2, CULTURE de-DE|CURRENT N-TILDE-FIRST|USER    N-TILDE-FIRST",
                string.Join("|", lines.Where(l => !l.StartsWith("SYSTEM", StringComparison.Ordinal))));
            Assert.Equal(0, exit);
            Assert.Equal("", stderr);
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
