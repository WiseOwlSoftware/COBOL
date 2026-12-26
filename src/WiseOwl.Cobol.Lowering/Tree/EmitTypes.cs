// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

// ⛔ THE EMIT TREE'S TYPES AND MEMBER REFERENCES (kb/Work PB6838, PB6848; docs/rearchitecture/DESIGN-emit-tree.md §2, §3). They state .NET identity
// and no spelling: a type is a primitive, a runtime or BCL type by metadata identity, a type this module declares (by its qualified name),
// an array, a by-ref, a generic instance or a generic parameter. A member is named by its exact signature, so no printer resolves an overload.
// Equality of a node is NOT structural over its collections (an ImmutableArray compares by reference): two trees are compared by their
// canonical text (EmitTreeDump), and two types by EmitTypeText.Same.

/// <summary>
/// An identity value of the tree that carries no family (<see cref="EmitNode.Origin"/>): a type, a reference to a member, a local, a label.
/// A value holds only values and scalars, never an <see cref="EmitNode"/>, so the attribution walk (<see cref="EmitAttribution"/>) passes over it.
/// </summary>
[EmitNode]
public abstract record EmitValue;

/// <summary>A type of the emit tree. Nullability is not part of it: it is a <see cref="Nullability"/> on the declaration that holds the type.</summary>
[EmitNode]
public abstract record EmitType : EmitValue;

/// <summary>The BCL primitives the tree computes with. <c>Void</c> is the type of a statement-like call and of no value.</summary>
public enum Primitive
{
    /// <summary><c>void</c>.</summary>
    Void,
    /// <summary><c>bool</c>.</summary>
    Boolean,
    /// <summary><c>char</c>.</summary>
    Char,
    /// <summary><c>sbyte</c>.</summary>
    SByte,
    /// <summary><c>byte</c>.</summary>
    Byte,
    /// <summary><c>short</c>.</summary>
    Int16,
    /// <summary><c>ushort</c>.</summary>
    UInt16,
    /// <summary><c>int</c>.</summary>
    Int32,
    /// <summary><c>uint</c>.</summary>
    UInt32,
    /// <summary><c>long</c>.</summary>
    Int64,
    /// <summary><c>ulong</c>.</summary>
    UInt64,
    /// <summary><c>Int128</c>.</summary>
    Int128,
    /// <summary><c>UInt128</c>.</summary>
    UInt128,
    /// <summary><c>float</c>.</summary>
    Single,
    /// <summary><c>double</c>.</summary>
    Double,
    /// <summary><c>decimal</c>.</summary>
    Decimal,
    /// <summary><c>string</c>.</summary>
    String,
    /// <summary><c>object</c>.</summary>
    Object,
}

/// <summary>A primitive type.</summary>
public sealed record PrimitiveType(Primitive Kind) : EmitType;

/// <summary>A runtime or BCL type, by metadata identity.</summary>
public sealed record RuntimeType(TypeRef Type) : EmitType;

/// <summary>A generated type by its name, a name and not the declaration, so a type that mentions itself is no cycle of the tree. A type this module declares is named by its qualified name
/// (<c>Outer.Inner</c>), which <see cref="EmitTreeChecker"/> resolves against the module's <see cref="TypeDecl"/>s. One that another module declares (<paramref name="OfAnotherModule"/>) is named by
/// its full name in metadata (<c>Cobol.LIB.LEDGER</c>), which <see cref="EmitModule.OoTypes"/> holds the home of; how a language roots and escapes that name is its printer's (kb/Work PB6338).</summary>
public sealed record ModuleType(string QualifiedName, bool OfAnotherModule = false) : EmitType;

/// <summary>A reference type annotated as possibly null where it stands as a type argument (<c>CobolTable.Fill&lt;Account?&gt;</c>, the delegate of the lambda that returns it): metadata (<c>NullableAttribute</c>) the C# printer
/// states and an IL emitter drops, so it is the one place a type carries <see cref="Nullability"/>, a type argument having no declaration to hold it. It stands only as a type argument of a
/// <see cref="GenericInstance"/> or a <see cref="MethodInstance"/>, or as the element of an <see cref="ArrayType"/> (<c>CobolVarGroup[]?[]</c>, a published record's table of object references, kb/Work PB6912),
/// and only over a reference type.</summary>
public sealed record NullableType(EmitType Inner) : EmitType;

/// <summary>A single-dimension zero-based array.</summary>
public sealed record ArrayType(EmitType Element) : EmitType;

/// <summary>A by-reference type: <c>ref</c>, <c>in</c> or <c>out</c> of <paramref name="Element"/>.</summary>
public sealed record ByRefType(EmitType Element, EmitRefKind Kind) : EmitType;

/// <summary>A generic type applied to its arguments: <c>CobolDynTable&lt;Rec&gt;</c>.</summary>
public sealed record GenericInstance(EmitType Definition, ImmutableArray<EmitType> Args) : EmitType;

/// <summary>A generic parameter of a type or of a method, by position.</summary>
public sealed record GenericParameter(int Position, GenericOwner Owner) : EmitType;

/// <summary>Whose generic parameter a <see cref="GenericParameter"/> is.</summary>
public enum GenericOwner
{
    /// <summary>The declaring type's.</summary>
    Type,
    /// <summary>The method's.</summary>
    Method,
}

/// <summary>How a parameter, a place's address or a by-ref type is passed.</summary>
public enum EmitRefKind
{
    /// <summary>By value.</summary>
    None,
    /// <summary><c>ref</c>.</summary>
    Ref,
    /// <summary><c>in</c>.</summary>
    In,
    /// <summary><c>out</c>.</summary>
    Out,
}

/// <summary>Whether a field, parameter or return value may be null: metadata (<c>NullableAttribute</c>), not part of a signature.</summary>
public enum Nullability
{
    /// <summary>Not annotated.</summary>
    Oblivious,
    /// <summary>Never null.</summary>
    NotNull,
    /// <summary>May be null.</summary>
    Nullable,
}

/// <summary>A runtime or BCL type by metadata identity: assembly, namespace, name and arity (<c>CobolDynTable`1</c> is name <c>CobolDynTable`1</c>, arity 1).</summary>
public sealed record TypeRef(string Assembly, string Namespace, string Name, int Arity) : EmitValue;

/// <summary>A reference to a method, constructor-free (see <see cref="CtorRef"/>): its declaring type and exact signature.</summary>
[EmitNode]
public abstract record MethodTarget : EmitValue
{
    /// <summary>The method's name.</summary>
    public abstract string MethodName { get; }
    /// <summary>The method this target calls, before its type arguments.</summary>
    public abstract MethodRef Definition { get; }
    /// <summary>The method's type arguments; empty for a method that is not generic.</summary>
    public abstract ImmutableArray<EmitType> TypeArguments { get; }

    /// <summary>The method's identity, <c>Type.Name&lt;args&gt;(parameters)</c>. Sealed so no record below prints its members: <see cref="Definition"/> of a
    /// <see cref="MethodRef"/> is the method itself, which a printout of every member would print without end.</summary>
    public sealed override string ToString() =>
        $"{Definition.DeclaringType}.{MethodName}{(TypeArguments.IsEmpty ? "" : "<" + string.Join(", ", TypeArguments) + ">")}({string.Join(", ", Definition.ParameterTypes)})";
}

/// <summary>What a method is to the language that names it: the C# printer prints a property accessor as the property (<c>x.Prop</c>, <c>x[i]</c>, <c>x.Prop = v</c>) and refuses
/// an operator it has no arm for, rather than print a call C# cannot compile. The IL emitters call every role alike.</summary>
public enum MethodRole
{
    /// <summary>An ordinary method.</summary>
    Ordinary,
    /// <summary>A property's or indexer's <c>get</c> accessor.</summary>
    Getter,
    /// <summary>A property's or indexer's <c>set</c> accessor.</summary>
    Setter,
    /// <summary>A property's <c>init</c> accessor, which C# calls only in an object initializer or a <c>with</c> expression (<see cref="PropertyInit"/>).</summary>
    Initializer,
    /// <summary>A user-defined operator or conversion (<c>op_Addition</c>, <c>op_Implicit</c>), which source never calls by name.</summary>
    Operator,
}

/// <summary>The default value of an optional parameter, as the metadata states it: the parameter's position and name, and its value as the boxed primitive, string or enum underlying
/// value the tree's <see cref="Constant"/> holds (null for a null reference or a <c>default</c> struct). A call that passes a constant equal to it as the last arguments may leave them
/// out of its text, which is the C# printer's rule and not the tree's: the tree states every argument.</summary>
public sealed record ParameterDefault(int Position, string Name, object? Value) : EmitValue
{
    /// <summary>Whether <paramref name="constant"/> is this default: the same integral or character value whatever its width, else equal.</summary>
    public bool Matches(object? constant) => (Value, constant) switch
    {
        (null, null) => true,
        (null, _) or (_, null) => false,
        (bool a, bool b) => a == b,
        (string a, string b) => string.Equals(a, b, StringComparison.Ordinal),
        _ when Integral(Value) is { } a && Integral(constant) is { } b => a == b,
        _ => Value.Equals(constant),
    };

    private static decimal? Integral(object value) => value switch
    {
        char c => c,
        sbyte or byte or short or ushort or int or uint or long or ulong => Convert.ToDecimal(value, System.Globalization.CultureInfo.InvariantCulture),
        _ => null,
    };
}

/// <summary>A method by exact identity: parameter types (a <see cref="ByRefType"/> states <c>ref</c>, <c>in</c> and <c>out</c>), return type, staticness and
/// generic arity. A runtime or BCL member comes from the generated catalogue (<c>RuntimeRefs</c>, kb/Work PB6870), never from text. A member of a generic type
/// is held on its open definition (<c>DeclaringType</c> a <see cref="RuntimeType"/>, its parameters <see cref="GenericParameter"/>s); <see cref="On"/> applies it to
/// the arguments of the receiver it is called on. <c>IsParams</c> states that the last parameter is a <c>params</c> parameter (<c>params ReadOnlySpan&lt;T&gt;</c>, <c>params T[]</c>): a call
/// then passes that argument either as a value of the parameter's type or as an <see cref="ArrayInit"/> of its element type, the one expanded form (checker rule B3; the C# printer
/// prints the elements as the argument list, and an IL emitter builds the array and converts it to the parameter's type).</summary>
public sealed record MethodRef(EmitType DeclaringType, string Name, ImmutableArray<EmitType> ParameterTypes, EmitType ReturnType, bool IsStatic, int GenericArity,
    MethodRole Role, ImmutableArray<ParameterDefault> Defaults, bool IsParams)
    : MethodTarget
{
    /// <summary>An ordinary method with no optional parameter.</summary>
    public MethodRef(EmitType declaringType, string name, ImmutableArray<EmitType> parameterTypes, EmitType returnType, bool isStatic, int genericArity)
        : this(declaringType, name, parameterTypes, returnType, isStatic, genericArity, MethodRole.Ordinary, [], false)
    {
    }

    /// <inheritdoc/>
    public override string MethodName => Name;
    /// <inheritdoc/>
    public override MethodRef Definition => this;
    /// <inheritdoc/>
    public override ImmutableArray<EmitType> TypeArguments => [];

    /// <summary>This method of the declaring type applied to <paramref name="typeArguments"/>.</summary>
    public MethodRef On(params EmitType[] typeArguments) => this with { DeclaringType = new GenericInstance(DeclaringType, [.. typeArguments]) };
}

/// <summary>A generic method applied to its type arguments (a MethodSpec): <c>Enumerable.Select&lt;int, object?&gt;</c>.</summary>
public sealed record MethodInstance(MethodRef Method, ImmutableArray<EmitType> TypeArgs) : MethodTarget
{
    /// <inheritdoc/>
    public override string MethodName => Method.Name;
    /// <inheritdoc/>
    public override MethodRef Definition => Method;
    /// <inheritdoc/>
    public override ImmutableArray<EmitType> TypeArguments => TypeArgs;
}

/// <summary>A constructor by exact identity.</summary>
public sealed record CtorRef(EmitType DeclaringType, ImmutableArray<EmitType> ParameterTypes, ImmutableArray<ParameterDefault> Defaults, bool IsParams) : EmitValue
{
    /// <summary>A constructor with no optional parameter.</summary>
    public CtorRef(EmitType declaringType, ImmutableArray<EmitType> parameterTypes) : this(declaringType, parameterTypes, [], false)
    {
    }

    /// <summary>This constructor of the generic declaring type applied to <paramref name="typeArguments"/>.</summary>
    public CtorRef On(params EmitType[] typeArguments) => this with { DeclaringType = new GenericInstance(DeclaringType, [.. typeArguments]) };
}

/// <summary>A field by exact identity.</summary>
public sealed record FieldRef(EmitType DeclaringType, string Name, EmitType Type, bool IsStatic) : EmitValue
{
    /// <summary>This field of the generic declaring type applied to <paramref name="typeArguments"/>.</summary>
    public FieldRef On(params EmitType[] typeArguments) => this with { DeclaringType = new GenericInstance(DeclaringType, [.. typeArguments]) };
}

/// <summary>A property by exact identity. Its access is a <see cref="Call"/> of an accessor and is never a place; an <c>init</c> setter carries
/// <c>modreq(IsExternalInit)</c>, which <paramref name="InitOnly"/> states.</summary>
public sealed record PropertyRef(EmitType DeclaringType, string Name, EmitType Type, MethodRef? Getter, MethodRef? Setter, bool InitOnly) : EmitValue;

/// <summary>A local variable of a method body: a unique <paramref name="Id"/> within the unit (allocated by <see cref="EmitBuilder"/>) and a name from <c>CsNames</c>.</summary>
public sealed record Local(int Id, string Name, EmitType Type) : EmitValue;

/// <summary>A local function of a method body (kb/Work PB6907), by unique <paramref name="Id"/> within the unit: what a <see cref="LocalFunctionDecl"/> declares and a
/// <see cref="LocalFunctionCall"/> names. <paramref name="Return"/> is the type its calls have.</summary>
public sealed record LocalFunction(int Id, string Name, EmitType Return) : EmitValue;

/// <summary>A label of a method body, by unique <paramref name="Id"/> within the unit.</summary>
public sealed record LabelRef(int Id, string Name) : EmitValue;

/// <summary>The parts of a type a canonical text states (<see cref="EmitTypeText.Format(EmitType, TypeTextParts)"/>): each comparison names the form it means.</summary>
[Flags]
public enum TypeTextParts
{
    /// <summary>The signature shape: no assembly and no nullable annotation, so a type the tree names and the one the runtime's metadata names compare equal (a reference
    /// assembly and its implementation differ, and an annotation is metadata no signature holds): what an interface member, a delegate's <c>Invoke</c> and an overridable
    /// member are matched by (rules D16, B4, B5).</summary>
    Shape = 0,
    /// <summary>A runtime type's assembly (<c>System.Runtime:System.Int128</c>).</summary>
    Assembly = 1,
    /// <summary>A reference type's nullable annotation (<c>string?</c>).</summary>
    Annotations = 2,
    /// <summary>Everything the tree states: the dump's spelling and the checker's findings.</summary>
    Dump = Assembly | Annotations,
}

/// <summary>The one place a type is rendered as canonical text and two types compared: one formatter, whose <see cref="TypeTextParts"/> say which facts the text states.</summary>
public static class EmitTypeText
{
    /// <summary>The canonical text of <paramref name="type"/> with the parts <paramref name="parts"/> states, such as <c>System.Runtime:WiseOwl.Cobol.Runtime.CobolNum</c>,
    /// <c>int[]</c> or <c>ref long</c>; by default everything (<see cref="TypeTextParts.Dump"/>).</summary>
    public static string Format(EmitType type, TypeTextParts parts = TypeTextParts.Dump) => type.Accept(Formatter.Of(parts));

    /// <summary>The exhaustive formatter: a type kind added to the tree fails to compile here until it has its text.</summary>
    private sealed class Formatter(TypeTextParts parts) : IEmitTypeVisitor<string>
    {
        private static readonly Formatter[] s_byParts = [.. Enumerable.Range(0, 4).Select(p => new Formatter((TypeTextParts)p))];

        public static Formatter Of(TypeTextParts parts) => s_byParts[(int)parts];

        private string Text(EmitType type) => type.Accept(this);

        public string Visit(PrimitiveType n) => PrimitiveName(n.Kind);
        public string Visit(RuntimeType n) =>
            (parts.HasFlag(TypeTextParts.Assembly) ? n.Type.Assembly + ":" : "") + (n.Type.Namespace.Length == 0 ? "" : n.Type.Namespace + ".") + n.Type.Name;
        public string Visit(ModuleType n) => (n.OfAnotherModule ? "other:" : "this:") + n.QualifiedName;
        public string Visit(ArrayType n) => Text(n.Element) + "[]";
        public string Visit(ByRefType n) => $"{n.Kind.ToString().ToLowerInvariant()} {Text(n.Element)}";
        public string Visit(GenericInstance n) => $"{Text(n.Definition)}<{string.Join(", ", n.Args.Select(Text))}>";
        public string Visit(GenericParameter n) => (n.Owner == GenericOwner.Type ? "!" : "!!") + n.Position;
        public string Visit(NullableType n) => Text(n.Inner) + (parts.HasFlag(TypeTextParts.Annotations) ? "?" : "");
    }

    /// <summary>Whether two types are the same type: equal text with the assembly and without annotations (<see cref="TypeTextParts.Assembly"/>), since a reference type's nullable
    /// annotation (<see cref="NullableType"/>) is metadata no signature or IL holds and C# converts <c>T?</c> and <c>T</c> by identity (kb/Work PB6912: a published record's
    /// <c>CobolVarGroup[]?[]</c> parameter takes the runtime's <c>CobolVarGroup[][]</c>).</summary>
    public static bool Same(EmitType a, EmitType b) => ReferenceEquals(a, b) || Format(a, TypeTextParts.Assembly) == Format(b, TypeTextParts.Assembly);

    /// <summary>The C# keyword of a primitive (<c>int</c>, <c>string</c>), which is also its canonical spelling; one per <see cref="Primitive"/>, in its order
    /// (<c>EmitTreeDumpTests.ThePrimitiveNames_AlignWithThePrimitiveEnum</c> holds the two aligned).</summary>
    private static readonly string[] s_primitiveNames =
        ["void", "bool", "char", "sbyte", "byte", "short", "ushort", "int", "uint", "long", "ulong", "Int128", "UInt128", "float", "double", "decimal", "string", "object"];

    /// <summary>The canonical spelling of a primitive.</summary>
    public static string PrimitiveName(Primitive p) => s_primitiveNames[(int)p];

    /// <summary>Replace the generic parameters of <paramref name="type"/>: those of the declaring type by <paramref name="typeArgs"/>, those of the method by
    /// <paramref name="methodArgs"/> (either empty when none apply, which leaves its parameters standing).</summary>
    public static EmitType Substitute(EmitType type, ImmutableArray<EmitType> typeArgs, ImmutableArray<EmitType> methodArgs) => type switch
    {
        GenericParameter { Owner: GenericOwner.Type } g when g.Position < typeArgs.Length => typeArgs[g.Position],
        GenericParameter { Owner: GenericOwner.Method } g when g.Position < methodArgs.Length => methodArgs[g.Position],
        ArrayType a => new ArrayType(Substitute(a.Element, typeArgs, methodArgs)),
        ByRefType b => new ByRefType(Substitute(b.Element, typeArgs, methodArgs), b.Kind),
        GenericInstance g => new GenericInstance(g.Definition, [.. g.Args.Select(x => Substitute(x, typeArgs, methodArgs))]),
        NullableType n => new NullableType(Substitute(n.Inner, typeArgs, methodArgs)),
        _ => type,
    };

    /// <summary>The type arguments of a type applied to them (<c>CobolDynTable&lt;Rec&gt;</c> yields <c>Rec</c>), else none.</summary>
    public static ImmutableArray<EmitType> ArgumentsOf(EmitType type) => type is GenericInstance g ? g.Args : [];

    /// <summary>The type a by-ref type refers to, else the type itself.</summary>
    public static EmitType Unref(EmitType type) => type is ByRefType b ? b.Element : type;

    /// <summary>Whether the type is a primitive of <paramref name="kind"/>.</summary>
    public static bool Is(EmitType type, Primitive kind) => (type is NullableType n ? n.Inner : type) is PrimitiveType p && p.Kind == kind;

    /// <summary>Whether a value of the type is a reference the tree may assign to <c>object</c> with no conversion: a string, an array, a type this module or the
    /// runtime declares as a class is unknown here, so only the two sure cases (<c>string</c> and an array) are named.</summary>
    public static bool IsKnownReference(EmitType type) => type is ArrayType || Is(type, Primitive.String);
}
