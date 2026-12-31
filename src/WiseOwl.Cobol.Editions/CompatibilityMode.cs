// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// Whose programs a compilation accepts beyond the standard's rules (the CLI's <c>--compat</c>, spelled by <see cref="ClosedSetOption{TEnum}"/>).
/// A mode turns each refusal that a row of <see cref="RelaxedRules"/> names into a warning; it adds no word, changes no meaning of a program the
/// standard accepts, and is independent of the edition and of <c>--permissive</c>, which is about what a later edition removed.
/// </summary>
public enum CompatibilityMode
{
    /// <summary>The standard's rules, each one enforced. The default.</summary>
    None,

    /// <summary>The rules GnuCOBOL's default mode does not enforce are warnings, and the program does what GnuCOBOL 3.2 makes of it.</summary>
    GnuCobol,
}
