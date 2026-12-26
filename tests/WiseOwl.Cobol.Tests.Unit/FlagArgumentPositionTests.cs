// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Pipeline;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The position the FLAG-85 e and FLAG-NATIVE-ARITHMETIC detectors ask the intrinsic argument schema at counts
/// the arguments the schema declares, not the phrase words of the function's format (TRIM's LEADING, FIND-STRING's LAST and
/// START AFTER, §2023:15.96.2 and §2023:15.37.2): an operand written after one sits at the position its §15.x.2 format numbers it.
/// Asserted on the parse tree, because no flagged function (2002 to 2022) carries a phrase word to show it in a diagnostic.
/// </summary>
public sealed class FlagArgumentPositionTests
{
    [Theory]
    [InlineData("FUNCTION FIND-STRING(A B LAST START AFTER C)", "A=0 B=1 C=2")]
    [InlineData("FUNCTION FIND-STRING(A B C)", "A=0 B=1 C=2")]
    [InlineData("FUNCTION TRIM(A LEADING)", "A=0")]
    [InlineData("FUNCTION TRIM(A TRAILING)", "A=0")]
    [InlineData("FUNCTION MAX(A B C)", "A=0 B=1 C=2")]
    public void ArgumentPosition_CountsNoPhraseWord(string call, string expected)
    {
        var tree = Parse("DISPLAY " + call + ".");
        var found = new List<string>();
        Collect(tree, found);
        Assert.Equal(expected, string.Join(" ", found));
    }

    private static void Collect(IParseTree node, List<string> into)
    {
        if (node is CobolParserCore.FunctionArgumentContext arg && arg.fnArgPhraseWord() is null
            && arg.GetText() is { Length: 1 } name)
            into.Add($"{name}={NativeArithmeticOperations.ArgumentPosition(arg).Position}");
        for (int i = 0; i < node.ChildCount; i++) Collect(node.GetChild(i), into);
    }

    private static IParseTree Parse(string statement)
    {
        string src =
            "IDENTIFICATION DIVISION.\nPROGRAM-ID. PB6648T.\nDATA DIVISION.\nWORKING-STORAGE SECTION.\n" +
            "01 A PIC X(4).\n01 B PIC X(4).\n01 C PIC 9(4).\n" +
            "PROCEDURE DIVISION.\nMAIN.\n    " + statement + "\n    STOP RUN.\n";
        string path = Path.Combine(Path.GetTempPath(), "cn_pb6648_" + Guid.NewGuid().ToString("N")[..8] + ".cob");
        File.WriteAllText(path, src);
        try
        {
            var diags = new DiagnosticBag();
            var tree = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) }).Parse(path, diags).Tree;
            Assert.NotNull(tree);
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics.Select(d => d.ToString())));
            return tree!;
        }
        finally { FileHarness.TryDelete(path); }
    }
}
