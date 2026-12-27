// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// An activation-attempt failure of CALL / CANCEL / a user-function reference, ISO §2023:14.9.4.4 GR3b-f's "the
/// program call is not successful" set: program not found (GR3b, EC-PROGRAM-NOT-FOUND), a NULL program-pointer
/// (GR3b, EC-PROGRAM-PTR-NULL), an argument-count violation (GR3d, EC-PROGRAM-ARG-MISMATCH), an external
/// non-conformance (GR3e, the EC-EXTERNAL trio), a re-entry of an active non-RECURSIVE program (GR3f,
/// EC-PROGRAM-RECURSIVE-CALL), CANCEL of an active program (§2023:14.9.5.4 GR5, EC-PROGRAM-CANCEL-ACTIVE), or a
/// user-defined-function locate miss (§2023:8.4.3.2.4 GR6b, EC-FUNCTION-NOT-FOUND). <see cref="CarriedNames"/> is
/// the whole set. At <c>--std 85</c> there is no EC machinery: a CALL site with an ON OVERFLOW phrase converts
/// this to the overflow branch (the 85 surface); without one, the run unit terminates loudly (abnormal
/// termination). <paramref name="ecName"/> carries the Table 13 level-3 name so a CALL site compiled with that
/// name's checking enabled (>>TURN, §2023:7.3.25) can set the last exception status and run the §2023:14.9.49 F3
/// declarative selection over the precise condition.
/// <para>Not every failure inside a called program: a reference to an OMITTED argument raises
/// EC-PROGRAM-ARG-OMITTED (§2023:14.9.4.4 GR12) at the reference, in the callee (OmittedFormal), precisely because it is
/// an in-execution raise and not an activation failure: an enclosing CALL site must not read it as its own GR3h
/// failure. <see cref="ControlTransferred"/> is the general form of that distinction.</para>
/// </summary>
/// <param name="message">What failed, and the rule that names the failure.</param>
/// <param name="ecName">The exception-name of the condition the failure sets.</param>
[GeneratedCodeCallable]
public sealed class CobolCallException(string message, string ecName = "EC-PROGRAM-IMP")
    : Exception(Exceptions.ExceptionEngine.CitingInRunUnit(message))
{
    /// <summary>The Table 13 level-3 exception-name of this failure (uppercase).</summary>
    [GeneratedCodeCallable]
    public string EcName { get; } = ecName;

    /// <summary>ISO §2023:14.9.4.4 GR3i: "If the program was successfully called, after control is returned from
    /// the called program the ON EXCEPTION phrase, if specified, is ignored." False while the condition is
    /// still this activation attempt's own GR3b-f/GR3e failure ("the program was not successfully called",
    /// GR3h); set to true by the activation boundary (<c>ProgramTable.CallProgram</c>) as the condition
    /// crosses out of the called program's execution. The mark is monotone: for every CALL site above the one
    /// that actually failed, control had been transferred, so those sites leave the condition to §2023:14.6.13.1
    /// instead of running their own imperative-statement-1. Without it a nested failure would run (and be
    /// swallowed by) every enclosing CALL's ON EXCEPTION phrase.</summary>
    [GeneratedCodeCallable]
    public bool ControlTransferred { get; set; }

    /// <summary>ISO §2023:14.9.4.4 GR3d: a §2023:14.8.2 conformance violation detected while the activated element adopts
    /// its formal parameters (<c>ArgumentAdoption.Unreadable</c>). Adoption runs inside
    /// <c>ICobolProgram.Call</c> but before any of the element's statements, and GR3d makes such a violation "the
    /// program call is not successful": an activation-attempt failure, GR3h's, not a condition propagated from
    /// the called program. The activation boundary consumes this mark (clears it instead of setting
    /// <see cref="ControlTransferred"/>), so a boundary further out (for which control had been transferred)
    /// marks it in the ordinary way.</summary>
    public bool RaisedAtAdoption { get; set; }

    /// <summary>ISO §2023:14.9.4.4 GR3h item 1's family partition: "if the exception condition is any of the
    /// EC-PROGRAM or EC-EXTERNAL exception conditions". The one place that partition is written down: the CALL
    /// emitter's enabled-name split and the emitted phrase arm's runtime filter both ask this. Every other
    /// condition a <see cref="CobolCallException"/> can carry (today EC-FUNCTION-NOT-FOUND and
    /// EC-FUNCTION-PTR-NULL, §2023:8.4.3.2.4 GR6b/GR6c)
    /// takes GR3h item 2's second disjunct instead: the applicable exception processing statements, never
    /// imperative-statement-1.</summary>
    /// <param name="ec">The exception-name, in upper case.</param>
    [GeneratedCodeCallable]
    public static bool IsProgramOrExternal(string ec) =>
        ec.StartsWith("EC-PROGRAM-", StringComparison.Ordinal)
        || ec.StartsWith("EC-EXTERNAL-", StringComparison.Ordinal);

    /// <summary>Every Table 13 level-3 exception-name this carrier can actually raise: the one declaration of
    /// what a CALL site's catch arms may usefully filter on. A CALL emitter that filtered on the statement's
    /// whole enabled set instead would emit a two-hundred-way dead name test under
    /// <c>&gt;&gt;TURN EC-ALL CHECKING ON</c>. Kept honest by <c>CallExceptionCarrierDriftTests</c>, which
    /// re-derives this set from the <c>new CobolCallException(...)</c> raise sites in the runtime sources:
    /// add a raise site with a new name and the test names this list, so nothing is hand-maintained blind.
    /// <para>EC-PROGRAM-IMP is the constructor default (§2023:14.6.13.1.1's implementor <c>*-IMP</c> level-3 row):
    /// an internal invariant failure at the activation boundary raises it with no explicit name.</para></summary>
    public static readonly string[] CarriedNames =
    [
        "EC-EXTERNAL-DATA-MISMATCH",      // §2023:14.8.4.2 via §2023:14.9.4.4 GR3e
        "EC-EXTERNAL-FILE-MISMATCH",      // §2023:14.8.4.4 via §2023:14.9.4.4 GR3e
        "EC-EXTERNAL-FORMAT-CONFLICT",    // §2023:14.8.4.3 via §2023:14.9.4.4 GR3e
        "EC-FUNCTION-NOT-FOUND",          // §2023:8.4.3.2.4 GR6b: a user-defined-function locate miss
        "EC-FUNCTION-PTR-NULL",           // §2023:8.4.3.2.4 GR6c: a function-identifier through a NULL function-pointer
        "EC-PROGRAM-ARG-MISMATCH",        // §2023:14.8.2.1 via §2023:14.9.4.4 GR3d
        "EC-PROGRAM-CANCEL-ACTIVE",       // §2023:14.9.5.4 GR5
        "EC-PROGRAM-IMP",                 // the ctor default (see above)
        "EC-PROGRAM-NOT-FOUND",           // §2023:14.9.4.4 GR3b
        "EC-PROGRAM-PTR-NULL",            // §2023:14.9.4.4 GR3b, first sentence
        "EC-PROGRAM-RECURSIVE-CALL",      // §2023:14.9.4.4 GR3f
        "EC-PROGRAM-RESOURCES",           // §2023:14.9.4.4 GR3c / §2023:8.4.3.2.4 GR6c: the activation's stack
    ];

    /// <summary>Is <paramref name="ec"/> a name this carrier can raise (<see cref="CarriedNames"/>)?</summary>
    /// <param name="ec">The exception-name, in upper case.</param>
    public static bool CanCarry(string ec) => Array.IndexOf(CarriedNames, ec) >= 0;
}
