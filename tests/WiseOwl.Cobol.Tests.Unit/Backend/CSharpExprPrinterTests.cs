// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// The C# printer prints exactly what the tree means (kb/Work PB6863; DESIGN-emit-tree.md section 2.3): the tree does no overload resolution and states every
/// conversion, so the text may not let C# redo either. One test per arm of the precedence and constant rules; each fails without its fix.
/// </summary>
public sealed class CSharpExprPrinterTests
{
    private static readonly EmitType DoubleT = new PrimitiveType(Primitive.Double);
    private static readonly EmitType SingleT = new PrimitiveType(Primitive.Single);

    private static string Print(EmitExpr expression) => CSharpExprPrinter.OutsideAnyType.Print(expression);

    private static EmitBuilder Builder(out EmitBuilder.FamilyScope family)
    {
        var b = new EmitBuilder();
        family = b.Family(EmitFamily.Move);
        return b;
    }

    /// <summary><c>(long)x * (long)y</c> printed <c>x * y</c> would multiply ints in C# (and wrap) where the tree multiplies longs. An implicit conversion as an
    /// operand is refused (B2; the checker refuses it too); the lowering states it explicit, and the cast prints.</summary>
    [Fact]
    public void AnImplicitConversion_AsAnOperand_IsRefused_AndTheExplicitOnePrintsItsCast()
    {
        var b = Builder(out var family);
        using var scope = family;
        var x = b.Load(b.LocalAt(b.NewLocal("x", Int)));
        var y = b.Load(b.LocalAt(b.NewLocal("y", Int)));
        var implicitProduct = b.Binary(BinaryOp.Multiply, b.Convert(x, Long, ConversionKind.NumericWiden, isImplicit: true), b.Convert(y, Long, ConversionKind.NumericWiden, isImplicit: true));
        Assert.Throws<InvalidOperationException>(() => Print(implicitProduct));
        var product = b.Binary(BinaryOp.Multiply, b.Convert(x, Long, ConversionKind.NumericWiden), b.Convert(y, Long, ConversionKind.NumericWiden));
        Assert.Equal("((long)(x)) * ((long)(y))", Print(product));
    }

    /// <summary><c>M((double)i)</c> printed <c>M(i)</c> would bind an <c>M(int)</c> overload. An implicit conversion as an argument is refused.</summary>
    [Fact]
    public void AnImplicitConversion_AsAnArgument_IsRefused()
    {
        var b = Builder(out var family);
        using var scope = family;
        var i = b.Load(b.LocalAt(b.NewLocal("i", Int)));
        var m = new MethodRef(Self, "M", [DoubleT], VoidT, true, 0);
        Assert.Throws<InvalidOperationException>(() => Print(b.Call(m, null, b.Convert(i, DoubleT, ConversionKind.NumericWiden, isImplicit: true))));
        Assert.Equal("Prog.M((double)(i))", Print(b.Call(m, null, b.Convert(i, DoubleT, ConversionKind.NumericWiden))));
    }

    /// <summary>An instance method group (kb/Work PB6977) prints as C# names it: by its name alone when it binds <c>this</c>, which C# leaves implicit, and through its receiver
    /// otherwise; a static one through its type.</summary>
    [Fact]
    public void AMethodGroup_PrintsItsReceiver_UnlessItIsThis()
    {
        var b = Builder(out var family);
        using var scope = family;
        var action = new RuntimeType(new TypeRef("System.Runtime", "System", "Action", 0));
        var save = new MethodRef(Self, "__CommitSave", [], VoidT, false, 0);
        Assert.Equal("__CommitSave", Print(b.MethodGroup(save, action, b.Load(b.ThisAt(Self)))));
        Assert.Equal("other.__CommitSave", Print(b.MethodGroup(save, action, b.Load(b.LocalAt(b.NewLocal("other", Self))))));
        Assert.Equal("Prog.Run", Print(b.MethodGroup(new MethodRef(Self, "Run", [], VoidT, true, 0), action)));
    }

    /// <summary>At a typed target C# applies the same conversion the tree states, so there an implicit conversion prints as its operand (B2).</summary>
    [Fact]
    public void AnImplicitConversion_AtATypedTarget_PrintsAsItsOperand()
    {
        var b = Builder(out var family);
        using var scope = family;
        var x = b.Load(b.LocalAt(b.NewLocal("x", Int)));
        var sum = b.Binary(BinaryOp.Add, x, b.Constant(Int, 1));
        Assert.Equal("l = x + 1", Print(b.Store(b.LocalAt(b.NewLocal("l", Long)), b.Convert(sum, Long, ConversionKind.NumericWiden, isImplicit: true))));
        Assert.Equal("new long[] { x }", Print(b.ArrayInit(Long, b.Convert(x, Long, ConversionKind.NumericWiden, isImplicit: true))));
    }

    [Fact]
    public void UnconvertedText_ThatIsOneOperationOrACast_IsParenthesizedAsAnOperand()
    {
        var b = Builder(out var family);
        using var scope = family;
        Assert.Equal("(x + 1) * 2", Print(b.Binary(BinaryOp.Multiply, b.Text("x + 1", Int), b.Constant(Int, 2))));
        Assert.Equal("((long)x) * 2", Print(b.Binary(BinaryOp.Multiply, b.Text("(long)x", Int), b.Constant(Int, 2))));
        Assert.Equal("(a ? b : c) * 2", Print(b.Binary(BinaryOp.Multiply, b.Text("a ? b : c", Int), b.Constant(Int, 2))));
    }

    [Fact]
    public void UnconvertedText_ThatIsOnePrimary_IsLeftAlone()
    {
        var b = Builder(out var family);
        using var scope = family;
        foreach (string primary in new[] { "x", "a.b.c", "F(a, \"x + 1\")", "arr[i + 1]", "new T(1, 2)", "\"a b\"", "'+'", "_P_1" })
        {
            Assert.True(CSharpExprPrinter.IsPrimaryText(primary), primary);
            Assert.Equal(primary + " * 2", Print(b.Binary(BinaryOp.Multiply, b.Text(primary, Int), b.Constant(Int, 2))));
        }
        foreach (string notPrimary in new[] { "a + b", "-x", "(x)", "x ? y : z", "a.b(", "x)" , "\"open", "!x", "x is T" })
        {
            Assert.False(CSharpExprPrinter.IsPrimaryText(notPrimary), notPrimary);
        }
    }

    [Fact]
    public void ADoubleConstant_PrintsAsADoubleLiteral_SoCSharpPicksTheTreesOverload()
    {
        var b = Builder(out var family);
        using var scope = family;
        Assert.Equal("2.0", Print(b.Constant(DoubleT, 2.0)));
        Assert.Equal("2.5", Print(b.Constant(DoubleT, 2.5)));
        Assert.Equal("1E+20", Print(b.Constant(DoubleT, 1e20)));
        Assert.Equal("double.NaN", Print(b.Constant(DoubleT, double.NaN)));
        Assert.Equal("double.NegativeInfinity", Print(b.Constant(DoubleT, double.NegativeInfinity)));
    }

    [Fact]
    public void TheNegationOfANegativeConstant_IsParenthesized_AndANegativeOperandToo()
    {
        var b = Builder(out var family);
        using var scope = family;
        Assert.Equal("-(-5L)", Print(b.Unary(UnaryOp.Negate, b.Constant(Long, -5L))));
        Assert.Equal("-(-2.5)", Print(b.Unary(UnaryOp.Negate, b.Constant(DoubleT, -2.5))));
        Assert.Equal("-5L", Print(b.Constant(Long, -5L)));                                       // a lone constant is not an operand
        Assert.Equal("x - (-5)", Print(b.Binary(BinaryOp.Subtract, b.Load(b.LocalAt(b.NewLocal("x", Int))), b.Constant(Int, -5))));
        Assert.Equal("-5", Print(b.Constant(Int, -5)));
    }

    /// <summary>A float constant prints with the <c>f</c> suffix and its shortest round-trip digits, so C# types it as the tree's float, and its
    /// special values by name; a negative one is no atom, so its negation is <c>-(-1.5f)</c>, never <c>--1.5f</c> (which C# reads as a decrement).</summary>
    [Fact]
    public void AFloatConstant_PrintsAsAFloatLiteral_AndANegativeOneIsParenthesizedAsAnOperand()
    {
        var b = Builder(out var family);
        using var scope = family;
        Assert.Equal("2f", Print(b.Constant(SingleT, 2f)));
        Assert.Equal("0.1f", Print(b.Constant(SingleT, 0.1f)));
        Assert.Equal("-1.5f", Print(b.Constant(SingleT, -1.5f)));
        Assert.Equal("1E+20f", Print(b.Constant(SingleT, 1e20f)));
        Assert.Equal("float.NaN", Print(b.Constant(SingleT, float.NaN)));
        Assert.Equal("float.PositiveInfinity", Print(b.Constant(SingleT, float.PositiveInfinity)));
        Assert.Equal("float.NegativeInfinity", Print(b.Constant(SingleT, float.NegativeInfinity)));
        Assert.Equal("-(-1.5f)", Print(b.Unary(UnaryOp.Negate, b.Constant(SingleT, -1.5f))));
        Assert.Equal("-(-0f)", Print(b.Unary(UnaryOp.Negate, b.Constant(SingleT, -0f))));
        Assert.Equal("-1.5f", Print(b.Unary(UnaryOp.Negate, b.Constant(SingleT, 1.5f))));
    }
}
