// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// One compilation finds and reads a library text once, however many COPY statements name it, and knows it as one text
/// however the statement spells its directory.
/// </summary>
public sealed class CopyResolutionMemoTests : WiseOwlCobolTestBase
{
    private static MappedText Expand(string text, string library, DiagnosticBag bag, CompilationInputs inputs) =>
        ManipulatedText.Mapped(MappedText.Identity(text, "t.cob"),
            new CopyProcessor([library], bag, EditionInfo.Of(2023), inputs: inputs),
            WiseOwl.Cobol.Frontend.Pipeline.TextStages.LeftDirectives, bag, "t.cob", 2023, inputs: inputs);

    [Fact]
    public void ARepeatedCopy_ProbesAndRecordsNothingNew()
    {
        File.WriteAllText(Path.Combine(TempDir, "BOOK.cpy"), "       01 F PIC X.\n");
        int Probes(int copies)
        {
            var bag = new DiagnosticBag();
            var inputs = new CompilationInputs();
            Expand(string.Concat(Enumerable.Repeat("COPY BOOK.\n", copies)), TempDir, bag, inputs);
            Assert.Empty(bag.Diagnostics);
            Assert.Single(inputs.FilesRead);
            return inputs.Probes.Count;
        }
        Assert.Equal(Probes(1), Probes(40));
    }

    [Fact]
    public void ALibraryText_KeepsItsCharactersForTheWholeCompilation()
    {
        string path = Path.Combine(TempDir, "BOOK.cpy");
        File.WriteAllText(path, "FIRST");
        var inputs = new CompilationInputs();
        string? before = inputs.ReadSourceText("the source file", path).Text;
        File.WriteAllText(path, "SECOND");
        Assert.Equal("FIRST", before);
        Assert.Equal(before, inputs.ReadSourceText("the source file", path).Text);
    }

    /// <summary>§2023:7.2.3.4 GR12: "The library text being copied shall not cause the processing of a COPY statement that directly or indirectly copies itself", whichever spelling of its
    /// directory the inner COPY uses. The first nested COPY is already the circular one, so one report names it.</summary>
    [Fact]
    public void ATextThatCopiesItselfThroughAnotherSpellingOfItsPath_IsCircularAtOnce()
    {
        string sub = Directory.CreateDirectory(Path.Combine(TempDir, "SUB")).FullName;
        File.WriteAllText(Path.Combine(sub, "LOOP.cpy"), "       COPY \"SUB/../SUB/LOOP.cpy\".\n");
        var bag = new DiagnosticBag();
        Expand("COPY \"SUB/LOOP.cpy\".\n", TempDir, bag, new CompilationInputs());
        Assert.Equal("COBOL3621", Assert.Single(bag.Diagnostics).Code);
    }

    [Fact]
    public void AProbe_CarriesTheSpellingOfTheEntryFound_AndNoneForAMiss()
    {
        string path = Path.Combine(TempDir, "Mixed.cpy");
        File.WriteAllText(path, "");
        var inputs = new CompilationInputs();
        inputs.LocateFile(path);
        inputs.LocateFile(Path.Combine(TempDir, "ABSENT.cpy"));
        Assert.Equal(["Mixed.cpy", null], inputs.Probes.Select(p => p.EntryName));
    }

    /// <summary>The located path keeps the directory as the statement and the search path spell it, separators included: only the
    /// file's own name is the directory entry's.</summary>
    [Fact]
    public void ALocatedPath_KeepsTheDirectoryAsWritten()
    {
        File.WriteAllText(Path.Combine(TempDir, "BOOK.cpy"), "");
        string written = TempDir.Replace('\\', '/') + "/./BOOK.cpy";
        Assert.Equal(written, new CompilationInputs().LocateFile(written));
    }

    /// <summary>A program no line of which is cut at margin R never walks the parse tree: the tree given here is none.</summary>
    [Fact]
    public void AProgramWithNoCut_AsksNothingOfTheParseTree()
    {
        var tokens = new IToken[] { new CommonToken(CobolLexer.IDENTIFIER, "WORD") { Line = 1, Column = 0, StartIndex = 0, StopIndex = 3 } };
        Assert.Empty(MarginRCutScreen.Warnings(tokens, tree: null!, new NoCut(), [], EditionInfo.Latest));
    }

    private sealed class NoCut : IMarginRCutLocator
    {
        public LocatedMarginRCut? MarginRCutAt(int line, int column) => null;
    }
}
