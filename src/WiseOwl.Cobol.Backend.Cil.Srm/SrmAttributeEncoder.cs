// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// WRITES A CUSTOM ATTRIBUTE'S VALUE BLOB (kb/Work PB6834; ECMA-335 II.23.3) from the seam's typed values alone: no
/// assembly is resolved (an enumeration states its underlying type and its serialized name). A fixed argument is written
/// untagged, as its constructor parameter's type states it; a named argument's FieldOrPropType is written from the value's
/// own kind. The attribute has passed <see cref="IlModuleValidator"/>: every argument agrees with its parameter, every
/// value is boxed as its kind and fits it, and no argument is a boxed <c>object</c>.
/// </summary>
internal static class SrmAttributeEncoder
{
    /// <summary>The blob of <paramref name="attribute"/>.</summary>
    public static BlobHandle Encode(MetadataBuilder md, IlAttribute attribute)
    {
        var blob = new BlobBuilder();
        new BlobEncoder(blob).CustomAttributeSignature(out FixedArgumentsEncoder fixedArguments, out CustomAttributeNamedArgumentsEncoder named);
        foreach (IlAttributeValue argument in attribute.FixedArguments.IsDefault ? [] : attribute.FixedArguments)
            Literal(fixedArguments.AddArgument(), argument);
        int namedCount = attribute.NamedArguments.IsDefault ? 0 : attribute.NamedArguments.Length;
        NamedArgumentsEncoder namedArguments = named.Count(namedCount);
        for (int i = 0; i < namedCount; i++)
        {
            IlAttributeNamedArgument argument = attribute.NamedArguments[i];
            namedArguments.AddArgument(argument.IsField, out NamedArgumentTypeEncoder type, out NameEncoder name, out LiteralEncoder literal);
            if (argument.Value is IlAttributeArray array) ElementType(type.SZArray().ElementType(), array.Element);
            else ElementType(type.ScalarType(), argument.Value);
            name.Name(argument.Name);
            Literal(literal, argument.Value);
        }
        return md.GetOrAddBlob(blob);
    }

    /// <summary>The FieldOrPropType of a scalar (ECMA-335 II.23.3).</summary>
    private static void ElementType(CustomAttributeElementTypeEncoder type, IlAttributeValue value)
    {
        switch (value)
        {
            case IlAttributePrimitive { Kind: IlPrimitive.String }:
                type.String();
                break;
            case IlAttributePrimitive primitive:
                type.PrimitiveType(SerializationCode(primitive.Kind));
                break;
            case IlAttributeEnum e:
                type.Enum(e.SerializedTypeName);
                break;
            default:
                throw new UnreachableException($"IlModuleValidator admits no scalar {value}");
        }
    }

    /// <summary>A value as its type states it, untagged.</summary>
    private static void Literal(LiteralEncoder literal, IlAttributeValue value)
    {
        switch (value)
        {
            case IlAttributePrimitive primitive:
                literal.Scalar().Constant(primitive.Value);
                break;
            case IlAttributeEnum e:
                literal.Scalar().Constant(Underlying(e));
                break;
            case IlAttributeArray { Elements.IsDefault: true }:
                literal.Scalar().NullArray();
                break;
            case IlAttributeArray array:
                LiteralsEncoder elements = literal.Vector().Count(array.Elements.Length);
                foreach (IlAttributeValue element in array.Elements) Literal(elements.AddLiteral(), element);
                break;
            default:
                throw new UnreachableException($"IlModuleValidator admits no attribute value {value}");
        }
    }

    /// <summary>An enumeration value as its underlying type (the validator has checked that it fits).</summary>
    private static object Underlying(IlAttributeEnum e) => e.Underlying switch
    {
        IlPrimitive.SByte => (sbyte)e.Value,
        IlPrimitive.Byte => (byte)e.Value,
        IlPrimitive.Int16 => (short)e.Value,
        IlPrimitive.UInt16 => (ushort)e.Value,
        IlPrimitive.Int32 => (int)e.Value,
        IlPrimitive.UInt32 => (uint)e.Value,
        IlPrimitive.Int64 => e.Value,
        IlPrimitive.UInt64 => unchecked((ulong)e.Value),
        _ => throw new UnreachableException($"IlModuleValidator admits no enumeration over {e.Underlying}"),
    };

    private static PrimitiveSerializationTypeCode SerializationCode(IlPrimitive kind) => kind switch
    {
        IlPrimitive.Boolean => PrimitiveSerializationTypeCode.Boolean,
        IlPrimitive.Char => PrimitiveSerializationTypeCode.Char,
        IlPrimitive.SByte => PrimitiveSerializationTypeCode.SByte,
        IlPrimitive.Byte => PrimitiveSerializationTypeCode.Byte,
        IlPrimitive.Int16 => PrimitiveSerializationTypeCode.Int16,
        IlPrimitive.UInt16 => PrimitiveSerializationTypeCode.UInt16,
        IlPrimitive.Int32 => PrimitiveSerializationTypeCode.Int32,
        IlPrimitive.UInt32 => PrimitiveSerializationTypeCode.UInt32,
        IlPrimitive.Int64 => PrimitiveSerializationTypeCode.Int64,
        IlPrimitive.UInt64 => PrimitiveSerializationTypeCode.UInt64,
        IlPrimitive.Single => PrimitiveSerializationTypeCode.Single,
        IlPrimitive.Double => PrimitiveSerializationTypeCode.Double,
        _ => throw new UnreachableException($"IlModuleValidator admits no attribute value of {kind}"),
    };
}
