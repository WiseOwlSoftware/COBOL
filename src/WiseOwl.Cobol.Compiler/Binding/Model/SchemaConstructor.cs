// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Reflection;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE POSITIONAL HALF OF THE REPOSITORY SCHEMA, READ FROM ITS ONE STATEMENT (kb/Work PB6295; DESIGN-external-repository §6,
/// §6.2): a schema attribute's single constructor. Each constructor parameter initializes the get-only property of the same name
/// (its first letter upper-cased: <c>externalizedName</c> is <see cref="CobolUnitAttribute.ExternalizedName"/>), so the writer
/// (<c>RepositoryAttributeRenderer</c>) and the reader (<c>RepositoryReader</c>) name a positional argument by that
/// PROPERTY (<c>nameof</c>), and its position comes from here, never from an index literal on either side. A constructor whose
/// parameters are reordered, renamed or retyped therefore moves both halves with it, or fails the compilation that writes the
/// attribute. <c>RepositorySchemaDriftTests</c> holds the name correspondence and that both halves name every parameter; the
/// assembly record, which the runtime's <see cref="RepositoryIndex"/> reads without reflection, is held there by a round trip.
/// <para>It is MODEL knowledge (like the repository records, kb/Work PB4319): the writer is code generation, which may not depend
/// on the binder (DESIGN-architecture-review §8.1), and the reader is the binder; both depend on the model.</para>
/// </summary>
internal sealed class SchemaConstructor
{
    private readonly FrozenDictionary<string, int> _positions;

    private SchemaConstructor(Type attribute)
    {
        Attribute = attribute;
        Parameters = [.. attribute.GetConstructors().Single().GetParameters()];
        _positions = Parameters.ToFrozenDictionary(p => PropertyName(p), p => p.Position, StringComparer.Ordinal);
    }

    /// <summary>The attribute type.</summary>
    public Type Attribute { get; }

    /// <summary>The constructor's parameters, in order.</summary>
    public IReadOnlyList<ParameterInfo> Parameters { get; }

    /// <summary>Every applied schema attribute of <c>WiseOwl.Cobol.Runtime.Repository</c> (sealed, so the two abstract field
    /// bases are not among them), by its simple name: what a metadata reader learns of an attribute it never loads.</summary>
    private static readonly FrozenDictionary<string, SchemaConstructor> s_byName = typeof(CobolRepositoryAttribute).Assembly.GetTypes()
        .Where(t => t.Namespace == typeof(CobolRepositoryAttribute).Namespace && t.IsSealed && typeof(System.Attribute).IsAssignableFrom(t))
        .ToFrozenDictionary(t => t.Name, t => new SchemaConstructor(t), StringComparer.Ordinal);

    /// <summary>The constructor of the schema attribute <paramref name="attribute"/>.</summary>
    public static SchemaConstructor Of(Type attribute) =>
        s_byName.TryGetValue(attribute.Name, out var constructor) && constructor.Attribute == attribute ? constructor
            : throw new InvalidOperationException($"SchemaConstructor: {attribute.FullName} is no applied attribute of the repository schema");

    /// <summary>The constructor of the schema attribute whose simple name is <paramref name="simpleName"/>, or null.</summary>
    public static SchemaConstructor? Named(string simpleName) => s_byName.GetValueOrDefault(simpleName);

    /// <summary>The property a constructor parameter initializes: its name with the first letter upper-cased.</summary>
    public static string PropertyName(ParameterInfo parameter) =>
        string.Concat(char.ToUpperInvariant(parameter.Name![0]).ToString(), parameter.Name.AsSpan(1));

    /// <summary>The position of the constructor argument that initializes <paramref name="property"/>; a property no parameter
    /// initializes is an internal error of the caller.</summary>
    public int PositionOf(string property) =>
        _positions.TryGetValue(property, out int position) ? position
            : throw new InvalidOperationException($"SchemaConstructor: {Attribute.Name} has no constructor parameter for {property}");

    /// <summary>The constructor arguments in constructor order, from <paramref name="written"/>, each value named by the property its
    /// parameter initializes: every parameter exactly once, each value of its parameter's exact CLR type (an enum its own enum, never
    /// its underlying <see cref="int"/>). Anything else is an internal error of the writer, so a schema change it missed fails the
    /// compilation that writes the attribute instead of writing a fact into the wrong argument.</summary>
    public IReadOnlyList<object> Arguments(IReadOnlyList<(string Property, object Value)> written)
    {
        if (written.Count != Parameters.Count)
            throw new InvalidOperationException($"SchemaConstructor: {Attribute.Name} takes {Parameters.Count} constructor argument(s), {written.Count} written");
        var arguments = new object?[Parameters.Count];
        foreach (var (property, value) in written)
        {
            int position = PositionOf(property);
            Type expected = Parameters[position].ParameterType;
            if (arguments[position] is not null)
                throw new InvalidOperationException($"SchemaConstructor: {Attribute.Name}.{property} is written twice");
            if (value.GetType() != expected)
                throw new InvalidOperationException($"SchemaConstructor: {Attribute.Name}.{property} is a {expected.Name}, written as a {value.GetType().Name}");
            arguments[position] = value;
        }
        return arguments!;
    }
}
