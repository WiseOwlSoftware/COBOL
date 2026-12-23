// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Emit;

/// <summary>The comparison of two tables whose capacities are run-time values (ISO §2023:14.6.9.3), one loop over their occurrences.</summary>
internal sealed partial class ConditionRenderer
{
    private static readonly PrimitiveType OccurrenceNumber = new(Primitive.Int64);

    /// <summary><c>for (long v = 1, vl = left capacity, vr = right capacity; v &lt;= vl || v &lt;= vr; v = v + 1) { step }</c>, evaluated each time the
    /// condition is (<see cref="ConditionNodes.Evaluated"/>). The step returns true where the occurrence is in the order asked for and false where it is
    /// not equal; a loop that ends has compared equal tables, which makes an equality true and an order false.</summary>
    public EmitExpr Visit(BoundTableComparison n)
    {
        var b = K.B;
        var tree = ctx.RequiredTree("the comparison of two dynamic-capacity tables");
        // the loop's variables and environment are identities of the body it stands in, which its own builder allocates: one of another builder's could be a parameter's
        var (places, ids) = (tree.Places, tree.Builder);
        string name = LocalNames.Of(n.Var);
        var occurrence = ids.NewLocal(name, OccurrenceNumber);
        places.Declare(n.Var, occurrence);
        var init = ImmutableArray.CreateBuilder<LocalDecl>();
        init.Add(b.LocalDecl(occurrence, b.Constant(OccurrenceNumber, 1L)));
        Local? left = Capacity(n.LeftCount, "l"), right = Capacity(n.RightCount, "r");

        EmitExpr within = left is null ? Has(right!) : right is null ? Has(left) : b.Logical(LogicalOp.OrElse, Has(left), Has(right));
        Block body = left is null ? Step(n.RightOnly!) : right is null ? Step(n.LeftOnly!)
            : b.Block(b.If(b.Logical(LogicalOp.AndAlso, Has(left), Has(right)), Step(n.Both!), b.Block(b.If(Has(left), Step(n.LeftOnly!), Step(n.RightOnly!)))));
        var next = b.Store(b.LocalAt(occurrence), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(occurrence)), b.Constant(OccurrenceNumber, 1L)));
        // A step's condition may be evaluated in a lambda of its own (a table in the element, compared by this node again), which reads this loop's
        // counter: the loop's variables are then captured in its environment (Closures).
        using var family = ids.Family(EmitFamily.Conditions);
        return K.Evaluated(b.Block(Closures.Convert(ids, [b.For(init.ToImmutable(), within, next, body), b.Return(K.Flag(!n.Orders))])));

        Local? Capacity(AllCount? count, string suffix)
        {
            if (count is null) return null;
            var last = ids.NewLocal(name + suffix, OccurrenceNumber);
            init.Add(b.LocalDecl(last, places.OccurrenceCount(count)));
            return last;
        }

        EmitExpr Has(Local last) => b.Binary(BinaryOp.LessOrEqual, b.Load(b.LocalAt(occurrence)), b.Load(b.LocalAt(last)));
    }

    /// <summary>One occurrence: true where it decides the order asked for, false where its elements are not equal, else on to the next one.</summary>
    private Block Step(TableComparisonStep step)
    {
        var b = K.B;
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        if (step.Decides is { } decides) statements.Add(b.If(Node(decides), b.Block(b.Return(K.Flag(true)))));
        statements.Add(b.If(K.Not(Node(step.Continues)), b.Block(b.Return(K.Flag(false)))));
        return b.Block(statements.ToImmutable());
    }
}
