// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics.CodeAnalysis;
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

    public void Emit(BoundHoldTableAll hold)
    {
        if (TryNodes(hold, out var nodes)) StatementNodes.Put(ctx, [nodes]);
        else HoldText(hold);
    }

    /// <summary>The hold as one block of nodes, or false for a unit that lowers no tree (an object-oriented method body, whose places are text) or a level whose count has no
    /// tree (a report writer DEPENDING level).</summary>
    private bool TryNodes(BoundHoldTableAll hold, [NotNullWhen(true)] out EmitStmt? block)
    {
        block = null;
        if (ctx.Tree is not { } tree) return false;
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
        EmitExpr? capacityTable = null;
        if (hold.Held.Counts is [AllCount.Capacity capacity]
            && !PlaceTree.TryBuild(() => places.PathValue(capacity.Register.Table, AccessDir.Sending), out capacityTable)) return false;
        // a level's range is read when the level is entered, so each is built inside its loop; a range with no tree refuses the whole hold before any node is put
        foreach (var count in hold.Source.Counts)
            if (!PlaceTree.TryBuild(() => places.OccurrenceCount(count), out _)) return false;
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
        block = b.Commented(b.Block(body.ToImmutable()), "hold the table(ALL) argument at its place in the argument list (ISO §2023:8.4.3.2.4 GR2, §2023:15.3)",
            CommentPlacement.OwnLine);
        return true;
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

    /// <summary>⛔ THE TABLES FAMILY'S DOOR (<see cref="EmitFamilies.Doors"/>): <see cref="Emit"/> as text, for a unit that lowers no tree (an object-oriented method body reads its
    /// places as text) and a level whose count has no tree. It dies when those units lower a tree.</summary>
    private void HoldText(BoundHoldTableAll hold)
    {
        var w = ctx.Writer;
        string source = LocalNames.Of(hold.Source.Indices.Local);
        string held = LocalNames.Of(hold.Held.Indices.Local);
        string stored = $"{held}_n";
        using (w.Block("// hold the table(ALL) argument at its place in the argument list (ISO §2023:8.4.3.2.4 GR2, §2023:15.3)"))
        {
            w.Line($"long[] {source} = new long[{hold.Source.Counts.Count}];");
            w.Line($"long[] {held} = new long[1];");
            w.Line($"long {stored} = 0;");
            if (hold.Held.Counts is [AllCount.Capacity capacity])
            {
                WalkText(hold, 0, source, () => w.Line($"{stored}++;"));
                w.Line($"{PlaceRenderer.RenderPath(capacity.Register.Table, AccessDir.Sending)}.SetCapacity({stored});");
                w.Line($"{stored} = 0;");
            }
            WalkText(hold, 0, source, () =>
            {
                w.Line($"{held}[0] = ++{stored};");
                statements.EmitStatement(hold.Copy);
            });
            if (hold.Count is { } count)
                arith.StoreArith(count, new NumX(stored, 0), CobolRounding.Truncation);
            w.Line(RuntimeApi.TableRequireOccurrences(stored));
        }
    }

    private void WalkText(BoundHoldTableAll hold, int level, string source, Action leaf)
    {
        var w = ctx.Writer;
        if (level == hold.Source.Counts.Count)
        {
            leaf();
            return;
        }
        string i = $"{source}_i{level}";
        string n = $"{source}_n{level}";
        using (w.Block($"for (long {i} = 1, {n} = (long)({PlaceRenderer.OccurrenceCount(hold.Source.Counts[level])}); {i} <= {n}; {i}++)"))
        {
            w.Line($"{source}[{level}] = {i};");
            WalkText(hold, level + 1, source, leaf);
        }
    }
}
