// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The INITIALIZE verb as emit-tree nodes: the bind-time expansion's steps become stores (<see cref="PlaceTree"/>'s, through
/// a shape it builds nothing for refused by <see cref="PlaceTree.UnbuiltPlaceException"/>), a <see cref="For"/> per OCCURS dimension and an if / else-if chain per per-occurrence select. The implicit MOVE
/// is the MOVE family's (<see cref="MoveEmitter.Emit"/>).
/// </summary>
internal sealed class InitializeEmitter(EmitContext ctx, MoveEmitter move, PtrEmitter ptr, DebugTriggerEmitter debug, DispatchState dispatch, IStatementSink statements) : IInitializeActionVisitor<ImmutableArray<EmitStmt>>
{
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);

    /// <summary>The VALUE recipe's home.</summary>
    private DataEmitter Data => ctx.DataDivision;

    private EmitBuilder B => dispatch.Builder;

    /// <summary>The place tree of the unit the statement stands in, whose stores, reads, counts and positions every step builds.</summary>
    private PlaceTree Places => ctx.RequiredTree("an INITIALIZE statement").Places;

    /// <summary>INITIALIZE (ISO §2023:14.9.20), render the bind-time expansion: each <see cref="InitializeStore"/> IS
    /// the spec's implicit elementary MOVE (GR4), emitted through the one MOVE store path (<see cref="MoveEmitter.Emit"/> →
    /// <c>ElementaryMoveConverter.Convert</c>, so REPLACING/VALUE/default senders get identical conversion, editing, padding and
    /// truncation to an explicit MOVE; e.g. a numeric sender into a numeric-edited receiver edits, and the GR6c
    /// ZEROES default produces the edited zero, never spaces); each <see cref="InitializeLoop"/> is one OCCURS
    /// dimension (GR5b2, every occurrence), nested outermost-first. Actions are already in GR3/GR8 order.</summary>
    public ImmutableArray<EmitStmt> Emit(BoundInitialize ini)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        using var identification = _identification.Push(ini.StoreIdentification);
        // Each identifier-1 is its own implicit INITIALIZE statement (GR3), identified where that statement begins (after the
        // identifier-1s before it stored) so a debugging section that describes it reads that identification, not the written
        // statement's start (§1985:XV.3.2.4 GR14, GR24c).
        ImmutableArray<EmitStmt> again = ini.Written is { } written ? [.. debug.IdentifyAgain(written)] : [];
        if (again.Length > 0 || !ini.StoresUnconditionally) body.AddRange(Identified());   // identified here only where something reads it before the first store
        body.AddRange(again);
        if (ini.Written is { } receiver)
        {
            if (!ini.StoresUnconditionally) Identify(receiver, body);
            // The group is referenced (§2023:13.18.38.4 GR7), and the stores into its elementary items read no count when data-name-1 is one of them.
            else if (Places.ReceivingTest(receiver) is { } test) body.Add(test);
        }
        foreach (var action in ini.Actions) body.AddRange(EmitAction(action));
        return body.ToImmutable();
    }

    /// <summary>The identification of identifier-1 where no store of the expansion is sure to make it: "Item identification" evaluates its subscripts and its reference
    /// modifier when the statement references it (§2023:14.6.4), and identifier-1 "is the receiving operand" (§2023:14.9.20.3 SR7) whichever of its items the phrases select
    /// (docs/conformance D-INITIALIZE-NO-ITEM). An element past the current capacity of a dynamic-capacity table is created (§2023:8.5.1.9.3); a subscript out of
    /// range (§2023:8.4.2.3.4 GR2), a based item with no address, an omitted formal, a reference modifier out of range (§2023:8.4.3.3.4 GR5) and data-name-1 of an
    /// occurs-depending group (§2023:13.18.38.4 GR7) set their conditions.</summary>
    private void Identify(Place receiver, ImmutableArray<EmitStmt>.Builder body)
    {
        var b = B;
        body.AddRange(Places.ReferenceElements([receiver], AccessDir.Receiving));
        if (receiver.Undecorated is (MemberPlace or RedefViewPlace or DynTablePlace) and var storage && PlaceFacts.LocatingCanRaise(storage))
        {
            var located = Places.Located(storage);
            body.Add(b.LocalDecl(b.NewLocal(NameStems.InitializeReceiver.At(ctx.Names.Ordinal(NameSequence.StoreTemporary)), located.Type), located));
        }
        foreach (var test in ItemIdentification.BoundsTests(receiver))
            if (test.Subscript is null) body.Add(b.Do(Places.BoundsTest(test)));   // a subscript was tested where the storage was located
    }

    /// <summary>The steps that identify the statement's operands afresh for each implied MOVE (<see cref="BoundInitialize.StoreIdentification"/>).</summary>
    private readonly Scoped<IReadOnlyList<BoundStatement>> _identification = new();

    private IEnumerable<EmitStmt> Identified() => _identification.Over([]).SelectMany(step => statements.EmitStatement(step).Statements);

    /// <summary>One step of the expansion; a store is one implied MOVE, so its operands are identified immediately before it (§1985:VI.6.17.4 GR2, §1985:VI.6.19.4 GR2).</summary>
    private ImmutableArray<EmitStmt> EmitAction(InitializeAction action) =>
        action is InitializeLoop or InitializeOccurrenceSelect ? action.Accept(this) : [.. Identified(), .. action.Accept(this)];

    // ── each step of the expansion, through the generated exhaustive action visitor: a new action is a
    //    compile error here, never a step dropped in silence ──

    public ImmutableArray<EmitStmt> Visit(InitializeStore s)
    {
        // §2023:14.9.20.4 GR4, an implicit MOVE, one code path, receiver category by receiver category:
        // "Otherwise, the implicit statement is: MOVE sending-operand TO receiving-operand." The rule
        // exempts only the five pointer-ish categories (SET, the arms below); a COMP-1/COMP-2/float-*
        // receiver is category numeric (§2023:8.5.2), so it takes exactly the path its explicit MOVE takes,
        // ElementaryMoveConverter's float-receiver arm in Convert, which owns the GR6 d)4.a EC-DATA-OVERFLOW
        // check, the single/double store cast, and the windowed (image-stored, Tier-B) re-encode of an item stored
        // as its image. There is deliberately no float arm here: the float MOVE path is implemented backend-wide,
        // and a float arm that declines it would make one float leaf throw at run time for the whole statement.
        // The move comes from the binder, so it carries the storage facts the bind collects.
        return move.Emit(s.Move);
    }

    public ImmutableArray<EmitStmt> Visit(InitializeStoreValue s)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        // §2023:14.9.20.4 GR6a.3 for a receiver a MOVE would edit / justify / blank: the
        // result the rule asks for is the initial value, so it is the one §2023:13.18.63 VALUE recipe's image,
        // the same call the item's declaration, a report field and SET condition-name TO TRUE make.
        return [Places.Write(s.Target, Data.ValueOf(s.Target.Item, s.Raw))];
    }

    public ImmutableArray<EmitStmt> Visit(InitializeSetNull s)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        // §2023:14.9.20.4 GR4/GR6c: an implicit SET Target TO the predefined NULL (data-pointer → ManagedPointer.Null,
        // program-pointer → ProgramPointer.Null, object-reference → null). It is a SET, not a MOVE: the
        // item's initial state, matching SetEmitter.EmitSetPointer / ObjectReferenceEmitter.EmitSetObjectRef.
        return [Places.Write(s.Target, SeedNodes.DefaultOf(b, s.Target.Item.Pic!.InitialState))];
    }

    public ImmutableArray<EmitStmt> Visit(InitializeSetFrom s)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        // §2023:14.9.20.4 GR4 + GR6b: an implicit `SET Target TO identifier-2`, rendered as the SET statement
        // renders it for the same operand pair, SetEmitter.EmitSetPointer's straight handle copy for the
        // pointer family (§2023:14.9.39 Format 7), ObjectReferenceEmitter's Format-5 cast-and-copy for an object-reference
        // receiver (§2023:14.9.39.4 GR9, "reference copy"). §2023:14.9.20.3 SR3 has already refused literal-1 and SR4
        // the category mismatch, so the pair is a valid SET by the time it reaches here. A function-pointer's SET screens
        // the address it sends (§2023:14.9.39.4 GR14).
        if (s.Target.Item.Pic is { Category: PicCategory.FunctionPointer }) return ptr.EmitFunctionPointerCopy([s.Target], s.Source);
        var source = Places.Read(s.Source);
        if (s.Target.Item.Pic is { Category: PicCategory.ObjectReference })
        {
            var to = CarrierTypes.Of(s.Target.Item.Carrier);
            if (!EmitTypeText.Same(source.Type, to)) source = b.Convert(source, to, ConversionKind.Reference);
        }
        return [Places.Write(s.Target, source)];
    }

    public ImmutableArray<EmitStmt> Visit(InitializeLoop l)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        // One loop over the one occurrence-count model: a fixed OCCURS count, an
        // occurs-depending table's current count under §2023:13.18.38.4 GR8a, or a dynamic-capacity table's
        // current capacity under §2023:14.9.20.4 GR10 ("all the elements of the table up to current capacity
        // … are initialized … and the current capacity of the table is left unchanged", the capacity is
        // untouched because the stores go through RefReceiving within the bound, which never grows).
        var index = b.NewLocal(LocalNames.Of(l.Var), Long);
        Places.Declare(l.Var, index);
        var count = Places.OccurrenceCount(l.Count);
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var action in l.Body) body.AddRange(EmitAction(action));
        return [b.For([b.LocalDecl(index, b.Constant(Long, 1L))], b.Binary(BinaryOp.LessOrEqual, b.Load(b.LocalAt(index)), count),
            b.Store(b.LocalAt(index), b.Binary(BinaryOp.Add, b.Load(b.LocalAt(index)), b.Constant(Long, 1L))), b.Block(body.ToImmutable()))];
    }

    public ImmutableArray<EmitStmt> Visit(InitializeOccurrenceSelect sel)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        // ISO §2023:14.9.20.4 GR5c.1.c/GR6a3, the only per-occurrence arm of the expansion: a Format-2 (table)
        // VALUE keys a different literal to each occurrence, and the occurrences it does not key are not
        // receiving-operands under the VALUE phrase at all. The arms come last phrase first (§2023:13.18.63.4
        // GR15), so the if/else-if chain's first holding arm is the literal the occurrence takes.
        var arms = new List<(EmitExpr Test, Block Then)>();
        foreach (var arm in sel.Arms)
            arms.Add((OccurrenceTest(b, sel.Occurrences, arm.When), b.Block(EmitAction(arm.Do))));
        Block? otherwise = sel.Otherwise is { } fallback ? b.Block(EmitAction(fallback)) : null;
        if (arms.Count == 0)
            return otherwise?.Statements ?? [];          // no arm survived: the select degenerates to its tail
        If chain = b.If(arms[^1].Test, arms[^1].Then, otherwise);
        for (int k = arms.Count - 2; k >= 0; k--) chain = b.If(arms[k].Test, arms[k].Then, b.Block(chain));
        return [chain];
    }

    public ImmutableArray<EmitStmt> Visit(InitializeErrorAction e)
    {
        var b = B;
        using var family = b.Family(EmitFamily.InitializeAndValidate);
        return [EmitText.LoudStmt(b, e.Feature)];
    }

    /// <summary>The run-time test for one <see cref="InitializeOccurrenceArm"/>: each <see cref="OccurrenceSpan"/>
    /// the arm covers, the occurrence numbers it pins compared for equality, and the rank its terms weigh tested
    /// against the phrase's run and residue (<c>CobolTable.InSpan</c>), disjoined over the spans. Every weight and
    /// bound is a bind-time constant, so nothing but the occurrence numbers is read at run time.</summary>
    private EmitExpr OccurrenceTest(EmitBuilder b, IReadOnlyList<Position> occurrences, IReadOnlyList<OccurrenceSpan> spans)
    {
        var tests = spans.Select(s =>
        {
            var parts = s.Pinned.Select(p => (EmitExpr)b.Binary(BinaryOp.Equal, Places.LongPositionOf(occurrences[p.Occurrence]), b.Constant(Long, (long)p.Value))).ToList();
            if (s.Terms.Count > 0)
            {
                EmitExpr rank = b.Constant(Long, s.Constant);
                foreach (var t in s.Terms)
                    rank = b.Binary(BinaryOp.Add, rank, b.Binary(BinaryOp.Multiply,
                        b.Binary(BinaryOp.Subtract, Places.LongPositionOf(occurrences[t.Occurrence]), b.Constant(Long, 1L)), b.Constant(Long, t.Weight)));
                parts.Add(b.Call(RuntimeRefs.CobolTable.InSpan, null, rank, b.Constant(Long, s.Lo), b.Constant(Long, s.Hi), b.Constant(Int, s.Modulus), b.Constant(Int, s.Residue)));
            }
            return parts.Count == 0 ? b.Constant(Bool, true) : b.Chain(LogicalOp.AndAlso, parts);
        }).ToList();
        return b.Chain(LogicalOp.OrElse, tests);
    }
}
