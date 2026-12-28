// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What tells a data item from every other item of the compilation group, and with it the class that declares the item's types where other classes name them.</summary>
/// <param name="Number">The number, which the item's generated names end with.</param>
/// <param name="SharedBy">The class of the program that describes the item, when that program contains others: a contained program refers to the item's record struct when the item is global
/// (§2023:13.18.27.4 GR2), and its class stands beside this one. Null for an item no other class of the module can name.</param>
public readonly record struct ItemUid(int Number, string? SharedBy = null)
{
    /// <summary>The number alone, as generated names hold it.</summary>
    public override string ToString() => Number.ToString(System.Globalization.CultureInfo.InvariantCulture);
}
