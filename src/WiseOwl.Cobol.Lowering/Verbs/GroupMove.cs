// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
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
/// with no hole and no text of its own; it is <c>MoveEmitter.EmitGroupMove</c>'s and <c>EmitGroupToElementaryMove</c>'s text for these operands, as nodes.
/// <para><b>What it converts.</b> Into a group (<see cref="MoveKind.Group"/>) whose place <see cref="PlaceTree"/> builds: the image arm (the receiver's
/// <c>FromImage</c> of a figurative constant's whole-width fill, an <c>ALL literal</c> repeated to the width (§2023:8.3.3.6.4 GR2), or any other sender's image fitted by
/// <c>CobolString.Store</c>); the aligned-leaves arm (each leaf pair an elementary store); the leaves arm of two record structs of one strong type
/// (<c>WithLeaves(AsLeaves())</c>); §2023:14.9.25.4 GR9's move between groups one or both of which is variable-length (<see cref="TryVariableLength"/>). Into an elementary receiver from a group (<see cref="MoveKind.GroupToElementary"/>): a fixed-width alphanumeric, edited, national or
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
    private static readonly MethodRef NationalBytes = RuntimeRefs.NationalImage.Bytes;
    private static readonly MethodRef BitsPack = RuntimeRefs.CobolBits.Pack_String_Int32;
    private static readonly MethodRef BitsPackAll = RuntimeRefs.CobolBits.Pack_String;
    private static readonly MethodRef FormatImageWide = RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile;
    private static readonly MethodRef FormatImageULong = RuntimeRefs.CobolNum.FormatImage_UInt64_RefNumProfile;

    /// <summary>The statement that moves <paramref name="sender"/> into the group <paramref name="target"/> by <paramref name="route"/>'s arm, or false when the move is not
    /// this class or a place has no tree.</summary>
    /// <param name="senderFirst">Whether the move keeps the MOVE statement's own order of identification (<c>EmitReceiver</c>'s decision).</param>
    public static bool TryBuildGroup(EmitContext ctx, Place target, BoundOperand sender, GroupMoveRoute route, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        switch (route.Arm)
        {
            case GroupMoveArm.Leaves:
                return TryLeaves(tree, target, sender, senderFirst, out statement);
            case GroupMoveArm.AlignedLeaves:
                return TryAlignedLeaves(tree, route.Pairs!, out statement);
            case GroupMoveArm.Image:
                if (GroupImage(tree, sender, target.Item.ImageWidth) is not { } image) return false;
                statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType,
                    value => PlaceTree.TryBuild(() => tree.Places.WriteGroupImage(target, value), out var store) ? store : null);
                return statement is not null;
            case GroupMoveArm.Island:
                statement = EmitText.LoudStmt(b, IslandReason(target.Item));
                return true;
            case GroupMoveArm.VariableLength:
                return TryVariableLength(ctx, tree, target, sender, senderFirst, out statement);
            default:
                return false;
        }
    }

    /// <summary>⛔ §2023:14.9.25.4 GR9, <c>MoveEmitter.VariableLengthGroupMove</c>'s text as nodes: the receiver takes <c>FromVarImage</c> of the sender's §2023:8.5.1.12 carrier
    /// seen in the receiver's shape (<c>VarGroupConversion.Reshape</c> when the two shapes differ, <c>PlaceRenderer.VarGroupInShape</c>). A variable-length sender's carrier is its
    /// struct's <c>AsVarImage</c> at its current extent (<see cref="PlaceTree.VarGroupImage"/>), a fixed-length one its sending image with no components
    /// (<c>new CobolVarGroup(image, [])</c>, §2023:8.5.1.12.1: only one operand need be variable-length); a fixed-length receiver takes the moved carrier's fixed run, its whole
    /// record image, through its <c>FromImage</c>. An operand whose shape this implementation cannot compose is the loud statement the text states
    /// (<c>MoveEmitter.VarShapeReason</c>); a group in a storage cell keeps its text (its window, kb/Work PB6878).</summary>
    private static bool TryVariableLength(EmitContext ctx, TreeEmission tree, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        var b = tree.Builder;
        var send = MoveClassifier.VariableLengthGroupSender(sender, target)
            ?? throw new InvalidOperationException("GroupRoute chose GR9's arm for a pair whose sender is not a variable-length group operand");
        if (VarGroupCarrier(tree, send) is not var (carrier, sendShape))
        {
            statement = EmitText.LoudStmt(b, MoveEmitter.VarShapeReason(send.Item, "the sending operand of a variable-length group MOVE"));
            return true;
        }
        if (carrier is null) return false;
        var receiver = target.Item;
        bool variable = VariableLengthCompatibility.IsVariableLength(receiver);
        if (VariableLengthCompatibility.GroupAtoms(receiver) is not { } receiveShape || !(variable ? receiver.CurrentExtentImageCapable : target.ImageCapable))
        {
            statement = EmitText.LoudStmt(b, MoveEmitter.VarShapeReason(receiver, "the receiving operand of a variable-length group MOVE"));
            return true;
        }
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, carrier, RuntimeRefs.Types.CobolVarGroup, value =>
        {
            var moved = GroupCompatibility.SameShape(sendShape, receiveShape) ? value
                : b.Call(RuntimeRefs.VarGroupConversion.Reshape, null, value, ctx.Atoms.RefNode(b, sendShape), ctx.Atoms.RefNode(b, receiveShape));
            return PlaceTree.TryBuild(() => variable ? tree.Places.WriteVarGroupImage(target, moved)
                : tree.Places.WriteGroupImage(target, AlphanumericMove.Fit(b, b.Call(RuntimeRefs.CobolVarGroup.get_Fixed, moved), receiver.ImageWidth, justified: false)),
                out var store) ? store : null;
        });
        return statement is not null;
    }

    /// <summary><c>PlaceRenderer.VarGroupOperand</c> as nodes: the §2023:8.5.1.12 carrier of a group operand that meets a variable-length group, and its atoms. Null when the
    /// operand cannot be composed (the loud statement); a null carrier with its shape when it composes but not as nodes (a storage cell's window).</summary>
    private static (EmitExpr? Carrier, GroupAtom[] Shape)? VarGroupCarrier(TreeEmission tree, Place group)
    {
        if (VariableLengthCompatibility.GroupAtoms(group.Item) is not { } shape) return null;
        if (VariableLengthCompatibility.IsVariableLength(group.Item))
            return group.Item.CurrentExtentImageCapable ? (PlaceTree.TryBuild(() => tree.Places.VarGroupImage(group), out var carrier) ? carrier : null, shape) : null;
        if (!group.ImageCapable) return null;
        var b = tree.Builder;
        return (PlaceTree.TryBuild(() => tree.Places.SendingGroupImage(group, transfer: false), out var image)
            ? b.New(RuntimeRefs.CobolVarGroup.New, image, b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.VarComponent]), null))
            : null, shape);
    }

    /// <summary>Why a group MOVE into <paramref name="receiver"/>, a group with no character image (<see cref="GroupMoveArm.Island"/>), fails loud: the one text both its
    /// statement forms state.</summary>
    internal static string IslandReason(DataItem receiver) => TierCIsland.Reason(receiver, "MOVE to group");

    /// <summary>Why a group MOVE into the elementary <paramref name="receiver"/>, an operand with no character image, fails loud: the one text both its statement forms
    /// state.</summary>
    internal static string ElementaryIslandReason(DataItem receiver) => TierCIsland.Reason(receiver, "group MOVE into");

    /// <summary>An elementary receiver of a group MOVE that is the Tier-C island: an operand with no character image (<see cref="Place.ImageCapable"/>, the operand's
    /// capability), neither a reference-modified slice nor a dynamic-length item, which <c>MoveEmitter.EmitGroupToElementaryMove</c> stores before it asks.</summary>
    internal static bool IsElementaryIsland(Place target) => target switch
    {
        RefModPlace => false,   // EmitGroupToElementaryMove's first arm, the slice's storage area
        _ => !target.Item.IsDynamicLength && !target.ImageCapable,
    };

    /// <summary>The statement that moves the group <paramref name="sender"/> into the elementary <paramref name="target"/> (§2023:14.9.25.4 GR4), or false when the move is
    /// not this class or a place has no tree.</summary>
    public static bool TryBuildToElementary(EmitContext ctx, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (IsElementaryIsland(target))
        {
            statement = EmitText.LoudStmt(b, ElementaryIslandReason(target.Item));
            return true;
        }
        // A reference-modified receiver is §2023:8.4.3.3.4 GR6's elementary item of a run-time length: its storage takes the image through the slice's own store, never a fit
        // to identifier-1's width (MoveEmitter.EmitGroupToElementaryMove's first arm).
        if (target is RefModPlace slice)
        {
            if (SenderImage(tree, sender) is not { } sliced) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, slice, sliced, StringType, value => ReceivingStore.SliceStorageArea(b, tree.Places, slice, value));
            return statement is not null;
        }
        var item = target.Item;
        // §2023:14.9.25.4 GR8 before the fit: a dynamic-length receiver takes the sending image whole as its new content (§2023:8.5.1.10.4), and an ANY LENGTH receiver is
        // fitted to its carrier's current length (§2023:13.18.2.4 GR1b), MoveEmitter.EmitGroupToElementaryMove's two arms of a run-time width.
        if (item.IsDynamicLength || item.IsAnyLength)
        {
            if (SenderImage(tree, sender) is not { } whole) return false;
            statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, whole, StringType, value => item.IsDynamicLength
                ? ReceivingStore.DynamicContent(b, tree.Places, target, value)
                : ReceivingStore.AnyLengthStorageArea(b, tree.Places, target, value));
            return statement is not null;
        }
        if (!ReceivingStore.IsStorageArea(target)) return false;
        if (SenderImage(tree, sender) is not { } image) return false;
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType,
            value => ReceivingStore.StorageArea(b, tree.Places, target, AlphanumericMove.Fit(b, value, item.ByteWidth, item.Justified), booleanPositions: true));
        return statement is not null;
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

    /// <summary>The leaf vector of two record structs of one strong type: <c>T = T.WithLeaves(S.AsLeaves())</c> (<c>PlaceRenderer.WriteGroupLeaves</c> of
    /// <c>PlaceRenderer.GroupLeaves</c>, <see cref="PlaceTree.GroupLeaves"/> and <see cref="PlaceTree.WriteGroupLeaves"/>). A group in a storage cell is composed member by
    /// member, which stays text.</summary>
    private static bool TryLeaves(TreeEmission tree, Place target, BoundOperand sender, bool senderFirst, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (sender is not BoundFieldOperand { Place: var from } || !PlaceTree.TryBuild(() => tree.Places.GroupLeaves(from), out var leaves)) return false;
        statement = PlaceIdentification.SenderFirst(tree.Builder, senderFirst, sender, target, leaves, LeafVector,
            value => PlaceTree.TryBuild(() => tree.Places.WriteGroupLeaves(target, value), out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>The memberwise copy of two groups of identical leaf layouts: each pair an elementary store of the sending leaf (C#'s receiver-first order is unobservable,
    /// as <c>MoveEmitter.EmitGroupMove</c> states). All the pairs build, or none does.</summary>
    private static bool TryAlignedLeaves(TreeEmission tree, IReadOnlyList<(Place Source, Place Target)> pairs, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        var stores = new List<EmitStmt>(pairs.Count);
        foreach (var (source, target) in pairs)
        {
            if (!tree.Places.TryRead(source, out var value) || !tree.Places.TryWrite(target, value, out var store)) return false;
            stores.Add(store);
        }
        statement = stores.Count == 1 ? stores[0] : tree.Builder.Block([.. stores]);
        return true;
    }

    // ── the sending image ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The image a group receiver of <paramref name="width"/> character positions takes (<c>MoveEmitter.EmitGroupMove</c>'s image): a figurative constant's
    /// fill of the whole width, an <c>ALL literal</c> repeated to it (§2023:8.3.3.6.4 GR2), any other sender's image fitted to it by the alphanumeric store.</summary>
    private static EmitExpr? GroupImage(TreeEmission tree, BoundOperand sender, int width)
    {
        var b = tree.Builder;
        return sender switch
        {
            BoundFigurative f => b.New(StringOfFill, b.Constant(CharType, MoveClassifier.FillFor(f, PicCategory.Alphanumeric)), b.Constant(IntType, width)),
            BoundAllLiteral all => b.Constant(StringType, EmitText.RepeatToWidth(all.Literal, width)),
            _ => SenderImage(tree, sender) is { } image ? AlphanumericMove.Fit(b, image, width, justified: false) : null,
        };
    }

    /// <summary><c>StorageImage.GroupMoveSender</c> as nodes: the sending operand's storage image under GR4, or null for a sender whose image is still text (a reference-modified,
    /// view or alias operand and a variable-length group in a storage cell, kb/Work PB6878; a numeric function value and every other computed sender, the arithmetic families).</summary>
    private static EmitExpr? SenderImage(TreeEmission tree, BoundOperand sender)
    {
        var b = tree.Builder;
        switch (sender)
        {
            case BoundFieldOperand { Place: var place }:
                return FieldImage(tree, place);
            case BoundNumericLiteral literal:
                return b.Constant(StringType, RuntimeApi.NumGroupDigitsOf(literal.Text));
            case BoundStringLiteral s when !StorageImage.RepresentationDiffersFromText(sender):
                return b.Constant(StringType, s.Value);
            case BoundStringLiteral { Category: PicCategory.National } s:
                // a national literal's representation is its UTF-16BE pairs (StorageImage.RepresentationOfText; §2023:8.3.3.5.4 GR3a "usage NATIONAL")
                return b.Call(NationalBytes, null, b.Constant(StringType, s.Value));
            default:
                return null;
        }
    }

    /// <summary><c>StorageImage.Of</c> of a field operand (a one-way transfer) as nodes, for the places this class builds: a group's image, or an elementary item's
    /// characters in its own alphabet (<c>StorageImage.ElementaryCharacterImage</c>, arm for arm) serialized by its usage, a national item's as UTF-16BE pairs
    /// (<c>NationalImage.Bytes</c>, D-N1).</summary>
    internal static EmitExpr? FieldImage(TreeEmission tree, Place place)
    {
        var item = place.Item;
        // A reference-modified slice is §2023:8.4.3.3.4 GR6's elementary item over identifier-1's positions, of a run-time length: its storage is the slice's characters,
        // serialized by identifier-1's usage (StorageImage.Of's slice arm): two bytes a position for a national usage, every position it holds packed for usage bit.
        if (place is RefModPlace slice)
        {
            if (Read(tree, slice) is not { } read) return null;
            var b0 = tree.Builder;
            return slice.Inner.Item.OperandPic switch
            {
                { BytesPerPosition: > 1 } => b0.Call(NationalBytes, null, read),
                { Category: PicCategory.Boolean, Usage: Usage.Bit } => b0.Call(BitsPackAll, null, read),
                _ => read,
            };
        }
        if (item.IsGroup)
        {
            // StorageImage.Of reads a variable-length group's current extent (PlaceRenderer.VarGroupOperandImage); every other group is its one-way sending image
            // (an occurs-depending group's current extent, §2023:13.18.38.4 GR8)
            return PlaceTree.TryBuild(() => PlaceFacts.IsVarGroupOperand(place) ? tree.Places.CurrentImage(place, transfer: true) : tree.Places.SendingGroupImage(place, transfer: true),
                out var image) ? image : null;
        }
        var b = tree.Builder;
        EmitExpr? characters = item.Pic switch
        {
            { Category: PicCategory.National } => Read(tree, place),
            // a run-time-length bit carrier packs every position it holds (CobolBits.Pack of one argument): a dynamic-length bit item, which has no legal source (§2023:13.18.19.3 SR1, COBOL1561)
            { Category: PicCategory.Boolean, Usage: Usage.Bit } when item.IsDynamicLength => null,
            // §2023:8.5.1.6.3: a usage-bit item is its positions packed eight to a byte (an elementary operand is a run of one)
            { Category: PicCategory.Boolean, Usage: Usage.Bit } pic => Read(tree, place) is { } bits ? b.Call(BitsPack, null, bits, b.Constant(IntType, pic.Length)) : null,
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.Boolean } => Read(tree, place),
            // a numeric item stored as its image: its string already holds the storage bytes, whatever their byte form (its access path states the image, kb/Work PB6890)
            { Category: PicCategory.Numeric } when item.StoreAsImage => Read(tree, place),
            { HasImageByteForm: true } => NativeImage(tree, place),
            _ => null,   // a pointer or object item has no image (the Tier-C island)
        };
        return characters is not null && item.Pic is { Usage: Usage.National } ? b.Call(NationalBytes, null, characters) : characters;
    }

    /// <summary>The storage image of an elementary operand an overlapping MOVE lays over another (<c>MoveEmitter.StorageImageOf</c> as nodes): a REDEFINES view's byte window is
    /// its storage as it stands, every other elementary place <see cref="FieldImage"/>'s image. Null for a group and for a place with no tree.</summary>
    internal static EmitExpr? StorageImageOf(TreeEmission tree, Place place) =>
        place is RedefViewPlace { Coding: null } ? Read(tree, place) : place.Item.IsGroup ? null : FieldImage(tree, place);

    private static EmitExpr? Read(TreeEmission tree, Place place) => tree.Places.TryRead(place, out var value) ? value : null;

    /// <summary>The bytes a native numeric item occupies, <c>NumericRenderer.ImageOfCarrier</c> as nodes: a fixed-point item's <c>CobolNum.FormatImage</c> through its own
    /// profile, a <c>long</c> carrier widened to the <c>Int128</c> overload C# binds (B2: an argument is no typed target), an <c>Int128</c>, <c>ulong</c> or <c>UInt128</c>
    /// carrier its own; a floating-point item's IEEE interchange bytes (§2023:13.18.60.4 GR15; kb/Work PB6886), <c>CobolNum.FormatImageFloat</c> of a binary64 carrier or
    /// <c>FormatImageSingle</c> of a binary32 one, under the explicit identity cast the text writes (<c>(float)(…)</c>, which C# keeps as a precision narrowing).</summary>
    private static EmitExpr? NativeImage(TreeEmission tree, Place place)
    {
        var b = tree.Builder;
        if (!tree.Places.TryRead(place, out var value) || !tree.Places.TryProfile(place.Item, out var profile)) return null;
        return value.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => b.Call(FormatImageWide, null,
                b.Convert(value, Wide, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int64), profile),
            PrimitiveType { Kind: Primitive.Int128 } => b.Call(FormatImageWide, null, value, profile),
            PrimitiveType { Kind: Primitive.UInt64 } => b.Call(FormatImageULong, null, value, profile),
            PrimitiveType { Kind: Primitive.UInt128 } => b.Call(RuntimeRefs.CobolNum.FormatImage_UInt128_RefNumProfile, null, value, profile),
            PrimitiveType { Kind: Primitive.Double } => b.Call(RuntimeRefs.CobolNum.FormatImageFloat, null, value, profile),
            PrimitiveType { Kind: Primitive.Single } carrier => b.Call(RuntimeRefs.CobolNum.FormatImageSingle, null, b.Convert(value, carrier, ConversionKind.Identity), profile),
            _ => null,
        };
    }
}
