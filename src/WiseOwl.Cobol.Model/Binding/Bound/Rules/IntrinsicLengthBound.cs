// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>Which arguments bound the length of a returned value (<see cref="IntrinsicResultLength.LongestOf"/>).</summary>
public enum IntrinsicLengthBound
{
    /// <summary>None: the definition bounds it by no argument.</summary>
    None,

    /// <summary>Argument-1.</summary>
    Argument1,

    /// <summary>The longest of the arguments.</summary>
    EveryArgument,
}
