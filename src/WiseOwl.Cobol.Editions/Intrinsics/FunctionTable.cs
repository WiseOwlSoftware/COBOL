// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions.Intrinsics;

/// <summary>A value of <typeparamref name="T"/> for every intrinsic function. The row function is a switch expression with an arm for every
/// member of <see cref="IntrinsicFunction"/> and no discard arm, so a member without one is CS8509, which fails the build. (A switch
/// expression over an enum that names every member still draws CS8524, for a value that is no member; the row function disables that one
/// warning for itself, and this constructor calls it for the members alone.)</summary>
public sealed class FunctionTable<T>
{
    private readonly T[] _rows;

    public FunctionTable(Func<IntrinsicFunction, T> row) => _rows = [.. Functions.Select(row)];

    /// <summary>Every function, in the order of the members.</summary>
    public static IReadOnlyList<IntrinsicFunction> Functions { get; } = Enum.GetValues<IntrinsicFunction>();

    /// <summary>The row of <paramref name="function"/>.</summary>
    public T this[IntrinsicFunction function] => _rows[(int)function];
}
