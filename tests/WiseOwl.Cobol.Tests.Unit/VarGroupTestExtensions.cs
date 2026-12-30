// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>What the tests assert of a <see cref="CobolVarGroup"/> carrier's components.</summary>
internal static class VarGroupTestExtensions
{
    /// <summary>Each component's content, in order: what the tests compare with the values they compute.</summary>
    internal static string[] Contents(this CobolVarGroup v) => [.. v.Components.Select(static c => c.Content)];
}
