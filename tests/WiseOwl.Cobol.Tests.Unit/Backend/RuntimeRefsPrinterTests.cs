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
        var made = b.New(RuntimeRefs.CobolSizeError.New, b.Constant(Str, "detail"), b.Constant(Str, "EC-SIZE-TRUNCATION"));
        Assert.Equal("new CobolSizeError(\"detail\", \"EC-SIZE-TRUNCATION\")", Print(made));
        Assert.Contains(Print(made), RuntimeApi.SizeRaisingImage("t", "i", "detail"));
    }

    [Fact]
    public void AStaticField_PrintsAsTypeDotName()
    {
        var b = Builder(out var family);
        using var scope = family;
        var empty = b.Load(b.FieldAt(null, RuntimeRefs.CobolVarGroup.Empty));
        Assert.Equal(RuntimeApi.VarGroupEmpty, Print(empty));
    }

    [Fact]
    public void AFieldOfAGenericType_AppliedToItsArguments_PrintsTheInstantiatedType()
    {
        var b = Builder(out var family);
        using var scope = family;
        var instance = b.Load(b.FieldAt(null, RuntimeRefs.CarrierLanding_1.Instance.On(Long)));
        Assert.Equal(RuntimeApi.CarrierLanding("long"), Print(instance));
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
