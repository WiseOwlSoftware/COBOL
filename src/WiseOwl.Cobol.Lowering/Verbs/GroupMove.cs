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
/// (<c>WithLeaves(AsLeaves())</c>). Into an elementary receiver from a group (<see cref="MoveKind.GroupToElementary"/>): a fixed-width alphanumeric, edited, national or
/// boolean receiver, whose storage area takes the image fitted to its width, right-justified for a JUSTIFIED receiver (§2023:13.18.32.4 GR2), and whose characters are
/// decoded from that area by its usage (a national item's UTF-16BE pairs, a usage-bit item's packed bits; a boolean item's characters made boolean positions, D-B5). A
/// sending image is a group's <c>AsImage()</c>, an alphanumeric, edited or boolean item's characters, a usage-bit item's packed bits, a national item's UTF-16BE pairs
/// (D-N1), a native fixed-point item's <c>CobolNum.FormatImage</c> bytes, a numeric literal's digits (<c>CobolNum.GroupDigits</c>, docs/CONFORMANCE.md D-B4), an
/// alphanumeric literal's characters or a national literal's pairs.</para>
/// <para><b>Order.</b> §2023:14.9.25.4 GR1: when both operands identify at run time the sending value is evaluated into a local first, through the one node form of that
/// rule every converted family asks (<c>PlaceIdentification.SenderFirst</c>).</para>
/// <para><b>MOVE CORRESPONDING.</b> Each pair is an elementary MOVE (§2023:14.9.25.4 GR11), so it is <see cref="AlphanumericMove"/>'s, <see cref="NumericMove"/>'s or this
/// class's store as the pair's kind decides; what CORRESPONDING adds is the identification of each group operand once at the start of the statement (§2023:14.7.6 GR6), a
/// <c>ref</c> local over the group (<see cref="TryAnchor"/>), declared to <see cref="PlaceTree"/> so the pairs' places, which are rooted at it, build.</para>
/// <para>Every other shape keeps <see cref="MoveEmitter"/>'s and <see cref="CorrespondingEmitter"/>'s text, and kb/Work PB6873 states why for each and names the note that
/// owns it (kb/Work PB6894 for most): a refusal is the unconverted path and never another meaning.</para>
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
    private static readonly MethodRef NationalReadWindow = RuntimeRefs.NationalImage.ReadWindow;
    private static readonly MethodRef BitsPack = RuntimeRefs.CobolBits.Pack_String_Int32;
    private static readonly MethodRef BitsUnpack = RuntimeRefs.CobolBits.Unpack;
    private static readonly MethodRef BoolFromCharacters = RuntimeRefs.CobolBool.FromCharacters;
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
            default:
                return false;   // GR9's variable-length composer keeps its text (kb/Work PB6894)
        }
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
        if (!IsCharacterReceiver(target)) return false;
        if (SenderImage(tree, sender) is not { } image) return false;
        var item = target.Item;
        statement = PlaceIdentification.SenderFirst(b, senderFirst, sender, target, image, StringType,
            value => tree.Places.TryWrite(target, Characters(b, item, AlphanumericMove.Fit(b, value, item.ByteWidth, item.Justified)), out var store) ? store : null);
        return statement is not null;
    }

    /// <summary>The <c>ref</c> local a MOVE, ADD or SUBTRACT CORRESPONDING anchors a member-path group operand in at the start of the statement (§2023:14.7.6 GR6: the group
    /// operands' identification is done once, before the first pair), declared to <see cref="PlaceTree"/> so every pair place rooted at it builds; false for a hoist this
    /// class does not build (a view group's window offset, a place with no tree), which keeps its text and whose pairs keep theirs.</summary>
    public static bool TryAnchor(EmitContext ctx, CorrespondingHoist hoist, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree || hoist.RefGroup is not MemberPlace { Path: var path }) return false;
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Move);
        if (!PlaceTree.TryBuild(() => tree.Places.PathPlace(path, AccessDir.Sending), out var place)) return false;
        var local = b.NewLocal(LocalNames.Of(hoist.Local), new ByRefType(place.Type, EmitRefKind.Ref));
        tree.Places.Declare(hoist.Local, local);
        statement = b.LocalDecl(local, b.AddressOf(place));
        return true;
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
    /// view or alias operand, a variable-length group in a storage cell, a floating-point item, a numeric function value and every other computed sender: kb/Work PB6894).</summary>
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
    private static EmitExpr? FieldImage(TreeEmission tree, Place place)
    {
        var item = place.Item;
        if (item.IsGroup)
        {
            // StorageImage.Of reads a variable-length group's current extent (PlaceRenderer.VarGroupOperandImage); every other group is its one-way sending image
            // (an occurs-depending group's current extent, §2023:13.18.38.4 GR8)
            return PlaceTree.TryBuild(() => PlaceRenderer.IsVarGroupOperand(place) ? tree.Places.CurrentImage(place) : tree.Places.SendingGroupImage(place, transfer: true),
                out var image) ? image : null;
        }
        if (item.StoreAsImage) return null;   // its access path states the numeric carrier, not the image the field holds (kb/Work PB6890)
        var b = tree.Builder;
        EmitExpr? characters = item.Pic switch
        {
            { Category: PicCategory.National } => Read(tree, place),
            // a run-time-length bit carrier packs every position it holds (CobolBits.Pack of one argument): a dynamic-length item, which this class does not move (kb/Work PB6894)
            { Category: PicCategory.Boolean, Usage: Usage.Bit } when item.IsDynamicLength => null,
            // §2023:8.5.1.6.3: a usage-bit item is its positions packed eight to a byte (an elementary operand is a run of one)
            { Category: PicCategory.Boolean, Usage: Usage.Bit } pic => Read(tree, place) is { } bits ? b.Call(BitsPack, null, bits, b.Constant(IntType, pic.Length)) : null,
            { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.Boolean } => Read(tree, place),
            { HasImageByteForm: true, IsFloat: false } => NativeImage(tree, place),
            _ => null,   // a floating-point item's IEEE lane (kb/Work PB6886); a pointer or object item has no image (the Tier-C island)
        };
        return characters is not null && item.Pic is { Usage: Usage.National } ? b.Call(NationalBytes, null, characters) : characters;
    }

    private static EmitExpr? Read(TreeEmission tree, Place place) => tree.Places.TryRead(place, out var value) ? value : null;

    /// <summary>The bytes a native fixed-point item occupies (<c>CobolNum.FormatImage</c> through its own profile): a <c>long</c> carrier widened to the
    /// <c>Int128</c> overload C# binds (B2: an argument is no typed target), an <c>Int128</c> or <c>ulong</c> carrier its own.</summary>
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
            _ => null,
        };
    }

    // ── places and stores ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>An elementary receiver of fixed width whose characters are decoded from its storage area with no numeric carrier (<c>ReceivingStore.StorageArea</c>'s
    /// string-backed arms): alphanumeric, alphanumeric-edited, numeric-edited, national or boolean, of usage display, national or bit. Not dynamic-length or ANY LENGTH
    /// (§2023:8.5.1.10.4's whole content and the carrier's run-time width: kb/Work PB6894), not numeric (a native carrier takes <c>NumericRenderer.CarrierOfImage</c>'s decode,
    /// kb/Work PB6894; an item stored as its image has an access path that states the numeric carrier, kb/Work PB6890).</summary>
    private static bool IsCharacterReceiver(Place target) =>
        target.ImageCapable
        && target.Item is { IsGroup: false, IsDynamicLength: false, IsAnyLength: false, StoreAsImage: false } item
        && item.OperandPic is { Category: PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National or PicCategory.Boolean };

    /// <summary><c>ReceivingStore.StorageCharacters</c> as nodes: the characters a receiver of <paramref name="item"/>'s usage holds once its storage holds
    /// <paramref name="area"/> (§2023:14.9.25.4 GR4: the area takes the bytes unconverted, the item's representation is decoded from them): a national item's UTF-16BE
    /// pairs through <c>NationalImage.ReadWindow</c> (D-N1), a usage-bit item's packed bits through <c>CobolBits.Unpack</c>, any other the bytes as they are; and a boolean
    /// item that is not usage bit converts those characters to boolean positions (<c>CobolBool.FromCharacters</c>, determination D-B5).</summary>
    private static EmitExpr Characters(EmitBuilder b, DataItem item, EmitExpr area)
    {
        var positions = b.Constant(IntType, ReceivingStore.StoragePositions(item));
        var decoded = item.OperandPic switch
        {
            { Usage: Usage.National } => b.Call(NationalReadWindow, null, area, b.Constant(IntType, 0), positions),
            { Usage: Usage.Bit } => b.Call(BitsUnpack, null, area, positions),
            _ => area,
        };
        return item.OperandPic is { Category: PicCategory.Boolean, Usage: not Usage.Bit } ? b.Call(BoolFromCharacters, null, decoded) : decoded;
    }
}
