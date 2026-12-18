// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// ⛔ HOW THE IL PRINTER NAMES A TYPE OR A MEMBER (the plan's section 2.1 "Members by exact identity"; DESIGN-backend-abstraction section 3.6): an emit-tree
/// <see cref="EmitType"/>, <see cref="MethodTarget"/>, <see cref="CtorRef"/> or <see cref="FieldRef"/> becomes the seam's reference.
/// <list type="bullet">
/// <item>A type or member this module declares (<see cref="ModuleType"/>) is the definition <see cref="IlEmitter"/> made from its <see cref="TypeDecl"/>.</item>
/// <item>A runtime or base-library member is a <b>catalogue entry</b> (<see cref="RuntimeMembers"/>, imported through <see cref="ReferenceImporter"/>), found by the member's identity
/// as the tree states it: declaring definition, name, generic arity, parameter and return types. The tree states no custom modifier (an <c>in</c> parameter's
/// <c>modreq(InAttribute)</c>) and no value-type mark, so the lookup key is the catalogue's canonical text without them; the import then reads the entry's full text, so the
/// reference carries the modifiers the definition states. A member the catalogue does not hold is a defect of the lowering or of the catalogue, and it throws: the printer
/// never makes a reference by name or by reflection (D3).</item>
/// <item>A runtime type that stands alone (a field's, a local's, a cast's) is read from the catalogue's type entries, or from the text of a member that names it, which says
/// whether it is a value type.</item>
/// </list>
/// </summary>
internal sealed partial class IlReferences
{
    private readonly IlModule _module;
    private readonly ReferenceImporter _imports;
    private readonly string _namespace;
    private readonly Dictionary<string, IlTypeDef> _types = new(StringComparer.Ordinal);
    private readonly Dictionary<string, TypeDecl> _declarations = new(StringComparer.Ordinal);
    private readonly Dictionary<(IlTypeDef, string, string), IlMethodDef> _methods = [];
    private readonly Dictionary<(IlTypeDef, string), IlFieldDef> _fields = [];
    private readonly Dictionary<string, IlType> _runtimeTypes = new(StringComparer.Ordinal);

    public IlReferences(IlModule module, ReferenceImporter imports, string @namespace)
    {
        _module = module;
        _imports = imports;
        _namespace = @namespace;
    }

    /// <summary>The namespace every type the module declares stands in (<c>CsNames.ModuleNamespaceOf</c>, as the C# back end's).</summary>
    public string Namespace => _namespace;

    /// <summary>The module the references are made in.</summary>
    public IlModule Module => _module;

    /// <summary>The catalogue importer.</summary>
    public ReferenceImporter Imports => _imports;

    // ── the module's own definitions ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>Record that <paramref name="qualifiedName"/> (<c>Outer.Inner</c>) is <paramref name="definition"/>, declared by <paramref name="declaration"/>.</summary>
    public void Declare(string qualifiedName, TypeDecl declaration, IlTypeDef definition)
    {
        _types.Add(qualifiedName, definition);
        _declarations.Add(qualifiedName, declaration);
    }

    /// <summary>Record the method <paramref name="definition"/> of <paramref name="type"/> under the identity a <see cref="MethodRef"/> names it by.</summary>
    public void Declare(IlTypeDef type, string name, ImmutableArray<EmitType> parameters, IlMethodDef definition) =>
        _methods.Add((type, name, ParametersKey(parameters)), definition);

    /// <summary>Record the field <paramref name="definition"/> of <paramref name="type"/>.</summary>
    public void Declare(IlTypeDef type, IlFieldDef definition) => _fields.Add((type, definition.Name), definition);

    /// <summary>The declaration of the module type <paramref name="type"/>, or null when it is no type of this module.</summary>
    public TypeDecl? DeclarationOf(EmitType type) => type is ModuleType m && _declarations.TryGetValue(m.QualifiedName, out TypeDecl? d) ? d : null;

    /// <summary>The definition of the module type <paramref name="qualifiedName"/>.</summary>
    public IlTypeDef ModuleTypeOf(string qualifiedName) =>
        _types.TryGetValue(qualifiedName, out IlTypeDef? made) ? made
            : throw new IlModelException($"the tree names the module type {qualifiedName}, which no TypeDecl of the module declares");

    // ── types ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The seam's type for <paramref name="type"/>. A nullability annotation is metadata the seam does not carry (DESIGN-emit-tree section 2).</summary>
    public IlType Type(EmitType type) => type switch
    {
        PrimitiveType p => PrimitiveOf(p.Kind),
        RuntimeType r => Runtime(r.Type),
        ModuleType m => ModuleTypeOf(m.QualifiedName),
        NullableType n => Type(n.Inner),
        ArrayType a => _module.ArrayOf(Type(a.Element)),
        ByRefType b => _module.ByRef(Type(b.Element)),
        GenericInstance g => _module.Generic(Type(g.Definition) as IlNamedType
            ?? throw new IlModelException($"{EmitTypeText.Format(g.Definition)} is applied to type arguments but is no named type"), [.. g.Args.Select(Type)]),
        GenericParameter gp => gp.Owner == GenericOwner.Type ? IlGenericParameterType.OfType(gp.Position) : IlGenericParameterType.OfMethod(gp.Position),
        _ => throw new IlModelException($"the IL emitter names no {type.GetType().Name}"),
    };

    private IlType PrimitiveOf(Primitive kind) => CliPrimitiveOf(kind) is { } cli ? IlPrimitiveType.Of(cli)
        // Int128, UInt128 and decimal are value types of the core library, no CLI built-in (ECMA-335 II.23.1.16).
        : Runtime(new TypeRef("System.Runtime", "System", kind.ToString(), 0));

    /// <summary>⛔ THE CLI BUILT-IN TYPE OF A TREE PRIMITIVE (ECMA-335 II.23.1.16): one map for every reference to the type and every attribute value of it; null for
    /// <c>Int128</c>, <c>UInt128</c> and <c>decimal</c>, which are value types of the core library.</summary>
    public static IlPrimitive? CliPrimitiveOf(Primitive kind) => kind switch
    {
        Primitive.Void => IlPrimitive.Void,
        Primitive.Boolean => IlPrimitive.Boolean,
        Primitive.Char => IlPrimitive.Char,
        Primitive.SByte => IlPrimitive.SByte,
        Primitive.Byte => IlPrimitive.Byte,
        Primitive.Int16 => IlPrimitive.Int16,
        Primitive.UInt16 => IlPrimitive.UInt16,
        Primitive.Int32 => IlPrimitive.Int32,
        Primitive.UInt32 => IlPrimitive.UInt32,
        Primitive.Int64 => IlPrimitive.Int64,
        Primitive.UInt64 => IlPrimitive.UInt64,
        Primitive.Single => IlPrimitive.Single,
        Primitive.Double => IlPrimitive.Double,
        Primitive.String => IlPrimitive.String,
        Primitive.Object => IlPrimitive.Object,
        Primitive.Int128 or Primitive.UInt128 or Primitive.Decimal => null,
        _ => throw new IlModelException($"the IL emitter names no primitive {kind}"),
    };

    private IlType Runtime(TypeRef type)
    {
        string key = Key(type.Assembly, Qualified(type));
        if (_runtimeTypes.TryGetValue(key, out IlType? made)) return made;
        string text = CatalogTypes.Value.TryGetValue(key, out string? found) ? found
            : throw new IlModelException($"the runtime type {key} is in no catalogue entry (RuntimeMembers): the tree names a type no generated code may name");
        made = SignatureReader.Type(_imports, _module, text);
        _runtimeTypes.Add(key, made);
        return made;
    }

    private static string Qualified(TypeRef type) => type.Namespace.Length == 0 ? type.Name : type.Namespace + "." + type.Name;

    private static string Key(string assembly, string qualified) => "[" + assembly + "]" + qualified;

    /// <summary>Every named type the catalogue's text states, by its key without value-type marks, to its text with them: the type entries first, then every type a member's
    /// signature names (a member's text marks each value type it names, <c>~[asm]Ns.Name</c>).</summary>
    private static readonly Lazy<Dictionary<string, string>> CatalogTypes = new(() =>
    {
        var types = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (TypeEntry entry in RuntimeMembers.AllTypes) types.TryAdd(entry.Signature.Replace("~", "", StringComparison.Ordinal), entry.Signature);
        foreach (MemberEntry member in RuntimeMembers.AllMembers)
            foreach (Match m in NamedTypeText().Matches(member.Signature))
                types.TryAdd(m.Value.Replace("~", "", StringComparison.Ordinal), m.Value);
        return types;
    });

    /// <summary>A named type in a catalogue text: an optional value-type mark, <c>[assembly]</c>, and the name with its nesting.</summary>
    [GeneratedRegex(@"~?\[[^\]]+\][A-Za-z0-9_.`+~]+")]
    private static partial Regex NamedTypeText();

    // ── members ──────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The seam's method for the call target <paramref name="target"/>.</summary>
    public IlMethod Method(MethodTarget target)
    {
        MethodRef definition = target.Definition;
        IlMethod made = Method(definition.DeclaringType, definition.Name, definition.ParameterTypes, definition.ReturnType, definition.IsStatic, definition.GenericArity);
        return target.TypeArguments.IsDefaultOrEmpty ? made : _module.MethodInstance(made, [.. target.TypeArguments.Select(Type)]);
    }

    /// <summary>⛔ THE TARGET OF A BASE CALL (C# <c>base.M(…)</c>, ECMA-334 clause 12.8.15): the implementation of <c>M</c> the direct base class of <paramref name="self"/> has,
    /// the nearest declaration or override on its base chain. The tree names the slot by its declaration (<c>CobolObject.__CobolInvoke</c>), and <c>call</c> runs the method it
    /// names as declared (ECMA-335 III.3.19), so naming that declaration would skip every override between it and the caller (the standard class BASE's New and
    /// FactoryObject arms, an intermediate class's dispatch). A module class on the chain that declares the method is its definition; past the module, the reference names the
    /// method through the first runtime class on the chain, which the loader resolves by searching that class and its bases (ECMA-335 II.22.25), as Roslyn names an inherited
    /// override.</summary>
    public IlMethod BaseMethod(ModuleType self, MethodTarget target)
    {
        MethodRef definition = target.Definition;
        if (!target.TypeArguments.IsDefaultOrEmpty || definition.GenericArity > 0)
            throw new IlModelException($"the base call of {definition.Name} names a generic method, which no base call of the tree does");
        EmitType? chain = DeclarationOf(self)?.BaseType;
        while (chain is ModuleType m)
        {
            if (_methods.TryGetValue((ModuleTypeOf(m.QualifiedName), definition.Name, ParametersKey(definition.ParameterTypes)), out IlMethodDef? declared)) return declared;
            chain = DeclarationOf(m)?.BaseType;
        }
        if (chain is RuntimeType through && definition.DeclaringType is RuntimeType && TypeKey(through) != TypeKey(definition.DeclaringType))
            return _module.MethodRef(Runtime(through.Type), definition.Name, _imports.Signature(Entry(definition.DeclaringType, definition.Name, definition.ParameterTypes,
                definition.ReturnType, isStatic: false, arity: 0)));
        return Method(target);
    }

    /// <summary>The seam's constructor for <paramref name="ctor"/>.</summary>
    public IlMethod Constructor(CtorRef ctor) =>
        Method(ctor.DeclaringType, ConstructorDecl.MetadataName, ctor.ParameterTypes, new PrimitiveType(Primitive.Void), false, 0);

    /// <summary>The constructor of the delegate type <paramref name="delegateType"/>: <c>.ctor(object, native int)</c> (ECMA-335 II.14.6.1).</summary>
    public IlMethod DelegateConstructor(EmitType delegateType)
    {
        (EmitType definition, ImmutableArray<EmitType> arguments) = delegateType is GenericInstance g ? (g.Definition, g.Args) : (delegateType, []);
        if (definition is not RuntimeType r) throw new IlModelException($"the delegate type {EmitTypeText.Format(delegateType)} is no runtime type");
        string key = "instance " + Key(r.Type.Assembly, Qualified(r.Type)) + "::.ctor(object,i)void";
        MemberEntry entry = CatalogMembers.Value.TryGetValue(key, out MemberEntry? found) ? found
            : throw new IlModelException($"the catalogue holds no constructor {key}");
        return _imports.Method(entry, arguments.IsDefaultOrEmpty ? default : [.. arguments.Select(Type)]);
    }

    /// <summary>Whether the runtime interface <paramref name="face"/>, or an interface it inherits, declares the instance method <paramref name="name"/> with these parameter
    /// and return types: the interface mapping of an implicit implementation (ECMA-334 clause 18.6.5), over every slot the catalogue holds for an implemented interface.</summary>
    public static bool Declares(RuntimeType face, string name, ImmutableArray<EmitType> parameters, EmitType returns)
    {
        string tail = "::" + name + "(" + ParametersKey(parameters) + ")" + TypeKey(returns);
        return InterfaceClosure(TypeKey(face)).Any(key => CatalogMembers.Value.ContainsKey("instance " + key + tail));
    }

    /// <summary>The seam's types of the interfaces the runtime interfaces <paramref name="declared"/> inherit and do not themselves include, each once: a class implementing
    /// an interface lists every interface it inherits too (ECMA-335 II.12.2, as C# lists them).</summary>
    public IEnumerable<IlType> InheritedInterfaces(IEnumerable<RuntimeType> declared)
    {
        string[] keys = [.. declared.Select(face => TypeKey(face))];
        return keys.SelectMany(key => InterfaceClosure(key).Skip(1)).Distinct(StringComparer.Ordinal).Except(keys, StringComparer.Ordinal)
            .Select(key => SignatureReader.Type(_imports, _module, CatalogTypes.Value[key]));
    }

    /// <summary>The key of <paramref name="face"/> followed by the keys of every interface it inherits, from the catalogue's <c>InterfaceBases</c>.</summary>
    private static IEnumerable<string> InterfaceClosure(string face) =>
        CatalogInterfaceBases.Value.TryGetValue(face, out string[]? inherited) ? inherited.Prepend(face) : [face];

    private static readonly Lazy<Dictionary<string, string[]>> CatalogInterfaceBases = new(() =>
        RuntimeMembers.InterfaceBases.GroupBy(p => p.Interface.Signature, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.Select(p => p.Base.Signature).ToArray(), StringComparer.Ordinal));

    private IlMethod Method(EmitType declaringType, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        (EmitType definition, ImmutableArray<EmitType> arguments) = declaringType is GenericInstance g ? (g.Definition, g.Args) : (declaringType, []);
        if (definition is ModuleType m)
        {
            IlTypeDef type = ModuleTypeOf(m.QualifiedName);
            return _methods.TryGetValue((type, name, ParametersKey(parameters)), out IlMethodDef? def) ? def
                : throw new IlModelException($"the tree calls {m.QualifiedName}.{name}({ParametersKey(parameters)}), which the module does not declare");
        }
        MemberEntry entry = Entry(definition, name, parameters, returns, isStatic, arity);
        return _imports.Method(entry, arguments.IsDefaultOrEmpty ? default : [.. arguments.Select(Type)]);
    }

    private static MemberEntry Entry(EmitType definition, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        string key = MemberKey(definition, name, parameters, returns, isStatic, arity);
        return CatalogMembers.Value.TryGetValue(key, out MemberEntry? found) ? found
            : throw new IlModelException($"the catalogue (RuntimeMembers) holds no member {key}: the tree names a member no generated code may call");
    }

    /// <summary>The seam's field for <paramref name="field"/>.</summary>
    public IlField Field(FieldRef field)
    {
        (EmitType definition, ImmutableArray<EmitType> arguments) = field.DeclaringType is GenericInstance g ? (g.Definition, g.Args) : (field.DeclaringType, []);
        if (definition is ModuleType m)
        {
            IlTypeDef type = ModuleTypeOf(m.QualifiedName);
            return _fields.TryGetValue((type, field.Name), out IlFieldDef? def) ? def
                : throw new IlModelException($"the tree names the field {m.QualifiedName}.{field.Name}, which the module does not declare");
        }
        string key = "field " + (field.IsStatic ? "static " : "instance ") + TypeKey(definition) + "::" + field.Name + ":" + TypeKey(field.Type);
        MemberEntry entry = CatalogMembers.Value.TryGetValue(key, out MemberEntry? found) ? found
            : throw new IlModelException($"the catalogue (RuntimeMembers) holds no field {key}");
        return _imports.Field(entry, arguments.IsDefaultOrEmpty ? default : [.. arguments.Select(Type)]);
    }

    private static string MemberKey(EmitType declaring, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        var text = new StringBuilder(isStatic ? "static " : "instance ");
        // a member of a primitive type (string.Concat, int.ToString) is declared by the base library's class, whose name the signature grammar's short form (string, i4) is not
        text.Append(declaring is PrimitiveType p ? "[System.Runtime]System." + p.Kind : TypeKey(declaring)).Append("::").Append(name);
        if (arity > 0) text.Append('`').Append(arity);
        text.Append('(').Append(ParametersKey(parameters)).Append(')').Append(TypeKey(returns));
        return text.ToString();
    }

    private static string ParametersKey(ImmutableArray<EmitType> parameters) => string.Join(",", parameters.Select(TypeKey));

    /// <summary>The catalogue's canonical text of <paramref name="type"/> without value-type marks and custom modifiers (CatalogSignature's grammar).</summary>
    internal static string TypeKey(EmitType type) => type switch
    {
        PrimitiveType p => p.Kind switch
        {
            Primitive.Void => "void",
            Primitive.Boolean => "bool",
            Primitive.Char => "char",
            Primitive.SByte => "i1",
            Primitive.Byte => "u1",
            Primitive.Int16 => "i2",
            Primitive.UInt16 => "u2",
            Primitive.Int32 => "i4",
            Primitive.UInt32 => "u4",
            Primitive.Int64 => "i8",
            Primitive.UInt64 => "u8",
            Primitive.Single => "r4",
            Primitive.Double => "r8",
            Primitive.String => "string",
            Primitive.Object => "object",
            var other => "[System.Runtime]System." + other,
        },
        RuntimeType r => Key(r.Type.Assembly, Qualified(r.Type)),
        NullableType n => TypeKey(n.Inner),
        ArrayType a => TypeKey(a.Element) + "[]",
        ByRefType b => TypeKey(b.Element) + "&",
        GenericInstance g => TypeKey(g.Definition) + "<" + string.Join(",", g.Args.Select(TypeKey)) + ">",
        GenericParameter gp => (gp.Owner == GenericOwner.Type ? "!" : "!!") + gp.Position,
        ModuleType m => "this:" + m.QualifiedName,
        _ => throw new IlModelException($"no catalogue text for a {type.GetType().Name}"),
    };

    /// <summary>Every catalogue member by its canonical text without value-type marks and custom modifiers. Two entries that differ only by a modifier would collide; none
    /// exists (C# cannot overload on one), and the first is kept.</summary>
    private static readonly Lazy<Dictionary<string, MemberEntry>> CatalogMembers = new(() =>
    {
        var members = new Dictionary<string, MemberEntry>(StringComparer.Ordinal);
        foreach (MemberEntry member in RuntimeMembers.AllMembers)
            members.TryAdd(Modifier().Replace(member.Signature, "").Replace("~", "", StringComparison.Ordinal), member);
        return members;
    });

    [GeneratedRegex(@" mod(req|opt)\([^)]*\)")]
    private static partial Regex Modifier();
}
