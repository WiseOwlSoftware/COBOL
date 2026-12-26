// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>The transfer into a screen item: the statements of the MOVE rules (§2023:14.9.1.4 GR13, §2023:14.9.11.4 GR13), run in order,
/// and the item whose characters are then the device form (the characters the screen field shows).</summary>
/// <param name="Steps">The MOVE into the conceptual item and, for a numeric or numeric-edited item, the MOVE to the device item.</param>
/// <param name="DeviceForm">The item that holds the device form afterwards.</param>
public sealed record ScreenLoad(IReadOnlyList<BoundStatement> Steps, Place DeviceForm)
{
    /// <summary>For a numeric-edited item, the item that holds the numeric form of the value after <see cref="Steps"/>: the
    /// characters that stand for a field the operator did not change, since the edited characters of
    /// <see cref="DeviceForm"/> need not be an argument of NUMVAL-C. Null for every other item.</summary>
    public Place? NumericForm { get; init; }
}
