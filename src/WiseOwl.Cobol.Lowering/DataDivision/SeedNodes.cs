// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.DataDivision;

/// <summary>
/// ⛔ THE NODE LEAVES THE INITIAL-STATE COMPOSERS SHARE (kb/Work PB6882, decision 8): the expressions <see cref="ValueInitializer"/>, <see cref="ImageInitializer"/> and <see cref="GroupValueSlicer"/> state a seed with,
/// each built with <see cref="EmitBuilder"/> and the runtime's <c>RuntimeRefs</c>. A literal is a <see cref="Constant"/>, never text; the runtime call a seed makes (<c>CobolNum.FormatImage</c>, <c>CobolBits.Pack</c>,
/// <c>NationalImage.Bytes</c>) is stated once here, so the lanes (the record-struct field, the character image, the bit carrier) cannot spell it differently. The text forms these replace were
/// <c>RuntimeApi.NumFormatImage</c>, <c>StrStore</c>, <c>BitsPack</c> and the literal helpers of <see cref="EmitText"/>; a caller that still composes text takes a node through <see cref="EmitHole.Text"/> (decision 1).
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
    private static readonly MethodRef Int128Parse = new(Int128Type, "Parse", [StringType], Int128Type, true, 0);
    private static readonly MethodRef UInt128Parse = new(UInt128Type, "Parse", [StringType], UInt128Type, true, 0);
    private static readonly MethodRef Int128FromLong = Operator(Int128Type, "op_Implicit", LongType);
    private static readonly MethodRef Int128FromInt = Operator(Int128Type, "op_Implicit", new PrimitiveType(Primitive.Int32));
    private static readonly MethodRef UInt128FromInt = Operator(UInt128Type, "op_Explicit", new PrimitiveType(Primitive.Int32));
    private static readonly MethodRef UInt128FromLong = Operator(UInt128Type, "op_Explicit", LongType);
    private static readonly MethodRef UInt128FromInt128 = Operator(UInt128Type, "op_Explicit", Int128Type);

    private static MethodRef Operator(EmitType declaring, string name, EmitType parameter) =>
        new(declaring, name, [parameter], declaring, true, 0, MethodRole.Operator, [], false);

    /// <summary>The family a field's seed belongs to (the plan's section 2.4 table): by the item's category, and for a number by its storage.</summary>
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

    /// <summary>The unscaled integer <paramref name="signedDigits"/> as the carrier <see cref="EmitText.IntLiteralCore"/> gives it: a <c>long</c> constant while it fits, else <c>Int128.Parse("…")</c> or <c>UInt128.Parse("…")</c>.</summary>
    public static EmitExpr IntLiteral(EmitBuilder b, string signedDigits) => EmitText.IntLiteralCore(signedDigits).Carrier switch
    {
        "long" => b.Constant(LongType, long.Parse(signedDigits, NumberStyles.AllowLeadingSign, CultureInfo.InvariantCulture)),
        "Int128" => b.Call(Int128Parse, null, Text(b, signedDigits)),
        _ => b.Call(UInt128Parse, null, Text(b, signedDigits)),
    };

    /// <summary>A number's literal in the item's CARRIER, the conversion stated: an unsigned <c>BinaryCapacity</c> item carries <c>ulong</c> or <c>UInt128</c> (kb/Work R10), and its non-negative source literal of
    /// at most 31 digits (ISO §2023:8.3.3.3.2) converts exactly; a signed item of more than 18 digits carries <c>Int128</c>, which a <c>long</c> literal converts to through <c>Int128</c>'s operator (the
    /// conversion C# applies where the carrier is the target, stated so the value is of its carrier's type wherever it stands: a lambda's returned element).</summary>
    public static EmitExpr AsCarrier(EmitBuilder b, EmitExpr literal, PicInfo pic) =>
        pic.IsUnsignedWideBinary ? ToUInt128(b, literal)
        : pic.IsUnsignedLongBinary ? (EmitTypeText.Is(literal.Type, Primitive.Int128) ? FromInt128(b, literal, ULongType) : b.Convert(literal, ULongType, ConversionKind.NumericNarrowUnchecked))
        : pic.Digits > 18 ? ToInt128(b, literal)
        : literal;

    /// <summary><c>(UInt128)(literal)</c>.</summary>
    private static EmitExpr ToUInt128(EmitBuilder b, EmitExpr literal) =>
        EmitTypeText.Is(literal.Type, Primitive.UInt128) ? literal
        : EmitTypeText.Is(literal.Type, Primitive.Int128) ? b.Convert(literal, UInt128Type, ConversionKind.UserDefined, false, UInt128FromInt128)
        : b.Convert(literal, UInt128Type, ConversionKind.UserDefined, false, UInt128FromLong);

    /// <summary><c>(T)value</c>: an <c>Int128</c> narrowed to the carrier <paramref name="to"/> through <c>Int128</c>'s explicit operator (the value of a parse is unscaled digits that fit the carrier).</summary>
    public static EmitExpr FromInt128(EmitBuilder b, EmitExpr value, EmitType to) =>
        EmitTypeText.Same(to, Int128Type) ? value
        : b.Convert(value, to, ConversionKind.UserDefined, false, new MethodRef(Int128Type, "op_Explicit", [Int128Type], to, true, 0, MethodRole.Operator, [], false));

    /// <summary><c>(Int128)(literal)</c>: a <c>long</c> converts through <c>Int128</c>'s operator.</summary>
    public static EmitExpr ToInt128(EmitBuilder b, EmitExpr literal) =>
        EmitTypeText.Is(literal.Type, Primitive.Int128) ? literal : b.Convert(literal, Int128Type, ConversionKind.UserDefined, false, Int128FromLong);

    /// <summary>The initial state of an item with no VALUE clause (ISO §2023:13.18.63): an object reference and a pointer are NULL (§2023:8.4.3.10), alphanumeric, edited and national items are spaces, a boolean
    /// item boolean zeros, a number is zero in its carrier. The node twin of <c>PicInfo.DefaultInitializer</c>. A NULL is of the class <paramref name="carrier"/> names, the value's own type wherever it
    /// stands (a lambda's returned element, rule B4).</summary>
    public static EmitExpr DefaultOf(EmitBuilder b, PicInfo pic, Carrier carrier) => pic.Category switch
    {
        // a reference to a class of a unit names that unit's type: the class's own family, ObjectOrientedUnits, declares it, so the program waits on that family until it does
        PicCategory.ObjectReference => CarrierTypes.Of(carrier) is ModuleType type ? NullOf(b, type) : b.Constant(CarrierTypes.Of(carrier), null),
        PicCategory.Pointer => b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)),
        PicCategory.ProgramPointer => b.Load(b.FieldAt(null, RuntimeRefs.ProgramPointer.Null)),
        PicCategory.FunctionPointer => b.Load(b.FieldAt(null, RuntimeRefs.FunctionPointer.Null)),
        PicCategory.MessageTag => b.Load(b.FieldAt(null, RuntimeRefs.MessageTag.Null)),
        PicCategory.Alphanumeric or PicCategory.NumericEdited or PicCategory.National => FillRun(b, ' ', pic.Length),
        PicCategory.Boolean => FillRun(b, '0', pic.Length),
        PicCategory.Numeric => NumericZero(b, pic),
        // a partial function: every category the binder can give a field has an arm above; anything else is a compiler defect, named loudly (kb/Work PB6882)
        _ => throw new InvalidOperationException($"an item of category {pic.Category} has no initial literal"),
    };

    private static EmitExpr NullOf(EmitBuilder b, ModuleType classType)
    {
        using var family = b.Family(EmitFamily.ObjectOrientedUnits);
        return b.Constant(classType, null);
    }

    /// <summary>A numeric item's zero in its carrier: the initial state with no VALUE, and a figurative's value (ZERO, and every figurative a number takes as its zero).</summary>
    public static EmitExpr NumericZero(EmitBuilder b, PicInfo pic) => pic.Usage switch
    {
        Usage.Float or Usage.FloatShort or Usage.FloatBinary32 => b.Constant(SingleType, 0f),
        Usage.Double or Usage.FloatLong or Usage.FloatExtended or Usage.FloatBinary64 or Usage.FloatBinary128 => b.Constant(DoubleType, 0d),
        Usage.FloatDecimal16 or Usage.FloatDecimal34 => throw new InvalidOperationException("a decimal-float item has no initial literal (rejected at ParseUsage, COBOL1564)"),
        _ when pic.IsUnsignedWideBinary => b.Convert(b.Constant(new PrimitiveType(Primitive.Int32), 0), UInt128Type, ConversionKind.UserDefined, false, UInt128FromInt),
        _ when pic.IsUnsignedLongBinary => b.Constant(ULongType, 0UL),
        _ => pic.Digits > 18 ? b.Convert(b.Constant(new PrimitiveType(Primitive.Int32), 0), Int128Type, ConversionKind.UserDefined, false, Int128FromInt) : b.Constant(LongType, 0L),
    };

    /// <summary>The item's profile as the argument <c>in</c> of a <c>CobolNum</c> image call: the static field of the unit's type that holds it (<c>DataItem.ProfileName</c>).</summary>
    public static EmitExpr Profile(EmitContext ctx, EmitBuilder b, DataItem item) =>
        b.AddressOf(b.FieldAt(null, new FieldRef(new ModuleType(ctx.UnitType
            ?? throw new InvalidOperationException($"the profile of '{item.CobolName ?? "FILLER"}' is named where no unit is open (EmitContext.UnitType)")), item.ProfileName, RuntimeRefs.Types.NumProfile, true)), EmitRefKind.In);

    /// <summary><c>CobolNum.FormatImage(number, profile)</c>: the item's number in its pinned byte form. The overload is the one C# picks for the number's own type: a non-negative <c>long</c> binds <c>ulong</c> (an implicit
    /// constant conversion), a negative one <c>Int128</c>.</summary>
    public static EmitExpr FormatImage(EmitContext ctx, EmitBuilder b, EmitExpr number, DataItem item)
    {
        if (number is Constant { Value: long l })
            number = l >= 0 ? b.Constant(ULongType, (ulong)l) : ToInt128(b, number);
        var method = EmitTypeText.Is(number.Type, Primitive.UInt64) ? RuntimeRefs.CobolNum.FormatImage_UInt64_RefNumProfile
            : EmitTypeText.Is(number.Type, Primitive.UInt128) ? RuntimeRefs.CobolNum.FormatImage_UInt128_RefNumProfile
            : RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile;
        return b.Call(method, null, number, Profile(ctx, b, item));
    }

    /// <summary>A COMP-1 / COMP-2 item's numeric VALUE literal as a constant of its carrier: a <c>float</c> for a short item, rounded from the decimal text itself and not through a <c>double</c>, else a <c>double</c>.</summary>
    public static EmitExpr FloatLiteral(EmitBuilder b, string raw, bool single)
    {
        string digits = raw.Trim().TrimStart('+');
        return single
            ? b.Constant(SingleType, float.Parse(digits, NumberStyles.Float, CultureInfo.InvariantCulture))
            : b.Constant(DoubleType, double.Parse(digits, NumberStyles.Float, CultureInfo.InvariantCulture));
    }

    /// <summary>The FLOAT encode lane: <c>CobolNum.FormatImageSingle((float)(value), profile)</c> for a binary32 item, else <c>FormatImageFloat(value, profile)</c>; <paramref name="value"/> is the item's
    /// own <see cref="FloatLiteral"/>.</summary>
    public static EmitExpr FormatImageFloat(EmitContext ctx, EmitBuilder b, EmitExpr value, DataItem item, bool single) =>
        b.Call(single ? RuntimeRefs.CobolNum.FormatImageSingle : RuntimeRefs.CobolNum.FormatImageFloat, null, value, Profile(ctx, b, item));

    /// <summary>The value a float item's native carrier takes from its image: <c>CobolNum.ParseImageSingle</c> (binary32) or <c>ParseImageFloat</c>.</summary>
    public static EmitExpr ParseImageFloat(EmitContext ctx, EmitBuilder b, EmitExpr image, DataItem item, bool single) =>
        b.Call(single ? RuntimeRefs.CobolNum.ParseImageSingle : RuntimeRefs.CobolNum.ParseImageFloat, null, image, Profile(ctx, b, item));

    /// <summary><c>CobolString.Store(value, width)</c>: the alphanumeric MOVE-rules store.</summary>
    public static EmitExpr StrStore(EmitBuilder b, EmitExpr value, int width) =>
        b.Call(RuntimeRefs.CobolString.Store, null, value, Int(b, width), b.Constant(BoolType, false), b.Constant(CharType, ' '));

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

    /// <summary>The record struct <paramref name="structName"/> initialized member by member: <c>new Struct { A = a, B = b }</c>. A member's field type is its value's (the struct is declared as text until the group family converts,
    /// and the declaration then states each field's own type, which the checker holds equal to the value's).</summary>
    public static EmitExpr RecordOf(EmitBuilder b, string structName, IEnumerable<(string Name, EmitExpr Init)> members)
    {
        var type = new ModuleType(structName);
        return b.ObjectInit(b.New(new CtorRef(type, [])), [.. members.Select(m => (MemberInit)b.FieldInit(new FieldRef(type, m.Name, m.Init.Type, false), m.Init))]);
    }

    /// <summary>The locale-edited image of the number <paramref name="unscaled"/> at <paramref name="scale"/>: <c>CobolLocaleEdit.Format</c>, run at run time because the locale is the one current at the time of editing
    /// (§2023:13.18.40.5 GR11, §2023:14.6.6 GR6). The ONE producer for the field initializer, the group-image composer and the level-88 membership value.</summary>
    public static EmitExpr LocaleEdit(EmitBuilder b, PicInfo pic, Int128 unscaled, int scale, bool blankWhenZero)
    {
        var le = pic.LocaleEdit!;
        return b.Call(RuntimeRefs.CobolLocaleEdit.Format, null, ToInt128(b, IntLiteral(b, unscaled.ToString(CultureInfo.InvariantCulture))), Int(b, scale), Text(b, le.Picture),
            b.Constant(StringType, le.Locale.Tag), Int(b, le.Size), b.Constant(BoolType, blankWhenZero));
    }

    /// <summary>The slot-carried leaf's NULL pointer image (<c>PointerImage.NullImage</c>: eight NUL positions; ISO §2023:14.9.3.4 GR9, §2023:13.18.63.4).</summary>
    public static EmitExpr PointerNullImage(EmitBuilder b) => Text(b, WiseOwl.Cobol.Runtime.PointerImage.NullImage);

    /// <summary>The object's placeholder in a freshly seeded byte-addressed area: <paramref name="width"/> spaces.</summary>
    public static EmitExpr SlotPlaceholder(EmitBuilder b, int width) => FillRun(b, ' ', width);
}
