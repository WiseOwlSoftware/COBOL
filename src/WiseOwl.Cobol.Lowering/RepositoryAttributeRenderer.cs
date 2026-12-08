// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Repository;
using static WiseOwl.Cobol.Lowering.Emit.EmitText;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE C# TEXT SPELLING OF A REPOSITORY ATTRIBUTE (DESIGN-external-repository §6.2, §17.4; kb/Work PB2100, PB6834), for the
/// callers outside a lowering; inside one <see cref="RepositoryAttributeNodes"/> builds the same application as emit-tree nodes, and
/// RepositoryAttributeNodesTests holds the two equal token for token (kb/Work PB6912): each
/// member is the attribute text the Roslyn back end compiles for the <see cref="AttributeApplication"/>s the compiler's
/// <see cref="RepositoryAttributes"/> decides. What is written, what is a presence marker and what is left to its default
/// are that class's, once for every back end; this one only places an application in C# syntax (an attribute list, an
/// <c>assembly:</c> or a <c>return:</c> target) and spells its values (<see cref="CSharp"/>). Every type is
/// <c>global::</c>-qualified like every foreign name in emitted code.
/// </summary>
internal static class RepositoryAttributeRenderer
{
    /// <summary>The module's assembly-level record, written before the module's namespace
    /// (<see cref="RepositoryAttributes.ModuleAttribute"/>).</summary>
    internal static string ModuleRecord(string registrarClrName, IReadOnlyList<RepositoryUnitRow> units, int edition, bool hasSignatures) =>
        $"[assembly: {CSharp(RepositoryAttributes.ModuleAttribute(registrarClrName, units, edition, hasSignatures))}]";

    /// <summary>A unit's <c>[CobolUnit]</c>, written on its host-entry class, its class's type or its interface
    /// (<see cref="RepositoryAttributes.UnitAttribute"/>).</summary>
    internal static string UnitRecord(RepositoryUnitKind kind, string name, string externalizedName, RepositoryRecord? signature) =>
        $"[{CSharp(RepositoryAttributes.UnitAttribute(kind, name, externalizedName, signature))}]";

    /// <summary>A skeleton's <c>[CobolSkeleton]</c> (<see cref="RepositoryAttributes.SkeletonAttribute"/>).</summary>
    internal static string SkeletonRecord(SkeletonRecord s) => $"[{CSharp(RepositoryAttributes.SkeletonAttribute(s))}]";

    /// <summary>A skeleton's <c>[CobolUnit]</c> (<see cref="RepositoryAttributes.SkeletonUnitAttribute"/>).</summary>
    internal static string SkeletonUnitRecord(PublishedSkeleton skeleton, bool signatures) =>
        $"[{CSharp(RepositoryAttributes.SkeletonUnitAttribute(skeleton, signatures))}]";

    /// <summary>A method's <c>[CobolMethod]</c>, written before the CLR method that implements it
    /// (<see cref="RepositoryAttributes.MethodAttribute"/>).</summary>
    internal static string MethodRecord(MethodRecord m) => $"[{CSharp(RepositoryAttributes.MethodAttribute(m))}]";

    /// <summary>The <c>[CobolProperty]</c> of each property of one half (<see cref="RepositoryAttributes.PropertyAttributes"/>).</summary>
    internal static IEnumerable<string> PropertyRecords(ClassRecord c, bool factory) =>
        RepositoryAttributes.PropertyAttributes(c, factory).Select(a => $"[{CSharp(a)}]");

    /// <summary>The record's own tables as the attributes of the unit's host-entry class, one attribute per line
    /// (<see cref="RepositoryAttributes.TableAttributes"/>).</summary>
    internal static IEnumerable<string> TableRecords(RepositoryRecord record) =>
        RepositoryAttributes.TableAttributes(record).Select(a => $"[{CSharp(a)}]");

    /// <summary>The attribute lists of one formal, written before its <c>Call</c> parameter
    /// (<see cref="RepositoryAttributes.FormalAttributes"/>).</summary>
    internal static string FormalRecord(FormalRecord formal) =>
        string.Concat(RepositoryAttributes.FormalAttributes(formal).Select(a => $"[{CSharp(a)}]"));

    /// <summary>The return value's attribute list (<c>[return: CobolReturning, CobolDescription…]</c>), written before the
    /// <c>Call</c> method (<see cref="RepositoryAttributes.ReturningAttributes"/>).</summary>
    internal static string ReturningRecord(DescriptionRecord returning) =>
        $"[return: {string.Join(", ", RepositoryAttributes.ReturningAttributes(returning).Select(CSharp))}]";

    /// <summary>⛔ THE ONE C# SPELLING OF AN ATTRIBUTE APPLICATION: its <c>global::</c>-qualified type, then its constructor
    /// and named arguments, each value spelled by <see cref="Value"/>.</summary>
    internal static string CSharp(AttributeApplication application)
    {
        string type = $"global::{application.Type.FullName}";
        var arguments = application.Arguments.Select(Value).Concat(application.Named.Select(n => $"{n.Key} = {Value(n.Value)}")).ToList();
        return arguments.Count == 0 ? type : $"{type}({string.Join(", ", arguments)})";
    }

    /// <summary>One argument value as C# text: a number, a flag, a string, a character, a member of a persisted enum, or a
    /// one-dimensional array of those (the only values an attribute argument of the schema holds).</summary>
    private static string Value(object value) => value switch
    {
        int number => number.ToString(),
        bool flag => flag ? "true" : "false",
        string text => CsLiteral(text),
        char character => CsCharLiteral(character),
        Enum member => $"global::{member.GetType().FullName}.{member}",
        Array array => $"new {ElementType(array.GetType().GetElementType()!)}[] {{ {string.Join(", ", array.Cast<object>().Select(Value))} }}",
        _ => throw new InvalidOperationException($"RepositoryAttributeRenderer: a {value.GetType().Name} is no attribute argument of the schema"),
    };

    private static string ElementType(Type element) =>
        element == typeof(string) ? "string" : element == typeof(char) ? "char" : element == typeof(bool) ? "bool"
            : element.IsEnum ? $"global::{element.FullName}"
            : throw new InvalidOperationException($"RepositoryAttributeRenderer: {element.Name}[] is no attribute argument of the schema");
}
