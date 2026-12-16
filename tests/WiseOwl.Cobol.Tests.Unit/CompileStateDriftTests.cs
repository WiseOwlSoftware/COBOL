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
