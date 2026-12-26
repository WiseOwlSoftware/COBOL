// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The name-resolution scope of one lookup: <see cref="Program"/> for program/object-level
/// code, or a METHOD scope carrying the method's own name overlay (ISO §2023:11.7.4 GR5, method-local names shadow
/// object/program names and are invisible to sibling methods). The scope is an explicit parameter of every
/// <c>SymbolTable</c> lookup, so which names a lookup sees is data.</summary>
public readonly record struct Scope(OoMethodDataScope? Method)
{
    /// <summary>The program/object-level scope (no method overlay).</summary>
    public static Scope Program => new((OoMethodDataScope?)null);
}
