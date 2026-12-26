// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The catalog's argument column (<see cref="IntrinsicSig.Arguments"/>) read as a population: the schema of every function that has
/// one, by function, for the drift tests that hold all of them to the text of the standard.</summary>
internal static class ScreenedSchemas
{
    public static IReadOnlyDictionary<IntrinsicFunction, ArgSchema> ByFunction { get; } =
        IntrinsicCatalog.All.Where(sig => sig.Schema is not null).ToDictionary(sig => sig.Id, sig => sig.Schema!);
}
