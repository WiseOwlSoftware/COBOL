// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Reflection;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Cecil;

/// <summary>
/// The seam's opcodes as Mono.Cecil's (kb/Work PB6834). The map goes BY ENCODING: each <see cref="IlOp"/> member's value
/// is its ECMA-335 encoding (Partition III, 1.2.1), and so is each Cecil <see cref="OpCode"/>'s <see cref="OpCode.Value"/>
/// (a two-byte instruction's <c>0xFExx</c> read as an unsigned 16-bit value). No name is compared, so the two libraries
/// cannot disagree about which instruction a member is.
/// </summary>
internal static class CecilOpCodes
{
    private static readonly FrozenDictionary<ushort, OpCode> s_byEncoding = typeof(OpCodes)
        .GetFields(BindingFlags.Public | BindingFlags.Static)
        .Where(static f => f.FieldType == typeof(OpCode))
        .Select(static f => (OpCode)f.GetValue(null)!)
        .ToFrozenDictionary(static op => unchecked((ushort)op.Value));

    /// <summary>Cecil's opcode for <paramref name="op"/>; an encoding Cecil does not know is a seam datum the writer
    /// cannot state, so it throws.</summary>
    public static OpCode Of(IlOp op) =>
        s_byEncoding.TryGetValue((ushort)op, out OpCode code)
            ? code
            : throw new IlModelException($"Mono.Cecil has no instruction with the encoding {(ushort)op:X4} ({op})");
}
