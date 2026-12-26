// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using WiseOwl.Cobol.Backend.Cil.Cecil;
using WiseOwl.Cobol.Backend.Cil.Srm;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ A LONG STATEMENT COMPILES, OR IS REFUSED WITH THE COMPILER'S OWN DIAGNOSTIC (kb/Work PB9229). The standard sets no limit on the operators of an expression (§2023:8.8.1.2) or on
/// the nesting of statements, so 3,000 terms are added as three are, with checking and without it, on every back end; past the compiler's documented limits
/// (docs/manual/user-guide/limits.md) COBOL9743 names the limit. Each compile starts on a thread with the 1 MiB stack of a Windows main thread, where a compiler that recursed on its
/// caller's stack ends the test process.
/// </summary>
public sealed class LongExpressionTests : WiseOwlCobolTestBase
{
    private const string Head = """
        IDENTIFICATION DIVISION.
        PROGRAM-ID. LONGEXPR.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 TB.
           05 T PIC 9 OCCURS 10 VALUE 1.
        01 J PIC 9 VALUE 2.
        01 R PIC 9(6).
        PROCEDURE DIVISION.
        MAIN-P.

        """;

    private static string Repeat(string part, int count)
    {
        var text = new StringBuilder();
        for (int i = 0; i < count; i++) text.Append(part).Append(i % 8 == 7 ? '\n' : ' ');
        return text.ToString();
    }

    private CompilerDriver.Result Compile(string source, string backEnd, int edition)
    {
        string path = Path.Combine(TempDir, "longexpr.cob");
        File.WriteAllText(path, source);
        CodeGenBackend back = backEnd switch { "srm" => new SrmBackend(), "cecil" => new CecilBackend(), _ => new RoslynBackend() };
        CompilerDriver.Result? result = null;
        var caller = new Thread(() => result = CompilerDriver.Compile(
            new CompilerDriver.Options(path, EditionInfo.Of(edition), Path.Combine(TempDir, "longexpr.dll"), SourceFormat: InitialReferenceFormat.Free), back), maxStackSize: 1 << 20);
        caller.Start();
        caller.Join();
        return result!;
    }

    public static TheoryData<string, int, bool, string> LongStatements()
    {
        // each adds 3,000 ones, or tests that their sum is 3,000
        string[] statements =
        [
            "COMPUTE R = T(J) " + Repeat("+ T(J)", 2_999),
            "ADD " + Repeat("T(J)", 3_000) + " GIVING R",
            "IF T(J) " + Repeat("+ T(J)", 2_999) + " = 3000 MOVE 3000 TO R END-IF",
        ];
        var data = new TheoryData<string, int, bool, string>();
        foreach (string statement in statements)
            foreach (string backEnd in (string[])["csharp", "srm", "cecil"])
            {
                data.Add(backEnd, 2023, true, statement);
                data.Add(backEnd, 85, false, statement);
            }
        data.Add("csharp", 2002, true, statements[0]);
        data.Add("srm", 2014, true, statements[0]);
        return data;
    }

    [Theory]
    [MemberData(nameof(LongStatements))]
    public void ThreeThousandTerms_AreAdded(string backEnd, int edition, bool checking, string statement)
    {
        string source = (checking ? ">>TURN EC-ALL CHECKING ON\n" : "") + Head + statement + "\nDISPLAY R\nSTOP RUN.\n";
        var result = Compile(source, backEnd, edition);
        Assert.True(result.Success, string.Join('\n', result.Diagnostics.Errors()));
        Assert.Equal((true, "003000", ""), RunAssembly(result.OutputDll));
    }

    public static TheoryData<string, string, int> TextsPastALimit() => new()
    {
        // what is too long, the statement, the limit that the message names
        { "operators", "COMPUTE R = 1 " + Repeat("+ 1", SourceLimits.Operators + 1), SourceLimits.Operators },
        { "operators in parentheses", "COMPUTE R = (1 " + Repeat("+ 1", SourceLimits.Operators / 2) + ") * (1 " + Repeat("+ 1", SourceLimits.Operators / 2) + ")", SourceLimits.Operators },
        { "logical operators", "IF J = 1 " + Repeat("OR J = 1", SourceLimits.Operators + 1) + " CONTINUE END-IF", SourceLimits.Operators },
        { "operands", "ADD " + Repeat("J", SourceLimits.Operators + 1) + " GIVING R", SourceLimits.Operators },
        { "parentheses", "COMPUTE R = " + Repeat("(", SourceLimits.Nesting + 1) + "1" + Repeat(")", SourceLimits.Nesting + 1), SourceLimits.Nesting },
        { "statements", Repeat("IF J = 2", SourceLimits.Nesting + 1) + " CONTINUE " + Repeat("END-IF", SourceLimits.Nesting + 1), SourceLimits.Nesting },
    };

    [Theory]
    [MemberData(nameof(TextsPastALimit))]
    public void ATextPastALimit_IsRefusedWithTheLimit(string what, string statement, int limit)
    {
        var result = Compile(Head + statement + "\nSTOP RUN.\n", "srm", 85);
        Assert.Equal(CompilerDriver.Outcome.FrontendError, result.Status);
        var error = Assert.Single(result.Diagnostics.Errors());
        Assert.True(error.Code == "COBOL9743", $"{what}: {error}");
        Assert.Contains(limit.ToString(CultureInfo.InvariantCulture), error.ToString(), StringComparison.Ordinal);
    }
}
