// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

/// <summary>
/// The EC exception-condition slice of the Roslyn backend (ISO/IEC 1989:2023 §2023:14.6.13;
/// CONDITIONS_EXCEPTIONS_DESIGN D9–D12 as-built): renders the per-statement guards a
/// <see cref="BoundEcChecked"/> wrapper carries, the RAISE/RESUME statements, and the GENERATED dispatch
/// machinery — <c>__EcDispatch</c> (the §2023:14.9.49.4 GR3c–g Format-3 selector over the program's USE AFTER
/// EXCEPTION CONDITION declaratives) and <c>__IoCheckEc</c> (the §2023:9.1.13.1 status→EC bridge). EVERY artifact here
/// is gated: a compilation group with no enabling TURN, no F3, no RAISE/RESUME/RAISING and no EXCEPTION-*
/// function emits byte-identical source to a pre-EC build (the zero-scaffolding invariant, SSOT §18.16).
/// <para><b>The dispatch result protocol</b> (shared by <c>__RunUse</c>/<c>__EcDispatch</c>/<c>__IoCheckEc</c>) is the
/// runtime's <see cref="DispatchResult"/>: every value is rendered by NAME (<c>DispatchResult.Normal</c>,
/// <c>ResumeNext</c>, <c>NoHandler</c>, <c>HandledNonfatal</c>, <c>NotNormal</c>) and every question a consumer asks
/// by PREDICATE (<c>IsTransfer</c>, <c>SuppressesFatal</c>, <c>TerminatesSortMerge</c>), never by a bare literal —
/// <c>DispatchResultProtocolDriftTests</c> pins that. The values' meanings are
/// documented once, on <see cref="DispatchResult"/>.</para>
/// </summary>
internal sealed partial class EcEmitter(EmitContext ctx, EcState ecState, DispatchState dispatch, IStatementSink statements)
{
    /// <summary>⛔ THE NODE TWIN OF <see cref="EcDispatchExpr"/> (kb/Work PB6902): the same selection, over the unit's own class <paramref name="self"/>, for a member the
    /// program shell declares as a node (<c>INonfatalSelector.NonfatalDispatch</c>). The two read the one choice (<see cref="Selector"/>), so they cannot disagree.</summary>
    public EmitExpr EcDispatchNode(EmitBuilder b, ModuleType self, EmitExpr ecName, EmitExpr file) =>
        Selector is { } selector
            ? b.Call(new MethodRef(self, selector, [SelectorText, SelectorText], SelectorResult, false, 0), b.Load(b.ThisAt(self)), ecName, file)
            : b.Constant(SelectorResult, DispatchResult.NoHandler);

    /// <summary>The selector method the unit's raise sites call (<c>__EcPerform</c> under a Format-3 PERFORM, else <c>__EcDispatch</c> under Format-3 declaratives), or null
    /// when it has neither and the answer is the no-declarative constant: the one choice <see cref="EcDispatchExpr"/> and <see cref="EcDispatchNode"/> state.</summary>
    private string? Selector => ctx.Element.UnitHasF3Perform ? "__EcPerform" : ctx.Element.UnitHasF3 ? "__EcDispatch" : null;

    private static readonly PrimitiveType SelectorText = new(Primitive.String);
    private static readonly PrimitiveType SelectorResult = new(Primitive.Int32);

    /// <summary>Does <see cref="EcDispatchExpr"/> render a real selector for this unit (rather than the
    /// no-declarative constant)? Asked by the two emissions that must AGREE with it and with each other: the
    /// <c>INonfatalSelector.NonfatalDispatch</c> override (ProgramEmitter — the runtime raise path's entry into the
    /// selection) and the RESUME landing the same path needs (<see cref="EmitGatesOrInner"/>). If one were
    /// emitted without the other a <c>RaiseResumeSignal</c> would have no landing site, so the condition is
    /// spelled ONCE here rather than at both (kb/Work PB367b).</summary>
    public bool UnitHasDispatchFunnel => ctx.Element.UnitHasF3 || ctx.Element.UnitHasF3Perform;

    /// <summary>The declarative scope a format 1 SORT registers with itself (<c>CobolSort.RegisterFormat1Sort</c>) for
    /// §2023:14.9.40.4 GR17: the emitted <c>__useActive</c> exactly when this scope's <c>__RunUse</c> asks
    /// <c>CobolSort.AfterUseProcedure</c> — the EC-model form over at least one DECLARATIVE id
    /// (<c>DispatchEmitter.EmitRunUseBody</c>) — else null. Without an EC-model declarative no USE procedure of THIS
    /// scope can return having completed not normally (RESUME and the fatal-in-scope mark are EC-model facts, and EXIT
    /// PROGRAM, GOBACK and STOP unwind through the SORT statement's <c>finally</c>, which ends it), so the SORT has no
    /// own action to land — but it still registers, because another element's USE procedure can terminate it.</summary>
    public string? SortUseScope => ecState.Active && ctx.Element.DeclCount > 0 ? "__useActive" : null;

    // ── The BoundEcChecked wrapper (the statement EC context + the EC-ARGUMENT-FUNCTION ambient gate) ────────

    /// <summary>The NONFATAL ambient per-statement EC gates — each rides a run-unit-scoped
    /// <c>ExceptionState.XxxChecking</c> flag its runtime raise site consults, set inside the statement's checking scope (no
    /// catch, no throw — nonfatal ⇒ the raise only records the last exception status). Fixed order for
    /// byte-stability of the generated wrapper (a statement enabling one emits exactly the pre-generalization
    /// output). The fatal twins (EC-ARGUMENT-FUNCTION) stay in <see cref="EmitArgOrPlain"/> — they need a catch.</summary>
    internal static readonly (string Ec, string Flag)[] NonfatalAmbientGates =
    [
        ("EC-DATA-CONVERSION", "DataConversionChecking"),   // §2023:15.19.4 RV1/r3 — CONVERT / DISPLAY-OF / NATIONAL-OF
        ("EC-BOUND-OVERFLOW", "BoundOverflowChecking"),     // §2023:8.5.1.9.6 GR1 — OCCURS DYNAMIC implicit growth
        ("EC-BOUND-SET", "BoundSetChecking"),               // §2023:14.9.39.4 GR30 — OCCURS DYNAMIC explicit SET
        // These two rows are the ONLY enablement mechanism of their raises: the (flag, name) pair puts them inside the
        // §2023:14.6.13.1.4 #3 selection the engine runs, with no carrier or argument of their own.
        ("EC-RANGE-INVALID", "RangeInvalidChecking"),       // §2023:14.7.8 GR2 — an inverted alphanumeric/national THRU range
        ("EC-STORAGE-NOT-AVAIL", "StorageNotAvailChecking"),// §2023:14.9.39 F16 GR37/GR38 — a dynamic-length resize
        // The Report Writer's NONFATAL raise sites, all raised while a GENERATE or
        // TERMINATE produces the report. Each resumes where §2023:14.9.16.4 GR8 / §2023:14.9.46.4 GR5 put it — "at the next
        // report item, line, or report group, whichever follows in logical order": ReportGroupPresentation.PresentLine abandons
        // an overlapping LINE and, past the page limit, the rest of the GROUP; CobolReport.Place abandons an
        // overlapping ITEM; a page-width violation is truncated and printed as §2023:13.18.14.4 GR5 states outright.
        // EC-REPORT-NOT-TERMINATED is the CANCEL statement's, raised by ProgramTable.Cancel after the implicit CLOSE of a file with an
        // active report (§2023:14.9.5.4 GR9; §2023:14.9.6.4 GR5) — an explicit CLOSE decides it at compile time.
        ("EC-REPORT-NOT-TERMINATED", "ReportNotTerminatedChecking"),
        ("EC-REPORT-LINE-OVERLAP", "ReportLineOverlapChecking"),// §2023:13.18.35.4 GR3 — overlapping report lines (GENERATE / TERMINATE)
        ("EC-REPORT-PAGE-LIMIT", "ReportPageLimitChecking"),    // §2023:13.18.35.4 GR2 — a report group split between two pages
        ("EC-REPORT-COLUMN-OVERLAP", "ReportColumnOverlapChecking"),// §2023:13.18.14.4 GR4 — two printable items in one column
        ("EC-REPORT-PAGE-WIDTH", "ReportPageWidthChecking"),    // §2023:13.18.14.4 GR5 — a printable item past the page width
    ];

    /// <summary>The FATAL ambient per-statement EC gates — each rides an <c>ExceptionState.XxxChecking</c> flag its
    /// runtime raise site consults; a raise throws <see cref="Runtime.Exceptions.CobolFatalException"/> which the
    /// statement guard catches for USE F3 dispatch (RESUME) else re-throws to terminate. Fixed order for
    /// byte-stability. (Nonfatal twins live in <see cref="EmitGatesOrInner"/>'s save/set/restore scope — they need no
    /// catch.) <c>ExceptionRaiseHelperDriftTests</c> reads BOTH tables: the flag named here for an exception-name
    /// is asserted to be the flag the runtime helper that raises that name actually reads.</summary>
    internal static readonly (string Ec, string? Flag)[] FatalAmbientGates =
    [
        ("EC-ARGUMENT-FUNCTION", "ArgumentFunctionChecking"),   // §2023:15.3 — intrinsic argument/domain error
        ("EC-BOUND-REF-MOD", "BoundRefModChecking"),            // §2023:8.4.3.3.4 — ref-mod out of range / zero-length
        ("EC-DATA-NOT-FINITE", "FloatNotFiniteChecking"),       // §2023:14.6.13.2 GR3 — NaN/±Inf float sending operand
        ("EC-DATA-OVERFLOW", "FloatOverflowChecking"),          // §2023:14.9.25.4 GR6d.4a — MOVE overflows a float receiver / a floating-point edited one
        ("EC-DATA-INCOMPATIBLE", "DataIncompatibleChecking"),   // §2023:14.6.13.2 GR2 — a fixed-point numeric sending item whose content fails its numeric class condition; rule 4 — a de-editing MOVE from impossible edited content
        ("EC-RANGE-PERFORM-VARYING", "PerformVaryingChecking"), // §2023:14.9.28.4 GR3 — index-name varied from a non-positive item
        ("EC-DATA-PTR-NULL", "DataPtrNullChecking"),            // §2023:13.18.5.4 GR3 / §2023:14.9.39 F10 GR18 — NULL data-address
        ("EC-BOUND-PTR", "BoundPtrChecking"),                   // §2023:13.18.5.4 GR4 — address neither NULL nor valid
        ("EC-SIZE-ADDRESS", "SizeAddressChecking"),             // §2023:14.9.39.4 GR19 — a SET UP/DOWN BY amount that does not evaluate to an integer
        ("EC-RANGE-PTR", "RangePtrChecking"),                   // §2023:14.9.39.4 GR20 — the NEW ADDRESS outside the implementor data-pointer range (DOC-A.1-216)
        ("EC-BOUND-SUBSCRIPT", "BoundSubscriptChecking"),       // §2023:8.4.2.3.4 GR2 — subscript outside 1..highest
        ("EC-BOUND-ODO", "BoundOdoChecking"),                   // §2023:13.18.38.4 GR7 — DEPENDING value outside int-1..int-2
        ("EC-RANGE-INSPECT-SIZE", "RangeInspectSizeChecking"),  // §2023:14.9.22.4 GR14/GR15/GR22 — an INSPECT operand pair of unequal size
        ("EC-RANGE-INDEX", "RangeIndexChecking"),               // §2023:13.18.38.4 GR2 / §2023:14.9.39.4 GR2a.1 b + GR4 a) — an index driven outside the implementor range
        // The *-ARG-OMITTED trio — one rule per activated-element kind, raised at the formal's guarded reference
        // by OmittedFormal; the binder queries exactly the current element's name.
        ("EC-PROGRAM-ARG-OMITTED", "ProgramArgOmittedChecking"),// §2023:14.9.4.4 GR12 — reference in a called program to an omitted formal
        ("EC-FUNCTION-ARG-OMITTED", "FunctionArgOmittedChecking"),// §2023:8.4.3.2.4 GR8 — the same reference in an activated function
        ("EC-OO-ARG-OMITTED", "OoArgOmittedChecking"),          // §2023:14.9.23.4 GR10 — the same reference in an invoked method
        ("EC-OO-RESOURCE", "OoResourceChecking"),               // §2023:16.2.1.2 GR2 — BASE's New could not create the object
        ("EC-OO-CONFORMANCE", "OoConformanceChecking"),         // §2023:8.4.3.5.4 GR2–GR6 — an object-view's run-time conformance check
        // ⛔ EC-PROGRAM-NOT-FOUND OF A program-address-identifier OPERAND: the raise site is
        // ProgramRegistry.EntryOfOperand, an unconditional fatal throw whose only switch is the carrying statement's
        // compile-time TURN state (PtrEmitter.ProgramAddressText renders `checkNotFound: true` exactly when this name
        // is enabled at the statement), so there is no ambient flag — the row gives the statement its try/catch and
        // the condition its way to a declarative. SET … TO ENTRY and a CALL argument raise it through their own
        // shapes (EmitSetEntry's in-statement selection; CobolCallException), which this catch never sees.
        ("EC-PROGRAM-NOT-FOUND", null),                         // §2023:8.4.3.13.4 GR4 — a program-address-identifier operand's locate miss
        // FLAGGED, as every condition whose raise site runs inside the guard: §2023:14.9.23.4 GR5 ("If identifier-1
        // is null, the EC-OO-NULL exception condition is set to exist and execution of the INVOKE statement is terminated") and
        // GR7b (the method is not found, or its activation's resources are not available) raise only when checking is enabled
        // at the INVOKE (§2023:14.6.13.1.1). The receiver guard (CobolObject.RequireNonNull), the universal dispatch's root
        // (CobolObject.__CobolInvoke) and the method's resource check (ActivationStack.RequireForMethod, at the head of the
        // method body, before the method's checking baseline opens) read the flag; unchecked, each terminates the run unit
        // with no condition raised, since a typed-native INVOKE has no receiver or method to proceed with.
        ("EC-OO-NULL", "OoNullChecking"),                       // §2023:14.9.23.4 GR5 — INVOKE on a null receiver
        ("EC-OO-METHOD", "OoMethodChecking"),                   // §2023:14.9.23.4 GR7b — method could not be located
        // FLAGGED too: §2023:14.9.23.4 GR7c raises only when checking is enabled in BOTH
        // elements, and this flag is how the ACTIVATOR's half reaches the callee's __CobolInvoke, which runs
        // synchronously inside the guard. The method's half is a compile-time literal (OoEmitter.OoUnivStop).
        ("EC-OO-UNIVERSAL", "OoUniversalChecking"),             // §2023:14.9.23.4 GR7c — universal-INVOKE conformance
        // The EC-EXTERNAL trio: FLAGGED for the same reason as EC-OO-UNIVERSAL — the flag IS
        // §2023:14.8.4.1's ACTIVATING-element half, read by every activation boundary before the activated element's
        // checking scope opens (ProgramTable.CallProgram for a CALL or function activation; the method prologue's
        // ExternalStore.DescribeAtMethodActivation for an INVOKE, §2023:14.9.23.4 GR7d). The catch arm takes the
        // method arm's CobolFatalException; a CALL's failure is a CobolCallException its own partition handles.
        ("EC-EXTERNAL-FORMAT-CONFLICT", "ExternalFormatConflictChecking"),   // §2023:14.8.4.3
        ("EC-EXTERNAL-DATA-MISMATCH", "ExternalDataMismatchChecking"),       // §2023:14.8.4.2
        ("EC-EXTERNAL-FILE-MISMATCH", "ExternalFileMismatchChecking"),       // §2023:14.8.4.4
        // FLAGGED for the same reason — Table 13's EC-FLOW-APPLY-COMMIT is the "Invocation of a runtime
        // element with an APPLY COMMIT clause in effect by a runtime element for which commit and rollback is not
        // permitted", the ACTIVATING element's condition (§2023:12.4.6.3.4 GR3/GR4). The CALL's guard sets the flag, the
        // activation boundary latches it before the callee's checking scope opens (ProgramTable.CallProgram), and the
        // clause's activation raises under the latch (TransactionControl.Activate).
        ("EC-FLOW-APPLY-COMMIT", "FlowApplyCommitChecking"),
        ("EC-FLOW-SEARCH", "FlowSearchChecking"),               // §2023:14.9.39.4 GR31 — capacity SET during a SEARCH
        ("EC-FLOW-USE", "FlowUseChecking"),                     // §2023:14.9.49.4 GR2 — a USE procedure re-entered while active
        // §2023:14.9.18.4 GR6 — a GOBACK executed within the RANGE of one of THIS program's GLOBAL declaratives.
        // The row gives the name a raise site and a gate, so `>>TURN EC-FLOW-GLOBAL-GOBACK CHECKING ON` wires the check.
        ("EC-FLOW-GLOBAL-GOBACK", "FlowGlobalGobackChecking"),  // §2023:14.9.18.4 GR6 — GOBACK in a global declarative's range
        // §2002:14.8.13.3 GR2 / §2014:14.9.13.3 GR2 — an EXIT PROGRAM, EXIT FUNCTION or EXIT METHOD executed within the range
        // of a global declarative of the same element. A row at EVERY edition is harmless: from 2023 no statement declares the
        // name (§2023 states no rule that sets it, DialectBehavior.FlowGlobalExitIsNeverSet), so no gate ever reads it.
        ("EC-FLOW-GLOBAL-EXIT", "FlowGlobalExitChecking"),
        // The sort-merge flow conditions. Each rides a flag CobolSort's statement entry consults against the store's phase,
        // so `>>TURN EC-FLOW-RELEASE CHECKING ON` wires the check.
        ("EC-FLOW-RELEASE", "FlowReleaseChecking"),             // §2023:14.9.32.4 GR1 — RELEASE outside its SORT's input procedure
        // The commit-and-rollback flow conditions, each read by TransactionControl at the statement's
        // entry. (EC-FLOW-APPLY-COMMIT's row is with the activation-boundary rows above.)
        ("EC-FLOW-COMMIT", "FlowCommitChecking"),               // §2023:14.9.7.4 GR2 — COMMIT under a recursive element or a SORT/MERGE
        ("EC-FLOW-ROLLBACK", "FlowRollbackChecking"),           // §2023:14.9.36.4 GR2 — ROLLBACK under a recursive element or a SORT/MERGE
        ("EC-FLOW-RETURN", "FlowReturnChecking"),               // §2023:14.9.34.4 GR1 — RETURN outside its SORT/MERGE's output procedure
        ("EC-SORT-MERGE-RETURN", "SortMergeReturnChecking"),    // §2023:14.9.34.4 GR3 — RETURN after the at end condition in the same output procedure
        // The sort-merge STATEMENT conditions. Each has a flag and a raise site, so `>>TURN EC-SORT-MERGE CHECKING ON` wires the
        // check and a SORT … GIVING an open file reaches its declarative. Each rides a flag CobolSort consults at the
        // point its rule names; when the SORT/MERGE itself raised it, VerbDisposes hands the disposition to the verb.
        ("EC-SORT-MERGE-ACTIVE", "SortMergeActiveChecking"),    // §2023:14.9.40.4 GR10/GR13, §2023:14.9.24.4 GR8 — a SORT/MERGE/RELEASE/RETURN a running procedure may not execute
        ("EC-SORT-MERGE-FILE-OPEN", "SortMergeFileOpenChecking"),// §2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7/GR12 — a USING/GIVING file already open
        ("EC-SORT-MERGE-RELEASE", "SortMergeReleaseChecking"),  // §2023:13.18.43.4 GR14/GR19, §2023:14.9.40.4 GR12b, §2023:14.9.24.4 GR7b — record size outside the SD's range
        ("EC-SORT-MERGE-SEQUENCE", "SortMergeSequenceChecking"),// §2023:14.9.24.4 GR6 — a MERGE USING file out of KEY order
        // The Report Writer's four statement-precondition conditions. Each rides a flag its
        // runtime raise site in CobolReport consults; each is Table 13 Fatal, and each leaves the verb
        // unexecuted whether or not the raise happens (the standard states every lenient outcome outright).
        ("EC-FLOW-REPORT", "FlowReportChecking"),               // §2023:14.9.49.4 GR10 — RWCS verb inside a BEFORE REPORTING range
        ("EC-REPORT-ACTIVE", "ReportActiveChecking"),           // §2023:14.9.21.4 GR2  — INITIATE of an active report
        ("EC-REPORT-INACTIVE", "ReportInactiveChecking"),       // §2023:14.9.16.4 GR7 / §2023:14.9.46.4 GR1 — GENERATE/TERMINATE of an inactive report
        ("EC-REPORT-FILE-MODE", "ReportFileModeChecking"),      // §2023:14.9.21.4 GR3  — INITIATE with the connector not open OUTPUT/EXTEND
        // A sum counter's size error (§2023:13.18.54.4 GR3, at the GENERATE that adds) and the presentation
        // of a counter whose size error indicator is set (GR4, at the GENERATE / TERMINATE that prints it). Unlike its
        // four neighbours the lenient outcome is not "the verb does nothing": the counter keeps the ADD-with-SIZE-ERROR
        // result and the printable item is spaces, whether or not the raise happens.
        ("EC-REPORT-SUM-SIZE", "ReportSumSizeChecking"),        // §2023:13.18.54.4 GR3 / GR4 — overflow of a sum counter
        // A VARYING FROM/BY expression that evaluates to a noninteger value, raised by the compose of
        // the line that carries the counter (the GENERATE / TERMINATE that prints it). The lenient outcome is GR5's
        // undefined print-line content: the counter takes the value's integer part.
        ("EC-REPORT-VARYING", "ReportVaryingChecking"),         // §2023:13.18.64.4 GR5 — VARYING clause expression noninteger
        ("EC-BOUND-TABLE-LIMIT", "BoundTableLimitChecking"),    // §2023:14.9.39.4 GR30 — growth past the implementor max
        ("EC-ORDER-NOT-SUPPORTED", "OrderNotSupportedChecking"),// §2023:15.85.4 RV2 — STANDARD-COMPARE's ordering table / level unavailable
        ("EC-LOCALE-MISSING", "LocaleMissingChecking"),        // §2023:14.9.39.4 GR24 / §2023:8.2.1 — a locale not available (SET LOCALE; a named IS LOCALE sequence at use)
        ("EC-LOCALE-INVALID-PTR", "LocaleInvalidPtrChecking"), // §2023:14.9.39.4 GR21 — SET LOCALE through a pointer that holds no saved locale
        ("EC-LOCALE-INCOMPATIBLE", "LocaleIncompatibleChecking"),// §2023:8.8.4.2.11 / L6 — a locale comparison over an ill-formed operand
        ("EC-LOCALE-INVALID", "LocaleInvalidChecking"),        // §2023:8.2.1 — a locale operation over incomplete locale content (no culture data)
        ("EC-LOCALE-SIZE", "LocaleSizeChecking"),              // §2023:13.18.40.5 GR14 b — locale editing truncated a non-zero, non-suppressed character
        // ⛔ THE EC-SIZE FAMILY FOR NON-ARITHMETIC STATEMENTS. §2023:14.7.5: the size error condition "may
        // occur as a result of … the evaluation of an arithmetic expression" — a condition, a function argument, a
        // subscript, an INVOKE argument — and without a SIZE ERROR phrase the level-3 EC-SIZE-* "is set to exist,
        // and processing proceeds as specified in 14.6.13.1.3". The raise sites are unconditional throws of
        // CobolSizeError (a CobolFatalException), so FLAG = null exactly as for EC-PROGRAM-NOT-FOUND; the entry gives such a
        // statement its try/catch so the condition reaches a USE declarative / PERFORM WHEN (#4/#5) or terminates
        // (#7). ARITHMETIC statements are EXCLUDED below (IArithmeticStatement): EmitArith owns their §2023:14.7.5 shape
        // (phrase, EC-SIZE handling, fatal default) and a second guard would dispatch the same condition twice.
        ("EC-SIZE-OVERFLOW", null),                             // §2023:14.7.5 cases 5/7 — an intermediate past its range
        ("EC-SIZE-UNDERFLOW", null),                            // §2023:14.7.5 cases 5/7 — a nonzero intermediate nearer to zero than its range (the row lets the condition the checked binary64 operators raise reach a declarative)
        ("EC-SIZE-ZERO-DIVIDE", null),                          // §2023:14.7.5 case 2 — a zero divisor
        ("EC-SIZE-EXPONENTIATION", null),                       // §2023:14.7.5 case 1 — the exponentiation rules violated
        // The EC-SIZE family's one RUN-TIME reader is the report compose a GENERATE or TERMINATE runs, compiled outside
        // every statement: those two statements alone carry it there (ExceptionState.SizeOverflowChecking,
        // SizeUnderflowChecking and SizeTruncationChecking, one per name — EcState.SizeCheckRows), through this same
        // OpenGateFlags scope (ReportWriterEmitter.EmitPresenting) — every other render and store
        // selects its kernel at compile time. These rows stay null-flagged.
        ("EC-SIZE-TRUNCATION", null),                           // §2023:14.7.4.3 GR7 / §2023:11.9.11.2 GR3d — a PROHIBITED-inexact intermediate
    ];

    /// <summary>The FLAGGED gates whose flag is an ACTIVATING-ELEMENT HALF, not a raise-site switch: "enabled in both the
    /// activating and activated" (§2023:14.8.4.1 for the EC-EXTERNAL trio, §2023:14.9.23.4 GR7c for EC-OO-UNIVERSAL), so the
    /// flag is read by an ACTIVATION BOUNDARY — <c>ExceptionEngine.ExternalActivatingMask</c> at the CALL boundary and
    /// a method prologue, a generated <c>__CobolInvoke</c> — and never by an <c>ExceptionEngine …Error</c> helper.
    /// Derived from <see cref="Binding.Model.ExternalConditions.Names"/> so a fourth checkable EC-EXTERNAL name
    /// joins by construction; <c>ExceptionRaiseHelperDriftTests</c> exempts exactly these from the helper census and
    /// asserts the EC-EXTERNAL flags' boundary reader instead.</summary>
    internal static readonly IReadOnlySet<string> ActivatingHalfGates =
        new HashSet<string>([.. Binding.Model.ExternalConditions.Names, "EC-OO-UNIVERSAL"], StringComparer.Ordinal);

    /// <summary>⛔ §2023:14.6.13.1.3 GR2 — "If the executed statement is a MERGE or SORT statement, then the rules for
    /// those statements apply" — precedes the declarative-then-terminate of 5) and the run-unit termination of 7).
    /// True for a SORT or MERGE statement's guard, whose catch then disposes of every condition the runtime marked
    /// <c>RaisedBySortMerge</c> by the verb: the applicable declarative runs, the statement is terminated and
    /// execution continues after it — the reading <c>__IoCheckEc(…, __verbRule: true)</c> applies to the implicit
    /// transfers' I-O statuses (docs/CONFORMANCE.md §3 D-SMA). The mark, not the exception-name,
    /// decides, because the rule keys on the statement that EXECUTED: <c>CobolSort</c> sets it on whatever its
    /// statement entries raise (an EC-SORT-MERGE-* condition, an EC-LOCALE-* one from a locale-collated key), while a
    /// condition from a statement of an input or output procedure — or the same EC-SORT-MERGE names raised by a
    /// RELEASE or RETURN — arrives unmarked and keeps 5)/7).
    /// <para>⛔ ONLY FROM 2023 (VCR row 7.133, <see cref="DialectBehavior.SortMergeStatementDisposesItsFatalConditions"/>):
    /// §2014:14.6.12.1.2 and §2002:14.5.12.1.2 have no such item — a fatal exception condition runs the applicable declarative
    /// and "If execution of the declarative completes normally the execution of the run unit is terminated abnormally", so at
    /// <c>--std 2002</c> and <c>2014</c> the SORT/MERGE guard keeps the general fatal disposition like every other statement's.
    /// <see cref="SortEmitter"/>'s implicit-transfer hooks ask this one predicate too
    /// (<see cref="SortMergeDisposesFatalConditions"/>).</para></summary>
    internal static bool VerbDisposes(BoundStatement inner, int dialectLevel) =>
        inner is BoundSort or BoundMerge && SortMergeDisposesFatalConditions(dialectLevel);

    /// <summary>Does the edition compiled for hand a SORT/MERGE's own fatal conditions (its raises and the fatal status of
    /// an implicit transfer) to the verb's rules — §2023:14.6.13.1.3 GR2 — rather than to the general fatal procedure?</summary>
    internal static bool SortMergeDisposesFatalConditions(int dialectLevel) =>
        DialectBehaviors.IsActive(DialectBehavior.SortMergeStatementDisposesItsFatalConditions, dialectLevel);

    // ── The EC-SIZE family over the checked-arithmetic shape (§2023:14.7.5 ↔ Table 13) ───────────────────────────

    /// <summary>Is <paramref name="ec"/> enabled for the statement being emitted? The general form of
    /// <see cref="EnabledSizeNames"/> — an emitter needs it whenever a rule's SHAPE (not merely a raise) depends
    /// on checking being on, so that the checking-off output stays byte-identical. §2023:14.7.6's CORRESPONDING
    /// deferral region is the first such caller.</summary>
    public bool Enabled(string ec) =>
        ecState.Info?.Enabled.Any(p => string.Equals(p.Ec, ec, StringComparison.Ordinal)) ?? false;

    /// <summary>The EC-SIZE-* names the current statement has enabled (empty list when none / no wrapper).</summary>
    public List<string> EnabledSizeNames() =>
        ecState.Info?.Enabled.Where(p => p.Ec.StartsWith("EC-SIZE-", StringComparison.Ordinal)).Select(p => p.Ec).ToList()
        ?? [];

    // ── The EC-OVERFLOW family (STRING/UNSTRING, §2023:14.9.43.4 GR8b / §2023:14.9.48.4 GR16b) ─────────────────────────────

    /// <summary>Is <paramref name="ecName"/> enabled at the statement currently being emitted (§2023:7.3.25.4 GR6, as
    /// folded at bind time into the <see cref="BoundEcChecked"/> wrapper)? The ONE question every
    /// CHECKING-GATED emission asks before writing a raise site, so "emit nothing when checking is off" is one
    /// predicate rather than a repeated null-and-Any test.</summary>
    public bool EnabledHere(string ecName) =>
        ecState.Info is { } info && info.Enabled.Any(p => p.Ec == ecName);

    // ── The EC-I-O bridge (the per-statement hook variant; §2023:9.1.13.1) ────────────────────────────────────────

    /// <summary>The enabled EC-I-O (name → mask bit) pairs of the current statement for <paramref name="file"/>,
    /// or 0 when none (the caller then emits the plain F1 hook). A null <paramref name="file"/> asks for the pairs
    /// declared with no file — enabled only by a directive that names no file (<c>TurnState.Fold</c>) — the checking of
    /// a file this element does not describe (<c>SequentialIoEmitter.EmitForeignFileIoCheck</c>).</summary>
    public int IoMaskFor(FileModel? file)
    {
        if (ecState.Info is null) return 0;
        int mask = 0;
        foreach (var (ec, f, _) in ecState.Info.Enabled)
            if (ReferenceEquals(f, file))
                mask |= ExceptionCatalog.IoBit(ec);
        return mask;
    }

    /// <summary>The WITH-LOCATION subset of <see cref="IoMaskFor"/> — same bit positions, so the generated
    /// <c>__IoCheckEc</c> answers §2023:15.32.3 RV1 PER EC-I-O name: the status→EC mapping picks the raised name at
    /// runtime, and one file's <c>EC-I-O-AT-END … WITH LOCATION</c> must not make its <c>EC-I-O-INVALID-KEY</c>
    /// raise record location information (kb/Work R06).</summary>
    public int IoLocMaskFor(FileModel? file)
    {
        if (ecState.Info is null) return 0;
        int mask = 0;
        foreach (var (ec, f, withLoc) in ecState.Info.Enabled)
            if (withLoc && ReferenceEquals(f, file))
                mask |= ExceptionCatalog.IoBit(ec);
        return mask;
    }

    // ── The generated machinery (__EcDispatch / __IoCheckEc) ─────────────────────────────────────────────────

    /// <summary>Generate <c>__EcDispatch</c> — the Format-3 declarative selector (ISO §2023:14.9.49.4 GR3c–g): the
    /// USE statements are analyzed in SOURCE order within each tier — file+level-3, file+level-2, level-3,
    /// level-2, level-1 (EC-ALL) — and the FIRST match runs (GR3: "no other declaratives are executed"). Level-2
    /// matching uses the catalog's longest-family-prefix predicate (so the open EC-USER-* names select
    /// correctly). The GR3g outward-GLOBAL continuation is realized only on the I-O path (the existing F1
    /// <c>__RunGlobalUse</c> walk) — recorded in the deep-dive. A program class's member is returned as a node; an OO method's local function is written as text
    /// and null returned.</summary>
    public MethodDecl? EmitDispatchSelector(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6908); an OO method's local function is the same nodes written behind its text header, each selected
        // declarative's __RunUse call (a local function, kb/Work PB6907) a run of its text.
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var @int = new PrimitiveType(Primitive.Int32);
        var keys = self ?? (ctx.UnitType is { } unitType ? new ModuleType(unitType) : null);
        var body = new List<EmitStmt>();
        // The tiers in GR3's order, source order within each; the tier is the bound entry's and the test is the one
        // renderer's that the PERFORM Format-3 WHEN matcher shares (§2023:14.9.28.4 GR17).
        foreach (var tier in Enum.GetValues<ExceptionSelectionTier>())
        {
            bool any = false;
            for (int i = 0; i < decls.Count; i++)
                foreach (var entry in decls[i].EcEntries ?? [])
                    if (entry.Tier == tier)
                    {
                        EmitStmt run;
                        if (self is null) run = TextRun(w, $"return {dispatch.RunUseCall(i, decls[i].Range)};");
                        else run = b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
                        EmitStmt test = b.If(ExceptionSelectionEmitter.Test(b, entry, () => b.Load(b.ParamAt(0, "__ec", str)), () => b.Load(b.ParamAt(1, "__f", str)), keys), b.Block(run));
                        body.Add(any ? test : b.Commented(test, ExceptionSelectionEmitter.Banner(tier)[3..], CommentPlacement.OwnLine));
                        any = true;
                    }
        }
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR3g tail)"));
        var block = b.Block([.. body]);
        if (self is not null)
            return b.Stamp(new MethodDecl("__EcDispatch", [b.Stamp(new ParameterDecl("__ec", str, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", str, Nullability.Oblivious, null))],
                @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        return TextMember(w, $"{MemberMod(asLocal)}int __EcDispatch(string __ec, string __f)", block);
    }

    /// <summary>Generate <c>__EcObjDispatch</c> — the Format-4 exception-OBJECT selector (ISO §2023:14.9.49.4
    /// GR14): a source-order scan ("A declarative is selected for execution by analyzing the USE statements in
    /// a source element in the order in which they are specified"), first match wins.
    /// <para>⛔ GR14 IS A TWO-PASS RULE, and the emitted code is two passes: a) scans the source element's USE
    /// statements in written order for an <i>object-class-name-1</i> entry matching the raised object's class
    /// or a subclass; only if none qualifies does "all of the USE statements in the source element are analyzed
    /// again" and b) scan for an <i>interface-name-1</i> entry the object's IMPLEMENTS clause references. A
    /// single interleaved pass would let an EARLIER interface entry beat a LATER class entry, which GR14 orders
    /// the other way round.</para>
    /// <para>Each pass renders its alternative's OWN CENSUS of emitted C# types as one <c>is</c> or-pattern:
    /// ONE COBOL name is not ONE C# type. GR14 a) selects when the exception object "is a factory object or
    /// instance object of object-class-name-1 or of a subclass of object-class-name-1" — ONE clause naming BOTH
    /// object kinds, and a COBOL class is emitted as TWO DISJOINT C# hierarchies (the instance class and its
    /// sibling <c>__FACTORY_…</c> singleton, each rooted at its base's corresponding half) — so its census is
    /// <see cref="OoClassSymbol.FactoryOrInstanceClrNames"/>; testing only the instance name selected NO
    /// declarative for any factory exception object, silently. GR14 b)'s "described with an
    /// IMPLEMENTS clause that references interface-name-1" is §2023:11.8.4 GR2 (instance objects) / §2023:11.4.4 GR2
    /// (factory objects) as a CLOSURE — the direct IMPLEMENTS, plus anything an implemented interface inherits,
    /// plus anything an inherited class implements — and the emitter renders each emitted HALF of a class with
    /// exactly that closure as its C# interface list, so the one emitted C# interface
    /// (<see cref="OoInterfaceSymbol.ImplementedClrNames"/>) realizes all three legs for both halves.</para>
    /// <para>"Or of a subclass" rides C#'s <c>is</c> in EACH hierarchy, since both mirror INHERITS. GR15
    /// (EXCEPTION-OBJECT references the object on declarative entry) already holds — the raise site set the
    /// register before dispatching. A null object matches nothing (spec-literal: no class describes it) → -3,
    /// the caller's §2023:14.6.13.1.5 conversion.</para></summary>
    public MethodDecl? EmitObjDispatchSelector(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6909); an OO method's local function and an OO class's member are the same nodes written behind their text header,
        // each selected declarative's __RunUse call a run of its text, as __EcDispatch's (kb/Work PB6908).
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var obj = new PrimitiveType(Primitive.Object);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitStmt Run(int i)
        {
            if (self is not null) return b.Return(dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true));
            return TextRun(w, $"return {dispatch.RunUseCall(i, decls[i].Range)};");
        }
        var body = new List<EmitStmt>();
        EmitObjDispatchPass(decls, eo => (eo as BoundEoClass)?.Symbol.FactoryOrInstanceClasses,
            "GR14 a) — object-class-name-1 entries, in the order the USE statements are specified", b, obj, Run, body);
        EmitObjDispatchPass(decls, eo => (eo as BoundEoInterface)?.Symbol.ImplementedClrNames.Select(n => new ClassRef(n)).ToList(),
            "GR14 b) — \"all of the USE statements in the source element are analyzed again\": the interface-name-1 entries", b, obj, Run, body);
        body.Add(b.Commented(b.Return(b.Constant(@int, DispatchResult.NoHandler)), "no qualifying declarative (GR14 b) tail → 14.6.13.1.5)"));
        var block = b.Block([.. body]);
        if (self is not null)
            return b.Stamp(new MethodDecl("__EcObjDispatch", [b.Stamp(new ParameterDecl("__obj", obj, Nullability.Nullable, null))],
                @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        return TextMember(w, $"{MemberMod(asLocal)}int __EcObjDispatch(object? __obj)", block);
    }

    /// <summary>One GR14 pass over the declaratives in source order. <paramref name="census"/> IS the pass:
    /// it returns the emitted C# types the entry's operand selects when the entry belongs to THIS pass, and
    /// null when it belongs to the other one — the same null-means-skip shape the F3 <c>Tier</c> scans use, so
    /// the pass structure and the per-alternative census stay one decision each. A pass with no entries emits
    /// NOTHING — not even its banner — so a unit whose Format-4 declaratives are all class entries carries no
    /// interface-pass scaffolding at all (MEASURED: its whole selector is the GR14 a) banner, one <c>is</c>
    /// test and the tail). Each entry's test is one type pattern per census class, joined by <c>or</c> (rule B13), each typed by
    /// <see cref="CarrierTypes.OfClass"/>: the object classes and interfaces of the compilation (the module's TypeDecls, or a type it only names, <see cref="EmitModule.OoTypes"/>), and the standard
    /// class BASE's halves, which are the runtime's types. <paramref name="run"/> returns declarative <c>i</c>'s selection, the
    /// <c>return __RunUse(…);</c> of the selector's placement.</summary>
    private static void EmitObjDispatchPass(IReadOnlyList<BoundDeclarative> decls, Func<BoundEoOperand, IReadOnlyList<ClassRef>?> census, string banner,
        EmitBuilder b, EmitType obj, Func<int, EmitStmt> run, List<EmitStmt> body)
    {
        bool any = false;
        for (int i = 0; i < decls.Count; i++)
        {
            if (decls[i].Eo is not { } eo || census(eo) is not { } classes) continue;
            EmitPattern pattern = classes.Select(c => (EmitPattern)b.TypePattern(CarrierTypes.OfClass(c))).Aggregate(b.OrPattern);
            EmitStmt test = b.If(b.IsPattern(b.Load(b.ParamAt(0, "__obj", obj)), pattern), b.Block(run(i)));
            body.Add(any ? test : b.Commented(test, banner, CommentPlacement.OwnLine));
            any = true;
        }
    }

    /// <summary>Generate <c>__IoCheckEc</c> — the EC-aware after-verb hook a statement with enabled EC-I-O
    /// checking calls INSTEAD of <c>__IoCheck</c>: the same F1 behavior (phrase short-circuits §2023:9.1.13.1; GR3a/b
    /// file/mode selection; the GR4b outward-GLOBAL walk) plus the §2023:9.1.13.1 status→EC raise (the per-statement
    /// <c>__mask</c> gates by name — checking is per-(name, file) at COMPILE time), the F3 GR3c–g selection
    /// behind the F1 tiers, and the fatal-status default (status 3x/4x/7x/9x + enabled checking → abnormal
    /// termination unless a RESUME redirected — §2023:9.1.13.1 / §2023:14.9.49.4 GR12c; checking off keeps today's
    /// continue-on-error behavior, scout hazard H6), which a SORT/MERGE implicit transfer suppresses with
    /// <c>__verbRule</c> (§2023:14.6.13.1.3 GR2). Returns the resume action, -1 when a procedure completed
    /// normally, or -3 when none applied. A program class's member is returned as a node; an OO unit's is written as text and null returned.</summary>
    public MethodDecl? EmitIoCheckEc(IReadOnlyList<BoundDeclarative> decls, CodeWriter w, bool asLocal)
    {
        // A program class's member is a node (kb/Work PB6908). An OO method's local function and an OO class's member stand in no program class and are written as
        // text behind their header (kb/Work PB6907), the same body built by a builder of their own; there the calls of the selection members (__RunUse, __EcDispatch,
        // __EcPerform: local functions of the method, or members of an OO class no node declares) are runs of their text.
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var str = new PrimitiveType(Primitive.String);
        var flag = new PrimitiveType(Primitive.Boolean);
        var @int = new PrimitiveType(Primitive.Int32);
        EmitExpr Param(int index, string name, EmitType type) => b.Load(b.ParamAt(index, name, type));
        EmitExpr File() => Param(0, "__f", str);
        EmitExpr K(int value) => b.Constant(@int, value);
        EmitStmt Text(string line) => TextRun(w, line);
        var stLocal = b.NewLocal("__st", str);
        var ecLocal = b.NewLocal("__ec", str);
        var enLocal = b.NewLocal("__en", flag);
        var wlLocal = b.NewLocal("__wl", flag);
        var selLocal = b.NewLocal("__sel", @int);
        EmitExpr St() => b.Load(b.LocalAt(stLocal));
        EmitExpr Ec() => b.Load(b.LocalAt(ecLocal));
        EmitExpr En() => b.Load(b.LocalAt(enLocal));
        EmitExpr Sel() => b.Load(b.LocalAt(selLocal));
        EmitExpr Fatal() => IoStatusClass.Fatal(b, St());
        EmitExpr NotVerbRule() => b.Unary(UnaryOp.Not, Param(8, "__verbRule", flag));
        EmitStmt ReturnNormal() => b.Return(K(DispatchResult.Normal));
        EmitExpr NoHandlerYet() => b.Binary(BinaryOp.Equal, Sel(), K(DispatchResult.NoHandler));
        MethodRef Own(string name, ImmutableArray<EmitType> parameters) => new(self!, name, parameters, @int, false, 0);
        // the condition's checking bit of a mask (__mask, __locMask) is set: __ec is not null && (mask & ExceptionCatalog.IoBit(__ec)) != 0
        EmitExpr Enabled(int maskIndex, string mask) => b.Logical(LogicalOp.AndAlso, b.IsNull(Ec(), negated: true),
            b.Binary(BinaryOp.NotEqual, b.Binary(BinaryOp.And, Param(maskIndex, mask, @int), b.Call(RuntimeRefs.ExceptionCatalog.IoBit, null, Ec())), K(0)));
        EmitExpr Location(int index, string name) => b.Conditional(b.Load(b.LocalAt(wlLocal)), Param(index, name, str), b.Constant(str, null));
        var body = new List<EmitStmt>
        {
            b.LocalDecl(stLocal, b.Call(RuntimeRefs.CobolFile.Status, null, File())),
            // ⛔ THE RAISED NAME COMES FROM THE RUNTIME, NOT FROM THE STATUS ALONE. §2023:9.1.13.1's
            // status→EC correspondence is the DEFAULT and covers every EC-I-O condition reached through a status;
            // §2023:13.18.34.4 GR6b 2 NAMES EC-I-O-LINAGE, for which no status value exists, so the connector
            // carries the name and CobolFile.IoConditionName is the one place the two are combined.
            b.Commented(b.LocalDecl(ecLocal, b.Call(RuntimeRefs.CobolFile.IoConditionName, null, File())), "§2023:9.1.13.1 correspondence, or the rule-named condition"),
            b.LocalDecl(enLocal, Enabled(4, "__mask")),
            // §2023:15.32.3 RV1 / §2023:15.30.3 RV1 are PER-CONDITION: the location operands record only when the RAISED
            // name's own TURN carried WITH LOCATION (__locMask shares __mask's bit positions — kb/Work R06).
            b.LocalDecl(wlLocal, Enabled(5, "__locMask")),
            b.If(En(), b.Block(b.Do(b.Call(RuntimeRefs.ExceptionState.SetIo, null, Ec(), Fatal(), File(), St(), Location(6, "__stmt"), Location(7, "__loc"))))),
        };
        // A successful completion: '00' raises nothing; '0x' (x≠0) is EC-I-O-WARNING — F3 may select it
        // (no F1: those fire on unsuccessful execution only, §2023:14.9.49.4 GR6). Nonfatal — never terminates.
        // With an exception-checking PERFORM active, a matching WHEN preempts (and ignores) the USE (GR17).
        // §2023:14.9.51.4 GR27 — an end-of-page condition rides a SUCCESSFUL WRITE, and the statement's own
        // END-OF-PAGE phrase takes it: b) transfers to the phrase, and c)/d) (the exception-checking
        // PERFORM's WHEN, the USE declarative) apply only "If the END-OF-PAGE phrase is not specified".
        // The condition is still SET above (a)), so EXCEPTION-STATUS names it inside the phrase. __atEnd
        // carries the statement's own condition phrase — AT END on a READ, END-OF-PAGE on a WRITE; no
        // statement has both.
        var warning = b.NewLocal("__w", @int);
        bool f3Dispatch = decls.Any(d => d.EcEntries is not null);
        EmitStmt SelectWarning() =>
            ctx.Element.UnitHasF3Perform
                ? self is null ? Text("int __w = __EcPerform(__ec!, __f);   // GR17 — a matching WHEN preempts USE; warning is nonfatal")
                    : b.Commented(b.LocalDecl(warning, b.Call(Own("__EcPerform", [str, str]), b.Load(b.ThisAt(self)), Ec(), File())), "GR17 — a matching WHEN preempts USE; warning is nonfatal")
                : !f3Dispatch ? b.LocalDecl(warning, K(DispatchResult.NoHandler))
                : self is null ? Text("int __w = __EcDispatch(__ec!, __f);")
                : b.LocalDecl(warning, b.Call(Own("__EcDispatch", [str, str]), b.Load(b.ThisAt(self)), Ec(), File()));
        body.Add(b.If(b.Logical(LogicalOp.OrElse, b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, St()), K(0)), IoStatusClass.Successful(b, St())), b.Block(
            b.If(b.Unary(UnaryOp.Not, En()), b.Block(ReturnNormal())),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", flag), b.Call(RuntimeRefs.ExceptionCatalog.IsEndOfPage, null, Ec())), b.Block(ReturnNormal())),
                "GR27 b) — the END-OF-PAGE phrase takes it"),
            SelectWarning(),
            b.Commented(b.Return(b.Call(RuntimeRefs.DispatchResult.ForHandledWarning, null, b.Load(b.LocalAt(warning)))), "handled → §2023:14.6.13.1.4 2)/3): no NOT phrase"))));
        // The statement's ON EXCEPTION phrase is its own handler for EVERY unsuccessful family (§2023:14.9.10.4
        // GR20c — DELETE FILE): the level-3 EC is ALREADY set above (GR20b), so EXCEPTION-STATUS is
        // current inside imperative-statement-3, and
        // only the declarative dispatch and the fatal default are suppressed, exactly like the AT END /
        // INVALID KEY suppressions below.
        body.Add(b.If(Param(3, "__onExc", flag), b.Block(ReturnNormal())));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(1, "__atEnd", flag), IoStatusClass.AtEnd(b, St())), b.Block(ReturnNormal())),
            "the statement's AT END phrase covers the family (§2023:9.1.13.1)"));
        body.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, Param(2, "__invKey", flag), IoStatusClass.InvalidKey(b, St())), b.Block(ReturnNormal())),
            "the statement's INVALID KEY phrase covers its family (§2023:9.1.13.1)"));
        body.Add(b.LocalDecl(selLocal, K(DispatchResult.NoHandler)));
        // The F1 file/open-mode + F3 USE declarative tiers (§2023:14.9.49.4 GR3a–g/GR4b) — byte-identical to a pre-F3
        // build. With an exception-checking PERFORM active they run ONLY when no WHEN matched (GR17: a matching
        // WHEN ignores the USE); the frame is consulted FIRST, above these tiers.
        // The F1 file-name and open-mode tiers come from the ONE UseTierEmitter that __IoCheck and
        // __RunGlobalUse also use, so the EC-model arm cannot drift from the plain one. `__sel == -3` is
        // this arm's OWN precondition (nothing selected yet), never an edition condition: both tiers are
        // edition-invariant, and the determination is written on UseTierEmitter.
        List<EmitStmt> UseTiers()
        {
            var tiers = new List<EmitStmt>(UseTierEmitter.EmitScopeTiers(b, decls, File, self ?? (ctx.UnitType is { } t ? new ModuleType(t) : null),
                i => self is null ? [Text($"__sel = {dispatch.RunUseCall(i, decls[i].Range)}; break;")]
                    : [b.Do(b.Store(b.LocalAt(selLocal), dispatch.RunUseNode(b, self, i, decls[i].Range, returnsAction: true)))],
                NoHandlerYet));
            if (f3Dispatch)
            {
                // F3 tiers behind F1 (GR3c–g), inside the trace's selection scope
                // an OO class's __EcDispatch is a member of a class with no type declaration, so its call stays text (plan r2 package 6-1, which declares the OO class; kb/Work PB6908 decision 6)
                EmitStmt select = self is null ? Text("__sel = __EcDispatch(__ec!, __f);")
                    : b.Do(b.Store(b.LocalAt(selLocal), b.Call(Own("__EcDispatch", [str, str]), b.Load(b.ThisAt(self)), Ec(), File())));
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), UseTierEmitter.SelectionScope(b, File(), [select])),
                    "F3 tiers behind F1 (GR3c–g), inside the trace's selection scope (PB6883)"));
            }
            if (ctx.Element.OuterGlobalUse)
            {
                if (self is null || ctx.Element.OuterClass is not { } container)
                    throw new InvalidOperationException("internal: the outward USE GLOBAL walk is a contained program's, and this unit is no program class contained in another");
                var outer = new ModuleType(container);
                var walk = b.Call(new MethodRef(outer, "__RunGlobalUse", [str], flag, false, 0), b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, RuntimeApi.OuterField, outer, false))), File());
                tiers.Add(b.Commented(b.If(b.Logical(LogicalOp.AndAlso, NoHandlerYet(), walk), b.Block(b.Do(b.Store(b.LocalAt(selLocal), K(DispatchResult.Normal))))),
                    "outward GLOBAL walk (GR4b)"));
            }
            return tiers;
        }
        if (ctx.Element.UnitHasF3Perform)
        {
            // GR17 — a matching WHEN preempts the USE declaratives; a condition whose checking is not enabled is not raised (§2023:14.6.13.1.1), so no WHEN sees it
            body.Add(b.Do(b.Store(b.LocalAt(selLocal), b.Conditional(En(), b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(), File()), K(DispatchResult.NoHandler)))));
            body.Add(b.Commented(b.If(NoHandlerYet(), b.Block([.. UseTiers()])), "no WHEN matched → the USE tiers"));
        }
        else body.AddRange(UseTiers());
        body.Add(b.Commented(b.If(b.Call(RuntimeRefs.DispatchResult.SuppressesFatal, null, Sel()), b.Block(b.Return(Sel()))), "RESUME redirected/suppressed (§2023:14.9.33)"));
        // §2023:14.6.13.1.3 GR3 sends a fatal EC-I-O condition on to "the following rules", so 6)'s automatic propagation
        // applies here exactly as at EmitSelection: no procedure qualified (NoHandler) under >>PROPAGATE ON.
        if (ctx.Element.Propagation is { } propagation)
        {
            var unhandled = b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, NoHandlerYet(), En()), NotVerbRule()), Fatal());
            EmitExpr staged = b.Call(RuntimeRefs.ExceptionState.StageAutomaticPropagation, null, Ec());
            EmitStmt propagate = propagation.InMethod
                ? b.If(staged, b.Block(b.Throw(b.New(RuntimeRefs.MethodReturn.New))))
                : self is null ? Text($"if (__asCalled && {RuntimeApi.Access.ExceptionStateStageAutomaticPropagation}(__ec!)) throw new ProgramReturn();")
                : b.If(b.Logical(LogicalOp.AndAlso, b.Load(b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, DispatchState.AsCalledField, flag, false))), staged),
                    b.Block(b.Throw(b.New(RuntimeRefs.ProgramReturn.New))));
            body.Add(b.Commented(b.If(unhandled, b.Block(propagate)), "automatic propagation (§2023:14.6.13.1.3 GR6)"));
        }
        // ⛔ §2023:14.6.13.1.3 GR2 PRECEDES 5) and 7): "If the executed statement is a MERGE or SORT statement, then
        // the rules for those statements apply." A SORT/MERGE implicit transfer passes __verbRule, and the fatal
        // disposition is then the verb's own (SortEmitter.EmitTransferDisposition — terminate the statement,
        // bypass the file, or continue), never the run-unit termination below.
        var stmt = Param(6, "__stmt", str);
        var detail = b.Concat(b.Constant(str, "I-O status "), St(), b.Constant(str, " on "), File(),
            b.Conditional(b.IsNull(stmt), b.Constant(str, ""), b.Concat(b.Constant(str, " ("), Param(6, "__stmt", str), b.Constant(str, ")"))));
        var fatal = b.ObjectInit(b.New(RuntimeRefs.CobolFatalException.New, Ec(), detail), b.PropertyInit(RuntimeRefs.CobolFatalException.Dispatched, b.Constant(flag, true)));
        body.Add(b.If(b.Logical(LogicalOp.AndAlso, b.Logical(LogicalOp.AndAlso, En(), NotVerbRule()), Fatal()),
            b.Block(b.Commented(b.Throw(fatal), "§2023:9.1.13.1 fatal classes; §2023:14.6.13.1.3 #5/#7 (dispatched above)"))));
        // Normal = a qualifying procedure ran and completed normally; NoHandler = none qualified (HookNoProcedure). The two
        // are the same to every explicit I-O statement (both fall through) but not to the SORT/MERGE implicit
        // transfers, whose rules turn on "an applicable USE procedure that completes normally" (§2023:14.9.24.4
        // GR7 a), GR12 a)/b)).
        body.Add(b.Return(Sel()));
        var block = b.Block([.. body]);
        ImmutableArray<ParameterDecl> parameters =
        [
            Declared("__f", str), Declared("__atEnd", flag), Declared("__invKey", flag), Declared("__onExc", flag), Declared("__mask", @int), Declared("__locMask", @int),
            Declared("__stmt", str, Nullability.Nullable), Declared("__loc", str, Nullability.Nullable), Declared("__verbRule", flag, defaultValue: b.Constant(flag, false)),
        ];
        ParameterDecl Declared(string name, EmitType type, Nullability nullability = Nullability.Oblivious, Constant? defaultValue = null) =>
            b.Stamp(new ParameterDecl(name, type, nullability, defaultValue));
        if (self is not null)
            return b.Stamp(new MethodDecl("__IoCheckEc", parameters, @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        return TextMember(w, $"{MemberMod(asLocal)}int __IoCheckEc(string __f, bool __atEnd, bool __invKey, bool __onExc, int __mask, int __locMask, string? __stmt, string? __loc, bool __verbRule = false)", block);
    }

    /// <summary>Generate <c>__EcPerform</c>, the raise-site funnel of the exception-checking (Format-3) PERFORM (ISO §2023:14.9.28.4 GR17: a matching WHEN preempts the USE declaratives),
    /// emitted ONLY for a unit that contains an F3 PERFORM (<see cref="ElementEmissionScope.UnitHasF3Perform"/>). It consults the ambient F3-frame stack first (GR17: a matching WHEN
    /// preempts, and ignores, the USE declaratives) and falls to <c>__EcDispatch</c> (or the no-declarative <c>NoHandler</c>) only when no frame handled the condition. ALWAYS a class
    /// member: it reaches a handler only through <see cref="ExceptionEngine.RunTopFrame"/> → the frame's Matcher (never <c>__RunF3</c> directly), so it is class-callable even when the F3
    /// PERFORM (and hence <c>__RunF3</c>/<c>__RunUse</c>) is METHOD-LOCAL (an OO method's F3 PERFORM, design SSOT §9.10). Emitted once per program (the interceptor) and once per class that has
    /// any method-F3 (<see cref="OoEmitter"/>, gated on <c>bound.Ec.HasF3Perform</c>). A program class's member is returned as a node; an OO unit's is written as text and null returned.</summary>
    public MethodDecl? EmitEcPerformMember(CodeWriter w, bool asLocal = false)
    {
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        EmitExpr Ec() => b.Load(b.ParamAt(0, "__ec", SelectorText));
        EmitExpr File() => b.Load(b.ParamAt(1, "__f", SelectorText));
        // __f.Length == 0 ? null : __f
        EmitExpr TopFrame() => b.Call(RuntimeRefs.ExceptionState.RunTopFrame, null, Ec(),
            b.Conditional(b.Binary(BinaryOp.Equal, b.Call(RuntimeRefs.String.get_Length, File()), b.Constant(SelectorResult, 0)), b.Constant(SelectorText, null), File()));
        Block block;
        if (ctx.Element.UnitHasF3)
        {
            var found = b.NewLocal("__a", SelectorResult);
            EmitExpr Found() => b.Load(b.LocalAt(found));
            // the selector the USE tiers run: this program's own __EcDispatch, or the method-local one the text names
            EmitExpr Dispatch() => self is not null
                ? b.Call(new MethodRef(self, "__EcDispatch", [SelectorText, SelectorText], SelectorResult, false, 0), b.Load(b.ThisAt(self)), Ec(), File())
                : SelectorCallText("__EcDispatch", Ec(), File());
            block = b.Block(b.LocalDecl(found, TopFrame()),
                b.Commented(b.Return(b.Conditional(b.Binary(BinaryOp.NotEqual, Found(), b.Constant(SelectorResult, DispatchResult.NoHandler)), Found(), Dispatch())),
                    "GR17/18 win over USE; else the USE tiers"));
        }
        else
            block = b.Block(b.Commented(b.Return(TopFrame()), "GR17/18; no USE Format 3: NoHandler is the answer"));
        if (self is not null)
            return b.Stamp(new MethodDecl("__EcPerform", [b.Stamp(new ParameterDecl("__ec", SelectorText, Nullability.Oblivious, null)), b.Stamp(new ParameterDecl("__f", SelectorText, Nullability.Oblivious, null))],
                SelectorResult, Nullability.Oblivious, false, Visibility.Private, block, []));
        return TextMember(w, $"{MemberMod(asLocal)}int __EcPerform(string __ec, string __f)", block);
    }

    /// <summary>Generate <c>__RunF3</c> (the WHEN handler + WHEN COMMON composer, ISO §2023:14.9.28.4 GR19). SCOPE-PARAMETERIZED: a class MEMBER for a program's F3 PERFORM, a method-LOCAL
    /// function for an OO method's F3 PERFORM (design SSOT §9.10 — it calls <c>__RunUse</c>, which calls the method-local <c>__MDispatch</c>). Its sole caller is the frame Matcher, emitted inline
    /// where the F3 PERFORM statement is (so a method-local <c>__RunF3</c> is in scope). ONE return path for imp-2 AND imp-3: GR17 and GR19 hand control to GR20, and so does GR18 (its second
    /// sentence, whose cross-reference to the RAISE clause is the standard's misprint for GR20, which names "General rules 17, 18, and 19"; docs/CONFORMANCE.md §3) - the composer returns
    /// <c>Normal</c> and the raise site's guard continues after the raiser (nonfatal) or terminates (fatal), whichever handler ran. A program class's member is returned as a node; an OO unit's is
    /// written as text and null returned.</summary>
    public MethodDecl? EmitRunF3(CodeWriter w, bool asLocal)
    {
        var self = asLocal ? null : ctx.Tree?.Self;
        var b = self is null ? new EmitBuilder() : ctx.Tree!.Builder;
        using var shell = b.Family(EmitFamily.ProgramShell);
        var @int = SelectorResult;
        string[] names = ["__u", "__pc", "__cu", "__cpc"];
        EmitExpr P(int index) => b.Load(b.ParamAt(index, names[index], @int));
        // __RunUse(unit, pc, pc): a single-pc synthetic handler range, through this program's __RunUse or the method-local one the text names
        EmitExpr RunUse(int unit, int pc) => self is not null
            ? b.Call(new MethodRef(self, "__RunUse", [@int, @int, @int], @int, false, 0), b.Load(b.ThisAt(self)), P(unit), P(pc), P(pc))
            : RunUseText(P(unit), P(pc));
        // §2023:14.9.28.4 GR14: "An implicit PUSH ALL followed by TURN OFF ALL is assumed at the end of imperative-statement-1" — so imp-2/3/4 run with NO exception checking enabled
        // (§2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised"). It has to be done at runtime, and not only by binding the handler
        // bodies under a disabled TurnState: the ambient gates are set by the guard around the RAISING statement, and this composer is called from inside that guard. It is done by __RunUse,
        // which opens the all-off checking scope for EVERY procedure it runs: a second push here would be a second realization of the same window.
        var action = b.NewLocal("__a", @int);
        EmitExpr Action() => b.Load(b.LocalAt(action));
        var block = b.Block(
            b.Commented(b.LocalDecl(action, RunUse(0, 1)), "imp-2 / imp-3 (a single-pc synthetic handler range)"),
            b.Commented(b.If(b.Logical(LogicalOp.AndAlso, b.Binary(BinaryOp.Equal, Action(), b.Constant(@int, DispatchResult.Normal)), b.Binary(BinaryOp.GreaterOrEqual, P(3), b.Constant(@int, 0))),
                b.Block(b.Do(b.Store(b.LocalAt(action), RunUse(2, 3))))), "WHEN COMMON (imp-4, GR19); ResumeNext short-circuits"),
            b.Return(Action()));
        if (self is not null)
            return b.Stamp(new MethodDecl("__RunF3", [.. names.Select(n => b.Stamp(new ParameterDecl(n, @int, Nullability.Oblivious, null)))],
                @int, Nullability.Oblivious, false, Visibility.Private, block, []));
        return TextMember(w, $"{MemberMod(asLocal)}int __RunF3(int __u, int __pc, int __cu, int __cpc)", block);
    }
}
