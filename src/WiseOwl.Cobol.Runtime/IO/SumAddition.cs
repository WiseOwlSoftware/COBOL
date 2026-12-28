// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>One addition of a SUM clause's addend (ISO §2023:13.18.54.4 GR3), as the compiled program states it: the ADD, or for an arithmetic
/// expression the COMPUTE, of the addend's current value into a total at the sum counter's description.</summary>
/// <param name="Total">The total the addend is added into: the number of the addend in a clause of more than one, whose addends are "summed separately"
/// (§2023:13.18.54.4 GR9), or -1 for the sum counter itself, which is the total of a clause's one addend (GR3) and of every addend at COBOL-85
/// (§1985:XIII.3.19.4 GR9, "adds each individual addend into the sum counter").</param>
/// <param name="Add">The addition: the total before it in, unscaled at the counter's scale, and the total after it out.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct SumAddition([property: GeneratedCodeCallable] int Total, [property: GeneratedCodeCallable] Func<Int128, Int128> Add);
