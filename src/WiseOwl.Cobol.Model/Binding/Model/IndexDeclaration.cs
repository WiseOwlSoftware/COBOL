// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>One index-name declaration: the identity an index-name reference resolves to.
/// §2023:14.9.39.4 GR1 associates an index-name with the table whose OCCURS clause's INDEXED BY phrase specifies it, and
/// §2023:8.4.2.2.3 SR6 qualifies it through that table: "The qualification of an index-name may include the name of the
/// table with which the index-name is associated, as well as any name by which that table may be qualified." So
/// the declaration is the pair (name, table), and it owns its own cell. Every bound node and position that reads or stores the
/// cell carries the declaration.
/// <para>It is not keyed by spelling: two tables that each declare <c>INDEXED BY IX</c> get two cells, a written
/// <c>IX</c> is then ambiguous (§2023:8.4.2.2.3 SR1), and the SR6 form <c>IX OF EA</c> disambiguates it. A TYPE
/// referenced twice clones one index-name onto two tables, and each clone has its own cell.</para></summary>
/// <param name="Name">The index-name as declared (compared case-insensitively, §2023:8.1.3.2 GR3a).</param>
/// <param name="Table">The OCCURS entry whose INDEXED BY phrase declares it: the first qualifier SR6 admits.</param>
/// <param name="Cell">The CLR name of the <c>long</c> member that holds the occurrence number, or the name an OO method's own local for it starts from.</param>
public sealed record IndexDeclaration(string Name, DataItem Table, string Cell)
{
    /// <summary><see cref="Name"/> as the declaring token wrote it, which a listing prints; null when the word is written as it is
    /// spelled.</summary>
    public string? WrittenName { get; init; }

    /// <summary>The name a diagnostic prints: <see cref="WrittenName"/> when the declaring token wrote the word otherwise than its
    /// comparison spelling <see cref="Name"/> (a 2002 stand-in), else <see cref="Name"/>.</summary>
    public string DisplayName => WrittenName ?? Name;

    /// <summary>Every index-name declaration under <paramref name="root"/> (its subtree's <c>INDEXED BY</c> declarations, each
    /// with its own cell). The one subtree walk every cell router, bridge and emitter reads; a model query, so
    /// a backend asks it without the binder.</summary>
    public static IEnumerable<IndexDeclaration> Under(DataItem root)
    {
        // SelfAndDescendantsOf, not a recursive iterator.
        foreach (var item in RecordTree.SelfAndDescendantsOf(root))
            foreach (var d in item.Indexes) yield return d;
    }
}
