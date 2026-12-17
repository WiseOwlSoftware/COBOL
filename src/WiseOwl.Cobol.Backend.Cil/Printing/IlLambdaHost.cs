// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Printing;

/// <summary>
/// ⛔ WHERE A LAMBDA'S BODY GOES (the plan's section 2.1, closures): the tree states a <see cref="Lambda"/> and the IL printer lays it out. A lambda that captures
/// nothing is a private method of the type whose member holds it; a static one's delegate is made once and cached in a private static field, as C# caches it (C# puts both in a
/// nested <c>&lt;&gt;c</c> class, a private layout no caller sees), and one that captures <c>this</c> binds the method to the instance. A lambda that captures a variable
/// (<see cref="DisplayClassDecl"/>) is not printed yet: no pilot family builds one.
/// <para>A body's local functions go here too (<see cref="Lay"/>): each is a private method of the same type, <c>&lt;Member&gt;g__Name|n_k</c>, and the locals they capture are the
/// fields of the body's frame, a value type nested in the type, <c>&lt;&gt;c__DisplayClassn_0</c>, which each function takes by reference after its own parameters, as C#
/// lays out a local function no delegate holds (<see cref="LocalFunctionFrames"/> decides what the frame holds).</para>
/// </summary>
internal sealed class IlLambdaHost(IlReferences refs, IlTypeDef type, Func<string, IlDocument> document)
{
    private int _ordinal;
    private int _frames;

    /// <summary>The methods and frame of one body's local functions: each function's method by its id, the frame's type and its field per captured local by the local's id
    /// and its field per captured parameter of the enclosing method by the parameter's index (null and empty when the functions capture nothing).</summary>
    public sealed record FrameLayout(LocalFunctionFrames.Frame Frame, IReadOnlyDictionary<int, IlMethodDef> Methods, IlTypeDef? Type, IReadOnlyDictionary<int, IlFieldDef> Fields,
        IReadOnlyDictionary<int, IlFieldDef> ParameterFields);

    /// <summary>Define the methods of <paramref name="frame"/>'s local functions, and its frame type when they capture a local, for a body that is static when
    /// <paramref name="isStatic"/>; the bodies are printed afterwards (<see cref="IlBodyPrinter"/>), so a function's body can call one declared after it.</summary>
    public FrameLayout Lay(LocalFunctionFrames.Frame frame, bool isStatic)
    {
        int ordinal = _frames++;
        IlTypeDef? frameType = null;
        var fields = new Dictionary<int, IlFieldDef>();
        var parameterFields = new Dictionary<int, IlFieldDef>();
        if (frame.HasFrame)
        {
            frameType = type.DefineNestedType($"<>c__DisplayClass{ordinal}_0", TypeAttributes.NestedPrivate | TypeAttributes.Sealed | TypeAttributes.SequentialLayout
                | TypeAttributes.BeforeFieldInit, refs.Imports.Type(Catalog.RuntimeMembers.Types.ValueType), isValueType: true);
            foreach (Local local in frame.Captured)
            {
                if (local.Type is ByRefType) throw new IlModelException($"the local '{local.Name}' a local function captures holds a reference, which no field of its frame may hold");
                fields.Add(local.Id, frameType.DefineField(local.Name, FieldAttributes.Public, refs.Type(local.Type)));
            }
            foreach (EnclosingParamPlace parameter in frame.Parameters)
                parameterFields.Add(parameter.Index, frameType.DefineField(parameter.Name, FieldAttributes.Public, refs.Type(parameter.ParameterType)));
        }
        var methods = new Dictionary<int, IlMethodDef>();
        int n = 0;
        foreach (LocalFunctionDecl function in frame.Functions)
        {
            IlType[] parameters = [.. function.Parameters.Select(p => refs.Type(p.SignatureType)), .. frameType is null ? [] : new IlType[] { refs.Module.ByRef(frameType) }];
            var signature = new IlMethodSignature(!isStatic, refs.Type(function.Function.Return), [.. parameters]);
            methods.Add(function.Function.Id, type.DefineMethod($"<{Member}>g__{function.Function.Name}|{ordinal}_{n++}",
                MethodAttributes.Private | MethodAttributes.HideBySig | (isStatic ? MethodAttributes.Static : 0), signature,
                [.. function.Parameters.Select(p => p.Name), .. frameType is null ? [] : new[] { "__frame" }]));
        }
        return new FrameLayout(frame, methods, frameType, fields, parameterFields);
    }

    /// <summary>The name of the member whose body is being printed: a lambda's method is named after it, <c>&lt;Member&gt;b__n</c>, as C# names it.</summary>
    public string Member { get; set; } = "";

    /// <summary>Push the delegate of <paramref name="lambda"/> in <paramref name="il"/>, printing its body into a method of the host type.</summary>
    public void Emit(IlBodyBuilder il, Lambda lambda)
    {
        int ordinal = _ordinal++;
        EmitType returns = InvokeReturn(lambda.DelegateType);
        var signature = new IlMethodSignature(!lambda.IsStatic, refs.Type(returns), [.. lambda.Parameters.Select(p => refs.Type(p.SignatureType))]);
        IlMethodDef method = type.DefineMethod($"<{Member}>b__{ordinal}",
            MethodAttributes.Private | MethodAttributes.HideBySig | (lambda.IsStatic ? MethodAttributes.Static : 0),
            signature, [.. lambda.Parameters.Select(p => p.Name)]);
        method.Body = IlBodyPrinter.Print(refs, this, document, lambda.IsStatic, lambda.Parameters, returns, lambda.Body, signature);

        IlMethod constructor = refs.DelegateConstructor(lambda.DelegateType);
        if (!lambda.IsStatic)
        {
            il.EmitArgument(IlOp.Ldarg, 0);
            il.Emit(IlOp.Ldftn, method);
            il.Emit(IlOp.Newobj, constructor);
            return;
        }
        IlFieldDef cache = type.DefineField($"<>9__{Member}_{ordinal}", FieldAttributes.Private | FieldAttributes.Static, refs.Type(lambda.DelegateType));
        IlLabel made = il.DefineLabel();
        il.Emit(IlOp.Ldsfld, cache);
        il.Emit(IlOp.Dup);
        il.Branch(IlOp.Brtrue, made);
        il.Emit(IlOp.Pop);
        il.Emit(IlOp.Ldnull);
        il.Emit(IlOp.Ldftn, method);
        il.Emit(IlOp.Newobj, constructor);
        il.Emit(IlOp.Dup);
        il.Emit(IlOp.Stsfld, cache);
        il.MarkLabel(made);
    }

    /// <summary>What the delegate's <c>Invoke</c> returns: <c>void</c> for an <c>Action</c>, the last type argument of a <c>Func</c> or a <c>Converter</c> (the base library's delegates are the only
    /// ones the tree names; a module declares none).</summary>
    private static EmitType InvokeReturn(EmitType delegateType) => delegateType switch
    {
        RuntimeType { Type: { Namespace: "System", Name: "Action" } } => new PrimitiveType(Primitive.Void),
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System" } r } } when r.Name.StartsWith("Action`", StringComparison.Ordinal) => new PrimitiveType(Primitive.Void),
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System" } r }, Args: var args } when (r.Name.StartsWith("Func`", StringComparison.Ordinal) || r.Name.StartsWith("Converter`", StringComparison.Ordinal)) => args[^1],
        _ => throw new IlModelException($"the IL printer knows no Invoke of the delegate type {EmitTypeText.Format(delegateType)}"),
    };
}
