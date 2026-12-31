// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// The warnings a compilation treats as errors (<c>--warning-as-error</c>) and those it keeps as warnings all the same
/// (<c>--warning-not-as-error</c>, which is the stronger), and the uses of vendor features, which are errors of a strict compilation (<c>--strict</c>) whatever
/// the two options name. A vendor feature is refused here, when everything else is known, and not where it is found, so that the use hides
/// no other fault of the program. A name is one <see cref="WarningSuppression"/> takes, or
/// <see cref="All"/> for every warning. A promoted warning refuses the compilation as an error does, before anything is written.
/// </summary>
public sealed class WarningPromotion
{
    /// <summary>The name that stands for every warning.</summary>
    public const string All = "all";

    /// <summary>No warning is an error.</summary>
    public static WarningPromotion None { get; } = new(false, false, WarningSuppression.None, WarningSuppression.None);

    private readonly bool _strict, _all;
    private readonly WarningSuppression _named, _kept;

    private WarningPromotion(bool strict, bool all, WarningSuppression named, WarningSuppression kept) =>
        (_strict, _all, _named, _kept) = (strict, all, named, kept);

    /// <summary>The promotion of the warnings <paramref name="asErrors"/> names but not of those <paramref name="notAsErrors"/> does, in a compilation
    /// of <paramref name="edition"/>.</summary>
    /// <exception cref="ArgumentException">A name no diagnostic answers to.</exception>
    public static WarningPromotion Of(IEnumerable<string>? asErrors, IEnumerable<string>? notAsErrors, EditionInfo edition)
    {
        var named = asErrors?.ToList() ?? [];
        bool strict = EditionSeverityPolicy.ForExtension(edition, flagged: true) == DiagnosticSeverity.Error;
        return named.Count == 0 && !strict ? None
            : new WarningPromotion(strict, named.Any(IsAll), WarningSuppression.Of(named.Where(n => !IsAll(n))), WarningSuppression.Of(notAsErrors ?? []));
    }

    /// <summary>Why <paramref name="name"/> names no warning, or null when it does.</summary>
    public static string? Problem(string name) => IsAll(name) ? null : WarningSuppression.Problem(name);

    /// <summary>Whether <paramref name="diagnostic"/> is a warning this compilation refuses.</summary>
    public bool Promotes(Diagnostic diagnostic) =>
        diagnostic.Severity == DiagnosticSeverity.Warning
        && (_strict && diagnostic.Flag is { Kind: EditionFlagKind.Extension }
            || !diagnostic.IsOfTheHost && !_kept.Mutes(diagnostic) && (_all || _named.Mutes(diagnostic)));

    /// <summary><paramref name="diagnostics"/> with each promoted warning as the error it is to this compilation.</summary>
    public IReadOnlyList<Diagnostic> Applied(IReadOnlyList<Diagnostic> diagnostics) =>
        diagnostics.Any(Promotes)
            ? [.. diagnostics.Select(d => Promotes(d) ? d with { Severity = DiagnosticSeverity.Error } : d)]
            : diagnostics;

    private static bool IsAll(string name) => string.Equals(name, All, StringComparison.OrdinalIgnoreCase);   // not a COBOL word: a command-line option value
}
