// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// The standard class BASE (ISO/IEC 1989:2023 §16). The end-to-end run over New and
/// FactoryObject through every receiver form (class-name, FACTORY OF reference, SELF in an inherited factory
/// method, a reference described BASE, a universal reference) is the golden <c>conformance:cases/16.2.1-New-method/pb1548_standard_class_base</c>;
/// the class-name refusal and the inline refusal are the negatives <c>pb1548-new-without-base</c> and
/// <c>pb1548-inline-new-active-class</c>. These cases pin the arms the goldens do not reach: New refused through
/// each OTHER §2023:14.9.23.3 receiver rule, the REPOSITORY requirement, the §2023:12.3.8.4 GR6 precedence of a group-defined
/// class named BASE, FactoryObject's override rules, and the runtime conformance of a universal New.
/// </summary>
public sealed class StandardClassBaseTests
{
    private static IReadOnlyList<Diagnostic> ErrorsOf(string source, int edition = 2002)
    {
        var (ok, errors, _) = EditionHarness.CompileFull(source, edition);
        Assert.False(ok, "must be rejected");
        return errors;
    }

    private static (bool Ok, string Stdout, string Detail) CompileAndRun(string source, int edition = 2002)
    {
        string dir = ScratchDirectory.Create("WiseOwlCobol_Base");
        try
        {
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, "prog.cob"), source);
            string dll = Path.Combine(dir, "prog.dll");
            var r = CompiledProgramCache.Compile(new WiseOwl.Cobol.Compiler.CompilerDriver.Options(src, EditionInfo.Of(edition), dll, SourceFormat: TestSourceFormat.Inline));
            Assert.True(r.Success, "must compile strict: " + string.Join("\n", r.Diagnostics.Errors()));
            return CutRunner.Run(dll, dir);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>§2023:14.9.23.3 SR4f: SELF "New" in a factory method names a method of "the factory interface of the
    /// class containing the INVOKE statement" — which has no New unless the class inherits BASE.</summary>
    [Fact]
    public void SelfNew_InFactoryOfAClassWithoutBase_Is2448_Sr4f()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            CLASS-ID. SCB1.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. MAKE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE SCB1.
            PROCEDURE DIVISION RETURNING LK.
                INVOKE SELF "NEW" RETURNING LK.
            END METHOD MAKE.
            END FACTORY.
            END CLASS SCB1.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL2448");
        EditionHarness.AssertHasDiagnostic(errors, "SR4f");
    }

    /// <summary>§2023:14.9.23.3 SR4h: SUPER "New" in a factory method names a method of "the factory interface of a
    /// class inherited by the class containing the INVOKE statement" — here a superclass that does not inherit
    /// BASE either.</summary>
    [Fact]
    public void SuperNew_WhenTheSuperclassLacksBase_Is2448_Sr4h()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            CLASS-ID. SCB2A.
            END CLASS SCB2A.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB2B INHERITS FROM SCB2A.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB2A.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. MAKE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE SCB2B.
            PROCEDURE DIVISION RETURNING LK.
                INVOKE SUPER "NEW" RETURNING LK.
            END METHOD MAKE.
            END FACTORY.
            END CLASS SCB2B.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL2448");
        EditionHarness.AssertHasDiagnostic(errors, "SR4h");
    }

    /// <summary>§2023:14.9.23.3 SR4a: through a reference described FACTORY OF a class, literal-1 names "a method
    /// contained in the factory interface of that object-class-name".</summary>
    [Fact]
    public void FactoryOfReferenceNew_OnAClassWithoutBase_Is2448_Sr4a()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCB3M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB3.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 F USAGE OBJECT REFERENCE FACTORY OF SCB3.
            01 O USAGE OBJECT REFERENCE SCB3.
            PROCEDURE DIVISION.
                SET F TO SCB3
                INVOKE F "NEW" RETURNING O
                STOP RUN.
            END PROGRAM SCB3M.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB3.
            END CLASS SCB3.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL2448");
        EditionHarness.AssertHasDiagnostic(errors, "SR4a");
    }

    /// <summary>§2023:14.9.23.3 SR4c: through a reference described FACTORY OF ACTIVE-CLASS, literal-1 names "a method
    /// contained in the factory interface of the class containing the INVOKE statement" — no New without BASE.</summary>
    [Fact]
    public void FactoryOfActiveClassNew_InAClassWithoutBase_Is2448_Sr4c()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            CLASS-ID. SCB3C.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. MAKE.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING LK.
                SET F TO SELF
                INVOKE F "NEW" RETURNING LK.
            END METHOD MAKE.
            END FACTORY.
            END CLASS SCB3C.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL2448");
        EditionHarness.AssertHasDiagnostic(errors, "SR4c");
    }

    /// <summary>§2023:11.3.3 SR2 + §2023:8.4.6.4: the standard class is reached like any other — INHERITS FROM BASE without
    /// `CLASS BASE` in the REPOSITORY is COBOL0821, and the message names the missing entry.</summary>
    [Fact]
    public void InheritsFromBase_WithoutTheRepositoryEntry_Is0821_NamingTheStandardClass()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            CLASS-ID. SCB4 INHERITS FROM BASE.
            END CLASS SCB4.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL0821");
        EditionHarness.AssertHasDiagnostic(errors, "is the standard class BASE");
    }

    /// <summary>§2023:12.3.8.4 GR6 (implementor-defined — OoStandardClasses): a class DEFINED in the compilation group
    /// under the name BASE is the one the group's specifiers mean. This one declares no New, so a subclass of it
    /// has none either — the standard class did not leak in behind it.</summary>
    [Fact]
    public void AGroupDefinedClassNamedBase_WinsOverTheStandardClass()
    {
        var errors = ErrorsOf("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCB5M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB5.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE SCB5.
            PROCEDURE DIVISION.
                INVOKE SCB5 "NEW" RETURNING O
                STOP RUN.
            END PROGRAM SCB5M.

            IDENTIFICATION DIVISION.
            CLASS-ID. BASE.
            END CLASS BASE.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB5 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            END CLASS SCB5.
            """);
        EditionHarness.AssertHasDiagnostic(errors, "COBOL2448");
    }

    /// <summary>§2023:16.2 gives both BASE methods a header with no USING phrase.</summary>
    [Fact]
    public void New_WithUsingArguments_Is0826()
        => EditionHarness.AssertHasDiagnostic(ErrorsOf("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCB6M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB6.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE SCB6.
            01 N PIC 9 VALUE 1.
            PROCEDURE DIVISION.
                INVOKE SCB6 "NEW" USING N RETURNING O
                STOP RUN.
            END PROGRAM SCB6M.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB6 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            END CLASS SCB6.
            """), "COBOL0826");

    /// <summary>FactoryObject is an inherited instance method of every BASE subclass (§2023:9.3.9), so redefining it
    /// without OVERRIDE is §2023:11.7.3 SR4a's COBOL0837.</summary>
    [Fact]
    public void FactoryObject_RedefinedWithoutOverride_Is0837()
        => EditionHarness.AssertHasDiagnostic(ErrorsOf("""
            IDENTIFICATION DIVISION.
            CLASS-ID. SCB7 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. FactoryObject.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING LK.
                INVOKE SUPER "FactoryObject" RETURNING LK.
            END METHOD FactoryObject.
            END OBJECT.
            END CLASS SCB7.
            """), "COBOL0837");

    /// <summary>BaseInterface's FactoryObject is not FINAL, so a subclass may OVERRIDE it; SUPER reaches BASE's, and
    /// an invocation through a typed reference dispatches to the override. Through a UNIVERSAL factory reference,
    /// New creates an object of the factory's class: the universal FactoryObject invocation on it dispatches to the
    /// subclass's override and answers the subclass's factory.
    /// <para>The receivers of the universal invocations are universal. A receiver described with the subclass does not
    /// match BASE's New (§2023:9.3.6 rule 6: its returning item is ACTIVE-CLASS in BASE, and §2023:14.9.39.3 SR12b.2) relates
    /// the class containing it, BASE, to the receiver's class), which the next test pins.</para></summary>
    [Fact]
    public void FactoryObject_Override_AndUniversalNew_CreatesTheFactorysClass()
    {
        var (ok, stdout, detail) = CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCB8M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB8.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 O USAGE OBJECT REFERENCE SCB8.
            01 F USAGE OBJECT REFERENCE FACTORY OF SCB8.
            01 U USAGE OBJECT REFERENCE.
            01 V USAGE OBJECT REFERENCE.
            PROCEDURE DIVISION.
                INVOKE SCB8 "NEW" RETURNING O
                INVOKE O "FactoryObject" RETURNING F
                INVOKE F "WHO"
                SET U TO F
                INVOKE U "NEW" RETURNING V
                INVOKE V "FactoryObject" RETURNING U
                INVOKE U "WHO"
                STOP RUN.
            END PROGRAM SCB8M.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB8 INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. WHO.
            PROCEDURE DIVISION.
                DISPLAY "SCB8-FACTORY".
            END METHOD WHO.
            END FACTORY.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. FactoryObject OVERRIDE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING LK.
                DISPLAY "OVERRIDDEN"
                INVOKE SUPER "FactoryObject" RETURNING LK.
            END METHOD FactoryObject.
            END OBJECT.
            END CLASS SCB8.
            """);
        Assert.True(ok, detail);
        Assert.Equal("OVERRIDDEN\nSCB8-FACTORY\nOVERRIDDEN\nSCB8-FACTORY", CutRunner.Normalize(stdout));
    }

    /// <summary>A universal New into a typed receiving item stops the run unit, never an unchecked cast: BASE's New
    /// returns an ACTIVE-CLASS reference whose containing class is BASE, which SR12 b) 2. does not relate to the
    /// receiver's class, so §2023:9.3.6 rule 6 finds no matching method and the search ends in EC-OO-METHOD (§2023:9.3.6
    /// resolution step 6). The match rule is 2014's and 2023's; at 2002 New binds by name (§2002:9.3.5 GRL2.1) and the
    /// conformance violation is §2002:14.8.22.3 GR7c's (pb7676_standard_method_conformance_checked), so this runs at 2023.</summary>
    [Fact]
    public void UniversalNew_IntoANonConformingTypedReceiver_StopsAtRunTime()
    {
        var (ok, stdout, detail) = CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCB9M.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCB9A
                CLASS SCB9B.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 U USAGE OBJECT REFERENCE.
            01 B USAGE OBJECT REFERENCE SCB9B.
            PROCEDURE DIVISION.
                SET U TO SCB9A
                DISPLAY "BEFORE"
                INVOKE U "NEW" RETURNING B
                DISPLAY "NOT REACHED"
                STOP RUN.
            END PROGRAM SCB9M.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB9A INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            END CLASS SCB9A.

            IDENTIFICATION DIVISION.
            CLASS-ID. SCB9B INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            END CLASS SCB9B.
            """, edition: 2023);
        Assert.False(ok, "the non-conforming delivery must stop the run unit");
        Assert.Equal("BEFORE", CutRunner.Normalize(stdout));
        Assert.Contains("EC-OO-METHOD", detail);
        Assert.Contains("implements no method named 'NEW' that matches", detail);
    }

    /// <summary>The SUPER contract: the standard class BASE's New reached by SUPER where a class's derivation reaches an
    /// override of it first. SCBDC INHERITS FROM SCBDA SCBDB, both inheriting BASE, and SCBDA overrides New, so SCBDC's lineage is
    /// SCBDC SCBDA BASE SCBDB (§2002:9.3.5 GRL2.2). In SCBDC's MAKE, SCBDB OF SUPER "NEW" searches only SCBDB's methods
    /// (§2023:8.4.3.8.4 GR4) and selects BASE's New, which creates an object of the runtime factory's class (§2023:16.2.1.2 GR1) without
    /// SCBDA's override: C-HELLO. In SCBDB's MAKEB, the unqualified SUPER "NEW" on the factory of SCBDC ignores SCBDB and SCBDC (GR3)
    /// and selects SCBDA's override: A-NEW, C-HELLO; on SCBDB's own factory it selects BASE's New: B-HELLO.</summary>
    [Fact]
    public void BasesNew_ReachedBySuperOnADiamondsSecondArm_RunsTheRuntimeClassesChain()
    {
        var (ok, stdout, detail) = CompileAndRun("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SCBDM.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCBDB
                CLASS SCBDC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 C USAGE OBJECT REFERENCE SCBDC.
            01 B USAGE OBJECT REFERENCE SCBDB.
            PROCEDURE DIVISION.
                INVOKE SCBDC "MAKE" RETURNING C
                INVOKE C "HELLO"
                INVOKE SCBDC "MAKEB" RETURNING C
                INVOKE C "HELLO"
                INVOKE SCBDB "MAKEB" RETURNING B
                INVOKE B "HELLO"
                STOP RUN.
            END PROGRAM SCBDM.
            IDENTIFICATION DIVISION.
            CLASS-ID. SCBDA INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. NEW OVERRIDE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING LK.
                DISPLAY "A-NEW"
                INVOKE SUPER "NEW" RETURNING LK.
            END METHOD NEW.
            END FACTORY.
            END CLASS SCBDA.
            IDENTIFICATION DIVISION.
            CLASS-ID. SCBDB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. MAKEB.
            DATA DIVISION.
            LINKAGE SECTION.
            01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING LK.
                INVOKE SUPER "NEW" RETURNING LK.
            END METHOD MAKEB.
            END FACTORY.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. HELLO.
            PROCEDURE DIVISION.
                DISPLAY "B-HELLO".
            END METHOD HELLO.
            END OBJECT.
            END CLASS SCBDB.
            IDENTIFICATION DIVISION.
            CLASS-ID. SCBDC INHERITS FROM SCBDA SCBDB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SCBDA
                CLASS SCBDB.
            IDENTIFICATION DIVISION.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. MAKE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING R.
                INVOKE SCBDB OF SUPER "NEW" RETURNING R.
            END METHOD MAKE.
            END FACTORY.
            IDENTIFICATION DIVISION.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. HELLO OVERRIDE.
            PROCEDURE DIVISION.
                DISPLAY "C-HELLO".
            END METHOD HELLO.
            END OBJECT.
            END CLASS SCBDC.
            """);
        Assert.True(ok, detail);
        Assert.Equal("C-HELLO\nA-NEW\nC-HELLO\nB-HELLO", CutRunner.Normalize(stdout));
    }
}
