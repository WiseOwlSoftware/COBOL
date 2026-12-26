// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>What a function's catalog row says of its arguments (<see cref="IntrinsicSig.Arguments"/>): the class screen its argument rules
/// give, or why they give none.</summary>
public closed record ArgumentRule
{
    /// <summary>The argument rule names a class for a position: the function's schema.</summary>
    public sealed record Screened(ArgSchema Schema) : ArgumentRule;

    /// <summary>The argument rule was read and is no class rule, for <paramref name="Reason"/>.</summary>
    public sealed record Unscreened(string Reason) : ArgumentRule;

    public static implicit operator ArgumentRule(ArgSchema schema) => new Screened(schema);
}
