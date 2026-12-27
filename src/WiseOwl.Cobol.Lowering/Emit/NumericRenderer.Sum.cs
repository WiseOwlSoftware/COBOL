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
    /// <summary>The initial evaluation of an ADD or SUBTRACT statement: the sum of <paramref name="addends"/>, computed for
    /// <paramref name="rcv"/>. The answer keeps every digit (<see cref="WideCarrier"/>, <see cref="ExactCarrier"/>) and is settled at each
    /// resultant's final transfer. <paramref name="binaryResultants"/> is whether every resultant is a binary floating-point item
    /// (<see cref="SumOperand(BoundExpr, bool)"/>).
    /// <para>It saves and restores the ambient receiver, as <see cref="Render"/> does: a public entry that left its receiver latched
    /// would give it to the next receiver-less render (<c>DISPLAY FUNCTION SQRT(2)</c> after an ADD would show the ADD's scale).</para></summary>
    public NumX Sum(IReadOnlyList<BoundExpr> addends, in ReceiverContext rcv, bool binaryResultants)
    {
        using var scope = Numeric();
        var saved = _rcv; bool savedOut = _outermost;
        _rcv = rcv;
        _outermost = false;   // an operand is never the final transfer: its value feeds the sum
        using var unit = OpenUnit();
        try
        {
            if (addends.Count == 0) return new NumX(K.L(0), 0);
            NumX sum = SumOperand(addends[0], binaryResultants);
            for (int i = 1; i < addends.Count; i++) sum = Operator(SumCore(sum, "+", SumOperand(addends[i], binaryResultants)));
            return unit.Evaluated(sum);
        }
        finally { _rcv = saved; _outermost = savedOut; }
    }

    /// <summary>The sum of operands already evaluated, each by <see cref="Sum"/> alone.</summary>
    public NumX SumOf(IReadOnlyList<NumX> addends, in ReceiverContext rcv)
    {
        var sum = addends[0];
        for (int i = 1; i < addends.Count; i++) sum = SumFor(sum, "+", addends[i], rcv);
        return sum;
    }

    /// <summary><c>SUBTRACT … FROM minuend GIVING</c>: the minuend less the sum of the subtrahends (§2023:14.9.44.4 GR2), with every
    /// digit.</summary>
    public NumX Difference(BoundExpr minuend, IReadOnlyList<BoundExpr> subtrahends, in ReceiverContext rcv, bool binaryResultants)
    {
        using var unit = OpenUnit();
        NumX subtracted = Sum(subtrahends, rcv, binaryResultants);   // the operands written first
        return unit.Evaluated(SumFor(Sum([minuend], rcv, binaryResultants), "-", subtracted, rcv));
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
        return AsSumOperand(FieldNum(p), OwnsBinary64Sum(p.Item), binaryResultants: false);
    }

    /// <summary>An operand of a sum. An item is <see cref="SumOperand(Place)"/>; a value that is no item (a function's) has no usage, so a
    /// binary64 one is the value the resultant takes from it (<c>CobolExact.AsSumOperand</c>).
    /// <para><paramref name="binaryResultants"/>: the sum goes into binary floating-point items alone, so an approximation (an engine's
    /// binary64, or an SDIDI value a quotient made one: <see cref="FunctionValueLane.DeliversByNearest"/>) enters as the binary64 that is
    /// nearest to it, as <c>COMPUTE F = FUNCTION SQRT (2)</c> delivers it. Its decimal, truncated into the receiver, sits one binary64
    /// below.</para></summary>
    private NumX SumOperand(BoundExpr e, bool binaryResultants)
    {
        if (StandardDecimal) return e.Accept(this);
        NumX x = e.Accept(this);
        if (binaryResultants && x.Carrier is not Binary64Carrier && FunctionValueLane.DeliversByNearest(e, CurrentLaneContext))
            x = new NumX(RealOf(x), new Binary64Carrier());
        return AsSumOperand(x, e is BoundNumRef { Place.Item: var item } && OwnsBinary64Sum(item), binaryResultants);
    }

    /// <remarks>INTAKE(exact): a FLOAT-BINARY item as its exact expansion, a function's binary64 as the value the resultant takes from it and an engine's
    /// approximation as its shortest decimal, unless the resultants are binary; a value already exact keeps its carrier.</remarks>
    private NumX AsSumOperand(NumX x, bool ownsBinary64, bool binaryResultants) =>
        StandardDecimal || ownsBinary64 ? x
        : x.Carrier is Binary64Carrier { Approximate: true } && !binaryResultants ? new NumX(K.ExactFromApproximation(x.Node), new ExactCarrier())
        : x.Carrier is Binary64Carrier { Kind: not FloatKind.Standard } real && !binaryResultants
            ? new NumX(K.ExactAsSumOperand(K.ExactFromBinary64(x.Node, real.Kind), binaryResultants, ResultantScale), new ExactCarrier())
        : x.Carrier is Binary64Carrier ? new NumX(K.ExactFromStandardFloat(x.Node), new ExactCarrier())
        : x.Carrier is ExactCarrier ? x with { Node = K.ExactAsSumOperand(x.Node, binaryResultants, ResultantScale) }
        : x;

    /// <summary>The fraction digits of the sum's fixed-point resultants (the most, for a set of them), and 0 where the sum has none.</summary>
    private int ResultantScale => _rcv.Receiverless || _rcv.Real ? 0 : _rcv.Scale;

    /// <summary>Is this one of the floating-point items §2023:14.9.2.4 GR4 exempts: FLOAT-SHORT, FLOAT-LONG, FLOAT-EXTENDED, COMP-1 or
    /// COMP-2?</summary>
    private static bool OwnsBinary64Sum(DataItem item) =>
        item is { Pic: { IsFloat: true } pic }
        && !UsageFamilies.IsStandardFloat(pic.Usage);

    /// <summary>One addition or subtraction over operands that <see cref="SumOperand(BoundExpr, bool)"/> read, on the lane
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
