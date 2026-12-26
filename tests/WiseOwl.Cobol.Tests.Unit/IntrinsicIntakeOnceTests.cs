// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using WiseOwl.Cobol.Backend.CSharp;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ A NESTED INTRINSIC CALL IS RENDERED ONCE PER INTAKE, NOT ONCE PER READER. The lane predicates, the wide
/// lane and the chosen arm all read a call's arguments; when each rendered them afresh, a nested call was rendered whole by each
/// reader of its enclosing call and the work multiplied per level: an ABS chain of depth d rendered its leaf 3 * 4^(d-1) times,
/// so the depth-24 chain below was some 2 * 10^14 renders. With one intake per argument node, position and context the chain is
/// linear in its depth. The guard is the size of that work, not a clock: before the memo this compile does not finish.
/// </summary>
public sealed class IntrinsicIntakeOnceTests : WiseOwlCobolTestBase
{
    private const int Depth = 24;

    [Fact]
    public void ADeepNestedChain_Compiles()
    {
        // One nesting per line, so every line stays inside the fixed-form program area.
        const string Margin = "                       ";
        var chain = new StringBuilder();
        for (int i = 0; i < Depth; i++) chain.Append(Margin).Append("FUNCTION ABS (").AppendLine();
        chain.Append(Margin).Append('X').AppendLine();
        for (int i = 0; i < Depth; i++) chain.Append(Margin).Append(')').AppendLine();
        string source = $"""
               IDENTIFICATION DIVISION.
               PROGRAM-ID. INTKONCE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 X PIC S9(3)V99 VALUE -12.25.
               01 R PIC 9(3)V99.
               PROCEDURE DIVISION.
                   COMPUTE R =
            {chain}       DISPLAY R
                   STOP RUN.
            """;
        string dir = Path.Combine(TempDir, "intake");
        Directory.CreateDirectory(dir);
        string srcPath = Path.Combine(dir, "intkonce.cob");
        File.WriteAllText(srcPath, source);
        var result = CompilerDriver.Compile(new CompilerDriver.Options(srcPath, EditionInfo.Of(2023), SourceFormat: TestSourceFormat.Inline), new RoslynBackend());
        Assert.True(result.Success, string.Join("\n", result.Diagnostics.Errors()));
    }
}
