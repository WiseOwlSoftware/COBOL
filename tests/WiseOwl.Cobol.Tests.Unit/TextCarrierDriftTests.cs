// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ AN IN-BAND TEXT CARRIER IS DECLARED ONCE, IN TextCarrier, AND EVERY READER ASKS IT (kb/Work PB6443). The text stages
/// pass facts a later stage decides (a debugging line, a COBOL-85 comment-entry candidate, the note for a COPY statement
/// that brought in nothing) through the text itself, as comment lines that begin with a Unicode noncharacter. Before
/// PB6443 the three prefixes were declared in three types and each reader wrote its own prefix compare, so a scanner that
/// forgot one read the sentinel as program text. These facts keep the catalogue the one place: the carriers are distinct
/// and none is a prefix of another, each is a comment to a reader that does not know it, the lexer never makes a word
/// of the mark, and no source file but the catalogue spells a mark or a prefix test of its own.
/// </summary>
[Trait("Sweep", "tree")]
public sealed class TextCarrierDriftTests
{
    private const string CatalogueFile = "src/WiseOwl.Cobol.Frontend/Common/TextCarrier.cs";

    /// <summary>The front end and the compiler, the carriers' writers and readers. The character repertoire in the editions
    /// layer names the noncharacters too (they are outside the source repertoire), which is a different fact.</summary>
    private static readonly TreeScope Sources = new(Under: ["src/WiseOwl.Cobol.Frontend/", "src/WiseOwl.Cobol.Compiler/"],
        Except: ["src/WiseOwl.Cobol.Frontend/Common/TextCarrier.cs"], Kinds: [".cs"]);

    [Fact]
    public void TheCarriers_AreDistinct_AndNoneIsAPrefixOfAnother()
    {
        Assert.Equal(3, TextCarrier.All.Length);
        Assert.Equal(TextCarrier.All.Length, TextCarrier.All.Select(c => c.Mark).Distinct().Count());
        foreach (var a in TextCarrier.All)
            foreach (var b in TextCarrier.All)
                if (!ReferenceEquals(a, b))
                    Assert.False(b.Text.StartsWith(a.Text, StringComparison.Ordinal), $"{a.Text} begins {b.Text}");
    }

    /// <summary>Each carrier is the floating comment indicator, then its noncharacter mark (U+FDD0..U+FDEF, the range the
    /// lexer's <c>EXT_CHAR</c> leaves out, so no word is ever made of it), and only the debugging line's body is program text.</summary>
    [Fact]
    public void EachCarrier_IsACommentWithANoncharacterMark()
    {
        foreach (var carrier in TextCarrier.All)
        {
            Assert.StartsWith(CobolSourceText.CommentIndicator + carrier.Mark, carrier.Text, StringComparison.Ordinal);
            Assert.InRange(carrier.Mark, (char)0xFDD0, (char)0xFDEF);
            Assert.Same(carrier, TextCarrier.At("  " + carrier.Text + "body", 2));
        }
        Assert.Equal([TextCarrier.DebugLine], TextCarrier.All.Where(c => c.BodyIsProgramText));
        Assert.Null(TextCarrier.At(CobolSourceText.CommentIndicator + " a comment", 0));
        Assert.Contains(@"\" + "uFDD0-" + @"\" + "uFDEF", File.ReadAllText(TestRepo.Within("src/", "src/WiseOwl.Cobol.Frontend/Grammar/Core/CobolLexer.g4")),
            StringComparison.Ordinal);
    }

    /// <summary>The readers' questions, answered by the catalogue alone.</summary>
    [Fact]
    public void TheReadersQuestions()
    {
        var debug = TextCarrier.DebugLine;
        string text = "A.\n" + debug.Text + "DISPLAY X.\nB.";
        Assert.True(debug.HoldsLineAt(text, text.IndexOf("DISPLAY", StringComparison.Ordinal)));
        Assert.False(debug.HoldsLineAt(text, 0));
        Assert.False(debug.HoldsLineAt(text, text.Length - 1));
        Assert.Equal("DISPLAY X.", debug.Strip(debug.Text + "DISPLAY X."));
        Assert.Equal("DISPLAY X.", debug.Strip("DISPLAY X."));
        Assert.Equal("  DISPLAY X.", debug.RemoveFrom("  " + debug.Text + "DISPLAY X."));
        Assert.False(TextCarrier.CommentEntry.IsLine(debug.Text));
    }

    /// <summary>No source file but the catalogue spells a carrier's mark, and none tests for a carrier with a string compare
    /// of its own: each asks <see cref="TextCarrier.IsAt"/>, <see cref="TextCarrier.IsLine"/>, <see cref="TextCarrier.HoldsLineAt"/>,
    /// <see cref="TextCarrier.Strip"/> or <see cref="TextCarrier.At"/>.</summary>
    [Fact]
    public void NoFileButTheCatalogue_SpellsAMarkOrAPrefixTest()
    {
        var mark = new Regex(@"0x[Ff][Dd][Dd][0-9A-Fa-f]|\\u[Ff][Dd][Dd][0-9A-Fa-f]|[" + (char)0xFDD0 + "-" + (char)0xFDEF + "]");
        var ownTest = new Regex(@"(StartsWith|CompareOrdinal|IndexOf|Contains|EndsWith)\s*\([^;]*TextCarrier\s*\.\s*\w+\s*\.\s*Text\b");
        var offenders = TrackedTree.Files(Sources)
            .Select(f => (File: f, Text: File.ReadAllText(TestRepo.Within("src/", f))))
            .Where(f => mark.IsMatch(f.Text) || ownTest.IsMatch(f.Text))
            .Select(f => f.File)
            .ToList();
        Assert.True(offenders.Count == 0,
            "an in-band text carrier is declared and recognized in TextCarrier alone (kb/Work PB6443); these files spell a mark "
            + "or a prefix test of their own: " + string.Join(", ", offenders));
    }
}
