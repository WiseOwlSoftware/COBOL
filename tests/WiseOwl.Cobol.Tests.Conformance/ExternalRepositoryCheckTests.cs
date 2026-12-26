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
/// <c>--repository-check</c> against the entries of the search space (DESIGN-external-repository §9.2 (b)). §2002:8.13: "The implementor
/// shall provide a mechanism that allows the user to specify whether to flag differences in prototypes and definitions in the
/// compilation group from the information in the external repository" (§2014:8.13 and §2023:8.13 say the same), and the information is
/// "specified in program definitions, function definitions, class definitions, and interface definitions" (§2002:8.13). So every
/// prototype and definition of the group is compared with the entry that publishes its name, whichever output that entry is and whether
/// or not the group names it in a REPOSITORY paragraph; an equal one, and any of them with the check off, says nothing.
/// The comparison with the previous build of the same output is <see cref="ExternalRepositoryResolutionTests"/>'.
/// </summary>
public sealed class ExternalRepositoryCheckTests
{
    private const string Differs = "COBOL5969";

    private static string Program(string formal, string raising = "") => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R7689P.
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC {formal}.
        PROCEDURE DIVISION USING N {raising}.
            GOBACK.
        END PROGRAM R7689P.
        """;

    /// <summary>A group that prototypes the program and calls it, so its own prototype answers the specifier (§2002:12.2.7.3 GR10 b)) and
    /// no specifier asks the external repository.</summary>
    private static string PrototypeAndCaller(string formal, string raising = "") => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R7689P IS PROTOTYPE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 M PIC {formal}.
        PROCEDURE DIVISION USING M {raising}.
        END PROGRAM R7689P.
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R7689C.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            PROGRAM R7689P.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 A PIC {formal}.
        PROCEDURE DIVISION.
            CALL R7689P USING A
            GOBACK.
        END PROGRAM R7689C.
        """;

    private static string Function(string formal, bool prototype) => $"""
        IDENTIFICATION DIVISION.
        FUNCTION-ID. R7689F{(prototype ? " IS PROTOTYPE" : "")}.
        DATA DIVISION.
        LINKAGE SECTION.
        01 X PIC {formal}.
        01 R PIC 9(4).
        PROCEDURE DIVISION USING X RETURNING R.
        {(prototype ? "" : "    MOVE 1 TO R\n    GOBACK.")}
        END FUNCTION R7689F.
        """;

    private static string Class(string formal, string raising = "", string more = "") => $"""
        IDENTIFICATION DIVISION.
        CLASS-ID. R7689K INHERITS FROM BASE.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        REPOSITORY.
            CLASS BASE.
        IDENTIFICATION DIVISION.
        OBJECT.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 BAL PIC 9(4) VALUE 0.
        PROCEDURE DIVISION.
        METHOD-ID. DEPOSIT.
        DATA DIVISION.
        LINKAGE SECTION.
        01 AMT PIC {formal}.
        PROCEDURE DIVISION USING AMT {raising}.
            GOBACK.
        END METHOD DEPOSIT.
        {more}
        END OBJECT.
        END CLASS R7689K.
        """;

    private const string SecondMethod = """
        METHOD-ID. AUDIT.
        PROCEDURE DIVISION.
            GOBACK.
        END METHOD AUDIT.
        """;

    private static string Interface(string returning) => $"""
        IDENTIFICATION DIVISION.
        INTERFACE-ID. R7689I.
        PROCEDURE DIVISION.
        METHOD-ID. TOTAL.
        DATA DIVISION.
        LINKAGE SECTION.
        01 T PIC {returning}.
        PROCEDURE DIVISION RETURNING T.
        END METHOD TOTAL.
        END INTERFACE R7689I.
        """;

    private static CompilerDriver.Result Compile(string dir, string name, string source, int edition, bool check = true,
        IReadOnlyList<string>? repositories = null, IReadOnlyList<string>? references = null)
    {
        Directory.CreateDirectory(dir);
        string src = CompiledProgramCache.StageSource(Path.Combine(dir, name + ".cob"), source);
        var r = CompiledProgramCache.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition), Path.Combine(dir, name + ".dll"),
            SourceFormat: InitialReferenceFormat.Free, RepositoryPaths: repositories, ReferencePaths: references, RepositoryCheck: check));
        Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
        return r;
    }

    private static void WithDirectory(string tag, Action<string> body)
    {
        string dir = ScratchDirectory.Create(tag);
        try { body(dir); }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>The one COBOL5969 of <paramref name="r"/>, which names the entry and the first difference.</summary>
    private static void AssertFlagged(CompilerDriver.Result r, string entry, string unit, string difference)
    {
        var warning = Assert.Single(r.Diagnostics.Warnings(), w => w.ToString().Contains(Differs, StringComparison.Ordinal));
        Assert.Contains(entry, warning.ToString(), StringComparison.Ordinal);
        Assert.Contains(unit, warning.ToString(), StringComparison.Ordinal);
        Assert.Contains("first in " + difference, warning.Message, StringComparison.Ordinal);
    }

    private static void AssertSilent(CompilerDriver.Result r) =>
        Assert.DoesNotContain(r.Diagnostics.Warnings(), w => w.ToString().Contains(Differs, StringComparison.Ordinal));

    /// <summary>Publish <paramref name="published"/>, then compile <paramref name="equal"/> and <paramref name="changed"/> to other outputs over
    /// that repository: named by <c>--repository</c>, named by <c>--reference</c>, and the output directory itself.</summary>
    private static void CheckEverySearchPlace(int edition, string published, string equal, string changed, string unit, string difference) =>
        WithDirectory("repo-check", root =>
        {
            string lib = Path.Combine(root, "lib"), entry = Path.Combine(lib, "PUBLISHED.dll");
            Compile(lib, "PUBLISHED", published, edition);
            int n = 0;
            string Fresh() => Path.Combine(root, "app" + n++);
            AssertFlagged(Compile(Fresh(), "OTHER", changed, edition, repositories: [lib]), entry, unit, difference);
            AssertFlagged(Compile(Fresh(), "OTHER", changed, edition, references: [entry]), entry, unit, difference);
            AssertSilent(Compile(Fresh(), "OTHER", equal, edition, repositories: [lib]));
            AssertSilent(Compile(Fresh(), "OTHER", changed, edition, check: false, repositories: [lib]));
            AssertSilent(Compile(lib, "OTHER", changed, edition, check: false));
            File.Delete(Path.Combine(lib, "OTHER.dll"));
            AssertFlagged(Compile(lib, "OTHER", changed, edition), entry, unit, difference);
            File.Delete(Path.Combine(lib, "OTHER.dll"));
            AssertSilent(Compile(lib, "OTHER", equal, edition));
        });

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void APrototypeThatDiffersFromAPublishedDefinition_IsFlagged(int edition)
    {
        CheckEverySearchPlace(edition, Program("9(4)"), PrototypeAndCaller("9(4)"), PrototypeAndCaller("X(7)"),
            "the program prototype R7689P", "USING formal 1's description");
        CheckEverySearchPlace(edition, Function("9(4)", prototype: false), Function("9(4)", prototype: true), Function("X(7)", prototype: true),
            "the function prototype R7689F", "USING formal 1's description");
    }

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ADefinitionThatDiffersFromAnotherOutputsEntry_IsFlagged(int edition)
    {
        CheckEverySearchPlace(edition, Program("9(4)"), Program("9(4)"), Program("X(7)"), "the program R7689P", "USING formal 1's description");
        CheckEverySearchPlace(edition, Function("9(4)", prototype: true), Function("9(4)", prototype: false), Function("X(7)", prototype: false),
            "the function R7689F", "USING formal 1's description");
    }

    /// <summary>"The exceptions that may be raised by the runtime element" and "any external locale identification for locales associated
    /// with formal parameters" are information the repository holds (§2002:8.13), so a difference in either is flagged.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void ADifferentRaisingPhraseOrLocale_IsFlagged(int edition)
    {
        CheckEverySearchPlace(edition, Program("9(4)", "RAISING EC-USER-A EC-USER-B"), PrototypeAndCaller("9(4)", "RAISING EC-USER-B EC-USER-A"),
            PrototypeAndCaller("9(4)", "RAISING EC-USER-A"), "the program prototype R7689P", "the RAISING phrase");
        CheckEverySearchPlace(edition, Localized("fr_FR"), Localized("fr_FR"), Localized("en_US"), "the program R7689L", "USING formal 1's description");
    }

    private static string Localized(string locale) => $"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. R7689L.
        ENVIRONMENT DIVISION.
        CONFIGURATION SECTION.
        SPECIAL-NAMES.
            LOCALE LOC IS "{locale}".
        DATA DIVISION.
        LINKAGE SECTION.
        01 N PIC +ZZZ9.99 LOCALE IS LOC SIZE IS 12.
        PROCEDURE DIVISION USING N.
            GOBACK.
        END PROGRAM R7689L.
        """;

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void AClassOrInterfaceDefinitionThatDiffers_IsFlagged(int edition)
    {
        CheckEverySearchPlace(edition, Class("9(4)"), Class("9(4)"), Class("9(6)"),
            "the class R7689K", "USING formal 1's description of the method \"DEPOSIT\"");
        CheckEverySearchPlace(edition, Class("9(4)"), Class("9(4)"), Class("9(4)", "RAISING EC-USER-A"),
            "the class R7689K", "the RAISING phrase of the method \"DEPOSIT\"");
        CheckEverySearchPlace(edition, Class("9(4)"), Class("9(4)"), Class("9(4)", more: SecondMethod),
            "the class R7689K", "the presence of the method \"AUDIT\"");
        CheckEverySearchPlace(edition, Interface("9(4)"), Interface("9(4)"), Interface("9(6)"),
            "the interface R7689I", "the RETURNING item's description of the method \"TOTAL\"");
    }

    private static string OfKind(string kind) => kind switch
    {
        "program" => Program("9(4)").Replace("R7689P", "R7947X", StringComparison.Ordinal),
        "function" => Function("9(4)", prototype: false).Replace("R7689F", "R7947X", StringComparison.Ordinal),
        "function prototype" => Function("9(4)", prototype: true).Replace("R7689F", "R7947X", StringComparison.Ordinal),
        "class" => Class("9(4)").Replace("R7689K", "R7947X", StringComparison.Ordinal),
        _ => Interface("9(4)").Replace("R7689I", "R7947X", StringComparison.Ordinal),
    };

    /// <summary>"The type of the source unit - program, function, class, or interface" is information the repository holds (§2002:8.13,
    /// §2014:8.13, §2023:8.13), so a unit of one kind under the name an entry gives another is flagged (kb/Work PB7947).</summary>
    [Theory]
    [InlineData(2002, "program", "function prototype")]
    [InlineData(2002, "function", "program")]
    [InlineData(2002, "program", "class")]
    [InlineData(2002, "class", "interface")]
    [InlineData(2014, "program", "function prototype")]
    [InlineData(2014, "function", "program")]
    [InlineData(2014, "program", "class")]
    [InlineData(2014, "class", "interface")]
    [InlineData(2023, "program", "function prototype")]
    [InlineData(2023, "function", "program")]
    [InlineData(2023, "program", "class")]
    [InlineData(2023, "class", "interface")]
    public void AUnitOfAnotherKindThanTheEntryOfItsName_IsFlagged(int edition, string published, string changed)
    {
        CheckEverySearchPlace(edition, OfKind(published), OfKind(published), OfKind(changed), $"the {changed} R7947X", "the type of the source unit");
        WithDirectory("repo-check-kind", dir =>
        {
            Compile(dir, "R7947", OfKind(published), edition);
            AssertFlagged(Compile(dir, "R7947", OfKind(changed), edition), "the previous build", $"the {changed} R7947X", "the type of the source unit");
            AssertSilent(Compile(dir, "R7947", OfKind(changed), edition));
        });
    }

    /// <summary>The previous build of the output holds the group's classes too.</summary>
    [Theory]
    [InlineData(2002)]
    [InlineData(2023)]
    public void ARebuiltClassThatDiffersFromItsPreviousBuild_IsFlagged(int edition) =>
        WithDirectory("repo-check-class", dir =>
        {
            Compile(dir, "R7689K", Class("9(4)"), edition);
            AssertFlagged(Compile(dir, "R7689K", Class("9(6)"), edition), "the previous build", "the class R7689K",
                "USING formal 1's description of the method \"DEPOSIT\"");
            AssertSilent(Compile(dir, "R7689K", Class("9(6)"), edition));
            AssertSilent(Compile(dir, "R7689K", Class("9(4)"), edition, check: false));
        });

    /// <summary>A private change of a class (its working storage, a method's body) is no difference in its information.</summary>
    [Fact]
    public void AClassWhoseBodyAloneChanged_IsNotFlagged() =>
        WithDirectory("repo-check-body", dir =>
        {
            Compile(dir, "R7689K", Class("9(4)"), 2002);
            AssertSilent(Compile(dir, "OTHER", Class("9(4)").Replace("BAL PIC 9(4) VALUE 0", "BAL PIC 9(8) VALUE 5", StringComparison.Ordinal), 2002));
        });

    /// <summary>What the check reads is an input of the compilation (DESIGN-external-repository §9.2, "Recorded inputs"): a named place
    /// always, the output directory when an entry there publishes a name of the group.</summary>
    [Fact]
    public void TheCheckMarksARepositoryRead_WhenAPlaceIsNamed_OrAnEntryAnswers() =>
        WithDirectory("repo-check-inputs", dir =>
        {
            Assert.False(Compile(dir, "R7689P", Program("9(4)"), 2002).Inputs.ReadsRepository);
            Assert.False(Compile(dir, "R7689K", Class("9(4)"), 2002).Inputs.ReadsRepository);   // an entry of another name answers nothing
            Assert.True(Compile(dir, "OTHER", Program("9(4)"), 2002).Inputs.ReadsRepository);
            Assert.True(Compile(Path.Combine(dir, "app"), "R7689K", Class("9(4)"), 2002, repositories: [dir]).Inputs.ReadsRepository);
            Assert.False(Compile(Path.Combine(dir, "app"), "OTHER", Program("9(4)"), 2002, check: false, repositories: [dir]).Inputs.ReadsRepository);
        });
}
