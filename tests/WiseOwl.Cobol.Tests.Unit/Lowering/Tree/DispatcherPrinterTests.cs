// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// The C# printer's dispatcher arms (kb/Work PB6906; <c>CSharpStmtPrinter</c>'s <c>Switch</c> and <c>Label</c> arms, <c>CSharpDeclPrinter</c>'s parameter array; checker rules
/// B7, B8 and D12): a section that completes prints its <c>break;</c> and one that transfers control prints none, a label prints as <c>name: ;</c>, a parameter array as
/// <c>params</c>, and what the checker passes is C# that Roslyn compiles with no error. The defects the rules refuse are held to Roslyn's errors in
/// <c>EmitDeclarationRulesTests.EachDispatcherDefect_IsTheErrorCSharpReports</c>.
/// </summary>
public sealed class DispatcherPrinterTests
{
    private static List<string> Lines(string text) => [.. text.Split('\n').Select(l => l.Trim()).Where(l => l.Length > 0)];

    /// <summary>The dispatcher's shape: a loop over a switch whose first section falls into the next pc (it completes: <c>break;</c>), whose second goes to the label after
    /// the switch (it does not complete: no <c>break;</c>, which C# would call unreachable), whose third returns, and whose default stops the loop.</summary>
    [Fact]
    public void ASwitchOfSectionsThatCompleteOrNot_AndALabel_PrintAsTheDispatcher_AndCompile()
    {
        var module = Wrap(b =>
        {
            var pc = b.NewLocal("pc", Int);
            var done = b.NewLabel("done");
            EmitExpr Pc() => b.Load(b.LocalAt(pc));
            EmitStmt SetPc(int value) => b.Do(b.Store(b.LocalAt(pc), b.Constant(Int, value)));
            return b.Block(
                b.LocalDecl(pc, b.Constant(Int, 0)),
                b.While(b.Binary(BinaryOp.Less, Pc(), b.Constant(Int, 3)), b.Block(
                    b.Switch(Pc(),
                    [
                        b.Section([0], b.Block(SetPc(1))),
                        b.Section([1], b.Block(SetPc(2), b.Goto(done))),
                        b.Section([2, 7], b.Block(b.Return(Pc()))),
                    ], b.Block(SetPc(3))),
                    b.Label(done))),
                b.Return(Pc()));
        }, ret: Int);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        var lines = Lines(text);
        int at = lines.IndexOf("switch (pc)");
        Assert.True(at >= 0, text);
        Assert.Equal(
            [
                "switch (pc)", "{",
                "case 0:", "{", "pc = 1;", "break;", "}",
                "case 1:", "{", "pc = 2;", "goto done;", "}",
                "case 2:", "case 7:", "{", "return pc;", "}",
                "default:", "{", "pc = 3;", "break;", "}",
                "}",
                "done: ;",
            ],
            lines.Skip(at).Take(24));
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>Two values of one runtime enum compare as their underlying integers (kb/Work PB6906: <c>__dbgCause == DebugCause.StartProgram</c>): the checker passes it and C#
    /// compiles it; two values of a runtime type that is no enum are still refused, since C# binds their <c>op_Equality</c>.</summary>
    [Fact]
    public void TwoValuesOfARuntimeEnum_CompareAsIntegers_AndARuntimeClassDoesNot()
    {
        var cause = RuntimeRefs.Types.DebugCause;
        var module = Wrap(b => b.Block(b.Return(b.Binary(BinaryOp.Equal, b.Constant(cause, 1), b.Constant(cause, 2)))), ret: Bool);
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
        var item = RuntimeRefs.Types.DebugItem;
        var refused = Wrap(b => b.Block(b.Return(b.Binary(BinaryOp.Equal, b.Default(item), b.Default(item)))), ret: Bool);
        Assert.NotEmpty(EmitTreeChecker.Check(refused));
    }

    /// <summary>A parameter array prints as <c>params</c>, last, with no default; the checker passes it and C# compiles it.</summary>
    [Fact]
    public void AParameterArray_PrintsAsParams_AndCompiles()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Display);
        var method = MethodOf(b, "Run", Int, parameters: [ParamOf(b, "first", Int), b.Stamp(new ParameterDecl("rest", new ArrayType(Long), Nullability.Oblivious, null, IsParams: true))]);
        var module = new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "Prog", methods: [method])], [])));
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("Run(int first, params long[] rest)", text);
        Assert.Empty(CSharpErrors(text));
    }
}
