// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>⛔ THE NAME OF A CLASS'S OR AN INTERFACE'S TYPE, AS METADATA NAMES IT: its simple name and the module that declares it, two facts and never one text (kb/Work PB6338). How a
/// back end refers to it (C#: <c>global::Cobol.@class.LEDGER</c>; IL: a TypeRef) is that back end's. A CLR name is no COBOL word, so it is compared ordinally and has a type of its own, never a
/// string (docs/rearchitecture/DESIGN-listing.md section 6.7.2).</summary>
public readonly record struct ClrTypeName
{
    public ClrTypeName(string name, ModuleNamespace? module = null)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(name);
        (Name, Module) = (name, module);
    }

    /// <summary>The simple name (<c>LEDGER</c>).</summary>
    public string Name { get; }

    /// <summary>The namespace of the module that declares the type when it is not this one: an imported class's module (DESIGN-external-repository §10.1), or
    /// <see cref="ModuleNamespace.Runtime"/> for a type the runtime declares (§2023:16.1). Null for a type of this module, and for one it names through an alias (an expansion that
    /// lives in another assembly, <see cref="ExpansionType"/>).</summary>
    public ModuleNamespace? Module { get; }

    /// <summary>The full name metadata gives the type: qualified for a type of another module.</summary>
    public string FullName => Module is null ? Name : $"{Module.ClrName}.{Name}";

    /// <summary>The type of the name <paramref name="prefix"/> + <see cref="Name"/> beside this one, in the same namespace: how the families of <see cref="NamingConvention"/> name a class's
    /// other types.</summary>
    public ClrTypeName Sibling(string prefix) => new(prefix + Name, Module);

    public override string ToString() => FullName;
}
