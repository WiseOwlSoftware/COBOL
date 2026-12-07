// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Backend.Cil.Catalog;

/// <summary>
/// A TYPE of the generated catalogue <see cref="RuntimeMembers"/> (kb/Work PB6850): the canonical signature text of the type's
/// definition (<c>~[System.Runtime]System.Int128</c>; a generic definition has no arguments:
/// <c>[System.Runtime]System.Func`2</c>), which <see cref="ReferenceImporter"/> turns into the seam's reference. The grammar is
/// <c>CatalogSignature</c>'s (the generator's text writer) and <see cref="SignatureReader"/>'s.
/// </summary>
internal readonly record struct TypeEntry(string Signature)
{
    /// <summary>The type's namespace-qualified name, as <c>Type.FullName</c> spells it (<c>Ns.Outer+Inner</c>).</summary>
    public string FullName
    {
        get
        {
            string text = Signature[(Signature.IndexOf(']') + 1)..];
            return text.Replace("~", "", StringComparison.Ordinal);
        }
    }

    /// <summary>The simple name of the assembly that defines the type.</summary>
    public string Assembly => Signature[(Signature.IndexOf('[') + 1)..Signature.IndexOf(']')];

    /// <inheritdoc/>
    public override string ToString() => Signature;
}

/// <summary>One declared parameter of a catalogued method: its name (a lowering that supplies arguments by name states it) and
/// the default value the library declares, when it declares one.</summary>
internal readonly record struct ParameterEntry(string Name, bool HasDefault = false, object? Default = null);

/// <summary>
/// A METHOD, CONSTRUCTOR OR FIELD of the generated catalogue <see cref="RuntimeMembers"/> (kb/Work PB6850): its canonical
/// signature text (the member's declaring type, name, parameter and return types, custom modifiers) and its parameters'
/// names and defaults. A lowering names a member only through one of these; it is never a reflection object.
/// </summary>
internal sealed record MemberEntry(string Signature, ImmutableArray<ParameterEntry> Parameters)
{
    /// <summary>The member's name (<c>.ctor</c> for a constructor): the text between <c>::</c> and the parameter list, the arity or the field's type.</summary>
    public string Name
    {
        get
        {
            int start = Signature.IndexOf("::", StringComparison.Ordinal) + 2;
            int end = Signature.IndexOfAny(['(', '`', ':'], start);
            return Signature[start..end];
        }
    }

    /// <summary>The declaring type's definition: the signature text before <c>::</c>, without the leading <c>static</c>, <c>instance</c> or <c>field</c> words.</summary>
    public TypeEntry Declaring
    {
        get
        {
            int end = Signature.IndexOf("::", StringComparison.Ordinal);
            int start = Signature.LastIndexOf(' ', end) + 1;
            return new TypeEntry(Signature[start..end]);
        }
    }

    /// <inheritdoc/>
    public override string ToString() => Signature;
}
