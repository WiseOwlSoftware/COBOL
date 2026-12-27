// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// The node leaves the initial-state composers share: the expressions <see cref="ValueInitializer"/>, <see cref="ImageInitializer"/> and <see cref="GroupValueSlicer"/> state a seed with,
/// each built with <see cref="EmitBuilder"/> and the runtime's <c>RuntimeRefs</c>. A literal is a <see cref="Constant"/>, never text; the runtime call a seed makes (<c>NumericImage.FormatImage</c>, <c>CobolBits.Pack</c>,
/// <c>NationalImage.Bytes</c>) is stated once here, so the lanes (the record-struct field, the character image, the bit carrier) cannot spell it differently.
/// </summary>
internal static class SeedNodes
{
    public static readonly PrimitiveType StringType = new(Primitive.String);
    public static readonly PrimitiveType CharType = new(Primitive.Char);
    public static readonly PrimitiveType IntType = new(Primitive.Int32);
    public static readonly PrimitiveType LongType = new(Primitive.Int64);
    public static readonly PrimitiveType ULongType = new(Primitive.UInt64);
    public static readonly PrimitiveType Int128Type = new(Primitive.Int128);
    public static readonly PrimitiveType UInt128Type = new(Primitive.UInt128);
    public static readonly PrimitiveType BoolType = new(Primitive.Boolean);
    public static readonly PrimitiveType SingleType = new(Primitive.Single);
    public static readonly PrimitiveType DoubleType = new(Primitive.Double);

    private static readonly CtorRef StringOfFill = new(StringType, [CharType, IntType]);
    private static readonly MethodRef Int128FromLong = Operator(Int128Type, "op_Implicit", LongType);
    private static readonly MethodRef Int128FromInt = Operator(Int128Type, "op_Implicit", new PrimitiveType(Primitive.Int32));
    private static readonly MethodRef UInt128FromInt = Operator(UInt128Type, "op_Explicit", new PrimitiveType(Primitive.Int32));
    private static readonly MethodRef UInt128FromLong = Operator(UInt128Type, "op_Explicit", LongType);

    private static MethodRef Operator(EmitType declaring, string name, EmitType parameter) =>
        new(declaring, name, [parameter], declaring, true, 0, MethodRole.Operator, [], false);

    /// <summary>The emit family a field's seed belongs to: by the item's category, and for a number by its storage.</summary>
    public static EmitFamily FamilyOf(PicInfo pic) => pic.Category switch
    {
        PicCategory.Numeric => pic.IsFloat ? EmitFamily.FloatingData : pic.Usage is Usage.Display ? EmitFamily.ZonedIntegerData : EmitFamily.BinaryPackedData,
        PicCategory.National or PicCategory.Boolean => EmitFamily.NationalAndBooleanData,
        PicCategory.NumericEdited => EmitFamily.EditedData,
        PicCategory.Alphanumeric => EmitFamily.AlphanumericData,
        _ => EmitFamily.GroupRecords,   // a pointer, an object reference, a message tag: no family of its own, the field of the record that holds it
    };

    /// <summary>A string constant.</summary>
    public static EmitExpr Text(EmitBuilder b, string value) => b.Constant(StringType, value);

    /// <summary>An int constant.</summary>
    public static EmitExpr Int(EmitBuilder b, int value) => b.Constant(IntType, value);

    /// <summary><c>new string(fill, length)</c>.</summary>
    public static EmitExpr FillRun(EmitBuilder b, char fill, int length) => b.New(StringOfFill, b.Constant(CharType, fill), Int(b, length));

    /// <summary>A fill run that is the empty string when it is zero wide (no <c>new string(c, 0)</c> allocation).</summary>
    public static EmitExpr FillRunOrEmpty(EmitBuilder b, char fill, int length) => length <= 0 ? Text(b, "") : FillRun(b, fill, length);

    /// <summary>A number's literal in the item's carrier (<see cref="PicInfo.Carrier"/>), the conversion stated so that the value is of the carrier's type wherever it stands. The literal is a
    /// <c>long</c> or an <c>Int128</c> by its own digits (<see cref="NumNodes.IntLiteral"/>) and the carrier is the item's, so neither tells the other: a native binary item of few digits takes every
    /// value of its container (DOC-A.1-208), 19 digits among them. The value is in the item's range (§2023:13.18.63.3 SR2), so each conversion is exact.</summary>
    public static EmitExpr AsCarrier(EmitBuilder b, EmitExpr literal, PicInfo pic) => pic.Carrier.Kind switch
    {
        CarrierKind.UInt128 => ToUInt128(b, literal),
        CarrierKind.UInt64 => EmitTypeText.Is(literal.Type, Primitive.Int128) ? FromInt128(b, literal, ULongType) : b.Convert(literal, ULongType, ConversionKind.NumericNarrowUnchecked),
        CarrierKind.Int128 => ToInt128(b, literal),
        CarrierKind.Int64 => EmitTypeText.Is(literal.Type, Primitive.Int128) ? FromInt128(b, literal, LongType) : literal,
        // a partial function: the carriers of a fixed-point number
        _ => throw new InvalidOperationException($"a {pic.Carrier.Kind} carrier takes no integer literal"),
    };

    /// <summary><c>(UInt128)(literal)</c>: a <c>long</c> through <c>UInt128</c>'s explicit operator; an <c>Int128</c> through <c>Int128</c>'s (<see cref="FromInt128"/>), the type that
    /// declares the conversion between the two (<c>UInt128</c> declares none from <c>Int128</c>).</summary>
    private static EmitExpr ToUInt128(EmitBuilder b, EmitExpr literal) =>
        EmitTypeText.Is(literal.Type, Primitive.UInt128) ? literal
        : EmitTypeText.Is(literal.Type, Primitive.Int128) ? FromInt128(b, literal, UInt128Type)
        : b.Convert(literal, UInt128Type, ConversionKind.UserDefined, false, UInt128FromLong);

    /// <summary><c>(T)value</c>: an <c>Int128</c> narrowed to the carrier <paramref name="to"/> through <c>Int128</c>'s explicit operator (the value of a parse is unscaled digits that fit the carrier).</summary>
    public static EmitExpr FromInt128(EmitBuilder b, EmitExpr value, EmitType to) =>
        EmitTypeText.Same(to, Int128Type) ? value
        : b.Convert(value, to, ConversionKind.UserDefined, false, new MethodRef(Int128Type, "op_Explicit", [Int128Type], to, true, 0, MethodRole.Operator, [], false));

    /// <summary><c>(Int128)(literal)</c>: a <c>long</c> converts through <c>Int128</c>'s operator.</summary>
    public static EmitExpr ToInt128(EmitBuilder b, EmitExpr literal) =>
        EmitTypeText.Is(literal.Type, Primitive.Int128) ? literal : b.Convert(literal, Int128Type, ConversionKind.UserDefined, false, Int128FromLong);

    /// <summary>The value of the initial state <paramref name="state"/> (<see cref="PicInfo.InitialState"/>, ISO §2023:13.18.63): a null is of the class its carrier names, the value's own
    /// type wherever it stands (a lambda's returned element), and a zero of its carrier.</summary>
    public static EmitExpr DefaultOf(EmitBuilder b, InitialState state) => state.Kind switch
    {
        InitialStateKind.Null => state.Carrier.Kind switch
        {
            CarrierKind.ObjectReference => b.Constant(CarrierTypes.Of(state.Carrier), null),
            CarrierKind.Pointer => b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)),
            CarrierKind.ProgramPointer => b.Load(b.FieldAt(null, RuntimeRefs.ProgramPointer.Null)),
            CarrierKind.FunctionPointer => b.Load(b.FieldAt(null, RuntimeRefs.FunctionPointer.Null)),
            CarrierKind.MessageTag => b.Load(b.FieldAt(null, RuntimeRefs.MessageTag.Null)),
            _ => throw new InvalidOperationException($"a {state.Carrier.Kind} carrier has no null"),   // a partial function: the carriers of the classes object, pointer and message-tag
        },
        InitialStateKind.Spaces => FillRun(b, ' ', state.Length),
        InitialStateKind.BooleanZeros => FillRun(b, '0', state.Length),
        InitialStateKind.Zero => NumericZero(b, state.Carrier),
        // a partial function: every category the binder can give a field has a state; anything else is a compiler defect, named loudly
        _ => throw new InvalidOperationException("the description has no initial state"),
    };

    /// <summary>A numeric item's zero in its <paramref name="carrier"/>: the initial state with no VALUE, and a figurative's value (ZERO, and every figurative a number takes as its zero).</summary>
    public static EmitExpr NumericZero(EmitBuilder b, Carrier carrier) => carrier.Kind switch
    {
        CarrierKind.Single => b.Constant(SingleType, 0f),
        CarrierKind.Double => b.Constant(DoubleType, 0d),
        CarrierKind.UInt128 => b.Convert(b.Constant(new PrimitiveType(Primitive.Int32), 0), UInt128Type, ConversionKind.UserDefined, false, UInt128FromInt),
        CarrierKind.UInt64 => b.Constant(ULongType, 0UL),
        CarrierKind.Int128 => b.Convert(b.Constant(new PrimitiveType(Primitive.Int32), 0), Int128Type, ConversionKind.UserDefined, false, Int128FromInt),
        CarrierKind.Int64 => b.Constant(LongType, 0L),
        // a partial function: the numeric carriers a valid compile holds (a decimal-float item is rejected at ParseUsage, COBOL1564)
        _ => throw new InvalidOperationException($"a {carrier.Kind} carrier has no numeric zero"),
    };

    /// <summary><c>NumericImage.FormatImage(number, profile)</c>: the item's number in its pinned byte form. The overload is the one C# picks for the number's own type: a non-negative <c>long</c> binds <c>ulong</c> (an implicit
    /// constant conversion), a negative one <c>Int128</c>.</summary>
    public static EmitExpr FormatImage(EmitContext ctx, EmitBuilder b, EmitExpr number, DataItem item)
    {
        if (number is Constant { Value: long l })
            number = l >= 0 ? b.Constant(ULongType, (ulong)l) : ToInt128(b, number);
        var method = EmitTypeText.Is(number.Type, Primitive.UInt64) ? RuntimeRefs.NumericImage.FormatImage_UInt64_RefNumProfile
            : EmitTypeText.Is(number.Type, Primitive.UInt128) ? RuntimeRefs.NumericImage.FormatImage_UInt128_RefNumProfile
            : RuntimeRefs.NumericImage.FormatImage_Int128_RefNumProfile;
        return b.Call(method, null, number, ctx.RequiredTree("a seed's profile").Places.Profile(item, b.Current));
    }

    /// <summary>The image of a sign holder whose VALUE is written <c>-0</c>: <c>NumericImage.FormatImageSendersSign(0, true, profile)</c>, the store of the same literal by MOVE.</summary>
    public static EmitExpr NegativeZeroImage(EmitContext ctx, EmitBuilder b, DataItem item) =>
        b.Call(RuntimeRefs.NumericImage.FormatImageSendersSign, null, ToInt128(b, b.Constant(LongType, 0L)), b.Constant(BoolType, true),
            ctx.RequiredTree("a seed's profile").Places.Profile(item, b.Current));

    /// <summary>A COMP-1 / COMP-2 item's numeric VALUE literal as a constant of its carrier: a <c>float</c> for a short item, rounded from the decimal text itself and not through a <c>double</c>, else a <c>double</c>.</summary>
    public static EmitExpr FloatLiteral(EmitBuilder b, string raw, bool single)
    {
        string digits = raw.Trim().TrimStart('+');
        return single
            ? b.Constant(SingleType, float.Parse(digits, NumberStyles.Float, CultureInfo.InvariantCulture))
            : b.Constant(DoubleType, double.Parse(digits, NumberStyles.Float, CultureInfo.InvariantCulture));
    }

    /// <summary>The float encode lane: <c>NumericImage.FormatImageSingle((float)(value), profile)</c> for a binary32 item, else <c>FormatImageFloat(value, profile)</c>; <paramref name="value"/> is the item's
    /// own <see cref="FloatLiteral"/>.</summary>
    public static EmitExpr FormatImageFloat(EmitContext ctx, EmitBuilder b, EmitExpr value, DataItem item, bool single) =>
        b.Call(single ? RuntimeRefs.NumericImage.FormatImageSingle : RuntimeRefs.NumericImage.FormatImageFloat, null, value, ctx.RequiredTree("a seed's profile").Places.Profile(item, b.Current));

    /// <summary>The value a float item's native carrier takes from its image: <c>NumericImage.ParseImageSingle</c> (binary32) or <c>ParseImageFloat</c>.</summary>
    public static EmitExpr ParseImageFloat(EmitContext ctx, EmitBuilder b, EmitExpr image, DataItem item, bool single) =>
        b.Call(single ? RuntimeRefs.NumericImage.ParseImageSingle : RuntimeRefs.NumericImage.ParseImageFloat, null, image, ctx.RequiredTree("a seed's profile").Places.Profile(item, b.Current));

    /// <summary><c>CobolString.Store(value, width)</c>: the alphanumeric MOVE-rules store, padded with <paramref name="pad"/>.</summary>
    public static EmitExpr StrStore(EmitBuilder b, EmitExpr value, int width, char pad = ' ') =>
        b.Call(RuntimeRefs.CobolString.Store, null, value, Int(b, width), b.Constant(BoolType, false), b.Constant(CharType, pad));

    /// <summary><c>new CharacterArea(image)</c>: the field of a REDEFINES class that holds <paramref name="image"/>.</summary>
    public static EmitExpr Area(EmitBuilder b, EmitExpr image) => b.New(RuntimeRefs.CharacterArea.New, image);

    /// <summary><c>CobolBool.Store(value, width, false)</c>: the boolean positions, zero-padded on the right (§2023:14.6.8.6).</summary>
    public static EmitExpr BoolStore(EmitBuilder b, EmitExpr value, int width) =>
        b.Call(RuntimeRefs.CobolBool.Store, null, value, Int(b, width), b.Constant(BoolType, false));

    /// <summary><c>CobolBits.Pack(carrier, count)</c>: a bit run's boolean positions packed into their characters (ISO §2023:13.18.60.4 GR5).</summary>
    public static EmitExpr BitsPack(EmitBuilder b, EmitExpr carrier, int count) => b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null, carrier, Int(b, count));

    /// <summary><c>NationalImage.Bytes(characters)</c>: a national string's UTF-16BE byte pairs (D-N1).</summary>
    public static EmitExpr NatBytes(EmitBuilder b, EmitExpr characters) => b.Call(RuntimeRefs.NationalImage.Bytes, null, characters);

    /// <summary><c>CobolString.Repeat(unit, count)</c>: an element image repeated.</summary>
    public static EmitExpr Repeat(EmitBuilder b, EmitExpr unit, int count) => b.Call(RuntimeRefs.CobolString.Repeat, null, unit, Int(b, count));

    /// <summary>The concatenation of <paramref name="parts"/>: the one string when there is one, the empty string when there is none.</summary>
    public static EmitExpr Concat(EmitBuilder b, IReadOnlyList<EmitExpr> parts) => parts.Count switch
    {
        0 => Text(b, ""),
        1 => parts[0],
        _ => b.Concat([.. parts]),
    };

    /// <summary>The record struct <paramref name="structName"/> initialized member by member: <c>new Struct { A = a, B = b }</c>. A member's field type is taken from its value's (the struct's
    /// declaration states each field's own type, which the checker holds equal to the value's).</summary>
    public static EmitExpr RecordOf(EmitBuilder b, string structName, IEnumerable<(string Name, EmitExpr Init)> members)
    {
        var type = new ModuleType(structName);
        return b.ObjectInit(b.New(new CtorRef(type, [])), [.. members.Select(m => (MemberInit)b.FieldInit(new FieldRef(type, m.Name, m.Init.Type, false), m.Init))]);
    }

    /// <summary>The locale-edited image of the number <paramref name="unscaled"/> at <paramref name="scale"/>: <c>CobolLocaleEdit.Format</c>, run at run time because the locale is the one current at the time of editing
    /// (§2023:13.18.40.5 GR11, §2023:14.6.6 GR6). The one producer for the field initializer, the group-image composer and the level-88 membership value.</summary>
    public static EmitExpr LocaleEdit(EmitBuilder b, PicInfo pic, Int128 unscaled, int scale, bool blankWhenZero)
    {
        var le = pic.LocaleEdit!;
        return b.Call(RuntimeRefs.CobolLocaleEdit.Format, null, ToInt128(b, new NumNodes(b).IntLiteral(unscaled.ToString(CultureInfo.InvariantCulture), out _)), Int(b, scale), Text(b, le.Picture),
            b.Constant(StringType, le.Locale.Tag), Int(b, le.Size), b.Constant(BoolType, blankWhenZero));
    }

    /// <summary>The slot-carried leaf's NULL pointer image (<c>PointerImage.NullImage</c>: eight NUL positions; ISO §2023:14.9.3.4 GR9, §2023:13.18.63.4).</summary>
    public static EmitExpr PointerNullImage(EmitBuilder b) => Text(b, WiseOwl.Cobol.Runtime.Control.PointerImage.NullImage);

    /// <summary>The object's placeholder in a freshly seeded byte-addressed area: <paramref name="width"/> spaces.</summary>
    public static EmitExpr SlotPlaceholder(EmitBuilder b, int width) => FillRun(b, ' ', width);
}
