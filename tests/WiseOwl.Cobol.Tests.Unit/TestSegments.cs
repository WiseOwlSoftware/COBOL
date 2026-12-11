// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE ONLY CALLER OF AN ACCESS SEGMENT'S PRIVATE, TYPE-TAKING CONSTRUCTOR (kb/Work PB6869). A producer builds a segment from the data item it stands for, so the type can never be chosen
/// wrongly (<c>AccessPath.cs</c>); a unit test that has no data item for the storage it wants (a bare field of a given type) builds the step here, its type a fixed source, through the private constructor, by
/// <see cref="UnsafeAccessorAttribute"/>. No source file of the compiler can do this, and <c>PlaceTreeTests</c> holds the constructors private.
/// </summary>
internal static class TestSegments
{
    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern RootFieldSegment NewRootField(string memberClrName, AccessSegment.TypeSource type, OmittedFormalGuard? guard);

    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern LocalRootSegment NewLocalRoot(MethodLocal local, AccessSegment.TypeSource type, OmittedFormalGuard? guard);

    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern MemberSegment NewMember(string memberClrName, AccessSegment.TypeSource type);

    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern FixedTableSegment NewFixedTable(Position oneBasedIndex, AccessSegment.TypeSource type, OdoReferenceCheck? odo);

    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern DynTableSegment NewDynTable(Position oneBasedIndex, AccessSegment.TypeSource type);

    [UnsafeAccessor(UnsafeAccessorKind.Constructor)]
    private static extern CarrierValueSegment NewCarrierValue(AccessSegment.TypeSource type);

    public static CarrierValueSegment CarrierValue(StorageType type) => NewCarrierValue(new AccessSegment.TypeSource.Fixed(type));

    public static RootFieldSegment RootField(string memberClrName, StorageType type, OmittedFormalGuard? guard = null) => NewRootField(memberClrName, new AccessSegment.TypeSource.Fixed(type), guard);

    public static LocalRootSegment LocalRoot(MethodLocal local, StorageType type, OmittedFormalGuard? guard = null) => NewLocalRoot(local, new AccessSegment.TypeSource.Fixed(type), guard);

    public static MemberSegment Member(string memberClrName, StorageType type) => NewMember(memberClrName, new AccessSegment.TypeSource.Fixed(type));

    public static FixedTableSegment FixedTable(Position oneBasedIndex, StorageType type, OdoReferenceCheck? odo = null) => NewFixedTable(oneBasedIndex, new AccessSegment.TypeSource.Fixed(type), odo);

    public static DynTableSegment DynTable(Position oneBasedIndex, StorageType type) => NewDynTable(oneBasedIndex, new AccessSegment.TypeSource.Fixed(type));
}
