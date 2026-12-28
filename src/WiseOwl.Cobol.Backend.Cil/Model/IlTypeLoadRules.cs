// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Text.RegularExpressions;

namespace WiseOwl.Cobol.Backend.Cil.Model;

/// <summary>
/// The type-load rules: what the runtime's loader checks of a type the module defines, checked when the module is finished
/// (<see cref="IlModuleValidator"/> runs them last), so a lowering defect that makes a type the loader refuses fails the compile on both CIL writers, as Roslyn's
/// refusal of the same type (CS0535, CS0534, CS0738) fails it on the C# back end, and never ships as a program that dies with a <c>TypeLoadException</c> before
/// its first statement.
/// <list type="number">
/// <item>A class that is not abstract declares no abstract method (ECMA-335 II.10.1.4).</item>
/// <item>A class that is not abstract leaves no abstract method of a base class without an override: a MethodImpl row naming its slot, or a virtual method of the
/// same name and signature that takes no new slot (ECMA-335 II.10.3).</item>
/// <item>A class that is not abstract maps every abstract instance method of every interface it implements, and of every interface those extend, to a method: a
/// MethodImpl row of it or of a base class naming the interface's method, a public virtual method of it or of a base class with the same name and exact signature,
/// return type included, or a default implementation an interface gives (ECMA-335 II.12.2).</item>
/// <item>A MethodImpl row's body is virtual; its declaration is a method of a base class or of an interface the type implements, which that type declares, virtual
/// and not final; and the body's signature is the declaration's, a class method's covariant return excepted (ECMA-335 II.22.27, II.10.3.4).</item>
/// <item>A virtual method that overrides an inherited one by name and signature does not narrow its access (ECMA-335 II.10.3.3).</item>
/// </list>
/// <para>The classes and interfaces the module references are read from <see cref="IlModule.ReferencedTypes"/>; one that no reference of the compilation defines is
/// refused, as Roslyn refuses a base or interface it cannot resolve. A module that states no references holds its types only to what it defines itself: a
/// referenced interface then demands nothing and a referenced base class may supply any method. Signatures compare as canonical text
/// (<see cref="ReferencedTypeShapes.SignatureKey"/>), a generic type's member with the instance's type arguments put for the type's parameters.</para>
/// <para>Not held: a static abstract interface member's implementation (the loader binds one only through a MethodImpl row, and no type the lowering builds
/// implements one), and an override by name and signature of an inherited final method, a shape C# never writes and whose treatment by the loader these rules do
/// not decide.</para>
/// </summary>
internal sealed partial class IlTypeLoadRules
{
    private readonly IlModule _module;
    private readonly Dictionary<string, IlTypeDef> _defined = new(StringComparer.Ordinal);
    private readonly Dictionary<string, View> _views = new(StringComparer.Ordinal);
    private readonly Dictionary<IlTypeDef, string> _definedKeys = new(ReferenceEqualityComparer.Instance);

    private IlTypeLoadRules(IlModule module) => _module = module;

    /// <summary>Throw <see cref="IlModelException"/> naming the first type of <paramref name="module"/> the runtime would not load.</summary>
    internal static void Check(IlModule module)
    {
        var rules = new IlTypeLoadRules(module);
        var all = new List<IlTypeDef>();
        foreach (IlTypeDef type in module.Types) Collect(type, all);
        foreach (IlTypeDef type in all) rules._defined.TryAdd(rules.Key(type), type);
        foreach (IlTypeDef type in all) rules.TypeDefinition(type);

        static void Collect(IlTypeDef type, List<IlTypeDef> all)
        {
            all.Add(type);
            foreach (IlTypeDef nested in type.NestedTypes) Collect(nested, all);
        }
    }

    /// <summary>A type as the loader reads it: one the module defines or one a reference states, an instance's type arguments put for its parameters. A referenced type
    /// the module states nothing of is not <see cref="Known"/>: it demands nothing and may supply anything.</summary>
    private sealed record View(string Key, bool IsInterface, bool IsAbstract, string? Base, ImmutableArray<string> Interfaces, ImmutableArray<Member> Methods,
        ImmutableArray<Impl> Overrides, bool Known)
    {
        private ILookup<string, Member>? _named;
        private HashSet<string>? _declarations;

        /// <summary>The methods of the name and signature key <paramref name="signature"/> (<see cref="Member.ToString"/>), in the type's order.</summary>
        public IEnumerable<Member> Named(string signature) => (_named ??= Methods.ToLookup(static m => m.ToString(), StringComparer.Ordinal))[signature];

        /// <summary>Whether a MethodImpl row names <paramref name="declaration"/> (<see cref="Impl.Declaration"/>).</summary>
        public bool Overriding(string declaration) => !Overrides.IsEmpty && (_declarations ??= [.. Overrides.Select(static o => o.Declaration)]).Contains(declaration);
    }

    /// <summary>A method of a <see cref="View"/>: its name, its signature key and its flags.</summary>
    private sealed record Member(string Name, string Signature, MethodAttributes Flags)
    {
        public bool IsInstanceVirtual => (Flags & (MethodAttributes.Virtual | MethodAttributes.Static)) == MethodAttributes.Virtual;

        public bool IsAbstract => (Flags & MethodAttributes.Abstract) != 0;

        public bool IsPublic => (Flags & MethodAttributes.MemberAccessMask) == MethodAttributes.Public;

        public override string ToString() => _text ??= Name + Signature;

        private string? _text;
    }

    /// <summary>A MethodImpl row of a <see cref="View"/>: the declaration's type, name and signature key, and the body's name and signature key.</summary>
    private sealed record Impl(string DeclaringType, string Name, string Signature, string BodyName, string BodySignature)
    {
        public string Declaration => DeclaringType + "::" + Name + Signature;
    }

    // ── the rules ────────────────────────────────────────────────────────────────────────────────────────────────────

    private void TypeDefinition(IlTypeDef type)
    {
        View self = ViewOf(Key(type));
        foreach (IlMethodOverride over in type.Overrides) MethodImpl(type, self, over);
        if (self.IsInterface) return;
        List<View> chain = Chain(type, self);
        Access(type, chain);
        if (self.IsAbstract) return;
        foreach (Member method in self.Methods)
            if (method.IsAbstract)
                throw new IlModelException($"{type} is a class that is not abstract and declares the abstract method {method.Name}; a type with an abstract method is abstract (ECMA-335 II.10.1.4), and the runtime would not load it");
        AbstractSlots(type, chain);
        InterfaceMap(type, chain);
    }

    /// <summary>Rule 5: a virtual method that overrides an inherited one by name and signature (it takes no new slot) does not narrow its access (ECMA-335 II.10.3.3):
    /// a public method's override is public, a family method's family, family-or-assembly or public.</summary>
    private static void Access(IlTypeDef type, List<View> chain)
    {
        foreach (Member method in chain[0].Methods)
        {
            if (!method.IsInstanceVirtual || (method.Flags & MethodAttributes.NewSlot) != 0) continue;
            Member? inherited = chain.Skip(1).Select(c => c.Named(method.ToString()).FirstOrDefault(static m => m.IsInstanceVirtual)).FirstOrDefault(m => m is not null);
            if (inherited is null) continue;
            MethodAttributes from = inherited.Flags & MethodAttributes.MemberAccessMask, to = method.Flags & MethodAttributes.MemberAccessMask;
            bool narrows = from switch
            {
                MethodAttributes.Public => to != MethodAttributes.Public,
                MethodAttributes.Family or MethodAttributes.FamORAssem => to is not (MethodAttributes.Family or MethodAttributes.FamORAssem or MethodAttributes.Public),
                _ => false,
            };
            if (narrows)
                throw new IlModelException($"{type}'s method {method} overrides an inherited {from} method as {to}; an override does not narrow its access (ECMA-335 II.10.3.3), and the runtime would not load the type");
        }
    }

    /// <summary>Rule 2: each abstract method of a base class has an override in a class between it and <paramref name="type"/>. A slot is overridden by a MethodImpl
    /// row naming it (or naming a method that already overrides it) or, until a method of its name and signature takes a new slot, by a virtual method of that name
    /// and signature (ECMA-335 II.10.3).</summary>
    private static void AbstractSlots(IlTypeDef type, List<View> chain)
    {
        for (int j = 1; j < chain.Count; j++)
        {
            if (!chain[j].IsAbstract) continue;   // it declares no abstract method (rule 1)
            foreach (Member slot in chain[j].Methods)
            {
                if (!slot.IsAbstract || !slot.IsInstanceVirtual) continue;
                var names = new HashSet<string>(StringComparer.Ordinal) { chain[j].Key + "::" + slot };
                string current = slot.ToString();
                bool open = true, isAbstract = true;
                for (int i = j - 1; i >= 0; i--)
                {
                    View d = chain[i];
                    Impl? named = d.Overrides.IsEmpty ? null : d.Overrides.FirstOrDefault(o => names.Contains(o.Declaration));
                    Member? body = named is null ? null : d.Methods.FirstOrDefault(m => m.Name == named.BodyName && m.Signature == named.BodySignature);
                    if (named is null && open) body = d.Named(current).FirstOrDefault(static m => m.IsInstanceVirtual);
                    if (body is null) continue;
                    if (named is null && (body.Flags & MethodAttributes.NewSlot) != 0)
                    {
                        open = false;   // a new slot of the name and signature: an override below binds to it, not to this one
                        continue;
                    }
                    isAbstract = body.IsAbstract;
                    names.Add(d.Key + "::" + body);
                    current = body.ToString();
                    open = true;
                }
                if (isAbstract)
                    throw new IlModelException($"{type} is a class that is not abstract and leaves the abstract method {chain[j].Key}::{slot} without an override in it or in a class between (ECMA-335 II.10.3); the runtime would not load it");
            }
        }
    }

    /// <summary>Rule 3: every abstract instance method of every interface <paramref name="type"/> implements, and of the interfaces those extend, maps to a method
    /// (ECMA-335 II.12.2).</summary>
    private void InterfaceMap(IlTypeDef type, List<View> chain)
    {
        if (chain.Any(c => !c.Known)) return;   // a base class the module states nothing of may implement any member
        // a base class that is not abstract maps those it implements, and its map is inherited
        View? mapped = chain.Skip(1).FirstOrDefault(static c => !c.IsAbstract);
        HashSet<View> inherited = mapped is null ? [] : new(InheritedBy(mapped), ReferenceEqualityComparer.Instance);
        List<View> faces = InheritedBy(chain[0]);
        var overriding = faces.Where(static f => !f.Overrides.IsEmpty).ToList();
        foreach (View face in faces.Where(f => !inherited.Contains(f)))
            foreach (Member method in face.Methods)
            {
                if (!method.IsAbstract || !method.IsInstanceVirtual || Implemented(face, method, chain, overriding)) continue;
                throw new IlModelException($"{type} implements {face.Key} and no method implements its member {method}: no MethodImpl row of {type} or of a base class names it, no public virtual method of theirs has its name and exact signature, return type included, and no interface gives it a default (ECMA-335 II.12.2); the runtime would not load the type");
            }
    }

    private static bool Implemented(View face, Member method, List<View> chain, List<View> faces)
    {
        string declaration = face.Key + "::" + method;
        return chain.Exists(c => c.Overriding(declaration) || c.Named(method.ToString()).Any(static m => m.IsInstanceVirtual && m.IsPublic))
            || faces.Any(f => f.Overrides.Any(o => o.Declaration == declaration
                && f.Methods.Any(m => m.Name == o.BodyName && m.Signature == o.BodySignature && !m.IsAbstract)));
    }

    /// <summary>Rule 4: a MethodImpl row of <paramref name="type"/> (ECMA-335 II.22.27; a covariant return, II.10.3.4).</summary>
    private void MethodImpl(IlTypeDef type, View self, IlMethodOverride over)
    {
        string what = $"{type} implements {over.Declaration} by {over.Body}";
        if ((over.Body.Flags & MethodAttributes.Virtual) == 0)
            throw new IlModelException($"{what}, which is not virtual; a MethodImpl row's body is a virtual method (ECMA-335 II.22.27)");
        (string declaring, Sig declared) = Declaration(over.Declaration);
        View owner = ViewOf(declaring);
        if (!owner.Known) return;
        List<View> chain = Chain(type, self);
        if (!chain[0].Interfaces.Contains(declaring) && !chain.Skip(1).Any(c => c.Key == declaring) && !Closure(chain.SelectMany(c => c.Interfaces)).Any(f => f.Key == declaring))
        {
            if (chain.Any(c => !c.Known)) return;   // a base the module states nothing of may extend it or implement it
            throw new IlModelException($"{what}, and {declaring} is neither a base class of {type} nor an interface it implements (ECMA-335 II.22.27)");
        }
        Member? method = owner.Methods.FirstOrDefault(m => m.Name == over.Declaration.Name && m.Signature == declared.Key);
        if (method is null)
            throw new IlModelException($"{what}, and {declaring} declares no method {over.Declaration.Name}{declared.Key} (ECMA-335 II.22.27)");
        if (!method.IsInstanceVirtual)
            throw new IlModelException($"{what}, which is no virtual instance method; a MethodImpl row's declaration is one (ECMA-335 II.22.27)");
        if (!owner.IsInterface && (method.Flags & MethodAttributes.Final) != 0)
            throw new IlModelException($"{what}, which is final; a MethodImpl row's declaration is not (ECMA-335 II.22.27)");
        Sig body = SigOf(over.Body.Signature, []);
        bool covariant = !owner.IsInterface && body.Arity == declared.Arity && body.Parameters == declared.Parameters;
        if (body.Key != declared.Key && !covariant)
            throw new IlModelException($"{what}, whose signature {body.Key} is not the declaration's {declared.Key} (ECMA-335 II.22.27)");
    }

    // ── the types as the loader reads them ───────────────────────────────────────────────────────────────────────────

    /// <summary><paramref name="self"/> and the classes it derives from, nearest first.</summary>
    private List<View> Chain(IlTypeDef type, View self)
    {
        var chain = new List<View> { self };
        var seen = new HashSet<string>(StringComparer.Ordinal) { self.Key };
        for (View at = self; at.Base is { } next; )
        {
            if (!seen.Add(next)) throw new IlModelException($"{type} derives from {next} twice: its base classes make a cycle (ECMA-335 II.10.1.1)");
            at = ViewOf(next);
            chain.Add(at);
        }
        return chain;
    }

    /// <summary>The interfaces <paramref name="type"/> names and every interface they extend, each once.</summary>
    private List<View> InheritedBy(View type)
    {
        if (!_inheritedBy.TryGetValue(type.Key, out List<View>? faces))
        {
            _inheritedBy.Add(type.Key, faces = []);
            faces.AddRange(Closure(type.Interfaces));
        }
        return faces;
    }

    private readonly Dictionary<string, List<View>> _inheritedBy = new(StringComparer.Ordinal);

    /// <summary>The interfaces <paramref name="keys"/> name and every interface they extend, each once. An interface met among those another extends brings none that the other does not, so
    /// a list that names all of a hierarchy is read once.</summary>
    private List<View> Closure(IEnumerable<string> keys)
    {
        var faces = new List<View>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        foreach (string key in keys)
        {
            if (!seen.Add(key)) continue;
            View face = ViewOf(key);
            faces.Add(face);
            foreach (View inherited in InheritedBy(face))
                if (seen.Add(inherited.Key)) faces.Add(inherited);
        }
        return faces;
    }

    private View ViewOf(string key)
    {
        if (!_views.TryGetValue(key, out View? made))
            _views.Add(key, made = _defined.TryGetValue(key, out IlTypeDef? type) ? Defined(type) : Referenced(key));
        return made;
    }

    private View Defined(IlTypeDef type) => new(Key(type), (type.Flags & TypeAttributes.Interface) != 0, (type.Flags & TypeAttributes.Abstract) != 0,
        type.BaseType is { } baseType ? Key(baseType) : null, [.. type.Interfaces.Select(Key)],
        [.. type.Methods.Select(m => new Member(m.Name, SigOf(m.Signature, []).Key, m.Flags))],
        [.. type.Overrides.Select(ImplOf)], Known: true);

    private Impl ImplOf(IlMethodOverride over)
    {
        (string declaring, Sig signature) = Declaration(over.Declaration);
        return new Impl(declaring, over.Declaration.Name, signature.Key, over.Body.Name, SigOf(over.Body.Signature, []).Key);
    }

    private View Referenced(string key)
    {
        if (_module.ReferencedTypes is not { } shapes)
            return new View(key, false, false, null, [], [], [], Known: false);
        (string assembly, string fullName, ImmutableArray<string> arguments) = Split(key);
        ReferencedTypeShape shape = shapes.Shape(assembly, fullName)
            ?? throw new IlModelException($"{key} is a class or interface the module's types extend or implement, and no reference of the compilation defines it; the runtime would not load them");
        string S(string text) => Substitute(text, arguments, key);
        return new View(key, shape.IsInterface, shape.IsAbstract, shape.BaseType is { } baseType ? S(baseType) : null, [.. shape.Interfaces.Select(S)],
            [.. shape.Methods.Select(m => new Member(m.Name, S(m.Signature), m.Flags))],
            [.. shape.Overrides.Select(o => new Impl(S(o.DeclaringType), o.Name, S(o.Signature), o.BodyName, S(o.BodySignature)))],
            Known: true);
    }

    /// <summary>The type a MethodImpl row's declaration belongs to and the declaration's signature, the type's arguments put for its parameters.</summary>
    private (string Declaring, Sig Signature) Declaration(IlMethod method) => method switch
    {
        IlMethodDef def => (Key(def.DeclaringType), SigOf(def.Signature, [])),
        IlMethodRef reference => (Key(reference.DeclaringType),
            SigOf(reference.Signature, reference.DeclaringType is IlGenericInstanceType g ? [.. g.Arguments.Select(Key)] : [])),
        _ => throw new IlModelException($"{method} is no method a MethodImpl row can name as its declaration (ECMA-335 II.22.27)"),
    };

    /// <summary>A signature as its key states it: its generic arity, its parameter types and its return type.</summary>
    private readonly record struct Sig(int Arity, string Parameters, string Return)
    {
        public string Key => ReferencedTypeShapes.SignatureKey(Arity, Parameters.Length == 0 ? [] : [Parameters], Return);
    }

    private Sig SigOf(IlMethodSignature signature, ImmutableArray<string> arguments) =>
        new(signature.GenericArity, Substitute(string.Join(",", signature.Parameters.Select(Key)), arguments, "a declaration"),
            Substitute(Key(signature.ReturnType), arguments, "a declaration"));

    // ── canonical text ───────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>The canonical text of <paramref name="type"/>, as <see cref="ReferencedTypeShapes"/> states a referenced assembly's: a type of this module is named in
    /// the module's assembly.</summary>
    private string Key(IlType type) => type switch
    {
        IlPrimitiveType p => p.Kind switch
        {
            IlPrimitive.Void => "void",
            IlPrimitive.Boolean => "bool",
            IlPrimitive.Char => "char",
            IlPrimitive.SByte => "i1",
            IlPrimitive.Byte => "u1",
            IlPrimitive.Int16 => "i2",
            IlPrimitive.UInt16 => "u2",
            IlPrimitive.Int32 => "i4",
            IlPrimitive.UInt32 => "u4",
            IlPrimitive.Int64 => "i8",
            IlPrimitive.UInt64 => "u8",
            IlPrimitive.Single => "r4",
            IlPrimitive.Double => "r8",
            IlPrimitive.String => "string",
            IlPrimitive.Object => "object",
            IlPrimitive.IntPtr => "i",
            IlPrimitive.UIntPtr => "u",
            _ => throw new IlModelException($"no canonical text for the built-in type {p}"),
        },
        IlTypeDef def => _definedKeys.TryGetValue(def, out string? key) ? key : _definedKeys[def] = "[" + _module.AssemblyName + "]" + def.FullName,
        IlTypeRef reference => "[" + reference.Assembly.Name + "]" + reference.FullName,
        IlGenericInstanceType instance => Key(instance.Definition) + "<" + string.Join(",", instance.Arguments.Select(Key)) + ">",
        IlArrayType array => Key(array.Element) + "[]",
        IlByRefType byRef => Key(byRef.Element) + "&",
        IlGenericParameterType parameter => (parameter.OfMethodDefinition ? "!!" : "!") + parameter.Index,
        IlModifiedType modified => Key(modified.Element) + (modified.Required ? " modreq(" : " modopt(") + Key(modified.Modifier) + ")",
        _ => throw new IlModelException($"no canonical text for {type} ({type.GetType().Name})"),
    };

    /// <summary>The assembly, full name and type arguments of the named type <paramref name="key"/> states; a built-in type is the core library's.</summary>
    private (string Assembly, string FullName, ImmutableArray<string> Arguments) Split(string key)
    {
        string? builtIn = key switch
        {
            "object" => "Object", "string" => "String", "bool" => "Boolean", "char" => "Char", "i1" => "SByte", "u1" => "Byte", "i2" => "Int16", "u2" => "UInt16",
            "i4" => "Int32", "u4" => "UInt32", "i8" => "Int64", "u8" => "UInt64", "r4" => "Single", "r8" => "Double", "i" => "IntPtr", "u" => "UIntPtr", "void" => "Void",
            _ => null,
        };
        if (builtIn is not null)
            return (_module.CoreLibrary?.Name ?? throw new IlModelException($"the module names the built-in type {key} as a class and states no core library"), "System." + builtIn, []);
        int close = key.IndexOf(']', StringComparison.Ordinal);
        if (!key.StartsWith('[') || close < 0) throw new IlModelException($"{key} is no named type, and only a named type is a base class or an interface");
        int open = key.IndexOf('<', close);
        string fullName = open < 0 ? key[(close + 1)..] : key[(close + 1)..open];
        return (key[1..close], fullName, open < 0 ? [] : TopLevel(key[(open + 1)..^1]));
    }

    /// <summary>The comma-separated items of <paramref name="text"/> at nesting depth 0 (a type argument may itself be an instance or carry a modifier).</summary>
    private static ImmutableArray<string> TopLevel(string text)
    {
        var items = ImmutableArray.CreateBuilder<string>();
        int depth = 0, start = 0;
        for (int i = 0; i < text.Length; i++)
            switch (text[i])
            {
                case '<' or '(': depth++; break;
                case '>' or ')': depth--; break;
                case ',' when depth == 0:
                    items.Add(text[start..i]);
                    start = i + 1;
                    break;
            }
        items.Add(text[start..]);
        return items.ToImmutable();
    }

    /// <summary><paramref name="text"/> with each type parameter <c>!n</c> of its type replaced by <paramref name="arguments"/>[n] (a method's <c>!!n</c> is kept).</summary>
    private static string Substitute(string text, ImmutableArray<string> arguments, string of) =>
        arguments.IsDefaultOrEmpty ? text : TypeParameter().Replace(text, m =>
        {
            int index = int.Parse(m.Groups[1].ValueSpan, System.Globalization.CultureInfo.InvariantCulture);
            return index < arguments.Length ? arguments[index]
                : throw new IlModelException($"{text} names the type parameter !{index} and {of} gives {arguments.Length} type arguments");
        });

    [GeneratedRegex(@"(?<!!)!(\d+)")]
    private static partial Regex TypeParameter();
}
