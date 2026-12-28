// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The root of the emit tree: the bound compilation lowered once into nodes that state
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
public sealed record ModuleDecl(string Name, ImmutableArray<TypeDecl> Types, ImmutableArray<AttributeUse> AssemblyAttributes) : EmitDecl
{
    /// <summary>The namespace the module's types are declared in (<c>Cobol.&lt; S&gt; </c>, <c>ModuleNamespace.ClrName</c>), or null for a module that
    /// is no program's file (a fragment of the lowering a test prints alone). The C# printer writes the file's header and <c>namespace</c> declaration for a module that states one.</summary>
    public string? Namespace { get; init; }

    /// <summary>The namespaces and types the program's names are spelled against inside <see cref="Namespace"/> (C#: its <c>using</c> directives; a portable PDB's import scope), in
    /// order. A runtime or base-library type a node names is a <see cref="RuntimeType"/>, which needs none.</summary>
    public ImmutableArray<ImportDecl> Imports { get; init; } = [];
}

/// <summary>One import of a module (<see cref="ModuleDecl.Imports"/>): the namespace <paramref name="Namespace"/>, whose types are named by their simple names, or, with
/// <paramref name="Alias"/>, the one type <paramref name="Type"/> of it named by the alias (an expansion that lives in another assembly).</summary>
public sealed record ImportDecl(string Namespace, string? Alias = null, string? Type = null) : EmitDecl;

/// <summary>Which kind of type a <see cref="TypeDecl"/> declares.
/// A kind is one value, not a kind plus modifier flags, so an abstract struct, a sealed static class or a record interface cannot be stated. A family that needs
/// another kind (a delegate, say) adds it here together with its rules.</summary>
public enum TypeDeclKind
{
    /// <summary>A sealed class (ECMA-335 II.10.1.4 <c>sealed</c>), which no class derives from: the program class.</summary>
    SealedClass,
    /// <summary>A C# static class (metadata: <c>abstract sealed</c>): every member static, no instance, no interface.</summary>
    StaticClass,
    /// <summary>A C# <c>record struct</c>: a value type whose <c>Equals</c>, <c>GetHashCode</c>, <c>ToString</c>, <c>PrintMembers</c>, <c>op_Equality</c>,
    /// <c>op_Inequality</c> and <c>IEquatable&lt;T&gt;</c> the compiler synthesizes, so a printer that does not get them from its compiler synthesizes them.</summary>
    RecordStruct,
    /// <summary>A C# <c>interface</c> (ECMA-335 II.10.1.4 <c>interface abstract</c>; the OO emitter's INTERFACE-ID and class interfaces): the abstract instance methods
    /// of its contract (<see cref="MethodSlot.Abstract"/>), the static fields and nested record structs a unit's numeric profiles and group layouts need (C# 8 interface
    /// statics), and the interfaces it extends (<see cref="TypeDecl.Interfaces"/>: those an INTERFACE-ID inherits; a class interface extends none). It holds no instance state and no
    /// constructor.</summary>
    Interface,
    /// <summary>An open C# <c>class</c> (the OO emitter's class halves): not sealed, so a subclass may derive from it, and with the base type
    /// <see cref="TypeDecl.BaseType"/> states.</summary>
    Class,
}

/// <summary>How a method occupies its type's slots (C# <c>virtual</c>, <c>abstract</c>, <c>override</c>; ECMA-335 II.15.4.2 <c>virtual</c>, <c>newslot</c>, <c>final</c>, <c>abstract</c>).
/// <see cref="Direct"/> is the slot of every method outside a class hierarchy or an interface's contract: not virtual, called by its exact declaration. An
/// <see cref="Abstract"/> method is an interface's: its body is empty, or one <c>throw</c>.</summary>
public enum MethodSlot
{
    /// <summary>A method that is no virtual slot: a static method, or an instance method called by its exact declaration.</summary>
    Direct,
    /// <summary>A slot of an interface's contract, which every class that lists the interface implements: abstract (CLI: <c>public hidebysig newslot abstract virtual</c>), or, with a body that
    /// throws, virtual, so that the CLR also loads a class that relies on a superclass in another module for the method when that superclass does not have it.</summary>
    Abstract,
    /// <summary>A new virtual slot of a class (C# <c>virtual</c>; CLI <c>hidebysig newslot virtual</c>; the OO emitter's METHOD-ID, §2023:9.3.6 runtime-class
    /// dispatch): an instance method of an open class, which a subclass may override.</summary>
    Virtual,
    /// <summary>An override of the virtual slot <see cref="MethodDecl.Overridden"/> names (C# <c>override</c>; CLI <c>hidebysig virtual</c>, reusing the base's slot, or a new slot with
    /// a <c>.override</c> MethodImpl and <c>PreserveBaseOverridesAttribute</c> where its return type is a covariant one, ECMA-335 II.10.3.4).</summary>
    Override,
    /// <summary>An override no subclass may override again (C# <c>sealed override</c>; CLI <c>hidebysig virtual final</c>).</summary>
    SealedOverride,
}

/// <summary>Who may see a declaration. The module is one assembly, so only <see cref="Private"/> narrows what a body may name; <see cref="Internal"/> and
/// <see cref="Public"/> differ to the assembly's users.</summary>
public enum Visibility
{
    /// <summary>Private: the declaring type and the types nested in it.</summary>
    Private,
    /// <summary>Internal.</summary>
    Internal,
    /// <summary>Public.</summary>
    Public,
    /// <summary>Protected (C# <c>protected</c>; CLI <c>family</c>): the declaring class and the classes derived from it, in any assembly: the OO class halves'
    /// overrides of the runtime's <c>protected internal</c> members (<c>__FactoryClassType</c>, <c>__Create</c>), which an override in another assembly states as <c>protected</c>
    /// (ECMA-335 II.10.3.3: an override may narrow <c>famorassem</c> to <c>family</c> across assemblies). Only a member of a class is protected.</summary>
    Protected,
}

/// <summary>A member of a type (<see cref="TypeDecl.Members"/>): a constant, a field, a constructor, a type initializer, a method, a property, an auto-implemented property or a
/// nested type.</summary>
[EmitNode]
public abstract record EmitMember : EmitDecl
{
    /// <summary>Trivia: the comments printed with the member (a field's <see cref="CommentPlacement.EndOfLine"/> comment names the COBOL item it holds). The C# printer
    /// prints them, the IL emitter ignores them, and they never change the member's meaning.</summary>
    public ImmutableArray<Comment> Comments { get; init; } = [];

    /// <summary>Trivia: the blank lines the C# printer writes before the member. No metadata
    /// or IL states it.</summary>
    public int BlankLinesBefore { get; init; }
}

/// <summary>A type this module declares. Its qualified name is the nesting of its <see cref="Name"/>s (<c>Outer.Inner</c>). Its interfaces are runtime interfaces (each a
/// non-generic <see cref="RuntimeType"/>) and, for an <see cref="TypeDeclKind.Interface"/> that extends one, interfaces the module declares (a <see cref="ModuleType"/>).</summary>
/// <param name="Name">The C# name of the type alone, without its namespace and enclosing types.</param>
/// <param name="Kind">Whether the type is a class, a record struct or an interface, and which kind of it.</param>
/// <param name="Visibility">Who may name the type.</param>
/// <param name="Interfaces">The interfaces the type states itself; those its base class implements are not repeated.</param>
/// <param name="Members">the members in declaration order: the order is part of what the type states, since C# numbers the members it synthesizes
/// (a lambda's method and cache field, <c>&lt;.ctor&gt;b__1_0</c>) by the declaring member's position among all the type's members, and runs field initializers in
/// textual order, so a printer writes them in this order and never by kind.</param>
/// <param name="Attributes">The custom attributes of the type, in the order they are written.</param>
public sealed record TypeDecl(
    string Name, TypeDeclKind Kind, Visibility Visibility, ImmutableArray<EmitType> Interfaces, ImmutableArray<EmitMember> Members,
    ImmutableArray<AttributeUse> Attributes) : EmitMember
{
    /// <summary>The base class (ECMA-335 II.10.1.1 <c>extends</c>): the runtime class or open module class this class derives from, or null for the
    /// root every class has (<c>object</c>; a value type's <c>ValueType</c>). Only a <see cref="TypeDeclKind.Class"/> or <see cref="TypeDeclKind.SealedClass"/> states one.</summary>
    public EmitType? BaseType { get; init; }

    /// <summary>The constants of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<ConstDecl> Constants => [.. Members.OfType<ConstDecl>()];
    /// <summary>The fields of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<FieldDecl> Fields => [.. Members.OfType<FieldDecl>()];
    /// <summary>The methods of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<MethodDecl> Methods => [.. Members.OfType<MethodDecl>()];
    /// <summary>The properties of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<PropertyDecl> Properties => [.. Members.OfType<PropertyDecl>()];
    /// <summary>The auto-implemented properties of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<AutoPropertyDecl> AutoProperties => [.. Members.OfType<AutoPropertyDecl>()];
    /// <summary>The nested types of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<TypeDecl> Nested => [.. Members.OfType<TypeDecl>()];
    /// <summary>The constructors of <see cref="Members"/>, in order.</summary>
    public ImmutableArray<ConstructorDecl> Constructors => [.. Members.OfType<ConstructorDecl>()];
    /// <summary>The type initializers of <see cref="Members"/> (at most one).</summary>
    public ImmutableArray<StaticConstructorDecl> StaticConstructors => [.. Members.OfType<StaticConstructorDecl>()];
}

/// <summary>A constant (C# <c>const</c>; ECMA-335 II.22.15 a <c>static literal</c> field): its type is its value's. It has no storage, so no body names it
/// through a <see cref="FieldRef"/>: a use of it is the <see cref="Constant"/> itself.</summary>
public sealed record ConstDecl(string Name, Visibility Visibility, Constant Value) : EmitMember;

/// <summary>A field. A readonly instance field is stored to only by a constructor of its type, through <c>this</c> (rule B1). <paramref name="Initializer"/> is the value the field holds when its
/// type's storage is created (C#: the field initializer; the IL emitter runs it at the start of the type's static or instance constructor): an expression of the
/// field's type that names no <c>this</c>, parameter or local (CS0236), or null for the type's default.</summary>
public sealed record FieldDecl(
    string Name, EmitType Type, Nullability Nullability, bool IsStatic, bool IsReadOnly, Visibility Visibility, ImmutableArray<AttributeUse> Attributes,
    EmitExpr? Initializer = null) : EmitMember;

/// <summary>A method with its body. A parameter is by value or by <c>ref</c> (<see cref="ParameterDecl.RefKind"/>); it is static or an instance method, and an instance method of a
/// class may be a virtual slot or an override of one (<see cref="Slot"/>). <paramref name="ExplicitInterface"/> is the interface whose member this method implements
/// explicitly (C# <c>void ICobolProgram.Activate()</c>; ECMA-335 II.22.27 a MethodImpl, a private virtual final method): a runtime interface, or an interface the module declares
/// (<see cref="ModuleType"/>: the OO covariant-return adapter, §2023:9.3.8.2.3 5a/5c2). <paramref name="Name"/> is that member's name, the interface is one
/// the type lists or one of its bases, and the method has no access of its own (<see cref="Visibility.Private"/>). Null for an ordinary method.</summary>
public sealed record MethodDecl(
    string Name, ImmutableArray<ParameterDecl> Parameters, EmitType Return, Nullability ReturnNullability, bool IsStatic, Visibility Visibility, Block Body,
    ImmutableArray<AttributeUse> Attributes, EmitType? ExplicitInterface = null) : EmitMember
{
    /// <summary>A readonly instance member of a record struct (C# <c>readonly</c> on the method; ECMA-335 II.23.2.1 a by-ref <c>this</c> the method does not write through; the published record's <c>__Land</c>, <c>__Put</c> and <c>AsImage</c>):
    /// its body stores to no instance field and calls no setter of an
    /// auto-implemented property through <c>this</c>. Only an instance method of a record struct is one.</summary>
    public bool IsReadOnly { get; init; }

    /// <summary>The method's slot (<see cref="MethodSlot"/>): <see cref="MethodSlot.Direct"/> unless the method is an interface's abstract slot or a class's virtual slot
    /// or override of one.</summary>
    public MethodSlot Slot { get; init; }

    /// <summary>Whether the method has code: every method but an interface's whose <see cref="Body"/> is empty.</summary>
    public bool HasBody => Slot != MethodSlot.Abstract || !Body.Statements.IsDefaultOrEmpty;

    /// <summary>The method an override overrides: the virtual method of a base class, by its exact identity (its declaring class, name, parameters and return),
    /// for a method whose <see cref="Slot"/> is <see cref="MethodSlot.Override"/> or <see cref="MethodSlot.SealedOverride"/>, and null for every other. An IL emitter reads
    /// it to state a covariant return's <c>.override</c> (ECMA-335 II.10.3.4); the C# printer prints <c>override</c> and C# finds the base member itself.</summary>
    public MethodRef? Overridden { get; init; }

    /// <summary>The method hides an inherited one of the same signature (C# <c>new</c>, which only the C# text spells; an interface that presents a prototype its
    /// several base interfaces both declare, §2023:11.6.3 SR5). In metadata a hiding slot is one more slot, so no IL emitter states it. A method that hides is an interface's or a
    /// class's direct member, never a virtual slot (rules D21, D23).</summary>
    public bool HidesInherited { get; init; }

    /// <summary>The custom attributes of the method's return value (C# <c>[return: …]</c>; ECMA-335 II.22.33 the Param row of sequence 0, which carries them; the host entry's <c>Call</c> carries its RETURNING item's repository record there).
    /// </summary>
    public ImmutableArray<AttributeUse> ReturnAttributes { get; init; } = [];
}

/// <summary>An instance constructor of a class or record struct (C# <c>public C(Outer o) { … }</c>; ECMA-335 II.10.5.1 an <c>.ctor</c>, <c>specialname rtspecialname</c>): its
/// parameters are by value and its body is an instance method's of no return, the one place a readonly instance field of its type is stored to (through <c>this</c>, rule
/// B1). The base constructor it calls first is <see cref="Base"/>, or <c>object</c>'s where the class states no base type. Declaring one removes the parameterless
/// constructor C# would give the class, so a <c>new</c> of the type names one of its declared constructors (rule B1). A static class declares none. A record struct declares at
/// most one, public and of no parameters (C# 10's explicit parameterless struct constructor, CS8958; the published record's <c>new R()</c> gives each
/// member its initial value), which <c>new R()</c> runs and <c>default(R)</c> does not; a field its body leaves unassigned holds its type's default, so an IL emitter zeroes the
/// instance first, as C# 11 does.</summary>
public sealed record ConstructorDecl(ImmutableArray<ParameterDecl> Parameters, Visibility Visibility, Block Body) : EmitMember
{
    /// <summary>The constructor's metadata name.</summary>
    public const string MetadataName = ".ctor";

    /// <summary>The base constructor it runs first (C# <c>: base(…)</c>; ECMA-335 II.10.5.1: an instance constructor calls a constructor of its base class on <c>this</c> before any
    /// other use of it; the OO class halves' file-registering constructor): required, and only allowed, for a constructor of a class that states a
    /// <see cref="TypeDecl.BaseType"/>. A class with no base runs <c>object</c>'s, which each printer calls itself.</summary>
    public BaseConstructorCall? Base { get; init; }
}

/// <summary>A parameter of a method or a lambda; <paramref name="DefaultValue"/> is the constant a caller that omits it supplies. <paramref name="IsParams"/> marks a
/// method's last parameter, a one-dimensional array, as its parameter array (C# <c>params T[]</c>; ECMA-335 II.21 <c>ParamArrayAttribute</c>), which a caller may pass as its elements
/// (the debugging reference trigger <c>__RunDebugRef</c> takes its subscripts so).</summary>
/// <param name="Name">The C# name the body reads the parameter by.</param>
/// <param name="Type">The type of the variable the parameter names: for a by-reference parameter the type it refers to (<c>long</c> for <c>ref long</c>), never a
/// <see cref="ByRefType"/>, so a <see cref="ParamPlace"/> of it is that variable, read and written through the reference.</param>
/// <param name="Nullability">Whether the argument may be null, which the parameter's metadata states.</param>
/// <param name="DefaultValue">The value a caller that omits the argument passes, null for a parameter every caller must
/// supply.</param>
/// <param name="IsParams">Whether the parameter is the method's parameter array.</param>
/// <param name="RefKind">By value or by reference: <see cref="EmitRefKind.Ref"/> is a method's <c>ref</c> parameter (ECMA-335 II.23.2.10 a BYREF
/// <c>Param</c>), the variable the caller passes by its address (<see cref="AddressOf"/>); its signature type is <see cref="SignatureType"/>. The node set declares no
/// <c>in</c> parameter and no by-reference parameter of a lambda: the host entry's <c>Call</c> takes each BY REFERENCE formal's variable by <c>ref</c>.
/// <see cref="EmitRefKind.Out"/> is a method's <c>out</c> parameter (the same BYREF <c>Param</c> with the <c>Out</c> flag, ECMA-335 II.23.1.13): its variable is unassigned at
/// entry, is read only after the body stores it, and is definitely assigned at every return (C# CS0269, CS0177; the published record's
/// <c>__TryGet(…, out R __r)</c>).</param>
public sealed record ParameterDecl(string Name, EmitType Type, Nullability Nullability, Constant? DefaultValue, bool IsParams = false, EmitRefKind RefKind = EmitRefKind.None) : EmitDecl
{
    /// <summary>The custom attributes of the parameter (C# <c>[A] T p</c>; ECMA-335 II.22.33 its Param row; the host entry's <c>Call</c> carries each formal's
    /// repository record on its parameter).</summary>
    public ImmutableArray<AttributeUse> Attributes { get; init; } = [];

    /// <summary>The parameter's type in its method's signature: <see cref="Type"/>, or the <see cref="ByRefType"/> of it for a by-reference parameter, as a call's
    /// <see cref="MethodRef.ParameterTypes"/> names it.</summary>
    public EmitType SignatureType => RefKind == EmitRefKind.None ? Type : new ByRefType(Type, RefKind);
}

/// <summary>A get-only property: its getter is the method <c>get_</c><see cref="Name"/> of no parameters returning <see cref="Type"/>, with the property's staticness
/// and visibility and <see cref="Getter"/> as its body. A body calls it as that method (<see cref="Getter"/> is the accessor's whole definition, so no accessor names
/// another method). An instance property of a record struct is readonly (C# <c>public readonly T P =&gt; …</c>): its getter writes nothing through <c>this</c>, as a record struct's
/// <see cref="MethodDecl.IsReadOnly"/> members, so the type kind says it and the node holds no flag. <paramref name="ExplicitInterface"/> is the interface whose property this implements explicitly (C# <c>bool ICobolProgram.Edition =&gt; true;</c>), as
/// for <see cref="MethodDecl"/>; the property then has no access of its own and its getter is no member a body can name.</summary>
public sealed record PropertyDecl(
    string Name, EmitType Type, Nullability Nullability, bool IsStatic, Visibility Visibility, Block Getter, RuntimeType? ExplicitInterface = null) : EmitMember
{
    /// <summary>The getter's metadata name.</summary>
    public string GetterName => "get_" + Name;

    /// <summary>The getter's slot: <see cref="MethodSlot.Direct"/>, or an override of a base class's virtual property (C# <c>protected override Type?
    /// __FactoryClassType =&gt; …</c>), whose getter overrides <see cref="Overridden"/>.</summary>
    public MethodSlot Slot { get; init; }

    /// <summary>The getter an overriding property's getter overrides, by its exact identity, or null for a property that overrides nothing.</summary>
    public MethodRef? Overridden { get; init; }

    /// <summary>The property hides an inherited member of its name (C# <c>new</c>, which only the C# text spells: the factory half's <c>__Instance</c>, which hides its superclass's,
    /// §2023:9.3.14.2). No metadata states it.</summary>
    public bool HidesInherited { get; init; }
}

/// <summary>An auto-implemented property with a getter and a setter (C# <c>public T Name { get; set; }</c>; the published record's members, the
/// .NET face of each COBOL member a host reads and writes). Its storage is a private field the printer makes (C#: the compiler-generated backing field, ECMA-335 II.22.15),
/// which no body names: a body reads it through <c>get_Name()</c> and writes it through <c>set_Name(T value)</c> (a <see cref="Call"/> of the accessor's
/// <see cref="MethodRef"/>, roles <see cref="MethodRole.Getter"/> and <see cref="MethodRole.Setter"/>), and a member initializer through its <see cref="PropertyRef"/> (rule B1).
/// In a record struct its getter is a readonly member (C# makes an auto getter of a struct readonly) and its backing field is an instance field of the layout.</summary>
public sealed record AutoPropertyDecl(string Name, EmitType Type, Nullability Nullability, bool IsStatic, Visibility Visibility) : EmitMember
{
    /// <summary>The getter's metadata name.</summary>
    public string GetterName => "get_" + Name;
    /// <summary>The setter's metadata name.</summary>
    public string SetterName => "set_" + Name;
}

/// <summary>A custom attribute: its constructor, its positional arguments and its named ones. The values come from the compiler's <c>RepositoryAttributes</c>
/// (<c>RepositoryAttributeNodes</c>). Each argument is a <see cref="Constant"/>, or a one-dimensional array of constants as an <see cref="ArrayInit"/> (ECMA-335 II.23.3: a
/// FixedArg or a named argument is an elem, or an SZARRAY of them), held to the attribute argument types by rule D15.</summary>
public sealed record AttributeUse(CtorRef Ctor, ImmutableArray<EmitExpr> PositionalArgs, ImmutableArray<NamedArg> NamedArgs) : EmitDecl;

/// <summary>A named argument of an attribute: a field (<paramref name="IsField"/>) or a property; its value is an argument as <see cref="AttributeUse"/> states one.</summary>
public sealed record NamedArg(string Name, bool IsField, EmitExpr Value) : EmitDecl;

// ── closures ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

/// <summary>
/// A closure environment: the lowering performed capture analysis once and states, on the block that owns the
/// captured variables, which are captured (<paramref name="Fields"/>) and whether the lambdas capture <c>this</c>. A statement: it creates the
/// environment at scope entry and runs <paramref name="Scope"/> in it. A captured variable is reached only through <see cref="CapturedPlace"/>.
/// A parameter of the enclosing body is captured as one of <see cref="Parameters"/> (rule B21), filled from the parameter when the environment is created.
/// The IL emitter lays out the nested class, its creation, the delegate and its method; the C# printer prints the variable's name and the lambda.
/// </summary>
public sealed record DisplayClassDecl(int Id, ImmutableArray<Local> Fields, bool CapturesThis, Block Scope) : EmitStmt
{
    /// <summary>The parameters of the enclosing body the environment captures (rule B21).</summary>
    public ImmutableArray<CapturedParameter> Parameters { get; init; } = [];
}
