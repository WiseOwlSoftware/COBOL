// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using System.Text;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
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
/// ⛔ A LONG STATEMENT COMPILES, OR IS REFUSED WITH THE COMPILER'S OWN DIAGNOSTIC. The standard sets no limit on the operators of an expression (§2023:8.8.1.2) or on
/// the nesting of statements, so 3,000 terms are added as three are, with checking and without it, on every back end; past the compiler's documented limits
/// (docs/manual/user-guide/limits.md) COBOL9743 names the limit. Each compile starts on a thread with the 1 MiB stack of a Windows main thread, where a compiler that recursed on its
/// caller's stack ends the test process. A long program compiles its methods on the threads of the pool on the csharp back end, whose stack is no larger, so the deep
/// expression in one is compiled as it is in a short one (<see cref="ADeepExpressionInALongProgram_IsEvaluated"/>).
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

    /// <summary>Statements whose C# nests as deep as they are long, each ending in R = 3000 in a program that is long besides: its C# is more than
    /// <c>RoslynBackend.ConcurrentBuildSourceLength</c> characters. An overflow of a pool thread's stack ends the process, so nothing but the result can say that there is none.</summary>
    public static TheoryData<string, string> DeepStatements() => new()
    {
        { "sum", "COMPUTE R = T(J) " + Repeat("+ T(J)", 2_999) },
        { "product", "COMPUTE R = 3000 " + Repeat("* T(J)", 2_999) },
        { "power", "COMPUTE R = 3000 * (T(J) " + Repeat("** T(J)", 2_999) + ")" },
        { "ADD", "ADD " + Repeat("T(J)", 3_000) + " GIVING R" },
        { "condition", "IF T(J) " + Repeat("+ T(J)", 2_999) + " = 3000 MOVE 3000 TO R END-IF" },
        { "boolean", "COMPUTE B = B " + Repeat("B-XOR B", 3_000) + " IF B = B\"1\" MOVE 3000 TO R END-IF" },
    };

    [Theory]
    [MemberData(nameof(DeepStatements))]
    public void ADeepExpressionInALongProgram_IsEvaluated(string what, string statement)
    {
        string source = ">>TURN EC-ALL CHECKING ON\n" + Head.Replace("01 R PIC 9(6).", "01 R PIC 9(6).\n01 B PIC 1 USAGE BIT VALUE B\"1\".", StringComparison.Ordinal)
            + statement + "\n" + Repeat("ADD 1 TO J\nMOVE 1 TO J, T(J)\n", 300) + "\nDISPLAY R\nSTOP RUN.\n";
        var result = Compile(source, "csharp", 2023);
        Assert.True(result.Success, what + ": " + string.Join('\n', result.Diagnostics.Errors()));
        Assert.True(new FileInfo(Path.ChangeExtension(result.OutputDll!, ".g.cs")).Length > RoslynBackend.ConcurrentBuildSourceLength * 5 / 4, "the program is not long");
        Assert.Equal((true, "003000", ""), RunAssembly(result.OutputDll));
    }

    /// <summary>Every construct that nests counts: operators, calls, parentheses, blocks, and the ELSE IFs of one chain.</summary>
    [Theory]
    [InlineData("", " + 1")]
    [InlineData("", " && true")]
    [InlineData("F(", ")")]
    [InlineData("(", ")")]
    [InlineData("() => ", "")]
    public void TheDepthOfAText_IsThatOfItsDeepestNode(string open, string close)
    {
        SyntaxNode Text(int levels) => CSharpSyntaxTree.ParseText("class C { object X = " + string.Concat(Enumerable.Repeat(open, levels)) + "1"
            + string.Concat(Enumerable.Repeat(close, levels)) + "; }").GetRoot();
        Assert.False(RoslynBackend.NestsDeeperThan(Text(10), 60));
        Assert.True(RoslynBackend.NestsDeeperThan(Text(100), 100));
    }

    [Theory]
    [InlineData("if (a) { } else ", "{ }")]
    [InlineData("if (a) { ", "", " }")]
    [InlineData("try { ", "", " } finally { }")]
    public void TheDepthOfStatements_IsThatOfTheirDeepestNode(string open, string inner, string close = "")
    {
        SyntaxNode Text(int levels) => CSharpSyntaxTree.ParseText("class C { void M() { " + string.Concat(Enumerable.Repeat(open, levels)) + inner
            + string.Concat(Enumerable.Repeat(close, levels)) + " } }").GetRoot();
        Assert.False(RoslynBackend.NestsDeeperThan(Text(10), 60));
        Assert.True(RoslynBackend.NestsDeeperThan(Text(100), 100));
    }

    /// <summary>A short text is compiled on one thread, a long one on several, and a long one that nests deeper than their stack holds on one.</summary>
    [Fact]
    public void ALongText_IsCompiledOnSeveralThreadsUnlessItNestsDeep()
    {
        string field = "int F = 1" + string.Concat(Enumerable.Repeat(" + 1", 20)) + ";\n";
        string Class(string body) => "class C {\n" + body + "}\n";
        string deep = "object D = " + string.Concat(Enumerable.Repeat("(", RoslynBackend.PoolThreadDepth)) + "1" + string.Concat(Enumerable.Repeat(")", RoslynBackend.PoolThreadDepth)) + ";\n";
        string many = string.Concat(Enumerable.Repeat(field, RoslynBackend.ConcurrentBuildSourceLength / field.Length + 1));
        Assert.False(RoslynBackend.CompilesOnSeveralThreads(CSharpSyntaxTree.ParseText(Class(field))));
        Assert.True(RoslynBackend.CompilesOnSeveralThreads(CSharpSyntaxTree.ParseText(Class(many))));
        Assert.False(RoslynBackend.CompilesOnSeveralThreads(CSharpSyntaxTree.ParseText(Class(many + deep))));
        Assert.False(RoslynBackend.CompilesOnSeveralThreads(CSharpSyntaxTree.ParseText(Class(deep + many))));
    }

    public static TheoryData<string, string, int> TextsPastALimit() => new()
    {
        // what is too long, the statement, the limit that the message names
        { "operators", "COMPUTE R = 1 " + Repeat("+ 1", SourceLimits.Operators + 1), SourceLimits.Operators },
        { "operators in parentheses", "COMPUTE R = (1 " + Repeat("+ 1", SourceLimits.Operators / 2) + ") * (1 " + Repeat("+ 1", SourceLimits.Operators / 2) + ")", SourceLimits.Operators },
        { "logical operators", "IF J = 1 " + Repeat("OR J = 1", SourceLimits.Operators + 1) + " CONTINUE END-IF", SourceLimits.Operators },
        { "operands", "ADD " + Repeat("J", SourceLimits.Operators) + " GIVING R", SourceLimits.Operators },
        { "operands with TO", "ADD " + Repeat("J", SourceLimits.Operators - 1) + " TO R R", SourceLimits.Operators },
        { "operands of SUBTRACT", "SUBTRACT " + Repeat("J", SourceLimits.Operators - 1) + " FROM R GIVING R", SourceLimits.Operators },
        { "arguments", "CALL \"SUBP\" USING " + Repeat("J", SourceLimits.Operators + 1), SourceLimits.Operators },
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

    /// <summary>The runtime runs no method of more than 8,192 parameters, so a definition of more formal parameters than its .NET method can have is refused, never compiled into a program that ends when
    /// the method is called.</summary>
    [Theory]
    [InlineData("PROGRAM-ID. SUBP.", "END PROGRAM SUBP.", SourceLimits.Operators)]
    [InlineData("FUNCTION-ID. SUBP.", "END FUNCTION SUBP.", SourceLimits.Operators)]
    [InlineData("CLASS-ID. CLS.\nFACTORY.\nPROCEDURE DIVISION.\nMETHOD-ID. M.", "END METHOD M.\nEND FACTORY.\nEND CLASS CLS.", SourceLimits.MethodParameters)]
    public void MoreFormalParametersThanAMethodHas_AreRefusedWithTheLimit(string head, string end, int limit)
    {
        string names = string.Join('\n', Enumerable.Range(1, limit + 1).Select(i => $"L{i}"));
        string items = string.Join('\n', Enumerable.Range(1, limit + 1).Select(i => $"01 L{i} PIC X."));
        var result = Compile($"{head}\nDATA DIVISION.\nLINKAGE SECTION.\n{items}\n01 R PIC X.\nPROCEDURE DIVISION USING {names} RETURNING R.\nP1.\nGOBACK.\n{end}\n", "srm", 2023);
        var error = Assert.Single(result.Diagnostics.Errors());
        Assert.Equal("COBOL9743", error.Code);
        Assert.Contains(limit.ToString(CultureInfo.InvariantCulture), error.ToString(), StringComparison.Ordinal);
    }
}
