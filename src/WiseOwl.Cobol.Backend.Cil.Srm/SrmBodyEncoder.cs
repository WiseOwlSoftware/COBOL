// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Diagnostics;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// WRITES ONE FINISHED <see cref="IlBody"/> INTO THE IL STREAM (kb/Work PB6834; ECMA-335 II.25.4, III.1.2). Every
/// instruction is written in the form the body states, as its raw opcode bytes and its operand in the width that opcode
/// takes; displacements come from the body's own offsets; the max stack, the locals and the exception clauses (in the
/// body's order) are the body's. No <c>InstructionEncoder</c> helper runs, so nothing here picks a form. The body has
/// passed <see cref="IlModuleValidator"/>: its offsets are its forms' sizes and every operand fits its form.
/// </summary>
internal static class SrmBodyEncoder
{
    /// <summary>Writes <paramref name="body"/> of <paramref name="method"/> into <paramref name="il"/> and returns its offset
    /// in the IL stream.</summary>
    public static int Write(MethodBodyStreamEncoder stream, BlobBuilder il, IlMethodDef method, IlBody body, SrmReferences references,
        MetadataBuilder md, out StandaloneSignatureHandle localsSignature)
    {
        localsSignature = body.Locals.IsEmpty ? default : references.LocalsSignature(body.Locals);
        ImmutableArray<IlExceptionRegion> regions = body.Regions;
        bool small = ExceptionRegionEncoder.IsSmallRegionCount(regions.Length);
        foreach (IlExceptionRegion region in regions)
        {
            Bounds(body, region, out int tryOffset, out int tryLength, out int handlerOffset, out int handlerLength);
            small &= ExceptionRegionEncoder.IsSmallExceptionRegion(tryOffset, tryLength)
                && ExceptionRegionEncoder.IsSmallExceptionRegion(handlerOffset, handlerLength);
        }
        // The header form is the seam's (IlBody.TinyHeader). AddMethodBody chooses it itself; given no dynamic stack
        // allocation its rule is the seam's, and the byte it wrote is checked, so a library that chose otherwise throws.
        MethodBodyStreamEncoder.MethodBody encoded = stream.AddMethodBody(body.CodeSize, body.MaxStack, regions.Length, small,
            localsSignature, body.InitLocals ? MethodBodyAttributes.InitLocals : MethodBodyAttributes.None, hasDynamicStackAllocation: false);
        bool tiny = (il.ToArray(encoded.Offset, 1)[0] & 0x3) == 0x2;
        if (tiny != body.TinyHeader)
            throw new IlModelException($"{method}: System.Reflection.Metadata wrote a {(tiny ? "tiny" : "fat")} header; the seam states a {(body.TinyHeader ? "tiny" : "fat")} one");

        var writer = new BlobWriter(encoded.Instructions);
        for (int i = 0; i < body.Instructions.Length; i++) WriteInstruction(ref writer, body, i, references, md);

        foreach (IlExceptionRegion region in regions)
        {
            Bounds(body, region, out int tryOffset, out int tryLength, out int handlerOffset, out int handlerLength);
            switch (region.Kind)
            {
                case IlRegionKind.Catch:
                    encoded.ExceptionRegions.AddCatch(tryOffset, tryLength, handlerOffset, handlerLength, references.Type(region.CatchType!));
                    break;
                case IlRegionKind.Filter:
                    encoded.ExceptionRegions.AddFilter(tryOffset, tryLength, handlerOffset, handlerLength, body.OffsetOf(region.FilterStart));
                    break;
                case IlRegionKind.Finally:
                    encoded.ExceptionRegions.AddFinally(tryOffset, tryLength, handlerOffset, handlerLength);
                    break;
                case IlRegionKind.Fault:
                    encoded.ExceptionRegions.AddFault(tryOffset, tryLength, handlerOffset, handlerLength);
                    break;
                default:
                    throw new UnreachableException($"IlModuleValidator admits no {region.Kind} clause");
            }
        }
        return encoded.Offset;
    }

    private static void Bounds(IlBody body, IlExceptionRegion region, out int tryOffset, out int tryLength, out int handlerOffset, out int handlerLength)
    {
        tryOffset = body.OffsetOf(region.TryStart);
        tryLength = body.OffsetOf(region.TryEnd) - tryOffset;
        handlerOffset = body.OffsetOf(region.HandlerStart);
        handlerLength = body.OffsetOf(region.HandlerEnd) - handlerOffset;
    }

    private static void WriteInstruction(ref BlobWriter writer, IlBody body, int index, SrmReferences references, MetadataBuilder md)
    {
        IlInstruction ins = body.Instructions[index];
        ushort code = (ushort)ins.Op;
        if (code >= 0xFE00)
        {
            writer.WriteByte(0xFE);
            writer.WriteByte((byte)code);
        }
        else writer.WriteByte((byte)code);

        IlOperandKind operand = IlOpInfo.Of(ins.Op).Operand;
        int width = IlOpInfo.OperandSize(ins.Op);
        switch (operand)
        {
            case IlOperandKind.None:
                break;
            case IlOperandKind.Local or IlOperandKind.Argument:
                if (width == 1) writer.WriteByte((byte)ins.Value);
                else writer.WriteUInt16((ushort)ins.Value);
                break;
            case IlOperandKind.Int32:
                if (width == 1) writer.WriteSByte((sbyte)ins.Value);
                else writer.WriteInt32((int)ins.Value);
                break;
            case IlOperandKind.Float32:
                writer.WriteInt32((int)ins.Value);
                break;
            case IlOperandKind.Int64 or IlOperandKind.Float64:
                writer.WriteInt64(ins.Value);
                break;
            case IlOperandKind.String:
                writer.WriteInt32(MetadataTokens.GetToken(md.GetOrAddUserString((string)ins.Reference!)));
                break;
            case IlOperandKind.Type or IlOperandKind.Method or IlOperandKind.Field or IlOperandKind.Token:
                writer.WriteInt32(MetadataTokens.GetToken(ins.Reference switch
                {
                    IlType type => references.Type(type),
                    IlMethod method => references.Method(method),
                    IlField field => references.Field(field),
                    _ => throw new UnreachableException($"IlModuleValidator admits no {operand} operand of {ins.Reference?.GetType().Name ?? "null"}"),
                }));
                break;
            case IlOperandKind.Branch:
                {
                    int displacement = body.OffsetOf((int)ins.Value) - body.EndOffsetOf(index);
                    if (width == 1) writer.WriteSByte((sbyte)displacement);
                    else writer.WriteInt32(displacement);
                    break;
                }
            case IlOperandKind.Switch:
                {
                    var targets = (ImmutableArray<int>)ins.Reference!;
                    writer.WriteUInt32((uint)targets.Length);
                    foreach (int target in targets) writer.WriteInt32(body.OffsetOf(target) - body.EndOffsetOf(index));
                    break;
                }
            default:
                throw new UnreachableException($"IlModuleValidator admits no {operand} operand");
        }
    }
}
