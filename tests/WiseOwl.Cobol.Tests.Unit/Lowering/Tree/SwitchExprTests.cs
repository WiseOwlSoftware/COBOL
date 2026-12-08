// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE SWITCH EXPRESSION, THE LAMBDA OF AN EXPRESSION AND THE NULLABLE TYPE ARGUMENT (kb/Work PB6882, plan r2 P2 step 2a): the general shapes a table's initial content from its occurrence runs (kb/Work PB1722) is written with. A switch
/// expression is not a chain of <see cref="Conditional"/> (another IL), so it is a node: a subject, arms of a pattern and a value, and a discard. The C# printer prints a lambda whose body is the one value it returns
/// expression-bodied, and a type argument annotated as possibly null with its <c>?</c>; the checker holds a pattern to the subject's type and an ordering operator.
/// </summary>
public sealed class SwitchExprTests
{
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Str = new(Primitive.String);

    private static string Print(EmitExpr node) => CSharpExprPrinter.OutsideAnyType.Print(node);

    /// <summary><c>CobolTable.Fill&lt;T&gt;(n, static (int p) =&gt; p switch { &lt;= 2 =&gt; a, _ =&gt; b })</c>, the shape an occurrence run composes: a static lambda over a switch of relational patterns.</summary>
    [Fact]
    public void ATableFill_IsALambdaOverARelationalSwitch()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        var parameter = b.Stamp(new ParameterDecl("__o0", Int, Nullability.Oblivious, null));
        var at = b.Load(b.ParamAt(0, "__o0", Int));
        var body = b.SwitchExpr(at, [b.SwitchArm(b.RelationalPattern(BinaryOp.LessOrEqual, b.Constant(Int, 2)), b.Constant(Str, "A"))], b.Constant(Str, "B"));
        var lambda = b.Lambda(null, [parameter], b.Block(b.Return(body)), new GenericInstance(RuntimeRefs.Types.Func_2, [Int, Str]), isStatic: true);
        var fill = b.Call(new MethodInstance(RuntimeRefs.CobolTable.Fill, [Str]), null, b.Constant(Int, 5), lambda);
        Assert.Equal("CobolTable.Fill<string>(5, static (int __o0) => __o0 switch { <= 2 => \"A\", _ => \"B\" })", Print(fill));
    }

    /// <summary>A conjunction of two relational patterns is a range, and a constant pattern selects one value.</summary>
    [Fact]
    public void ThePatterns_PrintAsCSharpPatterns()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        var switching = b.SwitchExpr(b.Binary(BinaryOp.Remainder, b.Load(b.ParamAt(0, "p", Int)), b.Constant(Int, 2)),
            [b.SwitchArm(b.AndPattern(b.RelationalPattern(BinaryOp.GreaterOrEqual, b.Constant(Int, 1)), b.RelationalPattern(BinaryOp.Less, b.Constant(Int, 3))), b.Constant(Str, "a")),
             b.SwitchArm(b.ConstantPattern(b.Constant(Int, 0)), b.Constant(Str, "b"))], b.Constant(Str, "c"));
        var parameter = b.Stamp(new ParameterDecl("p", Int, Nullability.Oblivious, null));
        var lambda = b.Lambda(null, [parameter], b.Block(b.Return(switching)), new GenericInstance(RuntimeRefs.Types.Func_2, [Int, Str]), isStatic: false);
        Assert.Equal("(int p) => (p % 2) switch { >= 1 and < 3 => \"a\", 0 => \"b\", _ => \"c\" }", Print(lambda));
    }

    /// <summary>An object reference's element is a type argument annotated as possibly null: the metadata the generated code states.</summary>
    [Fact]
    public void ANullableTypeArgument_PrintsItsAnnotation()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Tables);
        var account = new NullableType(new ModuleType("Account"));
        var parameter = b.Stamp(new ParameterDecl("__o0", Int, Nullability.Oblivious, null));
        var lambda = b.Lambda(null, [parameter], b.Block(b.Return(b.Constant(account, null))), new GenericInstance(RuntimeRefs.Types.Func_2, [Int, account]), isStatic: true);
        Assert.Equal("CobolTable.Fill<Account?>(2, static (int __o0) => null)", Print(b.Call(new MethodInstance(RuntimeRefs.CobolTable.Fill, [account]), null, b.Constant(Int, 2), lambda)));
        Assert.Equal("this:Account?", EmitTypeText.Format(account));
    }

    private static EmitModule Switching(Func<EmitBuilder, EmitExpr> expression, EmitType type)
    {
        var parameters = ImmutableArray.Create(new ParameterDecl("p", type, Nullability.Oblivious, null) { Origin = EmitFamily.Tables });
        return Wrap(b => b.Block(Use(b, expression(b))), parameters: parameters);
    }

    private static void AssertFinding(EmitModule module, string fragment)
    {
        var findings = EmitTreeChecker.Check(module);
        Assert.True(findings.Any(f => f.Message.Contains(fragment, StringComparison.Ordinal)), $"expected a finding containing '{fragment}', got: {string.Join(" | ", findings)}");
    }

    /// <summary>The checker's rules for a switch expression: an integer subject, constants of its type, an ordering operator, one value type.</summary>
    [Fact]
    public void ASwitchExpression_IsCheckedByItsRules()
    {
        EmitExpr Sound(EmitBuilder b) => b.SwitchExpr(b.Load(b.ParamAt(0, "p", Int)),
            [b.SwitchArm(b.AndPattern(b.RelationalPattern(BinaryOp.GreaterOrEqual, b.Constant(Int, 1)), b.RelationalPattern(BinaryOp.Less, b.Constant(Int, 3))), b.Constant(Str, "a")),
             b.SwitchArm(b.ConstantPattern(b.Constant(Int, 5)), b.Constant(Str, "b"))], b.Constant(Str, "c"));
        Assert.Empty(EmitTreeChecker.Check(Switching(Sound, Int)));

        AssertFinding(Switching(b => b.SwitchExpr(b.Load(b.ParamAt(0, "p", Int)), [b.SwitchArm(b.RelationalPattern(BinaryOp.Equal, b.Constant(Int, 1)), b.Constant(Str, "a"))], b.Constant(Str, "c")), Int),
            "not an ordering operator");
        AssertFinding(Switching(b => b.SwitchExpr(b.Load(b.ParamAt(0, "p", Int)), [b.SwitchArm(b.ConstantPattern(b.Constant(new PrimitiveType(Primitive.Int64), 1L)), b.Constant(Str, "a"))], b.Constant(Str, "c")), Int),
            "a constant pattern's value");
        AssertFinding(Switching(b => b.SwitchExpr(b.Load(b.ParamAt(0, "p", Str)), [b.SwitchArm(b.ConstantPattern(b.Constant(Int, 1)), b.Constant(Str, "a"))], b.Constant(Str, "c")), Str),
            "a switch expression's subject");
        AssertFinding(Switching(b => b.SwitchExpr(b.Load(b.ParamAt(0, "p", Int)), [b.SwitchArm(b.ConstantPattern(b.Constant(Int, 1)), b.Constant(Int, 7))], b.Constant(Str, "c")), Int),
            "the value of a switch expression arm");
    }
}
