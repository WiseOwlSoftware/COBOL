// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>Which arm of a MOVE into a whole group (<see cref="MoveKind.Group"/>) a store takes: decided once by <c>MoveEmitter.GroupRoute</c>, read by the text and by
/// <see cref="GroupMove"/>, so the two cannot take different arms for one MOVE (kb/Work PB6873).</summary>
internal enum GroupMoveArm
{
    /// <summary>Two strongly-typed groups of one type with an object-reference or pointer leaf: the leaf vector.</summary>
    Leaves,
    /// <summary>§2023:14.9.25.4 GR9: both operands are groups and one or both is variable-length.</summary>
    VariableLength,
    /// <summary>Two groups whose flattened leaf layouts are identical: the memberwise copy GR4's representation copy is for them.</summary>
    AlignedLeaves,
    /// <summary>A receiver with no character image: the loud Tier-C island.</summary>
    Island,
    /// <summary>GR4's plain group move: the sending image fitted to the receiver's width and distributed by its <c>FromImage</c>.</summary>
    Image,
}

/// <summary>The arm of a group MOVE and, for <see cref="GroupMoveArm.AlignedLeaves"/>, the leaf pairs it copies (sending place, receiving place).</summary>
internal readonly record struct GroupMoveRoute(GroupMoveArm Arm, IReadOnlyList<(Place Source, Place Target)>? Pairs = null);

/// <summary>
/// ⛔ THE GROUP MOVE AND THE ANCHORS OF MOVE CORRESPONDING, AS EMIT-TREE NODES (kb/Work PB6873; the plan's P1a; DESIGN-emit-tree.md section 4). A MOVE that is not an
/// elementary move "is treated exactly as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion of data from one form of
/// internal representation to another" (§2023:14.9.25.4 GR4): the sending operand's storage image, fitted to the receiver's width, becomes the receiver's storage. It is
/// built from <see cref="PlaceTree"/> for every place and for a group's image and leaf vector (its group channel, the tree twin of <c>PlaceRenderer</c>'s), and <c>RuntimeRefs</c> for every runtime member,
/// with no hole and no text of its own: the MOVE's one store of a group receiver and of a group sender into an elementary receiver (<c>MoveEmitter.Store</c>).
/// <para><b>What it converts.</b> Into a group (<see cref="MoveKind.Group"/>) whose place <see cref="PlaceTree"/> builds: the image arm (the receiver's
/// <c>FromImage</c> of a figurative constant's whole-width fill, an <c>ALL literal</c> repeated to the width (§2023:8.3.3.6.4 GR2), or any other sender's image fitted by
/// <c>CobolString.Store</c>); the aligned-leaves arm (each leaf pair an elementary store); the leaves arm of two record structs of one strong type
/// (<c>WithLeaves(AsLeaves())</c>); §2023:14.9.25.4 GR9's move between groups one or both of which is variable-length (<see cref="VariableLength"/>). Into an elementary receiver from a group (<see cref="MoveKind.GroupToElementary"/>): a fixed-width alphanumeric, edited, national or
/// boolean receiver, whose storage area takes the image fitted to its width, right-justified for a JUSTIFIED receiver (§2023:13.18.32.4 GR2), and whose characters are
/// decoded from that area by its usage (a national item's UTF-16BE pairs, a usage-bit item's packed bits; a boolean item's characters made boolean positions, D-B5); a
/// numeric receiver, held as its image or decoded into its native carrier; a receiver of a run-time width: a reference-modified slice over the slice's run-time length, a
/// dynamic-length item taking the image whole as its content (§2023:8.5.1.10.4), an ANY LENGTH item fitted to its carrier's length (§2023:13.18.2.4 GR1b). A
/// sending image is a group's <c>AsImage()</c>, an alphanumeric, edited or boolean item's characters, a usage-bit item's packed bits, a national item's UTF-16BE pairs
/// (D-N1), a native numeric item's <c>CobolNum.FormatImage</c> bytes or a floating-point item's IEEE bytes, a numeric literal's digits (<c>CobolNum.GroupDigits</c>, docs/CONFORMANCE.md D-B4), an
/// alphanumeric literal's characters or a national literal's pairs.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1: when both operands identify at run time the sending value is evaluated into a local first, through the one node form of that
/// rule every converted family asks (<c>PlaceIdentification.SenderFirst</c>).</para>
/// <para><b>MOVE CORRESPONDING.</b> Each pair is an elementary MOVE (§2023:14.9.25.4 GR11), so it is <see cref="AlphanumericMove"/>'s, <see cref="NumericMove"/>'s or this
/// class's store as the pair's kind decides; what CORRESPONDING adds is the identification of each group operand once at the start of the statement (§2023:14.7.6 GR6), a
/// <c>ref</c> local over the group (<see cref="Anchor"/>), declared to <see cref="PlaceTree"/> so the pairs' places, which are rooted at it, build.</para>
/// <para>Every other shape keeps <see cref="MoveEmitter"/>'s and <see cref="CorrespondingEmitter"/>'s text, and kb/Work PB6873 states why for each and names the note that
/// owns it: a refusal is the unconverted path and never another meaning.</para>
/// </summary>
internal static class GroupMove
{
    private static readonly PrimitiveType StringType = new(Primitive.String);
    private static readonly PrimitiveType CharType = new(Primitive.Char);
    private static readonly PrimitiveType IntType = new(Primitive.Int32);
    private static readonly PrimitiveType Wide = new(Primitive.Int128);
    private static readonly ArrayType LeafVector = new(new PrimitiveType(Primitive.Object));
    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);
    private static readonly MethodRef BitsPack = RuntimeRefs.CobolBits.Pack_String_Int32;

    /// <summary>The statement that moves <paramref name="sender"/> into the group <paramref name="target"/> by <paramref name="route"/>'s arm. A place with no tree is the
    /// <see cref="PlaceTree.UnbuiltPlaceException"/> its builder throws.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static EmitStmt BuildGroup(EmitContext ctx, OperandCharacters chars, Place target, BoundOperand sender, GroupMoveRoute route, bool senderFirst)
    {
        var tree = ctx.RequiredTree("GroupMove");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        return route.Arm switch
        {
            GroupMoveArm.Leaves => Leaves(tree, target, sender, senderFirst),
            GroupMoveArm.AlignedLeaves => AlignedLeaves(tree, route.Pairs!),
            GroupMoveArm.Image => PlaceIdentification.SenderFirst(b, senderFirst, sender, target, GroupImage(tree, chars, sender, target.Item.ImageWidth), StringType,
                value => tree.Places.WriteGroupImage(target, value))!,
            GroupMoveArm.Island => EmitText.LoudStmt(b, IslandReason(target.Item)),
            GroupMoveArm.VariableLength => VariableLength(ctx, tree, target, sender, senderFirst),
            _ => throw new InvalidOperationException($"GroupMoveRoute arm {route.Arm} has no store"),
        };
    }

    /// <summary>⛔ §2023:14.9.25.4 GR9 as nodes: the receiver takes <c>FromVarImage</c> of the sender's §2023:8.5.1.12 carrier seen in the receiver's shape
    /// (<c>VarGroupConversion.Reshape</c> when the two shapes differ). A variable-length sender's carrier is its struct's <c>AsVarImage</c> at its current extent
    /// (<see cref="PlaceTree.VarGroupImage"/>), a fixed-length one its sending image with no components (<c>new CobolVarGroup(image, [])</c>, §2023:8.5.1.12.1: only one operand
    /// need be variable-length); a fixed-length receiver takes the moved carrier's fixed run, its whole record image, through its <c>FromImage</c>. An operand whose shape this
    /// implementation cannot compose is the loud statement <see cref="MoveEmitter.VarShapeReason"/> names.
    /// <para><b>GR9 is a structural walk over the two groups' §2023:8.5.1.12 components, not a flat byte copy</b>, as its comparison twin §2023:8.8.4.2.17 says ("when
    /// corresponding tables are encountered, they are compared as described in 14.6.9.3"): GR9a's "corresponding character position" is the position under §2023:8.5.1.12.2's
    /// correspondence, which is the carrier <c>CobolVarGroup</c> models (the collapsed fixed run plus each variable-length component's current content, in order). GR9a's
    /// positional move of the fixed run, its table move "as specified in 14.6.9.2" (<c>FromCurrentImage</c>; the element re-moves follow as the bound element moves,
    /// <c>MoveEmitter.EmitElementMoves</c>), and GR9b's excess and space fill (the fixed run width-fitted, a missing dynamic-length component stored empty) are each that
    /// codec's. The pair reached emit only after §2023:14.9.25.3 SR9 passed at bind, so the two component sequences correspond one for one.</para></summary>
    private static EmitStmt VariableLength(EmitContext ctx, TreeEmission tree, Place target, BoundOperand sender, bool senderFirst)
    {
        var b = tree.Builder;
        // §2023:14.9.25.4 GR9's antecedent (both operands are group items, one or both variable-length) is MoveClassifier's one reading, which GroupRoute asked to choose this arm.
        var send = MoveClassifier.VariableLengthGroupSender(sender, target)
            ?? throw new InvalidOperationException("GroupRoute chose GR9's arm for a pair whose sender is not a variable-length group operand");
        if (VarGroupCarrier(tree, send) is not var (carrier, sendShape))
            return EmitText.LoudStmt(b, MoveEmitter.VarShapeReason(send.Item, "the sending operand of a variable-length group MOVE"));
        var receiver = target.Item;
        bool variable = VariableLengthCompatibility.IsVariableLength(receiver);
        if (VariableLengthCompatibility.GroupAtoms(receiver) is not { } receiveShape || !(variable ? receiver.CurrentExtentImageCapable : target.ImageCapable))
            return EmitText.LoudStmt(b, MoveEmitter.VarShapeReason(receiver, "the receiving operand of a variable-length group MOVE"));
        return PlaceIdentification.SenderFirst(b, senderFirst, sender, target, carrier, RuntimeRefs.Types.CobolVarGroup, value =>
        {
            var moved = GroupCompatibility.SameShape(sendShape, receiveShape) ? value
                : b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, value, ctx.Atoms.RefNode(b, sendShape), ctx.Atoms.RefNode(b, receiveShape));
            return variable ? tree.Places.WriteVarGroupImage(target, moved, "the receiving variable-length group", receivingOperand: true)
                : tree.Places.WriteGroupImage(target, AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolVarGroup.get_Fixed, moved), receiver.ImageWidth, justified: false));
        })!;
    }

    /// <summary>The §2023:8.5.1.12 carrier of a group operand that meets a variable-length group, and its atoms; null when the operand cannot be composed (the loud
    /// statement).</summary>
    private static (EmitExpr Carrier, GroupAtom[] Shape)? VarGroupCarrier(TreeEmission tree, Place group)
    {
        if (VariableLengthCompatibility.GroupAtoms(group.Item) is not { } shape) return null;
        if (VariableLengthCompatibility.IsVariableLength(group.Item))
            return group.Item.CurrentExtentImageCapable ? (tree.Places.VarGroupImage(group, "the sending variable-length group"), shape) : null;
        if (!group.ImageCapable) return null;
        var b = tree.Builder;
        return (b.New(RuntimeRefs.CobolVarGroup.New, tree.Places.SendingGroupImage(group, transfer: false),
            b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.VarComponent]), null)), shape);
    }

    /// <summary>Why a group MOVE into <paramref name="receiver"/>, a group with no character image (<see cref="GroupMoveArm.Island"/>), fails loud: the one text both its
    /// statement forms state.</summary>
    internal static string IslandReason(DataItem receiver) => TierCIsland.Reason(receiver, "MOVE to group");

    /// <summary>Why a group MOVE into the elementary <paramref name="receiver"/>, an operand with no character image, fails loud: the one text both its statement forms
    /// state.</summary>
    internal static string ElementaryIslandReason(DataItem receiver) => TierCIsland.Reason(receiver, "group MOVE into");

    /// <summary>An elementary receiver of a group MOVE that is the Tier-C island: an operand with no character image (<see cref="Place.ImageCapable"/>, the operand's
    /// capability), neither a reference-modified slice nor a dynamic-length item, which <see cref="BuildToElementary"/> stores before it asks.</summary>
    internal static bool IsElementaryIsland(Place target) => target switch
    {
        RefModPlace => false,   // BuildToElementary's slice arm, the slice's storage area
        _ => !target.Item.IsDynamicLength && !target.ImageCapable,
    };

    /// <summary>The statement that moves the group <paramref name="sender"/> into the elementary <paramref name="target"/> (§2023:14.9.25.4 GR4). A place with no tree is the
    /// <see cref="PlaceTree.UnbuiltPlaceException"/> its builder throws.</summary>
    public static EmitStmt BuildToElementary(EmitContext ctx, OperandCharacters chars, Place target, BoundOperand sender, bool senderFirst)
    {
        var tree = ctx.RequiredTree("GroupMove");
        var b = tree.Builder;
        var places = tree.Places;
        using var family = b.Family(EmitFamily.Move);
        if (IsElementaryIsland(target)) return EmitText.LoudStmt(b, ElementaryIslandReason(target.Item));
        var image = SenderImage(tree, chars, sender);
        // A reference-modified receiver is §2023:8.4.3.3.4 GR6's elementary item of a run-time length: its storage takes the image through the slice's own store, never a fit
        // to identifier-1's width.
        if (target is RefModPlace slice)
            return PlaceIdentification.SenderFirst(b, senderFirst, sender, slice, image, StringType, value => ReceivingStore.SliceStorageArea(b, places, slice, value))!;
        var item = target.Item;
        // §2023:14.9.25.4 GR8 before the fit: a dynamic-length receiver takes the sending image whole as its new content (§2023:8.5.1.10.4), and an ANY LENGTH receiver is
        // fitted to its carrier's current length (§2023:13.18.2.4 GR1b).
        if (item.IsDynamicLength)
            return PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType, value => ReceivingStore.DynamicContent(b, places, target, value))!;
        if (item.IsAnyLength)
            return PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType, value => ReceivingStore.AnyLengthStorageArea(b, places, target, value))!;
        if (!ReceivingStore.IsStorageArea(target))
            throw new InvalidOperationException($"a group MOVE into '{item.CobolName}', an elementary receiver with no storage area the GR4 move can fill (ReceivingStore.IsStorageArea)");
        return PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType,
            value => ReceivingStore.StorageArea(b, places, target, AlphanumericMove.Fit(b, value, item.ByteWidth, item.Justified), booleanPositions: true))!;
    }

    /// <summary>The local a MOVE, ADD or SUBTRACT CORRESPONDING anchors a group operand in at the start of the statement (§2023:14.7.6 GR6: the group operands' identification is
    /// done once, before the first pair), declared to <see cref="PlaceTree"/> so every pair place rooted at it builds: a group reached by a path, a <c>ref</c> local to its storage;
    /// a REDEFINES view group, a <c>long</c> local of its window's offset.</summary>
    public static EmitStmt Anchor(EmitContext ctx, CorrespondingHoist hoist)
    {
        var tree = ctx.RequiredTree("GroupMove");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        string name = LocalNames.Of(hoist.Local);
        switch (hoist)
        {
            case { RefGroup: MemberPlace or DynTablePlace }:
            {
                var path = hoist.RefGroup is MemberPlace m ? m.Path : ((DynTablePlace)hoist.RefGroup).Path;
                var place = tree.Places.PathPlace(path, AccessDir.Sending);
                var local = b.NewLocal(name, new ByRefType(place.Type, EmitRefKind.Ref));
                tree.Places.Declare(hoist.Local, local);
                return b.LocalDecl(local, b.AddressOf(place));
            }
            case { ViewOffset: { } offset }:
            {
                var local = b.NewLocal(name, new PrimitiveType(Primitive.Int64));
                var value = tree.Places.LongOf(tree.Places.PositionOf(offset));
                tree.Places.Declare(hoist.Local, local);
                return b.LocalDecl(local, value);
            }
            default:
                throw new InvalidOperationException($"CorrespondingHoist '{name}' anchors a {hoist.RefGroup?.GetType().Name ?? "nothing"}: a hoist is a group reached by a path or a view's offset by construction");
        }
    }

    // ── the arms ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The leaf vector of two record structs of one strong type: <c>T = T.WithLeaves(S.AsLeaves())</c> (<see cref="PlaceTree.GroupLeaves"/> and
    /// <see cref="PlaceTree.WriteGroupLeaves"/>); a group in a storage cell is composed member by member.</summary>
    private static EmitStmt Leaves(TreeEmission tree, Place target, BoundOperand sender, bool senderFirst)
    {
        var from = sender is BoundFieldOperand field ? field.Place
            : throw new InvalidOperationException($"the leaves arm of a group MOVE with a {sender.GetType().Name} sender: GroupRoute chooses it only for two group items");
        return PlaceIdentification.SenderFirst(tree.Builder, senderFirst, sender, target, tree.Places.GroupLeaves(from), LeafVector, value => tree.Places.WriteGroupLeaves(target, value))!;
    }

    /// <summary>The memberwise copy of two groups of identical leaf layouts: each pair an elementary store of the sending leaf (C#'s receiver-first order is unobservable:
    /// <c>MoveEmitter.AlignedLeafPairs</c> admits no OCCURS on either ancestor chain, so no leaf carries a subscript).</summary>
    private static EmitStmt AlignedLeaves(TreeEmission tree, IReadOnlyList<(Place Source, Place Target)> pairs)
    {
        var stores = pairs.Select(pair => tree.Places.Write(pair.Target, tree.Places.Read(pair.Source))).ToArray();
        return stores.Length == 1 ? stores[0] : tree.Builder.Block([.. stores]);
    }

    // ── the sending image ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The image a group receiver of <paramref name="width"/> character positions takes (<see cref="BuildGroup"/>'s image arm): a figurative constant's
    /// fill of the whole width, an <c>ALL literal</c> repeated to it (§2023:8.3.3.6.4 GR2), any other sender's image fitted to it by the alphanumeric store.</summary>
    private static EmitExpr GroupImage(TreeEmission tree, OperandCharacters chars, BoundOperand sender, int width)
    {
        var b = tree.Builder;
        return sender switch
        {
            BoundFigurative f => b.New(StringOfFill, b.Constant(CharType, MoveClassifier.FillFor(f, PicCategory.Alphanumeric)), b.Constant(IntType, width)),
            BoundAllLiteral all => b.Constant(StringType, EmitText.RepeatToWidth(all.Literal, width)),
            _ => AlphanumericMove.Fit(b, SenderImage(tree, chars, sender), width, justified: false),
        };
    }

    /// <summary>The sending operand's storage image under GR4 (<see cref="StorageImage.GroupMoveSender(TreeEmission, OperandCharacters, BoundOperand, string)"/>, the one
    /// group-move sender).</summary>
    private static EmitExpr SenderImage(TreeEmission tree, OperandCharacters chars, BoundOperand sender) => StorageImage.GroupMoveSender(tree, chars, sender, "group MOVE into");

    /// <summary><c>StorageImage.Of</c> of a field operand under a one-way transfer (<see cref="PlaceTree.StorageImage"/>): a group's image, or an elementary item's characters in
    /// its own alphabet serialized by its usage; <paramref name="context"/> names the operation in the loud message of an item with no image (the Tier-C island).</summary>
    internal static EmitExpr FieldImage(TreeEmission tree, Place place, string context) => tree.Places.StorageImage(place, transfer: true, context);

    /// <summary>The storage image of an elementary operand an overlapping MOVE lays over another: a REDEFINES view's byte window is its storage as it stands, every other
    /// elementary place <see cref="FieldImage"/>'s image. The four in-place kinds of <see cref="MoveOverlap"/> are elementary moves by construction.</summary>
    internal static EmitExpr StorageImageOf(TreeEmission tree, Place place) =>
        place is RedefViewPlace { Coding: null } ? tree.Places.Read(place)
        : place.Item.IsGroup ? throw new InvalidOperationException($"an overlapping in-place MOVE of the group '{place.Item.CobolName}': MoveOverlap chooses an in-place kind only for elementary operands")
        : FieldImage(tree, place, "overlapping MOVE operand");
}
