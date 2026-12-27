// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The program-pointer carrier (ISO §2023:13.18.60.4 GR24 / §2023:8.5.2.15): "may contain the address of a
/// program … For a COBOL program, the address is for an outermost program." GR24 leaves alignment, size, and
/// representation implementor-defined, this implementation's representation is the outermost program's
/// externalized identity (its per-run-unit-unique PROGRAM-ID name, §2023:8.4.6.3 SR3), resolved and activated
/// through the one run-unit <see cref="ProgramTable"/> by its outermost table (never a second lookup path), and never
/// re-resolved through the activator's scope as a CALL by name is: the address is the outermost program's. The default value is the predefined NULL program address (§2023:8.4.3.10
/// GR3, "guaranteed not to represent the address of any program": no program has a null name).
/// </summary>
/// <param name="Name">The program's externalized name, or null for the address NULL.</param>
[GeneratedCodeCallable]
public readonly record struct ProgramPointer(string? Name)
{
    /// <summary>The NULL program address (ISO §2023:8.4.3.10.4 GR3).</summary>
    [GeneratedCodeCallable]
    public static readonly ProgramPointer Null = default;

    /// <summary>True when this pointer holds the NULL program address.</summary>
    public bool IsNull => Name is null;

    /// <summary>Pointer equality (ISO §2023:8.8.4.2.16, two program-pointers are equal when they identify the same
    /// program, or are both NULL). Program-name identity is case-insensitive (§2023:8.3.2.2).</summary>
    /// <param name="a">One pointer.</param>
    /// <param name="b">The other pointer.</param>
    [GeneratedCodeCallable]
    public static bool SameTarget(ProgramPointer a, ProgramPointer b) =>
        ExternalizedNames.Same(a.Name, b.Name);
}
