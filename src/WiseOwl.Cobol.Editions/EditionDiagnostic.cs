// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// One structured edition diagnostic: the value <see cref="ConstructRegistry.Check"/> writes to an
/// <see cref="IDiagnosticSink"/>. Its severity is the one <see cref="Diagnostics.DiagnosticSeverity"/>, which
/// the consumer (the frontend's bag, the binder's <c>EditionContext</c>) records as it is.
/// </summary>
/// <param name="Code">The diagnostic code (a 0900-0903 band member, or a pinned 08xx).</param>
/// <param name="Severity">Error (fails the compile) or Warning (never fails), from <see cref="EditionSeverityPolicy"/>.</param>
/// <param name="ConstructId">The <c>constructs/</c> row id (empty for a non-registry diagnostic).</param>
/// <param name="Message">The fully-rendered human message.</param>
/// <param name="Where">Localizer text ("FD OUT-FILE", "paragraph P1", …).</param>
/// <param name="Citation">The ISO § citation.</param>
/// <param name="Flag">The edition flag the diagnostic is (an obsolete or removed construct, <see cref="ConstructRegistry.VerdictAt"/>),
/// carried onto the front end's or the binder's diagnostic record; null for any other.</param>
/// <remarks>
/// No source <c>Location</c> is carried: <c>WiseOwl.Cobol.Editions</c> is below <c>WiseOwl.Cobol.Frontend</c> and cannot
/// reference the frontend's <c>SourceLocation</c>; each sink locates the diagnostic itself (the frontend's from its
/// <see cref="IDiagnosticSink.Cursor"/>, the binder's at the statement it binds).
/// </remarks>
public readonly record struct EditionDiagnostic(
    string Code,
    DiagnosticSeverity Severity,
    string ConstructId,
    string Message,
    string Where,
    string Citation,
    EditionFlag? Flag = null)
{
    /// <summary>Is this a warning only because the compilation is <c>--permissive</c>, of something no <see cref="Flag"/> names?</summary>
    public bool ToleratedByPermissive { get; init; }

    /// <summary>This refusal as <paramref name="rule"/> has it reported at <paramref name="edition"/>: itself, or where the compilation
    /// accepts what it refuses a warning that says what the program does (<see cref="EditionSeverityPolicy.Judge"/>).</summary>
    public EditionDiagnostic Under(RelaxedRule? rule, EditionInfo edition)
    {
        var (severity, message, flag) = EditionSeverityPolicy.Judge(rule, edition, Message);
        return this with { Severity = severity, Message = message, Flag = flag ?? Flag };
    }
}
