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

    /// <summary>The name of <c>public readonly object?[] AsLeaves()</c>: the leaf vector of a strongly-typed group.</summary>
    public const string AsLeavesName = "AsLeaves";

    /// <summary>The name of <c>public readonly T WithLeaves(object?[])</c>: the struct with every field made from a leaf vector.</summary>
    public const string WithLeavesName = "WithLeaves";

    /// <summary>The name of a bit group's <c>public readonly string AsBits()</c>: its value, the m boolean positions of "an elementary data item of usage bit … described
    /// with PICTURE 1(m)" (§2023:13.18.29.4 GR1b).</summary>
    public const string AsBitsName = "AsBits";

    /// <summary>The name of a national group's <c>public readonly string AsNat()</c>: its value, the m national character positions of "an elementary data item of usage
    /// national … described with PICTURE N(m)" (§2023:13.18.29.4 GR2b).</summary>
    public const string AsNatName = "AsNat";

    /// <summary>The name of a bit group's <c>public void FromBits(string)</c>: its subordinates taken from m boolean positions, the store of the group as the elementary item
    /// of §2023:13.18.29.4 GR1b.</summary>
    public const string FromBitsName = "FromBits";

    /// <summary>The name of a national group's <c>public void FromNat(string)</c>: its subordinates taken from m national character positions, the store of the group as the
    /// elementary item of §2023:13.18.29.4 GR2b.</summary>
    public const string FromNatName = "FromNat";

    /// <summary>The name of a variable-length group's <c>public readonly string CurrentImage()</c>, <c>CurrentImage(int __odo)</c> when the group holds an OCCURS DEPENDING
    /// table: its current-extent image, DISPLAY's format of the group (DOC-A.1-57), the table's occurrences cut to the count the operand passes (§2023:13.18.38.4 GR8).</summary>
    public const string CurrentImageName = "CurrentImage";

    /// <summary>The name of a variable-length group's <c>public readonly CobolVarGroup AsVarImage([int __odo, ]bool __agree = false, bool __byReference = false)</c>: its
    /// §2023:8.5.1.12 carrier, the fixed run and each variable-length component, the OCCURS DEPENDING table cut to the count the operand passes (§2023:13.18.38.4 GR8).</summary>
    public const string AsVarImageName = "AsVarImage";

    /// <summary>The name of a variable-length group's <c>public void FromVarImage(CobolVarGroup __v, bool __storage = false[, int __odo = int.MaxValue])</c>: its members
    /// taken from a carrier of its own shape, the OCCURS DEPENDING table to the receiving count (§2023:13.18.38.4 GR8a; the maximum by default, GR8b).</summary>
    public const string FromVarImageName = "FromVarImage";

    private static readonly PrimitiveType Text = new(Primitive.String);
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Void = new(Primitive.Void);
    private static readonly ArrayType Leaves = new(new PrimitiveType(Primitive.Object));

    /// <summary><c>AsImage()</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsImage(ModuleType structType) => new(structType, AsImageName, [], Text, false, 0);

    /// <summary><c>FromImage(string)</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef FromImage(ModuleType structType) => new(structType, FromImageName, [Text], Void, false, 0);

    /// <summary><c>AsLeaves()</c> of the record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsLeaves(ModuleType structType) => new(structType, AsLeavesName, [], Leaves, false, 0);

    /// <summary><c>AsBits()</c> of the bit group's record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsBits(ModuleType structType) => new(structType, AsBitsName, [], Text, false, 0);

    /// <summary><c>AsNat()</c> of the national group's record struct <paramref name="structType"/>.</summary>
    public static MethodRef AsNat(ModuleType structType) => new(structType, AsNatName, [], Text, false, 0);

    /// <summary><c>FromBits(string)</c> of the bit group's record struct <paramref name="structType"/>.</summary>
    public static MethodRef FromBits(ModuleType structType) => new(structType, FromBitsName, [Text], Void, false, 0);

    /// <summary><c>FromNat(string)</c> of the national group's record struct <paramref name="structType"/>.</summary>
    public static MethodRef FromNat(ModuleType structType) => new(structType, FromNatName, [Text], Void, false, 0);

    /// <summary><c>CurrentImage()</c> of the variable-length group's record struct <paramref name="structType"/>, or <c>CurrentImage(int)</c> when <paramref name="odo"/>: the group
    /// holds an OCCURS DEPENDING table whose current count the caller passes (<see cref="GroupImageCodec.OdoParameter"/>).</summary>
    public static MethodRef CurrentImage(ModuleType structType, bool odo) => new(structType, CurrentImageName, odo ? [Int] : [], Text, false, 0);

    /// <summary><c>AsVarImage(bool, bool)</c> of the variable-length group's record struct <paramref name="structType"/>, or <c>AsVarImage(int, bool, bool)</c> when
    /// <paramref name="odo"/>: the group holds an OCCURS DEPENDING table whose current count the caller passes first.</summary>
    public static MethodRef AsVarImage(ModuleType structType, bool odo)
    {
        int first = odo ? 1 : 0;
        return new(structType, AsVarImageName, odo ? [Int, Bool, Bool] : [Bool, Bool], RuntimeRefs.Types.CobolVarGroup, false, 0, MethodRole.Ordinary,
            [new ParameterDefault(first, "__agree", false), new ParameterDefault(first + 1, "__byReference", false)], false);
    }

    /// <summary><c>FromVarImage(CobolVarGroup, bool)</c> of the variable-length group's record struct <paramref name="structType"/>, or
    /// <c>FromVarImage(CobolVarGroup, bool, int)</c> when <paramref name="odo"/>: the group holds an OCCURS DEPENDING table whose receiving count the caller may pass.</summary>
    public static MethodRef FromVarImage(ModuleType structType, bool odo) =>
        new(structType, FromVarImageName, odo ? [RuntimeRefs.Types.CobolVarGroup, Bool, Int] : [RuntimeRefs.Types.CobolVarGroup, Bool], Void, false, 0, MethodRole.Ordinary,
            odo ? [new ParameterDefault(1, "__storage", false), new ParameterDefault(2, "__odo", int.MaxValue)] : [new ParameterDefault(1, "__storage", false)], false);

    /// <summary><c>CurrentExtents()</c> of the variable-length group's record struct <paramref name="structType"/>, or <c>CurrentExtents(int)</c> when <paramref name="odo"/>: the extent
    /// table that travels beside its <c>CurrentImage</c> (docs/CONFORMANCE.md D-FRA (v)).</summary>
    public static MethodRef CurrentExtents(ModuleType structType, bool odo) => new(structType, "CurrentExtents", odo ? [Int] : [], RuntimeRefs.Types.RecordExtents, false, 0);

    /// <summary><c>FromContiguousImage(string, RecordExtents?, bool, int)</c> of the variable-length group's record struct <paramref name="structType"/>: a contiguous record decomposed
    /// into the group (determination D-FRA), answering whether the record stated its own OCCURS DEPENDING count.</summary>
    public static MethodRef FromContiguousImage(ModuleType structType) =>
        new(structType, "FromContiguousImage", [Text, RuntimeRefs.Types.RecordExtents, Bool, Int], Bool, false, 0, MethodRole.Ordinary,
            [new ParameterDefault(1, "__e", null), new ParameterDefault(2, "__fixedForm", false), new ParameterDefault(3, "__odo", int.MaxValue)], false);

    /// <summary>The name of the property through which a variable-length group's record struct hands out its record layout (<c>CobolContiguousLayout</c>,
    /// <see cref="GroupVarMembers"/>).</summary>
    public const string ContiguousLayoutName = "__Contiguous";

    /// <summary>The getter of <c>__Contiguous</c> of the variable-length group's record struct <paramref name="structType"/>: the one layout object of the record type, which
    /// decomposes a record read back and locates a key a variable-length member precedes.</summary>
    public static MethodRef ContiguousLayout(ModuleType structType) =>
        new(structType, "get_" + ContiguousLayoutName, [], RuntimeRefs.Types.CobolContiguousLayout, false, 0, MethodRole.Getter, [], false);

    /// <summary><c>WithLeaves(object?[])</c> of the record struct <paramref name="structType"/>, which returns the struct.</summary>
    public static MethodRef WithLeaves(ModuleType structType) => new(structType, WithLeavesName, [Leaves], structType, false, 0);
}
