// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp.Printing;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>
/// ⛔ A CATALOGUE CALL PRINTS EXACTLY AS <c>RuntimeApi</c> PRINTED IT (kb/Work PB6870; DESIGN-emit-tree.md section 4). One test per member kind the generated catalogue
/// (<c>RuntimeRefs</c>) holds: a static method, an instance method on a struct receiver, a property read, a property write, a constructor, a static field, a field of a generic
/// type, a generic method, and the two arms the runtime has no member for yet (an indexer, an operator). The expected text is what the <c>RuntimeApi</c> member returns for the
/// same operands, so a printer that drifts from the text the emitters wrote fails here and not in the oracle.
/// </summary>
public sealed class RuntimeRefsPrinterTests
{
    private static readonly EmitType CharT = new PrimitiveType(Primitive.Char);

    private static string Print(EmitExpr expression) => CSharpExprPrinter.OutsideAnyType.Print(expression);

    private static EmitBuilder Builder(out EmitBuilder.FamilyScope family)
    {
        var b = new EmitBuilder();
        family = b.Family(EmitFamily.Move);
        return b;
    }

    private static EmitExpr Name(EmitBuilder b, string name, EmitType type) => b.Load(b.LocalAt(b.NewLocal(name, type)));

    [Fact]
    public void AStaticMethod_PrintsAsRuntimeApiDoes_WithItsTrailingDefaultsLeftOut()
    {
        var b = Builder(out var family);
        using var scope = family;
        var call = b.Call(RuntimeRefs.CobolString.Store, null, Name(b, "value", Str), Name(b, "width", Int), b.Constant(Bool, false), b.Constant(CharT, ' '));
        Assert.Equal(RuntimeApi.StrStore("value", "width"), Print(call));
        Assert.Equal("CobolString.Store(value, width)", Print(call));
    }

    [Fact]
    public void ADefaultedArgument_BeforeANonDefaultOne_IsKept()
    {
        var b = Builder(out var family);
        using var scope = family;
        var justified = b.Call(RuntimeRefs.CobolString.Store, null, Name(b, "v", Str), Name(b, "w", Int), b.Constant(Bool, true), b.Constant(CharT, ' '));
        Assert.Equal("CobolString.Store(v, w, true)", Print(justified));
        var padded = b.Call(RuntimeRefs.CobolString.Store, null, Name(b, "v", Str), Name(b, "w", Int), b.Constant(Bool, false), b.Constant(CharT, '0'));
        Assert.Equal("CobolString.Store(v, w, false, '0')", Print(padded));
    }

    /// <summary>An omitted argument (rule B20) is left out of the list, and C# then requires every later argument passed to be named (ECMA-334 12.6.2.2): the alternate key's
    /// suppress value after the collation it leaves out, and the trailing ones dropped.</summary>
    [Fact]
    public void AnOmittedArgument_IsLeftOut_AndEveryLaterArgumentPassedIsNamed()
    {
        var b = Builder(out var family);
        using var scope = family;
        var add = RuntimeRefs.CobolFile.AddAlternateKey;
        var suppressed = b.Call(add, null, Name(b, "f", Str), Name(b, "k", add.ParameterTypes[1]), b.Constant(Bool, true), b.Omitted(add, 3), Name(b, "s", Str));
        Assert.Equal("global::WiseOwl.Cobol.Runtime.IO.CobolFile.AddAlternateKey(f, k, true, suppress: s)", Print(suppressed));
        var plain = b.Call(add, null, Name(b, "f", Str), Name(b, "k", add.ParameterTypes[1]), b.Constant(Bool, false), b.Omitted(add, 3), b.Omitted(add, 4));
        Assert.Equal("global::WiseOwl.Cobol.Runtime.IO.CobolFile.AddAlternateKey(f, k, false)", Print(plain));
    }

    [Fact]
    public void AnInstanceMethod_OnAStructReceiverStatedAsItsAddress_PrintsTheReceiverPlace()
    {
        var b = Builder(out var family);
        using var scope = family;
        var sending = b.LocalAt(b.NewLocal("s", RuntimeRefs.Types.MoveSending));
        var call = b.Call(RuntimeRefs.MoveSending.AtScale, b.AddressOf(sending), b.Constant(Int, 3));
        Assert.Equal(RuntimeApi.MoveSendingAtScale("s", 3), Print(call));
    }

    [Fact]
    public void APropertyRead_PrintsAsTheProperty_NeverAsItsAccessor()
    {
        var b = Builder(out var family);
        using var scope = family;
        var sending = b.LocalAt(b.NewLocal("s", RuntimeRefs.Types.MoveSending));
        var read = b.Call(RuntimeRefs.MoveSending.Numeric.Getter!, b.AddressOf(sending));
        Assert.Equal(RuntimeApi.MoveSendingNumeric("s"), Print(read));
        Assert.Equal("s.Numeric", Print(read));
    }

    [Fact]
    public void APropertyWrite_PrintsAsAnAssignmentToTheProperty()
    {
        var b = Builder(out var family);
        using var scope = family;
        var argument = b.LocalAt(b.NewLocal("arg", RuntimeRefs.Types.CobolInvokeArg));
        var write = b.Call(RuntimeRefs.CobolInvokeArg.Value.Setter!, b.Load(argument), b.Constant(Str, "x"));
        Assert.Equal("arg.Value = \"x\"", Print(write));
    }

    [Fact]
    public void AnInitAccessor_IsRefused_ItIsSetByAPropertyInit()
    {
        var b = Builder(out var family);
        using var scope = family;
        var sending = b.LocalAt(b.NewLocal("s", RuntimeRefs.Types.MoveSending));
        var init = RuntimeRefs.MoveSending.Characters.Setter!;
        Assert.Equal(MethodRole.Initializer, init.Role);
        Assert.Throws<NotSupportedException>(() => Print(b.Call(init, b.AddressOf(sending), b.Constant(Str, "x"))));
    }

    [Fact]
    public void AConstructor_PrintsAsTheNewExpressionRuntimeApiWrote()
    {
        var b = Builder(out var family);
        using var scope = family;
        var made = b.New(RuntimeRefs.CobolDecWithPrecision.New, Name(b, "v", RuntimeRefs.Types.CobolDec), b.Constant(Int, 2));
        Assert.Equal(RuntimeApi.DecWithKnownPrecision("v", 2), Print(made));
    }

    /// <summary>A size error is raised through its named factory (the constructor is private): the call
    /// <c>RuntimeApi.SizeRaisingImage</c> throws.</summary>
    [Fact]
    public void ASizeErrorFactory_PrintsAsTheThrowRuntimeApiWrote()
    {
        var b = Builder(out var family);
        using var scope = family;
        var raised = b.Call(RuntimeRefs.CobolSizeError.Truncation, null, b.Constant(Str, "detail"));
        Assert.Equal("CobolSizeError.Truncation(\"detail\")", Print(raised));
        Assert.Contains($"throw {Print(raised)}", RuntimeApi.SizeRaisingImage("t", "i", "detail"));
    }

    [Fact]
    public void AStaticField_PrintsAsTypeDotName()
    {
        var b = Builder(out var family);
        using var scope = family;
        var empty = b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty));
        Assert.Equal(RuntimeApi.VarGroupEmpty, Print(empty));
    }

    /// <summary>The registrar's <c>ProgramRegistry.Register</c> names its options (kb/Work PB6902 review round 1; <c>CallStyle.NamedArguments</c>): the tree states every argument by
    /// position, and the C# names each option that is not at its default, <c>returning</c> and <c>formals</c> before <c>isFunction</c> and <c>externalizedName</c>, the order every
    /// module was compiled with, since Roslyn spills a non-constant argument written out of parameter order to a temporary and the order is therefore IL.</summary>
    [Fact]
    public void TheRegistrarsCall_NamesItsOptionsInTheCompiledOrder_AndLeavesOutTheDefaults()
    {
        var b = Builder(out var family);
        using var scope = family;
        var item = b.New(RuntimeRefs.BoundaryItem.New, b.Constant(new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.NumProfile]), null), b.Constant(Int, -1),
            b.Constant(RuntimeRefs.Types.ActivationDescription, null), b.Constant(RuntimeRefs.Types.CarrierLanding, null));
        var nullableItem = new GenericInstance(RuntimeRefs.Types.Nullable_1, [RuntimeRefs.Types.BoundaryItem]);
        var call = b.Call(RuntimeRefs.ProgramRegistry.Register, null, b.Constant(Str, "K"), b.Constant(Str, "N"), b.Constant(Str, null), b.Constant(Bool, false), b.Constant(Bool, true),
            b.Constant(Bool, false), b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [RuntimeRefs.Types.ICobolProgram, RuntimeRefs.Types.ICobolProgram]), null),
            b.Constant(RuntimeRefs.Types.Action, null), b.Constant(Int, 1), b.Constant(Int, 1), b.Constant(Bool, false), b.Constant(Bool, true), b.Constant(Str, "k-ext"),
            b.New(new CtorRef(nullableItem, [RuntimeRefs.Types.BoundaryItem]), item), b.ArrayInit(RuntimeRefs.Types.BoundaryItem, [item]));
        Assert.Equal("ProgramRegistry.Register(\"K\", \"N\", null, false, true, false, null, formalCount: 1, requiredCount: 1, "
            + "returning: new BoundaryItem?(new BoundaryItem(null)), formals: new BoundaryItem[] { new BoundaryItem(null) }, isFunction: true, externalizedName: \"k-ext\")",
            Print(call));
        // every option at its default: none is named
        var bare = b.Call(RuntimeRefs.ProgramRegistry.Register, null, b.Constant(Str, "K"), b.Constant(Str, "N"), b.Constant(Str, null), b.Constant(Bool, false), b.Constant(Bool, false),
            b.Constant(Bool, false), b.Constant(new GenericInstance(RuntimeRefs.Types.Func_2, [RuntimeRefs.Types.ICobolProgram, RuntimeRefs.Types.ICobolProgram]), null),
            b.Constant(RuntimeRefs.Types.Action, null), b.Constant(Int, -1), b.Constant(Int, 0), b.Constant(Bool, false), b.Constant(Bool, false), b.Constant(Str, null),
            b.Constant(nullableItem, null), b.Constant(new ArrayType(RuntimeRefs.Types.BoundaryItem), null));
        Assert.Equal("ProgramRegistry.Register(\"K\", \"N\", null, false, false, false, null)", Print(bare));
    }

    [Fact]
    public void AFieldOfAGenericType_AppliedToItsArguments_PrintsTheInstantiatedType()
    {
        var b = Builder(out var family);
        using var scope = family;
        var instance = b.Load(b.FieldAt(null, RuntimeRefs.CarrierLanding_1.Instance.On(Long)));
        Assert.Equal("CarrierLanding<long>.Instance", Print(instance));
    }

    [Fact]
    public void AGenericMethod_PrintsItsTypeArguments()
    {
        var b = Builder(out var family);
        using var scope = family;
        var call = b.Call(new MethodInstance(RuntimeRefs.CobolObject.NarrowUniversal, [Long]), null, Name(b, "box", Obj), b.Constant(Str, "what"), b.Constant(Str, "rule"));
        Assert.Equal(RuntimeApi.ObjNarrowUniversal("long", "box", "what", "rule"), Print(call));
    }

    [Fact]
    public void AnIndexerRead_AndWrite_PrintWithBrackets()
    {
        var b = Builder(out var family);
        using var scope = family;
        var list = new GenericInstance(new RuntimeType(new TypeRef("System.Collections", "System.Collections.Generic", "List`1", 1)), [Int]);
        var generic = new GenericParameter(0, GenericOwner.Type);
        var get = new MethodRef(list, "get_Item", [Int], generic, false, 0, MethodRole.Getter, [], false);
        var set = new MethodRef(list, "set_Item", [Int, generic], VoidT, false, 0, MethodRole.Setter, [], false);
        Assert.Equal("xs[i]", Print(b.Call(get, Name(b, "xs", list), Name(b, "i", Int))));
        Assert.Equal("xs[i] = 5", Print(b.Call(set, Name(b, "xs", list), Name(b, "i", Int), b.Constant(Int, 5))));
    }

    [Fact]
    public void AParamsCall_InItsExpandedForm_PrintsTheElementsAsTheArgumentList()
    {
        var b = Builder(out var family);
        using var scope = family;
        var sum = RuntimeRefs.CobolIntrinsics.SumScaled;
        Assert.True(sum.IsParams);
        var element = ((GenericInstance)sum.ParameterTypes[^1]).Args[0];
        var call = b.Call(sum, null, b.ArrayInit(element, Name(b, "a", element), Name(b, "b", element), Name(b, "c", element)));
        Assert.Equal("CobolIntrinsics.SumScaled(a, b, c)", Print(call));
        Assert.Equal("CobolIntrinsics.SumScaled()", Print(b.Call(sum, null, b.ArrayInit(element))));
    }

    [Fact]
    public void AnOperatorCall_IsRefused_NotPrintedAsACallItsSourceCouldNotCompile()
    {
        var b = Builder(out var family);
        using var scope = family;
        var implicitFrom = RuntimeRefs.Occurrence.op_Implicit_Int64;
        Assert.Equal(MethodRole.Operator, implicitFrom.Role);
        Assert.Throws<NotSupportedException>(() => Print(b.Call(implicitFrom, null, b.Constant(Long, 1L))));
    }

    [Fact]
    public void ADefault_IsMatched_ByValue_NotByWidth()
    {
        var @default = new ParameterDefault(0, "p", 0);
        Assert.True(@default.Matches(0));
        Assert.True(@default.Matches(0L));
        Assert.True(@default.Matches((short)0));
        Assert.False(@default.Matches(1));
        Assert.False(@default.Matches(null));
        Assert.True(new ParameterDefault(0, "p", ' ').Matches(' '));
        Assert.True(new ParameterDefault(0, "p", null).Matches(null));
        Assert.False(new ParameterDefault(0, "p", null).Matches("x"));
        Assert.True(new ParameterDefault(0, "p", false).Matches(false));
        Assert.False(new ParameterDefault(0, "p", false).Matches(0));
        Assert.True(new ParameterDefault(0, "p", "s").Matches("s"));
    }
}
