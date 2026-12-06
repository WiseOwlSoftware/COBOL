// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// WRITES ONE FINISHED <see cref="IlBody"/> INTO THE IL STREAM (kb/Work PB6834; ECMA-335 II.25.4, III.1.2). Every
/// instruction is written in the form the body states, as its raw opcode bytes and its operand in the width that opcode
/// takes; displacements come from the body's own offsets; the max stack, the locals and the exception clauses (in the
/// body's order) are the body's. No <c>InstructionEncoder</c> helper runs, so nothing here picks a form. A datum the
/// form cannot hold (a short operand out of range, a macro whose implied operand is not the instruction's value, an
/// offset that disagrees with the body's) throws <see cref="IlModelException"/>.
/// </summary>
internal static class SrmBodyEncoder
{
    /// <summary>Writes <paramref name="body"/> of <paramref name="method"/> and returns its offset in the IL stream.</summary>
    public static int Write(MethodBodyStreamEncoder stream, IlMethodDef method, IlBody body, SrmReferences references,
        MetadataBuilder md, out StandaloneSignatureHandle localsSignature)
    {
        localsSignature = body.Locals.IsEmpty ? default : references.LocalsSignature(body.Locals);
        ImmutableArray<IlExceptionRegion> regions = body.Regions;
        bool small = ExceptionRegionEncoder.IsSmallRegionCount(regions.Length);
        bool localloc = false;
        foreach (IlExceptionRegion region in regions)
        {
            Bounds(body, region, out int tryOffset, out int tryLength, out int handlerOffset, out int handlerLength);
            small &= ExceptionRegionEncoder.IsSmallExceptionRegion(tryOffset, tryLength)
                && ExceptionRegionEncoder.IsSmallExceptionRegion(handlerOffset, handlerLength);
        }
        foreach (IlInstruction instruction in body.Instructions) localloc |= instruction.Op == IlOp.Localloc;

        MethodBodyStreamEncoder.MethodBody encoded = stream.AddMethodBody(body.CodeSize, body.MaxStack, regions.Length, small,
            localsSignature, body.InitLocals ? MethodBodyAttributes.InitLocals : MethodBodyAttributes.None, localloc);

        var writer = new BlobWriter(encoded.Instructions);
        for (int i = 0; i < body.Instructions.Length; i++)
        {
            if (writer.Offset != body.OffsetOf(i))
                throw new IlModelException($"{method}: instruction {i} is written at offset {writer.Offset}, and the body places it at {body.OffsetOf(i)}");
            WriteInstruction(ref writer, body, i, references, md, method);
        }
        if (writer.Offset != body.CodeSize || writer.RemainingBytes != 0)
            throw new IlModelException($"{method}: {writer.Offset} bytes of IL written for a body of {body.CodeSize}");

        foreach (IlExceptionRegion region in regions)
        {
            Bounds(body, region, out int tryOffset, out int tryLength, out int handlerOffset, out int handlerLength);
            switch (region.Kind)
            {
                case IlRegionKind.Catch:
                    encoded.ExceptionRegions.AddCatch(tryOffset, tryLength, handlerOffset, handlerLength,
                        references.Type(region.CatchType ?? throw new IlModelException($"{method}: a catch clause with no catch type")));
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
                    throw new IlModelException($"{method}: the SRM writer has no encoding for a {region.Kind} clause");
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

    private static void WriteInstruction(ref BlobWriter writer, IlBody body, int index, SrmReferences references, MetadataBuilder md, IlMethodDef method)
    {
        IlInstruction ins = body.Instructions[index];
        ushort code = (ushort)ins.Op;
        if (code >= 0xFE00)
        {
            writer.WriteByte(0xFE);
            writer.WriteByte((byte)code);
        }
        else writer.WriteByte((byte)code);

        IlOpInfo info = IlOpInfo.Of(ins.Op);
        int size = IlOpInfo.OperandSize(ins.Op, info.Operand == IlOperandKind.Switch ? ((ImmutableArray<int>)ins.Reference!).Length : 0);
        switch (info.Operand)
        {
            case IlOperandKind.None:
                if (Implied(ins.Op) is { } implied && implied != ins.Value)
                    throw new IlModelException($"{method}: instruction {index} is {ins.Op}, which states {implied}, for the value {ins.Value}");
                break;
            case IlOperandKind.Local or IlOperandKind.Argument:
                if (size == 1) writer.WriteByte(checked((byte)Fit(ins, index, method, byte.MinValue, byte.MaxValue)));
                else writer.WriteUInt16(checked((ushort)Fit(ins, index, method, ushort.MinValue, ushort.MaxValue)));
                break;
            case IlOperandKind.Int32:
                if (size == 1) writer.WriteSByte(checked((sbyte)Fit(ins, index, method, sbyte.MinValue, sbyte.MaxValue)));
                else writer.WriteInt32(checked((int)Fit(ins, index, method, int.MinValue, int.MaxValue)));
                break;
            case IlOperandKind.Float32:
                writer.WriteInt32(checked((int)Fit(ins, index, method, int.MinValue, int.MaxValue)));
                break;
            case IlOperandKind.Int64 or IlOperandKind.Float64:
                writer.WriteInt64(ins.Value);
                break;
            case IlOperandKind.String:
                writer.WriteInt32(MetadataTokens.GetToken(md.GetOrAddUserString(
                    ins.Reference as string ?? throw new IlModelException($"{method}: instruction {index} ({ins.Op}) names no string"))));
                break;
            case IlOperandKind.Type or IlOperandKind.Method or IlOperandKind.Field or IlOperandKind.Token:
                writer.WriteInt32(MetadataTokens.GetToken(ins.Reference switch
                {
                    IlType type when info.Operand is IlOperandKind.Type or IlOperandKind.Token => references.Type(type),
                    IlMethod m when info.Operand is IlOperandKind.Method or IlOperandKind.Token => references.Method(m),
                    IlField f when info.Operand is IlOperandKind.Field or IlOperandKind.Token => references.Field(f),
                    _ => throw new IlModelException($"{method}: instruction {index} ({ins.Op}) takes a {info.Operand} and names {ins.Reference?.GetType().Name ?? "nothing"}"),
                }));
                break;
            case IlOperandKind.Branch:
                {
                    int displacement = Target(body, (int)ins.Value, index, method) - body.EndOffsetOf(index);
                    if (size == 1)
                    {
                        if (displacement is < sbyte.MinValue or > sbyte.MaxValue)
                            throw new IlModelException($"{method}: instruction {index} ({ins.Op}) is a short branch over {displacement} bytes");
                        writer.WriteSByte((sbyte)displacement);
                    }
                    else writer.WriteInt32(displacement);
                    break;
                }
            case IlOperandKind.Switch:
                {
                    var targets = (ImmutableArray<int>)ins.Reference!;
                    writer.WriteUInt32((uint)targets.Length);
                    foreach (int target in targets) writer.WriteInt32(Target(body, target, index, method) - body.EndOffsetOf(index));
                    break;
                }
            default:
                throw new IlModelException($"{method}: the SRM writer has no encoding for a {info.Operand} operand ({ins.Op})");
        }
    }

    private static int Target(IlBody body, int target, int index, IlMethodDef method) =>
        (uint)target < (uint)body.Instructions.Length
            ? body.OffsetOf(target)
            : throw new IlModelException($"{method}: instruction {index} branches to instruction {target} of {body.Instructions.Length}");

    private static long Fit(IlInstruction ins, int index, IlMethodDef method, long min, long max) =>
        ins.Value >= min && ins.Value <= max
            ? ins.Value
            : throw new IlModelException($"{method}: instruction {index} ({ins.Op}) cannot hold the operand {ins.Value}");

    /// <summary>The operand a macro form states by its opcode (<c>ldloc.2</c> states 2, <c>ldc.i4.m1</c> states -1); null
    /// for an instruction that states none. The difference is taken over int: an IlOp difference is the enum's unsigned underlying type, so ldc.i4.m1 would wrap to 65535.</summary>
    private static long? Implied(IlOp op) => op switch
    {
        >= IlOp.Ldarg_0 and <= IlOp.Ldarg_3 => (int)op - (int)IlOp.Ldarg_0,
        >= IlOp.Ldloc_0 and <= IlOp.Ldloc_3 => (int)op - (int)IlOp.Ldloc_0,
        >= IlOp.Stloc_0 and <= IlOp.Stloc_3 => (int)op - (int)IlOp.Stloc_0,
        >= IlOp.Ldc_I4_M1 and <= IlOp.Ldc_I4_8 => (int)op - (int)IlOp.Ldc_I4_0,
        _ => null,
    };
}
