// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// The CIL instructions of the writer seam (kb/Work PB6834; DESIGN-backend-abstraction section 3.5). Each member's value
/// IS its ECMA-335 encoding (Partition III, 1.2.1): a one-byte instruction is its byte, a two-byte instruction is
/// <c>0xFE00 | second byte</c>. A writer maps a member to its library's opcode by that value and never by name, so no
/// library's opcode type crosses the seam and the two writers cannot disagree about an encoding.
/// <para>The lowering emits the LONG form of every instruction that has a short one (<see cref="Br"/>, <see cref="Ldloc"/>,
/// <see cref="Ldc_I4"/>, ...); <see cref="IlBodyBuilder"/> refuses a short form from it and
/// chooses each final form itself, once, so no writer and no lowering arm picks an instruction form.</para>
/// </summary>
public enum IlOp : ushort
{
#pragma warning disable CS1591 // the members are the ECMA-335 instruction names
    Nop = 0x00, Break = 0x01,
    Ldarg_0 = 0x02, Ldarg_1 = 0x03, Ldarg_2 = 0x04, Ldarg_3 = 0x05,
    Ldloc_0 = 0x06, Ldloc_1 = 0x07, Ldloc_2 = 0x08, Ldloc_3 = 0x09,
    Stloc_0 = 0x0A, Stloc_1 = 0x0B, Stloc_2 = 0x0C, Stloc_3 = 0x0D,
    Ldarg_S = 0x0E, Ldarga_S = 0x0F, Starg_S = 0x10, Ldloc_S = 0x11, Ldloca_S = 0x12, Stloc_S = 0x13,
    Ldnull = 0x14,
    Ldc_I4_M1 = 0x15, Ldc_I4_0 = 0x16, Ldc_I4_1 = 0x17, Ldc_I4_2 = 0x18, Ldc_I4_3 = 0x19, Ldc_I4_4 = 0x1A,
    Ldc_I4_5 = 0x1B, Ldc_I4_6 = 0x1C, Ldc_I4_7 = 0x1D, Ldc_I4_8 = 0x1E,
    Ldc_I4_S = 0x1F, Ldc_I4 = 0x20, Ldc_I8 = 0x21, Ldc_R4 = 0x22, Ldc_R8 = 0x23,
    Dup = 0x25, Pop = 0x26,
    Call = 0x28, Ret = 0x2A,
    Br_S = 0x2B, Brfalse_S = 0x2C, Brtrue_S = 0x2D, Beq_S = 0x2E, Bge_S = 0x2F, Bgt_S = 0x30, Ble_S = 0x31, Blt_S = 0x32,
    Bne_Un_S = 0x33, Bge_Un_S = 0x34, Bgt_Un_S = 0x35, Ble_Un_S = 0x36, Blt_Un_S = 0x37,
    Br = 0x38, Brfalse = 0x39, Brtrue = 0x3A, Beq = 0x3B, Bge = 0x3C, Bgt = 0x3D, Ble = 0x3E, Blt = 0x3F,
    Bne_Un = 0x40, Bge_Un = 0x41, Bgt_Un = 0x42, Ble_Un = 0x43, Blt_Un = 0x44,
    Switch = 0x45,
    Ldind_I1 = 0x46, Ldind_U1 = 0x47, Ldind_I2 = 0x48, Ldind_U2 = 0x49, Ldind_I4 = 0x4A, Ldind_U4 = 0x4B,
    Ldind_I8 = 0x4C, Ldind_I = 0x4D, Ldind_R4 = 0x4E, Ldind_R8 = 0x4F, Ldind_Ref = 0x50,
    Stind_Ref = 0x51, Stind_I1 = 0x52, Stind_I2 = 0x53, Stind_I4 = 0x54, Stind_I8 = 0x55, Stind_R4 = 0x56, Stind_R8 = 0x57,
    Add = 0x58, Sub = 0x59, Mul = 0x5A, Div = 0x5B, Div_Un = 0x5C, Rem = 0x5D, Rem_Un = 0x5E,
    And = 0x5F, Or = 0x60, Xor = 0x61, Shl = 0x62, Shr = 0x63, Shr_Un = 0x64, Neg = 0x65, Not = 0x66,
    Conv_I1 = 0x67, Conv_I2 = 0x68, Conv_I4 = 0x69, Conv_I8 = 0x6A, Conv_R4 = 0x6B, Conv_R8 = 0x6C, Conv_U4 = 0x6D, Conv_U8 = 0x6E,
    Callvirt = 0x6F, Cpobj = 0x70, Ldobj = 0x71, Ldstr = 0x72, Newobj = 0x73, Castclass = 0x74, Isinst = 0x75,
    Conv_R_Un = 0x76, Unbox = 0x79, Throw = 0x7A,
    Ldfld = 0x7B, Ldflda = 0x7C, Stfld = 0x7D, Ldsfld = 0x7E, Ldsflda = 0x7F, Stsfld = 0x80, Stobj = 0x81,
    Conv_Ovf_I1_Un = 0x82, Conv_Ovf_I2_Un = 0x83, Conv_Ovf_I4_Un = 0x84, Conv_Ovf_I8_Un = 0x85,
    Conv_Ovf_U1_Un = 0x86, Conv_Ovf_U2_Un = 0x87, Conv_Ovf_U4_Un = 0x88, Conv_Ovf_U8_Un = 0x89,
    Conv_Ovf_I_Un = 0x8A, Conv_Ovf_U_Un = 0x8B,
    Box = 0x8C, Newarr = 0x8D, Ldlen = 0x8E, Ldelema = 0x8F,
    Ldelem_I1 = 0x90, Ldelem_U1 = 0x91, Ldelem_I2 = 0x92, Ldelem_U2 = 0x93, Ldelem_I4 = 0x94, Ldelem_U4 = 0x95,
    Ldelem_I8 = 0x96, Ldelem_I = 0x97, Ldelem_R4 = 0x98, Ldelem_R8 = 0x99, Ldelem_Ref = 0x9A,
    Stelem_I = 0x9B, Stelem_I1 = 0x9C, Stelem_I2 = 0x9D, Stelem_I4 = 0x9E, Stelem_I8 = 0x9F, Stelem_R4 = 0xA0,
    Stelem_R8 = 0xA1, Stelem_Ref = 0xA2,
    Ldelem = 0xA3, Stelem = 0xA4, Unbox_Any = 0xA5,
    Conv_Ovf_I1 = 0xB3, Conv_Ovf_U1 = 0xB4, Conv_Ovf_I2 = 0xB5, Conv_Ovf_U2 = 0xB6, Conv_Ovf_I4 = 0xB7,
    Conv_Ovf_U4 = 0xB8, Conv_Ovf_I8 = 0xB9, Conv_Ovf_U8 = 0xBA,
    Ckfinite = 0xC3, Ldtoken = 0xD0,
    Conv_U2 = 0xD1, Conv_U1 = 0xD2, Conv_I = 0xD3, Conv_Ovf_I = 0xD4, Conv_Ovf_U = 0xD5,
    Add_Ovf = 0xD6, Add_Ovf_Un = 0xD7, Mul_Ovf = 0xD8, Mul_Ovf_Un = 0xD9, Sub_Ovf = 0xDA, Sub_Ovf_Un = 0xDB,
    Endfinally = 0xDC, Leave = 0xDD, Leave_S = 0xDE, Stind_I = 0xDF, Conv_U = 0xE0,
    Ceq = 0xFE01, Cgt = 0xFE02, Cgt_Un = 0xFE03, Clt = 0xFE04, Clt_Un = 0xFE05,
    Ldftn = 0xFE06, Ldvirtftn = 0xFE07,
    Ldarg = 0xFE09, Ldarga = 0xFE0A, Starg = 0xFE0B, Ldloc = 0xFE0C, Ldloca = 0xFE0D, Stloc = 0xFE0E,
    Localloc = 0xFE0F, Endfilter = 0xFE11, Volatile = 0xFE13, Initobj = 0xFE15, Constrained = 0xFE16,
    Cpblk = 0xFE17, Initblk = 0xFE18, Rethrow = 0xFE1A, Sizeof = 0xFE1C, Readonly = 0xFE1E,
#pragma warning restore CS1591
}

/// <summary>What follows an instruction's opcode in the IL stream (ECMA-335 III.1.2), and so what its
/// <see cref="IlInstruction"/> carries.</summary>
public enum IlOperandKind : byte
{
    /// <summary>Nothing.</summary>
    None,
    /// <summary>A local's slot: <see cref="IlInstruction.Value"/>; one byte in a short form, two in a long one.</summary>
    Local,
    /// <summary>An argument's index (0 is <c>this</c> in an instance method): <see cref="IlInstruction.Value"/>.</summary>
    Argument,
    /// <summary>A 32-bit integer (8 bits in <see cref="IlOp.Ldc_I4_S"/>): <see cref="IlInstruction.Value"/>.</summary>
    Int32,
    /// <summary>A 64-bit integer: <see cref="IlInstruction.Value"/>.</summary>
    Int64,
    /// <summary>A 32-bit float: <see cref="IlInstruction.Value"/> holds its bits (<see cref="BitConverter.SingleToInt32Bits"/>).</summary>
    Float32,
    /// <summary>A 64-bit float: <see cref="IlInstruction.Value"/> holds its bits (<see cref="BitConverter.DoubleToInt64Bits"/>).</summary>
    Float64,
    /// <summary>A user string: <see cref="IlInstruction.Reference"/> is the <see cref="string"/>.</summary>
    String,
    /// <summary>A type: <see cref="IlInstruction.Reference"/> is an <see cref="IlType"/>.</summary>
    Type,
    /// <summary>A method: <see cref="IlInstruction.Reference"/> is an <see cref="IlMethod"/>.</summary>
    Method,
    /// <summary>A field: <see cref="IlInstruction.Reference"/> is an <see cref="IlField"/>.</summary>
    Field,
    /// <summary>A type, method or field (<see cref="IlOp.Ldtoken"/>): <see cref="IlInstruction.Reference"/>.</summary>
    Token,
    /// <summary>A branch: in a finished body <see cref="IlInstruction.Value"/> is the TARGET INSTRUCTION'S INDEX
    /// (the body's instruction count for a branch to its end is never legal); the displacement is the writer's to
    /// encode in the width the opcode states.</summary>
    Branch,
    /// <summary>A jump table: <see cref="IlInstruction.Reference"/> is an <c>int[]</c> of target instruction indexes.</summary>
    Switch,
}

/// <summary>How control leaves an instruction; the stack-depth walk and the writers' reachability read it.</summary>
public enum IlFlow : byte
{
    /// <summary>To the next instruction.</summary>
    Next,
    /// <summary>To the target only.</summary>
    Branch,
    /// <summary>To the target or the next instruction.</summary>
    ConditionalBranch,
    /// <summary>To any jump-table target or the next instruction.</summary>
    Switch,
    /// <summary>Out of a protected region to the target, emptying the evaluation stack.</summary>
    Leave,
    /// <summary>Nowhere in this body: <c>ret</c>, <c>throw</c>, <c>rethrow</c>, <c>endfinally</c>, <c>endfilter</c>.</summary>
    Exit,
    /// <summary>A prefix: it modifies the instruction that follows.</summary>
    Prefix,
}

/// <summary>One instruction's static facts (ECMA-335 III): its operand, its fixed stack effect and its flow.</summary>
/// <param name="Operand">What follows the opcode.</param>
/// <param name="Pops">Values popped; <see cref="Variable"/> when the operand's signature decides (a call, <c>newobj</c>, <c>ret</c>).</param>
/// <param name="Pushes">Values pushed; <see cref="Variable"/> likewise.</param>
/// <param name="Flow">How control leaves it.</param>
/// <param name="Long">For a short form, the long form it abbreviates; else the instruction itself.</param>
public readonly record struct IlOpInfo(IlOperandKind Operand, sbyte Pops, sbyte Pushes, IlFlow Flow, IlOp Long)
{
    /// <summary>The stack effect depends on the operand.</summary>
    public const sbyte Variable = -1;

    /// <summary>The bytes of the opcode itself: 1, or 2 for an <c>0xFE</c>-prefixed instruction.</summary>
    public static int OpcodeSize(IlOp op) => (ushort)op >= 0xFE00 ? 2 : 1;

    /// <summary>The bytes of the operand of <paramref name="op"/> in the IL stream (a jump table's depend on its length:
    /// <paramref name="switchTargets"/>).</summary>
    public static int OperandSize(IlOp op, int switchTargets = 0) => op switch
    {
        IlOp.Ldarg_S or IlOp.Ldarga_S or IlOp.Starg_S or IlOp.Ldloc_S or IlOp.Ldloca_S or IlOp.Stloc_S or IlOp.Ldc_I4_S => 1,
        >= IlOp.Br_S and <= IlOp.Blt_Un_S or IlOp.Leave_S => 1,
        IlOp.Ldarg or IlOp.Ldarga or IlOp.Starg or IlOp.Ldloc or IlOp.Ldloca or IlOp.Stloc => 2,
        IlOp.Ldc_I8 or IlOp.Ldc_R8 => 8,
        IlOp.Switch => 4 + 4 * switchTargets,
        _ => Of(op).Operand == IlOperandKind.None ? 0 : 4,
    };

    /// <summary>The facts of <paramref name="op"/>. An instruction this table does not hold is not part of the seam, and
    /// asking for one throws: a writer or a lowering arm never guesses a stack effect.</summary>
    public static IlOpInfo Of(IlOp op)
    {
        // indexed by the opcode's last byte in the table of its first (one-byte opcodes, then the 0xFE-prefixed ones): every pass over a body asks this for every
        // instruction, and a hashed lookup there was a measured share of the IL emitter's time (kb/Work PB7254)
        ushort value = (ushort)op;
        IlOpInfo?[]? page = value < 0x100 ? s_oneByte : (value & 0xFF00) == 0xFE00 ? s_twoByte : null;
        return page?[value & 0xFF] ?? throw new IlModelException($"the IL model has no instruction {value:X4}");
    }

    /// <summary>Whether <paramref name="op"/> is a short form the body builder chooses (never the lowering).</summary>
    public static bool IsShortForm(IlOp op) => Of(op).Long != op;

    private static readonly IlOpInfo?[] s_oneByte = new IlOpInfo?[0x100], s_twoByte = new IlOpInfo?[0x100];

    static IlOpInfo()
    {
        foreach ((IlOp op, IlOpInfo info) in Build())
            ((ushort)op < 0x100 ? s_oneByte : (ushort)op >> 8 == 0xFE ? s_twoByte : throw new InvalidOperationException($"the opcode {(ushort)op:X4} has no one-byte or 0xFE page"))[(ushort)op & 0xFF] = info;
    }

    private static Dictionary<IlOp, IlOpInfo> Build()
    {
        var t = new Dictionary<IlOp, IlOpInfo>(256);
        void Add(IlOperandKind operand, int pops, int pushes, IlFlow flow, params ReadOnlySpan<IlOp> ops)
        {
            foreach (IlOp op in ops) t.Add(op, new IlOpInfo(operand, (sbyte)pops, (sbyte)pushes, flow, op));
        }
        void Short(IlOperandKind operand, int pops, int pushes, IlFlow flow, IlOp longForm, params ReadOnlySpan<IlOp> ops)
        {
            foreach (IlOp op in ops) t.Add(op, new IlOpInfo(operand, (sbyte)pops, (sbyte)pushes, flow, longForm));
        }
        const IlOperandKind none = IlOperandKind.None;
        const IlFlow next = IlFlow.Next;

        Add(none, 0, 0, next, IlOp.Nop, IlOp.Break);
        Add(IlOperandKind.Argument, 0, 1, next, IlOp.Ldarg, IlOp.Ldarga);
        Add(IlOperandKind.Argument, 1, 0, next, IlOp.Starg);
        Add(IlOperandKind.Local, 0, 1, next, IlOp.Ldloc, IlOp.Ldloca);
        Add(IlOperandKind.Local, 1, 0, next, IlOp.Stloc);
        Short(none, 0, 1, next, IlOp.Ldarg, IlOp.Ldarg_0, IlOp.Ldarg_1, IlOp.Ldarg_2, IlOp.Ldarg_3);
        Short(IlOperandKind.Argument, 0, 1, next, IlOp.Ldarg, IlOp.Ldarg_S);
        Short(IlOperandKind.Argument, 0, 1, next, IlOp.Ldarga, IlOp.Ldarga_S);
        Short(IlOperandKind.Argument, 1, 0, next, IlOp.Starg, IlOp.Starg_S);
        Short(none, 0, 1, next, IlOp.Ldloc, IlOp.Ldloc_0, IlOp.Ldloc_1, IlOp.Ldloc_2, IlOp.Ldloc_3);
        Short(none, 1, 0, next, IlOp.Stloc, IlOp.Stloc_0, IlOp.Stloc_1, IlOp.Stloc_2, IlOp.Stloc_3);
        Short(IlOperandKind.Local, 0, 1, next, IlOp.Ldloc, IlOp.Ldloc_S);
        Short(IlOperandKind.Local, 0, 1, next, IlOp.Ldloca, IlOp.Ldloca_S);
        Short(IlOperandKind.Local, 1, 0, next, IlOp.Stloc, IlOp.Stloc_S);
        Add(none, 0, 1, next, IlOp.Ldnull);
        Add(IlOperandKind.Int32, 0, 1, next, IlOp.Ldc_I4);
        Short(none, 0, 1, next, IlOp.Ldc_I4, IlOp.Ldc_I4_M1, IlOp.Ldc_I4_0, IlOp.Ldc_I4_1, IlOp.Ldc_I4_2, IlOp.Ldc_I4_3,
            IlOp.Ldc_I4_4, IlOp.Ldc_I4_5, IlOp.Ldc_I4_6, IlOp.Ldc_I4_7, IlOp.Ldc_I4_8);
        Short(IlOperandKind.Int32, 0, 1, next, IlOp.Ldc_I4, IlOp.Ldc_I4_S);
        Add(IlOperandKind.Int64, 0, 1, next, IlOp.Ldc_I8);
        Add(IlOperandKind.Float32, 0, 1, next, IlOp.Ldc_R4);
        Add(IlOperandKind.Float64, 0, 1, next, IlOp.Ldc_R8);
        Add(none, 1, 2, next, IlOp.Dup);
        Add(none, 1, 0, next, IlOp.Pop);
        Add(IlOperandKind.Method, IlOpInfo.Variable, IlOpInfo.Variable, next, IlOp.Call, IlOp.Callvirt, IlOp.Newobj);
        Add(none, IlOpInfo.Variable, 0, IlFlow.Exit, IlOp.Ret);

        Add(IlOperandKind.Branch, 0, 0, IlFlow.Branch, IlOp.Br);
        Add(IlOperandKind.Branch, 1, 0, IlFlow.ConditionalBranch, IlOp.Brfalse, IlOp.Brtrue);
        Add(IlOperandKind.Branch, 2, 0, IlFlow.ConditionalBranch, IlOp.Beq, IlOp.Bge, IlOp.Bgt, IlOp.Ble, IlOp.Blt,
            IlOp.Bne_Un, IlOp.Bge_Un, IlOp.Bgt_Un, IlOp.Ble_Un, IlOp.Blt_Un);
        Short(IlOperandKind.Branch, 0, 0, IlFlow.Branch, IlOp.Br, IlOp.Br_S);
        Short(IlOperandKind.Branch, 1, 0, IlFlow.ConditionalBranch, IlOp.Brfalse, IlOp.Brfalse_S);
        Short(IlOperandKind.Branch, 1, 0, IlFlow.ConditionalBranch, IlOp.Brtrue, IlOp.Brtrue_S);
        for (IlOp s = IlOp.Beq_S; s <= IlOp.Blt_Un_S; s++)
            Short(IlOperandKind.Branch, 2, 0, IlFlow.ConditionalBranch, (IlOp)((ushort)s + (IlOp.Br - IlOp.Br_S)), s);
        Add(IlOperandKind.Switch, 1, 0, IlFlow.Switch, IlOp.Switch);
        Add(IlOperandKind.Branch, 0, 0, IlFlow.Leave, IlOp.Leave);
        Short(IlOperandKind.Branch, 0, 0, IlFlow.Leave, IlOp.Leave, IlOp.Leave_S);

        Add(none, 1, 1, next, IlOp.Ldind_I1, IlOp.Ldind_U1, IlOp.Ldind_I2, IlOp.Ldind_U2, IlOp.Ldind_I4, IlOp.Ldind_U4,
            IlOp.Ldind_I8, IlOp.Ldind_I, IlOp.Ldind_R4, IlOp.Ldind_R8, IlOp.Ldind_Ref);
        Add(none, 2, 0, next, IlOp.Stind_Ref, IlOp.Stind_I1, IlOp.Stind_I2, IlOp.Stind_I4, IlOp.Stind_I8, IlOp.Stind_R4,
            IlOp.Stind_R8, IlOp.Stind_I);
        Add(none, 2, 1, next, IlOp.Add, IlOp.Sub, IlOp.Mul, IlOp.Div, IlOp.Div_Un, IlOp.Rem, IlOp.Rem_Un, IlOp.And, IlOp.Or,
            IlOp.Xor, IlOp.Shl, IlOp.Shr, IlOp.Shr_Un, IlOp.Add_Ovf, IlOp.Add_Ovf_Un, IlOp.Mul_Ovf, IlOp.Mul_Ovf_Un,
            IlOp.Sub_Ovf, IlOp.Sub_Ovf_Un, IlOp.Ceq, IlOp.Cgt, IlOp.Cgt_Un, IlOp.Clt, IlOp.Clt_Un);
        Add(none, 1, 1, next, IlOp.Neg, IlOp.Not, IlOp.Ckfinite, IlOp.Ldlen, IlOp.Localloc,
            IlOp.Conv_I1, IlOp.Conv_I2, IlOp.Conv_I4, IlOp.Conv_I8, IlOp.Conv_R4, IlOp.Conv_R8, IlOp.Conv_U4, IlOp.Conv_U8,
            IlOp.Conv_R_Un, IlOp.Conv_U2, IlOp.Conv_U1, IlOp.Conv_I, IlOp.Conv_U, IlOp.Conv_Ovf_I, IlOp.Conv_Ovf_U,
            IlOp.Conv_Ovf_I1, IlOp.Conv_Ovf_U1, IlOp.Conv_Ovf_I2, IlOp.Conv_Ovf_U2, IlOp.Conv_Ovf_I4, IlOp.Conv_Ovf_U4,
            IlOp.Conv_Ovf_I8, IlOp.Conv_Ovf_U8, IlOp.Conv_Ovf_I1_Un, IlOp.Conv_Ovf_I2_Un, IlOp.Conv_Ovf_I4_Un,
            IlOp.Conv_Ovf_I8_Un, IlOp.Conv_Ovf_U1_Un, IlOp.Conv_Ovf_U2_Un, IlOp.Conv_Ovf_U4_Un, IlOp.Conv_Ovf_U8_Un,
            IlOp.Conv_Ovf_I_Un, IlOp.Conv_Ovf_U_Un);
        Add(IlOperandKind.Type, 2, 0, next, IlOp.Cpobj, IlOp.Stobj);
        Add(IlOperandKind.Type, 1, 1, next, IlOp.Ldobj, IlOp.Castclass, IlOp.Isinst, IlOp.Unbox, IlOp.Unbox_Any, IlOp.Box, IlOp.Newarr);
        Add(IlOperandKind.Type, 2, 1, next, IlOp.Ldelema, IlOp.Ldelem);
        Add(IlOperandKind.Type, 3, 0, next, IlOp.Stelem);
        Add(IlOperandKind.Type, 1, 0, next, IlOp.Initobj);
        Add(IlOperandKind.Type, 0, 1, next, IlOp.Sizeof);
        Add(IlOperandKind.Type, 0, 0, IlFlow.Prefix, IlOp.Constrained);
        Add(none, 0, 0, IlFlow.Prefix, IlOp.Volatile, IlOp.Readonly);
        Add(IlOperandKind.String, 0, 1, next, IlOp.Ldstr);
        Add(none, 1, 0, IlFlow.Exit, IlOp.Throw);
        Add(none, 0, 0, IlFlow.Exit, IlOp.Rethrow, IlOp.Endfinally);
        Add(none, 1, 0, IlFlow.Exit, IlOp.Endfilter);
        Add(IlOperandKind.Field, 1, 1, next, IlOp.Ldfld, IlOp.Ldflda);
        Add(IlOperandKind.Field, 2, 0, next, IlOp.Stfld);
        Add(IlOperandKind.Field, 0, 1, next, IlOp.Ldsfld, IlOp.Ldsflda);
        Add(IlOperandKind.Field, 1, 0, next, IlOp.Stsfld);
        Add(none, 2, 1, next, IlOp.Ldelem_I1, IlOp.Ldelem_U1, IlOp.Ldelem_I2, IlOp.Ldelem_U2, IlOp.Ldelem_I4, IlOp.Ldelem_U4,
            IlOp.Ldelem_I8, IlOp.Ldelem_I, IlOp.Ldelem_R4, IlOp.Ldelem_R8, IlOp.Ldelem_Ref);
        Add(none, 3, 0, next, IlOp.Stelem_I, IlOp.Stelem_I1, IlOp.Stelem_I2, IlOp.Stelem_I4, IlOp.Stelem_I8, IlOp.Stelem_R4,
            IlOp.Stelem_R8, IlOp.Stelem_Ref, IlOp.Cpblk, IlOp.Initblk);
        Add(IlOperandKind.Token, 0, 1, next, IlOp.Ldtoken);
        Add(IlOperandKind.Method, 0, 1, next, IlOp.Ldftn);
        Add(IlOperandKind.Method, 1, 1, next, IlOp.Ldvirtftn);
        return t;
    }
}

/// <summary>The IL model was asked for something it cannot state or was handed a body that is not valid CIL (an unmarked
/// label, a stack underflow, a region whose bounds are out of order, a short form from the lowering). It is a defect of
/// the compiler, never of the user's program, and it is thrown before any writer runs so that neither library's silent
/// failure (kb/Work PB6834: Mono.Cecil truncates an over-long <c>br.s</c>; System.Reflection.Metadata serializes unsorted
/// local scopes) can be reached. A writer throws it too, for a seam datum it cannot encode.</summary>
public sealed class IlModelException(string message) : InvalidOperationException(message);
