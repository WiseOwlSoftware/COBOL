// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>One addition of a SUM clause's addend (ISO §2023:13.18.54.4 GR3), as the compiled program states it: the ADD, or for an arithmetic
/// expression the COMPUTE, of the addend's current value into the sum of that addend, at the sum counter's description.</summary>
/// <param name="Total">The sum the addend is added into: the number of the addend in the clause, whose addends are "summed separately"
/// (§2023:13.18.54.4 GR9), and 0 for every addend at COBOL-85, where the one sum is the counter (§1985:XIII.3.19.4 GR9, "adds each individual addend into the sum counter").</param>
/// <param name="Add">The addition: the sum before it in, unscaled at the counter's scale, and the sum after it out.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct SumAddition([property: GeneratedCodeCallable] int Total, [property: GeneratedCodeCallable] Func<Int128, Int128> Add);
