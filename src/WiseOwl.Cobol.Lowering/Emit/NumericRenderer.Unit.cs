// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The units of evaluation the numeric, the boolean and the condition renderers build in, and what each names to its unit (<see cref="OperandUnit"/> states the rule).</summary>
internal sealed partial class NumericRenderer
{
    /// <summary>The unit being built; null between units, and while an operand that is a unit's leaf is built (<see cref="OutsideUnit"/>).</summary>
    private OperandUnit? _unit;

    /// <summary>Open the unit of an evaluation, or take part in the one that is open: a public entry called for a part of a unit (a side of a relation, an operand of a sum)
    /// adds its operands to it.</summary>
    /// <param name="everyOperand">Each operand is stated, whether or not a condition of it can be told (<see cref="Hold(BoundHoldValue)"/>).</param>
    internal UnitScope OpenUnit(bool everyOperand = false) => new(this, joins: _unit is not null, everyOperand);

    /// <summary>Build what is no part of the open unit: a function's arguments, which are units of their own ("evaluated individually", §2023:8.4.3.2.4 GR2), and the steps of
    /// one identifier's identification.</summary>
    internal OutsideScope OutsideUnit() => new(this);

    /// <summary>A unit of evaluation, from the first operand built to the close (<see cref="OpenUnit"/>).</summary>
    internal readonly ref struct UnitScope
    {
        private readonly NumericRenderer _num;
        private readonly OperandUnit? _opened;

        internal UnitScope(NumericRenderer num, bool joins, bool everyOperand)
        {
            _num = num;
            if (!joins) num._unit = _opened = new OperandUnit(num.Context.NodeBuilder, num.Context.Names, everyOperand);
        }

        /// <summary>The unit's value, its operands evaluated first (<see cref="OperandUnit.Evaluated"/>); a part of a larger unit as it is.</summary>
        public EmitExpr Evaluated(EmitExpr value) => _opened?.Evaluated(value) ?? value;

        /// <summary><inheritdoc cref="Evaluated(EmitExpr)"/></summary>
        public NumX Evaluated(NumX value) => _opened is null ? value : With(value, _opened.Evaluated(Spelling(value)));

        /// <summary>The steps that evaluate the held operands of a unit whose two values the statements after them read, <paramref name="first"/> before
        /// <paramref name="second"/> (<see cref="OperandUnit.Steps"/>).</summary>
        public ImmutableArray<EmitStmt> Steps(ref NumX first, ref NumX second)
        {
            EmitExpr[] values = [Spelling(first), Spelling(second)];
            var steps = Steps(values);
            (first, second) = (With(first, values[0]), With(second, values[1]));
            return steps;
        }

        /// <summary>The steps that evaluate the held operands of a unit whose <paramref name="values"/> the statements after them read, in their order
        /// (<see cref="OperandUnit.Steps"/>).</summary>
        public ImmutableArray<EmitStmt> Steps(NumX[] values)
        {
            EmitExpr[] spellings = Array.ConvertAll(values, Spelling);
            var steps = Steps(spellings);
            for (int i = 0; i < values.Length; i++) values[i] = With(values[i], spellings[i]);
            return steps;
        }

        /// <summary><inheritdoc cref="OperandUnit.Steps"/></summary>
        public ImmutableArray<EmitStmt> Steps(Span<EmitExpr> values) =>
            (_opened ?? throw new InvalidOperationException("the operands of a statement are evaluated by steps inside another unit")).Steps(values);

        /// <summary><paramref name="value"/> over the locals that <paramref name="operands"/>, the steps of every operand stated, evaluate.</summary>
        public NumX Identified(NumX value, out ImmutableArray<EmitStmt> operands)
        {
            if (_opened is null) throw new InvalidOperationException("the operands of a value are evaluated by steps inside another unit");
            operands = _opened.Identify();
            return With(value, _opened.Evaluated(Spelling(value)));
        }

        /// <summary>The tree of a value: a value carried with its operands' precision is read through that pair.</summary>
        private static EmitExpr Spelling(NumX value) => value.WithPrecision ?? value.Node;

        /// <summary><paramref name="value"/> read through <paramref name="spelling"/>. It builds a numeric node of its own, for a caller that is a statement and has no
        /// scope of the shared kernels open.</summary>
        private static NumX With(NumX value, EmitExpr spelling)
        {
            if (ReferenceEquals(spelling, Spelling(value))) return value;
            if (value.WithPrecision is null) return value with { Node = spelling };
            using var scope = Numeric();
            return value with { Node = K.DecWithPrecisionValue(spelling), WithPrecision = spelling };
        }

        public void Dispose()
        {
            if (_opened is not null) _num._unit = null;
        }
    }

    /// <summary><see cref="OutsideUnit"/>'s scope.</summary>
    internal readonly ref struct OutsideScope
    {
        private readonly NumericRenderer _num;
        private readonly OperandUnit? _outer;

        internal OutsideScope(NumericRenderer num)
        {
            (_num, _outer) = (num, num._unit);
            num._unit = null;
        }

        public void Dispose() => _num._unit = _outer;
    }

    /// <summary>The read of a data item, an operand of the open unit: <paramref name="read"/> builds its identification and the taking of its content, one tree.</summary>
    internal EmitExpr ItemOperand(Func<EmitExpr> read)
    {
        if (_unit is null) return read();
        EmitExpr node;
        using (OutsideUnit()) node = read();
        if (_unit.EveryOperand || (CanRaise(function: false) && Evaluates(node))) _unit.Operand(node);
        return node;
    }

    /// <summary>The value of a function, an operand of the open unit. FUNCTION RANDOM is one wherever it stands: its evaluation changes the next one's value, whatever is
    /// checked.</summary>
    private NumX FunctionOperand(BoundIntrinsicCall call)
    {
        if (_unit is null) return ValueOf(call);
        NumX x;
        using (OutsideUnit()) x = ValueOf(call);
        if (_unit.EveryOperand || ((call.Sig.Id == IntrinsicFunction.Random || CanRaise(function: true)) && Evaluates(x.Node))) _unit.Operand(x.Node, x.WithPrecision);
        return x;
    }

    /// <summary>The value of a boolean function, an operand of the open unit.</summary>
    internal EmitExpr BooleanFunctionOperand(Func<EmitExpr> value)
    {
        if (_unit is null) return value();
        EmitExpr node;
        using (OutsideUnit()) node = value();
        if (_unit.EveryOperand || (CanRaise(function: true) && Evaluates(node))) _unit.Operand(node);
        return node;
    }

    /// <summary>An operator's result, stated to the open unit.</summary>
    private NumX Operator(NumX x)
    {
        _unit?.Operator(x.Node);
        if (x.WithPrecision is { } pair) _unit?.Operator(pair);
        return x;
    }

    /// <summary><inheritdoc cref="Operator(NumX)"/></summary>
    internal EmitExpr Operator(EmitExpr node)
    {
        _unit?.Operator(node);
        return node;
    }

    /// <summary>Can the evaluation of an operand raise a condition here? The statement checks one that identification, content or a function's arguments set; a clause, which is
    /// evaluated by a statement not known here, is asked of the compilation group. A size error is a condition of a function's evaluation and never of an item's: the
    /// arithmetic of a subscript is a unit of its own, evaluated ahead.</summary>
    private bool CanRaise(bool function) =>
        ecState.Active && (ecState.Info is { } info
            ? info.Enabled.Any(e => function || !ExceptionCatalog.SizeErrorNames.Contains(e.Ec))
            : function ? ctx.Data.UnitChecking.Reach.Function : ctx.Data.UnitChecking.Reach.Operand);

    /// <summary>Does <paramref name="node"/> do more than read a field? What raises a condition is a member of the run time.</summary>
    private static bool Evaluates(EmitExpr node) => EmitWalk.Find<Call>(node).Count > 0;
}
