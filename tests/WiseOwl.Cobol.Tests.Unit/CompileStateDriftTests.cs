// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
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
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A CARRIED DEFINITION PUBLISHES THE COMPILE-TIME INPUTS THAT CHANGE WHAT ITS SOURCE MEANS
/// (DESIGN-external-repository §6.1, §17.2). A <see cref="CarriedDefinition"/> is bound again by a compilation that is not the one it was
/// written for (a skeleton's expansion; a copy of an imported class, docs/OO_DESIGN.md "A copy of an imported class"), so it states the
/// edition, the options, the words map, the directive folds and the compilation variables it was compiled under (<see cref="CompileState"/>)
/// and is bound again under those. These tests pin the state read at a line, the edition's words, a class definition's own
/// ENVIRONMENT DIVISION travelling in its carried text, and the words map's round trip through its directive text.
/// </summary>
public sealed class CompileStateDriftTests
{
    [Fact]
    public void TheStateAtALine_IsTheOptionsTheWordsTheFoldsAndTheVariables()
    {
        var edition = new EditionContext(EditionInfo.Of(2014, permissive: true, CompatibilityMode.GnuCobol))
            { SignEncoding = SignEncoding.Ascii, NumericDisplay = NumericDisplayForm.Digits, FlagExtensions = true };
        var words = new CobolWordsMap([new CobolWordsOp(CobolWordsAction.Equate, "DISPLAY", "SHOW", default),
            new CobolWordsOp(CobolWordsAction.Reserve, null, "FIDDLE", default)]);
        var inputs = new CompileInputs(edition, words, TurnState.None(edition.DialectLevel),
            Propagate: OnOffDirectiveState.Build([new OnOffDirectiveEvent(3, true)]),
            RefModZeroLength: OnOffDirectiveState.Build([new OnOffDirectiveEvent(4, false)]),
            LeapSecond: OnOffDirectiveState.Build([new OnOffDirectiveEvent(5, true)]), Variables: DirectiveTimeline<CompilationVariableEvent>.Empty);

        var before = inputs.At(3);   // a directive governs the text that FOLLOWS it (ISO §2023:7.3.4 GR5)
        var after = inputs.At(10);

        Assert.Equal(new CompileState(2014, Acceptance.Permissive, CompatibilityMode.GnuCobol, SignEncoding.Ascii, true, RepositoryNumericDisplay.Digits,
            ">>COBOL-WORDS EQUATE \"DISPLAY\" WITH \"SHOW\"\n>>COBOL-WORDS RESERVE \"FIDDLE\"\n", "", ""), before);
        Assert.Equal(">>PROPAGATE ON\n>>REF-MOD-ZERO-LENGTH OFF\n>>LEAP-SECOND ON\n", after.DirectiveFolds);
        Assert.Equal(before with { DirectiveFolds = after.DirectiveFolds }, after);
    }

    /// <summary>⛔ EVERY COMPILE OPTION THAT CHANGES HOW DATA IS STORED IS STATED BY THE MODULE (DESIGN-external-repository §15.4). Two modules
    /// of a run unit read each other's storage, so an option that chose another representation of an item than the source describes would let one read a wrong
    /// value: such an option is a fact <see cref="ModuleRepresentation"/> compares and the generated module registers. Each option is classified here once; a new
    /// one fails this test until it is, and the answer is "stored" exactly when two modules that differ in it alone hold different characters for one value.</summary>
    [Fact]
    public void EveryOption_IsClassifiedByWhetherItChangesStoredData()
    {
        string[] stored = [nameof(CompilerDriver.Options.SignEncoding)];
        var otherwise = new Dictionary<string, string>
        {
            [nameof(CompilerDriver.Options.SourcePath)] = "names a file",
            [nameof(CompilerDriver.Options.Edition)] = "selects the rules of the source; a description has one layout at every edition that has it",
            [nameof(CompilerDriver.Options.OutputPath)] = "names a file",
            [nameof(CompilerDriver.Options.NistTestName)] = "names a test",
            [nameof(CompilerDriver.Options.CopyPaths)] = "finds source text",
            [nameof(CompilerDriver.Options.CheckOnly)] = "writes no module",
            [nameof(CompilerDriver.Options.SourceFormat)] = "reads source text",
            [nameof(CompilerDriver.Options.FlagExtensions)] = "reports",
            [nameof(CompilerDriver.Options.NumericDisplay)] = "formats what DISPLAY sends to the device",
            [nameof(CompilerDriver.Options.RepositoryUpdate)] = "publishes signatures",
            [nameof(CompilerDriver.Options.RepositoryPaths)] = "finds modules",
            [nameof(CompilerDriver.Options.ReferencePaths)] = "finds modules",
            [nameof(CompilerDriver.Options.RepositoryCheck)] = "reports",
            [nameof(CompilerDriver.Options.Listing)] = "writes a listing",
            [nameof(CompilerDriver.Options.Suppress)] = "reports",
            [nameof(CompilerDriver.Options.ConformanceChecking)] = "reports",
            [nameof(CompilerDriver.Options.RepositoryDefinitions)] = "publishes source text",
            [nameof(CompilerDriver.Options.AdditionalSourcePaths)] = "names files",
            [nameof(CompilerDriver.Options.MainProgram)] = "names the program that starts the run unit",
            [nameof(CompilerDriver.Options.AssemblyAttributes)] = "says what the assembly states of itself",
            [nameof(CompilerDriver.Options.Resources)] = "names files",
            [nameof(CompilerDriver.Options.KeyFile)] = "names a file",
            [nameof(CompilerDriver.Options.BuildReportPath)] = "names a file",
            [nameof(CompilerDriver.Options.Signing)] = "says how the assembly is signed",
            [nameof(CompilerDriver.Options.Library)] = "leaves the module without a program that starts",
            [nameof(CompilerDriver.Options.WarningsAsErrors)] = "reports",
            [nameof(CompilerDriver.Options.WarningsNotAsErrors)] = "reports",
        };
        var options = typeof(CompilerDriver.Options).GetConstructors().Single(c => c.GetParameters().Length > 1).GetParameters().Select(p => p.Name!).Order(StringComparer.Ordinal);
        Assert.Equal(options, stored.Concat(otherwise.Keys).Order(StringComparer.Ordinal));
        // each stored one is a parameter of the module's registration and of the comparison
        foreach (string option in stored)
        {
            // an option whose default another option decides is nullable: the module registers the value in force
            var asked = typeof(CompilerDriver.Options).GetProperty(option)!.PropertyType;
            var type = Nullable.GetUnderlyingType(asked) ?? asked;
            Assert.Contains(typeof(ProgramTable).GetMethods().Where(m => m.Name == nameof(ProgramTable.RegisterModule)), m => m.GetParameters().Any(p => p.ParameterType == type));
            Assert.Contains(typeof(ModuleRepresentation).GetMethod(nameof(ModuleRepresentation.Conflict))!.GetParameters(), p => p.ParameterType == type);
        }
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
            var frontEnd = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(Level) }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var written = Assert.Single(frontEnd!.classDefinition());
            Assert.NotNull(written.environmentDivision());   // the case carries an ENVIRONMENT DIVISION, or it measured nothing

            string carried = SkeletonText.Of(written);
            var reParse = FragmentParse.ParseUnit(carried, EditionInfo.Of(Level), CobolWordsMap.Empty);
            var reRead = Assert.Single(reParse!.classDefinition());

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
