// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Screens;

/// <summary>The transfer out of a screen item (§2023:14.9.1.4 GR22).</summary>
/// <param name="Text">The temporary that receives the field's characters.</param>
/// <param name="Steps">COMPUTE of NUMVAL or NUMVAL-C, or the MOVE, over <paramref name="Text"/>.</param>
public sealed record ScreenStore(Place Text, IReadOnlyList<BoundStatement> Steps)
{
    /// <summary>The transfer as a statement with EC-SIZE-TRUNCATION checking runs it, for the COMPUTE of a numeric or numeric-edited
    /// item; null for a MOVE, which has no size error condition.</summary>
    public ScreenSizeChecked? Checked { get; init; }
}
