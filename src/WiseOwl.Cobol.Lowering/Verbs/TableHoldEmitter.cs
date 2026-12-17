// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>The emitter of <see cref="BoundHoldTableAll"/> (ISO §2023:8.4.3.2.4 GR2, §2023:15.3): the held form of a
/// table(ALL) function argument, as nodes of family <see cref="EmitFamily.Tables"/>.
/// <para>The walk is <c>IntrinsicArguments.AllArgs</c>'s - row-major over the ALL levels, outermost first, each level's range read when
/// the level is ENTERED as a function of the outer indices (§2023:15.3: "the first … specification being the identifier with each
/// subscript specified by the word ALL replaced by one, the next … the rightmost subscript specified by the word ALL incremented
/// by one") - written as nested loops over the SAME index vector the source's element place names (declared to <see cref="PlaceTree"/>),
/// with each element stored by the bound element copy (<see cref="BoundHoldTableAll.Copy"/>, an ordinary MOVE) into the next occurrence of the held
/// table. The held enumeration then ranges over the copy exactly as the source's did over the table.</para>
/// <para>When the held table is a dynamic-capacity table (a source level has no allocated maximum), the walk runs twice: the first
/// counts the elements and sets the capacity to the count (§2023:14.9.39 Format 14's <c>SET capacity TO</c>), the second stores them.</para></summary>
internal sealed class TableHoldEmitter(EmitContext ctx, ArithmeticEmitter arith, IStatementSink statements)
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);

    public void Emit(BoundHoldTableAll hold) => StatementNodes.Put(ctx, [Nodes(hold)]);

    /// <summary>The hold as one block of nodes. A level whose count has no tree (<see cref="PlaceTree.UnbuiltPlaceException"/>) is a defect of the place tree, and it surfaces.</summary>
    private EmitStmt Nodes(BoundHoldTableAll hold)
    {
        var tree = ctx.Tree ?? throw new InvalidOperationException("TableHoldEmitter: the unit has no emit tree (every program class and OO class half has one)");
        var b = tree.Builder;
        var places = tree.Places;
        using var family = b.Family(EmitFamily.Tables);
        string sourceName = LocalNames.Of(hold.Source.Indices.Local);
        string heldName = LocalNames.Of(hold.Held.Indices.Local);
        var source = b.NewLocal(sourceName, new ArrayType(Long));
        var held = b.NewLocal(heldName, new ArrayType(Long));
        var stored = b.NewLocal($"{heldName}_n", Long);
        places.Declare(hold.Source.Indices.Local, source);
        places.Declare(hold.Held.Indices.Local, held);
        EmitExpr? capacityTable = hold.Held.Counts is [AllCount.Capacity capacity] ? places.PathValue(capacity.Register.Table, AccessDir.Sending) : null;
        EmitExpr Stored() => b.Load(b.LocalAt(stored));
        EmitExpr Next() => b.Store(b.LocalAt(stored), b.Binary(BinaryOp.Add, Stored(), b.Constant(Long, 1L)));

        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        body.Add(b.LocalDecl(source, b.NewArray(Long, b.Constant(Int, hold.Source.Counts.Count))));
        body.Add(b.LocalDecl(held, b.NewArray(Long, b.Constant(Int, 1))));
        body.Add(b.LocalDecl(stored, b.Constant(Long, 0L)));
        if (capacityTable is not null)
        {
            body.Add(Walk(b, places, hold, 0, source, [b.Do(Next())]));
            body.Add(b.Do(b.Call(PlaceTree.Instance(RuntimeRefs.CobolDynTable_1.SetCapacity, (GenericInstance)capacityTable.Type), capacityTable,
                b.Convert(Stored(), Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64))));
            body.Add(b.Do(b.Store(b.LocalAt(stored), b.Constant(Long, 0L))));
        }
        var copy = StatementNodes.Written(ctx, b, () => statements.EmitStatement(hold.Copy));
        body.Add(Walk(b, places, hold, 0, source, [b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(held)), b.Constant(Int, 0)), Next())), .. copy]));
        // the count is a numeric data item, stored through its PICTURE
        if (hold.Count is { } countItem)
            body.AddRange(StatementNodes.Written(ctx, b, () => arith.StoreArith(countItem, new NumX(Stored(), 0), CobolRounding.Truncation)));
        // §2023:15.3 AR14: an ALL that yields no argument is EC-ARGUMENT-FUNCTION, raised where the argument is evaluated (GR2).
        body.Add(b.Do(b.Call(RuntimeRefs.IntrinsicArguments.RequireOccurrences, null, Stored())));
        return b.Commented(b.Block(body.ToImmutable()), "hold the table(ALL) argument at its place in the argument list (ISO §2023:8.4.3.2.4 GR2, §2023:15.3)",
            CommentPlacement.OwnLine);
    }

    /// <summary>The nested loops over the source's ALL levels, <c>for (long i = 1, n = count; i &lt;= n; i++) { source[level] = i; … }</c>; <paramref name="leaf"/> is the body at the
    /// innermost level.</summary>
    private static EmitStmt Walk(EmitBuilder b, PlaceTree places, BoundHoldTableAll hold, int level, Local source, ImmutableArray<EmitStmt> leaf)
    {
        string name = LocalNames.Of(hold.Source.Indices.Local);
        var i = b.NewLocal($"{name}_i{level}", Long);
        var n = b.NewLocal($"{name}_n{level}", Long);
        EmitExpr I() => b.Load(b.LocalAt(i));
        var inner = level + 1 == hold.Source.Counts.Count ? leaf : [Walk(b, places, hold, level + 1, source, leaf)];
        return b.For([b.LocalDecl(i, b.Constant(Long, 1L)), b.LocalDecl(n, places.OccurrenceCount(hold.Source.Counts[level]))],
            b.Binary(BinaryOp.LessOrEqual, I(), b.Load(b.LocalAt(n))),
            b.Store(b.LocalAt(i), b.Binary(BinaryOp.Add, I(), b.Constant(Long, 1L))),
            b.Block([b.Do(b.Store(b.ElementAt(b.Load(b.LocalAt(source)), b.Constant(Int, level)), I())), .. inner]));
    }
}
