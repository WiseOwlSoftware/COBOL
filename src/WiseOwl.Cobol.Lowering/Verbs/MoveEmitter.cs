// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;


/// <summary>The MOVE-family emitter (P7 Step 9g — a real collaborator over the per-unit
/// <see cref="EmitContext"/>, extracted from the orchestrator partial): the pure per-kind MOVE renderer
/// (the dispatch travels on <c>BoundMove.Kinds</c>, P7 Step 7). Its elementary stores take their conversion from
/// <paramref name="converter"/>, the ONE MOVE conversion law Report Writer's synthetic print items, INITIALIZE's implicit stores and the
/// activation boundary share.</summary>
internal sealed class MoveEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places,
    ReceiverBracketEmitter brackets, DebugTriggerEmitter debug, ElementaryMoveConverter converter)
{
    /// <summary>Render one MOVE — a PURE per-store renderer since P7 Step 7: the dispatch travels on the node
    /// (<see cref="BoundMove.Stores"/>, classified once by <see cref="MoveClassifier"/> at construction — ISO
    /// §2023:14.9.25.4 GR4's elementary-vs-group decision incl. the sender side, NC105A MOVE-TEST-F1-16/-17/-20/-36/-38);
    /// the emitter re-derives nothing.
    /// <para>⛔ The SENDER is read per target off the store, never off <c>m.Source</c>: §2023:14.9.25.4 GR2/GR3
    /// substitute the figurative constant SPACE / ZERO for a zero-length literal-1 PER RECEIVING OPERAND
    /// (excluding a dynamic-length one), so one statement can legitimately store two different senders.
    /// Rendering <c>m.Source</c> here is the defect that shape prevents.</para>
    /// <para>It returns the statements of every receiver's store, in order.</para></summary>
    public ImmutableArray<Tree.EmitStmt> Emit(BoundMove m)
    {
        var body = ImmutableArray.CreateBuilder<Tree.EmitStmt>();
        // ⛔ Each receiver is accessed and stored in turn, so an object-property receiver has its
        // accessors placed around ITS store (ISO §2023:14.9.25.4 GR1 — item identification for identifier-2 is performed
        // immediately before the data is moved to the respective data item).
        for (int i = 0; i < m.Targets.Count; i++)
        {
            int at = i;
            body.AddRange(brackets.Receive(m.Targets[at], null, () => EmitReceiver(m, at)));
        }
        return body.ToImmutable();
    }

    /// <summary>The access-and-store of receiving operand <paramref name="i"/> of <paramref name="m"/> — the body of
    /// <see cref="Emit"/>'s per-receiver loop.</summary>
    private ImmutableArray<Tree.EmitStmt> EmitReceiver(BoundMove m, int i)
    {
        var target = m.Targets[i];
        var (source, kind, origin) = m.Stores[i];
        var overlap = m.Stores[i].Overlap;
        // ⛔ The sending operand is evaluated BEFORE this receiver is identified (ISO §2023:14.9.25.4 GR1 —
        // identifier-1's reference modifier, subscript or function-identifier is evaluated "immediately before data is
        // moved to the first of the receiving operands", and "Item identification for identifier-2 is performed
        // immediately before the data is moved to the respective data item"), so every store below is ordered
        // through PlaceIdentification.SenderFirst. A move whose carrying statement identifies the receiver first keeps C#'s
        // order (INITIALIZE — ImplicitMovePhrase.ReceiverIdentifiedFirst), and so does an overlap prefill (Stores).
        bool senderFirst = m.ImplicitOf is not { ReceiverIdentifiedFirst: true };
        // The store identifies the receiver, and a debugging section that describes it reads that identification (§1985:VI.6.19.4 GR2: "Any length
        // evaluation or subscripting associated with identifier-2 is evaluated immediately before the data is moved to the respective data item").
        // The classification asks the receiver as bound.
        var identified = debug.IdentifiedAtStore(target);
        // ⛔ ISO §2023:14.9.25.4 GR1's ZERO-LENGTH-ITEM clause — "If identifier-1 is a zero-length item, it is as
        // if literal-1 were specified as a zero-length literal" — which lands in the GR2/GR3 substitution the
        // store above already carries for a written literal. Whether the sending ITEM is zero-length is a
        // RUNTIME state (§2023:8.5.1.10), so this is the one arm of the rule that must be a runtime test; the
        // classifier decides WHEN one is needed and over which sending place (ZeroLengthItemMove reads the length once).
        // ⛔ BOTH ARMS ARE THE STATEMENT'S OWN DISPATCH. GR1's substitution changes the move's KIND — a
        // group sender becomes a literal one, so GR4's first sentence makes the zero-length arm an
        // ELEMENTARY move while the non-zero arm stays the group move — and the zero arm's
        // kind is whatever the substituted figurative dispatches to against THIS receiver: the image fill
        // into a numeric one, the edited fill into an edited one, a slice fill into a reference-modified
        // one, a group fill into a group.
        if (MoveClassifier.ZeroLengthItemRoute(source, target) is { } zlSend)
        {
            var fig = MoveClassifier.ZeroLengthItemFigurative(zlSend);
            var figKind = MoveClassifier.Kind(fig, target);
            return [ZeroLengthItemMove.Build(ctx, new OperandCharacters(num), zlSend,
                () => OneStatement(Stores(identified, fig, figKind, MoveSenderOrigin.ZeroLengthItem, senderFirst, default)),
                () => OneStatement(Stores(identified, source, kind, origin, senderFirst, overlap)))];
        }
        var stores = Stores(identified, source, kind, origin, senderFirst, overlap);
        return [.. stores, .. EmitElementMoves(m, i)];
    }

    /// <summary>The statements of ONE receiving operand's store (<see cref="EmitReceiver"/>; GR1's zero-length-item test places two of them in its arms), by the overlap the
    /// binder decided (<see cref="MoveOverlap"/>, carried on <see cref="MoveStore.Overlap"/>) and the store's bound <see cref="MoveKind"/>.
    /// <para>⛔ ISO §2023:14.6.10 GR1 / Annex A.2 item 36 — operands that overlap have an UNDEFINED result, so what WiseOwl COBOL does is documented (docs/CONFORMANCE.md §3
    /// D-OVL1/D-OVL2, kb/Work PB1907): the receiver is written while the sender is still being read, exactly as GnuCOBOL's <c>libcob</c> does, and only where the overlap is a
    /// compile-time fact. The four in-place kinds ARE the whole store (<see cref="InPlaceStore"/>); <see cref="OverlapStoreKind.LeadingSpaces"/> prepares the receiver
    /// (<see cref="OverlapPrefill"/>), and the ordinary store that follows keeps C#'s receiver-first order, since the prefill already identified the receiver.</para></summary>
    private Tree.EmitStmt[] Stores(Place target, BoundOperand source, MoveKind kind, MoveSenderOrigin origin, bool senderFirst, OverlapStore overlap) => overlap.Kind switch
    {
        OverlapStoreKind.DisplayToDisplay or OverlapStoreKind.PackedToDisplay or OverlapStoreKind.AlphanumericToDisplay or OverlapStoreKind.DisplayToPacked =>
            [InPlaceStore(target, source, overlap)],
        OverlapStoreKind.LeadingSpaces => [OverlapPrefill(target, overlap), Store(target, source, kind, origin, senderFirst: false)],
        _ => [Store(target, source, kind, origin, senderFirst)],
    };

    /// <summary>One arm's statements as one statement: the store itself, or the block of a prefill and its store.</summary>
    private Tree.EmitStmt OneStatement(Tree.EmitStmt[] statements) => statements is [var one] ? one : RequiredTree().Builder.Block([.. statements]);

    private TreeEmission RequiredTree() => ctx.RequiredTree("MoveEmitter");

    /// <summary>⛔ THE STORE OF ONE RECEIVING OPERAND BY ITS BOUND KIND, as nodes of family Move (the dispatch travels on the node, <see cref="BoundMove.Stores"/>, classified
    /// once by <see cref="MoveClassifier"/>): a group receiver is <see cref="GroupMove.BuildGroup"/>'s by the arm <see cref="GroupRoute"/> decides, a group sender into an
    /// elementary receiver <see cref="GroupMove.BuildToElementary"/>'s, an alphanumeric fill into a numeric receiver <see cref="NumericMove.BuildFillImage"/>'s, and every
    /// elementary conversion <see cref="ElementaryStore"/>'s. A place with no tree is the <see cref="PlaceTree.UnbuiltPlaceException"/> its builder throws.</summary>
    private Tree.EmitStmt Store(Place target, BoundOperand source, MoveKind kind, MoveSenderOrigin origin, bool senderFirst) => kind switch
    {
        MoveKind.Group => GroupMove.BuildGroup(ctx, new OperandCharacters(num), target, source, GroupRoute(target, source), senderFirst),
        MoveKind.GroupToElementary => GroupMove.BuildToElementary(ctx, new OperandCharacters(num), target, source, senderFirst),
        // WHY this store may be a fill decides how an unstorable one is NAMED (FillCite): the provenance rides the STORE, a bind-time fact.
        MoveKind.FigurativeToNumericImage => NumericMove.BuildFillImage(ctx, target, source, FillCite(origin)),
        MoveKind.Convert or MoveKind.FillNumber => ElementaryStore(target, source, kind, senderFirst),
        _ => throw new InvalidOperationException($"MoveKind {kind} has no store"),
    };

    /// <summary>⛔ THE STORE OF AN ELEMENTARY MOVE (<see cref="MoveKind.Convert"/>, and <see cref="MoveKind.FillNumber"/>, a fill that sends a number, decided at bind):
    /// the sending operand converted by THE ONE MOVE conversion law (<see cref="ElementaryMoveConverter.Convert"/>, editing and alignment included, §2023:14.9.25.4 GR6) and
    /// written into the receiver, the sender first (<see cref="PlaceIdentification.SenderFirst(Tree.EmitBuilder, bool, BoundOperand, Place, Tree.EmitExpr, Tree.EmitType, Func{Tree.EmitExpr, Tree.EmitStmt?})"/>).
    /// An ANY LENGTH receiver stores at the CARRIER's current length (§2023:13.18.2.4 GR1: the item is n repetitions of its picture symbol, n the activating argument's
    /// length). A reference-modified receiver is <see cref="SliceStore"/>'s. The family packages that state a store of their own shapes more directly take theirs first:
    /// <see cref="NumericMove"/> (a numeric receiver of a native carrier) and <see cref="ComputedNumericMove"/> (a computed sender).</summary>
    private Tree.EmitStmt ElementaryStore(Place target, BoundOperand source, MoveKind kind, bool senderFirst)
    {
        if (NumericMove.TryBuild(ctx, target, source, senderFirst, out var number)) return number;
        if (kind is MoveKind.Convert && ComputedNumericMove.TryBuild(ctx, num, target, source, senderFirst, out var computed)) return computed;
        var tree = RequiredTree();
        var b = tree.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        if (target is RefModPlace slice) return SliceStore(tree, slice, source, senderFirst);
        var value = converter.Convert(source, target.Item, target.Item.IsAnyLength ? () => ReceivingStore.AnyLengthWidth(b, tree.Places, target) : null);
        return PlaceIdentification.SenderFirst(b, senderFirst, source, target, value, value.Type, v => tree.Places.Write(target, v))!;
    }

    /// <summary>The elementary-move store into a REFERENCE-MODIFIED receiver — ISO §2023:8.4.3.3.4 GR6's unique data item, "an elementary data item without the JUSTIFIED
    /// clause" of <see cref="RefModPlace.Category"/>'s category (alphanumeric, national or boolean; never numeric or edited). Its length is a run-time value, so the splice
    /// (<see cref="PlaceTree.Write"/>) is §2023:14.6.8's alignment — left-justified, space filled (boolean-zero filled, §2023:14.6.8.6), truncated on the right — and a
    /// figurative constant or <c>ALL literal-1</c> fills EVERY position of the slice (§2023:8.3.3.6.4 GR2: "the string of characters is repeated character by character until
    /// the size of the resultant string is greater than or equal to the number of character positions in the associated data item"), its fill character read from the
    /// slice's CLASS. Every other sender is <see cref="ElementaryMoveConverter.SendingCharacters(BoundOperand, Place)"/> — THE characters every elementary character
    /// receiver takes, so §2023:14.9.25.4 GR6 a)'s sign rule is written once for the whole item and the slice alike.</summary>
    private Tree.EmitStmt SliceStore(TreeEmission tree, RefModPlace slice, BoundOperand source, bool senderFirst)
    {
        var b = tree.Builder;
        return source switch
        {
            BoundFigurative fig => tree.Places.WriteFill(slice, b.Constant(SliceText, MoveClassifier.FillFor(fig, slice).ToString())),
            BoundAllLiteral all => tree.Places.WriteFill(slice, b.Constant(SliceText, all.Literal)),
            _ => PlaceIdentification.SenderFirst(b, senderFirst, source, slice, converter.SendingCharacters(source, slice), SliceText, v => tree.Places.Write(slice, v))!,
        };
    }

    private static readonly Tree.PrimitiveType SliceText = new(Tree.Primitive.String);


    /// <summary>ISO §2023:14.6.9.2's last sentence, after a §2023:14.9.25.4 GR9 group transfer into receiver
    /// <paramref name="target"/>: "Correspondingly numbered elements are moved according to the rules of the MOVE
    /// statement". The group transfer moved each corresponding table as element IMAGES and fixed
    /// the receiving table's capacity (recreated from the sender, raised to its minimum, §2023:14.6.9.2); each pair whose
    /// elementary elements differ in description then has its elements re-moved by the BOUND element MOVE — the
    /// ONE MOVE path, so the conversion is §2023:14.9.25.4 GR6's and never a second copy of it. The loop runs over
    /// §2023:14.6.9.1's current capacities read after the transfer, to the smaller of the two: rule 1's superfluous
    /// sending elements are not moved, and rule 2's receiving elements past the sender stay space filled. Reached
    /// only from the GR9 arm (the zero-length-item route excludes it, so the two arms never interleave).</summary>
    private ImmutableArray<Tree.EmitStmt> EmitElementMoves(BoundMove m, int target)
    {
        var body = ImmutableArray.CreateBuilder<Tree.EmitStmt>();
        foreach (var e in m.ElementMoves)
        {
            if (e.Target != target) continue;
            if (e is not { Move: { } move, SendingCount: { } sc, ReceivingCount: { } rc })
            {
                string reason = e.Unsupported ?? "the element moves of a variable-length group MOVE (ISO §2023:14.6.9.2)";
                var tree = ctx.RequiredTree("MoveEmitter");
                using var family = tree.Builder.Family(Tree.EmitFamily.Move);
                body.Add(EmitText.LoudStmt(tree.Builder, reason));
                continue;
            }
            var head = ElementLoopHeadOf(e.Var, sc, rc);
            body.Add(ElementLoop(head, Emit(move)));
        }
        return body.ToImmutable();
    }

    /// <summary>The head of <see cref="EmitElementMoves"/>'s loop over one pair of tables as nodes of family Move: the loop variable <paramref name="var"/>, declared to
    /// <see cref="PlaceTree"/> so the element MOVE's places name it, and its bound, the smaller of the two current counts (<c>Math.Min</c>), a second variable of the one
    /// declaration. A count <see cref="PlaceTree.OccurrenceCount"/> builds no tree for is refused there, by name.</summary>
    private ElementLoopHead ElementLoopHeadOf(MethodLocal var, AllCount sending, AllCount receiving)
    {
        var tree = ctx.RequiredTree("MoveEmitter");
        var b = tree.Builder;
        Tree.EmitExpr bound;
        using (b.Family(Tree.EmitFamily.Move))
            bound = b.Call(Tree.RuntimeRefs.Math.Min_Int64_Int64, null, tree.Places.OccurrenceCount(sending), tree.Places.OccurrenceCount(receiving));
        string v = LocalNames.Of(var);
        var index = b.NewLocal(v, ElementIndex);
        tree.Places.Declare(var, index);
        return new ElementLoopHead(b, index, b.NewLocal(v + "n", ElementIndex), bound);
    }

    /// <summary>The loop of <paramref name="head"/> as one <see cref="Tree.For"/> of family Move: <c>for (long v = 1, vn = bound; v &lt;= vn; v = v + 1)</c>, each pass
    /// <paramref name="body"/>, the element MOVE's nodes when every store of it is one, else the one hatch of its text.</summary>
    private static Tree.For ElementLoop(ElementLoopHead head, System.Collections.Immutable.ImmutableArray<Tree.EmitStmt> body)
    {
        var b = head.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        return b.For([b.LocalDecl(head.Index, b.Constant(ElementIndex, 1L)), b.LocalDecl(head.Last, head.Bound)],
            b.Binary(Tree.BinaryOp.LessOrEqual, b.Load(b.LocalAt(head.Index)), b.Load(b.LocalAt(head.Last))),
            b.Store(b.LocalAt(head.Index), b.Binary(Tree.BinaryOp.Add, b.Load(b.LocalAt(head.Index)), b.Constant(ElementIndex, 1L))), b.Block(body));
    }

    /// <summary>An element loop's variable, its bound's variable and the bound, built before the body so the body's places name the variable.</summary>
    private sealed record ElementLoopHead(Tree.EmitBuilder Builder, Tree.Local Index, Tree.Local Last, Tree.EmitExpr Bound);

    private static readonly Tree.PrimitiveType ElementIndex = new(Tree.Primitive.Int64);


    /// <summary>The <see cref="OverlapStoreKind.LeadingSpaces"/> prefill (D-OVL2): the receiver's leading <see cref="OverlapStore.Positions"/> positions set to spaces before its
    /// store reads the sender, <c>CobolString.WindowInto</c> of the receiver's own characters. Only the leading positions: the sender may overlap the rest, which still holds
    /// its pre-move content when the store reads it.</summary>
    private Tree.EmitStmt OverlapPrefill(Place target, OverlapStore overlap)
    {
        var tree = RequiredTree();
        var b = tree.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        var characters = tree.Places.Read(target);
        if (!Tree.EmitTypeText.Is(characters.Type, Tree.Primitive.String))
            throw new InvalidOperationException($"the leading-spaces prefill of the overlapping receiver '{target.Item.CobolName}', read as a {Tree.EmitTypeText.Format(characters.Type)}: "
                + "MoveOverlap prefills only a receiver of characters (D-OVL2)");
        var prefilled = b.Call(Tree.RuntimeRefs.CobolString.WindowInto, null, characters, b.Constant(OverlapInt, 1), b.Constant(OverlapInt, overlap.Positions),
            b.Constant(OverlapString, new string(' ', overlap.Positions)), b.Constant(OverlapChar, ' '));
        return tree.Places.Write(target, prefilled);
    }

    /// <summary>The in-place store of one overlapping MOVE, for the four in-place kinds: both operands' STORAGE images (<see cref="GroupMove.StorageImageOf"/>) laid over each
    /// other at the static offset <see cref="OverlapStore.ReceiverAt"/> and converted in the library's own order of reads and writes (<c>OverlappingMove</c>), the receiver's
    /// image written back as it is into a receiver that holds its image, and decoded into a native one (the item a reference modification moves into itself) through the one
    /// crossing decode (<see cref="NumValue.CarrierOfImage(Tree.EmitBuilder, PlaceTree, Tree.EmitExpr, DataItem)"/>); the image is the receiver's own, so its value fits.</summary>
    private Tree.EmitStmt InPlaceStore(Place target, BoundOperand source, OverlapStore overlap)
    {
        var tree = RequiredTree();
        var b = tree.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        var from = source is BoundFieldOperand field ? field.Place
            : throw new InvalidOperationException($"an in-place overlapping MOVE from a {source.GetType().Name}: MoveOverlap decides an overlap only between two data items");
        var senderImage = GroupMove.StorageImageOf(tree, from);
        var receiverImage = GroupMove.StorageImageOf(tree, target);
        var toProfile = tree.Places.Profile(target.Item);
        var at = b.Constant(OverlapInt, overlap.ReceiverAt);
        Tree.EmitExpr stored;
        if (overlap.Kind == OverlapStoreKind.AlphanumericToDisplay)
            // The mode of the unit that DESCRIBES the receiver (§2023:12.3.7.4 GR14b), never the emitting unit's.
            stored = b.Call(Tree.RuntimeRefs.OverlappingMove.AlphanumericToDisplay, null, senderImage, receiverImage, at, toProfile,
                b.Constant(OverlapBool, target.Item.Pic!.DecimalPointIsComma));
        else
        {
            var convert = overlap.Kind switch
            {
                OverlapStoreKind.DisplayToDisplay => Tree.RuntimeRefs.OverlappingMove.DisplayToDisplay,
                OverlapStoreKind.PackedToDisplay => Tree.RuntimeRefs.OverlappingMove.PackedToDisplay,
                OverlapStoreKind.DisplayToPacked => Tree.RuntimeRefs.OverlappingMove.DisplayToPacked,
                _ => throw new InvalidOperationException($"overlap kind {overlap.Kind} is no in-place kind"),
            };
            stored = b.Call(convert, null, senderImage, receiverImage, at, tree.Places.Profile(from.Item), toProfile);
        }
        if (PlaceFacts.HoldsNumericImage(target)) return tree.Places.Write(target, stored);
        var carrier = NumValue.CarrierOfImage(b, tree.Places, stored, target.Item)
            ?? throw new InvalidOperationException($"the overlapping receiver '{target.Item.CobolName}' holds neither its image nor a native numeric carrier");
        return tree.Places.Write(target, carrier);
    }

    private static readonly Tree.PrimitiveType OverlapBool = new(Tree.Primitive.Boolean);
    private static readonly Tree.PrimitiveType OverlapInt = new(Tree.Primitive.Int32);
    private static readonly Tree.PrimitiveType OverlapString = new(Tree.Primitive.String);
    private static readonly Tree.PrimitiveType OverlapChar = new(Tree.Primitive.Char);

    /// <summary>Why a FILL is being stored into a numeric receiver — the rule to blame when the receiver has no
    /// character image to hold it (<see cref="NumericMove.BuildFillImage"/>'s narrow loud). Three provenances,
    /// three different rules, and only one of them is the removed construct.</summary>
    private static string FillCite(MoveSenderOrigin origin) => origin switch
    {
        MoveSenderOrigin.ZeroLengthLiteral =>
            "the figurative constant ISO §2023:14.9.25.4 GR2/GR3 substitutes for a zero-length literal-1 (legal "
            + "source at every edition — §2023:14.9.25.3 SR5 names only figurative constants written in the source)",
        MoveSenderOrigin.ZeroLengthItem =>
            "the figurative constant ISO §2023:14.9.25.4 GR1 substitutes when identifier-1 is a zero-length item at "
            + "run time (§2023:8.5.1.10), by way of GR2/GR3",
        _ => "an alphanumeric figurative constant — narrow pre-2023 residue of the move ISO 2023 removed, "
             + "§2023:14.9.25.3 SR5 / Annex E.2 item 1",
    };


    /// <summary>⛔ THE ARM OF A MOVE INTO A WHOLE GROUP, DECIDED ONCE (kb/Work PB6873), which <see cref="GroupMove.BuildGroup"/> builds: the leaf vector of two strong groups
    /// of one type, §2023:14.9.25.4 GR9's variable-length move, the memberwise copy of identical layouts, the loud Tier-C island, or GR4's image move.</summary>
    private GroupMoveRoute GroupRoute(Place target, BoundOperand source)
    {
        // ⛔ TWO STRONGLY-TYPED GROUPS OF ONE TYPE WITH AN OBJECT-REFERENCE OR POINTER LEAF: they have no
        // character image, and §2023:14.9.25.3 SR2 makes the sender "a group item of the same type", so their subordinates
        // correspond one to one and the move is the leaf vector — every reference SET, every other item its content —
        // through the ONE composer, which reads and writes a record struct and a group in a storage cell alike (a
        // cell-backed operand: an area formal, a group passed BY REFERENCE, a function's result temporary).
        // It precedes GR9's composer: a VARIABLE-LENGTH strong group with a reference leaf has no
        // current-extent carrier, and two groups of one type are GR9 a)'s "groups of equal length" whose every position,
        // dynamic-length item and table corresponds — the vector moves each one (a dynamic-capacity table as its
        // occurrences, §2023:14.6.9.2), so the binder's element moves, which skip a pair of identical descriptions, add none.
        if (ActivationCrossing.LeafCarried(target.Item)
            && source is BoundFieldOperand { Place: var sendPlace } && ActivationCrossing.LeafCarried(sendPlace.Item))
            return new(GroupMoveArm.Leaves);
        // ⛔ ISO §2023:14.9.25.4 GR9 GOVERNS FIRST — "If both the sending operand and the receiving
        // data item are group items and one or both is a variable-length group, the following rules apply".
        // GR4's plain group move is explicitly the OTHER case ("Any move that is not an elementary move, AND
        // DOES NOT REFERENCE A VARIABLE-LENGTH GROUP, is treated exactly as if it were an alphanumeric to
        // alphanumeric elementary move"), so this test precedes every GR4 path below — including
        // AlignedLeafPairs, which for two identically-laid-out variable-length groups produced the RIGHT answer
        // by accident and thereby hid the hole (the shape a first test covers).
        if (MoveClassifier.VariableLengthGroupSender(source, target) is not null) return new(GroupMoveArm.VariableLength);
        if (!target.Item.IsCharacterImage)
        {
            // A group MOVE is a content copy of the underlying representation, without conversion (ISO
            // §2023:14.9.25.4 GR4 — both operands treated as elementary alphanumeric). When the source is a group
            // whose flattened leaf LAYOUT is positionally identical to the receiver's (same usage / digits /
            // scale / sign / width leaf-by-leaf — NC107A's all-COMP U5 → U9), that representation copy is
            // exactly a memberwise leaf copy — kept FIRST: under the digit-image representation both paths are
            // correct (GR4's representation copy ≡ memberwise copy for identical layouts), but the memberwise
            // path skips the encode/decode round trip and is the locked NC107A shape.
            // C#'s receiver-first order is unobservable there: AlignedLeafPairs admits no OCCURS on
            // either ancestor chain, so no leaf carries a subscript or an occurs-depending length, and the one run-time
            // step left to either side, an omitted formal's guard, raises the same condition on both.
            if (source is BoundFieldOperand { Place.Item: { IsGroup: true } srcGroup }
                && AlignedLeafPairs(srcGroup, target.Item) is { } pairs
                && pairs.Select(p => (S: places.Of(p.Src), T: places.Of(p.Tgt))).ToList()
                    is { } resolved && resolved.All(r => r.S is not null && r.T is not null))
                return new(GroupMoveArm.AlignedLeaves, [.. resolved.Select(r => (r.S!, r.T!))]);
            // Non-aligned layouts (ST127A's 10-leaf WS twin → 11-leaf SD record) and class-view sources
            // (ST134A's SAME-RECORD-AREA window → SD record) fall through to the image path below: an
            // image-capable receiver distributes the source's character image via FromImage exactly like a
            // character group — its fixed-point leaves decode their zoned slices (GR4: filled without
            // consideration for the individual items, over the implementor digit-image representation). A pointer
            // or message-tag leaf decodes its positions as the token a file carried: a group with one is strongly typed
            // (§2023:13.18.60.3 SR14), so its only sender of another description is the record a READ INTO implies
            // (§2023:14.9.30.3 SR2, DataItem.IsImpliedRecord). Only the genuinely incapable receiver (a VARIABLE-LENGTH
            // group or a group with an object-reference leaf) stays loud (§1.4).
            if (!target.RecordImageCapable)   // the OPERAND's capability — a dynamic-table ELEMENT has an image
                return new(GroupMoveArm.Island);
        }
        return new(GroupMoveArm.Image);
    }

    /// <summary>Why a GR9 operand's §2023:8.5.1.12 components cannot be composed by THIS implementation — a named
    /// shape, never the generic Tier-C string, because the generic one blames "a dynamic-length /
    /// dynamic-capacity member" and a FIXED group operand has none (that would be a misattribution).
    /// Both residues are the pre-existing current-extent boundary published as CONFORMANCE.md DOC-A.1-57, not
    /// something GR9 introduces.</summary>
    internal static string VarShapeReason(DataItem g, string role) =>
        VariableLengthCompatibility.IsVariableLength(g)
            ? $"{role}, '{g.CobolName ?? g.ClrName}', is a variable-length group whose current extent this "
              + "implementation cannot compose (an OCCURS DEPENDING table inside a dynamic-capacity table's element or "
              + "beneath another table's element, or a member with no character image) "
              + "— ISO §2023:14.9.25.4 GR9 over §2023:8.5.1.12; CONFORMANCE.md DOC-A.1-57"
            : $"{role}, '{g.CobolName ?? g.ClrName}', is a fixed-length group whose record image this "
              + "implementation cannot lay out in character positions (a USAGE BIT leaf, or a leaf with no "
              + "character image) — ISO §2023:14.9.25.4 GR9 over §2023:8.5.1.12.3; DESIGN §4.2";

    /// <summary>The positionally-paired leaves of two groups whose flattened layouts are IDENTICAL — each pair
    /// shares usage, byte order, digit count, scale, sign (its placement included) and storage shape, and neither group involves OCCURS, REDEFINES,
    /// RENAMES or reference ambiguity (so <see cref="PlaceBuilder.ResolveItem"/> is exact). Null when the
    /// layouts differ — the caller falls back to the Tier-C loud guard. (ISO §2023:14.9.25.4 GR4: the group move
    /// copies the underlying representation; identical layouts make that a memberwise copy.)</summary>
    private static List<(DataItem Src, DataItem Tgt)>? AlignedLeafPairs(DataItem source, DataItem target)
    {
        // An OCCURS anywhere on the ancestor chain means the group reference is an ELEMENT (needs subscripts
        // this item-level resolution cannot supply) — not this fast path.
        for (var a = source; a is not null; a = a.Parent) if (a.Occurs is not null) return null;
        for (var a = target; a is not null; a = a.Parent) if (a.Occurs is not null) return null;
        var src = new List<DataItem>();
        var tgt = new List<DataItem>();
        if (!Flatten(source, src) || !Flatten(target, tgt) || src.Count != tgt.Count || src.Count == 0)
            return null;
        for (int i = 0; i < src.Count; i++)
        {
            var (a, b) = (src[i].Pic!, tgt[i].Pic!);
            if (!PicInfo.SameStoredForm(a, b) || a.Category != b.Category || a.Scale != b.Scale
                || a.Length != b.Length || src[i].StoreAsImage != tgt[i].StoreAsImage)
                return null;
        }
        return src.Zip(tgt).ToList();

        // Declaration-order leaves; false when the subtree has a shape the pairing cannot prove equivalent.
        static bool Flatten(DataItem item, List<DataItem> leaves)
        {
            if (item.Occurs is not null || item.RedefinesTargetName is not null
                || item.Renames66.Count > 0 || item.Class is not null)
                return false;
            if (!item.IsGroup)
            {
                if (item.Pic is null) return false;
                leaves.Add(item);
                return true;
            }
            foreach (var c in item.Children)
                if (!Flatten(c, leaves))
                    return false;
            return true;
        }
    }
}
