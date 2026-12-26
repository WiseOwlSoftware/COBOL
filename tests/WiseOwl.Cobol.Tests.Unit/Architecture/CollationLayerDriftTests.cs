// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Mono.Cecil;
using Mono.Cecil.Cil;
using WiseOwl.Cobol.Runtime.Collation;
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Architecture;

/// <summary>
/// THE COLLATION LAYERS DEPEND ONE WAY (docs/rearchitecture/DESIGN-architecture-review.md §8.1): the locale layer selects over the
/// CLDR layer, which builds over the table and collator core. The compiled runtime is read, method bodies included, so a
/// dependency a signature does not show is one too.
/// </summary>
public sealed class CollationLayerDriftTests
{
    private const string Core = "WiseOwl.Cobol.Runtime.Collation";
    private const string Cldr = Core + ".Cldr";
    private const string Locale = Core + ".Locale";

    [Theory]
    [InlineData(Core, Cldr)]
    [InlineData(Core, Locale)]
    [InlineData(Cldr, Locale)]
    public void ALowerLayer_NamesNoTypeOfAHigherOne(string lower, string higher) => Assert.Empty(Edges(lower, higher));

    /// <summary>The reading finds the dependencies that are there: the locale layer's, on both layers below it.</summary>
    [Fact]
    public void TheReading_FindsTheLocaleLayersDependencies()
    {
        Assert.Contains($"{nameof(TailoringSearch)} -> {nameof(CldrLocaleLoader)}", Edges(Locale, Cldr));
        Assert.Contains($"{nameof(TailoringSearch)} -> {nameof(TailoringRules)}", Edges(Locale, Core));
    }

    private static SortedSet<string> Edges(string from, string to)
    {
        using var module = ModuleDefinition.ReadModule(typeof(CollationTable).Assembly.Location);
        var edges = new SortedSet<string>(StringComparer.Ordinal);
        foreach (var outer in module.Types.Where(t => t.Namespace == from))
            foreach (var named in WithNested(outer).SelectMany(TypesNamedBy).SelectMany(Parts))
                if (Outermost(named) is var target && target.Namespace == to) edges.Add($"{outer.Name} -> {target.Name}");
        return edges;
    }

    private static IEnumerable<TypeDefinition> WithNested(TypeDefinition type) => type.NestedTypes.SelectMany(WithNested).Prepend(type);

    private static IEnumerable<TypeReference?> TypesNamedBy(TypeDefinition type)
    {
        yield return type.BaseType;
        foreach (var i in type.Interfaces) yield return i.InterfaceType;
        foreach (var f in type.Fields) yield return f.FieldType;
        foreach (var m in type.Methods)
        {
            foreach (var t in Signature(m)) yield return t;
            if (!m.HasBody) continue;
            foreach (var v in m.Body.Variables) yield return v.VariableType;
            foreach (var h in m.Body.ExceptionHandlers) yield return h.CatchType;
            foreach (Instruction instruction in m.Body.Instructions)
                switch (instruction.Operand)
                {
                    case TypeReference t: yield return t; break;
                    case FieldReference f: yield return f.DeclaringType; yield return f.FieldType; break;
                    case MethodReference called:
                        yield return called.DeclaringType;
                        foreach (var t in Signature(called)) yield return t;
                        if (called is GenericInstanceMethod generic)
                            foreach (var t in generic.GenericArguments) yield return t;
                        break;
                }
        }
    }

    private static IEnumerable<TypeReference> Signature(MethodReference method) => method.Parameters.Select(p => p.ParameterType).Prepend(method.ReturnType);

    /// <summary>A constructed type's own parts: the element of an array or a by-reference type, a generic type and its arguments.</summary>
    private static IEnumerable<TypeReference> Parts(TypeReference? type) => type switch
    {
        null => [],
        GenericInstanceType generic => generic.GenericArguments.SelectMany(Parts).Prepend(generic.ElementType),
        TypeSpecification constructed => Parts(constructed.ElementType),
        _ => [type],
    };

    private static TypeReference Outermost(TypeReference type)
    {
        while (type.DeclaringType is { } outer) type = outer;
        return type;
    }
}
