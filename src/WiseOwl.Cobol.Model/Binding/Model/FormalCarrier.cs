// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// The carrier of a carrier-resident formal parameter, as a fact (<see cref="DataItem.ResidentCarrier"/>). ISO §2023:14.2.3 GR8: "the activated runtime element operates as if the formal parameter occupies the same
/// storage area as the argument", so such a formal has no storage of its own and every access reaches the argument through
/// a <c>ManagedPointer&lt;T&gt;</c> carrier. Where that carrier lives is the one thing the two arms differ in: a PROGRAM's
/// carrier is a member of its class, which a GLOBAL bridge and the activation entry also name; a METHOD's is a local of
/// the method (a local is referenced by its identity, never its name). Each arm makes its
/// own access-path root (<see cref="Root"/>), so <c>PlaceBuilder.AddRoot</c> asks the carrier and never the arm.
/// </summary>
public closed record FormalCarrier
{
    private FormalCarrier() { }

    /// <summary>The root of every access path through the carrier, carrying the formal's *-ARG-OMITTED
    /// <paramref name="guard"/>; the next step is the storage the carrier designates,
    /// <see cref="CarrierValueSegment"/>. The root's type is the carrier's own, a <see cref="StorageType.CarrierPointer"/>.</summary>
    public abstract RootSegment Root(OmittedFormalGuard? guard, DataItem item);

    /// <summary>The one name of a formal's carrier and AREA pointer: Uid-keyed, never positional, for the program arm's carrier member (<c>LinkageFormal.CarrierField</c>) and the method arm's area pointer
    /// (<c>OoFormal.AreaPointerClrName</c>) alike.</summary>
    public static string AreaPointerName(DataItem item) => $"__lnk{item.Uid}";

    /// <summary>The one AREA-FORMAL rule (ISO §2023:14.2.3 GR8): a formal that is not carrier-resident
    /// is an AREA formal when its class was claimed onto a cell for this formal (<see cref="RedefinesClass.AreaFormal"/>, set by
    /// <c>PtrBindBasedAndAddressablesPass</c>), so the binder and the emitter cannot disagree about which formals are areas, in
    /// either arm.</summary>
    public static bool IsAreaFormal(DataItem item, bool carrierResident) =>
        !carrierResident && ReferenceEquals(item.Class?.AreaFormal, item);

    /// <summary>The PROGRAM arm: the program class's carrier member, <paramref name="MemberClrName"/>
    /// (<c>LinkageFormal.CarrierField</c>, set by <c>LinkageBinder.CallBindLinkage</c>).</summary>
    public sealed record Member(string MemberClrName) : FormalCarrier
    {
        /// <inheritdoc/>
        public override RootSegment Root(OmittedFormalGuard? guard, DataItem item) => RootFieldSegment.CarrierPointerTo(this, item, guard);
    }

    /// <summary>The METHOD arm: the method's carrier local, <paramref name="Carrier"/> (<c>OoFormal.Carrier</c>, a
    /// <see cref="StatementLocalRole.MethodFormalCarrier"/> local set by <c>OoDataBinder.BindMethodData</c>).</summary>
    public sealed record Local(MethodLocal Carrier) : FormalCarrier
    {
        /// <inheritdoc/>
        public override RootSegment Root(OmittedFormalGuard? guard, DataItem item) => LocalRootSegment.CarrierPointerTo(Carrier, item, guard);
    }

    /// <summary>The temporary of a function's result, no formal parameter: the runtime's <c>FunctionResult</c>, reached through its carrier as a formal's storage is. It is the
    /// storage of a numeric temporary whose function is not one this compilation group compiles, so what the function holds its returning item as is not known here
    /// (<see cref="ActivationCrossing.HoldsAnyCharacters"/>). The carrier stands where the temporary's own field or local would, under its name.</summary>
    public sealed record Result : FormalCarrier
    {
        /// <inheritdoc/>
        public override RootSegment Root(OmittedFormalGuard? guard, DataItem item) => InPlaceOfStorage(guard, item);
    }

    /// <summary>A RETURNING item described with ANY LENGTH, no formal parameter: the activation owns it, and its length is known only when the activation begins
    /// (ISO §2023:13.18.2.4 GR1 b)), so its record is made then and reached through its carrier. The carrier stands where the item's own field or local would, under its name.</summary>
    public sealed record Own : FormalCarrier
    {
        /// <inheritdoc/>
        public override RootSegment Root(OmittedFormalGuard? guard, DataItem item) => InPlaceOfStorage(guard, item);
    }

    /// <summary>The root of a carrier that stands where <paramref name="item"/>'s own field or local would.</summary>
    private static RootSegment InPlaceOfStorage(OmittedFormalGuard? guard, DataItem item) =>
        item.ActivationLocal is { } local ? LocalRootSegment.CarrierPointerTo(local, item, guard) : RootFieldSegment.CarrierPointerTo(new Member(item.ClrName), item, guard);
}
