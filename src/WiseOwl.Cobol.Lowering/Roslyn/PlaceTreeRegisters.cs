// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE PLACES THAT ARE NO STORAGE PATH, AS NODES (kb/Work PB7251, kb/Work PB6878): the registers and engines a <see cref="Place"/> reads through a runtime call rather than
/// through a field of the program class. <c>PlaceRenderer.Read</c>'s arms for them, member for member: a report's sum counter and PAGE-COUNTER (§2023:13.18.54.4 GR1,
/// §2023:8.4.3.15.4 GR1), a table's CAPACITY register (§2023:13.18.38.4 GR15), the X3.23-1985 DEBUG-ITEM register (VCR 7.17), EXCEPTION-OBJECT (§2023:8.4.3.6.4 GR1), a level-66
/// alias (§2023:13.18.45.4 GR2), a pointer-class member's managed slot, and a BASED item's data-address pointer.
/// </summary>
internal sealed partial class PlaceTree
{
    private const string DebugItemField = "__dbgItem";

    /// <summary>The value of a place that is a register or an engine's state, <c>PlaceRenderer.ReadText</c>'s arm for it; a place no arm states refuses.</summary>
    private EmitExpr ReadRegister(Place p) => p switch
    {
        ReportSumCounterPlace s => ReportSum(s),
        ReportPageCounterPlace pc => _b.Call(RuntimeRefs.CobolReport.get_PageCounter, ReportEngine(pc.ReportIndex, pc.Depth)),
        CapacityRegisterPlace c => Capacity(Walk(c.Table, AccessDir.Sending)),
        DebugRegisterPlace d => DebugRead(d.Member),
        ExceptionObjectPlace => _b.Call(RuntimeRefs.ExceptionState.get_ExceptionObject, null),
        RenamesPlace n => n.Leaves.Count == 1 ? Read(n.Leaves[0]) : _b.Concat([.. n.Leaves.Select(Read)]),
        // an OdoGroupPlace read plainly is the struct lvalue, its inner member place
        OdoGroupPlace o => Read(o.Inner),
        TableAllPlace a => throw new InvalidOperationException(
            $"a table(ALL) argument over '{a.Element.Item.CobolName ?? a.Element.Item.ClrName}' reached a single-value read — the argument-list renderer must enumerate it"),
        _ => throw Unbuilt($"a read of a {p.GetType().Name}"),
    };

    /// <summary>A sum counter's image: the report engine's <c>SumImage</c> of the counter's id through its register's profile (§2023:13.18.54.4 GR1, GR4, GR12). An occurrence of a
    /// repeating entry's counter is addressed by its family (<see cref="SumFamily"/>), the engine forming the occurrence's id.</summary>
    private EmitExpr ReportSum(ReportSumCounterPlace s) => SumFamily(s) is var (extents, subscripts)
        ? _b.Call(RuntimeRefs.CobolReport.SumImage_Int32_ReadOnlySpan_Int32_ReadOnlySpan_Occurrence_RefNumProfile, ReportEngine(s.ReportIndex, s.Depth),
            _b.Constant(Int, s.CounterId), extents, subscripts, Profile(s.RegisterItem))
        : _b.Call(RuntimeRefs.CobolReport.SumImage_Int32_RefNumProfile, ReportEngine(s.ReportIndex, s.Depth), _b.Constant(Int, s.CounterId), Profile(s.RegisterItem));

    /// <summary>The family address of an occurrence of a REPEATING entry's sum counter, or null for a counter of one occurrence: the extent of each OCCURS level of its register
    /// (§2023:8.4.2.3.3 SR3's order, outermost first) as a span of constants and the written subscripts as a span of occurrence numbers, from which the engine forms the occurrence's
    /// id with §2023:8.4.2.3.4 GR2's EC-BOUND-SUBSCRIPT test (<c>CobolReport.SumImage</c>, <c>SetSumImage</c>). The read and the store address it alike.</summary>
    private (EmitExpr Extents, EmitExpr Subscripts)? SumFamily(ReportSumCounterPlace s) => s.Subscripts is { Count: > 0 } subscripts
        ? (_b.SpanInit(Int, [.. s.RegisterItem.SubscriptLevels().Select(l => (EmitExpr)_b.Constant(Int, l.Occurs!.Value))]),
           _b.SpanInit(OccurrenceType, [.. subscripts.Select(x => ToOccurrence(PositionOf(x)))]))
        : null;

    /// <summary>The X3.23-1985 DEBUG-ITEM register's member (VCR 7.17), read from the program class's <c>__dbgItem</c>.</summary>
    private EmitExpr DebugRead(DebugRegisterMember m)
    {
        var item = _b.Load(_b.FieldAt(_b.Load(_b.ThisAt(_self)), new FieldRef(_self, DebugItemField, RuntimeRefs.Types.DebugItem, false)));
        var getter = m switch
        {
            DebugRegisterMember.Item => RuntimeRefs.DebugItem.get_Image,
            DebugRegisterMember.Line => RuntimeRefs.DebugItem.get_DebugLine,
            DebugRegisterMember.Name => RuntimeRefs.DebugItem.get_DebugName,
            DebugRegisterMember.Sub1 => RuntimeRefs.DebugItem.get_DebugSub1,
            DebugRegisterMember.Sub2 => RuntimeRefs.DebugItem.get_DebugSub2,
            DebugRegisterMember.Sub3 => RuntimeRefs.DebugItem.get_DebugSub3,
            DebugRegisterMember.Contents => RuntimeRefs.DebugItem.get_DebugContents,
            _ => throw new InvalidOperationException($"unknown DEBUG-ITEM member '{m}'"),
        };
        return _b.Call(getter, item);
    }

    /// <summary>A BASED item's data-address pointer, the <c>ManagedPointer</c> field of the program class its binder named (<c>OoEmitter.PointerFieldStatics</c> says whether it is static).</summary>
    private EmitExpr Pointer(string field)
    {
        bool isStatic = _pointerFields.TryGetValue(field, out bool declaredStatic) ? declaredStatic
            : throw Unbuilt($"the data-address pointer {field}, which no BASED item of the unit's class declares");
        return _b.Load(_b.FieldAt(isStatic ? null : _b.Load(_b.ThisAt(_self)), new FieldRef(_self, field, RuntimeRefs.Types.ManagedPointer, isStatic)));
    }

    /// <summary>A pointer-class member's managed slot of a shared storage area (§2023:14.9.3.4 GR9): <c>CobolPtr.SlotRead</c> of the area's cell at the member's byte offset, its
    /// null state the item's own default.</summary>
    private EmitExpr SlotRead(RedefViewPlace v, SlotWindow slot)
    {
        var pic = v.ViewItem.Pic!;
        return _b.Call(new MethodInstance(RuntimeRefs.CobolPtr.SlotRead, [CarrierTypes.Of(pic.Carrier)]), null,
            Value(Walk(slot.Cell, AccessDir.Sending)), Int32Of(v.Offset), SeedNodes.DefaultOf(_b, pic, pic.Carrier));
    }

    /// <summary>The store of a pointer-class member of a cell-backed class into the area's MANAGED SLOT, the receiving twin of <see cref="SlotRead"/> (<c>PlaceRenderer.WriteView</c>'s
    /// slot arm, <c>CobolPtr.SlotWrite</c>): the runtime stores the slot and the member's positions' pointer image beside it, and no other member's positions (§2023:13.18.44.4 GR1).
    /// The cell is reached receiving: a store into an occurrence of a dynamic-capacity table's element creates it (§2023:8.5.1.9.3).
    /// A value of any other type (the characters a caller holds for the member) refuses: the slot holds the reference itself, never its image.</summary>
    private EmitStmt SlotWrite(RedefViewPlace v, SlotWindow slot, EmitExpr rhs)
    {
        var carrier = CarrierTypes.Of(v.ViewItem.Pic!.Carrier);
        if (!EmitTypeText.Same(rhs.Type, carrier))
            throw Unbuilt($"a store of a {EmitTypeText.Format(rhs.Type)} into the {EmitTypeText.Format(carrier)} slot of a pointer-class member (the slot holds the reference, never its image)");
        return _b.Do(_b.Call(new MethodInstance(RuntimeRefs.CobolPtr.SlotWrite, [carrier]), null, Value(Walk(slot.Cell, AccessDir.Receiving)), Int32Of(v.Offset), rhs));
    }

    /// <summary>The store of <paramref name="image"/> into a register or an engine's state, <c>PlaceRenderer.WriteText</c>'s arm for it: a report's sum counter's characters, which the engine
    /// keeps as stored (§2023:13.18.54.4 GR12), PAGE-COUNTER's integer (§2023:8.4.3.15.3 SR1), and a DEBUG-ITEM register member, which lands in the program's <c>__dbgItem</c> (X3.23-1985 VCR 7.17). The CAPACITY register is set only by SET
    /// Format 14 (§2023:13.18.38.3 SR30-32) and EXCEPTION-OBJECT is never a receiver (§2023:8.4.3.6.3 SR1): both are binder-screened, so a store reaching one is a defect.</summary>
    private EmitStmt WriteRegister(Place p, EmitExpr image) => p switch
    {
        ReportSumCounterPlace s => _b.Do(SumFamily(s) is var (extents, subscripts)
            ? _b.Call(RuntimeRefs.CobolReport.SetSumImage_Int32_ReadOnlySpan_Int32_ReadOnlySpan_Occurrence_String_RefNumProfile, ReportEngine(s.ReportIndex, s.Depth),
                _b.Constant(Int, s.CounterId), extents, subscripts, image, Profile(s.RegisterItem))
            : _b.Call(RuntimeRefs.CobolReport.SetSumImage_Int32_String_RefNumProfile, ReportEngine(s.ReportIndex, s.Depth),
                _b.Constant(Int, s.CounterId), image, Profile(s.RegisterItem))),
        // §2023:8.4.3.15.3 SR1 admits PAGE-COUNTER wherever an integer data item may appear and SR3 bars only LINE-COUNTER from the receiving side: the engine keeps it
        ReportPageCounterPlace pc => _b.Do(_b.Call(RuntimeRefs.CobolReport.SetPageCounter, ReportEngine(pc.ReportIndex, pc.Depth), PageCounterValue(image))),
        DebugRegisterPlace d => DebugWrite(d.Member, image),
        RenamesPlace n => WriteRenames(n, image),
        CapacityRegisterPlace => throw new InvalidOperationException("the CAPACITY register is set only by SET Format 14 (ISO §2023:13.18.38.3 SR30-32); a direct store must be rejected COBOL1523 at bind time and never reach PlaceTree.Write"),
        ExceptionObjectPlace => throw new InvalidOperationException("EXCEPTION-OBJECT shall not be specified as a receiving operand (ISO §2023:8.4.3.6.3 SR1); a store must be rejected at bind time and never reach PlaceTree.Write"),
        _ => throw Unbuilt($"a store into a {p.GetType().Name}"),
    };

    /// <summary>The <c>long</c> <c>CobolReport.SetPageCounter</c> takes, of a value of the register's integer carrier (<see cref="StoredType"/>): the text's <c>(long)(value)</c>.</summary>
    private EmitExpr PageCounterValue(EmitExpr value) => value.Type switch
    {
        PrimitiveType { Kind: Primitive.Int64 } => value,
        PrimitiveType { Kind: Primitive.Int32 or Primitive.UInt32 or Primitive.Int16 or Primitive.UInt16 or Primitive.Byte or Primitive.SByte } =>
            _b.Convert(value, Long, ConversionKind.NumericWiden),
        PrimitiveType { Kind: Primitive.UInt64 } => _b.Convert(value, Long, ConversionKind.NumericNarrowUnchecked),
        PrimitiveType { Kind: Primitive.Int128 } => _b.Convert(value, Long, ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
        var t => throw Unbuilt($"a PAGE-COUNTER store of a {t} value"),
    };

    private EmitStmt DebugWrite(DebugRegisterMember m, EmitExpr image)
    {
        var item = _b.Load(_b.FieldAt(_b.Load(_b.ThisAt(_self)), new FieldRef(_self, DebugItemField, RuntimeRefs.Types.DebugItem, false)));
        return _b.Do(m switch
        {
            DebugRegisterMember.Item => _b.Call(RuntimeRefs.DebugItem.StoreImage, item, image),
            DebugRegisterMember.Line => _b.Call(RuntimeRefs.DebugItem.StoreLine, item, image),
            DebugRegisterMember.Name => _b.Call(RuntimeRefs.DebugItem.StoreName, item, image),
            DebugRegisterMember.Sub1 => _b.Call(RuntimeRefs.DebugItem.StoreSub, item, _b.Constant(Int, 1), image),
            DebugRegisterMember.Sub2 => _b.Call(RuntimeRefs.DebugItem.StoreSub, item, _b.Constant(Int, 2), image),
            DebugRegisterMember.Sub3 => _b.Call(RuntimeRefs.DebugItem.StoreSub, item, _b.Constant(Int, 3), image),
            DebugRegisterMember.Contents => _b.Call(RuntimeRefs.DebugItem.StoreContents, item, image),
            _ => throw new InvalidOperationException($"unknown DEBUG-ITEM member '{m}'"),
        });
    }
}
