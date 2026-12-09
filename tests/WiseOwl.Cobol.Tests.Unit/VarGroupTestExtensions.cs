// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What the tests assert of a <see cref="CobolVarGroup"/> carrier's components (kb/Work PB6534).</summary>
internal static class VarGroupTestExtensions
{
    /// <summary>Each component's content, in order: what the tests compare with the values they compute.</summary>
    internal static string[] Contents(this CobolVarGroup v) => [.. v.Components.Select(static c => c.Content)];
}
