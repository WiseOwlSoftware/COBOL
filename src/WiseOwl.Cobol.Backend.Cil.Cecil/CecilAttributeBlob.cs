// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Collections.Immutable;
using System.Text;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// A custom attribute's value blob (ECMA-335 II.23.3), encoded from the seam's typed values alone (kb/Work PB6834).
/// The Cecil writer hands Cecil the finished blob (<c>new CustomAttribute(ctor, blob)</c>), which Cecil writes as given:
/// Cecil's own encoder resolves an enumeration's assembly from disk to learn its underlying type (D1 re-run section 2.4),
/// and the seam already states that type (<see cref="IlAttributeEnum.Underlying"/>), so nothing is ever resolved.
/// </summary>
internal static class CecilAttributeBlob
{
    // ECMA-335 II.23.1.16: the element types a custom-attribute blob names.
    private const byte SzArray = 0x1D;
    private const byte Enum = 0x55;
    private const byte NamedField = 0x53;
    private const byte NamedProperty = 0x54;

    /// <summary>The blob of <paramref name="attribute"/>: prolog, one fixed argument per constructor parameter (its type
    /// from the constructor's signature, so no type tag), the named-argument count, then each named argument with its
    /// FieldOrPropType from its value.</summary>
    public static byte[] Encode(IlAttribute attribute)
    {
        ImmutableArray<IlType> parameters = attribute.Constructor.Signature.Parameters;
        ImmutableArray<IlAttributeValue> fixedArguments = attribute.FixedArguments.IsDefault ? [] : attribute.FixedArguments;
        ImmutableArray<IlAttributeNamedArgument> named = attribute.NamedArguments.IsDefault ? [] : attribute.NamedArguments;
        if (fixedArguments.Length != parameters.Length)
            throw new IlModelException($"the attribute {attribute.Constructor} takes {parameters.Length} arguments and is given {fixedArguments.Length}");
        if (named.Length > ushort.MaxValue)
            throw new IlModelException($"the attribute {attribute.Constructor} has {named.Length} named arguments; a blob holds at most 65,535");

        var blob = new List<byte>(64) { 0x01, 0x00 };
        for (int i = 0; i < parameters.Length; i++)
        {
            CheckFixed(attribute, i, parameters[i], fixedArguments[i]);
            WriteValue(blob, fixedArguments[i]);
        }
        WriteUInt16(blob, (ushort)named.Length);
        foreach (IlAttributeNamedArgument argument in named)
        {
            blob.Add(argument.IsField ? NamedField : NamedProperty);
            WriteFieldOrPropType(blob, argument.Value);
            WriteSerString(blob, argument.Name);
            WriteValue(blob, argument.Value);
        }
        return [.. blob];
    }

    /// <summary>A fixed argument is encoded by the PARAMETER's type, which its value must state: an <c>object</c>
    /// parameter would need a boxed value with a type tag, which the seam cannot state, so it throws.</summary>
    private static void CheckFixed(IlAttribute attribute, int index, IlType parameter, IlAttributeValue value)
    {
        bool agrees = (parameter, value) switch
        {
            (IlPrimitiveType { Kind: IlPrimitive.Object }, _) => throw new IlModelException(
                $"argument {index} of the attribute {attribute.Constructor} is an object parameter; the seam states no boxed value"),
            (IlPrimitiveType p, IlAttributePrimitive v) => p.Kind == v.Kind,
            (IlNamedType p, IlAttributeEnum v) => ReferenceEquals(p, v.EnumType),
            (IlArrayType p, IlAttributeArray v) => ElementAgrees(p.Element, v.Element),
            _ => false,
        };
        if (!agrees)
            throw new IlModelException($"argument {index} of the attribute {attribute.Constructor} is a {value} for a parameter of type {parameter}");
    }

    private static bool ElementAgrees(IlType element, IlAttributeValue prototype) => (element, prototype) switch
    {
        (IlPrimitiveType p, IlAttributePrimitive v) => p.Kind == v.Kind && p.Kind != IlPrimitive.Object,
        (IlNamedType p, IlAttributeEnum v) => ReferenceEquals(p, v.EnumType),
        _ => false,
    };

    private static void WriteFieldOrPropType(List<byte> blob, IlAttributeValue value)
    {
        switch (value)
        {
            case IlAttributePrimitive p:
                blob.Add(ElementType(p.Kind));
                break;
            case IlAttributeEnum e:
                blob.Add(Enum);
                WriteSerString(blob, e.SerializedTypeName);
                break;
            case IlAttributeArray a:
                if (a.Element is IlAttributeArray)
                    throw new IlModelException("an attribute argument is an array of arrays, which ECMA-335 II.23.3 cannot state");
                blob.Add(SzArray);
                WriteFieldOrPropType(blob, a.Element);
                break;
            default:
                throw new IlModelException($"the Cecil writer cannot encode the attribute value {value}");
        }
    }

    private static void WriteValue(List<byte> blob, IlAttributeValue value)
    {
        switch (value)
        {
            case IlAttributePrimitive p:
                WritePrimitive(blob, p);
                break;
            case IlAttributeEnum e:
                WriteInteger(blob, e.Underlying, e.Value, e);
                break;
            case IlAttributeArray a:
                if (a.Element is IlAttributeArray)
                    throw new IlModelException("an attribute argument is an array of arrays, which ECMA-335 II.23.3 cannot state");
                if (a.Elements.IsDefault)
                {
                    WriteUInt32(blob, uint.MaxValue);
                    break;
                }
                WriteUInt32(blob, (uint)a.Elements.Length);
                foreach (IlAttributeValue element in a.Elements)
                {
                    if (!SameKind(a.Element, element))
                        throw new IlModelException($"the attribute array of {a.Element} holds the element {element}");
                    WriteValue(blob, element);
                }
                break;
            default:
                throw new IlModelException($"the Cecil writer cannot encode the attribute value {value}");
        }
    }

    private static bool SameKind(IlAttributeValue prototype, IlAttributeValue element) => (prototype, element) switch
    {
        (IlAttributePrimitive p, IlAttributePrimitive e) => p.Kind == e.Kind,
        (IlAttributeEnum p, IlAttributeEnum e) => ReferenceEquals(p.EnumType, e.EnumType) && p.Underlying == e.Underlying,
        _ => false,
    };

    private static void WritePrimitive(List<byte> blob, IlAttributePrimitive p)
    {
        switch (p.Kind, p.Value)
        {
            case (IlPrimitive.String, null): blob.Add(0xFF); break;
            case (IlPrimitive.String, string s): WriteSerString(blob, s); break;
            case (IlPrimitive.Boolean, bool b): blob.Add(b ? (byte)1 : (byte)0); break;
            case (IlPrimitive.Char, char c): WriteUInt16(blob, c); break;
            case (IlPrimitive.SByte, sbyte v): blob.Add(unchecked((byte)v)); break;
            case (IlPrimitive.Byte, byte v): blob.Add(v); break;
            case (IlPrimitive.Int16, short v): WriteUInt16(blob, unchecked((ushort)v)); break;
            case (IlPrimitive.UInt16, ushort v): WriteUInt16(blob, v); break;
            case (IlPrimitive.Int32, int v): WriteUInt32(blob, unchecked((uint)v)); break;
            case (IlPrimitive.UInt32, uint v): WriteUInt32(blob, v); break;
            case (IlPrimitive.Int64, long v): WriteUInt64(blob, unchecked((ulong)v)); break;
            case (IlPrimitive.UInt64, ulong v): WriteUInt64(blob, v); break;
            case (IlPrimitive.Single, float v): WriteUInt32(blob, unchecked((uint)BitConverter.SingleToInt32Bits(v))); break;
            case (IlPrimitive.Double, double v): WriteUInt64(blob, unchecked((ulong)BitConverter.DoubleToInt64Bits(v))); break;
            default:
                throw new IlModelException($"the attribute value {p.Value ?? "null"} is not a {p.Kind}, or a {p.Kind} is not an attribute argument type");
        }
    }

    /// <summary>An enumeration's value in its underlying type's width; a value that does not fit is a seam defect.</summary>
    private static void WriteInteger(List<byte> blob, IlPrimitive underlying, long value, IlAttributeEnum owner)
    {
        bool fits = underlying switch
        {
            IlPrimitive.SByte => value is >= sbyte.MinValue and <= sbyte.MaxValue,
            IlPrimitive.Byte => value is >= byte.MinValue and <= byte.MaxValue,
            IlPrimitive.Int16 => value is >= short.MinValue and <= short.MaxValue,
            IlPrimitive.UInt16 => value is >= ushort.MinValue and <= ushort.MaxValue,
            IlPrimitive.Int32 => value is >= int.MinValue and <= int.MaxValue,
            IlPrimitive.UInt32 => value is >= uint.MinValue and <= uint.MaxValue,
            IlPrimitive.Int64 or IlPrimitive.UInt64 => true,
            _ => throw new IlModelException($"{owner.EnumType} states the underlying type {underlying}, which is not an integer type"),
        };
        if (!fits) throw new IlModelException($"the {owner.EnumType} value {value} does not fit its underlying type {underlying}");
        switch (underlying)
        {
            case IlPrimitive.SByte or IlPrimitive.Byte: blob.Add(unchecked((byte)value)); break;
            case IlPrimitive.Int16 or IlPrimitive.UInt16: WriteUInt16(blob, unchecked((ushort)value)); break;
            case IlPrimitive.Int32 or IlPrimitive.UInt32: WriteUInt32(blob, unchecked((uint)value)); break;
            default: WriteUInt64(blob, unchecked((ulong)value)); break;
        }
    }

    /// <summary>The element-type byte of a built-in attribute argument type (ECMA-335 II.23.1.16).</summary>
    private static byte ElementType(IlPrimitive kind) => kind switch
    {
        IlPrimitive.Boolean => 0x02,
        IlPrimitive.Char => 0x03,
        IlPrimitive.SByte => 0x04,
        IlPrimitive.Byte => 0x05,
        IlPrimitive.Int16 => 0x06,
        IlPrimitive.UInt16 => 0x07,
        IlPrimitive.Int32 => 0x08,
        IlPrimitive.UInt32 => 0x09,
        IlPrimitive.Int64 => 0x0A,
        IlPrimitive.UInt64 => 0x0B,
        IlPrimitive.Single => 0x0C,
        IlPrimitive.Double => 0x0D,
        IlPrimitive.String => 0x0E,
        _ => throw new IlModelException($"{kind} is not a custom-attribute argument type (ECMA-335 II.23.3)"),
    };

    /// <summary>A SerString: 0xFF for null, else the UTF-8 byte count compressed (ECMA-335 II.23.2) and the bytes.</summary>
    private static void WriteSerString(List<byte> blob, string? text)
    {
        if (text is null)
        {
            blob.Add(0xFF);
            return;
        }
        byte[] bytes = Encoding.UTF8.GetBytes(text);
        WriteCompressed(blob, bytes.Length);
        blob.AddRange(bytes);
    }

    private static void WriteCompressed(List<byte> blob, int value)
    {
        switch (value)
        {
            case <= 0x7F:
                blob.Add((byte)value);
                break;
            case <= 0x3FFF:
                blob.Add((byte)(0x80 | (value >> 8)));
                blob.Add((byte)value);
                break;
            case <= 0x1FFFFFFF:
                blob.Add((byte)(0xC0 | (value >> 24)));
                blob.Add((byte)(value >> 16));
                blob.Add((byte)(value >> 8));
                blob.Add((byte)value);
                break;
            default:
                throw new IlModelException($"a length of {value} bytes exceeds what ECMA-335 II.23.2 can compress");
        }
    }

    private static void WriteUInt16(List<byte> blob, ushort value)
    {
        Span<byte> bytes = stackalloc byte[2];
        BinaryPrimitives.WriteUInt16LittleEndian(bytes, value);
        blob.AddRange(bytes);
    }

    private static void WriteUInt32(List<byte> blob, uint value)
    {
        Span<byte> bytes = stackalloc byte[4];
        BinaryPrimitives.WriteUInt32LittleEndian(bytes, value);
        blob.AddRange(bytes);
    }

    private static void WriteUInt64(List<byte> blob, ulong value)
    {
        Span<byte> bytes = stackalloc byte[8];
        BinaryPrimitives.WriteUInt64LittleEndian(bytes, value);
        blob.AddRange(bytes);
    }
}
