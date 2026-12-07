// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE DECLARATION HALF OF <see cref="EmitTreeChecker"/> (kb/Work PB6848 review round 4): every rule on a type or member declaration that the node set can break and
/// that C# (ECMA-334) or the CLI (ECMA-335 Partition II) forbids, in one place. DESIGN-emit-tree.md §6 lists the rules as a table, each with its clause and its planted
/// test (<c>EmitTreeCheckerTests.EveryDeclarationRule_IsRedOnItsPlantedDefect</c>); every finding's message begins with the rule's id (<c>D2:</c>), so the table, the
/// code and the tests name one rule one way. A runtime or generic-instance type is taken as the tree states it: its kind, sealing and members are not in the tree (the
/// runtime member catalogue, PB6838 W1-9, will state them), so a rule that needs them holds for the module's own types only.
/// </summary>
internal static class EmitDeclarationChecker
{
    /// <summary>The virtual methods of <c>System.Object</c> a type with no module base may override (ECMA-335 IV, <c>System.Object</c>), as a signature.</summary>
    private static readonly HashSet<string> ObjectVirtuals = new(StringComparer.Ordinal)
    {
        "Equals`0(object):bool", "GetHashCode`0():int", "ToString`0():string", "Finalize`0():void",
    };

    public static void Check(Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings)
    {
        foreach (var (qualified, type) in types) new TypeRules(types, findings, qualified, type).Run();
    }

    /// <summary>A method's overload identity: name, generic arity and parameter types, a <c>ref</c>, <c>in</c> or <c>out</c> parameter counting as one by-ref.</summary>
    internal static string Signature(MethodDecl method) => $"{method.Name}`{method.GenericParameters.Length}("
        + string.Join(", ", method.Parameters.Select(p => (p.RefKind == EmitRefKind.None ? "" : "byref ") + EmitTypeText.Format(EmitTypeText.Unref(p.Type)))) + ")";

    private sealed class TypeRules(Dictionary<string, TypeDecl> types, List<EmitTreeFinding> findings, string qualified, TypeDecl type)
    {
        private void Report(EmitNode node, string where, string message) => findings.Add(new(node.Origin, null, where, message));

        private void Report(string message) => Report(type, qualified, message);

        private TypeDecl? Resolve(EmitType? t) => t is ModuleType m && types.TryGetValue(m.QualifiedName, out var decl) ? decl : null;

        private bool IsClass => type.Kind == TypeDeclKind.Class;

        public void Run()
        {
            Base();
            Interfaces();
            Modifiers();
            Kinds();
            Members();
            Methods();
            Layout();
        }

        // D2-D5: the base.
        private void Base()
        {
            if (type.Base is not { } baseType) return;
            if (!IsClass) { Report($"D2: a {type.Kind.ToString().ToLowerInvariant()} declares a base type ({EmitTypeText.Format(baseType)}): only a class has one"); return; }
            switch (baseType)
            {
                case PrimitiveType { Kind: Primitive.Object } or RuntimeType or GenericInstance { Definition: RuntimeType }: break;
                case GenericInstance { Definition: ModuleType definition } when Resolve(definition) is { } generic:
                    if (generic.Kind != TypeDeclKind.Class) Report($"D3: the base {definition.QualifiedName} is a {generic.Kind.ToString().ToLowerInvariant()}, not a class");
                    else if ((generic.Modifiers & (TypeModifiers.Sealed | TypeModifiers.Static)) != 0) Report($"D4: the base {definition.QualifiedName} is {generic.Modifiers.ToString().ToLowerInvariant()}");
                    break;
                case ModuleType m when Resolve(m) is { } decl:
                    if (decl.Kind != TypeDeclKind.Class) Report($"D3: the base {m.QualifiedName} is a {decl.Kind.ToString().ToLowerInvariant()}, not a class");
                    else if ((decl.Modifiers & (TypeModifiers.Sealed | TypeModifiers.Static)) != 0) Report($"D4: the base {m.QualifiedName} is {decl.Modifiers.ToString().ToLowerInvariant()}");
                    break;
                case ModuleType: break;          // an undeclared module type: the shape walk reports it
                default: Report($"D3: the base {EmitTypeText.Format(baseType)} is no class (object, a module class, or a runtime class)"); break;
            }
            var seen = new HashSet<string>(StringComparer.Ordinal) { qualified };
            for (var t = type.Base; t is ModuleType m && Resolve(m) is { } decl; t = decl.Base)
                if (!seen.Add(m.QualifiedName)) { Report($"D5: the base chain returns to {m.QualifiedName}: a class may not derive from itself"); break; }
        }

        // D6: the interface list.
        private void Interfaces()
        {
            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (var i in type.Interfaces)
            {
                if (!seen.Add(EmitTypeText.Format(i))) Report($"D6: the interface {EmitTypeText.Format(i)} is listed twice");
                bool isInterface = i switch
                {
                    ModuleType m => Resolve(m) is not { } decl || decl.Kind == TypeDeclKind.Interface,
                    RuntimeType or GenericInstance { Definition: RuntimeType or ModuleType } => true,
                    _ => false,
                };
                if (!isInterface) Report($"D6: {EmitTypeText.Format(i)} is in the interface list but is no interface");
            }
        }

        // D7, D8: the type's own modifiers, and what a static class holds.
        private void Modifiers()
        {
            var mods = type.Modifiers;
            if (mods == TypeModifiers.None) return;
            if (!IsClass) { Report($"D7: a {type.Kind.ToString().ToLowerInvariant()} is declared {mods.ToString().ToLowerInvariant()}: only a class takes abstract, sealed or static"); return; }
            if (mods.HasFlag(TypeModifiers.Abstract) && mods.HasFlag(TypeModifiers.Sealed)) Report("D7: a class is both abstract and sealed (a class of static members is static)");
            if (mods.HasFlag(TypeModifiers.Static) && mods != TypeModifiers.Static) Report("D7: a static class is also declared abstract or sealed");
            if (!mods.HasFlag(TypeModifiers.Static)) return;
            if (type.Base is { } b && !EmitTypeText.Is(b, Primitive.Object)) Report($"D8: a static class derives from {EmitTypeText.Format(b)}");
            if (!type.Interfaces.IsDefaultOrEmpty) Report("D8: a static class implements an interface");
            foreach (var f in type.Fields.Where(f => !f.IsStatic)) Report(f, qualified + "." + f.Name, $"D8: instance field '{f.Name}' in a static class");
            foreach (var m in type.Methods.Where(m => !m.Modifiers.HasFlag(MethodModifiers.Static))) Report(m, qualified + "." + m.Name, $"D8: instance method '{m.Name}' in a static class");
            foreach (var e in type.Events.Where(e => !e.IsStatic)) Report(e, qualified + "." + e.Name, $"D8: instance event '{e.Name}' in a static class");
            foreach (var p in type.Properties.Where(p => (p.Getter ?? p.Setter) is { IsStatic: false })) Report(p, qualified + "." + p.Name, $"D8: instance property '{p.Name}' in a static class");
        }

        // D9-D11: what each kind of type may hold.
        private void Kinds()
        {
            if (type.Synthesis == Synthesis.RecordMembers && type.Kind is not (TypeDeclKind.Class or TypeDeclKind.Struct))
                Report($"D9: a {type.Kind.ToString().ToLowerInvariant()} is declared a record: only a class or a struct is");
            if (type.Kind == TypeDeclKind.Delegate
                && (!type.Fields.IsDefaultOrEmpty || !type.Properties.IsDefaultOrEmpty || !type.Events.IsDefaultOrEmpty || !type.Nested.IsDefaultOrEmpty || !type.Interfaces.IsDefaultOrEmpty))
                Report("D10: a delegate declares fields, properties, events, nested types or interfaces: its members are its signature's Invoke and the runtime's");
            if (type.Kind == TypeDeclKind.Interface)
                foreach (var f in type.Fields.Where(f => !f.IsStatic)) Report(f, qualified + "." + f.Name, $"D11: instance field '{f.Name}' in an interface");
        }

        // D16, D17, D20: names.
        private void Members()
        {
            var names = new Dictionary<string, string>(StringComparer.Ordinal);       // name -> kind of its first non-method member
            void Name(EmitNode node, string name, string kind)
            {
                if (name == type.Name) Report(node, qualified + "." + name, $"D17: {kind} '{name}' has its type's own name");
                if (!names.TryAdd(name, kind)) Report(node, qualified + "." + name, $"D17: {kind} '{name}' shares its name with a {names[name]} of the type");
            }
            foreach (var f in type.Fields) Name(f, f.Name, "field");
            foreach (var p in type.Properties) Name(p, p.Name, "property");
            foreach (var e in type.Events) Name(e, e.Name, "event");
            foreach (var n in type.Nested) Name(n, n.Name, "nested type");
            var signatures = new HashSet<string>(StringComparer.Ordinal);
            foreach (var m in type.Methods)
            {
                if (m.Name == type.Name) Report(m, qualified + "." + m.Name, $"D17: method '{m.Name}' has its type's own name");
                if (names.TryGetValue(m.Name, out var kind)) Report(m, qualified + "." + m.Name, $"D17: method '{m.Name}' shares its name with a {kind} of the type");
                string signature = Signature(m);
                if (!signatures.Add(signature)) Report(m, qualified + "." + m.Name, $"D16: two methods of the type have the signature {signature}");
                Generic(m, qualified + "." + m.Name, m.GenericParameters.Select(g => g.Name));
            }
            Generic(type, qualified, type.GenericParameters.Select(g => g.Name));
        }

        private void Generic(EmitNode node, string where, IEnumerable<string> names)
        {
            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (string name in names)
                if (!seen.Add(name)) Report(node, where, $"D20: generic parameter '{name}' is declared twice");
        }

        // D12-D15, D18: each method's modifiers, body, override and explicit implementation.
        private void Methods()
        {
            foreach (var m in type.Methods)
            {
                string where = qualified + "." + m.Name;
                var mods = m.Modifiers;
                bool isStatic = mods.HasFlag(MethodModifiers.Static), isVirtual = mods.HasFlag(MethodModifiers.Virtual), isOverride = mods.HasFlag(MethodModifiers.Override);
                bool isAbstract = mods.HasFlag(MethodModifiers.Abstract), isSealed = mods.HasFlag(MethodModifiers.Sealed);
                if (isStatic && (isVirtual || isOverride || isSealed || (isAbstract && type.Kind != TypeDeclKind.Interface)))
                    Report(m, where, $"D12: a static method is also {mods.ToString().ToLowerInvariant()}");
                if (isVirtual && (isOverride || isAbstract)) Report(m, where, "D12: a method is both virtual and override or abstract (each is already virtual)");
                if (isSealed && (!isOverride || isAbstract)) Report(m, where, "D12: a sealed method is no override, or is abstract");
                if (isAbstract && !(type.Kind == TypeDeclKind.Interface || (IsClass && type.Modifiers.HasFlag(TypeModifiers.Abstract))))
                    Report(m, where, "D13: an abstract method in a type that is neither an abstract class nor an interface");
                if ((isVirtual || (isAbstract && !isStatic)) && (type.Kind == TypeDeclKind.Struct || (IsClass && (type.Modifiers & (TypeModifiers.Sealed | TypeModifiers.Static)) != 0)))
                    Report(m, where, "D13: a new virtual or abstract method in a struct or a sealed or static class, which nothing can override");
                if (m.Body is null && !isAbstract && type.Kind is not (TypeDeclKind.Interface or TypeDeclKind.Delegate))
                    Report(m, where, "D14: a method that is not abstract has no body");
                if (m.Body is not null && isAbstract) Report(m, where, "D14: an abstract method has a body");
                if (isOverride && !isStatic) Override(m, where);
                if (m.Implements is { } implemented && !type.Interfaces.Any(i => EmitTypeText.Same(i, implemented.DeclaringType)))
                    Report(m, where, $"D18: '{m.Name}' implements a method of {EmitTypeText.Format(implemented.DeclaringType)}, which is not in the type's interface list");
            }
        }

        /// <summary>D15: an override names a virtual, abstract or override method of a base class with its signature and return type, which is not sealed.</summary>
        private void Override(MethodDecl m, string where)
        {
            string signature = Signature(m);
            string withReturn = $"{signature}:{EmitTypeText.Format(m.Return)}";
            var seen = new HashSet<string>(StringComparer.Ordinal) { qualified };
            EmitType? t = type.Kind == TypeDeclKind.Class ? type.Base : null;
            while (t is ModuleType mt && Resolve(mt) is { } decl && seen.Add(mt.QualifiedName))
            {
                var match = decl.Methods.FirstOrDefault(x => Signature(x) == signature
                    && (x.Modifiers & (MethodModifiers.Virtual | MethodModifiers.Abstract | MethodModifiers.Override)) != 0 && !x.Modifiers.HasFlag(MethodModifiers.Static));
                if (match is not null)
                {
                    if (!EmitTypeText.Same(match.Return, m.Return)) Report(m, where, $"D15: '{m.Name}' overrides a method of {mt.QualifiedName} returning {EmitTypeText.Format(match.Return)}");
                    if (match.Modifiers.HasFlag(MethodModifiers.Sealed)) Report(m, where, $"D15: '{m.Name}' overrides a sealed method of {mt.QualifiedName}");
                    return;
                }
                t = decl.Base;
            }
            if (t is RuntimeType or GenericInstance) return;      // a runtime base's virtual methods are not in the tree (W1-9 states them)
            if (!ObjectVirtuals.Contains(withReturn)) Report(m, where, $"D15: '{m.Name}' overrides no virtual method of a base class ({withReturn})");
        }

        /// <summary>D19: a struct holds no instance field whose struct type contains it again (an infinite layout).</summary>
        private void Layout()
        {
            if (type.Kind != TypeDeclKind.Struct) return;
            var visiting = new HashSet<string>(StringComparer.Ordinal);
            bool Contains(TypeDecl s, string name)
            {
                if (!visiting.Add(name)) return false;
                foreach (var f in s.Fields.Where(f => !f.IsStatic))
                    if (f.Type is ModuleType ft && Resolve(ft) is { Kind: TypeDeclKind.Struct } inner && (ft.QualifiedName == qualified || Contains(inner, ft.QualifiedName))) return true;
                return false;
            }
            if (Contains(type, qualified)) Report($"D19: the struct contains itself through its instance fields (an infinite layout)");
        }
    }
}
