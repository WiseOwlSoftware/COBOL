// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The declarative dispatch-result protocol, as one named type. Every selection
/// path, <c>__RunUse</c>, <c>__EcDispatch</c>, <c>__EcPerform</c>, <c>__EcObjDispatch</c>, <c>__IoCheck</c>,
/// <c>__IoCheckEc</c>, <c>__RunGlobalUse</c>, <c>INonfatalSelector.NonfatalDispatch</c>, and the exception-checking
/// PERFORM's <see cref="PerformFrame.Matcher"/> and <see cref="PerformFrameStack.RunTopFrame"/>, answers the raise site with
/// one <see cref="int"/>, and the emitters never spell its values as bare literals (<c>-1</c> … <c>-4</c>) at a
/// dozen sites, which would make adding a value a hunt for every literal. The emitters render the names below and the
/// questions the consumers ask are the predicates, so a new result value lands in one file; the
/// <c>DispatchResultProtocolDriftTests</c> census fails the build when a literal creeps back into an emitted string.
/// <list type="bullet">
/// <item><see cref="Normal"/> - the declarative ran and completed normally (§2023:14.6.13.1.2), or no action was needed
/// (an I-O hook's successful arm).</item>
/// <item><see cref="ResumeNext"/>, RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2): fall through past the raising
/// statement, which also suppresses a fatal termination (§2023:14.6.13.1.3 GR5 NOTE 2).</item>
/// <item><see cref="NoHandler"/>, no qualifying declarative (§2023:14.9.49.4 GR3g tail; GR14 b)), and no WHEN phrase of
/// an active exception-checking PERFORM is associated with the raised condition (§2023:14.9.28.4 GR17): the one "nothing
/// selected" value, never a second sentinel or an <c>out bool</c> beside it.</item>
/// <item><see cref="HandledNonfatal"/>, a nonfatal condition raised by a successful statement that a WHEN phrase or a
/// USE declarative handled and that completed normally: §2023:14.6.13.1.4 2)/3), the statement's NOT
/// phrase is skipped. Distinct from <see cref="Normal"/> so "handled" and "no condition at all" can be told apart.</item>
/// <item><see cref="NotNormal"/>, the declarative fell off its end but §2023:14.6.13.1.2 GR1 says it did not complete
/// normally (a RESUME of its program was executed during it, one §2023:14.9.33.4 GR1 made a CONTINUE or one that ended
/// another declarative, or, at COBOL-2023, "a fatal exception occurs within the scope of the declarative"): <c>__RunUse</c> answers it from the declarative's activation record.
/// Only a rule that keys on normal completion distinguishes it, the SORT (§2023:14.9.40.4 GR17) and MERGE (§2023:14.9.24.4 GR7,
/// GR12) implicit transfers, <see cref="TerminatesSortMerge"/>; every other consumer treats it as <see cref="Normal"/>
/// (<see cref="FinishesStatement"/>, <see cref="ForHandledWarning"/>), because §2023:14.9.49.4 GR13 and GR7 b)/c), GR12 b)/c)
/// dispose of the condition by its fatality after the procedure returns, not by how it completed.</item>
/// <item><see cref="NoValue"/>, the condition kept an operand, or the element it activates, from having a value; the statement, or in a report the item, is left.</item>
/// <item>any value <c>≥ 0</c>, RESUME AT procedure-name's pc (≡ GO TO, §2023:14.9.33.4 GR3).</item>
/// </list>
/// </summary>
[GeneratedCodeCallable]
public static class DispatchResult
{
    /// <summary>The declarative completed normally (§2023:14.6.13.1.2), or there was nothing to do.</summary>
    public const int Normal = -1;

    /// <summary><c>RESUME AT NEXT STATEMENT</c> (§2023:14.9.33.4 GR2): control transfers to the implicit CONTINUE after
    /// the statement that raised the condition, the raise site falls through (suppressing a fatal termination,
    /// §2023:14.6.13.1.3 GR5 NOTE 2).</summary>
    public const int ResumeNext = -2;

    /// <summary>No qualifying declarative was selected (§2023:14.9.49.4 GR3g tail, GR14 b)).</summary>
    public const int NoHandler = -3;

    /// <summary>A nonfatal condition raised by a successful statement was handled and completed normally
    /// (§2023:14.6.13.1.4 2)/3); the statement's NOT phrase is skipped.</summary>
    public const int HandledNonfatal = -4;

    /// <summary>The declarative fell off its end but did not complete normally (§2023:14.6.13.1.2 GR1;
    /// §2014:14.6.12.1.1 GR1; §2002:14.5.12.1.1 GR1): a RESUME of its program was executed during it, or, at COBOL-2023, a
    /// fatal exception occurred within its scope.</summary>
    public const int NotNormal = -5;

    /// <summary>A nonfatal condition kept what was being evaluated from having a value: no function was activated, no method invoked, no program called, or an arithmetic
    /// statement's operand not identified. Every raise site answers it (<c>ExceptionEngine.NonfatalOutcome</c>), and what stands around the evaluation decides what goes on
    /// without the value: in a report clause, the next report item (§2023:14.9.16.4 GR8; <c>ReportSectionEmitter.WithoutValue</c>); at a statement's landing, the next
    /// statement, as after <see cref="ResumeNext"/>.</summary>
    public const int NoValue = -6;

    /// <summary>A RESUME AT procedure-name transfer: the result is the target pc (§2023:14.9.33.4 GR3).</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    [GeneratedCodeCallable]
    public static bool IsTransfer(int result) => result >= 0;

    /// <summary>Control goes to a procedure of the nondeclarative portion "as if a GO TO procedure-name-1 were executed" (§2023:14.9.33.4 GR3), so each USE procedure and WHEN phrase of the
    /// element that is still executing ends: the innermost was interrupted by the statement that lands here, and its own invoker hands the transfer on to the statement that it interrupted.
    /// Without this the procedure would be executed as a part of the interrupted one, which could not be selected again.</summary>
    /// <param name="executing">Which USE procedures and WHEN phrases of the element are executing (the emitted <c>__useActive</c>).</param>
    /// <param name="targetPc">The pc of the procedure.</param>
    [GeneratedCodeCallable]
    public static void EndInterruptedProcedures(bool[] executing, int targetPc)
    {
        if (Array.IndexOf(executing, true) >= 0) throw Control.Signals.ResumeSignal.HandedOn(targetPc);
    }

    /// <summary>Does this result let execution continue past a fatal condition's raising statement? Only RESUME does
    /// (§2023:14.6.13.1.3 GR5 NOTE 2): RESUME AT NEXT STATEMENT, or a RESUME AT procedure-name transfer the landing
    /// already took. <see cref="NoValue"/>, which no fatal condition has, leaves the operand's evaluation in the same way.</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    [GeneratedCodeCallable]
    public static bool SuppressesFatal(int result) => result is ResumeNext or NoValue or >= 0;

    /// <summary>Does this result terminate a SORT or MERGE whose implicit I-O statement selected the procedure:
    /// §2023:14.9.40.4 GR17 "a USE procedure … does not complete normally" (RESUME NEXT, or a declarative that
    /// <see cref="NotNormal"/>ly fell off its end).</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    [GeneratedCodeCallable]
    public static bool TerminatesSortMerge(int result) => result == ResumeNext || result == NotNormal;

    /// <summary>Did the declarative whose action <c>__RunUse</c> returns not complete normally (§2023:14.6.13.1.2 GR1): a
    /// RESUME of either form (<see cref="ResumeNext"/>, or a RESUME AT procedure-name pc) or a <see cref="NotNormal"/>
    /// fall-off? The question §2023:14.9.40.4 GR17 asks of a USE procedure invoked while a format 1 SORT is active
    /// (<c>CobolSort.AfterUseProcedure</c>). Unlike <see cref="TerminatesSortMerge"/> it counts the
    /// transfer: it is asked inside <c>__RunUse</c>, before any raise site's landing has left the statement.</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    public static bool CompletedNotNormally(int result) => result == ResumeNext || result == NotNormal || result >= 0;

    /// <summary>Does a raise site that selected a procedure let the interrupted statement finish? Asked of
    /// <see cref="ExceptionEngine.NonfatalOutcomeOf"/>'s result: true when the procedure fell off its end and the statement goes on
    /// (<see cref="Normal"/>, or <see cref="NotNormal"/>: how it completed does not matter to it, §2023:14.6.13.1.4 GR3) or none
    /// qualified (<see cref="NoHandler"/>, #4).</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    public static bool FinishesStatement(int result) => result is Normal or NoHandler or NotNormal;

    /// <summary>The result an I-O hook's successful arm hands the verb site after selecting over a nonfatal warning
    /// (§2023:14.6.13.1.4 2)/3)): nothing applied (<see cref="NoHandler"/>) is <see cref="Normal"/>, a
    /// handler that fell off its end (<see cref="Normal"/> or <see cref="NotNormal"/>) is <see cref="HandledNonfatal"/>,
    /// the statement's NOT phrase is skipped, and a RESUME action passes through unchanged. Asked through
    /// <see cref="ExceptionEngine.HandledWarning"/>, which counts it.</summary>
    /// <param name="selected">What the selection answered.</param>
    public static int ForHandledWarning(int selected) =>
        selected == NoHandler ? Normal : selected is Normal or NotNormal ? HandledNonfatal : selected;

    /// <summary>Did a USE procedure or WHEN handler actually RUN (as opposed to <see cref="NoHandler"/>)?</summary>
    /// <param name="result">A value of the protocol: a constant of this class, or a pc.</param>
    [GeneratedCodeCallable]
    public static bool RanAHandler(int result) => result != NoHandler;
}
