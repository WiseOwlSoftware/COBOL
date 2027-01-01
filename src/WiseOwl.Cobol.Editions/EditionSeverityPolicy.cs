// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// The single severity decision for edition gating, for the relaxed rules and for the vendor features: what each step of
/// <see cref="Acceptance"/> makes of a finding. Every site asks here, never an option. An option never decides whether something is
/// found, only what is made of it, so a compilation without options knows all that <c>--strict</c> would refuse
/// (<see cref="EditionFlag.IsNonstandard"/>).
/// </summary>
public static class EditionSeverityPolicy
{
    /// <summary>The severity for a construct's availability verdict at the targeted edition:
    /// <list type="bullet">
    /// <item><see cref="ConstructAvailability.NotYetIntroduced"/> ⇒ <see cref="DiagnosticSeverity.Error"/> on both
    /// axes, the edition has no semantics for a construct newer than itself.</item>
    /// <item><see cref="ConstructAvailability.Removed"/> ⇒ error, and warning when
    /// <see cref="EditionInfo.Permissive"/> (the construct keeps the meaning it had). A construct without effect on the program
    /// (<paramref name="withoutEffect"/>, <see cref="ConstructDialectStatus.WithoutEffect"/>) has the severity of a clear relaxed rule:
    /// an error only in a strict compilation.</item>
    /// <item><see cref="ConstructAvailability.Obsolete"/> and <see cref="ConstructAvailability.Archaic"/> ⇒
    /// <see cref="DiagnosticSeverity.Warning"/> always, the element is still conforming.</item>
    /// </list></summary>
    public static DiagnosticSeverity For(ConstructAvailability verdict, EditionInfo edition, bool withoutEffect = false) => verdict switch
    {
        ConstructAvailability.NotYetIntroduced => DiagnosticSeverity.Error,
        ConstructAvailability.Removed => edition.Permissive || (withoutEffect && !edition.Strict) ? DiagnosticSeverity.Warning : DiagnosticSeverity.Error,
        ConstructAvailability.Obsolete or ConstructAvailability.Archaic => DiagnosticSeverity.Warning,
        _ => DiagnosticSeverity.Warning,
    };

    /// <summary>The severity of the refusal <paramref name="rule"/> describes: a warning where the compilation accepts what it refuses, by the
    /// row's class, and otherwise an error. A refusal no register row names is an error whatever the options.</summary>
    public static DiagnosticSeverity For(RelaxedRule? rule, EditionInfo edition) => (rule?.Class, edition.Acceptance) switch
    {
        (null, _) or (_, Acceptance.Strict) => DiagnosticSeverity.Error,
        (_, Acceptance.Permissive) or (RelaxedRuleClass.Clear, _) => DiagnosticSeverity.Warning,
        _ => DiagnosticSeverity.Error,
    };

    /// <summary>The severity of the use of a vendor feature: an error in a strict compilation, a warning where the user asked for one
    /// (<paramref name="flagged"/>, <c>--flag-extensions</c>), and otherwise null: nothing is printed, and the finding is kept.</summary>
    public static DiagnosticSeverity? ForExtension(EditionInfo edition, bool flagged) =>
        edition.Strict ? DiagnosticSeverity.Error : flagged ? DiagnosticSeverity.Warning : null;

    /// <summary>The report of <paramref name="refusal"/>, a refusal that <paramref name="rule"/> describes (null for one no row does): its severity, its
    /// words, which where it is a warning say what the program does, and the finding it is.</summary>
    public static (DiagnosticSeverity Severity, string Message, EditionFlag? Flag) Judge(RelaxedRule? rule, EditionInfo edition, string refusal)
    {
        if (rule is null) return (DiagnosticSeverity.Error, refusal, null);
        var severity = For(rule, edition);
        string message = severity == DiagnosticSeverity.Error ? refusal
            : $"{refusal.TrimEnd().TrimEnd('.')}. Accepted{(rule.Class == RelaxedRuleClass.Clear ? "" : " under --permissive")}: {rule.Effect}";
        return (severity, message, EditionFlag.Of(rule, edition.Year));
    }
}
