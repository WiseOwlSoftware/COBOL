// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ ONE GROUP, TWO READINGS, ONE ANSWER. A parameterized definition published to the external repository is
/// re-parsed from its recorded text (<see cref="FragmentParse.ParseUnit"/>, DESIGN-external-repository §10.5), and that re-parse must
/// read every word as the defining group's own parse did: the §2023:8.9 gate loop frees a word from a round's offending tokens, and
/// which tokens a round reports is its error recovery's, so the two readings agree only while they run the one whole-group pass
/// (<see cref="CobolTokenStream.ParsePass"/>). Each case parses one free-form group through the front end and through
/// <see cref="FragmentParse.ParseUnit"/> and asserts the same tree shape and the same token decisions; each case frees a word (a data-name, an
/// index-name, a paragraph-name), so the gate loop's re-parse is exercised. The structural half of the rule, that no second
/// copy of the pass exists, is <see cref="ReservationGateParseEntryDriftTests"/>.
/// </summary>
public sealed class GroupParseAgreementDriftTests
{
    /// <summary>A word §2023:8.9 reserves from 2014 on, declared at 2002 as a data-name (the declaration-slot arm of the gate).</summary>
    private const string DeclaredInADefinitionSlot = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6253-A.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 FUNCTION-POINTER PIC X.
        PROCEDURE DIVISION.
            MOVE "A" TO FUNCTION-POINTER
            DISPLAY FUNCTION-POINTER
            GOBACK.
        END PROGRAM PB6253-A.
        """;

    /// <summary>The same word as an index-name and a subscript.</summary>
    private const string DeclaredAsAnIndexName = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6253-B.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 T.
           05 E PIC X OCCURS 3 INDEXED BY FUNCTION-POINTER.
        PROCEDURE DIVISION.
            SET FUNCTION-POINTER TO 1
            DISPLAY E (FUNCTION-POINTER)
            GOBACK.
        END PROGRAM PB6253-B.
        """;

    /// <summary>A statement verb §2023:8.9 reserves only in 2023, written at 2002 as a paragraph and its PERFORM.</summary>
    private const string PerformedAsAParagraph = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. PB6253-C.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 X PIC 9.
        PROCEDURE DIVISION.
        MAIN-PARA.
            PERFORM COMMIT
            GOBACK.
        COMMIT.
            DISPLAY X.
        END PROGRAM PB6253-C.
        """;

    [Theory]
    [InlineData(nameof(DeclaredInADefinitionSlot))]
    [InlineData(nameof(DeclaredAsAnIndexName))]
    [InlineData(nameof(PerformedAsAParagraph))]
    public void TheFrontEndAndTheSkeletonReParse_ReadOneGroupAlike(string name)
    {
        string source = name switch
        {
            nameof(DeclaredInADefinitionSlot) => DeclaredInADefinitionSlot,
            nameof(DeclaredAsAnIndexName) => DeclaredAsAnIndexName,
            _ => PerformedAsAParagraph,
        };
        string word = name == nameof(PerformedAsAParagraph) ? "COMMIT" : "FUNCTION-POINTER";
        const int Level = 2002;
        string path = Path.Combine(Path.GetTempPath(), $"pb6253_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var frontEnd = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, DialectLevel = Level }).Parse(path, diags).Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            Assert.NotNull(frontEnd);
            var reParse = FragmentParse.ParseUnit(source, EditionInfo.Of(Level), CobolWordsMap.Empty);
            Assert.NotNull(reParse);

            // The case reaches the gate loop's re-parse: it frees the word, or the agreement below is vacuous.
            Assert.Contains(word, frontEnd.TokenRetypes.FreedReservedWords);
            Assert.Equal(frontEnd.TokenRetypes.FreedReservedWords.Order(StringComparer.Ordinal),
                reParse.TokenRetypes.FreedReservedWords.Order(StringComparer.Ordinal));
            Assert.Equal(frontEnd.TokenRetypes.KeptKeywords.Order(), reParse.TokenRetypes.KeptKeywords.Order());
            Assert.Equal(Shape(frontEnd), Shape(reParse));
        }
        finally { FileHarness.TryDelete(path); }
    }

    /// <summary>The tree's shape: one line a node, a rule by its name, a terminal by its token type and text, indented by depth.</summary>
    internal static string Shape(IParseTree tree)
    {
        var text = new StringBuilder();
        var work = new Stack<(IParseTree Node, int Depth)>();
        work.Push((tree, 0));
        while (work.TryPop(out var item))
        {
            text.Append(' ', item.Depth * 2);
            if (item.Node is ITerminalNode { Symbol: { } symbol })
            {
                text.Append(item.Node is IErrorNode ? "ERROR " : "").Append(symbol.Type).Append(' ').Append(symbol.Text).Append('\n');
                continue;
            }
            text.Append(CobolParserCore.ruleNames[((ParserRuleContext)item.Node).RuleIndex]).Append('\n');
            for (int i = item.Node.ChildCount - 1; i >= 0; i--) work.Push((item.Node.GetChild(i), item.Depth + 1));
        }
        return text.ToString();
    }
}
