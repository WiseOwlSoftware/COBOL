// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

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
    /// Rendering <c>m.Source</c> here is the defect that shape prevents.</para></summary>
    public void Emit(BoundMove m)
    {
        // ⛔ Each receiver is accessed and stored in turn, so an object-property receiver has its
        // accessors placed around ITS store (ISO §2023:14.9.25.4 GR1 — item identification for identifier-2 is performed
        // immediately before the data is moved to the respective data item).
        for (int i = 0; i < m.Targets.Count; i++)
        {
            int at = i;
            brackets.Receive(m.Targets[at], null, () => EmitReceiver(m, at));
        }
    }

    /// <summary>The access-and-store of receiving operand <paramref name="i"/> of <paramref name="m"/> — the body of
    /// <see cref="Emit"/>'s per-receiver loop.</summary>
    private void EmitReceiver(BoundMove m, int i)
    {
        var target = m.Targets[i];
        var (source, kind, origin) = m.Stores[i];
        // ⛔ The sending operand is evaluated BEFORE this receiver is identified (ISO §2023:14.9.25.4 GR1 —
        // identifier-1's reference modifier, subscript or function-identifier is evaluated "immediately before data is
        // moved to the first of the receiving operands", and "Item identification for identifier-2 is performed
        // immediately before the data is moved to the respective data item"), so every store below renders through
        // PlaceIdentification.SenderFirst. A move whose carrying statement identifies the receiver first keeps C#'s
        // order (INITIALIZE — ImplicitMovePhrase.ReceiverIdentifiedFirst), and so does an overlap prefill (EmitStore).
        bool senderFirst = m.ImplicitOf is not { ReceiverIdentifiedFirst: true };
        // The store identifies the receiver, and a debugging section that describes it reads that identification (§1985:VI.6.19.4 GR2: "Any length
        // evaluation or subscripting associated with identifier-2 is evaluated immediately before the data is moved to the respective data item").
        // The classification asks the receiver as bound.
        var identified = debug.IdentifiedAtStore(target);
        // ⛔ ISO §2023:14.9.25.4 GR1's ZERO-LENGTH-ITEM clause — "If identifier-1 is a zero-length item, it is as
        // if literal-1 were specified as a zero-length literal" — which lands in the GR2/GR3 substitution the
        // store above already carries for a written literal. Whether the sending ITEM is zero-length is a
        // RUNTIME state (§2023:8.5.1.10), so this is the one arm of the rule that must be a runtime test; the
        // classifier decides WHEN one is needed and over which sending place. The length is
        // read ONCE and both arms are the two stores the rule names, side by side.
        if (MoveClassifier.ZeroLengthItemRoute(source, target) is { } zlSend)
        {
            // The LENGTH to test is the sending operand's CURRENT one. For the elementary shapes (§2023:8.5.4
            // items 3, 4, and 6/9 after their materialization) that is the carrier's own `.Length`; for a
            // GROUP (items 1, 2, 5, 7) it is the group's SENDING VALUE, which §2023:13.18.38.4
            // GR8 a) already narrows to the occurs-depending current extent — through THE ONE group value
            // reader, because a bit or national group's plain Read() is its STRUCT and has no length at all
            // (`NG.Length` would be CS1061). Asking the plain place would also read the MAXIMUM extent
            // and the test could never fire. ZeroLengthItemMove reads the same two values as nodes.
            // ⛔ BOTH ARMS ARE THE STATEMENT'S OWN DISPATCH. GR1's substitution changes the move's KIND — a
            // group sender becomes a literal one, so GR4's first sentence makes the zero-length arm an
            // ELEMENTARY move while the non-zero arm stays the group move — and the zero arm's
            // kind is whatever the substituted figurative dispatches to against THIS receiver: the image fill
            // into a numeric one, the edited fill into an edited one, a slice fill into a reference-modified
            // one, a group fill into a group (the arm is not hard-wired to the elementary
            // store, so the route serves more than the numeric receivers).
            var fig = MoveClassifier.ZeroLengthItemFigurative(zlSend);
            var figKind = MoveClassifier.Kind(fig, target);
            // Both arms as nodes when the length and each store have one (kb/Work PB6894), under the conditions of the plain store's node below.
            if (m.Stores[i] is { Overlap.Kind: OverlapStoreKind.None }
                && ZeroLengthItemMove.TryBuild(ctx, zlSend, () => TryNode(identified, fig, figKind, senderFirst), () => TryNode(identified, source, kind, senderFirst), out var zlNode))
            {
                ctx.Writer.Node(zlNode);
                return;
            }
            ZeroLengthItemText(zlSend, identified, fig, figKind, source, kind, origin, senderFirst, m.Stores[i].Overlap);
            return;
        }
        // The elementary alphanumeric to alphanumeric store (kb/Work PB6871), the fixed-point numeric store into a native carrier (kb/Work PB6872, which states why
        // each other numeric shape keeps its text) and the group move (kb/Work PB6873) are emit-tree nodes, and so is a receiver identified again at its store into the
        // locals a debugging section reads (their declarations are PlaceTree's where they built, PlaceIdentification.Declare). An overlap prefill is a node before
        // the store it prepares (TryOverlapPrefill), and an in-place kind is the whole store's node (TryInPlaceStore); every other store keeps the text.
        if (m.Stores[i] is { Overlap.Kind: OverlapStoreKind.None } && TryNode(identified, source, kind, senderFirst) is { } node)
            ctx.Writer.Node(node);
        else if (TryInPlaceStore(identified, source, m.Stores[i].Overlap) is { } inPlace)
            ctx.Writer.Node(inPlace);
        else if (TryOverlapPrefill(identified, m.Stores[i].Overlap) is { } prefill)
        {
            ctx.Writer.Node(prefill);
            // The prefill identified the receiver, so the store keeps C#'s receiver-first order (EmitStore's rule), and the overlap is done.
            if (TryNode(identified, source, kind, senderFirst: false) is { } store) ctx.Writer.Node(store);
            else EmitStore(identified, source, kind, origin, senderFirst: false);
        }
        else
            EmitStore(identified, source, kind, origin, senderFirst, m.Stores[i].Overlap);
        EmitElementMoves(m, i);
    }

    /// <summary>⛔ A DOOR (kb/Work PB6906 decision 9, PB6939; <see cref="Tree.EmitFamilies.Doors"/>): §2023:14.9.25.4 GR1's zero-length-item test as text, for a test or a store
    /// <see cref="ZeroLengthItemMove"/> does not build: the sending operand's current length read once, the substituted figurative's store when it is zero and the statement's
    /// own store otherwise (<see cref="EmitReceiver"/> states the rule). It belongs to no family until the places and stores it renders convert.</summary>
    private void ZeroLengthItemText(MoveClassifier.ZeroLengthSender zlSend, Place identified, BoundOperand fig, MoveKind figKind, BoundOperand source, MoveKind kind,
        MoveSenderOrigin origin, bool senderFirst, OverlapStore overlap)
    {
        string len = zlSend.CurrentRecord is { } curRec ? RecordAreaImage.CurrentRecordLength(curRec)   // §2023:8.5.4 GR5 — the record length is §2023:13.18.43.4 GR16's byte count
            : zlSend.Place.Item.IsGroup
            ? $"{PlaceRenderer.SendingGroupValue(zlSend.Place, "zero-length-item test of")}.Length"
            : $"{PlaceRenderer.Read(zlSend.Place)}.Length";
        ctx.Writer.Line($"if ({len} == 0) {{");
        EmitStore(identified, fig, figKind, MoveSenderOrigin.ZeroLengthItem, senderFirst);
        ctx.Writer.Line("} else {");
        EmitStore(identified, source, kind, origin, senderFirst, overlap);
        ctx.Writer.Line("}");
    }

    /// <summary>The store of <paramref name="source"/> into <paramref name="target"/> as emit-tree nodes, by the kind's family package, or null when the store is none of
    /// theirs or a place has no tree (each package states what it leaves as text).</summary>
    private Tree.EmitStmt? TryNode(Place target, BoundOperand source, MoveKind kind, bool senderFirst) => kind switch
    {
        MoveKind.Convert when AlphanumericMove.TryBuild(ctx, target, source, senderFirst, out var node) => node,
        MoveKind.Convert or MoveKind.FillNumber when NumericMove.TryBuild(ctx, target, source, senderFirst, out var node) => node,
        MoveKind.Convert when ComputedNumericMove.TryBuild(ctx, num, target, source, senderFirst, out var node) => node,
        MoveKind.Group when GroupMove.TryBuildGroup(ctx, target, source, GroupRoute(target, source), senderFirst, out var node) => node,
        MoveKind.GroupToElementary when GroupMove.TryBuildToElementary(ctx, target, source, senderFirst, out var node) => node,
        MoveKind.FigurativeToNumericImage when NumericMove.TryBuildFillImage(ctx, target, source, out var node) => node,
        _ => null,
    };

    /// <summary>ISO §2023:14.6.9.2's last sentence, after a §2023:14.9.25.4 GR9 group transfer into receiver
    /// <paramref name="target"/>: "Correspondingly numbered elements are moved according to the rules of the MOVE
    /// statement". The group transfer moved each corresponding table as element IMAGES and fixed
    /// the receiving table's capacity (recreated from the sender, raised to its minimum, §2023:14.6.9.2); each pair whose
    /// elementary elements differ in description then has its elements re-moved by the BOUND element MOVE — the
    /// ONE MOVE path, so the conversion is §2023:14.9.25.4 GR6's and never a second copy of it. The loop runs over
    /// §2023:14.6.9.1's current capacities read after the transfer, to the smaller of the two: rule 1's superfluous
    /// sending elements are not moved, and rule 2's receiving elements past the sender stay space filled. Reached
    /// only from the GR9 arm (the zero-length-item route excludes it, so the two arms never interleave).</summary>
    private void EmitElementMoves(BoundMove m, int target)
    {
        var w = ctx.Writer;
        foreach (var e in m.ElementMoves)
        {
            if (e.Target != target) continue;
            if (e is not { Move: { } move, SendingCount: { } sc, ReceivingCount: { } rc })
            {
                string reason = e.Unsupported ?? "the element moves of a variable-length group MOVE (ISO §2023:14.6.9.2)";
                if (ctx.Tree is { } tree)
                {
                    using var family = tree.Builder.Family(Tree.EmitFamily.Move);
                    w.Node(LoudStmt(tree.Builder, reason));
                }
                else ElementMovesText(reason);
                continue;
            }
            if (ElementLoopHeadOf(e.Var, sc, rc) is { } head)
            {
                w.Node(ElementLoop(head, StatementDoor.Capture(w, head.Builder, () => Emit(move))));
                continue;
            }
            ElementMovesText(e.Var, sc, rc, move);
        }
    }

    /// <summary>⛔ A DOOR (kb/Work PB6906 decision 9, PB6939; <see cref="Tree.EmitFamilies.Doors"/>): an element-move loop as text, for a unit that lowers no tree or a count
    /// with none (<see cref="ElementLoopHeadOf"/>), each pass the element MOVE; it belongs to no family until those counts convert.</summary>
    private void ElementMovesText(MethodLocal var, AllCount sending, AllCount receiving, BoundMove move)
    {
        string v = LocalNames.Of(var);
        using (ctx.Writer.Block($"for (long {v} = 1, {v}n = global::System.Math.Min((long)({PlaceRenderer.OccurrenceCount(sending)}), "
                + $"(long)({PlaceRenderer.OccurrenceCount(receiving)})); {v} <= {v}n; {v}++)"))
            Emit(move);
    }

    /// <summary>⛔ A DOOR: the loud statement of an element move no shape compiles, as text, for a unit that lowers no tree.</summary>
    private void ElementMovesText(string reason) => ctx.Writer.Line(LoudStmt(reason));

    /// <summary>The head of <see cref="EmitElementMoves"/>'s loop over one pair of tables as nodes of family Move, or null when the unit lowers no tree or a count has none (a
    /// report writer DEPENDING level): the loop variable <paramref name="var"/>, declared to <see cref="PlaceTree"/> so the element MOVE's places name it, and its bound, the
    /// smaller of the two current counts (<c>Math.Min</c>), a second variable of the one declaration.</summary>
    private ElementLoopHead? ElementLoopHeadOf(MethodLocal var, AllCount sending, AllCount receiving)
    {
        if (ctx.Tree is not { } tree) return null;
        var b = tree.Builder;
        Tree.EmitExpr bound;
        using (b.Family(Tree.EmitFamily.Move))
            if (!PlaceTree.TryBuild(() => b.Call(Tree.RuntimeRefs.Math.Min, null, tree.Places.OccurrenceCount(sending), tree.Places.OccurrenceCount(receiving)), out var min))
                return null;
            else bound = min;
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

    /// <summary>The store of ONE receiving operand, by its bound <see cref="MoveKind"/> — factored out of
    /// <see cref="Emit"/> so §2023:14.9.25.4 GR1's zero-length-item test can place the statement's REAL store in its
    /// else arm. Every arm is the one it always was; the only change is that the dispatch has a
    /// name and two callers.</summary>
    private void EmitStore(Place target, BoundOperand source, MoveKind kind, MoveSenderOrigin origin, bool senderFirst,
        OverlapStore overlap = default)
    {
        // An overlapping MOVE (D-OVL1/D-OVL2): an in-place kind IS the whole store; a prefill is written first.
        if (EmitOverlapStore(target, source, overlap)) return;
        // An overlapping receiver prepared BEFORE the sender is read keeps that order: the prefill has already
        // identified it, so the store below renders as it always did.
        senderFirst &= overlap.Kind == OverlapStoreKind.None;
        switch (kind)
        {
            case MoveKind.Group:
                EmitGroupMove(target, source, senderFirst);
                break;
            case MoveKind.GroupToElementary:
                EmitGroupToElementaryMove(target, source, senderFirst);
                break;
            case MoveKind.FigurativeToNumericImage:
            case MoveKind.FillNumber:
            case MoveKind.Convert:
                // WHY this store may be a fill decides how an unstorable one is NAMED: the written
                // figurative is the pre-2023 residue §2023:14.9.25.3 SR5 removed, the substituted one is
                // §2023:14.9.25.4 GR2 acting on a zero-length literal the standard still permits. Blaming the
                // wrong rule in a loud diagnostic is a misattribution, and the
                // provenance rides the STORE, because it is a bind-time fact and reading m.Source to recover
                // it is the scalar read this shape exists to remove.
                ctx.Writer.Line(ElementaryStore(target, source, kind, origin, senderFirst));
                break;
        }
    }

    /// <summary>⛔ ISO §2023:14.6.10 GR1 / Annex A.2 item 36 — operands that overlap have an UNDEFINED result, so what
    /// WiseOwl COBOL does is documented (docs/CONFORMANCE.md §3 D-OVL1/D-OVL2, kb/Work PB1907): the receiver
    /// is written while the sender is still being read, exactly as GnuCOBOL's <c>libcob</c> does. The decision was
    /// made at bind time (<see cref="MoveOverlap"/>, carried on <see cref="MoveStore.Overlap"/>) and applies only
    /// where the overlap is a compile-time fact, so every other MOVE emits nothing here and is unchanged.
    /// <para>Returns true when the kind IS the whole store (the four in-place kinds: the runtime's
    /// <c>OverlappingMove</c> converts the two storage images laid over each other, and the receiver's image is
    /// written back); false when it only prepared the receiver (<see cref="OverlapStoreKind.LeadingSpaces"/>, whose
    /// ordinary store follows and reads the sender AFTER this statement) or did nothing.</para></summary>
    private bool EmitOverlapStore(Place target, BoundOperand source, OverlapStore overlap)
    {
        switch (overlap.Kind)
        {
            case OverlapStoreKind.LeadingSpaces:
                // The leading `Positions` positions only: the sender may overlap the rest, which still holds its
                // pre-move content when the store reads it.
                ctx.Writer.Line(PlaceRenderer.Write(target, RuntimeApi.StrWindowInto(
                    PlaceRenderer.Read(target), "1", $"{overlap.Positions}", CsLiteral(new string(' ', overlap.Positions)))));
                return false;
            case OverlapStoreKind.DisplayToDisplay:
            case OverlapStoreKind.PackedToDisplay:
            case OverlapStoreKind.AlphanumericToDisplay:
            case OverlapStoreKind.DisplayToPacked:
                EmitInPlaceStore(target, ((BoundFieldOperand)source).Place, overlap);
                return true;
            default:
                return false;
        }
    }

    /// <summary><see cref="EmitOverlapStore"/>'s <see cref="OverlapStoreKind.LeadingSpaces"/> prefill as a node of family Move: the receiver's leading
    /// <see cref="OverlapStore.Positions"/> positions set to spaces before its store reads the sender (D-OVL2), <c>CobolString.WindowInto</c> of the receiver's own
    /// characters. Null for every other kind and for a receiver whose characters have no tree: the text then writes the whole store. The four in-place kinds are
    /// <see cref="TryInPlaceStore"/>'s.</summary>
    private Tree.EmitStmt? TryOverlapPrefill(Place target, OverlapStore overlap)
    {
        if (overlap.Kind != OverlapStoreKind.LeadingSpaces || ctx.Tree is not { } tree) return null;
        var b = tree.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        if (!tree.Places.TryRead(target, out var characters) || !Tree.EmitTypeText.Is(characters.Type, Tree.Primitive.String)) return null;
        var prefilled = b.Call(Tree.RuntimeRefs.CobolString.WindowInto, null, characters, b.Constant(OverlapInt, 1), b.Constant(OverlapInt, overlap.Positions),
            b.Constant(OverlapString, new string(' ', overlap.Positions)), b.Constant(OverlapChar, ' '));
        return tree.Places.TryWrite(target, prefilled, out var store) ? store : null;
    }

    /// <summary><see cref="EmitInPlaceStore"/> as a node of family Move, for the four in-place kinds: both operands' storage images (<see cref="GroupMove.StorageImageOf"/>,
    /// <see cref="StorageImageOf"/>'s twin) laid over each other and converted by the runtime's <c>OverlappingMove</c>, the receiver's image written back as it is into a
    /// receiver that holds its image, and decoded into a native one through the one crossing decode (<see cref="WiseOwl.Cobol.Lowering.Emit.NumValue.CarrierOfImage"/>). Null for any other kind,
    /// and for an operand, a profile or a carrier with no tree, which keeps the text.</summary>
    private Tree.EmitStmt? TryInPlaceStore(Place target, BoundOperand source, OverlapStore overlap)
    {
        if (overlap.Kind is not (OverlapStoreKind.DisplayToDisplay or OverlapStoreKind.PackedToDisplay or OverlapStoreKind.AlphanumericToDisplay or OverlapStoreKind.DisplayToPacked)
            || ctx.Tree is not { } tree || source is not BoundFieldOperand { Place: var from }) return null;
        var b = tree.Builder;
        using var family = b.Family(Tree.EmitFamily.Move);
        if (GroupMove.StorageImageOf(tree, from) is not { } senderImage || GroupMove.StorageImageOf(tree, target) is not { } receiverImage
            || !tree.Places.TryProfile(target.Item, out var toProfile)) return null;
        var at = b.Constant(OverlapInt, overlap.ReceiverAt);
        Tree.EmitExpr stored;
        if (overlap.Kind == OverlapStoreKind.AlphanumericToDisplay)
            // The mode of the unit that DESCRIBES the receiver (§2023:12.3.7.4 GR14b), never the emitting unit's.
            stored = b.Call(Tree.RuntimeRefs.OverlappingMove.AlphanumericToDisplay, null, senderImage, receiverImage, at, toProfile,
                b.Constant(OverlapBool, target.Item.Pic!.DecimalPointIsComma));
        else
        {
            if (!tree.Places.TryProfile(from.Item, out var fromProfile)) return null;
            var convert = overlap.Kind switch
            {
                OverlapStoreKind.DisplayToDisplay => Tree.RuntimeRefs.OverlappingMove.DisplayToDisplay,
                OverlapStoreKind.PackedToDisplay => Tree.RuntimeRefs.OverlappingMove.PackedToDisplay,
                _ => Tree.RuntimeRefs.OverlappingMove.DisplayToPacked,
            };
            stored = b.Call(convert, null, senderImage, receiverImage, at, fromProfile, toProfile);
        }
        if (PlaceRenderer.HoldsNumericImage(target)) return tree.Places.TryWrite(target, stored, out var image) ? image : null;
        return WiseOwl.Cobol.Lowering.Emit.NumValue.CarrierOfImage(b, tree.Places, stored, target.Item) is { } carrier && tree.Places.TryWrite(target, carrier, out var decoded) ? decoded : null;
    }

    private static readonly Tree.PrimitiveType OverlapBool = new(Tree.Primitive.Boolean);
    private static readonly Tree.PrimitiveType OverlapInt = new(Tree.Primitive.Int32);
    private static readonly Tree.PrimitiveType OverlapString = new(Tree.Primitive.String);
    private static readonly Tree.PrimitiveType OverlapChar = new(Tree.Primitive.Char);

    /// <summary>The in-place store of one overlapping MOVE: both operands' STORAGE images are read, laid over each
    /// other at the static offset <see cref="OverlapStore.ReceiverAt"/> and converted in the library's own order of
    /// reads and writes (<c>OverlappingMove</c>), and the receiver's image is written back. An image-backed
    /// receiver takes the image as it is; a NATIVE numeric DISPLAY receiver (the item a reference modification
    /// moves into itself) takes its carrier from it through <see cref="NumericRenderer.CarrierOfImage"/>.</summary>
    private void EmitInPlaceStore(Place target, Place from, OverlapStore overlap)
    {
        const string Context = "overlapping MOVE operand";
        string senderImage = StorageImageOf(from, Context);
        string receiverImage = StorageImageOf(target, Context);
        string toProfile = target.Item.ProfileName;
        string stored = overlap.Kind switch
        {
            OverlapStoreKind.DisplayToDisplay => RuntimeApi.OverlapDisplayToDisplay(
                senderImage, receiverImage, overlap.ReceiverAt, from.Item.ProfileName, toProfile),
            OverlapStoreKind.PackedToDisplay => RuntimeApi.OverlapPackedToDisplay(
                senderImage, receiverImage, overlap.ReceiverAt, from.Item.ProfileName, toProfile),
            OverlapStoreKind.DisplayToPacked => RuntimeApi.OverlapDisplayToPacked(
                senderImage, receiverImage, overlap.ReceiverAt, from.Item.ProfileName, toProfile),
            _ => RuntimeApi.OverlapAlphanumericToDisplay(
                // The mode of the unit that DESCRIBES the receiver (§2023:12.3.7.4 GR14b), never the emitting unit's.
                senderImage, receiverImage, overlap.ReceiverAt, toProfile, target.Item.Pic!.DecimalPointIsComma),
        };
        if (PlaceRenderer.HoldsNumericImage(target))
        {
            ctx.Writer.Line(PlaceRenderer.Write(target, stored));
            return;
        }
        // A native receiver takes its carrier from that image through THE ONE crossing decode, never a decode lane of
        // its own. The image is the receiver's own, so its value fits the receiver.
        ctx.Writer.Line(PlaceRenderer.Write(target, NumericRenderer.CarrierOfImage(stored, target.Item)));
    }

    /// <summary>The bytes an overlapping operand occupies: a Tier-B view's window is its storage as it stands; every
    /// other place answers THE ONE raw-storage reader (<see cref="StorageImage.Of"/>).</summary>
    private static string StorageImageOf(Place p, string context) =>
        p is RedefViewPlace { Coding: null } ? PlaceRenderer.Read(p) : StorageImage.Of(p, context);

    /// <summary>Why a FILL is being stored into a numeric receiver — the rule to blame when the receiver has no
    /// character image to hold it (<see cref="FigurativeToNumericImageStore"/>'s narrow loud). Three provenances,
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

    /// <summary>The ONE-STATEMENT store of an ELEMENTARY move — the <see cref="MoveKind.Convert"/> and
    /// <see cref="MoveKind.FigurativeToNumericImage"/> renderings, RETURNED rather than written so GR1's
    /// zero-length-item test can place BOTH of its arms inside one emitted <c>if/else</c>
    /// instead of the emitter growing a second copy of either rendering. <paramref name="kind"/> is THIS sender's bound
    /// kind (GR1's two arms differ in it: the substituted figurative into a numeric receiver is the image fill, the written
    /// sender is the conversion); a fill that sends a number is <see cref="MoveKind.FillNumber"/>, the conversion,
    /// decided at bind and never re-asked here.</summary>
    private string ElementaryStore(Place target, BoundOperand source, MoveKind kind, MoveSenderOrigin origin, bool senderFirst) =>
        kind is MoveKind.FigurativeToNumericImage
            ? FigurativeToNumericImageStore(target, source, FillCite(origin))
            : target is RefModPlace slice ? SliceStore(slice, source, senderFirst)
            // An ANY LENGTH receiver stores at the CARRIER's current length (ISO §2023:13.18.2.4 GR1 — the item is n
            // repetitions of its picture symbol, n = the activating argument's length).
            : Ordered(senderFirst, source, target, converter.ConvertSource(source, target.Item,
                target.Item.IsAnyLength ? ReceivingStore.AnyLengthWidth(target) : null), v => PlaceRenderer.Write(target, v));

    /// <summary>The elementary-move store into a REFERENCE-MODIFIED receiver — ISO §2023:8.4.3.3.4 GR6's unique data
    /// item, "an elementary data item without the JUSTIFIED clause" of <see cref="RefModPlace.Category"/>'s
    /// category (alphanumeric, national or boolean; never numeric or edited). It differs from
    /// <see cref="ElementaryMoveConverter.ConvertSource"/>'s character arm ONLY in the receiving half, because the slice's length is a
    /// run-time value: the splice (<see cref="PlaceRenderer.Write"/>) is §2023:14.6.8's alignment — left-justified,
    /// space filled (boolean-zero filled, §2023:14.6.8.6), truncated on the right — and a figurative constant or
    /// <c>ALL literal-1</c> fills EVERY position of the slice (§2023:8.3.3.6.4 GR2 — "the string of characters is repeated
    /// character by character until the size of the resultant string is greater than or equal to the number of
    /// character positions in the associated data item"), its fill character read from the slice's
    /// CLASS, never the inner item's raw <c>Pic</c>. Every other sender is
    /// <see cref="ElementaryMoveConverter.SendingCharacters"/> — THE characters every elementary character receiver takes, so §2023:14.9.25.4
    /// GR6 a)'s sign rule is written once for the whole item and the slice alike (reading the sender's raw text
    /// would move the operational sign).</summary>
    private string SliceStore(RefModPlace slice, BoundOperand source, bool senderFirst) => source switch
    {
        BoundFigurative fig => PlaceRenderer.WriteFill(slice,
            FigurativeLiterals.TextLiteral(MoveClassifier.FillFor(fig, slice))),
        BoundAllLiteral all => PlaceRenderer.WriteFill(slice, CsLiteral(all.Literal)),
        _ => Ordered(senderFirst, source, slice, converter.SendingCharacters(source, slice), v => PlaceRenderer.Write(slice, v)),
    };

    /// <summary>The store of <paramref name="value"/>, the rendered sending value, into <paramref name="target"/> —
    /// through <see cref="PlaceIdentification.SenderFirst"/> when the move keeps the MOVE statement's own order
    /// (<paramref name="senderFirst"/>, decided once per receiver by <see cref="EmitReceiver"/>), and
    /// in C#'s receiver-first order otherwise.</summary>
    private static string Ordered(bool senderFirst, BoundOperand source, Place target, string value, Func<string, string> store) =>
        senderFirst ? PlaceIdentification.SenderFirst(source, target, value, store) : store(value);

    /// <summary>MOVE of an alphanumeric figurative constant (QUOTE / HIGH-VALUE / LOW-VALUE; SPACE only as the sender
    /// §2023:14.9.25.4 GR1-GR3 substitute for a zero-length one, since a WRITTEN SPACE is refused at every edition) or an ALL "literal" containing a non-digit into an ELEMENTARY NUMERIC receiver — the PRE-REMOVAL semantics of a
    /// construct ISO/IEC 1989:2023 REMOVED (§2023:14.9.25.3 SR5; Annex E.2 item 1 bullet 1 — permitted through 2014).
    /// The binder's "move-alphanumeric-figurative-removed-2023" gate carries the 0902 diagnostics; this emit path
    /// exists regardless, reachable at --std 85/2002/2014 and at 2023 --permissive. Provisional (ratified decision
    /// 1 — the pre-2023 behavior recorded from the former legacy engine is the interim authority for removed constructs): the fill
    /// CHARACTERS are deposited as the receiver's character image, repeated to its width (§2023:8.3.3.6.4 GR2), exactly
    /// the pre-2023 fill — MOVE QUOTE TO PIC 9(3) leaves three quotation marks, IS NUMERIC is then
    /// false, and a later numeric read decodes deterministically (§2023:14.6.13.2: a non-digit contributes no digit).
    /// The binder flagged an eligible numeric-DISPLAY receiver <see cref="DataItem.StoreAsImage"/> (REUSING the
    /// §2023:14.9.25.4 MOVE GR4 whole-group image substrate — never a parallel mechanism), so the store is a plain image
    /// write; a Tier-B REDEFINES window / NumericImagePlace writes its character image directly. Only a
    /// non-DISPLAY numeric receiver (BINARY / PACKED / COMP-5 / float — no character image in the typed-native
    /// model) remains a NARROW loud guard (§1.4). Eligibility is the NODE's <see cref="MoveKind"/> (classified
    /// once — figurative ZERO classifies as Convert, a VALUE move and not a fill, and a fill that sends a number, a
    /// digit-only ALL or a figurative whose character is a digit, as <see cref="MoveKind.FillNumber"/>,
    /// the conversion).</summary>
    private string FigurativeToNumericImageStore(Place target, BoundOperand source, string fillCite)
    {
        // The KIND already decided eligibility (MoveClassifier — numeric receiver + S/Q/H/L figurative or
        // non-digit ALL); an unmatched shape here is a classifier/renderer drift bug, not a fallthrough.
        string image = source switch
        {
            BoundFigurative { Kind: 'S' or 'Q' or 'H' or 'L' } f =>
                $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(f, PicCategory.Alphanumeric))}, {target.Item.ImageWidth})",
            BoundAllLiteral { IsDigitOnly: false } a =>
                CsLiteral(EmitText.RepeatToWidth(a.Literal, target.Item.ImageWidth)),
            _ => throw new InvalidOperationException(
                $"MoveKind.FigurativeToNumericImage with a non-fill source ({source.GetType().Name}) — "
                + "MoveClassifier and this renderer have drifted"),
        };
        if (PlaceRenderer.HoldsNumericImage(target))
            return PlaceRenderer.Write(target, image);
        // A fixed-point receiver with a native carrier (BINARY / PACKED-DECIMAL / COMP-5, no character image of its own)
        // takes the value its storage bytes would hold if the fill characters were laid over them - the pre-removal
        // byte fill the construct had (the receiver's value after a move of the characters is undefined, §1985:VI.6.4.7,
        // and this is the deterministic one: MOVE LOW-VALUES TO a COMP item is 0, HIGH-VALUES all one bits), decoded by
        // the item's own byte form through the ONE image-to-carrier decode, NumericRenderer.CarrierOfImage.
        if (target.Item.OperandPic is { Category: PicCategory.Numeric, IsFloat: false })
            return PlaceRenderer.Write(target, NumericRenderer.CarrierOfImage(image, target.Item));
        return LoudStmt($"MOVE of {fillCite} into the numeric item '{target.Item.CobolName}' without "
            + "image-backed storage (a floating-point or Tier-A shared-storage receiver has no "
            + "character image to fill)");
    }

    // IsGroupSender lives on MoveClassifier since P7 Step 7 (the ONE GR4 sender-side test).

    /// <summary>MOVE from a GROUP sender into an ELEMENTARY receiver — a GROUP MOVE (ISO §2023:14.9.25.4 GR4): treated
    /// "exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion
    /// of data from one form of internal representation to another", the receiving area "filled without
    /// consideration for the individual elementary or group items" — NO numeric conversion (F1-16), NO editing
    /// into a numeric-edited or alphanumeric-edited mask (F1-38 / F1-20, F1-36; GR5 editing applies only to valid
    /// ELEMENTARY moves), NO de-editing. Alignment is §2023:14.6.8 alphanumeric: left-justified, right space-fill /
    /// right truncation — and the receiver's JUSTIFIED still applies ("exactly as if … elementary move";
    /// §2023:13.18.32 attaches to the receiver). The width-fitted area is then decoded into the receiver's own
    /// representation by THE ONE elementary storage-area store (<see cref="ReceivingStore.StorageArea"/> — the
    /// same decode a READ into an elementary record area rides): string-backed receivers take
    /// the bytes as they are; a native numeric receiver decodes them in its OWN byte form (zoned, radix-2, BCD or
    /// IEEE), deterministically for possibly-incompatible content as §2023:14.6.13.2 permits.</summary>
    private void EmitGroupToElementaryMove(Place target, BoundOperand source, bool senderFirst)
    {
        // A REFERENCE-MODIFIED receiver is §2023:8.4.3.3.4 GR6's elementary item, so a group sender into it is GR4's group
        // move like any other (MoveClassifier does not short-circuit the slice before the sender is
        // asked): the sending group's image, through the ONE GR4 sending codec, lands in the slice's storage unconverted
        // (ReceivingStore.SliceStorageArea — a national slice decodes its UTF-16BE pairs as the whole national receiver
        // below does). A slice of a dynamic-length item is "treated as a fixed-length data item" (§2023:8.5.1.10.4), so it
        // takes this arm, never the dynamic one below.
        if (target is RefModPlace slice)
        {
            ctx.Writer.Line(Ordered(senderFirst, source, slice, StorageImage.GroupMoveSender(source, num, "group MOVE into"),
                v => ReceivingStore.SliceStorageArea(slice, v)));
            return;
        }
        var item = target.Item;
        // ⛔ ISO §2023:14.9.25.4 GR8 FIRST — "If the sending or receiving item is a dynamic-length elementary item,
        // the current content of the dynamic-length elementary item is moved or changed as specified in
        // 8.5.1.10.4" — and §2023:8.5.1.10.4: "the new value becomes the content of the item. The new length … is
        // determined by the length of new content." A dynamic-length receiver therefore takes the sending
        // GROUP's image WHOLE, with NO width fitting: it has no width to fit to.
        // <para>This arm exists because the ONE dynamic-length store (<see cref="ElementaryMoveConverter.ConvertSource"/>'s
        // RuntimeApi.DynStore) is reached only by MoveKind.Convert, and a GROUP sender routes here instead —
        // the two-arm dispatch with one arm fixed. The other three kinds cannot reach a dynamic-length
        // receiver: MoveKind.Group's receiver is a group, FigurativeToNumericImage's is numeric (a
        // dynamic-length item is alphanumeric or national, §2023:8.5.1.10.1), and a reference-modified receiver (the arm
        // above) is by §2023:8.5.1.10.4's own first sentence a FIXED-length item of the current length.</para>
        // The image is the receiver's new STORAGE (GR4: no conversion), so a national receiver decodes its
        // characters from the bytes exactly as the fixed national receiver below does (design D-N8).
        if (item.IsDynamicLength)
        {
            ctx.Writer.Line(Ordered(senderFirst, source, target, StorageImage.GroupMoveSender(source, num, "group MOVE into"),
                v => PlaceRenderer.Write(target, ReceivingStore.Characters(item, ReceivingStore.ContentCharacters(item, v), ""))));
            return;
        }
        // ⛔ THE OPERAND'S capability, not the declaring entry's (Place.ImageCapable): one occurrence
        // of an elementary OCCURS DYNAMIC table is an ordinary fixed-length item, while the table entry answers
        // false on its dynamic axis, so `MOVE G TO DN (1)` is not a Tier-C island.
        if (!target.ImageCapable)
        {
            ctx.Writer.Line(LoudStmt(GroupMove.ElementaryIslandReason(item)));
            return;
        }
        // The width-fitted image (§2023:14.6.8), fitted in the receiver's STORAGE positions — the unit the sending
        // group's image is in. GR4's move is "an alphanumeric to alphanumeric elementary move, except that there
        // is no conversion of data from one form of internal representation to another", so the receiving AREA
        // takes the sending bytes as they are and the receiver's own representation is decoded FROM them, never
        // the sending characters re-encoded into it (one rule for every group receiver). For every DISPLAY-usage
        // receiver the two units coincide (ByteWidth IS ImageWidth: V occupies no position, SIGN SEPARATE adds
        // one, P adds none — §2023:13.18.40). ⛔ For a USAGE NATIONAL receiver they do not — §2023:13.18.60.4 GR8's uniform
        // size, pinned at two bytes by D-N1 — and for a USAGE BIT receiver the area is its ceil(n/8) packed bytes:
        // taking the group's BYTES as their CHARACTERS would make `MOVE AG TO PIC N(4)` store the sending
        // characters widened (a conversion GR4 forbids) and `MOVE AG TO PIC 1(3) USAGE BIT` leave the letter "A"
        // in a boolean carrier. An ANY LENGTH receiver's width exists only at runtime (§2023:13.18.2.4 GR1 — the
        // carrier's current length, in its own positions).
        // ReceivingStore.AnyLengthWidth is the ONE spelling of an ANY LENGTH receiver's width.
        string gw = !item.IsAnyLength ? $"{item.ByteWidth}"
            : ReceivingStore.StorageBytes(item, ReceivingStore.AnyLengthWidth(target));
        // The receiver's representation is decoded FROM the area's bytes by THE ONE elementary storage-area
        // store — the same decode a READ into an elementary record area rides. The width-fitted
        // area reads the receiver's width, so only the sending image is the value evaluated first.
        ctx.Writer.Line(Ordered(senderFirst, source, target, StorageImage.GroupMoveSender(source, num, "group MOVE into"),
            v => ReceivingStore.StorageArea(target, ReceivingStore.Characters(item, v, gw), ReceivingStore.StoragePositions(target))));
    }

    /// <summary>⛔ THE ARM OF A MOVE INTO A WHOLE GROUP, DECIDED ONCE (kb/Work PB6873): <see cref="EmitGroupMove"/>'s text and <see cref="GroupMove"/>'s nodes
    /// both read it, so the two cannot take different arms for one MOVE.</summary>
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
            // consideration for the individual items, over the implementor digit-image representation). Only
            // the genuinely incapable receiver (a VARIABLE-LENGTH group or a group with a pointer/object-class leaf) stays loud (§1.4).
            if (!target.ImageCapable)   // the OPERAND's capability — a dynamic-table ELEMENT has an image
                return new(GroupMoveArm.Island);
        }
        return new(GroupMoveArm.Image);
    }

    /// <summary>MOVE into a whole group (alphanumeric semantics, ISO §2023:14.9.25.4 MOVE GR4 — no conversion, filled without
    /// consideration for subordinate items): the source's character image fills the group's leaves via
    /// <c>FromImage</c>. Handles any image-capable group — alphanumeric, numeric-edited, numeric-DISPLAY (native or
    /// stored as its character image, <see cref="DataItem.StoreAsImage"/>), and BINARY/PACKED/COMP-5/float
    /// leaves (their image slices are the pinned byte representations — radix-2/BCD/IEEE, DESIGN
    /// §2023:14.4 — INDEX leaves included). Only a variable-length group or a group with a
    /// pointer/object-class leaf stays the genuine Tier-C byte-island (deferred, loud).</summary>
    private void EmitGroupMove(Place target, BoundOperand source, bool senderFirst)
    {
        var route = GroupRoute(target, source);
        switch (route.Arm)
        {
            case GroupMoveArm.Leaves:
                var sendPlace = ((BoundFieldOperand)source).Place;
                ctx.Writer.Line(Ordered(senderFirst, source, target, PlaceRenderer.GroupLeaves(sendPlace),
                    v => PlaceRenderer.WriteGroupLeaves(target, v)));
                return;
            case GroupMoveArm.VariableLength:
                VariableLengthGroupMove(target, source, senderFirst);
                return;
            case GroupMoveArm.AlignedLeaves:
                foreach (var (s, t) in route.Pairs!)
                    ctx.Writer.Line(PlaceRenderer.Write(t, PlaceRenderer.Read(s)));
                return;
            case GroupMoveArm.Island:
                ctx.Writer.Line(LoudStmt(GroupMove.IslandReason(target.Item)));
                return;
        }
        int width = target.Item.ImageWidth;
        // §2023:14.9.25.4 GR4: a GROUP receiver makes the move NON-elementary — "treated as an alphanumeric to alphanumeric
        // elementary move, EXCEPT that there is no conversion of data from one form of internal representation to
        // another". GR6a's operational-sign drop applies only to valid ELEMENTARY moves, so a signed-numeric elementary
        // source keeps its DISPLAY overpunch image here (deSign:false — the sign-aware CobolNum.FormatDisplay), copied
        // verbatim into the group's leaves; this matches the already-correct GROUP-sender path (OperandText.AsImage
        // keeps the sign). A no-op for non-numeric / unsigned-numeric senders. (CA28.)
        // ALL "literal" repeats to the RECEIVER width (ISO §2023:8.3.3.6.4 GR2) — space-padding it would fill the group's
        // tail leaves with blanks instead of the repeated pattern (NC243A's 7-dim table seed).
        string image = source is BoundFigurative f
            ? $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(f, PicCategory.Alphanumeric))}, {width})"
            : source is BoundAllLiteral all
            ? CsLiteral(EmitText.RepeatToWidth(all.Literal, width))
            : RuntimeApi.StrStore(StorageImage.GroupMoveSender(source, num, "MOVE to group"), $"{width}");
        // The ONE group-image store (PlaceRenderer.WriteGroupImage): the §2023:13.18.38.4 GR8a current-extent
        // splice for an occurs-depending receiver with data-name-1 outside, the Tier-B view's window, the OCCURS
        // DYNAMIC receiving accessor, and the plain FromImage — written once for every verb that deposits an image.
        ctx.Writer.Line(Ordered(senderFirst, source, target, image, v => PlaceRenderer.WriteGroupImage(target, v, "MOVE to group")));
    }

    /// <summary>⛔ THE ISO §2023:14.9.25.4 GR9 MOVE — "If both the sending operand and the receiving data item are
    /// group items and one or both is a variable-length group". Reached only through <see cref="GroupRoute"/>'s
    /// <see cref="GroupMoveArm.VariableLength"/>, which took GR9's antecedent from the same reading
    /// (<c>MoveClassifier.VariableLengthGroupSender</c>) before any GR4 arm, so the antecedent holds here by construction.
    ///
    /// <para><b>GR9 is a STRUCTURAL walk over the two groups' §2023:8.5.1.12 components, not a flat byte copy</b>, and
    /// the standard says so in its COMPARISON twin: §2023:8.8.4.2.17 has the identical operation proceed "from left to
    /// right … except that — when corresponding tables are encountered, they are compared as described in
    /// 14.6.9.3 … — when corresponding dynamic-length elementary items are encountered, the length is determined
    /// as described in 8.5.1.10.4 … After comparison of corresponding tables or dynamic-length elementary items,
    /// comparison continues with the next data item in each of the compatible groups." GR9a's "corresponding
    /// character position" is therefore the position under §2023:8.5.1.12.2's correspondence — the accounting in which
    /// a dynamic-length item is zero-length and a matched dynamic-capacity table is one element — and NOT the
    /// receiver's incidental current content lengths, which would make the result of a MOVE depend on what the
    /// receiving group happened to hold.</para>
    ///
    /// <para>That is exactly the carrier <c>CobolVarGroup</c> already models: the collapsed fixed
    /// run plus each variable-length component's current content, in order. So GR9 IS
    /// <c>receiver.FromVarImage(sender.AsVarImage())</c> — the sender's carrier first seen in the RECEIVER's shape when
    /// the two differ (<c>VarGroupConversion.Reshape</c>) — and each of GR9's sub-rules is discharged by a
    /// part of that codec that was already written to the same clause:</para>
    /// <list type="bullet">
    ///   <item>GR9a's positional move of the non-table character positions — the fixed run, stored through the
    ///     ONE image-member law at §2023:8.5.1.12.3 offsets.</item>
    ///   <item>GR9a's "the table in the sending group is moved to the corresponding table in the receiving group,
    ///     as specified in 14.6.9.2" — the component store (<c>FromCurrentImage</c>: recreate the receiving table
    ///     from the sending capacity; a non-dynamic receiver fits to its own occurrence count, §2023:14.6.9.2 rules 1
    ///     and 2). The store moves element IMAGES; §2023:14.6.9.2's "Correspondingly numbered elements are moved
    ///     according to the rules of the MOVE statement" is completed by the bound element moves
    ///     <see cref="EmitElementMoves"/> renders after it, for every elementary pair the image does not already
    ///     answer.</item>
    ///   <item>GR9b's excess part — the fixed run is width-fitted, which IGNORES a longer sender's excess and
    ///     SPACE-FILLS a shorter one's (step 3, "all other character positions are filled with space
    ///     characters"); step 1 ("if the data item to be space-filled is a dynamic-length elementary item, the
    ///     length of the receiving operand is set to zero") is the empty component a missing sender component
    ///     yields, stored through §2023:8.5.1.10.4's replace-with-no-padding rule; step 2 is
    ///     <c>FromCurrentImage</c>'s own §2023:14.6.9.4 space fill.</item>
    /// </list>
    ///
    /// <para>A FIXED-length group on either side is admitted by §2023:8.5.1.12.1 ("only one of the operands may be a
    /// variable-length group"): it is its record image with no components, in its own shape, and
    /// <c>VarGroupConversion.Reshape</c> pairs its tables with the other group's dynamic-capacity tables over the two shapes —
    /// §2023:8.5.1.12.3 sentence 3 and §2023:14.6.9.1 both say to treat its table as a dynamic-capacity table of its fixed or
    /// DEPENDING count, so this is the standard's own conversion rather than an adapter invented here.</para>
    ///
    /// <para>The pair reached emit only after §2023:14.9.25.3 SR9 passed at bind
    /// (<c>MoveTable16.Validity</c>, framed by <c>MoveBinder.MoveCategoryLegality</c>), so the two component sequences correspond one for
    /// one by construction — which is why an ordinal carrier is faithful here for the same reason it is at the
    /// activation boundary.</para></summary>
    private void VariableLengthGroupMove(Place target, BoundOperand source, bool senderFirst)
    {
        // §2023:14.9.25.4 GR9's antecedent: BOTH operands are group items AND one or both is a VARIABLE-LENGTH group. A
        // reference-modified operand is an ELEMENTARY alphanumeric item by rule (§2023:8.4.3.3.4 GR6), never a group.
        // ⛔ A level-66 THROUGH alias IS a group item (§2023:13.18.45.4 GR2), so it meets §2023:14.9.25.4 GR9's first conjunct and is
        // asked as ItemCategory.IsGroupItem — the CATEGORY question — never the structural IsGroup, which it
        // fails for want of subordinate entries (the bind-side twin is
        // MoveClassifier.VariableLengthGroupSender, which this method asks). It is never
        // VARIABLE-LENGTH (§2023:13.18.45.3 SR8), so it takes the FIXED-group arm of PlaceRenderer.VarGroupOperand / VarCarrierWrite:
        // its atoms are its span (VariableLengthCompatibility.GroupAtoms), and its image is the composed RenamesPlace string (PlaceRenderer).
        // The antecedent is MoveClassifier's ONE reading, which the binder's §2023:14.6.9.2 element moves ask too; GroupRoute asked it to
        // choose this arm, and this asks it again for the sending operand it names (a pure reading of the two operands, so the two answers are one).
        var send = MoveClassifier.VariableLengthGroupSender(source, target)
            ?? throw new InvalidOperationException("GroupRoute chose GR9's arm for a pair whose sender is not a variable-length group operand");
        ctx.Writer.Line(PlaceRenderer.VarGroupOperand(send, "the sending variable-length group",
                "the sending group of a variable-length group MOVE") is not var (carrier, sendShape)
            ? LoudStmt(VarShapeReason(send.Item, "the sending operand of a variable-length group MOVE"))
            : VarCarrierWrite(target, carrier, sendShape) is null ? LoudStmt(
                VarShapeReason(target.Item, "the receiving operand of a variable-length group MOVE"))
            : Ordered(senderFirst, source, target, carrier, c => VarCarrierWrite(target, c, sendShape)!));
    }

    /// <summary>The RECEIVING half of <see cref="PlaceRenderer.VarGroupOperand"/> (the ONE sending-side reader, shared
    /// with the §2023:8.8.4.2.17 comparison) — the statement that distributes the sender's carrier, seen in
    /// the RECEIVER's shape, into the receiving group's members. ⛔ THE CARRIER IS RESHAPED: two
    /// compatible groups may differ in everything but the positions of their variable-length items (§2023:8.5.1.12.1), so a
    /// sender's carrier is not, in general, the receiver's — a dynamic-capacity table opposite a fixed table (§2023:8.5.1.12.3
    /// sentence 3), a table of variable-length elements opposite another (§2023:14.6.9.2, element by element). The pair is
    /// the one the INVOKE boundary already reshapes (<c>OoEmitter</c>); handing the sender's carrier over ordinally put
    /// a dynamic table's occurrences into the receiver's dynamic-length item. A fixed-length receiver takes the reshaped
    /// carrier's fixed run, which is its whole record image. Null when the shape cannot be distributed.</summary>
    private string? VarCarrierWrite(Place g, string carrier, GroupAtom[] sendShape)
    {
        if (VariableLengthCompatibility.GroupAtoms(g.Item) is not { } recvShape) return null;
        string moved = PlaceRenderer.VarGroupInShape(carrier, sendShape, recvShape, ctx.Atoms);
        return VariableLengthCompatibility.IsVariableLength(g.Item)
            ? g.Item.CurrentExtentImageCapable
                ? PlaceRenderer.WriteVarGroupImage(g, moved, "the receiving variable-length group", receivingOperand: true)
                : null
            : g.ImageCapable
                ? PlaceRenderer.WriteGroupImage(g, RuntimeApi.StrStore($"{moved}.Fixed", g.Item.ImageWidth.ToString()),
                    "the receiving group of a variable-length group MOVE")
                : null;
    }

    /// <summary>Why a GR9 operand's §2023:8.5.1.12 components cannot be composed by THIS implementation — a named
    /// shape, never the generic Tier-C string, because the generic one blames "a dynamic-length /
    /// dynamic-capacity member" and a FIXED group operand has none (that would be a misattribution).
    /// Both residues are the pre-existing current-extent boundary published as CONFORMANCE.md A.1 item 57, not
    /// something GR9 introduces.</summary>
    internal static string VarShapeReason(DataItem g, string role) =>
        VariableLengthCompatibility.IsVariableLength(g)
            ? $"{role}, '{g.CobolName ?? g.ClrName}', is a variable-length group whose current extent this "
              + "implementation cannot compose (an OCCURS DEPENDING table inside a dynamic-capacity table's element or "
              + "beneath another table's element, or a member with no character image) "
              + "— ISO §2023:14.9.25.4 GR9 over §2023:8.5.1.12; CONFORMANCE.md A.1 item 57"
            : $"{role}, '{g.CobolName ?? g.ClrName}', is a fixed-length group whose record image this "
              + "implementation cannot lay out in character positions (a USAGE BIT leaf, or a leaf with no "
              + "character image) — ISO §2023:14.9.25.4 GR9 over §2023:8.5.1.12.3; DESIGN §4.2";

    /// <summary>The positionally-paired leaves of two groups whose flattened layouts are IDENTICAL — each pair
    /// shares usage, digit count, scale, sign and storage shape, and neither group involves OCCURS, REDEFINES,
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
            if (a.Usage != b.Usage || a.Category != b.Category || a.Digits != b.Digits || a.Scale != b.Scale
                || a.Signed != b.Signed || a.Length != b.Length || src[i].StoreAsImage != tgt[i].StoreAsImage)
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
