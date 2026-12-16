// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Repository;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE REPOSITORY SCHEMA HAS ONE WRITER AND ONE READER, AND A READER THAT LOADS NOTHING CAN DECODE IT
/// (DESIGN-external-repository §6, §6.2, §7.4, §15.1, §17.2, §17.3). Two facts a change to the schema could
/// break silently:
/// <list type="bullet">
/// <item>every attribute of <c>WiseOwl.Cobol.Runtime.Repository</c> is applied <c>sealed</c> and not inherited, and every
/// property is a primitive, a <c>string</c>, an <c>int</c>-backed enum or a one-dimensional array of those — never a
/// <c>System.Type</c> (ECMA-335 §II.23.3; a reader decodes it from metadata without loading the assembly, §6);</item>
/// <item>each constructor parameter initializes the get-only property of its name, by which both halves place it
/// (<see cref="SchemaConstructor"/>): the writer places each constructor argument by its property and refuses one the
/// constructor does not take, and the index, which reads the assembly record by position, returns each of its constructor
/// arguments through that property.</item>
/// </list>
/// </summary>
[Trait("Sweep", "tree")]
public sealed class RepositorySchemaDriftTests
{
    private static readonly Type[] Attributes = [.. typeof(CobolRepositoryAttribute).Assembly.GetTypes()
        .Where(t => t.Namespace == typeof(CobolRepositoryAttribute).Namespace && typeof(Attribute).IsAssignableFrom(t))
        .OrderBy(t => t.Name, StringComparer.Ordinal)];

    [Fact]
    public void EverySchemaAttribute_IsSealed_NotInherited_AndTypedForAReaderThatLoadsNothing()
    {
        Assert.True(Attributes.Length >= 10, $"only {Attributes.Length} schema attributes were found — the scan measured nothing");
        // The two abstract classes state the description fields and the formal fields once; neither is applied.
        Assert.Equal([typeof(CobolDescriptionFieldsAttribute), typeof(CobolFormalFieldsAttribute)], Attributes.Where(t => t.IsAbstract));
        foreach (var attribute in Attributes.Where(t => !t.IsAbstract))
        {
            Assert.True(attribute.IsSealed, $"{attribute.Name} is not sealed");
            var usage = attribute.GetCustomAttribute<AttributeUsageAttribute>(inherit: false);
            Assert.True(usage is { Inherited: false }, $"{attribute.Name} does not declare Inherited = false");
            Assert.Single(attribute.GetConstructors());
            foreach (var property in attribute.GetProperties(BindingFlags.Public | BindingFlags.Instance).Where(p => p.Name != nameof(Attribute.TypeId)))
                Assert.True(Encodable(property.PropertyType), $"{attribute.Name}.{property.Name} is a {property.PropertyType.Name}, which a custom-attribute argument cannot hold for a reader that loads nothing");
        }

        static bool Encodable(Type t) =>
            t.IsArray ? t.GetArrayRank() == 1 && Element(t.GetElementType()!) : Element(t);

        static bool Element(Type t) =>
            t.IsEnum ? Enum.GetUnderlyingType(t) == typeof(int)
                : t.IsPrimitive && t != typeof(IntPtr) && t != typeof(UIntPtr) || t == typeof(string);
    }

    [Fact]
    public void EveryConstructorParameter_InitializesTheGetOnlyPropertyOfItsName()
    {
        // The positional half of the schema is stated once, by the constructor: the writer and the reader name each
        // argument by the property it initializes (SchemaConstructor), so that property must exist, of the parameter's type, set by
        // the constructor alone.
        var wrong = new List<string>();
        int parameters = 0;
        foreach (var attribute in Attributes.Where(t => !t.IsAbstract))
            foreach (var parameter in attribute.GetConstructors().Single().GetParameters())
            {
                parameters++;
                string name = SchemaConstructor.PropertyName(parameter);
                var property = attribute.GetProperty(name, BindingFlags.Public | BindingFlags.Instance);
                if (property is null || property.CanWrite || property.PropertyType != parameter.ParameterType)
                    wrong.Add($"{attribute.Name}({parameter.ParameterType.Name} {parameter.Name}) initializes no get-only {parameter.ParameterType.Name} property {name}");
                else if (SchemaConstructor.Of(attribute).PositionOf(name) != parameter.Position)
                    wrong.Add($"{attribute.Name}.{name}: SchemaConstructor places it at {SchemaConstructor.Of(attribute).PositionOf(name)}, the constructor at {parameter.Position}");
            }
        Assert.True(parameters >= 25, $"only {parameters} constructor parameters were checked — the scan measured nothing");
        Assert.True(wrong.Count == 0, string.Join("\n", wrong));
    }

    [Fact]
    public void TheAssemblyRecord_IsReadByTheIndex_AtEveryConstructorParameter()
    {
        // A distinct value per constructor parameter, in the constructor's order: the index must return each through the property
        // of that parameter's name, so a constructor whose arguments move is red here, not a module whose schema version reads
        // as its call ABI.
        var parameters = typeof(CobolRepositoryAttribute).GetConstructors().Single().GetParameters();
        object[] sentinels = [.. parameters.Select(p =>
            p.ParameterType == typeof(int) ? (object)(7001 + p.Position)
                : p.ParameterType == typeof(string) ? $"sentinel-{p.Position}"
                : throw new InvalidOperationException($"CobolRepositoryAttribute({p.ParameterType.Name} {p.Name}): give the round trip a sentinel of that type"))];
        string arguments = string.Join(", ", sentinels.Select(s => s is string text ? $"\"{text}\"" : s.ToString()));
        byte[] image = RepositoryIndexTests.Compile($"[assembly: global::{typeof(CobolRepositoryAttribute).FullName}({arguments})]");

        var outcome = RepositoryIndex.Open(new MemoryStream(image));
        Assert.Equal(RepositoryReadFailure.None, outcome.Failure);
        using RepositoryIndex index = outcome.Index!;
        foreach (var parameter in parameters)
        {
            string name = SchemaConstructor.PropertyName(parameter);
            var property = typeof(RepositoryIndex).GetProperty(name)
                ?? throw new InvalidOperationException($"RepositoryIndex exposes no {name}, the record's constructor argument {parameter.Name}");
            Assert.Equal(sentinels[parameter.Position], property.GetValue(index));
        }
    }

    [Fact]
    public void TheWriter_PlacesEachConstructorArgumentByItsProperty_AndRefusesOneTheConstructorDoesNotTake()
    {
        var constructor = SchemaConstructor.Of(typeof(CobolPrototypeDescriptionAttribute));
        // Written in any order, placed in the constructor's: (prototype, formal, ordinal, parent).
        Assert.Equal([3, 2, 1, 0], constructor.Arguments([
            (nameof(CobolDescriptionFieldsAttribute.Parent), 0), (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1),
            (nameof(CobolPrototypeDescriptionAttribute.Formal), 2), (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3)]));
        // One missing, one doubled, one of another type, one the constructor has no parameter for: each an internal error.
        Assert.Throws<InvalidOperationException>(() => constructor.Arguments([
            (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3), (nameof(CobolPrototypeDescriptionAttribute.Formal), 2),
            (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1)]));
        Assert.Throws<InvalidOperationException>(() => constructor.Arguments([
            (nameof(CobolPrototypeDescriptionAttribute.Prototype), 3), (nameof(CobolPrototypeDescriptionAttribute.Prototype), 2),
            (nameof(CobolDescriptionFieldsAttribute.Ordinal), 1), (nameof(CobolDescriptionFieldsAttribute.Parent), 0)]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolUnitAttribute)).Arguments([
            (nameof(CobolUnitAttribute.Kind), (int)RepositoryUnitKind.Program), (nameof(CobolUnitAttribute.Name), "P"),
            (nameof(CobolUnitAttribute.ExternalizedName), "P")]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolMethodAttribute)).Arguments([
            (nameof(CobolMethodAttribute.Name), "M"), (nameof(CobolMethodAttribute.Override), "M")]));
        Assert.Throws<InvalidOperationException>(() => SchemaConstructor.Of(typeof(CobolDescriptionFieldsAttribute)));
    }
}
