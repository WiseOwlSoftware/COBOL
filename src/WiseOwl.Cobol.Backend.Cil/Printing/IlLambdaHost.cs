// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Printing;

/// <summary>
/// ⛔ WHERE A LAMBDA'S BODY GOES (the plan's section 2.1, closures): the tree states a <see cref="Lambda"/> and the IL printer lays it out. A lambda that captures
/// nothing is a private method of the type whose member holds it; a static one's delegate is made once and cached in a private static field, as C# caches it (C# puts both in a
/// nested <c>&lt;&gt;c</c> class, a private layout no caller sees), and one that captures <c>this</c> binds the method to the instance.
/// <para>A closure environment (<see cref="DisplayClassDecl"/>) is a sealed class nested in the host type, as C# lays out a display class (ECMA-335 II.10.1.3): a field per
/// captured variable and per captured parameter, <c>&lt;&gt;4__this</c> when its lambdas capture <c>this</c>, and <c>CS$&lt;&gt;8__locals</c>, the environment it was made in, when
/// one encloses it. A lambda of the environment is an instance method of that class, bound to the environment's instance; a variable of an enclosing environment is reached
/// through the chain of enclosing-environment fields.</para>
/// <para>A body's local functions go here too (<see cref="Lay"/>): each is a private method of the same type, <c>&lt;Member&gt;g__Name|n_k</c>, and the locals they capture are the
/// fields of the body's frame, a value type nested in the type, <c>&lt;&gt;c__DisplayClassn_0</c>, which each function takes by reference after its own parameters, as C#
/// lays out a local function no delegate holds (<see cref="LocalFunctionFrames"/> decides what the frame holds).</para>
/// </summary>
internal sealed class IlLambdaHost(IlReferences refs, IlTypeDef type, Func<string, IlDocument> document)
{
    private int _ordinal;
    private int _displayClasses;   // the nested types that hold captured state, a closure environment's class or a local-function frame, numbered in one sequence

    /// <summary>The methods and frame of one body's local functions: each function's method by its id, the frame's type and its field per captured local by the local's id
    /// and its field per captured parameter of the enclosing method by the parameter's index (null and empty when the functions capture nothing). A closure environment the
    /// functions read (<see cref="LocalFunctionFrames.Frame.Environments"/>) gets its field of the frame when the body opens it, since its class is made there
    /// (<see cref="DefineEnvironment"/>): <see cref="HeldEnvironments"/>, the field and the environment by id, which the functions' bodies, printed after the body, read.</summary>
    public sealed record FrameLayout(LocalFunctionFrames.Frame Frame, IReadOnlyDictionary<int, IlMethodDef> Methods, IlTypeDef? Type, IReadOnlyDictionary<int, IlFieldDef> Fields,
        IReadOnlyDictionary<int, IlFieldDef> ParameterFields)
    {
        /// <summary>The frame's field of each closure environment the functions read, and the environment, by id, once the body has opened it.</summary>
        public Dictionary<int, (IlFieldDef Field, IlEnvironment Environment)> HeldEnvironments { get; } = [];
    }

    /// <summary>Define the methods of <paramref name="frame"/>'s local functions, and its frame type when they capture a local, for a body that is static when
    /// <paramref name="isStatic"/>; the bodies are printed afterwards (<see cref="IlBodyPrinter"/>), so a function's body can call one declared after it.</summary>
    public FrameLayout Lay(LocalFunctionFrames.Frame frame, bool isStatic)
    {
        int ordinal = _displayClasses++;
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

    /// <summary>Push the delegate of <paramref name="lambda"/>, a lambda of no environment, in <paramref name="il"/>, printing its body into a method of the host type;
    /// <paramref name="pushThis"/> pushes the instance an instance lambda binds.</summary>
    public void Emit(IlBodyBuilder il, Lambda lambda, Action pushThis)
    {
        int ordinal = _ordinal++;
        IlMethodDef method = DefineLambda(type, lambda, $"<{Member}>b__{ordinal}", lambda.IsStatic, environment: null);
        IlMethod constructor = refs.DelegateConstructor(lambda.DelegateType);
        if (!lambda.IsStatic)
        {
            pushThis();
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

    /// <summary>Push the delegate of <paramref name="lambda"/>, a lambda of <paramref name="environment"/>: an instance method of the environment's class, bound to the instance
    /// <paramref name="pushEnvironment"/> pushes.</summary>
    public void Emit(IlBodyBuilder il, Lambda lambda, IlEnvironment environment, Action pushEnvironment)
    {
        IlMethodDef method = DefineLambda(environment.Type, lambda, $"<{Member}>b__{_ordinal++}", isStatic: false, environment);
        pushEnvironment();
        il.Emit(IlOp.Ldftn, method);
        il.Emit(IlOp.Newobj, refs.DelegateConstructor(lambda.DelegateType));
    }

    /// <summary>Define the class of the environment <paramref name="id"/>, which holds <paramref name="variables"/> (and <c>this</c> when <paramref name="capturesThis"/>), made where
    /// <paramref name="enclosing"/> (or no environment) is in scope: a <see cref="DisplayClassDecl"/>'s, or a for's (<see cref="For.Environment"/>).</summary>
    public IlEnvironment DefineEnvironment(int id, IEnumerable<Local> variables, bool capturesThis, IlEnvironment? enclosing)
    {
        IlTypeDef environment = type.DefineNestedType($"<>c__DisplayClass{_displayClasses++}_0", TypeAttributes.NestedPrivate | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit,
            refs.Type(new PrimitiveType(Primitive.Object)));
        var fields = new Dictionary<int, IlFieldDef>();
        foreach (Local variable in variables)
            fields.Add(variable.Id, environment.DefineField(variable.Name, FieldAttributes.Public, refs.Type(variable.Type)));
        IlFieldDef? self = capturesThis ? environment.DefineField("<>4__this", FieldAttributes.Public, type) : null;
        IlFieldDef? outer = enclosing is null ? null : environment.DefineField("CS$<>8__locals" + enclosing.Depth, FieldAttributes.Public, enclosing.Type);
        var signature = new IlMethodSignature(true, refs.Type(new PrimitiveType(Primitive.Void)), []);
        IlMethodDef constructor = environment.DefineMethod(ConstructorDecl.MetadataName,
            MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName, signature, []);
        constructor.Body = IlBodyPrinter.Print(refs, this, document, false, [], new PrimitiveType(Primitive.Void), new Block([]), signature, printer =>
        {
            printer.Builder.EmitArgument(IlOp.Ldarg, 0);
            printer.Builder.Emit(IlOp.Call, refs.Imports.Method(RuntimeMembers.Object.New));
        });
        return new IlEnvironment(id, environment, constructor, fields, self, outer, enclosing);
    }

    private IlMethodDef DefineLambda(IlTypeDef owner, Lambda lambda, string name, bool isStatic, IlEnvironment? environment)
    {
        EmitType returns = InvokeReturn(lambda.DelegateType);
        var signature = new IlMethodSignature(!isStatic, refs.Type(returns), [.. lambda.Parameters.Select(p => refs.Type(p.SignatureType))]);
        IlMethodDef method = owner.DefineMethod(name,
            (environment is null ? MethodAttributes.Private : MethodAttributes.Assembly) | MethodAttributes.HideBySig | (isStatic ? MethodAttributes.Static : 0),
            signature, [.. lambda.Parameters.Select(p => p.Name)]);
        method.Body = IlBodyPrinter.Print(refs, this, document, isStatic, lambda.Parameters, returns, lambda.Body, signature, environment: environment);
        return method;
    }

    /// <summary>What the delegate's <c>Invoke</c> returns: <c>void</c> for an <c>Action</c>, the last type argument of a <c>Func</c> or a <c>Converter</c> (the base library's delegates are the only
    /// ones the tree names; a module declares none).</summary>
    private static EmitType InvokeReturn(EmitType delegateType) => delegateType switch
    {
        RuntimeType { Type: { Namespace: "System", Name: "Action" } } => new PrimitiveType(Primitive.Void),
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System" } r } } when r.Name.StartsWith("Action`", StringComparison.Ordinal) => new PrimitiveType(Primitive.Void),
        GenericInstance { Definition: RuntimeType { Type: { Namespace: "System" } r }, Args: var args } when (r.Name.StartsWith("Func`", StringComparison.Ordinal) || r.Name.StartsWith("Converter`", StringComparison.Ordinal) || r.Name.StartsWith("Comparison`", StringComparison.Ordinal)) =>
            r.Name.StartsWith("Comparison`", StringComparison.Ordinal) ? new PrimitiveType(Primitive.Int32) : args[^1],
        _ => throw new IlModelException($"the IL printer knows no Invoke of the delegate type {EmitTypeText.Format(delegateType)}"),
    };
}

/// <summary>A closure environment's class (<see cref="IlLambdaHost.DefineEnvironment"/>): its constructor, the field of each captured variable by <see cref="Local.Id"/>, the field
/// that holds <c>this</c> (null when its lambdas capture none), and the field that holds the environment it was made in (null for an outermost one).</summary>
internal sealed record IlEnvironment(int Id, IlTypeDef Type, IlMethodDef Constructor, IReadOnlyDictionary<int, IlFieldDef> Fields, IlFieldDef? This, IlFieldDef? Outer,
    IlEnvironment? Enclosing)
{
    /// <summary>How many environments enclose it.</summary>
    public int Depth => Enclosing is null ? 0 : Enclosing.Depth + 1;
}
