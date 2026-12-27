// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Buffers;
using System.Collections.Immutable;
using System.Globalization;
using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Text;
using WiseOwl.Cobol.Listing;
using WiseOwl.Cobol.Listing.Text;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>
/// The one decoder of IL: the instructions of a stretch of a method body, each with its offset, its name
/// and its operand resolved through the assembly's metadata (ECMA-335 partition III). It reads only the produced assembly, so it is the
/// true object code under every backend.
/// </summary>
/// <remarks>The instruction set is the runtime's own table (<see cref="OpCodes"/>: each instruction's value, name and operand type), read
/// once, so no list of opcodes is written here.</remarks>
internal static class IlDisassembler
{
    private static readonly IReadOnlyDictionary<ushort, OpCode> s_opCodes = typeof(OpCodes)
        .GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(f => (OpCode)f.GetValue(null)!)
        .ToDictionary(o => unchecked((ushort)o.Value));

    /// <summary>The instructions of <paramref name="il"/> (a method body's IL) from offset <paramref name="start"/> up to
    /// <paramref name="end"/>, their operands named through <paramref name="metadata"/>. <paramref name="names"/>, when given, holds each
    /// token's text once for every body of one assembly (a program's code names the same fields and methods thousands of times).</summary>
    public static ListingInstruction[] Decode(MetadataReader metadata, ImmutableArray<byte> il, int start, int end,
        Dictionary<int, string>? names = null)
    {
        names ??= [];
        // An instruction takes a byte or more, so a pooled buffer of the span's length holds them all, and the array made is the exact one.
        var buffer = ArrayPool<ListingInstruction>.Shared.Rent(Math.Max(1, Math.Min(end, il.Length) - start));
        int count = 0, at = 0;
        while (at < end && at < il.Length)
        {
            int offset = at;
            ushort value = il[at++];
            if (value == 0xFE && at < il.Length) value = (ushort)(0xFE00 | il[at++]);
            if (!s_opCodes.TryGetValue(value, out var opCode))
                throw new BadImageFormatException(string.Create(CultureInfo.InvariantCulture, $"IL byte 0x{value:X2} at offset {offset} is no instruction"));
            string? operand = Operand(metadata, il, ref at, opCode.OperandType, names);
            if (offset >= start) buffer[count++] = new ListingInstruction(offset, opCode.Name!, operand);
        }
        var instructions = buffer[..count];
        ArrayPool<ListingInstruction>.Shared.Return(buffer, clearArray: true);
        return instructions;
    }

    /// <summary>The operand of an instruction of <paramref name="type"/> at <paramref name="at"/>, which it moves past the operand.</summary>
    private static string? Operand(MetadataReader metadata, ImmutableArray<byte> il, ref int at, OperandType type, Dictionary<int, string> names)
    {
        switch (type)
        {
            case OperandType.InlineNone:
                return null;
            case OperandType.ShortInlineBrTarget:
            {
                int delta = unchecked((sbyte)il[at++]);
                return Target(at + delta, names);
            }
            case OperandType.InlineBrTarget:
            {
                int delta = ReadInt32(il, ref at);
                return Target(at + delta, names);
            }
            case OperandType.ShortInlineI:
                return Number(unchecked((sbyte)il[at++]));
            case OperandType.ShortInlineVar:
                return Number(il[at++]);
            case OperandType.InlineVar:
            {
                int index = il[at] | (il[at + 1] << 8);
                at += 2;
                return Number(index);
            }
            case OperandType.InlineI:
                return Number(ReadInt32(il, ref at));
            case OperandType.InlineI8:
            {
                long low = (uint)ReadInt32(il, ref at), high = ReadInt32(il, ref at);
                return (low | (high << 32)).ToString(CultureInfo.InvariantCulture);
            }
            case OperandType.ShortInlineR:
            {
                float value = BitConverter.Int32BitsToSingle(ReadInt32(il, ref at));
                return value.ToString("R", CultureInfo.InvariantCulture);
            }
            case OperandType.InlineR:
            {
                long low = (uint)ReadInt32(il, ref at), high = ReadInt32(il, ref at);
                return BitConverter.Int64BitsToDouble(low | (high << 32)).ToString("R", CultureInfo.InvariantCulture);
            }
            case OperandType.InlineString:
            {
                int token = ReadInt32(il, ref at);
                return names.TryGetValue(token, out string? text) ? text
                    : names[token] = Quoted(metadata.GetUserString(MetadataTokens.UserStringHandle(token & 0x00FFFFFF)));
            }
            case OperandType.InlineSwitch:
            {
                int count = ReadInt32(il, ref at);
                int origin = at + 4 * count;
                var targets = new string[count];
                for (int i = 0; i < count; i++) targets[i] = Target(origin + ReadInt32(il, ref at), names);
                return "(" + string.Join(", ", targets) + ")";
            }
            case OperandType.InlineField or OperandType.InlineMethod or OperandType.InlineType or OperandType.InlineTok
                or OperandType.InlineSig:
            {
                return TokenName(metadata, ReadInt32(il, ref at), names);
            }
            default:
                throw new BadImageFormatException($"an IL operand of type {type}");
        }
    }

    /// <summary>An integer operand's text, made once for each small number a body writes thousands of times (a local's index, a short
    /// constant): the object code of a program is mostly such operands.</summary>
    private static string Number(int value) =>
        value >= SmallMin && value < SmallMin + s_small.Length ? s_small[value - SmallMin] : value.ToString(CultureInfo.InvariantCulture);

    private const int SmallMin = -128;

    private static readonly string[] s_small = [.. Enumerable.Range(SmallMin, 1152).Select(n => n.ToString(CultureInfo.InvariantCulture))];

    /// <summary>A branch target's text, made once for each offset of the assembly's bodies named so far: the targets of a body's
    /// branches are its own offsets, and a label is named by many branches. A target shares <paramref name="names"/> with the tokens
    /// under a key no token has (a token's high byte is its table, never 0xFF).</summary>
    private static string Target(int offset, Dictionary<int, string> names)
    {
        int key = unchecked((int)0xFF000000) | offset;
        return names.TryGetValue(key, out string? text) ? text : names[key] = ObjectCodeText.Offset(offset);
    }

    /// <summary>The one naming of a metadata token the object code prints: an instruction's field, method, type, token or signature
    /// operand, and an exception-handling clause's catch type (<see cref="ObjectCodeMapReader"/>), each through
    /// <see cref="MetadataNames.Of"/> and named once per assembly in <paramref name="names"/>.</summary>
    public static string TokenName(MetadataReader metadata, int token, Dictionary<int, string> names) =>
        names.TryGetValue(token, out string? name) ? name : names[token] = MetadataNames.Of(metadata, MetadataTokens.EntityHandle(token));

    private static int ReadInt32(ImmutableArray<byte> il, ref int at)
    {
        int value = il[at] | (il[at + 1] << 8) | (il[at + 2] << 16) | (il[at + 3] << 24);
        at += 4;
        return value;
    }

    /// <summary>A string operand as ILDASM writes one: in quotation marks, a quotation mark, a backslash and a control character
    /// escaped.</summary>
    private static string Quoted(string value)
    {
        var text = new StringBuilder("\"");
        foreach (char c in value)
            text.Append(c switch
            {
                '"' => "\\\"",
                '\\' => "\\\\",
                '\n' => "\\n",
                '\r' => "\\r",
                '\t' => "\\t",
                _ when char.IsControl(c) => string.Create(CultureInfo.InvariantCulture, $"\\u{(int)c:X4}"),
                _ => c.ToString(),
            });
        return text.Append('"').ToString();
    }
}
