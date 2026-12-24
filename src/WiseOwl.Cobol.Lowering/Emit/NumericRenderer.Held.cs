// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

internal sealed partial class NumericRenderer
{
    /// <summary>⛔ A VALUE HELD FOR THE STATEMENT (<see cref="BoundHoldValue"/>): the expression rendered once, unsettled, in the context of no receiver at
    /// the hold's working scale (<see cref="BoundHeldValue.WorkingScale"/>), keeping significance where a floating-point receiver takes it, into a local of the type of the carrier it was computed on. The local's facts
    /// (scale, digit bound, precision, whether it is an approximation) are the value's own, so every read of it is that value. A step that evaluates the operands alone
    /// (<see cref="HoldPart.Operands"/>) puts every one of them into a local, whether or not it can raise a condition: what stands between it and the operators can change an item.</summary>
    public ImmutableArray<EmitStmt> Hold(BoundHoldValue step)
    {
        var held = step.Held;
        var tree = ctx.RequiredTree("a held value");
        var b = tree.Builder;
        var receiver = ReceiverContext.None with { Scale = held.WorkingScale, KeepsSignificance = held.KeepsSignificance };
        if (step.Part == HoldPart.Operands)
        {
            using var unit = OpenUnit(everyOperand: true);
            NumX unevaluated = Render(held.Source, receiver, keepWide: true);
            using var family = Numeric();
            ctx.HeldOperands[held.Ordinal] = unit.Identified(unevaluated, out var operands);
            return operands;
        }
        NumX value = step.Part == HoldPart.Operators ? ctx.HeldOperands[held.Ordinal] : Render(held.Source, receiver, keepWide: true);
        using var scope = Numeric();
        // An SDIDI value whose precision the run time knows is held with it: the working scale of a quotient over the value reads it.
        EmitExpr init = value.WithPrecision ?? (value.Wide || value.Exact || value.Dec || value.Real || value.U ? value.Node : NumValue.Widened(b, value.Node) ?? value.Node);
        // the step may be lowered more than once (a PERFORM VARYING operand, at each operation that reads it), each time into a local of its own
        var local = b.NewLocal(ctx.Names.Next(NameStems.HeldValue), init.Type);
        ctx.HeldValues[held.Ordinal] = (local, value.Shape, WithPrecision: value.WithPrecision is not null);
        return [b.LocalDecl(local, init)];
    }

    public NumX Visit(BoundHeldValue n)
    {
        using var scope = Numeric();
        if (!ctx.HeldValues.TryGetValue(n.Ordinal, out var held))
            throw new InvalidOperationException($"held value {n.Ordinal} is read where no step evaluated it (BoundHoldValue)");
        var read = K.B.Load(K.B.LocalAt(held.Local));
        return held.WithPrecision
            ? held.Shape.Of(K.DecWithPrecisionValue(read)) with { WithPrecision = read }
            : held.Shape.Of(read);
    }
}
