// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE TYPED IDENTITY OF THE MEMBERS A GENERATED RECORD STRUCT DECLARES FOR A WHOLE-GROUP TRANSFER (kb/Work PB6873; DESIGN-emit-tree.md section 4). A record struct is
/// still declared as text (<see cref="GroupImageCodec.EmitImageMethods"/>, <c>BitImageCodec.EmitBitGroupFaces</c>, <c>RecordStructEmitter.EmitLeafMethods</c>), so the module
/// holds no <c>TypeDecl</c> of it yet; a converted family names these members through <c>PlaceTree</c>'s group channel, which reads them here, and the declarations spell their names from the same constants, so the
/// name a node calls and the name the text declares are one. <c>GroupMoveTests.TheRecordStructDeclaresTheMembersTheTreeNames</c> holds the declared signatures to
/// these references.
/// </summary>
internal static class RecordStructMembers
{
    /// <summary>The name of <c>public readonly string AsImage()</c>: the group's storage image (§2023:14.9.25.4 GR4's sending area).</summary>
    public const string AsImageName = "AsImage";

    /// <summary>The name of <c>public void FromImage(string)</c>: the group's storage taken from an image (§2023:14.9.25.4 GR4's receiving area).</summary>
    public const string FromImageName = "FromImage";

    /// <summary>The name of <c>public readonly object?[] AsLeaves()</c>: the leaf vector of a strongly-typed group (kb/Work PB1116).</summary>
    public const string AsLeavesName = "AsLeaves";

    /// <summary>The name of <c>public readonly T WithLeaves(object?[])</c>: the struct with every field made from a leaf vector (kb/Work PB1116, PB3139).</summary>
    public const string WithLeavesName = "WithLeaves";

    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Void = new(Primitive.Void);
    private static readonly ArrayType Leaves = new(new PrimitiveType(Primitive.Object));

    /// <summary><c>AsImage()</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsImage(ModuleType structType) => new(structType, AsImageName, [], Text, false, 0);

    /// <summary><c>FromImage(string)</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef FromImage(ModuleType structType) => new(structType, FromImageName, [Text], Void, false, 0);

    /// <summary><c>AsLeaves()</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsLeaves(ModuleType structType) => new(structType, AsLeavesName, [], Leaves, false, 0);

    /// <summary><c>WithLeaves(object?[])</c> of the record struct <paramref name="structType"/>, which returns the struct.</summary>
    public static MethodRef WithLeaves(ModuleType structType) => new(structType, WithLeavesName, [Leaves], structType, false, 0);
}
