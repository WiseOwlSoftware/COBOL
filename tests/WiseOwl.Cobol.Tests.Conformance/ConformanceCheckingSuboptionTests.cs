// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// <c>--conformance-checking on|off</c>, end to end. ISO §2023:4.2.2: "This warning mechanism shall provide a suboption
/// for selection or suppression of checking for violations of the set of conformance rules specified in 14.8.2, Parameters and 14.8.3,
/// Returning items, and in 9.3.8.2.3, Conformance between interfaces." Each arm of the set is one row: its violation is the error it
/// is today with the suboption on (the default), and with it off the SAME source compiles, because no rule of the set is asked. The
/// arms are the CALL's argument rules (§2023:14.8.2.3.2, §2023:14.8.2.1's count, §2023:14.8.3's returning item), the function-identifier's
/// (§2023:8.4.3.2.3 SR13), INVOKE's through an interface prototype, and §2023:9.3.8.2.3 for an override (§2023:11.7.3 SR9).
/// </summary>
public sealed class ConformanceCheckingSuboptionTests
{
    private static readonly int[] Editions = [2002, 2014, 2023];

    private static void OnRefusesOffCompiles(string source, string code) => OnRefusesOffCompiles(source, code, Editions);

    private static void OnRefusesOffCompiles(string source, string code, int[] editions)
    {
        foreach (int edition in editions)
        {
            var on = EditionHarness.CompileFull(source, edition);
            Assert.False(on.Ok, $"--std {edition}: the violation compiled with the checking on");
            Assert.Contains(on.Errors, e => e.Contains(code, StringComparison.Ordinal));
            var off = EditionHarness.CompileFull(source, edition, conformanceChecking: false);
            Assert.True(off.Ok, $"--std {edition}: {string.Join("\n", off.Errors)}");
            Assert.DoesNotContain(off.Errors, e => e.Contains(code, StringComparison.Ordinal));
        }
    }

    private const string NestedHead =
        """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. CCSOUT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 WS-A PIC 9(4) VALUE 7.
        01 WS-R PIC 9(4) VALUE 0.
        01 WS-X PIC X(4) VALUE "ABCD".
        PROCEDURE DIVISION.
        """;

    private static string Nested(string callStatement, string innerHeader) =>
        NestedHead + "\n    " + callStatement + "\n    STOP RUN.\n"
        + """
          IDENTIFICATION DIVISION.
          PROGRAM-ID. CCSIN.
          DATA DIVISION.
          LINKAGE SECTION.
          01 L-X PIC X(4).
          01 L-R PIC 9(4).
          01 L-Q PIC 9(4).
          """
        + "\nPROCEDURE DIVISION" + innerHeader + ".\n    GOBACK.\nEND PROGRAM CCSIN.\nEND PROGRAM CCSOUT.\n";

    /// <summary>§2023:14.8.2.3.2 GRL2.2: a PIC 9(4) argument BY REFERENCE against a PIC X(4) formal differs in PICTURE (COBOL1688).</summary>
    [Fact]
    public void ByReferenceArgumentOfAnotherPicture_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(Nested("CALL \"CCSIN\" AS NESTED USING BY REFERENCE WS-A", " USING BY REFERENCE L-X"), "COBOL1688");

    /// <summary>§2023:14.8.2.3.3: a PIC X(4) argument BY CONTENT into a PIC 9(4) formal is not the COMPUTE/MOVE the rule asks (COBOL1688).</summary>
    [Fact]
    public void ByContentArgumentOfAnotherCategory_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(Nested("CALL \"CCSIN\" AS NESTED USING BY CONTENT WS-X", " USING BY REFERENCE L-R"), "COBOL1688");

    /// <summary>§2023:14.8.2.1: the argument count equals the formal count save trailing OPTIONAL formals (COBOL1684): a SHORTFALL is a
    /// conformance violation the suboption governs.</summary>
    [Fact]
    public void ArgumentShortfall_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(Nested("CALL \"CCSIN\" AS NESTED", " USING BY REFERENCE L-X"), "COBOL1684");

    /// <summary>An argument beyond the last formal parameter has no formal to cross into: it is refused whatever the suboption says
    /// (<c>ParameterConformance.CountViolated</c>).</summary>
    [Fact]
    public void ArgumentBeyondTheLastFormal_IsRefused_WhateverTheSuboptionSays()
    {
        string source = Nested("CALL \"CCSIN\" AS NESTED USING BY REFERENCE WS-R WS-R", " USING BY REFERENCE L-R");
        foreach (bool checking in new[] { true, false })
        {
            var r = EditionHarness.CompileFull(source, 2023, conformanceChecking: checking);
            Assert.False(r.Ok);
            Assert.Contains(r.Errors, e => e.Contains("COBOL1684", StringComparison.Ordinal));
        }
    }

    /// <summary>§2023:14.8.3.1: a returning item is specified in the activating statement if and only if the activated element specifies
    /// one (COBOL1736).</summary>
    [Fact]
    public void ReturningItemPresence_IsCheckedOnly_WithTheSuboptionOn()
    {
        OnRefusesOffCompiles(Nested("CALL \"CCSIN\" AS NESTED USING BY REFERENCE WS-R", " USING BY REFERENCE L-R RETURNING L-Q"), "COBOL1736");
    }

    /// <summary>A RETURNING item the activated program does not declare has nothing to deliver from: refused whatever the suboption says.</summary>
    [Fact]
    public void ReturningItemTheCalleeDoesNotDeclare_IsRefused_WhateverTheSuboptionSays()
    {
        string source = Nested("CALL \"CCSIN\" AS NESTED USING BY REFERENCE WS-R RETURNING WS-A", " USING BY REFERENCE L-R");
        foreach (bool checking in new[] { true, false })
        {
            var r = EditionHarness.CompileFull(source, 2023, conformanceChecking: checking);
            Assert.False(r.Ok);
            Assert.Contains(r.Errors, e => e.Contains("COBOL1736", StringComparison.Ordinal));
        }
    }

    /// <summary>The function-identifier's twin (§2023:8.4.3.2.3 SR13 → §2023:14.8.2; COBOL2470).</summary>
    [Fact]
    public void FunctionArgumentOfAnotherPicture_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(
            """
            IDENTIFICATION DIVISION.
            FUNCTION-ID. CCSFN.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L-X PIC 9(4).
            01 L-R PIC 9(4).
            PROCEDURE DIVISION USING L-X RETURNING L-R.
                MOVE L-X TO L-R
                GOBACK.
            END FUNCTION CCSFN.

            IDENTIFICATION DIVISION.
            PROGRAM-ID. CCSFNM.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                FUNCTION CCSFN.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 WX PIC X(4) VALUE "0013".
            01 WR PIC 9(4).
            PROCEDURE DIVISION.
                COMPUTE WR = FUNCTION CCSFN(WX)
                DISPLAY "X=" WR
                STOP RUN.
            END PROGRAM CCSFNM.
            """, "COBOL2470");

    /// <summary>INVOKE through an interface-typed receiver: a PIC 9(6) argument against the prototype's PIC 9(4) formal
    /// (§2023:14.9.23.3 SR4e → §2023:14.8.2.3.2 GRL2.2; COBOL0828).</summary>
    [Fact]
    public void InvokeArgumentOfAnotherPicture_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(
            """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CCSINV.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CCSCLS
                INTERFACE CCSIFC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 C USAGE OBJECT REFERENCE CCSIFC.
            01 WS-WIDE PIC 9(6) VALUE 000007.
            PROCEDURE DIVISION.
            MAIN.
                INVOKE CCSCLS "NEW" RETURNING C.
                INVOKE C "ADDV" USING WS-WIDE.
                STOP RUN.
            END PROGRAM CCSINV.

            IDENTIFICATION DIVISION.
            INTERFACE-ID. CCSIFC.
            PROCEDURE DIVISION.
            METHOD-ID. ADDV.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-V PIC 9(4).
            PROCEDURE DIVISION USING LK-V.
            END METHOD ADDV.
            END INTERFACE CCSIFC.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSCLS INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE
                INTERFACE CCSIFC.
            IDENTIFICATION DIVISION.
            OBJECT. IMPLEMENTS CCSIFC.
            PROCEDURE DIVISION.
            METHOD-ID. ADDV.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-V PIC 9(4).
            PROCEDURE DIVISION USING LK-V.
            MAIN.
                CONTINUE.
            END METHOD ADDV.
            END OBJECT.
            END CLASS CCSCLS.
            """, "COBOL0828");

    /// <summary>§2023:9.3.8.2.3 over an IMPLEMENTS pair (§2023:9.3.11): the emitted class realizes the prototype's signature as a .NET
    /// interface member, so a method whose formal differs from the prototype's is refused whatever the suboption says (COBOL0841).</summary>
    [Fact]
    public void ImplementsPairOfAnotherDescription_IsRefused_WhateverTheSuboptionSays()
    {
        const string source =
            """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CCSIMP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CCSIMC
                INTERFACE CCSIMI.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 C USAGE OBJECT REFERENCE CCSIMI.
            01 WS-V PIC 9(4) VALUE 42.
            PROCEDURE DIVISION.
            MAIN.
                INVOKE CCSIMC "NEW" RETURNING C.
                INVOKE C "SHOW" USING WS-V.
                STOP RUN.
            END PROGRAM CCSIMP.

            IDENTIFICATION DIVISION.
            INTERFACE-ID. CCSIMI.
            PROCEDURE DIVISION.
            METHOD-ID. SHOW.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-V PIC 9(4).
            PROCEDURE DIVISION USING LK-V.
            END METHOD SHOW.
            END INTERFACE CCSIMI.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSIMC INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE
                INTERFACE CCSIMI.
            IDENTIFICATION DIVISION.
            OBJECT. IMPLEMENTS CCSIMI.
            PROCEDURE DIVISION.
            METHOD-ID. SHOW.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK-V PIC X(6).
            PROCEDURE DIVISION USING LK-V.
            MAIN.
                CONTINUE.
            END METHOD SHOW.
            END OBJECT.
            END CLASS CCSIMC.
            """;
        foreach (bool checking in new[] { true, false })
        {
            var r = EditionHarness.CompileFull(source, 2023, conformanceChecking: checking);
            Assert.False(r.Ok);
            Assert.Contains(r.Errors, e => e.Contains("COBOL0841", StringComparison.Ordinal));
        }
    }

    /// <summary>§2023:9.3.8.2.3 over an override (§2023:11.7.3 SR9): PIC 9(5) overriding PIC 9(4) (COBOL0829).</summary>
    [Fact]
    public void OverrideOfAnotherDescription_IsCheckedOnly_WithTheSuboptionOn() =>
        OnRefusesOffCompiles(
            """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CCSOV.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            END PROGRAM CCSOV.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSB.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC 9(4).
            PROCEDURE DIVISION USING L.
            MAIN.
                DISPLAY L.
            END METHOD M.
            END OBJECT.
            END CLASS CCSB.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSS INHERITS FROM CCSB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CCSB.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC 9(5).
            PROCEDURE DIVISION USING L.
            MAIN.
                DISPLAY L.
            END METHOD M.
            END OBJECT.
            END CLASS CCSS.
            """, "COBOL0829");

    /// <summary>§2002:11.2.2 SR7 over a method-name inherited from two superclasses: PIC 9(4) and PIC 9(5), and neither method conforms to the
    /// other (COBOL2791). §2014:11.3.2 and §2023:11.3.3 have no such rule, so there the class is legal and the suboption asks nothing.</summary>
    [Fact]
    public void TwoInheritedMethodsOfOtherDescriptions_AreCheckedOnly_In2002_WithTheSuboptionOn()
    {
        const string source =
            """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. CCSTW.
            PROCEDURE DIVISION.
            MAIN.
                STOP RUN.
            END PROGRAM CCSTW.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSA.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC 9(4).
            PROCEDURE DIVISION USING L.
            MAIN.
                DISPLAY L.
            END METHOD M.
            END OBJECT.
            END CLASS CCSA.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSC.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M.
            DATA DIVISION.
            LINKAGE SECTION.
            01 L PIC 9(5).
            PROCEDURE DIVISION USING L.
            MAIN.
                DISPLAY L.
            END METHOD M.
            END OBJECT.
            END CLASS CCSC.

            IDENTIFICATION DIVISION.
            CLASS-ID. CCSD INHERITS FROM CCSA CCSC.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CCSA
                CLASS CCSC.
            END CLASS CCSD.
            """;
        OnRefusesOffCompiles(source, "COBOL2791", [2002]);
        foreach (int edition in (int[])[2014, 2023])
        {
            var on = EditionHarness.CompileFull(source, edition);
            Assert.True(on.Ok, $"--std {edition}: {string.Join("\n", on.Errors)}");
        }
    }
}
