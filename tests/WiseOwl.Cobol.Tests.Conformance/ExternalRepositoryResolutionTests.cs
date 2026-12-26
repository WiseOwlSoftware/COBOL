// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>
/// ⛔ THE EXTERNAL REPOSITORY'S PROVIDER AND ITS FINDINGS, end to end through the compiler (ISO §2023:12.3.8.4 GR10c / GR11 c),
/// §2023:8.13; DESIGN-external-repository §8.2, §8.6, §9.2, §9.3, §14, §17.6). Each Fact compiles a library into a
/// directory and a caller against it, as two separate compilations, and asserts what the caller's compilation says: these are
/// the cases that need a directory layout, an option or a damaged file no manifest case states (the multi-unit goldens of
/// §17.1 cover the default layout, <c>conformance-suite/wiseowl/cases/</c>).
/// <para>The rules, checked: §2023:12.3.8.3 SR14 "the name of a program for which information exists in the external repository"
/// and §2023:12.3.8.4 GR10c "the details are taken from the external repository for the program with the same name as the
/// externalized name of the program prototype"; §2023:8.13 "The implementor shall provide a mechanism that allows the user to
/// specify whether to update the external repository when a compilation unit is compiled" and "… whether to flag differences
/// in prototypes and definitions in the compilation group from the information in the external repository".</para>
/// </summary>
public sealed class ExternalRepositoryResolutionTests
{
    private const string Callee = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103P.
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC 9(4).
        PROCEDURE DIVISION USING N.
            DISPLAY "CALLEE " N
            GOBACK.
        END PROGRAM R2103P.
        """;

    private const string CalleeChanged = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103P.
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC X(4).
        PROCEDURE DIVISION USING N.
            DISPLAY "CALLEE " N
            GOBACK.
        END PROGRAM R2103P.
        """;

    private static string Caller(string argument) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103C.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            PROGRAM R2103P.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC 9(4) VALUE 42.
        01 X PIC X(10) VALUE "ABCD".
        PROCEDURE DIVISION.
            CALL R2103P USING {argument}
            GOBACK.
        END PROGRAM R2103C.
        """;

    private static CompilerDriver.Result Compile(string dir, string name, string source, IReadOnlyList<string>? repositories = null,
        IReadOnlyList<string>? references = null, bool update = true, bool check = true, int edition = 2014)
    {
        Directory.CreateDirectory(dir);
        string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        return CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
            SourceFormat: InitialReferenceFormat.Free, RepositoryUpdate: update, RepositoryPaths: repositories,
            ReferencePaths: references, RepositoryCheck: check));
    }

    private static void WithDirectory(string tag, Action<string> body)
    {
        string dir = ScratchDirectory.Create(tag);
        try { body(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    private static string Codes(CompilerDriver.Result r) => string.Join("\n", r.Diagnostics);

    [Theory]   // GR10 c): the details are the entry's, so the CALL is checked at compile time against the definition built apart (§2002:8.13 stores "all information required for activating programs, functions, or methods and for checking conformance").
    [InlineData(2002)]
    [InlineData(2014)]
    public void ACallerIsCheckedAgainstTheEntryInItsOutputDirectory(int edition)
    {
        WithDirectory("repo-c", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee, edition: edition).Success);
            var refused = Compile(dir, "R2103C", Caller("X"), edition: edition);
            Assert.False(refused.Success);
            Assert.Contains("COBOL1688", Codes(refused), StringComparison.Ordinal);
            var bound = Compile(dir, "R2103C", Caller("A"), edition: edition);
            Assert.True(bound.Success, Codes(bound));
            Assert.True(bound.Inputs.ReadsRepository);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "R2103C.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("CALLEE 0042", stdout);
        });
    }

    [Fact]   // REPO-1 (SR14), naming the place searched; the CALL through the unregistered prototype is COBOL1760 (§2023:8.2 step 4).
    public void ASpecifierNoProviderAnswers_IsRepo1_NamingThePlacesSearched()
    {
        WithDirectory("repo-1", dir =>
        {
            var r = Compile(dir, "R2103C", Caller("A"));
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5962" && e.Message.Contains("searched: the directory", StringComparison.Ordinal));
            Assert.Contains("COBOL1760", Codes(r), StringComparison.Ordinal);
        });
    }

    /// <summary>A verb's COBOL1760 sentence says WHY the word is no program prototype. A word a PROGRAM
    /// specifier DECLARES whose specifier no provider answered (REPO-1, §2023:12.3.8.3 SR14) is declared, so the sentence
    /// must not say it is "neither declared"; a word no specifier declares keeps that sentence.</summary>
    private static Diagnostic Refusal1760(CompilerDriver.Result r, string verbAndWord) =>
        Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL1760"
                                     && e.ToString().Contains(verbAndWord + ":", StringComparison.Ordinal));

    [Fact]
    public void ADeclaredSpecifierNoProviderAnswered_IsNotCalledUndeclaredByCallCancelOrCallAs()
    {
        WithDirectory("repo-1-declared", dir =>
        {
            const string source = """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R2103C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    PROGRAM R2103P.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 A PIC 9(4) VALUE 42.
                PROCEDURE DIVISION.
                    CALL R2103P USING A
                    CANCEL R2103P
                    CALL "ZZ" AS R2103P USING A
                    CANCEL NOSUCH
                    GOBACK.
                END PROGRAM R2103C.
                """;
            var r = Compile(dir, "R2103C", source);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5962");
            foreach (string declared in new[] { "CALL R2103P", "CANCEL R2103P", "CALL AS R2103P" })
            {
                var text = Refusal1760(r, declared);
                Assert.Contains("declared by a PROGRAM specifier in the REPOSITORY paragraph", text.Message, StringComparison.Ordinal);
                Assert.Contains("§2014:12.3.7.2 SR14", text.Message, StringComparison.Ordinal);
                Assert.DoesNotContain("neither declared", text.Message, StringComparison.Ordinal);
            }
            var undeclared = Refusal1760(r, "CANCEL NOSUCH");
            Assert.Contains("neither declared by a PROGRAM specifier", undeclared.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("§2023:12.3.8.3 SR14", undeclared.Message, StringComparison.Ordinal);
        });
    }

    /// <summary>The SECOND route to a declared word with no prototype. <c>PROGRAM R4708P AS ""</c> is refused
    /// by §2014:12.3.7.2 SR2 (a zero-length literal-4), so it registers no ProgramSpecifiers row, yet the REPOSITORY paragraph
    /// DECLARES the word: the refusal is reported once, where the specifier is written (COBOL1761), and CALL, CANCEL and CALL AS
    /// are its silent cascade rather than a second COBOL1760, which would call the word undeclared or repeat SR2;
    /// the USAGE PROGRAM-POINTER TO screen adds no "not declared" refusal either.</summary>
    [Fact]
    public void AReferenceThroughAProgramSpecifierWhoseLiteralIsRefused_IsItsSilentCascade()
    {
        WithDirectory("repo-literal3-refused", dir =>
        {
            const string source = """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4708C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    PROGRAM R4708P AS "".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 A PIC 9(4) VALUE 42.
                01 P TYPEDEF USAGE PROGRAM-POINTER TO R4708P.
                PROCEDURE DIVISION.
                    CALL R4708P USING A
                    CANCEL R4708P
                    CALL "ZZ" AS R4708P USING A
                    GOBACK.
                END PROGRAM R4708C.
                """;
            var r = Compile(dir, "R4708C", source);
            Assert.False(r.Success);
            Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL1761" && e.Message.Contains("literal-4", StringComparison.Ordinal));
            Assert.Single(r.Diagnostics.Errors());   // nothing else: no COBOL1760 for the three references, no pointer-screen refusal, no COBOL2362
        });
    }

    /// <summary>SET ... ADDRESS OF PROGRAM, the third reader of the declared-word
    /// question, is the same silent cascade as CALL, and a contained program inherits the container's refused literal.</summary>
    [Fact]
    public void AReferenceThroughAProgramSpecifierWhoseLiteralIsRefused_IsSilentForSetAddressOfProgramAndInContainedUnits()
    {
        WithDirectory("repo-literal3-refused-set", dir =>
        {
            const string source = """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4708S.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    PROGRAM R4708Q AS "".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 PP USAGE PROGRAM-POINTER.
                PROCEDURE DIVISION.
                    SET PP TO ADDRESS OF PROGRAM R4708Q
                    CALL R4708Q
                    GOBACK.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4708N.
                PROCEDURE DIVISION.
                    CALL R4708Q
                    GOBACK.
                END PROGRAM R4708N.
                END PROGRAM R4708S.
                """;
            var r = Compile(dir, "R4708S", source);
            Assert.False(r.Success);
            Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL1761" && e.Message.Contains("literal-4", StringComparison.Ordinal));
            Assert.Single(r.Diagnostics.Errors());   // no COBOL2157 / COBOL1760 / COBOL1639 / COBOL2362 for the SET, the outer CALL and the contained CALL
        });
    }

    /// <summary>Every specifier kind whose <c>AS literal-n</c> is refused by §2023:12.3.8.3 SR2 reports that refusal
    /// ALONE. The resolution rules (SR6 class, SR9 interface, SR16 property, SR10 function) ask for the externalized name,
    /// and a refused literal gives none: falling back to the word would draw a REPO-1 whose sentence said the name sought
    /// was a word, or an <c>AS "WORD"</c>, the source never wrote. The refusal names the literal by the number the edition's
    /// general format gives it: §2002:12.2.7.1 and §2014:12.3.7.1 number the function's literal-3, the program's literal-4 and
    /// the property's literal-5; §2023:12.3.8.2 numbers them literal-5, literal-3 and literal-4.</summary>
    [Theory]
    [InlineData(2002, "literal-3", "literal-4", "literal-5", "§2002:12.2.7.2 SR2")]
    [InlineData(2014, "literal-3", "literal-4", "literal-5", "§2014:12.3.7.2 SR2")]
    [InlineData(2023, "literal-5", "literal-3", "literal-4", "§2023:12.3.8.3 SR2")]
    public void ASpecifierWhoseLiteralIsRefused_DrawsNoRepo1ForTheWordTheSourceNeverGave(int edition, string function, string program,
        string property, string rule)
    {
        WithDirectory("repo-literal-refused-all-kinds", dir =>
        {
            const string source = """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4773C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    CLASS R4773K AS ""
                    INTERFACE R4773I AS ""
                    PROPERTY R4773A AS ""
                    PROGRAM R4773P AS ""
                    FUNCTION R4773F AS "".
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM R4773C.
                """;
            var r = Compile(dir, "R4773C", source, edition: edition);
            Assert.False(r.Success);
            foreach (var (specifier, literal) in new[] { ("CLASS 'R4773K'", "literal-1"), ("INTERFACE 'R4773I'", "literal-2"),
                         ("FUNCTION 'R4773F'", function), ("PROGRAM 'R4773P'", program), ("PROPERTY 'R4773A'", property) })
                Assert.Single(r.Diagnostics.Errors(), e => e.Message.Contains($"REPOSITORY {specifier} AS \"\": {literal} shall not be", StringComparison.Ordinal)
                    && e.ToString().Contains(rule, StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
        });
    }

    /// <summary>A REFERENCE to a function whose <c>AS literal-3</c> is refused (§2014:12.3.7.2 SR2) is the cascade
    /// of that refusal, which is reported where it is written: no COBOL1505 ("declared but no prototype") and no internal-error
    /// COBOL2362 follows it, in the explicit-FUNCTION form, through a function-pointer restricted to the word, and in a
    /// contained program that inherits the container's REPOSITORY.</summary>
    [Fact]
    public void AReferenceToAFunctionWhoseLiteralIsRefused_AddsNoCascade()
    {
        WithDirectory("repo-literal5-refused-reference", dir =>
        {
            const string source = """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4822C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    FUNCTION R4822F AS "".
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 FP USAGE FUNCTION-POINTER TO R4822F.
                01 R PIC 9(4).
                PROCEDURE DIVISION.
                    COMPUTE R = FUNCTION R4822F(1)
                    COMPUTE R = FP(1)
                    GOBACK.
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4822N.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 R PIC 9(4).
                PROCEDURE DIVISION.
                    COMPUTE R = FUNCTION R4822F(2)
                    GOBACK.
                END PROGRAM R4822N.
                END PROGRAM R4822C.
                """;
            var r = Compile(dir, "R4822C", source);
            Assert.False(r.Success);
            Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL1761" && e.Message.Contains("literal-3", StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL1505", Codes(r), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL2362", Codes(r), StringComparison.Ordinal);
        });
    }

    /// <summary>ONE cascade rule for every specifier kind whose <c>AS literal-n</c> is refused (§2014:12.3.7.2 SR2):
    /// the refusal is reported where the specifier is written and a reference through the word adds nothing. A kind is a row here.</summary>
    [Theory]
    [InlineData("PROGRAM R4936X AS \"\"", "literal-4", "CALL R4936X")]
    [InlineData("PROGRAM R4936X AS \"\"", "literal-4", "CANCEL R4936X")]
    [InlineData("PROGRAM R4936X AS \"\"", "literal-4", "CALL \"ZZ\" AS R4936X")]
    [InlineData("FUNCTION R4936X AS \"\"", "literal-3", "COMPUTE R = FUNCTION R4936X(1)")]
    public void AReferenceThroughAnyRefusedSpecifier_AddsNothingToItsRefusal(string specifier, string literal, string reference)
    {
        WithDirectory("repo-refused-cascade", dir =>
        {
            string source = $"""
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R4936C.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    {specifier}.
                DATA DIVISION.
                WORKING-STORAGE SECTION.
                01 R PIC 9(4).
                PROCEDURE DIVISION.
                    {reference}
                    GOBACK.
                END PROGRAM R4936C.
                """;
            var r = Compile(dir, "R4936C", source);
            Assert.False(r.Success);
            Assert.Single(r.Diagnostics.Errors(), e => e.Code == "COBOL1761" && e.ToString().Contains(literal, StringComparison.Ordinal));
            Assert.Single(r.Diagnostics.Errors());
        });
    }

    [Fact]   // §2023:9.3: a --repository directory is searched instead of the output directory, and a --reference file after it.
    public void TheNamedDirectoriesAndReferences_AreTheSearchSpace()
    {
        WithDirectory("repo-dirs", dir =>
        {
            string lib = Path.Combine(dir, "lib"), app = Path.Combine(dir, "app");
            Assert.True(Compile(lib, "R2103P", Callee).Success);
            Assert.True(Compile(app, "R2103C", Caller("A"), repositories: [lib]).Success);
            Assert.True(Compile(app, "R2103C", Caller("A"), repositories: [app], references: [Path.Combine(lib, "R2103P.dll")]).Success);
            Assert.Contains("COBOL5962", Codes(Compile(app, "R2103C", Caller("A"))), StringComparison.Ordinal);
        });
    }

    [Fact]   // REPO-10: a named place that does not exist is the command's error.
    public void ANamedRepositoryThatDoesNotExist_IsRepo10()
    {
        WithDirectory("repo-10", dir =>
        {
            var r = Compile(dir, "R2103C", Caller("A"), repositories: [Path.Combine(dir, "missing")],
                references: [Path.Combine(dir, "missing.dll")]);
            Assert.False(r.Success);
            Assert.Equal(2, r.Diagnostics.Errors().Count(e => e.Code == "COBOL5970"));
        });
    }

    [Theory]   // REPO-8: an entry built with --repository-update off carries no signature to bind against (§2002:8.13, §2023:8.13); built with it on, the same caller binds.
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AnEntryBuiltWithoutSignatures_IsRepo8(int edition)
    {
        WithDirectory("repo-8", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee, update: false, edition: edition).Success);
            var r = Compile(dir, "R2103C", Caller("A"), edition: edition);
            Assert.False(r.Success);
            Assert.Contains("COBOL5968", Codes(r), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
            Assert.True(Compile(dir, "R2103P", Callee, update: true, edition: edition).Success);
            var updated = Compile(dir, "R2103C", Caller("A"), edition: edition);
            Assert.True(updated.Success, Codes(updated));
        });
    }

    [Fact]   // REPO-3: the file named after the unit is no managed assembly, and nothing else publishes the unit.
    public void AFileNamedAfterTheUnitThatIsNoAssembly_IsRepo3()
    {
        WithDirectory("repo-3", dir =>
        {
            File.WriteAllText(Path.Combine(dir, "R2103P.dll"), "not a portable executable");
            var r = Compile(dir, "R2103C", Caller("A"));
            Assert.False(r.Success);
            Assert.Contains("COBOL5964", Codes(r), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
            // No REPO-1 exists on this route, so the CALL's sentence cites no SR14 refusal either.
            var call = Refusal1760(r, "CALL R2103P");
            Assert.Contains("refused by that repository's own finding", call.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("SR14", call.Message, StringComparison.Ordinal);
            Assert.DoesNotContain("neither declared", call.Message, StringComparison.Ordinal);
        });
    }

    [Fact]   // REPO-2 (§2023:8.6): the first entry in search order wins; a later different build of the name that differs warns.
    public void ALaterDifferingEntry_IsRepo2_AndTheFirstIsUsed()
    {
        WithDirectory("repo-2", dir =>
        {
            string first = Path.Combine(dir, "first"), second = Path.Combine(dir, "second"), app = Path.Combine(dir, "app");
            Assert.True(Compile(first, "R2103P", Callee).Success);
            Assert.True(Compile(second, "R2103P", CalleeChanged).Success);
            var r = Compile(app, "R2103C", Caller("A"), repositories: [first, second]);
            Assert.True(r.Success, Codes(r));
            Assert.Contains(r.Diagnostics.Warnings(), w => w.Code == "COBOL5963" && w.ToString().Contains(second, StringComparison.Ordinal));
        });
    }

    [Fact]   // REPO-2 (§2023:14.9.4.4 GR3b): two assemblies of one directory carry the program, so that the run unit takes neither; one alone draws no
    // warning, and neither do the two beside an assembly named after the program, which is the one a run unit takes.
    public void TwoAssembliesOfOneDirectoryThatCarryTheProgram_AreRepo2_WhateverTheirSignatures()
    {
        WithDirectory("repo-2-one-directory", dir =>
        {
            Assert.True(Compile(dir, "R2103A", Callee).Success);
            var alone = Compile(dir, "R2103C", Caller("A"));
            Assert.True(alone.Success, Codes(alone));
            Assert.DoesNotContain(alone.Diagnostics.Warnings(), w => w.Code == "COBOL5963");
            Assert.True(Compile(dir, "R2103Q", Callee).Success);
            var both = Compile(dir, "R2103C", Caller("A"));
            Assert.True(both.Success, Codes(both));
            var warning = Assert.Single(both.Diagnostics.Warnings(), w => w.Code == "COBOL5963").ToString();
            Assert.Contains("R2103A.dll", warning, StringComparison.Ordinal);
            Assert.Contains("R2103Q.dll", warning, StringComparison.Ordinal);
            Assert.True(Compile(dir, "R2103P", Callee).Success);
            var named = Compile(dir, "R2103C", Caller("A"));
            Assert.True(named.Success, Codes(named));
            Assert.DoesNotContain(named.Diagnostics.Warnings(), w => w.Code == "COBOL5963");
        });
    }

    [Theory]   // REPO-9 (§2002:8.13, §2023:8.13): the previous build of the output differs; --repository-check off does not compare.
    [InlineData(2002, "ISO §2002:14.8.4.3 GR3d", "ISO §2002:8.13")]
    [InlineData(2014, "ISO §2014:14.9.4.3 GR3d", "ISO §2014:8.13")]
    [InlineData(2023, "ISO §2023:14.9.4.4 GR3d", "ISO §2023:8.13")]
    public void ARebuildThatChangesTheSignature_IsRepo9_UnlessCheckingIsOff(int edition, string callRule, string repositoryRule)
    {
        WithDirectory("repo-9", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee, edition: edition).Success);
            var changed = Compile(dir, "R2103P", CalleeChanged, edition: edition);
            Assert.True(changed.Success, Codes(changed));
            Assert.Contains(changed.Diagnostics.Warnings(), w => w.Code == "COBOL5969" && w.Message.Contains("USING formal 1", StringComparison.Ordinal)
                && w.ToString().Contains(callRule, StringComparison.Ordinal) && w.ToString().Contains(repositoryRule, StringComparison.Ordinal));
            var unchecked_ = Compile(dir, "R2103P", Callee, check: false, edition: edition);
            Assert.True(unchecked_.Success);
            Assert.DoesNotContain(unchecked_.Diagnostics.Warnings(), w => w.Code == "COBOL5969");
            var same = Compile(dir, "R2103P", Callee, edition: edition);
            Assert.DoesNotContain(same.Diagnostics.Warnings(), w => w.Code == "COBOL5969");
        });
    }

    [Theory]   // REPO-7 cites the implementor-defined repository information of the edition in force.
    [InlineData(2002, "(ISO §2002:8.13; Annex B.1 item 48)")]
    [InlineData(2014, "(ISO §2014:8.13; Annex A.1 item 60)")]
    [InlineData(2023, "(ISO §2023:8.13; Annex A.1 item 67)")]
    public void AStaleEntry_IsRepo7_AndCitesTheEditionInForce(int edition, string rule)
    {
        WithDirectory("repo-7-cite", dir =>
        {
            Assert.True(Compile(dir, "R2103F", FunctionLibrary(""), edition: edition).Success);
            MakeStale(Path.Combine(dir, "R2103F.dll"));
            var stale = Compile(dir, "R2103FM", FunctionSpecifierCaller, edition: edition);
            Assert.Contains(stale.Diagnostics.Errors(), e => e.Code == "COBOL5967" && e.ToString().Contains(rule, StringComparison.Ordinal));
        });
    }

    [Fact]   // REPO-12 (§2023:9.2): the previous build of the output was compiled by another runtime major, so it is not compared.
    public void APreviousBuildAnotherRuntimeMajorCompiled_IsRepo12_AndIsOverwritten()
    {
        WithDirectory("repo-12", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee).Success);
            MakeStale(Path.Combine(dir, "R2103P.dll"));
            var rebuilt = Compile(dir, "R2103P", CalleeChanged);
            Assert.True(rebuilt.Success, Codes(rebuilt));
            Assert.Contains(rebuilt.Diagnostics.Warnings(), w => w.Code == "COBOL5972");
            Assert.DoesNotContain(rebuilt.Diagnostics.Warnings(), w => w.Code == "COBOL5969");   // not compared: no REPO-9
        });
    }

    [Fact]   // §2023:9.3: the output being produced is never resolved against, even when its previous build publishes the name.
    public void TheOutputsOwnPreviousBuild_AnswersNoSpecifier()
    {
        WithDirectory("repo-own", dir =>
        {
            Assert.True(Compile(dir, "R2103C", Callee + "\n" + Caller("A")).Success);
            var r = Compile(dir, "R2103C", Caller("A"));
            Assert.Contains("COBOL5962", Codes(r), StringComparison.Ordinal);
        });
    }

    [Fact]   // §17.6: a group that answers every specifier itself consults no repository.
    public void AGroupThatAnswersEverySpecifier_ReadsNoRepository()
    {
        WithDirectory("repo-zero", dir =>
        {
            var r = Compile(dir, "R2103G", Callee + "\n" + Caller("A"));
            Assert.True(r.Success, Codes(r));
            Assert.False(r.Inputs.ReadsRepository);
        });
    }

    private const string ClassOnly = """
        IDENTIFICATION DIVISION.
        CLASS-ID. R2103K INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        END CLASS R2103K.
        """;

    private const string ProgramOfTheClass = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103O.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS R2103K.
        DATA DIVISION.
        LINKAGE SECTION.
        01 O USAGE OBJECT REFERENCE R2103K.
        PROCEDURE DIVISION USING O.
            GOBACK.
        END PROGRAM R2103O.
        """;

    [Theory]   // REPO-11 (§2023:6.4): the entry's formal is an object reference to a class neither this group nor any entry has.
    [InlineData(2002, "(ISO §2002:12.2.7.3 GR6)")]
    [InlineData(2014, "(ISO §2014:12.3.7.3 GR6)")]
    [InlineData(2023, "(ISO §2023:12.3.8.4 GR6)")]
    public void AnEntryNamingAClassNoEntryPublishes_IsRepo11(int edition, string cite)
    {
        WithDirectory("repo-11", dir =>
        {
            // The class is published by an assembly of its own (a class the entry's own assembly or another one
            // publishes is IMPORTED, so it is answered); the program's assembly is the only place searched.
            string classes = Path.Combine(dir, "classes"), programs = Path.Combine(dir, "programs");
            Assert.True(Compile(classes, "R2103K", ClassOnly, edition: edition).Success);
            var library = Compile(programs, "R2103O", ProgramOfTheClass, repositories: [classes], edition: edition);
            Assert.True(library.Success, Codes(library));
            var r = Compile(dir, "R2103U", """
                IDENTIFICATION DIVISION.
                PROGRAM-ID. R2103U.
                ENVIRONMENT DIVISION.
                CONFIGURATION SECTION.
                REPOSITORY.
                    PROGRAM R2103O.
                PROCEDURE DIVISION.
                    GOBACK.
                END PROGRAM R2103U.
                """, repositories: [programs], edition: edition);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5971" && e.Message.Contains("R2103K", StringComparison.Ordinal)
                && e.ToString().Contains(cite, StringComparison.Ordinal));
        });
    }

    // ISO §2023:12.3.8.4 GR11b: a function prototype definition of the group supplies the details and "the details in the
    // external repository are ignored" (cite.py --check 12.3.8.4 "the details in the external repository are ignored").
    // So an entry the group's prototype makes irrelevant is never a fault of the compilation, whatever is wrong with it.

    private static string FunctionLibrary(string asClause, string name = "R2103F") => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. {name}{asClause}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC 9(4).
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
            COMPUTE R = X * 2
            GOBACK.
        END FUNCTION {name}.
        """;

    private const string FunctionPrototypeCaller = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. R2103F IS PROTOTYPE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC 9(4).
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
        END FUNCTION R2103F.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103FM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION R2103F.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(4) VALUE 21.
        PROCEDURE DIVISION.
            DISPLAY FUNCTION R2103F(N)
            GOBACK.
        END PROGRAM R2103FM.
        """;

    private const string FunctionSpecifierCaller = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103FM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            FUNCTION R2103F.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(4) VALUE 21.
        PROCEDURE DIVISION.
            DISPLAY FUNCTION R2103F(N)
            GOBACK.
        END PROGRAM R2103FM.
        """;

    private const string ShadowingClause = " AS \"R2103G\"";

    /// <summary>Makes the entry at <paramref name="dll"/> one another runtime major compiled: its recorded runtime version
    /// (the attribute blob's UTF-8 text, which the metadata reader decodes) names the NEXT major
    /// (<see cref="RuntimeVersionSkew.OtherMajor"/>; the previous one at an all-nines major, <see cref="RuntimeVersionSkew.OtherMajorOf"/>),
    /// in the same number of bytes so every offset of the assembly stays. REPO-7 and REPO-12 fire on any major that differs from
    /// the running runtime's (REPO-7's input, <c>RuntimeAbi.Skew</c>), so the direction is immaterial.</summary>
    private static void MakeStale(string dll) =>
        Assert.True(RuntimeVersionSkew.Patch(dll, System.Text.Encoding.UTF8) > 0, "the library records its runtime version nowhere in UTF-8");

    /// <summary>A custom-attribute blob's SerString for text shorter than 128 bytes: one length byte, then the UTF-8 (ECMA-335
    /// II.23.3). Searching for the length-prefixed form matches a named argument or a value, never a longer text it sits in.</summary>
    private static byte[] SerString(string text)
    {
        var utf8 = System.Text.Encoding.UTF8.GetBytes(text);
        Assert.True(utf8.Length < 128);
        return [(byte)utf8.Length, .. utf8];
    }

    /// <summary>Damages ONE kind of record of the compiled library at <paramref name="dll"/>: every attribute blob's named argument
    /// <paramref name="argument"/> is renamed (the last character changed, so the blob keeps its length), which the reader meets
    /// as the argument being absent. The elementary entries' <c>SignKind</c> is mandatory (<c>RepositoryReader</c> refuses an
    /// elementary entry that states none), so the entry is malformed at its record (REPO-4's input).</summary>
    private static void RenameNamedArgument(string dll, string argument)
    {
        string renamed = argument[..^1] + (argument[^1] == 'X' ? 'Y' : 'X');
        Assert.True(ByteImage.PatchFile(dll, SerString(argument), SerString(renamed)) > 0, $"no attribute of the library names the argument {argument}");
    }

    /// <summary>Damages the description of a library's formal so the reader accepts it and the codec cannot rebuild it: the
    /// redefinition <paramref name="target"/> names (a named argument the reader does not cross-check) is changed to a name no
    /// preceding sibling carries (REPO-5's input). The target's own entry keeps its name.</summary>
    private static void RedirectRedefinition(string dll, string target, string newTarget) =>
        Assert.True(ByteImage.PatchFile(dll, [.. SerString("RedefinesTarget"), .. SerString(target)],
            [.. SerString("RedefinesTarget"), .. SerString(newTarget)]) > 0, $"no description of the library redefines '{target}'");

    /// <summary>Damages the library's index (the assembly attribute <c>CobolRepositoryAttribute.Units</c>): the separator
    /// after the unit's externalized name becomes a character the row grammar has no use for, so the row has one field instead of
    /// two (<c>RepositoryIndex.TryDecodeUnit</c>, REPO-4's other input).</summary>
    private static void BreakIndexRow(string dll, string unit) =>
        Assert.True(ByteImage.PatchFile(dll, System.Text.Encoding.UTF8.GetBytes($":{unit}:{unit}"), System.Text.Encoding.UTF8.GetBytes($":{unit}={unit}")) > 0,
            $"the index of the library has no row for {unit}");

    [Fact]   // GR11 b): a library built without signatures (REPO-8's entry) beside the group's own prototype of its function.
    public void AGroupFunctionPrototype_IgnoresAnEntryBuiltWithoutSignatures()
    {
        WithDirectory("repo-fn-b8", dir =>
        {
            Assert.True(Compile(dir, "R2103F", FunctionLibrary(""), update: false).Success);
            var r = Compile(dir, "R2103FM", FunctionPrototypeCaller);
            Assert.True(r.Success, Codes(r));
            Assert.Empty(r.Diagnostics.Warnings());
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "R2103FM.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("0042", stdout);   // the function activated is the one externalized R2103F: 21 * 2
        });
    }

    [Fact]   // GR11 b): the same, with an entry another runtime major compiled (REPO-7's entry).
    public void AGroupFunctionPrototype_IgnoresAnEntryAnotherRuntimeMajorCompiled()
    {
        WithDirectory("repo-fn-b7", dir =>
        {
            Assert.True(Compile(dir, "R2103F", FunctionLibrary("")).Success);
            MakeStale(Path.Combine(dir, "R2103F.dll"));
            var r = Compile(dir, "R2103FM", FunctionPrototypeCaller);
            Assert.True(r.Success, Codes(r));
            Assert.Empty(r.Diagnostics.Warnings());
        });
    }

    [Fact]   // GR11 c) is still asked when the group has no prototype: the same two entries are REPO-8 and REPO-7.
    public void AFunctionSpecifierTheGroupDoesNotAnswer_ReportsTheEntrysFault()
    {
        WithDirectory("repo-fn-c", dir =>
        {
            Assert.True(Compile(dir, "R2103F", FunctionLibrary(""), update: false).Success);
            var unsigned = Compile(dir, "R2103FM", FunctionSpecifierCaller);
            Assert.False(unsigned.Success);
            Assert.Contains("COBOL5968", Codes(unsigned), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(unsigned), StringComparison.Ordinal);
            Assert.True(Compile(dir, "R2103F", FunctionLibrary("")).Success);
            MakeStale(Path.Combine(dir, "R2103F.dll"));
            var stale = Compile(dir, "R2103FM", FunctionSpecifierCaller);
            Assert.False(stale.Success);
            Assert.Contains("COBOL5967", Codes(stale), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(stale), StringComparison.Ordinal);
        });
    }

    [Fact]   // D-R3 step 2: the one function the word names is the answer, and its entry's fault is its own finding (no REPO-1 beside it); a second one makes the word ambiguous, readable or not.
    public void AWordOneEntryHas_ReportsThatEntrysFault_AndAWordTwoHaveIsRefused()
    {
        WithDirectory("repo-fn-word", dir =>
        {
            string first = Path.Combine(dir, "first"), second = Path.Combine(dir, "second"), app = Path.Combine(dir, "app");
            Assert.True(Compile(first, "R2103G", FunctionLibrary(ShadowingClause)).Success);
            Assert.True(Compile(second, "R2103H", FunctionLibrary(" AS \"R2103H\"")).Success);
            MakeStale(Path.Combine(second, "R2103H.dll"));
            var several = Compile(app, "R2103FM", FunctionSpecifierCaller, repositories: [first, second]);
            Assert.False(several.Success);
            var refusal = Assert.Single(several.Diagnostics.Errors());   // both have the word R2103F, and no rule says which is meant
            Assert.Equal("COBOL1508", refusal.Code);
            Assert.Contains("FUNCTION R2103F AS \"R2103G\" or FUNCTION R2103F AS \"R2103H\"", refusal.Message, StringComparison.Ordinal);
            var answered = Compile(app, "R2103FM", FunctionSpecifierCaller, repositories: [first]);
            Assert.True(answered.Success, Codes(answered));
            MakeStale(Path.Combine(first, "R2103G.dll"));
            var refused = Compile(app, "R2103FM", FunctionSpecifierCaller, repositories: [first]);
            Assert.False(refused.Success);
            Assert.Contains("COBOL5967", Codes(refused), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(refused), StringComparison.Ordinal);
        });
    }

    [Fact]   // D-R3 step 3: a repository function carrying the word shadows the group's prototype and warns by the entry's index alone; that the entry cannot be read is no fault of a compilation that does not use it.
    public void AShadowingRepositoryFunction_Warns_AndItsEntrysFaultIsNotReported()
    {
        WithDirectory("repo-fn-shadow", dir =>
        {
            // R2103F AS "R2103G": the user-function-name R2103F, externalized R2103G (§2023:8.4.6.7). The group's prototype is
            // externalized R2103F, so GR11 b) selects it and the repository function shadows it by word.
            Assert.True(Compile(dir, "R2103G", FunctionLibrary(ShadowingClause)).Success);
            var warned = Compile(dir, "R2103FM", FunctionPrototypeCaller);
            Assert.True(warned.Success, Codes(warned));
            Assert.Contains(warned.Diagnostics.Warnings(), w => w.Code == "COBOL2969" && w.Message.Contains("R2103G", StringComparison.Ordinal));
            Assert.True(Compile(dir, "R2103G", FunctionLibrary(ShadowingClause), update: false).Success);
            var unsigned = Compile(dir, "R2103FM", FunctionPrototypeCaller);
            Assert.True(unsigned.Success, Codes(unsigned));
            Assert.Equal("COBOL2969", Assert.Single(unsigned.Diagnostics.Warnings()).Code);
            Assert.True(Compile(dir, "R2103G", FunctionLibrary(ShadowingClause)).Success);
            MakeStale(Path.Combine(dir, "R2103G.dll"));
            var stale = Compile(dir, "R2103FM", FunctionPrototypeCaller);
            Assert.True(stale.Success, Codes(stale));
            Assert.Equal("COBOL2969", Assert.Single(stale.Diagnostics.Warnings()).Code);
        });
    }

    [Fact]   // REPO-13 across the repository (D-R3 step 3): the externalized name wins, and the function only the word names is reported. The case pb2103_repo13_across_repository runs it.
    public void AFunctionExternalizedAsTheWord_AndAnotherNamedByIt_BothInTheRepository_IsRepo13()
    {
        WithDirectory("repo-13", dir =>
        {
            Assert.True(Compile(dir, "R2103G", FunctionLibrary(ShadowingClause)).Success);   // F AS "R2103G": the word R2103F, externalized R2103G
            Assert.True(Compile(dir, "R2103F", FunctionLibrary(" AS \"R2103F\"", "R2103X")).Success);   // X AS "R2103F": externalized R2103F
            var r = Compile(dir, "R2103FM", FunctionSpecifierCaller);
            Assert.True(r.Success, Codes(r));
            Assert.Contains(r.Diagnostics.Warnings(), w => w.Code == "COBOL2969" && w.Message.Contains("R2103G", StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "R2103FM.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("0042", stdout);   // the program activated, whichever function it was, ran: 21 * 2
        });
    }

    private static string ProgramLibrary(string word, string externalized) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {word} AS "{externalized}".
        PROCEDURE DIVISION.
            DISPLAY "RAN {externalized}"
            GOBACK.
        END PROGRAM {word}.
        """;

    private const string ProgramSpecifierCaller = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R8551M.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            PROGRAM R8551P.
        PROCEDURE DIVISION.
            CALL R8551P
            GOBACK.
        END PROGRAM R8551M.
        """;

    [Fact]   // D-R3 for a program of the repository: its word answers alone, an unreadable answer is its own finding, and a unit externalized as the word wins with COBOL2969.
    public void AProgramSpecifier_ReachesARepositoryProgramByItsWord_AfterTheExternalizedName()
    {
        WithDirectory("repo-pgm-word", dir =>
        {
            Assert.True(Compile(dir, "R8551Q", ProgramLibrary("R8551P", "R8551Q")).Success);
            var r = Compile(dir, "R8551M", ProgramSpecifierCaller);
            Assert.True(r.Success, Codes(r));
            Assert.Empty(r.Diagnostics.Warnings());
            var (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "R8551M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("RAN R8551Q", stdout);

            MakeStale(Path.Combine(dir, "R8551Q.dll"));
            var refused = Compile(dir, "R8551M", ProgramSpecifierCaller);
            Assert.False(refused.Success);
            Assert.Contains("COBOL5967", Codes(refused), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5962", Codes(refused), StringComparison.Ordinal);

            Assert.True(Compile(dir, "R8551Q", ProgramLibrary("R8551P", "R8551Q")).Success);
            Assert.True(Compile(dir, "R8551P", ProgramLibrary("R8551X", "R8551P")).Success);
            var warned = Compile(dir, "R8551M", ProgramSpecifierCaller);
            Assert.True(warned.Success, Codes(warned));
            Assert.Contains("R8551Q", Assert.Single(warned.Diagnostics.Warnings(), w => w.Code == "COBOL2969").Message, StringComparison.Ordinal);
            (exit, stdout, stderr) = CutRunner.RunExit(Path.Combine(dir, "R8551M.dll"), dir);
            Assert.True(exit == 0, stderr);
            Assert.Equal("RAN R8551P", stdout);
        });
    }

    private const string SplitDefinition = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103SD AS "R2103S".
        DATA DIVISION.
        LINKAGE SECTION.
        01 D-G.
           03 D-S.
              05 D-A PIC 9(2).
           03 D-B PIC X(2).
        PROCEDURE DIVISION USING D-G.
            GOBACK.
        END PROGRAM R2103SD.
        """;

    private static string SplitPrototypeCaller(string secondField) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103S IS PROTOTYPE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L-G.
           05 L-A PIC 9(2).
           05 L-B {secondField}.
        PROCEDURE DIVISION USING L-G.
        END PROGRAM R2103S.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103SM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            PROGRAM R2103S.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W-G.
           05 W-A PIC 9(2) VALUE 7.
           05 W-B PIC X(2) VALUE "XY".
        PROCEDURE DIVISION.
            CALL R2103S USING W-G
            GOBACK.
        END PROGRAM R2103SM.
        """;

    [Fact]   // §2023:13.7.3 SR2 over two groups: a prototype that groups and names its fields otherwise than the definition draws no REPO-9; one that lays them out otherwise does.
    public void APrototypeAndItsDefinitionInTwoUnits_AreComparedByLayout_NotByGroupingOrNames()
    {
        WithDirectory("repo-split", dir =>
        {
            Assert.True(Compile(dir, "R2103S", SplitDefinition).Success);
            var same = Compile(dir, "R2103SM", SplitPrototypeCaller("PIC X(2)"));
            Assert.True(same.Success, Codes(same));
            Assert.DoesNotContain("COBOL5969", Codes(same), StringComparison.Ordinal);
            var other = Compile(dir, "R2103SM", SplitPrototypeCaller("PIC X(3)"));
            Assert.Contains(other.Diagnostics.Warnings(), w => w.Code == "COBOL5969");   // the control: a layout that differs is reported
        });
    }

    private const string ProgramPrototypeOnly = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103P IS PROTOTYPE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC 9(4).
        PROCEDURE DIVISION USING N.
        END PROGRAM R2103P.
        """;

    private const string FunctionPrototypeOnly = """
        IDENTIFICATION DIVISION.
        FUNCTION-ID. R2103F IS PROTOTYPE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC 9(4).
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
        END FUNCTION R2103F.
        """;

    [Fact]   // §2023:10.6.3 GR1: compiling a program prototype ALONE generates the external-repository information a later compilation reads (GR10 c)).
    public void AProgramPrototypeCompiledAlone_PublishesItsSignature_AndACallerIsCheckedAgainstIt()
    {
        WithDirectory("repo-proto-alone", dir =>
        {
            Assert.True(Compile(dir, "R2103P", ProgramPrototypeOnly).Success);
            var refused = Compile(dir, "R2103C", Caller("X"));
            Assert.False(refused.Success);
            Assert.Contains("COBOL1688", Codes(refused), StringComparison.Ordinal);   // the formal is PIC 9(4); the argument PIC X(10)
            var bound = Compile(dir, "R2103C", Caller("A"));
            Assert.True(bound.Success, Codes(bound));
            Assert.True(bound.Inputs.ReadsRepository);
        });
    }

    /// <summary>§2002:8.13: "Whether the information is taken from a prototype or a definition, the information stored in the external
    /// repository about the signature of a program or a function is the same" (§2023:8.13 says the same). REPO-9 compares the signature an entry
    /// holds with the one the compilation would store, so a definition compiled over the entry of its prototype, and the prototype over the
    /// definition's, draw no COBOL5969; the control, a definition whose formal differs, does.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    public void APrototypeAndItsDefinition_StoreTheSameSignature(int edition)
    {
        (string Name, string Prototype, string Definition, string Changed)[] units =
        [
            ("R2103P", ProgramPrototypeOnly, Callee, CalleeChanged),
            ("R2103F", FunctionPrototypeOnly, FunctionDefinition("9(4)"), FunctionDefinition("X(4)")),
        ];
        foreach (var (name, prototype, definition, changed) in units)
            WithDirectory("repo-proto-same", dir =>
            {
                CompilerDriver.Result Build(string source)
                {
                    var r = Compile(dir, name, source, edition: edition);
                    Assert.True(r.Success, Codes(r));
                    return r;
                }
                Build(prototype);
                Assert.DoesNotContain("COBOL5969", Codes(Build(definition)), StringComparison.Ordinal);   // the definition against the prototype's entry
                Assert.DoesNotContain("COBOL5969", Codes(Build(prototype)), StringComparison.Ordinal);    // the prototype against the definition's
                Assert.Contains("COBOL5969", Codes(Build(changed)), StringComparison.Ordinal);            // the control: a signature that differs is flagged
            });
    }

    private static string FunctionDefinition(string formal) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. R2103F.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC {formal}.
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
            MOVE 1 TO R
            GOBACK.
        END FUNCTION R2103F.
        """;

    [Fact]   // §2023:10.6.3 GR1, the function prototype's half: the entry it publishes answers a later FUNCTION specifier (GR11 c)) — and with update off it does not.
    public void AFunctionPrototypeCompiledAlone_PublishesItsSignature_UnlessUpdateIsOff()
    {
        WithDirectory("repo-fn-proto-alone", dir =>
        {
            Assert.True(Compile(dir, "R2103F", FunctionPrototypeOnly).Success);
            var bound = Compile(dir, "R2103FM", FunctionSpecifierCaller);
            Assert.True(bound.Success, Codes(bound));
            Assert.True(bound.Inputs.ReadsRepository);
            Assert.True(Compile(dir, "R2103F", FunctionPrototypeOnly, update: false).Success);
            var silent = Compile(dir, "R2103FM", FunctionSpecifierCaller);
            Assert.False(silent.Success);   // built without signatures: the entry is found, and cannot answer (REPO-8)
            Assert.Contains("COBOL5968", Codes(silent), StringComparison.Ordinal);
        });
    }

    // REPO-4 and REPO-5 (ISO §2023:8.13: the information in the external repository is what the compilation reads; DESIGN-external-repository
    // §14, §2023:15.3 "nothing an entry holds is trusted"): a compiled library with ONE record damaged in a way the reader or the codec
    // detects. Each case asserts the code, and that no REPO-1 (COBOL5962) follows it: the entry was found, it is the entry that cannot answer.

    private const string RedefiningLibrary = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103R.
        DATA DIVISION.
        LINKAGE SECTION.
        01 G.
           05 RDFBASEA PIC X.
           05 RDFOVERA REDEFINES RDFBASEA PIC X.
        PROCEDURE DIVISION USING G.
            GOBACK.
        END PROGRAM R2103R.
        """;

    private const string RedefiningCaller = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R2103RC.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            PROGRAM R2103R.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 G.
           05 A PIC X.
        PROCEDURE DIVISION.
            CALL R2103R USING G
            GOBACK.
        END PROGRAM R2103RC.
        """;

    [Fact]   // REPO-4, the reader's half: an elementary entry of a formal states no SignKind (RepositoryReader.Read -> Malformed).
    public void AnEntryWhoseRecordIsMalformed_IsRepo4()
    {
        WithDirectory("repo-4-record", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee).Success);
            RenameNamedArgument(Path.Combine(dir, "R2103P.dll"), "SignKind");
            var r = Compile(dir, "R2103C", Caller("A"));
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5965" && e.Message.Contains("R2103P.dll", StringComparison.Ordinal)
                && e.Message.Contains("SignKind", StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
        });
    }

    [Fact]   // REPO-4, the index's half: a row of the units index with one field (RepositoryIndex.TryDecodeUnit refuses it).
    public void AnEntryWhoseIndexIsMalformed_IsRepo4()
    {
        WithDirectory("repo-4-index", dir =>
        {
            Assert.True(Compile(dir, "R2103P", Callee).Success);
            BreakIndexRow(Path.Combine(dir, "R2103P.dll"), "R2103P");
            var r = Compile(dir, "R2103C", Caller("A"));
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5965" && e.Message.Contains("R2103P.dll", StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
        });
    }

    [Fact]   // REPO-5: the reader accepts the record and the codec cannot rebuild it (a REDEFINES naming no preceding sibling).
    public void AnEntryWhoseDescriptionTheCodecCannotRebuild_IsRepo5()
    {
        WithDirectory("repo-5", dir =>
        {
            Assert.True(Compile(dir, "R2103R", RedefiningLibrary).Success);
            var intact = Compile(dir, "R2103RC", RedefiningCaller);
            Assert.True(intact.Success, Codes(intact));   // the undamaged entry is readable, so the damage is the only difference
            RedirectRedefinition(Path.Combine(dir, "R2103R.dll"), "RDFBASEA", "RDFBASEB");
            var r = Compile(dir, "R2103RC", RedefiningCaller);
            Assert.False(r.Success);
            Assert.Contains(r.Diagnostics.Errors(), e => e.Code == "COBOL5966" && e.Message.Contains("RDFBASEB", StringComparison.Ordinal));
            Assert.DoesNotContain("COBOL5962", Codes(r), StringComparison.Ordinal);
            Assert.DoesNotContain("COBOL5965", Codes(r), StringComparison.Ordinal);   // not the reader's finding
        });
    }
}
