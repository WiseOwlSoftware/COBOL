// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>The MOVE-family emitter (P7 Step 9g — a real collaborator over the per-unit
/// <see cref="EmitContext"/>, extracted from the orchestrator partial): the pure per-kind MOVE renderer
/// (the dispatch travels on <c>BoundMove.Kinds</c>, P7 Step 7) and <c>ConvertSource</c> — the ONE MOVE
/// conversion path Report Writer's synthetic print items and INITIALIZE's implicit stores share.</summary>
internal sealed class MoveEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places,
    ReceiverBracketEmitter brackets, DebugTriggerEmitter debug)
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
            string len = zlSend.CurrentRecord is { } curRec ? RecordAreaImage.CurrentRecordLength(curRec)   // §2023:8.5.4 GR5 — the record length is §2023:13.18.43.4 GR16's byte count
                : zlSend.Place.Item.IsGroup
                ? $"{PlaceRenderer.SendingGroupValue(zlSend.Place, "zero-length-item test of")}.Length"
                : $"{PlaceRenderer.Read(zlSend.Place)}.Length";
            ctx.Writer.Line($"if ({len} == 0) {{");
            EmitStore(identified, fig, figKind, MoveSenderOrigin.ZeroLengthItem, senderFirst);
            ctx.Writer.Line("} else {");
            EmitStore(identified, source, kind, origin, senderFirst, m.Stores[i].Overlap);
            ctx.Writer.Line("}");
            return;
        }
        // The elementary alphanumeric to alphanumeric store (kb/Work PB6871), the fixed-point numeric store into a native carrier (kb/Work PB6872, which states why
        // each other numeric shape keeps its text) and the group move (kb/Work PB6873) are emit-tree nodes, and so is a receiver identified again at its store into the
        // locals a debugging section reads (their declarations are PlaceTree's where they built, PlaceIdentification.FreezeIntoLocals). An overlap prefill is a node before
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

    /// <summary>The store of <paramref name="source"/> into <paramref name="target"/> as emit-tree nodes, by the kind's family package, or null when the store is none of
    /// theirs or a place has no tree (each package states what it leaves as text).</summary>
    private Tree.EmitStmt? TryNode(Place target, BoundOperand source, MoveKind kind, bool senderFirst) => kind switch
    {
        MoveKind.Convert when AlphanumericMove.TryBuild(ctx, target, source, senderFirst, out var node) => node,
        MoveKind.Convert or MoveKind.FillNumber when NumericMove.TryBuild(ctx, target, source, senderFirst, out var node) => node,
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
                else w.Line(LoudStmt(reason));
                continue;
            }
            if (ElementLoopHeadOf(e.Var, sc, rc) is { } head)
            {
                var run = w.OpenStatements();
                Emit(move);
                w.Node(ElementLoop(head, run.CloseAsNodes(head.Builder)));
                continue;
            }
            string v = LocalNames.Of(e.Var);
            using (w.Block($"for (long {v} = 1, {v}n = global::System.Math.Min((long)({PlaceRenderer.OccurrenceCount(sc)}), "
                    + $"(long)({PlaceRenderer.OccurrenceCount(rc)})); {v} <= {v}n; {v}++)"))
                Emit(move);
        }
    }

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
            : Ordered(senderFirst, source, target, ConvertSource(source, target.Item,
                target.Item.IsAnyLength ? ReceivingStore.AnyLengthWidth(target) : null), v => PlaceRenderer.Write(target, v));

    /// <summary>The elementary-move store into a REFERENCE-MODIFIED receiver — ISO §2023:8.4.3.3.4 GR6's unique data
    /// item, "an elementary data item without the JUSTIFIED clause" of <see cref="RefModPlace.Category"/>'s
    /// category (alphanumeric, national or boolean; never numeric or edited). It differs from
    /// <see cref="ConvertSource"/>'s character arm ONLY in the receiving half, because the slice's length is a
    /// run-time value: the splice (<see cref="PlaceRenderer.Write"/>) is §2023:14.6.8's alignment — left-justified,
    /// space filled (boolean-zero filled, §2023:14.6.8.6), truncated on the right — and a figurative constant or
    /// <c>ALL literal-1</c> fills EVERY position of the slice (§2023:8.3.3.6.4 GR2 — "the string of characters is repeated
    /// character by character until the size of the resultant string is greater than or equal to the number of
    /// character positions in the associated data item"), its fill character read from the slice's
    /// CLASS, never the inner item's raw <c>Pic</c>. Every other sender is
    /// <see cref="SendingCharacters"/> — THE characters every elementary character receiver takes, so §2023:14.9.25.4
    /// GR6 a)'s sign rule is written once for the whole item and the slice alike (reading the sender's raw text
    /// would move the operational sign).</summary>
    private string SliceStore(RefModPlace slice, BoundOperand source, bool senderFirst) => source switch
    {
        BoundFigurative fig => PlaceRenderer.WriteFill(slice,
            FigurativeLiterals.TextLiteral(MoveClassifier.FillFor(fig, slice))),
        BoundAllLiteral all => PlaceRenderer.WriteFill(slice, CsLiteral(all.Literal)),
        _ => Ordered(senderFirst, source, slice, SendingCharacters(source), v => PlaceRenderer.Write(slice, v)),
    };

    /// <summary>⛔ THE CHARACTERS AN ELEMENTARY MOVE DELIVERS TO A CHARACTER RECEIVER — alphanumeric,
    /// alphanumeric-edited, national, national-edited, numeric-edited (the GR5 alphanumeric-sender read aside) and
    /// boolean, whole item or reference-modified slice. ISO §2023:14.9.25.4 GR6a: "If the sending
    /// operand is described as being signed numeric, the operational sign is not moved; if the operational sign
    /// occupies a separate character position, that character is not moved and the size of the sending operand is
    /// considered to be one less than its actual size." GR6's own lead sentence performs the alphanumeric-to-national
    /// conversion "before any alignment" (here the D-N4 character correspondence, so the characters are the
    /// same), and the receiving half then aligns them. Written once so the receivers cannot disagree about the
    /// sign.</summary>
    private string SendingCharacters(BoundOperand source) => OperandText.AsString(source, num, deSign: true);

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
        // <para>This arm exists because the ONE dynamic-length store (<see cref="ConvertSource"/>'s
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
    private static string VarShapeReason(DataItem g, string role) =>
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

    /// <summary>⛔ THE NUMERIC VALUE A FILL SENDS to a numeric or numeric-edited receiver — a digit-only <c>ALL "literal"</c> at every
    /// edition, and at every edition a HIGH-VALUE, LOW-VALUE or QUOTE whose character is a digit (a PROGRAM COLLATING
    /// SEQUENCE can make LOW-VALUE "5") — the one place the repeated string becomes a number, so the receiver's category and the
    /// edition's rule are decided once (the figurative being the same
    /// repeated string of one character as the ALL literal); <see langword="null"/> for any other source, which
    /// <see cref="FigurativeToNumericImageStore"/> then fills. §1985:VI.6.19.4 GR3 puts every figurative constant but ZERO and
    /// SPACE in category alphanumeric, so the 1985 arm below is the same for the figurative as for the ALL literal; a fill
    /// of a character that is no digit sends no number, and the value of a numeric item holding it is the implementor's.
    /// From 2002 a figurative constant is replicated in an unsigned integer of the receiver's DIGIT count (§2002:14.8.24.3
    /// GR4b, §2014:14.9.24.3 GR6d.3.b), so into <c>PIC 9(3)V99</c> LOW-VALUE "5" is 55555, stored 555.00; the
    /// ALL literal's 2002 question is separate. The string is repeated to a length by
    /// §2023:8.3.3.6.4 GR2 and the digit string it makes is a number by the move's own rule, and the two editions' texts differ in
    /// both lengths and what the number is:
    /// <list type="bullet">
    /// <item>COBOL-85: the string is repeated "until the size of the resultant string is greater than or equal to the number of
    /// character positions in the associated data item" (§1985:IV.4.2.2.2.3), so a SIGN SEPARATE item counts its sign position
    /// and a numeric-edited item every position of its picture, the decimal point and the insertion characters included;
    /// the figurative constant belongs to category alphanumeric (§1985:VI.6.19.4 GR3), and "data is moved as if the sending
    /// operand were described as an unsigned numeric integer" (§1985:VI.6.19.4 GR4 b 3), aligned "by decimal point"
    /// (GR4 b), so the digits are an INTEGER — <c>ALL "12"</c> into <c>PIC 9(3)V99</c> holds 121.00, exactly as the nonnumeric
    /// literal "12121" does, and into <c>PIC ZZ9.99</c> the integer 121212 edits as 212.00.</item>
    /// <item>COBOL-2002 on: "the number of digits is the same as the number of digits in the receiving operand ... If the
    /// receiving item is not an integer, the number of digits includes both those to the right and the left of the decimal
    /// point" (§2023:14.9.25.4 GR6 d 3 b), so the digits span the receiver's digit positions at its scale (for example
    /// <c>ALL "12"</c> into <c>PIC 9(3)V99</c> holds 121.21).</item>
    /// </list>
    /// A numeric-edited receiver is EDITED in both (§2023:14.9.25.4 GR6), through the numeric arm that edits a numeric sender
    /// - the image of the repeated characters was never an edited value. Up to 18 digit positions fold to a native
    /// <c>long</c>; more (COBOL-2002+ wide receivers, ISO §2023:8.3.3.3.2, and a 1985 edited picture) decode through the ONE
    /// deterministic digit decode (<c>FromAlphanumeric</c>, Int128 — numeric design D1).</summary>
    private NumX? AllLiteralNumber(BoundOperand source, DataItem target) => FillNumber(ctx, source, target) is { } fill
        ? fill.Digits.Length <= ArithmeticEmitter.LongDigits
            ? new NumX($"{long.Parse(fill.Digits)}L", fill.Scale)
            : new NumX(RuntimeApi.NumDigitMagnitude(CsLiteral(fill.Digits)), fill.Scale)
        : null;

    /// <summary>The unsigned digit string a fill sends to <paramref name="target"/> and the scale it is aligned at (<see cref="AllLiteralNumber"/>'s rule, whose
    /// documentation states it), or <see langword="null"/> when the fill sends no number: the one decision the text rendering and the numeric MOVE's nodes
    /// (<see cref="NumericMove"/>, kb/Work PB6872) both read. Up to 18 digits are a <c>long</c>; more are decoded by <c>CobolNum.DigitMagnitude</c>.</summary>
    internal static (string Digits, int Scale)? FillNumber(EmitContext ctx, BoundOperand source, DataItem target)
    {
        // WHETHER the fill sends a number, and its digits, are the bound fact (MoveClassifier.SendsNumber through
        // FillNumberDigits); this renders it.
        if (target.OperandPic is not { } pic || MoveClassifier.FillNumberDigits(source, target) is not { } literal) return null;
        bool level1985 = !DialectBehaviors.IsActive(DialectBehavior.FillNumberSpansReceiverDigits, ctx.Data.DialectLevel);
        bool edited = pic.Category is PicCategory.NumericEdited;
        // A figurative constant is an unsigned INTEGER at every edition (the 1985 character-position width, the 2002+ digit
        // count: §2002:14.8.24.3 GR4b, §2014:14.9.24.3 GR6d.3.b), aligned by decimal point; the ALL literal
        // of 2002+ spreads its digits over the receiver's scale.
        bool integerSender = level1985 || source is BoundFigurative;
        int width = level1985
            ? edited ? pic.Length : pic.ZonedWidth
            : edited ? pic.DigitPositions : pic.Digits;
        // The ONE receiver-scale rule (PicInfo.ReceiverScale): a masked edited receiver's is its mask's, a
        // LOCALE or numeric receiver's its PIC scale. An integer sender has scale 0.
        int scale = integerSender ? 0 : pic.ReceiverScale();
        return (EmitText.RepeatToWidth(literal, Math.Max(width, 1)), scale);
    }

    /// <summary>True when a MOVE source carries a NUMERIC VALUE for the §2023:14.9.25.4 GR5 editing path into a
    /// numeric-edited receiver: a numeric literal/expression, figurative ZERO, a numeric data item, OR a
    /// numeric-EDITED data item (GR5 + GR6d.1 — a numeric-edited sender is DE-EDITED to its numeric value, which may be
    /// signed, before being re-edited into the receiver mask). A plain alphanumeric source is NOT numeric — it moves
    /// as characters (the §2023:14.9.25.3 Table-16 unsigned-integer edit at the fall-through arm).</summary>
    private bool IsNumericOperand(BoundOperand source, DataItem target) => source switch
    {
        BoundNumericLiteral or BoundComputedOperand => true,
        BoundFigurative { Kind: 'Z' } => true,
        BoundFigurative or BoundAllLiteral => MoveClassifier.SendsNumber(source, target),   // a fill whose characters are digits
        BoundFieldOperand f => f.Place.Item.Pic?.Category is PicCategory.Numeric or PicCategory.NumericEdited,
        _ => false,
    };

    /// <summary>⛔ THE RECEIVING HALF OF AN ELEMENTARY MOVE OF CHARACTERS — the store of
    /// <paramref name="chars"/> (a C# string expression holding the sending operand's characters, its operational sign
    /// already dropped, §2023:14.9.25.4 GR6a) into an elementary receiver of <paramref name="target"/>'s non-numeric
    /// description, at <paramref name="width"/> (the PICTURE length, or an ANY LENGTH receiver's runtime length). ONE
    /// place for both the MOVE statement (<see cref="ConvertSource"/>) and §2023:14.2.3 GR9's record at the activation boundary
    /// (<see cref="MovedRecord"/>), so a receiving rule cannot be taught to one and not the other:
    /// <list type="bullet">
    ///   <item>a DYNAMIC-LENGTH receiver takes the characters whole (§2023:8.5.1.10.4 — <see cref="ReceivingStore.Characters"/>);</item>
    ///   <item>an alphanumeric-edited or national-edited one edits them by simple insertion (§2023:13.18.40.5 Table 7), the mask
    ///     AND the item's EDITING rules from the one PicInfo;</item>
    ///   <item>a NUMERIC-EDITED one reads them as an unsigned integer and edits it (§2023:14.9.25.4 GR5 — NC104A MOVE-TEST-F1-39:
    ///     "12345" → $12,345.00);</item>
    ///   <item>an ALPHANUMERIC or NATIONAL one aligns them (§2023:14.6.8: left-justified, space-filled, a JUSTIFIED one
    ///     right-justified — §2023:13.18.32; the national substrate is the character one under the D-N4 correspondence);</item>
    ///   <item>a BOOLEAN one CONVERTS each character ('1' to boolean one, every other character to zero — determination
    ///     D-B5: §2023:14.6.8.6 transfers "after any necessary conversion" and no rule names the conversion
    ///     of a character that is not a boolean one) and then pads and left-fills with boolean ZEROS (§2023:14.6.8.6;
    ///     JUSTIFIED §2023:13.18.32.4 GR2), so DISPLAY of the item and the boolean operators over it agree.</item>
    /// </list></summary>
    internal string CharacterStore(DataItem target, string chars, string width)
    {
        if (target.IsDynamicLength) return ReceivingStore.Characters(target, chars, "");
        var pic = target.OperandPic!;
        if (pic.IsCharacterEdited) return RuntimeApi.EditFormatSimpleInsertion(chars, pic);
        switch (pic.Category)
        {
            case PicCategory.NumericEdited:
            {
                string unsignedInt = RuntimeApi.NumFromAlphanumeric(chars, sending: true);
                return RuntimeApi.EditFormatFor(pic, new NumX(unsignedInt, 0), unsignedInt, "0",
                    ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
            }
            case PicCategory.Boolean:   // converts, then fits (D-B5): the ONE boolean store, StrStoreBoolean
                return RuntimeApi.StrStoreBoolean(chars, width, target.Justified);
            case PicCategory.Alphanumeric or PicCategory.National:
                return ReceivingStore.Characters(target, chars, width);
            default:
                throw new InvalidOperationException(
                    $"MoveEmitter.CharacterStore: a {pic.Category} receiver is not a character receiver ({target.CobolName})");
        }
    }

    /// <summary>⛔ THE IMAGE A GROUP SENDER GIVES A PRINTABLE ITEM. A report SOURCE identifier-1 "specifies the
    /// sending data item of the implicit MOVE statement" (§1985:XIII.3.18.3 SR2; §2023:13.18.53.4 GR1), and "any move that is
    /// not an elementary move is treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that
    /// there is no conversion of data" (§1985:VI.6.19.4 GR5), so a group sender is never converted by the receiver's category:
    /// SOURCE a group holding <c>4X7</c> over <c>PIC 999</c> prints <c>4X7</c>, as <c>MOVE G TO N3</c> stores it. This is the
    /// character image <see cref="EmitGroupToElementaryMove"/> stores for a fixed-length receiver — the sending image fitted
    /// to the item's storage area (§2023:14.6.8), then decoded from that area by <see cref="ReceivingStore.StorageCharacters"/> —
    /// stopping short of the store because a printable item has no storage: the characters ARE the printed field. Callers ask
    /// <see cref="MoveClassifier.IsGroupSender"/> first; <see cref="ConvertSource"/> is the elementary-sender conversion.</summary>
    public string GroupSenderImage(BoundOperand source, DataItem target)
    {
        string positions = $"{ReceivingStore.StoragePositions(target)}";
        string area = ReceivingStore.Characters(target,
            StorageImage.GroupMoveSender(source, num, "group MOVE into"), ReceivingStore.StorageBytes(target, positions));
        return ReceivingStore.StorageCharacters(target, area, positions);
    }

    /// <summary>The C# expression a MOVE source converts to when stored into <paramref name="target"/>.
    /// <paramref name="runtimeWidth"/> — the receiver's RUNTIME character count expression for an ANY LENGTH
    /// receiver (ISO §2023:13.18.2.4 GR1: the item behaves as n repetitions of its picture symbol where n is the
    /// activating argument's length, so a MOVE stores at the CARRIER's current length, never Pic.Length=1);
    /// null (every other receiver) keeps the compile-time width.</summary>
    /// <param name="rounding">The ROUNDING MODE of the transfer. A MOVE never passes it — §2023:14.6.8.2 GR4's
    /// alignment truncates by rule — and the default therefore preserves that. The ONE caller that does is the
    /// REPORT SECTION's implicit COMPUTE: §2023:13.18.53.4 GR2 ("If the ROUNDED phrase is specified, the implicit
    /// COMPUTE statement has the corresponding ROUNDED phrase") and §2023:13.18.54.4 GR4 ("the content of the sum
    /// counter is computed according to the general rules for the COMPUTE statement with the ROUNDED phrase").
    /// A rounded implicit transfer is still THIS conversion — the receiver's PICTURE governs the store either
    /// way — so the mode is threaded rather than a second conversion written.</param>
    /// <param name="raiseOnSizeError">The RAISING final transfer of that same implicit COMPUTE, when the statement that
    /// presents the item has EC-SIZE-TRUNCATION checking enabled: §2023:14.7.5's no-phrase rule 4 ("if the
    /// result of the arithmetic statement is a value further from zero than permitted for the associated resultant data
    /// item, the EC-SIZE-TRUNCATION exception condition is set to exist") and rule 5 (the PROHIBITED-inexact value). Each
    /// numeric arm then lands through its CHECKED form and its Try store — the forms the arithmetic statement's store
    /// takes under checking (<c>ArithmeticEmitter.StoreArith</c>) — and a failed store throws the condition as a
    /// <c>CobolSizeError</c>, the expression-position shape <c>CobolNum.StoreOrRaise</c> already gives the fixed-point
    /// arm. A MOVE never passes it (§2023:14.6.8.2 GR4 truncates by rule, and MOVE is not in §2023:14.7.5's list of statements the
    /// size error condition may occur as a result of). It governs the receivers an implicit COMPUTE can have — numeric
    /// and numeric-edited (§2023:13.18.53.3 SR3) — and nothing else. It is the FINAL TRANSFER only: the operations that develop
    /// the result take the checked kernels from the render's own checking state (<c>NumericRenderer.Taken</c>, from <c>EcState.EnabledChecks</c>, which the
    /// report compose sets for its checked render — <c>ReportWriterEmitter.UnderPresentingChecking</c>), as every other
    /// receiver-less render does.</param>
    public string ConvertSource(BoundOperand source, DataItem target, string? runtimeWidth = null,
        CobolRounding rounding = CobolRounding.Truncation, bool raiseOnSizeError = false)
    {
        var pic = target.OperandPic!;   // an elementary receiver's picture, or a bit / national group's as-if picture (D20)
        // The figurative's CATEGORY is the receiver's character context — §2023:14.9.25.4 GR7 Table 17, i.e. its Table 2
        // CLASS: a numeric-edited USAGE NATIONAL receiver makes HIGH-/LOW-VALUE NATIONAL.
        // A DYNAMIC LENGTH receiver (ISO §2023:8.5.1.10.4 / §2023:13.18.19): store the sender's DISPLAY image, replacing the
        // old content, with the new length = the SENDING length TRUNCATED ON THE RIGHT to the LIMIT and NO padding
        // (the minimum length is zero, §2023:13.18.19.4 GR1). A figurative constant OTHER THAN `ALL literal` has a
        // sending length of ONE character (§2023:8.3.3.6.4 GR3b) — so MOVE SPACE/ZERO/HIGH-VALUE/… each store a single
        // fill character (length 1), never length 0; a zero-length literal "" is a BoundStringLiteral whose AsString
        // is "" (length 0 — honoring §2023:14.9.25.4 GR2's NOT-SPACE-substituted rule for the dynamic-length receiver).
        // AsString already renders every source correctly (a figurative as new string(fill,1)), so the general
        // DynStore path is exhaustive. A PIC X/N dynamic-length item carries no edit mask, so this precedes the
        // fixed-width figurative/ALL and numeric-edited paths below.
        if (target.IsDynamicLength)   // the ONE elementary character receiving store owns §2023:8.5.1.10.4
            return CharacterStore(target, SendingCharacters(source), "");
        string wN = runtimeWidth ?? pic.Length.ToString();   // the string-category store width (§2023:13.18.2.4 GR1)
        // ⛔ A WHOLE-WIDTH FILL GOES THROUGH THE EDITOR, NEVER AROUND IT, when the receiver edits. §2023:8.3.3.6.4 GR2
        // and §2023:14.9.25.4 GR6 are two different steps and both apply: the figurative / ALL-literal source is first
        // repeated "until the size of the resultant string is greater than or equal to the number of character
        // positions in the associated data item", and THEN the move performs "any editing specified for … the
        // receiving data item", so an INSERTION position still takes its own character — `MOVE SPACES TO
        // PIC XX/XX` yields `  /  ` (NIST NC223A INI-TEST-GF-1) and `MOVE ALL "X"` yields `XX/XX`. The two guards
        // below therefore share ONE predicate, PicInfo.IsCharacterEdited, and defer to the switch's edited arm.
        // (A guard naming only the ALPHANUMERIC half would turn `MOVE SPACE TO PIC NN0NN` into five spaces where the zero
        // must survive, and a guard naming neither would store `XXXXX` for `MOVE ALL "X" TO PIC XX/XX`. One rule, two call sites.)
        // The OTHER exception is figurative ZERO into a numeric-edited receiver, which is the numeric value 0
        // EDITED into the mask ('ZZ9.99' shows '  0.00', not a zero-fill).
        if (source is BoundFigurative f && pic.Category is not PicCategory.Numeric
            && !(f.Kind is 'Z' && pic.Category is PicCategory.NumericEdited) && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)   // a digit fill into a numeric-edited receiver is a value to edit
            // Category-aware fill: a national/boolean receiver's HIGH/LOW-VALUE reads its OWN sequence — the
            // explicit national PCS extremes when declared, else the D-N3 pin — never the ALPHANUMERIC
            // program collating sequence's extreme (§2023:8.3.3.6.4 GR6/GR7 over the national sequence).
            return $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(f, target))}, {wN})";
        // ALL "literal" repeats the literal to the receiver width (ISO §2023:8.3.3.6.4 GR2). An ANY LENGTH
        // receiver's width exists only at runtime — repeat at runtime, then width-fit (§2023:13.18.2.4 GR1).
        // (A digit-only ALL into a numeric-EDITED receiver is a numeric value to edit, never the image: AllLiteralNumber.)
        if (source is BoundAllLiteral a && pic.Category is not PicCategory.Numeric && !pic.IsCharacterEdited
            && AllLiteralNumber(source, target) is null)
            return runtimeWidth is null
                ? CsLiteral(EmitText.RepeatToWidth(a.Literal, pic.Length))
                : RuntimeApi.StrStore(RuntimeApi.StrRepeat(CsLiteral(a.Literal), runtimeWidth), runtimeWidth);

        // ⭐ THE EDITED CHARACTER CATEGORIES — alphanumeric-edited and national-edited — take ONE arm, ABOVE the
        // per-category switch, because §2023:13.18.40.5 Table 7 gives them ONE type of editing between them ("Simple
        // insertion") and nothing else. Hoisting it here rather than writing a `case` per category is the point:
        // a case list is what the ACCEPT, STRING and MOVE arms each grew with only the alphanumeric half in it,
        // leaving a national-edited receiver with no renderer at all. ISO §2023:14.9.25.4 GR6 makes
        // the editing part of every valid elementary move, and GR6 a) the alignment: "When an alphanumeric,
        // alphanumeric-edited, national, or national-edited data item is a receiving operand, alignment and any
        // necessary space filling shall take place as defined in 14.6.8".
        if (pic.IsCharacterEdited)
        {
            // A figurative or ALL-literal source supplies the fill §2023:8.3.3.6.4 GR2 computes — repeated to the
            // receiver's size — as the EDIT's sending characters, which the data positions then consume in
            // order while each insertion position takes its own character. The figurative fill is the
            // CATEGORY-AWARE one, so a national-edited receiver's HIGH/LOW-VALUE reads the national sequence
            // (§2023:8.3.3.6.4 GR6/GR7), exactly as the whole-width guard above does.
            string aeSrc = source switch
            {
                BoundFigurative ff =>
                    $"new string({FigurativeLiterals.Literal(MoveClassifier.FillFor(ff, target))}, {pic.Length})",
                BoundAllLiteral al => CsLiteral(EmitText.RepeatToWidth(al.Literal, pic.Length)),
                _ => SendingCharacters(source),
            };
            return CharacterStore(target, aeSrc, wN);
        }

        switch (pic.Category)
        {
            // A NUMERIC source moving to a numeric-edited receiver is EDITED into the receiver's picture
            // (ISO §2023:14.9.25.4 GR6 — "any editing specified for … the receiving data item"; GR6 a) alignment);
            // an alphanumeric source stays a plain character move.
            case PicCategory.NumericEdited when IsNumericOperand(source, target):
                // A function whose value is on the exact wide form (an exact-family call over an argument expression past the
                // Int128 carrier) is kept exact here and TRANSFERRED at the mask's scale below, so the edit sees
                // the value's own low-order digits and not its 34-digit image.
                NumX e = AllLiteralNumber(source, target)
                    ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
                // A FLOATING-POINT numeric-edited receiver (D21) takes the sender's EXACT form — no alignment to a
                // mask scale (it has none) — and the transfer's mode rounds the significand to the mask's digits:
                // TRUNCATION for a MOVE (§2023:14.6.8.4 GR2), the clause's own for the report's rounded
                // implicit COMPUTE (not always truncation). A wide value reaches
                // it as the SDIDI (round-to-odd), which every mask of at most 32 digit positions rounds as the exact value.
                if (pic.IsFloatEdited)
                    return raiseOnSizeError
                        ? RaisingImage(target, img => RuntimeApi.EditTryFormatFloat(pic, NumericRenderer.LowerWide(e), rounding, img,
                            ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic)))
                        : RuntimeApi.EditFormatFloat(pic, NumericRenderer.LowerWide(e), rounding, ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
                // The edit Format takes a scaled Int128. A NATIVE scaled sender passes at its own scale: the formatter's
                // own alignment IS the MOVE's truncation (§2023:14.6.8.2). Every other carrier — a float,
                // a STANDARD-DECIMAL intermediate, an unsigned-wide item (each would be CS1503 through the formatter) — lands at the RECEIVER's fraction scale through the ONE edited landing
                // (NumericRenderer.EditedLanding), unchecked: a MOVE keeps the low-order digits past the carrier
                // and carries an unsigned item's full container range (DOC-A.1-179). NB the receiver
                // scale is the ONE PicInfo.ReceiverScale rule, NOT pic.Scale (a masked item's Scale is 0 — the point
                // is in the mask; a format-2 LOCALE item's IS pic.Scale).
                // ⛔ The formatter's alignment only TRUNCATES, so a native sender whose fraction the receiver drops under
                // any other mode — the report's rounded implicit COMPUTE, §2023:13.18.53.4 GR2 — lands through the ONE edited
                // landing with that mode too, where ROUNDED MODE IS PROHIBITED raises rule 7 (otherwise
                // `SOURCE IS WS-F ROUNDED` would print 1.55 as 1 into Z9).
                int ems = pic.ReceiverScale();
                e = NumericRenderer.TransferWide(e, ems, rounding, checkedTransfer: raiseOnSizeError);
                bool nativeScaled = e.Carrier == NumXCarrier.Scaled && (rounding == CobolRounding.Truncation || e.Scale <= ems);
                string editVal = nativeScaled ? e.Expr : NumericRenderer.EditedLanding(e, ems, rounding, checkedLanding: raiseOnSizeError);
                int editScale = nativeScaled ? e.Scale : ems;
                // The form dispatch (mask vs LOCALE) is EditFormatFor's / EditTryFormatFor's — never a call-site EditMask deref.
                return raiseOnSizeError
                    ? RaisingImage(target, img => RuntimeApi.EditTryFormatFor(pic, editVal, $"{editScale}", img,
                        ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic)))
                    : RuntimeApi.EditFormatFor(pic, e, editVal, $"{editScale}",
                        ArithmeticEmitter.BwzFlag(target) + ctx.EditCfg(pic));
            // An ELEMENTARY ALPHANUMERIC source into a numeric-edited receiver IS a legal move (§2023:14.9.25.3
            // Table 16): the sending characters are treated as an unsigned integer and EDITED into the mask
            // (§2023:14.9.25.4 GR5 — NC104A MOVE-TEST-F1-39: "12345" → $12,345.00), never a plain character copy.
            // (A GROUP sender never reaches here — GR4 makes that a group move, no editing: EmitGroupToElementaryMove.)
            // Every other sender into a numeric-edited, alphanumeric, national or boolean receiver is its characters
            // (a signed numeric source drops its operational sign, ISO §2023:14.9.25.4 GR6a) through the ONE receiving half.
            // Figurative ZERO into a boolean receiver already early-returned above as a '0' fill; the SR7-illegal
            // figurative shapes never reach emit (bind-rejected, MoveCategoryLegality).
            case PicCategory.NumericEdited or PicCategory.Alphanumeric or PicCategory.National or PicCategory.Boolean:
                return CharacterStore(target, SendingCharacters(source), wN);
            case PicCategory.Numeric:
                // A digit-only ALL "literal" repeats across the RECEIVER's digit positions (ISO §2023:8.3.3.6.4 GR2 —
                // repetition to the associated item's size, truncated from the right; §2023:14.9.25.4 GR6d.3.b — a
                // figurative sending operand takes the receiver's digit count, fraction digits included), so
                // every digit position holds the pattern: ALL "5" → PIC 9(3) stores 555; → PIC 9V9 stores 5.5
                // (unscaled 55 at scale 1 — legacy-oracle confirmed). Valid at EVERY edition for the
                // single-digit-ALL → integer case (§2023:14.9.25.3 SR5, obsolete-flagged 0903 at 2023 by the binder);
                // the non-integer / multi-character shapes are 0902-gated at 2023 and keep these pre-removal
                // semantics at 85/2002/2014 and under --permissive (ALL "57" → PIC 9(3) stores 575, the legacy
                // oracle's '85-obsolete-element behavior — provisional, ratified decision 1). This was the
                // BoundAllLiteral runtime-loud latent bug (W2 track A): the move compiled then died in AsNum.
                // A float RECEIVER (COMP-1/2/FLOAT-*, D16) holds the algebraic value in a native float/double —
                // no PICTURE, no scaled-integer store, no SIZE ERROR (an arithmetic ±Inf is a valid value; §2023:14.6.8.3
                // GR1). §2023:14.6.13.2 dash-3: the source read is EC-DATA-NOT-FINITE-EXEMPT only when sending and receiving
                // share the SAME floating-point usage specification (a verbatim copy, endianness aside — Usage enum
                // equality; endianness is a separate phrase, not a Usage value). A fixed source or a DIFFERENT float
                // usage (COMP-1↔COMP-2, and the reachable narrowing) keeps the CobolFloat.Sending wrap.
                if (pic.IsFloat)
                {
                    // An implicit COMPUTE never lands here: its receiver is a printable item, and "only the DISPLAY or
                    // NATIONAL phrase may be specified in any USAGE clause associated with a report group item"
                    // (§2023:13.18.60.3 SR7), so no floating-point receiver exists.
                    if (raiseOnSizeError)
                        throw new InvalidOperationException(
                            $"ConvertSource: a raising implicit COMPUTE into the floating-point item {target.CobolName} (kb/Work PB4031)");
                    bool sameUsage = source is BoundFieldOperand fsrc
                        && fsrc.Place.Item.Pic is { IsFloat: true } sp && sp.Usage == pic.Usage;
                    // ⛔ A SAME-USAGE FLOAT MOVE IS A COPY, NOT A CONVERSION. §2023:14.9.25.4 GR6c:
                    // "When the receiving data item is described with the same usage specification as the sending
                    // operand, the data in the sending operand is transferred to the receiving data item without
                    // change" — NOTE 3 names NaN representations as what that preserves. The algebraic path below
                    // widens a binary32 sender to binary64, which QUIETS a signaling NaN, so the copy reads the
                    // sender on its OWN carrier (a float stays a float end to end) and re-encodes only the
                    // receiver's endianness, which is the one change GR6 c) permits.
                    if (sameUsage)
                    {
                        string raw = NumericRenderer.FloatCarrierRead(((BoundFieldOperand)source).Place, SendingRef.SameUsageMove);
                        return NumericRenderer.StorageFormOf(raw, target);
                    }
                    NumX fsrcNum = num.AsNum(source, ReceiverContext.None, SendingRef.MoveToNumeric);
                    // §2023:14.9.25.4 GR6d.4a: "If the algebraic value of the sending operand is farther from zero than
                    // is permitted by the usage specifications of the receiving data item, the EC-DATA-OVERFLOW
                    // exception condition is set to exist" — a FATAL condition (Table 13), MOVE-only, armed by
                    // EcBinder. THE TEST IS ON THE ALGEBRAIC VALUE, so a decimal sender is handed over WHOLE:
                    // ⛔ an SDIDI sender reaches ±9.999…E+6144 and collapses to ±Infinity in ToDouble, so BOTH arms
                    // would miss it — a bare double cast rests on the premise "a
                    // double receiver cannot overflow from a finite double", which assumes a finite DOUBLE reaches it,
                    // and StoreSingleChecked's own finite-source guard is already false for it.
                    // `MOVE 1.0E+400 TO F` would store +Infinity with no condition raised, at every checking level.
                    // A non-decimal sender cannot exceed binary64 (a fixed-point item caps at 31 digits, a float
                    // item is already binary64), so it keeps the double-domain single-precision check.
                    string fval = fsrcNum.Dec
                        ? $"({pic.EmitType()})({RuntimeApi.FloatStoreDecChecked(fsrcNum.Expr, pic.IsSingle)})"
                        : pic.IsSingle
                            ? fsrcNum.Real
                                ? RuntimeApi.FloatStoreSingleChecked(NumericRenderer.Real(fsrcNum))
                                // A fixed-point sender converts to binary32 in ONE rounding: narrowing its
                                // binary64 is a second one, and a value just above a binary32 midpoint lands on the midpoint.
                                : RuntimeApi.FloatStoreScaledSingleChecked(NumericRenderer.ScaledSingle(fsrcNum))
                            : $"({pic.EmitType()})({NumericRenderer.Real(fsrcNum)})";
                    // A WINDOWED float receiver (Tier-B / image-stored — the Step D arm-1 dissolution) re-encodes
                    // as its IEEE window bytes.
                    return NumericRenderer.StorageFormOf(fval, target);
                }
                NumX n = AllLiteralNumber(source, target)
                    ?? num.AsNum(source, SenderContext(target), SendingRef.MoveToNumeric, keepWide: true);
                // ⛔ AT 1985 AND 2002 THE SIGN IS THE SENDING OPERAND'S (§1985:VI.6.19.4 GR4b.1): an image-carried
                // sign holder is written with the sender's sign over a zero result. The sign is read BEFORE the store
                // truncates, from the one read of the sender (SendersSign), so a store whose digits all truncate away keeps it.
                SendersSignCapture? signed = SendersSignStore.KeepsSendersSign(ctx.Data.DialectLevel, source, target)
                    ? SendersSign(source, ref n)
                    : null;
                // A float SOURCE lands into the fixed receiver via the runtime's ToScaled at the receiver scale (MOVE
                // truncates toward zero — §2023:14.6.8.2 GR2/GR4 implementor-defined) then the ordinary store funnel
                // (rescale identity ⇒ no double-rounding; the digit-capacity + SIZE ERROR check still applies).
                // The ONE receiver-scale rule (PicInfo.ReceiverScale), as every receiver of this emitter asks it.
                int recvScaleM = target.OperandPic!.ReceiverScale();
                // A function whose value is on the exact wide form (INTEGER (BIG * BIG * K3)) is TRANSFERRED at
                // the receiver's scale, unchecked as a MOVE is, so the store keeps the value's own low-order digits (§2023:14.6.8.2 4:
                // "transferred to the receiving digits with zero fill or truncation on either end as required") and never its
                // 34-digit image's.
                n = NumericRenderer.TransferWide(n, recvScaleM, rounding, checkedTransfer: raiseOnSizeError);
                // A STANDARD-DECIMAL intermediate stores through the SDIDI Store overload (the §2023:14.7 final
                // transfer), exactly as the arithmetic path does: a MOVE arm without the Dec case would make MOVE FUNCTION E a backend CS1503.
                // …and every carrier stores through the ONE store (NumericRenderer.StoreExpr), so
                // the Dec/float/native switch is written once for MOVE, the arithmetic store and INVOKE alike.
                string stored = ArithmeticEmitter.Narrow(
                    NumericRenderer.StoreExpr(n, recvScaleM, target.ProfileName, rounding, raiseOnSizeError), target);
                // A whole-group-aliased numeric-DISPLAY receiver stores its character image, not the raw long.
                if (signed is { } s)
                    return s.Wrap(RuntimeApi.NumFormatImageSendersSign(stored, s.Negative, target.ProfileName));
                return NumericRenderer.StorageFormOf(stored, target);
            default:
                return "default";
        }
    }

    /// <summary>The sending operand's sign, read once: <see cref="Negative"/> is the C# test, and
    /// <see cref="Wrap"/> encloses the whole store when the test reads a captured value.</summary>
    /// <param name="Negative">A C# boolean expression: the sender is negative.</param>
    /// <param name="Capture">The C# expression the sending value was rendered as and the variable that captures it, or null
    /// when the test reads no captured value (a literal, an image sender's characters).</param>
    private readonly record struct SendersSignCapture(string Negative, (string Value, string Variable)? Capture)
    {
        /// <summary>The store, inside the capture of the sending value when there is one: <c>(value is var v ? store : default!)</c>,
        /// whose pattern variable is definitely assigned wherever the store reads it.</summary>
        public string Wrap(string store) =>
            Capture is var (value, variable) ? $"({value} is var {variable} ? {store} : default!)" : store;
    }

    /// <summary>⛔ THE SIGN OF THE SENDING OPERAND OF A 1985 OR 2002 NUMERIC STORE (§1985:VI.6.19.4 GR4b.1;
    /// DESIGN-data-model §2.1.1), read from what the operand IS, never from the truncated value: a negative literal is negative at
    /// compile time; an image-carried sign holder's sign is the one its characters carry, a negative zero's included
    /// (<c>CobolNum.ImageIsNegative</c>, so a negative zero moved on stays negative); every other sender's is its value's.
    /// ⛔ THE SENDER IS READ ONCE (§1985:VI.6.19.4 GR2: a subscript, reference modifier or function-identifier "is evaluated
    /// only once"): the one read is CAPTURED and both the sign and the value read the capture (<paramref name="n"/> is
    /// rewritten to read it). An image sender's capture is its image, and its value is decoded from it by the one windowed
    /// reader the place's own numeric read uses (<see cref="NumericRenderer.WindowedNum"/>); any other sender's capture is
    /// its rendered value.</summary>
    private SendersSignCapture SendersSign(BoundOperand source, ref NumX n)
    {
        switch (source)
        {
            case BoundNumericLiteral:
                return new("true", null);   // SendersSignStore.SenderMayBeNegative admitted it: a minus sign and a non-zero digit
            // (a reference-modified sender never reaches here: it is alphanumeric, so SenderMayBeNegative refused it)
            case BoundFieldOperand { Place: not TableAllPlace and var place }
                when SendersSignStore.HoldsNegativeZero(place.Item):
            {
                string image = $"__sg{ctx.Names.NextStoreTmp()}";
                n = NumericRenderer.WindowedNum(image, place.Item, place.Item.Pic!, SendingRef.MoveToNumeric, WindowedRead.Arithmetic);
                return new(RuntimeApi.NumImageIsNegative(image, place.Item.ProfileName), (PlaceRenderer.Read(place), image));
            }
            default:
                string variable = $"__sg{ctx.Names.NextStoreTmp()}";
                string value = n.Expr;
                n = n with { Expr = variable, WithPrecision = null };
                return new(RuntimeApi.NumIsNegative(variable), (value, variable));
        }
    }

    /// <summary>The raising image of an edited receiver (<see cref="ConvertSource"/>'s <c>raiseOnSizeError</c>): the
    /// arm's Try format, whose false answer — a value further from zero than the item permits, or a PROHIBITED value it
    /// cannot represent exactly — throws EC-SIZE-TRUNCATION (§2023:14.7.5 no-phrase rules 4 and 5).</summary>
    private string RaisingImage(DataItem target, Func<string, string> tryFormat)
    {
        string img = $"__sv{ctx.Names.NextStoreTmp()}";
        return RuntimeApi.SizeRaisingImage(tryFormat(img), img,
            $"the value cannot be stored in the numeric-edited item {target.CobolName ?? "FILLER"}: it is further from zero "
            + "than its picture permits, or ROUNDED MODE IS PROHIBITED and it is inexact (ISO §2023:14.7.5 — EC-SIZE-TRUNCATION)");
    }

    /// <summary>The RECEIVER-SCALE context a numeric MOVE source renders under (RV-15.68.4-1 half 2).
    /// <c>Receiverless</c> STAYS TRUE — the float family keeps its deliberate binary64
    /// sending value (only a genuinely receiver-less render keeps a float in binary64, per
    /// <see cref="ReceiverContext"/>'s own doc; MOVE's float landing owns the <c>ToScaled</c> at the receiver
    /// scale) — but the SCALE and the Int128-headroom cap now carry the ACTUAL receiver, so an exact-family
    /// intrinsic source renders at the precision the receiver can store instead of the receiver-less floor.
    /// Measured: <c>MOVE FUNCTION NUMVAL-C("$0.123456789") TO PIC S9(4)V9(9)</c> stored 0.123456000 while
    /// COMPUTE stored the exact value — §2023:15.68.4 RV1 carries no channel qualification. The scale mirrors
    /// <c>ArithmeticEmitter.ScaleOf</c> (a numeric-edited receiver's scale is its MASK's) and the digits
    /// <c>ReceiverContext.Of</c>'s integer-digit rule (from <c>DigitPositions</c>, never the '9' count — under-counting
    /// breaks the saturation-is-visible invariant).</summary>
    private ReceiverContext SenderContext(DataItem target)
    {
        if (target.Pic is not { } pic) return ReceiverContext.None;
        // The ONE receiver-scale rule (RuntimeApi.ReceiverScaleOf): pic.Scale alone is 0 for a format-2 LOCALE item,
        // which would silently truncate a fractional sender.
        int scale = pic.ReceiverScale();
        return ReceiverContext.None with { Scale = scale, IntegerDigits = Math.Max(0, pic.DigitPositions - scale) };
    }
}
