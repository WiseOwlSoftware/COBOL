// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>
/// ⛔ THE CHECKABLE EC-EXTERNAL CONDITIONS, WRITTEN ONCE (kb/Work PB6536). An ACTIVATION raises them when the activated
/// element's external descriptions do not conform (ISO §2023:14.8.4): a CALL through <c>CobolCallException</c>
/// (§2023:14.9.4.4 GR3e), an INVOKE's method activation through <c>CobolFatalException</c> (§2023:14.9.23.4 GR7d; kb/Work
/// PB1138). EC-EXTERNAL-IMP has no raise site: this implementation defines no implementor-specific external checks.
/// <para>Each name is paired with its <see cref="ExternalChecks"/> bit. Three readers ask this one table: the statement
/// raise declarations (<c>StatementRaiseDeclarations.ActivationSiteNames</c>), the checking fold's activated-element half of
/// §2023:14.8.4.1 (<c>CheckingFold.ExternalMaskAt</c>, which hand-listed the trio) and the emitter's activating-element
/// half (<c>EcEmitter.ActivatingHalfGates</c>). It is model, so the emitter reads it without naming a binder.</para>
/// </summary>
internal static class ExternalConditions
{
    /// <summary>Each checkable EC-EXTERNAL condition with the run-time bit that carries it.</summary>
    internal static readonly (string Name, ExternalChecks Check)[] All =
    [
        ("EC-EXTERNAL-FORMAT-CONFLICT", ExternalChecks.FormatConflict),
        ("EC-EXTERNAL-DATA-MISMATCH", ExternalChecks.DataMismatch),
        ("EC-EXTERNAL-FILE-MISMATCH", ExternalChecks.FileMismatch),
    ];

    /// <summary>The names of <see cref="All"/>, in its order.</summary>
    internal static readonly string[] Names = [.. All.Select(c => c.Name)];
}
