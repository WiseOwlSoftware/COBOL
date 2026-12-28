// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The declarations of one kind that one program offers for a question that names none (which files have a LINAGE clause), and through <paramref name="Outer"/> those of the nearest program
/// round it that offers any: a program that offers none is in no chain.</summary>
internal sealed record GlobalTier<T>(IReadOnlyList<T> Members, GlobalTier<T>? Outer)
{
    /// <summary>What the programs contained in one that declares <paramref name="members"/> are offered, <paramref name="outer"/> being what that program itself is.</summary>
    internal static GlobalTier<T>? Over(GlobalTier<T>? outer, IEnumerable<T> members) => members.ToList() is { Count: > 0 } own ? new(own, outer) : outer;

    /// <summary>Every declaration, the nearest program's first.</summary>
    internal static IEnumerable<T> All(GlobalTier<T>? nearest)
    {
        for (var tier = nearest; tier is not null; tier = tier.Outer)
            foreach (var member in tier.Members) yield return member;
    }
}
