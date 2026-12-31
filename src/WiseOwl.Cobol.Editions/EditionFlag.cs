// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>What an edition flag says of the construct it names.</summary>
public enum EditionFlagKind
{
    /// <summary>The construct is archaic in the edition in force (COBOL0903; ISO §2023:4.2.12, §2002:3.1.10): still conforming,
    /// flagged by a warning, with no schedule for its removal.</summary>
    Archaic,
    /// <summary>The construct is obsolete in the edition in force (COBOL0903; ISO §2023:4.2.13): still conforming, flagged by a
    /// warning, and to be removed.</summary>
    Obsolete,
    /// <summary>The edition in force removed the construct (COBOL0902, or the code its registry row pins): an error, or a
    /// warning that keeps the meaning the construct had under <c>--permissive</c>.</summary>
    Removed,
    /// <summary>The construct is a nonstandard extension this compiler accepts (COBOL2894 under <c>--flag-extensions</c>; ISO
    /// §2023:4.2.10).</summary>
    Extension,
    /// <summary>A rule of the edition in force is broken in a way a row of <see cref="RelaxedRules"/> describes: a warning where the compilation
    /// accepts it, otherwise an error (ISO §2023:4.2.2).</summary>
    Relaxed,
}

/// <summary>
/// The fact that a diagnostic is an edition flag, carried on the diagnostic
/// from the one place the flag is raised: <see cref="EditionWindow.VerdictAt"/> for an obsolete or removed element of a windowed
/// catalog (the construct registry, the intrinsic-function catalog), <c>EditionContext.Extension</c> for a nonstandard extension of the extension register. A reader that
/// groups the flags (the listing's table of flagged constructs by edition) reads this record, never the code or the message, so
/// a construct added to either register is flagged and grouped by construction.
/// </summary>
/// <param name="Kind">Archaic, obsolete, removed, extension or relaxed.</param>
/// <param name="Construct">The id of the register row that names the construct (<see cref="ConstructDialectStatus.Id"/>,
/// <see cref="NonstandardExtension.Id"/> or <see cref="RelaxedRule.Id"/>).</param>
/// <param name="Description">The construct as a user would name it (the row's <c>Display</c>).</param>
/// <param name="Edition">The edition, as <c>--std</c> spells its year, whose rule makes the construct what <paramref name="Kind"/>
/// says: the edition that made it obsolete, the edition that removed it, or, for an extension and a relaxed rule, the edition in force, whose
/// standard does not define the construct or states the rule.</param>
public sealed record EditionFlag(EditionFlagKind Kind, string Construct, string Description, int Edition)
{
    /// <summary>The flag of extension register row <paramref name="row"/>, used in a compilation of the edition whose year
    /// <c>--std</c> spells as <paramref name="edition"/>.</summary>
    public static EditionFlag Of(NonstandardExtension row, int edition) =>
        new(EditionFlagKind.Extension, row.Id, row.Display, edition);

    /// <summary>The flag of <paramref name="rule"/>, broken in a compilation of the edition whose year <c>--std</c> spells as
    /// <paramref name="edition"/>.</summary>
    public static EditionFlag Of(RelaxedRule rule, int edition) =>
        new(EditionFlagKind.Relaxed, rule.Id, rule.Accepted[..rule.Accepted.IndexOfAny([':', '.'])], edition);

    /// <summary>Is the construct one <c>--strict</c> refuses? An archaic or obsolete element is standard COBOL.</summary>
    public bool IsNonstandard => Kind is EditionFlagKind.Removed or EditionFlagKind.Extension or EditionFlagKind.Relaxed;
}

/// <summary>The construct registry's answer for one construct at one edition, when it reports anything
/// (<see cref="EditionWindow.VerdictAt"/>, for the construct registry <see cref="ConstructRegistry.VerdictAt"/>): the severity, the code
/// and, for an obsolete or removed element, the flag.</summary>
/// <param name="Availability">The construct's availability at the edition: never <see cref="ConstructAvailability.Available"/>.</param>
/// <param name="Severity">Error or warning, from <see cref="EditionSeverityPolicy"/>.</param>
/// <param name="Code">The code the report carries.</param>
/// <param name="Flag">The edition flag, or null for a construct the edition has not introduced.</param>
public readonly record struct EditionVerdict(ConstructAvailability Availability, DiagnosticSeverity Severity, string Code, EditionFlag? Flag);
