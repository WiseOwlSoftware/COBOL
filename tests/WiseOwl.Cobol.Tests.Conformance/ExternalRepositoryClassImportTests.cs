// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ A CLASS ANOTHER COMPILATION GROUP DEFINES, IMPORTED FROM THE EXTERNAL REPOSITORY (ISO §2023:12.3.8.3 SR6, §2023:12.3.8.4 GR6;
/// DESIGN-external-repository §8.4, §10.1, §10.2, §14). Each Fact compiles a library of classes into a directory
/// and a caller against it, as two separate compilations, and asserts what the caller's compilation says or does. The
/// multi-unit golden of §17.1 (<c>conformance-suite/wiseowl/cases/12.3.8-REPOSITORY/pb2104_import_class_under_another_word</c>)
/// covers the default layout and the run-time identity; these are the cases that need a directory layout, a damaged chain or an
/// option no manifest case states.
/// <para>The rules, checked: §2023:12.3.8.3 SR6 "a) If literal-1 is specified, there shall be information in the external repository
/// for the class literal-1" and "b) If literal-1 is not specified, there shall be information in the external repository for the
/// class object-class-name-1"; §2023:12.3.8.4 GR6 "The compiler shall use the information specified for object-class-name-1 together
/// with the external repository to determine the details of the class that is to be used".</para>
/// </summary>
public sealed class ExternalRepositoryClassImportTests
{
    private static string Base(string word, string externalized) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. {word} AS "{externalized}" INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 BAL PIC 9(4) VALUE 0.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC 9(4).
        PROCEDURE DIVISION USING AMT.
            ADD AMT TO BAL.
        END METHOD DEPOSIT.
        METHOD-ID. BALANCE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 OUT-BAL PIC 9(4).
        PROCEDURE DIVISION RETURNING OUT-BAL.
            MOVE BAL TO OUT-BAL.
        END METHOD BALANCE.
        END OBJECT.
        END CLASS {word}.
        """;

    /// <summary>A class that inherits an imported one and overrides its method, calling SUPER (the chain's second link).</summary>
    private const string Savings = """
        IDENTIFICATION DIVISION.
        CLASS-ID. SAVINGS AS "P2104-Savings" INHERITS FROM LEDGER.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS LEDGER AS "P2104-Ledger".
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 RATE PIC 9(2) VALUE 5.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT OVERRIDE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC 9(4).
        PROCEDURE DIVISION USING AMT.
            ADD RATE TO AMT
            INVOKE SUPER "DEPOSIT" USING AMT.
        END METHOD DEPOSIT.
        END OBJECT.
        END CLASS SAVINGS.
        """;

    private static string Client(string specifiers, string word) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P2104C.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            {specifiers}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A OBJECT REFERENCE {word}.
        01 AMT PIC 9(4) VALUE 20.
        01 B PIC 9(4).
        PROCEDURE DIVISION.
            INVOKE {word} "New" RETURNING A
            INVOKE A "DEPOSIT" USING AMT
            INVOKE A "BALANCE" RETURNING B
            DISPLAY "BALANCE " B
            GOBACK.
        END PROGRAM P2104C.
        """;

    private static CompilerDriver.Result Compile(string dir, string name, string source, IReadOnlyList<string>? repositories = null,
        IReadOnlyList<string>? references = null, bool definitions = false, int edition = 2014)
    {
        Directory.CreateDirectory(dir);
        string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        return CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
            SourceFormat: InitialReferenceFormat.Free, RepositoryPaths: repositories, ReferencePaths: references,
            RepositoryDefinitions: definitions));
    }

    private static void WithDirectory(string tag, Action<string> body)
    {
        string dir = ScratchDirectory.Create(tag);
        try { body(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Codes(CompilerDriver.Result r) => string.Join("\n", r.Diagnostics);

    [Fact]   // D-R3 for a class of the repository: its word answers alone; a class externalized as the word wins, with COBOL2969 for the other.
    public void AClassSpecifier_ReachesARepositoryClassByItsWord_AfterTheExternalizedName()
    {
        WithDirectory("class-word", dir =>
        {
            Assert.True(Compile(dir, "WORDLIB", Base("ACCT", "P8551-Ledger")).Success);
            var r = Compile(dir, "P2104C", Client("CLASS ACCT", "ACCT"));
            Assert.True(r.Success, Codes(r));
            Assert.Empty(r.Diagnostics.Warnings());
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0020", stdout);

            // Beside a literal the word names nothing (SR6: "If literal-1 is specified", the class is the literal's).
            var literal = Compile(dir, "P2104C", Client("CLASS ACCT AS \"NOSUCH\"", "ACCT"));
            Assert.False(literal.Success);
            Assert.Contains("COBOL5962", Codes(literal), StringComparison.Ordinal);

            Assert.True(Compile(dir, "NAMELIB", Base("HOLDER", "ACCT").Replace("ADD AMT TO BAL", "ADD AMT AMT TO BAL", StringComparison.Ordinal)).Success);
            var warned = Compile(dir, "P2104C", Client("CLASS ACCT", "ACCT"));
            Assert.True(warned.Success, Codes(warned));
            Assert.Contains("P8551-Ledger", Assert.Single(warned.Diagnostics.Warnings(), w => w.Code == "COBOL2969").Message, StringComparison.Ordinal);
            (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0040", stdout);   // the class externalized ACCT, which deposits twice
        });
    }

    [Fact]   // SR6 b): the imported class is found by the identity the specifier states (lit ?? word), whatever the importing word.
    public void AClassOfAnotherGroup_IsFoundByIdentity_AndItsMethodsRun()
    {
        WithDirectory("class-import", dir =>
        {
            Assert.True(Compile(dir, "P2104LEDGER", Base("LEDGER", "P2104-Ledger")).Success);
            var r = Compile(dir, "P2104C", Client("CLASS ACCT AS \"P2104-Ledger\"", "ACCT"));
            Assert.True(r.Success, Codes(r));
            Assert.True(r.Inputs.ReadsRepository);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0020", stdout);
        });
    }

    [Theory, InlineData(2002), InlineData(2023)]
    // A negative zero crosses the boundary of a class and an interface compiled apart (§2002:14.8.24.3 GR4b.1, §2023:14.9.25.4 GR6d.2.a: the sender's
    // sign; kb/Work PB8560): MOVE -100 to S99 is -00 in the RETURNING item of a method found by the class and by the interface, in a BY REFERENCE
    // argument, and in an object property set and got. Each side reads how an item crosses from its description (ActivationCrossing).
    public void ANegativeZeroCrossesTheMethodsOfAnImportedClassAndInterface(int edition)
    {
        WithDirectory($"class-sign-{edition}", dir =>
        {
            var publisher = Compile(dir, "PB8560IF", """
                INTERFACE-ID. PB8560I.
                PROCEDURE DIVISION.
                METHOD-ID. MT.
                DATA DIVISION.
                LINKAGE SECTION.
                01 RR PIC S99 SIGN LEADING SEPARATE.
                PROCEDURE DIVISION RETURNING RR.
                END METHOD MT.
                METHOD-ID. MU.
                DATA DIVISION.
                LINKAGE SECTION.
                01 RR PIC S99 SIGN LEADING SEPARATE.
                PROCEDURE DIVISION USING RR.
                END METHOD MU.
                END INTERFACE PB8560I.
                """, edition: edition);
            Assert.True(publisher.Success, Codes(publisher));
            var k = Compile(dir, "PB8560CL", """
                CLASS-ID. PB8560K INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE
                    INTERFACE PB8560I.
                OBJECT. IMPLEMENTS PB8560I.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 PR PIC S99 SIGN LEADING SEPARATE PROPERTY.
                01 S3 PIC S999 VALUE -100.
                PROCEDURE DIVISION.
                METHOD-ID. MT.
                DATA DIVISION.
                LINKAGE SECTION.
                01 RR PIC S99 SIGN LEADING SEPARATE.
                PROCEDURE DIVISION RETURNING RR.
                    MOVE S3 TO RR.
                END METHOD MT.
                METHOD-ID. MU.
                DATA DIVISION.
                LINKAGE SECTION.
                01 RR PIC S99 SIGN LEADING SEPARATE.
                PROCEDURE DIVISION USING RR.
                    MOVE S3 TO RR.
                END METHOD MU.
                END OBJECT.
                END CLASS PB8560K.
                """, edition: edition);
            Assert.True(k.Success, Codes(k));
            var r = Compile(dir, "PB8560C", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. PB8560C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS PB8560K
                    INTERFACE PB8560I
                    PROPERTY PR.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O OBJECT REFERENCE PB8560K.
                01 I OBJECT REFERENCE PB8560I.
                01 S3 PIC S999 VALUE -100.
                01 G.
                   05 L PIC S99 SIGN LEADING SEPARATE.
                PROCEDURE DIVISION.
                    INVOKE PB8560K "NEW" RETURNING O.
                    SET I TO O.
                    INVOKE O "MT" RETURNING L.
                    DISPLAY "RETURNING " G.
                    MOVE 1 TO L.
                    INVOKE I "MT" RETURNING L.
                    DISPLAY "INTERFACE " G.
                    MOVE 1 TO L.
                    INVOKE I "MU" USING L.
                    DISPLAY "BY REF    " G.
                    MOVE S3 TO PR OF O.
                    MOVE 1 TO L.
                    MOVE PR OF O TO L.
                    DISPLAY "PROPERTY  " G.
                    STOP RUN.
                END PROGRAM PB8560C.
                """, edition: edition);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "PB8560C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("RETURNING -00\nINTERFACE -00\nBY REF    -00\nPROPERTY  -00", stdout.ReplaceLineEndings("\n"));
        });
    }

    [Fact]   // The word alone is the identity when no AS phrase is written (§2023:12.3.8.4 GR2); a --reference file is searched after the directories.
    public void AClassIsImportedByItsWord_FromAReferencedAssembly()
    {
        WithDirectory("class-reference", dir =>
        {
            string lib = Path.Combine(dir, "lib"), app = Path.Combine(dir, "app");
            Assert.True(Compile(lib, "P2104LEDGER", Base("LEDGER", "P2104-Ledger")).Success);
            Assert.True(Compile(lib, "P2104WORD", Base("P2104WORD", "P2104WORD")).Success);
            var r = Compile(app, "P2104C", Client("CLASS P2104WORD", "P2104WORD"), repositories: [app],
                references: [Path.Combine(lib, "P2104WORD.dll")]);
            Assert.True(r.Success, Codes(r));
            // The deployment contract (§2023:11.4): a class assembly the build references statically is loaded by the CLR from the
            // application directory, so it is deployed with the run unit as any .NET application's reference is.
            File.Copy(Path.Combine(lib, "P2104WORD.dll"), Path.Combine(app, "P2104WORD.dll"));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(app, "P2104C.dll"), app);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0020", stdout);
        });
    }

    [Fact]   // The chain: a class that inherits an imported one is itself imported, its superclass by identity, its override linked.
    public void AnImportedClassInheritingAnImportedClass_ImportsTheWholeChain()
    {
        WithDirectory("class-chain", dir =>
        {
            Assert.True(Compile(dir, "P2104LEDGER", Base("LEDGER", "P2104-Ledger")).Success);
            var sub = Compile(dir, "P2104SAV", Savings);
            Assert.True(sub.Success, Codes(sub));
            var r = Compile(dir, "P2104C", Client("CLASS SAV AS \"P2104-Savings\"", "SAV"));
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0025", stdout);   // the override adds its RATE (5) to the 20 deposited, then calls the imported base's DEPOSIT
        });
    }

    [Fact]   // A class of several superclasses is imported with every superclass and its carried classes (schema 3), so a
             // subclass of another group inherits the whole lineage (§2002:9.3.5 GRL2.2: P5580A's WHO before P5580B's) and a reference
             // to the carried P5580A holds a P5580C or P5580D object (§2023:9.3.9); P5580D's WHO override wins even in P5580B's SHOWB.
    public void AClassOfSeveralSuperclasses_IsImportedWithItsWholeLineage()
    {
        WithDirectory("class-multi", dir =>
        {
            var lib = Compile(dir, "P5580LIB", """
                CLASS-ID. P5580A.
                OBJECT.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 AV PIC X(4) VALUE "----".
                PROCEDURE DIVISION.
                METHOD-ID. SETA.
                DATA DIVISION.
                LINKAGE SECTION.
                01 P PIC X(4).
                PROCEDURE DIVISION USING P.
                    MOVE P TO AV.
                END METHOD SETA.
                METHOD-ID. SHOWA.
                PROCEDURE DIVISION.
                    DISPLAY "A " AV.
                    INVOKE SELF "WHO".
                END METHOD SHOWA.
                METHOD-ID. WHO.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5580A".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5580A.
                CLASS-ID. P5580B INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 BV PIC X(4) VALUE "====".
                PROCEDURE DIVISION.
                METHOD-ID. SETB.
                DATA DIVISION.
                LINKAGE SECTION.
                01 P PIC X(4).
                PROCEDURE DIVISION USING P.
                    MOVE P TO BV.
                END METHOD SETB.
                METHOD-ID. SHOWB.
                PROCEDURE DIVISION.
                    DISPLAY "B " BV.
                    INVOKE SELF "WHO".
                END METHOD SHOWB.
                METHOD-ID. WHO.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5580B".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5580B.
                CLASS-ID. P5580C INHERITS FROM P5580A P5580B.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5580A
                    CLASS P5580B.
                END CLASS P5580C.
                """);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P5580M", """
                CLASS-ID. P5580D INHERITS FROM P5580C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5580C.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. WHO OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5580D".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5580D.
                PROGRAM-ID. P5580M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5580A
                    CLASS P5580B
                    CLASS P5580C
                    CLASS P5580D.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P5580C.
                01 D USAGE OBJECT REFERENCE P5580D.
                01 A USAGE OBJECT REFERENCE P5580A.
                01 B USAGE OBJECT REFERENCE P5580B.
                PROCEDURE DIVISION.
                    INVOKE P5580C "NEW" RETURNING O.
                    INVOKE O "SETA" USING "AAAA".
                    SET A TO O.
                    INVOKE A "SHOWA".
                    INVOKE P5580D "NEW" RETURNING D.
                    INVOKE D "SETB" USING "DDDD".
                    SET B TO D.
                    INVOKE B "SHOWB".
                    SET A TO D.
                    INVOKE A "SHOWA".
                    STOP RUN.
                END PROGRAM P5580M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5580M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "A AAAA", "WHO P5580A", "B DDDD", "WHO P5580D", "A ----", "WHO P5580D"),
                stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    /// <summary>The library of <see cref="AClassDerivedFromAnAncestor_IsImportedWhereItsModuleEmittedItsCopies"/>: P5582C INHERITS FROM
    /// P5582A P5582B, whose lineage P5582C P5582A P5582Z P5582B BASE no superclass's lineage holds in that order with BASE, so it
    /// derives from BASE and copies the other three.</summary>
    private const string AncestorDerivedLibrary = """
        CLASS-ID. P5582Z.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 ZV PIC X(4) VALUE "----".
        PROCEDURE DIVISION.
        METHOD-ID. SETZ.
        DATA DIVISION.
        LINKAGE SECTION.
        01 P PIC X(4).
        PROCEDURE DIVISION USING P.
            MOVE P TO ZV.
        END METHOD SETZ.
        METHOD-ID. SHOWZ.
        PROCEDURE DIVISION.
            DISPLAY "Z " ZV.
            INVOKE SELF "WHO".
        END METHOD SHOWZ.
        METHOD-ID. WHO.
        PROCEDURE DIVISION.
            DISPLAY "WHO P5582Z".
        END METHOD WHO.
        END OBJECT.
        END CLASS P5582Z.
        CLASS-ID. P5582A INHERITS FROM P5582Z.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P5582Z.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. WHO OVERRIDE.
        PROCEDURE DIVISION.
            DISPLAY "WHO P5582A".
        END METHOD WHO.
        END OBJECT.
        END CLASS P5582A.
        CLASS-ID. P5582B INHERITS FROM P5582Z BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P5582Z
            CLASS BASE.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. WHO OVERRIDE.
        PROCEDURE DIVISION.
            DISPLAY "WHO P5582B".
        END METHOD WHO.
        END OBJECT.
        END CLASS P5582B.
        CLASS-ID. P5582C INHERITS FROM P5582A P5582B.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P5582A
            CLASS P5582B.
        END CLASS P5582C.
        """;

    [Fact]   // A class that derives from an ANCESTOR, not a superclass (BASE here), records it as its emitted base, and an
             // importer finds it on the imported lineage, so a subclass of another group derives from the imported class's type and a
             // SUPER there reaches a method of one of its copies. P5582D's WHO says its name, then P5582C OF SUPER "WHO" runs P5582A's
             // body (§2023:8.4.3.8.4 GR4; P5582C's lineage inspects P5582A first), which the library rendered in a copy; SHOWZ, a
             // P5582Z method, binds SELF "WHO" on the runtime class (§2002:9.3.5), so P5582D's WHO again.
    public void AClassDerivedFromAnAncestor_IsImportedWhereItsModuleEmittedItsCopies()
    {
        WithDirectory("class-ancestor", dir =>
        {
            var lib = Compile(dir, "P5582LIB", AncestorDerivedLibrary);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P5582M", """
                CLASS-ID. P5582D INHERITS FROM P5582C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5582C.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. WHO OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5582D".
                    INVOKE P5582C OF SUPER "WHO".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5582D.
                PROGRAM-ID. P5582M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5582Z
                    CLASS P5582C
                    CLASS P5582D.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 C USAGE OBJECT REFERENCE P5582C.
                01 D USAGE OBJECT REFERENCE P5582D.
                01 Z USAGE OBJECT REFERENCE P5582Z.
                PROCEDURE DIVISION.
                    INVOKE P5582C "NEW" RETURNING C.
                    INVOKE C "SETZ" USING "CCCC".
                    SET Z TO C.
                    INVOKE Z "SHOWZ".
                    INVOKE P5582D "NEW" RETURNING D.
                    INVOKE D "SETZ" USING "DDDD".
                    SET Z TO D.
                    INVOKE Z "SHOWZ".
                    STOP RUN.
                END PROGRAM P5582M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5582M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "Z CCCC", "WHO P5582A", "Z DDDD", "WHO P5582D", "WHO P5582A"),
                stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // A method of an imported CARRIED class (P5584A, copied above P5584C's emitted base P5584B) that returns
             // ACTIVE-CLASS: "the object referenced by this data item shall be of the same class as the object that was used to invoke
             // the method" (§2023:13.18.60.4 GR22e). The importer receives it into a P5584C, a P5584D and a reference to the carried
             // P5584A; the last two hold the P5584D object itself (SET R TO SELF), whose WHO override answers (§2002:9.3.5 GRL2.2), and
             // the returned reference is that object (SAME). Before this case no cross-assembly witness reached a carried class's
             // ACTIVE-CLASS returning item (the repository decodes its class from the word, RepositoryCodec.ObjectIdentity).
    public void AnImportedCarriedClassesMethodReturningActiveClass_IsTypedByTheInvokingReference()
    {
        WithDirectory("class-carried-active", dir =>
        {
            var lib = Compile(dir, "P5584LIB", """
                CLASS-ID. P5584A.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. ME.
                DATA DIVISION.
                LINKAGE SECTION.
                01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
                PROCEDURE DIVISION RETURNING R.
                    SET R TO SELF.
                END METHOD ME.
                METHOD-ID. WHO.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5584A".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5584A.
                CLASS-ID. P5584B INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                END CLASS P5584B.
                CLASS-ID. P5584C INHERITS FROM P5584A P5584B.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5584A
                    CLASS P5584B.
                END CLASS P5584C.
                """);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P5584M", """
                CLASS-ID. P5584D INHERITS FROM P5584C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5584C.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. WHO OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "WHO P5584D".
                END METHOD WHO.
                END OBJECT.
                END CLASS P5584D.
                PROGRAM-ID. P5584M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5584A
                    CLASS P5584C
                    CLASS P5584D.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 C USAGE OBJECT REFERENCE P5584C.
                01 C2 USAGE OBJECT REFERENCE P5584C.
                01 D USAGE OBJECT REFERENCE P5584D.
                01 D2 USAGE OBJECT REFERENCE P5584D.
                01 A USAGE OBJECT REFERENCE P5584A.
                01 A2 USAGE OBJECT REFERENCE P5584A.
                PROCEDURE DIVISION.
                    INVOKE P5584C "NEW" RETURNING C.
                    INVOKE C "ME" RETURNING C2.
                    INVOKE C2 "WHO".
                    INVOKE P5584D "NEW" RETURNING D.
                    INVOKE D "ME" RETURNING D2.
                    INVOKE D2 "WHO".
                    SET A TO D.
                    INVOKE A "ME" RETURNING A2.
                    INVOKE A2 "WHO".
                    IF A2 = D DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF.
                    STOP RUN.
                END PROGRAM P5584M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5584M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "WHO P5584A", "WHO P5584D", "WHO P5584D", "SAME"),
                stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    /// <summary>Two classes on two lineages for P6969C (§2002:11.2.3 GR2, §2002:9.3.9): each holds its own data and a method that changes
    /// it; P6969B's invokes SELF "WHO", which the subclass overrides.</summary>
    private const string TwoLineagesLibrary = """
        CLASS-ID. P6969A.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NA PIC 9(2) VALUE 10.
        01 SHARED PIC 9(2) EXTERNAL.
        PROCEDURE DIVISION.
        METHOD-ID. BUMPA.
        PROCEDURE DIVISION.
            ADD 1 TO NA
            ADD 1 TO SHARED
            DISPLAY "A " NA.
        END METHOD BUMPA.
        END OBJECT.
        END CLASS P6969A.
        CLASS-ID. P6969B INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 NB PIC 9(2) VALUE 20.
        PROCEDURE DIVISION.
        METHOD-ID. BUMPB.
        PROCEDURE DIVISION.
            ADD 1 TO NB
            DISPLAY "B " NB
            INVOKE SELF "WHO".
        END METHOD BUMPB.
        METHOD-ID. WHO.
        PROCEDURE DIVISION.
            DISPLAY "WHO B".
        END METHOD WHO.
        END OBJECT.
        END CLASS P6969B.
        """;

    /// <summary>The subclass of <see cref="TwoLineagesLibrary"/>'s two classes, and a program that runs two objects of it and one of P6969B,
    /// one of them through a reference typed by P6969B.</summary>
    private const string TwoLineagesClient = """
        CLASS-ID. P6969C INHERITS FROM P6969A P6969B.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P6969A
            CLASS P6969B.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. WHO OVERRIDE.
        PROCEDURE DIVISION.
            DISPLAY "WHO C".
        END METHOD WHO.
        END OBJECT.
        END CLASS P6969C.
        PROGRAM-ID. P6969M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P6969B
            CLASS P6969C.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 C1 USAGE OBJECT REFERENCE P6969C.
        01 C2 USAGE OBJECT REFERENCE P6969C.
        01 B1 USAGE OBJECT REFERENCE P6969B.
        01 SHARED PIC 9(2) EXTERNAL.
        PROCEDURE DIVISION.
            MOVE 5 TO SHARED.
            INVOKE P6969C "NEW" RETURNING C1.
            INVOKE P6969C "NEW" RETURNING C2.
            INVOKE C1 "BUMPA".
            INVOKE C1 "BUMPB".
            INVOKE C1 "BUMPB".
            INVOKE C2 "BUMPB".
            SET B1 TO C1.
            INVOKE B1 "BUMPB".
            INVOKE P6969B "NEW" RETURNING B1.
            INVOKE B1 "BUMPB".
            DISPLAY "X " SHARED.
            STOP RUN.
        END PROGRAM P6969M.
        """;

    [Fact]   // §2002:11.2.3 GR2 by §2002:9.3.9: P6969C INHERITS FROM two imported classes on two lineages; it derives from P6969B (the lineage
             // that holds BASE) and carries a copy of P6969A, made from the definition P6969A's module carries (--repository-definitions on). "Each
             // instance object has its own copy of inherited data": C1 and C2 each count from their own NA and NB, and P6969B's own object too;
             // SELF in BUMPB is the P6969C object, whose WHO is P6969C's (§2023:9.3.6). A P6969C object is a P6969B object (SET B1 TO C1).
             // The copied class's EXTERNAL item is the run unit's one SHARED (§2023:13.18.22.4 GR1), which the program set to 5.
    public void TwoImportedClassesOnTwoLineages_AreCopiedFromTheDefinitionTheirModuleCarries()
    {
        WithDirectory("class-two-imports-copied", dir =>
        {
            var lib = Compile(dir, "P6969LIB", TwoLineagesLibrary, definitions: true);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P6969M", TwoLineagesClient);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P6969M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "A 11", "B 21", "WHO C", "B 22", "WHO C", "B 21", "WHO C", "B 23", "WHO C",
                "B 21", "WHO B", "X 06"), stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // a module compiled without --repository-definitions on carries no
             // definition, so the copy P6969C needs cannot be made: refused COBOL9467 at the INHERITS clause, naming the class, its module and
             // the option.
    public void TwoImportedClassesOnTwoLineages_PublishedWithoutTheirDefinitions_AreRefused()
    {
        WithDirectory("class-two-imports", dir =>
        {
            var lib = Compile(dir, "P6969LIB", TwoLineagesLibrary);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P6969M", TwoLineagesClient);
            Assert.False(r.Success);
            var refusal = Assert.Single(r.Diagnostics.Errors(), e => e.Code == DiagnosticCatalog.InheritedCopyWithoutDefinition.Code);
            Assert.Contains("(1,", refusal.ToString(), StringComparison.Ordinal);
            Assert.True(refusal.Message.Contains("inherits 'class \"P6969A\"' (P6969LIB.dll), whose", StringComparison.Ordinal)
                || refusal.Message.Contains("(P6969LIB.dll)", StringComparison.Ordinal), refusal.ToString());
            Assert.Contains("--repository-definitions on", refusal.Message, StringComparison.Ordinal);
        });
    }

    /// <summary>What a method invocation of a library binds on an object of a class that inherits two classes of the library, in each order (kb/Work PB7812).</summary>
    private const string TwoSignaturesLibrary = """
        IDENTIFICATION DIVISION.
        CLASS-ID. P7812G INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        DATA DIVISION.
        LINKAGE SECTION.
        01  P.
            05  P1 PIC X(4).
        PROCEDURE DIVISION USING P.
            DISPLAY "G-M".
        END METHOD M.
        METHOD-ID. SELFR.
        DATA DIVISION.
        LINKAGE SECTION.
        01  EL PIC X(4).
        01  GR.
            05  GR1 PIC X(4).
        PROCEDURE DIVISION USING EL GR.
            INVOKE SELF "M" USING EL.
            INVOKE SELF "M" USING GR.
        END METHOD SELFR.
        METHOD-ID. SELFC.
        DATA DIVISION.
        LINKAGE SECTION.
        01  EL PIC X(4).
        01  GR.
            05  GR1 PIC X(4).
        PROCEDURE DIVISION USING EL GR.
            INVOKE SELF "M" USING BY CONTENT EL.
            INVOKE SELF "M" USING BY CONTENT GR.
        END METHOD SELFC.
        END OBJECT.
        END CLASS P7812G.
        IDENTIFICATION DIVISION.
        CLASS-ID. P7812E INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        DATA DIVISION.
        LINKAGE SECTION.
        01  P PIC X(4).
        PROCEDURE DIVISION USING P.
            DISPLAY "E-M".
        END METHOD M.
        END OBJECT.
        END CLASS P7812E.
        IDENTIFICATION DIVISION.
        CLASS-ID. P7812T INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            CLASS P7812G.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01  EL PIC X(4) VALUE "ELEM".
        01  EJ PIC X(4) JUSTIFIED VALUE "JUST".
        01  GR.
            05  GR1 PIC X(4) VALUE "GRUP".
        PROCEDURE DIVISION.
        METHOD-ID. TYPED.
        DATA DIVISION.
        LINKAGE SECTION.
        01  G USAGE OBJECT REFERENCE P7812G.
        PROCEDURE DIVISION USING G.
            INVOKE G "M" USING BY CONTENT EL
            INVOKE G "M" USING BY CONTENT GR
            INVOKE G "M" USING BY CONTENT EJ
            INVOKE G "M" USING BY CONTENT "ABCD"
            INVOKE G "M" USING GR.
        END METHOD TYPED.
        END OBJECT.
        END CLASS P7812T.
        """;

    [Theory]   // §2014:9.3.6, §2023:9.3.6: "It is the class of the actual object referenced at runtime that is used in resolving a method invocation". TYPED, compiled in the
               // library, invokes M through a P7812G reference: by content a PIC X(4) item (an exact match of P7812E's M), a group (of P7812G's), a JUSTIFIED item (a match of
               // both, exact of neither: the first class in the INHERITS order) and a literal (an item of the implied PICTURE X(4), §2023:13.16.3 SR9: an exact match of P7812E's), then a group by reference.
    [InlineData(2014)]
    [InlineData(2023)]
    public void ASubclassOfTwoImportedClasses_ResolvesWhatALibraryInvokes(int edition)
    {
        WithDirectory("class-two-signatures", dir =>
        {
            var lib = Compile(dir, "P7812LIB", TwoSignaturesLibrary, definitions: true, edition: edition);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P7812MN", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P7812EG INHERITS P7812E P7812G.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P7812E
                    CLASS P7812G.
                END CLASS P7812EG.
                IDENTIFICATION DIVISION.
                CLASS-ID. P7812GE INHERITS P7812G P7812E.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P7812G
                    CLASS P7812E.
                END CLASS P7812GE.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P7812MN.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P7812T
                    CLASS P7812G
                    CLASS P7812EG
                    CLASS P7812GE.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01  G USAGE OBJECT REFERENCE P7812G.
                01  T USAGE OBJECT REFERENCE P7812T.
                PROCEDURE DIVISION.
                    INVOKE P7812T "NEW" RETURNING T
                    INVOKE P7812EG "NEW" RETURNING G
                    INVOKE T "TYPED" USING G
                    INVOKE P7812GE "NEW" RETURNING G
                    INVOKE T "TYPED" USING G
                    STOP RUN.
                END PROGRAM P7812MN.
                """, edition: edition);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P7812MN.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("E-M G-M E-M E-M G-M E-M G-M G-M E-M G-M", string.Join(' ', stdout.Split('\n', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries)));
        });
    }

    [Fact]   // docs/OO_DESIGN.md, "A copy of an imported class": a copy binds its carried definition only as it was compiled. Compiled at COBOL-2014,
             // P6969A's definition is not bound by a COBOL-2023 compilation (another edition: CompileState.BindsAs), refused COBOL9468.
    public void ACopyOfAnImportedClass_UnderAnotherEdition_IsRefused()
    {
        WithDirectory("class-two-imports-edition", dir =>
        {
            var lib = Compile(dir, "P6969LIB", TwoLineagesLibrary, definitions: true);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P6969M", TwoLineagesClient, edition: 2023);
            Assert.False(r.Success);
            var refusal = Assert.Single(r.Diagnostics.Errors(), e => e.Code == DiagnosticCatalog.InheritedCopyUnbound.Code);
            Assert.Contains("under another state", refusal.Message, StringComparison.Ordinal);
        });
    }

    [Fact]   // docs/OO_DESIGN.md, "A copy of an imported class", R2: a copy is made at compile time, so when the imported class's module is
             // replaced by one whose definition differs, the copy's factory type refuses to initialize: the class's methods are not available as
             // the run unit holds them (§2023:14.9.23.4 GR7b; RunUnit.FactoryObject), and the run unit stops before the stale copy runs.
    public void ACopyOfAnImportedClass_WhoseModuleIsReplaced_StopsTheRunUnit()
    {
        WithDirectory("class-two-imports-stale", dir =>
        {
            Assert.True(Compile(dir, "P6969LIB", TwoLineagesLibrary, definitions: true).Success);
            var r = Compile(dir, "P6969M", TwoLineagesClient);
            Assert.True(r.Success, Codes(r));
            var lib = Compile(dir, "P6969LIB", TwoLineagesLibrary.Replace("DISPLAY \"A \" NA", "DISPLAY \"A2 \" NA", StringComparison.Ordinal),
                definitions: true);
            Assert.True(lib.Success, Codes(lib));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P6969M.dll"), dir);
            Assert.NotEqual(0, exit);
            Assert.DoesNotContain("A2", stdout, StringComparison.Ordinal);
            Assert.Contains("could not be initialized", stdout + stderr, StringComparison.Ordinal);
            Assert.Contains("recompile the subclass's module", stdout + stderr, StringComparison.Ordinal);

            // Without the module there is nothing to compare the copy with, and the class is as unavailable (kb/Work PB8494).
            File.Delete(Path.Combine(dir, "P6969LIB.dll"));
            (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P6969M.dll"), dir);
            Assert.NotEqual(0, exit);
            Assert.DoesNotContain("Unhandled exception", stderr, StringComparison.Ordinal);
            Assert.Contains("the module 'P6969LIB'", stderr, StringComparison.Ordinal);
            Assert.Contains("is not deployed", stderr, StringComparison.Ordinal);
        });
    }

    [Fact]   // Review amendment R4 (c): SUPER inside a copied method. P6970B (its own module, compiled with --repository-definitions on) INHERITS
             // FROM P6970A and its N invokes SUPER "M". P6970C INHERITS FROM P6970X P6970B, both imported, so it derives from P6970X (whose lineage
             // holds P6970A and BASE) and copies P6970B. An unqualified SUPER searches the methods of the RUNTIME class, ignoring the containing
             // class and its subclasses (§2023:8.4.3.8.4 GR3): in a P6970C object P6970X's M is found first; in a P6970B object P6970A's.
    public void ASuperInACopiedMethod_SearchesTheRuntimeClassAcrossTwoLibraries()
    {
        WithDirectory("class-copy-super", dir =>
        {
            var lib1 = Compile(dir, "P6970L1", """
                CLASS-ID. P6970A INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "A-M".
                END METHOD M.
                END OBJECT.
                END CLASS P6970A.
                CLASS-ID. P6970X INHERITS FROM P6970A.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P6970A.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "X-M".
                END METHOD M.
                END OBJECT.
                END CLASS P6970X.
                """);
            Assert.True(lib1.Success, Codes(lib1));
            var lib2 = Compile(dir, "P6970L2", """
                CLASS-ID. P6970B INHERITS FROM P6970A.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P6970A.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. N.
                PROCEDURE DIVISION.
                    DISPLAY "B-N"
                    INVOKE SUPER "M".
                END METHOD N.
                END OBJECT.
                END CLASS P6970B.
                """, definitions: true);
            Assert.True(lib2.Success, Codes(lib2));
            var r = Compile(dir, "P6970M", """
                CLASS-ID. P6970C INHERITS FROM P6970X P6970B.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P6970X
                    CLASS P6970B.
                END CLASS P6970C.
                PROGRAM-ID. P6970M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P6970B
                    CLASS P6970C.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 C USAGE OBJECT REFERENCE P6970C.
                01 B USAGE OBJECT REFERENCE P6970B.
                PROCEDURE DIVISION.
                    INVOKE P6970C "NEW" RETURNING C.
                    INVOKE C "N".
                    INVOKE P6970B "NEW" RETURNING B.
                    INVOKE B "N".
                    STOP RUN.
                END PROGRAM P6970M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P6970M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "B-N", "X-M", "B-N", "A-M"), stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // The SUPER contract, DESIGN-external-repository §6.2: An unqualified SUPER searches the RUNTIME
             // class's methods, ignoring only the containing class and its subclasses (§2023:8.4.3.8.4 GR3). P5581X's SUPER "M" selects
             // P5581A's M in a P5581X object; in an object of P5581R, which another module compiles beside the root class P5581P, the lineage
             // P5581R P5581P P5581X P5581A reaches P5581P's M first. The imported class's repository entry records its SUPER searches, so the
             // later module overrides P5581X's SUPER entry with P5581P's M: P5581X OF SUPER "M" (GR4, P5581X's M through its published SUPER
             // target, which P5581R's derivation does not reach by a base call) runs X-M then P-M. A single-arm subclass of P5581X, whose
             // answer does not change, runs X-M then A-M.
    public void AnImportedClassesUnqualifiedSuper_DispatchesOnARuntimeClassInAnotherModule()
    {
        WithDirectory("class-super-runtime", dir =>
        {
            var lib = Compile(dir, "P5581LIB", """
                CLASS-ID. P5581A INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "A-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5581A.
                CLASS-ID. P5581X INHERITS FROM P5581A.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5581A.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "X-M".
                    INVOKE SUPER "M".
                END METHOD M.
                END OBJECT.
                END CLASS P5581X.
                """);
            Assert.True(lib.Success, Codes(lib));
            var diamond = Compile(dir, "P5581R", """
                CLASS-ID. P5581P.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "P-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5581P.
                CLASS-ID. P5581R INHERITS FROM P5581P P5581X.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5581P
                    CLASS P5581X.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. RUNX.
                PROCEDURE DIVISION.
                    INVOKE P5581X OF SUPER "M".
                END METHOD RUNX.
                END OBJECT.
                END CLASS P5581R.
                PROGRAM-ID. P5581Q.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5581R.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P5581R.
                PROCEDURE DIVISION.
                    INVOKE P5581R "NEW" RETURNING O.
                    INVOKE O "RUNX".
                    STOP RUN.
                END PROGRAM P5581Q.
                """);
            Assert.True(diamond.Success, Codes(diamond));
            var (diamondExit, diamondOut, diamondErr) = CutRunner.RunExit(Path.Combine(dir, "P5581R.dll"), dir);
            Assert.True(diamondExit == 0, diamondErr);
            Assert.Equal(string.Join(Environment.NewLine, "X-M", "P-M"), diamondOut.ReplaceLineEndings(Environment.NewLine).TrimEnd());
            var r = Compile(dir, "P5581M", """
                CLASS-ID. P5581S INHERITS FROM P5581X.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5581X.
                END CLASS P5581S.
                PROGRAM-ID. P5581M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5581S.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P5581S.
                PROCEDURE DIVISION.
                    INVOKE P5581S "NEW" RETURNING O.
                    INVOKE O "M".
                    STOP RUN.
                END PROGRAM P5581M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5581M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "X-M", "A-M"), stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // The SUPER contract, DESIGN-external-repository §6.2: A SUPER whose selected method is defined in a COPY an
             // imported class's module emitted. P5582K INHERITS FROM P5582L P5582I, where P5582I is imported and so has no copy: its module
             // derives P5582K from P5582I and carries P5582L as a copy, and records that emitted base. In a third module P5582Z INHERITS FROM
             // P5582Q P5582K, and P5582K OF SUPER "M" searches only P5582K's methods (§2023:8.4.3.8.4 GR4), which bind P5582L's M first
             // (§2002:9.3.5 GRL2.2); P5582Z's derivation reaches P5582Q's M by a base call, so the call runs P5582L's M through the SUPER
             // target P5582K's module rendered in its copy: L-M. Without the recorded emitted base the importer would look for that body
             // in P5582L's own type, which an object of P5582Z is not.
    public void ASuperSelectingAMethodOfAnImportedClassesCopy_RunsTheCopysBody()
    {
        WithDirectory("class-super-copy", dir =>
        {
            var lib1 = Compile(dir, "P5582LIB1", """
                CLASS-ID. P5582I INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "I-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5582I.
                """);
            Assert.True(lib1.Success, Codes(lib1));
            var lib2 = Compile(dir, "P5582LIB2", """
                CLASS-ID. P5582L.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "L-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5582L.
                CLASS-ID. P5582K INHERITS FROM P5582L P5582I.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5582L
                    CLASS P5582I.
                END CLASS P5582K.
                """);
            Assert.True(lib2.Success, Codes(lib2));
            var r = Compile(dir, "P5582M", """
                CLASS-ID. P5582Q.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "Q-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5582Q.
                CLASS-ID. P5582Z INHERITS FROM P5582Q P5582K.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5582Q
                    CLASS P5582K.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. RUNK.
                PROCEDURE DIVISION.
                    INVOKE P5582K OF SUPER "M".
                END METHOD RUNK.
                END OBJECT.
                END CLASS P5582Z.
                PROGRAM-ID. P5582M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5582Z.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P5582Z.
                PROCEDURE DIVISION.
                    INVOKE P5582Z "NEW" RETURNING O.
                    INVOKE O "RUNK".
                    INVOKE O "M".
                    STOP RUN.
                END PROGRAM P5582M.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5582M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "L-M", "Q-M"), stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // The SUPER contract, DESIGN-external-repository §6.2: Two classes of one lineage that share a
             // class-name, each in its own module and externalized under its own name (P5583X AS "P5583X-ONE", P5583X AS "P5583X-TWO"),
             // so the source is legal (§2023:8.3.2.2: only one externalized name identifies one class). The SUPER entries and targets are
             // named by each class's externalized name, never its C# type name, so P5583Z, which overrides both classes' entries for "M",
             // declares two members, not one twice (CS0111). P5583X-TWO OF SUPER "M" (§2023:8.4.3.8.4 GR4) runs X2-M; its unqualified
             // SUPER "M" (GR3) searches the lineage of the runtime class P5583Z (§2002:9.3.5: P5583Z P5583P P5583X-TWO P5583X-ONE P5583A
             // BASE) ignoring P5583X-TWO and its subclasses, and reaches P5583P's M first: P-M.
    public void TwoClassesOfOneLineageWithOneClassName_HaveTheirOwnSuperEntries()
    {
        WithDirectory("class-super-one-name", dir =>
        {
            var lib = Compile(dir, "P5583LIB", """
                CLASS-ID. P5583A INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "A-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5583A.
                CLASS-ID. P5583X AS "P5583X-ONE" INHERITS FROM P5583A.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5583A.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "X1-M".
                    INVOKE SUPER "M".
                END METHOD M.
                END OBJECT.
                END CLASS P5583X.
                """);
            Assert.True(lib.Success, Codes(lib));
            var r = Compile(dir, "P5583M", """
                CLASS-ID. P5583P.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M.
                PROCEDURE DIVISION.
                    DISPLAY "P-M".
                END METHOD M.
                END OBJECT.
                END CLASS P5583P.
                CLASS-ID. P5583X AS "P5583X-TWO" INHERITS FROM P5583XONE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5583XONE AS "P5583X-ONE".
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. M OVERRIDE.
                PROCEDURE DIVISION.
                    DISPLAY "X2-M".
                    INVOKE SUPER "M".
                END METHOD M.
                END OBJECT.
                END CLASS P5583X.
                CLASS-ID. P5583Z INHERITS FROM P5583P P5583X.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5583P
                    CLASS P5583X AS "P5583X-TWO".
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. RUNX.
                PROCEDURE DIVISION.
                    INVOKE P5583X OF SUPER "M".
                END METHOD RUNX.
                END OBJECT.
                END CLASS P5583Z.
                PROGRAM-ID. P5583Q.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P5583Z.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 O USAGE OBJECT REFERENCE P5583Z.
                PROCEDURE DIVISION.
                    INVOKE P5583Z "NEW" RETURNING O.
                    INVOKE O "RUNX".
                    STOP RUN.
                END PROGRAM P5583Q.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P5583M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal(string.Join(Environment.NewLine, "X2-M", "P-M"), stdout.ReplaceLineEndings(Environment.NewLine).TrimEnd());
        });
    }

    [Fact]   // DESIGN-external-repository §4.5: a module's namespace is its assembly's name, which may spell a C# keyword: every reference the backend writes
             // to a type of that module (a base class, its factory, a typed object reference, an INVOKE's receiver) must escape it, so
             // the chain compiles and runs whatever the assemblies are called; the net that spelling's move rides on.
    public void AClassChainOfAssembliesNamedLikeKeywords_IsImportedInheritedAndInvoked()
    {
        WithDirectory("class-keyword", dir =>
        {
            Assert.True(Compile(dir, "class", Base("LEDGER", "P2104-Ledger")).Success);
            var sub = Compile(dir, "struct", Savings);
            Assert.True(sub.Success, Codes(sub));
            var r = Compile(dir, "P2104C", Client("CLASS SAV AS \"P2104-Savings\"", "SAV"));
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("BALANCE 0025", stdout);
        });
    }

    [Fact]   // SR6: no information for the class is REPO-1 AT THE SPECIFIER, used or not.
    public void AClassSpecifierNothingAnswers_IsRepo1_NamingThePlacesSearched()
    {
        WithDirectory("class-repo1", dir =>
        {
            var r = Compile(dir, "P2104C", Client("CLASS P2104NOSUCH", "P2104NOSUCH"));
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5962"
                && e.Message.Contains("REPOSITORY CLASS P2104NOSUCH", StringComparison.Ordinal)
                && e.Message.Contains("searched: the directory", StringComparison.Ordinal));
            var unused = Compile(dir, "P2104U", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104U.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P2104NOSUCH.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM P2104U.
                """);
            Assert.False(unused.Success);
            Assert.Contains("COBOL5962", Codes(unused), StringComparison.Ordinal);
        });
    }

    [Fact]   // SR9: no information for the interface is REPO-1 at the specifier, as SR6's is for a class.
    public void AnInterfaceSpecifierNothingAnswers_IsRepo1()
    {
        WithDirectory("iface-repo1", dir =>
        {
            var r = Compile(dir, "P2104U", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104U.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    INTERFACE P2104NOIF.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM P2104U.
                """);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5962" && e.Message.Contains("REPOSITORY INTERFACE P2104NOIF", StringComparison.Ordinal));
        });
    }

    /// <summary>§2023:16.2: BASE "shall be described with an IMPLEMENTS clause that references the interface defined here", so an
    /// object of a class another group compiled is an object of BaseInterface in this one, through INHERITS FROM BASE (P2104Y) or
    /// through its own IMPLEMENTS clause (P2104Z, whose superclass, compiled apart, defines a method of the name), and a library's
    /// description naming the interface is the caller's (kb/Work PB7686).</summary>
    [Fact]
    public void TheInterfacesOfTheStandardClass_AreOneAcrossAssemblies()
    {
        WithDirectory("base-interface", dir =>
        {
            Assert.True(Compile(dir, "P2104Y", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P2104Y INHERITS FROM BASE.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS BASE
                    INTERFACE BaseInterface.
                OBJECT.
                PROCEDURE DIVISION.
                METHOD-ID. MYSELF.
                DATA DIVISION.
                LINKAGE SECTION.
                01 R USAGE OBJECT REFERENCE BaseInterface.
                PROCEDURE DIVISION RETURNING R.
                    SET R TO SELF.
                END METHOD MYSELF.
                END OBJECT.
                END CLASS P2104Y.
                """) is { Success: true });
            Assert.True(Compile(dir, "P2104X", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P2104X.
                FACTORY.
                PROCEDURE DIVISION.
                METHOD-ID. FactoryObject.
                DATA DIVISION.
                LINKAGE SECTION.
                01 F USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
                PROCEDURE DIVISION RETURNING F.
                    DISPLAY "X FACTORYOBJECT"
                    SET F TO SELF.
                END METHOD FactoryObject.
                END FACTORY.
                END CLASS P2104X.
                """) is { Success: true });
            var r = Compile(dir, "P2104Q", """
                IDENTIFICATION DIVISION.
                CLASS-ID. P2104Z INHERITS FROM P2104X.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P2104X
                    INTERFACE BaseInterface.
                FACTORY. IMPLEMENTS BaseInterface.
                PROCEDURE DIVISION.
                END FACTORY.
                END CLASS P2104Z.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104Q.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS P2104Y
                    CLASS P2104Z
                    INTERFACE BaseInterface.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 Y USAGE OBJECT REFERENCE P2104Y.
                01 B USAGE OBJECT REFERENCE BaseInterface.
                01 U USAGE OBJECT REFERENCE.
                PROCEDURE DIVISION.
                    INVOKE P2104Y "New" RETURNING Y
                    INVOKE Y "MYSELF" RETURNING B
                    IF B = Y DISPLAY "SAME" END-IF
                    INVOKE B "FactoryObject" RETURNING U
                    IF U NOT = NULL DISPLAY "Y FACTORY" END-IF
                    SET B TO P2104Z
                    INVOKE B "FactoryObject" RETURNING U
                    IF U = B DISPLAY "Z FACTORY" END-IF
                    GOBACK.
                END PROGRAM P2104Q.
                """);
            Assert.True(r.Success, Codes(r));
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P2104Q.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("SAME\nY FACTORY\nX FACTORYOBJECT\nZ FACTORY", stdout.ReplaceLineEndings("\n").TrimEnd());
        });
    }

    /// <summary>§2023:8.4.6.4: an interface-name is referenced only where the REPOSITORY paragraph declares it. The refusal names
    /// BASE's interface and the specifier to add, as it does for the class BASE.</summary>
    [Fact]
    public void AStandardInterfaceNotDeclared_IsNamedAsOne()
    {
        WithDirectory("base-interface-undeclared", dir =>
        {
            var r = Compile(dir, "P2104R", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104R.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 B USAGE OBJECT REFERENCE BaseInterface.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM P2104R.
                """);
            Assert.False(r.Success);
            var error = Assert.Single(r.Diagnostics.Errors());
            Assert.Equal("COBOL0813", error.Code);
            Assert.Contains("add `INTERFACE BaseInterface` to the REPOSITORY paragraph", error.Message, StringComparison.Ordinal);
        });
    }

    [Fact]   // SR16: a PROPERTY specifier needs a property of the classes and interfaces declared in its own REPOSITORY paragraph.
    public void APropertySpecifierNoClassOfItsParagraphHas_IsRepo1()
    {
        WithDirectory("property-repo1", dir =>
        {
            Assert.True(Compile(dir, "P2104LEDGER", Base("LEDGER", "P2104-Ledger")).Success);
            var r = Compile(dir, "P2104U", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104U.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS ACCT AS "P2104-Ledger"
                    PROPERTY P2104NOPROP.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM P2104U.
                """);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5962" && e.Message.Contains("REPOSITORY PROPERTY P2104NOPROP", StringComparison.Ordinal));
        });
    }

    [Fact]   // The standard class BASE and a class the group defines need no repository entry (SR6 reads the group's own definitions too).
    public void TheStandardClassAndAGroupClass_AreInformationEnough()
    {
        WithDirectory("class-group", dir =>
        {
            var r = Compile(dir, "P2104G", Base("P2104G", "P2104-G"));
            Assert.True(r.Success, Codes(r));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
        });
    }

    [Fact]   // REPO-11 (GR6): an imported class whose superclass no entry publishes.
    public void AnImportedClassWhoseBaseNoEntryPublishes_IsRepo11()
    {
        WithDirectory("class-repo11", dir =>
        {
            string lib = Path.Combine(dir, "lib"), sub = Path.Combine(dir, "sub"), app = Path.Combine(dir, "app");
            Assert.True(Compile(lib, "P2104LEDGER", Base("LEDGER", "P2104-Ledger")).Success);
            Assert.True(Compile(sub, "P2104SAV", Savings, repositories: [lib]).Success);
            var r = Compile(app, "P2104C", Client("CLASS SAV AS \"P2104-Savings\"", "SAV"), repositories: [sub]);   // the base's directory is not searched
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5971"
                && e.Message.Contains("a superclass the class \"P2104-Ledger\"", StringComparison.Ordinal));
        });
    }

    [Fact]   // REPO-6: two needed assemblies of one simple name are one module namespace (§2023:4.5, §2023:8.6).
    public void TwoNeededAssembliesOfOneSimpleName_AreRepo6()
    {
        WithDirectory("class-repo6", dir =>
        {
            string one = Path.Combine(dir, "one"), two = Path.Combine(dir, "two"), app = Path.Combine(dir, "app");
            Assert.True(Compile(one, "P2104SAME", Base("P2104ONE", "P2104-One")).Success);
            Assert.True(Compile(two, "P2104SAME", Base("P2104TWO", "P2104-Two")).Success);
            string client = $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P2104C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS ONE AS "P2104-One"
                    CLASS TWO AS "P2104-Two".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 A OBJECT REFERENCE ONE.
                01 B OBJECT REFERENCE TWO.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM P2104C.
                """;
            var r = Compile(app, "P2104C", client, repositories: [one, two]);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5976" && e.Message.Contains("Cobol.P2104SAME", StringComparison.Ordinal));
        });
    }

    /// <summary>Exception classes, and a class whose method states one in its RAISING phrase (kb/Work PB8491).</summary>
    private const string RaisingLibrary = """
        IDENTIFICATION DIVISION.
        CLASS-ID. P8491ER AS "P8491-Er" INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS P8491ER.
        IDENTIFICATION DIVISION.
        CLASS-ID. P8491SP AS "P8491-Sp" INHERITS P8491ER.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS P8491ER AS "P8491-Er".
        OBJECT.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS P8491SP.
        IDENTIFICATION DIVISION.
        CLASS-ID. P8491NN AS "P8491-Nn" INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        OBJECT.
        PROCEDURE DIVISION.
        END OBJECT.
        END CLASS P8491NN.
        IDENTIFICATION DIVISION.
        CLASS-ID. P8491UP AS "P8491-Up" INHERITS BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE
            CLASS P8491ER AS "P8491-Er".
        OBJECT.
        PROCEDURE DIVISION.
        METHOD-ID. M.
        PROCEDURE DIVISION RAISING P8491ER.
            CONTINUE.
        END METHOD M.
        END OBJECT.
        END CLASS P8491UP.
        """;

    [Theory]
    // §2023:14.9.18.3 SR4a: the class of identifier-1 or a superclass of it is in the phrase, with the same FACTORY presence.
    [InlineData("EA", null, 2002)]
    [InlineData("EA", null, 2023)]
    [InlineData("NA", "COBOL4211", 2002)]
    [InlineData("NA", "COBOL4211", 2023)]
    [InlineData("SA", "COBOL4211", 2023)]
    [InlineData("FACTORY OF EA", "COBOL4211", 2023)]
    public void ARaisedReferenceOfAnImportedClass_IsMeasuredAgainstImportedClasses(string phrase, string? refusal, int edition) =>
        AssertRaising($"""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. P8491C.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS EA AS "P8491-Er"
                CLASS SA AS "P8491-Sp"
                CLASS NA AS "P8491-Nn".
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 X OBJECT REFERENCE EA.
            PROCEDURE DIVISION RAISING {phrase}.
                GOBACK RAISING X.
            END PROGRAM P8491C.
            """, refusal, edition);

    [Theory]
    // §2023:9.3.8.2.3 GR9 b): each class an overriding method raises is, or inherits, one the imported method raises.
    [InlineData("EA", null, 2002)]
    [InlineData("SA", null, 2023)]
    [InlineData("NA", "COBOL0829", 2002)]
    [InlineData("NA", "COBOL0829", 2023)]
    [InlineData("FACTORY OF EA", "COBOL0829", 2023)]
    public void AnOverrideOfAnImportedMethod_RaisesNoMoreThanItDoes(string phrase, string? refusal, int edition) =>
        AssertRaising($"""
            IDENTIFICATION DIVISION.
            CLASS-ID. P8491C INHERITS UA.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS UA AS "P8491-Up"
                CLASS EA AS "P8491-Er"
                CLASS SA AS "P8491-Sp"
                CLASS NA AS "P8491-Nn".
            OBJECT.
            PROCEDURE DIVISION.
            METHOD-ID. M OVERRIDE.
            PROCEDURE DIVISION RAISING {phrase}.
                CONTINUE.
            END METHOD M.
            END OBJECT.
            END CLASS P8491C.
            """, refusal, edition);

    private static void AssertRaising(string client, string? refusal, int edition) => WithDirectory("class-raising", dir =>
    {
        var lib = Compile(dir, "P8491LIB", RaisingLibrary, edition: edition);
        Assert.True(lib.Success, Codes(lib));
        var r = Compile(dir, "P8491C", client, edition: edition);
        if (refusal is null) Assert.True(r.Success, Codes(r));
        else
        {
            Assert.False(r.Success);
            Assert.True(r.Diagnostics.Errors().Any(e => e.ToString().Contains(refusal, StringComparison.Ordinal)), Codes(r));
        }
    });

    /// <summary>The module of the two classes and of the program P9742S, whose data and procedure divisions are <paramref name="divisions"/>.</summary>
    private static string ReferenceLibrary(string divisions) => """
        IDENTIFICATION DIVISION.
        CLASS-ID. HOLDER AS "P9742-Ledger" INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS HOLDER.
        IDENTIFICATION DIVISION.
        CLASS-ID. ANOTHER AS "P9742-Other" INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS ANOTHER.
        >>TURN EC-ALL CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. P9742S.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS HOLDER.
        DATA DIVISION.

        """ + divisions;

    private static string RunMain(string dir)
    {
        var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "P9742M.dll"), dir);
        Assert.True(exit == 0, stderr);
        return stdout.TrimEnd();
    }

    /// <summary>The class a reference names is the same class whichever compilation group names it, so the two type declarations are equivalent (§2023:8.5.3.1: the same type-name, and
    /// elementary items with the same USAGE clauses): "all instances of a given name that is externalized to the operating environment shall identify the same kind of entity"
    /// (§2023:8.3.2.2), whatever word each source element gives it. A strongly typed argument then meets its formal parameter (§2014:14.8.1, §2023:14.8.2). kb/Work PB9742.</summary>
    [Theory]
    [InlineData("OBJECT REFERENCE HOLDER", "OBJECT REFERENCE LEDGER")]
    [InlineData("OBJECT REFERENCE HOLDER ONLY", "OBJECT REFERENCE LEDGER ONLY")]
    [InlineData("OBJECT REFERENCE FACTORY OF HOLDER", "OBJECT REFERENCE FACTORY OF LEDGER")]
    public void AStronglyTypedArgument_WithAReferenceToAnImportedClass_MeetsTheFormalOfTheClassesModule(string formal, string argument)
    {
        WithDirectory("typed-argument", dir =>
        {
            var library = Compile(dir, "P9742S", ReferenceLibrary($"""
                WORKING-STORAGE SECTION.
                01 REC-T IS TYPEDEF STRONG.
                   05 N PIC 9(3).
                   05 R {formal}.
                LINKAGE SECTION.
                01 P TYPE REC-T.
                PROCEDURE DIVISION USING P.
                    ADD 1 TO N OF P
                    GOBACK.
                END PROGRAM P9742S.
                """));
            Assert.True(library.Success, Codes(library));
            var main = Compile(dir, "P9742M", $"""
                >>TURN EC-ALL CHECKING ON
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P9742M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS LEDGER AS "P9742-Ledger"
                    PROGRAM P9742S.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 REC-T IS TYPEDEF STRONG.
                   05 N PIC 9(3).
                   05 R {argument}.
                01 A TYPE REC-T.
                PROCEDURE DIVISION.
                    MOVE 41 TO N OF A
                    CALL P9742S USING A
                      ON EXCEPTION DISPLAY "REFUSED " FUNCTION EXCEPTION-STATUS
                      NOT ON EXCEPTION DISPLAY "CALLED " N OF A
                    END-CALL
                    GOBACK.
                END PROGRAM P9742M.
                """);
            Assert.True(main.Success, Codes(main));
            Assert.Equal("CALLED 042", RunMain(dir));
        });
    }

    /// <summary>The same relation for an external record: "the record descriptions shall have the same corresponding external strong type declarations" (§2023:14.8.4.3), else the element is
    /// not activated (EC-EXTERNAL-FORMAT-CONFLICT, §2023:14.8.4.1). The word LEDGER for another class, "P9742-Other", is another USAGE clause. kb/Work PB9742.</summary>
    [Theory]
    [InlineData("P9742-Ledger", "CALLED 042")]
    [InlineData("P9742-Other", "REFUSED EC-EXTERNAL-FORMAT-CONFLICT")]
    public void AnExternalStronglyTypedRecord_IsTheSameWhenItsReferencesNameTheSameClass(string externalizedName, string expected)
    {
        WithDirectory("typed-external", dir =>
        {
            var library = Compile(dir, "P9742S", ReferenceLibrary("""
                WORKING-STORAGE SECTION.
                01 REC-T IS TYPEDEF STRONG EXTERNAL.
                   05 N PIC 9(3).
                   05 R OBJECT REFERENCE HOLDER.
                01 P9742R TYPE REC-T EXTERNAL.
                PROCEDURE DIVISION.
                    ADD 1 TO N OF P9742R
                    GOBACK.
                END PROGRAM P9742S.
                """), edition: 2023);
            Assert.True(library.Success, Codes(library));
            var main = Compile(dir, "P9742M", $"""
                >>TURN EC-EXTERNAL CHECKING ON
                IDENTIFICATION DIVISION.
                PROGRAM-ID. P9742M.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS LEDGER AS "{externalizedName}".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 REC-T IS TYPEDEF STRONG EXTERNAL.
                   05 N PIC 9(3).
                   05 R OBJECT REFERENCE LEDGER.
                01 P9742R TYPE REC-T EXTERNAL.
                PROCEDURE DIVISION.
                    MOVE 41 TO N OF P9742R
                    CALL "P9742S"
                      ON EXCEPTION DISPLAY "REFUSED " FUNCTION EXCEPTION-STATUS
                      NOT ON EXCEPTION DISPLAY "CALLED " N OF P9742R
                    END-CALL
                    GOBACK.
                END PROGRAM P9742M.
                """, edition: 2023);
            Assert.True(main.Success, Codes(main));
            Assert.Equal(expected, RunMain(dir));
        });
    }
}
