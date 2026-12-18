// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The places and positions the data-address operands are built from (§2023:8.4.3.11, the pointer statements of §2023:14.9.39 Format 7, §2023:14.9.3 and §2023:14.9.15):
/// a BASED item's implicit data-address pointer as a place a store assigns, the checked zero-based offset of a reference modifier's leftmost position, and an
/// occurs-depending group's current extent in the positions a reference modifier counts. <c>PtrEmitter</c> is their caller.
/// </summary>
internal sealed partial class PlaceTree
{
    /// <summary>A BASED item's data-address pointer (§2023:8.6.5), the <c>ManagedPointer</c> field of the program class its binder named, as the place an ALLOCATE or a SET … ADDRESS OF
    /// assigns (§2023:14.9.3.4 GR3, §2023:14.9.39.4 GR13). The pointer of a containing program's GLOBAL BASED item or GLOBAL area formal is the contained class's bridge over the
    /// container's field (§2023:13.18.27.4 GR2: the storage stays the containing program's), read as <see cref="Member"/> reads every bridge. A field neither the unit declares nor a
    /// bridge aliases is refused (<see cref="UnbuiltPlaceException"/>).</summary>
    public EmitPlace PointerFieldPlace(string field)
    {
        if (_referenceBridges.Contains(field)) return Bridge(field, RuntimeRefs.Types.ManagedPointer, isStatic: false);
        bool isStatic = _pointerFields.TryGetValue(field, out bool declaredStatic) ? declaredStatic
            : throw Unbuilt($"the data-address pointer {field}, which no BASED item of the unit's class declares");
        return _b.FieldAt(isStatic ? null : _b.Load(_b.ThisAt(_self)), new FieldRef(_self, field, RuntimeRefs.Types.ManagedPointer, isStatic));
    }

    /// <summary>Whether the BASED item whose data-address pointer is <paramref name="field"/> is not associated with actual data (§2023:8.6.5): <c>(p is null || p.IsNull)</c>,
    /// tested before anything under the entry is dereferenced, as FUNCTION LENGTH's and BYTE-LENGTH's maximum arm asks (§2023:15.50.4 RV4a, §2023:15.14.4 RV2a).</summary>
    public EmitExpr PointerIsNull(string field) =>
        _b.Logical(LogicalOp.OrElse, _b.IsNull(_b.Load(PointerFieldPlace(field))), _b.Call(RuntimeRefs.ManagedPointer.get_IsNull, _b.Load(PointerFieldPlace(field))));

    /// <summary>A carrier-resident program formal's kept argument area (§2023:14.2.3 GR8), the <c>CellPointer</c> field <paramref name="field"/> of the program class that a forward of
    /// the formal passes on (<c>ActivatedFormalEmitter</c> keeps it), or a contained program's GLOBAL bridge over the container's field (§2023:13.18.27.4 GR2), read as
    /// <see cref="Member"/> reads every bridge.</summary>
    public EmitPlace ArgumentAreaPlace(string field) => Member(field, RuntimeRefs.Types.CellPointer);

    /// <summary>A program formal's <c>ManagedPointer&lt;T&gt;</c> carrier field <paramref name="field"/>, of <paramref name="type"/> (<c>ActivatedFormalEmitter.FormalCarrierTreeType</c>), or
    /// a contained program's GLOBAL bridge over the container's field (§2023:13.18.27.4 GR2), read as <see cref="Member"/> reads every bridge.</summary>
    public EmitPlace FormalCarrierPlace(string field, EmitType type) => Member(field, type);

    /// <summary>The checked ZERO-BASED offset of a reference modifier's leftmost position, an <c>int</c>, for an operand that needs the position and not the slice
    /// (<c>ADDRESS OF identifier-1(leftmost:length)</c>, §2023:8.4.3.11.4 GR1 over §2023:8.4.3.3.4 GR5): <c>CobolString.RefModStartOffset</c> of the leftmost position and the length
    /// as the slice states them (<see cref="SliceLengthOf"/>), tested against <paramref name="size"/>, identifier-1's positions.</summary>
    public EmitExpr RefModStartOffset(RefModSpec spec, EmitExpr size) =>
        _b.Call(RuntimeRefs.CobolString.RefModStartOffset, null, ToOccurrence(PositionOf(spec.Start)), SliceLengthOf(spec.Length), size, _b.Constant(Bool, spec.AllowZeroLength));
}
