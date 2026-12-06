// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// WRITES A CUSTOM ATTRIBUTE'S VALUE BLOB (kb/Work PB6834; ECMA-335 II.23.3) from the seam's typed values alone: no
/// assembly is resolved (an enumeration states its underlying type and its serialized name). A fixed argument is written
/// as its constructor parameter's type states it, and must agree with it; a named argument's FieldOrPropType is written
/// from the value's own kind. A constructor parameter of type <c>object</c> (a boxed, tagged argument) is refused: the
/// seam has no boxed value, and the Cecil writer refuses it the same way.
/// </summary>
internal static class SrmAttributeEncoder
{
    /// <summary>The blob of <paramref name="attribute"/>.</summary>
    public static BlobHandle Encode(MetadataBuilder md, IlAttribute attribute)
    {
        IlMethodSignature constructor = attribute.Constructor.Signature;
        if (attribute.FixedArguments.IsDefault || attribute.FixedArguments.Length != constructor.Parameters.Length)
            throw new IlModelException($"the attribute {attribute.Constructor} takes {constructor.Parameters.Length} arguments and is given {(attribute.FixedArguments.IsDefault ? 0 : attribute.FixedArguments.Length)}");
        var blob = new BlobBuilder();
        new BlobEncoder(blob).CustomAttributeSignature(out FixedArgumentsEncoder fixedArguments, out CustomAttributeNamedArgumentsEncoder named);
        for (int i = 0; i < constructor.Parameters.Length; i++)
            Fixed(fixedArguments.AddArgument(), constructor.Parameters[i], attribute.FixedArguments[i], attribute);
        int namedCount = attribute.NamedArguments.IsDefault ? 0 : attribute.NamedArguments.Length;
        NamedArgumentsEncoder namedArguments = named.Count(namedCount);
        for (int i = 0; i < namedCount; i++)
        {
            IlAttributeNamedArgument argument = attribute.NamedArguments[i];
            namedArguments.AddArgument(argument.IsField, out NamedArgumentTypeEncoder type, out NameEncoder name, out LiteralEncoder literal);
            switch (argument.Value)
            {
                case IlAttributeArray array:
                    ElementType(type.SZArray().ElementType(), array.Element, attribute);
                    break;
                default:
                    ElementType(type.ScalarType(), argument.Value, attribute);
                    break;
            }
            name.Name(argument.Name);
            Literal(literal, argument.Value, attribute);
        }
        return md.GetOrAddBlob(blob);
    }

    /// <summary>A fixed argument, checked against the parameter type that decides its encoding.</summary>
    private static void Fixed(LiteralEncoder literal, IlType parameter, IlAttributeValue value, IlAttribute attribute)
    {
        bool agrees = (parameter, value) switch
        {
            (IlPrimitiveType { Kind: IlPrimitive.Object }, _) => throw new IlModelException(
                $"the attribute {attribute.Constructor} takes an object argument, a boxed value the seam cannot state"),
            (IlPrimitiveType p, IlAttributePrimitive v) => p.Kind == v.Kind,
            (IlNamedType n, IlAttributeEnum e) => ReferenceEquals(n, e.EnumType),
            (IlArrayType a, IlAttributeArray v) => Agrees(a.Element, v.Element, attribute),
            _ => false,
        };
        if (!agrees) throw new IlModelException($"the attribute {attribute.Constructor}'s parameter of type {parameter} is given {value}");
        Literal(literal, value, attribute);
    }

    private static bool Agrees(IlType element, IlAttributeValue prototype, IlAttribute attribute) => (element, prototype) switch
    {
        (IlPrimitiveType { Kind: IlPrimitive.Object }, _) => throw new IlModelException(
            $"the attribute {attribute.Constructor} takes an object[] argument, boxed values the seam cannot state"),
        (IlPrimitiveType p, IlAttributePrimitive v) => p.Kind == v.Kind,
        (IlNamedType n, IlAttributeEnum e) => ReferenceEquals(n, e.EnumType),
        _ => false,
    };

    /// <summary>The FieldOrPropType of a scalar (ECMA-335 II.23.3).</summary>
    private static void ElementType(CustomAttributeElementTypeEncoder type, IlAttributeValue value, IlAttribute attribute)
    {
        switch (value)
        {
            case IlAttributePrimitive { Kind: IlPrimitive.String }:
                type.String();
                break;
            case IlAttributePrimitive primitive:
                type.PrimitiveType(SerializationCode(primitive.Kind, attribute));
                break;
            case IlAttributeEnum e:
                type.Enum(e.SerializedTypeName);
                break;
            default:
                throw new IlModelException($"the attribute {attribute.Constructor} has a {value.GetType().Name} where a scalar's type is written (an array of arrays is not an attribute value)");
        }
    }

    /// <summary>A value as its type states it, untagged.</summary>
    private static void Literal(LiteralEncoder literal, IlAttributeValue value, IlAttribute attribute)
    {
        switch (value)
        {
            case IlAttributePrimitive primitive:
                literal.Scalar().Constant(Checked(primitive, attribute));
                break;
            case IlAttributeEnum e:
                literal.Scalar().Constant(Underlying(e, attribute));
                break;
            case IlAttributeArray { Elements.IsDefault: true }:
                literal.Scalar().NullArray();
                break;
            case IlAttributeArray array:
                if (array.Element is IlAttributeArray)
                    throw new IlModelException($"the attribute {attribute.Constructor} has an array of arrays, which is not an attribute value");
                LiteralsEncoder elements = literal.Vector().Count(array.Elements.Length);
                foreach (IlAttributeValue element in array.Elements)
                {
                    if (!SameKind(array.Element, element))
                        throw new IlModelException($"the attribute {attribute.Constructor} has an array of {array.Element} holding {element}");
                    Literal(elements.AddLiteral(), element, attribute);
                }
                break;
            default:
                throw new IlModelException($"the SRM writer has no encoding for the attribute value {value}");
        }
    }

    private static bool SameKind(IlAttributeValue prototype, IlAttributeValue element) => (prototype, element) switch
    {
        (IlAttributePrimitive p, IlAttributePrimitive e) => p.Kind == e.Kind,
        (IlAttributeEnum p, IlAttributeEnum e) => ReferenceEquals(p.EnumType, e.EnumType) && p.Underlying == e.Underlying,
        _ => false,
    };

    /// <summary>The value, which must be boxed as exactly the CLR type its kind names (a string may be null).</summary>
    private static object? Checked(IlAttributePrimitive primitive, IlAttribute attribute)
    {
        Type? expected = primitive.Kind switch
        {
            IlPrimitive.Boolean => typeof(bool),
            IlPrimitive.Char => typeof(char),
            IlPrimitive.SByte => typeof(sbyte),
            IlPrimitive.Byte => typeof(byte),
            IlPrimitive.Int16 => typeof(short),
            IlPrimitive.UInt16 => typeof(ushort),
            IlPrimitive.Int32 => typeof(int),
            IlPrimitive.UInt32 => typeof(uint),
            IlPrimitive.Int64 => typeof(long),
            IlPrimitive.UInt64 => typeof(ulong),
            IlPrimitive.Single => typeof(float),
            IlPrimitive.Double => typeof(double),
            IlPrimitive.String => typeof(string),
            _ => null,
        };
        if (expected is null)
            throw new IlModelException($"the attribute {attribute.Constructor} has a {primitive.Kind} value, which no attribute blob states");
        if (primitive.Value is null ? expected != typeof(string) : primitive.Value.GetType() != expected)
            throw new IlModelException($"the attribute {attribute.Constructor} has a {primitive.Kind} value boxed as {primitive.Value?.GetType().Name ?? "null"}");
        return primitive.Value;
    }

    /// <summary>An enumeration value narrowed to its underlying type; a value that does not fit throws.</summary>
    private static object Underlying(IlAttributeEnum e, IlAttribute attribute)
    {
        try
        {
            return e.Underlying switch
            {
                IlPrimitive.SByte => checked((sbyte)e.Value),
                IlPrimitive.Byte => checked((byte)e.Value),
                IlPrimitive.Int16 => checked((short)e.Value),
                IlPrimitive.UInt16 => checked((ushort)e.Value),
                IlPrimitive.Int32 => checked((int)e.Value),
                IlPrimitive.UInt32 => checked((uint)e.Value),
                IlPrimitive.Int64 => e.Value,
                IlPrimitive.UInt64 => unchecked((ulong)e.Value),
                _ => throw new IlModelException($"the attribute {attribute.Constructor} has an enumeration {e.EnumType} over {e.Underlying}, which is not an integer type"),
            };
        }
        catch (OverflowException)
        {
            throw new IlModelException($"the attribute {attribute.Constructor} has the {e.EnumType} value {e.Value}, which {e.Underlying} cannot hold");
        }
    }

    private static PrimitiveSerializationTypeCode SerializationCode(IlPrimitive kind, IlAttribute attribute) => kind switch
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
        _ => throw new IlModelException($"the attribute {attribute.Constructor} has a {kind} value, which no attribute blob states"),
    };
}
