// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE §2023:14.6.9.2 ELEMENT MOVES AFTER A GR9 GROUP MOVE ARE A <see cref="For"/> NODE OF FAMILY MOVE (kb/Work PB6894). "Correspondingly numbered elements are moved
/// according to the rules of the MOVE statement" up to the smaller of the two tables' current occurrence counts: one loop whose declaration states the variable and its
/// bound, <c>for (long v = 1, vn = Math.Min(sending, receiving); v &lt;= vn; …)</c>. A <see cref="For"/> therefore states several declarators of one type, which the checker
/// holds and both printers print (the IL printer's half is <c>IlPrinterTests</c>' <c>Sum</c>). The Roslyn IL of every program of the oracle is unchanged by the conversion.
/// </summary>
public sealed class ElementMoveLoopTests
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);

    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. ELMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 GS.
                  05 SH PIC X(2) VALUE "HH".
                  05 ST PIC 9(4) OCCURS DYNAMIC CAPACITY IN CA FROM 2.
               01 GR.
                  05 QH PIC X(2).
                  05 RT PIC 99V99 OCCURS DYNAMIC CAPACITY IN CR FROM 1.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE 1234 TO ST (1).
                   MOVE GS TO GR.
                   STOP RUN.
        """;

    /// <summary>The element moves of <c>MOVE GS TO GR</c> are one For node of family Move, its two declarators the loop variable and the bound, printed as one declaration.</summary>
    [Fact]
    public void TheElementMoves_AreOneForNodeOfTheMoveFamily()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, dialect: 2014);
        var loops = EmitTreeSamples.RecordedInOrder(module).Select(r => r.Op).Where(o => o.Kind == RecordedKind.Statement && o.Node is For).Select(o => (For)o.Node!).ToList();
        var loop = Assert.Single(loops);
        Assert.Equal(EmitFamily.Move, loop.Origin);
        Assert.Equal(["__vlm0", "__vlm0n"], loop.Init.Select(d => d.Local.Name));
        string printed = CSharpPrinter.Print(module);
        Assert.Contains("for (long __vlm0 = 1L, __vlm0n = global::System.Math.Min(GS.ST.Capacity, GR.RT.Capacity); __vlm0 <= __vlm0n; __vlm0 = __vlm0 + 1L)", printed,
            StringComparison.Ordinal);
    }

    /// <summary>A for of two declarators is clean, prints as one C# declaration and compiles.</summary>
    [Fact]
    public void AForOfTwoDeclarators_IsClean_AndCompiles()
    {
        var module = Loop(Long);
        Assert.Empty(EmitTreeChecker.Check(module));
        string text = PrintDeclared(module);
        Assert.Empty(CSharpErrors(text));
        Assert.Contains("for (long v = 1L, n = 3L; v <= n; v = v + 1L)", text, StringComparison.Ordinal);
    }

    /// <summary>A for's declarators share the one type its declaration states; a second of another type is a finding.</summary>
    [Fact]
    public void AForWhoseDeclaratorsDifferInType_IsAFinding()
    {
        var module = Loop(new PrimitiveType(Primitive.Int32));
        Assert.Contains(EmitTreeChecker.Check(module), f => f.Message.Contains("a for's variable 'n' is a int where its declaration states long", StringComparison.Ordinal));
    }

    private static EmitModule Loop(PrimitiveType boundType)
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Move);
        var v = b.NewLocal("v", Long);
        var n = b.NewLocal("n", boundType);
        EmitExpr Constant(PrimitiveType t, long value) => t.Kind == Primitive.Int64 ? b.Constant(t, value) : b.Constant(t, (int)value);
        var body = b.Block(b.For([b.LocalDecl(v, Constant(Long, 1)), b.LocalDecl(n, Constant(boundType, 3))],
            b.Binary(BinaryOp.LessOrEqual, b.Load(b.LocalAt(v)), b.Load(b.LocalAt(n))), b.Store(b.LocalAt(v), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(v)), b.Constant(Long, 1L))),
            b.Block()));
        return new EmitModule([], b.Stamp(new ModuleDecl("M", [TypeOf(b, "C", methods: [MethodOf(b, "Run", isStatic: true, body: body)])], [])));
    }
}
