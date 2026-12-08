// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The C# printer's exception region (kb/Work PB6902 review R1-2; <c>CSharpStmtPrinter</c>'s <c>Try</c> and <c>Rethrow</c> arms, checker rule B6): every spelling the arm has, a
/// catch with a variable, one with a filter, one with neither, a rethrow and a finally, prints as the C# a reader expects, and a region the checker passes is C# that Roslyn
/// compiles with no error. The defects B6 refuses are held to Roslyn's errors in <c>EmitDeclarationRulesTests.EachExceptionRegionDefect_IsTheErrorCSharpReports</c>.
/// </summary>
public sealed class ExceptionRegionPrinterTests
{
    private static readonly EmitType InvalidOperation = new RuntimeType(new TypeRef("System.Runtime", "System", "InvalidOperationException", 0));

    private static List<string> Lines(string text) => [.. text.Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0)];

    [Fact]
    public void ACatchWithAVariableAndAFilter_AnotherWithAVariable_AndAFinally_PrintEachPart_AndCompile()
    {
        var module = Wrap(b =>
        {
            var e = b.NewLocal("e", InvalidOperation);
            var any = b.NewLocal("any", ExceptionT);
            return b.Block(b.Try(b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "try")))),
                [
                    b.Catch(InvalidOperation, e, b.Constant(Bool, true), b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "caught"))))),
                    b.Catch(ExceptionT, any, null, b.Block(b.Rethrow())),
                ],
                b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "finally"))))));
        });
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        var lines = Lines(text);
        int at = lines.IndexOf("try");
        Assert.True(at >= 0, text);
        Assert.Equal(
            [
                "try", "{", "global::System.Console.WriteLine(\"try\");", "}",
                "catch (global::System.InvalidOperationException e) when (true)", "{", "global::System.Console.WriteLine(\"caught\");", "}",
                "catch (global::System.Exception any)", "{", "throw;", "}",
                "finally", "{", "global::System.Console.WriteLine(\"finally\");", "}",
            ],
            lines.Skip(at).Take(16));
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>A catch with neither a variable nor a filter prints its type alone; a catch after a FILTERED catch of a base type is reachable (the filter may decline), so B6
    /// passes it and C# compiles it.</summary>
    [Fact]
    public void ACatchWithNeitherVariableNorFilter_PrintsItsTypeAlone_AndACatchAfterAFilteredBaseIsReachable()
    {
        var module = Wrap(b => b.Block(b.Try(b.Block(),
        [
            b.Catch(ExceptionT, null, b.Constant(Bool, false), b.Block()),
            b.Catch(InvalidOperation, null, null, b.Block()),
        ])));
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("catch (global::System.Exception) when (false)", Lines(text));
        Assert.Contains("catch (global::System.InvalidOperationException)", Lines(text));
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>A rethrow in a catch nested inside a finally is legal (the catch is nearer than the finally), and so is a finally with no catch.</summary>
    [Fact]
    public void ARethrowInACatchInsideAFinally_AndAFinallyAlone_AreSound()
    {
        var module = Wrap(b => b.Block(b.Try(b.Block(), [], b.Block(b.Try(b.Block(), [b.Catch(ExceptionT, null, null, b.Block(b.Rethrow()))])))));
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("throw;", Lines(text));
        Assert.Empty(CSharpErrors(text));
    }
}
