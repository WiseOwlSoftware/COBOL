// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The exception conditions whose checking the executing statement hands the run time: one member per level-3 exception-name that
/// is raised by a runtime raise site, or that carries the activating element's half of a check made at an activation. The member is
/// the name's bit in <see cref="CheckingFlags"/>, an operand bit of <see cref="ExceptionEngine.BeginChecking"/>, which the generated
/// statement guard calls, and of <see cref="ExceptionEngine.RaiseIfEnabled"/>, which the raise site calls.
///
/// <para><b>Adding a condition</b> is a member here, <c>gate:</c> on its row of <see cref="ExceptionCatalog"/>, and its raise site.
/// The row gives the exception-name and its Table 13 fatality, so the guard the compiler emits, the name that is recorded and the
/// disposition all follow from it. A member with no row, or with two, fails at the catalog's first use.</para>
///
/// <para>Order is append-only: a compiled program holds the member's value, so a member keeps its place and a new one goes to the end.</para>
///
/// <para>What each member says after "Unchecked" is the outcome of its raise site when checking for the condition is not enabled
/// (§2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled, no exception condition is raised"). It is what the
/// standard states where it states one, and the implementor's choice (§2023:14.6.13.1.3 GR8) where it states none.</para>
/// </summary>
public enum CheckedCondition
{
    /// <summary>EC-ARGUMENT-FUNCTION: an argument of an intrinsic function breaks the function's argument rules (§2023:15.3 AR14). Raised through
    /// <see cref="ArgumentExceptions.ArgumentError"/> alone, which knows what COBOL-85 does instead. Ambient, not an argument of each call: a
    /// function reference renders inline inside an arbitrary expression. Unchecked: the function's defined substitute (docs/conformance
    /// DOC-A.1-90).</summary>
    ArgumentFunction,

    /// <summary>EC-BOUND-ODO: the value of an OCCURS DEPENDING ON item is outside integer-1 through integer-2 (§2023:13.18.38.4 GR7). Unchecked: the
    /// value is clamped; the same rule leaves "The content of a data item whose occurrence number exceeds the value of the data item
    /// referenced by data-name-1" undefined.</summary>
    BoundOdo,

    /// <summary>EC-BOUND-OVERFLOW: an implicit capacity change of a dynamic-capacity table (a receiving subscript, §2023:8.5.1.9.3; the recreation
    /// of a variable-length group transfer, §2023:14.6.9.2) first exceeds the expected capacity (§2023:8.5.1.9.6 GR1); <c>CobolDynTable</c>
    /// asks for the crossing. The change proceeds with no procedure to run, and after one that executes RESUME AT NEXT STATEMENT
    /// (<see cref="AfterProcedure.GoesOnAfterResumeNext"/>).</summary>
    BoundOverflow,

    /// <summary>EC-BOUND-PTR: a reference through an address that is neither NULL nor a valid address of storage (§2023:13.18.5.4 GR4). Unchecked:
    /// as <see cref="DataPtrNull"/>.</summary>
    BoundPtr,

    /// <summary>EC-BOUND-REF-MOD: a reference modification outside its data item (§2023:8.4.3.3.4). Raised through
    /// <see cref="ExceptionEngine.RefModViolation"/> alone. Unchecked: the run unit is terminated with no condition raised.</summary>
    BoundRefMod,

    /// <summary>EC-BOUND-SET: a SET statement gives a dynamic-capacity table a capacity above its expected maximum (§2023:14.9.39.4 GR30, second
    /// arm: every such SET, not only the first crossing). The change follows the raise, whichever way a procedure ends
    /// (<see cref="AfterProcedure.GoesOnEitherWay"/>).</summary>
    BoundSet,

    /// <summary>EC-BOUND-SUBSCRIPT: a subscript that is not a positive integer or is above the highest permissible occurrence number
    /// (§2023:8.4.2.3.4 GR2). Unchecked: the reference reaches a scratch occurrence.</summary>
    BoundSubscript,

    /// <summary>EC-BOUND-TABLE-LIMIT: a dynamic-capacity table grown past the implementor's maximum (§2023:14.9.39.4 GR30). Unchecked: "the capacity
    /// of the table is unchanged", as GR30 states.</summary>
    BoundTableLimit,

    /// <summary>EC-DATA-CONVERSION: a character with no counterpart in the target repertoire: CONVERT (§2023:15.19.4 RV1), DISPLAY-OF and
    /// NATIONAL-OF with no argument-2 (§2023:15.26.4 RV3, §2023:15.66.4 RV3), and a content no character image has (docs/conformance
    /// DOC-A.1-31). When the raise returns, and unchecked, the raise site stores the substitution character.</summary>
    DataConversion,

    /// <summary>EC-DATA-INCOMPATIBLE: a sending item whose content is not valid: a fixed-point numeric item that "would evaluate to false in a
    /// numeric class condition" (§2023:14.6.13.2 GR2), or the numeric-edited sender of a de-editing MOVE with a content no editing
    /// operation in that item gives (GR4). Inside the implied statements of a CORRESPONDING phrase it is held until they are complete
    /// (<see cref="ExceptionEngine.DataIncompatibleDeferBegin"/>). Unchecked: the tolerant value of the content.</summary>
    DataIncompatible,

    /// <summary>EC-DATA-NOT-FINITE: a standard-float sending operand that is a NaN or an infinity is referenced (§2023:14.6.13.2 GR3). The four
    /// exempt references (a class condition, a sign condition, a MOVE to the same usage, VALIDATE) read the operand without the check.
    /// Unchecked: the value stands.</summary>
    DataNotFinite,

    /// <summary>EC-DATA-OVERFLOW: the finite algebraic value of a MOVE's sender is farther from zero than the usage of a standard-float receiver
    /// permits (§2023:14.9.25.4 GR6d.4a). The rule is the MOVE statement's: an arithmetic result that overflows is not this condition, and
    /// a sender that is not finite is <see cref="DataNotFinite"/>.</summary>
    DataOverflow,

    /// <summary>EC-DATA-PTR-NULL: a reference through a NULL data-address pointer (§2023:13.18.5.4 GR3), or a NULL operand of SET pointer UP or DOWN
    /// BY (§2023:14.9.39.4 GR18). Unchecked, the two differ: the SET leaves its operand alone, as "the execution of the SET statement is
    /// unsuccessful, and the content of identifier-9 is unchanged" (GR19) says; for the reference the standard states no outcome and there
    /// is no storage to go on with, so <see cref="ExceptionEngine.Violation"/> terminates the run unit.</summary>
    DataPtrNull,

    /// <summary>EC-EXTERNAL-DATA-MISMATCH (§2023:14.8.4.2): the ACTIVATING element's half of "enabled in both the activating and activated runtime
    /// elements" (§2023:14.8.4.1), read by the activation boundary (<see cref="ExceptionEngine.ExternalActivatingMask"/>) before the
    /// activated element's checking scope opens. The activated element's half is its compile-time mask.</summary>
    ExternalDataMismatch,

    /// <summary>EC-EXTERNAL-FILE-MISMATCH (§2023:14.8.4.4): as <see cref="ExternalDataMismatch"/>.</summary>
    ExternalFileMismatch,

    /// <summary>EC-EXTERNAL-FORMAT-CONFLICT (§2023:14.8.4.3): as <see cref="ExternalDataMismatch"/>.</summary>
    ExternalFormatConflict,

    /// <summary>EC-FLOW-APPLY-COMMIT: a runtime element with an APPLY COMMIT clause activated under the control of a recursive runtime element or a
    /// file SORT or MERGE (§2023:12.4.6.3.4 GR3, GR4, which spell the name "EC-FLOW-APPLY"), or the address changed of a data item that
    /// contains an item subject to such a clause (GR6). The condition is the ACTIVATING element's: the activation boundary keeps its half
    /// before the activated element's checking scope opens. Unchecked: the clause is not activated (docs/conformance/5, A.4.3).</summary>
    FlowApplyCommit,

    /// <summary>EC-FLOW-COMMIT: a COMMIT executed under the control of a recursive runtime element or a file SORT or MERGE (§2023:14.9.7.4 GR2,
    /// §2023:9.1.18.7). Unchecked: the statement is not executed (docs/conformance/5, A.4.3).</summary>
    FlowCommit,

    /// <summary>EC-FLOW-GLOBAL-EXIT: an EXIT PROGRAM, EXIT METHOD or EXIT FUNCTION (or the GOBACK that operates as one) executed within the range of
    /// a declarative procedure whose USE statement has the GLOBAL phrase and is in the same element (§2002:14.8.13.3 GR2, §2014:14.9.13.3
    /// GR2). §2023 states no rule that sets it, so the binder declares no raise from 2023 (<c>DialectBehavior.FlowGlobalExitIsNeverSet</c>;
    /// docs/conformance/3/D-GLOBAL-EXIT.md). Unchecked: the EXIT proceeds.</summary>
    FlowGlobalExit,

    /// <summary>EC-FLOW-GLOBAL-GOBACK: a GOBACK executed within the RANGE of a declarative procedure whose USE statement has the GLOBAL phrase and
    /// is in the same program (§2023:14.9.18.4 GR6). §2023:14.9.18.3 SR1 refuses, at compile time, only a GOBACK written inside one; a
    /// GOBACK in a paragraph such a declarative PERFORMs is legal source, so the generated GOBACK asks at run time whether one of its
    /// program's global declaratives is active. A container's global declarative selected for a contained program (§2023:14.9.49.4 GR4b)
    /// runs in the container's instance, so the contained program's GOBACK raises nothing. Unchecked: the GOBACK proceeds, for GR6 gives it
    /// no other behavior.</summary>
    FlowGlobalGoback,

    /// <summary>EC-FLOW-RELEASE: a RELEASE executed other than within the range of an input procedure of a SORT that references its file
    /// (§2023:14.9.32.4 GR1). The phase is <c>CobolSort</c>'s, and the raise precedes the statement's action. Unchecked: the statement
    /// proceeds as <c>CobolSort</c> documents.</summary>
    FlowRelease,

    /// <summary>EC-FLOW-REPORT: a GENERATE, INITIATE or TERMINATE executed within the range of a USE BEFORE REPORTING procedure (§2023:14.9.49.4
    /// GR10). Checked or not, the statement is unsuccessful "and the state of the report is unchanged".</summary>
    FlowReport,

    /// <summary>EC-FLOW-RETURN: a RETURN executed other than within the range of an output procedure of a MERGE or SORT that references its file
    /// (§2023:14.9.34.4 GR1). As <see cref="FlowRelease"/>.</summary>
    FlowReturn,

    /// <summary>EC-FLOW-ROLLBACK: a ROLLBACK executed under the control of a recursive runtime element or a file SORT or MERGE (§2023:14.9.36.4 GR2,
    /// §2023:9.1.18.7). Unchecked: as <see cref="FlowCommit"/>.</summary>
    FlowRollback,

    /// <summary>EC-FLOW-SEARCH: a SET of a table's capacity during a SEARCH of that table (§2023:14.9.39.4 GR31). Unchecked: "the SET statement is
    /// not executed", as GR31 states.</summary>
    FlowSearch,

    /// <summary>EC-FLOW-USE: a statement executed during a USE procedure raised a condition that would run a USE procedure "that had previously been
    /// activated and had not yet returned control to the activating entity" (§2023:14.9.49.4 GR2). Raised by the generated <c>__RunUse</c>,
    /// the one place that knows a selected declarative was already active; the handler slots of an exception-checking PERFORM share its
    /// array and are no USE procedures (§2023:14.9.28.4 GR17). Unchecked: the active procedure is not entered again, which is the
    /// implementor's choice, for GR2 states no outcome.</summary>
    FlowUse,

    /// <summary>EC-FUNCTION-ARG-OMITTED: a reference, in an activated FUNCTION, to a formal parameter whose argument was omitted (§2023:8.4.3.2.4
    /// GR8). One condition for each kind of activated element, never the program's name in a function. Unchecked: as
    /// <see cref="ProgramArgOmitted"/>.</summary>
    FunctionArgOmitted,

    /// <summary>EC-LOCALE-INCOMPATIBLE: a locale comparison of an operand the locale's collating sequence does not order (§2023:8.8.4.2.11;
    /// determination L6: an ill-formed UTF-16 operand). Unchecked: the comparison answers its deterministic order.</summary>
    LocaleIncompatible,

    /// <summary>EC-LOCALE-INVALID: an operation that uses a locale whose content is invalid or incomplete in this environment (§2023:8.2.1).
    /// Unchecked: the content of the invariant culture.</summary>
    LocaleInvalid,

    /// <summary>EC-LOCALE-INVALID-PTR: a SET LOCALE through a pointer that does not reference saved locale information (§2023:14.9.39.4 GR21).
    /// Checked or not, "the SET statement is unsuccessful".</summary>
    LocaleInvalidPtr,

    /// <summary>EC-LOCALE-MISSING: a locale that is not available in this operating environment: locale-name-1 of a SET LOCALE (§2023:14.9.39.4
    /// GR24), a named locale collating sequence at its use (§2023:8.2.1). Unchecked: the current locale is unchanged, or the root order
    /// answers.</summary>
    LocaleMissing,

    /// <summary>EC-LOCALE-SIZE: the editing of an item with a LOCALE phrase truncated a character that is "neither a zero nor a space caused by a
    /// suppressed zero" (§2023:13.18.40.5 GR14b); <c>CobolLocaleEdit.Format</c> is the raise site. Unchecked: the item holds the truncated
    /// content.</summary>
    LocaleSize,

    /// <summary>EC-OO-ARG-OMITTED: a reference, in an invoked METHOD, to a formal parameter whose argument was omitted (§2023:14.9.23.4 GR10).
    /// Unchecked: the parameter's initial state.</summary>
    OoArgOmitted,

    /// <summary>EC-OO-CONFORMANCE: the object an object-view references is not one of the class, factory or interface its AS phrase names
    /// (§2023:8.4.3.5.4 GR2 to GR6; §2023:14.8.1 NOTE 3). Unchecked: <see cref="CobolObject.ObjectView{T}"/> decides.</summary>
    OoConformance,

    /// <summary>EC-OO-METHOD: the method of an INVOKE is not found, or the resources of its activation are not available (§2023:14.9.23.4 GR7b).
    /// Unchecked: as <see cref="OoNull"/>.</summary>
    OoMethod,

    /// <summary>EC-OO-NULL: an INVOKE whose receiver is a null object reference (§2023:14.9.23.4 GR5). Unchecked, the standard names no outcome and
    /// there is no receiver to go on with, so <see cref="ExceptionEngine.Violation"/> terminates the run unit with no condition raised: an
    /// enclosing or activating guard that enables the name must not catch it.</summary>
    OoNull,

    /// <summary>EC-OO-RESOURCE: the New method of the standard class BASE could not obtain the resources of an object (§2023:16.2.1.2 GR2). Checked
    /// or not, the returned reference is NULL.</summary>
    OoResource,

    /// <summary>EC-OO-UNIVERSAL: the activator's half of the "enabled in both" of a universal INVOKE's conformance (§2023:14.9.23.4 GR7c), read by
    /// the activated method's <c>__CobolInvoke</c>, which is entered synchronously inside the guard. The method's half is a compile-time
    /// literal.</summary>
    OoUniversal,

    /// <summary>EC-ORDER-NOT-SUPPORTED: FUNCTION STANDARD-COMPARE with a cultural ordering table this processor does not provide, or a level the
    /// table does not define (§2023:15.85.4 RV2). Unchecked: the comparison answers "=", the value RV6 gives for equal arguments.</summary>
    OrderNotSupported,

    /// <summary>EC-PROGRAM-ARG-OMITTED: a reference, in a called PROGRAM, to a formal parameter whose argument was omitted, outside an argument
    /// position and the omitted-argument condition itself (§2023:14.9.4.4 GR12). Unchecked: the carrier's benign value.</summary>
    ProgramArgOmitted,

    /// <summary>EC-RANGE-INDEX: a PERFORM VARYING, SEARCH or SET that "creates a value for the index that is outside the range of the values allowed
    /// by the implementor" (§2023:13.18.38.4 GR2; §2023:14.9.39.4 GR2 and GR4 name the same limit). Unchecked: the receiving index is
    /// unchanged.</summary>
    RangeIndex,

    /// <summary>EC-RANGE-INSPECT-SIZE: an operand pair of an INSPECT REPLACING or CONVERTING of unequal size, or a CHARACTERS replacement that is
    /// not one character (§2023:14.9.22.4 GR14, GR15, GR22). Unchecked: the deterministic result <c>CobolInspect</c> documents for what the
    /// rules leave undefined.</summary>
    RangeInspectSize,

    /// <summary>EC-RANGE-INVALID: an alphanumeric or national THROUGH range whose starting value collates after its ending value, in a level-88
    /// VALUE or an EVALUATE WHEN (§2023:14.7.8 GR2). Checked or not, the range is empty (<see cref="AfterProcedure.GoesOn"/>).</summary>
    RangeInvalid,

    /// <summary>EC-RANGE-PERFORM-VARYING: a PERFORM VARYING or AFTER that initializes an index-name from a data item whose value is not positive
    /// (§2023:14.9.28.4 GR3, whose test <see cref="ExceptionEngine.PerformVaryingIndexError"/> makes).</summary>
    RangePerformVarying,

    /// <summary>EC-RANGE-PTR: a SET pointer UP or DOWN BY whose new address is "outside the range of values allowed by the implementor for a
    /// data-pointer data item" (§2023:14.9.39.4 GR20; the range is docs/conformance DOC-A.1-216). Unchecked: the pointer is unchanged,
    /// as GR20 states.</summary>
    RangePtr,

    /// <summary>EC-REPORT-ACTIVE: an INITIATE of a report in the active state (§2023:14.9.21.4 GR2). Checked or not, the statement "has no other
    /// effect".</summary>
    ReportActive,

    /// <summary>EC-REPORT-COLUMN-OVERLAP: a printable item that uses a column position another printable item of the line uses (§2023:13.18.14.4
    /// GR4). When it was raised the engine resumes at the next report item (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5). Unchecked: GR4's
    /// "the results are undefined" leaves the item to the engine.</summary>
    ReportColumnOverlap,

    /// <summary>EC-REPORT-FILE-MODE: an INITIATE whose file connector is not open in the output or the extend mode (§2023:14.9.21.4 GR3). Checked or
    /// not, "no action is taken on the report".</summary>
    ReportFileMode,

    /// <summary>EC-REPORT-INACTIVE: a GENERATE (§2023:14.9.16.4 GR7) or TERMINATE (§2023:14.9.46.4 GR1) of a report that is not in the active state.
    /// Checked or not, the statement is unsuccessful.</summary>
    ReportInactive,

    /// <summary>EC-REPORT-LINE-OVERLAP: a report line on a line number the page already holds, other than a relative line with an integer-2 of zero
    /// (§2023:13.18.35.4 GR3). When it was raised the engine resumes at the next report line (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5).
    /// Unchecked: GR3's "the results are undefined" leaves the line to the engine.</summary>
    ReportLineOverlap,

    /// <summary>EC-REPORT-NOT-TERMINATED: a file closed while an associated report is active (§2023:14.9.6.4 GR5). The CANCEL statement's own: the
    /// implicit CLOSE it executes (§2023:14.9.5.4 GR9) is compiled in the cancelled program, which has no statement to say whether the
    /// condition is checked. Raised after the effects of the CANCEL are complete, so a RESUME leaves nothing half cancelled.</summary>
    ReportNotTerminated,

    /// <summary>EC-REPORT-PAGE-LIMIT: a report group split between two pages (§2023:13.18.35.4 GR2). When it was raised the engine resumes at the
    /// next report group (§2023:14.9.16.4 GR8, §2023:14.9.46.4 GR5). Unchecked: GR2's "the results are undefined" leaves the group to the
    /// engine.</summary>
    ReportPageLimit,

    /// <summary>EC-REPORT-PAGE-WIDTH: a printable item that ends past the page width (§2023:13.18.14.4 GR5). Checked or not, "the report line is
    /// truncated, and the report line is printed".</summary>
    ReportPageWidth,

    /// <summary>EC-REPORT-SUM-SIZE: the addition to a sum counter is a size error (§2023:13.18.54.4 GR3), or a counter whose size error indicator is
    /// set is presented (GR4). Unchecked: the counter is as an ADD with ON SIZE ERROR leaves it, and the printable item is spaces.</summary>
    ReportSumSize,

    /// <summary>EC-REPORT-VARYING: a FROM or BY expression of a report VARYING clause has a noninteger value (§2023:13.18.64.4 GR5). Unchecked: the
    /// counter takes the integer part; GR5 leaves "the content of the print line" undefined.</summary>
    ReportVarying,

    /// <summary>EC-SIZE-ADDRESS: the amount of a SET pointer UP or DOWN BY "does not evaluate to an integer" (§2023:14.9.39.4 GR19). The rule
    /// tests the amount's VALUE and nothing else: a magnitude no address can hold is <see cref="RangePtr"/>. Unchecked: "the content of
    /// identifier-9 is unchanged".</summary>
    SizeAddress,

    /// <summary>EC-SIZE-OVERFLOW as the presenting statement enables it: set by a GENERATE or TERMINATE, and read by the report compose that
    /// statement runs, which is compiled once, outside every statement, and so cannot carry the statement's state in its code. Under it the
    /// compose's numeric renders (a printable item's implicit COMPUTE, §2023:13.18.53.4 GR2; a PRESENT WHEN condition; a VARYING
    /// expression) take the checked operators, so an intermediate farther from zero than its range raises the condition (§2023:14.7.5
    /// no-phrase rule 3) as it does in any other statement. <see cref="ExceptionEngine.SizeChecksEnabled"/> reads it. Every other store and
    /// render selects its kernel at compile time, and its raise is the unconditional throw of <see cref="CobolSizeError"/>.</summary>
    SizeOverflow,

    /// <summary>EC-SIZE-TRUNCATION as the presenting statement enables it (<see cref="SizeOverflow"/>): a printable item's implicit COMPUTE then
    /// takes the raising final transfer (§2023:14.7.5 no-phrase rules 4 and 5).</summary>
    SizeTruncation,

    /// <summary>EC-SIZE-UNDERFLOW as the presenting statement enables it (<see cref="SizeOverflow"/>): a nonzero binary64 result nearer to zero than
    /// the intermediate allows (§2023:14.7.5 no-phrase rule 3).</summary>
    SizeUnderflow,

    /// <summary>EC-SORT-MERGE-ACTIVE: a MERGE, RETURN or format 1 SORT within the range of a SORT's input procedure, or a MERGE, RELEASE or format 1
    /// SORT within the range of a SORT or MERGE output procedure (§2023:14.9.40.4 GR10, GR13, §2023:14.9.24.4 GR8). When the SORT or MERGE
    /// itself raised one of the EC-SORT-MERGE conditions, §2023:14.6.13.1.3 GR2 leaves the disposition to that verb's rules
    /// (<c>EcCheckingEmitter.VerbDisposes</c>). Unchecked, as for its three neighbours: the statement proceeds as <c>CobolSort</c> documents.</summary>
    SortMergeActive,

    /// <summary>EC-SORT-MERGE-FILE-OPEN: a USING or GIVING file already open when its phase of the SORT commences or when the MERGE starts
    /// (§2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7, GR12).</summary>
    SortMergeFileOpen,

    /// <summary>EC-SORT-MERGE-RELEASE: a released record whose size is outside the record range of the sort-merge file, by a RELEASE
    /// (§2023:13.18.43.4 GR14, GR19) or by the implicit release of USING (§2023:14.9.40.4 GR12b, §2023:14.9.24.4 GR7b).</summary>
    SortMergeRelease,

    /// <summary>EC-SORT-MERGE-RETURN: a RETURN executed in the current output procedure after the at end condition for its file (§2023:14.9.34.4
    /// GR3). Unchecked: the at end condition again, for a result GR3 calls undefined.</summary>
    SortMergeReturn,

    /// <summary>EC-SORT-MERGE-SEQUENCE: the records of a USING file of a MERGE are not ordered as the KEY phrases and the collating sequence
    /// describe (§2023:14.9.24.4 GR6).</summary>
    SortMergeSequence,

    /// <summary>EC-STORAGE-NOT-AVAIL: a SET SIZE OF a dynamic-length item to a value that is not nonnegative (§2023:14.9.39.4 GR37) or exceeds the
    /// maximum size (GR38). Checked or not, the length is zero or the maximum (<see cref="AfterProcedure.GoesOn"/>). ALLOCATE's raise of
    /// the same name (§2023:14.9.3.4 GR5c) is the generated code's.</summary>
    StorageNotAvail,
}
