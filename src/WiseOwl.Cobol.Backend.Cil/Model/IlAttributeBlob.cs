// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers.Binary;
using System.Collections.Immutable;
using System.Diagnostics;
using System.Text;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// ⛔ THE ONE ENCODING OF A CUSTOM ATTRIBUTE'S VALUE BLOB (ECMA-335 II.23.3; kb/Work PB6834), from the seam's typed values alone, so no
/// assembly is ever resolved: an enumeration states its underlying type and its serialized name (<see cref="IlAttributeEnum"/>). Every writer
/// stores these bytes as they are: the SRM writer through <c>MetadataBuilder.GetOrAddBlob</c>, the Cecil writer through
/// <c>new CustomAttribute(ctor, blob)</c> (Cecil's own encoder would load an enumeration's assembly to learn its underlying type).
/// <para>The blob is the prolog 0x0001, the fixed arguments, the named-argument count and the named arguments. A fixed argument is written
/// untagged, as its constructor parameter's type states it; a named argument is FIELD (0x53) or PROPERTY (0x54), its FieldOrPropType
/// written from its value's own kind (an array SZARRAY then its element's), its name, then its value. The attribute has passed
/// <see cref="IlModuleValidator"/>: one fixed argument per constructor parameter, each agreeing with it; every value boxed as its kind and
/// fitting it; no boxed <c>object</c> and no array of arrays, which II.23.3 cannot state.</para>
/// </summary>
public static class IlAttributeBlob
{
    // ECMA-335 II.23.1.16: the element types a custom-attribute blob names, and II.23.3's named-argument kinds.
    private const byte SzArray = 0x1D;
    private const byte Enum = 0x55;
    private const byte NamedField = 0x53;
    private const byte NamedProperty = 0x54;

    /// <summary>The value blob of <paramref name="attribute"/>.</summary>
    public static byte[] Encode(IlAttribute attribute)
    {
        ImmutableArray<IlAttributeValue> fixedArguments = attribute.FixedArguments.IsDefault ? [] : attribute.FixedArguments;
        ImmutableArray<IlAttributeNamedArgument> named = attribute.NamedArguments.IsDefault ? [] : attribute.NamedArguments;
        var blob = new List<byte>(64) { 0x01, 0x00 };
        foreach (IlAttributeValue argument in fixedArguments) WriteValue(blob, argument);
        WriteUInt16(blob, checked((ushort)named.Length));
        foreach (IlAttributeNamedArgument argument in named)
        {
            blob.Add(argument.IsField ? NamedField : NamedProperty);
            WriteFieldOrPropType(blob, argument.Value);
            WriteSerString(blob, argument.Name);
            WriteValue(blob, argument.Value);
        }
        return [.. blob];
    }

    /// <summary>A named argument's FieldOrPropType (ECMA-335 II.23.3): a built-in type's element type, ENUM and the enumeration's
    /// serialized name, or SZARRAY and the element's.</summary>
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
            case IlAttributeArray { Element: IlAttributeArray }:
                throw new UnreachableException("IlModuleValidator admits no array of arrays (ECMA-335 II.23.3 cannot state one)");
            case IlAttributeArray a:
                blob.Add(SzArray);
                WriteFieldOrPropType(blob, a.Element);
                break;
            default:
                throw new UnreachableException($"IlModuleValidator admits no attribute value {value}");
        }
    }

    /// <summary>A value as its type states it, untagged: a built-in value, an enumeration's in its underlying type's width, or an array's
    /// element count (0xFFFFFFFF for the null array) and its elements.</summary>
    private static void WriteValue(List<byte> blob, IlAttributeValue value)
    {
        switch (value)
        {
            case IlAttributePrimitive p:
                WritePrimitive(blob, p);
                break;
            case IlAttributeEnum e:
                WriteInteger(blob, e.Underlying, e.Value);
                break;
            case IlAttributeArray { Elements.IsDefault: true }:
                WriteUInt32(blob, uint.MaxValue);
                break;
            case IlAttributeArray a:
                WriteUInt32(blob, (uint)a.Elements.Length);
                foreach (IlAttributeValue element in a.Elements) WriteValue(blob, element);
                break;
            default:
                throw new UnreachableException($"IlModuleValidator admits no attribute value {value}");
        }
    }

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
                throw new UnreachableException($"IlModuleValidator admits no {p.Kind} attribute value boxed as {p.Value?.GetType().Name ?? "null"}");
        }
    }

    /// <summary>An enumeration's value in its underlying type's width (the validator has checked that it fits).</summary>
    private static void WriteInteger(List<byte> blob, IlPrimitive underlying, long value)
    {
        switch (underlying)
        {
            case IlPrimitive.SByte or IlPrimitive.Byte: blob.Add(unchecked((byte)value)); break;
            case IlPrimitive.Int16 or IlPrimitive.UInt16: WriteUInt16(blob, unchecked((ushort)value)); break;
            case IlPrimitive.Int32 or IlPrimitive.UInt32: WriteUInt32(blob, unchecked((uint)value)); break;
            case IlPrimitive.Int64 or IlPrimitive.UInt64: WriteUInt64(blob, unchecked((ulong)value)); break;
            default: throw new UnreachableException($"IlModuleValidator admits no enumeration over {underlying}");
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
        _ => throw new UnreachableException($"IlModuleValidator admits no attribute value of {kind}"),
    };

    /// <summary>A SerString (ECMA-335 II.23.3): 0xFF for null, else the UTF-8 byte count compressed (II.23.2) and the bytes.</summary>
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

    /// <summary>An unsigned compressed integer (ECMA-335 II.23.2): one, two or four bytes, big-endian, the high bits stating the width.</summary>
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
                throw new UnreachableException($"IlModuleValidator admits no attribute string of {value} bytes");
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
