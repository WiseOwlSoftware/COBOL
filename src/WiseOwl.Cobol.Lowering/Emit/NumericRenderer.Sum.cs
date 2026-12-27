// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// The sum of an ADD or SUBTRACT statement, which loses no digit under native arithmetic. §2023:14.9.2.4 GR4 and §2023:14.9.44.4 GR4
/// (§2014:14.9.2.3 GR4, §2014:14.9.40.3 GR4; §2002:14.8.2.3 GR4, §2002:14.8.40.3 GR4): "When native arithmetic is in effect and none of
/// the operands is described with usage binary-char, binary-short, binary-long, binary-double, float-short, float-long, or
/// float-extended, enough places shall be carried so as not to lose any significant digits during execution."
/// <para>The list names seven usages, and it is the whole exemption. A standard floating-point usage (FLOAT-BINARY-32,
/// FLOAT-BINARY-64) is not on it, though §2023:14.7.7 SR2 names "a standard floating-point usage" beside the same seven where it means
/// both; a literal and a function are described with no usage at all. So this is NOT <see cref="Combine"/>, the operation of an
/// arithmetic expression, whose method §2023:8.8.1.3 leaves to the implementor and which this compiler evaluates in binary64 when any
/// floating-point item takes part and on the 34-digit SDIDI beside a function's value. <see cref="NumericLanes.Sum"/> states the lane:
/// binary64 only when a FLOAT-SHORT, FLOAT-LONG or FLOAT-EXTENDED item (COMP-1 and COMP-2 among them) is an operand of the addition; the
/// scaled <c>Int128</c> and wide forms when both operands are on them; the run-time-scaled exact value otherwise. The four binary usages
/// of the list are integers this compiler adds exactly in any case.</para>
/// <para>The entries here are the only sums of the two statements, of each pair of their CORRESPONDING phrase (§2023:14.9.2.4 GR5:
/// "separate ADD statements") and of a SUM counter (§2023:13.18.54.4 GR3: "consistent with the general rules of the ADD statement").
/// Under a decimal engine the rule does not apply and the operation is the engine's.</para>
/// </summary>
internal sealed partial class NumericRenderer
{
    /// <summary>The initial evaluation of an ADD or SUBTRACT statement whose operands are <paramref name="operands"/>, in the order written:
    /// <paramref name="form"/> (<see cref="Total"/>, <see cref="Remainder"/>) of them, computed for <paramref name="rcv"/>. The answer keeps every digit
    /// (<see cref="WideCarrier"/>, <see cref="ExactCarrier"/>) and is settled at each resultant's final transfer. <paramref name="resultants"/> is the family
    /// the resultants are of (<see cref="SumOperand(SumRead, SumResultants)"/>).
    /// <para>It saves and restores the ambient receiver, as <see cref="Render"/> does: a public entry that left its receiver latched
    /// would give it to the next receiver-less render (<c>DISPLAY FUNCTION SQRT(2)</c> after an ADD would show the ADD's scale).</para></summary>
    public NumX Sum(IReadOnlyList<BoundExpr> operands, SumForm form, in ReceiverContext rcv, SumResultants resultants)
    {
        using var unit = OpenUnit();
        return unit.Evaluated(form(this, ReadOperands(operands, rcv), rcv, resultants));
    }

    /// <summary>The operands of a sum evaluated once, in the order written, for a statement that forms it for resultants of several families: each is a value the statement
    /// holds, and <paramref name="steps"/> evaluate what has to be evaluated before the first of them.</summary>
    public SumRead[] SumOperands(IReadOnlyList<BoundExpr> operands, in ReceiverContext rcv, out System.Collections.Immutable.ImmutableArray<Tree.EmitStmt> steps)
    {
        using var unit = OpenUnit();
        SumRead[] reads = ReadOperands(operands, rcv);
        var values = Array.ConvertAll(reads, r => r.Value);
        steps = unit.Steps(values);
        return [.. reads.Select((r, i) => r with { Value = values[i] })];
    }

    /// <summary>What an ADD or SUBTRACT makes of its operands as they were read (<see cref="Total"/>, <see cref="Remainder"/>).</summary>
    public delegate NumX SumForm(NumericRenderer num, IReadOnlyList<SumRead> operands, in ReceiverContext rcv, SumResultants resultants);

    /// <summary>An operand of a sum as it was read, before the family of the resultants decides the value it enters the sum with.</summary>
    /// <param name="Value">The value read.</param>
    /// <param name="OwnsBinary64">It is an item §2023:14.9.2.4 GR4 exempts (<see cref="NumericRenderer.OwnsBinary64Sum"/>).</param>
    /// <param name="ByNearest">It is an SDIDI value that is an approximation of an exact one (<see cref="FunctionValueLane.DeliversByNearest"/>).</param>
    public readonly record struct SumRead(NumX Value, bool OwnsBinary64, bool ByNearest);

    /// <summary>The sum of the operands.</summary>
    public static NumX Total(NumericRenderer num, IReadOnlyList<SumRead> operands, in ReceiverContext rcv, SumResultants resultants)
    {
        if (operands.Count == 0) return new NumX(K.L(0), 0);
        return num.SumOf([.. operands.Select(o => num.SumOperand(o, resultants))], rcv);
    }

    /// <summary><c>SUBTRACT … FROM minuend GIVING</c>: the minuend, the last operand, less the sum of the subtrahends (§2023:14.9.44.4 GR2), with every
    /// digit.</summary>
    public static NumX Remainder(NumericRenderer num, IReadOnlyList<SumRead> operands, in ReceiverContext rcv, SumResultants resultants)
    {
        NumX subtracted = Total(num, [.. operands.Take(operands.Count - 1)], rcv, resultants);   // the operands written first
        return num.SumFor(num.SumOperand(operands[^1], resultants), "-", subtracted, rcv);
    }

    /// <summary>The sum of operands already evaluated.</summary>
    public NumX SumOf(IReadOnlyList<NumX> addends, in ReceiverContext rcv)
    {
        var sum = addends[0];
        for (int i = 1; i < addends.Count; i++) sum = SumFor(sum, "+", addends[i], rcv);
        return sum;
    }

    private SumRead[] ReadOperands(IReadOnlyList<BoundExpr> operands, in ReceiverContext rcv)
    {
        using var scope = Numeric();
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = false;   // an operand is never the final transfer: its value feeds the sum
        try
        {
            return [.. operands.Select(e =>
            {
                NumX x = e.Accept(this);
                return new SumRead(x, e is BoundNumRef { Place.Item: var item } && OwnsBinary64Sum(item),
                    !StandardDecimal && x.Carrier is not Binary64Carrier && FunctionValueLane.DeliversByNearest(e, CurrentLaneContext));
            })];
        }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    /// <summary>The value of the resultant at <paramref name="at"/> plus or minus <paramref name="value"/>, which is the final transfer
    /// to it: rounded once, by the resultant's mode, from every digit.</summary>
    public NumX SumInto(Place at, string op, NumX value, in ReceiverContext rcv) => SumInto(SumOperand(at), op, value, rcv);

    /// <summary><see cref="SumInto(Place, string, NumX, in ReceiverContext)"/> over a resultant whose content is already read (a SUM
    /// counter's).</summary>
    public NumX SumInto(NumX content, string op, NumX value, in ReceiverContext rcv) =>
        Settle(SumFor(content, op, value, rcv), rcv, outermost: true);

    private NumX SumFor(NumX a, string op, NumX b, in ReceiverContext rcv)
    {
        using var scope = Numeric();
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = false;
        try { return Operator(SumCore(a, op, b)); }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    /// <summary>The item at <paramref name="p"/> as an operand of a sum: a FLOAT-BINARY-32 or -64 item is its exact expansion
    /// (<c>CobolExact.FromStandardFloat</c>); every other item is its ordinary read.</summary>
    public NumX SumOperand(Place p)
    {
        using var scope = Numeric();
        return AsSumOperand(FieldNum(p), OwnsBinary64Sum(p.Item), SumResultants.FixedPoint);
    }

    /// <summary>An operand of a sum. An item is <see cref="SumOperand(Place)"/>; a value that is no item (a function's) has no usage, so a
    /// binary64 one is the value the family of the resultants takes from it (<c>CobolExact.AsSumOperand</c>).
    /// <para>A sum into binary floating-point items takes an approximation (an engine's binary64, or an SDIDI value a quotient made one:
    /// <see cref="FunctionValueLane.DeliversByNearest"/>) as the binary64 that is nearest to it, as <c>COMPUTE F = FUNCTION SQRT (2)</c> delivers it. Its
    /// decimal, truncated into the receiver, sits one binary64 below.</para></summary>
    private NumX SumOperand(SumRead operand, SumResultants resultants)
    {
        using var scope = Numeric();
        var x = operand.ByNearest && resultants == SumResultants.BinaryFloat ? new NumX(RealOf(operand.Value), new Binary64Carrier()) : operand.Value;
        return AsSumOperand(x, operand.OwnsBinary64, resultants);
    }

    /// <remarks>INTAKE(exact): a FLOAT-BINARY item as its exact expansion, a function's binary64 as the value the resultants take from it, unless the
    /// resultants are binary; a value already exact keeps its carrier. The exact value of a FLOAT-BINARY item, or of a function of one, keeps its
    /// kind, which a sum with a FLOAT-LONG item asks.</remarks>
    private NumX AsSumOperand(NumX x, bool ownsBinary64, SumResultants resultants) =>
        StandardDecimal || ownsBinary64 ? x
        : x.Carrier switch
        {
            Binary64Carrier { Approximate: true } when resultants != SumResultants.BinaryFloat => new NumX(K.ExactFromApproximation(x.Node), new ExactCarrier()),
            Binary64Carrier { Kind: not FloatKind.Standard } real when resultants == SumResultants.FixedPoint =>
                new NumX(K.ExactAsSumOperand(K.ExactFromBinary64(x.Node, real.Kind), resultants), new ExactCarrier()),
            Binary64Carrier real => new NumX(K.ExactFromStandardFloat(x.Node), new ExactCarrier(Kind: FloatKinds.OfExact(real.Kind))),
            ExactCarrier => x with { Node = K.ExactAsSumOperand(x.Node, resultants) },
            _ => x,
        };

    /// <summary>Is this one of the floating-point items §2023:14.9.2.4 GR4 exempts: FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, COMP-1 or
    /// COMP-2?</summary>
    private static bool OwnsBinary64Sum(DataItem item) =>
        item is { Pic: { IsFloat: true } pic }
        && !UsageFamilies.IsStandardFloat(pic.Usage);

    /// <summary>One addition or subtraction over operands that <see cref="SumOperand(SumRead, SumResultants)"/> gives, on the lane
    /// <see cref="NumericLanes.Sum"/> names.</summary>
    private NumX SumCore(NumX a, string op, NumX b)
    {
        if (StandardDecimal) return CombineCore(a, op, b);
        return NumericLanes.Sum(a.Carrier.Lane, b.Carrier.Lane, _rcv is { Real: true, StandardFloat: false }) switch
        {
            NumericLane.Binary64 => CombineReal(DeU(a), op, DeU(b)),
            NumericLane.Exact => ExactBinary(op, a, b),
            _ => CombineNative(DeU(a), op, DeU(b)),   // the scaled lane, or the form its digit bound needs (NumericLanes.Additive)
        };
    }
}
