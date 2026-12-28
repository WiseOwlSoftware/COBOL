// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// How the IL printer names a type or a member: an emit-tree
/// <see cref="EmitType"/>, <see cref="MethodTarget"/>, <see cref="CtorRef"/> or <see cref="FieldRef"/> becomes a reference of the IL model that the writers
/// serialize (the writer seam: <see cref="IlType"/>, <see cref="IlMethod"/>, <see cref="IlField"/>).
/// <list type="bullet">
/// <item>A type or member this module declares (<see cref="ModuleType"/>) is the definition <see cref="IlEmitter"/> made from its <see cref="TypeDecl"/>.</item>
/// <item>An object class or interface another assembly declares (a <see cref="ModuleType"/> of <see cref="EmitModule.OoTypes"/>, imported from the external repository) is a
/// reference to its home, and a member of it is found by the same identity a runtime member is, in the canonical text that assembly's metadata states
/// (<see cref="ReferencedAssemblyCatalog"/>), so the reference repeats the definition's signature as Roslyn's does.</item>
/// <item>A runtime or base-library member is a <b>catalogue entry</b> (<see cref="RuntimeMembers"/>, imported through <see cref="ReferenceImporter"/>), found by the member's identity
/// as the tree states it: declaring definition, name, generic arity, parameter and return types. The tree states no custom modifier (an <c>in</c> parameter's
/// <c>modreq(InAttribute)</c>) and no value-type mark, so the lookup key is the catalogue's canonical text without them; the import then reads the entry's full text, so the
/// reference carries the modifiers the definition states. A member the catalogue does not hold is a defect of the lowering or of the catalogue, and it throws: the printer
/// never makes a reference by name or by reflection.</item>
/// <item>A runtime type that stands alone (a field's, a local's, a cast's) is read from the catalogue's type entries, or from the text of a member that names it, which says
/// whether it is a value type.</item>
/// </list>
/// </summary>
internal sealed partial class IlReferences
{
    private readonly IlModule _module;
    private readonly ReferenceImporter _imports;
    private readonly string _namespace;
    private readonly ModuleTypeKeys _typeKeys = new();
    private readonly Dictionary<string, IlTypeDef> _types = new(StringComparer.Ordinal);
    private readonly Dictionary<string, TypeDecl> _declarations = new(StringComparer.Ordinal);
    private readonly Dictionary<IlTypeDef, string> _keyOf = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<(IlTypeDef, string, string), IlMethodDef> _methods = [];
    private readonly Dictionary<(IlTypeDef, string), IlFieldDef> _fields = [];
    private readonly Dictionary<string, IlType> _runtimeTypes = new(StringComparer.Ordinal);

    /// <summary>What each type, call target, constructor and field node of the tree names, by the node: the answer is a function of the node's value (every reference it
    /// makes is the module's interned one, and every module member is declared before a body names it), and the runtime's are shared nodes (<c>RuntimeRefs</c>) that a
    /// program names thousands of times, whose catalogue key would otherwise be spelled again at each. A module type's name is read in its scope, so the
    /// answers are those of the scope in force (<see cref="Enter"/>).</summary>
    private readonly Dictionary<EmitType, IlType> _typeNodes = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<MethodTarget, IlMethod> _methodNodes = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<CtorRef, IlMethod> _ctorNodes = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<FieldRef, IlField> _fieldNodes = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<string, TypeRef> _ooHomes;

    /// <summary>The key of the type whose scope the tree's type names are read in (<see cref="Enter"/>), and each name's key there.</summary>
    private string? _scope;
    private readonly Dictionary<string, string> _keys = new(StringComparer.Ordinal);
    private readonly IReadOnlyDictionary<string, ReferencedAssemblyCatalog> _catalogs;
    private readonly Dictionary<TypeRef, (ReferencedType Type, Dictionary<string, ReferencedMember> Members)> _foreign = [];

    /// <param name="module">The module the references are made in.</param>
    /// <param name="imports">The catalogue importer, which knows every assembly of <paramref name="catalogs"/> by its simple name.</param>
    /// <param name="namespace">The namespace of the module's types.</param>
    /// <param name="ooTypes">The object types the tree names and another assembly declares (<see cref="EmitModule.OoTypes"/>).</param>
    /// <param name="catalogs">The external repository's assemblies, by simple name.</param>
    public IlReferences(IlModule module, ReferenceImporter imports, string @namespace, ImmutableArray<OoType> ooTypes,
        IReadOnlyDictionary<string, ReferencedAssemblyCatalog> catalogs)
    {
        _module = module;
        _imports = imports;
        _namespace = @namespace;
        _ooHomes = ooTypes.IsDefault ? new(StringComparer.Ordinal) : ooTypes.ToDictionary(t => t.Name, t => t.Home, StringComparer.Ordinal);
        _catalogs = catalogs;
    }

    /// <summary>The namespace every type the module declares stands in (<c>CsNames.ModuleNamespaceOf</c>, as the C# back end's).</summary>
    public string Namespace => _namespace;

    /// <summary>The module the references are made in.</summary>
    public IlModule Module => _module;

    /// <summary>The catalogue importer.</summary>
    public ReferenceImporter Imports => _imports;

    // ── the module's own definitions ─────────────────────────────────────────────────────────────────────────────────

    /// <summary>Record that <paramref name="declaration"/> inside the type whose key is <paramref name="outerKey"/> (null at the module's top level) is <paramref name="definition"/>, and
    /// return its key (<see cref="ModuleTypeKeys"/>).</summary>
    public string Declare(string? outerKey, TypeDecl declaration, IlTypeDef definition)
    {
        string qualifiedName = _typeKeys.Declare(declaration, outerKey);
        _types.Add(qualifiedName, definition);
        _keyOf.Add(definition, qualifiedName);
        _declarations.Add(qualifiedName, declaration);
        return qualifiedName;
    }

    /// <summary>Record the method <paramref name="definition"/> of <paramref name="type"/> under the identity a <see cref="MethodRef"/> names it by.</summary>
    public void Declare(IlTypeDef type, string name, ImmutableArray<EmitType> parameters, IlMethodDef definition) =>
        _methods.Add((type, name, ParametersKey(parameters)), definition);

    /// <summary>Record the field <paramref name="definition"/> of <paramref name="type"/>.</summary>
    public void Declare(IlTypeDef type, IlFieldDef definition) => _fields.Add((type, definition.Name), definition);

    /// <summary>Read the tree's type names, from here on, as the code inside <paramref name="definition"/> does (<see cref="ModuleTypeKeys"/>). A type that declares no type of its own
    /// names every type as the one it is nested in does.</summary>
    public void Enter(TypeDecl declaration, IlTypeDef definition)
    {
        string? scope = declaration.Nested.IsEmpty ? _typeKeys.Enclosing(_keyOf[definition]) : _keyOf[definition];
        if (scope == _scope) return;
        _scope = scope;
        _keys.Clear();
        _typeNodes.Clear();
        _methodNodes.Clear();
        _ctorNodes.Clear();
        _fieldNodes.Clear();
    }

    /// <summary>The key of the module type <paramref name="name"/> names in the scope in force.</summary>
    private string KeyOf(string name)
    {
        if (!_keys.TryGetValue(name, out string? key)) _keys.Add(name, key = _typeKeys.Resolve(name, _scope));
        return key;
    }

    /// <summary>The declaration of the module type <paramref name="type"/>, or null when it is no type of this module.</summary>
    public TypeDecl? DeclarationOf(EmitType type) => type is ModuleType m && _declarations.TryGetValue(KeyOf(m.QualifiedName), out TypeDecl? d) ? d : null;

    /// <summary>The definition of the module type <paramref name="qualifiedName"/>.</summary>
    public IlTypeDef ModuleTypeOf(string qualifiedName) =>
        _types.TryGetValue(KeyOf(qualifiedName), out IlTypeDef? made) ? made
            : throw new IlModelException($"the tree names the module type {qualifiedName}, which no TypeDecl of the module declares");

    /// <summary>The module type <paramref name="qualifiedName"/>: this module's definition, or the reference to the object type another assembly declares
    /// (<see cref="EmitModule.OoTypes"/>).</summary>
    private IlType ModuleOrForeign(string qualifiedName) =>
        _types.TryGetValue(KeyOf(qualifiedName), out IlTypeDef? made) ? made
            : _ooHomes.TryGetValue(qualifiedName, out TypeRef? home) ? SignatureReader.Type(_imports, _module, Foreign(home).Type.Text)
            : throw new IlModelException($"the tree names the module type {qualifiedName}, which no TypeDecl of the module declares and no assembly of the external repository holds");

    /// <summary>The type another assembly declares at <paramref name="home"/>, with its members by their lookup key.</summary>
    private (ReferencedType Type, Dictionary<string, ReferencedMember> Members) Foreign(TypeRef home)
    {
        if (_foreign.TryGetValue(home, out var known)) return known;
        ReferencedAssemblyCatalog catalog = _catalogs.TryGetValue(home.Assembly, out ReferencedAssemblyCatalog? found) ? found
            : throw new IlModelException($"the object type {home.Namespace}.{home.Name} lives in the assembly {home.Assembly}, which no reference of the compilation is");
        ReferencedType type = catalog.Type(home.Namespace, home.Name)
            ?? throw new IlModelException($"the assembly {home.Assembly} declares no type {home.Namespace}.{home.Name}");
        var members = new Dictionary<string, ReferencedMember>(StringComparer.Ordinal);
        foreach (ReferencedMember member in type.Members) members.TryAdd(Canonical(member.Signature), member);
        known = (type, members);
        _foreign.Add(home, known);
        return known;
    }

    /// <summary>The home of the object type <paramref name="m"/> when another assembly declares it, or null when this module does.</summary>
    private TypeRef? ForeignHome(ModuleType m) => _types.ContainsKey(m.QualifiedName) ? null : _ooHomes.GetValueOrDefault(m.QualifiedName);

    /// <summary>The member <paramref name="key"/> of the module type <paramref name="m"/> when <paramref name="m"/> is an object type another assembly declares, or null when
    /// this module declares it.</summary>
    private ReferencedMember? ForeignMember(ModuleType m, string key, string what)
    {
        if (ForeignHome(m) is not { } home) return null;
        return Foreign(home).Members.TryGetValue(key, out ReferencedMember? member) ? member
            : throw new IlModelException($"the tree names {what} {key}, which {home.Assembly} does not declare");
    }

    /// <summary>Whether the type <paramref name="declaration"/> of this module names the runtime's interface <paramref name="face"/> among its own.</summary>
    public bool Lists(TypeDecl declaration, RuntimeType face)
    {
        if (!_runtimeFaces.TryGetValue(declaration, out HashSet<TypeRef>? faces))
            _runtimeFaces.Add(declaration, faces = [.. declaration.Interfaces.OfType<RuntimeType>().Select(static i => i.Type)]);
        return faces.Contains(face.Type);
    }

    private readonly Dictionary<TypeDecl, HashSet<TypeRef>> _runtimeFaces = new(ReferenceEqualityComparer.Instance);

    // ── types ────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The seam's type for <paramref name="type"/>. A nullability annotation is metadata the seam does not carry.</summary>
    public IlType Type(EmitType type)
    {
        if (!_typeNodes.TryGetValue(type, out IlType? made)) _typeNodes.Add(type, made = TypeOf(type));
        return made;
    }

    private IlType TypeOf(EmitType type) => type switch
    {
        PrimitiveType p => PrimitiveOf(p.Kind),
        RuntimeType r => Runtime(r.Type),
        ModuleType m => ModuleOrForeign(m.QualifiedName),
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

    /// <summary>The CLI built-in type of a tree primitive (ECMA-335 II.23.1.16): one map for every reference to the type and every attribute value of it; null for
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
        if (!_methodNodes.TryGetValue(target, out IlMethod? made)) _methodNodes.Add(target, made = MethodOf(target));
        return made;
    }

    private IlMethod MethodOf(MethodTarget target)
    {
        MethodRef definition = target.Definition;
        IlMethod made = Method(definition.DeclaringType, definition.Name, definition.ParameterTypes, definition.ReturnType, definition.IsStatic, definition.GenericArity);
        return target.TypeArguments.IsDefaultOrEmpty ? made : _module.MethodInstance(made, [.. target.TypeArguments.Select(Type)]);
    }

    /// <summary>The target of a BASE call (C# <c>base.M(…)</c>, ECMA-334 clause 12.8.15): the implementation of <c>M</c> the direct base class of <paramref name="self"/> has,
    /// the nearest declaration or override on its base chain. The tree names the slot by its declaration (<c>CobolObject.__CobolInvoke</c>), and <c>call</c> runs the method it
    /// names as declared (ECMA-335 III.3.19), so naming that declaration would skip every override between it and the caller (the standard class BASE's New and
    /// FactoryObject arms, an intermediate class's dispatch). A module class on the chain that declares the method is its definition; a class another assembly declares
    /// (the external repository's) that declares it is named by that assembly's metadata, as Roslyn names it; past both, the first runtime class on the chain when the
    /// catalogue holds its override of the method (every override of a catalogued member is catalogued, RuntimeOverridesAreCataloguedTests), else the declaration.</summary>
    public IlMethod BaseMethod(ModuleType self, MethodTarget target)
    {
        MethodRef definition = target.Definition;
        if (!target.TypeArguments.IsDefaultOrEmpty || definition.GenericArity > 0)
            throw new IlModelException($"the base call of {definition.Name} names a generic method, which no base call of the tree does");
        EmitType? chain = DeclarationOf(self)?.BaseType;
        while (chain is ModuleType m && DeclarationOf(m) is { } decl)
        {
            if (_methods.TryGetValue((ModuleTypeOf(m.QualifiedName), definition.Name, ParametersKey(definition.ParameterTypes)), out IlMethodDef? declared)) return declared;
            chain = decl.BaseType;
        }
        TypeRef? through = chain switch
        {
            ModuleType m => _ooHomes.TryGetValue(m.QualifiedName, out TypeRef? home) ? home
                : throw new IlModelException($"the base class {m.QualifiedName} of a base call is neither declared by the module nor another assembly's object type"),
            RuntimeType r => r.Type,
            _ => null,
        };
        // the referenced assemblies' classes, each by its metadata, until one declares the method or the chain leaves them
        while (through is not null && _catalogs.ContainsKey(through.Assembly))
        {
            var (type, members) = Foreign(through);
            if (members.TryGetValue(MemberKey(Key(through.Assembly, Qualified(through)), definition.Name, definition.ParameterTypes, definition.ReturnType, isStatic: false,
                    arity: 0), out ReferencedMember? found))
            {
                SignatureReader.MemberShape shape = _imports.Shape(found.Signature);
                return _module.MethodRef(shape.Declaring, shape.Name, shape.Signature ?? throw new IlModelException($"{found.Signature} is a field, not a method"));
            }
            through = type.BaseType is { } b ? HomeOf(b) : null;
        }
        if (through is not null && definition.DeclaringType is RuntimeType && CatalogMembers.Value.TryGetValue(MemberKey(Key(through.Assembly, Qualified(through)),
                definition.Name, definition.ParameterTypes, definition.ReturnType, isStatic: false, arity: 0), out MemberEntry? overriding))
            return _module.MethodRef(Runtime(through), definition.Name, _imports.Signature(overriding));
        return Method(target);
    }

    /// <summary>The seam's constructor for <paramref name="ctor"/>.</summary>
    public IlMethod Constructor(CtorRef ctor)
    {
        if (!_ctorNodes.TryGetValue(ctor, out IlMethod? made)) _ctorNodes.Add(ctor, made = ConstructorOf(ctor));
        return made;
    }

    private IlMethod ConstructorOf(CtorRef ctor) =>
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

    /// <summary>Whether one of the interfaces <paramref name="faces"/>, or an interface one extends, declares the instance method <paramref name="name"/> with these parameter and return
    /// types, abstract or default-implemented: the interface mapping of an implicit implementation (ECMA-334 clause 18.6.5). A runtime interface is read from the catalogue's
    /// slots, an interface of this module from its declaration's methods and getters, and one another assembly declares from that assembly's metadata.
    /// The members of an interface are read once, and a method is asked of the interfaces that declare one of its name and types (<see cref="_declaring"/>), not of every interface.</summary>
    public bool InterfaceDeclares(ImmutableArray<EmitType> faces, string name, ImmutableArray<EmitType> parameters, EmitType returns)
    {
        if (faces != _askedFaces) (_askedFaces, (_asked, _askedRuntime)) = (faces, FacesOf(faces));
        return (_declaring.TryGetValue(SlotKey(name, parameters, returns), out List<string>? declaring) && declaring.Exists(_asked.Contains))
            || _askedRuntime.Exists(face => CatalogMembers.Value.ContainsKey(MemberKey(face, name, parameters, returns, isStatic: false, arity: 0)));
    }

    /// <summary>A method's name, parameter types and return type, which tell it from every other method of its type.</summary>
    private string SlotKey(string name, ImmutableArray<EmitType> parameters, EmitType returns) => name + "(" + ParametersKey(parameters) + ")" + TypeKey(returns);

    /// <summary>The interfaces of this module and of the external repository read so far, by <see cref="IdentityOf"/>, and under the key of each instance method and getter (<see cref="SlotKey"/>)
    /// those that declare one.</summary>
    private readonly HashSet<string> _read = new(StringComparer.Ordinal);
    private readonly Dictionary<string, List<string>> _declaring = new(StringComparer.Ordinal);

    /// <summary>The interfaces of the type asked about last with all that they inherit: every method of a type is asked of them.</summary>
    private ImmutableArray<EmitType> _askedFaces;
    private HashSet<string> _asked = [];
    private List<string> _askedRuntime = [];

    /// <summary><paramref name="faces"/> and the interfaces they inherit, each once: the identity of each (<see cref="IdentityOf"/>), and of those the ones the runtime declares.</summary>
    private (HashSet<string> All, List<string> Runtime) FacesOf(ImmutableArray<EmitType> faces)
    {
        var known = new HashSet<string>(StringComparer.Ordinal);
        var runtime = new List<string>();
        foreach (EmitType face in faces)
        {
            string identity = IdentityOf(face);
            if (!known.Add(identity)) continue;
            if (face is RuntimeType) runtime.Add(identity);
            else Read(identity, DeclarationOf(face), face is ModuleType m ? _ooHomes.GetValueOrDefault(m.QualifiedName) : null);
            foreach (Inherited inherited in InheritedBy(face))
            {
                if (!known.Add(inherited.Identity)) continue;
                if (inherited is { Face: null, Home: null } or { Face: RuntimeType }) runtime.Add(inherited.Identity);
                else Read(inherited.Identity, inherited.Face is { } declared ? DeclarationOf(declared) : null, inherited.Home);
            }
        }
        return (known, runtime);
    }

    /// <summary>Reads the methods and getters of the interface <paramref name="identity"/>, which this module declares as <paramref name="declaration"/> or another assembly at
    /// <paramref name="home"/>.</summary>
    private void Read(string identity, TypeDecl? declaration, TypeRef? home)
    {
        if (!_read.Add(identity)) return;
        if (declaration is not null)
        {
            foreach (MethodDecl method in declaration.Methods)
                if (!method.IsStatic) Add(SlotKey(method.Name, [.. method.Parameters.Select(static p => p.SignatureType)], method.Return));
            foreach (PropertyDecl property in declaration.Properties)
                if (!property.IsStatic) Add(SlotKey(property.GetterName, [], property.Type));
        }
        else if (home is not null)
        {
            string prefix = "instance " + Key(home.Assembly, Qualified(home)) + "::";
            foreach (string member in Foreign(home).Members.Keys)
                if (member.StartsWith(prefix, StringComparison.Ordinal)) Add(member[prefix.Length..]);
        }

        void Add(string slot)
        {
            if (!_declaring.TryGetValue(slot, out List<string>? declaring)) _declaring.Add(slot, declaring = []);
            declaring.Add(identity);
        }
    }

    /// <summary>The home of a type a referenced assembly names.</summary>
    private static TypeRef HomeOf(ReferencedTypeName type) => new(type.Assembly, type.Namespace, type.Name, 0);

    /// <summary>Whether the method <paramref name="target"/> names is a virtual slot an override may replace: virtual and not final (ECMA-335 II.10.3), a module
    /// method by its definition, a method of an object type another assembly declares by that assembly's metadata.</summary>
    public bool IsOverridable(MethodTarget target)
    {
        MethodRef method = target.Definition;
        if (method.DeclaringType is ModuleType m && ForeignHome(m) is not null
            && ForeignMember(m, MemberKey(m, method.Name, method.ParameterTypes, method.ReturnType, method.IsStatic, method.GenericArity), "the method") is { } foreign)
            return foreign.IsOverridable;
        return Method(target) is IlMethodDef { Flags: var flags } && (flags & (MethodAttributes.Virtual | MethodAttributes.Final)) == MethodAttributes.Virtual;
    }

    /// <summary>The seam's types of the interfaces that <paramref name="declared"/> inherit, at any distance, and do not themselves include, each once: a type lists every interface it
    /// has, not only those its declaration names (ECMA-335 II.12.2, as C# lists them). An object is then of an inherited interface whatever becomes of the
    /// interface that inherits it, which another module may declare (§2023:9.3.10).</summary>
    public IReadOnlyList<IlType> InheritedInterfaces(ImmutableArray<EmitType> declared)
    {
        var known = new HashSet<string>(declared.Select(IdentityOf), StringComparer.Ordinal);
        var inherited = new List<IlType>();
        foreach (EmitType face in declared)
            foreach (Inherited next in InheritedBy(face))
                if (known.Add(next.Identity)) inherited.Add(next.Type());
        return inherited;
    }

    /// <summary>An inherited interface: what tells it from every other (<see cref="IdentityOf"/>), its type in the seam, the tree's type of it where an interface of this module names it, and its home
    /// where an interface of another assembly inherits it from the external repository.</summary>
    private readonly record struct Inherited(string Identity, Func<IlType> Type, EmitType? Face, TypeRef? Home);

    private readonly Dictionary<string, List<Inherited>> _inheritedBy = new(StringComparer.Ordinal);

    /// <summary>The interfaces <paramref name="face"/> inherits, at any distance, each once, one it names before those that one inherits; a runtime interface is the first of its own.
    /// Found once for each interface: an interface names all that it inherits, and every class of a hierarchy has those of the classes above it.</summary>
    private List<Inherited> InheritedBy(EmitType face)
    {
        string identity = IdentityOf(face);
        if (_inheritedBy.TryGetValue(identity, out var found)) return found;
        var known = new HashSet<string>(StringComparer.Ordinal);
        var inherited = new List<Inherited>();
        void Add(Inherited next)
        {
            if (known.Add(next.Identity)) inherited.Add(next);
        }
        void Foreigns(TypeRef home)
        {
            foreach (TypeRef next in Foreign(home).Type.Interfaces.Select(HomeOf))
                if (!_catalogs.ContainsKey(next.Assembly)) Runtime(Key(next.Assembly, Qualified(next)));
                else if (!known.Contains(Foreign(next).Type.Text))
                {
                    Add(new(Foreign(next).Type.Text, () => SignatureReader.Type(_imports, _module, Foreign(next).Type.Text), null, next));
                    Foreigns(next);
                }
        }
        void Runtime(string key)
        {
            foreach (string next in InterfaceClosure(key)) Add(new(next, Catalogued(next), null, null));
        }
        Func<IlType> Catalogued(string key) => () => SignatureReader.Type(_imports, _module, CatalogTypes.Value[key]);
        if (DeclarationOf(face) is { } declaration)
            foreach (EmitType next in declaration.Interfaces)
            {
                string named = IdentityOf(next);
                if (known.Contains(named)) continue;   // inherited by one before it, and so is all that it inherits
                Add(new(named, next is RuntimeType ? Catalogued(named) : () => Type(next), next, next is ModuleType another ? _ooHomes.GetValueOrDefault(another.QualifiedName) : null));
                foreach (Inherited further in InheritedBy(next)) Add(further);
            }
        else if (face is ModuleType m && _ooHomes.TryGetValue(m.QualifiedName, out TypeRef? home)) Foreigns(home);
        else Runtime(TypeKey(face));
        _inheritedBy.Add(identity, inherited);
        return inherited;
    }

    /// <summary>The key of <paramref name="face"/> followed by the keys of every interface it inherits, from the catalogue's <c>InterfaceBases</c>.</summary>
    private static IEnumerable<string> InterfaceClosure(string face) =>
        CatalogInterfaceBases.Value.TryGetValue(face, out string[]? inherited) ? inherited.Prepend(face) : [face];

    /// <summary>What tells an interface from every other: the text of another assembly's, and the key of one this module or the runtime declares.</summary>
    private string IdentityOf(EmitType face) =>
        face is ModuleType m && DeclarationOf(m) is null && _ooHomes.TryGetValue(m.QualifiedName, out TypeRef? home) ? Foreign(home).Type.Text : TypeKey(face);

    private static readonly Lazy<Dictionary<string, string[]>> CatalogInterfaceBases = new(() =>
        RuntimeMembers.InterfaceBases.GroupBy(p => p.Interface.Signature, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => g.Select(p => p.Base.Signature).ToArray(), StringComparer.Ordinal));

    private IlMethod Method(EmitType declaringType, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        (EmitType definition, ImmutableArray<EmitType> arguments) = declaringType is GenericInstance g ? (g.Definition, g.Args) : (declaringType, []);
        if (definition is ModuleType m)
        {
            if (ForeignHome(m) is not null && ForeignMember(m, MemberKey(m, name, parameters, returns, isStatic, arity), "the method") is { } foreign)
            {
                if (!arguments.IsDefaultOrEmpty) throw new IlModelException($"the object type {m.QualifiedName} of another assembly is applied to type arguments");
                SignatureReader.MemberShape shape = _imports.Shape(foreign.Signature);
                return _module.MethodRef(shape.Declaring, shape.Name, shape.Signature ?? throw new IlModelException($"{foreign.Signature} is a field, not a method"));
            }
            IlTypeDef type = ModuleTypeOf(m.QualifiedName);
            return _methods.TryGetValue((type, name, ParametersKey(parameters)), out IlMethodDef? def) ? def
                : throw new IlModelException($"the tree calls {m.QualifiedName}.{name}({ParametersKey(parameters)}), which the module does not declare");
        }
        MemberEntry entry = Entry(definition, name, parameters, returns, isStatic, arity);
        return _imports.Method(entry, arguments.IsDefaultOrEmpty ? default : [.. arguments.Select(Type)]);
    }

    private MemberEntry Entry(EmitType definition, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        string key = MemberKey(definition, name, parameters, returns, isStatic, arity);
        return CatalogMembers.Value.TryGetValue(key, out MemberEntry? found) ? found
            : throw new IlModelException($"the catalogue (RuntimeMembers) holds no member {key}: the tree names a member no generated code may call");
    }

    /// <summary>The seam's field for <paramref name="field"/>.</summary>
    public IlField Field(FieldRef field)
    {
        if (!_fieldNodes.TryGetValue(field, out IlField? made)) _fieldNodes.Add(field, made = FieldOf(field));
        return made;
    }

    private IlField FieldOf(FieldRef field)
    {
        (EmitType definition, ImmutableArray<EmitType> arguments) = field.DeclaringType is GenericInstance g ? (g.Definition, g.Args) : (field.DeclaringType, []);
        if (definition is ModuleType own && ForeignHome(own) is null)
            return _fields.TryGetValue((ModuleTypeOf(own.QualifiedName), field.Name), out IlFieldDef? def) ? def
                : throw new IlModelException($"the tree names the field {own.QualifiedName}.{field.Name}, which the module does not declare");
        string key = "field " + (field.IsStatic ? "static " : "instance ") + TypeKey(definition) + "::" + field.Name + ":" + TypeKey(field.Type);
        if (definition is ModuleType m)
        {
            ReferencedMember foreign = ForeignMember(m, key, "the field")!;
            SignatureReader.MemberShape shape = _imports.Shape(foreign.Signature);
            return _module.FieldRef(shape.Declaring, shape.Name, shape.FieldType ?? throw new IlModelException($"{foreign.Signature} is a method, not a field"));
        }
        MemberEntry entry = CatalogMembers.Value.TryGetValue(key, out MemberEntry? found) ? found
            : throw new IlModelException($"the catalogue (RuntimeMembers) holds no field {key}");
        return _imports.Field(entry, arguments.IsDefaultOrEmpty ? default : [.. arguments.Select(Type)]);
    }

    private string MemberKey(EmitType declaring, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity) =>
        // a member of a primitive type (string.Concat, int.ToString) is declared by the base library's class, whose name the signature grammar's short form (string, i4) is not
        MemberKey(declaring is PrimitiveType p ? "[System.Runtime]System." + p.Kind : TypeKey(declaring), name, parameters, returns, isStatic, arity);

    private string MemberKey(string declaring, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic, int arity)
    {
        var text = new StringBuilder(isStatic ? "static " : "instance ");
        text.Append(declaring).Append("::").Append(name);
        if (arity > 0) text.Append('`').Append(arity);
        text.Append('(').Append(ParametersKey(parameters)).Append(')').Append(TypeKey(returns));
        return text.ToString();
    }

    private string ParametersKey(ImmutableArray<EmitType> parameters) => string.Join(",", parameters.Select(TypeKey));

    /// <summary>The catalogue's canonical text of <paramref name="type"/> without value-type marks and custom modifiers (CatalogSignature's grammar): an object type another
    /// assembly declares by its home, any other module type by a text no catalogue states.</summary>
    private string TypeKey(EmitType type) => type switch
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
        ModuleType m when !_types.ContainsKey(m.QualifiedName) && _ooHomes.TryGetValue(m.QualifiedName, out TypeRef? home) => Key(home.Assembly, Qualified(home)),
        ModuleType m => "this:" + m.QualifiedName,
        _ => throw new IlModelException($"no catalogue text for a {type.GetType().Name}"),
    };

    /// <summary>Every catalogue member by its canonical text without value-type marks and custom modifiers. Two entries that differ only by a modifier would collide; none
    /// exists (C# cannot overload on one), and the first is kept.</summary>
    private static readonly Lazy<Dictionary<string, MemberEntry>> CatalogMembers = new(() =>
    {
        var members = new Dictionary<string, MemberEntry>(StringComparer.Ordinal);
        foreach (MemberEntry member in RuntimeMembers.AllMembers)
            members.TryAdd(Canonical(member.Signature), member);
        return members;
    });

    /// <summary>A member's lookup key: its canonical text without custom modifiers and value-type marks.</summary>
    private static string Canonical(string signature) => Modifier().Replace(signature, "").Replace("~", "", StringComparison.Ordinal);

    [GeneratedRegex(@" mod(req|opt)\([^)]*\)")]
    private static partial Regex Modifier();
}
