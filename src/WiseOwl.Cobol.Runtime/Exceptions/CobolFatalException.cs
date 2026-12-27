// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The fatal exception-condition termination signal (ISO/IEC 1989:2023 §2023:14.6.13.1.3 #7: with checking enabled and
/// no handler that resumes, "execution of the run unit is terminated abnormally as specified in 14.6.12"). Thrown
/// by generated raise sites and runtime raise points; caught at the runtime run-unit boundary
/// (<see cref="ProgramTable.RunMain"/>) which writes the diagnostic to stderr and exits nonzero: this implementation's
/// choice for abnormal termination. The catch is in the runtime (not the generated <c>Main</c>) so a fatal from any runtime
/// element reaches the surface, incl. a separately-compiled CALLed module. RunMain's finally then performs the
/// §2023:14.6.11 attempt at the implicit-CLOSE part of termination. Never thrown for a condition whose checking is not
/// enabled (§2023:14.6.13.1.1: no condition is raised): that stop is a <see cref="CobolImplementorFatalException"/>, which
/// names none (<see cref="ExceptionEngine.RaiseNotEnabled"/> for a RAISE).
/// <para>Not sealed:<see cref="CobolSizeError"/>, the size error condition of §2023:14.7.5, whose no-phrase
/// disposition is "processing proceeds as specified in 14.6.13.1.3", is a fatal exception condition too, so it derives
/// from this type: an arithmetic statement's own <c>catch (CobolSizeError)</c> takes it first (the SIZE ERROR phrase /
/// the statement's EC-SIZE handling), and one that escapes, from a condition, a DISPLAY operand, an argument, a
/// no-phrase statement, is dispatched by the statement guard like every other fatal EC, or reaches this boundary.</para>
/// </summary>
/// <param name="ecName">The exception-name of the condition.</param>
/// <param name="detail">What happened, with the rule; the text of the message.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public class CobolFatalException(string ecName, string detail)
    : Exception($"{ecName} (fatal): {ExceptionEngine.CitingInRunUnit(detail)}")
{
    /// <summary>The level-3 exception-name (uppercase) that terminated the run unit.</summary>
    [GeneratedCodeCallable]
    public string EcName { get; } = ecName.ToUpperInvariant();

    /// <summary>Set by the statement guard that processed this condition, the §2023:14.9.49 F3 selection ran (a USE
    /// declarative / the enclosing PERFORM's WHEN, §2023:14.6.13.1.3 #4/#5) and did not RESUME, before it rethrows for
    /// the abnormal termination (#7). Every enclosing statement's guard lets a dispatched condition pass
    /// (<see cref="IsProcessedBy"/>): the same raise must not be dispatched once per nesting level. Without the
    /// mark a fatal raise inside a PERFORM would run the USE declarative twice (once from the raising
    /// statement's guard, once from the PERFORM's) before terminating.</summary>
    [GeneratedCodeCallable]
    public bool Dispatched { get; set; }

    /// <summary>Does the guard of a statement whose enabled conditions are <paramref name="names"/> process this one: it is one of them, and no guard has processed it
    /// (<see cref="Dispatched"/>; §2023:14.6.13.1.3 #7)? The filter of the guard's one catch.</summary>
    /// <param name="names">The exception-names (<see cref="ExceptionNameList"/>).</param>
    [GeneratedCodeCallable]
    public bool IsProcessedBy(string names) => !Dispatched && ExceptionNameList.Contains(names, EcName);

    /// <summary>Set by <c>CobolSort</c> when the SORT or MERGE statement's own execution raised this condition: its
    /// statement start, a USING/GIVING open-mode test, the implicit USING release, the sequence phase or the merge.
    /// ISO §2023:14.6.13.1.3 GR2: "If the executed statement is a MERGE or SORT statement, then the
    /// rules for those statements apply", ahead of 5)'s and 7)'s run-unit termination, so the SORT/MERGE statement
    /// guard disposes of a condition carrying this mark by the verb's rule, the declarative runs, the statement is
    /// terminated, and re-throws any other: a condition raised by a statement of an input or output procedure
    /// passes through the SORT's guard unmarked, because that statement was the one executed. Only from 2023: below it
    /// the guard ignores the mark (<c>DialectBehavior.SortMergeStatementDisposesItsFatalConditions</c>).</summary>
    [GeneratedCodeCallable]
    public bool RaisedBySortMerge { get; set; }
}
