// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// The checks of a reference to a member of a type the module declares, as one body states it: a field, method, property or constructor reference resolves to a declared member of that
/// shape (B1), an instance is a value of the member's declaring type, a readonly field is written only by its own type's constructor, and a readonly method writes nothing and calls no
/// mutating member through <c>this</c>. It holds no flow state. A reference into a type the module does not declare is the back ends' to resolve.
/// </summary>
/// <param name="types">The module's declarations, as the body names them.</param>
/// <param name="selfType">The key of the type the body stands in, or null when the body has no instance.</param>
/// <param name="enclosing">The method whose body, or whose local function's or lambda's body, is checked; null when it has none.</param>
/// <param name="isLambda">Whether the body is a lambda's, a method of its own to C#.</param>
/// <param name="report">Reports a message at a node.</param>
internal sealed class ModuleMemberChecks(DeclaredTypes types, string? selfType, MethodDecl? enclosing, bool isLambda, Action<EmitNode, string> report)
{
    /// <summary>The declaration B1 holds a reference into <paramref name="declaring"/> to, or null when it names no module type.</summary>
    public TypeDecl? DeclarationOf(EmitType declaring) =>
        declaring is ModuleType m && types.TryGetValue(m.QualifiedName, out var decl) ? decl : null;

    /// <summary>Whether <paramref name="field"/> is an instance field of the type whose constructor this body is, stored through <c>this</c>: the one store to a
    /// readonly field C# and the CLI allow (CS0191; ECMA-335 II.16.1.2, <c>initonly</c>). A lambda inside the constructor is another method, and may not.</summary>
    public bool OwnConstructorStore(FieldPlace field) =>
        enclosing is { Name: ConstructorDecl.MetadataName } && !isLambda && !field.Field.IsStatic && field.Instance is Load { Place: ThisPlace }
        && field.Field.DeclaringType is ModuleType m && types.KeyOf(m.QualifiedName) == selfType;

    /// <summary>A field reference into a module type names a declared field of its type and staticness, never a constant (a use of a constant is the
    /// <see cref="Constant"/>: a literal field has no storage, ECMA-335 II.16.1.2), and writes no readonly field outside a constructor of its type through <c>this</c>.</summary>
    public void Field(EmitNode at, FieldRef field, bool writes, bool inOwnConstructor = false)
    {
        if (DeclarationOf(field.DeclaringType) is not { } decl) return;
        if (decl.Constants.Any(c => c.Name == field.Name)) { report(at, $"B1: constant '{field.Name}' is read through a field reference (a use of a constant is the Constant)"); return; }
        var declared = decl.Fields.FirstOrDefault(f => f.Name == field.Name);
        if (declared is null) report(at, $"B1: {EmitTypeText.Format(field.DeclaringType)} declares no field '{field.Name}'");
        else if (!EmitTypeText.Same(declared.Type, field.Type) || declared.IsStatic != field.IsStatic)
            report(at, $"B1: field '{field.Name}' is declared {Static(declared.IsStatic)}{EmitTypeText.Format(declared.Type)}, referenced as {Static(field.IsStatic)}{EmitTypeText.Format(field.Type)}");
        else if (writes && declared.IsReadOnly && !inOwnConstructor) report(at, $"B1: readonly field '{field.Name}' is written outside a constructor of its type through this");
    }

    /// <summary>A method reference into a module type names a declared method, or a property's getter, of its exact signature and staticness.</summary>
    public void Method(EmitNode at, MethodRef method)
    {
        if (DeclarationOf(method.DeclaringType) is not { } decl) return;
        // an explicit implementation is no member a body can name: it is reached through its interface
        bool declared = method.GenericArity == 0 && decl.Methods.Where(m => m.ExplicitInterface is null).Concat(decl.Properties.Where(p => p.ExplicitInterface is null).Select(EmitDeclarationChecker.Getter))
            .Concat(decl.AutoProperties.SelectMany(EmitDeclarationChecker.Accessors)).Any(m => m.Name == method.Name
            && m.IsStatic == method.IsStatic && EmitTypeText.Same(m.Return, method.ReturnType) && m.Parameters.Length == method.ParameterTypes.Length
            && m.Parameters.Zip(method.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second)));
        if (!declared)
            report(at, $"B1: {EmitTypeText.Format(method.DeclaringType)} declares no {Static(method.IsStatic)}method {EmitDeclarationChecker.Signature(method.Name, method.ParameterTypes)}:{EmitTypeText.Format(method.ReturnType)}"
                + (method.GenericArity == 0 ? "" : $" of {method.GenericArity} type parameter(s)"));
    }

    /// <summary>A property reference into a module type names a declared get-only property of its type, through the getter the property declares.</summary>
    public void Property(EmitNode at, PropertyRef property)
    {
        if (DeclarationOf(property.DeclaringType) is not { } decl) return;
        if (decl.AutoProperties.FirstOrDefault(p => p.Name == property.Name) is { } auto)
        {
            // an auto-implemented property: its getter and, when the reference states one, its setter, never an init accessor
            bool Accessor(MethodRef? accessor, MethodDecl declared) => accessor is null || (accessor.Name == declared.Name && EmitTypeText.Same(accessor.DeclaringType, property.DeclaringType)
                && accessor.ParameterTypes.Length == declared.Parameters.Length && accessor.ParameterTypes.Zip(declared.Parameters).All(x => EmitTypeText.Same(x.First, x.Second.Type))
                && EmitTypeText.Same(accessor.ReturnType, declared.Return) && accessor.IsStatic == declared.IsStatic && accessor.GenericArity == 0);
            var accessors = EmitDeclarationChecker.Accessors(auto).ToArray();
            if (!EmitTypeText.Same(auto.Type, property.Type) || property.Getter is null || !Accessor(property.Getter, accessors[0]) || !Accessor(property.Setter, accessors[1]) || property.InitOnly)
                report(at, $"B1: property '{property.Name}' is declared auto-implemented {Static(auto.IsStatic)}{EmitTypeText.Format(auto.Type)} with {auto.GetterName} and {auto.SetterName}, and referenced otherwise");
            return;
        }
        var declared = decl.Properties.FirstOrDefault(p => p.ExplicitInterface is null && p.Name == property.Name);
        if (declared is null) { report(at, $"B1: {EmitTypeText.Format(property.DeclaringType)} declares no property '{property.Name}'"); return; }
        bool getterMatches = property.Getter is { } g && g.Name == declared.GetterName && EmitTypeText.Same(g.DeclaringType, property.DeclaringType)
            && g.ParameterTypes.IsEmpty && EmitTypeText.Same(g.ReturnType, declared.Type) && g.IsStatic == declared.IsStatic && g.GenericArity == 0;
        if (!EmitTypeText.Same(declared.Type, property.Type) || !getterMatches || property.Setter is not null || property.InitOnly)
            report(at, $"B1: property '{property.Name}' is declared get-only {Static(declared.IsStatic)}{EmitTypeText.Format(declared.Type)} with getter {declared.GetterName}, and referenced otherwise");
    }

    /// <summary>D20, the body half: a readonly method of a record struct writes nothing through <c>this</c>. A store to (or the address of) <c>this</c> itself,
    /// or an instance field reached from <c>this</c> through instance fields of value type (<c>this.a.b</c> with <c>a</c> a struct), is CS1604 (its address, CS1605); C# reads the
    /// struct's <c>this</c> there as a readonly reference, and a field of a value-typed field is part of that same storage. A field of a reference-typed field is another object's.</summary>
    public void ReadOnlyThisWrite(EmitNode at, EmitPlace place, string what)
    {
        if (enclosing is not { IsReadOnly: true } || isLambda) return;
        if (ThroughThis(place) is { } reached) report(at, $"D20: the readonly method '{enclosing.Name}' {what} {reached} through this");
    }

    /// <summary>The storage of <c>this</c> a place names, as the message spells it, or null when the place is not <c>this</c>'s own storage (see <see cref="ReadOnlyThisWrite"/>).</summary>
    private string? ThroughThis(EmitPlace place) => place switch
    {
        ThisPlace => "this itself",
        FieldPlace { Field: { IsStatic: false } field, Instance: Load { Place: var inner } }
            when inner is ThisPlace || (inner is FieldPlace outer && EmitDeclarationChecker.IsValueType(types, outer.Field.Type) && ThroughThis(inner) is not null)
            => $"the instance field '{field.Name}'",
        _ => null,
    };

    /// <summary>D20, the body half: a readonly method calls through <c>this</c> neither the setter of its type's auto-implemented property (CS1604) nor an instance method of its
    /// type that is not readonly (C# would call it on a defensive copy, CS8656, which no printer of the tree makes); an auto-implemented property's getter is readonly.</summary>
    public void ReadOnlyThisCall(EmitNode at, MethodRef method, EmitExpr? receiver)
    {
        if (enclosing is not { IsReadOnly: true } || isLambda || receiver is not Load { Place: ThisPlace } || method.IsStatic || DeclarationOf(method.DeclaringType) is not { } decl) return;
        if (decl.AutoProperties.Any(p => p.SetterName == method.Name)) report(at, $"D20: the readonly method '{enclosing.Name}' calls the setter {method.Name} through this");
        else if (decl.AutoProperties.Any(p => p.GetterName == method.Name)) return;
        // a get-only property's getter counts as not readonly here: PropertyDecl holds no readonly flag, although the C# printer writes a record struct's instance
        // property as readonly, so this check is stricter than C#
        else if (decl.Methods.Concat(decl.Properties.Where(p => p.ExplicitInterface is null).Select(EmitDeclarationChecker.Getter)).Any(m => m.Name == method.Name && !m.IsStatic && !m.IsReadOnly && m.Parameters.Length == method.ParameterTypes.Length
            && m.Parameters.Zip(method.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second))))
            report(at, $"D20: the readonly method '{enclosing.Name}' calls the instance method {method.Name} through this, which is not readonly");
    }

    /// <summary>B25: a call of a struct's instance method on storage the body may not write (an <c>in</c> parameter, a readonly field outside its constructor, or a field of value type in
    /// one) names a readonly method. C# calls any other method on a copy, which takes what the method stores with it, and the IL back ends call it on the storage itself.</summary>
    public void ReadOnlyStorageCall(EmitNode at, MethodRef method, EmitExpr? receiver, ImmutableArray<ParameterDecl> parameters)
    {
        var place = receiver switch { Load load => load.Place, AddressOf address => address.Place, _ => null };
        if (method.IsStatic || place is null || !EmitDeclarationChecker.IsValueType(types, method.DeclaringType) || ReadOnlyStorage(place, parameters) is not { } storage) return;
        if (!IsReadOnlyMember(method)) report(at, $"B25: the instance method {method.Name} is called on {storage}, and is not readonly");
    }

    private string? ReadOnlyStorage(EmitPlace place, ImmutableArray<ParameterDecl> parameters) => place switch
    {
        ParamPlace p when p.Index >= 0 && p.Index < parameters.Length && parameters[p.Index].RefKind == EmitRefKind.In => $"the in parameter '{p.Name}'",
        FieldPlace f when DeclarationOf(f.Field.DeclaringType)?.Fields.FirstOrDefault(d => d.Name == f.Field.Name) is { IsReadOnly: true } && !OwnConstructorStore(f) => $"the readonly field '{f.Field.Name}'",
        FieldPlace { Instance: Load { Place: var inner } } f when EmitDeclarationChecker.IsValueType(types, f.Field.DeclaringType) => ReadOnlyStorage(inner, parameters),
        _ => null,
    };

    /// <summary>Whether a struct's instance method is readonly: a module type's by its declaration (an auto-implemented property's getter is), a runtime type's by its metadata.</summary>
    private bool IsReadOnlyMember(MethodRef method)
    {
        if (DeclarationOf(method.DeclaringType) is { } decl)
            return decl.AutoProperties.Any(p => p.GetterName == method.Name)
                || decl.Methods.Any(m => m.Name == method.Name && m.IsReadOnly && m.Parameters.Length == method.ParameterTypes.Length
                    && m.Parameters.Zip(method.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second)));
        return RuntimeInterfaceMembers.IsReadOnlyMember(method);
    }

    /// <summary>A constructor of a module type is one it declares (<see cref="ConstructorDecl"/>, by its parameter types), or, when it declares none, the parameterless one C# gives
    /// a class or a record struct; a static class has none.</summary>
    public void Ctor(EmitNode at, CtorRef ctor)
    {
        if (DeclarationOf(ctor.DeclaringType) is not { } decl) return;
        var declared = decl.Constructors;
        bool exists = decl.Kind != TypeDeclKind.StaticClass && (declared.IsEmpty
            ? ctor.ParameterTypes.IsEmpty
            : declared.Any(c => c.Parameters.Length == ctor.ParameterTypes.Length && c.Parameters.Zip(ctor.ParameterTypes).All(x => EmitTypeText.Same(x.First.SignatureType, x.Second))));
        if (!exists)
            report(at, $"B1: {EmitTypeText.Format(ctor.DeclaringType)} has no constructor ({string.Join(", ", ctor.ParameterTypes.Select(t => EmitTypeText.Format(t)))}): a type has the constructors it declares, a sealed class or record struct that declares none the parameterless one, a static class none");
    }

    private static string Static(bool isStatic) => isStatic ? "static " : "";

    /// <summary>A receiver or a field's instance (or a by-ref to one) is a value of the member's declaring type, or of a type that converts to it.</summary>
    public void Instance(EmitNode at, EmitType actual, EmitType declaring, string what)
    {
        // an array is a System.Array (ECMA-335 I.8.9.1): its Clone, Length and the like are the base class's
        if (EmitTypeText.Unref(actual) is ArrayType && declaring is RuntimeType { Type: { Namespace: "System", Name: "Array" } }) return;
        // a module class's instance is an instance of each class it derives from and each interface it implements (an OO class half calls the
        // members it inherits, ECMA-335 III.4.2 callvirt on an object of a derived type); a class the module only names is Roslyn's to read
        var instance = EmitTypeText.Unref(actual) is NullableType { Inner: var annotated } ? annotated : EmitTypeText.Unref(actual);
        if (instance is ModuleType && EmitDeclarationChecker.ConvertsByReference(types, instance, declaring) != false) return;
        if (!EmitTypeText.Same(EmitTypeText.Unref(actual), declaring)) report(at, $"{what} is {EmitTypeText.Format(actual)}, expected {EmitTypeText.Format(declaring)}");
    }
}
