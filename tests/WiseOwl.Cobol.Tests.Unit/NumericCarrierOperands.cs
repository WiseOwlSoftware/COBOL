// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>One operand on each carrier a consumer of a rendered value can meet, for the tests that a dispatch over the carriers accepts every one. The carriers are the cases
/// of <see cref="NumCarrier"/> the compiler declares, so a new case fails here until an operand of it is built.</summary>
internal static class NumericCarrierOperands
{
    /// <summary>The operands: <c>e</c> on the scaled lane and <c>u</c> on the unsigned-wide one, both at scale 2, the SDIDI <c>d</c> and the binary64 <c>r</c>. The exact
    /// intermediates are the renderer's own, settled before a consumer dispatches.</summary>
    public static IEnumerable<NumX> Settled =>
        from type in typeof(NumCarrier).Assembly.GetTypes()
        where type.BaseType == typeof(NumCarrier) && type != typeof(WideCarrier) && type != typeof(ExactCarrier)
        select Operand(type);

    private static NumX Operand(Type carrier)
    {
        var (name, type, value) = carrier.Name switch
        {
            nameof(ScaledCarrier) => ("e", (EmitType)new PrimitiveType(Primitive.Int64), (NumCarrier)new ScaledCarrier(2)),
            nameof(UnsignedWideCarrier) => ("u", new PrimitiveType(Primitive.UInt128), new UnsignedWideCarrier(2)),
            nameof(SdidiCarrier) => ("d", RuntimeRefs.Types.CobolDec, new SdidiCarrier()),
            nameof(Binary64Carrier) => ("r", new PrimitiveType(Primitive.Double), new Binary64Carrier()),
            _ => throw new InvalidOperationException($"the test builds no operand for the new carrier {carrier.Name}"),
        };
        var b = new EmitBuilder();
        using var family = b.Family(EmitFamily.NumericExpressions);
        return new NumX(b.Load(b.LocalAt(b.NewLocal(name, type))), value);
    }
}
