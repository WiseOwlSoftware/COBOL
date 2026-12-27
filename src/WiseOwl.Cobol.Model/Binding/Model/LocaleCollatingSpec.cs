// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// A LOCALE-based collating sequence (ISO §2023:12.3.7.2 <c>ALPHABET … IS LOCALE [locale-name-2]</c>; §2023:8.8.4.2.11):
/// the runtime <c>LocaleCollation</c> arm of the one
/// <c>CobolCollation</c> carrier, the derived CLDR/UCA engine for the locale named here or, when
/// <paramref name="Locale"/> is <see cref="LocaleRef.Current"/>, for the locale CURRENT at each use (§2023:12.3.7.4 GR7e: "otherwise by the
/// locale that is current at the time the collating sequence is used at runtime").
/// </summary>
/// <param name="Locale">The one "which locale" operand (<see cref="LocaleRef"/>): <see cref="LocaleRef.Current"/> for the
/// phrase without a locale-name; the SPECIAL-NAMES locale-name (§2023:12.3.7.3 SR24) whose external identification binds
/// the sequence for <c>IS LOCALE locale-name-2</c>, its normalized tag is what the emitted carrier holds, and its
/// availability is decided at use (EC-LOCALE-MISSING).</param>
/// <param name="IncompatibleRule">The rule of the edition in force that sets EC-LOCALE-INCOMPATIBLE for a comparison the sequence does
/// not order, as the run-time message prints it, or null where it is COBOL-2023's, the text the runtime's <c>LocaleCollation</c>
/// already writes: chosen by the binder, which knows the edition, and handed to the carrier's constructor.</param>
/// <param name="MissingRule">The same for EC-LOCALE-MISSING, a named locale that is not available.</param>
public sealed record LocaleCollatingSpec(LocaleRef Locale, string? IncompatibleRule = null, string? MissingRule = null)
{
    /// <summary>The phrase without a locale-name: the locale current at each use.</summary>
    public static LocaleCollatingSpec CurrentLocale { get; } = new(LocaleRef.Current);
}
