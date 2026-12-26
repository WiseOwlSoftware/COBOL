// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>What the emitters of one body share and none of them owns: the references, the instruction builder, whether the method is static, its parameters, and the IL local
/// of each local the tree declares in it.</summary>
internal sealed class IlBodyFrame(IlReferences refs, bool isStatic, ImmutableArray<ParameterDecl> parameters)
{
    private readonly Dictionary<int, IlLocal> _locals = [];

    /// <summary>The types and members the body names.</summary>
    public IlReferences Refs { get; } = refs;

    /// <summary>The body's instructions.</summary>
    public IlBodyBuilder Il { get; } = new();

    /// <summary>Whether the method has no instance.</summary>
    public bool IsStatic { get; } = isStatic;

    /// <summary>The parameters the method declares.</summary>
    public ImmutableArray<ParameterDecl> Parameters { get; } = parameters;

    /// <summary>The IL argument of the parameter at <paramref name="index"/>: argument 0 of an instance method is its instance.</summary>
    public int ArgumentAt(int index) => index + (IsStatic ? 0 : 1);

    /// <summary>The IL argument <paramref name="p"/> names.</summary>
    public int Argument(ParamPlace p)
    {
        Parameter(p);
        return ArgumentAt(p.Index);
    }

    /// <summary>Whether the argument <paramref name="p"/> names holds the variable's address, not its value.</summary>
    public bool IsByRef(ParamPlace p) => Parameter(p).RefKind != EmitRefKind.None;

    /// <summary>The parameter of this body <paramref name="p"/> names, by its index and its name: another name is another function's parameter, which only a closure environment reaches
    /// (<see cref="LocalOf"/>).</summary>
    private ParameterDecl Parameter(ParamPlace p) =>
        p.Index < Parameters.Length && Parameters[p.Index] is var parameter && parameter.Name == p.Name ? parameter
            : throw new IlModelException($"the parameter '{p.Name}' at {p.Index} is named in a body that does not declare it");

    /// <summary>Whether <paramref name="type"/> is a value type; a by-ref is not.</summary>
    public bool IsValueType(EmitType type) => type is not ByRefType && Refs.Type(type).IsValueType;

    /// <summary>The IL local of <paramref name="local"/>, made where the tree declares it.</summary>
    public IlLocal DeclareLocal(Local local)
    {
        if (!_locals.TryGetValue(local.Id, out IlLocal? made))
            _locals.Add(local.Id, made = Il.DeclareLocal(Refs.Type(local.Type), local.Name));
        return made;
    }

    /// <summary>⛔ THE IL LOCAL OF A LOCAL THIS BODY DECLARES. A body that names one it does not declare names a variable of another method (a lambda's of the method it is made in, which
    /// <see cref="Closures"/> converts before any back end reads the tree), and a local made for it here would be one nothing stores: refused, in the product as in a test host.</summary>
    public IlLocal LocalOf(Local local) =>
        _locals.TryGetValue(local.Id, out IlLocal? made) ? made : throw new IlModelException($"the local '{local.Name}' is named in a body that does not declare it");
}
