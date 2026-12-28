// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control.Signals;

/// <summary>
/// The RESUME control-unwind signal (ISO/IEC 1989:2023 §2023:14.9.33): a RESUME statement inside a USE declarative
/// throws it; the generated <c>__RunUse</c> catches it and returns the resume action to the raise site, the
/// exception-as-control pattern of <c>StopRun</c>/<c>ProgramReturn</c>. An exception is needed because declaratives
/// are pc ranges run by the bounded dispatcher, not methods, so a declarative cannot simply return the action.
/// The unwind crosses any nested PERFORM <c>__Dispatch</c> frames inside the declarative; the
/// §2023:14.9.33.4 GR3 NOTE 2 caveat (abandoned PERFORM flow is undefined) is inherited deliberately.
/// </summary>
[GeneratedCodeCallable]
public sealed class ResumeSignal : Exception
{
    /// <summary>The signal of a RESUME statement that is executed.</summary>
    /// <param name="targetPc">The pc of the procedure-name of RESUME AT, or <see cref="Exceptions.DispatchResult.ResumeNext"/>
    /// for RESUME AT NEXT STATEMENT.</param>
    [GeneratedCodeCallable]
    public ResumeSignal(int targetPc) => TargetPc = IO.IoStatusTrace.Resume(targetPc);   // the I-O status trace sees where a RESUME begins

    private ResumeSignal(int targetPc, bool _) => TargetPc = targetPc;

    /// <summary>The signal of a RESUME that ended one procedure and goes on to end the one that it interrupted (<see cref="DispatchResult.EndInterruptedProcedures"/>).</summary>
    /// <param name="targetPc">The pc of the procedure-name of RESUME AT.</param>
    internal static ResumeSignal HandedOn(int targetPc) => new(targetPc, false);

    /// <summary>The resume target: a nondeclarative pc (<c>RESUME AT procedure-name</c> ≡ GO TO, GR3), or
    /// <see cref="DispatchResult.ResumeNext"/> (the dispatch-result protocol lives in <see cref="DispatchResult"/>).</summary>
    [GeneratedCodeCallable]
    public int TargetPc { get; }
}

/// <summary>
/// The second leg of a resume that began at a runtime raise site or an operand activation: a nonfatal exception
/// condition detected inside the runtime runs the §2023:14.6.13.1.4 #3 selection there, so <see cref="ResumeSignal"/>
/// has already done its job (the declarative's RESUME unwound to <c>__RunUse</c>, which returned the resume action
/// to the raise site) and what remains is to leave the interrupted statement, whose frames sit between the raise
/// site and the emitted statement wrapper.
/// <para>It is a distinct type because the two signals have different landing sites. With one shared type, the
/// emitted nonfatal-gate wrapper would catch the <see cref="ResumeSignal"/> that a RESUME statement inside a
/// declarative throws to <c>__RunUse</c>: <c>RESUME AT NEXT STATEMENT</c> would act as a CONTINUE
/// (§2023:14.9.33.4 GR2 turned into GR1's global-declarative behaviour) and <c>RESUME AT procedure-name</c> would
/// transfer inside the declarative's own bounded dispatch instead of returning the action.</para>
/// </summary>
/// <param name="targetPc">The pc of the procedure-name of RESUME AT, or <see cref="Exceptions.DispatchResult.ResumeNext"/>
/// for RESUME AT NEXT STATEMENT.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class RaiseResumeSignal(int targetPc) : Exception
{
    /// <summary>The resume action returned by the declarative that was selected at the raise site: a
    /// nondeclarative pc (<c>RESUME AT procedure-name</c> ≡ GO TO, §2023:14.9.33.4 GR3), or
    /// <see cref="DispatchResult.ResumeNext"/>.</summary>
    [GeneratedCodeCallable]
    public int TargetPc { get; } = targetPc;
}
