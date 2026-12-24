// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The AMBIENT exception-checking state as ONE copyable value — every <c>…Checking</c> flag the generated
/// statement guards set inside a saved-and-restored scope (ISO §2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled,
/// no exception condition is raised").
///
/// <para><b>Why a struct and not loose fields.</b> §2023:14.9.28.4 GR14 requires an exception-checking PERFORM to
/// take "an implicit PUSH ALL followed by TURN OFF ALL … at the end of imperative-statement-1" and an
/// "implicit POP ALL" immediately before END-PERFORM — a WHOLESALE save/clear/restore of every flag at once.
/// Expressed over individual properties that is a hand-maintained list, and the failure mode is silent: an
/// exception condition added later that forgets to join the list simply stops obeying GR14, with no test
/// failing and no diagnostic. Holding the flags in one value makes PUSH ALL a struct copy and TURN OFF ALL a
/// <c>default</c>, so a new condition is covered by construction the moment its field exists here.</para>
///
/// <para><b>Adding a condition</b> is five declarations and no prose: a field HERE, a delegating property on
/// <see cref="ExceptionEngine"/>, its static shim forwarder, the (exception-name → this flag) row in
/// <c>EcEmitter</c>'s gate table, and a ONE-LINE raise helper
/// (<c>… => FatalIfEnabled(&lt;flag&gt;, "&lt;EC&gt;", detail)</c>). Nothing else has to know.
/// <c>ExceptionCheckingFlagsDriftTests</c> fails if an engine flag is ever declared outside this struct, so GR14's
/// PUSH ALL cannot be escaped; <c>ExceptionRaiseHelperDriftTests</c> fails if a helper reads a flag other than the
/// one the emitter pairs to the name it raises, or records a fatality Table 13 does not carry. Both invariants are
/// enforced rather than remembered.</para>
/// </summary>
public struct CheckingFlags
{
    /// <summary>EC-ARGUMENT-FUNCTION — an intrinsic-function argument/domain error (§2023:15.3).</summary>
    public bool ArgumentFunction;

    /// <summary>EC-DATA-CONVERSION — a conversion that loses information (§2023:14.6.13.2).</summary>
    public bool DataConversion;

    /// <summary>EC-BOUND-OVERFLOW — a dynamic-capacity table receiving item grown past its expected bound.</summary>
    public bool BoundOverflow;

    /// <summary>EC-BOUND-SET — an explicit SET of a dynamic-capacity table's capacity whose new capacity exceeds the
    /// table's expected maximum capacity (§2023:14.9.39.4 GR30, second arm).</summary>
    public bool BoundSet;

    /// <summary>EC-RANGE-INVALID — an alphanumeric/national THROUGH range whose starting value collates after its
    /// ending value (§2023:14.7.8 GR2), in a level-88 VALUE THRU or an EVALUATE WHEN range.</summary>
    public bool RangeInvalid;

    /// <summary>EC-STORAGE-NOT-AVAIL — a <c>SET [SIZE OF] dynamic-length-item TO arithmetic-expression-5</c> whose
    /// value is not nonnegative or exceeds the item's maximum size (§2023:14.9.39 Format 16 GR37/GR38).</summary>
    public bool StorageNotAvail;

    /// <summary>No condition: the executing statement's own rule goes on after a nonfatal one
    /// (<see cref="ExceptionEngine.NonfatalGoesOnChecking"/>). It stands and falls with the statement's checking, which is why it is here.</summary>
    public bool NonfatalGoesOn;

    /// <summary>EC-BOUND-REF-MOD — an out-of-range reference modification (§2023:8.4.3.3.4).</summary>
    public bool BoundRefMod;

    /// <summary>EC-RANGE-PERFORM-VARYING — a PERFORM VARYING/AFTER that initializes an index-name from a data
    /// item whose value is not positive (§2023:14.9.28.4 GR3). The field name is the emitter's flag stem, not the
    /// exception-name; the two are paired in <c>EcEmitter</c>'s gate table and the pairing is asserted by
    /// <c>ExceptionRaiseHelperDriftTests</c>.</summary>
    public bool PerformVarying;

    /// <summary>EC-DATA-NOT-FINITE — a NaN/±Inf standard-float sending operand (§2023:14.6.13.2 GR3).</summary>
    public bool FloatNotFinite;

    /// <summary>EC-DATA-OVERFLOW — a MOVE whose finite sending algebraic value is farther from zero than a
    /// standard-float receiver's usage can represent — "the algebraic value of the sending operand is farther from
    /// zero than is permitted by the usage specifications of the receiving data item" (§2023:14.9.25.4 GR6d.4)a, which
    /// is MOVE-specific). NOT EC-SIZE-OVERFLOW.</summary>
    public bool FloatOverflow;

    /// <summary>EC-DATA-INCOMPATIBLE — a de-editing MOVE whose numeric-edited sender holds content that is not a
    /// possible result of any editing operation in that item (§2023:14.6.13.2 GR4).</summary>
    public bool DataIncompatible;

    /// <summary>EC-DATA-PTR-NULL — a reference through a NULL data-address pointer (§2023:13.18.5.4 GR3), or a NULL
    /// operand on SET pointer UP/DOWN BY (§2023:14.9.39 Format 10 GR18).</summary>
    public bool DataPtrNull;

    /// <summary>EC-BOUND-PTR — a reference through an address that is not NULL and not a valid address of
    /// storage (§2023:13.18.5.4 GR4).</summary>
    public bool BoundPtr;

    /// <summary>EC-SIZE-ADDRESS — a SET pointer UP/DOWN BY amount that does not evaluate to an integer
    /// (§2023:14.9.39.4 GR19). ⛔ Its MAGNITUDE is a different rule and a different condition — see
    /// <see cref="RangePtr"/>.</summary>
    public bool SizeAddress;

    /// <summary>EC-SIZE-OVERFLOW as the PRESENTING statement enables it: set by a GENERATE or
    /// TERMINATE whose line enables EC-SIZE-OVERFLOW, and read by the report compose that statement runs, which is
    /// compiled once, outside every statement, and so cannot carry the statement's state in its code. Under it the
    /// compose's numeric renders — a printable item's implicit COMPUTE (§2023:13.18.53.4 GR2), a PRESENT WHEN condition, a
    /// VARYING FROM/BY expression — take the CHECKED operators with this condition taken, so an intermediate farther
    /// from zero than its range raises EC-SIZE-OVERFLOW (§2023:14.7.5 no-phrase rule 3) as the same expression does in any
    /// statement with EC-SIZE-OVERFLOW checking. The run-time twin of the compile-time <c>EcState.EnabledChecks</c>;
    /// <c>ExceptionEngine.SizeChecksEnabled</c> is its one reader.</summary>
    public bool SizeOverflow;

    /// <summary>EC-SIZE-UNDERFLOW as the PRESENTING statement enables it: <see cref="SizeOverflow"/>'s
    /// twin for a nonzero binary64 result nearer to zero than the intermediate allows (§2023:14.7.5 no-phrase rule 3).</summary>
    public bool SizeUnderflow;

    /// <summary>EC-SIZE-TRUNCATION as the PRESENTING statement enables it: set by a GENERATE or TERMINATE
    /// whose line enables EC-SIZE-TRUNCATION, and read by the report compose that statement
    /// runs: a printable item's implicit COMPUTE then takes the RAISING final transfer (§2023:14.7.5 no-phrase rules 4 and 5).
    /// Every other EC-SIZE-TRUNCATION store is compiled inside its own statement and selects its kernel at compile time,
    /// so the compose is the one run-time reader (<c>ReportSectionEmitter.FieldImage</c> and
    /// <c>ReportSectionEmitter.KeptOnProhibitedInexact</c>).</summary>
    public bool SizeTruncation;

    /// <summary>EC-RANGE-PTR — a SET pointer UP/DOWN BY whose new address falls outside the implementor range
    /// of data-pointer values (§2023:14.9.39.4 GR20; the range is DOC-A.1-216).</summary>
    public bool RangePtr;

    /// <summary>EC-PROGRAM-ARG-OMITTED — a reference to an omitted formal parameter outside the
    /// omitted-argument condition or an argument position (§2023:14.9.4.4 GR12).</summary>
    public bool ProgramArgOmitted;

    /// <summary>EC-FUNCTION-ARG-OMITTED — the same reference in an ACTIVATED FUNCTION (§2023:8.4.3.2.4 GR8). One condition per activated-element kind, never the program's name in a function.</summary>
    public bool FunctionArgOmitted;

    /// <summary>EC-OO-ARG-OMITTED — the same reference in an INVOKED METHOD (§2023:14.9.23.4 GR10).</summary>
    public bool OoArgOmitted;

    /// <summary>EC-OO-RESOURCE — the standard class BASE's New could not obtain the resources to create an object
    /// (§2023:16.2.1.2 GR2).</summary>
    public bool OoResource;

    /// <summary>EC-BOUND-SUBSCRIPT — a subscript below 1 or above the highest permissible occurrence number
    /// (§2023:8.4.2.3.4 GR2).</summary>
    public bool BoundSubscript;

    /// <summary>EC-BOUND-ODO — an OCCURS DEPENDING control value outside integer-1 through integer-2
    /// (§2023:13.18.38.4 GR7).</summary>
    public bool BoundOdo;

    /// <summary>EC-RANGE-INDEX — a PERFORM VARYING, SEARCH or SET that creates a value for an index outside the
    /// implementor's range of allowed index values (§2023:13.18.38.4 GR2; SET Format 1's GR2 a) 1. b / 2. a / 3. b and
    /// Format 2's GR4 a) name the same limit).</summary>
    public bool RangeIndex;

    /// <summary>EC-RANGE-INSPECT-SIZE — an INSPECT REPLACING / CONVERTING operand pair of unequal size, or a
    /// CHARACTERS replacement that is not one character (§2023:14.9.22.4 GR14 / GR15 / GR22).</summary>
    public bool RangeInspectSize;

    /// <summary>EC-OO-UNIVERSAL — the ACTIVATOR's half of §2023:14.9.23.4 GR7c's "enabled in BOTH" gate. Set around
    /// an INVOKE by the emitted statement guard and read by the callee's <c>__CobolInvoke</c>, which is entered
    /// synchronously on the same run unit; the METHOD's half is a compile-time literal baked per method.</summary>
    public bool OoUniversal;

    /// <summary>EC-OO-CONFORMANCE — an object-view's run-time conformance check failed (§2023:8.4.3.5.4 GR2–GR6; checked
    /// "if exception condition EC-OO-CONFORMANCE is enabled", §2023:14.8.1 NOTE 3).</summary>
    public bool OoConformance;

    /// <summary>EC-OO-NULL — an INVOKE whose receiver is a null object reference (§2023:14.9.23.4 GR5).</summary>
    public bool OoNull;

    /// <summary>EC-OO-METHOD — an INVOKE whose method is not found or whose activation's resources are not available
    /// (§2023:14.9.23.4 GR7b).</summary>
    public bool OoMethod;

    /// <summary>EC-EXTERNAL-FORMAT-CONFLICT — the ACTIVATING element's half of §2023:14.8.4.1's "enabled in both the
    /// activating and activated runtime elements" for §2023:14.8.4.3. Set around a CALL, an INVOKE or a
    /// statement carrying an activation by the emitted statement guard; read by the activation boundary
    /// (<c>ProgramTable.CallProgram</c>, <c>ExternalStore.DescribeAtMethodActivation</c>) before the activated
    /// element's checking scope opens. The activated element's half is its compile-time before-Environment-division mask.</summary>
    public bool ExternalFormatConflict;

    /// <summary>EC-EXTERNAL-DATA-MISMATCH — the activating half of §2023:14.8.4.1 for §2023:14.8.4.2; see
    /// <see cref="ExternalFormatConflict"/>.</summary>
    public bool ExternalDataMismatch;

    /// <summary>EC-EXTERNAL-FILE-MISMATCH — the activating half of §2023:14.8.4.1 for §2023:14.8.4.4; see
    /// <see cref="ExternalFormatConflict"/>.</summary>
    public bool ExternalFileMismatch;

    /// <summary>EC-BOUND-TABLE-LIMIT — a dynamic-capacity table grown past the implementor maximum
    /// (§2023:14.9.39.4 GR30).</summary>
    public bool BoundTableLimit;

    /// <summary>EC-FLOW-SEARCH — a capacity SET during a SEARCH of that same table (§2023:14.9.39.4 GR31).</summary>
    public bool FlowSearch;

    /// <summary>EC-FLOW-REPORT — a GENERATE, INITIATE or TERMINATE executed within the range of a USE
    /// BEFORE REPORTING declarative procedure (§2023:14.9.49.4 GR10).</summary>
    public bool FlowReport;

    /// <summary>EC-FLOW-USE — a statement executed during a USE procedure raised an exception condition that
    /// would cause the execution of a USE procedure "that had previously been activated and had not yet
    /// returned control to the activating entity" (§2023:14.9.49.4 GR2; Table 13 Fatal).</summary>
    public bool FlowUse;

    /// <summary>EC-FLOW-GLOBAL-GOBACK — a GOBACK statement executed within the RANGE of a declarative procedure
    /// whose USE statement contains the GLOBAL phrase and is specified in the same program as the GOBACK
    /// (§2023:14.9.18.4 GR6; Table 13 Fatal).</summary>
    public bool FlowGlobalGoback;

    /// <summary>EC-FLOW-GLOBAL-EXIT — an EXIT PROGRAM, EXIT METHOD or EXIT FUNCTION statement (or the GOBACK that
    /// operates as one) executed within the RANGE of a declarative procedure whose USE statement contains the GLOBAL
    /// phrase and is specified in the same function, method or program (§2002:14.8.13.3 GR2; Table 13 Fatal). Set only
    /// at <c>--std 2002</c> and <c>--std 2014</c>: §2023 states no rule that sets it, so the binder declares no raise
    /// from 2023 (<c>DialectBehavior.FlowGlobalExitIsNeverSet</c>; docs/conformance/3/D-GLOBAL-EXIT.md).</summary>
    public bool FlowGlobalExit;

    /// <summary>EC-FLOW-RELEASE — a RELEASE executed other than within the range of an input procedure being
    /// executed by a SORT statement that references the file-name associated with its record-name-1
    /// (§2023:14.9.32.4 GR1).</summary>
    public bool FlowRelease;

    /// <summary>EC-FLOW-COMMIT — a COMMIT statement executed under the control of a recursive runtime element or a
    /// file SORT or MERGE statement (§2023:14.9.7.4 GR2, §2023:9.1.18.7).</summary>
    public bool FlowCommit;

    /// <summary>EC-FLOW-ROLLBACK — a ROLLBACK statement executed under the control of a recursive runtime element or a
    /// file SORT or MERGE statement (§2023:14.9.36.4 GR2, §2023:9.1.18.7).</summary>
    public bool FlowRollback;

    /// <summary>EC-FLOW-APPLY-COMMIT — a runtime element containing an APPLY COMMIT clause activated under the control
    /// of a recursive runtime element or a file SORT or MERGE (§2023:12.4.6.3.4 GR3/GR4, which spell the name
    /// "EC-FLOW-APPLY"; Table 13's EC-FLOW-APPLY-COMMIT row is the one that describes it), or the address changed of a data item
    /// that contains an item subject to such a clause (GR6).</summary>
    public bool FlowApplyCommit;

    /// <summary>EC-FLOW-RETURN — a RETURN executed other than within the range of an output procedure being
    /// executed by a MERGE or SORT statement that references its file-name-1 (§2023:14.9.34.4 GR1).</summary>
    public bool FlowReturn;

    /// <summary>EC-SORT-MERGE-RETURN — a RETURN executed in the current output procedure after the at end
    /// condition for its file has occurred (§2023:14.9.34.4 GR3).</summary>
    public bool SortMergeReturn;

    /// <summary>EC-SORT-MERGE-ACTIVE — a MERGE, RETURN or format 1 SORT executed within the range of a SORT's
    /// input procedure, or a MERGE, RELEASE or format 1 SORT within the range of a SORT/MERGE output procedure
    /// (§2023:14.9.40.4 GR10 / GR13, §2023:14.9.24.4 GR8).</summary>
    public bool SortMergeActive;

    /// <summary>EC-SORT-MERGE-FILE-OPEN — a USING or GIVING file in an open mode when its SORT phase commences
    /// or when the MERGE statement starts (§2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7 / GR12).</summary>
    public bool SortMergeFileOpen;

    /// <summary>EC-SORT-MERGE-RELEASE — a released record's size outside the sort-merge file's record range, by
    /// a RELEASE statement (§2023:13.18.43.4 GR14b / GR19 b)) or by the implicit USING release (§2023:14.9.40.4 GR12b,
    /// §2023:14.9.24.4 GR7b).</summary>
    public bool SortMergeRelease;

    /// <summary>EC-SORT-MERGE-SEQUENCE — a MERGE USING file whose records are not ordered as the KEY phrases
    /// and the statement's collating sequence describe (§2023:14.9.24.4 GR6).</summary>
    public bool SortMergeSequence;

    /// <summary>EC-REPORT-ACTIVE — an INITIATE of a report that is already in the active state
    /// (§2023:14.9.21.4 GR2).</summary>
    public bool ReportActive;

    /// <summary>EC-REPORT-INACTIVE — a GENERATE (§2023:14.9.16.4 GR7) or TERMINATE (§2023:14.9.46.4 GR1) of a report
    /// that is not in the active state.</summary>
    public bool ReportInactive;

    /// <summary>EC-REPORT-FILE-MODE — an INITIATE whose report file connector is not open in the output or
    /// the extend mode (§2023:14.9.21.4 GR3).</summary>
    public bool ReportFileMode;

    /// <summary>EC-REPORT-SUM-SIZE — a sum counter addition that is a size error (§2023:13.18.54.4 GR3), and the
    /// presentation of a sum counter whose size error indicator is set (GR4).</summary>
    public bool ReportSumSize;

    /// <summary>EC-REPORT-VARYING — a report VARYING clause's FROM or BY arithmetic expression evaluated to a
    /// noninteger value (§2023:13.18.64.4 GR5).</summary>
    public bool ReportVarying;

    /// <summary>EC-REPORT-NOT-TERMINATED — a file closed while an associated report is active (§2023:14.9.6.4 GR5); the
    /// CANCEL statement's own flag, because the implicit CLOSE it executes (§2023:14.9.5.4 GR9) is compiled in the
    /// cancelled program, which has no statement of its own to say whether the condition is checked.</summary>
    public bool ReportNotTerminated;

    /// <summary>EC-REPORT-LINE-OVERLAP — a report line printed on or above a line already printed on the page,
    /// other than a relative line with an integer-2 of zero (§2023:13.18.35.4 GR3).</summary>
    public bool ReportLineOverlap;

    /// <summary>EC-REPORT-PAGE-LIMIT — a report line of a paged report placed beyond the page limit, i.e. a report
    /// group split between two pages (§2023:13.18.35.4 GR2).</summary>
    public bool ReportPageLimit;

    /// <summary>EC-REPORT-COLUMN-OVERLAP — a printable item using a column position another printable item of the
    /// same line already uses (§2023:13.18.14.4 GR4).</summary>
    public bool ReportColumnOverlap;

    /// <summary>EC-REPORT-PAGE-WIDTH — a printable item whose final column exceeds the page width (§2023:13.18.14.4
    /// GR5).</summary>
    public bool ReportPageWidth;

    /// <summary>EC-ORDER-NOT-SUPPORTED — FUNCTION STANDARD-COMPARE naming a cultural ordering table this
    /// processor does not provide, or an ordering level the table does not define (§2023:15.85.4 RV2).</summary>
    public bool OrderNotSupported;

    /// <summary>EC-LOCALE-MISSING — a locale that is not available in this operating environment: SET LOCALE's
    /// locale-name-1 (§2023:14.9.39.4 GR24), a named IS LOCALE collating sequence at use (§2023:8.2.1; DESIGN-locale-facility L1).</summary>
    public bool LocaleMissing;

    /// <summary>EC-LOCALE-INVALID-PTR — SET LOCALE through a pointer that does not reference saved locale
    /// information (§2023:14.9.39.4 GR21).</summary>
    public bool LocaleInvalidPtr;

    /// <summary>EC-LOCALE-INCOMPATIBLE — a locale comparison over an operand the locale's collating sequence does
    /// not order (§2023:8.8.4.2.11; DETERMINATION L6 — an ill-formed UTF-16 operand).</summary>
    public bool LocaleIncompatible;

    /// <summary>EC-LOCALE-INVALID — an operation using a locale whose content is invalid or incomplete in this
    /// environment (§2023:8.2.1): a LOCALE-DATE / -TIME over a locale with no LC_TIME culture data (T4; T5/T6 add LC_CTYPE /
    /// LC_MONETARY).</summary>
    public bool LocaleInvalid;

    /// <summary>EC-LOCALE-SIZE — locale editing of a PICTURE format-2 item truncated a character that is neither a
    /// zero nor a space caused by a suppressed zero (§2023:13.18.40.5 GR14b; Table 13 Fatal; T6).</summary>
    public bool LocaleSize;

    /// <summary>The executing statement ends at a nonfatal condition raised while it identifies its operands (<see cref="ExceptionEngine.IdentificationEndsStatement"/>). No
    /// exception-name's checking: a fact of the statement, kept with its checking state because it has the same scope.</summary>
    public bool IdentificationEndsStatement;

    /// <summary>How many functions and methods have arguments under evaluation where EC-DATA-CONVERSION is checked (<see cref="ExceptionEngine.BeginArguments"/>). Zero at the
    /// start of every statement, as every fact of this value is.</summary>
    internal int ArgumentDepth;

    /// <summary>The executing statement's checking state for the activations its clauses make (<see cref="ExceptionEngine.ClauseChecking"/>); null when it enables nothing. A string
    /// because the name such an activation propagates is chosen at run time.</summary>
    internal string? ClauseChecking;

    /// <summary>The AMBIENT STATEMENT CONTEXT (<see cref="ExceptionEngine.EnterStatement"/>): the executing statement's
    /// Table 12 name and location, and the exception-names whose enabling TURN carried WITH LOCATION there — what a raise
    /// with no explicit pair answers for §2023:15.32.3 RV2 / §2023:15.30.3 r2. It is part of THIS value, not a field beside it,
    /// because it is a property of the same source text as the flags (§2023:7.3.25.4 GR6) and so has the same scope: every
    /// boundary that opens a checking BASELINE (<see cref="ExceptionEngine.PushAllCheckingOff"/> — a CALL or function
    /// activation, a method body, a USE procedure, a PERFORMed range or a nested statement list) clears it, and its
    /// restore brings the activating statement's context back (kept beside the flags, it would leak across
    /// those boundaries, and a raise in a CALLed program whose own TURN had no LOCATION would answer the CALL statement's
    /// name and location where §2023:15.32.3 RV1 requires spaces). Internal: generated code reaches it only through
    /// <c>EnterStatement</c> / <c>ExitStatement</c>.</summary>
    internal (string? Name, string? Location, string[]? LocationNames) Statement;
}
