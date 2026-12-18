// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// <see cref="IlBodyBuilder"/>, THE ONE PLACE INSTRUCTION FORMS, OFFSETS AND MAX STACK ARE DECIDED (kb/Work PB6834 package
/// P3). Every expected value is derived from ECMA-335 Partition III, not read from the builder: an opcode's size is its
/// encoding (1 byte, or 2 for an <c>0xFE</c>-prefixed one) plus its operand (III.1.2.1, the operand column of each
/// instruction's entry); a branch's displacement is relative to the START OF THE NEXT INSTRUCTION (III.3.15 <c>br</c>:
/// "the target is expressed as a signed offset from the beginning of the instruction following"); a short branch holds
/// an <c>int8</c>, so it reaches -128..127; the max stack is the greatest depth any path reaches (III.1.7.4), a
/// handler entered with the exception object on the stack for catch and filter and with it empty for finally and fault
/// (III.1.7.5, I.12.4.2), and code no path reaches is entered with an empty stack.
/// </summary>
public sealed class IlBodyBuilderTests
{
    private static readonly IlType I4 = IlPrimitiveType.Of(IlPrimitive.Int32);
    private static readonly IlMethodSignature VoidStatic = new(false, IlPrimitiveType.Of(IlPrimitive.Void), []);
    private static readonly IlMethodSignature IntStatic = new(false, I4, []);

    private static IlBody Build(Action<IlBodyBuilder> emit, IlMethodSignature? signature = null)
    {
        var b = new IlBodyBuilder();
        emit(b);
        return b.Build(signature ?? VoidStatic);
    }

    private static void Nops(IlBodyBuilder b, int count)
    {
        for (int i = 0; i < count; i++) b.Emit(IlOp.Nop);
    }

    // ---- Branch sizing --------------------------------------------------------------------------------------------

    /// <summary><c>br L; nop x N; L: ret</c>: the displacement is N (from the end of the branch). N = 127 fits an int8
    /// (<c>br.s</c>, 2 bytes: code 2 + 127 + 1 = 130); N = 128 does not (<c>br</c>, 5 bytes: 5 + 128 + 1 = 134).</summary>
    [Theory]
    [InlineData(127, IlOp.Br_S, 130)]
    [InlineData(128, IlOp.Br, 134)]
    public void AForwardBranch_IsShortExactlyWhenItsDisplacementFitsAByte(int span, IlOp expected, int codeSize)
    {
        IlBody body = Build(b =>
        {
            IlLabel l = b.DefineLabel();
            b.Branch(IlOp.Br, l);
            Nops(b, span);
            b.MarkLabel(l);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal(expected, body.Instructions[0].Op);
        Assert.Equal(span + 1, (int)body.Instructions[0].Value);   // the target is the ret's index
        Assert.Equal(codeSize, body.CodeSize);
        Assert.Equal(body.CodeSize - 1, body.OffsetOf(span + 1));
    }

    /// <summary><c>L: nop x N; br L</c>: a short branch's displacement is -(N + 2) (its own two bytes included); it
    /// fits for N = 126 (-128) and not for N = 127 (-129).</summary>
    [Theory]
    [InlineData(126, IlOp.Br_S)]
    [InlineData(127, IlOp.Br)]
    public void ABackwardBranch_IsShortExactlyWhenItsDisplacementFitsAByte(int span, IlOp expected)
    {
        IlBody body = Build(b =>
        {
            IlLabel l = b.MarkNewLabel();
            Nops(b, span);
            b.Branch(IlOp.Br, l);
        });
        Assert.Equal(expected, body.Instructions[span].Op);
    }

    /// <summary>Every conditional branch and <c>leave</c> has its short form at the opcode ECMA-335 gives it
    /// (III.3.x: <c>beq.s</c> 0x2E ... <c>blt.un.s</c> 0x37, <c>leave.s</c> 0xDE).</summary>
    [Theory]
    [InlineData(IlOp.Brfalse, IlOp.Brfalse_S, 1)]
    [InlineData(IlOp.Brtrue, IlOp.Brtrue_S, 1)]
    [InlineData(IlOp.Beq, IlOp.Beq_S, 2)]
    [InlineData(IlOp.Bge, IlOp.Bge_S, 2)]
    [InlineData(IlOp.Bgt, IlOp.Bgt_S, 2)]
    [InlineData(IlOp.Ble, IlOp.Ble_S, 2)]
    [InlineData(IlOp.Blt, IlOp.Blt_S, 2)]
    [InlineData(IlOp.Bne_Un, IlOp.Bne_Un_S, 2)]
    [InlineData(IlOp.Bge_Un, IlOp.Bge_Un_S, 2)]
    [InlineData(IlOp.Bgt_Un, IlOp.Bgt_Un_S, 2)]
    [InlineData(IlOp.Ble_Un, IlOp.Ble_Un_S, 2)]
    [InlineData(IlOp.Blt_Un, IlOp.Blt_Un_S, 2)]
    public void EveryConditionalBranch_HasItsShortForm(IlOp longForm, IlOp shortForm, int operands)
    {
        IlBody body = Build(b =>
        {
            IlLabel l = b.DefineLabel();
            for (int i = 0; i < operands; i++) b.Emit(IlOp.Ldc_I4, 0);
            b.Branch(longForm, l);
            b.MarkLabel(l);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal(shortForm, body.Instructions[operands].Op);
        Assert.Equal((ushort)shortForm, (ushort)longForm - 13);   // III: each short form is 13 (0x0D) below its long form
    }

    /// <summary>Lengthening one branch can push another over the edge: <c>br A; br B; nop x 125; A: nop x 3; B: ret</c>.
    /// <c>br B</c> spans 128 bytes, so it is long (5 bytes); then <c>br A</c> spans 5 + 125 = 130, so it is long too, although
    /// with <c>br B</c> short it would have spanned 127. The sizing must iterate to see it.</summary>
    [Fact]
    public void Sizing_Iterates_WhenOneLongBranchPushesAnotherOverTheEdge()
    {
        IlBody body = Build(b =>
        {
            IlLabel a = b.DefineLabel(), c = b.DefineLabel();
            b.Branch(IlOp.Br, a);
            b.Branch(IlOp.Br, c);
            Nops(b, 125);
            b.MarkLabel(a);
            Nops(b, 3);
            b.MarkLabel(c);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal(IlOp.Br, body.Instructions[0].Op);
        Assert.Equal(IlOp.Br, body.Instructions[1].Op);
        Assert.Equal(5 + 5 + 125 + 3 + 1, body.CodeSize);
    }

    /// <summary>The sizing finds the LEAST fixed point. <c>L: br A; nop x 124; br L; A: ret</c> is consistent with both
    /// branches short (displacements 124 + 2 = 126 and -(2 + 124 + 2) = -128) AND with both long (129 and -134, neither
    /// fits): the builder must choose short, never an over-long pair.</summary>
    [Fact]
    public void Sizing_ChoosesTheLeastFixedPoint()
    {
        IlBody body = Build(b =>
        {
            IlLabel top = b.MarkNewLabel(), a = b.DefineLabel();
            b.Branch(IlOp.Br, a);
            Nops(b, 124);
            b.Branch(IlOp.Br, top);
            b.MarkLabel(a);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal(IlOp.Br_S, body.Instructions[0].Op);
        Assert.Equal(IlOp.Br_S, body.Instructions[125].Op);
        Assert.Equal(2 + 124 + 2 + 1, body.CodeSize);
    }

    /// <summary><c>leave</c> is sized like a branch: <c>leave.s</c> (0xDE) when its displacement fits, <c>leave</c> (0xDD) not.</summary>
    [Theory]
    [InlineData(0, IlOp.Leave_S)]
    [InlineData(128, IlOp.Leave)]
    public void ALeave_IsSizedLikeABranch(int pad, IlOp expected)
    {
        IlBody body = Build(b =>
        {
            IlLabel tryStart = b.MarkNewLabel(), handler = b.DefineLabel(), end = b.DefineLabel();
            b.Emit(IlOp.Nop);
            b.Branch(IlOp.Leave, end);
            b.MarkLabel(handler);
            Nops(b, pad);
            b.Emit(IlOp.Endfinally);
            b.MarkLabel(end);
            b.Emit(IlOp.Ret);
            b.AddFinally(tryStart, handler, handler, end);
        });
        Assert.Equal(expected, body.Instructions[1].Op);
    }

    /// <summary>A switch is 1 byte of opcode, a 4-byte count and 4 bytes per target (III.3.66): 1 + 4 + 12 = 17 for three.
    /// Its targets are instruction indexes.</summary>
    [Fact]
    public void ASwitch_IsSizedByItsTargets()
    {
        IlBody body = Build(b =>
        {
            IlLabel x = b.DefineLabel(), y = b.DefineLabel(), z = b.DefineLabel();
            b.Emit(IlOp.Ldc_I4, 0);
            b.Switch([x, y, z]);
            b.MarkLabel(x); b.Emit(IlOp.Ret);
            b.MarkLabel(y); b.Emit(IlOp.Ret);
            b.MarkLabel(z); b.Emit(IlOp.Ret);
        });
        Assert.Equal(1, body.OffsetOf(1));
        Assert.Equal(1 + 17, body.EndOffsetOf(1));
        Assert.Equal((int[])[2, 3, 4], ((ImmutableArray<int>)body.Instructions[1].Reference!).ToArray());
    }

    // ---- Macro forms ----------------------------------------------------------------------------------------------

    /// <summary>Local forms (III.3.43 ldloc, III.3.63 stloc, III.3.44 ldloca): slots 0-3 have one-byte forms for
    /// ldloc/stloc (none for ldloca), slots up to 255 the <c>.s</c> form (2 bytes), and beyond it the 0xFE form with a
    /// 2-byte index (4 bytes).</summary>
    [Fact]
    public void LocalAccess_TakesTheShortestForm()
    {
        int[] slots = [0, 1, 2, 3, 4, 255, 256];
        IlBody body = Build(b =>
        {
            IlLocal[] locals = [.. Enumerable.Range(0, 257).Select(_ => b.DeclareLocal(I4))];
            foreach (int s in slots) { b.Emit(IlOp.Ldloc, locals[s]); b.Emit(IlOp.Stloc, locals[s]); }
            foreach (int s in (int[])[0, 255, 256]) { b.Emit(IlOp.Ldloca, locals[s]); b.Emit(IlOp.Pop); }
            b.Emit(IlOp.Ret);
        });
        IlOp[] expected =
        [
            IlOp.Ldloc_0, IlOp.Stloc_0, IlOp.Ldloc_1, IlOp.Stloc_1, IlOp.Ldloc_2, IlOp.Stloc_2, IlOp.Ldloc_3, IlOp.Stloc_3,
            IlOp.Ldloc_S, IlOp.Stloc_S, IlOp.Ldloc_S, IlOp.Stloc_S, IlOp.Ldloc, IlOp.Stloc,
            IlOp.Ldloca_S, IlOp.Pop, IlOp.Ldloca_S, IlOp.Pop, IlOp.Ldloca, IlOp.Pop, IlOp.Ret,
        ];
        Assert.Equal(expected, body.Instructions.Select(i => i.Op));
        Assert.Equal(8 * 1 + 4 * 2 + 2 * 4 + (2 + 1) * 2 + 4 + 1 + 1, body.CodeSize);
    }

    /// <summary>Argument forms (III.3.38 ldarg, III.3.61 starg, III.3.39 ldarga): <c>ldarg.0-3</c> (1 byte), the <c>.s</c>
    /// forms to 255 (2 bytes), the 0xFE forms beyond (4 bytes); <c>starg</c> and <c>ldarga</c> have no one-byte form.</summary>
    [Fact]
    public void ArgumentAccess_TakesTheShortestForm()
    {
        var signature = new IlMethodSignature(false, IlPrimitiveType.Of(IlPrimitive.Void), [.. Enumerable.Repeat(I4, 257)]);
        IlBody body = Build(b =>
        {
            foreach (int a in (int[])[0, 3, 4, 255, 256]) { b.EmitArgument(IlOp.Ldarg, a); b.EmitArgument(IlOp.Starg, a); }
            foreach (int a in (int[])[0, 256]) { b.EmitArgument(IlOp.Ldarga, a); b.Emit(IlOp.Pop); }
            b.Emit(IlOp.Ret);
        }, signature);
        IlOp[] expected =
        [
            IlOp.Ldarg_0, IlOp.Starg_S, IlOp.Ldarg_3, IlOp.Starg_S, IlOp.Ldarg_S, IlOp.Starg_S, IlOp.Ldarg_S, IlOp.Starg_S,
            IlOp.Ldarg, IlOp.Starg, IlOp.Ldarga_S, IlOp.Pop, IlOp.Ldarga, IlOp.Pop, IlOp.Ret,
        ];
        Assert.Equal(expected, body.Instructions.Select(i => i.Op));
    }

    /// <summary><c>this</c> is argument 0 of an instance method (III.3.38), so a one-parameter instance
    /// method has arguments 0 and 1 and refuses 2.</summary>
    [Fact]
    public void AnInstanceMethod_CountsThisAsArgumentZero()
    {
        var signature = new IlMethodSignature(true, IlPrimitiveType.Of(IlPrimitive.Void), [I4]);
        IlBody body = Build(b => { b.EmitArgument(IlOp.Ldarg, 1); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret); }, signature);
        Assert.Equal(IlOp.Ldarg_1, body.Instructions[0].Op);
        Assert.Throws<IlModelException>(() => Build(b => { b.EmitArgument(IlOp.Ldarg, 2); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret); }, signature));
    }

    /// <summary>Integer constants (III.3.40 ldc): <c>ldc.i4.m1</c> and <c>ldc.i4.0-8</c> (1 byte), <c>ldc.i4.s</c> for the
    /// rest of -128..127 (2 bytes), <c>ldc.i4</c> otherwise (5 bytes).</summary>
    [Theory]
    [InlineData(-1, IlOp.Ldc_I4_M1, 1)]
    [InlineData(0, IlOp.Ldc_I4_0, 1)]
    [InlineData(8, IlOp.Ldc_I4_8, 1)]
    [InlineData(9, IlOp.Ldc_I4_S, 2)]
    [InlineData(-2, IlOp.Ldc_I4_S, 2)]
    [InlineData(127, IlOp.Ldc_I4_S, 2)]
    [InlineData(-128, IlOp.Ldc_I4_S, 2)]
    [InlineData(128, IlOp.Ldc_I4, 5)]
    [InlineData(-129, IlOp.Ldc_I4, 5)]
    [InlineData(int.MaxValue, IlOp.Ldc_I4, 5)]
    public void AnIntegerConstant_TakesTheShortestForm(int value, IlOp expected, int size)
    {
        IlBody body = Build(b => { b.Emit(IlOp.Ldc_I4, value); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret); });
        Assert.Equal(expected, body.Instructions[0].Op);
        Assert.Equal(value, (int)body.Instructions[0].Value);
        Assert.Equal(size, body.EndOffsetOf(0));
    }

    /// <summary>The wide constants keep their one form: <c>ldc.i8</c> and <c>ldc.r8</c> 9 bytes, <c>ldc.r4</c> 5.</summary>
    [Fact]
    public void WideConstants_KeepTheirForm()
    {
        IlBody body = Build(b =>
        {
            b.Emit(IlOp.Ldc_I8, 1L); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldc_R8, 1.0); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ldc_R4, 1.0f); b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal([0, 9, 10, 19, 20, 25, 26], Enumerable.Range(0, 7).Select(body.OffsetOf));
    }

    // ---- Max stack ------------------------------------------------------------------------------------------------

    /// <summary><c>ldc ldc ldc add add pop ret</c> reaches depth 3; <c>dup</c> pops 1 and pushes 2 (III.3.33).</summary>
    [Fact]
    public void MaxStack_IsTheGreatestDepth()
    {
        Assert.Equal(3, Build(b =>
        {
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Ldc_I4, 3);
            b.Emit(IlOp.Add); b.Emit(IlOp.Add); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret);
        }).MaxStack);
        Assert.Equal(4, Build(b =>
        {
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Dup); b.Emit(IlOp.Dup); b.Emit(IlOp.Dup);
            b.Emit(IlOp.Pop); b.Emit(IlOp.Pop); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret);
        }, IntStatic).MaxStack);
    }

    /// <summary>A call pops its arguments (and <c>this</c>) and pushes its result (III.3.19, III.4.2); <c>newobj</c> pops
    /// the constructor's arguments, not <c>this</c>, and pushes the object (III.4.21).</summary>
    [Fact]
    public void MaxStack_ReadsACallsEffectFromItsSignature()
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlAssemblyRef runtime = module.AssemblyRef("System.Runtime", new Version(1, 0, 0, 0), []);
        IlTypeRef type = module.TypeRef(runtime, "N", "T", false);
        IlMethodRef sum3 = module.MethodRef(type, "Sum", new IlMethodSignature(false, I4, [I4, I4, I4]));
        IlMethodRef ctor = module.MethodRef(type, ".ctor", new IlMethodSignature(true, IlPrimitiveType.Of(IlPrimitive.Void), [I4, I4]));
        IlMethodRef take = module.MethodRef(type, "Take", new IlMethodSignature(true, IlPrimitiveType.Of(IlPrimitive.Void), [I4]));
        IlBody body = Build(b =>
        {
            b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Ldc_I4, 3);   // depth 3
            b.Emit(IlOp.Call, sum3);                                                     // pops 3, pushes 1: [sum]
            b.Emit(IlOp.Ldc_I4, 4); b.Emit(IlOp.Newobj, ctor);                           // pops 2, pushes 1: [obj]
            b.Emit(IlOp.Ldc_I4, 5); b.Emit(IlOp.Callvirt, take);                         // pops this and 1: []
            b.Emit(IlOp.Ldc_I4, 9); b.Emit(IlOp.Ret);                                    // an int method returns one value
        }, IntStatic);
        // Had any of the three calls popped less or pushed more, the depth would pass 3 or the ret would be refused.
        Assert.Equal(3, body.MaxStack);
    }

    /// <summary>A catch handler starts with the exception object on the stack (depth 1); a finally starts empty.</summary>
    [Fact]
    public void MaxStack_EntersACatchHandlerWithTheException()
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlTypeRef ex = module.TypeRef(module.AssemblyRef("System.Runtime", new Version(1, 0, 0, 0), []), "System", "Exception", false);
        IlBody body = Build(b =>
        {
            IlLabel tryStart = b.MarkNewLabel(), handler = b.DefineLabel(), end = b.DefineLabel();
            b.Branch(IlOp.Leave, end);
            b.MarkLabel(handler); b.Emit(IlOp.Dup); b.Emit(IlOp.Pop); b.Emit(IlOp.Pop); b.Branch(IlOp.Leave, end);
            b.MarkLabel(end); b.Emit(IlOp.Ret);
            b.AddCatch(tryStart, handler, handler, end, ex);
        });
        Assert.Equal(2, body.MaxStack);   // the exception, duplicated
    }

    // ---- Clause and scope order -----------------------------------------------------------------------------------

    /// <summary>Clauses declared outermost first are written innermost first (ECMA-335 I.12.4.2.5: "if handlers are
    /// nested, the most deeply nested try blocks shall come before the try blocks that enclose them"), and the clauses
    /// of one try block keep their declared order.</summary>
    [Fact]
    public void Clauses_AreOrderedInnerBeforeOuter()
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlAssemblyRef rt = module.AssemblyRef("System.Runtime", new Version(1, 0, 0, 0), []);
        IlTypeRef a = module.TypeRef(rt, "System", "ArgumentException", false), e = module.TypeRef(rt, "System", "Exception", false);
        IlBody body = Build(b =>
        {
            IlLabel outer = b.MarkNewLabel(), inner = b.MarkNewLabel(), h1 = b.DefineLabel(), h2 = b.DefineLabel(), after = b.DefineLabel(),
                outerHandler = b.DefineLabel(), end = b.DefineLabel();
            b.Branch(IlOp.Leave, after);
            b.MarkLabel(h1); b.Emit(IlOp.Pop); b.Branch(IlOp.Leave, after);
            b.MarkLabel(h2); b.Emit(IlOp.Pop); b.Branch(IlOp.Leave, after);
            b.MarkLabel(after); b.Branch(IlOp.Leave, end);
            b.MarkLabel(outerHandler); b.Emit(IlOp.Endfinally);
            b.MarkLabel(end); b.Emit(IlOp.Ret);
            b.AddFinally(outer, outerHandler, outerHandler, end);
            b.AddCatch(inner, h1, h1, h2, a);
            b.AddCatch(inner, h1, h2, after, e);
        });
        Assert.Equal([IlRegionKind.Catch, IlRegionKind.Catch, IlRegionKind.Finally], body.Regions.Select(r => r.Kind));
        Assert.Equal("ArgumentException", ((IlTypeRef)body.Regions[0].CatchType!).Name);
        Assert.Equal("Exception", ((IlTypeRef)body.Regions[1].CatchType!).Name);
    }

    /// <summary>Scopes are listed start ascending, then longest first (the portable PDB's LocalScope order); a scope that
    /// names no local is not written, though it encloses one that does (Roslyn writes a block's scope only when the block
    /// declares a local, kb/Work PB7250), and a written scope's parent is its nearest written encloser.</summary>
    [Fact]
    public void Scopes_AreOrderedAndEmptyOnesDropped()
    {
        IlBody body = Build(b =>
        {
            b.DeclareLocal(I4, "ROOT");
            b.Emit(IlOp.Nop);                                       // 0
            b.OpenLocalScope();                                     // A [1,4): no local of its own, encloses B: dropped
            b.Emit(IlOp.Nop);                                       // 1
            b.OpenLocalScope();                                     // B [2,4)
            b.DeclareLocal(I4, "B");
            b.Emit(IlOp.Nop); b.Emit(IlOp.Nop);                     // 2, 3
            b.CloseLocalScope();
            b.CloseLocalScope();
            b.OpenLocalScope();                                     // C [4,5): empty, dropped
            b.Emit(IlOp.Nop);                                       // 4
            b.CloseLocalScope();
            b.OpenLocalScope();                                     // D [5,7)
            b.DeclareLocal(I4, "D");
            b.Emit(IlOp.Nop); b.Emit(IlOp.Ret);                     // 5, 6
            b.CloseLocalScope();
        });
        Assert.Equal([(0, 7, -1, "ROOT"), (2, 4, 0, "B"), (5, 7, 0, "D")],
            body.Scopes.Select(s => (s.Start, s.End, s.Parent, string.Join(",", s.Locals.Select(l => l.Name)))));
    }

    /// <summary>A scope that holds no instruction is not written, though it names a local (a block that declares a local and prints no code, kb/Work PB7250): the local is
    /// live at no instruction, so no stop can show it. It stays a slot of the body.</summary>
    [Fact]
    public void AScopeWithNoInstruction_IsNotWritten()
    {
        IlBody body = Build(b =>
        {
            b.DeclareLocal(I4, "ROOT");
            b.Emit(IlOp.Nop);
            b.OpenLocalScope();
            b.DeclareLocal(I4, "X");
            b.CloseLocalScope();
            b.Emit(IlOp.Ret);
        });
        Assert.Equal([(0, 2, -1, "ROOT")], body.Scopes.Select(s => (s.Start, s.End, s.Parent, string.Join(",", s.Locals.Select(l => l.Name)))));
        Assert.Equal(2, body.Locals.Length);
    }

    /// <summary>A body that names no local writes no scope.</summary>
    [Fact]
    public void ABodyWithNoNamedLocal_HasNoScope()
    {
        IlBody body = Build(b => { b.DeclareLocal(I4); b.OpenLocalScope(); b.Emit(IlOp.Ret); b.CloseLocalScope(); });
        Assert.Empty(body.Scopes);
        Assert.Single(body.Locals);
        Assert.True(body.InitLocals);
    }

    /// <summary>A second sequence point at one instruction replaces the first; a hidden point carries line 0xFEEFEE.</summary>
    [Fact]
    public void SequencePoints_OnePerInstruction()
    {
        var document = new IlDocument("a.cob");
        IlBody body = Build(b =>
        {
            b.MarkSequencePoint(document, 1, 1, 1, 5);
            b.MarkSequencePoint(document, 2, 1, 2, 5);
            b.Emit(IlOp.Nop);
            b.MarkHiddenSequencePoint(document);
            b.Emit(IlOp.Ret);
        });
        Assert.Equal([(0, 2, false), (1, IlSequencePoint.HiddenLine, true)], body.SequencePoints.Select(p => (p.Instruction, p.StartLine, p.IsHidden)));
    }

    // ---- Loud failures --------------------------------------------------------------------------------------------

    public static TheoryData<string, Action<IlBodyBuilder>, IlMethodSignature?> Refusals => new()
    {
        { "a short form from the lowering", b => { IlLabel l = b.MarkNewLabel(); b.Branch(IlOp.Br_S, l); }, null },
        { "a macro form from the lowering", b => { b.Emit(IlOp.Ldc_I4_0); b.Emit(IlOp.Ret); }, null },
        { "the wrong operand kind", b => { b.Emit(IlOp.Ldstr, 5); b.Emit(IlOp.Ret); }, null },
        { "an unplaced label", b => { b.Branch(IlOp.Br, b.DefineLabel()); }, null },
        { "a label placed twice", b => { IlLabel l = b.MarkNewLabel(); b.MarkLabel(l); }, null },
        { "a label of another body", b => { b.Branch(IlOp.Br, new IlBodyBuilder().DefineLabel()); }, null },
        { "a branch to the end of the body", b => { IlLabel l = b.DefineLabel(); b.Branch(IlOp.Br, l); b.MarkLabel(l); }, null },
        { "a stack underflow", b => { b.Emit(IlOp.Add); b.Emit(IlOp.Ret); }, null },
        { "a join at two depths", JoinAtTwoDepths, null },
        { "a ret leaving a value in a void method", b => { b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ret); }, null },
        { "a ret with no value in an int method", b => b.Emit(IlOp.Ret), IntStatic },
        { "control falling off the end", b => b.Emit(IlOp.Nop), null },
        { "an empty body", _ => { }, null },
        { "an empty switch", b => b.Switch([]), null },
        { "an argument the signature lacks", b => { b.EmitArgument(IlOp.Ldarg, 0); b.Emit(IlOp.Pop); b.Emit(IlOp.Ret); }, null },
        { "a local of another body", b => { b.Emit(IlOp.Ldloc, new IlBodyBuilder().DeclareLocal(I4)); b.Emit(IlOp.Ret); }, null },
        { "a scope left open", b => { b.OpenLocalScope(); b.Emit(IlOp.Ret); }, null },
        { "the root scope closed", b => b.CloseLocalScope(), null },
        { "a sequence point that is not a span", b => b.MarkSequencePoint(new IlDocument("a"), 2, 1, 1, 1), null },
        { "a sequence point at the hidden line", b => b.MarkSequencePoint(new IlDocument("a"), IlSequencePoint.HiddenLine, 1, IlSequencePoint.HiddenLine, 2), null },
        { "a sequence point after the last instruction", b => { b.Emit(IlOp.Ret); b.MarkSequencePoint(new IlDocument("a"), 1, 1, 1, 2); }, null },
        { "a clause whose bounds are out of order", b => Clause(b, tryAfterHandler: true, withType: true), null },
        { "a catch clause with no type", b => Clause(b, tryAfterHandler: false, withType: false), null },
        { "one try's clauses declared out of layout order", ClausesOutOfLayoutOrder, null },
    };

    /// <summary>Each defect is refused with <see cref="IlModelException"/> before any writer runs.</summary>
    [Theory]
    [MemberData(nameof(Refusals))]
    public void ADefectiveBody_IsRefused(string defect, Action<IlBodyBuilder> emit, IlMethodSignature? signature)
    {
        var e = Assert.Throws<IlModelException>(() => Build(emit, signature));
        Assert.False(string.IsNullOrWhiteSpace(e.Message), defect);
    }

    /// <summary><c>newobj</c> names an instance constructor; a static method is refused when emitted.</summary>
    [Fact]
    public void NewobjOfAStaticMethod_IsRefused()
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlTypeRef type = module.TypeRef(module.AssemblyRef("A", new Version(1, 0, 0, 0), []), "N", "T", false);
        IlMethodRef make = module.MethodRef(type, "Make", new IlMethodSignature(false, type, []));
        Assert.Throws<IlModelException>(() => new IlBodyBuilder().Emit(IlOp.Newobj, make));
    }

    // ldarg.0 is not available in a static void(): use a constant. Fall-through reaches M at depth 1, the branch at
    // depth 2.
    private static void JoinAtTwoDepths(IlBodyBuilder b)
    {
        IlLabel l = b.DefineLabel(), m = b.DefineLabel();
        b.Emit(IlOp.Ldc_I4, 1);
        b.Branch(IlOp.Brtrue, l);
        b.Emit(IlOp.Ldc_I4, 1);
        b.Branch(IlOp.Br, m);
        b.MarkLabel(l);
        b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_I4, 2);
        b.MarkLabel(m);
        b.Emit(IlOp.Pop);
        b.Emit(IlOp.Ret);
    }

    private static void Clause(IlBodyBuilder b, bool tryAfterHandler, bool withType)
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlTypeRef ex = module.TypeRef(module.AssemblyRef("A", new Version(1, 0, 0, 0), []), "System", "Exception", false);
        IlLabel a = b.MarkNewLabel();
        b.Emit(IlOp.Nop);
        IlLabel h = b.MarkNewLabel();
        b.Emit(IlOp.Nop);
        IlLabel end = b.MarkNewLabel();
        b.Emit(IlOp.Ret);
        if (tryAfterHandler) b.AddCatch(h, end, a, h, ex);
        else b.AddCatch(a, h, h, end, withType ? ex : null!);
    }

    private static void ClausesOutOfLayoutOrder(IlBodyBuilder b)
    {
        var module = new IlModule("M", IlModuleKind.Library);
        IlTypeRef ex = module.TypeRef(module.AssemblyRef("A", new Version(1, 0, 0, 0), []), "System", "Exception", false);
        IlLabel t = b.MarkNewLabel(), h1 = b.DefineLabel(), h2 = b.DefineLabel(), end = b.DefineLabel();
        b.Branch(IlOp.Leave, end);
        b.MarkLabel(h1); b.Emit(IlOp.Pop); b.Branch(IlOp.Leave, end);
        b.MarkLabel(h2); b.Emit(IlOp.Pop); b.Branch(IlOp.Leave, end);
        b.MarkLabel(end); b.Emit(IlOp.Ret);
        b.AddCatch(t, h1, h2, end, ex);   // the second handler declared first
        b.AddCatch(t, h1, h1, h2, ex);
    }
}
