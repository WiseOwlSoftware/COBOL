// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The one answer to an argument of an intrinsic function whose value breaks the function's argument rules: EC-ARGUMENT-FUNCTION, and the result the
/// reference has where the condition is not raised (§2023:15.3 AR14; docs/conformance DOC-A.1-90).
/// </summary>
/// <param name="engine">The engine that raises the condition, and whose running activation's edition decides what a breach does.</param>
public sealed class ArgumentExceptions(ExceptionEngine engine)
{
    /// <summary>The one answer to an intrinsic argument whose value breaks its FUNCTION's argument rules: every
    /// run-time value check of every intrinsic function (a negative FACTORIAL argument, a date out of range, a zero divisor, an
    /// integer argument that is not an integer, a text the function cannot read ...) calls this, or one of its two text twins,
    /// and nothing else decides what the breach does.
    /// <list type="bullet">
    /// <item>A COBOL-85 activation (<see cref="ExceptionEngine.IsCobol85"/>): the result is undefined, if the arguments "do not have
    /// values within the permissible range, then the result of such a reference is undefined" (§1989:A.2.2 p3; §1989:A.1.2.2 says
    /// the same of values that do not "comply with the specified constraints"), and the Correction Amendment's
    /// clarification "allows an implementation of amended third Standard COBOL to terminate processing" (§1993:p.B-46). The
    /// run unit is terminated with the message (<see cref="CobolImplementorFatalException"/>: it raises no exception condition,
    /// for COBOL-85 has none), so a 1985 program never runs on with a value the implementation made up.</item>
    /// <item>From COBOL-2002: EC-ARGUMENT-FUNCTION is set to exist (§2002:15.2 AR13, §2014:15.3 AR13, §2023:15.3 AR14). With
    /// checking enabled it is fatal (Table 13, thrown as <see cref="CobolFatalException"/>, caught by the statement guard for
    /// USE F3 dispatch, else terminating the run unit per §2023:14.6.13.1.3 #7); otherwise "the implementor defines the result
    /// of the function reference" (the same rules), and this returns 0 (docs/conformance DOC-A.1-90).</item>
    /// </list></summary>
    /// <param name="detail">The function and what is wrong with the argument, with the rule; the text of the
    /// message.</param>
    public long ArgumentError(string detail)
    {
        if (engine.IsCobol85)
            throw new CobolImplementorFatalException(detail + "; at COBOL-85 the result of such a reference is undefined (§1989:A.2.2 p3) "
                + "and the run unit is terminated, as §1993:p.B-46 allows");
        engine.RaiseIfEnabled(CheckedCondition.ArgumentFunction, detail);
        return 0;
    }

    /// <summary>A returned-value rule that gives no value for an argument no argument rule refuses (SIN of an infinity). §2023:15.3 AR14 sets
    /// EC-ARGUMENT-FUNCTION for "an incorrect value for that argument or for the returned value"; the earlier texts for the argument alone
    /// (<see cref="DialectBehavior.IncorrectReturnedValueIsArgumentError"/>), so there no condition exists and the function keeps what its
    /// operations give. Returns whether the reference is in error: its result is then <see cref="ArgumentError(string)"/>'s.</summary>
    internal bool ReturnedValueError(string detail)
    {
        if (!DialectBehaviors.IsActive(DialectBehavior.IncorrectReturnedValueIsArgumentError, engine.Edition)) return false;
        ArgumentError(detail);
        return true;
    }

    /// <summary>An argument breach that has no result to return (an ALL subscript over no occurrence, an empty argument list for a
    /// variadic function, §2023:15.3 AR14), never completes: the condition is raised when checking is enabled
    /// (<see cref="ArgumentError(string)"/>; at COBOL-85 that already terminates), else the run unit terminates with no condition
    /// raised (<see cref="ExceptionEngine.UncheckedAbort"/>), the implementor-defined outcome §2023:15.3 AR14 leaves for a function reference.
    /// Returns the stop to throw.</summary>
    /// <param name="detail">The function and what is wrong with the argument, with the rule; the text of the
    /// message.</param>
    public CobolImplementorFatalException ArgumentFunctionViolation(string detail)
    {
        ArgumentError(detail);
        return ExceptionEngine.UncheckedAbort("EC-ARGUMENT-FUNCTION", detail);
    }

    /// <summary>The TEXT twin of <see cref="ArgumentError(string)"/>: raise EC-ARGUMENT-FUNCTION identically
    /// (same fatal path, same checking gate) and, checking off, hand back a <b>zero-length value</b> as the
    /// result of the function reference instead of the numeric zero.</summary>
    /// <param name="detail">The function and what is wrong with the argument, with the rule; the text of the
    /// message.</param>
    /// <remarks><para>One mechanism, one place. The numeric half of "raise, then substitute"
    /// is <see cref="ArgumentError(string)"/>'s own <c>return 0</c>; this is the text half. Raise and substitute are one
    /// expression here, so a string-returning guard cannot raise in one statement and write a different substitute
    /// in the next.</para>
    /// <para>This method does not decide that the answer is zero length, the call site's citation does, and
    /// the two provenances are different obligations that must each be cited on their own:</para>
    /// <list type="bullet">
    /// <item>the STANDARD itself mandates it, §2023:15.87.4 RV1, "the returned value is of zero length"; or</item>
    /// <item>the standard hands the result to the implementor (§2023:15.3 AR14, §2023:15.4) and docs/conformance
    /// writes the determination down, row <c>DOC-A.1-90</c>, whose zero-length class is every function whose
    /// returned length is itself derived from the rejected argument, and row <c>DOC-A.1-93</c>, a returned
    /// value past the documented maximum (<c>TextFunctions.ReturnedValueMaximum</c>).</item>
    /// </list>
    /// <para>So a rejected text function does not automatically come here. Its sibling
    /// <see cref="ArgumentErrorSpaces(string, int)"/> carries row DOC-A.1-90's OTHER text class: the general
    /// alphanumeric/national "spaces" clause, for a function whose returned length is fixed by something that
    /// survives the rejection (the function itself for <c>CHAR</c> / <c>CHAR-NATIONAL</c>, the locale for the
    /// <c>LOCALE-DATE</c> / <c>LOCALE-TIME</c> family).</para></remarks>
    public string ArgumentErrorZeroLength(string detail)
    {
        ArgumentError(detail);      // the raise, the fatal path and the checking gate stay in one place
        return ArgumentSubstitute.ZeroLength;
    }

    /// <summary>The other text twin of <see cref="ArgumentError(string)"/>: raise EC-ARGUMENT-FUNCTION
    /// identically, same fatal path, same checking gate, and, checking off, hand back
    /// <paramref name="positions"/> <b>spaces</b>, docs/conformance row <c>DOC-A.1-90</c>'s general clause
    /// for an alphanumeric or national result ("the zero value of the type the function returns").</summary>
    /// <param name="detail">The function and what is wrong with the argument, with the rule; the text of the
    /// message.</param>
    /// <param name="positions">The length of the result, in positions.</param>
    /// <remarks><para>This method does not decide either the class or the length, the call site's citation
    /// does, which is why <paramref name="positions"/> has no default. Row DOC-A.1-90 settles the class by
    /// asking what determines the returned item's length:</para>
    /// <list type="bullet">
    /// <item>the rejected argument determines it, nothing survives, so the answer is the zero-length value and
    /// the site belongs at <see cref="ArgumentErrorZeroLength(string)"/> instead;</item>
    /// <item>the function fixes it,<c>CHAR</c> / <c>CHAR-NATIONAL</c> return exactly one character position
    /// (§2023:15.15.4 / §2023:15.16.4), so one space;</item>
    /// <item>something else that survives the rejection fixes it, the locale, for <c>LOCALE-DATE</c>,
    /// <c>LOCALE-TIME</c> and <c>LOCALE-TIME-FROM-SECONDS</c> (§2023:15.52.4 / §2023:15.53.4 / §2023:15.54.4 RV3, "the
    /// length of the returned value depends on the format indicated in the locale"). Rejecting argument-1 does
    /// not disturb the locale, so the zero-length class does not reach these and the general clause does. The
    /// locale's format is a culture pattern (determination L10) whose rendered width varies with the VALUE as
    /// well as the format, so no single "length the locale would have produced" exists once the value is
    /// rejected; the standard's own answer for an alphanumeric function whose length is content-derived and
    /// whose content is absent is <b>one alphanumeric space character</b> (§2023:15.30.3 RV1), and row DOC-A.1-90
    /// adopts it here.</item>
    /// </list></remarks>
    public string ArgumentErrorSpaces(string detail, int positions)
    {
        ArgumentError(detail);      // the raise, the fatal path and the checking gate stay in one place
        return ArgumentSubstitute.Spaces(positions);
    }
}
