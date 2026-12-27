// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

internal sealed partial class NumericRenderer
{
    /// <summary>The operands of the statement being built that are evaluated once for several renders; null where each render reads its own.</summary>
    private OperandsOnce? _once;

    /// <summary>Does the value of <paramref name="e"/>, an operand or the whole of an arithmetic statement's expression, depend on what kind of resultant it is formed for? An
    /// operation written in it does: it is in binary64 for a FLOAT-LONG resultant and exact for a fixed-point one (<see cref="NumericLanes.Combine"/>). So does a function
    /// whose argument is an operation or a function (<see cref="TakesOneValue"/>). A lone item, literal or other function has one value for them all.</summary>
    /// <param name="e">An operand, or the whole expression of the statement.</param>
    /// <param name="scaleOnly">The kinds differ in nothing but the scale of a fixed-point resultant, which of the operations a quotient alone reads (<see cref="NumericLanes.NestedQuotient"/>).</param>
    public bool DependsOnResultant(BoundExpr e, bool scaleOnly)
    {
        using var arithmetic = ctx.InOperationArithmetic(e);
        return BoundValueWalk.SelfAndDescendants(e).Any(n => n switch
        {
            BoundBinary operation => !StandardDecimal && (!scaleOnly || operation.Op == '/'),   // an operation of a decimal engine is the engine's, for every resultant
            BoundIntrinsicCall call => !TakesOneValue(call),
            _ => false,
        });
    }

    /// <summary>Is <paramref name="call"/> an operand with one value for every resultant? A function of items and literals is, and FUNCTION RANDOM, whose evaluation
    /// changes the next one's value, is one whatever its argument. A function of an operation, or of a numeric function, has an argument that is formed for the resultant
    /// (<see cref="ArgumentReceiver"/>), so the function is formed for it too, from operands that are evaluated once.</summary>
    private static bool TakesOneValue(BoundIntrinsicCall call) =>
        call.Sig.Id == IntrinsicFunction.Random
        || !BoundValueWalk.SelfAndDescendants(call).Any(n => !ReferenceEquals(n, call)
            && n is BoundBinary or BoundPower or BoundIntrinsicCall { ResultCategory: not (PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean) });

    /// <summary>Open the evaluation of an expression that is formed more than once, for resultants of several kinds. Each item, and each function that has one value for them all, is
    /// evaluated once, in the order written, by the steps <see cref="OnceScope.Steps"/> gives; every render to the close reads those values.</summary>
    internal OnceScope EvaluateOperandsOnce() => new(this);

    /// <summary>An item read as an operand: its value held, where the statement's operands are evaluated once.</summary>
    private NumX ItemOnce(object reference, Place place) =>
        _once is { ItemsStand: true } once ? once.Value(reference, () => FieldNum(place)) : FieldNum(place);

    /// <summary>The value of a function where the statement's operands are evaluated once. One with one value for every resultant is evaluated in the context of none of them.</summary>
    private NumX FunctionOnce(BoundIntrinsicCall call, OperandsOnce once)
    {
        if (!TakesOneValue(call))
        {
            // The elements of a table(ALL) argument are read under the index that enumerates them.
            bool stand = once.ItemsStand;
            once.ItemsStand = stand && !call.Args.Any(a => a is BoundFieldOperand { Place: TableAllPlace });
            try { return FunctionReference(call); }
            finally { once.ItemsStand = stand; }
        }
        return once.Value(call, () =>
        {
            var saved = _rcv;
            bool outer = _outermost;
            _once = null;
            _rcv = ReceiverContext.None with { Checks = saved.Checks, KeepsSignificance = true };
            _outermost = false;
            try { return FunctionReference(call); }
            finally { (_once, _rcv, _outermost) = (once, saved, outer); }
        });
    }

    /// <summary>The values of the operands evaluated once, by the bound node that refers to each: two references spelled alike are two operands.</summary>
    /// <param name="b">The builder of the statement's nodes.</param>
    /// <param name="names">The unit's generated names.</param>
    private sealed class OperandsOnce(EmitBuilder b, NameAllocator names)
    {
        private readonly Dictionary<object, NumX> _values = new(ReferenceEqualityComparer.Instance);
        private readonly Dictionary<object, NumX> _ahead = new(ReferenceEqualityComparer.Instance);

        /// <summary>The locals of the values and what each is evaluated from, in the order written.</summary>
        public List<(Local Local, EmitExpr Value)> Steps { get; } = [];

        /// <summary>An item can be read where the statement stands, not only under an index of an enumeration.</summary>
        public bool ItemsStand { get; set; } = true;

        /// <summary>What evaluates an operand ahead of the statement while a function of its identification phase is built (<see cref="OperandIdentificationPhase"/>); null
        /// elsewhere. A value evaluated there is read by the statement too.</summary>
        public Func<EmitExpr, Local>? Ahead { get; set; }

        /// <summary>The value of the operand <paramref name="reference"/>, which <paramref name="render"/> builds the first time.</summary>
        public NumX Value(object reference, Func<NumX> render)
        {
            if (_ahead.TryGetValue(reference, out var held) || (Ahead is null && _values.TryGetValue(reference, out held))) return held;
            return (Ahead is null ? _values : _ahead)[reference] = render().Held(b, value => b.Load(b.LocalAt(Hold(value))));
        }

        private Local Hold(EmitExpr value)
        {
            if (Ahead is { } ahead) return ahead(value);
            var local = b.NewLocal(names.Next(NameStems.HeldOperand), value.Type);
            Steps.Add((local, value));
            return local;
        }
    }

    /// <summary><see cref="EvaluateOperandsOnce"/>'s scope: one unit of evaluation (<see cref="OpenUnit"/>).</summary>
    internal readonly ref struct OnceScope
    {
        private readonly NumericRenderer _num;
        private readonly OperandsOnce _operands;
        private readonly UnitScope _unit;

        internal OnceScope(NumericRenderer num)
        {
            _num = num;
            _unit = num.OpenUnit();
            num._once = _operands = new OperandsOnce(num.Context.NodeBuilder, num.Context.Names);
        }

        /// <summary>The steps that evaluate every operand read so far, ahead of the <paramref name="values"/> formed from them, which are rewritten to read what the steps hold.</summary>
        public ImmutableArray<EmitStmt> Steps(NumX[] values)
        {
            var b = _num.Context.NodeBuilder;
            EmitExpr[] operands = [.. _operands.Steps.Select(s => s.Value)];
            var first = _unit.Steps(operands);
            return [.. first, .. _operands.Steps.Select((s, i) => b.LocalDecl(s.Local, operands[i])), .. _unit.Steps(values)];
        }

        public void Dispose()
        {
            _num._once = null;
            _unit.Dispose();
        }
    }
}
