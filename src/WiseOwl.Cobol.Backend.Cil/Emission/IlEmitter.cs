// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.Cil.Emission;

/// <summary>
/// The IL printer: the emit tree the C# printer prints,
/// printed instead as the writer-neutral <see cref="IlModule"/> both CIL writers (Cecil, SRM) write. It reads only the tree: every code-generation decision is the lowering's, made
/// once, so the two back ends agree by construction. It has no refusal logic: <see cref="Admission.Decide"/> decides, before it runs, whether the module is one it prints, and a node
/// no admitted family builds is a defect that throws (the back end reports it as <c>CIL0003</c>).
/// <para>It prints in three passes, so a body may name a type or member declared after it: the types (nested ones inside their declarers) and then their base types, so a class
/// may derive from one declared after it (a class and the copies it carries, §2002:9.3.9 NOTE), then every member's definition in the order
/// the declaration holds them (<see cref="TypeDecl.Members"/>) and, once all are defined, the MethodImpl rows that name a member another type declares (an explicit
/// implementation, a covariant override, whose overridden method may be a superclass's declared later), then the bodies. What C# synthesizes it synthesizes the same way: a sealed class that declares no constructor gets a
/// public parameterless one; instance field initializers run at the start of every instance constructor, before <c>object</c>'s; static field initializers make the static
/// constructor; an interface member a public method matches by name and signature is implemented by it (a virtual final new-slot method, ECMA-335 II.12.2); an auto-property is
/// its <c>&lt;Name&gt;k__BackingField</c> and its two accessors; a record struct's constructor zeroes the instance and calls no base, and its equality, hash and printing members
/// are synthesized (<see cref="IlRecordStructMembers"/>); the assembly carries <c>RuntimeCompatibility(WrapNonExceptionThrows = true)</c> and Roslyn's <c>Debuggable</c> for the optimized build, and the PDB the import scope of the
/// module's usings; and the entry point is the module's one
/// static <c>Main</c>.</para>
/// <para>What the seam does not state, the IL emitter cannot write, and each is a named deviation from the Roslyn image: a constant
/// (<see cref="ConstDecl"/>) is no literal field, since a body uses the <see cref="Constant"/> itself; a parameter's default value is no Constant row. A property is its getter and the
/// Property row that names it, as C# writes it. Parameter and return-value attributes are written on their Param rows.</para>
/// </summary>
internal static class IlEmitter
{
    /// <summary>Print <paramref name="tree"/>, an admitted module, as the IL of the assembly <paramref name="options"/> names.</summary>
    public static IlModule Emit(EmitModule tree, BackendOptions options)
    {
        ArgumentNullException.ThrowIfNull(tree);
        ArgumentNullException.ThrowIfNull(options);
        foreach (EmitUnit unit in tree.Units)
            if (unit.Body is not Block { Statements.IsEmpty: true })
                throw new IlModelException($"the unit {unit.Name} holds code outside every declaration, which has no place in IL");

        MethodDecl? main = EntryPoint(tree.Declaration);
        var module = new IlModule(options.AssemblyName, main is null ? IlModuleKind.Library : IlModuleKind.ConsoleApplication);
        // the external repository's assemblies, read for the object types the tree names of them (EmitModule.OoTypes), as Roslyn reads them
        var catalogs = new Dictionary<string, (string Path, ReferencedAssemblyCatalog Catalog)>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: an assembly's simple name
        foreach (string path in options.RepositoryReferences ?? [])
        {
            ReferencedAssemblyCatalog catalog = ReferencedAssemblyCatalog.Read(path);
            if (!catalogs.TryAdd(catalog.AssemblyName, (path, catalog)) && !string.Equals(Path.GetFullPath(catalogs[catalog.AssemblyName].Path), Path.GetFullPath(path), StringComparison.OrdinalIgnoreCase))
                throw new IlModelException($"the external repository's assemblies {catalogs[catalog.AssemblyName].Path} and {path} have one simple name, {catalog.AssemblyName}");
        }
        var imports = new ReferenceImporter(module, catalogs.ToDictionary(c => c.Key, c => c.Value.Path, StringComparer.OrdinalIgnoreCase));
        // what the classes and interfaces the module's types extend and implement state, so Finish refuses a type the runtime would not load
        module.ReferencedTypes = new ReferencedTypeShapes(imports.AssemblyPaths);
        var refs = new IlReferences(module, imports, CsNames.ModuleNamespaceOf(options.AssemblyName).ClrName, tree.OoTypes,
            catalogs.ToDictionary(c => c.Key, c => c.Value.Catalog, StringComparer.OrdinalIgnoreCase));
        // every sequence point names its file; the name is resolved once per file, not once per point
        var documents = new Dictionary<string, IlDocument>(StringComparer.Ordinal);
        IlDocument Document(string file)
        {
            if (!documents.TryGetValue(file, out IlDocument? document))
                documents.Add(file, document = module.Document(SourceDocuments.NameOf(file, options.DocumentRoot)));
            return document;
        }
        var printer = new Printer(refs, Document);

        // What the C# compiler adds to every assembly it builds and the IL emitter adds the same way: non-exception throws are wrapped (ECMA-335 I.10.5).
        module.AddAssemblyAttribute(new IlAttribute(imports.Method(RuntimeMembers.RuntimeCompatibilityAttribute.New), [],
            [new IlAttributeNamedArgument(false, nameof(System.Runtime.CompilerServices.RuntimeCompatibilityAttribute.WrapNonExceptionThrows),
                new IlAttributePrimitive(IlPrimitive.Boolean, true))]));
        module.AddAssemblyAttribute(Debuggable(imports));
        // The version is the assembly's own datum, which the C# compiler too reads from the attribute and writes in its place.
        module.AssemblyVersion = AssemblyAttributeOption.VersionIn(options.Attributes ?? []);
        foreach (AttributeUse attribute in tree.Declaration.AssemblyAttributes)
            if (attribute.Ctor != RuntimeRefs.AssemblyVersionAttribute.New) module.AddAssemblyAttribute(printer.Attribute(attribute));
        module.StrongName = options.StrongName;
        foreach (AssemblyResource resource in options.Resources ?? []) module.AddResource(resource);

        var types = new List<(TypeDecl Decl, IlTypeDef Def)>();
        foreach (TypeDecl type in tree.Declaration.Types) printer.DefineType(type, null, "", types);
        foreach ((TypeDecl decl, IlTypeDef def) in types) printer.DefineBase(decl, def);
        foreach ((TypeDecl decl, IlTypeDef def) in types) printer.DefineMembers(decl, def);
        printer.BindOverrides();
        foreach (TypeDecl type in tree.Declaration.Types) printer.AnnotateNullability(type);
        foreach ((TypeDecl decl, IlTypeDef def) in types) printer.PrintBodies(decl, def);
        if (main is not null) module.EntryPoint = printer.MethodOf(main);
        module.ImportScope = ImportScopes(tree.Declaration, refs);
        return module;
    }

    /// <summary>
    /// The assembly's <c>DebuggableAttribute</c>, as the C# compiler writes it for the configuration the C# back end compiles under
    /// (<c>RoslynBackend.Compile</c>: <c>OptimizationLevel.Release</c>, the only one the CLI selects): <c>DebuggingModes.IgnoreSymbolStoreSequencePoints</c>, so the JIT
    /// optimizes and takes its sequence points from the IL rather than from a symbol store, and a debugger attached to either image sees the same code. A Debug
    /// configuration would add <c>Default | DisableOptimizations | EnableEditAndContinue</c>; the CLI has none.
    /// </summary>
    private static IlAttribute Debuggable(ReferenceImporter imports)
    {
        IlMethod constructor = imports.Method(RuntimeMembers.DebuggableAttribute.New);
        var modes = constructor.Signature.Parameters[0] as IlNamedType
            ?? throw new IlModelException("DebuggableAttribute's constructor takes no DebuggingModes");
        return new IlAttribute(constructor,
            [new IlAttributeEnum(modes, IlPrimitive.Int32, (long)System.Diagnostics.DebuggableAttribute.DebuggingModes.IgnoreSymbolStoreSequencePoints)], []);
    }

    /// <summary>
    /// The import scopes a debugger resolves a simple name against (Portable PDB v1.0, ImportScope table), in the shape the C# compiler writes for the file the
    /// C# printer prints (<c>CSharpPrinter.Header</c>: a file-scoped <c>namespace</c>, then the module's <c>using</c> directives inside it): the root, which holds the
    /// module's own imports (C# has none); the compilation unit's, which holds none (the printer writes every <c>using</c> inside the namespace); then one scope per segment of
    /// the namespace the module's types are declared in, the innermost holding <see cref="ModuleDecl.Imports"/>: a namespace import for each unaliased one, in order, then an
    /// alias of the one type it names for each aliased one (an expansion of another assembly, which <see cref="EmitModule.OoTypes"/> holds by its
    /// alias), in order, as the C# compiler writes a scope's using directives before its using aliases.
    /// </summary>
    private static IlImportScope ImportScopes(ModuleDecl module, IlReferences refs)
    {
        var root = new IlImportScope(null, []);
        var scope = new IlImportScope(root, []);
        string[] segments = refs.Namespace.Split('.');
        ImmutableArray<IlImport> imports = [.. module.Imports.Where(i => i.Alias is null).Concat(module.Imports.Where(i => i.Alias is not null)).Select(Import)];
        for (int i = 0; i < segments.Length; i++)
            scope = new IlImportScope(scope, i < segments.Length - 1 ? [] : imports);
        return scope;

        IlImport Import(ImportDecl import) => import.Alias is { } alias
            ? new IlTypeAliasImport(alias, refs.Type(new ModuleType(alias)) as IlNamedType
                ?? throw new IlModelException($"the import alias {alias} names no named type"))
            : new IlNamespaceImport(import.Namespace);
    }

    /// <summary>The entry point by C#'s rule: the one static method named <c>Main</c> of a type, returning <c>void</c> or <c>int</c>, with no parameter or one <c>string[]</c>.</summary>
    private static MethodDecl? EntryPoint(ModuleDecl module)
    {
        MethodDecl[] found = [.. AllTypes(module.Types).SelectMany(t => t.Methods).Where(m => m.IsStatic && m.Name == "Main"
            && (EmitTypeText.Is(m.Return, Primitive.Void) || EmitTypeText.Is(m.Return, Primitive.Int32))
            && (m.Parameters.IsEmpty || m.Parameters is [{ Type: ArrayType { Element: PrimitiveType { Kind: Primitive.String } } }]))];
        return found.Length switch
        {
            0 => null,
            1 => found[0],
            _ => throw new IlModelException($"the module declares {found.Length} entry points (static Main)"),
        };

        static IEnumerable<TypeDecl> AllTypes(IEnumerable<TypeDecl> types) => types.SelectMany(t => AllTypes(t.Nested).Prepend(t));
    }

    /// <summary>The printer's state across the passes.</summary>
    private sealed class Printer(IlReferences refs, Func<string, IlDocument> document)
    {
        private readonly Dictionary<MethodDecl, IlMethodDef> _methods = new(ReferenceEqualityComparer.Instance);
        private readonly Dictionary<PropertyDecl, IlMethodDef> _getters = new(ReferenceEqualityComparer.Instance);
        private readonly Dictionary<ConstructorDecl, IlMethodDef> _constructors = new(ReferenceEqualityComparer.Instance);
        private readonly Dictionary<IlTypeDef, IlMethodDef> _defaultConstructors = [];
        private readonly Dictionary<IlTypeDef, IlMethodDef> _staticConstructors = [];
        private readonly Dictionary<FieldDecl, IlFieldDef> _fields = new(ReferenceEqualityComparer.Instance);
        private readonly List<(IlTypeDef Def, IlMethodDef Body, MethodRef Declaration)> _overrides = [];

        private readonly IlNullability _nullability = new(refs);
        private readonly Dictionary<TypeDecl, IlTypeDef> _types = new(ReferenceEqualityComparer.Instance);

        public IlMethodDef MethodOf(MethodDecl method) => _methods[method];

        /// <summary>Give the top-level type <paramref name="type"/> and all it holds the nullable metadata the C# compiler gives them (<see cref="IlNullability"/>).</summary>
        public void AnnotateNullability(TypeDecl type) => _nullability.Annotate(_types[type]);

        // ── pass 1: the types ────────────────────────────────────────────────────────────────────────────────────────

        public void DefineType(TypeDecl type, IlTypeDef? outer, string outerName, List<(TypeDecl, IlTypeDef)> made)
        {
            TypeAttributes kind = type.Kind switch
            {
                TypeDeclKind.SealedClass => TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit,
                TypeDeclKind.StaticClass => TypeAttributes.Abstract | TypeAttributes.Sealed | TypeAttributes.BeforeFieldInit,
                // a record struct is a value type of sequential layout (ECMA-335 II.10.1.2), the layout C# gives a struct; the members C# synthesizes for a record
                // (equality, ToString, the copy constructor) are no COBOL behavior, and no body names one
                TypeDeclKind.RecordStruct => TypeAttributes.Sealed | TypeAttributes.SequentialLayout | TypeAttributes.BeforeFieldInit,
                // an interface is abstract, extends nothing but the interfaces it lists, and holds the statics and nested types C# 8 gives it (ECMA-335 II.10.1.4)
                TypeDeclKind.Class => TypeAttributes.BeforeFieldInit,
                TypeDeclKind.Interface => TypeAttributes.Interface | TypeAttributes.Abstract | TypeAttributes.BeforeFieldInit,
                _ => throw new IlModelException($"the IL emitter emits no {type.Kind} yet: the family package that first admits one adds it"),
            };
            TypeAttributes visibility = (outer, type.Visibility) switch
            {
                (null, Visibility.Public) => TypeAttributes.Public,
                (null, _) => TypeAttributes.NotPublic,
                (_, Visibility.Public) => TypeAttributes.NestedPublic,
                (_, Visibility.Internal) => TypeAttributes.NestedAssembly,
                (_, Visibility.Protected) => TypeAttributes.NestedFamily,
                _ => TypeAttributes.NestedPrivate,
            };
            // a type that declares a type initializer runs it at its first use, never earlier: it is not beforefieldinit (ECMA-335 II.10.5.3.2; ECMA-334 clause 15.12)
            if (!type.StaticConstructors.IsEmpty) kind &= ~TypeAttributes.BeforeFieldInit;
            bool isValueType = type.Kind == TypeDeclKind.RecordStruct;
            IlTypeDef def = outer is null
                ? refs.Module.DefineType(refs.Namespace, type.Name, kind | visibility, null, isValueType)
                : outer.DefineNestedType(type.Name, kind | visibility, null, isValueType);
            string qualified = ModuleTypeKeys.Of(type, outerName.Length == 0 ? null : outerName);
            refs.Declare(qualified, type, def);
            made.Add((type, def));
            _types.Add(type, def);
            foreach (TypeDecl nested in type.Nested) DefineType(nested, def, qualified, made);
        }

        /// <summary>The base type of <paramref name="def"/>, once every type of the module is defined: the one the declaration states, else <c>object</c> (<c>System.ValueType</c>
        /// for a record struct); none for an interface.</summary>
        public void DefineBase(TypeDecl type, IlTypeDef def)
        {
            if (type.Kind == TypeDeclKind.Interface) return;
            def.BaseType = type.BaseType is { } stated ? refs.Type(stated)
                : refs.Imports.Type(def.IsValueType ? RuntimeMembers.Types.ValueType : RuntimeMembers.Types.Object);
        }

        // ── pass 2: the members' definitions ─────────────────────────────────────────────────────────────────────────

        /// <summary>Pass 2b: each MethodImpl row (ECMA-335 II.22.27) an explicit implementation or a covariant override states, once every member is defined: the
        /// declaration it names may be a member of a type the module declares after the implementing one (a subclass written before its superclass, §2023:11.3, or an
        /// interface after the class that implements it), whose definition pass 2 has not yet made when the implementing member is defined.</summary>
        public void BindOverrides()
        {
            foreach ((IlTypeDef def, IlMethodDef body, MethodRef declaration) in _overrides) def.AddOverride(body, refs.Method(declaration));
            _overrides.Clear();
        }

        public void DefineMembers(TypeDecl type, IlTypeDef def)
        {
            refs.Enter(type, def);
            foreach (EmitType face in type.Interfaces) def.AddInterface(refs.Type(face));
            // and every interface those inherit, as C# lists it (ECMA-335 II.12.2), once
            foreach (IlType inherited in refs.InheritedInterfaces(type.Interfaces)) def.AddInterface(inherited);
            foreach (AttributeUse attribute in type.Attributes) def.AddAttribute(Attribute(attribute));
            _nullability.Type(type, def);
            foreach (EmitMember member in type.Members)
                switch (member)
                {
                    case FieldDecl f:
                        IlFieldDef field = def.DefineField(f.Name, Access(f.Visibility) | (f.IsStatic ? FieldAttributes.Static : 0) | (f.IsReadOnly ? FieldAttributes.InitOnly : 0),
                            refs.Type(f.Type));
                        foreach (AttributeUse attribute in f.Attributes) field.AddAttribute(Attribute(attribute));
                        refs.Declare(def, field);
                        _nullability.Field(field, f.Type, f.Nullability);
                        _fields.Add(f, field);
                        break;
                    case ConstDecl constant:
                        _nullability.Constant(def, constant);
                        break;   // no storage: a body uses the Constant itself (the class remarks)
                    case MethodDecl m:
                        _methods.Add(m, DefineMethod(type, def, m));
                        break;
                    case PropertyDecl p:
                        _getters.Add(p, DefineGetter(type, def, p));
                        break;
                    case ConstructorDecl c:
                        if (type.Kind == TypeDeclKind.StaticClass) throw new IlModelException($"the static class {type.Name} declares an instance constructor");
                        if ((type.BaseType is null) != (c.Base is null))
                            throw new IlModelException($"{type.Name}'s constructor states {(c.Base is null ? "no" : "a")} base call and the class {(type.BaseType is null ? "no" : "a")} base type (rule D23)");
                        IlMethodDef ctor = def.DefineMethod(ConstructorDecl.MetadataName, MethodAccess(c.Visibility) | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName,
                            new IlMethodSignature(true, Void, [.. c.Parameters.Select(p => refs.Type(p.SignatureType))]), [.. c.Parameters.Select(p => p.Name)]);
                        ParameterAttributes(ctor, c.Parameters);
                        refs.Declare(def, ConstructorDecl.MetadataName, [.. c.Parameters.Select(p => p.SignatureType)], ctor);
                        _constructors.Add(c, ctor);
                        break;
                    case TypeDecl:
                        break;   // pass 1 defined it
                    case StaticConstructorDecl:
                        break;   // the type initializer, defined below with the static field initializers it runs after
                    case AutoPropertyDecl a:
                        DefineAutoProperty(type, def, a);
                        break;
                    default:
                        throw new IlModelException($"the IL emitter emits no {member.GetType().Name}");
                }
            if (type.Kind == TypeDeclKind.RecordStruct)
            {
                IlRecordStructMembers.Define(refs, type, def);
                _nullability.SynthesizedInterface(def, def.Interfaces.Count - 1);
            }
            // What C# gives a class that declares no constructor (ECMA-334 clause 15.11.5) and a type whose static fields have initializers (clause 15.12).
            if (type.Kind is TypeDeclKind.SealedClass or TypeDeclKind.Class && type.Constructors.IsEmpty)
            {
                IlMethodDef ctor = def.DefineMethod(ConstructorDecl.MetadataName,
                    MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName, new IlMethodSignature(true, Void, []), []);
                refs.Declare(def, ConstructorDecl.MetadataName, [], ctor);
                _defaultConstructors.Add(def, ctor);
            }
            if (type.Fields.Any(f => f.IsStatic && f.Initializer is not null) || !type.StaticConstructors.IsEmpty)
                _staticConstructors.Add(def, def.DefineMethod(".cctor",
                    MethodAttributes.Private | MethodAttributes.Static | MethodAttributes.HideBySig | MethodAttributes.SpecialName | MethodAttributes.RTSpecialName,
                    new IlMethodSignature(false, Void, []), []));
        }

        private IlMethodDef DefineMethod(TypeDecl type, IlTypeDef def, MethodDecl m)
        {
            var signature = new IlMethodSignature(!m.IsStatic, refs.Type(m.Return), [.. m.Parameters.Select(p => refs.Type(p.SignatureType))]);
            ImmutableArray<EmitType> parameters = [.. m.Parameters.Select(p => p.SignatureType)];
            IlMethodDef made;
            if (m.Slot == MethodSlot.Abstract)
            {
                // an interface's slot: public and virtual in a slot of its own, and abstract when it states no answer of its own (ECMA-335 II.15.4.2.2, II.12.2); the checker holds it to an interface
                made = def.DefineMethod(m.Name, MethodAttributes.Public | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | (m.HasBody ? 0 : MethodAttributes.Abstract),
                    signature, [.. m.Parameters.Select(p => p.Name)]);
                refs.Declare(def, m.Name, parameters, made);
            }
            else if (m.ExplicitInterface is { } face)
            {
                made = def.DefineMethod(InterfaceName(face) + "." + m.Name, ExplicitFlags, signature, [.. m.Parameters.Select(p => p.Name)]);
                _overrides.Add((def, made, new MethodRef(face, m.Name, parameters, m.Return, false, 0)));
            }
            else
            {
                MethodAttributes flags = MethodAccess(m.Visibility) | MethodAttributes.HideBySig | (m.IsStatic ? MethodAttributes.Static : 0) | SlotFlags(m.Slot, m.Overridden, m.Return);
                if (!m.IsStatic && m.Slot == MethodSlot.Direct && Implements(type, m.Name, parameters, m.Return))
                    flags |= MethodAttributes.Virtual | MethodAttributes.Final | MethodAttributes.NewSlot;
                made = def.DefineMethod(m.Name, flags, signature, [.. m.Parameters.Select(p => p.Name)]);
                refs.Declare(def, m.Name, parameters, made);
                CovariantOverride(def, made, m.Overridden, m.Return);
            }
            // a struct's readonly member (C#'s readonly modifier, ECMA-334 clause 16.4.12) carries IsReadOnlyAttribute, as Roslyn marks it
            if (m.IsReadOnly) made.AddAttribute(new IlAttribute(refs.Imports.Method(RuntimeMembers.IsReadOnlyAttribute.New), [], []));
            foreach (AttributeUse attribute in m.Attributes) made.AddAttribute(Attribute(attribute));
            foreach (AttributeUse attribute in m.ReturnAttributes) made.AddReturnAttribute(Attribute(attribute));
            ParameterAttributes(made, m.Parameters);
            _nullability.Return(made, m.Return, m.ReturnNullability);
            return made;
        }

        /// <summary>An auto-property as Roslyn lowers one (ECMA-334 clause 15.7.4; ECMA-335 II.22.34, II.22.28): the private backing field <c>&lt;Name&gt;k__BackingField</c>
        /// marked <c>CompilerGenerated</c>, the getter <c>get_Name</c> that loads it and the setter <c>set_Name(T value)</c> that stores it, each <c>CompilerGenerated</c> (and the
        /// getter of a struct's instance property <c>IsReadOnly</c>, as C# makes an auto getter of a struct readonly), and the Property row naming both. No body names the field
        /// (the node's rule): a body reaches the property through its accessors, which <see cref="IlReferences.Declare(IlTypeDef, string, ImmutableArray{EmitType}, IlMethodDef)"/>
        /// makes callable by their <see cref="MethodRef"/>s.</summary>
        private void DefineAutoProperty(TypeDecl type, IlTypeDef def, AutoPropertyDecl a)
        {
            IlType valueType = refs.Type(a.Type);
            IlAttribute compilerGenerated = new(refs.Imports.Method(RuntimeMembers.CompilerGeneratedAttribute.New), [], []);
            IlFieldDef backing = def.DefineField($"<{a.Name}>k__BackingField", FieldAttributes.Private | (a.IsStatic ? FieldAttributes.Static : 0), valueType);
            backing.AddAttribute(compilerGenerated);
            MethodAttributes flags = MethodAccess(a.Visibility) | MethodAttributes.HideBySig | MethodAttributes.SpecialName | (a.IsStatic ? MethodAttributes.Static : 0);

            var getterSignature = new IlMethodSignature(!a.IsStatic, valueType, []);
            IlMethodDef getter = def.DefineMethod(a.GetterName, flags, getterSignature, []);
            if (!a.IsStatic && type.Kind == TypeDeclKind.RecordStruct) getter.AddAttribute(new IlAttribute(refs.Imports.Method(RuntimeMembers.IsReadOnlyAttribute.New), [], []));
            getter.AddAttribute(compilerGenerated);
            var get = new IlBodyBuilder();
            if (a.IsStatic) get.Emit(IlOp.Ldsfld, backing);
            else { get.EmitArgument(IlOp.Ldarg, 0); get.Emit(IlOp.Ldfld, backing); }
            get.Emit(IlOp.Ret);
            getter.Body = get.Build(getterSignature);
            refs.Declare(def, a.GetterName, [], getter);

            var setterSignature = new IlMethodSignature(!a.IsStatic, Void, [valueType]);
            IlMethodDef setter = def.DefineMethod(a.SetterName, flags, setterSignature, ["value"]);
            setter.AddAttribute(compilerGenerated);
            var set = new IlBodyBuilder();
            if (a.IsStatic) { set.EmitArgument(IlOp.Ldarg, 0); set.Emit(IlOp.Stsfld, backing); }
            else { set.EmitArgument(IlOp.Ldarg, 0); set.EmitArgument(IlOp.Ldarg, 1); set.Emit(IlOp.Stfld, backing); }
            set.Emit(IlOp.Ret);
            setter.Body = set.Build(setterSignature);
            refs.Declare(def, a.SetterName, [a.Type], setter);

            _nullability.Field(backing, a.Type, a.Nullability);
            _nullability.Return(getter, a.Type, a.Nullability);
            _nullability.Parameter(setter, 0, a.Type, a.Nullability);
            _nullability.Property(def.DefineProperty(a.Name, getter, setter), a.Type, a.Nullability);
        }

        private IlMethodDef DefineGetter(TypeDecl type, IlTypeDef def, PropertyDecl p)
        {
            var signature = new IlMethodSignature(!p.IsStatic, refs.Type(p.Type), []);
            if (p.ExplicitInterface is { } face)
            {
                IlMethodDef getter = def.DefineMethod(InterfaceName(face) + "." + p.GetterName, ExplicitFlags | MethodAttributes.SpecialName, signature, []);
                _overrides.Add((def, getter, new MethodRef(face, p.GetterName, [], p.Type, false, 0)));
                _nullability.Return(getter, p.Type, p.Nullability);
                _nullability.Property(def.DefineProperty(InterfaceName(face) + "." + p.Name, getter), p.Type, p.Nullability);
                return getter;
            }
            MethodAttributes flags = MethodAccess(p.Visibility) | MethodAttributes.HideBySig | MethodAttributes.SpecialName | (p.IsStatic ? MethodAttributes.Static : 0)
                | SlotFlags(p.Slot, p.Overridden, p.Type);
            if (!p.IsStatic && p.Slot == MethodSlot.Direct && Implements(type, p.GetterName, [], p.Type))
                flags |= MethodAttributes.Virtual | MethodAttributes.Final | MethodAttributes.NewSlot;
            IlMethodDef made = def.DefineMethod(p.GetterName, flags, signature, []);
            _nullability.Return(made, p.Type, p.Nullability);
            _nullability.Property(def.DefineProperty(p.Name, made), p.Type, p.Nullability);
            refs.Declare(def, p.GetterName, [], made);
            CovariantOverride(def, made, p.Overridden, p.Type);
            return made;
        }

        /// <summary>The flags of a class member's slot (ECMA-335 II.10.3): a new virtual slot is <c>newslot virtual</c>; an override reuses its base's slot
        /// (<c>virtual</c>, <c>final</c> when sealed), or, where it returns a type derived from the overridden method's, takes a slot of its own that a <c>.override</c> binds
        /// (<see cref="CovariantOverride"/>), as C# 9's covariant returns lower.</summary>
        private static MethodAttributes SlotFlags(MethodSlot slot, MethodRef? overridden, EmitType returns)
        {
            MethodAttributes covariant = overridden is { } o && !EmitTypeText.Same(o.ReturnType, returns) ? MethodAttributes.NewSlot : 0;
            return slot switch
            {
                MethodSlot.Direct => 0,
                MethodSlot.Virtual => MethodAttributes.Virtual | MethodAttributes.NewSlot,
                MethodSlot.Override => MethodAttributes.Virtual | covariant,
                MethodSlot.SealedOverride => MethodAttributes.Virtual | MethodAttributes.Final | covariant,
                _ => throw new IlModelException($"the slot {slot} is an interface's contract, which no class member takes"),
            };
        }

        /// <summary>A covariant return's override (ECMA-335 II.10.3.4; the lowering of C# 9's covariant returns): an override returning a type derived from the overridden
        /// method's return is a slot of its own, so a MethodImpl names the slot it overrides and <c>PreserveBaseOverridesAttribute</c> keeps a call through the base's slot
        /// reaching the most derived override.</summary>
        private void CovariantOverride(IlTypeDef def, IlMethodDef made, MethodRef? overridden, EmitType returns)
        {
            if (overridden is null || EmitTypeText.Same(overridden.ReturnType, returns)) return;
            _overrides.Add((def, made, overridden));
            made.AddAttribute(new IlAttribute(refs.Imports.Method(RuntimeMembers.PreserveBaseOverridesAttribute.New), [], []));
        }

        /// <summary>Whether an instance member of <paramref name="type"/> implements a member of one of its interfaces implicitly: the interface, or one it inherits, declares an
        /// instance method of the name and signature, abstract or default-implemented (ECMA-334 clause 18.6.5, interface mapping; <see cref="IlReferences.InterfaceDeclares(ImmutableArray{EmitType}, string, ImmutableArray{EmitType}, EmitType)"/>).
        /// Such a member takes a virtual slot, or the CLR maps the interface's slot to its default implementation instead (ECMA-335 II.12.2).</summary>
        private bool Implements(TypeDecl type, string name, ImmutableArray<EmitType> parameters, EmitType returns) =>
            refs.InterfaceDeclares(type.Interfaces, name, parameters, returns);

        /// <summary>Each parameter's custom attributes, on its Param row (ECMA-335 II.22.33), and its nullability.</summary>
        private void ParameterAttributes(IlMethodDef method, ImmutableArray<ParameterDecl> parameters)
        {
            for (int i = 0; i < parameters.Length; i++)
            {
                foreach (AttributeUse attribute in parameters[i].Attributes) method.AddParameterAttribute(i, Attribute(attribute));
                _nullability.Parameter(method, i, parameters[i].Type, parameters[i].Nullability);
            }
        }

        private string InterfaceName(EmitType face) => face switch
        {
            RuntimeType r => (r.Type.Namespace.Length == 0 ? "" : r.Type.Namespace + ".") + r.Type.Name.Replace('+', '.'),
            // a module interface by its full name, as C# names an explicit implementation's method
            ModuleType { OfAnotherModule: true } m => m.QualifiedName,
            ModuleType m => (refs.Namespace.Length == 0 ? "" : refs.Namespace + ".") + m.QualifiedName,
            _ => throw new IlModelException($"an explicit implementation names {EmitTypeText.Format(face)}, which is no interface"),
        };

        private const MethodAttributes ExplicitFlags =
            MethodAttributes.Private | MethodAttributes.HideBySig | MethodAttributes.NewSlot | MethodAttributes.Virtual | MethodAttributes.Final;

        private static IlType Void => IlPrimitiveType.Of(IlPrimitive.Void);

        private static FieldAttributes Access(Visibility visibility) => visibility switch
        {
            Visibility.Public => FieldAttributes.Public,
            Visibility.Internal => FieldAttributes.Assembly,
            Visibility.Protected => FieldAttributes.Family,
            _ => FieldAttributes.Private,
        };

        private static MethodAttributes MethodAccess(Visibility visibility) => visibility switch
        {
            Visibility.Public => MethodAttributes.Public,
            Visibility.Internal => MethodAttributes.Assembly,
            Visibility.Protected => MethodAttributes.Family,
            _ => MethodAttributes.Private,
        };

        // ── pass 3: the bodies ───────────────────────────────────────────────────────────────────────────────────────

        public void PrintBodies(TypeDecl type, IlTypeDef def)
        {
            refs.Enter(type, def);
            var lambdas = new IlLambdaHost(refs, def, document);
            FieldDecl[] instanceInits = [.. type.Fields.Where(f => !f.IsStatic && f.Initializer is not null)];
            foreach (EmitMember member in type.Members)
                switch (member)
                {
                    case MethodDecl { HasBody: false }:
                        break;   // an interface's abstract slot
                    case MethodDecl m:
                        IlMethodDef method = _methods[m];
                        lambdas.Member = m.Name;
                        method.Body = IlBodyEmitter.Print(refs, lambdas, document, m.IsStatic, m.Parameters, m.Return, m.Body, method.Signature);
                        break;
                    case PropertyDecl p:
                        IlMethodDef getter = _getters[p];
                        lambdas.Member = p.GetterName;
                        getter.Body = IlBodyEmitter.Print(refs, lambdas, document, p.IsStatic, [], p.Type, p.Getter, getter.Signature);
                        break;
                    case ConstructorDecl c:
                        IlMethodDef ctor = _constructors[c];
                        lambdas.Member = ConstructorDecl.MetadataName;
                        ctor.Body = IlBodyEmitter.Print(refs, lambdas, document, false, c.Parameters, Void(), c.Body, ctor.Signature, (il, expressions) => InstancePrologue(il, expressions, instanceInits, type, def, c.Base));
                        break;
                }
            if (_defaultConstructors.TryGetValue(def, out IlMethodDef? implicitCtor))
            {
                lambdas.Member = ConstructorDecl.MetadataName;
                implicitCtor.Body = IlBodyEmitter.Print(refs, lambdas, document, false, [], Void(), new Block([]), implicitCtor.Signature, (il, expressions) => InstancePrologue(il, expressions, instanceInits, type, def, null));
            }
            if (_staticConstructors.TryGetValue(def, out IlMethodDef? cctor))
            {
                lambdas.Member = ".cctor";
                // the static field initializers, then the declared type initializer's body (ECMA-334 clause 15.12; at most one)
                Block declared = type.StaticConstructors is [var initializer] ? initializer.Body : new Block([]);
                cctor.Body = IlBodyEmitter.Print(refs, lambdas, document, true, [], Void(), declared, cctor.Signature, (il, expressions) =>
                {
                    foreach (FieldDecl f in type.Fields.Where(f => f.IsStatic && f.Initializer is not null))
                    {
                        expressions.Push(f.Initializer!);
                        il.Emit(IlOp.Stsfld, _fields[f]);
                        il.ReleaseTemporaries();
                    }
                });
            }

            static EmitType Void() => new PrimitiveType(Primitive.Void);
        }

        /// <summary>What every instance constructor of a class runs before its body (ECMA-334 clause 15.11.3): the instance field initializers in textual order, then
        /// the base's constructor: <c>object</c>'s for a class with no base type, the one the constructor's base call names, or, for the constructor C# gives a
        /// derived class that declares none, the base's parameterless one (ECMA-334 clause 15.11.5).</summary>
        private void InstancePrologue(IlBodyBuilder il, IlExprEmitter expressions, FieldDecl[] initialized, TypeDecl type, IlTypeDef def, BaseConstructorCall? call)
        {
            if (type.Kind == TypeDeclKind.RecordStruct)
            {
                // A struct's constructor calls no base constructor (ECMA-334 clause 16.4.9), and every field it does not assign is its default (C# 11's auto-default structs):
                // the instance is zeroed first, then the initializers and the body assign what they state.
                if (call is not null) throw new IlModelException($"the record struct {type.Name}'s constructor states a base call, which a struct has none of");
                il.EmitArgument(IlOp.Ldarg, 0);
                il.Emit(IlOp.Initobj, def);
            }
            foreach (FieldDecl f in initialized)
            {
                il.EmitArgument(IlOp.Ldarg, 0);
                expressions.Push(f.Initializer!);
                il.Emit(IlOp.Stfld, _fields[f]);
                il.ReleaseTemporaries();
            }
            if (type.Kind == TypeDeclKind.RecordStruct) return;
            if (call is not null) expressions.BaseConstructor(call);
            else if (type.BaseType is { } baseType) expressions.BaseConstructor(new BaseConstructorCall(new CtorRef(baseType, []), []));
            else
            {
                il.EmitArgument(IlOp.Ldarg, 0);
                il.Emit(IlOp.Call, refs.Imports.Method(RuntimeMembers.Object.New));
            }
        }

        // ── attributes ───────────────────────────────────────────────────────────────────────────────────────────────

        /// <summary>A custom attribute: its constructor, and each argument a constant or a one-dimensional array of them (ECMA-335 II.23.3).</summary>
        public IlAttribute Attribute(AttributeUse attribute) =>
            new(refs.Constructor(attribute.Ctor), [.. attribute.PositionalArgs.Select(Value)],
                [.. attribute.NamedArgs.Select(n => new IlAttributeNamedArgument(n.IsField, n.Name, Value(n.Value)))]);

        private IlAttributeValue Value(EmitExpr argument) => argument switch
        {
            Constant { ConstantType: RuntimeType enumType, Value: { } underlying } => Enum(enumType, underlying),
            Constant { ConstantType: PrimitiveType p, Value: var value } => new IlAttributePrimitive(PrimitiveOf(p.Kind), value),
            ArrayInit array => new IlAttributeArray(Prototype(array.Element), [.. array.Elements.Select(Value)]),
            _ => throw new IlModelException($"an attribute argument that is a {argument.GetType().Name}, neither a constant nor an array of constants"),
        };

        private IlAttributeValue Prototype(EmitType element) => element switch
        {
            RuntimeType enumType => Enum(enumType, 0),
            PrimitiveType p => new IlAttributePrimitive(PrimitiveOf(p.Kind), ZeroOf(p.Kind)),
            _ => throw new IlModelException($"an attribute array of {EmitTypeText.Format(element)}"),
        };

        /// <summary>The element prototype's value: the kind's zero, boxed as its own type, which the validator holds every primitive value to; null only for a string.</summary>
        private static object? ZeroOf(Primitive kind) => kind switch
        {
            Primitive.Boolean => false,
            Primitive.Char => '\0',
            Primitive.SByte => (sbyte)0,
            Primitive.Byte => (byte)0,
            Primitive.Int16 => (short)0,
            Primitive.UInt16 => (ushort)0,
            Primitive.Int32 => 0,
            Primitive.UInt32 => 0u,
            Primitive.Int64 => 0L,
            Primitive.UInt64 => 0UL,
            Primitive.Single => 0f,
            Primitive.Double => 0d,
            _ => null,
        };

        private IlAttributeEnum Enum(RuntimeType type, object underlying) =>
            new(refs.Type(type) as IlNamedType ?? throw new IlModelException($"{EmitTypeText.Format(type)} is no named type"), underlying switch
            {
                sbyte => IlPrimitive.SByte,
                byte => IlPrimitive.Byte,
                short => IlPrimitive.Int16,
                ushort => IlPrimitive.UInt16,
                int => IlPrimitive.Int32,
                uint => IlPrimitive.UInt32,
                long => IlPrimitive.Int64,
                ulong => IlPrimitive.UInt64,
                _ => throw new IlModelException($"the enum constant of {EmitTypeText.Format(type)} holds a {underlying.GetType().Name}"),
            }, Convert.ToInt64(underlying, System.Globalization.CultureInfo.InvariantCulture));

        /// <summary>The built-in type of an attribute value (ECMA-335 II.23.3): a CLI built-in other than <c>void</c> and <c>object</c> (<see cref="IlReferences.CliPrimitiveOf"/>).</summary>
        private static IlPrimitive PrimitiveOf(Primitive kind) =>
            IlReferences.CliPrimitiveOf(kind) is { } cli and not (IlPrimitive.Void or IlPrimitive.Object) ? cli : throw new IlModelException($"an attribute argument of {kind}");
    }
}
