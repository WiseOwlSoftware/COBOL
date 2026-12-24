// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>A conversion the module's code makes of an object of another module's type, to a class it inherits from or an interface it implements as the module was compiled. The
/// module's registration states it (<c>ProgramRegistry.Conforms</c>; DESIGN-external-repository §15.4).</summary>
internal readonly record struct ModuleConversion(ModuleType From, ModuleType To);

/// <summary>⛔ THE CONVERSIONS OF OTHER MODULES' OBJECTS THAT REST ON HOW THEIR CLASSES WERE DESCRIBED WHEN THE MODULE WAS COMPILED (ISO §2023:9.3.10, §2023:9.3.11). They
/// are total for that description, so no back end tests one, and an object of a class compiled again without the superclass or interface would pass and have none of the
/// methods called through it.</summary>
internal static class ModuleConversions
{
    /// <summary>Every such conversion under <paramref name="types"/>, each once. A conversion the other way is tested where it is executed, and is none.</summary>
    /// <param name="types">The module's declarations.</param>
    /// <param name="classes">The classes the module names.</param>
    /// <param name="interfaces">The interfaces of other modules it names.</param>
    /// <param name="isOfAnotherModule">Whether the type of a name is of another module.</param>
    public static IReadOnlyList<ModuleConversion> In(IEnumerable<TypeDecl> types, IEnumerable<OoClassSymbol> classes, IEnumerable<OoInterfaceSymbol> interfaces, Func<string, bool> isOfAnotherModule)
    {
        var found = new HashSet<(string From, string To)>();
        void Add(EmitType from, EmitType to)
        {
            if (Module(from) is { } source && Module(to) is { } target && source != target && isOfAnotherModule(source)) found.Add((source, target));
        }
        foreach (var type in types)
            EmitWalk.Walk(type, node =>
            {
                if (node is Conversion { Kind: ConversionKind.Reference } c) Add(c.Operand.Type, c.To);
                else if (node is Call { Receiver: { } receiver } call) Add(receiver.Type, call.Target.Definition.DeclaringType);
                return true;
            });
        if (found.Count == 0) return [];
        var conforming = new Dictionary<string, HashSet<string>>(StringComparer.Ordinal);
        foreach (var c in classes)
        {
            Half(c.ClrName, NamingConvention.ClassInterfaceName, s => s.Implements);
            Half(c.ClrName, NamingConvention.FactoryInterfaceName, s => s.FactoryImplements, NamingConvention.FactoryClassName);
            void Half(string name, Func<string, string> ifaceOf, Func<OoClassSymbol, IEnumerable<OoInterfaceSymbol>> implements, Func<string, string>? half = null)
            {
                half ??= n => n;
                HashSet<string> to = [.. c.Lineage().SelectMany(s => (string[])[half(s.ClrName), ifaceOf(s.ClrName)]),
                    .. c.Lineage().SelectMany(implements).SelectMany(i => i.InheritedClosure(includeSelf: true)).Select(i => i.ClrName)];
                conforming[half(name)] = conforming[ifaceOf(name)] = to;
            }
        }
        foreach (var i in interfaces) conforming[i.ClrName] = [.. i.InheritedClosure(includeSelf: true).Select(a => a.ClrName)];
        return [.. found.Where(f => conforming.TryGetValue(f.From, out var to) && to.Contains(f.To)).OrderBy(f => f.From, StringComparer.Ordinal).ThenBy(f => f.To, StringComparer.Ordinal)
            .Select(f => new ModuleConversion(new ModuleType(f.From), new ModuleType(f.To)))];
    }

    private static string? Module(EmitType type) => type switch
    {
        ModuleType m => m.QualifiedName,
        NullableType { Inner: ModuleType m } => m.QualifiedName,
        _ => null,
    };
}
