// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>
/// ⛔ THE BODY BUILDER TYPES THE EVALUATION STACK (kb/Work PB6939, plan r2 P3; the back end's CIL0002, <see cref="IlStackTypeException"/>). Each body below breaks one rule
/// of ECMA-335 III.1.5 or III.1.8.1.2.3 that the runtime's JIT would refuse (<c>InvalidProgramException</c>) or ILVerify would report, and the builder reports it when the
/// body is built, naming the instruction. Each well-typed twin builds: the rule is the operand types, not the instruction.
/// </summary>
public sealed class IlStackTypeTests
{
    private static readonly IlType I4 = IlPrimitiveType.Of(IlPrimitive.Int32);
    private static readonly IlType I8 = IlPrimitiveType.Of(IlPrimitive.Int64);
    private static readonly IlType Str = IlPrimitiveType.Of(IlPrimitive.String);
    private static readonly IlMethodSignature IntStatic = new(false, I4, []);

    private static IlBody Build(Action<IlBodyBuilder> emit, IlMethodSignature? signature = null)
    {
        var b = new IlBodyBuilder();
        emit(b);
        return b.Build(signature ?? IntStatic);
    }

    /// <summary>Table 2: <c>add</c> takes two operands of one numeric type; <c>int32 + F</c> is no row of it.</summary>
    [Fact]
    public void AddingAnInt32ToAFloat_IsCil0002()
    {
        var e = Assert.Throws<IlStackTypeException>(() => Build(b => { b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_R8, 2.0); b.Emit(IlOp.Add); b.Emit(IlOp.Ret); }));
        Assert.Contains("instruction 2 (Add)", e.Message, StringComparison.Ordinal);
        Assert.Equal("CIL0002", IlStackTypeException.Code);
        Build(b => { b.Emit(IlOp.Ldc_I4, 1); b.Emit(IlOp.Ldc_I4, 2); b.Emit(IlOp.Add); b.Emit(IlOp.Ret); });
    }

    /// <summary>III.1.8.1.2.3: an <c>int64</c> is not assignable to an <c>int32</c> local; the printer must convert first.</summary>
    [Fact]
    public void StoringAnInt64InAnInt32Local_IsCil0002()
    {
        Assert.Throws<IlStackTypeException>(() => Build(b =>
        {
            IlLocal l = b.DeclareLocal(I4);
            b.Emit(IlOp.Ldc_I8, 5L);
            b.Emit(IlOp.Stloc, l);
            b.Emit(IlOp.Ldloc, l);
            b.Emit(IlOp.Ret);
        }));
        Build(b =>
        {
            IlLocal l = b.DeclareLocal(I4);
            b.Emit(IlOp.Ldc_I8, 5L);
            b.Emit(IlOp.Conv_I4);
            b.Emit(IlOp.Stloc, l);
            b.Emit(IlOp.Ldloc, l);
            b.Emit(IlOp.Ret);
        });
    }

    /// <summary>III.1.7.5: two paths that join must agree on every slot's type; an <c>int32</c> and a string reference do not merge.</summary>
    [Fact]
    public void AJoinOfAnInt32AndAReference_IsCil0002()
    {
        var signature = new IlMethodSignature(false, IlPrimitiveType.Of(IlPrimitive.Void), [I4]);
        Assert.Throws<IlStackTypeException>(() => Build(b =>
        {
            IlLabel other = b.DefineLabel(), join = b.DefineLabel();
            b.EmitArgument(IlOp.Ldarg, 0);
            b.Branch(IlOp.Brtrue, other);
            b.Emit(IlOp.Ldc_I4, 1);
            b.Branch(IlOp.Br, join);
            b.MarkLabel(other);
            b.Emit(IlOp.Ldstr, "x");
            b.MarkLabel(join);
            b.Emit(IlOp.Pop);
            b.Emit(IlOp.Ret);
        }, signature));
    }

    /// <summary>III.1.8.1.2.3 at a call: a by-reference parameter takes a managed pointer, never the value itself (an <c>in</c> argument the printer did not take the
    /// address of).</summary>
    [Fact]
    public void PassingAValueToAByRefParameter_IsCil0002()
    {
        var module = new IlModule("StackTypes", IlModuleKind.Library);
        IlMethodRef callee = module.MethodRef(module.TypeRef(module.AssemblyRef("Elsewhere", new Version(1, 0, 0, 0), []), "N", "T", false),
            "M", new IlMethodSignature(false, IlPrimitiveType.Of(IlPrimitive.Void), [module.ByRef(I8)]));
        var signature = new IlMethodSignature(false, IlPrimitiveType.Of(IlPrimitive.Void), []);
        Assert.Throws<IlStackTypeException>(() => Build(b => { b.Emit(IlOp.Ldc_I8, 1L); b.Emit(IlOp.Call, callee); b.Emit(IlOp.Ret); }, signature));
        Build(b =>
        {
            IlLocal l = b.DeclareLocal(I8);
            b.Emit(IlOp.Ldloca, l);
            b.Emit(IlOp.Call, callee);
            b.Emit(IlOp.Ret);
        }, signature);
    }

    /// <summary>The return value must be assignable to the signature's return type: a string reference is no <c>int32</c>.</summary>
    [Fact]
    public void ReturningAReferenceFromAnInt32Method_IsCil0002()
    {
        Assert.Throws<IlStackTypeException>(() => Build(b => { b.Emit(IlOp.Ldstr, "x"); b.Emit(IlOp.Ret); }));
        Build(b => { b.Emit(IlOp.Ldstr, "x"); b.Emit(IlOp.Ret); }, new IlMethodSignature(false, Str, []));
    }

    /// <summary>Every fixture of the IL model still builds: the rules refuse nothing a verified body holds.</summary>
    [Fact]
    public void EveryFixtureBody_IsWellTyped()
    {
        foreach (IlFixture fixture in IlFixtures.All) _ = fixture.Build().Finish();
    }

}
