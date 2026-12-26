// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// kb/Work PB7318. §1985:IV.7.2.4 p1: "A comment line can appear as any line in a source program after the Identification
/// Division header and as any line in library text of a COBOL library"; §2002:6.2.6.1 p1: "A comment line may be written as any
/// line of a compilation group". A comment line before a program's header is therefore outside the 1985 reference format and
/// standard from 2002. WiseOwl COBOL accepts it at 85 as the nonstandard extension
/// <see cref="ExtensionIds.CommentLineBeforeIdentificationHeader"/>, named by the warning mechanism §1985:I.1.5.2.5.2 requires
/// (<c>--flag-extensions</c>, COBOL2894) and by nothing else: the program compiles at every edition.
/// </summary>
public sealed class CommentLinePlacementTests
{
    private static readonly string TwoPrograms = string.Join('\n',
        "      * A COMMENT LINE BEFORE THE IDENTIFICATION DIVISION HEADER",
        "      / A PAGE-EJECT COMMENT LINE BEFORE IT TOO",
        "",
        "       IDENTIFICATION DIVISION.",
        "      * AFTER THE HEADER: STANDARD AT EVERY EDITION",
        "       PROGRAM-ID. CMTONE.",
        "       PROCEDURE DIVISION.",
        "       P1.",
        "           DISPLAY \"ONE\".",
        "           STOP RUN.",
        "       END PROGRAM CMTONE.",
        "      * BETWEEN TWO SEPARATELY COMPILED PROGRAMS: BEFORE THE SECOND HEADER",
        "       IDENTIFICATION DIVISION.",
        "       PROGRAM-ID. CMTTWO.",
        "       PROCEDURE DIVISION.",
        "       P1.",
        "           DISPLAY \"TWO\".",
        "           STOP RUN.",
        "       END PROGRAM CMTTWO.",
        "") + "\n";

    private static readonly string HeaderFirst = string.Join('\n',
        "       IDENTIFICATION DIVISION.",
        "      * AFTER THE HEADER",
        "       PROGRAM-ID. CMTNONE.",
        "       PROCEDURE DIVISION.",
        "      * INSIDE THE PROGRAM",
        "       P1.",
        "           DISPLAY \"NONE\".",
        "           STOP RUN.",
        "") + "\n";

    private static IReadOnlyList<Diagnostic> Flags(string source, int edition, bool flagExtensions)
    {
        string dir = ScratchDirectory.Create("pb7318");
        try
        {
            string src = Path.Combine(dir, "cmt.cob");
            File.WriteAllText(src, source);
            var r = CompilerDriver.Compile(new CompilerDriver.Options(src, EditionInfo.Of(edition),
                SourceFormat: InitialReferenceFormat.Fixed, CheckOnly: true, FlagExtensions: flagExtensions), new RoslynBackend());
            Assert.True(r.Success, string.Join("\n", r.Diagnostics.Errors()));
            return [.. r.Diagnostics.Warnings().Where(w => w.Code == "COBOL2894")];
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Fact]
    public void At85_EachRunOfCommentLinesBeforeAHeader_IsNamedOnce_AtItsFirstLine()
    {
        var flags = Flags(TwoPrograms, 85, flagExtensions: true);
        Assert.Equal(2, flags.Count);
        Assert.Contains(flags, w => w.ToString().Contains("cmt.cob(1,", StringComparison.Ordinal)
            && w.Message.Contains("writing 2 comment lines (lines 1 to 2)", StringComparison.Ordinal));
        Assert.Contains(flags, w => w.ToString().Contains("cmt.cob(12,", StringComparison.Ordinal)
            && w.Message.Contains("writing a comment line (line 12)", StringComparison.Ordinal));
        Assert.All(flags, w => Assert.Contains("§1985:I.1.5.2.5.2", w.Message, StringComparison.Ordinal));
    }

    [Fact]
    public void At85_CommentLinesAfterTheHeader_AreStandard_AndDrawNothing()
        => Assert.Empty(Flags(HeaderFirst, 85, flagExtensions: true));

    [Fact]
    public void At85_WithoutTheOption_TheExtensionIsAcceptedSilently()
        => Assert.Empty(Flags(TwoPrograms, 85, flagExtensions: false));

    [Theory]
    [InlineData(2002)]
    [InlineData(2014)]
    [InlineData(2023)]
    public void From2002_ACommentLineMayBeAnyLine_SoNothingIsAnExtension(int edition)
        => Assert.Empty(Flags(TwoPrograms, edition, flagExtensions: true));
}
