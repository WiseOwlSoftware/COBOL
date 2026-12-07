// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>
/// ⛔ THE MOVE OF A FIXED-POINT NUMBER TO AN ELEMENTARY FIXED-POINT NUMERIC RECEIVER IS EMIT-TREE NODES (kb/Work PB6872; the plan's P1a). Each MOVE of the class is one recorded statement node of family
/// <see cref="EmitFamily.Move"/> with no hole and no text, and prints as the store §2023:14.9.25.4 GR6d.2 and §2023:14.6.8.2 GR4 define: the sending value aligned by decimal point, zero-filled or
/// truncated on either end to the receiver's digits. The expected scales are computed from the pictures (the implied scale is the digits right of V), not copied from the output. Every MOVE outside the class keeps the text it always had, so the same program shows both arms. The Roslyn IL of every program of the oracle is
/// unchanged by the conversion (PB2116's <c>RoslynIlHash</c>), which is the proof of behaviour; these tests hold the shape.
/// </summary>
public sealed class NumericMoveTests
{
    private const string Source = """
               IDENTIFICATION DIVISION.
               PROGRAM-ID. NMOVE.
               DATA DIVISION.
               WORKING-STORAGE SECTION.
               01 A PIC S9(5)V99.
               01 B PIC 9(3).
               01 C PIC S9(9) COMP.
               01 D PIC S9(4)V9 COMP-3.
               01 E PIC ZZ9.99.
               01 F PIC 9(3)P(2).
               01 G PIC 9(20).
               01 H PIC 9(18) COMP-5.
               01 W PIC 9(30) COMP-5.
               01 R COMP-2.
               01 X PIC X(4).
               01 T.
                  05 TE PIC 99 OCCURS 4.
               01 I PIC 9 VALUE 2.
               01 K PIC 9 VALUE 3.
               PROCEDURE DIVISION.
               MAIN-PARA.
                   MOVE 12.5 TO A.
                   MOVE A TO B.
                   MOVE A TO C.
                   MOVE C TO D.
                   MOVE -7 TO B.
                   MOVE A TO F.
                   MOVE F TO A.
                   MOVE A TO G.
                   MOVE H TO A.
                   MOVE W TO W.
                   MOVE A TO TE(2).
                   MOVE TE(I) TO TE(K).
                   MOVE D TO E.
                   MOVE A TO R.
                   MOVE R TO A.
                   MOVE X TO B.
                   MOVE ZERO TO A.
                   MOVE 123456789012345678901 TO G.
                   STOP RUN.
        """;

    private static (IReadOnlyList<RecordedOperation> Recorded, string Printed) Lower()
    {
        var module = EmitTreeLoweringTests.Lowered(Source, edition: 2002);
        var recorded = module.Units.Select(u => u.Body).OfType<UnconvertedStatements>().SelectMany(u => u.Recording).ToList();
        return (recorded, CSharpPrinter.Print(module));
    }

    /// <summary>The fourteen MOVEs of the class are statement nodes of the MOVE family, none of them holding a hole or text; the others stay lines of text.</summary>
    [Fact]
    public void EveryMoveOfTheClass_IsOneMoveStatementNode_AndNoOtherMoveIs()
    {
        var (recorded, _) = Lower();
        var nodes = recorded.Where(o => o.Kind == RecordedKind.Statement).ToList();
        Assert.Equal(14, nodes.Count);
        Assert.All(nodes, o => Assert.Equal(EmitFamily.Move, o.Node!.Origin));
        Assert.All(nodes, o => Assert.True(o.Holes.IsDefaultOrEmpty));
        string dump = string.Join("\n", nodes.Select(o => EmitTreeDump.Dump(o.Node!)));
        Assert.DoesNotContain("Unconverted", dump, StringComparison.Ordinal);
        Assert.DoesNotContain("Line ", dump, StringComparison.Ordinal);
    }

    /// <summary>The scale of each printed store is the sending operand's own (§2023:14.6.8.2 GR4: aligned by decimal point): V99 is 2, V9 is 1, a trailing P(2) is -2, a literal's written places
    /// are its scale; the receiver's carrier is the store's cast; an unsigned 16-byte item stays on its own lane.</summary>
    [Fact]
    public void TheConvertedMoves_PrintAsTheAlignedStore()
    {
        var (_, printed) = Lower();
        string[] expected =
        [
            "A = (long)(CobolNum.Store((Int128)(125L), 1, _P_0));",          // 12.5: one place
            "B = (long)(CobolNum.Store((Int128)(A), 2, _P_1));",              // S9(5)V99: two places
            "C = (long)(CobolNum.Store((Int128)(A), 2, _P_2));",
            "D = (long)(CobolNum.Store((Int128)(C), 0, _P_3));",              // an integer item: none
            "B = (long)(CobolNum.Store((Int128)(-7L), 0, _P_1));",           // the literal's sign is its value's
            "F = (long)(CobolNum.Store((Int128)(A), 2, _P_",                   // 9(3)P(2) as a receiver: its own profile carries the scale
            "A = (long)(CobolNum.Store((Int128)(F), -2, _P_",                  // 9(3)P(2) as a sender: two assumed zero digits to its right
            "A = (long)(CobolNum.Store((Int128)(0L), 0, _P_",                  // ZERO is the integer 0
            "G = CobolNum.Store(Int128.Parse(\"123456789012345678901\"), 0, _P_",   // 21 digits: past a long
            "G = CobolNum.Store((Int128)(A), 2, _P_",                          // 20 digits: an Int128 carrier, no narrowing
            "A = (long)(CobolNum.Store((Int128)(H), 0, _P_",                   // 18-digit COMP-5 item
            "W = (UInt128)(CobolNum.StoreU(W, 0, _P_",                          // wide unsigned: its own lane, the container's bits reinterpreted
        ];
        foreach (string line in expected)
            Assert.Contains(line, printed, StringComparison.Ordinal);
    }

    /// <summary>GR1 of §2023:14.9.25.4: the sender is identified before the receiver, so two run-time identifications keep that order through a local.</summary>
    [Fact]
    public void TwoRunTimeIdentifications_KeepGr1sOrder_ThroughALocal()
    {
        var (_, printed) = Lower();
        int local = printed.IndexOf("long __sending = (long)(CobolNum.Store((Int128)(", StringComparison.Ordinal);
        int store = printed.IndexOf(") = __sending;", StringComparison.Ordinal);
        Assert.True(local >= 0 && store > local, "the receiver is stored after the sending value is evaluated");
    }

    /// <summary>The census walks the converted nodes: the MOVE family is a family used and none of its nodes is raw text.</summary>
    [Fact]
    public void TheCensus_SeesTheConvertedNodes()
    {
        var census = EmitCensus.Of(EmitTreeLoweringTests.Lowered(Source, edition: 2002));
        Assert.Contains(EmitFamily.Move, census.FamiliesUsed);
        Assert.Equal(0, census.Families[EmitFamily.Move].RawNodes);
    }

    /// <summary>An edited receiver (§2023:14.9.25.4 GR6 editing), a floating-point sender or receiver, an alphanumeric sender (GR6d.3, the decode of its characters) are not the class: each keeps the text its emitter writes.</summary>
    [Fact]
    public void TheOtherMoves_KeepTheirText()
    {
        var (_, printed) = Lower();
        Assert.Contains("E = CobolEdit.Format(D, 1, \"ZZ9.99\");", printed, StringComparison.Ordinal);
        Assert.Contains("B = (long)(CobolNum.Store(CobolNum.FromAlphanumericSending(X), 0, _P_", printed, StringComparison.Ordinal);
        Assert.Contains("R = (double)(CobolFloat.ScaledToDouble(A, 2));", printed, StringComparison.Ordinal);
    }

    /// <summary><see cref="NumValue"/> refuses a value of another type than its carrier's, so a UInt128 cannot reach an Int128 store.</summary>
    [Fact]
    public void ANumValue_RefusesAValueOfAnotherTypeThanItsCarriers()
    {
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.Move);
        var wide = b.Constant(new PrimitiveType(Primitive.Double), 1.0);
        Assert.Throws<InvalidOperationException>(() => new NumValue(wide, 0, NumXCarrier.Scaled));
        var widened = WideIntegerRefs.Widen(b, b.Constant(new PrimitiveType(Primitive.Int64), 1L))!;
        var ok = new NumValue(widened, 3, NumXCarrier.Scaled, 1);
        Assert.Equal(3, ok.Scale);
        Assert.Equal(NumXCarrier.Scaled, ok.Carrier);
    }

    /// <summary>Every member of Int128 and UInt128 the numeric lanes name (a conversion operator, Parse) is a member the BCL declares with that signature (ECMA-335 II.22.26: a MemberRef resolves by name and signature, so a misnamed one is a
    /// reference no loader finds), and each one converts as its name says.</summary>
    [Fact]
    public void EveryWideIntegerRef_NamesAMemberTheBclDeclares()
    {
        var operators = WideIntegerRefs.All().ToList();
        Assert.Equal(13, operators.Count);
        foreach (var op in operators)
        {
            var parameter = Clr(op.ParameterTypes[0]);
            // an explicit operator is told apart by its return type, an implicit one by its parameter
            var found = Clr(op.DeclaringType).GetMethods(System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Static)
                .SingleOrDefault(m => m.Name == op.Name && m.GetParameters() is [{ } p] && p.ParameterType == parameter && m.ReturnType == Clr(op.ReturnType));
            Assert.NotNull(found);
            Assert.Equal(Clr(op.ReturnType), found!.ReturnType);
            Assert.Equal(op.Name is "op_Implicit" or "op_Explicit", found.IsSpecialName);
        }
    }

    private static Type Clr(EmitType type) => EmitTypeText.Format(type) switch
    {
        "sbyte" => typeof(sbyte), "byte" => typeof(byte), "short" => typeof(short), "ushort" => typeof(ushort), "int" => typeof(int), "uint" => typeof(uint),
        "string" => typeof(string), "long" => typeof(long), "ulong" => typeof(ulong), "Int128" => typeof(Int128), "UInt128" => typeof(UInt128),
        var other => throw new InvalidOperationException($"no CLR type for {other}"),
    };
}
