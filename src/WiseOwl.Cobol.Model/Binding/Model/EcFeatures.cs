// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>What of the EC exception-condition model (ISO §2023:14.6.13; CONDITIONS_EXCEPTIONS_DESIGN) a
/// bound program actually USES — the emitter's gating summary: every piece of EC machinery (the int-returning
/// <c>__RunUse</c>, <c>__EcDispatch</c>, <c>__IoCheckEc</c>, the entry-wrapper fatal catch, the
/// <c>WiseOwl.Cobol.Runtime.Exceptions</c> using) is emitted ONLY when the group uses the feature, so an EC-free
/// program's generated source is byte-identical to a pre-EC build (the zero-scaffolding invariant, SSOT §18.16).</summary>
public sealed record EcFeatures(
    bool HasChecked,      // any statement bound under enabled >>TURN checking (a BoundEcChecked with an enabled name exists)
    bool HasIoChecked,    // any I-O statement with an enabled EC-I-O name (needs the generated __IoCheckEc)
    bool HasRaise,        // a RAISE statement (§2023:14.9.29)
    bool HasResume,       // a RESUME statement (§2023:14.9.33)
    bool HasF3,           // a USE AFTER EXCEPTION CONDITION declarative (§2023:14.9.49 F3 — needs __EcDispatch)
    bool HasEcFunctions,  // a FUNCTION EXCEPTION-STATUS/-LOCATION/-STATEMENT reference (§2023:15.28–15.33)
    bool HasRaising,      // a GOBACK/EXIT … RAISING (§2023:14.9.18 / §2023:14.9.14)
    bool HasF3Perform = false)  // an exception-checking (Format-3) PERFORM (§2023:14.9.28 F3 — installs __EcPerform + the frame stack)
{
    /// <summary>Any EC-model feature present (drives the group-level <c>_ecActive</c> gate). HasF3Perform is
    /// included so the int-returning <c>__RunUse</c> (the pc-range handler invoker the interceptor depends on) is
    /// emitted even for an F3 PERFORM whose imp-1 uses no OTHER EC feature (e.g. <c>PERFORM CONTINUE WHEN
    /// EC-BOUND-SUBSCRIPT CONTINUE END-PERFORM</c>) — §2023:14.9.28.4.</summary>
    public bool Any => HasChecked || HasIoChecked || HasRaise || HasResume || HasF3 || HasEcFunctions || HasRaising || HasF3Perform;
}
