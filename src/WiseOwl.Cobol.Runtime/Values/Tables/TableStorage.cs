// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values.Tables;

/// <summary>The storage a dynamic-capacity table of a formal parameter lies over when its argument holds the same occurrences in another form
/// (ISO §2023:14.2.3 GR8 for two tables that correspond, §2023:8.5.1.12.3). <see cref="CobolDynTable{T}"/> keeps the occurrences; this says where
/// the content of each one is.</summary>
internal abstract class TableStorage<T>
{
    /// <summary>The dynamic-capacity table the occurrences belong to, which has the capacity, or null when it does not exist. Asked only when
    /// <see cref="Occurs"/> is null. A <paramref name="receiving"/> reference creates the occurrence the table itself lies in.</summary>
    public virtual CobolDynTable<T>? Table(bool receiving) => null;

    /// <summary>Create the occurrence the fixed table itself lies in, for a receiving reference to an occurrence past its last one
    /// (§2023:8.5.1.9.3). Asked only when <see cref="Occurs"/> is not null.</summary>
    public virtual void Create() { }

    /// <summary>The number of occurrences of the fixed table the formal's table lies over: the capacity it starts with and from then on keeps itself.
    /// Null when the argument has a dynamic-capacity table.</summary>
    public virtual int? Occurs => null;

    /// <summary>Lay <paramref name="element"/>, as the formal's description creates it, over the storage of occurrence
    /// <paramref name="occurrence"/>. One that is <paramref name="created"/> now gives that storage its content.</summary>
    public abstract T Over(int occurrence, T element, bool created);

    /// <summary>Occurrences of a table with a capacity of its own are deleted: <paramref name="elements"/>, from occurrence <paramref name="first"/>
    /// on.</summary>
    public virtual void Deleted(ReadOnlySpan<T> elements, int first) { }
}
