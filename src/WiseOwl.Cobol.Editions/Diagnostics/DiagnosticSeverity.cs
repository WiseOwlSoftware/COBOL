// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Editions.Diagnostics;

/// <summary>
/// ⛔ THE ONE SEVERITY OF A DIAGNOSTIC (kb/Work PB6421): the column a <see cref="DiagnosticDescriptor"/> declares, the
/// severity an <see cref="EditionDiagnostic"/> and an <see cref="EditionVerdict"/> carry, and the severity every stage's
/// diagnostic record keeps, so a diagnostic reaches the frontend's bag, the binder's records and the listing with the
/// severity it was raised with and no bridge between two enums. It lives here, in layer 1, beside the descriptor whose
/// column it types; the frontend and the compiler read it from here. <see cref="EditionSeverityPolicy"/> produces only
/// <see cref="Error"/> and <see cref="Warning"/>; <see cref="Info"/> is a compiler stage's informational record, which
/// the listing renders as its own group.
/// </summary>
public enum DiagnosticSeverity
{
    /// <summary>Informs and never fails the compilation.</summary>
    Info,

    /// <summary>Never fails the compilation (obsolete/archaic flags; removed constructs under permissive).</summary>
    Warning,

    /// <summary>Fails the compilation (introduction gating on both axes; removed constructs under strict).</summary>
    Error,
}
