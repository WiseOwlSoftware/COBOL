// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ROOT OF THE EMIT TREE (kb/Work PB6838, PB6848; docs/rearchitecture/DESIGN-emit-tree.md): the bound compilation lowered once into nodes that state
/// .NET semantics (typed values, storage locations, exact member identity, explicit conversions, evaluation order, structured control, exception regions,
/// closure environments and metadata declarations), neither C# in disguise nor IL. Every node is an immutable sealed record carrying the
/// <see cref="EmitFamily"/> that decided it; build one through <see cref="EmitBuilder"/>, which stamps <see cref="Origin"/>.
/// </summary>
[EmitNode]
public abstract record EmitNode
{
    /// <summary>The construct family whose lowering made this node: the innermost <see cref="EmitBuilder.Family"/> scope open when it was built.
    /// <see cref="EmitFamily.None"/> only for a node built by hand, which <see cref="EmitTreeChecker"/> reports.</summary>
    public EmitFamily Origin { get; init; }

    /// <summary>This node with <paramref name="family"/> as its origin (a copy of the same kind).</summary>
    public EmitNode WithOrigin(EmitFamily family) => this with { Origin = family };
}

// ── declarations ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>A declaration of the module: the assembly, a type or a member of one.</summary>
[EmitNode]
public abstract record EmitDecl : EmitNode;

/// <summary>The assembly's one module: its types and its assembly attributes.</summary>
public sealed record ModuleDecl(string Name, ImmutableArray<TypeDecl> Types, ImmutableArray<AttributeUse> AssemblyAttributes) : EmitDecl;

/// <summary>Which kind of type a <see cref="TypeDecl"/> declares.</summary>
public enum TypeDeclKind
{
    /// <summary>A class.</summary>
    Class,
    /// <summary>A struct.</summary>
    Struct,
    /// <summary>An interface.</summary>
    Interface,
    /// <summary>A delegate.</summary>
    Delegate,
}

/// <summary>Who may see a declaration.</summary>
public enum Visibility
{
    /// <summary>Private.</summary>
    Private,
    /// <summary>Internal.</summary>
    Internal,
    /// <summary>Public.</summary>
    Public,
}

/// <summary>Members a type's declaration does not list because the compiler synthesizes them.</summary>
public enum Synthesis
{
    /// <summary>None: every member is declared.</summary>
    None,
    /// <summary>A public published record: <c>Equals</c>, <c>GetHashCode</c>, <c>ToString</c>, <c>PrintMembers</c>, <c>op_Equality</c>, <c>op_Inequality</c> and
    /// <c>IEquatable&lt;T&gt;</c> are ABI, so a printer that does not get them from its compiler synthesizes them.</summary>
    RecordMembers,
}

/// <summary>How a class may be derived from or instantiated (ECMA-335 II.10.1.4: <c>abstract</c>, <c>sealed</c>; a C# <c>static</c> class is both in metadata).
/// Only a class carries any (<see cref="EmitDeclarationChecker"/>).</summary>
[Flags]
public enum TypeModifiers
{
    /// <summary>None.</summary>
    None = 0,
    /// <summary>Abstract: no instance of it, and it may declare abstract members.</summary>
    Abstract = 1,
    /// <summary>Sealed: no class derives from it.</summary>
    Sealed = 2,
    /// <summary>Static: neither instantiated nor derived from, and every member is static.</summary>
    Static = 4,
}

/// <summary>A type this module declares. Its qualified name is the nesting of its <see cref="Name"/>s (<c>Outer.Inner</c>).</summary>
public sealed record TypeDecl(
    string Name, TypeDeclKind Kind, Visibility Visibility, TypeModifiers Modifiers, EmitType? Base, ImmutableArray<EmitType> Interfaces,
    ImmutableArray<GenericParameterDecl> GenericParameters, ImmutableArray<FieldDecl> Fields, ImmutableArray<MethodDecl> Methods,
    ImmutableArray<PropertyDecl> Properties, ImmutableArray<EventDecl> Events, ImmutableArray<TypeDecl> Nested,
    ImmutableArray<AttributeUse> Attributes, Synthesis Synthesis) : EmitDecl;

/// <summary>A generic parameter a type or method declares.</summary>
public sealed record GenericParameterDecl(string Name) : EmitDecl;

/// <summary>A field.</summary>
public sealed record FieldDecl(
    string Name, EmitType Type, Nullability Nullability, bool IsStatic, bool IsReadOnly, Visibility Visibility, Constant? ConstantValue,
    ImmutableArray<AttributeUse> Attributes) : EmitDecl;

/// <summary>How a method is dispatched.</summary>
[Flags]
public enum MethodModifiers
{
    /// <summary>An instance method that is none of the below.</summary>
    None = 0,
    /// <summary>Static.</summary>
    Static = 1,
    /// <summary>Virtual.</summary>
    Virtual = 2,
    /// <summary>An override.</summary>
    Override = 4,
    /// <summary>Abstract.</summary>
    Abstract = 8,
    /// <summary>Sealed.</summary>
    Sealed = 16,
}

/// <summary>A method; <paramref name="Body"/> is null for an abstract or interface method. <paramref name="Implements"/> names the interface method an
/// explicit implementation implements.</summary>
public sealed record MethodDecl(
    string Name, ImmutableArray<ParameterDecl> Parameters, EmitType Return, Nullability ReturnNullability, MethodModifiers Modifiers,
    Visibility Visibility, ImmutableArray<GenericParameterDecl> GenericParameters, MethodRef? Implements, Block? Body,
    ImmutableArray<AttributeUse> Attributes) : EmitDecl;

/// <summary>A parameter; <paramref name="DefaultValue"/> is the constant a caller that omits it supplies.</summary>
public sealed record ParameterDecl(string Name, EmitType Type, Nullability Nullability, EmitRefKind RefKind, Constant? DefaultValue) : EmitDecl;

/// <summary>A property. Accessors are methods of the type; <paramref name="Getter"/> and <paramref name="Setter"/> name them.</summary>
public sealed record PropertyDecl(string Name, EmitType Type, Nullability Nullability, MethodRef? Getter, MethodRef? Setter, bool InitOnly) : EmitDecl;

/// <summary>An event of a delegate type.</summary>
public sealed record EventDecl(string Name, EmitType Type, bool IsStatic, Visibility Visibility) : EmitDecl;

/// <summary>A custom attribute: its constructor, its positional arguments and its named ones. The values come from the compiler's <c>RepositoryAttributes</c>.</summary>
public sealed record AttributeUse(CtorRef Ctor, ImmutableArray<Constant> PositionalArgs, ImmutableArray<NamedArg> NamedArgs) : EmitDecl;

/// <summary>A named argument of an attribute: a field (<paramref name="IsField"/>) or a property.</summary>
public sealed record NamedArg(string Name, bool IsField, Constant Value) : EmitDecl;

// ── closures ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>
/// A closure environment (the plan's section 2.1, closures): the lowering performed capture analysis once and states, on the block that owns the
/// captured variables, which are captured (<paramref name="Fields"/>) and whether the lambdas capture <c>this</c>. A statement: it creates the
/// environment at scope entry and runs <paramref name="Scope"/> in it. A captured variable is reached only through <see cref="CapturedPlace"/>.
/// The IL printer lays out the nested class, its creation, the delegate and its method; the C# printer prints the variable's name and the lambda.
/// </summary>
public sealed record DisplayClassDecl(int Id, ImmutableArray<Local> Fields, bool CapturesThis, Block Scope) : EmitStmt;
