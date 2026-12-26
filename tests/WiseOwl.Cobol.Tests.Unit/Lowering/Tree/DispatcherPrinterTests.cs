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

    /// <summary>A checked narrowing prints as C#'s checked conversion, which throws on a value outside the type as the IL conversion does, and its operand's arithmetic stays unchecked.</summary>
    [Fact]
    public void ACheckedNarrowing_PrintsChecked_AndItsOperandStaysUnchecked()
    {
        var module = Wrap(b => b.Block(b.Return(b.Convert(b.Binary(BinaryOp.Add, b.Constant(Long, 1L), b.Constant(Long, 2L)), Int, ConversionKind.NumericNarrowChecked))), ret: Int);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Contains("checked((int)unchecked(", text, StringComparison.Ordinal);
        Assert.Empty(CSharpErrors(text));
    }

    /// <summary>The goto rules are held to C#: each jump the checker refuses prints as C# that Roslyn refuses with the error named, a goto into a
    /// nested block and one from a switch section to a label of another section (CS0159: the label is not in scope), and one out of a finally (CS0157). The checker reports
    /// each by its own message.</summary>
    [Theory]
    [InlineData("into a nested block", "names no label of an enclosing block", "CS0159")]
    [InlineData("into another switch section", "names no label of an enclosing block", "CS0159")]
    [InlineData("out of a finally", "leaves a finally block", "CS0157")]
    public void EachGotoTheCheckerRefuses_IsTheErrorCSharpReports(string jump, string finding, string error)
    {
        var module = Wrap(b =>
        {
            var target = b.NewLabel("target");
            return jump switch
            {
                "into a nested block" => b.Block(b.Goto(target), b.If(b.Constant(Bool, true), b.Block(b.Label(target)))),
                "into another switch section" => b.Block(b.Switch(b.Constant(Int, 1),
                    [b.Section([1], b.Block(b.Goto(target))), b.Section([2], b.Block(b.Label(target)))])),
                "out of a finally" => b.Block(b.Try(b.Block(), [], b.Block(b.Goto(target))), b.Label(target)),
                _ => throw new ArgumentOutOfRangeException(nameof(jump)),
            };
        });
        var findings = EmitTreeChecker.Check(module);
        Assert.Contains(findings, f => f.Message.Contains(finding, StringComparison.Ordinal));
        Assert.Contains(error, CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>A goto out of a lambda's body to a label of the method that holds it is refused (C# CS0159: a lambda's labels are its own), and the block-bodied lambda the C#
    /// printer writes for it (kb/Work PB6912) is the C# Roslyn refuses with that error.</summary>
    [Fact]
    public void AGotoOutOfALambda_IsRefused_AndSoIsItsCSharp()
    {
        var action = new RuntimeType(new TypeRef("System.Runtime", "System", "Action", 0));
        var module = Wrap(b =>
        {
            var target = b.NewLabel("target");
            return b.Block(b.LocalDecl(b.NewLocal("f", action), b.Lambda(null, [], b.Block(b.Goto(target)), action, isStatic: true)), b.Label(target));
        });
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains("goto 'target' names no label of an enclosing block", StringComparison.Ordinal));
        Assert.Contains("CS0159", CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>The sound counterpart: a goto from a switch section to a label after the switch (the dispatcher's <c>goto __xfer;</c>), and one out of a try body, compile clean.</summary>
    [Fact]
    public void AGotoOutOfASwitchSectionOrATryBody_IsClean_AndCompiles()
    {
        var module = Wrap(b =>
        {
            var after = b.NewLabel("after");
            var done = b.NewLabel("done");
            return b.Block(
                b.Switch(b.Constant(Int, 1), [b.Section([1], b.Block(b.Goto(after)))]),
                b.Label(after),
                b.Try(b.Block(b.Goto(done)), [], b.Block()),
                b.Label(done));
        });
        Assert.Empty(EmitTreeChecker.Check(module));
        Assert.Empty(CSharpErrors(PrintDeclared(module)));
    }

    /// <summary>The USE file-name tier's shape (kb/Work PB6908): a string switch whose sections are reached by a constant (<c>case "F":</c>) or a guard over a field
    /// (<c>case var _ when s == key:</c>, an object's file key), each body a selection scope <c>{ var u = …; try { … } finally { … } }</c>. A body whose try returns cannot
    /// complete, so it prints no <c>break;</c>; one whose try stores completes, so it does; string's <c>==</c> and <c>!=</c> print as the operators, and a null test as <c>is null</c> or <c>is not null</c>. It checks clean and compiles.</summary>
    [Fact]
    public void AStringSwitchOfConstantAndGuardCases_PrintsItsLabelsInOrder_AndCompiles()
    {
        var prog = new ModuleType("Prog");
        var key = new FieldRef(prog, "key", Str, false);
        var module = Wrap(b =>
        {
            var s = b.NewLocal("s", Str);
            var sel = b.NewLocal("sel", Int);
            EmitExpr S() => b.Load(b.LocalAt(s));
            EmitExpr Key() => b.Load(b.FieldAt(b.Load(b.ThisAt(prog)), key));
            Block Scoped(EmitStmt inner) => b.Block(b.Try(b.Block(inner), [], b.Block(b.Do(b.Call(WriteLine, null, b.Constant(Str, "end"))))));
            return b.Block(
                b.LocalDecl(s, b.Constant(Str, "F")),
                b.LocalDecl(sel, b.Constant(Int, 0)),
                b.StringSwitch(S(),
                [
                    b.StringSection(["F"], Scoped(b.Return(b.Constant(Int, 1)))),
                    b.StringSection([b.GuardCase(b.Call(RuntimeRefs.String.op_Equality, null, S(), Key()))], Scoped(b.Do(b.Store(b.LocalAt(sel), b.Constant(Int, 2))))),
                ]),
                b.If(b.Logical(LogicalOp.AndAlso, b.IsNull(S(), negated: true), b.Call(RuntimeRefs.String.op_Inequality, null, S(), Key())), b.Block(b.Return(b.Load(b.LocalAt(sel))))),
                b.If(b.IsNull(S()), b.Block(b.Return(b.Constant(Int, 3)))),
                b.Return(b.Constant(Int, 0)));
        }, ret: Int, fields: b => [FieldOf(b, "key", Str)]);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        var lines = Lines(text);
        int at = lines.IndexOf("switch (s)");
        Assert.True(at >= 0, text);
        Assert.Equal(
            [
                "switch (s)", "{",
                "case \"F\":", "{", "try", "{", "return 1;", "}", "finally", "{", "global::System.Console.WriteLine(\"end\");", "}", "}",
                "case var _ when s == key:", "{", "try", "{", "sel = 2;", "}", "finally", "{", "global::System.Console.WriteLine(\"end\");", "}", "break;", "}",
                "}",
                "if ((s is not null) && (s != key))",
            ],
            lines.Skip(at).Take(27));
        Assert.Empty(CSharpErrors(text));
    }
}
