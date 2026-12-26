// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using Xunit;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE NAME, ONE DEFINITION — AND THE COMPLEMENT, WHICH IS WHERE THE DAMAGE FROM OVER-CHECKING WOULD BE.
///
/// </summary>
/// <remarks>
/// <para>
/// ISO §2023:8.3.2.2 states the group-wide rule twice over one population — "Within a run unit, all instances of a
/// given name that is externalized to the operating environment shall identify the same kind of entity or item.
/// Except for method-names and property-names, when two or more source elements identify something with the same
/// externalized name, they refer to the same instance" — and §2023:8.4.6.3 states the contained-scope rule once: "The
/// names assigned to programs that are contained directly or indirectly within the same outermost program shall
/// be unique within that outermost program."  NEITHER was enforced for programs. Measured on the tree this test
/// landed against: two outermost <c>PROGRAM-ID. P3DND.</c> definitions ran the SECOND, the same pair under one
/// <c>AS</c> literal ran the FIRST, two same-named contained programs ran the first, and a program and a function
/// under one name both registered and both ran.
/// </para>
/// <para>
/// The ACCEPT half is not decoration. Each of its three shapes is legal source that a coarser check — "no two
/// program-names alike in a compilation group" — would reject: §2023:8.4.6.3's scope is ONE outermost program, a
/// containee's name is not externalized at all, and what §2023:8.3.2.2 makes unique is the EXTERNALIZED name, which
/// the AS phrase decouples from the declared word. A rule that only ever gets tested on its refusals cannot tell
/// anyone it has grown too wide.
/// </para>
/// <para>
/// PROVEN TO FAIL before being trusted: deleting either loop of
/// <c>CompilationGroupRules.CheckDefinitionNameUniqueness</c> turns its own REJECT cases red, and widening loop (2) from
/// the outermost program's subtree to the whole group turns <c>TwoContainersMayEachContainOneName</c> red.
/// </para>
/// </remarks>
public sealed class DefinitionNameUniquenessTests : WiseOwlCobolTestBase
{
    private string CompileOnly(string source, int dialectLevel = 2002)
    {
        var result = Compile(source, EditionInfo.Of(dialectLevel));
        return result.Success ? "" : string.Join("\n", result.Diagnostics.Errors());
    }

    private CompilerDriver.Result Compile(string source, EditionInfo edition)
    {
        string srcPath = Path.Combine(TempDir, "dnu.cob");
        File.WriteAllText(srcPath, source);
        return CompilerDriver.Compile(new CompilerDriver.Options(
            srcPath, edition, Path.Combine(TempDir, "dnu.dll"), CheckOnly: true, SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
    }

    // ── REJECT ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>§2023:8.3.2.2, the SAME-KIND sentence: two outermost program definitions under one externalized
    /// name. Both spellings — the declared word (no AS phrase maps it to itself) and two AS literals that
    /// coincide — are ONE fault, because the rule is about the externalized name in both cases.</summary>
    [Theory]
    [InlineData("PROGRAM-ID. DNUA.", "PROGRAM-ID. DNUA.")]
    [InlineData("PROGRAM-ID. DNUA AS \"DNUX\".", "PROGRAM-ID. DNUB AS \"DNUX\".")]
    [InlineData("PROGRAM-ID. DNUX.", "PROGRAM-ID. DNUB AS \"DNUX\".")]
    public void TwoOutermostProgramsMayNotShareAnExternalizedName(string first, string second)
    {
        string errors = CompileOnly($"""
                   IDENTIFICATION DIVISION.
                   {first}
                   PROCEDURE DIVISION.
                   P1. GOBACK.
                   IDENTIFICATION DIVISION.
                   {second}
                   PROCEDURE DIVISION.
                   P2. GOBACK.

                   """);
        Assert.Contains("COBOL2213", errors);
    }

    /// <summary>§2023:8.3.2.2, the CROSS-KIND sentence: a program definition and a function definition are not the
    /// same kind of entity, and its list item 1 puts both in the externalized population.</summary>
    [Fact]
    public void AProgramAndAFunctionMayNotShareAnExternalizedName()
    {
        string errors = CompileOnly("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUSAME.
                   PROCEDURE DIVISION.
                   P1. GOBACK.
                   END PROGRAM DNUSAME.
                   IDENTIFICATION DIVISION.
                   FUNCTION-ID. DNUSAME.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 R PIC 9(4).
                   PROCEDURE DIVISION RETURNING R.
                   F1. MOVE 1 TO R. GOBACK.
                   END FUNCTION DNUSAME.

                   """);
        Assert.Contains("COBOL2213", errors);
    }

    /// <summary>§2023:8.4.6.3: two programs contained within ONE outermost program. A DIFFERENT code from the
    /// group-wide one, because a containee's name is not externalized and its scope is its container.</summary>
    [Fact]
    public void TwoProgramsInOneContainerMayNotShareAName()
    {
        string errors = CompileOnly("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUCTM.
                   PROCEDURE DIVISION.
                   M1. GOBACK.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUCTD.
                   PROCEDURE DIVISION.
                   C1. GOBACK.
                   END PROGRAM DNUCTD.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUCTD.
                   PROCEDURE DIVISION.
                   C2. GOBACK.
                   END PROGRAM DNUCTD.
                   END PROGRAM DNUCTM.

                   """);
        Assert.Contains("COBOL2214", errors);
    }

    /// <summary>The SIBLING SWEEP arm: §2023:8.3.2.2's list item 1 puts object-class-names in the SAME externalized
    /// population as program-names, so a CLASS-ID and an outermost PROGRAM-ID under one name are two kinds under
    /// one name. Each namespace polices itself — class-vs-class by COBOL0820 under
    /// §2023:8.4.6.4, function-vs-function and program-vs-program by nothing — and nothing ever compared
    /// a definition of one kind against a definition of another.</summary>
    [Fact]
    public void AClassAndAProgramMayNotShareAnExternalizedName()
    {
        string errors = CompileOnly("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUBOTH.
                   PROCEDURE DIVISION.
                   P1. GOBACK.
                   END PROGRAM DNUBOTH.
                   IDENTIFICATION DIVISION.
                   CLASS-ID. DNUBOTH.
                   END CLASS DNUBOTH.

                   """);
        Assert.Contains("COBOL2213", errors);
    }

    /// <summary>§2023:8.4.6.4 owns class-name and interface-name uniqueness and the OO class table enforces it on the
    /// declared WORD (COBOL0820, for classes and interfaces alike). The group-wide externalized check must not RESTATE that
    /// sentence — one fault, one diagnostic — so a duplicate CLASS-ID draws 0820 and NOT 2213.</summary>
    [Fact]
    public void ADuplicateClassNameStaysTheOoTablesDiagnostic()
    {
        string errors = CompileOnly("""
                   IDENTIFICATION DIVISION.
                   CLASS-ID. DNUCLS.
                   END CLASS DNUCLS.
                   IDENTIFICATION DIVISION.
                   CLASS-ID. DNUCLS.
                   END CLASS DNUCLS.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUCLSM.
                   PROCEDURE DIVISION.
                   M1. GOBACK.
                   END PROGRAM DNUCLSM.

                   """);
        Assert.Contains("COBOL0820", errors);
        Assert.DoesNotContain("COBOL2213", errors);
    }

    /// <summary>One class DNUK with one member, beside the source units <paramref name="others"/>.</summary>
    private static string ClassWith(string member, string others, string objectData = "") => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. DNUK INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        {objectData}
        PROCEDURE DIVISION.
        {member}
        END OBJECT.
        END CLASS DNUK.
        {others}

        """;

    private static string Method(string word, string phrase = "") => $"METHOD-ID. {word}{phrase}.\nPROCEDURE DIVISION.\nM1. GOBACK.\nEND METHOD {word}.";

    private static string Program(string id) => $"IDENTIFICATION DIVISION.\nPROGRAM-ID. {id}.\nPROCEDURE DIVISION.\nP1. GOBACK.\nEND PROGRAM {id}.";

    /// <summary>§2023:8.3.2.2, the CROSS-KIND sentence for the two member names, which the exception of the next sentence does not
    /// touch: a method-name or a property-name equal to the externalized name of another kind is refused, each named to the user
    /// once, at every edition with classes.</summary>
    [Theory]
    [InlineData(2002, "§2002:8.3.1.1.1")]
    [InlineData(2014, "§2014:8.3.1.1.1")]
    [InlineData(2023, "§2023:8.3.2.2")]
    public void AMethodNamedLikeAProgramIsRefusedByTheRuleOfItsEdition(int year, string rule)
    {
        string errors = CompileOnly(ClassWith(Method("DNUX"), Program("DNUX")), year);
        Assert.Contains("METHOD-ID 'DNUX' of class 'DNUK' and PROGRAM-ID 'DNUX' both externalize the name 'DNUX'", errors);
        Assert.Contains("a method and a program are not the same kind of entity or item (" + rule, errors);
        Assert.Single(errors.Split('\n'), l => l.Contains("COBOL2213", StringComparison.Ordinal));
    }

    [Theory]
    [InlineData("the class itself", "DNUK", "", "")]
    [InlineData("the literal of an AS phrase", "DNUW", " AS \"dnux\"", "DNUX")]
    public void AMethodOfAnotherExternalizedNameIsRefused(string why, string word, string phrase, string program)
        => Assert.True(CompileOnly(ClassWith(Method(word, phrase), program.Length == 0 ? "" : Program(program))).Contains("COBOL2213", StringComparison.Ordinal), why);

    /// <summary>The word of a method with an AS phrase is not externalized (§2023:11.7.4 GR1b), nor is the name of a contained program, so
    /// neither is an instance of the other's name.</summary>
    [Fact]
    public void AMethodWhoseLiteralDiffersMayShareItsWordWithAProgram()
        => Assert.Equal("", CompileOnly(ClassWith(Method("DNUX", " AS \"DNUX-RUN\""), Program("DNUX"))));

    [Fact]
    public void APropertyClauseNamedLikeAProgramIsRefused()
        => Assert.Contains("property 'DNUX' of class 'DNUK' and PROGRAM-ID 'DNUX'", CompileOnly(ClassWith("", Program("DNUX"),
            "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 DNUX PIC X PROPERTY.")));

    /// <summary>One EXTERNAL record that is a property is one item, not two.</summary>
    [Fact]
    public void AnExternalRecordThatIsAPropertyIsOneItem()
        => Assert.Equal("", CompileOnly(ClassWith("", "", "DATA DIVISION.\nWORKING-STORAGE SECTION.\n01 DNUX PIC X EXTERNAL PROPERTY.")));

    /// <summary>The methods of the standard class BASE are no words of the program, so a program may be named NEW or FACTORYOBJECT
    /// (docs/conformance/3/D-EXTERNALIZED-KINDS.md).</summary>
    [Theory]
    [InlineData("NEW")]
    [InlineData("FACTORYOBJECT")]
    public void AProgramMayBeNamedLikeAMethodOfTheStandardClass(string program)
        => Assert.Equal("", CompileOnly(ClassWith(Method("DNUM"), Program(program))));

    /// <summary><c>--permissive</c> accepts the pair with a warning when a method or a property takes part, and no other pair.</summary>
    [Fact]
    public void UnderPermissive_AMethodNamedLikeAProgramIsAWarning()
    {
        var member = Compile(ClassWith(Method("DNUX"), Program("DNUX")), EditionInfo.Of(2023) with { Permissive = true });
        Assert.True(member.Success, string.Join("\n", member.Diagnostics.Errors()));
        Assert.Contains(member.Diagnostics.Warnings(), w => w.Code == "COBOL2213");
        Assert.False(Compile(ClassWith(Method("DNUM"), Program("DNUK")), EditionInfo.Of(2023) with { Permissive = true }).Success);
    }

    // ── ACCEPT (the complement — legal source a wider check would refuse) ──────────────────────────────────

    /// <summary>§2023:8.4.6.3's scope is ONE outermost program: two different containers may each contain a program
    /// of the same name, and rule 1 of the same clause is what keeps the two references apart.</summary>
    [Fact]
    public void TwoContainersMayEachContainOneName()
    {
        var (ok, stdout, detail) = CompileAndRun("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPM.
                   PROCEDURE DIVISION.
                   M1. CALL "DNUPA" CALL "DNUPB" STOP RUN.
                   END PROGRAM DNUPM.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPA.
                   PROCEDURE DIVISION.
                   A1. CALL "DNUIN" AS NESTED GOBACK.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUIN.
                   PROCEDURE DIVISION.
                   A2. DISPLAY "A-INNER" GOBACK.
                   END PROGRAM DNUIN.
                   END PROGRAM DNUPA.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPB.
                   PROCEDURE DIVISION.
                   B1. CALL "DNUIN" AS NESTED GOBACK.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUIN.
                   PROCEDURE DIVISION.
                   B2. DISPLAY "B-INNER" GOBACK.
                   END PROGRAM DNUIN.
                   END PROGRAM DNUPB.

                   """, dialectLevel: 2002);
        Assert.True(ok, detail);
        Assert.Equal("A-INNER\r\nB-INNER", stdout);
    }

    /// <summary>§2023:8.3.2.2 makes the EXTERNALIZED name unique, and the AS phrase decouples it from the declared
    /// word — so two outermost programs may share the word while externalizing different names, and both stay
    /// callable by their own literal.</summary>
    [Fact]
    public void TwoOutermostProgramsMayShareAWordUnderDifferentAsLiterals()
    {
        var (ok, stdout, detail) = CompileAndRun("""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUWM.
                   PROCEDURE DIVISION.
                   M1. CALL "DNUX1" CALL "DNUX2" STOP RUN.
                   END PROGRAM DNUWM.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPW AS "DNUX1".
                   PROCEDURE DIVISION.
                   W1. DISPLAY "W-ONE" GOBACK.
                   END PROGRAM DNUPW.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPW AS "DNUX2".
                   PROCEDURE DIVISION.
                   W2. DISPLAY "W-TWO" GOBACK.
                   END PROGRAM DNUPW.

                   """, dialectLevel: 2002);
        Assert.True(ok, detail);
        Assert.Equal("W-ONE\r\nW-TWO", stdout);
    }

    /// <summary>The clash stands at the word that names the later definition, for every kind: a CLASS-ID's, and an expansion's in the
    /// REPOSITORY entry that makes it, never the parameterized definition's IDENTIFICATION DIVISION (kb/Work PB7958).</summary>
    [Fact]
    public void AClassNameClashIsReportedAtTheWordThatNamesTheClass()
    {
        string errors = CompileOnly("""
            IDENTIFICATION DIVISION.
            CLASS-ID. DNUA AS "DNUX".
            END CLASS DNUA.
            IDENTIFICATION DIVISION.
            CLASS-ID. DNUB AS "DNUX".
            END CLASS DNUB.
            IDENTIFICATION DIVISION.
            CLASS-ID. DNUBOX USING T.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS T.
            END CLASS DNUBOX.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. DNUMAIN.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            REPOSITORY.
                CLASS DNUA AS "DNUX"
                CLASS DNUBOX
                CLASS DNUC AS "DNUX" EXPANDS DNUBOX USING DNUA.
            PROCEDURE DIVISION.
            M1. GOBACK.
            END PROGRAM DNUMAIN.
            """);
        string[] clashes = [.. errors.Split('\n').Where(e => e.Contains("COBOL2213", StringComparison.Ordinal))];
        Assert.Equal(2, clashes.Length);
        Assert.Contains("(5,11)", clashes[0], StringComparison.Ordinal);
        Assert.Contains("(21,11)", clashes[1], StringComparison.Ordinal);
    }

    /// <summary>A PROTOTYPE beside its same-name definition is the INTENDED shape, not a duplicate: §2023:10.6.2
    /// SR3 legislates FOR it: "If a compilation group contains both a function definition and a function
    /// prototype definition with the same externalized name, the signatures of these two compilation units
    /// shall be the same."</summary>
    [Fact]
    public void AFunctionPrototypeMayAccompanyItsDefinition()
    {
        var (ok, stdout, detail) = CompileAndRun("""
                   IDENTIFICATION DIVISION.
                   FUNCTION-ID. DNUPROTO IS PROTOTYPE.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 R PIC 9(4).
                   PROCEDURE DIVISION RETURNING R.
                   END FUNCTION DNUPROTO.
                   IDENTIFICATION DIVISION.
                   FUNCTION-ID. DNUPROTO.
                   DATA DIVISION.
                   LINKAGE SECTION.
                   01 R PIC 9(4).
                   PROCEDURE DIVISION RETURNING R.
                   F1. MOVE 42 TO R. GOBACK.
                   END FUNCTION DNUPROTO.
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. DNUPROTOM.
                   ENVIRONMENT DIVISION.
                   CONFIGURATION SECTION.
                   REPOSITORY.
                       FUNCTION DNUPROTO.
                   PROCEDURE DIVISION.
                   M1. DISPLAY "F=" FUNCTION DNUPROTO GOBACK.
                   END PROGRAM DNUPROTOM.

                   """, dialectLevel: 2002);
        Assert.True(ok, detail);
        Assert.Equal("F=0042", stdout);
    }
}
