// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE KEY A DECLARED TYPE IS FOUND BY, AND THE ONE RULE A NAME OF THE TREE FINDS IT BY (kb/Work PB7251, PB7815; DESIGN-emit-tree.md section 6). A declared type's key is its
/// qualified name, <c>Outer.Inner</c>. A <see cref="ModuleType"/> is read as C# reads a type name (ECMA-334 clause 7.8): from the innermost enclosing type outward, then at the module's top
/// level. So the record struct a data description declares for a group (<c>_T_&lt;uid&gt;</c>, <c>RecordStructEmitter</c>) is named by its simple name wherever it is in scope, a contained
/// program's class included, and each copy of a superclass's definitions (<c>ClassUnitEmitter.EmitCopy</c>) declares the structs of that class again and finds its own.
/// The checker (<c>DeclaredTypes</c>) and the IL emitter (<c>IlReferences.Enter</c>) read both from here.
/// </summary>
public static class ModuleTypeKeys
{
    /// <summary>The key of <paramref name="type"/> declared inside the type whose key is <paramref name="outerKey"/> (null at the module's top level).</summary>
    public static string Of(TypeDecl type, string? outerKey) => outerKey is null ? type.Name : outerKey + "." + type.Name;

    /// <summary>The key of the type <paramref name="name"/> names inside the type whose key is <paramref name="scope"/> (null outside every type), among the keys
    /// <paramref name="declared"/> holds; <paramref name="name"/> itself when no enclosing type declares it.</summary>
    public static string Resolve(string name, string? scope, Func<string, bool> declared)
    {
        for (string? at = scope; at is not null; at = Enclosing(at))
            if (declared(at + "." + name)) return at + "." + name;
        return name;
    }

    /// <summary>The key of the type the type whose key is <paramref name="key"/> is nested in, or null for a type of the module's top level.</summary>
    public static string? Enclosing(string key) => key.LastIndexOf('.') is >= 0 and var dot ? key[..dot] : null;
}
