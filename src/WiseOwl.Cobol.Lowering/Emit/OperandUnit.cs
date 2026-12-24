// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>
/// ⛔ THE ONE ORDER OF AN EVALUATION: THE OPERANDS, FROM LEFT TO RIGHT, THEN THE OPERATORS (docs/conformance/3/D-OPERAND-ORDER.md). "The identifiers within a statement are
/// evaluated in left to right order as the first operation of the execution of that statement" (§2023:14.6.4; §2014:14.6.4; §2002:14.5.4), so of <c>1 / Z + T (I)</c> with
/// Z zero and I out of range the exception condition is the subscript's.
/// <para>A UNIT is what is evaluated together: the initial evaluation of an arithmetic statement, a simple condition, an argument of a function, the expression of a subscript
/// or of a reference modifier, any other expression (<see cref="NumericRenderer.OpenUnit"/>). A unit is evaluated where it stands and never earlier: a condition
/// that a logical operator does not reach raises nothing (§2023:8.8.4.13).</para>
/// <para>THE MECHANISM. The renderers build the unit's value as one tree, whose evaluation interleaves operands and operators. They name to the unit, in the order written, each
/// operand whose evaluation a program can tell from the operators' (<see cref="Operand"/>), and each operator (<see cref="Operator"/>). Where the tree evaluates such an
/// operand after an operator that can fail, or after an operand written to its right, the operands up to that one are evaluated first, each into a local
/// (<see cref="Evaluated"/>, <see cref="Steps"/>), and the tree reads the locals. An evaluation is moved, never made twice, and a unit without such a pair keeps its tree.</para>
/// </summary>
/// <param name="b">The builder of the unit's nodes.</param>
/// <param name="names">The unit's generated names.</param>
/// <param name="everyOperand">The operands are evaluated by a step of their own, apart from the operators, so each is stated.</param>
internal sealed class OperandUnit(EmitBuilder b, NameAllocator names, bool everyOperand)
{
    private readonly Dictionary<EmitExpr, int> _operands = new(ReferenceEqualityComparer.Instance);
    private readonly HashSet<EmitExpr> _operators = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<EmitExpr, Local> _identified = new(ReferenceEqualityComparer.Instance);
    private int _written;

    /// <summary>Every operand is stated, not only one whose evaluation a program can tell from the operators'.</summary>
    public bool EveryOperand => everyOperand;

    /// <summary>State the next operand in the order written. <paramref name="nodes"/> are the spellings of its value, of which a consumer reads one
    /// (<see cref="NumX.WithPrecision"/>). A conversion is stated with what it converts, since a consumer may drop it.</summary>
    public void Operand(params ReadOnlySpan<EmitExpr?> nodes)
    {
        foreach (var node in nodes)
            for (var n = node; n is not null; n = (n as Conversion)?.Operand) _operands.TryAdd(n, _written);
        _written++;
    }

    /// <summary>State that <paramref name="node"/> is an operator's result.</summary>
    public void Operator(EmitExpr node) => _operators.Add(node);

    /// <summary>Can an operator whose result is <paramref name="node"/> fail? One that calls the run time or is checked can; the C# operator of a carrier that holds every
    /// result cannot, an <c>Int128</c> one among them (<see cref="NumNodes.Add"/>).</summary>
    private static bool CanFail(EmitExpr node)
    {
        while (node is Conversion { Operand: var converted }) node = converted;
        return node is not (Constant or Load or Unary or Binary { Checked: false })
            && !(node is Call { Target: MethodRef method } && (method == RuntimeRefs.Int128.op_Addition || method == RuntimeRefs.Int128.op_Subtraction
                || method == RuntimeRefs.Int128.op_Multiply || method == RuntimeRefs.Int128.op_UnaryNegation));
    }

    /// <summary>Evaluate every operand stated so far by a step of the statement's identification of its operands (<paramref name="hold"/>), which stands ahead of the unit: an
    /// operand written after them is evaluated there (<see cref="OperandIdentificationPhase"/>).</summary>
    public void IdentifyWritten(Func<EmitExpr, Local> hold)
    {
        foreach (var (node, _) in _operands.Where(o => o.Key is not Conversion).OrderBy(o => o.Value))
            _identified.Add(node, hold(node));
        _operands.Clear();
    }

    /// <summary>The steps that evaluate every operand stated, in the order written; the tree reads their locals (<see cref="Evaluated"/>).</summary>
    public ImmutableArray<EmitStmt> Identify()
    {
        var steps = ImmutableArray.CreateBuilder<EmitStmt>();
        IdentifyWritten(operand =>
        {
            var local = b.NewLocal(names.Next(NameStems.HeldOperand), operand.Type);
            steps.Add(b.LocalDecl(local, operand));
            return local;
        });
        return steps.ToImmutable();
    }

    /// <summary><paramref name="value"/>, the unit's whole tree, with its operands evaluated first where the tree would not evaluate them so: each held operand is captured by a
    /// pattern test, which always holds, and the value follows the one chain of them. The unit stays one expression, evaluated where it stands, and as deep as its value however many
    /// operands are held.</summary>
    public EmitExpr Evaluated(EmitExpr value)
    {
        EmitExpr[] values = [value];
        var held = Order(values);
        value = values[0];
        if (held.Count > 0)
            value = b.Conditional(b.Chain(LogicalOp.AndAlso, [.. held.Select(h => b.IsPattern(h.Operand, b.VarPattern(), h.Local))]), value, b.Default(value.Type));
        return value;
    }

    /// <summary>The steps that evaluate the held operands of a unit whose <paramref name="values"/> several statements read, given in the order those statements evaluate them.
    /// The values are rewritten to read the locals.</summary>
    public ImmutableArray<EmitStmt> Steps(Span<EmitExpr> values)
    {
        var held = Order(values);
        return [.. held.Select(h => b.LocalDecl(h.Local, h.Operand))];
    }

    /// <summary>The operands to evaluate first, in the order written. <paramref name="values"/> are rewritten to read them.</summary>
    private List<(Local Local, EmitExpr Operand)> Order(Span<EmitExpr> values)
    {
        var held = new List<(Local Local, EmitExpr Operand)>();
        if (_operands.Count == 0 && _identified.Count == 0) return held;
        var walk = new EvaluationWalk(this);
        foreach (var value in values) walk.Visit(value);

        var reads = new Dictionary<EmitExpr, Local>(_identified, ReferenceEqualityComparer.Instance);
        foreach (var (node, _) in walk.Operands.Where(o => o.Written < walk.First).OrderBy(o => o.Written))
        {
            var local = b.NewLocal(names.Next(NameStems.HeldOperand), node.Type);
            held.Add((local, node));
            reads.Add(node, local);
        }
        if (reads.Count > 0)
            for (int i = 0; i < values.Length; i++)
                values[i] = EmitRewrite.Rewrite(values[i], n => n is EmitExpr e && reads.TryGetValue(e, out var local) ? b.Load(b.LocalAt(local)) : null);
        return held;
    }

    /// <summary>The unit's tree walked in the order it is evaluated: what a node reads before the node.</summary>
    private sealed class EvaluationWalk(OperandUnit unit) : IEmitShapeSink
    {
        private readonly HashSet<EmitExpr> _met = new(ReferenceEqualityComparer.Instance);
        private int _last = -1;
        private bool _operatorBefore;

        /// <summary>The operands the tree evaluates, each once, with its place in the order written.</summary>
        public List<(EmitExpr Node, int Written)> Operands { get; } = [];

        /// <summary>How many of the operands written are to be evaluated first: those up to the last one the tree evaluates too late.</summary>
        public int First { get; private set; }

        public void Visit(EmitNode node)
        {
            if (node is Lambda) return;   // a body of its own, which its caller evaluates
            if (node is not EmitExpr e)
            {
                EmitShape.Describe(node, this);
                return;
            }
            if (unit._identified.ContainsKey(e)) return;
            if (unit._operands.TryGetValue(e, out int written))
            {
                if (_operatorBefore || written < _last) First = Math.Max(First, written + 1);
                _last = Math.Max(_last, written);
                if (_met.Add(e)) Operands.Add((e, written));
                return;
            }
            EmitShape.Describe(e, this);
            _operatorBefore |= unit._operators.Contains(e) && CanFail(e);
        }

        public bool DescribesScalars => false;
        public void Begin(string kind) { }
        public void End() { }
        public void Scalar(string name, object? value) { }
        public void BeginList(string name, int count) { }
        public void EndList() { }
        public void ScalarItem(object? value) { }
        public void Item(object? node) => Child("", node);

        public void Child(string name, object? node)
        {
            if (node is EmitNode n) Visit(n);
        }
    }
}
