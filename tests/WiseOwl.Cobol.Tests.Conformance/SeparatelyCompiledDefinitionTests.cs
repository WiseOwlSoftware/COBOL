// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// Classes, interfaces and parameterized classes each compiled by itself, and a program that uses them. Every source below is one compilation
/// group; each is compiled into one directory in the order written, with its definitions published (<c>--repository-definitions on</c>), so a
/// later one imports the earlier ones from the external repository (ISO §2023:12.3.8.4 GR6). The answers are those of the same definitions in
/// one group: what a class inherits, implements and is does not depend on which module holds it.
/// </summary>
public sealed class SeparatelyCompiledDefinitionTests
{
    private static List<CompilerDriver.Result> CompileAll(string dir, int edition, (string Name, string Source)[] units)
    {
        var results = new List<CompilerDriver.Result>();
        foreach (var (name, source) in units)
        {
            string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
            results.Add(CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
                SourceFormat: InitialReferenceFormat.Free, RepositoryDefinitions: true)));
        }
        return results;
    }

    /// <summary>Compile <paramref name="units"/> one after the other, run the last and compare the lines it prints.</summary>
    private static void Prints(string tag, int edition, string[] expected, params (string Name, string Source)[] units)
    {
        string dir = ScratchDirectory.Create(tag);
        try
        {
            foreach (var r in CompileAll(dir, edition, units)) Assert.True(r.Success, string.Join("\n", r.Diagnostics));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, units[^1].Name + ".dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(expected, stdout.ReplaceLineEndings("\n").TrimEnd('\n').Split('\n').Select(static l => l.TrimEnd()));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Compile <paramref name="units"/>, of which the last is refused with the diagnostic <paramref name="code"/> and no other error.</summary>
    private static void Refused(string tag, int edition, string code, params (string Name, string Source)[] units)
    {
        string dir = ScratchDirectory.Create(tag);
        try
        {
            var results = CompileAll(dir, edition, units);
            foreach (var r in results.SkipLast(1)) Assert.True(r.Success, string.Join("\n", r.Diagnostics));
            Assert.Equal(code, Assert.Single(results[^1].Diagnostics.Errors()).Code);
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>A class copied into a subclass of another module names itself (§2023:8.4.6.4: an object-class-name referenced in a
    /// source element is "either the name of the containing object class definition or declared in the REPOSITORY paragraph"). KD inherits from KA and KB, so
    /// one of them is copied, and every place of KB that can name a class names KB: INVOKE, a property of its factory, a reference and a FACTORY
    /// reference, an object view, SET and RAISING. The copy is the class KB itself: its factory data counts on from call to call, and the
    /// exception object is one of KB (§2023:14.9.49.4 GR14 a)).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AClassThatNamesItselfIsCopiedUnderItsOwnName(int edition) => Prints("AClassThatNamesItselfIsCopiedUnderItsOwnName", edition, ["tock 001", "KB say", "USE KB", "tock 002", "KB say", "KB say"],
        ("KA", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KA INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "KA w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS KA.
            """),
        ("KB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE PROPERTY pn CLASS KB.
            FACTORY.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 n PIC 9(3) VALUE 0.
            01 pn PIC 9(3) VALUE 0 PROPERTY.
            PROCEDURE DIVISION.
            METHOD-ID. tock.
            PROCEDURE DIVISION.
                ADD 1 TO n
                DISPLAY "tock " n
                GOBACK.
            END METHOD tock.
            END FACTORY.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. mk.
            DATA DIVISION.
            LINKAGE SECTION.
            01 r USAGE OBJECT REFERENCE KB.
            PROCEDURE DIVISION RETURNING r.
                INVOKE KB "NEW" RETURNING r
                GOBACK.
            END METHOD mk.
            METHOD-ID. mb.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 q USAGE OBJECT REFERENCE KB.
            01 f USAGE OBJECT REFERENCE FACTORY OF KB.
            01 u USAGE OBJECT REFERENCE.
            01 a USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RAISING KB.
                SET q TO SELF
                SET f TO KB
                SET u TO q
                SET q TO u AS KB
                INVOKE f "tock"
                ADD 1 TO pn OF KB
                INVOKE u AS KB "say"
                IF pn OF KB = 1 GOBACK RAISING q END-IF
                GOBACK.
            END METHOD mb.
            METHOD-ID. say.
            PROCEDURE DIVISION.
                DISPLAY "KB say"
                GOBACK.
            END METHOD say.
            END OBJECT.
            END CLASS KB.
            """),
        ("KD", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KD INHERITS FROM KA KB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS KA CLASS KB.
            END CLASS KD.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS KD CLASS KB.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 d USAGE OBJECT REFERENCE KD.
            01 b USAGE OBJECT REFERENCE KB.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION OBJECT KB.
            D1P.
                DISPLAY "USE KB".
            END DECLARATIVES.
            M1 SECTION.
            M1P.
                INVOKE KD "NEW" RETURNING d
                INVOKE d "mb"
                INVOKE d "mb"
                INVOKE d "mk" RETURNING b
                INVOKE b "say"
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>CK overrides the factory method FM of its superclass, an expansion, and both live in other modules. The method bound is
    /// the one of the object's class (§2023:9.3.6 step 1), and its returning item, described ACTIVE-CLASS, is a CK.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnOverrideOfAnImportedMethodIsFound(int edition) => Prints("AnOverrideOfAnImportedMethodIsFound", edition, ["CK fm", "ok"],
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("PA", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PA INHERITS FROM BASE USING T0.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE T0.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. fm.
            DATA DIVISION.
            LINKAGE SECTION.
            01 r USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING r.
                DISPLAY "PA fm"
                INVOKE SELF "NEW" RETURNING r
                GOBACK.
            END METHOD fm.
            END FACTORY.
            END CLASS PA.
            """),
        ("CK", """
            IDENTIFICATION DIVISION.
            CLASS-ID. CK INHERITS FROM CA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PA INTERFACE IFA CLASS CA EXPANDS PA USING IFA.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. fm OVERRIDE.
            DATA DIVISION.
            LINKAGE SECTION.
            01 r USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION RETURNING r.
                DISPLAY "CK fm"
                INVOKE SELF "NEW" RETURNING r
                GOBACK.
            END METHOD fm.
            END FACTORY.
            END CLASS CK.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CK CLASS PA INTERFACE IFA CLASS CA EXPANDS PA USING IFA.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 k USAGE OBJECT REFERENCE CK.
            01 u USAGE OBJECT REFERENCE.
            PROCEDURE DIVISION.
                INVOKE CK "fm" RETURNING u
                IF u = NULL DISPLAY "null" ELSE DISPLAY "ok" END-IF
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>The interface IX of the program inherits from IF1 of another module, whose prototype takes a
    /// reference of the expansion XA. XA of the program is the same class (§2023:9.3.12: the expansions of one externalized name are one class), so
    /// its object is an argument for M through either reference.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnExpansionNamedByAnImportedPrototypeIsTheOneOfTheGroup(int edition) => Prints("AnExpansionNamedByAnImportedPrototypeIsTheOneOfTheGroup", edition, ["PA w", "PA w"],
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("PA", """
            IDENTIFICATION DIVISION.
            CLASS-ID. PA INHERITS FROM BASE USING T0.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE T0.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "PA w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS PA.
            """),
        ("IF1", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IF1.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS PA INTERFACE IFA CLASS XA EXPANDS PA USING IFA.
            PROCEDURE DIVISION.
            METHOD-ID. m.
            DATA DIVISION.
            LINKAGE SECTION.
            01 a USAGE OBJECT REFERENCE XA.
            PROCEDURE DIVISION USING a.
            END METHOD m.
            END INTERFACE IF1.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IX INHERITS FROM IF1.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IF1.
            PROCEDURE DIVISION.
            END INTERFACE IX.
            IDENTIFICATION DIVISION.
            CLASS-ID. CI INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE IX CLASS PA INTERFACE IFA CLASS XA EXPANDS PA USING IFA.
            OBJECT. IMPLEMENTS IX.
            PROCEDURE DIVISION.
            METHOD-ID. m.
            DATA DIVISION.
            LINKAGE SECTION.
            01 a USAGE OBJECT REFERENCE XA.
            PROCEDURE DIVISION USING a.
                INVOKE a "w"
                GOBACK.
            END METHOD m.
            END OBJECT.
            END CLASS CI.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS CI INTERFACE IX CLASS PA INTERFACE IFA CLASS XA EXPANDS PA USING IFA.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 o USAGE OBJECT REFERENCE CI.
            01 i USAGE OBJECT REFERENCE IX.
            01 a USAGE OBJECT REFERENCE XA.
            PROCEDURE DIVISION.
                INVOKE CI "NEW" RETURNING o
                INVOKE XA "NEW" RETURNING a
                SET i TO o
                INVOKE i "m" USING a
                INVOKE o "m" USING a
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>SK is compiled by itself and implements its parameter-name T. A parameterized class "is
    /// treated as if the actual parameter classes or interfaces were substituted" (§2023:9.3.8.2.4), and IFB, the actual, inherits from IFA, so SELF and
    /// an ACTIVE-CLASS reference may be stored in a reference of IFA (§2023:14.9.39.3 SR10).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AReferenceOfAnImplementedParameterNameIsDecidedByTheExpansion(int edition) => Prints("AReferenceOfAnImplementedParameterNameIsDecidedByTheExpansion", edition, ["ok"],
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("IFB", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFB INHERITS FROM IFA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFB.
            """),
        ("XB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "XB w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS XB.
            """),
        ("XC", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XC INHERITS FROM XB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS XB.
            END CLASS XC.
            """),
        ("SK", """
            IDENTIFICATION DIVISION.
            CLASS-ID. SK INHERITS FROM BASE USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE T INTERFACE IFA CLASS XB.
            OBJECT. IMPLEMENTS T.
            PROCEDURE DIVISION.
            METHOD-ID. gox.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 i USAGE OBJECT REFERENCE IFA.
            01 x USAGE OBJECT REFERENCE XB.
            01 c USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION.
                SET i TO SELF
                SET c TO SELF
                SET i TO c
                GOBACK.
            END METHOD gox.
            END OBJECT.
            END CLASS SK.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SK INTERFACE IFA INTERFACE IFB CLASS XB CLASS XC CLASS E EXPANDS SK USING IFB.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 o USAGE OBJECT REFERENCE E.
            PROCEDURE DIVISION.
                INVOKE E "NEW" RETURNING o
                INVOKE o "gox"
                DISPLAY "ok"
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>The parameter-name is implemented by the OBJECT paragraph. The factory object implements nothing in any
    /// expansion, so SET of a reference of IFA to SELF in a factory method is refused in the definition itself (§2023:14.9.39.3 SR10 d) 1.).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AFactoryDoesNotImplementWhatTheObjectImplements(int edition) => Refused("AFactoryDoesNotImplementWhatTheObjectImplements", edition, "COBOL0867",
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("IFB", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFB INHERITS FROM IFA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFB.
            """),
        ("XB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "XB w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS XB.
            """),
        ("XC", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XC INHERITS FROM XB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS XB.
            END CLASS XC.
            """),
        ("SK", """
            IDENTIFICATION DIVISION.
            CLASS-ID. SK INHERITS FROM BASE USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE T INTERFACE IFA CLASS XB.
            FACTORY.
            PROCEDURE DIVISION.
            METHOD-ID. fgo.
            DATA DIVISION.
            LOCAL-STORAGE SECTION.
            01 i USAGE OBJECT REFERENCE IFA.
            01 x USAGE OBJECT REFERENCE XB.
            01 c USAGE OBJECT REFERENCE ACTIVE-CLASS.
            PROCEDURE DIVISION.
                SET i TO SELF
                GOBACK.
            END METHOD fgo.
            END FACTORY.
            OBJECT. IMPLEMENTS T.
            PROCEDURE DIVISION.
            METHOD-ID. gox.
            PROCEDURE DIVISION.
                CONTINUE
                GOBACK.
            END METHOD gox.
            END OBJECT.
            END CLASS SK.
            """));

    /// <summary>SK inherits from its parameter-name T, and its method raises SELF with XB in the RAISING
    /// phrase. The class or a superclass shall be in the phrase (§2023:14.9.18.3 SR4 c)); XC, the actual, is a subclass of XB.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RaisingSelfOfAClassThatInheritsAParameterNameIsDecidedByTheExpansion(int edition) => Prints("RaisingSelfOfAClassThatInheritsAParameterNameIsDecidedByTheExpansion", edition, ["USE XB", "ok"],
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("IFB", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFB INHERITS FROM IFA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFB.
            """),
        ("XB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "XB w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS XB.
            """),
        ("XC", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XC INHERITS FROM XB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS XB.
            END CLASS XC.
            """),
        ("SK", """
            IDENTIFICATION DIVISION.
            CLASS-ID. SK INHERITS FROM T USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS T INTERFACE IFA CLASS XB.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. gox.
            PROCEDURE DIVISION RAISING XB.
                GOBACK RAISING SELF.
            END METHOD gox.
            END OBJECT.
            END CLASS SK.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SK INTERFACE IFA INTERFACE IFB CLASS XB CLASS XC CLASS E EXPANDS SK USING XC.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 o USAGE OBJECT REFERENCE E.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION OBJECT XB.
            D1P.
                DISPLAY "USE XB".
            END DECLARATIVES.
            M1 SECTION.
            M1P.
                INVOKE E "NEW" RETURNING o
                INVOKE o "gox"
                DISPLAY "ok"
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>SK is a parameterized class whose superclass is written: XB, which the RAISING phrase
    /// names (§2023:14.9.18.3 SR4 c)).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void RaisingSelfOfAParameterizedClassIsAskedOfItsWrittenSuperclass(int edition) => Prints("RaisingSelfOfAParameterizedClassIsAskedOfItsWrittenSuperclass", edition, ["USE XB", "ok"],
        ("IFA", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFA.
            """),
        ("IFB", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFB INHERITS FROM IFA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                INTERFACE IFA.
            PROCEDURE DIVISION.
            END INTERFACE IFB.
            """),
        ("XB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. w.
            PROCEDURE DIVISION.
                DISPLAY "XB w"
                GOBACK.
            END METHOD w.
            END OBJECT.
            END CLASS XB.
            """),
        ("XC", """
            IDENTIFICATION DIVISION.
            CLASS-ID. XC INHERITS FROM XB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS XB.
            END CLASS XC.
            """),
        ("SK", """
            IDENTIFICATION DIVISION.
            CLASS-ID. SK INHERITS FROM XB USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS XB INTERFACE T.
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. gox.
            PROCEDURE DIVISION RAISING XB.
                GOBACK RAISING SELF.
            END METHOD gox.
            END OBJECT.
            END CLASS SK.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS SK INTERFACE IFA INTERFACE IFB CLASS XB CLASS XC CLASS E EXPANDS SK USING IFB.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 o USAGE OBJECT REFERENCE E.
            PROCEDURE DIVISION.
            DECLARATIVES.
            D1 SECTION.
                USE AFTER EXCEPTION OBJECT XB.
            D1P.
                DISPLAY "USE XB".
            END DECLARATIVES.
            M1 SECTION.
            M1P.
                INVOKE E "NEW" RETURNING o
                INVOKE o "gox"
                DISPLAY "ok"
                STOP RUN.
            END PROGRAM MAINP.
            """));

    /// <summary>A class copied into a subclass of another module implements what its own OBJECT and FACTORY paragraphs say (ISO §2023:11.8.4 GR2, §2023:11.4.4 GR2). KD inherits
    /// from KA and KB, so KB is copied, and a method of KB sends SELF where only an object that implements IFT may stand: to a reference described with the interface
    /// (§2023:14.9.39.3 SR10) and to a formal parameter so described (§2023:14.8.2.3.3).</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ACopiedClassImplementsItsInterfaces(int edition) => Prints("ACopiedClassImplementsItsInterfaces", edition, ["KB say", "KB say", "KB fsay"],
        ("IFT", """
            IDENTIFICATION DIVISION.
            INTERFACE-ID. IFT.
            PROCEDURE DIVISION.
            METHOD-ID. say.
            END METHOD say.
            END INTERFACE IFT.
            """),
        ("KA", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KA INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE.
            END CLASS KA.
            """),
        ("KB", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KB INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS BASE INTERFACE IFT.
            FACTORY. IMPLEMENTS IFT.
            PROCEDURE DIVISION.
            METHOD-ID. say.
            PROCEDURE DIVISION.
                DISPLAY "KB fsay"
                GOBACK.
            END METHOD say.
            METHOD-ID. fself.
            DATA DIVISION.
            LINKAGE SECTION.
            01 r USAGE OBJECT REFERENCE IFT.
            PROCEDURE DIVISION RETURNING r.
                SET r TO SELF
                GOBACK.
            END METHOD fself.
            END FACTORY.
            OBJECT. IMPLEMENTS IFT.
            PROCEDURE DIVISION.
            METHOD-ID. say.
            PROCEDURE DIVISION.
                DISPLAY "KB say"
                GOBACK.
            END METHOD say.
            METHOD-ID. me.
            DATA DIVISION.
            LINKAGE SECTION.
            01 r USAGE OBJECT REFERENCE IFT.
            PROCEDURE DIVISION RETURNING r.
                INVOKE SELF "ask" USING BY CONTENT SELF
                SET r TO SELF
                GOBACK.
            END METHOD me.
            METHOD-ID. ask.
            DATA DIVISION.
            LINKAGE SECTION.
            01 q USAGE OBJECT REFERENCE IFT.
            PROCEDURE DIVISION USING q.
                INVOKE q "say"
                GOBACK.
            END METHOD ask.
            END OBJECT.
            END CLASS KB.
            """),
        ("KD", """
            IDENTIFICATION DIVISION.
            CLASS-ID. KD INHERITS FROM KA KB.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS KA CLASS KB.
            END CLASS KD.
            """),
        ("a", """
            IDENTIFICATION DIVISION.
            PROGRAM-ID. MAINP.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS KD INTERFACE IFT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 d USAGE OBJECT REFERENCE KD.
            01 i USAGE OBJECT REFERENCE IFT.
            PROCEDURE DIVISION.
                INVOKE KD "NEW" RETURNING d
                INVOKE d "me" RETURNING i
                INVOKE i "say"
                INVOKE KD "fself" RETURNING i
                INVOKE i "say"
                STOP RUN.
            END PROGRAM MAINP.
            """));
}
