// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.Repository;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A CARRIED DEFINITION PUBLISHES EVERY COMPILE-TIME INPUT THAT CHANGES WHAT ITS SOURCE MEANS, AND THE LIST IS EXHAUSTIVE BY CONSTRUCTION
/// (DESIGN-external-repository §6.1, §17.2). A <see cref="CarriedDefinition"/> is bound again by a compilation that is not the one it was
/// written for (a skeleton's expansion; a copy of an imported class, docs/OO_DESIGN.md "A copy of an imported class"), so it states the
/// edition, the options, the words map, the directive folds and the compilation variables it was compiled under (<see cref="CompileState"/>)
/// and is bound again under those. A member of <c>CompilerDriver.Options</c> or of <c>BindSession</c> added without one of them is a
/// definition that silently forgets the new input: this test is red until the member is a <see cref="CompileState"/> field or is named here,
/// with its reason, as changing no meaning. Each reason holds for every definition a module may carry: a parameterized class or interface
/// (COBOL 2023) and a class definition (COBOL 2002 on), whose own ENVIRONMENT DIVISION travels in its text.
/// </summary>
public sealed class CompileStateDriftTests
{
    /// <summary>Each <c>CompilerDriver.Options</c> member that decides what a source means → the <see cref="CompileState"/> fields that
    /// hold it (the edition is two: its year and its strict/permissive axis).</summary>
    private static readonly Dictionary<string, string[]> OptionsMeaning = new()
    {
        [nameof(CompilerDriver.Options.Edition)] = [nameof(CompileState.Edition), nameof(CompileState.Permissive)],
        [nameof(CompilerDriver.Options.SignEncoding)] = [nameof(CompileState.SignEncoding)],
        [nameof(CompilerDriver.Options.FlagExtensions)] = [nameof(CompileState.FlagExtensions)],
        [nameof(CompilerDriver.Options.NumericDisplay)] = [nameof(CompileState.NumericDisplay)],
    };

    /// <summary>Each <c>CompilerDriver.Options</c> member that changes no meaning, and why not.</summary>
    private static readonly Dictionary<string, string> OptionsNotSemantic = new()
    {
        [nameof(CompilerDriver.Options.SourcePath)] = "harness naming: where the text came from",
        [nameof(CompilerDriver.Options.OutputPath)] = "harness naming: where the assembly goes",
        [nameof(CompilerDriver.Options.NistTestName)] = "harness naming: the NIST placeholder preprocessing's test name",
        [nameof(CompilerDriver.Options.CopyPaths)] = "the recorded source is the text AFTER text manipulation, so the library search never reaches it",
        [nameof(CompilerDriver.Options.SourceFormat)] = "the recorded source is free-form token text, so the reference format it began in never reaches it",
        [nameof(CompilerDriver.Options.CheckOnly)] = "no output: it decides whether anything is emitted, not what a source means",
        [nameof(CompilerDriver.Options.RepositoryUpdate)] = "what the build writes, not what the source means",
        [nameof(CompilerDriver.Options.RepositoryPaths)] = "where the build reads the repository, not what the source means",
        [nameof(CompilerDriver.Options.ReferencePaths)] = "where the build reads the repository, not what the source means",
        [nameof(CompilerDriver.Options.RepositoryCheck)] = "whether the build flags differences, not what the source means",
        [nameof(CompilerDriver.Options.RepositoryDefinitions)] = "whether the build writes a class's definition, not what the source means",
        [nameof(CompilerDriver.Options.Suppress)] = "which warnings the build reports, not what the source means (kb/Work PB2652)",
        [nameof(CompilerDriver.Options.ConformanceChecking)] = "which violations of the §2023:14.8.2 / 14.8.3 / 9.3.8.2.3 conformance rules the build reports, not what a conforming source means (kb/Work PB6127)",
        [nameof(CompilerDriver.Options.Listing)] = "an output selection: which listing the build writes, not what the source means (DESIGN-listing.md section 8)",
        ["ClientWritten"] = "which words of an expansion's text the group already screened, so the expansion's own compilation does not report them again; it decides what is reported, not what the source means (kb/Work PB4721)",
        ["PublishAs"] ="the identity an expansion's own compilation publishes under; the expansion's key already states what it means",
    };

    /// <summary>Each <c>BindSession</c> member that carries a directive state or an option → the <see cref="CompileState"/> field that holds it.</summary>
    private static readonly Dictionary<string, string> SessionMeaning = new()
    {
        ["Turn"] = nameof(CompileState.DirectiveFolds),
        ["Propagate"] = nameof(CompileState.DirectiveFolds),
        ["RefModZeroLength"] = nameof(CompileState.DirectiveFolds),
        ["LeapSecond"] = nameof(CompileState.DirectiveFolds),
        ["CobolWords"] = nameof(CompileState.CobolWordsMap),
        ["CompilationVariables"] = nameof(CompileState.CompilationVariables),
        ["Edition"] = "the per-compilation EditionContext: the options above (edition, permissive, sign encoding, numeric display, flag-extensions)",
    };

    /// <summary>Each other <c>BindSession</c> member, and why it is no input of meaning.</summary>
    private static readonly Dictionary<string, string> SessionNotSemantic = new()
    {
        ["CopyNames"] = "the COPY statements' text-names and library-names, user-defined words only below COBOL-2002 (kb/Work PB5482): they decide whether a conflicting spelling is refused, never what a program means, and no definition is carried at an edition that has them (a class definition is a construct from COBOL 2002 on, a parameterized one from 2023; ACarriedDefinitionsEdition_HasNoCopyNameWords)",
        ["DirectiveSites"] = "the positions the >>TURN / >>PUSH / >>POP bans read, recorded in the source itself",
        ["Retypes"] = "re-derived from the edition and the words map by the re-parse (FragmentParse.ParseUnit)",
        ["DebuggingMode"] = "the units DebuggingLineRewriter put in WITH DEBUGGING MODE from the written text's own SOURCE-COMPUTER paragraphs, carried on its tree beside Retypes and not with a carried definition: it gates only a USE FOR DEBUGGING section, a construct COBOL-2002 removed",
        ["OoClasses"] = "the group's class table: bound, not an input",
        ["Elements"] = "the group's per-source-element scopes, censuses and entry store (kb/Work PB6234): bound, not an input",
        ["RepositoryAnswers"] = "the group's REPOSITORY specifier answers over the class table (kb/Work PB6234): bound, not an input",
        ["Repository"] = "the group's resolver: bound, not an input",
        ["SearchSpace"] = "where the build reads the repository, not what the source means",
        ["External"] = "the group's repository provider: bound, not an input",
        ["ClaimScans"] = "a scan cache of the binder",
        ["Binders"] = "the data binders and resolvers of the group's source elements (kb/Work PB2361): bound, not an input",
        ["Sources"] = "the parse context each unit was bound from (kb/Work PB2398): made by the parse, not an input",
    };

    private const System.Reflection.BindingFlags All = System.Reflection.BindingFlags.Instance | System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.NonPublic;

    [Fact]
    public void EveryOptionsMember_IsACompileStateFieldOrNamedNotSemantic()
    {
        var members = typeof(CompilerDriver.Options).GetProperties(All).Select(p => p.Name)
            .Where(n => n is not ("EqualityContract")).ToHashSet();
        var known = OptionsMeaning.Keys.Concat(OptionsNotSemantic.Keys).ToHashSet();
        Assert.True(members.Count >= 14, "the scan found no Options members: it measured nothing");
        Assert.Equal([], members.Except(known).Order(StringComparer.Ordinal).ToList());   // a new option: a CompileState field, or its reason here
        Assert.Equal([], known.Except(members).Order(StringComparer.Ordinal).ToList());   // a stale entry
    }

    [Fact]
    public void EveryBindSessionMember_IsACompileStateFieldOrNamedNotSemantic()
    {
        var members = typeof(BindSession).GetProperties(All).Select(p => p.Name).ToHashSet();
        var known = SessionMeaning.Keys.Concat(SessionNotSemantic.Keys).ToHashSet();
        Assert.True(members.Count >= 10, "the scan found no BindSession members: it measured nothing");
        Assert.Equal([], members.Except(known).Order(StringComparer.Ordinal).ToList());
        Assert.Equal([], known.Except(members).Order(StringComparer.Ordinal).ToList());
    }

    [Fact]
    public void EveryCompileStateField_HoldsAnInput()
    {
        var held = OptionsMeaning.Values.SelectMany(fields => fields).Concat(SessionMeaning.Values).ToHashSet();
        Assert.Equal([], typeof(CompileState).GetProperties().Select(p => p.Name).Where(n => n != "EqualityContract" && !held.Contains(n)).ToList());
    }

    [Fact]
    public void TheStateAtALine_IsTheOptionsTheWordsTheFoldsAndTheVariables()
    {
        var edition = new EditionContext(2014, permissive: true)
            { SignEncoding = SignEncoding.Ascii, NumericDisplay = NumericDisplayForm.Digits, FlagExtensions = true };
        var words = new CobolWordsMap([new CobolWordsOp(CobolWordsAction.Equate, "DISPLAY", "SHOW", default),
            new CobolWordsOp(CobolWordsAction.Reserve, null, "FIDDLE", default)]);
        var inputs = new CompileInputs(edition, words, TurnState.Empty,
            Propagate: OnOffDirectiveState.Build([new OnOffDirectiveEvent(3, true)]),
            RefModZeroLength: OnOffDirectiveState.Build([new OnOffDirectiveEvent(4, false)]),
            LeapSecond: OnOffDirectiveState.Build([new OnOffDirectiveEvent(5, true)]), Variables: DirectiveTimeline<CompilationVariableEvent>.Empty);

        var before = inputs.At(3);   // a directive governs the text that FOLLOWS it (ISO §2023:7.3.4 GR5)
        var after = inputs.At(10);

        Assert.Equal(new CompileState(2014, true, SignEncoding.Ascii, true, RepositoryNumericDisplay.Digits,
            ">>COBOL-WORDS EQUATE \"DISPLAY\" WITH \"SHOW\"\n>>COBOL-WORDS RESERVE \"FIDDLE\"\n", "", ""), before);
        Assert.Equal(">>PROPAGATE ON\n>>REF-MOD-ZERO-LENGTH OFF\n>>LEAP-SECOND ON\n", after.DirectiveFolds);
        Assert.Equal(before with { DirectiveFolds = after.DirectiveFolds }, after);
    }

    /// <summary>The CopyNames reason above, held: every edition at which a class definition can be written (object orientation begins
    /// in COBOL 2002) reads COPY's names as system-names, so a carried definition has no COPY-name census to record.</summary>
    [Fact]
    public void ACarriedDefinitionsEdition_HasNoCopyNameWords()
    {
        Assert.True(EditionInfo.Of(85).CopyNamesAreUserDefinedWords, "the COBOL-85 arm is the one the reason excludes: the probe measured nothing");
        foreach (int year in new[] { 2002, 2014, 2023 })
            Assert.False(EditionInfo.Of(year).CopyNamesAreUserDefinedWords, $"{year}: a class definition's edition records no COPY-name census");
    }

    /// <summary>A class definition's own ENVIRONMENT DIVISION is part of its carried text, not of its <see cref="CompileState"/>
    /// (docs/OO_DESIGN.md, "A copy of an imported class", amendment R4 a): its SPECIAL-NAMES (DECIMAL-POINT IS COMMA, CURRENCY SIGN) and REPOSITORY paragraphs are
    /// on-channel tokens of the definition, so the text <c>SkeletonText</c> takes from a class that is not parameterized, re-parsed
    /// alone under the recorded edition, is the tree the defining group read, the comma-decimal literal and the currency PICTURE
    /// included.</summary>
    [Fact]
    public void AClassDefinitionsOwnEnvironmentDivision_TravelsInItsCarriedText()
    {
        const string Group = """
            IDENTIFICATION DIVISION.
            CLASS-ID. PB6969-ENV INHERITS FROM BASE.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SPECIAL-NAMES.
                DECIMAL-POINT IS COMMA
                CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
            REPOSITORY.
                CLASS BASE.
            IDENTIFICATION DIVISION.
            OBJECT.
            DATA DIVISION.
            WORKING-STORAGE SECTION.
            01 RATE PIC 9V99 VALUE 1,25.
            01 PRICE PIC U9.999,99.
            PROCEDURE DIVISION.
            IDENTIFICATION DIVISION.
            METHOD-ID. SHOW.
            PROCEDURE DIVISION.
                MOVE RATE TO PRICE
                DISPLAY PRICE
                GOBACK.
            END METHOD SHOW.
            END OBJECT.
            END CLASS PB6969-ENV.
            """;
        const int Level = 2002;
        string path = Path.Combine(Path.GetTempPath(), $"pb6969_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Group);
        try
        {
            var diags = new DiagnosticBag();
            var frontEnd = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = Level }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var written = Assert.Single(frontEnd!.compilationGroup().SelectMany(g => g.classDefinition()));
            Assert.NotNull(written.environmentDivision());   // the case carries an ENVIRONMENT DIVISION, or it measured nothing

            string carried = SkeletonText.Of(written);
            var reParse = FragmentParse.ParseUnit(carried, EditionInfo.Of(Level), CobolWordsMap.Empty);
            var reRead = Assert.Single(reParse!.compilationGroup().SelectMany(g => g.classDefinition()));

            Assert.Equal(GroupParseAgreementDriftTests.Shape(written), GroupParseAgreementDriftTests.Shape(reRead));
            Assert.Equal(carried, SkeletonText.Of(reRead));
        }
        finally { FileHarness.TryDelete(path); }
    }

    [Fact]
    public void AWordsMap_RoundTripsThroughItsDirectiveText()
    {
        var words = new CobolWordsMap([new CobolWordsOp(CobolWordsAction.Equate, "DISPLAY", "SHOW", default),
            new CobolWordsOp(CobolWordsAction.Undefine, "GOBACK", null, default),
            new CobolWordsOp(CobolWordsAction.Substitute, "ADD", "PLUS", default),
            new CobolWordsOp(CobolWordsAction.Reserve, null, "FIDDLE", default)]);
        var again = CobolWordsDirectiveProcessor.ReadRecorded(words.DirectiveText);
        Assert.NotNull(again);
        Assert.Equal(words.DirectiveText, again!.DirectiveText);
        Assert.Equal(words.Synonyms, again.Synonyms);
        Assert.Equal(words.DeReserved.Order().ToList(), again.DeReserved.Order().ToList());
        Assert.Equal(words.Reserved.Order().ToList(), again.Reserved.Order().ToList());
        Assert.Same(CobolWordsMap.Empty, CobolWordsDirectiveProcessor.ReadRecorded(""));
        Assert.Null(CobolWordsDirectiveProcessor.ReadRecorded("not a directive\n"));
    }
}
