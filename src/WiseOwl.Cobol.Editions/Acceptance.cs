// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// What a compilation accepts beyond the standard of its edition: the one scale the options <c>--strict</c> and <c>--permissive</c> name a step of.
/// A program the standard accepts is accepted at every step and means the same at each. What each step makes of a use is
/// <see cref="EditionSeverityPolicy"/>'s answer alone.
/// </summary>
public enum Acceptance
{
    /// <summary>No option: vendor features, and the relaxed rules whose source has one reading (<see cref="RelaxedRuleClass.Clear"/>), each use of a
    /// relaxed rule with its warning.</summary>
    Default,

    /// <summary><c>--strict</c>: each nonstandard use is an error, a vendor feature, a relaxed rule and a removed construct alike.</summary>
    Strict,

    /// <summary><c>--permissive</c>: the relaxed rules that can hide a mistake too, and the constructs the edition removed, each with a warning.</summary>
    Permissive,
}
