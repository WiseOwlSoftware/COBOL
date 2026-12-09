// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions.Diagnostics;
namespace WiseOwl.Cobol.Editions;

/// <summary>
/// One structured edition diagnostic — the value <see cref="ConstructRegistry.Check"/> writes to an
/// <see cref="IDiagnosticSink"/>, replacing the stringly-typed <c>$"error {code}: {msg}"</c> concatenation
/// that lived on the old <c>EditionContext</c>. Its severity is the ONE <see cref="Diagnostics.DiagnosticSeverity"/>, which
/// the consumer (the frontend's bag, the binder's <c>EditionContext</c>) records as it is (kb/Work PB6421).
/// </summary>
/// <param name="Code">The diagnostic code (a 0900–0903 band member, or a pinned 08xx).</param>
/// <param name="Severity">Error (fails the compile) or Warning (never fails) — from <see cref="EditionSeverityPolicy"/>.</param>
/// <param name="ConstructId">The <c>constructs/</c> row id (empty for a non-registry diagnostic).</param>
/// <param name="Message">The fully-rendered human message.</param>
/// <param name="Where">Localizer text ("FD OUT-FILE", "paragraph P1", …).</param>
/// <param name="Citation">ISO § / VCR-row citation.</param>
/// <param name="Flag">The edition flag the diagnostic is (an obsolete or removed construct, <see cref="ConstructRegistry.VerdictAt"/>),
/// carried onto the front end's or the binder's diagnostic record (DESIGN-listing.md section 6.11); null for any other.</param>
/// <remarks>
/// No source <c>Location</c> is carried: <c>WiseOwl.Cobol.Editions</c> is BELOW <c>WiseOwl.Cobol.Frontend</c> and cannot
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
    EditionFlag? Flag = null);
