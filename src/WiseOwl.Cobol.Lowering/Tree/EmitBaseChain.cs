// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE WALK OF A DECLARED TYPE'S BASE CHAIN IN THE EMIT TREE (kb/Work PB6848 review round 4; the emit tree's counterpart of <c>OoClassSymbol.Lineage</c>,
/// kb/Work PB6249): every checker rule that looks past a type to its bases (an inherited member, the identity-equality rule, an override, a base cycle) reads it,
/// so cycle safety and the stop rules live here once. Only a class's base is followed: a struct, interface or delegate that declares one is rule D2 and reaches
/// nothing through it.
/// </summary>
internal static class EmitBaseChain
{
    /// <summary><paramref name="type"/>, then each base the module declares for it, nearest first. A non-module base is given and ends the walk; so does an
    /// undeclared module type, a type that is no class, and a type the walk has already given (a cycle, rule D5).</summary>
    public static IEnumerable<EmitType> SelfAndBases(IReadOnlyDictionary<string, TypeDecl> types, EmitType type)
    {
        var seen = new HashSet<string>(StringComparer.Ordinal);
        for (EmitType? t = type; t is not null && (t is not ModuleType m || seen.Add(m.QualifiedName)); t = ClassBase(types, t))
            yield return t;
    }

    /// <summary>The first module type the chain from <paramref name="type"/> reaches a second time, or null when the chain ends.</summary>
    public static string? Cycle(IReadOnlyDictionary<string, TypeDecl> types, EmitType type)
    {
        var seen = new HashSet<string>(StringComparer.Ordinal);
        for (EmitType? t = type; t is ModuleType m; t = ClassBase(types, t))
            if (!seen.Add(m.QualifiedName)) return m.QualifiedName;
        return null;
    }

    private static EmitType? ClassBase(IReadOnlyDictionary<string, TypeDecl> types, EmitType type) =>
        type is ModuleType m && types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.Class ? decl.Base : null;
}
