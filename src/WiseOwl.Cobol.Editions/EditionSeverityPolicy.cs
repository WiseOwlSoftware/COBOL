// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// The single severity decision for edition gating and for the relaxed rules of a compatibility mode. Every
/// removed / reserved / obsolete / not-yet-introduced emit site asks here, never a local
/// <c>if (permissive)</c>. Because it is stated once, the binder, the validator and the frontend preprocessor
/// gates share one policy.
/// </summary>
public static class EditionSeverityPolicy
{
    /// <summary>The severity for a construct's availability verdict at the targeted edition:
    /// <list type="bullet">
    /// <item><see cref="ConstructAvailability.NotYetIntroduced"/> ⇒ <see cref="DiagnosticSeverity.Error"/> on both
    /// axes, the edition has no semantics for a construct newer than itself.</item>
    /// <item><see cref="ConstructAvailability.Removed"/> ⇒ error when strict, warning when
    /// <see cref="EditionInfo.Permissive"/> (the migration mode preserves the pre-removal semantics).</item>
    /// <item><see cref="ConstructAvailability.Obsolete"/> and <see cref="ConstructAvailability.Archaic"/> ⇒
    /// <see cref="DiagnosticSeverity.Warning"/> always, the element is still conforming.</item>
    /// </list></summary>
    public static DiagnosticSeverity For(ConstructAvailability verdict, EditionInfo edition) => verdict switch
    {
        ConstructAvailability.NotYetIntroduced => DiagnosticSeverity.Error,
        ConstructAvailability.Removed => edition.Permissive ? DiagnosticSeverity.Warning : DiagnosticSeverity.Error,
        ConstructAvailability.Obsolete or ConstructAvailability.Archaic => DiagnosticSeverity.Warning,
        _ => DiagnosticSeverity.Warning,
    };

    /// <summary>The severity of the refusal <paramref name="rule"/> describes: an error, and a warning in the compatibility mode that
    /// accepts what it refuses (<see cref="EditionInfo.Relaxes"/>). A refusal no register row names is an error in every mode.</summary>
    public static DiagnosticSeverity For(RelaxedRule? rule, EditionInfo edition) =>
        rule is not null && edition.Relaxes(rule) ? DiagnosticSeverity.Warning : DiagnosticSeverity.Error;

    /// <summary>The words of that report: the refusal's own, and where it is only a warning what the program then does.</summary>
    public static string Words(RelaxedRule? rule, EditionInfo edition, string refusal) =>
        rule is not null && edition.Relaxes(rule)
            ? $"{refusal.TrimEnd().TrimEnd('.')}. Accepted under --compat {ClosedSetOption<CompatibilityMode>.SpellingOf(edition.Compatibility)}: {rule.Effect}"
            : refusal;
}
