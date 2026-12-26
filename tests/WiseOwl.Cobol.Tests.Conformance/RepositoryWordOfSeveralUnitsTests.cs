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
/// ⛔ DETERMINATION D-R3 WHERE A SPECIFIER'S WORD IS SEVERAL UNITS' (<c>docs/conformance/3/D-R3.md</c>), for every kind of specifier and over the
/// compilation group and the external repository together. ISO §2023:12.3.8.3 SR14, SR10, SR6 and SR9 (the same rules of
/// §2014:12.3.7.2 and §2002:12.2.7.2) let the word name a program, a function, a class or an interface, and no rule says which of several
/// is meant: the specifier is refused (COBOL1508) and names every one, where its externalized name is none's. A prototype and the definition
/// of one externalized name are one unit (§2023:10.6.2 SR2, SR3), and so are two entries of one externalized name (§2023:8.3.2.2). A class and
/// a parameterized class are asked together: a word that names a parameterized one is no class outside the REPOSITORY paragraph
/// (§2023:12.3.8.4 GR1, GR7), and one that names a plain class has nothing to expand (GR5, GR8). The running half is the suite's
/// <c>dr3_units_of_one_word_by_literal</c>, <c>dr3_plain_and_parameterized_of_one_word</c> and
/// <c>dr3_class_externalized_name_in_repository_first</c>.
/// </summary>
public sealed class RepositoryWordOfSeveralUnitsTests
{
    private static string Unit(string kind, string externalized, bool prototype = false) => $"""
        IDENTIFICATION DIVISION.
        {kind}-ID. WSUP AS "{externalized}"{(prototype ? " IS PROTOTYPE" : "")}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 R PIC X(3).
        PROCEDURE DIVISION {(kind == "FUNCTION" ? "RETURNING" : "USING")} R.
        {(prototype ? "" : "    MOVE \"ABC\" TO R\n    GOBACK.\n")}END {kind} WSUP.

        """;

    private static string Class(string word, string? externalized, bool parameterized = false) => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. {word}{(externalized is null ? "" : $" AS \"{externalized}\"")} INHERITS FROM BASE{(parameterized ? " USING F" : "")}.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE{(parameterized ? " CLASS F" : "")}.
        IDENTIFICATION DIVISION.
        FACTORY.
        PROCEDURE DIVISION.
        METHOD-ID. SAY.
        PROCEDURE DIVISION.
            DISPLAY "{externalized ?? word}".
        END METHOD SAY.
        END FACTORY.
        END CLASS {word}.

        """;

    private static string Interface(string word, string externalized, bool parameterized = false) => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. {word} AS "{externalized}"{(parameterized ? " USING F" : "")}.
        {(parameterized ? "ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    CLASS F.\n" : "")}PROCEDURE DIVISION.
        METHOD-ID. SAY.
        PROCEDURE DIVISION.
        END METHOD SAY.
        END INTERFACE {word}.

        """;

    /// <summary>A class or an interface named WSUP.</summary>
    private static string Definition(string kind, string word, string externalized, bool parameterized) =>
        kind == "CLASS" ? Class(word, externalized, parameterized) : Interface(word, externalized, parameterized);

    private static string Client(string specifiers, string use, string? reference = null) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. WSUM.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            {specifiers}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC X(3).
        {(reference is null ? "" : $"01 O USAGE OBJECT REFERENCE {reference}.\n")}PROCEDURE DIVISION.
        MAIN-P.
            {use}
            STOP RUN.
        END PROGRAM WSUM.

        """;

    private static string Use(string kind) => kind == "PROGRAM" ? "CALL WSUP USING A" : "MOVE FUNCTION WSUP TO A";

    /// <summary>Compile each library into a directory of its own, then the group against them all, and answer the group's result.</summary>
    private static CompilerDriver.Result Compile(int edition, string group, params string[] libraries)
    {
        string dir = ScratchDirectory.Create("wsu");
        try
        {
            var repositories = new List<string>();
            for (int i = 0; i < libraries.Length; i++)
            {
                repositories.Add(Path.Combine(dir, $"rep{i}"));
                var library = CompileOne(repositories[i], $"WSUL{i}", libraries[i], null);
                Assert.True(library.Success, string.Join("\n", library.Diagnostics.Errors()));
            }
            return CompileOne(Path.Combine(dir, "client"), "WSUM", group, repositories);
        }
        finally { ScratchDirectory.Remove(dir); }

        CompilerDriver.Result CompileOne(string into, string name, string source, IReadOnlyList<string>? from)
        {
            Directory.CreateDirectory(into);
            string src = CompiledProgramCache.StageSource(Path.Combine(into, name + ".cob"), source);
            return CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(into, name + ".dll"),
                SourceFormat: InitialReferenceFormat.Free, RepositoryPaths: from));
        }
    }

    /// <summary>The specifier rule of <paramref name="kind"/> in the edition's own clause.</summary>
    private static string Rule(string kind, int edition) =>
        (edition switch { 2002 => "§2002:12.2.7.2", 2014 => "§2014:12.3.7.2", _ => "§2023:12.3.8.3" })
        + (kind switch { "PROGRAM" => " SR14", "FUNCTION" => " SR10", "CLASS" => " SR6", _ => " SR9" });

    /// <summary>The refusal is COBOL1508 at the specifier, once and alone, naming both units and the specifier that selects each.</summary>
    private static void AssertSeveral(CompilerDriver.Result result, string kind, int edition)
    {
        Assert.False(result.Success);
        var refusal = Assert.Single(result.Diagnostics.Errors());
        Assert.Equal("COBOL1508", refusal.Code);
        Assert.Contains($"REPOSITORY {kind} WSUP does not say which", refusal.Message, StringComparison.Ordinal);
        Assert.Contains($"{kind} WSUP AS \"WSUA\"", refusal.Message, StringComparison.Ordinal);
        Assert.Contains($"{kind} WSUP AS \"WSUB\"", refusal.Message, StringComparison.Ordinal);
        Assert.Contains(Rule(kind, edition), refusal.ToString(), StringComparison.Ordinal);
    }

    /// <summary>Each row's arguments at every edition that has the REPOSITORY paragraph.</summary>
    private static IEnumerable<object[]> AtEachEdition(params object[][] rows) =>
        rows.SelectMany(row => new[] { 2002, 2014, 2023 }.Select(edition => (object[])[.. row, edition]));

    public static IEnumerable<object[]> PairsOfTheGroup() => AtEachEdition(
        ["PROGRAM", false, false], ["PROGRAM", true, true], ["PROGRAM", true, false],
        ["FUNCTION", false, false], ["FUNCTION", true, true], ["FUNCTION", true, false]);

    [Theory]   // two definitions; two prototypes; a prototype and a definition of another externalized name
    [MemberData(nameof(PairsOfTheGroup))]
    public void AWordTwoUnitsOfTheGroupHave_IsRefused(string kind, bool firstIsPrototype, bool secondIsPrototype, int edition) =>
        AssertSeveral(Compile(edition, Unit(kind, "WSUA", firstIsPrototype) + Unit(kind, "WSUB", secondIsPrototype) + Client($"{kind} WSUP", Use(kind))),
            kind, edition);

    public static IEnumerable<object[]> ActivatedKinds() => AtEachEdition(["PROGRAM"], ["FUNCTION"]);

    [Theory]   // a prototype and the definition of its externalized name are one unit, and the literal picks one of several
    [MemberData(nameof(ActivatedKinds))]
    public void OneExternalizedName_IsOneUnit_AndALiteralPicksOneOfSeveral(string kind, int edition)
    {
        var pair = Compile(edition, Unit(kind, "WSUA", prototype: true) + Unit(kind, "WSUA") + Client($"{kind} WSUP", Use(kind)));
        Assert.True(pair.Success, string.Join("\n", pair.Diagnostics.Errors()));
        var picked = Compile(edition, Unit(kind, "WSUA") + Unit(kind, "WSUB") + Client($"{kind} WSUP AS \"WSUB\"", Use(kind)));
        Assert.True(picked.Success, string.Join("\n", picked.Diagnostics.Errors()));
        Assert.DoesNotContain(picked.Diagnostics.Warnings().Concat(pair.Diagnostics.Warnings()), w => w.Code == "COBOL2969");
    }

    [Theory]   // two prototypes of one externalized name are one program's or function's (§2023:8.3.2.2), which has one signature
    [MemberData(nameof(ActivatedKinds))]
    public void TwoPrototypesOfOneUnit_HaveOneSignature(string kind, int edition)
    {
        string first = Unit(kind, "WSUA", prototype: true), second = first.Replace("X(3)", "X(5)", StringComparison.Ordinal);
        string client = Client($"{kind} WSUP", Use(kind));
        var same = Compile(edition, first + first + client);
        Assert.True(same.Success, string.Join("\n", same.Diagnostics.Errors()));
        Assert.Equal("COBOL1513", Assert.Single(Compile(edition, first + second + client).Diagnostics.Errors()).Code);
    }

    public static IEnumerable<object[]> ActivatedKindsAcross() => AtEachEdition(["PROGRAM", false], ["PROGRAM", true], ["FUNCTION", false], ["FUNCTION", true]);

    [Theory]   // two libraries, or the group and a library
    [MemberData(nameof(ActivatedKindsAcross))]
    public void AWordAUnitOfTheRepositoryHasToo_IsRefused(string kind, bool oneInTheGroup, int edition)
    {
        string client = Client($"{kind} WSUP", Use(kind));
        AssertSeveral(oneInTheGroup ? Compile(edition, Unit(kind, "WSUA") + client, Unit(kind, "WSUB"))
            : Compile(edition, client, Unit(kind, "WSUA"), Unit(kind, "WSUB")), kind, edition);
    }

    public static IEnumerable<object[]> TypeKindsAcross() => AtEachEdition(
        ["CLASS", false, false], ["CLASS", false, true], ["CLASS", true, false], ["CLASS", true, true],
        ["INTERFACE", false, false], ["INTERFACE", false, true], ["INTERFACE", true, false], ["INTERFACE", true, true]);

    [Theory]   // the class and interface twins, a parameterized definition counted with the others
    [MemberData(nameof(TypeKindsAcross))]
    public void AWordTwoClassesHave_IsRefused(string kind, bool oneInTheGroup, bool secondIsParameterized, int edition)
    {
        string first = Definition(kind, "WSUP", "WSUA", parameterized: false), second = Definition(kind, "WSUP", "WSUB", secondIsParameterized);
        string client = Client($"{kind} WSUP", "CONTINUE");
        AssertSeveral(oneInTheGroup ? Compile(edition, first + client, second) : Compile(edition, client, first, second), kind, edition);
    }

    public static IEnumerable<object[]> TypeKinds() => AtEachEdition(["CLASS"], ["INTERFACE"]);

    [Theory]   // the EXPANDS phrase takes the answer of its own target's specifier, a refusal included
    [MemberData(nameof(TypeKinds))]
    public void AnExpandsTargetSeveralUnitsAre_IsRefusedAtItsOwnSpecifier(string kind, int edition) =>
        AssertSeveral(Compile(edition, Class("WSUC", null) + Client($"CLASS WSUC {kind} WSUP {kind} WSUU EXPANDS WSUP USING WSUC", "CONTINUE"),
            Definition(kind, "WSUP", "WSUA", parameterized: false), Definition(kind, "WSUP", "WSUB", parameterized: true)), kind, edition);

    [Theory]   // the word names the parameterized definition externalized so: a reference outside the REPOSITORY paragraph is GR1's (GR7's) refusal
    [MemberData(nameof(TypeKindsAcross))]
    public void AReferenceToTheParameterizedOneOfTwo_IsRefused(string kind, bool plainInRepository, bool parameterizedInRepository, int edition)
    {
        bool isClass = kind == "CLASS";
        string plain = Definition(kind, "WSUP", "WSUX", parameterized: false), parameterized = Definition(kind, "WSUE", "WSUP", parameterized: true);
        string client = Class("WSUC", null) + Client($"CLASS WSUC {kind} WSUP {kind} WSUU EXPANDS WSUP USING WSUC",
            isClass ? "INVOKE WSUP \"SAY\"" : "CONTINUE", isClass ? null : "WSUP");
        var libraries = new List<string>();
        if (plainInRepository) libraries.Add(plain);
        if (parameterizedInRepository) libraries.Add(parameterized);
        var result = Compile(edition, (plainInRepository ? "" : plain) + (parameterizedInRepository ? "" : parameterized) + client, [.. libraries]);
        var refusal = Assert.Single(result.Diagnostics.Errors());
        Assert.Contains(isClass ? "COBOL0823" : "COBOL0813", refusal.ToString(), StringComparison.Ordinal);
        Assert.Contains("'WSUP' is a parameterized class or interface", refusal.Message, StringComparison.Ordinal);
        Assert.Contains("WSUX", Assert.Single(result.Diagnostics.Warnings(), w => w.Code == "COBOL2969").Message, StringComparison.Ordinal);
    }

    public static IEnumerable<object[]> TypeKindsAndPlace() => AtEachEdition(["CLASS", false], ["CLASS", true], ["INTERFACE", false], ["INTERFACE", true]);

    [Theory]   // the word names the plain definition externalized so: there is no formal parameter to replace (GR5, GR8)
    [MemberData(nameof(TypeKindsAndPlace))]
    public void AnExpansionOfThePlainOneOfTwo_IsRefused(string kind, bool plainInRepository, int edition)
    {
        string plain = Definition(kind, "WSUE", "WSUP", parameterized: false), parameterized = Definition(kind, "WSUP", "WSUX", parameterized: true);
        string client = Class("WSUC", null) + Client($"CLASS WSUC {kind} WSUP {kind} WSUU EXPANDS WSUP USING WSUC", "CONTINUE");
        var result = plainInRepository ? Compile(edition, parameterized + client, plain) : Compile(edition, plain + parameterized + client);
        var refusal = Assert.Single(result.Diagnostics.Errors());
        Assert.Equal("COBOL2240", refusal.Code);
        Assert.Contains("it has no USING clause", refusal.Message, StringComparison.Ordinal);
        Assert.Contains("WSUX", Assert.Single(result.Diagnostics.Warnings(), w => w.Code == "COBOL2969").Message, StringComparison.Ordinal);
    }

    /// <summary>A class externalized as the zero-length name: §2023:11.3.3 SR1 (§2014:11.3.2 SR1) does not refuse a zero-length literal, as the
    /// paragraph of every other kind does. COBOL-2002 has no zero-length literal (§2002:8.3.1.2.1.2 SR1), and there, as in every edition, a
    /// literal of spaces forms the zero-length name (DOC-A.1-68).</summary>
    public static IEnumerable<object[]> ZeroLengthLiterals() =>
        from row in new (string Literal, int Edition)[] { ("", 2014), ("", 2023), ("  ", 2002), ("  ", 2014), ("  ", 2023) }
        from inRepository in new[] { false, true }
        select new object[] { row.Literal, inRepository, row.Edition };

    [Theory]   // its word names it (SR6), for a reference and for an EXPANDS phrase, in the group and in the repository
    [MemberData(nameof(ZeroLengthLiterals))]
    public void AClassOfTheZeroLengthName_IsNamedByItsWord(string literal, bool inRepository, int edition)
    {
        foreach (bool parameterized in new[] { false, true })
        {
            string definition = Class("WSUP", literal, parameterized);
            string client = parameterized
                ? Class("WSUC", null) + Client("CLASS WSUC CLASS WSUP CLASS WSUU EXPANDS WSUP USING WSUC", "INVOKE WSUU \"SAY\"")
                : Client("CLASS WSUP", "INVOKE WSUP \"SAY\"", "WSUP");
            var result = inRepository ? Compile(edition, client, definition) : Compile(edition, definition + client);
            Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
            Assert.DoesNotContain(result.Diagnostics.Warnings(), w => w.Code == "COBOL2969");
        }
    }

    [Theory]   // the literal of a specifier cannot be zero-length (SR2), so no report proposes one that is
    [InlineData(2014, "§2014:12.3.7.2 SR2")]
    [InlineData(2023, "§2023:12.3.8.3 SR2")]
    public void AReport_ProposesNoSpecifierForTheClassOfTheZeroLengthName(int edition, string rule)
    {
        string zero = Class("WSUP", ""), client = Client("CLASS WSUP", "CONTINUE");
        var several = Assert.Single(Compile(edition, zero + client, Class("WSUP", "WSUB")).Diagnostics.Errors());
        Assert.Equal("COBOL1508", several.Code);
        Assert.Contains("CLASS WSUP AS \"WSUB\"", several.Message, StringComparison.Ordinal);
        var shadowed = Compile(edition, zero + Class("WSUE", "WSUP") + client);
        Assert.True(shadowed.Success, string.Join("\n", shadowed.Diagnostics.Errors()));
        var warning = Assert.Single(shadowed.Diagnostics.Warnings(), w => w.Code == "COBOL2969");
        Assert.All([several, warning], report =>
        {
            Assert.DoesNotContain("CLASS WSUP AS \"\"", report.Message, StringComparison.Ordinal);
            Assert.Contains(rule, report.ToString(), StringComparison.Ordinal);
        });
    }

    public static IEnumerable<object[]> OtherKinds() =>
        from kind in new[] { "PROGRAM", "FUNCTION", "INTERFACE" } from edition in new[] { 2014, 2023 } select new object[] { kind, edition };

    [Theory]   // §2023:11.10.3 SR1, §2023:11.5.3 SR1 and §2023:11.6.3 SR1 refuse the literal, once, and the specifier then names the unit by its word
    [MemberData(nameof(OtherKinds))]
    public void AZeroLengthLiteralOfAnyOtherKind_IsRefusedAtTheUnitAlone(string kind, int edition)
    {
        string definition = kind == "INTERFACE" ? Interface("WSUP", "") : Unit(kind, "");
        string client = Client($"{kind} WSUP", kind == "INTERFACE" ? "CONTINUE" : Use(kind), kind == "INTERFACE" ? "WSUP" : null);
        Assert.Equal("COBOL1794", Assert.Single(Compile(edition, definition + client).Diagnostics.Errors()).Code);
    }

    public static IEnumerable<object[]> ProgramsOwnBase() => AtEachEdition(
        ["BASE", null!, false], ["BASE", null!, true], ["BASE", "WSUA", false], ["BASE", "WSUA", true], ["WSUP", "BASE", false], ["WSUP", "BASE", true]);

    /// <summary>GR6 leaves the choice to the implementor, whose choice is D-R3's: a class of the program that is externalized BASE, or that declares
    /// the word, is what CLASS BASE names, in the group and in the repository alike, and the standard class (§2023:16.1) when there is none. The
    /// method is the program's alone, so the standard class would be refused it.</summary>
    [Theory]
    [MemberData(nameof(ProgramsOwnBase))]
    public void AStandardName_IsTheProgramsDefinitionFirst(string word, string? externalized, bool inRepository, int edition)
    {
        // The class inherits nothing, so its own REPOSITORY paragraph names no other class BASE.
        string definition = Class(word, externalized).Replace(" INHERITS FROM BASE", "", StringComparison.Ordinal)
            .Replace("ENVIRONMENT DIVISION.\nCONFIGURATION SECTION.\nREPOSITORY.\n    CLASS BASE.\n", "", StringComparison.Ordinal);
        Assert.DoesNotContain("REPOSITORY", definition, StringComparison.Ordinal);
        string client = Client("CLASS BASE", "INVOKE BASE \"SAY\"");
        var result = inRepository ? Compile(edition, client, definition) : Compile(edition, definition + client);
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        Assert.Contains(Compile(edition, client).Diagnostics.Errors(), e => e.Message.Contains("BASE", StringComparison.Ordinal));
    }

    public static IEnumerable<object[]> ProgramsOwnBaseInterface() => AtEachEdition([false], [true]);

    [Theory]   // GR9: the interface twin. Of the program's interface BaseInterface, a class that implements it owes the method SAY.
    [MemberData(nameof(ProgramsOwnBaseInterface))]
    public void AStandardInterfaceName_IsTheProgramsDefinitionFirst(bool inRepository, int edition)
    {
        string definition = Interface("BaseInterface", "WSUA");
        string client = Client("INTERFACE BaseInterface", "INVOKE O \"SAY\"", "BaseInterface");
        var result = inRepository ? Compile(edition, client, definition) : Compile(edition, definition + client);
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
        Assert.False(Compile(edition, client).Success);
    }
}
