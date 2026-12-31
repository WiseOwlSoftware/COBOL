// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// The ACCEPT statement as emit-tree nodes. Format 1 (§2023:14.9.1.4 GR1 to GR5) is one store of the device's characters,
/// <c>AcceptSource.Device(size)</c> (<c>DeviceBoolean</c> for a boolean receiver), "the same size as the receiving data item" (GR3, GR4:
/// <see cref="ReceivingStore.CharacterPositions(EmitBuilder, PlaceTree, Place)"/>), aligned left and not by the MOVE rules; a fixed-point numeric receiver takes GR1's
/// implementor-defined conversion in the form the compilation selected (<c>--numeric-display</c>: <c>AcceptSource.DeviceNumeric</c> under <c>decimal</c>, <c>ZonedImage.ParseDisplay</c>
/// of the device's digits under <c>digits</c>), a floating-point one <c>AcceptSource.DeviceFloat</c>. Format 2 (GR6 to GR12) is the clock reading stored into the statement's
/// conceptual item (<see cref="BoundAccept.Conceptual"/>, an unsigned integer of usage display), the one step ACCEPT owns; GR6's transfer "according to the rules for the MOVE
/// statement" is the bound MOVE the MOVE emitter writes after it.
/// <para>Every receiver §2023:14.9.1.3 SR1 admits is built; a place <see cref="PlaceTree"/> states no tree for is a defect it reports by name
/// (<see cref="PlaceTree.UnbuiltPlaceException"/>).</para>
/// </summary>
internal static class AcceptNodes
{
    private static readonly PrimitiveType Bool = new(Primitive.Boolean);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Single = new(Primitive.Single);
    private static readonly PrimitiveType Double = new(Primitive.Double);

    /// <summary>The Format 1 transfer into <paramref name="target"/> as one statement.</summary>
    /// <param name="ctx">The unit being emitted.</param>
    /// <param name="target">The receiving item of the ACCEPT statement.</param>
    /// <param name="form">The <c>--numeric-display</c> form (<see cref="EmitContext.NumericDisplay"/>), read by <see cref="AcceptDisplayEmitter"/> alone.</param>
    /// <param name="comma">The unit's decimal separator mode (DECIMAL-POINT IS COMMA).</param>
    public static EmitStmt BuildDevice(EmitContext ctx, Place target, NumericDisplayForm form, bool comma)
    {
        var tree = ctx.RequiredTree("ACCEPT FROM a device");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Accept);
        return Device(b, tree.Places, target, form, comma, NumvalFArgumentRules.Of(ctx.Data.DialectLevel));
    }

    /// <summary>ACCEPT OMITTED: one line of the standard input, discarded.</summary>
    public static EmitStmt BuildOmitted(EmitContext ctx)
    {
        var b = ctx.RequiredTree("ACCEPT OMITTED").Builder;
        using var family = b.Family(EmitFamily.Accept);
        return b.Do(b.Call(RuntimeRefs.AcceptSource.Discard, null));
    }

    /// <summary>The clock reading of <paramref name="a"/> stored into its conceptual item (§2023:14.9.1.4 GR7 to GR12). Throws when the item has no
    /// numeric store carrier or profile.</summary>
    public static EmitStmt BuildClock(EmitContext ctx, BoundAccept a)
    {
        var tree = ctx.RequiredTree("ACCEPT FROM DATE, DAY, DAY-OF-WEEK or TIME");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Accept);
        return Clock(b, tree.Places, a);
    }

    /// <summary>Whether the last transfer with an environment or command-line device found its value.</summary>
    public static EmitExpr Found(EmitBuilder b) => b.Call(RuntimeRefs.HostEnvironment.get_Found, RunUnitNodes.HostEnvironment(b));

    /// <summary>The value of the environment or the command line <paramref name="a"/> asks for, stored into its conceptual item.</summary>
    public static EmitStmt BuildHostValue(EmitContext ctx, NumericRenderer num, BoundAccept a)
    {
        var tree = ctx.RequiredTree("ACCEPT FROM an environment or command-line device");
        var b = tree.Builder;
        using var family = b.Family(EmitFamily.Accept);
        var device = RunUnitNodes.HostEnvironment(b);
        if (a.Kind is AcceptKind.ArgumentNumber) return FillInteger(b, tree.Places, a, b.Call(RuntimeRefs.HostEnvironment.ArgumentCount, device));
        var value = a.Kind switch
        {
            AcceptKind.EnvironmentVariable => b.Call(RuntimeRefs.HostEnvironment.VariableNamed, device,
                new OperandCharacters(num).DeviceImage(a.Variable!, NumericDisplayForm.Digits, "ACCEPT FROM ENVIRONMENT")),
            AcceptKind.EnvironmentValue => b.Call(RuntimeRefs.HostEnvironment.EnvironmentValue, device),
            AcceptKind.CommandLine => b.Call(RuntimeRefs.HostEnvironment.CommandLine, device),
            _ => b.Call(RuntimeRefs.HostEnvironment.ArgumentValue, device),
        };
        // No characters are the value zero of a numeric receiver; the MOVE statement alone would take a sending item of length zero as spaces.
        if (a.Target.Item is { IsGroup: false, Pic.Category: PicCategory.Numeric or PicCategory.NumericEdited })
            value = b.Call(RuntimeRefs.HostEnvironment.NumberText, null, value);
        return tree.Places.Write(a.Conceptual!, value);
    }

    /// <summary>The statement of Format 1 (GR1 to GR5): <c>AcceptSource.Device(n)</c> returns exactly n characters, aligned left, space-padded and the excess ignored, so each receiver
    /// shape stores it whole. A floating-point receiver reads its record by <paramref name="numvalF"/>, the edition's NUMVAL-F argument rules.</summary>
    private static EmitStmt Device(EmitBuilder b, PlaceTree places, Place target, NumericDisplayForm form, bool comma, NumvalFArgumentRules numvalF)
    {
        var item = target.Item;
        // A reference-modified receiver: the slice's evaluated length is the transfer size, and the splice left-justifies and space-fills into the slice (§2023:8.4.3.3.4 GR6),
        // which coincides with GR4's left-aligned store.
        if (target is RefModPlace slice) return places.Write(slice, b.Call(RuntimeRefs.AcceptSource.Device, null, places.SlicePositions(slice)));
        // A dynamic-length receiver has no size to fill: "The new length of the dynamic-length elementary item is determined by the length of new content" (§2014:8.5.1.7.3,
        // §2023:8.5.1.10.4), so one line as entered is its content and no additional data is requested (D-DL2). Its current length decides what a transfer above its maximum leaves
        // (GR4b), so the item is referenced as the receiving operand it is before that length is read (§2023:8.5.1.9.3).
        if (item.IsDynamicLength)
        {
            var length = places.LengthInPlace(target) ?? b.Call(RuntimeRefs.String.get_Length, places.Read(target));
            var content = b.Call(RuntimeRefs.AcceptSource.DeviceContent, null, length, b.Constant(Int, item.DynMaxSize));
            return b.Block([.. places.ReferenceElements([target], AccessDir.Receiving), places.Write(target, ReceivingStore.DynamicCharacters(b, item, content))]);
        }
        // The transfer size is the receiver's at execution (GR3, GR4; an ANY LENGTH receiver's is its carrier's, §2023:13.18.2.4 GR1b; an occurs-depending group's its current
        // extent, §2023:13.18.38.4 GR8a).
        var size = ReceivingStore.CharacterPositions(b, places, target);
        if (item.IsGroup)
        {
            // A group receives the device characters positionally through the one group value writer: an alphanumeric group's character image (§2023:14.9.25.4 GR4), a bit or
            // national group the elementary item of its as-if PICTURE (§2023:13.18.29.4 GR1b, GR2b), m boolean or m national positions.
            var device = b.Call(item.GroupUsage is GroupUsage.Bit ? RuntimeRefs.AcceptSource.DeviceBoolean : RuntimeRefs.AcceptSource.Device, null, size);
            return places.WriteGroupValue(target, device, "ACCEPT into group");
        }
        var pic = item.Pic!;
        switch (pic)
        {
            case { Category: PicCategory.Numeric, IsFloat: false }:
            {
                // Every fixed-point receiver has a carrier by its description, one that is no storage of the program included: PAGE-COUNTER
                // (§2023:8.4.3.15.3 SR1, "in any context where an integer data item may appear") and a report's sum counter (§2023:13.18.54.4 GR12).
                var carrier = NumValue.NarrowedCarrier(pic);
                var profile = places.Profile(item);
                // The device window is CHARACTERS (digits and a SIGN SEPARATE position), never the item's byte width; every numeric receiver converts (GR1) and is then stored in
                // its own form, the image of a receiver that holds one.
                var converted = form is NumericDisplayForm.Decimal
                    ? b.Call(RuntimeRefs.AcceptSource.DeviceNumeric, null, profile, size, b.Constant(Bool, comma))
                    : b.Call(RuntimeRefs.ZonedImage.ParseDisplay, null, b.Call(RuntimeRefs.AcceptSource.Device, null, size), profile);
                return places.WriteCarrier(target, NumValue.Narrowed(b, converted, carrier));
            }
            case { Category: PicCategory.Numeric } fpic:
            {
                // GR1 leaves the conversion to the implementor and SR1 does not exclude a float receiver: the device record read as the inverse of the DISPLAY image
                // (AcceptSource.DeviceFloat), in the receiver's own format; it is no MOVE, so no EC-DATA-OVERFLOW. A windowed receiver re-encodes its IEEE window bytes.
                // The image is the NUMVAL-F argument format of the edition in effect, the rules FUNCTION NUMVAL-F takes (§2002:15.56.2 AR1, §2014:15.64.2 AR1 and AR5).
                var real = b.Call(RuntimeRefs.AcceptSource.DeviceFloat, null, b.Constant(Bool, fpic.IsSingle),
                    b.Constant(Int, numvalF.ExponentDigits), b.Constant(Bool, numvalF.EmbeddedSpacesIgnored));
                var value = fpic.IsSingle ? b.Convert(real, Single, ConversionKind.NumericNarrowUnchecked) : b.Convert(real, Double, ConversionKind.Identity);
                return places.WriteCarrier(target, value);
            }
            case { Category: PicCategory.Boolean }:
                // each transferred '1' converts to boolean one and every other character to zero (AcceptSource.DeviceBoolean)
                return places.Write(target, b.Call(RuntimeRefs.AcceptSource.DeviceBoolean, null, size));
            default:
                // Alphanumeric, alphabetic, national or edited: the characters store as they are (GR3, GR4; no editing).
                return places.Write(target, b.Call(RuntimeRefs.AcceptSource.Device, null, size));
        }
    }

    /// <summary>The statement of Format 2's clock fill. The conceptual item is the binder's unsigned integer of usage display (GR7 to GR12), which has a carrier and a profile; one
    /// without is a defect of the binder's temp, and it is refused by name.</summary>
    private static EmitStmt Clock(EmitBuilder b, PlaceTree places, BoundAccept a)
    {
        var reading = a.Kind switch
        {
            AcceptKind.Date => RuntimeRefs.AcceptSource.Date,                    // GR7: YYMMDD
            AcceptKind.DateYYYYMMDD => RuntimeRefs.AcceptSource.DateYYYYMMDD,    // GR8: YYYYMMDD (2002+)
            AcceptKind.Day => RuntimeRefs.AcceptSource.Day,                      // GR9: YYDDD
            AcceptKind.DayYYYYDDD => RuntimeRefs.AcceptSource.DayYYYYDDD,        // GR10: YYYYDDD (2002+)
            AcceptKind.Time => RuntimeRefs.AcceptSource.Time,                    // GR11: HHMMSScc
            _ => RuntimeRefs.AcceptSource.DayOfWeek,                             // GR12: 1 = Monday to 7 = Sunday
        };
        return FillInteger(b, places, a, b.Call(reading, null));
    }

    /// <summary>The store of <paramref name="reading"/>, an unsigned integer, into the conceptual item of <paramref name="a"/>.</summary>
    private static EmitStmt FillInteger(EmitBuilder b, PlaceTree places, BoundAccept a, EmitExpr reading)
    {
        var conceptual = a.Conceptual!;
        if (NumericMove.StoreCarrier(conceptual, out _) is not { } carrier || !places.TryProfile(conceptual.Item, out var profile))
            throw new InvalidOperationException($"ACCEPT: the conceptual item '{conceptual.Item.CobolName}' has no numeric store carrier or profile (ISO §2023:14.9.1.4 GR6)");
        // The reading is an unsigned integer that fits the conceptual item by construction (at most GR7 to GR12's digit count), so the fill is the plain scale-0 numeric store.
        var stored = NumericMove.Stored(b, new NumValue(reading, 0), profile, carrier);
        return places.WriteCarrier(conceptual, stored);
    }
}
