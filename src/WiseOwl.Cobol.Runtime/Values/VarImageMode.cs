// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Values;

/// <summary>
/// How a variable-length group's emitted <c>AsVarImage</c> reads its members, handed to the mapping of a dynamic-capacity table's occurrences as state so the mapping
/// captures nothing: <see cref="Agree"/> is a statement's read, which asks a LINKAGE dynamic-length member to agree with its DYNAMIC LENGTH clause (ISO §2023:14.6.13.2 GR5),
/// and <see cref="ByReference"/> a BY REFERENCE crossing's carrier, which states the element a table creates (<c>VarComponent.Created</c>).
/// </summary>
[GeneratedCodeCallable]
public readonly struct VarImageMode
{
    /// <summary>A statement's read of the group.</summary>
    [GeneratedCodeCallable]
    public readonly bool Agree;

    /// <summary>A BY REFERENCE crossing's carrier.</summary>
    [GeneratedCodeCallable]
    public readonly bool ByReference;

    /// <summary>The mode of a read.</summary>
    /// <param name="agree">The value of <see cref="Agree"/>.</param>
    /// <param name="byReference">The value of <see cref="ByReference"/>.</param>
    [GeneratedCodeCallable]
    public VarImageMode(bool agree, bool byReference)
    {
        Agree = agree;
        ByReference = byReference;
    }
}
