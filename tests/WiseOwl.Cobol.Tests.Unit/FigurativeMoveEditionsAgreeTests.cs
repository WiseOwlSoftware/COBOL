// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>ISO §2023:14.9.25.3 SR5 with §2023:8.3.3.6.3 SR3 is one relation: a written MOVE of a figurative constant to a numeric or numeric-edited item is
/// refused by the compiler at exactly the editions at which the check of an argument at run time (<see cref="MoveValidity.FigurativeRefusal"/>, which
/// §2023:14.8.2.3.3 rule 2 d) reads) refuses the same pair.</summary>
public sealed class FigurativeMoveEditionsAgreeTests
{
    private const FigurativeSender Digit = FigurativeSender.Digits, Digits = FigurativeSender.Digits | FigurativeSender.MultiCharacter;

    /// <param name="constant">The sender as written.</param>
    /// <param name="sender">What the rules read of it.</param>
    /// <param name="picture">The receiver.</param>
    /// <param name="heading">The receiver's heading in Table 16.</param>
    /// <param name="refusedFrom">The first edition of 2002, 2014 and 2023 that refuses the pair; 9999 when none does.</param>
    [Theory]
    // §2002:14.8.24.2 SR5: "The figurative constant SPACE shall not be moved to a numeric or numeric-edited item"
    [InlineData("SPACE", FigurativeSender.Space, "9(4)", Table16Category.NumericInteger, 2002)]
    [InlineData("SPACE", FigurativeSender.Space, "ZZZ9", Table16Category.NumericEdited, 2002)]
    // ZERO is the numeric value there (§2023:8.3.3.6.4 GR4)
    [InlineData("ZERO", FigurativeSender.Zero, "9(4)", Table16Category.NumericInteger, 9999)]
    [InlineData("ZERO", FigurativeSender.Zero, "ZZZ9", Table16Category.NumericEdited, 9999)]
    // §2023:E.2 item 1: the move of an alphanumeric figurative constant is prohibited from COBOL-2023
    [InlineData("HIGH-VALUE", FigurativeSender.Other, "9(4)", Table16Category.NumericInteger, 2023)]
    [InlineData("LOW-VALUE", FigurativeSender.Other, "9V9", Table16Category.NumericNoninteger, 2023)]
    [InlineData("QUOTE", FigurativeSender.Other, "9(4)", Table16Category.NumericInteger, 2023)]
    [InlineData("QUOTE", FigurativeSender.Other, "ZZZ9", Table16Category.NumericEdited, 2023)]
    [InlineData("ALL \"x\"", FigurativeSender.Other, "ZZZ9", Table16Category.NumericEdited, 2023)]
    // §2023:14.9.25.3 SR5's exception: an ALL literal containing only digits to an integer numeric item
    [InlineData("ALL \"5\"", Digit, "9(4)", Table16Category.NumericInteger, 9999)]
    [InlineData("ALL \"5\"", Digit, "9V9", Table16Category.NumericNoninteger, 2023)]
    [InlineData("ALL \"5\"", Digit, "ZZZ9", Table16Category.NumericEdited, 2023)]
    // §2002:8.3.1.2.5.2 SR3: no numeric or numeric-edited item with an ALL literal longer than one character
    [InlineData("ALL \"57\"", Digits, "9(4)", Table16Category.NumericInteger, 2002)]
    [InlineData("ALL \"57\"", Digits, "ZZZ9", Table16Category.NumericEdited, 2002)]
    [InlineData("ALL \"xy\"", FigurativeSender.MultiCharacter, "9(4)", Table16Category.NumericInteger, 2002)]
    public void AWrittenMoveAndTheRunTimeRelation_RefuseThePairAtTheSameEditions(string constant, FigurativeSender sender, string picture,
        Table16Category heading, int refusedFrom)
    {
        foreach (int edition in (int[])[2002, 2014, 2023])
        {
            bool relation = MoveValidity.FigurativeRefusal(sender, heading, ConformanceChapter.Of(EditionInfo.Of(edition)).Move) is not null;
            Assert.True(relation == edition >= refusedFrom, $"the relation at {edition}: {constant} to PIC {picture} {(relation ? "refused" : "accepted")}");
            bool compiler = MoveIsRefused(constant, picture, edition);
            Assert.True(compiler == edition >= refusedFrom, $"the compiler at {edition}: MOVE {constant} to PIC {picture} {(compiler ? "refused" : "accepted")}");
        }
    }

    /// <summary><c>--permissive</c> accepts a move that an edition removed, and never SPACE, which no edition permits.</summary>
    [Fact]
    public void ARemovedMoveThatThePermissiveCompilationAccepts_IsAcceptedByTheRelation()
    {
        var cites = ConformanceChapter.Of(EditionInfo.Of(2023)).Move;
        Assert.Null(MoveValidity.FigurativeRefusal(FigurativeSender.Other | FigurativeSender.RemovedMovesAccepted, Table16Category.NumericEdited, cites));
        Assert.Null(MoveValidity.FigurativeRefusal(FigurativeSender.MultiCharacter | FigurativeSender.RemovedMovesAccepted, Table16Category.NumericEdited, cites));
        Assert.NotNull(MoveValidity.FigurativeRefusal(FigurativeSender.Space | FigurativeSender.RemovedMovesAccepted, Table16Category.NumericEdited, cites));
    }

    private static bool MoveIsRefused(string constant, string picture, int edition)
    {
        string source = $"""
                   IDENTIFICATION DIVISION.
                   PROGRAM-ID. FIGMOVE.
                   DATA DIVISION.
                   WORKING-STORAGE SECTION.
                   01 R PIC {picture}.
                   PROCEDURE DIVISION.
                       MOVE {constant} TO R
                       STOP RUN.

            """;
        string dir = ScratchDirectory.Create("WiseOwlCobol_FigurativeMove_");
        try
        {
            string path = Path.Combine(dir, "figmove.cob");
            File.WriteAllText(path, source);
            var result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(dir, "figmove.dll"), CheckOnly: true,
                SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
            Assert.All(result.Diagnostics.Errors(), e => Assert.Contains(e.Code, (string[])["COBOL0902", "COBOL0819"]));
            return result.Diagnostics.Errors().Count > 0;
        }
        finally { ScratchDirectory.Remove(dir); }
    }
}
