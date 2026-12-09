// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The exception-condition families an ACTIVATION raises, as model facts both the binder's raise declarations
/// (<c>EcBinder</c>) and the emitter's activating-element gates (<c>EcEmitter.ActivatingHalfGates</c>) read, so code
/// generation names no procedure binder for them (kb/Work PB2406; DESIGN-architecture-review §8.1).</summary>
internal static class EcActivationFamilies
{
    /// <summary>The EC-EXTERNAL family an ACTIVATION raises when the activated element's external descriptions do not
    /// conform (ISO §2023:14.8.4): a CALL through <c>CobolCallException</c> (§2023:14.9.4.4 GR3e), an INVOKE's method activation
    /// through <c>CobolFatalException</c> (§2023:14.9.23.4 GR7d; kb/Work PB1138). The checkable trio — EC-EXTERNAL-IMP has
    /// no raise site, this implementation defines no implementor-specific external checks. The site-enabled subset is
    /// ALSO §2023:14.8.4.1's activating-element half (<c>EcEmitter.FatalAmbientGates</c>).</summary>
    internal static readonly string[] ExternalNames =
    [
        "EC-EXTERNAL-FORMAT-CONFLICT", "EC-EXTERNAL-DATA-MISMATCH", "EC-EXTERNAL-FILE-MISMATCH",
    ];
}
