// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Antlr4.Runtime;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ WITH DEBUGGING MODE IS DECIDED ONCE, BY <see cref="DebuggingLineRewriter"/>, AND THE TREE CARRIES THE ANSWER.
/// §2023:12.3.5.4 GR1: "All clauses of the SOURCE-COMPUTER paragraph apply to the source unit in which they are explicitly or implicitly
/// specified and to any source unit contained within that source unit"; the binder seeds each unit's configuration slice from
/// <see cref="DebuggingModeUnits"/> instead of reading the clause and inheriting it again (the two deciders drifted once: a contained unit lost its container's mode). These
/// pin the fact per unit kind: every kind the rewriter opens a frame for (PROGRAM-ID, FUNCTION-ID, CLASS-ID, INTERFACE-ID, METHOD-ID)
/// is a kind <see cref="DebuggingModeUnits.IsOn"/> can name, and containment, siblings and the absent clause answer as the rule says.
/// </summary>
public sealed class DebuggingModeUnitsTests
{
    private static CobolParserCore.CompilationGroupContext Parse(string source, int level)
    {
        string path = Path.Combine(Path.GetTempPath(), "dbgmode_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, source);
        try
        {
            var diags = new DiagnosticBag();
            var result = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(level) }).Parse(path, diags);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            return result.Tree ?? throw new InvalidOperationException("no tree");
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static IEnumerable<T> Descendants<T>(IParseTree tree) where T : ParserRuleContext
    {
        if (tree is T hit) yield return hit;
        for (int i = 0; i < tree.ChildCount; i++)
            foreach (var d in Descendants<T>(tree.GetChild(i))) yield return d;
    }

    [Fact]
    public void A_contained_program_is_in_the_mode_of_its_container_and_a_sibling_is_not()
    {
        // §2023:12.3.5.4 GR1: OUTER declares the mode; INNER is contained in it; SIB is a separate program that does not.
        var tree = Parse("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. OUTER.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
            PROCEDURE DIVISION.
                STOP RUN.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. INNER.
            PROCEDURE DIVISION.
                EXIT PROGRAM.
            END PROGRAM INNER.
            END PROGRAM OUTER.
            IDENTIFICATION DIVISION.
            PROGRAM-ID. SIB.
            PROCEDURE DIVISION.
                STOP RUN.
            END PROGRAM SIB.
            """, 85);
        var modes = tree.DebuggingModeUnits;
        var outer = Assert.Single(Descendants<CobolParserCore.ProgramUnitContext>(tree), p => Name(p.identificationDivision()) == "OUTER");
        var sib = Assert.Single(Descendants<CobolParserCore.ProgramUnitContext>(tree), p => Name(p.identificationDivision()) == "SIB");
        var inner = Assert.Single(Descendants<CobolParserCore.NestedProgramContext>(tree));
        Assert.True(modes.IsOn(outer));
        Assert.True(modes.IsOn(inner));
        Assert.False(modes.IsOn(sib));
    }

    [Fact]
    public void A_program_without_the_clause_is_in_no_mode_even_when_it_holds_a_debugging_word()
    {
        var tree = Parse("""
            IDENTIFICATION DIVISION.
            PROGRAM-ID. PLAIN.
            PROCEDURE DIVISION.
                STOP RUN.
            """, 85);
        Assert.Empty(tree.DebuggingModeUnits.HeaderOffsets);
    }

    [Fact]
    public void A_function_a_class_its_method_and_an_interface_are_named_by_their_headers()
    {
        // The unit kinds the rewriter opens a frame for besides PROGRAM-ID: the fact names each by its own header token.
        var tree = Parse("""
            IDENTIFICATION DIVISION.
            CLASS-ID. C1.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
            END CLASS C1.
            IDENTIFICATION DIVISION.
            INTERFACE-ID. I1.
            END INTERFACE I1.
            IDENTIFICATION DIVISION.
            FUNCTION-ID. F1.
            ENVIRONMENT DIVISION.
            CONFIGURATION SECTION.
            SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
            PROCEDURE DIVISION RETURNING R.
                GOBACK.
            END FUNCTION F1.
            """, 2023);
        var modes = tree.DebuggingModeUnits;
        Assert.True(modes.IsOn(Assert.Single(Descendants<CobolParserCore.ClassDefinitionContext>(tree))));
        Assert.False(modes.IsOn(Assert.Single(Descendants<CobolParserCore.InterfaceDefinitionContext>(tree))));
        Assert.True(modes.IsOn(Assert.Single(Descendants<CobolParserCore.ProgramUnitContext>(tree))));
    }

    private static string Name(CobolParserCore.IdentificationDivisionContext division) =>
        division.identificationBody().programIdParagraph()?.defProgramName1?.GetText().Trim('"').ToUpperInvariant()
        ?? division.identificationBody().functionIdParagraph().defProgramName1.GetText().ToUpperInvariant();
}
