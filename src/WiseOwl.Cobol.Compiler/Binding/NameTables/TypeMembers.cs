// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>What one word names inside type declarations, whose subordinate entries are "part of the type declaration of that type" (§2023:13.18.58.4 GR1) and in no other table: each is a definition of the
/// word §2023:8.4.2.2.1 SR4 counts once a TYPE clause references the type (<see cref="DataItem.ReferencedByTypeClause"/> of its root).</summary>
internal sealed class TypeMembers
{
    /// <summary>The subordinate data items of the word.</summary>
    internal List<DataItem> Items => field ??= [];

    /// <summary>The condition-names of the word.</summary>
    internal List<Condition88> Conditions => field ??= [];

    /// <summary>The tables of a type declaration whose INDEXED BY phrase declares the word.</summary>
    internal List<DataItem> IndexedTables => field ??= [];

    /// <summary>Adds what <paramref name="declaration"/>, a type declaration, declares to the members <paramref name="of"/> keeps for each word.</summary>
    internal static void Collect(DataItem declaration, Func<CobolName, TypeMembers> of)
    {
        CollectConditions(declaration);
        foreach (var member in RecordTree.DescendantsOf(declaration))
        {
            if (member.CobolName is { } name) of(NameKeys.Key(name)).Items.Add(member);
            foreach (var index in member.IndexNames)
                if (of(NameKeys.Key(index)).IndexedTables is var tables && (tables.Count == 0 || !ReferenceEquals(tables[^1], member))) tables.Add(member);
            CollectConditions(member);
        }

        void CollectConditions(DataItem holder)
        {
            foreach (var condition in holder.Own88s) of(NameKeys.Key(condition.Name)).Conditions.Add(condition);
        }
    }
}
