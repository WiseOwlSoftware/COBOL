// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The uniform program ABI every compiled program class implements. <see cref="Call"/> activates the program as a CALLed program
/// (positional formal mapping, §2023:14.2.3 GR2); <see cref="Activate"/> runs it as the run-unit main program;
/// <see cref="CloseFiles"/> closes this program's file connectors (CANCEL §2023:14.9.5.4 GR9 implicit CLOSE).
/// </summary>
[GeneratedCodeCallable]
public interface ICobolProgram : INonfatalSelector
{
    /// <summary>Activate as a CALLed program: map <paramref name="args"/> positionally onto the LINKAGE formals
    /// (ISO §2023:14.2.3 GR2, correspondence is positional, never by name), run, and deliver the RETURNING value (if
    /// any) through <paramref name="returning"/> (§2023:14.2.3 GR6).</summary>
    /// <param name="args">The arguments in the order of the USING phrase.</param>
    /// <param name="returning">Receives the RETURNING value; null when the caller wants none.</param>
    [GeneratedCodeCallable]
    void Call(CobolArg[] args, CobolArg? returning);

    /// <summary>Activate as the run-unit's main program (no arguments; LINKAGE unbound, ISO §2023:13.7.4 GR3).</summary>
    [GeneratedCodeCallable]
    void Activate();

    /// <summary>Register this element's external descriptions and run the §2023:14.8.4 conformance check
    /// (ISO §2023:14.9.4.4 GR3e). It is an activation-attempt step, not part of the activated element's execution:
    /// GR3e precedes GR3g's "control is transferred to the called program", and a violation makes "the program
    /// call ... not successful", so the activation boundary calls it BEFORE <see cref="Call"/>, which is what
    /// lets the boundary mark everything escaping <see cref="Call"/> as post-transfer (GR3i). A unit with no
    /// external record or file connector emits no override and takes this no-op. One whose compilation group enables no
    /// checking registers all the same: the element that checks can be another group's.</summary>
    void DescribeExternals() { }

    /// <summary>End the life of every data-pointer cell this instance owns, for <paramref name="reason"/> (ISO §2023:8.6.4 /
    /// §2023:8.6.5): the activation boundary calls it when an instance is discarded (at the return of an
    /// INITIAL or RECURSIVE activation, whose fresh instance dies with it, and at a CANCEL of the program) so every
    /// pointer taken into that storage is thereafter "not a valid address of storage" (§2023:13.18.5.4 GR4). A unit with no
    /// instance-owned ADDRESS-OF cell emits no override and takes this no-op (zero scaffolding); a static cell is
    /// ended by the reset of the unit's static storage (<see cref="StorageCell.Reinitialize"/>), and a LOCAL-STORAGE cell by
    /// the end of each activation inside <see cref="Call"/> itself.</summary>
    /// <param name="reason">Which end of the storage it is, for the message of a later reference.</param>
    void EndStorage(StorageEnd reason) { }

    /// <summary>Close every file connector this program owns (CANCEL GR9 / run-unit termination §2023:14.6.11).</summary>
    [GeneratedCodeCallable]
    void CloseFiles();

    /// <summary>The edition this element was compiled for (85, 2002, 2014 or 2023). The activation boundary pushes it with the
    /// activation (<see cref="Exceptions.ExceptionEngine.Edition"/>) and the return restores the activator's: the run-time answers that
    /// differ by edition (a COBOL-85 intrinsic argument that breaks its function's rules terminates the run unit, §1989:A.2.2 p3,
    /// §1993:p.B-46) and the rules a run-time message cites are the running element's. An element of COBOL-2023 emits no
    /// override.</summary>
    [GeneratedCodeCallable]
    int Edition => 2023;

    /// <summary>Select and execute this element's USE declarative for a nonfatal exception condition raised at a
    /// runtime site (ISO §2023:14.6.13.1.4 #3, "If there is an applicable USE statement in the source unit that
    /// specifies the exception-name associated with the exception condition … the associated declarative is
    /// executed"), returning the <see cref="Exceptions.DispatchResult"/> protocol: <c>Normal</c> completed normally, <c>ResumeNext</c> RESUME AT NEXT
    /// STATEMENT, <c>NoHandler</c> no qualifying declarative, a value <c>≥ 0</c> RESUME AT that pc.
    /// <para>This is the §2023:14.9.49.4 GR3 selection seen from outside the generated code. A raise the emitter can
    /// place a dispatch AT (RAISE, an I-O status, an ON OVERFLOW-less STRING) never needs it; a condition detected
    /// inside the runtime (an untranslatable code unit deep in an expression, a dynamic table growing under a
    /// receiving subscript, an inverted THRU range, a dynamic-length resize) has no statement-level node to hang
    /// a dispatch on, and without this channel it would set the last exception status and return, so its
    /// declarative would never run.</para>
    /// <para>The default is "no qualifying declarative": an element with no Format-3 selection machinery answers
    /// it without emitting anything, which is what keeps the zero-scaffolding invariant true for every program
    /// that declares no USE AFTER EXCEPTION CONDITION declarative and every non-COBOL implementation of this
    /// interface.</para></summary>
    /// <param name="ec">The exception-name.</param>
    int INonfatalSelector.NonfatalDispatch(string ec) => Exceptions.DispatchResult.NoHandler;
}
