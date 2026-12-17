// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE ACCEPT STATEMENT AS EMIT-TREE NODES (the plan's P3; DESIGN-emit-tree.md section 4). Format 1 (§2023:14.9.1.4 GR1 to GR5) is one store of the device's characters,
/// <c>AcceptSource.Device(size)</c> (<c>DeviceBoolean</c> for a boolean receiver), "the same size as the receiving data item" (GR3, GR4:
/// <see cref="ReceivingStore.CharacterPositions(EmitBuilder, PlaceTree, Place)"/>), aligned left and not by the MOVE rules; a fixed-point numeric receiver takes GR1's
/// implementor-defined conversion in the form the compilation selected (<c>--numeric-display</c>: <c>AcceptSource.DeviceNumeric</c> under <c>decimal</c>, <c>CobolNum.ParseDisplay</c>
/// of the device's digits under <c>digits</c>), a floating-point one <c>AcceptSource.DeviceFloat</c>. Format 2 (GR6 to GR12) is the clock reading stored into the statement's
/// conceptual item (<see cref="BoundAccept.Conceptual"/>, an unsigned integer of usage display), the one step ACCEPT owns; GR6's transfer "according to the rules for the MOVE
/// statement" is the bound MOVE the MOVE emitter writes after it.
/// <para><b>What it refuses.</b> A receiver whose place <see cref="PlaceTree"/> has no tree (a REDEFINES view's window, a numeric byte view, an occurs-depending group's current
/// extent) keeps <see cref="AcceptDisplayEmitter"/>'s text, so a refusal is the unconverted path and never another meaning.</para>
/// </summary>
internal static class AcceptNodes
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Single = new(Primitive.Single);
    private static readonly PrimitiveType Double = new(Primitive.Double);

    /// <summary>The Format 1 transfer into <paramref name="target"/> as one statement, or false when the receiver is one the tree cannot state.</summary>
    /// <param name="form">The <c>--numeric-display</c> form (<see cref="EmitContext.NumericDisplay"/>), read by <see cref="AcceptDisplayEmitter"/> alone.</param>
    /// <param name="comma">The unit's decimal separator mode (DECIMAL-POINT IS COMMA).</param>
    public static bool TryBuildDevice(EmitContext ctx, Place target, NumericDisplayForm form, bool comma, [NotNullWhen(true)] out EmitStmt? statement)
    {
        statement = null;
        if (ctx.Tree is not { } tree) return false;
        var b = tree.Builder;
        var places = tree.Places;
        using var family = b.Family(EmitFamily.Accept);
        try { statement = Device(b, places, target, form, comma); }
        catch (PlaceTree.UnbuiltPlaceException) { statement = null; }
        return statement is not null;
    }

    /// <summary>The clock reading of <paramref name="a"/> stored into its conceptual item (§2023:14.9.1.4 GR7 to GR12), or false when the item is one the tree cannot state.</summary>
    public static EmitStmt BuildClock(EmitContext ctx, BoundAccept a)
    {
        var tree = ctx.RequiredTree("ACCEPT FROM DATE, DAY, DAY-OF-WEEK or TIME");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Accept);
        return Clock(b, tree.Places, a);
    }

    /// <summary>The statement of Format 1, or null for a receiver this class does not state; an unbuilt place throws <see cref="PlaceTree.UnbuiltPlaceException"/>.</summary>
    private static EmitStmt? Device(EmitBuilder b, PlaceTree places, Place target, NumericDisplayForm form, bool comma)
    {
        var item = target.Item;
        // A reference-modified receiver: the slice's evaluated length IS the transfer size, and the splice left-justifies and space-fills into the slice (§2023:8.4.3.3.4 GR6),
        // which coincides with GR4's left-aligned store.
        if (target is RefModPlace slice) return places.Write(slice, b.Call(RuntimeRefs.AcceptSource.Device, null, places.SlicePositions(slice)));
        // The transfer size is the receiver's AT EXECUTION (GR3, GR4; an ANY LENGTH receiver's is its carrier's, §2023:13.18.2.4 GR1b).
        if (ReceivingStore.CharacterPositions(b, places, target) is not { } size) return null;
        if (item.IsGroup)
        {
            // A group receives the device characters positionally: an alphanumeric group's character image (§2023:14.9.25.4 GR4), a bit or national group the elementary item of
            // its as-if PICTURE (§2023:13.18.29.4 GR1b, GR2b), m boolean or m national positions.
            var device = b.Call(item.GroupUsage is GroupUsage.Bit ? RuntimeRefs.AcceptSource.DeviceBoolean : RuntimeRefs.AcceptSource.Device, null, size);
            return target is RedefViewPlace || item.IsAsIfElementary ? places.Write(target, device) : places.WriteGroupImage(target, device);
        }
        var pic = item.Pic!;
        switch (pic)
        {
            case { Category: PicCategory.Numeric, IsFloat: false }:
            {
                if (NumericMove.StoreCarrier(target, out bool holdsImage) is not { } carrier || !places.TryProfile(item, out var profile)) return null;
                // The device window is CHARACTERS (digits and a SIGN SEPARATE position), never the item's byte width; every numeric receiver converts (GR1) and is then stored in
                // its own form, the image of a receiver that holds one.
                var converted = form is NumericDisplayForm.Decimal
                    ? b.Call(RuntimeRefs.AcceptSource.DeviceNumeric, null, profile, size, b.Constant(Bool, comma))
                    : b.Call(RuntimeRefs.CobolNum.ParseDisplay, null, b.Call(RuntimeRefs.AcceptSource.Device, null, size), profile);
                var narrowed = NumericMove.Narrowed(b, converted, carrier);
                return places.Write(target, holdsImage ? NumValue.ImageOfNarrowed(b, narrowed, profile) : narrowed);
            }
            case { Category: PicCategory.Numeric } fpic:
            {
                // GR1 leaves the conversion to the implementor and SR1 does not exclude a float receiver: the device record read as the inverse of the DISPLAY image
                // (AcceptSource.DeviceFloat), in the receiver's own format; it is no MOVE, so no EC-DATA-OVERFLOW.
                if (target is not (MemberPlace or DynTablePlace)) return null;
                var real = b.Call(RuntimeRefs.AcceptSource.DeviceFloat, null, b.Constant(Bool, fpic.IsSingle));
                var value = fpic.IsSingle ? b.Convert(real, Single, ConversionKind.NumericNarrowUnchecked) : b.Convert(real, Double, ConversionKind.Identity);
                if (!item.StoreAsImage) return places.Write(target, value);
                return places.TryProfile(item, out var floatProfile) ? places.Write(target, NumValue.ImageOfCarrier(b, value, item, floatProfile)) : null;
            }
            case { Category: PicCategory.Boolean }:
                // each transferred '1' converts to boolean one and every other character to zero (AcceptSource.DeviceBoolean)
                return places.Write(target, b.Call(RuntimeRefs.AcceptSource.DeviceBoolean, null, size));
            default:
                // Alphanumeric, alphabetic, national or edited: the characters store as they are (GR3, GR4; no editing). A dynamic-length receiver's characters become its content
                // (§2023:8.5.1.10.4).
                var characters = b.Call(RuntimeRefs.AcceptSource.Device, null, size);
                return places.Write(target, item.IsDynamicLength ? ReceivingStore.DynamicCharacters(b, item, characters) : characters);
        }
    }

    /// <summary>The statement of Format 2's clock fill. The conceptual item is the binder's unsigned integer of usage display (GR7 to GR12), which has a carrier and a profile; one
    /// without is a defect of the binder's temp, and it is refused by name.</summary>
    private static EmitStmt Clock(EmitBuilder b, PlaceTree places, BoundAccept a)
    {
        var conceptual = a.Conceptual!;
        var reading = a.Kind switch
        {
            AcceptKind.Date => RuntimeRefs.AcceptSource.Date,                    // GR7: YYMMDD
            AcceptKind.DateYYYYMMDD => RuntimeRefs.AcceptSource.DateYYYYMMDD,    // GR8: YYYYMMDD (2002+)
            AcceptKind.Day => RuntimeRefs.AcceptSource.Day,                      // GR9: YYDDD
            AcceptKind.DayYYYYDDD => RuntimeRefs.AcceptSource.DayYYYYDDD,        // GR10: YYYYDDD (2002+)
            AcceptKind.Time => RuntimeRefs.AcceptSource.Time,                    // GR11: HHMMSScc
            _ => RuntimeRefs.AcceptSource.DayOfWeek,                             // GR12: 1 = Monday to 7 = Sunday
        };
        if (NumericMove.StoreCarrier(conceptual, out bool holdsImage) is not { } carrier || !places.TryProfile(conceptual.Item, out var profile))
            throw new InvalidOperationException($"ACCEPT FROM a clock: the conceptual item '{conceptual.Item.CobolName}' has no numeric store carrier or profile (ISO §2023:14.9.1.4 GR6)");
        // The reading is an unsigned integer that fits the conceptual item by construction (at most GR7 to GR12's digit count), so the fill is the plain scale-0 numeric store.
        var stored = NumericMove.Stored(b, new NumValue(b.Call(reading, null), 0), profile, carrier);
        return places.Write(conceptual, holdsImage ? NumValue.ImageOfNarrowed(b, stored, profile) : stored);
    }
}
